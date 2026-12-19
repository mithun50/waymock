# Waymock architecture

Waymock has two halves that talk over Flutter platform channels:

- **Flutter (Dart)** owns the UI, app state, search, routing, link parsing,
  offline maps and the updater.
- **Android (Kotlin)** owns everything that has to keep running without the UI:
  the foreground `MockingService` that pushes fake fixes, plus the
  quick-settings tiles and home-screen widgets.

The native side is the source of truth for "what is being mocked right now".
The Flutter side polls it once a second while the app is open.

## System overview

```mermaid
flowchart LR
  subgraph Flutter["Flutter app (lib/)"]
    UI["UI<br/>ui/*"]
    State["AppState<br/>providers/app_state.dart"]
    Svc["Services<br/>search, route, links,<br/>offline maps, updates"]
    Client["MockServiceClient<br/>PlatformClient"]
    UI <--> State
    State --> Svc
    State --> Client
  end

  subgraph Android["Android (kotlin/com/mithun/waymock)"]
    Main["MainActivity<br/>channel handlers"]
    Service["MockingService<br/>foreground service"]
    Store["MockStateStore<br/>SharedPreferences"]
    Ctrl["MockController"]
    Tiles["Quick-settings tiles"]
    Widgets["Home-screen widgets"]
    Main --> Service
    Ctrl --> Service
    Tiles --> Ctrl
    Widgets --> Ctrl
    Service --> Store
    Tiles --> Store
    Widgets --> Store
    Service --> Widgets
  end

  Client <-- "MethodChannel<br/>com.mithun.waymock/service" --> Main
  Main -- "MethodChannel<br/>com.mithun.waymock/links" --> Client

  Service --> LM["LocationManager<br/>test providers (gps, network)"]
  Service --> Fused["Play services<br/>fused provider mock"]

  Svc --> Photon[("Photon<br/>search")]
  Svc --> OSRM[("OSRM<br/>routing")]
  Svc --> GH[("GitHub Releases<br/>updates")]
  UI --> Tiles2[("Map tiles<br/>OpenFreeMap / OSM / Esri")]
```

## Source layout

| Path | Responsibility |
|---|---|
| `lib/main.dart` | App entry, theme, Provider wiring |
| `lib/providers/app_state.dart` | Single `ChangeNotifier`: selection, favorites, route planning, history, settings, status polling |
| `lib/services/mock_service_client.dart` | Typed wrapper over the `service` channel |
| `lib/services/route_service.dart` | OSRM routing and duration estimates |
| `lib/services/search_service.dart` | Photon place search and reverse lookups |
| `lib/services/location_link.dart` | Parses `geo:`, Google/Apple/OSM/Waze/Bing links and plain coordinates |
| `lib/services/link_intake.dart` | Receives links shared to the app over the `links` channel |
| `lib/services/offline_map_service.dart` | MapLibre offline region downloads |
| `lib/services/update_service.dart` | GitHub release check, APK download, install hand-off |
| `lib/ui/` | Screens: splash, home (tabs), map, control deck, library, settings, setup |
| `android/.../MockingService.kt` | Pushes fixes every 200 ms, simulates routes, notifications |
| `android/.../MockStateStore.kt` | Native persistence: active command, favorites mirror, tile slots, history |
| `android/.../MockController.kt` | Starts/stops the service from tiles and widgets without the UI |
| `android/.../tiles/` | Four `TileService`s, each bound to a favorite |
| `android/.../widgets/` | Favorite toggle widget and route progress widget |

## Platform channel: `com.mithun.waymock/service`

| Method | Direction | Purpose |
|---|---|---|
| `startMocking` | Dart to native | Start a fixed-position mock |
| `startRoute` | Dart to native | Start a route simulation from a route file |
| `stopMocking` | Dart to native | Stop whatever is running |
| `getMockStatus` | Dart to native | Live status map (mode, position, progress) |
| `isMockLocationApp` | Dart to native | Whether Waymock is the selected mock location app |
| `isDeveloperOptionsEnabled` | Dart to native | Whether Developer options are switched on |
| `openDeveloperSettings` | Dart to native | Open Developer options |
| `openAboutPhone` | Dart to native | Open About phone, to tap Build number |
| `syncFavorites` | Dart to native | Mirror favorites and tile slots for tiles/widgets |
| `getHistory` / `clearHistory` | Dart to native | Session history kept by the service |
| `setNightMode` | Dart to native | Keep the launch window in step with the app theme |
| `getAppVersion`, `canInstallPackages`, `requestInstallPermission`, `installApk`, `openUrl` | Dart to native | Updater and links |

`com.mithun.waymock/links` carries shared or opened links (`takePendingLink`,
plus pushes from `onNewIntent`).

## Fixed-position mock

```mermaid
sequenceDiagram
  actor User
  participant Deck as ControlDeck
  participant State as AppState
  participant Main as MainActivity
  participant Svc as MockingService
  participant OS as Android location

  User->>Deck: Start
  Deck->>State: startMocking()
  State->>Main: startMocking(lat, lng, label)
  Main->>Svc: startForegroundService(START_FIXED)
  Svc->>OS: addTestProvider(gps, network) / fused setMockMode(true)
  loop every 200 ms
    Svc->>OS: setTestProviderLocation + fused setMockLocation
  end
  alt Waymock stops being the mock location app
    Svc->>Svc: pause (no pushes, route clock frozen)
    Svc-->>User: "Waymock is paused" alert, tile/widget/app show Paused
    Note over Svc: resumes by itself once re-selected
  end
  loop every 1 s while UI open
    State->>Main: getMockStatus
    Main-->>State: status map
  end
```

## Route simulation

```mermaid
sequenceDiagram
  actor User
  participant Deck as ControlDeck
  participant State as AppState
  participant OSRM
  participant Svc as MockingService
  participant OS as Android location

  User->>Deck: pick start, stops, destination
  Deck->>State: set waypoints
  State->>OSRM: /route/v1/driving
  OSRM-->>State: geometry, distance, duration
  User->>Deck: set pace (duration, speed or arrive by), Start route
  State->>State: write route points to a file
  State->>Svc: startRoute(routeFile, durationSeconds, labels)
  loop every 200 ms
    Svc->>Svc: position = interpolate(elapsed / duration)
    Svc->>OS: push fix with bearing and speed
    Svc-->>Svc: every 1 s publish status, every 5 s update notification
    Svc-->>Svc: every 15 s refresh route widget (separate coroutine)
  end
  Svc->>Svc: arrived, hand off to fixed mock at destination
```

The route widget's map snapshot downloads in its own coroutine so a slow
network can never stall the 200 ms push loop.

## Losing the mock-location permission mid-session

Android only accepts fixes from the selected mock location app. If the user
picks another app (or turns Developer options off) while a mock is running,
the service pauses instead of pretending, and resumes when Waymock is
selected again. Detection depends on the Android version:

| Android | How it's detected |
|---|---|
| 12+ (API 31+) | The service checks the mock-location app-op directly every 2 s (`MockPermission.isAllowed`), because Android 12+ can drop rejected pushes without an error |
| 11 and below | A `SecurityException` from `setTestProviderLocation` marks the session paused; the first push that succeeds again resumes it. Providers are re-registered every 2 s while paused |

While paused, route progress is frozen: the paused time is added to the
route's start time (persisted), so the trip continues where it stopped. The
status map carries `paused: true`, which the app shows as a red PAUSED badge,
tiles show as "Paused", and the app re-runs its own setup check.

## Tiles and widgets (no UI)

```mermaid
flowchart LR
  Tap["Tile or widget tap"] --> MCA["MockControlActivity<br/>(trampoline)"]
  MCA --> MC["MockController"]
  MC --> Store["MockStateStore<br/>look up favorite"]
  MC --> Svc["MockingService"]
  Svc --> Refresh["refresh tiles + widgets"]
```

Each tile and widget `PendingIntent` carries a unique data URI
(`waymock://tile/N`, `waymock://widget/N`) so Android never merges two of them.

## Guided setup

Android only accepts fake fixes from the app chosen under **Developer options
→ Select mock location app**. The setup page walks the user through it and
re-checks each time the app comes back to the foreground.

```mermaid
flowchart TD
  Start([App opens / Settings → Setup]) --> D{Developer options on?}
  D -- No --> About["Open About phone<br/>tap Build number 7 times"]
  About -->|return to app, auto re-check| D
  D -- Yes --> M{Waymock is the<br/>mock location app?}
  M -- No --> Dev["Open Developer options<br/>Select mock location app → Waymock"]
  Dev -->|return to app, auto re-check| M
  M -- Yes --> L{Location permission?}
  L -- No --> ReqL[Request, or open app settings if permanently denied] --> L
  L -- Yes --> N{Notifications allowed?}
  N -- No --> ReqN[Request] --> N
  N -- Yes --> B{Battery optimization off?<br/>optional}
  B --> Done([Ready to mock])
```

## Opening shared links

```mermaid
flowchart LR
  Share["Share / open link<br/>from another app"] --> MA["MainActivity<br/>intent filters"]
  MA -- links channel --> LI["LinkIntake"]
  LI --> LL["LocationLink.parse"]
  LL -->|coordinates| Pin["Move pin, fly camera"]
  LL -->|short link| Resolve["Follow redirect"] --> LL
  LL -->|place name| Search["Photon lookup"] --> Pin
  LL -->|directions| Dest["Set route destination"]
  LL -->|unsupported / invalid| Err["Explain why, offer to copy"]
```

## Updates

```mermaid
flowchart TD
  Launch([App start]) --> Snooze{Snoozed today?}
  Snooze -- Yes --> Stop([Skip])
  Snooze -- No --> API["GET api.github.com/repos/mithun50/waymock/releases/latest"]
  API --> Cmp{"tag (CalVer) newer than<br/>installed versionName?"}
  Cmp -- No --> Stop
  Cmp -- Yes --> Prompt["Update / Later dialog"]
  Prompt -->|Update| DL["Download APK with progress"] --> Inst["Hand to package installer"]
```

Versions are calendar based (`YYYY.M.D[.N]`), so they compare numerically. See
[RELEASING.md](RELEASING.md).

## State and persistence

| Data | Where |
|---|---|
| Favorites, recent searches, settings, map position | `SharedPreferences` (Dart) |
| Favorites mirror, tile slots, widget bindings | `MockStateStore` (native prefs `waymock_state`) |
| Active mock command (survives process death) | `MockStateStore` |
| Session history | `MockStateStore`, read by Dart via `getHistory` |
| Offline map tiles | MapLibre offline database |
| Route geometry for a running simulation | File in app storage, path passed to the service |

## External services

All free and keyless. Each request sends a descriptive `User-Agent`
(`AppConstants.userAgent`) as their usage policies require.

| Service | Use |
|---|---|
| OpenStreetMap / OpenFreeMap / Esri | Map styles and tiles |
| Photon (komoot) | Place search |
| OSRM demo server | Driving routes |
| GitHub REST API | Release check |

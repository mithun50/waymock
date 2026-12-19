<p align="center">
  <img src="branding/waymock-playstore-512.png" width="112" alt="Waymock logo">
</p>

<h1 align="center">Waymock</h1>

<p align="center">
  <b>GPS location and route simulation for testing location-aware Android apps.</b><br>
  Pin any spot on Earth, or drive a real road route at a set speed, without leaving your desk.
</p>

---

Waymock sets your Android device's reported position to anywhere you choose. It can also move that position along a real driving route with realistic speed and bearing, so turn-by-turn navigation, geofencing, delivery tracking and other location features can be tested from your desk.

Everything runs on free, keyless services: maps from OpenStreetMap, search from Photon, routing from OSRM. No API keys, accounts or billing.

## Features

**Location**
- Interactive vector map with Auto, Streets, Minimal, Dark and Satellite styles, 3D buildings, and a compass
- Draggable pin. Tap to move it, long-press to drop it, and an edge marker points back to it when it's off-screen
- Place search that tolerates typos, accepts pasted coordinates (`12.9716, 77.5946`) and remembers recent searches
- Favorites with undo, shown as pins on the map
- Mocking runs as a foreground service with a Stop action in the notification
- If Android rejects the mock, Waymock tells you straight away instead of failing silently

**Route simulation**
- Start, destination and any number of stops, chosen by search, from favorites, by tapping the map, or by long-pressing the map
- Real driving routes from OSRM, with distance and duration
- Trip length set by duration, average speed, or an "arrive by" time
- The position follows the roads with correct speed and bearing and arrives on schedule, then holds at the destination
- Runs in the native service, so it keeps going after the app is closed

**System integration**
- Up to four quick-settings tiles, each assigned to a favorite
- Home-screen widgets: a favorite on/off toggle and a live route-progress widget
- Open shared places and links from other apps: `geo:`, Google Maps (including short links), OpenStreetMap, Apple Maps, Waze, Bing and plain `lat, lng` text
- Offline maps by city, district, state or country, or for a saved location or route
- Session history for fixed spots and routes, with planned vs. actual duration
- In-app updates from GitHub Releases

**Quality**
- Material 3 with light, dark and system themes
- Guided setup that detects Developer options and the mock location app, opens the exact system screen for each step, and re-checks itself when you return
- 48 dp touch targets and screen-reader labels throughout

## Getting started

Open Waymock. If the device isn't ready, the **Set up Waymock** screen walks you
through it:

1. **Turn on Developer options.** Tap *Open About phone*, then tap *Build number*
   seven times. The hint matches your phone's brand.
2. **Select Waymock as the mock location app.** Tap *Open Developer options*,
   then *Select mock location app* → *Waymock*.
3. **Allow location and notifications**, and optionally turn off battery limits.

Each step ticks itself off when you come back to the app. You can reopen the
setup any time from **Settings → Device setup**. Full guide with per-brand paths:
[docs/SETUP.md](docs/SETUP.md).

### Mock
- **Fixed spot:** place the pin, then tap **Start**.
- **Route:** tap **Directions**, choose the start and destination, set the trip length, then tap **Start route**.

Stop from the app, the notification, a tile or a widget.

## Installation

Download the latest APK from [Releases](https://github.com/mithun50/waymock/releases).
Most phones need the `arm64-v8a` APK; the `universal` one works everywhere but is larger.
After that, Waymock updates itself.

### Build from source

Requires the Flutter SDK (Dart ≥ 3.5), the Android SDK and JDK 21.

```bash
git clone https://github.com/mithun50/waymock.git
cd waymock
flutter pub get
flutter run                 # debug on a connected device
flutter build apk --release # release APK
```

Release signing reads `STORE_PASSWORD`, `KEY_PASSWORD` and `KEY_ALIAS` from the environment, plus `android/app/upload-keystore.jks`. See `.github/workflows/android_release.yml`.

### Tests

```bash
flutter analyze
flutter test
```

## Project layout

```
lib/
  models/      Data types (locations, history, map styles, offline areas)
  providers/   App state (Provider)
  services/    Search, routing, links, offline maps, updates, platform bridge
  ui/          Screens, sheets and widgets
android/app/src/main/kotlin/com/mithun/waymock/
  MockingService.kt   Foreground service that pushes mock fixes and drives routes
  tiles/, widgets/    Quick-settings tiles and home-screen widgets
branding/      Logo source and brand guide
docs/          Architecture, setup and release docs
tool/          version.sh (CalVer)
```

## Documentation

| Doc | Contents |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | System design, data flows and diagrams |
| [docs/SETUP.md](docs/SETUP.md) | Device setup and troubleshooting |
| [docs/RELEASING.md](docs/RELEASING.md) | Calendar versioning, CI and signing |
| [AGENTS.md](AGENTS.md) | Conventions for contributors and AI agents |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to contribute |
| [CHANGELOG.md](CHANGELOG.md) | Release history |
| [SECURITY.md](SECURITY.md) | Reporting vulnerabilities |

## Versioning

Calendar versioning: `YYYY.M.D` (for example `2026.12.19`), with `.N` added for
extra releases on the same day. See [docs/RELEASING.md](docs/RELEASING.md).

## Author

**Mithun Gowda B** · [@mithun50](https://github.com/mithun50)

## Acknowledgements

- Map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors
- Rendering by [MapLibre](https://maplibre.org/)
- Search by [Photon](https://photon.komoot.io/)
- Routing by [OSRM](https://project-osrm.org/)

## Responsible use

Waymock is a development and QA tool. You are responsible for how you use it. Faking your location to deceive people, commit fraud, or break an app's terms of service (games, ride-hailing, dating, attendance systems and similar) may be illegal and can get accounts banned.

## License

[MIT](LICENSE)

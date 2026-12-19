# AGENTS.md

Guidance for AI coding agents (and humans) working in this repository.

## Project

Waymock is a Flutter + Kotlin Android app that fakes the device's GPS position
and simulates driving routes, for testing location-aware apps. Read
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) before making non-trivial changes.

- Dart package: `waymock`
- Android application ID / Kotlin package: `com.mithun.waymock`
- Platform channels: `com.mithun.waymock/service`, `com.mithun.waymock/links`
- Repository: https://github.com/mithun50/waymock

## Commands

```bash
flutter pub get
flutter analyze          # must be clean apart from SDK deprecation infos
flutter test             # must pass
flutter run              # debug on a device (mocking needs a real device)
flutter build apk --debug
tool/version.sh          # print the CalVer version for today
```

## Layout

```
lib/models/      plain data classes
lib/providers/   AppState (single ChangeNotifier)
lib/services/    network, parsing, platform bridges (no widgets)
lib/ui/          screens and widgets
android/app/src/main/kotlin/com/mithun/waymock/
                 MockingService, MainActivity, tiles/, widgets/
docs/            architecture, releasing, user setup guide
tool/            scripts
branding/        logo source and brand guide
test/            unit and widget tests
```

## Conventions

- **Copy:** user-facing text has no emojis and no em or en dashes. Use a
  period, comma, colon or the middle dot `·` instead. Sentence case for titles.
- **Colours:** never hardcode status colours. Use `ColorScheme` or the
  `AppStatusColors` theme extension in `lib/ui/theme.dart`; check both light
  and dark.
- **Layout:** anything that can meet the keyboard, landscape or large font
  must scroll (`SingleChildScrollView`, `AlertDialog(scrollable: true)`) and
  respect `MediaQuery` insets. Wrap labels in `Flexible` with ellipsis.
- **Async UI:** check `mounted` / `context.mounted` after every `await` before
  touching state or context.
- **Performance:** don't call `setState` on per-frame callbacks (camera moves,
  animations). Use `ValueNotifier` / `ValueListenableBuilder` or `Selector` to
  rebuild only what changes. Keep work off the 200 ms push loop in
  `MockingService`.
- **Network:** all services are free and keyless; send
  `AppConstants.userAgent` on every request. Don't add services that need keys.
- **Native:** the service is the source of truth for mock status. Every
  `PendingIntent` needs `FLAG_IMMUTABLE` and a unique request code or data URI.
- **Versioning:** CalVer (`YYYY.M.D`), computed in CI. Don't hand-bump
  versions for releases. See [docs/RELEASING.md](docs/RELEASING.md).

## Don'ts

- Don't commit keystores, `key.properties`, or `.env` files.
- Don't rename platform channels or the application ID without updating
  both Dart and Kotlin sides and the docs.
- Don't add analytics, trackers, or network calls beyond those listed in
  the architecture doc.

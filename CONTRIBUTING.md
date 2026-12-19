# Contributing to Waymock

Thanks for helping. Bug reports, ideas and pull requests are all welcome.

## Reporting a bug

Open an [issue](https://github.com/mithun50/waymock/issues) with:

- Waymock version (Settings → Updates)
- Device, Android version, and whether Google Play services is installed
- Steps to reproduce, what you expected, what happened
- A screen recording if it is a UI problem

## Development setup

Requirements: Flutter SDK (Dart 3.5 or newer), Android SDK, JDK 21, and a real
Android device. The emulator works for most UI, but mocking is best tested on
hardware.

```bash
git clone https://github.com/mithun50/waymock.git
cd waymock
flutter pub get
flutter run
```

Then follow the in-app setup to enable Developer options and select Waymock as
the mock location app.

## Pull requests

1. Branch from `main`: `git checkout -b fix/short-description`.
2. Keep the change focused. One fix or feature per PR.
3. Follow the conventions in [AGENTS.md](AGENTS.md).
4. Run `flutter analyze` and `flutter test`. Add tests for logic changes.
5. For UI changes, include before/after screenshots in light and dark mode.
6. Describe what changed and why in the PR.

Commit messages: short imperative summary line ("Fix deck overflow at large
font"), blank line, then details if needed.

## Releases

Maintainers release by merging to `main`. CI handles versioning and publishing.
See [docs/RELEASING.md](docs/RELEASING.md).

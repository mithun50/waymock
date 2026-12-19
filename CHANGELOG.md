# Changelog

Waymock uses calendar versioning (`YYYY.M.D`). See
[docs/RELEASING.md](docs/RELEASING.md).

## 2026.12.19

First release as Waymock.

### Brand
- New name, logo, adaptive and themed launcher icon, and notification icon
- Application ID `com.mithun.waymock`
- Calendar versioning across the app, tags and releases

### Added
- Guided setup that detects whether Developer options is on and whether
  Waymock is the mock location app, opens the right system screen for each
  step, and re-checks automatically
- Architecture, setup, release and contributor documentation

### Fixed
- Losing the mock location permission mid-session now pauses mocking and says so (app, notification, tile, widget) instead of silently leaking the real location; it resumes when Waymock is selected again. Android 12+ checks the permission directly, older versions detect it from rejected pushes
- Route simulation no longer stalls while the route widget downloads its map
- Dialogs, sheets and empty states scroll instead of overflowing with the
  keyboard open, in landscape, or at large font sizes
- Route pace and arrival time survive collapsing the control deck
- Opening a shared link on a cold start now moves the camera too
- Snackbars no longer cover the Start button
- Stale route requests no longer clear the spinner or show old errors
- Map recovers after a failed style switch
- Dark mode contrast on off-screen markers
- Tiles and widgets no longer trigger each other's favorites
- "Allow" opens app settings when a permission was permanently denied
- The launch screen follows the in-app theme
- Plurals ("1 minute", "1 session")

### Performance
- Rotating the map repaints only the compass instead of rebuilding the whole screen
- State changes no longer rebuild all three tabs
- Route widget map downloads run off the location push loop

### Build
- Releases ship one APK per CPU type, a universal APK, and an AAB for Google Play; the updater picks the right APK
- R8 code and resource shrinking, and Dart obfuscation, for much smaller downloads
- Gradle 9.5, Android Gradle Plugin 9.3.1, Kotlin 2.4.20, Java 17 target

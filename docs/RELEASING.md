# Releasing Waymock

## Versioning

Waymock uses calendar versioning. Everything (the app, tags, release names)
uses the same scheme, computed by `tool/version.sh`:

| Field | Format | Example |
|---|---|---|
| Version name (`versionName`) | `YYYY.M.D` | `2026.12.19` |
| Extra same-day release | `YYYY.M.D.N` | `2026.12.19.1` |
| Version code (`versionCode`) | `YYYYMMDDNN` | `2026121900` |
| Git tag | `v` + version name | `v2026.12.19` |
| Release title | `Waymock` + version name | `Waymock 2026.12.19` |

Dates are UTC. `N` counts the tags already published that day, so codes always
increase. The in-app updater compares versions numerically, part by part, so
`2026.12.19.1` is newer than `2026.12.19`, which is newer than `2026.12.18`.

The `version:` line in `pubspec.yaml` is only the default for local builds.
CI passes `--build-name` and `--build-number`.

```bash
tool/version.sh               # today
tool/version.sh 2027-01-05    # NAME=2027.1.5 CODE=2027010500 TAG=v2027.1.5
```

## Automatic releases

`.github/workflows/android_release.yml` runs on every push to `main` that
touches `lib/`, `android/` or `pubspec.yaml`, and on manual dispatch:

1. `flutter analyze` and `flutter test`
2. Compute the version
3. Build signed, shrunk (R8) and obfuscated APKs
4. Publish GitHub release `vYYYY.M.D` with generated notes and these assets:

| Asset | For |
|---|---|
| `Waymock-<v>-arm64-v8a.apk` | Almost all phones |
| `Waymock-<v>-armeabi-v7a.apk` | Older 32-bit phones |
| `Waymock-<v>-x86_64.apk` | Emulators, Chromebooks |
| `Waymock-<v>-universal.apk` | Any device (larger) |
| `Waymock-<v>.aab` | Google Play upload (not installable directly) |

The in-app updater reads `Build.SUPPORTED_ABIS` and downloads the matching
APK, falling back to the universal one.

Dart debug symbols (`build/symbols`) are uploaded as the workflow artifact
`symbols-<v>` for 90 days. To decode an obfuscated stack trace:

```bash
flutter symbolize -i trace.txt -d symbols/app.android-arm64.symbols
```

## App size

Release builds enable R8 code and resource shrinking
(`android/app/build.gradle.kts`, rules in `android/app/proguard-rules.pro`) and
Dart obfuscation with split debug info. If a release crashes with
`ClassNotFoundException` or a missing method, add a `-keep` rule for that class
to `proguard-rules.pro`.

## Signing secrets

Add these in **GitHub → Settings → Secrets and variables → Actions**:

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 upload-keystore.jks` |
| `STORE_PASSWORD` | Keystore password |
| `KEY_PASSWORD` | Key password |
| `KEY_ALIAS` | Key alias |

Create a keystore once and keep it safe. Losing it means users must uninstall
before they can install your next build.

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Never commit the keystore or `android/key.properties`. Both are git-ignored.

## Local release build

```bash
eval "$(tool/version.sh)"
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols \
  --build-name="$NAME" --build-number="$CODE"
```

Without `android/app/upload-keystore.jks` the release build is signed with the
debug key, which is fine for testing but can't update a CI-signed install.

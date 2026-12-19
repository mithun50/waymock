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
3. Build a signed universal APK
4. Publish GitHub release `vYYYY.M.D` with `Waymock-YYYY.M.D.apk` and generated notes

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
flutter build apk --release --build-name="$NAME" --build-number="$CODE"
```

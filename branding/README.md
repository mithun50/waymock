# Waymock brand assets

## The mark: echo pin

Two location pins, offset. The faded one is where you really are; the bright
one, in front, is where Waymock tells your apps you are. A thin gap separates
them so the shape stays crisp at any size and in single-colour themed icons.

Design rules it follows:

- One silhouette, no text, no gradients
- Fits the Android adaptive-icon safe zone (66 dp circle on the 108 dp grid)
- Readable at 48 px and as a monochrome themed icon

## Files

| File | Use |
|---|---|
| `waymock-logo.svg` | Master app icon (108×108 adaptive grid, full bleed) |
| `waymock-mark.svg` / `.png` | Mark only, transparent background |
| `waymock-playstore-512.png` | Play Store listing icon |
| `../assets/images/logo.png` | In-app splash (1024×1024) |
| `../tool/echo_pin_geometry.py` | Generates the ghost-pin path with the gap (needs `shapely`) |

## Colours

| Role | Hex |
|---|---|
| Ink (background) | `#0F172A` |
| Signal (mark) | `#7DD3FC` |
| Echo (faded pin) | Signal at 38 % opacity |
| App seed colour (Material 3) | `#2E6BE6` |

## Android icons (`android/app/src/main/res/`)

- `mipmap-anydpi-v26/ic_launcher.xml`: adaptive icon (Android 8+)
- `drawable-v26/ic_launcher_background.xml`: flat ink background
- `drawable-v26/ic_launcher_foreground.xml`: echo pin, scaled to 90 %
- `drawable-v26/ic_launcher_monochrome.xml`: Android 13+ themed icon
- `drawable/ic_stat_waymock.xml`: status-bar and notification icon
- `mipmap-*/ic_launcher.png`: legacy raster icons

The SVGs and vector drawables share the same path data. To change the mark,
edit `tool/echo_pin_geometry.py`, regenerate the path, and update all of them.

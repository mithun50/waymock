# Waymock brand assets

| File | Use |
|---|---|
| `waymock-logo.svg` | Master logo (108×108 viewBox, the Android adaptive-icon grid) |
| `waymock-playstore-512.png` | Play Store listing icon |
| `../assets/images/logo.png` | In-app splash (1024×1024) |

**Mark:** a route drawn as a "W" with a map pin dropped on the middle waypoint.

**Colours**

| Role | Hex |
|---|---|
| Background gradient | `#1747B5` → `#0A1B45` |
| Route gradient | `#5EEAD4` → `#38BDF8` |
| Pin | `#FFFFFF` |
| App seed colour (Material 3) | `#2E6BE6` |

**Android icons** (`android/app/src/main/res/`)

- `mipmap-anydpi-v26/ic_launcher.xml`: adaptive icon (Android 8+)
- `drawable-v26/ic_launcher_{background,foreground,monochrome}.xml`: its layers; monochrome drives Android 13+ themed icons
- `mipmap-*/ic_launcher.png`: legacy raster icons
- `drawable/ic_stat_waymock.xml`: status-bar / notification icon

If you change the logo, edit the SVG and the vector drawables together. They share the same path data.

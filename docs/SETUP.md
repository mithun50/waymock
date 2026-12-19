# Device setup guide

Android only accepts simulated locations from one app, chosen in Developer
options. Waymock's setup screen (shown on first launch, and under **Settings →
Device setup**) checks each step and takes you straight to the right
system screen. It re-checks automatically when you come back to the app.

## 1. Turn on Developer options

1. In Waymock, tap **Open About phone**.
2. Find **Build number** and tap it seven times. Enter your PIN if asked.
3. You'll see "You are now a developer". Go back to Waymock.

Where Build number lives on common devices:

| Device | Path |
|---|---|
| Pixel / stock Android | Settings → About phone → Build number |
| Samsung | Settings → About phone → Software information → Build number |
| Xiaomi / Redmi / POCO | Settings → About phone → MIUI / OS version (tap 7 times) |
| OnePlus / OPPO / realme | Settings → About device → Version → Build number |
| vivo | Settings → About phone → Software version |
| Motorola | Settings → About phone → Build number |

## 2. Select Waymock as the mock location app

1. In Waymock, tap **Open Developer options**.
2. Scroll to the **Debugging** section.
3. Tap **Select mock location app** and choose **Waymock**.
4. Go back to Waymock. The step turns green.

## 3. Permissions

- **Location:** lets the map start at your real position.
- **Notifications:** needed for the foreground service notification and
  for alerts when Android rejects a mock.
- **Battery optimization (recommended):** lets long route simulations keep
  running with the screen off.

## Troubleshooting

| Symptom | Fix |
|---|---|
| Apps still show the real location | Make sure Waymock is selected as the mock location app; some apps read Wi-Fi/cell location, so turn Wi-Fi scanning off |
| Route stops when the screen is off | Allow Waymock to ignore battery optimization |
| "Select mock location app" is missing | Developer options is off, or a work profile or device policy blocks it |
| Mocking stops after an Android update | Updates can reset the selection. Repeat step 2 |

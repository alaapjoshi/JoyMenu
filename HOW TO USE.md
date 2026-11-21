# JoyMenu — Switch-style controller menu for Mac

## Start it
Double-click **JoyMenu.app** in this folder. A gamepad icon appears in the menu bar (no window yet).
To have it start on login: System Settings → General → Login Items → add JoyMenu.app.

## Pair Joy-Cons (first time)
1. Menu-bar gamepad icon → **Open Menu**.
2. Click the **Controllers** tile (last one). It starts scanning; allow Bluetooth if macOS asks.
3. On each Joy-Con, hold the small round **sync button** on the rail until the green lights chase.
4. It appears under "Nearby" and pairs on its own (click **Pair** if it doesn't).
5. Press **Esc**. From now on, **Home** (right Joy-Con) or **Capture** (left) opens the menu.

## Controls
- Home: open / close menu
- D-pad / stick: move between tiles
- A: open app · B: back / close
- On the Controllers screen, A starts/stops searching

## Change the apps in the menu
Menu-bar icon → **Edit Apps…** — it's a list of app paths, e.g.
`["/Applications/Steam.app", "/Applications/Safari.app"]`

## Troubleshooting
- **Home opens Apple's Games overlay instead:** System Settings → Game Controllers → change the Home button setting.
- **Scan never finds it / Xbox Series controllers:** pair in System Settings → Bluetooth; the menu still works afterwards.
- **Quit:** menu-bar icon → Quit JoyMenu.

## Rebuild after changing code
`make app` (builds JoyMenu.app here) · `make test` · `make lint`. Code is in `Sources/`.

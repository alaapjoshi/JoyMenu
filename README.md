# JoyMenu

> A macOS menu-bar app that opens a full-screen, console-style home menu when you press the Home button on a game controller, for people who use their Mac from the couch with Joy-Cons or other gamepads.

![Swift](https://img.shields.io/badge/Swift-5.10-F05138?style=flat&logo=swift&logoColor=white) ![SwiftUI](https://img.shields.io/badge/SwiftUI-macOS%2014%2B-0071E3?style=flat&logo=apple&logoColor=white) ![License](https://img.shields.io/badge/license-MIT-blue?style=flat)

![Project cover](docs/images/cover.png)

## About

Using a Mac from across the room with a game controller is awkward: you still need a mouse or keyboard to launch apps and to pair new controllers. JoyMenu listens to every connected controller in the background and, on a Home button press, shows a full-screen row of app tiles you can navigate with the D-pad and launch with A. A built-in Controllers screen scans for nearby Bluetooth gamepads and pairs them for you. It is built only on Apple frameworks (GameController, IOBluetooth, SwiftUI, AppKit), with no third-party dependencies.

## Features

- Opens and closes a full-screen menu from a controller's Home button, even while another app is in front (Capture on a lone left Joy-Con also works).
- Lets users move between app tiles with the D-pad or left stick, open an app with A, and close the menu with B or Esc.
- Scans for nearby Bluetooth devices, filters for game controllers by Bluetooth class of device or name, and pairs them one at a time.
- Shows connected controllers with their battery level when the controller reports it.
- Loads the app tiles from an editable JSON list of app paths, opened from the menu-bar "Edit Apps…" item.
- Runs as a menu-bar-only agent with no Dock icon.

## Gallery

<table>
  <tr>
    <td width="50%"><img src="docs/images/gallery-1.png" alt="Flow diagram showing controller input passing through ControllerHub and AppModel to launch an app" /><br /><sub>From pressing Home to launching an app tile with A</sub></td>
    <td width="50%"><img src="docs/images/gallery-2.png" alt="Flow diagram showing Bluetooth discovery, gamepad filtering, queued pairing, and scan resumption" /><br /><sub>How JoyMenu scans for and pairs nearby controllers</sub></td>
  </tr>
</table>

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | SwiftUI, AppKit (borderless full-screen window, menu-bar status item) |
| Backend | GameController (controller input), IOBluetooth (device discovery and pairing) |
| Tools | Swift Package Manager, XCTest, Make, ad-hoc `codesign` |

## Getting Started

### Prerequisites

- macOS 14 (Sonoma) or later
- Swift 5.10+ toolchain (Xcode or Xcode Command Line Tools)
- A Bluetooth game controller (Joy-Con, Pro Controller, Xbox, PlayStation, or similar)

### Installation

~~~bash
git clone https://github.com/alaapjoshi/JoyMenu.git
cd JoyMenu
make app        # builds a release binary and packages it as JoyMenu.app
make install    # optional: copies JoyMenu.app into /Applications
~~~

### Usage

~~~bash
make run        # builds and opens JoyMenu.app
~~~

A gamepad icon appears in the menu bar (no window yet). To pair a controller the first time:

1. Menu-bar gamepad icon > **Open Menu**.
2. Select the **Controllers** tile (the last one). It starts scanning; allow Bluetooth if macOS asks.
3. Hold the sync button on the controller. It shows up under "Nearby" and pairs on its own (click **Pair** if it does not).
4. Press **Esc**. From now on, **Home** (or **Capture** on a left Joy-Con) opens the menu.

Controls: Home opens/closes the menu, D-pad or stick moves between tiles, A opens, B goes back or closes. On the Controllers screen, A starts or stops searching.

To change the tiles, choose **Edit Apps…** from the menu-bar icon. It opens `~/Library/Application Support/JoyMenu/apps.json`, a JSON array of app paths:

~~~json
["/Applications/Steam.app", "/Applications/Safari.app"]
~~~

Run the tests and the strict build:
~~~bash
make test       # swift test
make lint       # swift build with warnings treated as errors
~~~

Troubleshooting:
- If Home opens Apple's Games overlay instead, change the Home button setting in System Settings > Game Controllers.
- If a scan never finds a controller (for example some Xbox Series controllers), pair it in System Settings > Bluetooth; the menu still works afterwards.

## Project Structure

~~~text
JoyMenu/
  Sources/
    JoyMenu/          # the app: entry point, menu state, controller input, Bluetooth pairing, SwiftUI views
    JoyMenuCore/      # pure logic: controller detection filter and tile navigation
  Tests/
    JoyMenuCoreTests/ # XCTest unit tests for JoyMenuCore
  Resources/
    Info.plist        # bundle metadata, menu-bar-only flag, Bluetooth usage string
  Makefile            # app, install, run, test, lint, clean targets
  Package.swift       # Swift package definition (macOS 14+)
  HOW TO USE.md       # end-user guide
~~~

## How It Works

- `main.swift` starts an accessory (menu-bar-only) app and creates a borderless window at screen-saver level so it shows above full-screen apps.
- `ControllerHub` enables background controller events, attaches button handlers to every connected controller through the generic input profile (so single Joy-Cons and full gamepads both work), and turns presses into menu inputs.
- `AppModel` holds the menu state: it loads tiles from `apps.json`, tracks the selected tile, and routes inputs to the home or Controllers screen.
- `BluetoothPairer` runs repeated IOBluetooth inquiries, keeps only devices that `isLikelyController` accepts, and pairs them through a queue. It pauses scanning while a pairing is in progress, since pairing is unreliable during an inquiry.
- `JoyMenuCore` keeps the testable logic (class-of-device and name filter, clamped tile movement) separate from Apple-framework code.

~~~mermaid
flowchart LR
    C[Game controller] -->|button presses| H[ControllerHub]
    H -->|MenuInput| M[AppModel]
    M -->|state| V[MenuView / ControllersView]
    M -->|start/stop scan| P[BluetoothPairer]
    P -->|filter| F[JoyMenuCore.isLikelyController]
    P -->|nearby devices, status| V
    M -->|reads| J[(apps.json)]
    M -->|launches| A[macOS apps]
~~~

## Future Improvements

- Add a launch-at-login option inside the app (planned in `PLAN.md`; today it is a manual Login Items step).
- Let users add or reorder tiles from the controller instead of editing JSON by hand.
- Add tests for the menu input routing in `AppModel`.

## Author

**Alaap Joshi** - Computer Science + Data Science, Rutgers University-New Brunswick
[GitHub](https://github.com/alaapjoshi) | [LinkedIn](https://linkedin.com/in/alaapjoshi)

## License

MIT. See [LICENSE](LICENSE).

Completed: ~~TODO(Alaap): add a LICENSE file with the MIT license text (none exists in the repo yet).~~

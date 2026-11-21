# JoyMenu — plan

**What:** A Mac app that pops up a full-screen, Switch-style home menu when you press the Home button on any game controller, and a "Controllers" screen that finds Joy-Cons / Pro Controllers / Xbox / PS controllers over Bluetooth and pairs them.

**Who:** Me (Alaap) — couch use of the MacBook with Joy-Cons.

**Stack:** Swift + SwiftUI, Swift Package (no Xcode project). Apple frameworks only:
- `GameController` — reads Joy-Con/Pro/Xbox/PS input (macOS supports Joy-Cons natively since 13).
- `IOBluetooth` — scans for nearby controllers in pairing mode and pairs them.

**Milestones**
1. Background agent app: listens to all controllers, Home button toggles a full-screen menu window.
2. Switch-style menu UI: tile row of apps (from /Applications favorites), navigated with D-pad/stick, A launches, B closes.
3. Controllers screen: list connected controllers (battery, type), "Pair new" scans via IOBluetooth and pairs anything that looks like a controller.
4. Launch at login + `make install/run/test/lint`, small tests for the pairing filter and grid navigation.

**Out of scope:** Joy-Con pairing as a single combined controller (macOS already does this for L+R), rumble, HD-rumble/IR, motion controls, custom themes, App Store.

**Helpers:** Codex builds milestone 3 (Bluetooth) in its own worktree while Claude builds 1–2; Codex reviews before each commit.

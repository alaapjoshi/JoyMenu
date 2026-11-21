/// Listens to every connected game controller (Joy-Con, Pro, Xbox, PlayStation…) even while
/// JoyMenu is in the background, and turns button presses into menu inputs.
import GameController

enum MenuInput { case home, left, right, a, b }

struct ConnectedController: Identifiable {
    let id: ObjectIdentifier
    let name: String
    let battery: Float?  // 0...1, nil if the controller doesn't report it
}

@MainActor final class ControllerHub: ObservableObject {
    @Published private(set) var controllers: [ConnectedController] = []
    var onInput: (MenuInput) -> Void = { _ in }

    init() {
        GCController.shouldMonitorBackgroundEvents = true  // Home must work while another app is frontmost
        let center = NotificationCenter.default
        for name in [Notification.Name.GCControllerDidConnect, .GCControllerDidDisconnect] {
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
        }
        GCController.startWirelessControllerDiscovery()
        refresh()
    }

    private func refresh() {
        let all = GCController.controllers()
        all.forEach(attach)
        controllers = all.map {
            ConnectedController(id: ObjectIdentifier($0), name: $0.vendorName ?? "Controller",
                                battery: $0.battery.map { $0.batteryLevel })
        }
    }

    /// Uses the generic input profile so single Joy-Cons, full gamepads and micro gamepads all work.
    private func attach(_ controller: GCController) {
        let profile = controller.physicalInputProfile
        let send: (MenuInput) -> GCControllerButtonValueChangedHandler = { input in
            { _, _, pressed in
                guard pressed else { return }
                Task { @MainActor [weak self] in self?.onInput(input) }
            }
        }
        // Home on right Joy-Con / Pro / Xbox / PS; Capture (share) so a lone left Joy-Con can open it too.
        for key in [GCInputButtonHome, GCInputButtonShare] {
            guard let button = profile.buttons[key] else { continue }
            button.preferredSystemGestureState = .disabled  // ask macOS not to open its own Games overlay
            button.pressedChangedHandler = send(.home)
        }
        profile.buttons[GCInputButtonA]?.pressedChangedHandler = send(.a)
        profile.buttons[GCInputButtonB]?.pressedChangedHandler = send(.b)
        for key in [GCInputDirectionPad, GCInputLeftThumbstick] {
            profile.dpads[key]?.left.pressedChangedHandler = send(.left)
            profile.dpads[key]?.right.pressedChangedHandler = send(.right)
        }
    }
}

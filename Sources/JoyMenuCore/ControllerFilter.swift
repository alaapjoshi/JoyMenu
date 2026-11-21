/// Decides whether a Bluetooth device found during a scan is a game controller.

/// Names macOS sees for common controllers while they are in pairing mode.
let controllerNameHints = ["joy-con", "pro controller", "xbox", "wireless controller", "dualsense", "dualshock", "gamepad", "8bitdo", "controller"]

/// True if the device looks like a gamepad, by Bluetooth class of device or by name.
/// Class of device: bits 8-12 are the major class (0x05 = peripheral), bits 2-5 the minor
/// type (1 = joystick, 2 = gamepad).
public func isLikelyController(name: String?, classOfDevice: UInt32) -> Bool {
    let major = (classOfDevice >> 8) & 0x1F
    let minorType = (classOfDevice >> 2) & 0x0F
    if major == 0x05 && (minorType == 1 || minorType == 2) { return true }
    guard let name = name?.lowercased() else { return false }
    return controllerNameHints.contains { name.contains($0) }
}

/// Discovers and pairs nearby classic Bluetooth game controllers.
import IOBluetooth
import Foundation
import JoyMenuCore
import Combine

struct FoundDevice: Identifiable, Hashable {
    let id: String
    let name: String
    let isPaired: Bool
}

@MainActor
final class BluetoothPairer: NSObject, ObservableObject {
    @Published private(set) var devices: [FoundDevice] = []
    @Published private(set) var isScanning = false
    @Published private(set) var status = "Ready to scan"

    private var inquiry: IOBluetoothDeviceInquiry?
    private var pairing: IOBluetoothDevicePair?
    private var pending: [String] = []
    private var attempted: Set<String> = []

    func startScan() {
        guard !isScanning else { return }
        devices = []
        attempted = []
        isScanning = true
        if pairing == nil {
            status = "Scanning… hold the sync button on your controller"
        }
        startInquiry()
    }

    func stopScan() {
        isScanning = false
        pending.removeAll()
        inquiry?.delegate = nil
        inquiry?.stop()
        inquiry = nil
        if pairing == nil {
            status = "Scan stopped"
        }
    }

    func pair(_ device: FoundDevice) {
        guard pairing == nil, !device.isPaired else { return }
        pending.removeAll { $0 == device.id }
        attempted.insert(device.id)
        guard let target = IOBluetoothDevice(addressString: device.id) else {
            status = "Pairing failed (device unavailable)"
            return
        }
        if target.isPaired() {
            updateDevice(FoundDevice(id: device.id, name: device.name, isPaired: true))
            status = "Paired \(device.name)"
            return
        }
        guard let request = IOBluetoothDevicePair(device: target) else {
            status = "Pairing failed (could not create request)"
            return
        }
        request.delegate = self
        pairing = request
        inquiry?.delegate = nil  // pairing is unreliable while an inquiry is running; resumed when it finishes
        inquiry?.stop()
        inquiry = nil
        status = "Pairing \(device.name)…"
        let error = request.start()
        if error != kIOReturnSuccess {
            request.delegate = nil
            pairing = nil
            status = String(format: "Pairing failed (error 0x%08X)", error)
        }
    }

    private func startInquiry() {
        guard let scan = IOBluetoothDeviceInquiry(delegate: self) else {
            isScanning = false
            status = "Scan failed (could not create inquiry)"
            return
        }
        scan.inquiryLength = 10
        scan.updateNewDeviceNames = true
        inquiry = scan
        let error = scan.start()
        if error != kIOReturnSuccess {
            scan.delegate = nil
            inquiry = nil
            isScanning = false
            pending.removeAll()
            status = String(format: "Scan failed (error 0x%08X)", error)
        }
    }

    private func updateDevice(_ device: FoundDevice) {
        if let index = devices.firstIndex(where: { $0.id == device.id }) {
            devices[index] = device
        } else {
            devices.append(device)
        }
    }

    private func pairNextDevice() {
        while pairing == nil, let address = pending.first {
            pending.removeFirst()
            if let device = devices.first(where: { $0.id == address }), !attempted.contains(address) {
                pair(device)
            }
        }
    }
}

extension BluetoothPairer: IOBluetoothDeviceInquiryDelegate {
    nonisolated func deviceInquiryDeviceFound(_ sender: IOBluetoothDeviceInquiry!, device: IOBluetoothDevice!) {
        guard let sender, let device, let address = device.addressString else { return }
        // Pass values across the actor boundary and keep framework objects on their owning side.
        let inquiryID = ObjectIdentifier(sender)
        let name = device.name
        let paired = device.isPaired()
        let isController = isLikelyController(name: name, classOfDevice: device.classOfDevice)
        Task { @MainActor [weak self] in
            guard let self, let inquiry, ObjectIdentifier(inquiry) == inquiryID, isScanning else { return }
            guard isController else {
                devices.removeAll { $0.id == address }
                pending.removeAll { $0 == address }
                return
            }
            updateDevice(FoundDevice(id: address, name: name ?? address, isPaired: paired))
            if !paired, !attempted.contains(address), !pending.contains(address) {
                pending.append(address)
                pairNextDevice()
            }
        }
    }

    nonisolated func deviceInquiryDeviceNameUpdated(
        _ sender: IOBluetoothDeviceInquiry!, device: IOBluetoothDevice!, devicesRemaining: UInt32
    ) {
        deviceInquiryDeviceFound(sender, device: device)
    }

    nonisolated func deviceInquiryComplete(_ sender: IOBluetoothDeviceInquiry!, error: IOReturn, aborted: Bool) {
        guard let sender else { return }
        let inquiryID = ObjectIdentifier(sender)
        Task { @MainActor [weak self] in
            guard let self, let inquiry, ObjectIdentifier(inquiry) == inquiryID, isScanning else { return }
            inquiry.delegate = nil
            if error == kIOReturnSuccess {
                startInquiry()
            } else {
                stopScan()
                status = String(format: "Scan failed (error 0x%08X)", error)
            }
        }
    }
}

extension BluetoothPairer: IOBluetoothDevicePairDelegate {
    nonisolated func devicePairingFinished(_ sender: Any!, error: IOReturn) {
        guard let request = sender as? IOBluetoothDevicePair else { return }
        let requestID = ObjectIdentifier(request)
        Task { @MainActor [weak self] in
            guard let self, let pairing, ObjectIdentifier(pairing) == requestID else { return }
            pairing.delegate = nil
            self.pairing = nil
            if error == kIOReturnSuccess, let device = pairing.device(), let address = device.addressString {
                let name = device.name ?? address
                let connectionError = device.openConnection()
                updateDevice(FoundDevice(id: address, name: name, isPaired: true))
                status = connectionError == kIOReturnSuccess || device.isConnected()
                    ? "Paired \(name)"
                    : String(format: "Paired %@ (connection error 0x%08X)", name, connectionError)
            } else {
                status = String(format: "Pairing failed (error 0x%08X)", error)
            }
            pairNextDevice()
            if self.pairing == nil, isScanning, inquiry == nil { startInquiry() }
        }
    }

    nonisolated func devicePairingPINCodeRequest(_ sender: Any!) {
        guard let request = sender as? IOBluetoothDevicePair else { return }
        let requestID = ObjectIdentifier(request)
        Task { @MainActor [weak self] in
            guard let pairing = self?.pairing, ObjectIdentifier(pairing) == requestID else { return }
            // Use the common legacy PIN "0000" only when the device requests a PIN.
            var pin = BluetoothPINCode(data: (48, 48, 48, 48, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))
            pairing.replyPINCode(4, pinCode: &pin)
        }
    }

    nonisolated func devicePairingUserConfirmationRequest(_ sender: Any!, numericValue: BluetoothNumericValue) {
        guard let request = sender as? IOBluetoothDevicePair else { return }
        let requestID = ObjectIdentifier(request)
        Task { @MainActor [weak self] in
            guard let pairing = self?.pairing, ObjectIdentifier(pairing) == requestID else { return }
            pairing.replyUserConfirmation(true)
        }
    }
}

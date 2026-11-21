import XCTest
@testable import JoyMenuCore

final class CoreTests: XCTestCase {
    func testControllerByName() {
        XCTAssertTrue(isLikelyController(name: "Joy-Con (L)", classOfDevice: 0))
        XCTAssertTrue(isLikelyController(name: "Pro Controller", classOfDevice: 0))
        XCTAssertTrue(isLikelyController(name: "DualSense Wireless Controller", classOfDevice: 0))
        XCTAssertFalse(isLikelyController(name: "AirPods Pro", classOfDevice: 0x240418))
        XCTAssertFalse(isLikelyController(name: nil, classOfDevice: 0))
    }

    func testControllerByClassOfDevice() {
        XCTAssertTrue(isLikelyController(name: nil, classOfDevice: 0x002508))  // peripheral / gamepad (Joy-Con)
        XCTAssertFalse(isLikelyController(name: nil, classOfDevice: 0x002540)) // peripheral / keyboard
    }

    func testMoveClampsAtEnds() {
        XCTAssertEqual(move(0, .left, count: 3), 0)
        XCTAssertEqual(move(0, .right, count: 3), 1)
        XCTAssertEqual(move(2, .right, count: 3), 2)
        XCTAssertEqual(move(5, .left, count: 0), 0)
    }
}

import XCTest

final class SnapSharkUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testColourFixEmptyStateOffersAPhoto() throws {
        let app = XCUIApplication()
        app.launch()

        let colour = app.tabBars.buttons["Colour"]
        XCTAssertTrue(colour.waitForExistence(timeout: 8))
        colour.tap()

        let title = app.staticTexts["Restore the reds"]
        XCTAssertTrue(title.waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["Choose a photo"].exists)
    }

    @MainActor
    func testAccountOffersAppleAndGoogle() throws {
        let app = XCUIApplication()
        app.launch()

        let account = app.tabBars.buttons["Account"]
        XCTAssertTrue(account.waitForExistence(timeout: 8))
        account.tap()

        XCTAssertTrue(app.buttons["Continue with Apple"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["Continue with Google"].exists)
        XCTAssertTrue(app.buttons["See SnapShark Pro"].exists)
        let onDevice = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "stay on this iPhone")
        ).firstMatch
        XCTAssertTrue(onDevice.waitForExistence(timeout: 4))

        let url = URL(fileURLWithPath: "/tmp/snapshark-account.png")
        try app.screenshot().pngRepresentation.write(to: url)

        app.buttons["See SnapShark Pro"].tap()
        XCTAssertTrue(app.staticTexts["Keep every dive photo"].waitForExistence(timeout: 4))
        try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/snapshark-paywall.png"))
        app.buttons["Close"].tap()

        app.swipeUp()
        let privacy = app.descendants(matching: .any)["privacyPolicyLink"]
        XCTAssertTrue(privacy.waitForExistence(timeout: 4))
        try app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/snapshark-account-scrolled.png"))
    }

    @MainActor
    func testCaptureStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launch()

        let device = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "device"
        let safe = device.replacingOccurrences(of: " ", with: "-")
        let dir = URL(fileURLWithPath: "/tmp/snapshark-store", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        func shot(_ name: String) throws {
            let url = dir.appendingPathComponent("\(safe)-\(name).png")
            try app.screenshot().pngRepresentation.write(to: url)
        }

        func tap(_ label: String) -> Bool {
            let matches = app.buttons.matching(NSPredicate(format: "label == %@", label))
            for index in 0..<matches.count {
                let button = matches.element(boundBy: index)
                if button.isHittable {
                    button.tap()
                    return true
                }
            }
            return false
        }

        XCTAssertTrue(app.buttons["Logbook"].firstMatch.waitForExistence(timeout: 20))
        try shot("logbook")
        XCTAssertTrue(tap("Colour"))
        XCTAssertTrue(app.staticTexts["Restore the reds"].waitForExistence(timeout: 8))
        try shot("colour")
        XCTAssertTrue(tap("Tools"))
        XCTAssertTrue(app.buttons["Remove the background"].waitForExistence(timeout: 8))
        try shot("tools")
    }
}

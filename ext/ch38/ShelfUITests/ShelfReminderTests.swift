import XCTest

/// Chapter 38: turning the reminder on shows the system permission alert. We allow it and check that the switch stays on.
final class ShelfReminderTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testTheReminderStaysOnAfterPermissionIsAllowed() {
        // The handler runs when a system alert blocks the app, and it must be registered before the alert appears.
        addUIInterruptionMonitor(withDescription: "Notification permission") { alert in
            let allow = alert.buttons["Allow"]
            if allow.exists {
                allow.tap()
                return true
            }
            return false
        }

        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1"]
        app.launch()

        app.tabBars.buttons["Settings"].tap()
        let toggle = app.switches["Daily reminder"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        // A reminder left on by an earlier run would make this tap turn it off, so we only tap when it is off.
        if (toggle.value as? String) == "1" { toggle.tap() }
        toggle.tap()

        // A system alert is handled on the next interaction with the app.
        app.swipeUp()
        XCTAssertTrue(app.staticTexts["Time"].waitForExistence(timeout: 10))
        // If permission had been refused, the app would switch the reminder off again a moment later.
        Thread.sleep(forTimeInterval: 3)
        XCTAssertEqual(toggle.value as? String, "1")
    }
}

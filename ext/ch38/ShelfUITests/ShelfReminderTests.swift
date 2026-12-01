import XCTest

/// Chapter 38: turning the reminder on shows the system permission alert. We allow it and check that the switch stays on.
final class ShelfReminderTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testTheReminderStaysOnAfterPermissionIsAllowed() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1"]
        app.launch()

        app.tabBars.buttons["Settings"].tap()
        let toggle = app.switches["Daily reminder"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        // A reminder left on by an earlier run would make the tap below turn it off, so we only tap when it is off.
        if (toggle.value as? String) == "1" { toggle.tap() }
        toggle.tap()

        // The permission alert belongs to the system, not to our app. It is shown by SpringBoard, the home screen process.
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.alerts.buttons["Allow"]
        // If the permission was already given by an earlier run, no alert appears and we go on.
        if allow.waitForExistence(timeout: 10) { allow.tap() }

        // The time row only exists while the reminder is on. Any element with the label "Time" counts.
        let timeRow = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Time'")).firstMatch
        XCTAssertTrue(timeRow.waitForExistence(timeout: 10), app.debugDescription)
        // If permission had been refused, the app would switch the reminder off again a moment later.
        Thread.sleep(forTimeInterval: 3)
        XCTAssertEqual(toggle.value as? String, "1")
    }
}

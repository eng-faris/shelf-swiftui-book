import XCTest

/// Step 38: how the Settings screen reacts when the system grants or refuses the notification permission.
/// The tests launch the app with a stand-in for the system ("-fakeReminder grant" or "deny"), because a test cannot
/// rely on the system's own permission alert. That alert is shown in the chapter's screenshot, and we did not tap it.
final class ShelfReminderTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    /// The real switch sits at the right end of the row, so we tap there instead of in the middle of the label.
    @MainActor
    private func openSettingsAndTapTheReminderSwitch(answer: String) -> (app: XCUIApplication, toggle: XCUIElement) {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1", "-fakeReminder", answer]
        app.launch()
        app.tabBars.buttons["Settings"].tap()
        let toggle = app.switches["Daily reminder"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        let switchPosition = CGVector(dx: 0.9, dy: 0.5)
        // The setting is stored on the device, so an earlier test may have left the reminder on. We turn it off first.
        // (We must not pass "-reminderOn" as a launch argument: an argument would override the stored value for every read.)
        if (toggle.value as? String) == "1" {
            toggle.coordinate(withNormalizedOffset: switchPosition).tap()
            Thread.sleep(forTimeInterval: 1.5)
        }
        toggle.coordinate(withNormalizedOffset: switchPosition).tap()
        return (app, toggle)
    }

    @MainActor
    func testTheReminderStaysOnWhenPermissionIsGranted() {
        let (app, toggle) = openSettingsAndTapTheReminderSwitch(answer: "grant")
        // The row with the time picker only exists while the reminder is on.
        let timeRow = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Time'")).firstMatch
        XCTAssertTrue(timeRow.waitForExistence(timeout: 10), app.debugDescription)
        // If permission had been refused, the app would switch the reminder off again a moment later.
        Thread.sleep(forTimeInterval: 2)
        XCTAssertEqual(toggle.value as? String, "1")
    }

    @MainActor
    func testTheReminderSwitchesBackOffWhenPermissionIsRefused() {
        let (app, toggle) = openSettingsAndTapTheReminderSwitch(answer: "deny")
        let warning = app.staticTexts["Notifications are turned off for Shelf. Turn them on in the Settings app."]
        XCTAssertTrue(warning.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertEqual(toggle.value as? String, "0")
    }
}

import XCTest

/// Chapter 36: the daily goal stepper in Settings raises its own label by 10.
final class ShelfGoalTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testTheGoalStepperRaisesTheGoalByTen() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1"]
        app.launch()

        app.tabBars.buttons["Settings"].tap()
        // The goal is stored on the device and may be left over from an earlier run, so we read the current value first.
        let label = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Daily goal: '")).firstMatch
        XCTAssertTrue(label.waitForExistence(timeout: 10))
        let before = Int(label.label.replacingOccurrences(of: "Daily goal: ", with: "")) ?? -1
        XCTAssertGreaterThan(before, 0)

        app.steppers.firstMatch.buttons["Increment"].tap()
        XCTAssertTrue(app.staticTexts["Daily goal: \(before + 10)"].waitForExistence(timeout: 5))
    }
}

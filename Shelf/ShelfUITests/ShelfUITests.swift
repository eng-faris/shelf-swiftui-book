import XCTest

final class ShelfUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testMarkingABookAsFinishedUpdatesItsDetailPage() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1"]
        app.launch()

        let row = app.staticTexts["A Short Guide to Patience"]
        XCTAssertTrue(row.waitForExistence(timeout: 10), "The sample book should appear in the list")
        row.tap()

        let finishButton = app.buttons["Mark as finished"]
        XCTAssertTrue(finishButton.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Pages read: 0"].exists)

        finishButton.tap()
        XCTAssertTrue(app.staticTexts["Pages read: 150"].waitForExistence(timeout: 5))
        XCTAssertFalse(finishButton.isEnabled)
    }
}

import XCTest

/// Chapter 34: the Settings tab offers export and import. The share sheet and the file picker belong to the system,
/// so this test only checks that both controls are there. The logic behind them is covered by unit tests.
final class ShelfSettingsTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testSettingsTabOffersExportAndImport() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1"]
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["Settings"].waitForExistence(timeout: 15))
        app.tabBars.buttons["Settings"].tap()

        XCTAssertTrue(app.buttons["Export books"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Import books"].exists)
    }
}

import XCTest

/// Chapter 33: the Discover sheet shows an error, and "Try again" loads the books.
final class ShelfDiscoverTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    @MainActor
    func testTryAgainAfterAFailureShowsTheBooks() {
        let app = XCUIApplication()
        // "-demoFail 1" makes the first request fail and the second one work.
        app.launchArguments = ["-uiTesting", "1", "-demoFail", "1"]
        app.launch()

        XCTAssertTrue(app.buttons["Discover"].waitForExistence(timeout: 15))
        app.buttons["Discover"].tap()

        let retry = app.buttons["Try again"]
        XCTAssertTrue(retry.waitForExistence(timeout: 10), "The error screen should offer Try again")
        retry.tap()

        XCTAssertTrue(app.staticTexts["Slow Mornings"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["The Map Room"].exists)
    }

    @MainActor
    func testAddingADiscoveredBookMarksItAsOnTheShelf() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1"]
        app.launch()

        XCTAssertTrue(app.buttons["Discover"].waitForExistence(timeout: 15))
        app.buttons["Discover"].tap()

        let add = app.buttons["Add Slow Mornings"]
        XCTAssertTrue(add.waitForExistence(timeout: 10))
        add.tap()
        XCTAssertTrue(app.images["On your shelf"].waitForExistence(timeout: 5))
        XCTAssertFalse(add.exists)
    }
}

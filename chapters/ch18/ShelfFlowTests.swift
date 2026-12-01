import XCTest

/// More UI tests: each one checks a behavior that earlier chapters could only show as a starting screenshot.
final class ShelfFlowTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1"]
        app.launch()
        XCTAssertTrue(app.staticTexts["A Short Guide to Patience"].waitForExistence(timeout: 10))
        return app
    }

    /// Taps a text field and waits until it really has keyboard focus before typing.
    /// The first typing of a fresh Simulator can be refused if we type too early.
    @MainActor
    private func type(_ text: String, into field: XCUIElement) {
        field.tap()
        let focused = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "hasKeyboardFocus == true"), object: field)
        if XCTWaiter().wait(for: [focused], timeout: 5) != .completed {
            field.tap()   // one retry
        }
        field.typeText(text)
    }

    /// Chapter 7: Save stays disabled until the title has text.
    @MainActor
    func testSaveIsDisabledUntilATitleIsTyped() {
        let app = launch()
        app.buttons["Add"].tap()

        let save = app.buttons["Save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertFalse(save.isEnabled, "Save must be disabled while the title is empty")

        let title = app.textFields["Title"]
        type("Zebra Test", into: title)
        XCTAssertTrue(save.isEnabled, "Save must be enabled once a title is typed")
    }

    /// Chapters 8 and 11: a saved book appears in the list.
    @MainActor
    func testAddingABookShowsItInTheList() {
        let app = launch()
        app.buttons["Add"].tap()

        let title = app.textFields["Title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        type("Zebra Test", into: title)
        app.buttons["Save"].tap()

        let newRow = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS 'Zebra Test'")).firstMatch
        XCTAssertTrue(newRow.waitForExistence(timeout: 5), "The new book should appear in the list")
    }

    /// Chapter 5 and 10: the stepper on the detail page changes the pages read.
    @MainActor
    func testStepperOnTheDetailPageChangesPagesRead() {
        let app = launch()
        app.staticTexts["A Short Guide to Patience"].tap()

        XCTAssertTrue(app.staticTexts["Pages read: 0"].waitForExistence(timeout: 5))
        app.steppers.firstMatch.buttons["Increment"].tap()
        XCTAssertTrue(app.staticTexts["Pages read: 10"].waitForExistence(timeout: 5))
    }

    /// Chapter 11: the Stats tab opens and shows the total of pages read by the sample books (0 + 45 + 210 + 120).
    @MainActor
    func testStatsTabShowsTotalPagesRead() {
        let app = launch()
        app.buttons["Stats"].tap()
        // The row may be exposed as one element ("Pages read, 375"), so match on the text anywhere.
        let total = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS '375' OR value CONTAINS '375'")).firstMatch
        if !total.waitForExistence(timeout: 5) {
            print("STATS HIERARCHY:\n" + app.debugDescription)   // shows what the screen really exposes
        }
        XCTAssertTrue(total.exists)
    }
}

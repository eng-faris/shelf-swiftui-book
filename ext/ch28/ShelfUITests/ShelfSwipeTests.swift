import XCTest

/// Step 28: swipe actions on list rows. A screenshot cannot show a swipe, so we test it.
final class ShelfSwipeTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "1", "-layout", "list"]
        app.launch()
        XCTAssertTrue(row("Maps of Nowhere", in: app).waitForExistence(timeout: 15))
        return app
    }

    @MainActor
    private func row(_ title: String, in app: XCUIApplication) -> XCUIElement {
        app.staticTexts[title]
    }

    /// Swipes a row and waits for the action button. With allowsFullSwipe set to false in the app,
    /// a swipe only reveals the button, so the test can find it. We try up to three times.
    @MainActor
    private func reveal(button name: String, on title: String, leftToRight: Bool, in app: XCUIApplication) -> XCUIElement {
        let button = app.buttons[name]
        for attempt in 1...3 {
            let target = row(title, in: app)
            // A slow Mac can still be settling the list. Swiping before the row can be hit is what made this test flaky.
            _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "isHittable == true"), object: target)], timeout: 10)
            if leftToRight { target.swipeRight() } else { target.swipeLeft() }
            if button.waitForExistence(timeout: 8) { return button }
            print("ATTEMPT \(attempt): '\(name)' not found")
        }
        print("HIERARCHY:\n" + app.debugDescription)
        return button
    }

    @MainActor
    func testSwipingLeftAndTappingDeleteRemovesTheBook() {
        let app = launch()
        let delete = reveal(button: "Delete", on: "Maps of Nowhere", leftToRight: false, in: app)
        XCTAssertTrue(delete.exists, "Delete should appear after swiping left")
        delete.tap()
        let gone = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false"), object: row("Maps of Nowhere", in: app))
        XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: 8), .completed)
    }

    @MainActor
    func testSwipingRightAddsTenPages() {
        let app = launch()
        let add = reveal(button: "Add 10 pages", on: "A Short Guide to Patience", leftToRight: true, in: app)
        XCTAssertTrue(add.exists, "Add 10 pages should appear after swiping right")
        add.tap()
        // 375 pages were read in the sample data; one swipe adds 10.
        app.buttons["Stats"].tap()
        let total = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS '385' OR value CONTAINS '385'")).firstMatch
        XCTAssertTrue(total.waitForExistence(timeout: 8))
    }
}

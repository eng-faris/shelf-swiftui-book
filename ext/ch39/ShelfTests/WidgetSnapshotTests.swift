import Foundation
import Testing
@testable import Shelf

/// Step 39: what the app hands to the widget. No widget, no App Group, and no screen are needed.
@MainActor
struct WidgetSnapshotTests {
    /// A store that lives in its own temporary UserDefaults suite.
    private func makeStore() -> (SharedStore, cleanup: () -> Void) {
        let name = "test.shelf.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        return (SharedStore(defaults: defaults), { defaults.removePersistentDomain(forName: name) })
    }

    @Test func onlyBooksBeingReadAreIncludedMostAdvancedFirst() {
        let books = [
            Book(title: "Unread", author: "A", pageCount: 100),
            Book(title: "Done", author: "B", pageCount: 100, pagesRead: 100),
            Book(title: "Half", author: "C", pageCount: 100, pagesRead: 50),
            Book(title: "Start", author: "D", pageCount: 100, pagesRead: 10)
        ]
        let snapshot = WidgetSnapshot.make(from: books)
        #expect(snapshot.reading.map(\.title) == ["Half", "Start"])
        #expect(snapshot.totalPagesRead == 160)
    }

    @Test func atMostThreeBooksAreIncluded() {
        let books = (1...5).map { Book(title: "Book \($0)", author: "A", pageCount: 100, pagesRead: $0 * 10) }
        let snapshot = WidgetSnapshot.make(from: books)
        #expect(snapshot.reading.map(\.title) == ["Book 5", "Book 4", "Book 3"])
    }

    @Test func equalProgressIsOrderedByTitle() {
        let books = [
            Book(title: "B", author: "A", pageCount: 100, pagesRead: 50),
            Book(title: "A", author: "A", pageCount: 100, pagesRead: 50)
        ]
        #expect(WidgetSnapshot.make(from: books).reading.map(\.title) == ["A", "B"])
    }

    @Test func theSampleBooksMatchTheDocumentedSample() {
        let snapshot = WidgetSnapshot.make(from: Book.makeSamples())
        #expect(snapshot == WidgetSnapshot.sample)
    }

    @Test func aSnapshotSurvivesTheStore() throws {
        let (store, cleanup) = makeStore()
        defer { cleanup() }
        try store.save(.sample)
        #expect(store.load() == .sample)
    }

    @Test func anEmptyStoreGivesNil() {
        let (store, cleanup) = makeStore()
        defer { cleanup() }
        #expect(store.load() == nil)
    }

    @Test func unreadableDataGivesNil() {
        let name = "test.shelf.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(Data("not json".utf8), forKey: "widgetSnapshot")
        #expect(SharedStore(defaults: defaults).load() == nil)
    }
}

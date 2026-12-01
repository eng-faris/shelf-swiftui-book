import Testing
import SwiftData
@testable import Shelf

@MainActor
struct BookTests {
    @Test func progressIsFractionOfPagesRead() {
        let book = Book(title: "T", author: "A", pageCount: 200, pagesRead: 50)
        #expect(book.progress == 0.25)
    }

    @Test func progressNeverExceedsOne() {
        let book = Book(title: "T", author: "A", pageCount: 100, pagesRead: 250)
        #expect(book.progress == 1)
    }

    @Test func progressIsZeroWhenPageCountIsZero() {
        let book = Book(title: "T", author: "A", pageCount: 0, pagesRead: 10)
        #expect(book.progress == 0)
    }

    @Test(arguments: [
        (0, 100, ReadingStatus.unread),
        (40, 100, ReadingStatus.reading),
        (100, 100, ReadingStatus.finished)
    ])
    func statusFollowsPagesRead(read: Int, total: Int, expected: ReadingStatus) {
        let book = Book(title: "T", author: "A", pageCount: total, pagesRead: read)
        #expect(book.status == expected)
    }

    @Test func seedingInsertsSamplesOnlyOnce() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Book.self, configurations: config)
        let context = container.mainContext

        SampleData.seedIfNeeded(in: context)
        SampleData.seedIfNeeded(in: context)

        let count = try context.fetchCount(FetchDescriptor<Book>())
        #expect(count == Book.makeSamples().count)
    }
}

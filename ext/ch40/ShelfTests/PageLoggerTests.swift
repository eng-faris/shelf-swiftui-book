import Foundation
import SwiftData
import Testing
@testable import Shelf

/// Step 40: the logic behind the App Intents, on an in-memory store. No Shortcuts, no Siri, no screen.
@MainActor
struct PageLoggerTests {
    /// Keep the container alive for as long as the context is used (Chapter 30).
    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: Book.self, ReadingSession.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    @Test func pagesGoToTheMostAdvancedBookBeingRead() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let half = Book(title: "Half", author: "A", pageCount: 100, pagesRead: 50)
        let start = Book(title: "Start", author: "B", pageCount: 100, pagesRead: 10)
        context.insert(half)
        context.insert(start)

        let result = try PageLogger.logPages(10, in: context)

        #expect(result == LogResult(title: "Half", added: 10, finished: false, percent: 60))
        #expect(half.pagesRead == 60)
        #expect(start.pagesRead == 10)
        #expect(half.sessions.map(\.pages) == [10])
    }

    @Test func aSessionNeverGoesPastTheLastPage() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let book = Book(title: "Almost", author: "A", pageCount: 100, pagesRead: 95)
        context.insert(book)

        let result = try PageLogger.logPages(10, in: context)

        #expect(result.added == 5)
        #expect(result.finished)
        #expect(book.pagesRead == 100)
        #expect(book.sessions.map(\.pages) == [5])
    }

    @Test func withNoBookInProgressNothingIsLogged() throws {
        let container = try makeContainer()
        let context = container.mainContext
        context.insert(Book(title: "Unread", author: "A", pageCount: 100))
        context.insert(Book(title: "Done", author: "B", pageCount: 100, pagesRead: 100))

        #expect(throws: LogPagesError.noBookInProgress) {
            try PageLogger.logPages(10, in: context)
        }
        #expect(try context.fetchCount(FetchDescriptor<ReadingSession>()) == 0)
    }

    @Test(arguments: [0, -5, 1001])
    func pagesOutsideTheAllowedRangeAreRefused(pages: Int) throws {
        let container = try makeContainer()
        let context = container.mainContext
        let book = Book(title: "Half", author: "A", pageCount: 100, pagesRead: 50)
        context.insert(book)

        #expect(throws: LogPagesError.invalidPages) {
            try PageLogger.logPages(pages, in: context)
        }
        #expect(book.pagesRead == 50)
    }

    @Test func theCurrentBookIsTheMostAdvancedOneBeingRead() throws {
        let container = try makeContainer()
        let context = container.mainContext
        Book.makeSamples().forEach { context.insert($0) }

        let book = try PageLogger.currentBook(in: context)

        #expect(book?.title == "The Quiet Garden")
        #expect(book.map(PageLogger.percent(of:)) == 38)
    }
}

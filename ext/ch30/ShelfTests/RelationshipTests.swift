import Testing
import SwiftData
import Foundation
@testable import Shelf

/// Chapter 30: the relationship between a book and its reading sessions.
@MainActor
struct RelationshipTests {
    // The container must stay alive as long as its context is used.
    // If only the context is returned, the container is released and SwiftData stops the program.
    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: Book.self, ReadingSession.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    @Test func settingOneSideFillsInTheOtherSide() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let book = Book(title: "T", author: "A", pageCount: 100)
        context.insert(book)
        let session = ReadingSession(date: .now, pages: 10)
        context.insert(session)
        session.book = book
        #expect(book.sessions.count == 1)
        #expect(book.sessions.first?.pages == 10)
    }

    @Test func deletingABookDeletesItsSessions() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let book = Book(title: "T", author: "A", pageCount: 100)
        context.insert(book)
        for pages in [10, 20] {
            let session = ReadingSession(date: .now, pages: pages)
            context.insert(session)
            session.book = book
        }
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<ReadingSession>()) == 2)

        context.delete(book)
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<Book>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<ReadingSession>()) == 0)
    }

    @Test func seedingCreatesBooksAndSessions() throws {
        let container = try makeContainer()
        let context = container.mainContext
        SampleData.seedIfNeeded(in: context)
        #expect(try context.fetchCount(FetchDescriptor<Book>()) == 4)
        #expect(try context.fetchCount(FetchDescriptor<ReadingSession>()) == 6)
        // The sessions of each sample book add up to its pages read.
        let books = try context.fetch(FetchDescriptor<Book>())
        for book in books where !book.sessions.isEmpty {
            #expect(book.sessions.reduce(0) { $0 + $1.pages } == book.pagesRead, "\(book.title)")
        }
    }
}

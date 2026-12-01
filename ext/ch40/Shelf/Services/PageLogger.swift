import Foundation
import SwiftData

/// What went wrong when logging pages. Each case has a message the reader can understand.
/// `CustomLocalizedStringResourceConvertible` is what lets Shortcuts and Siri show the message.
nonisolated enum LogPagesError: Error, Equatable, CustomLocalizedStringResourceConvertible {
    case invalidPages
    case noBookInProgress

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .invalidPages: "Enter a number of pages from 1 to 1000."
        case .noBookInProgress: "You have no book in progress. Start one in Shelf first."
        }
    }
}

/// What happened, so the caller can say it in words.
struct LogResult: Equatable {
    var title: String
    var added: Int
    var finished: Bool
    var percent: Int
}

/// The logic behind the App Intents. It has no screen and no Shortcuts types, so unit tests can use it.
enum PageLogger {
    static let allowedPages = 1...1000

    /// The book being read that is furthest along (ties are ordered by title).
    static func currentBook(in context: ModelContext) throws -> Book? {
        try context.fetch(FetchDescriptor<Book>())
            .filter { $0.status == .reading }
            .sorted { a, b in a.progress == b.progress ? a.title < b.title : a.progress > b.progress }
            .first
    }

    /// Adds a reading session to the current book and moves its progress forward.
    /// A session never goes past the last page: asking for 10 pages with 5 left logs 5.
    @discardableResult
    static func logPages(_ pages: Int, in context: ModelContext, date: Date = .now) throws -> LogResult {
        guard allowedPages.contains(pages) else { throw LogPagesError.invalidPages }
        guard let book = try currentBook(in: context) else { throw LogPagesError.noBookInProgress }

        let added = min(pages, book.pageCount - book.pagesRead)
        let session = ReadingSession(date: date, pages: added)
        context.insert(session)
        session.book = book
        book.pagesRead += added
        try context.save()
        return LogResult(title: book.title, added: added, finished: book.status == .finished, percent: percent(of: book))
    }

    static func percent(of book: Book) -> Int {
        Int((book.progress * 100).rounded())
    }
}

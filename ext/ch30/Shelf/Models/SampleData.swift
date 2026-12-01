import Foundation
import SwiftData

/// Inserts the invented sample books once, into an empty store, with a few invented reading sessions.
enum SampleData {
    static func seedIfNeeded(in context: ModelContext) {
        let stored = (try? context.fetchCount(FetchDescriptor<Book>())) ?? 0
        guard stored == 0 else { return }
        let books = Book.makeSamples()
        for book in books {
            context.insert(book)
        }
        // Fixed dates (not "today") so that screenshots and tests are the same on every run.
        func day(_ number: Int) -> Date {
            DateComponents(calendar: Calendar(identifier: .gregorian), year: 2026, month: 11, day: number, hour: 12).date!
        }
        let log: [(title: String, day: Int, pages: Int)] = [
            ("Notes on Small Systems", 20, 100), ("Notes on Small Systems", 21, 110),
            ("The Quiet Garden", 22, 40), ("The Quiet Garden", 24, 50), ("The Quiet Garden", 27, 30),
            ("Maps of Nowhere", 24, 45)
        ]
        for entry in log {
            guard let book = books.first(where: { $0.title == entry.title }) else { continue }
            let session = ReadingSession(date: day(entry.day), pages: entry.pages)
            context.insert(session)
            session.book = book   // setting one side fills in the other side as well
        }
    }
}

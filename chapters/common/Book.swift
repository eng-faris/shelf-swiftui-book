import Foundation

/// Where a book stands in the reader's progress.
enum ReadingStatus: String, CaseIterable {
    case reading, unread, finished

    var title: String {
        switch self {
        case .reading: "Reading"
        case .unread: "Unread"
        case .finished: "Finished"
        }
    }
}

/// A book on the reader's shelf.
struct Book: Identifiable, Hashable {
    let id: UUID
    var title: String
    var author: String
    var pageCount: Int
    var pagesRead: Int

    init(id: UUID = UUID(), title: String, author: String, pageCount: Int, pagesRead: Int = 0) {
        self.id = id
        self.title = title
        self.author = author
        self.pageCount = pageCount
        self.pagesRead = pagesRead
    }

    /// Reading progress from 0.0 to 1.0.
    var progress: Double {
        guard pageCount > 0 else { return 0 }
        return min(Double(pagesRead) / Double(pageCount), 1)
    }

    var status: ReadingStatus {
        if pagesRead == 0 { return .unread }
        if pagesRead >= pageCount { return .finished }
        return .reading
    }
}

extension Book {
    /// Invented sample data used for previews and the first chapters.
    static let samples: [Book] = [
        Book(title: "The Quiet Garden", author: "A. Example", pageCount: 320, pagesRead: 120),
        Book(title: "Notes on Small Systems", author: "B. Sample", pageCount: 210, pagesRead: 210),
        Book(title: "A Short Guide to Patience", author: "C. Demo", pageCount: 150),
        Book(title: "Maps of Nowhere", author: "D. Placeholder", pageCount: 480, pagesRead: 45)
    ]
}

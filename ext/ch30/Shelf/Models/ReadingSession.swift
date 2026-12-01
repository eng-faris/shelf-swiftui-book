import Foundation
import SwiftData

/// One sitting with a book: when it happened and how many pages were read.
@Model
final class ReadingSession {
    var date: Date
    var pages: Int
    // The other end of the relationship. It is optional because a session can exist for a moment before it is attached.
    var book: Book?

    init(date: Date, pages: Int) {
        self.date = date
        self.pages = pages
    }
}

import Foundation
import Observation

/// Shared model for the whole app, observed by every view that reads it.
@Observable
final class Library {
    var books: [Book] = Book.samples

    var finishedCount: Int {
        books.filter { $0.status == .finished }.count
    }

    func markFinished(_ id: Book.ID) {
        guard let index = books.firstIndex(where: { $0.id == id }) else { return }
        books[index].pagesRead = books[index].pageCount
    }
}

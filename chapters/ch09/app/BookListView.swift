import SwiftUI
import SwiftData

/// A list whose query is rebuilt from its inputs, as in Apple's
/// filtering-and-sorting sample.
struct BookListView: View {
    @Query private var books: [Book]

    init(searchText: String) {
        let predicate = #Predicate<Book> { book in
            searchText.isEmpty || book.title.contains(searchText)
        }
        _books = Query(
            filter: predicate,
            sort: [SortDescriptor(\Book.pagesRead, order: .reverse)]
        )
    }

    var body: some View {
        List {
            Section("Matches: \(books.count)") {
                ForEach(books) { book in
                    BookRowView(book: book)
                }
            }
        }
    }
}

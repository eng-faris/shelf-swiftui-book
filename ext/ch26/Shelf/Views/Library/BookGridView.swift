import SwiftUI

/// The library as a grid of covers. LazyVGrid creates cells only when they scroll into view.
struct BookGridView: View {
    let books: [Book]
    // As many columns as fit, each at least 150 points wide.
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(books) { book in
                    NavigationLink(value: book) {
                        BookCoverView(book: book)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
    }
}

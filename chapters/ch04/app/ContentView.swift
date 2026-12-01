import SwiftUI

struct ContentView: View {
    private let books = Book.samples

    var body: some View {
        List {
            ForEach(ReadingStatus.allCases, id: \.self) { status in
                let section = books.filter { $0.status == status }
                if !section.isEmpty {
                    Section(status.title) {
                        ForEach(section) { book in
                            BookRowView(book: book)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

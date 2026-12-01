import SwiftUI
import SwiftData

/// Loads books from the service and lets the reader add them to the shelf.
struct DiscoverView: View {
    @Environment(\.bookService) private var service
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var books: [Book]
    @State private var model = DiscoverModel()

    var body: some View {
        Group {
            switch model.state {
            case .idle, .loading:
                ProgressView("Loading books…")
            case .loaded(let items):
                List(items, id: \.title) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.title)
                            Text(item.author).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if isOnShelf(item) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                                .accessibilityLabel("On your shelf")
                        } else {
                            Button("Add") { add(item) }
                                .buttonStyle(.bordered)
                                .accessibilityLabel("Add \(item.title)")
                        }
                    }
                }
            case .failed(let message):
                ContentUnavailableView {
                    Label("Couldn't load books", systemImage: "wifi.slash")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try again") {
                        Task { await model.load(using: service) }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle("Discover")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
        // .task starts when the screen appears and is cancelled when it disappears.
        .task { await model.load(using: service) }
    }

    private func isOnShelf(_ item: BookDTO) -> Bool {
        books.contains { $0.title == item.title }
    }

    private func add(_ item: BookDTO) {
        modelContext.insert(item.makeBook())
    }
}

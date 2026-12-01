import SwiftUI
import SwiftData

struct BookDetailView: View {
    @Bindable var book: Book
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Form {
            Section("Book") {
                LabeledContent("Author", value: book.author)
                LabeledContent("Pages", value: "\(book.pageCount)")
            }
            Section("Progress") {
                ProgressView(value: book.progress)
                    .tint(book.status.tint)
                PageScrubber(book: book)
                Stepper("Pages read: \(book.pagesRead)", value: $book.pagesRead, in: 0...book.pageCount, step: 10)
                HStack {
                    Text("Status")
                    Spacer()
                    StatusBadge(status: book.status)
                }
            }
            Section("Reading log") {
                if book.sessions.isEmpty {
                    Text("No sessions yet.").foregroundStyle(.secondary)
                }
                // Newest first. The relationship gives us the sessions in no particular order, so we sort.
                ForEach(book.sessions.sorted { $0.date > $1.date }) { session in
                    LabeledContent(
                        session.date.formatted(date: .abbreviated, time: .omitted),
                        value: "\(session.pages) pages"
                    )
                }
                Button("Log 10 pages", systemImage: "plus.circle") {
                    logSession(pages: 10)
                }
                .disabled(book.status == .finished)
            }
            Section {
                Button("Mark as finished", systemImage: "checkmark.circle") {
                    // With Reduce Motion on, the change is applied without animation.
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) {
                        book.pagesRead = book.pageCount
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(book.status == .finished)
            }
            .listRowBackground(Color.clear)
        }
        // Animates the progress bar whenever pagesRead changes (Stepper included).
        .animation(reduceMotion ? nil : .default, value: book.pagesRead)
        .sensoryFeedback(.success, trigger: book.status == .finished)
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Screenshot helper: "-demoFinish 1" jumps straight to the finished state.
            if UserDefaults.standard.bool(forKey: "demoFinish") {
                book.pagesRead = book.pageCount
            }
        }
    }

    /// Adds a session to the book and moves the progress forward by the same number of pages.
    private func logSession(pages: Int) {
        let session = ReadingSession(date: .now, pages: pages)
        modelContext.insert(session)
        session.book = book
        book.pagesRead = min(book.pagesRead + pages, book.pageCount)
    }
}

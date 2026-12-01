import SwiftUI
import SwiftData

struct StatsView: View {
    @Query private var books: [Book]

    var body: some View {
        NavigationStack {
            List {
                Section("Books by status") {
                    ForEach(ReadingStatus.allCases, id: \.self) { status in
                        LabeledContent(status.title, value: "\(books.filter { $0.status == status }.count)")
                    }
                }
                Section("Totals") {
                    LabeledContent("Pages read", value: "\(books.reduce(0) { $0 + $1.pagesRead })")
                }
            }
            .navigationTitle("Stats")
        }
    }
}

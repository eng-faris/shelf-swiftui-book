import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \Book.title) private var books: [Book]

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
                Section("Progress by book") {
                    // One bar per book; the bar's length is the share of pages read.
                    Chart(books) { book in
                        BarMark(
                            x: .value("Percent read", book.progress * 100),
                            y: .value("Book", book.title)
                        )
                        .foregroundStyle(by: .value("Status", book.status.title))
                    }
                    .chartForegroundStyleScale([
                        "Unread": Color.gray, "Reading": Color.blue, "Finished": Color.green
                    ])
                    .chartYAxis {
                        // preset .extended puts the labels outside the plot, so they never cover a bar
                        AxisMarks(preset: .extended, position: .leading)
                    }
                    .chartXScale(domain: 0...100)
                    .chartXAxisLabel("Percent read")
                    .frame(height: 220)
                    // A chart is a picture. This text gives VoiceOver the same facts.
                    .accessibilityLabel("Progress by book")
                    .accessibilityValue(books.map { "\($0.title): \(Int($0.progress * 100)) percent" }.joined(separator: ". "))
                }
            }
            .navigationTitle("Stats")
        }
    }
}

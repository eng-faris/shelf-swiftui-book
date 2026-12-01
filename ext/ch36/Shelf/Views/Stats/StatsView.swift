import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \Book.title) private var books: [Book]
    @Query private var sessions: [ReadingSession]
    @AppStorage(Goal.storageKey) private var dailyGoal = Goal.defaultPages

    /// One value per calendar day: the pages read on that day, over all books.
    private struct DayTotal: Identifiable {
        let day: Date
        let pages: Int
        var id: Date { day }
    }

    private var pagesPerDay: [DayTotal] {
        Dictionary(grouping: sessions) { Calendar.current.startOfDay(for: $0.date) }
            .map { DayTotal(day: $0.key, pages: $0.value.reduce(0) { $0 + $1.pages }) }
            .sorted { $0.day < $1.day }
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            List {
                Section("Books by status") {
                    ForEach(ReadingStatus.allCases, id: \.self) { status in
                        LabeledContent(status.title) { Text(books.filter { $0.status == status }.count, format: .number) }
                    }
                }
                Section("Totals") {
                    LabeledContent("Pages read") { Text(books.reduce(0) { $0 + $1.pagesRead }, format: .number) }
                    LabeledContent("Days goal met") {
                        Text(Goal.daysMet(pagesPerDay: pagesPerDay.map(\.pages), goal: dailyGoal), format: .number)
                    }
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
                        ReadingStatus.unread.title: Color.gray,
                        ReadingStatus.reading.title: Color.blue,
                        ReadingStatus.finished.title: Color.green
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
                    .accessibilityValue(books.map { String(localized: "\($0.title): \(Int($0.progress * 100)) percent") }.joined(separator: ". "))
                }
                Section("Pages per day") {
                    Chart {
                        ForEach(pagesPerDay) { item in
                            BarMark(
                                x: .value("Day", item.day, unit: .day),
                                y: .value("Pages", item.pages)
                            )
                        }
                        // The goal is a dashed line with a text label, so it never depends on color alone.
                        RuleMark(y: .value("Goal", dailyGoal))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                            .foregroundStyle(.orange)
                            .annotation(position: .top, alignment: .trailing) {
                                Text("Goal").font(.caption2).foregroundStyle(.orange)
                            }
                    }
                    .frame(height: 180)
                    .accessibilityLabel("Pages per day")
                    .accessibilityValue(pagesPerDay.map {
                        "\($0.day.formatted(date: .abbreviated, time: .omitted)): \(pagesText($0.pages))"
                    }.joined(separator: ". "))
                    .id("pagesPerDay")
                }
            }
            // The launch argument "-demoScroll bottom" scrolls to the last chart (used for screenshots).
            .task {
                if UserDefaults.standard.string(forKey: "demoScroll") == "bottom" {
                    try? await Task.sleep(for: .milliseconds(500))
                    proxy.scrollTo("pagesPerDay", anchor: .center)
                }
            }
            }
            .navigationTitle("Stats")
        }
    }
}

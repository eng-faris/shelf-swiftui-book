import SwiftUI
import WidgetKit

/// One moment in the widget's timeline. The date tells WidgetKit when the entry is valid.
struct ShelfEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

/// Tells WidgetKit what to show and when to ask again.
struct ShelfProvider: TimelineProvider {
    /// Shown while the widget loads, and in redacted form.
    func placeholder(in context: Context) -> ShelfEntry {
        ShelfEntry(date: .now, snapshot: .sample)
    }

    /// A single entry for the widget gallery, where speed matters more than real data.
    func getSnapshot(in context: Context, completion: @escaping (ShelfEntry) -> Void) {
        let snapshot = context.isPreview ? WidgetSnapshot.sample : (SharedStore.shared.load() ?? .empty)
        completion(ShelfEntry(date: .now, snapshot: snapshot))
    }

    /// The real data. The app also reloads the timeline whenever a book changes, so this
    /// "refresh in one hour" is only a safety net.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ShelfEntry>) -> Void) {
        let entry = ShelfEntry(date: .now, snapshot: SharedStore.shared.load() ?? .empty)
        let next = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct ShelfWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ShelfEntry

    var body: some View {
        if entry.snapshot.reading.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Label("Reading now", systemImage: "books.vertical")
                    .font(.caption.bold())
                    .foregroundStyle(.tint)
                Spacer()
                Text("No book in progress")
                    .font(.headline)
                Text("Open Shelf to start one.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Label("Reading now", systemImage: "books.vertical")
                    .font(.caption.bold())
                    .foregroundStyle(.tint)
                ForEach(lines) { line in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(line.title)
                            .font(.subheadline.bold())
                            .lineLimit(1)
                        ProgressView(value: line.progress)
                        Text(line.progress, format: .percent.precision(.fractionLength(0)))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    // VoiceOver reads each book as one sentence.
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(line.title)
                    .accessibilityValue(line.progress.formatted(.percent.precision(.fractionLength(0))))
                }
                Spacer(minLength: 0)
                HStack(spacing: 4) {
                    Text("Pages read")
                    Text(entry.snapshot.totalPagesRead, format: .number)
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The small widget has room for one book, the medium widget for up to three.
    private var lines: [WidgetSnapshot.Line] {
        let all = entry.snapshot.reading
        return family == .systemSmall ? Array(all.prefix(1)) : Array(all.prefix(3))
    }
}

@main
struct ShelfWidget: Widget {
    let kind = "ShelfWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ShelfProvider()) { entry in
            ShelfWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Reading progress")
        .description("Shows the books you are reading.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview("Small", as: .systemSmall) {
    ShelfWidget()
} timeline: {
    ShelfEntry(date: .now, snapshot: .sample)
    ShelfEntry(date: .now, snapshot: .empty)
}

#Preview("Medium", as: .systemMedium) {
    ShelfWidget()
} timeline: {
    ShelfEntry(date: .now, snapshot: .sample)
}

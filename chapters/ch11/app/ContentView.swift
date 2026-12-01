import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    // The launch argument "-demoTab stats" selects the Stats tab (used for screenshots).
    @State private var selection = UserDefaults.standard.string(forKey: "demoTab") ?? "shelf"

    var body: some View {
        TabView(selection: $selection) {
            LibraryView()
                .tabItem { Label("Shelf", systemImage: "books.vertical") }
                .tag("shelf")
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar") }
                .tag("stats")
        }
        .task { seedIfNeeded() }
    }

    private func seedIfNeeded() {
        let stored = (try? modelContext.fetchCount(FetchDescriptor<Book>())) ?? 0
        guard stored == 0 else { return }
        for book in Book.makeSamples() { modelContext.insert(book) }
    }
}

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    // The launch argument "-demoTab stats" selects the Stats tab (used for screenshots).
    @State private var selection = UserDefaults.standard.string(forKey: "demoTab") ?? "shelf"
    // "system", "light" or "dark". The Settings tab changes it. The launch argument "-appearance dark" sets it too.
    @AppStorage("appearance") private var appearance = "system"

    private var colorScheme: ColorScheme? {
        switch appearance {
        case "light": .light
        case "dark": .dark
        default: nil   // nil means: follow the system
        }
    }

    var body: some View {
        TabView(selection: $selection) {
            LibraryView()
                .tabItem { Label("Shelf", systemImage: "books.vertical") }
                .tag("shelf")
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar") }
                .tag("stats")
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag("settings")
        }
        // Every cover below this point now uses a corner radius of 20.
        .environment(\.coverCornerRadius, 20)
        .preferredColorScheme(colorScheme)
        .task { SampleData.seedIfNeeded(in: modelContext) }
    }
}

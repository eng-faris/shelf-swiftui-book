import SwiftUI
import SwiftData

/// The one place that opens the store. The app and the App Intents both use this container,
/// so a page logged from Shortcuts and a page logged on screen go to the same data.
enum AppContainer {
    static let shared: ModelContainer = {
        // UI tests launch the app with "-uiTesting 1" so every run starts from an empty, in-memory store.
        let inMemory = UserDefaults.standard.bool(forKey: "uiTesting")
        do {
            return try ModelContainer(
                for: Book.self, ReadingSession.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory)
            )
        } catch {
            fatalError("Could not open the Shelf store: \(error)")
        }
    }()
}

@main
struct ShelfApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(AppContainer.shared)
    }
}

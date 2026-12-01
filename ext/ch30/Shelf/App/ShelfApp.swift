import SwiftUI
import SwiftData

@main
struct ShelfApp: App {
    // UI tests launch the app with "-uiTesting 1" so every run starts from an empty, in-memory store.
    private let inMemory = UserDefaults.standard.bool(forKey: "uiTesting")

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Book.self, ReadingSession.self], inMemory: inMemory)
    }
}

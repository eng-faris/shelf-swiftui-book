import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.title) private var books: [Book]
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("layout") private var layout = "list"
    @AppStorage(Goal.storageKey) private var dailyGoal = Goal.defaultPages
    @State private var isImporting = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $appearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                }
                Section("Library") {
                    Picker("Layout", selection: $layout) {
                        Text("List").tag("list")
                        Text("Grid").tag("grid")
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    Stepper(value: $dailyGoal, in: 10...200, step: 10) {
                        Text("Daily goal: \(dailyGoal)")
                    }
                } header: {
                    Text("Goal")
                } footer: {
                    Text("Pages to read each day. The Stats tab shows it as a dashed line.")
                }
                Section {
                    ShareLink(
                        item: BackupDocument(file: BackupService.makeBackup(from: books)),
                        preview: SharePreview("Shelf backup")
                    ) {
                        Label("Export books", systemImage: "square.and.arrow.up")
                    }
                    Button("Import books", systemImage: "square.and.arrow.down") {
                        isImporting = true
                    }
                } header: {
                    Text("Backup")
                } footer: {
                    Text("Importing skips books that are already on your shelf (same title and author).")
                }
            }
            .navigationTitle("Settings")
            .fileImporter(isPresented: $isImporting, allowedContentTypes: [.json]) { result in
                handle(result)
            }
            .alert("Import", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK") {}
            } message: {
                Text(message ?? "")
            }
        }
    }

    private func handle(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            // A file chosen in the Files app belongs to another app. We must ask for access while we read it.
            let hasAccess = url.startAccessingSecurityScopedResource()
            defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
            let file = try BackupService.decode(try Data(contentsOf: url))
            let added = BackupService.restore(file, into: modelContext, existing: books)
            message = String(localized: "Added \(added) books")
        } catch {
            message = error.localizedDescription
        }
    }
}

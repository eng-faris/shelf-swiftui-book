import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Book.title) private var books: [Book]
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("layout") private var layout = "list"
    @AppStorage(Goal.storageKey) private var dailyGoal = Goal.defaultPages
    @AppStorage("reminderOn") private var reminderOn = false
    @AppStorage("reminderMinutes") private var reminderMinutes = Reminder.defaultMinutes
    @State private var reminderDenied = false
    private let reminders = ReminderController(center: ReminderCenters.fromLaunchArguments())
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
                    Toggle("Daily reminder", isOn: $reminderOn)
                    if reminderOn {
                        DatePicker("Time", selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text("Reminder")
                } footer: {
                    if reminderDenied {
                        Text("Notifications are turned off for Shelf. Turn them on in the Settings app.")
                    } else {
                        Text("A notification at this time every day. Shelf asks for permission the first time.")
                    }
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
            .task {
                // For screenshots: "-demoReminderEnable 1" turns the reminder on at launch, which shows the system permission alert.
                if UserDefaults.standard.bool(forKey: "demoReminderEnable") { reminderOn = true }
            }
            .onChange(of: reminderOn) { _, isOn in
                Task { await applyReminder(isOn) }
            }
            .onChange(of: reminderMinutes) { _, _ in
                if reminderOn { Task { await applyReminder(true) } }
            }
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

    /// The time picker works with a Date, but we store minutes after midnight.
    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                let time = Reminder.hourAndMinute(fromMinutes: reminderMinutes)
                return Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: .now) ?? .now
            },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderMinutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            }
        )
    }

    private func applyReminder(_ isOn: Bool) async {
        if isOn {
            let result = await reminders.enable(minutes: reminderMinutes)
            reminderDenied = (result == .denied)
            if result == .denied { reminderOn = false }
        } else {
            await reminders.disable()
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

import Foundation
import UserNotifications

/// Pure helpers for the daily reminder. The time is stored as minutes after midnight, so it fits in @AppStorage.
enum Reminder {
    /// 20:00
    static let defaultMinutes = 20 * 60

    /// Turns minutes after midnight into an hour and a minute. Values outside a day are clamped to 00:00 or 23:59.
    nonisolated static func hourAndMinute(fromMinutes minutes: Int) -> (hour: Int, minute: Int) {
        let clamped = min(max(minutes, 0), 24 * 60 - 1)
        return (clamped / 60, clamped % 60)
    }
}

/// What the reminder feature needs from the system. The real one talks to UNUserNotificationCenter.
/// Tests use a fake, so no permission alert and no real notification is involved.
protocol ReminderCenter {
    func requestAuthorization() async throws -> Bool
    func schedule(hour: Int, minute: Int) async throws
    func cancel() async
}

struct SystemReminderCenter: ReminderCenter {
    static let identifier = "daily-reading-reminder"

    func requestAuthorization() async throws -> Bool {
        try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    func schedule(hour: Int, minute: Int) async throws {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Time to read")
        content.body = String(localized: "Open Shelf and log today's pages.")

        var time = DateComponents()
        time.hour = hour
        time.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)

        // The same identifier replaces the request that is already waiting, so changing the time never creates a second reminder.
        let request = UNNotificationRequest(identifier: Self.identifier, content: content, trigger: trigger)
        try await UNUserNotificationCenter.current().add(request)
    }

    func cancel() async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.identifier])
    }
}

enum ReminderResult: Equatable {
    case scheduled
    case denied
}

/// The decisions of the feature: ask for permission, then schedule. Any failure counts as "denied" for the reader.
struct ReminderController {
    let center: any ReminderCenter

    func enable(minutes: Int) async -> ReminderResult {
        let time = Reminder.hourAndMinute(fromMinutes: minutes)
        do {
            guard try await center.requestAuthorization() else { return .denied }
            try await center.schedule(hour: time.hour, minute: time.minute)
            return .scheduled
        } catch {
            return .denied
        }
    }

    func disable() async {
        await center.cancel()
    }
}

/// A stand-in that answers at once, without the system's permission alert.
/// The app uses it only when it is launched with "-fakeReminder grant" or "-fakeReminder deny", so that a UI test can check
/// how the screen reacts to each answer. It never schedules anything.
struct LaunchReminderCenter: ReminderCenter {
    let granted: Bool

    func requestAuthorization() async throws -> Bool { granted }
    func schedule(hour: Int, minute: Int) async throws {}
    func cancel() async {}
}

enum ReminderCenters {
    /// The real center, unless a launch argument asks for the stand-in.
    static func fromLaunchArguments() -> any ReminderCenter {
        switch UserDefaults.standard.string(forKey: "fakeReminder") {
        case "grant": LaunchReminderCenter(granted: true)
        case "deny": LaunchReminderCenter(granted: false)
        default: SystemReminderCenter()
        }
    }
}

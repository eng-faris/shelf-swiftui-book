import Testing
@testable import Shelf

/// Chapter 38: the reminder logic, tested with a fake notification center (no permission alert, no real notification).
final class FakeReminderCenter: ReminderCenter {
    var granted = true
    var failure: Error?
    var scheduled: [String] = []
    var cancelCount = 0

    func requestAuthorization() async throws -> Bool { granted }

    func schedule(hour: Int, minute: Int) async throws {
        if let failure { throw failure }
        scheduled.append("\(hour):\(minute)")
    }

    func cancel() async { cancelCount += 1 }
}

private struct SomeError: Error {}

struct ReminderTests {
    @Test func minutesBecomeHourAndMinute() {
        #expect(Reminder.hourAndMinute(fromMinutes: 1230) == (20, 30))
        #expect(Reminder.hourAndMinute(fromMinutes: 0) == (0, 0))
        #expect(Reminder.hourAndMinute(fromMinutes: Reminder.defaultMinutes) == (20, 0))
    }

    @Test func minutesOutsideADayAreClamped() {
        #expect(Reminder.hourAndMinute(fromMinutes: -5) == (0, 0))
        #expect(Reminder.hourAndMinute(fromMinutes: 5000) == (23, 59))
    }

    @Test func schedulesAfterPermissionIsGranted() async {
        let center = FakeReminderCenter()
        let result = await ReminderController(center: center).enable(minutes: 1230)
        #expect(result == .scheduled)
        #expect(center.scheduled == ["20:30"])
    }

    @Test func schedulesNothingWhenPermissionIsDenied() async {
        let center = FakeReminderCenter()
        center.granted = false
        let result = await ReminderController(center: center).enable(minutes: 1230)
        #expect(result == .denied)
        #expect(center.scheduled.isEmpty)
    }

    @Test func aFailureToScheduleCountsAsDenied() async {
        let center = FakeReminderCenter()
        center.failure = SomeError()
        let result = await ReminderController(center: center).enable(minutes: 600)
        #expect(result == .denied)
    }

    @Test func turningTheReminderOffCancelsIt() async {
        let center = FakeReminderCenter()
        await ReminderController(center: center).disable()
        #expect(center.cancelCount == 1)
    }
}

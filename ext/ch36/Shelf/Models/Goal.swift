import Foundation

/// The daily reading goal, kept in one place so that the Settings screen, the Stats chart, and the tests agree.
enum Goal {
    /// The key under which the goal is stored in UserDefaults (through @AppStorage).
    static let storageKey = "dailyGoal"
    static let defaultPages = 50

    /// How many days reached the goal. A day with exactly the goal counts.
    nonisolated static func daysMet(pagesPerDay: [Int], goal: Int) -> Int {
        pagesPerDay.filter { $0 >= goal }.count
    }
}

import Testing
@testable import Shelf

/// Chapter 36: counting the days that reached the daily goal.
struct GoalTests {
    // The pages per day of the sample data: 20 Nov 100, 21 Nov 110, 22 Nov 40, 24 Nov 95, 27 Nov 30.
    private let sample = [100, 110, 40, 95, 30]

    @Test func countsDaysAtOrAboveTheGoal() {
        #expect(Goal.daysMet(pagesPerDay: sample, goal: 50) == 3)
        #expect(Goal.daysMet(pagesPerDay: sample, goal: 100) == 2)   // exactly 100 counts
        #expect(Goal.daysMet(pagesPerDay: sample, goal: 200) == 0)
    }

    @Test func noReadingMeansNoDays() {
        #expect(Goal.daysMet(pagesPerDay: [], goal: 50) == 0)
    }

    @Test func theDefaultGoalIsFiftyPages() {
        #expect(Goal.defaultPages == 50)
    }
}

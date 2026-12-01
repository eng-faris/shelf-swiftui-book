// Solutions to the exercises of Chapter 24. Run with: swift ch24_solutions.swift
import Foundation

protocol Describable {
    var name: String { get }
    func describe() -> String
}
extension Describable {
    func describe() -> String { "This is \(name)." }
}

// Exercise 1: an enum can conform to a protocol too
enum ReadingStatus: String, CaseIterable, Describable {
    case reading, unread, finished
    var name: String { rawValue }
}
for status in ReadingStatus.allCases { print(status.describe()) }

// Exercise 2: a generic function
func smallest<T: Comparable>(_ values: [T]) -> T? { values.min() }
print(smallest([120, 45, 210]) ?? -1, smallest(["pear", "apple", "zebra"]) ?? "none")

// Exercise 3: a new error case
enum PagesError: Error, LocalizedError {
    case zeroTotal
    case negative(Int)
    var errorDescription: String? {
        switch self {
        case .zeroTotal: "A book must have at least one page."
        case .negative(let n): "Pages cannot be negative (\(n))."
        }
    }
}
func validate(read: Int, total: Int) throws -> Int {
    guard total > 0 else { throw PagesError.zeroTotal }
    guard read >= 0 else { throw PagesError.negative(read) }
    return min(read, total)
}
for (r, t) in [(10, 100), (5, 0)] {
    do { print("ok:", try validate(read: r, total: t)) }
    catch { print("error:", error.localizedDescription) }
}

// Exercise 4: a generic property wrapper
@propertyWrapper
struct Clamped<Value: Comparable> {
    private var value: Value
    let range: ClosedRange<Value>
    init(wrappedValue: Value, _ range: ClosedRange<Value>) {
        self.range = range
        self.value = min(max(wrappedValue, range.lowerBound), range.upperBound)
    }
    var wrappedValue: Value {
        get { value }
        set { value = min(max(newValue, range.lowerBound), range.upperBound) }
    }
}
struct Settings {
    @Clamped(0.5...2.0) var speed = 1.0
    @Clamped(1...5) var stars = 3
}
var settings = Settings()
settings.speed = 9.5
settings.stars = 0
print("speed:", settings.speed, "stars:", settings.stars)

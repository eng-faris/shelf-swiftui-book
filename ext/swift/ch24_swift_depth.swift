// Swift in depth: protocols, generics, errors, closures, property wrappers.
// Run with: swift ch24_swift_depth.swift

import Foundation

// 1. A protocol with a default implementation
protocol Describable {
    var name: String { get }
    func describe() -> String
}

extension Describable {
    func describe() -> String { "This is \(name)." }
}

struct Shelf: Describable { let name: String }
struct Reader: Describable {
    let name: String
    func describe() -> String { "Reader \(name) overrides the default." }
}

let items: [any Describable] = [Shelf(name: "the shelf"), Reader(name: "Sara")]
for item in items { print(item.describe()) }

// 2. Generics with constraints
func largest<T: Comparable>(_ values: [T]) -> T? {
    guard var best = values.first else { return nil }
    for v in values where v > best { best = v }
    return best
}
print(largest([120, 45, 210, 0]) ?? -1)
print(largest(["pear", "apple", "zebra"]) ?? "none")
print(largest([Int]()) as Int? as Any)

struct Stack<Element> {
    private var storage: [Element] = []
    mutating func push(_ e: Element) { storage.append(e) }
    mutating func pop() -> Element? { storage.popLast() }
    var count: Int { storage.count }
}
var stack = Stack<String>()
stack.push("a"); stack.push("b")
print(stack.pop() ?? "empty", stack.count)

// 3. Protocol with an associated type
protocol Repository {
    associatedtype Item
    mutating func add(_ item: Item)
    var all: [Item] { get }
}
struct MemoryRepository<Item>: Repository {
    private(set) var all: [Item] = []
    mutating func add(_ item: Item) { all.append(item) }
}
var repo = MemoryRepository<Int>()
repo.add(3); repo.add(5)
print("repository:", repo.all)

// 4. Errors
enum PagesError: Error, LocalizedError {
    case negative(Int)
    case tooMany(read: Int, total: Int)
    var errorDescription: String? {
        switch self {
        case .negative(let n): "Pages cannot be negative (\(n))."
        case .tooMany(let r, let t): "You read \(r) pages, but the book has \(t)."
        }
    }
}
func validate(read: Int, total: Int) throws -> Int {
    guard read >= 0 else { throw PagesError.negative(read) }
    guard read <= total else { throw PagesError.tooMany(read: read, total: total) }
    return read
}
for (r, t) in [(10, 100), (-5, 100), (120, 100)] {
    do {
        print("ok:", try validate(read: r, total: t))
    } catch {
        print("error:", error.localizedDescription)
    }
}
print("try? gives:", (try? validate(read: 500, total: 100)) as Int? as Any)

let result: Result<Int, PagesError> = Result { try validate(read: 5, total: 10) }.mapError { $0 as! PagesError }
print("result:", result)

// 5. Closures capture variables
func makeCounter() -> () -> Int {
    var n = 0
    return { n += 1; return n }
}
let a = makeCounter(), b = makeCounter()
print(a(), a(), a(), b())

// 6. A custom property wrapper
@propertyWrapper
struct Clamped {
    private var value: Int
    let range: ClosedRange<Int>
    init(wrappedValue: Int, _ range: ClosedRange<Int>) {
        self.range = range
        self.value = min(max(wrappedValue, range.lowerBound), range.upperBound)
    }
    var wrappedValue: Int {
        get { value }
        set { value = min(max(newValue, range.lowerBound), range.upperBound) }
    }
}
struct Rating {
    @Clamped(1...5) var stars = 3
}
var rating = Rating()
rating.stars = 9
print("stars:", rating.stars)
rating.stars = -2
print("stars:", rating.stars)

// 7. Enums with associated values and pattern matching
enum Event {
    case opened(title: String)
    case progressed(title: String, pages: Int)
    case finished(title: String)
}
let events: [Event] = [.opened(title: "A"), .progressed(title: "A", pages: 40), .finished(title: "A")]
for e in events {
    switch e {
    case .opened(let t): print("opened \(t)")
    case .progressed(let t, let p) where p >= 30: print("\(t): a long session of \(p) pages")
    case .progressed(let t, let p): print("\(t): \(p) pages")
    case .finished(let t): print("finished \(t)")
    }
}

// 8. map, filter, reduce, compactMap, grouping
let raw = ["120", "x", "45", "210", "?"]
let numbers = raw.compactMap { Int($0) }
print(numbers, numbers.reduce(0, +), numbers.filter { $0 > 100 })
let grouped = Dictionary(grouping: numbers) { $0 >= 100 ? "long" : "short" }
for key in grouped.keys.sorted() { print(key, grouped[key]!.sorted()) }

// 9. Value semantics versus reference semantics
struct PointValue { var x = 0 }
final class PointRef { var x = 0 }
var v1 = PointValue(), v2 = PointValue()
v2 = v1; v2.x = 9
let r1 = PointRef(), r2 = r1
r2.x = 9
print("struct copy:", v1.x, "class shared:", r1.x)

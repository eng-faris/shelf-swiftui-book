// Solutions to the exercises of Chapter 25. Run with: swift ch25_solutions.swift
import Foundation

func fetchPages(for title: String, delay: Int) async -> Int {
    try? await Task.sleep(for: .milliseconds(delay))
    return title.count * 10
}
let titles = ["Quiet", "Maps", "Notes", "Slow", "Guide"]
let clock = ContinuousClock()

// Exercise 1: five fetches, one after another and together
let sequential = await clock.measure {
    for title in titles { _ = await fetchPages(for: title, delay: 100) }
}
let together = await clock.measure {
    await withTaskGroup(of: Int.self) { group in
        for title in titles { group.addTask { await fetchPages(for: title, delay: 100) } }
        for await _ in group {}
    }
}
print("one after another took more than 450 ms:", sequential > .milliseconds(450))
print("together took less than 300 ms:", together < .milliseconds(300))
print("together was at least 2 times faster:", sequential > together * 2)

// Exercise 2: a timeout for load(shouldFail:)
func load(delay: Int) async throws -> Int {
    try await Task.sleep(for: .milliseconds(delay))
    return 42
}
func withTimeout<T: Sendable>(milliseconds: Int, _ work: @escaping @Sendable () async throws -> T) async -> T? {
    await withTaskGroup(of: T?.self) { group in
        group.addTask { try? await work() }
        group.addTask { try? await Task.sleep(for: .milliseconds(milliseconds)); return nil }
        let first = await group.next() ?? nil
        group.cancelAll()
        return first
    }
}
let quick = await withTimeout(milliseconds: 300) { try await load(delay: 20) }
let slow = await withTimeout(milliseconds: 300) { try await load(delay: 1500) }
print("quick load:", quick as Int? as Any, "slow load:", slow as Int? as Any)

// Exercise 3: increment and decrement together
actor Counter {
    private var value = 0
    func increment() { value += 1 }
    func decrement() { value -= 1 }
    func current() -> Int { value }
}
let counter = Counter()
await withTaskGroup(of: Void.self) { group in
    for _ in 0..<500 { group.addTask { await counter.increment() } }
    for _ in 0..<500 { group.addTask { await counter.decrement() } }
}
print("counter after 500 up and 500 down:", await counter.current())

// Exercise 4: read only the first three values of a stream
let stream = AsyncStream<Int> { continuation in
    Task {
        for page in stride(from: 10, through: 100, by: 10) {
            try? await Task.sleep(for: .milliseconds(10))
            continuation.yield(page)
        }
        continuation.finish()
    }
}
var firstThree: [Int] = []
for await page in stream {
    firstThree.append(page)
    if firstThree.count == 3 { break }
}
print("first three:", firstThree)

// Concurrency in depth: async let, task groups, actors, cancellation, AsyncStream.
// Run with: swift ch25_concurrency_depth.swift

import Foundation

// A pretend slow operation
func fetchPages(for title: String, delay: Int) async -> Int {
    try? await Task.sleep(for: .milliseconds(delay))
    return title.count * 10
}

// 1. async let: start independent work together
let clock = ContinuousClock()
let t1 = await clock.measure {
    let a = await fetchPages(for: "Alpha", delay: 300)
    let b = await fetchPages(for: "Beta", delay: 300)
    print("one after another:", a, b)
}
let t2 = await clock.measure {
    async let a = fetchPages(for: "Alpha", delay: 300)
    async let b = fetchPages(for: "Beta", delay: 300)
    print("async let:", await a, await b)
}
print("sequential took more than 550 ms:", t1 > .milliseconds(550))
print("async let took less than 500 ms:", t2 < .milliseconds(500))

// 2. A task group for a list of unknown length
let titles = ["Quiet", "Maps", "Notes", "Slow", "Guide"]
let totals = await withTaskGroup(of: (String, Int).self) { group in
    for (i, title) in titles.enumerated() {
        group.addTask { (title, await fetchPages(for: title, delay: 50 * (5 - i))) }
    }
    var out: [String: Int] = [:]
    for await (title, pages) in group { out[title] = pages }
    return out
}
for title in titles { print(title, totals[title] ?? -1) }

// 3. An actor protects shared state
actor Counter {
    private var value = 0
    func increment() { value += 1 }
    func current() -> Int { value }
}
let counter = Counter()
await withTaskGroup(of: Void.self) { group in
    for _ in 0..<1000 { group.addTask { await counter.increment() } }
}
print("actor counter:", await counter.current())

// 4. Cancellation is cooperative
let worker = Task { () -> String in
    for step in 1...10 {
        if Task.isCancelled { return "stopped at step \(step)" }
        try? await Task.sleep(for: .milliseconds(100))
    }
    return "finished all steps"
}
try? await Task.sleep(for: .milliseconds(250))
worker.cancel()
print("worker:", await worker.value)

// 5. Errors in async code
enum LoadError: Error { case offline }
func load(shouldFail: Bool) async throws -> Int {
    try await Task.sleep(for: .milliseconds(10))
    if shouldFail { throw LoadError.offline }
    return 42
}
do { print("loaded", try await load(shouldFail: false)) }
catch { print("failed", error) }
do { print("loaded", try await load(shouldFail: true)) }
catch { print("failed:", error) }

// 6. A timeout by racing two tasks in a group
func withTimeout<T: Sendable>(milliseconds: Int, _ work: @escaping @Sendable () async throws -> T) async -> T? {
    await withTaskGroup(of: T?.self) { group in
        group.addTask { try? await work() }
        group.addTask { try? await Task.sleep(for: .milliseconds(milliseconds)); return nil }
        let first = await group.next() ?? nil
        group.cancelAll()
        return first
    }
}
let fast = await withTimeout(milliseconds: 500) { await fetchPages(for: "Fast", delay: 50) }
let slow = await withTimeout(milliseconds: 100) { await fetchPages(for: "Slow", delay: 2000) }
print("fast:", fast as Int? as Any, "slow:", slow as Int? as Any)

// 7. AsyncStream: values over time
let stream = AsyncStream<Int> { continuation in
    Task {
        for page in stride(from: 10, through: 50, by: 10) {
            try? await Task.sleep(for: .milliseconds(20))
            continuation.yield(page)
        }
        continuation.finish()
    }
}
var seen: [Int] = []
for await page in stream { seen.append(page) }
print("stream:", seen)

// 8. Sendable values cross boundaries safely
struct Draft: Sendable { let title: String; let pages: Int }
let draft = Draft(title: "Safe", pages: 10)
let copy = await Task.detached { draft.pages * 2 }.value
print("detached task saw:", copy)

import Foundation

/// "1 page", "5 pages". The plural forms are chosen by the String Catalog, not by code like `count == 1 ? ...`.
/// English has two forms. Arabic has six (zero, one, two, few, many, other), and the catalog holds all of them.
nonisolated func pagesText(_ count: Int) -> String {
    String(localized: "\(count) pages")
}

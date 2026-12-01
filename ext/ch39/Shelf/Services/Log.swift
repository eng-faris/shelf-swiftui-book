import Foundation
import os

/// One Logger for each part of the app. The subsystem names the app, and the category names the part.
/// In Console.app or with the `log` command you can filter by both.
nonisolated enum Log {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "Shelf"
    static let network = Logger(subsystem: subsystem, category: "network")
    static let backup = Logger(subsystem: subsystem, category: "backup")
    static let widget = Logger(subsystem: subsystem, category: "widget")
}

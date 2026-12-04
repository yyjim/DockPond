import LogDock
import SwiftUI

typealias Log = LogDock.Log<PondLogCategory>

enum PondLogCategory: String, LogCategory, CaseIterable {
    case detective = "Detective"
    case party = "Party"
    case studio = "Studio"
}

/// Sets up LogDock, and keeps the last entries from its handler for the Log Detective screen.
@Observable
final class LogBook {
    struct Line: Identifiable {
        let id: Int
        let entry: LogEntry
    }

    static let shared = LogBook()

    private(set) var lines: [Line] = []
    private(set) var count = 0

    var minimumLevel = LogLevel.debug {
        didSet { configure() }
    }

    func configure() {
        LogSystem.bootstrap(LogConfiguration(minimumLevel: minimumLevel, redactsMessages: false) { entry in
            // The handler runs on the thread of the log call. The main queue keeps the order of the entries.
            DispatchQueue.main.async {
                LogBook.shared.append(entry)
            }
        })
    }

    func clear() {
        lines.removeAll()
    }

    private func append(_ entry: LogEntry) {
        count += 1
        lines.insert(Line(id: count, entry: entry), at: 0)
        lines = Array(lines.prefix(50))
    }
}

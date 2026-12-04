import Foundation
import os

public struct LogConfiguration: Sendable {
    /// The lowest level that goes to the console, to the log dock, and to `handler`.
    public var minimumLevel: LogLevel
    /// Sends lines to Xcode and Console.app.
    public var sendsToConsole: Bool
    /// Marks messages as private, so the system log of a device shows `<private>`.
    /// Xcode still shows the text while it runs the app.
    public var redactsMessages: Bool
    /// The number of latest entries that stay in memory for the log dock. `0` keeps none.
    /// The messages are not redacted.
    public var historyLimit: Int
    /// Receives each entry on the thread of the log call, for example to send errors to a crash reporter.
    /// The message is not redacted.
    public var handler: (@Sendable (LogEntry) -> Void)?

    public init(
        minimumLevel: LogLevel = .debug,
        sendsToConsole: Bool = true,
        redactsMessages: Bool = true,
        historyLimit: Int = 500,
        handler: (@Sendable (LogEntry) -> Void)? = nil
    ) {
        self.minimumLevel = minimumLevel
        self.sendsToConsole = sendsToConsole
        self.redactsMessages = redactsMessages
        self.historyLimit = historyLimit
        self.handler = handler
    }
}

public enum LogSystem {
    private static let configuration = OSAllocatedUnfairLock(initialState: LogConfiguration())
    private static let subsystem = Bundle.main.bundleIdentifier ?? "io.github.yyjim.LogDock"

    /// Call this at launch. A later call replaces the configuration. Before the first call, `Log` uses the default `LogConfiguration`.
    public static func bootstrap(_ newConfiguration: LogConfiguration) {
        configuration.withLock { $0 = newConfiguration }
    }

    static func log(
        _ message: () -> String,
        level: LogLevel,
        category: String?,
        file: StaticString,
        function: StaticString,
        line: UInt
    ) {
        let current = configuration.withLock { $0 }
        let hasDestination = current.sendsToConsole || current.historyLimit > 0 || current.handler != nil
        guard level >= current.minimumLevel, hasDestination else {
            return
        }

        let entry = LogEntry(
            date: Date(),
            level: level,
            category: category,
            message: message(),
            file: "\(file)",
            function: "\(function)",
            line: line
        )
        if current.sendsToConsole {
            writeToConsole(entry, isRedacted: current.redactsMessages)
        }
        if current.historyLimit > 0 {
            LogHistory.shared.append(entry, limit: current.historyLimit)
        }
        current.handler?(entry)
    }

    private static func writeToConsole(_ entry: LogEntry, isRedacted: Bool) {
        let logger = Logger(subsystem: subsystem, category: entry.category ?? "default")
        let type = entry.level.osLogType
        let prefix = "\(entry.level.mark) \(entry.categoryPrefix)"
        let location = entry.locationSuffix
        if isRedacted {
            logger.log(level: type, "\(prefix, privacy: .public)\(entry.message, privacy: .private)\(location, privacy: .public)")
        } else {
            logger.log(level: type, "\(prefix, privacy: .public)\(entry.message, privacy: .public)\(location, privacy: .public)")
        }
    }
}

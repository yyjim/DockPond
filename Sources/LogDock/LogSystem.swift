import Foundation
import os

public struct LogConfiguration: Sendable {
    /// The lowest level that goes to the console and to `handler`.
    public var minimumLevel: LogLevel
    /// Sends lines to Xcode and Console.app.
    public var sendsToConsole: Bool
    /// Marks messages as private, so the system log of a device shows `<private>`.
    /// Xcode still shows the text while it runs the app.
    public var redactsMessages: Bool
    /// Receives each entry on the thread of the log call, for example to send errors to a crash reporter.
    /// The message is not redacted.
    public var handler: (@Sendable (LogEntry) -> Void)?

    public init(
        minimumLevel: LogLevel = .debug,
        sendsToConsole: Bool = true,
        redactsMessages: Bool = true,
        handler: (@Sendable (LogEntry) -> Void)? = nil
    ) {
        self.minimumLevel = minimumLevel
        self.sendsToConsole = sendsToConsole
        self.redactsMessages = redactsMessages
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
        guard level >= current.minimumLevel, current.sendsToConsole || current.handler != nil else {
            return
        }

        let entry = LogEntry(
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
        current.handler?(entry)
    }

    private static func writeToConsole(_ entry: LogEntry, isRedacted: Bool) {
        let logger = Logger(subsystem: subsystem, category: entry.category ?? "default")
        let type = entry.level.osLogType
        let prefix = prefix(of: entry)
        let location = sourceLocation(of: entry)
        if isRedacted {
            logger.log(level: type, "\(prefix, privacy: .public)\(entry.message, privacy: .private)\(location, privacy: .public)")
        } else {
            logger.log(level: type, "\(prefix, privacy: .public)\(entry.message, privacy: .public)\(location, privacy: .public)")
        }
    }

    static func prefix(of entry: LogEntry) -> String {
        guard let category = entry.category else {
            return "\(entry.level.mark) "
        }
        return "\(entry.level.mark) [\(category)] "
    }

    /// Xcode links each line to LogDock and not to the caller, so warnings and errors include their location.
    static func sourceLocation(of entry: LogEntry) -> String {
        entry.level >= .warning ? " (\(entry.file):\(entry.line))" : ""
    }
}

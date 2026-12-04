import Foundation

public struct LogEntry: Sendable {
    public let date: Date
    public let level: LogLevel
    /// The category name, or `nil` when the call gives no category.
    public let category: String?
    /// The full message. `LogConfiguration.redactsMessages` does not change it.
    public let message: String
    /// The file in the `#fileID` format, for example `MyApp/Player.swift`.
    public let file: String
    public let function: String
    public let line: UInt
}

extension LogEntry {
    var categoryPrefix: String {
        category.map { "[\($0)] " } ?? ""
    }

    /// Xcode links each line to LogDock and not to the caller, so warnings and errors include their location.
    /// The system log cuts the end of a long line, so the location is before the message.
    var linePrefix: String {
        let location = level >= .warning ? "(\(file):\(line)) " : ""
        return "\(level.mark) \(categoryPrefix)\(location)"
    }

    var time: String {
        date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute().second().locale(Locale(identifier: "en_GB")))
    }

    /// The line of the console, with the time.
    var text: String {
        "\(time) \(linePrefix)\(message)"
    }
}

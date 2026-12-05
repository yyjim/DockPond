@testable import LogDock
import os
import Testing

private enum TestCategory: String, LogCategory {
    case music = "Music"
}

private typealias Log = LogDock.Log<TestCategory>

private final class EntryRecorder: Sendable {
    private let storage = OSAllocatedUnfairLock(initialState: [LogEntry]())

    var entries: [LogEntry] {
        storage.withLock { $0 }
    }

    func record(_ entry: LogEntry) {
        storage.withLock { $0.append(entry) }
    }
}

/// The tests change the global configuration, so they can't run in parallel.
@Suite(.serialized) struct LogTests {
    private let recorder = EntryRecorder()

    private func bootstrap(minimumLevel: LogLevel = .debug) {
        LogSystem.bootstrap(LogConfiguration(
            minimumLevel: minimumLevel,
            sendsToConsole: false,
            handler: { [recorder] in recorder.record($0) }
        ))
    }

    @Test func sendsEachLevelToTheHandler() {
        bootstrap()
        Log.debug("a")
        Log.info("b")
        Log.warning("c")
        Log.error("d")
        #expect(recorder.entries.map(\.level) == [.debug, .info, .warning, .error])
        #expect(recorder.entries.map(\.message) == ["a", "b", "c", "d"])
    }

    @Test func dropsEntriesBelowTheMinimumLevel() {
        bootstrap(minimumLevel: .warning)
        Log.info("dropped")
        Log.warning("kept")
        Log.error("kept")
        #expect(recorder.entries.map(\.level) == [.warning, .error])
    }

    @Test func doesNotMakeTheMessageOfADroppedEntry() {
        bootstrap(minimumLevel: .error)
        var count = 0
        func makeMessage() -> String {
            count += 1
            return "message"
        }
        Log.debug(makeMessage())
        #expect(count == 0)
        Log.error(makeMessage())
        #expect(count == 1)
    }

    @Test func keepsHistoryOnlyWhenTheLimitIsMoreThanZero() {
        LogHistory.shared.clear()
        LogSystem.bootstrap(LogConfiguration(sendsToConsole: false, historyLimit: 0))
        Log.info("not kept")
        #expect(LogHistory.shared.records.isEmpty)
        LogSystem.bootstrap(LogConfiguration(sendsToConsole: false, historyLimit: 1))
        Log.info("a")
        Log.info("b")
        #expect(LogHistory.shared.records.map(\.entry.message) == ["b"])
    }

    @Test func bootstrapAppliesTheLimitToTheEntriesInMemory() {
        LogSystem.bootstrap(LogConfiguration(sendsToConsole: false))
        LogHistory.shared.clear()
        Log.info("a")
        Log.info("b")
        Log.info("c")
        LogSystem.bootstrap(LogConfiguration(sendsToConsole: false, historyLimit: 2))
        #expect(LogHistory.shared.records.map(\.entry.message) == ["b", "c"])
        LogSystem.bootstrap(LogConfiguration(sendsToConsole: false, historyLimit: 0))
        #expect(LogHistory.shared.records.isEmpty)
    }

    @Test func recordsTheCategoryAndTheCallSite() throws {
        bootstrap()
        Log.info("play", category: .music)
        let line: UInt = #line - 1
        Log.info("no category")
        let entry = try #require(recorder.entries.first)
        #expect(entry.category == "Music")
        #expect(entry.file == "LogDockTests/LogTests.swift")
        #expect(entry.function == "recordsTheCategoryAndTheCallSite()")
        #expect(entry.line == line)
        #expect(recorder.entries.last?.category == nil)
    }

    @Test func startsEachLineWithTheLevelMarkTheCategoryAndTheLocationOfAProblem() {
        bootstrap()
        Log.debug("a")
        Log.info("b", category: .music)
        Log.warning("c")
        Log.error("d", category: .music)
        let line = #line - 1
        #expect(recorder.entries.map(\.linePrefix) == [
            "⬜ ",
            "🟦 [Music] ",
            "🟨 (LogDockTests/LogTests.swift:\(line - 1)) ",
            "🟥 [Music] (LogDockTests/LogTests.swift:\(line)) "
        ])
    }
}

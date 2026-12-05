import FloatingDock
import Foundation
@testable import LogDock
import Testing
import UIKit

@Suite struct LogHistoryTests {
    private func entry(_ message: String, level: LogLevel = .info, category: String? = nil) -> LogEntry {
        LogEntry(date: Date(), level: level, category: category, message: message, file: "App/File.swift", function: "f()", line: 7)
    }

    @Test func keepsTheLatestEntries() {
        let history = LogHistory(limit: 3)
        for index in 0..<5 {
            history.append(entry("\(index)"))
        }
        #expect(history.records.map(\.entry.message) == ["2", "3", "4"])
        #expect(history.records.map(\.id) == [2, 3, 4])
    }

    @Test func clearRemovesTheEntriesAndKeepsIDsUnique() {
        let history = LogHistory(limit: 3)
        history.append(entry("a"))
        history.clear()
        #expect(history.records.isEmpty)
        history.append(entry("b"))
        #expect(history.records.map(\.id) == [1])
    }

    @Test func setLimitKeepsTheLatestEntriesAndSendsAChange() async {
        let history = LogHistory(limit: 3)
        for index in 0..<3 {
            history.append(entry("\(index)"))
        }
        var changes = history.changes().makeAsyncIterator()
        await changes.next()
        history.setLimit(2)
        await changes.next()
        #expect(history.records.map(\.entry.message) == ["1", "2"])
        history.setLimit(-1)
        #expect(history.records.isEmpty)
        history.append(entry("late"))
        #expect(history.records.isEmpty)
    }

    @Test func sendsOneChangeForManyEntries() async {
        let history = LogHistory(limit: 3)
        var changes = history.changes().makeAsyncIterator()
        await changes.next()
        history.append(entry("a"))
        history.append(entry("b"))
        await changes.next()
        #expect(history.records.count == 2)

        history.clear()
        await changes.next()
        #expect(history.records.isEmpty)
    }

    @Test func keepsEntriesFromManyThreads() {
        let history = LogHistory(limit: 2000)
        DispatchQueue.concurrentPerform(iterations: 1000) { index in
            history.append(entry("\(index)"))
        }
        #expect(Set(history.records.map(\.id)).count == 1000)
    }

    @Test func filtersByLevelAndCategory() {
        let history = LogHistory(limit: 10)
        history.append(entry("a", level: .debug, category: "Music"))
        history.append(entry("b", level: .error, category: "Store"))
        history.append(entry("c", level: .error))

        var filter = LogFilter()
        filter.toggle(.debug)
        #expect(filter.apply(to: history.records).map(\.entry.message) == ["b", "c"])
        filter.category = "Store"
        #expect(filter.apply(to: history.records).map(\.entry.message) == ["b"])
        filter = LogFilter(category: "Music")
        filter.toggle(.debug)
        filter.toggle(.debug)
        #expect(filter.apply(to: history.records).map(\.entry.message) == ["a"])
        #expect(LogFilter().categories(in: history.records) == ["Music", "Store"])
        #expect(LogFilter(category: "Music").categories(in: []) == ["Music"])
    }

    @Test(arguments: [(0, "0"), (999, "999"), (1000, "1K"), (1234, "1.2K"), (12345, "12K")])
    func shortensLargeCounts(count: Int, text: String) {
        #expect(count.compactText == text)
    }

    @Test func copiesTheConsoleLineWithTheTime() {
        let text = entry("Purchase failed", level: .error, category: "Store").text
        #expect(text.wholeMatch(of: /\d{2}:\d{2}:\d{2} 🟥 \[Store\] \(App\/File\.swift:7\) Purchase failed/) != nil)
    }

    @MainActor
    @Test func sizesTheUIKitListToTheListHeightAndTheToolbar() {
        let size = LogListUIView(listHeight: 200).systemLayoutSizeFitting(
            CGSize(width: 312, height: 0),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        #expect(size.width == 312)
        #expect((220...260).contains(size.height))
    }

    @Test func hasA44PointIcon() throws {
        let icon = try #require(UIImage(named: "DockIcon", in: .logDock, compatibleWith: nil))
        #expect(icon.size == CGSize(width: 44, height: 44))
    }

    @MainActor
    @Test func createsALogDock() {
        let dock = FloatingDockController.logDock()
        #expect(dock.title == "Logs")
        #expect(dock.tools.map(\.id) == ["logs"])
        #expect(dock.icon == .log)
    }

    @MainActor
    @Test func overridesTheLogDockIcon() {
        let dock = FloatingDockController.logDock(icon: .lifebuoy)
        #expect(dock.icon == .lifebuoy)
        #expect(dock.headerIcon == nil)
    }
}

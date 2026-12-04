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
        let history = LogHistory()
        for index in 0..<5 {
            history.append(entry("\(index)"), limit: 3)
        }
        #expect(history.records.map(\.entry.message) == ["2", "3", "4"])
        #expect(history.records.map(\.id) == [2, 3, 4])
    }

    @Test func clearRemovesTheEntriesAndKeepsIDsUnique() {
        let history = LogHistory()
        history.append(entry("a"), limit: 3)
        history.clear()
        #expect(history.records.isEmpty)
        history.append(entry("b"), limit: 3)
        #expect(history.records.map(\.id) == [1])
    }

    @Test func trimKeepsTheLatestEntriesAndSendsAChange() async {
        let history = LogHistory()
        for index in 0..<3 {
            history.append(entry("\(index)"), limit: 3)
        }
        var changes = history.changes().makeAsyncIterator()
        await changes.next()
        history.trim(to: 2)
        await changes.next()
        #expect(history.records.map(\.entry.message) == ["1", "2"])
        history.trim(to: -1)
        #expect(history.records.isEmpty)
    }

    @Test func sendsOneChangeForManyEntries() async {
        let history = LogHistory()
        var changes = history.changes().makeAsyncIterator()
        await changes.next()
        history.append(entry("a"), limit: 3)
        history.append(entry("b"), limit: 3)
        await changes.next()
        #expect(history.records.count == 2)

        history.clear()
        await changes.next()
        #expect(history.records.isEmpty)
    }

    @Test func keepsEntriesFromManyThreads() {
        let history = LogHistory()
        DispatchQueue.concurrentPerform(iterations: 1000) { index in
            history.append(entry("\(index)"), limit: 2000)
        }
        #expect(Set(history.records.map(\.id)).count == 1000)
    }

    @Test func filtersByLevelAndCategory() {
        let history = LogHistory()
        history.append(entry("a", level: .debug, category: "Music"), limit: 10)
        history.append(entry("b", level: .error, category: "Store"), limit: 10)
        history.append(entry("c", level: .error), limit: 10)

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

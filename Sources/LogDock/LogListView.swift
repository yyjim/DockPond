#if os(iOS)
import FloatingDock
import SwiftUI
import UIKit

/// The latest log entries, newest first, for use inside a floating dock or any other view.
///
/// The level buttons show how many entries each level has. Tap one to hide or show its level.
public struct LogListView: View {
    private let history: LogHistory
    private let listHeight: CGFloat?
    private let listBackground: Color
    @Environment(\.isDockPanelOpen) private var isDockPanelOpen
    @State private var records: [LogRecord] = []
    @State private var filter = LogFilter()

    /// `listHeight` sets the height of the scrolling list. If it is `nil`, the list fills the available height.
    /// `listBackground` is the color behind the log text. The text is white, so use a dark color.
    public init(listHeight: CGFloat? = 260, listBackground: Color = .logConsole) {
        self.init(history: .shared, listHeight: listHeight, listBackground: listBackground)
    }

    init(history: LogHistory, listHeight: CGFloat?, listBackground: Color) {
        self.history = history
        self.listHeight = listHeight
        self.listBackground = listBackground
    }

    public var body: some View {
        let visible = filter.apply(to: records)
        VStack(alignment: .leading, spacing: 8) {
            toolbar(visible: visible)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(visible.reversed()) { record in
                        LogRow(entry: record.entry)
                    }
                }
                .padding(10)
            }
            .overlay {
                if visible.isEmpty {
                    Text(records.isEmpty ? "No logs yet" : "The filter hides all logs")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .frame(height: listHeight)
            .frame(maxWidth: .infinity)
            .background(listBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .dockPassThroughArea(scrollEdge: 44)
        }
        .task(id: isDockPanelOpen) {
            guard isDockPanelOpen else { return }
            for await _ in history.changes() {
                records = history.records
                // Many logs in a short time give one update.
                try? await Task.sleep(for: .milliseconds(150))
            }
        }
    }

    private func toolbar(visible: [LogRecord]) -> some View {
        HStack(spacing: 4) {
            ForEach(LogLevel.allCases, id: \.self) { level in
                LevelButton(
                    level: level,
                    count: records.count { $0.entry.level == level },
                    isOn: !filter.hiddenLevels.contains(level)
                ) {
                    filter.toggle(level)
                }
            }
            Spacer(minLength: 4)
            categoryMenu
            Button {
                UIPasteboard.general.string = visible.map(\.entry.text).joined(separator: "\n")
            } label: {
                ToolbarIcon("Copy", systemImage: "doc.on.doc")
            }
            .disabled(visible.isEmpty)
            Button {
                history.clear()
            } label: {
                ToolbarIcon("Clear", systemImage: "trash")
            }
            .disabled(records.isEmpty)
        }
        .buttonStyle(.borderless)
        // Larger text does not fit in the width of the panel.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private var categoryMenu: some View {
        Menu {
            Picker("Category", selection: $filter.category) {
                Text("All categories").tag(String?.none)
                ForEach(filter.categories(in: records), id: \.self) { category in
                    Text(category).tag(String?.some(category))
                }
            }
        } label: {
            ToolbarIcon(
                "Category",
                systemImage: filter.category == nil
                    ? "line.3.horizontal.decrease.circle"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
    }
}

struct LogFilter: Equatable {
    var hiddenLevels: Set<LogLevel> = []
    var category: String?

    mutating func toggle(_ level: LogLevel) {
        if hiddenLevels.remove(level) == nil {
            hiddenLevels.insert(level)
        }
    }

    func apply(to records: [LogRecord]) -> [LogRecord] {
        records.filter { record in
            !hiddenLevels.contains(record.entry.level) && (category == nil || record.entry.category == category)
        }
    }

    /// Includes the selected category, so that the menu still shows it after a clear.
    func categories(in records: [LogRecord]) -> [String] {
        Set(records.compactMap(\.entry.category) + [category].compactMap { $0 }).sorted()
    }
}

extension Int {
    /// For example `1.2K`. The panel text is English, so the number is also English.
    var compactText: String {
        formatted(.number.notation(.compactName).locale(Locale(identifier: "en_US")))
    }
}

private struct ToolbarIcon: View {
    let title: String
    let systemImage: String

    init(_ title: String, systemImage: String) {
        self.title = title
        self.systemImage = systemImage
    }

    var body: some View {
        Label(title, systemImage: systemImage)
            .labelStyle(.iconOnly)
            .font(.subheadline)
            .frame(width: 30, height: 32)
            .contentShape(.rect)
    }
}

private struct LevelButton: View {
    let level: LogLevel
    let count: Int
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(count.compactText)
                .font(.caption2.monospacedDigit().bold())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(isOn ? AnyShapeStyle(.black.opacity(0.85)) : AnyShapeStyle(.secondary))
                .padding(.horizontal, 5)
                .padding(.vertical, 5)
                .frame(minWidth: 36, maxWidth: 44)
                .background(isOn ? level.color : .clear, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(outline, lineWidth: isOn ? 0.5 : 1.5)
                }
                .frame(minHeight: 32)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(level.title), \(count)")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var outline: Color {
        if isOn { return .black.opacity(0.2) }
        // White does not show on a light panel.
        return level == .debug ? .gray : level.color
    }
}

private struct LevelMark: View {
    let level: LogLevel

    var body: some View {
        RoundedRectangle(cornerRadius: 2.5)
            .fill(level.color)
            .strokeBorder(.black.opacity(0.25), lineWidth: 0.5)
            .frame(width: 11, height: 11)
    }
}

private struct LogRow: View {
    let entry: LogEntry

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            LevelMark(level: entry.level)
                .accessibilityLabel(entry.level.title)
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.categoryPrefix + entry.message)
                    .font(.caption.monospaced())
                    .foregroundStyle(.white)
                    .lineLimit(8)
                Text(entry.detail)
                    .font(.caption2.monospaced())
                    .foregroundStyle(Color.consoleDetail)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
        .contextMenu {
            Button("Copy", systemImage: "doc.on.doc") { UIPasteboard.general.string = entry.text }
        }
        .accessibilityElement(children: .combine)
    }
}

private extension LogEntry {
    var detail: String {
        level >= .warning ? "\(time)  \(file.split(separator: "/").last ?? ""):\(line)" : time
    }
}

private extension LogLevel {
    var title: String {
        String(describing: self).capitalized
    }

    var color: Color {
        switch self {
        case .debug:
            .white

        case .info:
            Color(red: 0.35, green: 0.66, blue: 1)

        case .warning:
            Color(red: 1, green: 0.79, blue: 0.24)

        case .error:
            Color(red: 1, green: 0.42, blue: 0.37)
        }
    }
}

extension Color {
    /// The default color behind the log text. To see the app through it, use `.logConsole.opacity(0.6)`.
    public static let logConsole = Color(red: 0.11, green: 0.13, blue: 0.32)
    fileprivate static let consoleDetail = Color(red: 0.87, green: 0.84, blue: 1)
}
#endif

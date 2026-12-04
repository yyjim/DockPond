import LogDock
import SwiftUI

struct LogDetectiveView: View {
    @State private var book = LogBook.shared

    var body: some View {
        VStack(spacing: 0) {
            PondHeader(title: "Log Detective") {
                BadgeLabel(text: book.lines.count == 1 ? "1 log" : "\(book.lines.count) logs", fill: .sky)
                    .accessibilityIdentifier("logCount")
            }
            GeometryReader { proxy in
                let isWide = proxy.size.width > proxy.size.height
                let layout = isWide ? AnyLayout(HStackLayout(spacing: 18)) : AnyLayout(VStackLayout(spacing: 16))
                layout {
                    VStack(spacing: 14) {
                        duck
                        LevelButtons()
                        MinimumLevelPicker(level: $book.minimumLevel)
                    }
                    .frame(maxWidth: isWide ? 360 : 600)
                    LogList(book: book)
                }
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .foregroundStyle(Color.label)
        .background(Color.sand.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: book.count)
    }

    private var duck: some View {
        Image("island-log")
            .resizable()
            .scaledToFit()
            .frame(maxHeight: 170)
            .bobbing(height: 4, tilt: 3)
            .accessibilityHidden(true)
    }
}

private struct LevelButtons: View {
    var body: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                button(.debug) { Log.debug("Checked \(Int.random(in: 2...9)) footprints", category: .detective) }
                button(.info) { Log.info("Found a clue", category: .detective) }
            }
            GridRow {
                button(.warning) { Log.warning("A feather is missing", category: .detective) }
                button(.error) { Log.error("The bread is gone", category: .detective) }
            }
        }
    }

    private func button(_ level: LogLevel, action: @escaping () -> Void) -> some View {
        Button(level.title, action: action)
            .buttonStyle(StickerButtonStyle(fill: level.color))
            .accessibilityIdentifier("log-\(level)")
    }
}

private struct MinimumLevelPicker: View {
    @Binding var level: LogLevel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Minimum level")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
            Picker("Minimum level", selection: $level) {
                ForEach(LogLevel.allCases, id: \.self) { level in
                    Text(level.title).tag(level)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("minimumLevel")
        }
    }
}

private struct LogList: View {
    let book: LogBook

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Logged by LogDock")
                    .font(.pond(17, weight: .bold))
                    .foregroundStyle(Color.duck)
                Spacer()
                Button("Clear") { book.clear() }
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.float)
                    .disabled(book.lines.isEmpty)
            }
            if book.lines.isEmpty {
                Text("No logs yet. Tap a level. The same lines show in the Xcode console.")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 10) {
                        ForEach(book.lines) { line in
                            LogRow(entry: line.entry)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                }
            }
        }
        .foregroundStyle(.white)
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.navy, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.float, lineWidth: 3))
        .animation(.snappy, value: book.count)
    }
}

private struct LogRow: View {
    let entry: LogEntry

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            RoundedRectangle(cornerRadius: 3)
                .fill(entry.level.color)
                .frame(width: 13, height: 13)
                .accessibilityLabel(entry.level.title)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                if entry.level >= .warning {
                    Text("\(entry.file):\(entry.line)")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(Color.float)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        guard let category = entry.category else { return entry.message }
        return "[\(category)] \(entry.message)"
    }
}

private extension LogLevel {
    var title: String {
        switch self {
        case .debug:
            "Debug"

        case .info:
            "Info"

        case .warning:
            "Warning"

        case .error:
            "Error"
        }
    }

    var color: Color {
        switch self {
        case .debug:
            .white

        case .info:
            Color(hex: 0x5AA9FF)

        case .warning:
            .duck

        case .error:
            Color(hex: 0xFF6B5E)
        }
    }
}

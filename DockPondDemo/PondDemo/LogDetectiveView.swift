import FloatingDock
import LogDock
import SwiftUI

struct LogDetectiveView: View {
    @State private var minimumLevel = LogLevel.debug
    @State private var cluesSent = 0

    var body: some View {
        VStack(spacing: 0) {
            PondHeader(title: "Log Detective") {
                BadgeLabel(text: cluesSent == 1 ? "1 clue" : "\(cluesSent) clues", fill: .sky)
            }
            GeometryReader { proxy in
                let isWide = proxy.size.width > proxy.size.height
                let layout = isWide ? AnyLayout(HStackLayout(spacing: 24)) : AnyLayout(VStackLayout(spacing: 20))
                layout {
                    Image("island-log")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 320, maxHeight: 300)
                        .bobbing(height: 4, tilt: 3)
                        .accessibilityHidden(true)
                    VStack(spacing: 16) {
                        LevelButtons { cluesSent += 1 }
                        MinimumLevelPicker(level: $minimumLevel)
                        if !isWide {
                            Spacer(minLength: 0)
                        }
                        tip
                    }
                    .frame(maxWidth: 560)
                }
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .foregroundStyle(Color.label)
        .background(Color.sand.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.impact, trigger: cluesSent)
        .onChange(of: minimumLevel) {
            LogSystem.bootstrap(LogConfiguration(minimumLevel: minimumLevel, redactsMessages: false))
        }
        .onDisappear {
            LogSystem.bootstrap(LogConfiguration(redactsMessages: false))
        }
        .logDock(
            title: "Case file",
            configuration: FloatingDockConfiguration(
                id: "log-detective",
                initialEdge: .leading,
                initialPosition: 0.3,
                buttonSize: 64,
                tint: .bill
            )
        ) { state in
            DetectiveLabel(state: state)
        }
    }

    private var tip: some View {
        Text(
            "Tap the detective float to read the logs. Tap a level in its panel to hide it. The Xcode console shows the same lines."
        )
        .font(.system(size: 14, weight: .semibold, design: .rounded))
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Color.navy)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .sticker(.white, radius: 18, shadow: 4)
    }
}

private struct LevelButtons: View {
    let onLog: () -> Void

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
        Button(level.title) {
            action()
            onLog()
        }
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

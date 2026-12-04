#if os(iOS)
import FloatingDock
import SwiftUI

extension View {
    /// Adds a floating dock whose panel shows the latest logs. Apply it once to the root view of a scene.
    ///
    /// The panel shows the entries that `LogConfiguration.historyLimit` keeps. The button shows the LogDock duck.
    /// Give `systemImage` to show a symbol in the default button instead.
    public func logDock(
        isEnabled: Bool = true,
        title: String = "Logs",
        systemImage: String? = nil,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log")
    ) -> some View {
        let duck: @MainActor (FloatingDockButtonState) -> Image = { _ in .logDockIcon }
        return floatingDock(
            isEnabled: isEnabled,
            title: title,
            systemImage: systemImage ?? logSymbol,
            configuration: configuration,
            content: { LogListView() },
            actions: { EmptyView() },
            optionalLabel: systemImage == nil ? duck : nil
        )
    }

    /// Adds a floating dock whose panel shows the latest logs, with a custom view as its button.
    /// `systemImage` shows in the panel header.
    public func logDock<Label: View>(
        isEnabled: Bool = true,
        title: String = "Logs",
        systemImage: String? = nil,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log"),
        @ViewBuilder label: @escaping @MainActor (FloatingDockButtonState) -> Label
    ) -> some View {
        floatingDock(
            isEnabled: isEnabled,
            title: title,
            systemImage: systemImage ?? logSymbol,
            configuration: configuration,
            content: { LogListView() },
            label: label
        )
    }
}

extension FloatingDockController {
    /// Creates a floating dock whose panel shows the latest logs. The button shows the LogDock duck.
    /// Give `systemImage` to show a symbol in the default button instead. Call `install(in:)` on the result.
    public static func logDock(
        title: String = "Logs",
        systemImage: String? = nil,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log")
    ) -> FloatingDockController {
        let dock = FloatingDockController(title: title, systemImage: systemImage ?? logSymbol, configuration: configuration)
        dock.tools = [.logs()]
        if systemImage == nil {
            dock.setButtonLabel { _ in Image.logDockIcon }
        }
        return dock
    }
}

extension DockTool {
    /// A dock tool with the latest logs.
    @MainActor
    public static func logs() -> DockTool {
        DockTool("Logs", systemImage: logSymbol, id: "logs") {
            LogListView()
        }
    }
}

private let logSymbol = "text.magnifyingglass"

extension Image {
    static let logDockIcon = Image("DockIcon", bundle: .logDock)
}

extension Bundle {
    static let logDock = Bundle.module
}
#endif

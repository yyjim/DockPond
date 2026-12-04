#if os(iOS)
import FloatingDock
import SwiftUI

extension View {
    /// Adds a floating dock whose panel shows the latest logs. Apply it once to the root view of a scene.
    ///
    /// The panel shows the entries that `LogConfiguration.historyLimit` keeps.
    public func logDock(
        isEnabled: Bool = true,
        title: String = "Logs",
        systemImage: String = "text.magnifyingglass",
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log")
    ) -> some View {
        floatingDock(isEnabled: isEnabled, title: title, systemImage: systemImage, configuration: configuration) {
            LogListView()
        }
    }

    /// Adds a floating dock whose panel shows the latest logs, with a custom view as its button.
    /// `systemImage` shows in the panel header.
    public func logDock<Label: View>(
        isEnabled: Bool = true,
        title: String = "Logs",
        systemImage: String = "text.magnifyingglass",
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log"),
        @ViewBuilder label: @escaping @MainActor (FloatingDockButtonState) -> Label
    ) -> some View {
        floatingDock(
            isEnabled: isEnabled,
            title: title,
            systemImage: systemImage,
            configuration: configuration,
            content: { LogListView() },
            label: label
        )
    }
}

extension FloatingDockController {
    /// Creates a floating dock whose panel shows the latest logs. Call `install(in:)` on the result.
    public static func logDock(
        title: String = "Logs",
        systemImage: String = "text.magnifyingglass",
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log")
    ) -> FloatingDockController {
        let dock = FloatingDockController(title: title, systemImage: systemImage, configuration: configuration)
        dock.tools = [.logs()]
        return dock
    }
}

extension DockTool {
    /// A dock tool with the latest logs.
    @MainActor
    public static func logs() -> DockTool {
        DockTool("Logs", systemImage: "text.magnifyingglass", id: "logs") {
            LogListView()
        }
    }
}
#endif

#if os(iOS)
import FloatingDock
import SwiftUI

extension View {
    /// Adds a floating dock whose panel shows the latest logs. Apply it once to the root view of a scene.
    ///
    /// The panel shows the entries that `LogConfiguration.historyLimit` keeps. The button shows the LogDock duck.
    /// Give `icon` to show a different icon.
    /// `listBackground` is the color behind the log text. The text is white, so use a dark color.
    public func logDock(
        isEnabled: Bool = true,
        title: String = "Logs",
        icon: FloatingDockIcon = .log,
        headerIcon: FloatingDockIcon? = nil,
        listBackground: Color = .logConsole,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log")
    ) -> some View {
        floatingDock(
            isEnabled: isEnabled,
            title: title,
            icon: icon,
            headerIcon: headerIcon,
            configuration: configuration,
            content: { LogListView(listBackground: listBackground) }
        )
    }

    /// Adds a floating dock whose panel shows the latest logs, with a custom view as its button.
    /// `headerIcon` shows in the panel header.
    /// `listBackground` is the color behind the log text. The text is white, so use a dark color.
    public func logDock<Label: View>(
        isEnabled: Bool = true,
        title: String = "Logs",
        headerIcon: FloatingDockIcon = .log,
        listBackground: Color = .logConsole,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log"),
        @ViewBuilder label: @escaping @MainActor (FloatingDockButtonState) -> Label
    ) -> some View {
        floatingDock(
            isEnabled: isEnabled,
            title: title,
            headerIcon: headerIcon,
            configuration: configuration,
            content: { LogListView(listBackground: listBackground) },
            label: label
        )
    }
}

extension FloatingDockController {
    /// Creates a floating dock whose panel shows the latest logs. The button shows the LogDock duck.
    /// Give `icon` to show a different icon.
    /// `listBackground` is the color behind the log text. The text is white, so use a dark color.
    /// Call `install(in:)` on the result.
    public static func logDock(
        title: String = "Logs",
        icon: FloatingDockIcon = .log,
        headerIcon: FloatingDockIcon? = nil,
        listBackground: Color = .logConsole,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(id: "log")
    ) -> FloatingDockController {
        FloatingDockController(
            title: title,
            icon: icon,
            headerIcon: headerIcon,
            configuration: configuration,
            tools: [.logs(listBackground: listBackground)]
        )
    }
}

extension DockTool {
    /// A dock tool with the latest logs.
    /// `listBackground` is the color behind the log text. The text is white, so use a dark color.
    @MainActor
    public static func logs(listBackground: Color = .logConsole) -> DockTool {
        DockTool("Logs", systemImage: "text.magnifyingglass", id: "logs") {
            LogListView(listBackground: listBackground)
        }
    }
}

extension FloatingDockIcon {
    /// The LogDock duck. It is the default icon of a log dock.
    public static let log = image(Image("DockIcon", bundle: .logDock))
}

extension Bundle {
    static let logDock = Bundle.module
}
#endif

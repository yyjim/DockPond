import SwiftUI
import UIKit

/// A button in the panel header. Tapping it closes the panel, then runs `handler`.
public struct FloatingDockAction {
    public var title: String
    public var systemImage: String
    /// The color of the action. If it is `nil`, the action uses the panel tint.
    public var tint: Color?
    public var handler: @MainActor () -> Void

    public init(
        title: String,
        systemImage: String,
        tint: Color? = nil,
        handler: @escaping @MainActor () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
        self.handler = handler
    }
}

/// The UIKit entry point to the floating dock. Create it once per scene, usually in
/// `scene(_:willConnectTo:options:)`, and call `install(in:)`.
///
///     let dock = FloatingDockController(title: "Dev Tools", panelStyle: .sections)
///     dock.tools = [
///         DockTool(title: "Controls", systemImage: "slider.horizontal.3", contentView: controlsView),
///         .appearance(),
///     ]
///     dock.install(in: windowScene)
///
/// Keep a strong reference for as long as the dock must stay on screen. A scene
/// can show more than one dock; give each its own `configuration.id`.
@MainActor
public final class FloatingDockController {
    public var title: String { didSet { apply() } }
    public var icon: FloatingDockIcon { didSet { apply() } }
    /// The icon in the panel header. If it is `nil`, the header shows `icon`.
    public var headerIcon: FloatingDockIcon? { didSet { apply() } }
    public var isEnabled = true { didSet { apply() } }
    public var panelStyle: FloatingDockPanelStyle { didSet { apply() } }
    public var tools: [DockTool] = [] { didSet { apply() } }
    /// Buttons that always appear in the panel header.
    public var actions: [FloatingDockAction] = [] { didSet { apply() } }
    /// Starts as `configuration.panelBackground`.
    public var panelBackground: FloatingDockPanelBackground { didSet { apply() } }

    private var buttonLabel: DockButtonLabel?
    private let windowController: DockWindowController

    public init(
        title: String,
        icon: FloatingDockIcon = .lifebuoy,
        headerIcon: FloatingDockIcon? = nil,
        panelStyle: FloatingDockPanelStyle = .tabs,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(),
        tools: [DockTool] = []
    ) {
        self.title = title
        self.icon = icon
        self.headerIcon = headerIcon
        self.panelStyle = panelStyle
        self.tools = tools
        self.panelBackground = configuration.panelBackground
        self.windowController = DockWindowController(configuration: configuration)
    }

    /// Creates a dock with one SwiftUI view in its panel.
    public convenience init<Content: View>(
        title: String,
        icon: FloatingDockIcon = .lifebuoy,
        headerIcon: FloatingDockIcon? = nil,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(),
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title: title,
            icon: icon,
            headerIcon: headerIcon,
            configuration: configuration,
            tools: [DockTool(title, systemImage: icon.toolSymbol, content: content)]
        )
    }

    /// Creates a dock with one UIKit view in its panel. The view must size itself
    /// with Auto Layout.
    public convenience init(
        title: String,
        icon: FloatingDockIcon = .lifebuoy,
        headerIcon: FloatingDockIcon? = nil,
        configuration: FloatingDockConfiguration = FloatingDockConfiguration(),
        contentView: UIView
    ) {
        self.init(
            title: title,
            icon: icon,
            headerIcon: headerIcon,
            configuration: configuration,
            tools: [DockTool(title: title, systemImage: icon.toolSymbol, contentView: contentView)]
        )
    }

    /// Replaces the default button look with a SwiftUI view. The view receives the
    /// live button state. VoiceOver still reads `title`. The view does not receive
    /// touches.
    ///
    ///     dock.setButtonLabel { state in
    ///         Image("mascot")
    ///             .rotationEffect(.degrees(state.isDragging ? 15 : 0))
    ///     }
    public func setButtonLabel<Label: View>(
        @ViewBuilder _ label: @escaping @MainActor (FloatingDockButtonState) -> Label
    ) {
        buttonLabel = DockButtonLabel(label)
        apply()
    }

    /// Removes the custom view, so that the button shows `icon` again.
    public func removeButtonLabel() {
        buttonLabel = nil
        apply()
    }

    public func install(in scene: UIWindowScene) {
        apply()
        windowController.attach(to: scene)
    }

    public func uninstall() {
        windowController.detach()
    }

    private func apply() {
        windowController.update(DockContent(
            isPresented: isEnabled,
            title: title,
            icon: icon,
            headerIcon: headerIcon,
            panelStyle: panelStyle,
            tools: tools,
            actions: AnyView(ActionButtons(actions: actions)),
            label: buttonLabel,
            panelBackground: panelBackground
        ))
    }
}

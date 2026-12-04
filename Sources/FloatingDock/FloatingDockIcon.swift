import SwiftUI

/// An icon for the dock button and the panel header.
///
///     .floatingDock(title: "Tools", icon: .image(Image("mascot"))) { ToolsView() }
///
/// GaugeDock adds `.gauge`, and LogDock adds `.log`.
public struct FloatingDockIcon: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case symbol(String)
        case image(Image)
    }

    let kind: Kind

    /// A duck in a swim ring. It is the default icon of a floating dock.
    public static let lifebuoy = image(Image("DockIcon", bundle: .floatingDock))

    /// An SF Symbol. The button shows it on glass.
    public static func symbol(_ name: String) -> FloatingDockIcon {
        FloatingDockIcon(kind: .symbol(name))
    }

    /// An image. The button shows it with no glass, and scales it to fit. For a `UIImage`, use
    /// `Image(uiImage:)`.
    public static func image(_ image: Image) -> FloatingDockIcon {
        FloatingDockIcon(kind: .image(image))
    }

    package var symbolName: String? {
        guard case let .symbol(name) = kind else { return nil }
        return name
    }

    /// `DockTool` can show only a symbol.
    var toolSymbol: String {
        symbolName ?? "square.grid.2x2.fill"
    }
}

struct DockHeaderIcon: View {
    let icon: FloatingDockIcon
    @ScaledMetric(relativeTo: .title3) private var imageSide: CGFloat = 26

    var body: some View {
        switch icon.kind {
        case let .symbol(name):
            Image(systemName: name)

        case let .image(image):
            image
                .resizable()
                .scaledToFit()
                .frame(width: imageSide, height: imageSide)
                .accessibilityHidden(true)
        }
    }
}

extension Bundle {
    static let floatingDock = Bundle.module
}

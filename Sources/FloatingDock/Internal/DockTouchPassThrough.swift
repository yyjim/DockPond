import SwiftUI
import UIKit

extension View {
    /// Adds a button to the panel header that sends the touches on this view to the app behind the panel.
    /// The trailing `scrollEdge` keeps its touches, so that the user can still scroll there.
    /// It has no effect outside a dock.
    package func dockPassThroughArea(scrollEdge: CGFloat) -> some View {
        background(PassThroughArea().padding(.trailing, scrollEdge))
    }
}

private struct PassThroughArea: UIViewRepresentable {
    func makeUIView(context: Context) -> PassThroughAreaView {
        PassThroughAreaView()
    }

    func updateUIView(_ view: PassThroughAreaView, context: Context) {}
}

/// Marks an area of the panel. `DockWindow` reads it, because only the window can send a touch to the app.
final class PassThroughAreaView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        (window as? DockWindow)?.removePassThroughArea(self)
        (newWindow as? DockWindow)?.addPassThroughArea(self)
    }

    func contains(_ point: CGPoint, in window: UIWindow) -> Bool {
        guard bounds.contains(convert(point, from: window)) else { return false }
        // A scroll view can hide a part of the area.
        return sequence(first: self as UIView, next: \.superview).allSatisfy { view in
            !view.clipsToBounds || view.bounds.contains(view.convert(point, from: window))
        }
    }
}

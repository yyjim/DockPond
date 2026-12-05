#if os(iOS)
import SwiftUI
import UIKit

/// The latest log entries as a UIKit view, for use inside a floating dock or any other view.
public final class LogListUIView: UIView {
    /// `listHeight` sets the height of the scrolling list. If it is `nil`, the list fills the available height.
    /// `listBackground` is the color behind the log text. The text is white, so use a dark color.
    public init(listHeight: CGFloat? = 260, listBackground: UIColor = UIColor(.logConsole)) {
        super.init(frame: .zero)
        let content = UIHostingConfiguration { LogListView(listHeight: listHeight, listBackground: Color(uiColor: listBackground)) }
            .margins(.all, 0)
            .makeContentView()
        content.translatesAutoresizingMaskIntoConstraints = false
        addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: topAnchor),
            content.bottomAnchor.constraint(equalTo: bottomAnchor),
            content.leadingAnchor.constraint(equalTo: leadingAnchor),
            content.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif

import SwiftUI

extension View {
    /// For a row of a page that scrolls with no bar under it: it blurs and fades as it nears the bottom of the screen.
    /// A blur over the whole edge isn't drawn, as the system's needs a bar there and a material looks grey on black.
    func fadesAtBottom() -> some View {
        visualEffect { content, proxy in
            // The bottom of the page inside the safe area, which is about 34 points above the screen's.
            let edge = proxy.bounds(of: .scrollView(axis: .vertical))?.maxY ?? .infinity
            let above = edge - proxy.size.height / 2
            let part = min(max(1 - above / 60, 0), 1)
            return content.blur(radius: part * 9).opacity(1 - part * 0.75)
        }
    }
}

import SwiftUI

extension View {
    /// For a page that scrolls without a navigation bar: it fades into the page's colour under the clock instead of
    /// running through it. Not the system's own scroll edge effect: that one needs a bar, which stopped taps between
    /// the floating buttons, and it stayed grey after a dark card had passed under it.
    func fadesUnderClock() -> some View {
        overlay(alignment: .top) {
            VStack(spacing: 0) {
                Color.clear.frame(height: 0).background(Color(.page), ignoresSafeAreaEdges: .top)
                LinearGradient(colors: [Color(.page), Color(.page).opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 12)
            }
            .allowsHitTesting(false)
        }
    }
}

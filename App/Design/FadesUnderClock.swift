import SwiftUI

extension View {
    /// For a page that scrolls without a navigation bar: it fades out under the clock, as under Apple's own bars,
    /// instead of running through it. iOS only draws that fade below a bar that has something in it, so this one has a
    /// space.
    func fadesUnderClock() -> some View {
        safeAreaBar(edge: .top, spacing: 0) {
            Text(verbatim: " ").font(.system(size: 1)).accessibilityHidden(true)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
    }
}

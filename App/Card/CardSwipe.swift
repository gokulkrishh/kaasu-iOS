import SwiftUI

/// Where the row of cards stands: 0 with the first card in front, 1 with the second. It changes in every frame of a
/// swipe, and only `TravelsWithCard` reads it, so nothing else is built again.
@Observable
final class CardSwipe {
    var progress: Double
    /// The row is being swiped, or is settling after it.
    @ObservationIgnored var isMoving = false
    /// How far down the page is.
    @ObservationIgnored var scrolled: CGFloat = 0

    init(progress: Double) { self.progress = progress }
}

extension View {
    /// Moves with the card at `index`, under the finger, and fades by how far that card is from the front. So two cards'
    /// rows are never on top of each other. With Reduce Motion it stays in place, and is gone before the next one shows.
    func travels(with index: Int, in swipe: CardSwipe, width: CGFloat, reduceMotion: Bool) -> some View {
        modifier(TravelsWithCard(index: index, swipe: swipe, width: width, reduceMotion: reduceMotion))
    }
}

private struct TravelsWithCard: ViewModifier {
    let index: Int
    let swipe: CardSwipe
    let width: CGFloat
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        let away = Double(index) - swipe.progress
        content
            .offset(x: reduceMotion ? 0 : away * width)
            .opacity(max(0, 1 - abs(away) * (reduceMotion ? 2 : 1)))
    }
}

/// Sheets on top of each other, as tall as the one marked `setsHeight`. The others may run past the bottom.
struct SheetStack: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let height = subviews.first { $0[SetsHeight.self] }?.sizeThatFits(proposal).height
        return CGSize(width: proposal.replacingUnspecifiedDimensions().width, height: height ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for sheet in subviews {
            sheet.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }

    struct SetsHeight: LayoutValueKey {
        static let defaultValue = false
    }
}

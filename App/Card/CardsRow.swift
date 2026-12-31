import SwiftUI

/// The cards side by side on a card's page, with the edges of the ones beside the front card. It is a view of its own as
/// it is built again in every frame of a swipe on the activity, and the page is not.
struct CardsRow: View {
    let cards: [CreditCard]
    let current: CreditCard.ID
    let isFlipped: Bool
    let place: Place
    let edges: SoftEdges
    /// 0 opens the row on the first card, 1 on the last.
    let opensAt: Double
    @Bindable var swipe: CardSwipe
    let flip: () -> Void
    /// To the card after this one, or before it, for VoiceOver.
    let go: (_ isOnward: Bool) -> Void

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// The size of a card, and how far it is from one to the next.
    struct Place {
        /// On each side of the card in front: the space between two cards, and the edge of the next.
        static let aside: CGFloat = 36
        static let gap: CGFloat = 12

        let size: CGSize
        var pitch: CGFloat { size.width + Self.gap }

        init(page width: CGFloat) {
            let card = max(0, width - Self.aside * 2)
            size = CGSize(width: card, height: card * WalletPose.card.height / WalletPose.card.width)
        }
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Place.gap) {
                ForEach(cards) { card in
                    FlippingCard(card: card, size: place.size, isFlipped: isFlipped && card.id == current) {
                        // The edge of a card beside it does nothing: a swipe is what brings that one here.
                        guard card.id == current else { return }
                        flip()
                    }
                    // Each by itself: the effect can't draw the scrolling row.
                    .softens(at: edges, reduceTransparency: reduceTransparency)
                    // A card that is removed. The others close over its place.
                    .transition(.scale(scale: 0.9).combined(with: .opacity).animation(.easeOut(duration: 0.25)))
                }
            }
        }
        .contentMargins(.horizontal, Place.aside, for: .scrollContent)
        // The page's swipe moves it (`SwipesCards`), one card at a time. By itself it would go on like any scrolling.
        .scrollDisabled(true)
        .accessibilityScrollAction { edge in
            if edge == .leading || edge == .trailing { go(edge == .trailing) }
        }
        // Where the tapped card is along the row.
        .defaultScrollAnchor(UnitPoint(x: opensAt, y: 0.5), for: .initialOffset)
        .scrollPosition($swipe.row)
        .scrollIndicators(.hidden)
        // A card turning over comes nearer than its frame.
        .scrollClipDisabled()
        .frame(height: place.size.height)
    }
}

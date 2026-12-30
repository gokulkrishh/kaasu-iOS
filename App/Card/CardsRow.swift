import SwiftUI

/// The cards side by side on a card's page, with the edges of the ones beside the front card. It is a view of its own as
/// it is built again in every frame of a swipe on the activity, and the page is not.
struct CardsRow: View {
    let cards: [CreditCard]
    let current: CreditCard.ID
    let isFlipped: Bool
    let place: Place
    /// 0 opens the row on the first card, 1 on the last.
    let opensAt: Double
    @Bindable var swipe: CardSwipe
    let flip: () -> Void
    /// The row moved by its own swipe.
    let moved: (Double) -> Void
    let rested: () -> Void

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
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, Place.aside, for: .scrollContent)
        .scrollTargetBehavior(LandsOnACard(isLed: swipe.isLed))
        // Where the tapped card is along the row.
        .defaultScrollAnchor(UnitPoint(x: opensAt, y: 0.5), for: .initialOffset)
        .scrollPosition($swipe.row)
        .onScrollGeometryChange(for: Double?.self) {
            guard $0.contentSize.width > 0, place.size.width > 0 else { return nil }
            return ($0.contentOffset.x + $0.contentInsets.leading) / place.pitch
        } action: { _, progress in
            // The system says 0 just after it has opened the row on another card, so only a swipe is listened to. While the
            // activity is swiped, and as it lands, it is the row that follows.
            guard let progress, swipe.isMoving, !swipe.isLed else { return }
            moved(progress)
        }
        .onScrollPhaseChange { _, phase in
            swipe.isRowHeld = phase == .tracking || phase == .interacting || phase == .decelerating
            guard swipe.drag == nil else { return }
            // Caught by the row while it was landing.
            if swipe.isRowHeld { swipe.landing = nil }
            guard swipe.landing == nil else { return }
            swipe.isMoving = phase != .idle
            if phase == .idle { rested() }
        }
        .scrollIndicators(.hidden)
        // A card turning over comes nearer than its frame.
        .scrollClipDisabled()
        .frame(height: place.size.height)
    }
}

/// Apple's landing, one card further at most however hard the flick (owner, 30 Dec 2026: "one swipe shoudl only swipe 1
/// card"). It would also round every step that a swipe on the activity asks for, so it
/// stands aside while that one leads.
private struct LandsOnACard: ScrollTargetBehavior {
    let isLed: Bool

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        guard !isLed else { return }
        ViewAlignedScrollTargetBehavior(limitBehavior: .alwaysByOne).updateTarget(&target, context: context)
    }
}

import SwiftUI

/// The wallet at the bottom of Settings, as the app's logo (owner, 30 Dec 2026): closed, with its cards a little out as
/// on the main page, and a tap brings them up. Another tap puts them back. Its cards are the icon's, with no bank's mark.
struct LogoWallet: View {
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let cards: [CreditCard.Art] = [.regaliaGold, .millennia, .swiggy]
    /// Small, as a logo is (owner, 30 Dec 2026). With the room it has open, there is still 70 points of height to tap.
    private static let scale = 72 / WalletPose.width

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22)) { isOpen.toggle() }
        } label: {
            WalletArt(
                cards: Self.cards, pose: isOpen ? .open(Self.cards.count) : .closed(Self.cards.count), plain: true,
                scale: Self.scale, isOpen: isOpen
            ) { EmptyView() }
            // The room it has open, so nothing moves as the cards come up.
            .frame(height: WalletPose.open(Self.cards.count).height * Self.scale, alignment: .bottom)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isOpen ? "Close wallet" : "Open wallet")
        .sensoryFeedback(.impact(weight: .light), trigger: isOpen)
    }
}

import Foundation

/// Where the first screen (`SignUpView`) has its wallet, worked out for a page without that screen's words and button:
/// the main page, and the page that connects Gmail. All three give `page` the same size, the screen inside its safe
/// area, so the wallet is in one place on all of them and one page can follow another with the wallet standing still.
nonisolated struct WalletPlace: Equatable, Sendable {
    let width: CGFloat
    /// The wallet's height when open.
    let height: CGFloat
    /// The space above the open wallet.
    let top: CGFloat

    /// The Apple button and the space under it.
    private static let button: CGFloat = 54 + 40
    /// The name and its line, with the space under them.
    private static let words: CGFloat = 107 + 26
    private static let widest: CGFloat = 340

    init(in page: CGSize, sides: CGFloat, cards: Int) {
        let open = WalletPose.open(cards).height / WalletPose.width
        let room = max(300, page.height - Self.button - Self.words)
        width = max(200, min(Self.widest, page.width - sides * 2, (room - 24) / open))
        height = open * width
        top = max(0, room - height) * 0.68
    }
}

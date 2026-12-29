import SwiftUI

/// Three cards drop into the leather wallet, then the wallet moves to its place on the first screen (`SplashTimeline`).
/// It starts as the launch picture, the empty wallet in the middle of the screen, and ends as that screen's own
/// wallet, so neither hand-over shows. Before sign-in the cards stop standing out of the wallet, as the first screen
/// has them (owner, 29 Dec 2026); on the main page they go all the way in. A tap skips it.
struct SplashView: View {
    let cards: [CreditCard.Art]
    /// The first screen's wallet, in the window. Zero until it is laid out.
    let home: CGRect
    /// The cards stay out of the wallet.
    let opens: Bool
    let settle: () -> Void
    let finish: () -> Void

    @State private var start: Date?

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation) { context in
                let time = start.map { context.date.timeIntervalSince($0) } ?? 0
                wallet(at: time, in: proxy.size)
            }
        }
        .ignoresSafeArea()
        .contentShape(.rect)
        // The wallet is not yet where the first screen has it, so after a skip that screen fades in.
        .onTapGesture { withAnimation(.easeOut(duration: 0.25)) { finish() } }
        .accessibilityHidden(true)
        .task {
            start = .now
            do {
                try await Task.sleep(for: .seconds(SplashTimeline.settleStart))
                settle()
                try await Task.sleep(for: .seconds(SplashTimeline.length - SplashTimeline.settleStart))
                finish()
            } catch {
                // Skipped: the view is gone.
            }
        }
    }

    private func wallet(at time: Double, in screen: CGSize) -> some View {
        let closed = WalletPose.closed(cards.count)
        let end = opens ? WalletPose.open(cards.count) : closed
        // The launch picture has the empty pocket where the closed wallet's would be, in the middle of the screen. The
        // pocket stays there while the cards fall, whichever way they end.
        let pocket = (screen.height - closed.height) / 2 + closed.pocket
        let middle = CGRect(
            x: (screen.width - WalletPose.width) / 2, y: pocket - end.pocket,
            width: WalletPose.width, height: end.height)
        let part = SplashTimeline.settled(at: time)
        let target = home == .zero ? middle : home
        let scale = mix(1, target.width / WalletPose.width, part)
        let press = SplashTimeline.press(at: time)

        // From just above the top of the screen.
        let above = -(middle.minY + WalletPose.card.height + 20)
        var pose = end
        for index in pose.cards.indices {
            pose.cards[index] =
                mix(above, end.cards[index], SplashTimeline.fallen(index, at: time)) + press * 0.6
        }
        return WalletArt(
            cards: cards, pose: pose, scale: scale,
            light: cards.indices.map { SplashTimeline.light($0, at: time) },
            tilt: cards.indices.map { SplashTimeline.tilt($0, at: time) }, press: press, shadow: part
        ) { EmptyView() }
        .offset(x: mix(middle.minX, target.minX, part), y: mix(middle.minY, target.minY, part))
    }

    private func mix(_ from: CGFloat, _ to: CGFloat, _ part: Double) -> CGFloat { from + (to - from) * part }
}

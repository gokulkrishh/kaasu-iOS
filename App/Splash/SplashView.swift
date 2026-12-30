import SwiftUI

/// Three cards drop into the leather wallet, then the wallet moves to its place on the first screen (`SplashTimeline`).
/// It starts as the launch picture, the empty wallet in the middle of the screen, and ends as that screen's own
/// wallet, so neither hand-over shows. The cards land as a stack standing out of the wallet, each a little lower than
/// the last (owner, 29 Dec 2026), and slide in later. On the way to home nothing falls: the owner's cards are in the
/// wallet from the first frame (owner, 30 Dec 2026). A tap skips it, but not that short move.
struct SplashView: View {
    enum Ending {
        /// The first screen: plain cards, with no bank's mark, standing out of the wallet.
        case open
        /// Home: the owner's own cards, tucked in from the start. The wallet only moves to its place.
        case closed
        /// A page with no wallet to end on. No card falls: the launch picture's empty wallet fades out.
        case fade
    }

    let cards: [CreditCard.Art]
    /// The first screen's wallet, in the window. Zero until it is laid out.
    let home: CGRect
    let ending: Ending
    let settle: () -> Void
    let finish: () -> Void

    @State private var start: Date?
    /// How many cards are in the wallet, for the tap that is felt as each one lands.
    @State private var landed = 0

    private var motion: SplashTimeline.Motion { .init(falls: ending == .open) }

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
        // On the way to home there is nothing to skip: the move is under half a second, and home's wallet can only take
        // over once this one is in its place.
        .onTapGesture {
            guard ending != .closed else { return }
            withAnimation(.easeOut(duration: 0.25)) { finish() }
        }
        .accessibilityHidden(true)
        .sensoryFeedback(trigger: landed) { _, count in
            .impact(flexibility: .solid, intensity: SplashTimeline.strength(count - 1))
        }
        .task {
            guard ending != .fade else {
                withAnimation(.easeOut(duration: 0.35)) { finish() }
                return
            }
            start = .now
            let clock = ContinuousClock()
            let began = clock.now
            do {
                for (card, landing) in motion.landings.enumerated() {
                    try await clock.sleep(until: began + .seconds(landing))
                    landed = card + 1
                }
                try await clock.sleep(until: began + .seconds(motion.settleStart))
                settle()
                try await clock.sleep(until: began + .seconds(motion.length))
                finish()
            } catch {
                // Skipped: the view is gone.
            }
        }
    }

    private func wallet(at time: Double, in screen: CGSize) -> some View {
        let closed = WalletPose.closed(cards.count)
        let end = ending == .open ? WalletPose.open(cards.count) : closed
        // The launch picture has the empty pocket where the closed wallet's would be, in the middle of the screen. The
        // pocket stays there while the cards fall, whichever way they end.
        let pocket = (screen.height - closed.height) / 2 + closed.pocket
        let middle = CGRect(
            x: (screen.width - WalletPose.width) / 2, y: pocket - end.pocket,
            width: WalletPose.width, height: end.height)
        let part = motion.settled(at: time)
        let target = home == .zero ? middle : home
        let scale = mix(1, target.width / WalletPose.width, part)
        let press = motion.press(at: time)

        // From just above the top of the screen.
        let above = -(middle.minY + WalletPose.card.height + 20)
        var pose = end
        for index in pose.cards.indices {
            pose.cards[index] =
                mix(above, end.cards[index], motion.fallen(index, at: time)) + press * 0.6
        }
        return WalletArt(
            cards: cards, pose: pose, plain: ending == .open, scale: scale,
            tilt: cards.indices.map { motion.tilt($0, at: time) }, press: press, shadow: part
        ) { EmptyView() }
        .offset(x: mix(middle.minX, target.minX, part), y: mix(middle.minY, target.minY, part))
    }

    private func mix(_ from: CGFloat, _ to: CGFloat, _ part: Double) -> CGFloat { from + (to - from) * part }
}

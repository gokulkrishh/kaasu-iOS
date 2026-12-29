import SwiftUI

/// Three cards drop into the leather wallet, then the wallet moves to its place on the main screen (`SplashTimeline`).
/// It starts as the launch picture, the empty wallet in the middle of the screen, and ends as the main screen's own
/// wallet, so neither hand-over shows. A tap skips it.
struct SplashView: View {
    let cards: [CreditCard.Art]
    /// The main screen's wallet, in the window. Zero until it is laid out.
    let home: CGRect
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
        .onTapGesture(perform: finish)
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
        let middle = CGRect(
            x: (screen.width - WalletPose.width) / 2, y: (screen.height - closed.height) / 2,
            width: WalletPose.width, height: closed.height)
        let part = SplashTimeline.settled(at: time)
        let target = home == .zero ? middle : home
        let scale = mix(1, target.width / WalletPose.width, part)
        let press = SplashTimeline.press(at: time)

        // From just above the top of the screen.
        let above = -(middle.minY + WalletPose.card.height + 20)
        var pose = closed
        for index in pose.cards.indices {
            pose.cards[index] =
                mix(above, closed.cards[index], SplashTimeline.fallen(index, at: time)) + press * 0.6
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

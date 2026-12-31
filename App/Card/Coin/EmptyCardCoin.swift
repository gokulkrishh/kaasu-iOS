import SwiftUI

/// The delight on the page of a card with no spending (owner, 31 Dec 2026: "add some little delight here pls. think of
/// something", then "Yes, build it"): one unspent brass coin. It rolls in once, when the page has come to rest on the card,
/// wobbles and lies down over the words. A tap tosses it, and it lands on either side. Tipping the iPhone moves the light on
/// it, as on the wallet. With the coin lying still and the iPhone too, nothing is drawn again.
///
/// `CoinMotion` says where it is, by the clock, and `brassCoin` draws it.
struct EmptyCardCoin: View {
    let place: EmptyCardPlace
    /// Its card is in front and the page isn't being searched.
    let isInFront: Bool

    @State private var motion = CoinMotion()
    @State private var isMoving = false
    @State private var tosses = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The page is still coming in when it appears. At 0.45 the coin was cut at the left edge of a page not yet still.
    private static let waits = Duration.seconds(0.7)

    var body: some View {
        TimelineView(.animation(paused: !isMoving)) { timeline in
            let now = isMoving ? timeline.date.timeIntervalSinceReferenceDate : .greatestFiniteMagnitude
            let felt = motion.felt(by: now)
            CoinPicture(pose: motion.pose(at: now), radius: place.radius)
                .sensoryFeedback(trigger: felt.count) { before, after in
                    // Back at 0 for the next toss is no tap.
                    isMoving && after > before ? .impact(flexibility: .rigid, intensity: felt.strength) : nil
                }
        }
        .allowsHitTesting(false)
        // With Reduce Motion a tap fades to the other side.
        .id(reduceMotion ? tosses : 0)
        .transition(.opacity)
        .overlay {
            // The coin as it lies, and never less than 44 points tall.
            Color.clear
                .frame(width: place.radius * 2, height: max(44, place.radius * 1.7))
                .contentShape(.ellipse)
                .onTapGesture(perform: toss)
                .allowsHitTesting(isInFront)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: tosses)
        .task(id: isInFront) { await arrive() }
        .task(id: motion) { await settle() }
        // The words under it say it all.
        .accessibilityHidden(true)
    }

    private func arrive() async {
        guard isInFront, !motion.hasArrived else { return }
        guard !reduceMotion else { return motion.lieThere() }
        try? await Task.sleep(for: Self.waits)
        guard !Task.isCancelled else { return }
        motion.arrive(at: Date.now.timeIntervalSinceReferenceDate)
        isMoving = true
    }

    /// Stops the clock once the coin lies still.
    private func settle() async {
        guard isMoving, let ends = motion.ends else { return }
        try? await Task.sleep(for: .seconds(max(0, ends - Date.now.timeIntervalSinceReferenceDate) + 0.05))
        guard !Task.isCancelled else { return }
        isMoving = false
    }

    private func toss() {
        guard !reduceMotion else {
            return withAnimation(.easeOut(duration: 0.3)) {
                motion.turnOver()
                tosses += 1
            }
        }
        // A real toss: nobody knows the side. A low one turns over fewer times.
        let turns = (place.toss > 1.5 ? 5 : 3) + Int.random(in: 0...1)
        let now = Date.now.timeIntervalSinceReferenceDate
        guard motion.toss(at: now, halfTurns: turns, height: place.toss) else { return }
        isMoving = true
        tosses += 1
    }
}

/// The coin in one moment, on a clear ground as wide as the page. The middle of the view is where it rests.
private struct CoinPicture: View {
    /// Nil draws nothing.
    let pose: CoinPose?
    let radius: Double

    @Environment(\.displayScale) private var displayScale

    /// Room for a toss over the coin, and for its mirror image under it.
    private static let height: CGFloat = 290

    var body: some View {
        if let pose {
            let tilt = Tilt.shared.turn
            GeometryReader { proxy in
                Color.white.colorEffect(
                    ShaderLibrary.brassCoin(
                        .float2(proxy.size.width / 2, proxy.size.height / 2), .float(radius), .float(displayScale),
                        pose.middle.argument, pose.right.argument, pose.up.argument, pose.front.argument,
                        .float2(tilt), .image(Image(.coinFaces))))
            }
            .frame(height: Self.height)
        } else {
            Color.clear.frame(height: Self.height)
        }
    }
}

extension CoinPose.Vector {
    fileprivate var argument: Shader.Argument { .float3(x, y, z) }
}

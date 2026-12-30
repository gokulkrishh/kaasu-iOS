import SwiftUI

/// The one movement of the cards and their activity, whichever of the two is swiped. It changes in every frame of a swipe,
/// and only `TravelsWithCard` and `CardsRow` read it, so nothing else is built again.
@Observable
final class CardSwipe {
    /// Where the row of cards stands: 0 with the first card in front, 1 with the second.
    var progress: Double
    /// Moves the row when it is the activity that is swiped.
    var row = ScrollPosition()
    /// The row is being swiped, or is settling after it.
    @ObservationIgnored var isMoving = false
    /// The finger is on the row, or has just thrown it.
    @ObservationIgnored var isRowHeld = false
    /// The swipe on the activity, while the finger is down: the card it began on, and where the row was.
    @ObservationIgnored var drag: (card: Int, start: Double)? { didSet { lead() } }
    /// What follows such a swipe.
    @ObservationIgnored var landing: Landing? { didSet { lead() } }
    /// The activity leads and the row follows, until it has landed.
    private(set) var isLed = false
    @ObservationIgnored private var frames: Frames?

    /// The card in front, or on its way there.
    var card: Int { landing?.card ?? Int(progress.rounded()) }

    /// The glide to a card once the finger has let go of the activity.
    struct Landing: Equatable {
        let card: Int
        let from: Double
        /// The finger's speed, as a part of the way a second.
        let push: Double
        let began: Date

        private static let spring = Spring.smooth(duration: ListSwipe.landing)

        /// Where it is by now, and exactly on the card at the end.
        func progress(at now: Date) -> Double {
            let way = Double(card) - from
            let time = max(0, now.timeIntervalSince(began))
            let progress = from + Self.spring.value(target: way, initialVelocity: push * way, time: time)
            return time >= ListSwipe.landing * 2 || abs(Double(card) - progress) < 0.0005 ? Double(card) : progress
        }
    }

    private func lead() {
        let leads = drag != nil || landing != nil
        if isLed != leads { isLed = leads }
    }

    /// Glides to a card, frame by frame, as the finger moved it. `step` is given where it is.
    func land(_ landing: Landing, step: @escaping (Double) -> Void, landed: @escaping () -> Void) {
        self.landing = landing
        frames = Frames { [weak self] in
            // Caught on the way, by a finger on the activity or on the row.
            guard let self, self.landing == landing else { return false }
            let progress = landing.progress(at: .now)
            step(progress)
            guard progress == Double(landing.card) else { return true }
            landed()
            return false
        }
    }
    /// How far down the page is.
    @ObservationIgnored var scrolled: CGFloat = 0

    init(progress: Double) { self.progress = progress }
}

/// Calls `step` before every frame, until it says false.
private final class Frames: NSObject {
    private let step: () -> Bool

    init(step: @escaping () -> Bool) {
        self.step = step
        super.init()
        let link = CADisplayLink(target: self, selector: #selector(next))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
    }

    @objc private func next(_ link: CADisplayLink) {
        if !step() { link.invalidate() }
    }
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

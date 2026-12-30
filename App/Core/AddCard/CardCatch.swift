import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// The four corners of a card in the camera's picture, in parts of its width and height from the top left.
nonisolated struct CardQuad: Equatable, Sendable {
    var topLeft: CGPoint
    var topRight: CGPoint
    var bottomRight: CGPoint
    var bottomLeft: CGPoint

    var corners: [CGPoint] { [topLeft, topRight, bottomRight, bottomLeft] }

    /// From four corners in any order. A long side is the top, the upper one of the two, so a card held upright in the
    /// picture comes out lying down. Nil when the shape isn't a card's. `size` is the picture's, in pixels.
    init?(corners: [CGPoint], in size: CGSize) {
        guard corners.count == 4 else { return nil }
        let middle = CGPoint(x: corners.map(\.x).reduce(0, +) / 4, y: corners.map(\.y).reduce(0, +) / 4)
        // Clockwise as seen, as y goes down.
        let round = corners.sorted {
            atan2(($0.y - middle.y) * size.height, ($0.x - middle.x) * size.width)
                < atan2(($1.y - middle.y) * size.height, ($1.x - middle.x) * size.width)
        }
        func side(_ index: Int) -> CGFloat {
            let from = round[index % 4]
            let to = round[(index + 1) % 4]
            return hypot((to.x - from.x) * size.width, (to.y - from.y) * size.height)
        }
        let (even, odd) = (side(0) + side(2), side(1) + side(3))
        guard min(even, odd) > 0 else { return nil }
        // A real card is 1.586. Seen at a slant it is less or more.
        guard (1.3...1.95).contains(max(even, odd) / min(even, odd)) else { return nil }
        // Opposite sides are much alike unless the camera is far off to one side.
        for index in 0..<2 where !(0.72...1.39).contains(side(index) / max(side(index + 2), 1)) { return nil }
        let long = even > odd ? [0, 2] : [1, 3]
        func height(_ index: Int) -> CGFloat { round[index].y + round[(index + 1) % 4].y }
        func left(_ index: Int) -> CGFloat { round[index].x + round[(index + 1) % 4].x }
        // For a card standing upright both long sides are at one height: its right side becomes the top.
        let isUpright = abs(height(long[0]) - height(long[1])) < abs(left(long[0]) - left(long[1]))
        let isFirst = isUpright ? left(long[0]) > left(long[1]) : height(long[0]) < height(long[1])
        let top = isFirst ? long[0] : long[1]
        self.init(
            topLeft: round[top], topRight: round[(top + 1) % 4], bottomRight: round[(top + 2) % 4],
            bottomLeft: round[(top + 3) % 4])
    }

    init(topLeft: CGPoint, topRight: CGPoint, bottomRight: CGPoint, bottomLeft: CGPoint) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomRight = bottomRight
        self.bottomLeft = bottomLeft
    }

    /// How much of the picture's width the card takes.
    var width: CGFloat { (corners.map(\.x).max() ?? 0) - (corners.map(\.x).min() ?? 0) }

    var isInside: Bool { corners.allSatisfy { (0.005...0.995).contains($0.x) && (0.005...0.995).contains($0.y) } }

    /// The furthest any corner is from its place in the other, in parts of the card's width.
    func distance(to other: CardQuad) -> CGFloat {
        let steps = zip(corners, other.corners).map { hypot($0.x - $1.x, $0.y - $1.y) }
        return (steps.max() ?? 0) / max(width, 0.01)
    }

    /// Where the camera's picture puts it on a view it fills, cut off evenly at the sides or at the top and bottom.
    func placed(from picture: CGSize, filling view: CGSize) -> CardQuad {
        let scale = max(view.width / max(picture.width, 1), view.height / max(picture.height, 1))
        let shown = CGSize(width: picture.width * scale, height: picture.height * scale)
        func place(_ point: CGPoint) -> CGPoint {
            CGPoint(
                x: point.x * shown.width - (shown.width - view.width) / 2,
                y: point.y * shown.height - (shown.height - view.height) / 2)
        }
        return CardQuad(
            topLeft: place(topLeft), topRight: place(topRight), bottomRight: place(bottomRight),
            bottomLeft: place(bottomLeft))
    }
}

/// A card's face in 24 by 15 colours, enough to tell its front from its back.
nonisolated struct CardGlance: Equatable, Sendable {
    static let width = 24
    static let height = 15
    let pixels: CardPixels

    /// How much of the card is washed out by a reflection, 0 to 1.
    var glare: Double {
        let white = stride(from: 0, to: pixels.bytes.count, by: 4).count { at in
            pixels.bytes[at] > 249 && pixels.bytes[at + 1] > 249 && pixels.bytes[at + 2] > 249
        }
        return Double(white) / Double(pixels.width * pixels.height)
    }

    /// How different two faces are, 0 to 1. A card turned half round is the same side, so the nearer way counts.
    func difference(from other: CardGlance) -> Double {
        guard pixels.bytes.count == other.pixels.bytes.count else { return 1 }
        let count = pixels.width * pixels.height
        var (straight, turned) = (0, 0)
        for index in 0..<count {
            for channel in 0..<3 {
                let value = Int(pixels.bytes[index * 4 + channel])
                straight += abs(value - Int(other.pixels.bytes[index * 4 + channel]))
                turned += abs(value - Int(other.pixels.bytes[(count - 1 - index) * 4 + channel]))
            }
        }
        return Double(min(straight, turned)) / Double(count * 3 * 255)
    }
}

/// Watches the camera for a card and says when to take its picture: once it is close, whole and held for a moment. A
/// hand that shakes only makes it a little slower. The line round the card closes as it waits (`progress`).
nonisolated struct CardCatch: Sendable {
    enum Advice: Equatable, Sendable { case none, closer, further, glare, otherSide, darkerPlace }

    /// What to do with a frame.
    enum Verdict: Equatable, Sendable {
        /// Nothing: there is no card in it, or not one to take. Pictures kept so far are of no use any more.
        case no
        /// Nothing, but the ones kept so far are still good.
        case skip
        /// Keep it, if it is the sharpest so far.
        case keep
        /// The same, and the sharpest is now the picture.
        case take
    }

    /// Where the card is, held still for the line round it. Nil when there is none.
    var quad: CardQuad? { steady.quad }
    /// How far the line round the card has closed, 0 to 1.
    private(set) var progress = 0.0
    private(set) var advice = Advice.none

    /// The side already taken, which must not be taken again as the other one.
    let taken: CardGlance?

    private var steady = SteadyQuad()
    private var before: CardQuad?
    private var began: Double?
    private var last: Double?
    private var seenAt: Double?
    private var glareSince: Double?
    private var blurredSince: Double?

    /// How long the card is held.
    static let hold = 0.75
    /// How long it waits for a reflection to go before it takes the picture anyway: a white card looks the same.
    static let glarePatience = 3.0
    /// How long it waits for the camera to say it is in focus. In a hand that shakes it may never say so.
    static let focusPatience = 1.2
    /// With no card found for this long, it says what helps.
    static let searching = 6.0

    init(taken: CardGlance? = nil) { self.taken = taken }

    /// One look through the camera, at `time` in seconds.
    mutating func look(_ found: CardQuad?, glance: CardGlance?, isFocused: Bool, at time: Double) -> Verdict {
        let step = min(time - (last ?? time), 0.2)
        last = time
        if began == nil { began = time }
        let isTheCard = steady.follow(glance == nil ? nil : found, at: time)
        guard steady.quad != nil else {
            before = nil
            advice = time - (seenAt ?? began ?? time) > Self.searching ? .darkerPlace : .none
            glareSince = nil
            blurredSince = nil
            progress = 0
            return .no
        }
        // A frame without the card, or with something else in it, changes nothing.
        guard isTheCard, let found, let glance else {
            if let found { before = found }
            return .skip
        }
        let moved = before.map { found.distance(to: $0) } ?? 0
        before = found
        seenAt = time

        if let taken, glance.difference(from: taken) < 0.05 { return wait(.otherSide) }
        if !found.isInside { return wait(.further) }
        if found.width < 0.5 { return wait(.closer) }
        if glance.glare > 0.06 {
            let since = glareSince ?? time
            glareSince = since
            if time - since < Self.glarePatience { return wait(.glare) }
        } else {
            glareSince = nil
        }
        advice = .none
        if isFocused {
            blurredSince = nil
        } else {
            let since = blurredSince ?? time
            blurredSince = since
            if time - since < Self.focusPatience { return .skip }
        }
        // A hand is never quite still. The line waits through a larger movement and never goes back for one: the
        // sharpest of the frames is the one taken.
        guard moved < 0.07 else { return .skip }
        progress = min(1, progress + step / Self.hold)
        return progress >= 1 ? .take : .keep
    }

    private mutating func wait(_ advice: Advice) -> Verdict {
        self.advice = advice
        progress = 0
        return .no
    }
}

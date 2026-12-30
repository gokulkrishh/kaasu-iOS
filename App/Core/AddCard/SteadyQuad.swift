import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// Holds the line round the card still. What is found in each frame jumps about by a few pixels, now and then lands on
/// something else (a chip's edge, the table), and is missed at times. None of that is the card moving.
nonisolated struct SteadyQuad: Sendable {
    /// Where the line is. Nil when there has been no card for a while.
    private(set) var quad: CardQuad?

    private var recent: [CardQuad] = []
    private var strays = 0
    private var seenAt = 0.0
    private var last = 0.0

    /// Frames that show no card, or something else, don't count for this long.
    static let patience = 0.5
    /// Further than this in one frame is something else, unless it stays there.
    static let jump: CGFloat = 0.12
    private static let window = 5

    /// One frame. False when what was found isn't where the card is, and so isn't to be trusted.
    mutating func follow(_ found: CardQuad?, at time: Double) -> Bool {
        let frames = min(max(time - last, 0), 0.2) * 15
        last = time
        guard let found else {
            if quad != nil, time - seenAt > Self.patience { forget() }
            return false
        }
        guard let shown = quad else {
            begin(with: found, at: time)
            return true
        }
        if found.distance(to: shown) > Self.jump {
            strays += 1
            // Several in a row: the card, or the phone, has really moved.
            if strays >= 3 { begin(with: found, at: time) }
            return false
        }
        strays = 0
        seenAt = time
        recent.append(found)
        if recent.count > Self.window { recent.removeFirst() }
        // The middle one of the last few, so that one that is off counts for nothing.
        let settled = Self.middle(of: recent)
        // Follows a real movement at once, and hardly moves for a small one.
        let isMoving = settled.distance(to: shown) > 0.035
        let aim = isMoving ? found : settled
        let away = aim.distance(to: shown)
        let share = min(max((away - 0.008) / 0.06, 0.06), 0.7)
        quad = shown.moved(towards: aim, by: 1 - pow(1 - share, max(frames, 0.2)))
        return true
    }

    private mutating func begin(with found: CardQuad, at time: Double) {
        quad = found
        recent = [found]
        strays = 0
        seenAt = time
    }

    private mutating func forget() {
        quad = nil
        recent = []
        strays = 0
    }

    private static func middle(of quads: [CardQuad]) -> CardQuad {
        func middle(_ corner: KeyPath<CardQuad, CGPoint>) -> CGPoint {
            let x = quads.map { $0[keyPath: corner].x }.sorted()
            let y = quads.map { $0[keyPath: corner].y }.sorted()
            return CGPoint(
                x: (x[(x.count - 1) / 2] + x[x.count / 2]) / 2, y: (y[(y.count - 1) / 2] + y[y.count / 2]) / 2)
        }
        return CardQuad(
            topLeft: middle(\.topLeft), topRight: middle(\.topRight), bottomRight: middle(\.bottomRight),
            bottomLeft: middle(\.bottomLeft))
    }
}

nonisolated extension CardQuad {
    func moved(towards other: CardQuad, by share: CGFloat) -> CardQuad {
        func step(_ from: CGPoint, _ to: CGPoint) -> CGPoint {
            CGPoint(x: from.x + (to.x - from.x) * share, y: from.y + (to.y - from.y) * share)
        }
        return CardQuad(
            topLeft: step(topLeft, other.topLeft), topRight: step(topRight, other.topRight),
            bottomRight: step(bottomRight, other.bottomRight), bottomLeft: step(bottomLeft, other.bottomLeft))
    }
}

/// Chooses pictures from the time a card is held: the sharpest of each fifth of it, so that they are spread out and a
/// reflection has had time to move.
nonisolated struct SharpestFrames<Picture> {
    static var count: Int { 5 }

    private var parts: [Int: (picture: Picture, sharpness: Double)] = [:]

    init() {}

    var isEmpty: Bool { parts.isEmpty }

    /// `progress` is how much of the time has passed, 0 to 1. The picture is only made when it is wanted.
    mutating func offer(_ sharpness: Double, at progress: Double, _ picture: () -> Picture?) {
        let part = min(max(Int(progress * Double(Self.count)), 0), Self.count - 1)
        guard sharpness > (parts[part]?.sharpness ?? 0), let picture = picture() else { return }
        parts[part] = (picture, sharpness)
    }

    /// The sharpest first. One much less sharp than that is left out.
    var sorted: [Picture] {
        let all = parts.values.sorted { $0.sharpness > $1.sharpness }
        return all.filter { $0.sharpness > all[0].sharpness * 0.5 }.map(\.picture)
    }
}

nonisolated extension CardPixels {
    /// How sharp a picture is: how much each pixel differs from the ones beside and under it. Only pictures of the same
    /// card at the same size can be compared.
    var sharpness: Double {
        guard width > 2, height > 2 else { return 0 }
        func light(_ x: Int, _ y: Int) -> Int {
            let at = (y * width + x) * 4
            return Int(bytes[at]) * 3 + Int(bytes[at + 1]) * 6 + Int(bytes[at + 2])
        }
        var sum = 0
        // Not the edge, where the table may show.
        for y in (height / 12)..<(height * 11 / 12) {
            for x in (width / 12)..<(width * 11 / 12) {
                let here = light(x, y)
                let (across, down) = (light(x + 1, y) - here, light(x, y + 1) - here)
                sum += across * across + down * down
            }
        }
        return Double(sum) / Double(width * height)
    }
}

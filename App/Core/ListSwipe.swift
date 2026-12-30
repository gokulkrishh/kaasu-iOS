/// The arithmetic of a sideways swipe on a card's activity, which moves the cards as a swipe on them does (owner, 30 Dec
/// 2026). Progress is as in `FrontCard`: 0 is the first card, 1 the second. A swipe goes one card at most.
nonisolated enum ListSwipe {
    /// Points a second. Slower than this, letting go lands on the nearest card.
    static let flick = 300.0

    /// Only a clearly sideways movement, and only towards a card. Anything else is left to the page and to going back.
    static func begins(x: Double, y: Double, card: Int, count: Int) -> Bool {
        guard abs(x) >= abs(y) * 1.5, x != 0 else { return false }
        return x < 0 ? card < count - 1 : card > 0
    }

    /// `card` is the one the swipe began on, and `start` how far along the row was then. The rows are a page wide each, so
    /// they stay under the finger.
    static func progress(start: Double, card: Int, moved: Double, width: Double, count: Int) -> Double {
        guard width > 0 else { return start }
        return min(max(start - moved / width, Double(max(card - 1, 0))), Double(min(card + 1, count - 1)))
    }

    /// The card that letting go lands on. `speed` is the finger's, below 0 when it goes left. A flick goes on from the card
    /// the swipe began on, also when that one was still landing. One that turns back only undoes the swipe.
    static func target(start: Double, card: Int, progress: Double, speed: Double, count: Int) -> Int {
        guard abs(speed) >= flick else { return Int(progress.rounded()) }
        let next = speed < 0 ? card + 1 : card - 1
        let isOnward = speed < 0 ? progress > start : progress < start
        guard isOnward, (0..<count).contains(next) else {
            return Int(speed < 0 ? progress.rounded(.up) : progress.rounded(.down))
        }
        return next
    }

    /// How long the glide to the card takes, in seconds.
    static let landing = 0.35

    /// The speed the glide begins with, as a part of the way a second, so the rows don't slow down as the finger lets go. No
    /// more than what the glide can stop without passing the card, and never away from it.
    static func push(from progress: Double, to card: Int, speed: Double, width: Double) -> Double {
        let way = Double(card) - progress
        guard way != 0, width > 0 else { return 0 }
        return min(max(-speed / width / way, 0), 2 * .pi / landing)
    }
}

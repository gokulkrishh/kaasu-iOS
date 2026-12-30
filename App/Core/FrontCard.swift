/// Which card is in front in the row on a card's page.
nonisolated enum FrontCard {
    /// The front card with the row this far along: 0 is the first card, 1 the second. It changes a little past half way,
    /// so a finger resting there doesn't make the page's numbers go back and forth. Nil for a row with no cards.
    static func next(after front: Int, progress: Double, count: Int) -> Int? {
        guard count > 0 else { return nil }
        let nearest = abs(progress - Double(front)) > 0.55 ? Int(progress.rounded()) : front
        return min(max(nearest, 0), count - 1)
    }

    /// The card that takes the front once the one at `index` is taken out of a row of `count` (owner, 30 Dec 2026: "It
    /// should move to the next card"): the one after it, or the one before it when it was the last. Nil when it was the
    /// only card, or isn't in the row.
    static func afterRemoving(_ index: Int, of count: Int) -> Int? {
        guard count > 1, (0..<count).contains(index) else { return nil }
        return index < count - 1 ? index + 1 : index - 1
    }
}

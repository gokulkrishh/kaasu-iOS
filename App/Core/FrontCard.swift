/// Which card is in front in the row on a card's page.
nonisolated enum FrontCard {
    /// The front card with the row this far along: 0 is the first card, 1 the second. It changes a little past half way,
    /// so a finger resting there doesn't make the page's numbers go back and forth. Nil for a row with no cards.
    static func next(after front: Int, progress: Double, count: Int) -> Int? {
        guard count > 0 else { return nil }
        let nearest = abs(progress - Double(front)) > 0.55 ? Int(progress.rounded()) : front
        return min(max(nearest, 0), count - 1)
    }
}

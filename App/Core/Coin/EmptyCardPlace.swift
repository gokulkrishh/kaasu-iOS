import Foundation

/// Where the coin and the words stand in the empty space of a card's page. Points, from the middle of the space.
nonisolated struct EmptyCardPlace: Equatable, Sendable {
    /// The coin, from edge to edge, is twice this.
    let radius: Double
    /// The coin's middle over the middle of the space, and the words' under it: together they stand in the middle.
    let coin: Double
    let words: Double
    /// How high a toss goes, in the coin's radius, so it stays under the Activity row.
    let toss: Double

    /// From the top of the space down to the bottom of the coin, which is as far as a tap has to reach.
    let reach: Double

    /// Nil where the space is too low for a coin: the words stand there alone.
    init?(room: Double) {
        guard room >= 150 else { return nil }
        let scale = min(1, max(0.7, room / 300))
        radius = 50 * scale
        coin = 42 * scale
        words = 32 * scale
        // The page is seen from 44 degrees over the table, so a height looks 0.72 as tall.
        let over = room / 2 - coin - radius
        toss = min(CoinMotion.height, max(0.8, over / (radius * 0.72)))
        reach = room / 2 - coin + radius
    }
}

import Foundation

/// When a band of light crosses the cards: once each time the wallet is turned, or the phone tipped, to the left
/// (owner, 29 Dec 2026). It waits for the turn to come back to about level before it plays again, so it doesn't flicker
/// while the turn hangs near the edge.
nonisolated struct LeftGlint: Equatable, Sendable {
    /// Seconds for the light to cross one card, and how much later each card's starts than the one before.
    static let crossing = 1.4
    static let apart = 0.1

    /// In the shaders' measure of a turn, where 1 is 40 degrees and left is below 0: 8 degrees, and back within 2.
    private static let left = -0.2
    private static let level = 0.05

    private var isReady = true
    private var ends = -Double.infinity

    /// Takes the turn sideways at a time in seconds. True when the light should cross `cards` cards now.
    mutating func plays(at turn: Double, time: Double, cards: Int) -> Bool {
        if abs(turn) <= Self.level { isReady = true }
        guard isReady, turn <= Self.left, time >= ends else { return false }
        isReady = false
        ends = time + Self.crossing + Self.apart * Double(max(cards - 1, 0))
        return true
    }
}

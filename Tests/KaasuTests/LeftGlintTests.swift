import Testing

@testable import Kaasu

struct LeftGlintTests {
    /// Which of these turns, each a turn and the second it comes at, start the light across three cards.
    private func plays(_ turns: [(turn: Double, time: Double)]) -> [Bool] {
        var glint = LeftGlint()
        return turns.map { glint.plays(at: $0.turn, time: $0.time, cards: 3) }
    }

    @Test func playsOnATurnToTheLeftOnly() {
        #expect(plays([(0, 0), (0.5, 1), (-0.1, 2), (-0.25, 3)]) == [false, false, false, true])
    }

    @Test func waitsForLevelBeforeItPlaysAgain() {
        let turns = [(-0.3, 0.0), (-0.6, 5), (-0.1, 6), (-0.3, 7), (-0.02, 8), (-0.3, 9)]
        #expect(plays(turns) == [true, false, false, false, false, true])
    }

    /// A quick flick back and forth doesn't start a second band while the first is still on the cards.
    @Test func neverPlaysTwoAtOnce() {
        #expect(plays([(-0.3, 0), (0, 0.4), (-0.3, 0.8), (-0.3, 1.7)]) == [true, false, false, true])
    }
}

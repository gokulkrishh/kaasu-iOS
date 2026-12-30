import Testing

@testable import Kaasu

struct FrontCardTests {
    /// The front card, how far along the row is, and the front card after it.
    @Test(arguments: [
        (0, 0.54, 0), (0, 0.56, 1), (1, 0.54, 1), (1, 0.44, 0), (0, 2, 2), (0, -0.7, 0), (2, 2.7, 2), (1, 1, 1),
    ])
    func theFrontCardChangesPastHalfWay(front: Int, progress: Double, expected: Int) {
        #expect(FrontCard.next(after: front, progress: progress, count: 3) == expected)
    }

    @Test func aRowWithNoCardsHasNoFront() {
        #expect(FrontCard.next(after: 0, progress: 0, count: 0) == nil)
    }

    /// The card taken out, how many there were, and the one that comes to the front: the one after it, and for the last
    /// card the one before.
    @Test(arguments: [(0, 4, 1), (2, 4, 3), (3, 4, 2), (0, 2, 1), (1, 2, 0), (4, 5, 3)])
    func theCardNextToARemovedOneComesToTheFront(removed: Int, count: Int, expected: Int) {
        #expect(FrontCard.afterRemoving(removed, of: count) == expected)
    }

    @Test func theOnlyCardHasNoneToMoveTo() {
        #expect(FrontCard.afterRemoving(0, of: 1) == nil)
        #expect(FrontCard.afterRemoving(0, of: 0) == nil)
        #expect(FrontCard.afterRemoving(4, of: 4) == nil)
        #expect(FrontCard.afterRemoving(-1, of: 4) == nil)
    }
}

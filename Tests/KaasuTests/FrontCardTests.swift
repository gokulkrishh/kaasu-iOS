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

    @Test("Once a card is removed the next one comes to the front")
    func afterRemoving() {
        #expect(FrontCard.afterRemoving(0, count: 4) == 0)
        #expect(FrontCard.afterRemoving(2, count: 4) == 2)
    }

    @Test("After the last card it is the one before")
    func afterRemovingTheLast() {
        #expect(FrontCard.afterRemoving(3, count: 4) == 2)
        #expect(FrontCard.afterRemoving(1, count: 2) == 0)
    }

    @Test("With no other card there is none")
    func afterRemovingTheOnlyOne() {
        #expect(FrontCard.afterRemoving(0, count: 1) == nil)
        #expect(FrontCard.afterRemoving(4, count: 4) == nil)
    }
}

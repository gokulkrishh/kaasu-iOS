import Testing

@testable import Kaasu

struct ListSwipeTests {
    @Test(arguments: [
        // To the next card, and to the one before.
        (-200.0, 20.0, 0, true), (200, 20, 1, true),
        // No card that way.
        (200, 20, 0, false), (-200, 20, 2, false),
        // Too slanted: the page scrolls.
        (-140, 100, 0, false), (-160, 100, 0, true), (0, 0, 1, false), (0, 300, 1, false),
    ])
    func beginsOnlySidewaysAndTowardsACard(x: Double, y: Double, card: Int, expected: Bool) {
        #expect(ListSwipe.begins(x: x, y: y, card: card, count: 3) == expected)
    }

    @Test func aLoneCardHasNoSwipe() {
        #expect(!ListSwipe.begins(x: -300, y: 0, card: 0, count: 1))
        #expect(!ListSwipe.begins(x: 300, y: 0, card: 0, count: 1))
    }

    /// Where it started, the card then, how far the finger went, and how far along it is.
    @Test(arguments: [
        (0.0, 0, -100.0, 0.25), (1, 1, 100, 0.75), (1, 1, -100, 1.25),
        // Not past the first or the last card, nor more than one from the start.
        (0, 0, 100, 0), (2, 2, -100, 2), (0, 0, -600, 1), (2, 2, 600, 1),
        // Caught while it was still landing on card 1.
        (0.75, 1, -100, 1),
    ])
    func theRowsStayUnderTheFinger(start: Double, card: Int, moved: Double, expected: Double) {
        #expect(ListSwipe.progress(start: start, card: card, moved: moved, width: 400, count: 3) == expected)
    }

    @Test(arguments: [
        (0.4, 0.0, 0), (0.6, 0, 1), (0.4, 299, 0),
        // A flick goes where it points, also back.
        (0.05, -400, 1), (0.95, 400, 0), (1.05, 400, 1), (1, -400, 1), (1.9, 400, 1),
    ])
    func lettingGoLandsOnACard(progress: Double, speed: Double, expected: Int) {
        #expect(ListSwipe.target(start: 1, card: 1, progress: progress, speed: speed, count: 3) == expected)
    }

    @Test func aFlickGoesOnFromACardThatIsStillLanding() {
        // On its way from 0 to 1, caught at 0.4 and flicked on.
        #expect(ListSwipe.target(start: 0.4, card: 1, progress: 0.8, speed: -900, count: 3) == 2)
        // Flicked back.
        #expect(ListSwipe.target(start: 0.4, card: 1, progress: 0.1, speed: 900, count: 3) == 0)
        // No card further on.
        #expect(ListSwipe.target(start: 1.4, card: 2, progress: 1.8, speed: -900, count: 3) == 2)
        // Pulled on and thrown back undoes the swipe.
        #expect(ListSwipe.target(start: 1, card: 1, progress: 1.3, speed: 900, count: 3) == 1)
    }

    @Test func theGlideKeepsTheSpeedOfTheFinger() {
        // Half a page to go at one page a second.
        #expect(ListSwipe.push(from: 0.5, to: 1, speed: -400, width: 400) == 2)
        #expect(ListSwipe.push(from: 0.5, to: 0, speed: 400, width: 400) == 2)
        // Never away from the card, nor so fast that it passes it.
        #expect(ListSwipe.push(from: 0.6, to: 1, speed: 200, width: 400) == 0)
        #expect(ListSwipe.push(from: 0.99, to: 1, speed: -4000, width: 400) < 18)
        #expect(ListSwipe.push(from: 1, to: 1, speed: -4000, width: 400) == 0)
    }
}

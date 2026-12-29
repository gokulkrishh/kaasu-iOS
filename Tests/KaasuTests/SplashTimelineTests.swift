import Testing

@testable import Kaasu

struct SplashTimelineTests {
    @Test func startsEmptyAsTheLaunchPictureIs() {
        for card in 0..<SplashTimeline.cards {
            #expect(SplashTimeline.fallen(card, at: 0) == 0)
            #expect(SplashTimeline.light(card, at: 0) == 0)
        }
        #expect(SplashTimeline.press(at: 0) == 0)
        #expect(SplashTimeline.settled(at: 0) == 0)
    }

    @Test func endsAsTheMainScreenShowsIt() {
        for card in 0..<SplashTimeline.cards {
            #expect(SplashTimeline.fallen(card, at: SplashTimeline.length) == 1)
            #expect(SplashTimeline.light(card, at: SplashTimeline.length) == 1)
            #expect(SplashTimeline.tilt(card, at: SplashTimeline.landing(card) + 0.001) == 0)
        }
        #expect(SplashTimeline.press(at: SplashTimeline.length) == 0)
        #expect(SplashTimeline.settled(at: SplashTimeline.length) == 1)
    }

    @Test func cardsLandInTurnBeforeTheWalletMoves() {
        #expect(SplashTimeline.landing(0) < SplashTimeline.landing(1))
        #expect(SplashTimeline.landing(1) < SplashTimeline.landing(2))
        #expect(SplashTimeline.landing(2) < SplashTimeline.settleStart)
    }

    /// The tap that is felt goes with the landing that is seen, and the last is the firmest.
    @Test func eachLandingIsFeltAsTheCardIsIn() {
        for card in 0..<SplashTimeline.cards {
            #expect(SplashTimeline.fallen(card, at: SplashTimeline.landing(card) + 0.001) == 1)
            #expect((0.1...1).contains(SplashTimeline.strength(card)))
        }
        #expect(SplashTimeline.strength(0) == SplashTimeline.strength(1))
        #expect(SplashTimeline.strength(2) > SplashTimeline.strength(1))
    }

    /// A card that starts before the last one has landed is still far up: under a tenth of its way down.
    @Test func eachLandingIsSeenBeforeTheNextCardComes() {
        for card in 1..<SplashTimeline.cards {
            #expect(SplashTimeline.fallen(card, at: SplashTimeline.landing(card - 1)) < 0.1)
        }
    }

    /// The shader may only read 14 points away from a pixel (`LeatherPress.reach`), so the dent stays well inside that.
    @Test func theLeatherStaysWithinReach() {
        let depths = stride(from: 0, through: SplashTimeline.length, by: 1.0 / 240).map(SplashTimeline.press(at:))
        #expect((depths.max() ?? 0) > 3)
        #expect(depths.allSatisfy { abs($0) < 12 })
    }

    /// The owner asked for 1 to 2 seconds in sight, counted from the last landing.
    @Test func theCardsRestInSightBeforeTheySlideIn() {
        #expect((1.0...2).contains(SplashTimeline.rest))
        let slideIn = SplashTimeline.length + SplashTimeline.restAfterSplash
        #expect(abs(slideIn - SplashTimeline.landing(2) - SplashTimeline.rest) < 0.001)
        #expect(SplashTimeline.restAfterSplash > 0)
    }

    @Test func staysShort() {
        #expect(SplashTimeline.length <= 1.5)
    }
}

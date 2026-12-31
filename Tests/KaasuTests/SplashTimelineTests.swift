import Testing

@testable import Kaasu

struct SplashTimelineTests {
    @Test func startsEmptyAsTheLaunchPictureIs() {
        for card in 0..<SplashTimeline.cards {
            #expect(SplashTimeline.fallen(card, at: 0) == 0)
        }
        #expect(SplashTimeline.press(at: 0) == 0)
        #expect(SplashTimeline.settled(at: 0) == 0)
    }

    @Test func endsAsTheMainScreenShowsIt() {
        for card in 0..<SplashTimeline.cards {
            #expect(SplashTimeline.fallen(card, at: SplashTimeline.length) == 1)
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

    /// The owner asked for 1 second, counted from the last landing.
    @Test func theCardsRestInSightBeforeTheySlideIn() {
        #expect(SplashTimeline.rest == 1)
        let slideIn = SplashTimeline.length + SplashTimeline.restAfterSplash
        #expect(abs(slideIn - SplashTimeline.landing(2) - SplashTimeline.rest) < 0.001)
        #expect(SplashTimeline.restAfterSplash > 0)
    }

    @Test func staysShort() {
        #expect(SplashTimeline.length <= 1.5)
    }

    /// Home shows the cards at once (owner, 30 Dec 2026).
    @Test func nothingFallsOnTheWayToHome() {
        let motion = SplashTimeline.Motion(falls: false)
        #expect(motion.landings.isEmpty)
        for time in stride(from: 0, through: motion.length, by: 1.0 / 120) {
            #expect(motion.press(at: time) == 0)
            for card in 0..<SplashTimeline.cards {
                #expect(motion.fallen(card, at: time) == 1)
                #expect(motion.tilt(card, at: time) == 0)
            }
        }
    }

    @Test func theWalletOnlyMovesOnTheWayToHome() {
        let motion = SplashTimeline.Motion(falls: false)
        #expect((0.35...0.45).contains(motion.length - motion.settleStart))
        #expect(motion.settled(at: motion.settleStart) == 0)
        #expect(abs(motion.settled(at: (motion.settleStart + motion.length) / 2) - 0.5) < 0.001)
        #expect(motion.settled(at: motion.length) == 1)
    }

    /// iOS fades its launch picture for about 0.2 seconds, and home's figures are where the wallet comes from.
    @Test func homeWaitsForTheWallet() {
        let motion = SplashTimeline.Motion(falls: false)
        #expect(motion.settleStart >= 0.2)
        #expect(motion.arrival == motion.length)
        #expect(SplashTimeline.Motion(falls: true).arrival == SplashTimeline.settleStart)
    }

    @Test func theFirstScreenKeepsItsFall() {
        let motion = SplashTimeline.Motion(falls: true)
        #expect(motion.landings == (0..<SplashTimeline.cards).map(SplashTimeline.landing))
        #expect(motion.settleStart == SplashTimeline.settleStart)
        #expect(motion.length == SplashTimeline.length)
        for time in stride(from: 0, through: motion.length, by: 1.0 / 120) {
            #expect(motion.settled(at: time) == SplashTimeline.settled(at: time))
            #expect(motion.press(at: time) == SplashTimeline.press(at: time))
        }
    }
}

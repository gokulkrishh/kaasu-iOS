import Testing

@testable import Kaasu

struct SlideProgressTests {
    @Test func theKnobStaysOnTheTrack() {
        #expect(SlideProgress.progress(moved: -20, room: 200) == 0)
        #expect(SlideProgress.progress(moved: 50, room: 200) == 0.25)
        #expect(SlideProgress.progress(moved: 260, room: 200) == 1)
    }

    /// Before the track has been measured there is nowhere to go.
    @Test func noRoomIsNoProgress() {
        #expect(SlideProgress.progress(moved: 10, room: 0) == 0)
        #expect(SlideProgress.progress(moved: 10, room: -4) == 0)
    }

    @Test func onlyMostOfTheWayCounts() {
        #expect(!SlideProgress.isEnough(0))
        #expect(!SlideProgress.isEnough(0.84))
        #expect(SlideProgress.isEnough(0.85))
        #expect(SlideProgress.isEnough(1))
    }

    @Test func thereIsATickEachTwelfthOfTheWay() {
        let ticks = stride(from: 0.0, through: 288, by: 1).map {
            SlideProgress.tick(at: SlideProgress.progress(moved: $0, room: 288))
        }
        #expect(ticks.first == 0)
        #expect(ticks.last == 12)
        #expect(zip(ticks, ticks.dropFirst()).filter { $0 != $1 }.count == 12)
    }

    @Test func ticksGrowStrongerTowardsTheEnd() {
        #expect(SlideProgress.tickStrength(at: 0) == 0.4)
        #expect(SlideProgress.tickStrength(at: 0.5) < SlideProgress.tickStrength(at: 0.75))
        #expect(abs(SlideProgress.tickStrength(at: 1) - 0.9) < 0.001)
    }

    @Test func theLabelIsGoneAThirdOfTheWay() {
        #expect(SlideProgress.labelOpacity(at: 0) == 1)
        #expect(abs(SlideProgress.labelOpacity(at: 1.0 / 6) - 0.5) < 0.001)
        #expect(SlideProgress.labelOpacity(at: 0.34) == 0)
        #expect(SlideProgress.labelOpacity(at: 1) == 0)
    }
}

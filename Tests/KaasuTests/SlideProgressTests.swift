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

    /// At rest there is no blue round the knob. It comes in over the first points of the way.
    @Test func atRestTheKnobHasLeftNothingBehind() {
        #expect(SlideProgress.trailOpacity(at: 0) == 0)
        #expect(SlideProgress.trailOpacity(at: -0.2) == 0)
        #expect(SlideProgress.trailOpacity(at: 0.04) == 0.5)
        #expect(SlideProgress.trailOpacity(at: 0.08) == 1)
        #expect(SlideProgress.trailOpacity(at: 1) == 1)
    }

    /// All the way along, the blue ends round the far side of the knob: on the app's track the knob is 74 points
    /// across with 5 round it.
    @Test func theKnobSitsInTheRoundEndOfWhatItLeavesBehind() {
        let knob = 74.0
        let edge = 5.0
        let room = 336 - knob - edge * 2
        for progress in stride(from: 0.0, through: 1, by: 0.125) {
            let farSideOfKnob = edge + progress * room + knob
            #expect(SlideProgress.trail(at: progress, room: room, height: knob + edge * 2) == farSideOfKnob + edge)
        }
    }

    @Test func slidToTheEndTheWholeTrackIsBlue() {
        #expect(SlideProgress.trail(at: 1, room: 252, height: 84) == 336)
        #expect(SlideProgress.trail(at: 1.4, room: 252, height: 84) == 336)
        #expect(SlideProgress.trail(at: -1, room: 252, height: 84) == 84)
        // Before the track has been measured.
        #expect(SlideProgress.trail(at: 0.5, room: -10, height: 84) == 84)
    }
}

import Foundation
import Testing

@testable import Kaasu

/// Slid to the end, the slider closes to a circle with a spinner, and then a tick.
struct SlideCloseTests {
    /// The slider's sizes, in points: the track, the knob, the edge round the knob, and how far the knob can go.
    private static let width = 336.0
    private static let height = 84.0
    private static let knob = 74.0
    private static let edge = 5.0
    private static let room = width - knob - edge * 2

    /// The knob has all but landed at the end when the track starts to close round it, even from the furthest
    /// let-go that counts.
    @Test func theKnobHasLandedBeforeTheTrackCloses() {
        let way = (1 - SlideProgress.enough) * Self.room
        #expect(abs(Self.knobStillToGo(after: SlideClose.waits)) * way < 3)
        // The wait is needed: at once, the track would close on a knob still well on its way.
        #expect(abs(Self.knobStillToGo(after: 0.05)) * way > 20)
    }

    /// The knob is gone and the spinner is in before the circle is whole. The knob has gone as the spinner starts to
    /// come in: by then it is in the middle, where the spinner is, or most of the way there.
    @Test func theCircleFormsWithItsSpinnerAndNoKnob() {
        #expect(SlideClose.knobFades < SlideClose.takes)
        #expect(SlideClose.markAfter < SlideClose.takes)
        #expect(SlideClose.knobFades <= SlideClose.markAfter)
        #expect(abs(SlideClose.whole - 0.6) < 0.001)
    }

    /// As the track closes the knob goes to the middle, so it is never outside the track. Left at the end, it stood
    /// outside the track while it faded. SwiftUI may move it at the closing end's pace or in the time its fade takes,
    /// which a screen has yet to show: it is inside the track both ways.
    @Test func theKnobIsInsideTheClosingTrackAllTheWay() {
        let carried = SlideClose.carries(room: Self.room)
        // At the closing end's pace it is as far inside that end as it is at rest, all the way.
        for step in 0...20 {
            let shut = Double(step) / 20
            let inside = Self.knobInsideTheClosingEnd(knobGone: shut, shut: shut, carried: carried)
            #expect(abs(inside - Self.edge) < 0.001)
        }
        // In the time its fade takes it is ahead of that end, and so further inside.
        for step in 0...40 {
            let seconds = SlideClose.takes * Double(step) / 40
            let knobGone = 1 - Self.easeOutStillToGo(seconds / SlideClose.knobFades)
            let shut = 1 - Self.trackStillToGo(after: seconds)
            let inside = Self.knobInsideTheClosingEnd(knobGone: knobGone, shut: shut, carried: carried)
            #expect(inside > Self.edge - 0.001)
        }
        // Shut, the circle is round the knob's place.
        let knobMiddle = Self.edge + Self.room + Self.knob / 2 - carried
        #expect(abs(knobMiddle - Self.width / 2) < 0.001)
        #expect(SlideClose.carries(room: -10) == 0)
    }

    /// If the work fails, the track opens and the knob goes back on one animation, so the knob is inside the opening
    /// track's leading end all the way to the start.
    @Test func theKnobComesBackInsideTheOpeningTrack() {
        let carried = SlideClose.carries(room: Self.room)
        for step in 0...20 {
            let stillShut = 1 - Double(step) / 20
            let past = Self.knobPastTheOpeningEnd(
                knobToGo: stillShut, carryToGo: stillShut, stillShut: stillShut, carried: carried)
            #expect(abs(past) < 0.001)
        }
        // Why it is one animation: on the spring the knob has elsewhere it would be out past that end a tenth of a
        // second in, by about a third of its own width.
        let track = Self.trackStillToGo(after: 0.1)
        let onItsSpring = Self.knobPastTheOpeningEnd(
            knobToGo: Self.knobStillToGo(after: 0.1), carryToGo: track, stillShut: track, carried: carried)
        #expect(onItsSpring < -20)
        // Why the knob's own animation is the track's while it opens: on the quick one its fade has for shutting it
        // would be out past that end by more than half its width, whether SwiftUI moved all of its way on that one or
        // only its way back along the track.
        let quick = Self.easeOutStillToGo(0.1 / SlideClose.knobFades)
        let allOfIt = Self.knobPastTheOpeningEnd(
            knobToGo: quick, carryToGo: quick, stillShut: track, carried: carried)
        let alongOnly = Self.knobPastTheOpeningEnd(
            knobToGo: quick, carryToGo: track, stillShut: track, carried: carried)
        #expect(allOfIt < -40)
        #expect(alongOnly < -40)
    }

    /// The sample takes long enough to answer that the circle is whole, and its spinner seen, before the tick.
    @Test func theSpinnerIsSeenBeforeTheSampleAnswers() {
        #expect(Duration.seconds(SlideClose.whole + 0.3) < SampleMailConnector().wait)
    }

    /// The tick is whole for a moment before the page starts to fade, even with one card to come up.
    @Test func theTickIsSeenWholeBeforeThePageFades() {
        let untilFade = ConnectWallet.risesAfter + ConnectWallet.rests
        #expect(untilFade - SlideClose.ticked > 0.4)
    }

    /// How far the knob's far side is inside the closing track's far end, in points. `knobGone` is how much of its
    /// way to the middle the knob has gone, and `shut` how much of its closing the track has done.
    private static func knobInsideTheClosingEnd(knobGone: Double, shut: Double, carried: Double) -> Double {
        let trackEnd = width - shut * (width - height) / 2
        let knobEnd = edge + room + knob - knobGone * carried
        return trackEnd - knobEnd
    }

    /// How far the knob's leading side is from where it belongs, the edge inside the opening track's leading end, in
    /// points. Below 0 it is out past that end. `knobToGo` is how much of its way back along the track the knob still
    /// has, `carryToGo` how much of its way out of the middle, and `stillShut` how much of its opening the track
    /// still has.
    private static func knobPastTheOpeningEnd(
        knobToGo: Double, carryToGo: Double, stillShut: Double, carried: Double
    ) -> Double {
        let trackStart = stillShut * (width - height) / 2
        let knobStart = edge + knobToGo * room - carryToGo * carried
        return knobStart - trackStart - edge
    }

    /// How much of an ease-out is still to go this far through its time, from 1 at the start to 0 at the end. It is
    /// the curve SwiftUI calls ease out: a cubic from (0, 0) to (1, 1) whose control points are (0, 0) and (0.58, 1).
    private static func easeOutStillToGo(_ part: Double) -> Double {
        guard part > 0 else { return 1 }
        guard part < 1 else { return 0 }
        // Where along the curve this much of its time has gone, found by halving.
        var low = 0.0
        var high = 1.0
        for _ in 0..<40 {
            let middle = (low + high) / 2
            let time = 1.74 * middle * middle - 0.74 * middle * middle * middle
            if time < part { low = middle } else { high = middle }
        }
        let along = (low + high) / 2
        return 1 - (3 * along * along - 2 * along * along * along)
    }

    /// How much of its opening or closing the track still has this long into it: a spring with no bounce.
    private static func trackStillToGo(after seconds: Double) -> Double {
        guard seconds > 0 else { return 1 }
        let speed = 2 * Double.pi / SlideClose.takes
        return exp(-speed * seconds) * (1 + speed * seconds)
    }

    /// How far from the end the knob still is this long into its own spring, as a part of the way it had to go: 1 at
    /// the start, 0 at rest, below 0 while it is past its place.
    private static func knobStillToGo(after seconds: Double) -> Double {
        guard seconds > 0 else { return 1 }
        let damping = 1 - SlideProgress.knobSpring.bounce
        let speed = 2 * Double.pi / SlideProgress.knobSpring.duration
        let swing = speed * (1 - damping * damping).squareRoot()
        let fall = exp(-damping * speed * seconds)
        return fall * (cos(swing * seconds) + damping * speed / swing * sin(swing * seconds))
    }
}

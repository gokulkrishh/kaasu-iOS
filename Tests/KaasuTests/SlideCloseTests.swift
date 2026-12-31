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
    /// come in: by then the track has taken it most of the way to the middle, where the spinner is.
    @Test func theCircleFormsWithItsSpinnerAndNoKnob() {
        #expect(SlideClose.knobFades < SlideClose.takes)
        #expect(SlideClose.markAfter < SlideClose.takes)
        #expect(SlideClose.knobFades <= SlideClose.markAfter)
        #expect(abs(SlideClose.whole - 0.6) < 0.001)
    }

    /// The closing track takes the knob with it, so the knob is as far inside the track's end as it is at rest, all
    /// the way to the middle. Left at the end, it stood outside the track while it faded.
    @Test func theKnobIsInsideTheClosingTrackAllTheWay() {
        let carried = SlideClose.carries(room: Self.room)
        for step in 0...20 {
            let shut = Double(step) / 20
            let trackEnd = Self.width - shut * (Self.width - Self.height) / 2
            let knobEnd = Self.edge + Self.room + Self.knob - shut * carried
            #expect(abs(trackEnd - knobEnd - Self.edge) < 0.001)
        }
        // Shut, the circle is round the knob's place.
        let knobMiddle = Self.edge + Self.room + Self.knob / 2 - carried
        #expect(abs(knobMiddle - Self.width / 2) < 0.001)
        #expect(SlideClose.carries(room: -10) == 0)
    }

    /// If the work fails, one animation opens the track and sends the knob back, so the knob is inside the opening
    /// track's leading end all the way to the start.
    @Test func theKnobComesBackInsideTheOpeningTrack() {
        let carried = SlideClose.carries(room: Self.room)
        for step in 0...20 {
            let stillShut = 1 - Double(step) / 20
            let past = Self.knobPastTheOpeningEnd(knobToGo: stillShut, stillShut: stillShut, carried: carried)
            #expect(abs(past) < 0.001)
        }
        // Why it is one animation: on the spring the knob has elsewhere it would be out past that end a tenth of a
        // second in, by about a third of its own width.
        let ahead = Self.knobPastTheOpeningEnd(
            knobToGo: Self.knobStillToGo(after: 0.1), stillShut: Self.trackStillToGo(after: 0.1), carried: carried)
        #expect(ahead < -20)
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

    /// How far the knob's leading side is from where it belongs, the edge inside the opening track's leading end, in
    /// points. Below 0 it is out past that end. `knobToGo` is how much of its way back the knob still has, and
    /// `stillShut` how much of its opening the track still has.
    private static func knobPastTheOpeningEnd(knobToGo: Double, stillShut: Double, carried: Double) -> Double {
        let trackStart = stillShut * (width - height) / 2
        let knobStart = edge + knobToGo * room - stillShut * carried
        return knobStart - trackStart - edge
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

import Foundation
import Testing

@testable import Kaasu

/// Slid to the end, the slider closes to a circle with a spinner, and then a tick.
struct SlideCloseTests {
    /// The knob has all but landed at the end when the track starts to close round it, even from the furthest
    /// let-go that counts.
    @Test func theKnobHasLandedBeforeTheTrackCloses() {
        let way = (1 - SlideProgress.enough) * 252
        #expect(abs(Self.knobStillToGo(after: SlideClose.waits)) * way < 3)
        // The wait is needed: at once, the track would close on a knob still well on its way.
        #expect(abs(Self.knobStillToGo(after: 0.05)) * way > 20)
    }

    /// The knob is gone and the spinner is in before the circle is whole.
    @Test func theCircleFormsWithItsSpinnerAndNoKnob() {
        #expect(SlideClose.knobFades < SlideClose.takes)
        #expect(SlideClose.markAfter < SlideClose.takes)
        #expect(abs(SlideClose.whole - 0.6) < 0.001)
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

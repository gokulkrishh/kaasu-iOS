import Testing

@testable import Kaasu

struct TiltLightTests {
    /// Sixty readings a second, as the phone gives them.
    private static let tick = 1.0 / 60

    /// Holds the phone one way for a while. True if the light was drawn again on any reading.
    private func hold(_ light: inout TiltLight, x: Double, y: Double, seconds: Double) -> Bool {
        var moved = false
        for _ in 0..<Int(seconds / Self.tick) {
            if light.take(x: x, y: y, after: Self.tick) { moved = true }
        }
        return moved
    }

    @Test func theWayThePhoneIsHeldAtFirstIsNoTurn() {
        var light = TiltLight()
        let first = light.take(x: 0.2, y: -0.7, after: 0)
        let later = hold(&light, x: 0.2, y: -0.7, seconds: 2)
        #expect(!first)
        #expect(!later)
        #expect(light.turn == TiltLight.Turn())
    }

    @Test func tippingThePhoneMovesTheLightThatWay() {
        var light = TiltLight()
        _ = light.take(x: 0, y: -0.7, after: 0)
        let moved = hold(&light, x: 0.2, y: -0.7, seconds: 0.5)
        #expect(moved)
        #expect(light.turn.x > 0.3)
        #expect(abs(light.turn.y) < 0.01)

        var other = TiltLight()
        _ = other.take(x: 0, y: -0.7, after: 0)
        _ = hold(&other, x: -0.2, y: -0.5, seconds: 0.5)
        #expect(other.turn.x < -0.3)
        #expect(other.turn.y > 0.3)
    }

    @Test func theLightNeverPassesItsReach() {
        var light = TiltLight()
        _ = light.take(x: 0, y: 0, after: 0)
        _ = hold(&light, x: 1, y: -1, seconds: 0.5)
        #expect(light.turn.x <= TiltLight.reach)
        #expect(light.turn.y >= -TiltLight.reach)
        #expect(light.turn.x > TiltLight.reach * 0.9)
    }

    /// Held a new way, the light drifts back to where the leather was drawn with it, and then nothing is drawn again.
    @Test func aNewWayOfHoldingBecomesNoTurn() {
        var light = TiltLight()
        _ = light.take(x: 0, y: -0.7, after: 0)
        _ = hold(&light, x: 0.25, y: -0.6, seconds: 60)
        #expect(light.turn == TiltLight.Turn())
        let moved = hold(&light, x: 0.25, y: -0.6, seconds: 2)
        #expect(!moved)
    }

    @Test func aShakeTooSmallToSeeIsNotDrawn() {
        var light = TiltLight()
        _ = light.take(x: 0, y: -0.7, after: 0)
        var moved = false
        for reading in 0..<240 {
            let shake = reading.isMultiple(of: 2) ? 0.0004 : -0.0004
            if light.take(x: shake, y: -0.7 + shake, after: Self.tick) { moved = true }
        }
        #expect(!moved)
    }
}

import Foundation
import Testing

@testable import Kaasu

/// A made-up side of a card: a plain ground with bars and blocks on it, and the light it is seen in.
struct CardFace {
    var seed: UInt64
    var ground = 90.0

    /// `shift` in pixels of a glance, `light` as a share, `reflection` where on the card a lamp shows.
    func glance(shift: (Int, Int) = (0, 0), light: Double = 1, reflection: (Double, Double)? = nil, noise: UInt64 = 0)
        throws -> CardGlance
    {
        let (width, height) = (CardGlance.width, CardGlance.height)
        var draws = seed &* 7919 &+ 13
        func next(_ state: inout UInt64, _ limit: Int) -> Int {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int(state >> 40) % limit
        }
        let marks = (0..<14).map { _ in
            (
                x: next(&draws, width - 14), y: next(&draws, height - 4), wide: 4 + next(&draws, 18),
                high: 2 + next(&draws, 4), tone: Double(next(&draws, 220))
            )
        }
        var speck = noise &+ 99
        var bytes: [UInt8] = []
        for y in 0..<height {
            for x in 0..<width {
                let (left, top) = (x - shift.0, y - shift.1)
                var tone = ground
                for mark in marks
                where (mark.x..<(mark.x + mark.wide)).contains(left) && (mark.y..<(mark.y + mark.high)).contains(top) {
                    tone = mark.tone
                }
                tone = tone * light + Double(next(&speck, 9)) - 4
                if let reflection {
                    let (dx, dy) = (Double(x) / 72 - reflection.0, Double(y) / 45 - reflection.1)
                    tone += 200 * exp(-(dx * dx / 0.02 + dy * dy / 0.03))
                }
                let value = UInt8(min(max(tone, 0), 255))
                bytes += [value, value, value, 255]
            }
        }
        return CardGlance(pixels: try #require(CardPixels(width: width, height: height, bytes: bytes)))
    }
}

struct CardTurnedOverTests {
    private let quad = CardQuad(
        topLeft: CGPoint(x: 0.1, y: 0.3), topRight: CGPoint(x: 0.9, y: 0.3), bottomRight: CGPoint(x: 0.9, y: 0.58),
        bottomLeft: CGPoint(x: 0.1, y: 0.58))

    /// Watches one face for `seconds` as a hand would hold it: never quite in one place, in changing light.
    private func took(
        _ face: CardFace, by watch: inout CardCatch, from start: Double, seconds: Double, isTurned: Bool = false
    ) throws -> Bool {
        for frame in 0..<Int(seconds * 15) {
            let swing = Double(frame % 10) / 10
            var glance = try face.glance(
                shift: (frame % 3 - 1, frame % 2), light: 0.7 + 0.5 * swing,
                reflection: frame % 4 == 0 ? nil : (swing, 0.4), noise: UInt64(frame))
            if isTurned { glance = CardGlance(pixels: glance.pixels.turnedOver) }
            let time = start + Double(frame) / 15
            if watch.look(quad, glance: glance, isFocused: true, at: time) == .take { return true }
        }
        return false
    }

    private func lookAway(_ watch: inout CardCatch, from start: Double) {
        for frame in 0..<12 { _ = watch.look(nil, glance: nil, isFocused: true, at: start + Double(frame) / 15) }
    }

    /// The owner's own scan on 30 December 2026: the front was held a moment longer, and was taken as the back too.
    @Test(arguments: 1...8) func theFrontHeldOnIsNotTheBack(seed: UInt64) throws {
        let front = CardFace(seed: seed)
        var watch = CardCatch(taken: try front.glance())
        #expect(try !took(front, by: &watch, from: 0, seconds: 6))
        #expect(watch.advice == .otherSide && watch.progress == 0)
        // Put down and picked up again, or turned round without being turned over, it is still the front.
        lookAway(&watch, from: 6)
        #expect(try !took(front, by: &watch, from: 7, seconds: 4))
        lookAway(&watch, from: 11)
        #expect(try !took(front, by: &watch, from: 12, seconds: 4, isTurned: true))
    }

    /// The back is taken in about the time the front was, and a plain one is nothing like the front.
    @Test(arguments: 1...8) func theBackIsTaken(seed: UInt64) throws {
        let front = CardFace(seed: seed)
        for back in [CardFace(seed: seed + 100), CardFace(seed: seed + 100, ground: 130)] {
            var watch = CardCatch(taken: try front.glance())
            _ = try took(front, by: &watch, from: 0, seconds: 1)
            lookAway(&watch, from: 1)
            #expect(try took(back, by: &watch, from: 2, seconds: 2))
        }
        let count = CardGlance.width * CardGlance.height
        let plain = CardGlance(
            pixels: try #require(
                CardPixels(
                    width: CardGlance.width, height: CardGlance.height,
                    bytes: (0..<count).flatMap { _ in [90, 90, 90, 255] as [UInt8] })))
        #expect(try front.glance().likeness(to: plain) < 0.2)
    }

    /// A picture refused for its words is known from then on.
    @Test func aRefusedPictureIsRemembered() throws {
        let (front, odd) = (CardFace(seed: 1), CardFace(seed: 40))
        var watch = CardCatch(taken: try front.glance())
        watch.refuse(try odd.glance())
        #expect(try !took(odd, by: &watch, from: 0, seconds: 3))
        #expect(watch.advice == .otherSide)
        #expect(try took(CardFace(seed: 77), by: &watch, from: 3, seconds: 3))
    }

    @Test func oneSideReadTwiceIsKnownByItsWords() {
        func line(_ text: String, _ x: Double, _ y: Double) -> PrintedLine {
            PrintedLine(text: text, box: CGRect(x: x, y: y, width: 0.3, height: 0.08))
        }
        let front = [
            line("SAMPLE BANK", 0.05, 0.08), line("CREDIT", 0.65, 0.08), line("ZEPHYR", 0.3, 0.45),
            line("J DOE", 0.05, 0.85),
        ]
        let turned = front.map {
            PrintedLine(
                text: $0.text, box: CGRect(x: 1 - $0.box.maxX, y: 1 - $0.box.maxY, width: 0.3, height: 0.08))
        }
        #expect(CardWords.isOneSide(front, front) && CardWords.isOneSide(front, turned))
        // A reflection hid one of them.
        #expect(CardWords.isOneSide(front, Array(front.prefix(3))))
        // The bank's name in the same corner, and everything else a back has.
        let back = [
            front[0], line("1234 5678 9012 3452", 0.1, 0.4), line("CVV 123", 0.6, 0.5),
            line("This card is issued by Sample Bank", 0.1, 0.8),
        ]
        #expect(!CardWords.isOneSide(front, back))
        #expect(!CardWords.isOneSide([front[0]], back))
        #expect(!CardWords.isOneSide([], []))
    }
}

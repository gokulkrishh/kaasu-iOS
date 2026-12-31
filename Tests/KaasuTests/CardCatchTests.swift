import Foundation
import Testing

@testable import Kaasu

struct CardCatchTests {
    private let size = CGSize(width: 1080, height: 1920)

    /// A card's corners, `width` across in parts of the picture, moved along by `shift`.
    private func quad(width: Double = 0.8, shift: Double = 0) -> CardQuad {
        let high = width * 1080 / 1.586 / 1920
        let (x, y) = (0.5 - width / 2 + shift, 0.35)
        return CardQuad(
            topLeft: CGPoint(x: x, y: y), topRight: CGPoint(x: x + width, y: y),
            bottomRight: CGPoint(x: x + width, y: y + high), bottomLeft: CGPoint(x: x, y: y + high))
    }

    private func glance(_ value: UInt8) throws -> CardGlance {
        let count = CardGlance.width * CardGlance.height
        let bytes = (0..<count).flatMap { index -> [UInt8] in [value, UInt8(index % 100), 40, 255] }
        return CardGlance(
            pixels: try #require(CardPixels(width: CardGlance.width, height: CardGlance.height, bytes: bytes)))
    }

    @Test func cornersComeOutInOrder() throws {
        let card = quad()
        let mixed = [card.bottomLeft, card.topRight, card.topLeft, card.bottomRight]
        #expect(CardQuad(corners: mixed, in: size) == card)
        // Standing upright: its long right side is the top.
        let upright = [
            CGPoint(x: 0.3, y: 0.3), CGPoint(x: 0.7, y: 0.3), CGPoint(x: 0.7, y: 0.657), CGPoint(x: 0.3, y: 0.657),
        ]
        let turned = try #require(CardQuad(corners: upright, in: size))
        #expect(turned.topLeft == upright[1] && turned.topRight == upright[2])
    }

    @Test func otherShapesAreNotCards() {
        let square = [
            CGPoint(x: 0.2, y: 0.2), CGPoint(x: 0.8, y: 0.2), CGPoint(x: 0.8, y: 0.54), CGPoint(x: 0.2, y: 0.54),
        ]
        #expect(CardQuad(corners: square, in: size) == nil)
        #expect(CardQuad(corners: Array(square.prefix(3)), in: size) == nil)
    }

    @Test func aStillCardIsTakenOnceTheLineCloses() throws {
        var watch = CardCatch()
        let face = try glance(80)
        var took: Double?
        for frame in 0..<40 where took == nil {
            let time = Double(frame) / 15
            if watch.look(quad(shift: frame.isMultiple(of: 2) ? 0 : 0.004), glance: face, isFocused: true, at: time)
                == .take
            {
                took = time
            }
        }
        let time = try #require(took)
        #expect((0.85...1.15).contains(time))
    }

    @Test func aMovingFarOrCutOffCardIsNot() throws {
        let face = try glance(80)
        var (moving, far, cut) = (CardCatch(), CardCatch(), CardCatch())
        for frame in 0..<45 {
            let time = Double(frame) / 15
            let shaken = quad(width: 0.7, shift: frame.isMultiple(of: 2) ? -0.1 : 0.1)
            let took = [
                moving.look(shaken, glance: face, isFocused: true, at: time) == .take,
                far.look(quad(width: 0.4), glance: face, isFocused: true, at: time) == .take,
                cut.look(quad(shift: 0.2), glance: face, isFocused: true, at: time) == .take,
            ]
            #expect(!took.contains(true))
        }
        #expect(far.advice == .closer && cut.advice == .further)
    }

    /// The front, still under the camera, isn't taken again as the back, either way up.
    @Test func theSameSideIsNotTakenTwice() throws {
        let front = try CardFace(seed: 1).glance()
        var watch = CardCatch(taken: front)
        var took = false
        for frame in 0..<30 {
            took = watch.look(quad(), glance: front, isFocused: true, at: Double(frame) / 15) == .take || took
        }
        #expect(!took)
        #expect(watch.advice == .otherSide)
        let back = try CardFace(seed: 9).glance()
        for frame in 30..<60 where !took {
            took = watch.look(quad(), glance: back, isFocused: true, at: Double(frame) / 15) == .take
        }
        #expect(took)
    }

    @Test func aMissedFrameDoesNotStartAgain() throws {
        var watch = CardCatch()
        let face = try glance(80)
        for frame in 0..<8 { _ = watch.look(quad(), glance: face, isFocused: true, at: Double(frame) / 15) }
        let before = watch.progress
        #expect(before > 0.3)
        _ = watch.look(nil, glance: nil, isFocused: true, at: 8.0 / 15)
        #expect(watch.progress == before && watch.quad != nil)
        _ = watch.look(nil, glance: nil, isFocused: true, at: 1.6)
        #expect(watch.progress == 0 && watch.quad == nil)
        _ = watch.look(nil, glance: nil, isFocused: true, at: 9)
        #expect(watch.advice == .darkerPlace)
    }

    // MARK: A hand that shakes

    /// Made-up noise, the same at every run, from -1 to 1.
    private struct Noise {
        var state: UInt64 = 7
        mutating func next() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double(state >> 40) / Double(1 << 24) * 2 - 1
        }
    }

    /// What is found when nothing moves: each corner a few pixels off, one frame in nine on something else.
    private func jittery(_ card: CardQuad, by size: Double, _ noise: inout Noise) -> CardQuad {
        var found = card
        for corner in [\CardQuad.topLeft, \.topRight, \.bottomRight, \.bottomLeft] {
            found[keyPath: corner].x += noise.next() * size
            found[keyPath: corner].y += noise.next() * size
        }
        return found
    }

    @Test func theLineStandsStillOnAStillCard() throws {
        var steady = SteadyQuad()
        var noise = Noise()
        let card = quad()
        var (before, raw): (CardQuad?, CardQuad?)
        var (largest, rawLargest): (CGFloat, CGFloat) = (0, 0)
        for frame in 0..<150 {
            let found = frame % 9 == 8 ? quad(width: 0.7, shift: 0.1) : jittery(card, by: 0.008, &noise)
            _ = steady.follow(frame % 13 == 12 ? nil : found, at: Double(frame) / 15)
            let shown = try #require(steady.quad)
            if frame > 15 {
                largest = max(largest, before.map { shown.distance(to: $0) } ?? 0)
                rawLargest = max(rawLargest, raw.map { found.distance(to: $0) } ?? 0)
                #expect(shown.distance(to: card) < 0.012)
            }
            (before, raw) = (shown, found)
        }
        // On a card 300 points wide the line moves by less than half a point a frame.
        #expect(largest < 0.0016)
        #expect(rawLargest > 0.1)
    }

    /// It isn't so calm that it lags: a card moved across is followed, and one put elsewhere is found again.
    @Test func theLineFollowsARealMovement() throws {
        var steady = SteadyQuad()
        for frame in 0..<15 { _ = steady.follow(quad(width: 0.6, shift: -0.15), at: Double(frame) / 15) }
        for frame in 0..<15 {
            let card = quad(width: 0.6, shift: -0.15 + Double(frame) * 0.02)
            _ = steady.follow(card, at: Double(15 + frame) / 15)
            #expect(try #require(steady.quad).distance(to: card) < 0.1)
        }
        for frame in 30..<34 { _ = steady.follow(quad(width: 0.6, shift: -0.15), at: Double(frame) / 15) }
        #expect(try #require(steady.quad).distance(to: quad(width: 0.6, shift: -0.15)) < 0.01)
    }

    /// Up to 3 in 100 of the card's width to each side, six times a second, and never in focus.
    @Test func aShakingHandGetsItsPicture() throws {
        var watch = CardCatch()
        var noise = Noise()
        let face = try glance(80)
        var took: Double?
        for frame in 0..<60 where took == nil {
            let time = Double(frame) / 15
            let found = jittery(quad(width: 0.7, shift: sin(time * 6 * 2 * .pi) * 0.02), by: 0.004, &noise)
            if watch.look(found, glance: face, isFocused: false, at: time) == .take { took = time }
        }
        #expect(try #require(took) < 3)
    }

    @Test func aFrameOfSomethingElseIsNotKept() throws {
        var watch = CardCatch()
        let face = try glance(80)
        for frame in 0..<8 { _ = watch.look(quad(), glance: face, isFocused: true, at: Double(frame) / 15) }
        let before = watch.progress
        #expect(watch.look(quad(width: 0.6, shift: 0.1), glance: face, isFocused: true, at: 8.0 / 15) == .skip)
        #expect(watch.progress == before)
        #expect(watch.look(quad(), glance: face, isFocused: true, at: 9.0 / 15) != .no)
    }

    /// Up to five, spread over the time the card is held, and a blurred one left out.
    @Test func theSharpestOfEachMomentAreKept() {
        var best = SharpestFrames<Int>()
        for (index, sharpness) in [5.0, 9, 6, 1, 1, 8, 7, 7.5, 1, 6.5].enumerated() {
            best.offer(sharpness, at: Double(index) / 9) { index }
        }
        #expect(best.sorted == [1, 5, 7, 9, 2])
    }

    @Test func aSharpPictureCountsForMoreThanABlurredOne() throws {
        let (w, h) = (120, 76)
        func bars(_ soft: Int) throws -> CardPixels {
            var bytes = [UInt8](repeating: 255, count: w * h * 4)
            for y in 0..<h {
                for x in 0..<w {
                    let lit = (-soft...soft).count { ((x + $0 + w) / 6).isMultiple(of: 2) }
                    for channel in 0..<3 { bytes[(y * w + x) * 4 + channel] = UInt8(lit * 200 / (soft * 2 + 1)) }
                }
            }
            return try #require(CardPixels(width: w, height: h, bytes: bytes))
        }
        let (sharp, soft, softer) = (try bars(0).sharpness, try bars(1).sharpness, try bars(2).sharpness)
        #expect(sharp > soft && soft > softer)
    }

    /// The camera's picture is wider than the screen it fills, so its sides are cut off.
    @Test func theLineSitsOnTheCard() {
        let placed = quad().placed(from: size, filling: CGSize(width: 393, height: 852))
        let middle = (placed.topLeft.x + placed.bottomRight.x) / 2
        #expect(abs(middle - 196.5) < 0.01)
        #expect(abs(placed.width - 0.8 * 852 * 1080 / 1920) < 0.01)
    }
}

struct CardMakingTests {
    @Test func theLineCrossesTheWholeCard() {
        #expect(CardMaking.line(at: 0) < 0 && CardMaking.line(at: CardMaking.crossing) > 1)
        for x in [0.0, 0.3, 1] { #expect(abs(CardMaking.line(at: CardMaking.found(x)) - x) < 0.0001) }
    }

    /// The reading's line is out of sight on the left when the making starts there.
    @Test(arguments: [0.1, 2.7, 2.8, 5]) func theReadingEndsWhereTheMakingStarts(time: Double) {
        let end = CardMaking.readingEnds(after: time)
        #expect(end >= time && end - time < 2.8)
        #expect(abs(CardMaking.reading(at: end) - CardMaking.line(at: 0)) < 0.0001)
    }

    @Test func everythingIsInPlaceAtTheEnd() {
        for x in [0.0, 0.5, 1] {
            #expect(CardMaking.travelled(from: x, at: 0) == 0)
            #expect(CardMaking.travelled(from: x, at: CardMaking.length) == 1)
        }
        #expect(CardMaking.pressed(at: CardMaking.length) == 1 && CardMaking.edged(at: CardMaking.length) == 1)
        #expect(CardMaking.crossing + CardMaking.setting <= CardMaking.length)
    }
}

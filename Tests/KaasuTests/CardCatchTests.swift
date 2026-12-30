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
            if watch.look(quad(shift: frame.isMultiple(of: 2) ? 0 : 0.004), glance: face, isFocused: true, at: time) {
                took = time
            }
        }
        let time = try #require(took)
        #expect((0.7...1).contains(time))
    }

    @Test func aMovingFarOrCutOffCardIsNot() throws {
        let face = try glance(80)
        var (moving, far, cut) = (CardCatch(), CardCatch(), CardCatch())
        for frame in 0..<45 {
            let time = Double(frame) / 15
            let shaken = quad(width: 0.7, shift: frame.isMultiple(of: 2) ? -0.1 : 0.1)
            let took = [
                moving.look(shaken, glance: face, isFocused: true, at: time),
                far.look(quad(width: 0.4), glance: face, isFocused: true, at: time),
                cut.look(quad(shift: 0.2), glance: face, isFocused: true, at: time),
            ]
            #expect(!took.contains(true))
        }
        #expect(far.advice == .closer && cut.advice == .further)
    }

    /// The front, still under the camera, isn't taken again as the back, either way up.
    @Test func theSameSideIsNotTakenTwice() throws {
        let front = try glance(80)
        var watch = CardCatch(taken: front)
        var took = false
        for frame in 0..<30 {
            took = watch.look(quad(), glance: front, isFocused: true, at: Double(frame) / 15) || took
        }
        #expect(!took)
        #expect(watch.advice == .otherSide)
        let back = try glance(250)
        for frame in 30..<60 where !took {
            took = watch.look(quad(), glance: back, isFocused: true, at: Double(frame) / 15)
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
        _ = watch.look(nil, glance: nil, isFocused: true, at: 1.5)
        #expect(watch.progress == 0 && watch.quad == nil)
        _ = watch.look(nil, glance: nil, isFocused: true, at: 9)
        #expect(watch.advice == .darkerPlace)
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

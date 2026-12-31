import Foundation
import Testing

@testable import Kaasu

/// Cards drawn from made-up photos: two flat shapes, a "word" of bars, and Mastercard's circles.
struct CardDrawingTests {
    private typealias Colour = SIMD3<Double>
    private let navy = Colour(30, 45, 80)
    private let orange = Colour(225, 110, 50)
    private let word = CGRect(x: 0.1, y: 0.1, width: 0.3, height: 0.06)
    private let secret = CGRect(x: 0.06, y: 0.64, width: 0.5, height: 0.08)

    /// Navy on the left of a slanted edge and orange on its right, with a little grain, as a photo has.
    private func photo(
        scale: Int = 1, hasMark: Bool = false, hasChip: Bool = false,
        secret isOn: (Int, Int) -> Bool = { _, _ in false }
    )
        throws -> CardPixels
    {
        let (w, h) = (CardPixels.faceWidth * scale, CardPixels.faceHeight * scale)
        var bytes = [UInt8](repeating: 255, count: w * h * 4)
        for y in 0..<h {
            for x in 0..<w {
                let (u, v) = (Double(x) / Double(w), Double(y) / Double(h))
                var colour = u + v * 0.3 < 0.8 ? navy : orange
                let spot = CGPoint(x: u, y: v)
                if word.contains(spot), Int((u - word.minX) * 100) % 3 == 0 { colour = Colour(250, 250, 250) }
                if secret.contains(spot), isOn(x / scale, y / scale) { colour = Colour(250, 250, 250) }
                if hasChip, CGRect(x: 0.08, y: 0.35, width: 0.12, height: 0.15).contains(spot) {
                    colour = Colour(216, 184, 99)
                }
                if hasMark {
                    let down = (v - 0.8) * Double(CardPixels.faceHeight)
                    let red = hypot((u - 0.8) * Double(CardPixels.faceWidth), down) < 50
                    let yellow = hypot((u - 0.8) * Double(CardPixels.faceWidth) - 62, down) < 50
                    if yellow { colour = Colour(247, 158, 27) }
                    if red { colour = Colour(235, 0, 27) }
                    if red, yellow { colour = Colour(255, 95, 0) }
                }
                let grain = Double((x / scale * 7 + y / scale * 13) % 5) - 2
                for channel in 0..<3 {
                    bytes[(y * w + x) * 4 + channel] = UInt8(min(max(colour[channel] + grain, 0), 255))
                }
            }
        }
        return try #require(CardPixels(width: w, height: h, bytes: bytes))
    }

    private func scan(secret isOn: @escaping (Int, Int) -> Bool = { _, _ in false }) throws -> CardDrawing.Scan {
        CardDrawing.Scan(
            photo: try photo(secret: isOn), fine: try photo(scale: 2, secret: isOn), words: [word], bank: nil,
            secrets: [secret])
    }

    /// The heart of it: two cards that differ only in the owner's details are drawn the same, byte for byte.
    @Test func nothingOfTheOwnersDetailsIsDrawn() throws {
        let one = CardDrawing.draw(try scan { x, _ in x % 11 < 5 })
        let other = CardDrawing.draw(try scan { x, y in (x + y) % 9 < 4 })
        #expect(one.face == other.face)
    }

    @Test func theShapesAndTheBanksWordAreDrawn() throws {
        let drawn = CardDrawing.draw(try scan())
        #expect(drawn.missing.isEmpty)
        let left = drawn.face.average(in: CGRect(x: 0.4, y: 0.3, width: 0.05, height: 0.05))
        let right = drawn.face.average(in: CGRect(x: 0.9, y: 0.5, width: 0.05, height: 0.05))
        #expect(left.z > left.x && right.x > right.z * 2)
        // The edge is where it was, sharp, also at the card's own rim.
        #expect(drawn.face.average(in: CGRect(x: 0.76, y: 0.01, width: 0.02, height: 0.02)).x < 0.4)
        #expect(drawn.face.average(in: CGRect(x: 0.82, y: 0.01, width: 0.02, height: 0.02)).x > 0.6)
        // White bars on navy.
        let bar = drawn.face.average(in: CGRect(x: 0.102, y: 0.12, width: 0.006, height: 0.02))
        #expect(CardPixels.brightness(bar) > 0.7)
    }

    @Test func mastercardsCirclesAreFoundAndNothingElseIs() throws {
        let place = try #require(Mastercard.find(in: try photo(hasMark: true)))
        #expect(abs(place.minX - 0.75) < 0.02 && abs(place.midY - 0.8) < 0.02)
        #expect(Mastercard.find(in: try photo()) == nil)
    }

    /// The lines on a chip can be read as a word, small or with what is beside it. The chip is still drawn.
    @Test func aChipReadAsAWordIsStillDrawn() throws {
        let seen = [
            CGRect(x: 0.08, y: 0.36, width: 0.12, height: 0.13), CGRect(x: 0.05, y: 0.33, width: 0.3, height: 0.2),
        ]
        for box in seen {
            let drawn = CardDrawing.draw(
                CardDrawing.Scan(
                    photo: try photo(hasChip: true), fine: try photo(scale: 2, hasChip: true), words: [], bank: nil,
                    secrets: [box]))
            #expect(drawn.marks.contains { abs($0.midY - 0.43) < 0.03 && $0.midX < 0.2 })
        }
        #expect(CardDrawing.draw(try scan()).marks.isEmpty)
    }

    /// A card whose hue changes across it keeps to its own colours out to the rim.
    @Test func aChangingHueDoesNotRunWildAtTheRim() throws {
        func photo(_ scale: Int) throws -> CardPixels {
            let (w, h) = (CardPixels.faceWidth * scale, CardPixels.faceHeight * scale)
            var bytes = [UInt8](repeating: 255, count: w * h * 4)
            for y in 0..<h {
                for x in 0..<w {
                    let (u, v) = (Double(x) / Double(w), Double(y) / Double(h))
                    let colour = Colour(90 + 120 * u, 70 + 40 * v, 190 - 110 * u)
                    for channel in 0..<3 { bytes[(y * w + x) * 4 + channel] = UInt8(colour[channel]) }
                }
            }
            return try #require(CardPixels(width: w, height: h, bytes: bytes))
        }
        let face = CardDrawing.draw(
            CardDrawing.Scan(photo: try photo(1), fine: try photo(2), words: [], bank: nil, secrets: [secret])
        ).face
        for (x, inner) in [(0.005, 0.1), (0.97, 0.88)] {
            for y in [0.01, 0.5, 0.96] {
                let rim = face.average(in: CGRect(x: x, y: y, width: 0.02, height: 0.03))
                let near = face.average(in: CGRect(x: inner, y: min(max(y, 0.1), 0.85), width: 0.02, height: 0.03))
                #expect(CardPixels.brightness(rim) > CardPixels.brightness(near) * 0.75)
            }
        }
    }

    /// An edge in two pieces, with a word over its middle, is one straight edge again.
    @Test func anEdgeRunsOnBehindWhatHidesIt() {
        let (w, h) = (200, 120)
        var labels = [Int](repeating: 0, count: w * h)
        for y in 0..<h {
            for x in 0..<w {
                labels[y * w + x] = Double(x) > 60 + Double(y) * 0.5 ? 1 : 0
                if (45..<75).contains(y), (40..<160).contains(x) { labels[y * w + x] = -1 }
            }
        }
        let plan = Outline(labels, width: w, height: h).filled()
        let across = w * Outline.scale
        for y in stride(from: 10, to: h - 10, by: 10) {
            let edge = 60 + Double(y) * 0.5
            let row = y * Outline.scale * across
            #expect(plan[row + Int(edge - 5) * Outline.scale] == 0)
            #expect(plan[row + Int(edge + 5) * Outline.scale] == 1)
        }
    }
}

import Foundation
import Testing

@testable import Kaasu

/// Made-up pictures with a made-up number over them. The edges that run under the number have to come out where they were.
struct EdgeRepairTests {
    private typealias Colour = SIMD3<Double>
    private let size = (width: 720, height: 454)
    private let hole = CGRect(x: 0.08, y: 0.56, width: 0.52, height: 0.12)

    /// Each pixel is the mean of nine places in it, so edges are as soft as a photo's.
    private func picture(_ design: (Double, Double) -> Colour, number: ((Int, Int) -> Bool)? = nil) throws -> CardPixels
    {
        var bytes = [UInt8](repeating: 255, count: size.width * size.height * 4)
        for y in 0..<size.height {
            for x in 0..<size.width {
                let spot = CGPoint(x: Double(x) / Double(size.width), y: Double(y) / Double(size.height))
                let isNumber = number.map { $0(x, y) && hole.insetBy(dx: 0.004, dy: 0.006).contains(spot) } ?? false
                var colour = Colour(250, 250, 250)
                if !isNumber {
                    colour = .zero
                    for v in [-0.33, 0, 0.33] {
                        for u in [-0.33, 0, 0.33] { colour += design(Double(x) + u, Double(y) + v) / 9 }
                    }
                }
                for channel in 0..<3 { bytes[(y * size.width + x) * 4 + channel] = UInt8(colour[channel]) }
            }
        }
        return try #require(CardPixels(width: size.width, height: size.height, bytes: bytes))
    }

    private func sky(_ y: Double) -> Colour {
        Colour(240, 150, 100) * (1 - y / 454) + Colour(130, 60, 110) * (y / 454)
    }

    /// Two rows of hills under a sun. The far hills' valley and a near hill's top are both under the number.
    private func hills(_ x: Double, _ y: Double) -> Colour {
        if y > 285 + abs(x - 180) * 0.4 { return Colour(24, 28, 52) }
        if y > 280 - abs(abs(x - 300) - 170) * 0.9 { return Colour(74, 58, 100) }
        return hypot(x - 300, y - 200) < 62 ? Colour(255, 240, 170) : sky(y)
    }

    private func bands(_ x: Double, _ y: Double) -> Colour {
        let across = x + y * 0.6
        if (180...240).contains(across) { return Colour(240, 120, 60) }
        if (420...500).contains(across) { return Colour(250, 200, 80) }
        return Colour(25, 80, 130)
    }

    private func moon(_ x: Double, _ y: Double) -> Colour {
        hypot(x - 260, y - 270) < 90 ? Colour(240, 236, 220) : sky(y)
    }

    /// A moon that goes down behind a hill, all under the number.
    private func moonset(_ x: Double, _ y: Double) -> Colour {
        y > 300 + abs(x - 250) * 0.25 ? Colour(40, 70, 60) : moon(x, y)
    }

    private func miss(_ one: CardPixels, _ other: CardPixels) throws -> Double {
        let area = try #require(one.pixels(in: hole))
        var sum = 0.0
        for y in area.y {
            for x in area.x {
                for channel in 0..<3 {
                    let at = (y * one.width + x) * 4 + channel
                    sum += abs(Double(one.bytes[at]) - Double(other.bytes[at]))
                }
            }
        }
        return sum / Double(area.x.count * area.y.count * 3)
    }

    /// "see here image is wrong and see the photo of 1st image taken."
    @Test func edgesUnderTheNumberRunOn() throws {
        for design in [hills, bands, moon, moonset] {
            let card = try picture(design) { x, _ in x % 13 < 6 }
            let repaired = EdgeRepair.repaired(card, holes: [hole], avoid: [])
            #expect(repaired.left.isEmpty)
            let off = try miss(repaired.picture, picture(design))
            let old = try miss(PictureWipe.wipe(card, holes: [hole]), picture(design))
            #expect(off < 1.5)
            #expect(old > off * 2.5)
        }
    }

    /// How big the wiped box is, and how near the next one, depends on how the words were read.
    @Test func theSizeOfTheBoxesDoesNotMatter() throws {
        let truth = try picture(hills)
        for grown in stride(from: 0.0, through: 9, by: 3) {
            let boxes = [hole, CGRect(x: 0.08, y: 0.715, width: 0.3, height: 0.06)].map {
                $0.insetBy(dx: -grown / 720, dy: -grown / 454)
            }
            let repaired = EdgeRepair.repaired(truth, holes: boxes, avoid: [])
            #expect(repaired.left.isEmpty)
            #expect(try miss(repaired.picture, truth) < 1.5)
        }
    }

    /// Beside a short box under a long one the card can be seen, and what is there counts: here most of a moon.
    @Test func whatIsBesideAShortBoxIsUsed() throws {
        let design: (Double, Double) -> Colour = { x, y in
            hypot(x - 320, y - 330) < 45 ? Colour(240, 236, 220) : self.sky(y)
        }
        let truth = try picture(design)
        let boxes = [hole, CGRect(x: 0.08, y: 0.69, width: 0.15, height: 0.14)]
        let repaired = EdgeRepair.repaired(truth, holes: boxes, avoid: [])
        #expect(repaired.left.isEmpty)
        #expect(try miss(repaired.picture, truth) < 2.5)
    }

    /// Whatever the number was, the card comes out the same.
    @Test func theNumberChangesNothing() throws {
        for design in [hills, bands, moon, moonset] {
            let one = EdgeRepair.repaired(try picture(design) { x, _ in x % 13 < 6 }, holes: [hole], avoid: [])
            let other = EdgeRepair.repaired(
                try picture(design) { x, y in (x + y) % 9 < 4 }, holes: [hole], avoid: [])
            #expect(one.picture == other.picture)
            #expect(one.left == other.left)
        }
    }

    /// It never guesses: edges that can't be followed are left to `PictureWipe`, and the photo isn't touched.
    @Test func aTextureIsLeftAlone() throws {
        let leaves = try picture { x, y in
            let value = sin(x / 5 + 3 * sin(y / 11)) + sin(y / 4 + 2 * sin(x / 9)) + sin((x + y) / 7)
            return Colour(125 + 40 * value, 120 + 35 * value, 60 + 15 * value)
        }
        let repaired = EdgeRepair.repaired(leaves, holes: [hole], avoid: [])
        #expect(repaired.left == [hole])
        #expect(repaired.picture == leaves)
    }
}

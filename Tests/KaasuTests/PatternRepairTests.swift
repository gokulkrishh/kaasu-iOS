import Foundation
import Testing

@testable import Kaasu

/// Made-up patterns with a made-up number over them. What was under the number has to come back as it was.
struct PatternRepairTests {
    private typealias Colour = SIMD3<Double>
    private let size = (width: 720, height: 454)
    private let hole = CGRect(x: 0.08, y: 0.56, width: 0.52, height: 0.09)

    private func picture(_ design: (Double, Double) -> Colour, number: ((Int, Int) -> Bool)? = nil) throws -> CardPixels
    {
        var bytes = [UInt8](repeating: 255, count: size.width * size.height * 4)
        for y in 0..<size.height {
            for x in 0..<size.width {
                let spot = CGPoint(x: Double(x) / Double(size.width), y: Double(y) / Double(size.height))
                let isNumber = number.map { $0(x, y) && hole.insetBy(dx: 0.004, dy: 0.006).contains(spot) } ?? false
                let colour = isNumber ? Colour(250, 250, 250) : design(Double(x), Double(y))
                for channel in 0..<3 { bytes[(y * size.width + x) * 4 + channel] = UInt8(colour[channel]) }
            }
        }
        return try #require(CardPixels(width: size.width, height: size.height, bytes: bytes))
    }

    private func ground(_ x: Double, _ y: Double) -> Colour { Colour(70 + x / 12, 30, 90 + y / 20) }

    private func circles(_ x: Double, _ y: Double) -> Colour {
        let middles: [(Double, Double, Double)] = [
            (90, 210, 60), (210, 290, 48), (300, 230, 70), (420, 260, 55), (520, 160, 62), (600, 330, 58),
            (150, 90, 52),
        ]
        let isOn = middles.contains { abs(hypot(x - $0.0, y - $0.1) - $0.2) < 2.5 }
        return isOn ? Colour(235, 170, 80) : ground(x, y)
    }

    private func shapes(_ x: Double, _ y: Double) -> Colour {
        let row = Int(y / 50)
        let across = x + (row.isMultiple(of: 2) ? 0 : 24)
        let (u, v) = (across.truncatingRemainder(dividingBy: 48) - 24, y.truncatingRemainder(dividingBy: 50) - 25)
        let isOn = Int(across / 48).isMultiple(of: 2) ? hypot(u, v) < 9 : max(abs(u), abs(v)) < 8
        return isOn ? Colour(240, 210, 150) : ground(x, y)
    }

    /// How far the filled place is from what was there, out of 255.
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

    /// "some circles are missed."
    @Test func circlesUnderTheNumberComeBack() throws {
        let card = try picture(circles) { x, _ in x % 13 < 6 }
        let repaired = try #require(PatternRepair.repaired(card, holes: [hole], avoid: []))
        #expect(try miss(repaired, picture(circles)) < 3)
        #expect(try miss(PictureWipe.wipe(card, holes: [hole]), picture(circles)) > 6)
    }

    /// A reflection lies across the card, and no one smooth colour is under the circles.
    private func shining(_ x: Double, _ y: Double) -> Colour {
        let across = (x + y * 0.4 - 380) / 60
        let light = 0.45 * exp(-across * across)
        return circles(x, y) * (1 - light) + Colour(250, 250, 250) * light
    }

    @Test func circlesUnderAReflectionComeBack() throws {
        let card = try picture(shining) { x, _ in x % 13 < 6 }
        let repaired = try #require(PatternRepair.repaired(card, holes: [hole], avoid: []))
        #expect(try miss(repaired, picture(shining)) < 4)
    }

    /// With a date and a name under the number, little of a circle there can be seen: a short arc above and one below.
    @Test func circlesMostlyOutOfSightComeBack() throws {
        let truth = try picture(circles)
        for grown in stride(from: 0.0, through: 6, by: 3) {
            let boxes = [hole, CGRect(x: 0.08, y: 0.69, width: 0.24, height: 0.05)].map {
                $0.insetBy(dx: -grown / 720, dy: -grown / 454)
            }
            let repaired = try #require(PatternRepair.repaired(truth, holes: boxes, avoid: []))
            #expect(try miss(repaired, truth) < 3)
        }
    }

    @Test func aPatternThatRepeatsComesBack() throws {
        let card = try picture(shapes) { x, _ in x % 13 < 6 }
        let repaired = try #require(PatternRepair.repaired(card, holes: [hole], avoid: []))
        #expect(try miss(repaired, picture(shapes)) < 3)
    }

    /// Whatever the number was, the card comes out the same.
    @Test func theNumberChangesNothing() throws {
        for design in [circles, shapes, shining] {
            let one = PatternRepair.repaired(try picture(design) { x, _ in x % 13 < 6 }, holes: [hole], avoid: [])
            let other = PatternRepair.repaired(
                try picture(design) { x, y in (x + y) % 9 < 4 }, holes: [hole], avoid: [])
            #expect(one != nil && one == other)
        }
    }

    /// It never guesses: a picture is left to `PictureWipe`.
    @Test func aPictureIsLeftAlone() throws {
        let hills = try picture { x, y in
            let sky = Colour(240, 170, 90) * (1 - y / 454) + Colour(90, 40, 110) * (y / 454)
            return y > 380 - abs(x - 400) * 0.6 && y > 200 ? Colour(40, 30, 60) : sky
        }
        #expect(PatternRepair.repaired(hills, holes: [hole], avoid: []) == nil)
        #expect(PatternRepair.repaired(try picture(ground), holes: [hole], avoid: []) == nil)
    }
}

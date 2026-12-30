import Foundation
import Testing

@testable import Kaasu

/// A made-up card seen as a real one is: under a coloured light, with the room mirrored in it and the table round it.
struct CardLightTests {
    private typealias Colour = SIMD3<Double>
    private let secret = CGRect(x: 0.06, y: 0.6, width: 0.5, height: 0.08)
    private let word = CGRect(x: 0.1, y: 0.1, width: 0.3, height: 0.06)
    private let chip = CGRect(x: 0.09, y: 0.34, width: 0.126, height: 0.152)
    private let black = Colour(24, 22, 20)
    private let gold = Colour(222, 186, 118)

    private func seen(_ colour: Colour, veil: Double) -> Colour {
        let gain = Colour(0.75, 1.3, 1.4)
        var result = Colour.zero
        for channel in 0..<3 {
            let own = Double(CardLight.linear(Float(colour[channel] / 255)))
            let light = min((own + veil) * gain[channel] * 0.7, 1)
            result[channel] = light <= 0.0031308 ? light * 12.92 : 1.055 * pow(light, 1 / 2.4) - 0.055
        }
        return result * 255
    }

    /// `design` gives the card's own colour at a place, in parts of the card.
    private func photo(
        scale: Int, rim: Int = 0, glare: Double? = nil, by shift: Int = 0, _ design: (Double, Double) -> Colour
    ) throws -> CardPixels {
        let (w, h) = (CardPixels.faceWidth * scale, CardPixels.faceHeight * scale)
        let edge = Double(rim * scale)
        var bytes = [UInt8](repeating: 255, count: w * h * 4)
        for y in 0..<h {
            for x in 0..<w {
                let u = (Double(x + shift) - edge) / (Double(w) - edge * 2)
                let v = (Double(y) - edge) / (Double(h) - edge * 2)
                var veil = 0.06
                if let glare, abs(u - glare) < 0.08 { veil += 0.3 }
                let isCard = u >= 0 && u <= 1 && v >= 0 && v <= 1
                let colour = isCard ? seen(design(u, v), veil: veil) : Colour(170, 130, 90)
                for channel in 0..<3 { bytes[(y * w + x) * 4 + channel] = UInt8(min(max(colour[channel], 0), 255)) }
            }
        }
        return try #require(CardPixels(width: w, height: h, bytes: bytes))
    }

    /// Black with a gold chip and Mastercard's circles.
    private func plain(_ u: Double, _ v: Double) -> Colour {
        let spot = CGPoint(x: u, y: v)
        if chip.contains(spot) { return gold }
        let down = (v - 0.82) * Double(CardPixels.faceHeight)
        let red = hypot((u - 0.8) * Double(CardPixels.faceWidth), down) < 50
        let yellow = hypot((u - 0.8) * Double(CardPixels.faceWidth) - 62, down) < 50
        if red, yellow { return Colour(255, 95, 0) }
        if red { return Colour(235, 0, 27) }
        if yellow { return Colour(247, 158, 27) }
        if word.contains(spot), Int((u - word.minX) * 100) % 3 == 0 { return Colour(250, 250, 250) }
        return black
    }

    private func scan(_ design: (Double, Double) -> Colour, rim: Int = 0) throws -> CardDrawing.Scan {
        CardDrawing.Scan(
            photo: try photo(scale: 1, rim: rim, design), fine: try photo(scale: 2, rim: rim, design), words: [word],
            bank: nil, secrets: [secret])
    }

    /// The first real scan came out blue: the light was in the picture, not in the card.
    @Test func aBlackCardInABlueRoomIsBlack() throws {
        let scan = try scan(plain)
        let before = scan.photo.average(in: CGRect(x: 0.4, y: 0.3, width: 0.1, height: 0.1))
        #expect(before.z > 0.25 && before.z > before.x * 1.25)
        let face = CardDrawing.draw(scan).face
        // Below the sheen.
        let after = face.average(in: CGRect(x: 0.5, y: 0.85, width: 0.1, height: 0.08))
        #expect(CardPixels.brightness(after) < 0.17)
        #expect(after.max() - after.min() < 0.04)
    }

    @Test func theTableIsTrimmedAndEverythingMovesWithIt() throws {
        let fixed = CardLight.fixed(try scan(plain, rim: 14))
        for part in [
            CGRect(x: 0.3, y: 0, width: 0.3, height: 0.01), CGRect(x: 0.3, y: 0.99, width: 0.3, height: 0.01),
            CGRect(x: 0, y: 0.2, width: 0.006, height: 0.1), CGRect(x: 0.994, y: 0.2, width: 0.006, height: 0.1),
        ] {
            #expect(CardPixels.brightness(fixed.photo.average(in: part)) < 0.2)
        }
        let place = try #require(fixed.chip)
        #expect(abs(place.minX - chip.minX) < 0.012 && abs(place.midY - chip.midY) < 0.015)
        #expect(fixed.hasGoldChip)
    }

    /// Two cards that differ only in the owner's details come out the same, also with the photo kept and frames merged.
    @Test func theOwnersDetailsChangeNothing() throws {
        func rings(_ u: Double, _ v: Double) -> Colour {
            if chip.contains(CGPoint(x: u, y: v)) { return gold }
            return Int(hypot(u * 990 - 700, v * 624 - 200) / 14) % 3 == 0 ? Colour(230, 160, 70) : Colour(90, 30, 120)
        }
        func face(_ isOn: @escaping (Int, Int) -> Bool) throws -> CardPixels {
            let design = { (u: Double, v: Double) -> Colour in
                let isSecret = self.secret.insetBy(dx: 0.004, dy: 0.006).contains(CGPoint(x: u, y: v))
                return isSecret && isOn(Int(u * 990), Int(v * 624)) ? Colour(250, 250, 250) : rings(u, v)
            }
            var scan = try scan(design)
            scan.words = []
            scan.frames = try [0, 1, -1].map { try photo(scale: 2, by: $0 * 2, design) }
            return CardDrawing.draw(scan).face
        }
        #expect(try face { x, _ in x % 11 < 5 } == face { x, y in (x + y) % 9 < 4 })
    }

    @Test func aGlareThatMovedIsGone() throws {
        func lines(_ u: Double, _ v: Double) -> Colour {
            let isLine = Int(u * 990) % 83 < 6 || Int(v * 624) % 71 < 6
            return isLine ? Colour(200, 120, 60) : Colour(60, 40, 110)
        }
        let frames = try [(0.2, 0), (0.45, 3), (0.7, -4), (0.95, 2), (1.2, -2)].map {
            try photo(scale: 2, glare: $0.0, by: $0.1, lines)
        }
        let clean = try photo(scale: 2, lines)
        let merged = try #require(CardFrames.merged(frames, secrets: [secret]))
        let glare = CGRect(x: 0.15, y: 0.1, width: 0.08, height: 0.4)
        let wanted = CardPixels.brightness(clean.average(in: glare))
        #expect(CardPixels.brightness(frames[0].average(in: glare)) > wanted + 0.15)
        #expect(abs(CardPixels.brightness(merged.average(in: glare)) - wanted) < 0.02)
    }

    /// A small logo with no words in it is drawn. It used to go missing.
    @Test func aMarkWithNoWordsStays() throws {
        let logo = CGRect(x: 0.82, y: 0.3, width: 0.06, height: 0.09)
        let face = CardDrawing.draw(
            try scan { u, v in logo.contains(CGPoint(x: u, y: v)) ? Colour(250, 250, 250) : self.plain(u, v) }
        ).face
        #expect(CardPixels.brightness(face.average(in: logo.insetBy(dx: 0.015, dy: 0.02))) > 0.7)
    }

    /// A card of blended colours keeps its own artwork, with the number's place filled.
    @Test func aPictureIsKeptAndItsHoleFilled() throws {
        func dusk(_ u: Double, _ v: Double) -> Colour {
            let sky = Colour(240, 170, 90) * (1 - v) + Colour(90, 40, 110) * v
            return v > 0.75 - abs(u - 0.6) * 0.8 && v > 0.45 ? Colour(40, 30, 60) : sky
        }
        let isIn = secret.insetBy(dx: 0.004, dy: 0.006)
        var scan = try scan { u, v in isIn.contains(CGPoint(x: u, y: v)) ? Colour(255, 255, 255) : dusk(u, v) }
        scan.words = []
        let face = CardDrawing.draw(scan).face
        #expect(CardPixels.brightness(face.average(in: secret)) < 0.6)
        // The slope of the hill, clear of the hole, is where it was.
        #expect(CardPixels.brightness(face.average(in: CGRect(x: 0.6, y: 0.8, width: 0.05, height: 0.05))) < 0.3)
        #expect(CardPixels.brightness(face.average(in: CGRect(x: 0.6, y: 0.1, width: 0.05, height: 0.05))) > 0.45)
    }
}

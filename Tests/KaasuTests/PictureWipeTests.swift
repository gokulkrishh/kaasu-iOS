import Foundation
import Testing

@testable import Kaasu

struct PictureWipeTests {
    private let width = 200
    private let height = 126

    /// Slanted stripes over a colour that changes across the card.
    private func picture(_ mark: (Int, Int) -> Bool = { _, _ in false }) throws -> CardPixels {
        var bytes: [UInt8] = []
        for y in 0..<height {
            for x in 0..<width {
                let stripe = (x + y) % 12 < 4 ? 40 : 0
                bytes += mark(x, y) ? [255, 255, 255, 255] : [UInt8(x / 2 + stripe), UInt8(y + stripe), 120, 255]
            }
        }
        return try #require(CardPixels(width: width, height: height, bytes: bytes))
    }

    private let hole = CGRect(x: 0.2, y: 0.5, width: 0.5, height: 0.16)

    private func isInHole(_ x: Int, _ y: Int) -> Bool { (40..<140).contains(x) && (63..<84).contains(y) }

    /// The heart of it: what was in the hole has no part in what is kept. Two cards that differ only there end as the
    /// same picture, byte for byte.
    @Test func nothingOfWhatWasThereIsLeft() throws {
        let one = try picture { x, y in isInHole(x, y) && x % 7 < 3 }
        let other = try picture { x, y in isInHole(x, y) && (x * y) % 5 == 0 }
        #expect(one != other)
        #expect(PictureWipe.wipe(one, holes: [hole]) == PictureWipe.wipe(other, holes: [hole]))
        #expect(
            PictureWipe.wipe(one, holes: [hole], isPlain: true) == PictureWipe.wipe(other, holes: [hole], isPlain: true)
        )
    }

    @Test func theRestIsUntouchedAndThePatternGoesOn() throws {
        let clean = try picture()
        let wiped = PictureWipe.wipe(try picture { x, y in isInHole(x, y) && x % 7 < 3 }, holes: [hole])
        var off = 0
        for y in 0..<height {
            for x in 0..<width {
                for channel in 0..<3 {
                    let at = (y * width + x) * 4 + channel
                    if isInHole(x, y) {
                        off += abs(Int(wiped.bytes[at]) - Int(clean.bytes[at]))
                    } else {
                        #expect(wiped.bytes[at] == clean.bytes[at])
                    }
                }
            }
        }
        // Flat colour alone would be off by about 12 a channel here.
        #expect(Double(off) / Double(100 * 21 * 3) < 8)
    }

    @Test func aHoleOverEverythingLeavesNothing() throws {
        let all = CGRect(x: -1, y: -1, width: 3, height: 3)
        let wiped = PictureWipe.wipe(try picture(), holes: [all])
        #expect(Set(wiped.bytes) == [96, 255])
        #expect(PictureWipe.wipe(try picture(), holes: []) == (try picture()))
    }
}

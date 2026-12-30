import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// A card's face in 72 by 45 colours, enough to tell its front from its back.
nonisolated struct CardGlance: Equatable, Sendable {
    static let width = 72
    static let height = 45
    let pixels: CardPixels

    /// How much of the card is washed out by a reflection, 0 to 1. Counted in squares of three by three, so that small
    /// white print isn't one.
    var glare: Double {
        var white = 0
        for y in stride(from: 0, to: pixels.height - 2, by: 3) {
            for x in stride(from: 0, to: pixels.width - 2, by: 3) {
                let isWhite = (0..<3).allSatisfy { channel in
                    var sum = 0
                    for row in y..<(y + 3) {
                        for column in x..<(x + 3) {
                            sum += Int(pixels.bytes[(row * pixels.width + column) * 4 + channel])
                        }
                    }
                    return sum > 249 * 9
                }
                if isWhite { white += 1 }
            }
        }
        return Double(white) / Double((pixels.width / 3) * (pixels.height / 3))
    }

    /// How far the two look like one side of one card, 0 to 1. A card turned half round is the same side, so the nearer
    /// way counts.
    ///
    /// Light can't be trusted: a reflection moves with the hand, and the camera brightens and dims. So it is the drawing
    /// that is compared, a small square at a time, each with its own light taken out and moved a little to where it fits
    /// best. The middle one of the squares is the answer, and a reflection over some of them changes nothing.
    func likeness(to other: CardGlance) -> Double {
        guard pixels.width == other.pixels.width, pixels.height == other.pixels.height else { return 0 }
        let (mine, theirs) = (grey, other.grey)
        let squares = Self.squares(of: mine, width: pixels.width, height: pixels.height)
        // Nothing drawn on it to compare: only its colours can tell.
        guard squares.count >= 3 else { return difference(from: other) < 0.05 ? 1 : 0 }
        return [theirs, theirs.reversed()].map { way in
            let fits = squares.map { fit($0, of: mine, on: way) }.sorted()
            return max(0, (fits[(fits.count - 1) / 2] + fits[fits.count / 2]) / 2)
        }.max() ?? 0
    }

    private static let square = 9
    private static let slack = 2

    private var grey: [Double] {
        stride(from: 0, to: pixels.bytes.count, by: 4).map { at in
            Double(pixels.bytes[at]) * 0.299 + Double(pixels.bytes[at + 1]) * 0.587
                + Double(pixels.bytes[at + 2]) * 0.114
        }
    }

    /// The squares with something drawn in them.
    private static func squares(of grey: [Double], width: Int, height: Int) -> [(x: Int, y: Int)] {
        var found: [(x: Int, y: Int)] = []
        for y in stride(from: 0, through: height - square, by: square) {
            for x in stride(from: 0, through: width - square, by: square) {
                let values = (y..<(y + square)).flatMap { row in grey[(row * width + x)..<(row * width + x + square)] }
                let mean = values.reduce(0, +) / Double(values.count)
                let spread = values.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Double(values.count)
                if spread > 25 { found.append((x, y)) }
            }
        }
        return found
    }

    /// How well one square fits the other picture at the best place near its own: 1 is the same drawing.
    private func fit(_ from: (x: Int, y: Int), of mine: [Double], on theirs: [Double]) -> Double {
        let (width, side) = (pixels.width, Self.square)
        let count = Double(side * side)
        var best = -1.0
        for top in max(0, from.y - Self.slack)...min(pixels.height - side, from.y + Self.slack) {
            for left in max(0, from.x - Self.slack)...min(width - side, from.x + Self.slack) {
                var (a, b, aa, bb, ab) = (0.0, 0.0, 0.0, 0.0, 0.0)
                for row in 0..<side {
                    let (first, second) = ((from.y + row) * width + from.x, (top + row) * width + left)
                    for column in 0..<side {
                        let (one, two) = (mine[first + column], theirs[second + column])
                        a += one
                        b += two
                        aa += one * one
                        bb += two * two
                        ab += one * two
                    }
                }
                let spread = max(0, aa - a * a / count) * max(0, bb - b * b / count)
                // The camera's own noise on a plain square isn't a drawing.
                best = max(best, (ab - a * b / count) / (spread.squareRoot() + count * 2))
            }
        }
        return best
    }

    /// How different the colours of two faces are, 0 to 1.
    private func difference(from other: CardGlance) -> Double {
        let count = pixels.width * pixels.height
        var (straight, turned) = (0, 0)
        for index in 0..<count {
            for channel in 0..<3 {
                let value = Int(pixels.bytes[index * 4 + channel])
                straight += abs(value - Int(other.pixels.bytes[index * 4 + channel]))
                turned += abs(value - Int(other.pixels.bytes[(count - 1 - index) * 4 + channel]))
            }
        }
        return Double(min(straight, turned)) / Double(count * 3 * 255)
    }
}

nonisolated extension CardWords {
    /// Whether two readings are of one side: most of what is printed is the same words in the same places. The second
    /// check, on the picture about to be taken as the back, for when the light fooled the first. A back may well have
    /// its bank's name where the front has it, so one line in common isn't enough.
    static func isOneSide(_ one: [PrintedLine], _ other: [PrintedLine]) -> Bool {
        func letters(_ lines: [PrintedLine]) -> Int { lines.reduce(0) { $0 + $1.words.joined().count } }
        let all = max(letters(one), letters(other))
        guard all >= 8 else { return false }
        return [false, true].contains { isTurned in
            let same = one.filter { line in
                let middle = CGPoint(x: line.box.midX, y: line.box.midY)
                return other.contains { seen in
                    let place = CGPoint(
                        x: isTurned ? 1 - seen.box.midX : seen.box.midX,
                        y: isTurned ? 1 - seen.box.midY : seen.box.midY)
                    return abs(place.x - middle.x) < 0.1 && abs(place.y - middle.y) < 0.1
                        && seen.words.joined() == line.words.joined()
                }
            }
            return letters(same) * 2 >= all
        }
    }
}

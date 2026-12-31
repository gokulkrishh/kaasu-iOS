import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// Puts back a pattern where the number was, worked out from the rest of the card.
///
/// Like `PictureWipe`, it throws away what is in the holes before anything else, so what it draws says nothing about
/// what was there. It knows two kinds of pattern: one that repeats, which is moved over itself, and overlapping circles,
/// each worked out from the arcs that can still be seen. It measures how well either explains what is visible, and
/// gives nil when neither does.
nonisolated enum PatternRepair {
    /// `avoid` are places that aren't the pattern: words, the chip, a logo. `edge` is how many pixels at the card's edge
    /// are drawn again too, as the table can show there.
    static func repaired(_ picture: CardPixels, holes: [CGRect], avoid: [CGRect], edge: Int = 0) -> CardPixels? {
        if let marks = PatternMarks(picture, holes: holes, avoid: avoid, edge: edge, isUneven: false),
            let drawn = Repeat.drawn(marks)
        {
            return painted(picture, marks, drawn)
        }
        // A reflection across the card isn't part of the lines on it.
        guard let marks = PatternMarks(picture, holes: holes, avoid: avoid, edge: edge, isUneven: true),
            let drawn = Circles.drawn(marks)
        else { return nil }
        return painted(picture, marks, drawn)
    }

    private static func painted(
        _ picture: CardPixels, _ marks: PatternMarks, _ drawn: [SIMD3<Float>]
    ) -> CardPixels {
        var result = picture
        for index in marks.isHole.indices where marks.isHole[index] {
            let value = marks.ground[index] + drawn[index]
            for channel in 0..<3 {
                result.bytes[index * 4 + channel] = UInt8(min(max(value[channel].rounded(), 0), 255))
            }
            result.bytes[index * 4 + 3] = 255
        }
        return result
    }
}

/// The card's plain ground, and the marks printed on it.
nonisolated private struct PatternMarks {
    let width: Int
    let height: Int
    let holes: [(x: Range<Int>, y: Range<Int>)]
    /// The strips along the card's edge that are drawn again.
    let edges: [(x: Range<Int>, y: Range<Int>)]
    var isHole: [Bool]
    /// Outside the holes, and part of the pattern.
    var isKnown: [Bool]
    /// 0 to 255.
    var ground: [SIMD3<Float>]
    /// What is on the ground: the picture less the ground, and none where it isn't known.
    var marks: [SIMD3<Float>]

    /// `isUneven` takes the ground as it is near each place, and not as one smooth surface.
    init?(_ picture: CardPixels, holes parts: [CGRect], avoid: [CGRect], edge: Int, isUneven: Bool) {
        let (w, h) = (picture.width, picture.height)
        (width, height) = (w, h)
        holes = parts.compactMap { picture.pixels(in: $0) }
        guard !holes.isEmpty else { return nil }
        edges = edge > 0 ? [(0..<w, 0..<edge), (0..<w, h - edge..<h), (0..<edge, 0..<h), (w - edge..<w, 0..<h)] : []
        isHole = Array(repeating: false, count: w * h)
        // The outermost pixels are the card's edge.
        let rim = h / 35
        isKnown = (0..<w * h).map { index in
            let (x, y) = (index % w, index / w)
            return x >= rim && x < w - rim && y >= rim && y < h - rim
        }
        for area in holes + edges {
            for y in area.y {
                for x in area.x {
                    isHole[y * w + x] = true
                    isKnown[y * w + x] = false
                }
            }
        }
        for area in avoid.compactMap({ picture.pixels(in: $0) }) {
            for y in area.y {
                for x in area.x { isKnown[y * w + x] = false }
            }
        }
        var values = Array(repeating: SIMD3<Float>.zero, count: w * h)
        for index in values.indices where isKnown[index] {
            let at = index * 4
            values[index] = SIMD3(
                Float(picture.bytes[at]), Float(picture.bytes[at + 1]), Float(picture.bytes[at + 2]))
        }
        let surface = isUneven ? Self.near(values, isKnown, width: w) : Self.plain(values, isKnown, width: w)
        guard let plain = surface else { return nil }
        ground = plain
        marks = values
        for index in marks.indices {
            marks[index] = isKnown[index] ? values[index] - plain[index] : .zero
        }
    }

    /// A smooth surface under the marks. What is far from it counts less each time round. Nil when most of the card
    /// isn't near one: that is a picture, not a pattern on a ground.
    private static func plain(_ values: [SIMD3<Float>], _ isKnown: [Bool], width: Int) -> [SIMD3<Float>]? {
        let height = values.count / width
        func powers(_ x: Int, _ y: Int) -> SIMD8<Float> {
            let (u, v) = (Float(x) / Float(width) * 2 - 1, Float(y) / Float(height) * 2 - 1)
            return SIMD8(1, u, v, u * u, v * v, u * v, u * u * u, 0)
        }
        var points: [(row: SIMD8<Float>, value: SIMD3<Float>)] = []
        let step = max(2, height / 100)
        for y in stride(from: 0, to: height, by: step) {
            for x in stride(from: 0, to: width, by: step) where isKnown[y * width + x] {
                points.append((powers(x, y), values[y * width + x]))
            }
        }
        guard points.count > 200 else { return nil }
        func value(_ terms: [SIMD8<Float>], _ row: SIMD8<Float>) -> SIMD3<Float> {
            SIMD3((terms[0] * row).sum(), (terms[1] * row).sum(), (terms[2] * row).sum())
        }
        var weights = Array(repeating: Float(1), count: points.count)
        var terms: [SIMD8<Float>] = []
        for _ in 0..<25 {
            guard let found = solve(points, weights) else { return nil }
            terms = found
            for (index, point) in points.enumerated() {
                let miss = point.value - value(terms, point.row)
                let far = (miss * miss).sum() / 16
                weights[index] = 1 / (1 + far * far)
            }
        }
        let misses = points.map { point in
            let miss = point.value - value(terms, point.row)
            return (miss * miss).sum()
        }.sorted()
        guard misses[misses.count / 2] < 100 else { return nil }
        return values.indices.map { value(terms, powers($0 % width, $0 / width)) }
    }

    /// The ground as it is near each place: the colour most of the pixels round it have. Nil when it's mostly unknown.
    private static func near(_ values: [SIMD3<Float>], _ isKnown: [Bool], width: Int) -> [SIMD3<Float>]? {
        let height = values.count / width
        var grid = CoarseGrid(width: width, height: height, size: 12)
        let reach = height / 18
        for at in grid.values.indices {
            let (x, y) = (at % grid.across * 12 + 6, at / grid.across * 12 + 6)
            var round: [SIMD3<Float>] = []
            for v in stride(from: max(0, y - reach), to: min(height, y + reach), by: 4) {
                for u in stride(from: max(0, x - reach), to: min(width, x + reach), by: 4) where isKnown[v * width + u]
                {
                    round.append(values[v * width + u])
                }
            }
            // Too few to tell the ground from the lines on it.
            guard round.count > reach * reach / 9 else { continue }
            var middle = SIMD3<Float>.zero
            for channel in 0..<3 { middle[channel] = round.map { $0[channel] }.sorted()[round.count / 2] }
            // The lines pull it a little their way, so again without them.
            for _ in 0..<3 {
                let like = round.filter { value in
                    let step = value - middle
                    return (step * step).sum() < 600
                }
                guard !like.isEmpty else { break }
                middle = like.reduce(.zero, +) / Float(like.count)
            }
            (grid.values[at], grid.isSeen[at]) = (middle, true)
        }
        guard grid.isSeen.count(where: { $0 }) * 2 > grid.isSeen.count else { return nil }
        grid.dropOdd(by: 14)
        grid.fill()
        return values.indices.map { grid.value($0 % width, $0 / width) }
    }

    /// Least squares, by Gauss, for the seven terms of `powers`.
    private static func solve(
        _ points: [(row: SIMD8<Float>, value: SIMD3<Float>)], _ weights: [Float]
    ) -> [SIMD8<Float>]? {
        let count = 7
        var a = [SIMD8<Double>](repeating: .zero, count: count)
        var b = [SIMD3<Double>](repeating: .zero, count: count)
        for (point, weight) in zip(points, weights) {
            let row = SIMD8<Double>(point.row)
            let value = SIMD3<Double>(point.value)
            for i in 0..<count {
                let scale = row[i] * Double(weight)
                a[i] += row * scale
                b[i] += value * scale
            }
        }
        for i in 0..<count {
            guard let top = (i..<count).max(by: { abs(a[$0][i]) < abs(a[$1][i]) }), abs(a[top][i]) > 1e-6 else {
                return nil
            }
            a.swapAt(i, top)
            b.swapAt(i, top)
            for other in 0..<count where other != i {
                let share = a[other][i] / a[i][i]
                a[other] -= a[i] * share
                b[other] -= b[i] * share
            }
        }
        return (0..<3).map { channel in
            var terms = SIMD8<Float>.zero
            for i in 0..<count { terms[i] = Float(b[i][channel] / a[i][i]) }
            return terms
        }
    }
}

/// Colours that change slowly over the card, one for each square of a few pixels.
nonisolated private struct CoarseGrid {
    let size: Int
    let across: Int
    let down: Int
    var values: [SIMD3<Float>]
    var isSeen: [Bool]

    init(width: Int, height: Int, size: Int) {
        self.size = size
        across = width / size + 1
        down = height / size + 1
        values = Array(repeating: .zero, count: across * down)
        isSeen = Array(repeating: false, count: across * down)
    }

    /// A square with a bit of a line still in it stands out from those round it, and isn't used.
    mutating func dropOdd(by limit: Float) {
        let all = self
        for at in values.indices where all.isSeen[at] {
            let (x, y) = (at % across, at / across)
            var round: [SIMD3<Float>] = []
            for v in max(0, y - 3)...min(down - 1, y + 3) {
                for u in max(0, x - 3)...min(across - 1, x + 3) where all.isSeen[v * across + u] {
                    round.append(all.values[v * across + u])
                }
            }
            let isOdd = (0..<3).contains { channel in
                let middle = round.map { $0[channel] }.sorted()[round.count / 2]
                return abs(all.values[at][channel] - middle) > limit
            }
            if isOdd { (values[at], isSeen[at]) = (.zero, false) }
        }
    }

    /// The squares that weren't seen, evenly between those that were.
    mutating func fill() {
        for _ in 0..<400 {
            for at in values.indices where !isSeen[at] {
                let (x, y) = (at % across, at / across)
                var sum = SIMD3<Float>.zero
                var count: Float = 0
                for (other, isIn) in [
                    (at - 1, x > 0), (at + 1, x < across - 1), (at - across, y > 0), (at + across, y < down - 1),
                ] where isIn {
                    sum += values[other]
                    count += 1
                }
                values[at] += (sum / count - values[at]) * 1.6
            }
        }
    }

    /// The colour at a pixel, between the squares round it.
    func value(_ x: Int, _ y: Int) -> SIMD3<Float> {
        let u = min(max((Float(x) + 0.5) / Float(size) - 0.5, 0), Float(across - 1) - 0.001)
        let v = min(max((Float(y) + 0.5) / Float(size) - 0.5, 0), Float(down - 1) - 0.001)
        let at = Int(v) * across + Int(u)
        let (s, t) = (u - u.rounded(.down), v - v.rounded(.down))
        let top = values[at] * (1 - s) + values[at + 1] * s
        let bottom = values[at + across] * (1 - s) + values[at + across + 1] * s
        return top * (1 - t) + bottom * t
    }
}

/// A pattern that repeats. The card is laid over itself at every distance, and where it fits is how it repeats.
nonisolated private enum Repeat {
    private struct Move {
        var x: Int
        var y: Int
        /// 0 for a perfect fit, 1 for none at all.
        var miss: Float
    }

    static func drawn(_ card: PatternMarks) -> [SIMD3<Float>]? {
        let moves = moves(card)
        guard let best = moves.first, best.miss < 0.06 else { return nil }
        let (w, h) = (card.width, card.height)
        var drawn = Array(repeating: SIMD3<Float>.zero, count: w * h)
        let near = h / 16
        for (number, hole) in (card.holes + card.edges).enumerated() {
            // The photo is never quite flat, so each hole takes the moves that fit best round it.
            let round = (
                x: max(0, hole.x.lowerBound - near)..<min(w, hole.x.upperBound + near),
                y: max(0, hole.y.lowerBound - near)..<min(h, hole.y.upperBound + near)
            )
            let fits = moves.map { refined($0, card, over: round, step: 2, reach: 2) }.sorted { $0.miss < $1.miss }
            for y in hole.y {
                for x in hole.x {
                    var isFilled = false
                    for move in fits where move.miss < 0.15 {
                        let (u, v) = (x + move.x, y + move.y)
                        guard u >= 0, u < w, v >= 0, v < h, card.isKnown[v * w + u] else { continue }
                        drawn[y * w + x] = card.marks[v * w + u]
                        isFilled = true
                        break
                    }
                    // At the edge there may be nowhere to take it from. The ground alone is right there more often than not.
                    guard isFilled || number >= card.holes.count else { return nil }
                }
            }
        }
        return drawn
    }

    /// The same move, or one a pixel or two away that fits better in this part of the card.
    private static func refined(
        _ move: Move, _ card: PatternMarks, over area: (x: Range<Int>, y: Range<Int>), step: Int, reach: Int
    ) -> Move {
        let (w, h) = (card.width, card.height)
        var best = Move(x: move.x, y: move.y, miss: .infinity)
        for down in -reach...reach {
            for across in -reach...reach {
                let (dx, dy) = (move.x + across, move.y + down)
                var miss: Float = 0
                var all: Float = 1
                var count = 0
                for y in stride(from: area.y.lowerBound, to: area.y.upperBound, by: step)
                where y + dy >= 0 && y + dy < h {
                    for x in stride(from: area.x.lowerBound, to: area.x.upperBound, by: step)
                    where x + dx >= 0 && x + dx < w {
                        let (here, there) = (y * w + x, (y + dy) * w + x + dx)
                        guard card.isKnown[here], card.isKnown[there] else { continue }
                        let (one, other) = (card.marks[here], card.marks[there])
                        let gap = one - other
                        miss += (gap * gap).sum()
                        all += (one * one).sum() + (other * other).sum()
                        count += 1
                    }
                }
                guard count > 150, miss / all < best.miss else { continue }
                best = Move(x: dx, y: dy, miss: miss / all)
            }
        }
        return best
    }

    /// The distances at which the card fits itself, the best first. Every distance is tried at once, on a half-size copy,
    /// with Fourier transforms.
    private static func moves(_ card: PatternMarks) -> [Move] {
        let (w, h) = (card.width / 2, card.height / 2)
        var size = (across: 1, down: 1)
        while size.across < w * 3 / 2 { size.across *= 2 }
        while size.down < h * 3 / 2 { size.down *= 2 }
        let count = size.across * size.down
        var channels = [[Float]](repeating: Array(repeating: 0, count: count), count: 3)
        var known = Array(repeating: Float(0), count: count)
        var power = known
        for y in 0..<h {
            for x in 0..<w {
                let at = y * 2 * card.width + x * 2
                let four = [at, at + 1, at + card.width, at + card.width + 1]
                guard four.allSatisfy({ card.isKnown[$0] }) else { continue }
                let value = four.reduce(SIMD3<Float>.zero) { $0 + card.marks[$1] } / 4
                let to = y * size.across + x
                for channel in 0..<3 { channels[channel][to] = value[channel] }
                known[to] = 1
                power[to] = (value * value).sum()
            }
        }
        let total = known.reduce(0, +)
        // Nothing is printed on the ground: there is no pattern to repeat.
        guard total > 500, power.reduce(0, +) / total > 12 else { return [] }
        // Two real pictures at once: one as the real part, the other as the imaginary.
        var one = Wave(channels[0], channels[1], size)
        var two = Wave(channels[2], known, size)
        var three = Wave(power, Array(repeating: 0, count: count), size)
        one.turn(isBack: false)
        two.turn(isBack: false)
        three.turn(isBack: false)
        var fit = Wave(known, known, size)
        var both = fit
        for y in 0..<size.down {
            for x in 0..<size.across {
                let at = y * size.across + x
                let across = (size.down - y) % size.down * size.across + (size.across - x) % size.across
                // The two are told apart by the value at the opposite place.
                let (blueR, blueI) = ((two.real[at] + two.real[across]) / 2, (two.imag[at] - two.imag[across]) / 2)
                let (knownR, knownI) = ((two.imag[at] + two.imag[across]) / 2, (two.real[across] - two.real[at]) / 2)
                let (redR, redI) = ((one.real[at] + one.real[across]) / 2, (one.imag[at] - one.imag[across]) / 2)
                let (greenR, greenI) = ((one.imag[at] + one.imag[across]) / 2, (one.real[across] - one.real[at]) / 2)
                // How much the marks agree, and beside it how many pixels are compared.
                fit.real[at] =
                    redR * redR + redI * redI + greenR * greenR + greenI * greenI + blueR * blueR + blueI * blueI
                fit.imag[at] = knownR * knownR + knownI * knownI
                // The marks' own strength in what is compared, both ways round.
                both.real[at] = 2 * (knownR * three.real[at] + knownI * three.imag[at])
                both.imag[at] = 0
            }
        }
        fit.turn(isBack: true)
        both.turn(isBack: true)
        var misses = Array(repeating: Float.infinity, count: count)
        let least = h / 30
        for index in misses.indices {
            let (x, y) = (index % size.across, index / size.across)
            let (dx, dy) = (x * 2 > size.across ? x - size.across : x, y * 2 > size.down ? y - size.down : y)
            guard dx * dx + dy * dy > least * least, abs(dx) < size.across - w, abs(dy) < size.down - h,
                fit.imag[index] > total * 0.25
            else { continue }
            misses[index] = 1 - 2 * fit.real[index] / max(both.real[index], 1)
        }
        // The best places, each clear of the ones before it.
        var order = misses.indices.filter { misses[$0] < 0.3 }
        order.sort { (misses[$0], $0) < (misses[$1], $1) }
        var found: [Move] = []
        for index in order {
            let (x, y) = (index % size.across, index / size.across)
            let (dx, dy) = (x * 2 > size.across ? x - size.across : x, y * 2 > size.down ? y - size.down : y)
            if found.contains(where: { abs($0.x / 2 - dx) < 5 && abs($0.y / 2 - dy) < 5 }) { continue }
            found.append(Move(x: dx * 2, y: dy * 2, miss: misses[index]))
            if found.count == 40 { break }
        }
        let whole = (x: 0..<card.width, y: 0..<card.height)
        let sure = found.map { refined($0, card, over: whole, step: 6, reach: 1) }.sorted { $0.miss < $1.miss }
        guard let best = sure.first else { return [] }
        return sure.filter { $0.miss < best.miss * 1.6 + 0.03 }
    }
}

/// A picture as waves (a Fourier transform). Both sides are powers of two.
nonisolated private struct Wave {
    var real: [Float]
    var imag: [Float]
    let size: (across: Int, down: Int)

    init(_ real: [Float], _ imag: [Float], _ size: (across: Int, down: Int)) {
        self.real = real
        self.imag = imag
        self.size = size
    }

    mutating func turn(isBack: Bool) {
        let size = size
        real.withUnsafeMutableBufferPointer { real in
            imag.withUnsafeMutableBufferPointer { imag in
                for line in 0..<size.down {
                    Self.turn(real, imag, from: line * size.across, step: 1, count: size.across, isBack)
                }
                for line in 0..<size.across {
                    Self.turn(real, imag, from: line, step: size.across, count: size.down, isBack)
                }
                guard isBack else { return }
                let share = 1 / Float(real.count)
                for index in real.indices {
                    real[index] *= share
                    imag[index] *= share
                }
            }
        }
    }

    private static func turn(
        _ real: UnsafeMutableBufferPointer<Float>, _ imag: UnsafeMutableBufferPointer<Float>, from: Int, step: Int,
        count: Int, _ isBack: Bool
    ) {
        var other = 0
        for index in 1..<count {
            var bit = count >> 1
            while other & bit != 0 {
                other ^= bit
                bit >>= 1
            }
            other |= bit
            if index < other {
                real.swapAt(from + index * step, from + other * step)
                imag.swapAt(from + index * step, from + other * step)
            }
        }
        var length = 2
        while length <= count {
            let angle = (isBack ? 2 : -2) * Double.pi / Double(length)
            let half = length / 2
            for part in 0..<half {
                let (c, s) = (Float(cos(angle * Double(part))), Float(sin(angle * Double(part))))
                for start in stride(from: part, to: count, by: length) {
                    let (a, b) = (from + start * step, from + (start + half) * step)
                    let (r, i) = (real[b] * c - imag[b] * s, real[b] * s + imag[b] * c)
                    (real[b], imag[b]) = (real[a] - r, imag[a] - i)
                    (real[a], imag[a]) = (real[a] + r, imag[a] + i)
                }
            }
            length *= 2
        }
    }
}

/// Circles drawn as lines, whole or cut by the card's edge.
nonisolated private enum Circles {
    private struct Circle {
        var x: Float
        var y: Float
        var radius: Float
    }

    static func drawn(_ card: PatternMarks) -> [SIMD3<Float>]? {
        let (w, h) = (card.width, card.height)
        let strength = smooth(card.marks.map { ($0 * $0).sum().squareRoot() }, width: w)
        // How strong a mark is before it counts as a line. A photo in a dim room has faint ones.
        let all = stride(from: 0, to: w * h, by: 7).filter { card.isKnown[$0] }.map { strength[$0] }.sorted()
        guard let strong = all.dropLast(all.count / 25).last, strong > 24 else { return nil }
        let faint = min(max(strong * 0.3, 11), 28)
        let points = ridge(strength, card, faint: faint)
        guard points.count > 150 else { return nil }
        var circles = withoutTwins(found(points, strength, card, faint: faint), points)
        guard !circles.isEmpty else { return nil }
        circles = hidden(points, beside: circles, strength, card, faint: faint)
        // Where a line leaves a hole, one of the circles has to be there, or it isn't this kind of pattern. With many
        // circles found it is one, and an arc too short to tell is left as it ends.
        var crossing = 0
        var explained = 0
        for point in points where isBeside(point.x, point.y, card, by: 7) {
            crossing += 1
            if circles.contains(where: { abs(hypot(Float(point.x) - $0.x, Float(point.y) - $0.y) - $0.radius) < 3.5 }) {
                explained += 1
            }
        }
        guard crossing > 0, explained * 20 >= crossing * (circles.count > 4 ? 15 : 19) else { return nil }
        var drawn = Array(repeating: SIMD3<Float>.zero, count: w * h)
        let lines = lines(of: circles, card)
        for (circle, line) in zip(circles, lines) {
            for hole in card.holes + card.edges {
                for y in hole.y {
                    for x in hole.x {
                        let off = hypot(Float(x) - circle.x, Float(y) - circle.y) - circle.radius + 9
                        guard off >= 0, off < 18 else { continue }
                        let low = Int(off)
                        let colour = line[low] + (line[low + 1] - line[low]) * (off - Float(low))
                        // Where two cross, the stronger is on top.
                        if (colour * colour).sum() > (drawn[y * w + x] * drawn[y * w + x]).sum() {
                            drawn[y * w + x] = colour
                        }
                    }
                }
            }
        }
        let shift = shift(card, circles, points)
        for index in drawn.indices where card.isHole[index] { drawn[index] += shift.value(index % w, index / w) }
        return drawn
    }

    private static func smooth(_ values: [Float], width: Int) -> [Float] {
        let height = values.count / width
        var result = values
        for step in [1, width] {
            for _ in 0..<2 {
                let from = result
                for y in 1..<height - 1 {
                    for x in 1..<width - 1 {
                        let at = y * width + x
                        result[at] = (from[at - step] + from[at] * 2 + from[at + step]) / 4
                    }
                }
            }
        }
        return result
    }

    /// The middle of each line, with the way across it.
    private static func ridge(
        _ strength: [Float], _ card: PatternMarks, faint: Float
    ) -> [(x: Int, y: Int, across: SIMD2<Float>)] {
        let (w, h) = (card.width, card.height)
        var points: [(x: Int, y: Int, across: SIMD2<Float>)] = []
        let r = 3
        for y in r + 1..<h - r - 1 {
            for x in r + 1..<w - r - 1 {
                let at = y * w + x
                guard strength[at] > faint else { continue }
                // Beside what isn't known, a line seems to end or bend.
                guard card.isKnown[at - r], card.isKnown[at + r], card.isKnown[at - r * w], card.isKnown[at + r * w]
                else { continue }
                let xx = strength[at - r] + strength[at + r] - 2 * strength[at]
                let yy = strength[at - r * w] + strength[at + r * w] - 2 * strength[at]
                let xy =
                    (strength[at - r * w - r] + strength[at + r * w + r] - strength[at - r * w + r]
                        - strength[at + r * w - r]) / 4
                let turn = 0.5 * atan2(2 * xy, xx - yy)
                // The two ways the bend is greatest and least. Across a line it is the strongest downward.
                var across = SIMD2(cos(turn), sin(turn))
                let along = SIMD2(-across.y, across.x)
                func bend(_ way: SIMD2<Float>) -> Float {
                    xx * way.x * way.x + 2 * xy * way.x * way.y + yy * way.y * way.y
                }
                if bend(along) < bend(across) { across = along }
                guard bend(across) < -faint / 2 else { continue }
                let step = (Int((across.x * 1.4).rounded()), Int((across.y * 1.4).rounded()))
                let (one, other) = (at + step.1 * w + step.0, at - step.1 * w - step.0)
                if strength[at] >= strength[one], strength[at] > strength[other] { points.append((x, y, across)) }
            }
        }
        return points
    }

    private static func isBeside(_ x: Int, _ y: Int, _ card: PatternMarks, by reach: Int) -> Bool {
        card.holes.contains { hole in
            x >= hole.x.lowerBound - reach && x < hole.x.upperBound + reach && y >= hole.y.lowerBound - reach
                && y < hole.y.upperBound + reach
        }
    }

    /// Every point on a line says where a circle's middle would be, for each radius. Where many agree, there is one.
    private static func found(
        _ points: [(x: Int, y: Int, across: SIMD2<Float>)], _ strength: [Float], _ card: PatternMarks,
        faint: Float
    ) -> [Circle] {
        let (w, h) = (card.width, card.height)
        var guesses: [(votes: Float, circle: Circle)] = []
        for radius in stride(from: h / 40, to: h / 3, by: 2) {
            // Two pixels a place, and the middle can be off the card.
            let across = (w + 2 * radius) / 2 + 3
            let down = (h + 2 * radius) / 2 + 3
            var votes = [Float](repeating: 0, count: across * down)
            for point in points {
                for side in [Float(radius), -Float(radius)] {
                    let x = (Int((Float(point.x) + point.across.x * side).rounded()) + radius) / 2 + 1
                    let y = (Int((Float(point.y) + point.across.y * side).rounded()) + radius) / 2 + 1
                    if x > 0, x < across - 1, y > 0, y < down - 1 { votes[y * across + x] += 1 }
                }
            }
            let enough = 0.12 * 2 * Float.pi * Float(radius)
            for y in 1..<down - 1 {
                for x in 1..<across - 1 where votes[y * across + x] >= 2 {
                    var sum: Float = 0
                    for v in -1...1 {
                        for u in -1...1 { sum += votes[(y + v) * across + x + u] }
                    }
                    guard sum > enough else { continue }
                    guesses.append(
                        (
                            sum / Float(radius),
                            Circle(
                                x: Float((x - 1) * 2 - radius), y: Float((y - 1) * 2 - radius), radius: Float(radius))
                        ))
                }
            }
        }
        guesses.sort {
            ($0.votes, $0.circle.x, $0.circle.y, $0.circle.radius) > (
                $1.votes, $1.circle.x, $1.circle.y, $1.circle.radius
            )
        }
        var settled: [Circle] = []
        for guess in guesses.prefix(30000) {
            func isNear(_ other: Circle, _ reach: Float) -> Bool {
                hypot(guess.circle.x - other.x, guess.circle.y - other.y) + abs(guess.circle.radius - other.radius)
                    < reach
            }
            if settled.contains(where: { isNear($0, 5) }) { continue }
            guard let circle = Self.settled(guess.circle, strength, card, faint: faint) else { continue }
            let isNew = !settled.contains {
                hypot(circle.x - $0.x, circle.y - $0.y) + abs(circle.radius - $0.radius) < 3
            }
            if isNew { settled.append(circle) }
        }
        return chosen(settled, points)
    }

    /// Two circles can go through the same arc and part only in a hole. The one with more of the line stays.
    private static func withoutTwins(
        _ circles: [Circle], _ points: [(x: Int, y: Int, across: SIMD2<Float>)]
    ) -> [Circle] {
        func far(_ circle: Circle, _ index: Int) -> Float {
            abs(hypot(Float(points[index].x) - circle.x, Float(points[index].y) - circle.y) - circle.radius)
        }
        let under = circles.map { circle in points.indices.filter { far(circle, $0) < 1.8 } }
        var kept: [Int] = []
        for index in circles.indices.sorted(by: { (under[$0].count, $1) > (under[$1].count, $0) }) {
            let isTwin = kept.contains { other in
                hypot(circles[index].x - circles[other].x, circles[index].y - circles[other].y)
                    + abs(circles[index].radius - circles[other].radius) < 40
                    && under[index].count { far(circles[other], $0) < 4 } * 4 > under[index].count * 3
            }
            if !isTwin { kept.append(index) }
        }
        return kept.sorted().map { circles[$0] }
    }

    /// Circles that are mostly in the holes. Only short arcs of them can be seen, often one on each side of a hole, so
    /// they are looked for among the lines no circle was found for, at the sizes the other circles have. Gives all the
    /// circles, those that were known too.
    private static func hidden(
        _ points: [(x: Int, y: Int, across: SIMD2<Float>)], beside circles: [Circle], _ strength: [Float],
        _ card: PatternMarks, faint: Float
    ) -> [Circle] {
        guard circles.count > 3, let least = circles.map(\.radius).min(), let most = circles.map(\.radius).max()
        else { return circles }
        func isOn(_ circle: Circle, _ index: Int) -> Bool {
            let way = SIMD2(Float(points[index].x) - circle.x, Float(points[index].y) - circle.y)
            let far = (way * way).sum().squareRoot()
            return abs(far - circle.radius) < 2.5 && abs((way * points[index].across).sum()) > far * 0.9
        }
        var left = points.indices.filter { index in !circles.contains { isOn($0, index) } }
        // Points that run on into each other are one arc.
        var arcs: [[Int]] = []
        var waiting = Set(left)
        for start in left where waiting.remove(start) != nil {
            var arc = [start]
            var next = 0
            while next < arc.count {
                let here = points[arc[next]]
                next += 1
                let near = waiting.filter { index in
                    abs(points[index].x - here.x) < 4 && abs(points[index].y - here.y) < 4
                        && abs((points[index].across * here.across).sum()) > 0.9
                }
                waiting.subtract(near)
                arc += near.sorted()
            }
            if arc.count > 5 { arcs.append(arc) }
        }
        arcs = Array(arcs.sorted { ($0.count, $1[0]) > ($1.count, $0[0]) }.prefix(60))
        var guesses: [Circle] = []
        for one in arcs.indices {
            for other in one..<arcs.count {
                let both = one == other ? arcs[one] : arcs[one] + arcs[other]
                guard both.count > 15, let circle = Self.circle(through: both.map { (points[$0].x, points[$0].y) }),
                    circle.radius > least * 0.9, circle.radius < most * 1.1,
                    both.count(where: { isOn(circle, $0) }) * 10 > both.count * 9
                else { continue }
                // Wherever it can be seen, it has to be there.
                let there = support(circle, strength, card, faint: faint, most: faint * 3)
                if there.seen > 9, there.part > 0.9 { guesses.append(circle) }
            }
        }
        var all = circles
        while true {
            // The closer a circle is to the points, the more they count.
            let scores = guesses.map { circle in
                left.reduce(Float(0)) { sum, index in
                    guard isOn(circle, index) else { return sum }
                    let (x, y) = (Float(points[index].x) - circle.x, Float(points[index].y) - circle.y)
                    let miss = (hypot(x, y) - circle.radius) / 2.5
                    return sum + 1 - miss * miss
                }
            }
            guard let best = scores.indices.max(by: { scores[$0] < scores[$1] }), scores[best] > 8 else { break }
            let circle = guesses.remove(at: best)
            // A photo is never quite flat, so two halves of one circle can seem to be two. One through both is right.
            let twin = all.indices.first { index in
                hypot(all[index].x - circle.x, all[index].y - circle.y) + abs(all[index].radius - circle.radius) < 26
            }
            let whole = twin.flatMap { twin -> Circle? in
                let both = points.indices.filter { isOn(circle, $0) || isOn(all[twin], $0) }
                guard let whole = Self.circle(through: both.map { (points[$0].x, points[$0].y) }) else { return nil }
                return support(whole, strength, card, faint: faint, most: faint * 3).part > 0.9 ? whole : nil
            }
            if let twin, let whole { all[twin] = whole } else { all.append(circle) }
            left.removeAll { isOn(circle, $0) }
        }
        return all
    }

    /// How far the plain ground is from the smooth surface that stands for it, in the holes: a reflection or a shadow
    /// bends it. Measured between the lines round them and carried across.
    private static func shift(
        _ card: PatternMarks, _ circles: [Circle], _ points: [(x: Int, y: Int, across: SIMD2<Float>)]
    ) -> CoarseGrid {
        let (w, h, size) = (card.width, card.height, 12)
        var isLine = Array(repeating: false, count: w * h)
        func cover(_ x: Int, _ y: Int, _ reach: Int) {
            for v in max(0, y - reach)...min(h - 1, y + reach) {
                for u in max(0, x - reach)...min(w - 1, x + reach) { isLine[v * w + u] = true }
            }
        }
        for point in points { cover(point.x, point.y, 7) }
        for circle in circles {
            let steps = max(Int(circle.radius), 1)
            for step in 0..<steps {
                let turn = Float(step) / Float(steps) * 2 * .pi
                let (x, y) = (Int(circle.x + cos(turn) * circle.radius), Int(circle.y + sin(turn) * circle.radius))
                if x >= 0, y >= 0, x < w, y < h { cover(x, y, 7) }
            }
        }
        var grid = CoarseGrid(width: w, height: h, size: size)
        var counts = Array(repeating: Float(0), count: grid.values.count)
        for index in card.marks.indices where card.isKnown[index] && !isLine[index] {
            let at = index / w / size * grid.across + index % w / size
            grid.values[at] += card.marks[index]
            counts[at] += 1
        }
        for at in counts.indices {
            grid.isSeen[at] = counts[at] > 12
            grid.values[at] = grid.isSeen[at] ? grid.values[at] / counts[at] : .zero
        }
        grid.dropOdd(by: 8)
        grid.fill()
        return grid
    }

    /// The circle nearest to some points, by least squares.
    private static func circle(through points: [(x: Int, y: Int)]) -> Circle? {
        let count = Double(points.count)
        let middle = (
            x: Double(points.reduce(0) { $0 + $1.x }) / count, y: Double(points.reduce(0) { $0 + $1.y }) / count
        )
        var (xx, xy, yy, xz, yz) = (0.0, 0.0, 0.0, 0.0, 0.0)
        for point in points {
            let (x, y) = (Double(point.x) - middle.x, Double(point.y) - middle.y)
            let z = x * x + y * y
            xx += x * x
            xy += x * y
            yy += y * y
            xz += x * z
            yz += y * z
        }
        let all = xx * yy - xy * xy
        guard all > 1e-3 * xx * yy else { return nil }
        let (x, y) = ((xz * yy - yz * xy) / all / 2, (yz * xx - xz * xy) / all / 2)
        let radius = (x * x + y * y + (xx + yy) / count).squareRoot()
        return Circle(x: Float(middle.x + x), y: Float(middle.y + y), radius: Float(radius))
    }

    /// Several circles can lie along one line. The one with the most of it is kept, and each after it has to have a line
    /// mostly its own.
    private static func chosen(
        _ circles: [Circle], _ points: [(x: Int, y: Int, across: SIMD2<Float>)]
    ) -> [Circle] {
        var left = circles.map { circle in
            (
                circle: circle,
                under: points.indices.filter { index in
                    let point = points[index]
                    let way = SIMD2(Float(point.x) - circle.x, Float(point.y) - circle.y)
                    let far = (way * way).sum().squareRoot()
                    return abs(far - circle.radius) < 1.8 && abs((way * point.across).sum()) > far * 0.93
                }
            )
        }
        var isTaken = Array(repeating: false, count: points.count)
        var chosen: [Circle] = []
        while true {
            let counts = left.map { $0.under.count { !isTaken[$0] } }
            guard let best = counts.indices.max(by: { counts[$0] < counts[$1] }), counts[best] > 25 else { break }
            let (circle, under) = left.remove(at: best)
            guard counts[best] * 2 > under.count else { continue }
            chosen.append(circle)
            for index in under { isTaken[index] = true }
        }
        return chosen
    }

    /// Ways round a circle, two degrees apart.
    private static let ways: [SIMD2<Float>] = (0..<180).map { index in
        let turn = Float(index) * 2 * .pi / 180
        return SIMD2(cos(turn), sin(turn))
    }

    /// How strong the line under a circle is, how much of it there is, and how much of the circle can be seen.
    private static func support(
        _ circle: Circle, _ strength: [Float], _ card: PatternMarks, faint: Float, most: Float
    ) -> (mean: Float, part: Float, seen: Int) {
        let w = card.width
        var sum: Float = 0
        var strong = 0
        var seen = 0
        for way in ways {
            let (x, y) = (circle.x + way.x * circle.radius, circle.y + way.y * circle.radius)
            guard x >= 1, y >= 1, x < Float(w - 2), y < Float(card.height - 2) else { continue }
            let at = Int(y) * w + Int(x)
            guard card.isKnown[at], card.isKnown[at + w + 1] else { continue }
            let (u, v) = (x - x.rounded(.down), y - y.rounded(.down))
            let top = strength[at] * (1 - u) + strength[at + 1] * u
            let bottom = strength[at + w] * (1 - u) + strength[at + w + 1] * u
            let value = top * (1 - v) + bottom * v
            sum += min(value, most)
            if value > faint { strong += 1 }
            seen += 1
        }
        return (sum / Float(max(seen, 1)), Float(strong) / Float(max(seen, 1)), seen)
    }

    /// The middle strength of the line under a circle.
    private static func middle(_ circle: Circle, _ strength: [Float], _ card: PatternMarks) -> Float {
        let values = ways.compactMap { way -> Float? in
            let x = Int((circle.x + way.x * circle.radius).rounded())
            let y = Int((circle.y + way.y * circle.radius).rounded())
            guard x >= 0, y >= 0, x < card.width, y < card.height, card.isKnown[y * card.width + x] else { return nil }
            return strength[y * card.width + x]
        }.sorted()
        return values.isEmpty ? 0 : values[values.count / 2]
    }

    /// Moves a guess onto the line under it. Nil when there is no whole circle there.
    private static func settled(
        _ guess: Circle, _ strength: [Float], _ card: PatternMarks, faint: Float
    ) -> Circle? {
        var circle = guess
        // A line that crosses this one is no reason to move towards it, so no place counts for more than a middling one.
        var most = faint * 3
        var best = support(circle, strength, card, faint: faint, most: most)
        guard best.seen >= 30, best.part > 0.5 else { return nil }
        // Small circles fit any short arc.
        func isLong(_ circle: Circle, _ seen: Int) -> Bool {
            Float(seen) / Float(ways.count) * 2 * .pi * circle.radius > Float(card.height) / 8
        }
        for step in [Float(2), 1, 0.5, 0.25] {
            if step < 1 {
                most = middle(circle, strength, card) * 1.15
                best = support(circle, strength, card, faint: faint, most: most)
            }
            var isMoving = true
            var turns = 0
            while isMoving, turns < 12 {
                isMoving = false
                turns += 1
                for (x, y, r) in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
                    as [(Float, Float, Float)]
                {
                    let next = Circle(x: circle.x + x * step, y: circle.y + y * step, radius: circle.radius + r * step)
                    let there = support(next, strength, card, faint: faint, most: most)
                    if there.seen >= 30, there.mean > best.mean + 0.02 {
                        (circle, best) = (next, there)
                        isMoving = true
                    }
                }
            }
        }
        let isSame = hypot(circle.x - guess.x, circle.y - guess.y) + abs(circle.radius - guess.radius) < 20
        return best.part > 0.92 && isSame && isLong(circle, best.seen) ? circle : nil
    }

    /// The lines of all the circles. One that is mostly out of sight takes the line of the circle most like it.
    private static func lines(of circles: [Circle], _ card: PatternMarks) -> [[SIMD3<Float>]] {
        let lines = circles.map { line(of: $0, card) }
        let seen = circles.map { circle in
            ways.count { way in
                let (x, y) = (Int(circle.x + way.x * circle.radius), Int(circle.y + way.y * circle.radius))
                return x >= 0 && y >= 0 && x < card.width && y < card.height && card.isKnown[y * card.width + x]
            }
        }
        return lines.indices.map { index in
            guard seen[index] < 50 else { return lines[index] }
            func far(_ other: Int) -> Float {
                let step = lines[other][9] - lines[index][9]
                return (step * step).sum()
            }
            let like = lines.indices.filter { seen[$0] > 100 }.min { far($0) < far($1) }
            return like.map { lines[$0] } ?? lines[index]
        }
    }

    /// The line's colour, from 9 pixels inside the circle to 9 outside: the middle value all the way round, so nothing
    /// that crosses it counts.
    private static func line(of circle: Circle, _ card: PatternMarks) -> [SIMD3<Float>] {
        var line = (0..<19).map { place -> SIMD3<Float> in
            var values: [SIMD3<Float>] = []
            for way in ways {
                let reach = circle.radius + Float(place - 9)
                let (x, y) = (Int((circle.x + way.x * reach).rounded()), Int((circle.y + way.y * reach).rounded()))
                guard x >= 0, y >= 0, x < card.width, y < card.height, card.isKnown[y * card.width + x] else {
                    continue
                }
                values.append(card.marks[y * card.width + x])
            }
            guard values.count > 10 else { return .zero }
            var middle = SIMD3<Float>.zero
            for channel in 0..<3 { middle[channel] = values.map { $0[channel] }.sorted()[values.count / 2] }
            return abs(middle.x) + abs(middle.y) + abs(middle.z) < 9 ? .zero : middle
        }
        // Only the line itself: from its middle outwards until the ground shows.
        for way in [-1, 1] {
            var isOver = false
            var place = 9
            while line.indices.contains(place) {
                if isOver { line[place] = .zero } else if line[place] == .zero, abs(place - 9) > 1 { isOver = true }
                place += way
            }
        }
        return line
    }
}

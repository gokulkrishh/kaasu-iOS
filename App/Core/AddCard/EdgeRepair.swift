import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// Fills the places wiped from a picture of plain areas with clean edges, such as hills under a sun.
///
/// Every edge that runs into a wiped place is followed back over the card to see where it was heading. The edges are then
/// joined up again inside: straight across, at a corner where two meet, or ending at a third. Each side takes its own
/// colour from the card round it. Nothing that was in the place is read.
nonisolated enum EdgeRepair {
    /// The picture with the holes it could join up filled, and the holes it couldn't.
    static func repaired(
        _ picture: CardPixels, holes: [CGRect], avoid: [CGRect]
    ) -> (picture: CardPixels, left: [CGRect]) {
        let seen = SeenPicture(picture, holes: holes, avoid: avoid)
        var result = picture
        var left: [CGRect] = []
        for group in Self.together(holes, picture) {
            let places = group.compactMap { picture.pixels(in: $0) }
            guard let filled = HoleJoiner(seen, places)?.filled() else {
                left += group
                continue
            }
            for place in places {
                for (x, y) in place.y.flatMap({ y in place.x.map { ($0, y) } }) {
                    let value = filled.value(x, y)
                    let at = (y * picture.width + x) * 4
                    for channel in 0..<3 {
                        result.bytes[at + channel] = UInt8(min(max(value[channel].rounded(), 0), 255))
                    }
                    result.bytes[at + 3] = 255
                }
            }
        }
        return (result, left)
    }

    /// Holes that touch, or nearly, are one: an edge can't be followed in the pixels between them.
    private static func together(_ holes: [CGRect], _ picture: CardPixels) -> [[CGRect]] {
        let (across, down) = (14 / CGFloat(picture.width), 14 / CGFloat(picture.height))
        var groups: [[CGRect]] = []
        for hole in holes where picture.pixels(in: hole) != nil {
            let near = hole.insetBy(dx: -across, dy: -down)
            let touching = groups.indices.filter { groups[$0].contains { $0.intersects(near) } }
            let joined = touching.flatMap { groups[$0] } + [hole]
            for index in touching.reversed() { groups.remove(at: index) }
            groups.append(joined)
        }
        return groups
    }
}

/// What can be seen of the picture, 0 to 255, softened a little against grain. The holes are never read.
nonisolated private struct SeenPicture {
    let width: Int
    let height: Int
    var values: [SIMD3<Float>]
    var isKnown: [Bool]

    init(_ picture: CardPixels, holes: [CGRect], avoid: [CGRect]) {
        let (w, h) = (picture.width, picture.height)
        (width, height) = (w, h)
        var known = Array(repeating: true, count: w * h)
        for area in (holes + avoid).compactMap({ picture.pixels(in: $0) }) {
            for y in area.y {
                for x in area.x { known[y * w + x] = false }
            }
        }
        // At the card's edge the table may show.
        let rim = 10
        for y in 0..<h {
            for x in 0..<w where min(x, y, w - 1 - x, h - 1 - y) < rim { known[y * w + x] = false }
        }
        isKnown = known
        var raw = Array(repeating: SIMD3<Float>.zero, count: w * h)
        for index in raw.indices where known[index] {
            let at = index * 4
            raw[index] = SIMD3(
                Float(picture.bytes[at]), Float(picture.bytes[at + 1]), Float(picture.bytes[at + 2]))
        }
        values = raw
        for y in 1..<h - 1 {
            for x in 1..<w - 1 where known[y * w + x] {
                var sum = SIMD3<Float>.zero
                var count: Float = 0
                for v in y - 1...y + 1 {
                    for u in x - 1...x + 1 where known[v * w + u] {
                        sum += raw[v * w + u]
                        count += 1
                    }
                }
                values[y * w + x] = sum / count
            }
        }
    }

    /// The colour between pixels. Nil where any of it isn't known.
    func at(_ place: SIMD2<Float>) -> SIMD3<Float>? {
        let (x, y) = (Int(place.x.rounded(.down)), Int(place.y.rounded(.down)))
        guard x >= 0, y >= 0, x < width - 1, y < height - 1 else { return nil }
        let index = y * width + x
        guard isKnown[index], isKnown[index + 1], isKnown[index + width], isKnown[index + width + 1] else { return nil }
        let (u, v) = (place.x - Float(x), place.y - Float(y))
        let top = values[index] * (1 - u) + values[index + 1] * u
        let bottom = values[index + width] * (1 - u) + values[index + width + 1] * u
        return top * (1 - v) + bottom * v
    }
}

nonisolated private func length(_ way: SIMD2<Float>) -> Float { (way * way).sum().squareRoot() }
nonisolated private func distance(_ one: SIMD3<Float>, _ other: SIMD3<Float>) -> Float {
    let step = one - other
    return (step * step).sum().squareRoot()
}

/// An edge that runs into a hole.
nonisolated private struct Crossing {
    /// How far round the hole it is, clockwise.
    var place: Int
    var point: SIMD2<Float>
    /// The way it was heading, into the hole.
    var heading: SIMD2<Float>
    /// How much it was turning with each pixel, in radians.
    var turning: Float
    /// For an edge too short to tell a curve, how far back its heading was measured. Otherwise 0.
    var back: Float
    /// How many pixels of the way round its softness covers, on each side.
    var soft: Int
    /// The colours before it and after it, going round clockwise.
    var before: SIMD3<Float>
    var after: SIMD3<Float>
    var strength: Float

    /// The same edge, if it was turning all along the part that was seen.
    func bent(by turning: Float) -> Crossing {
        let turn = turning * back
        var edge = self
        edge.heading = SIMD2(
            heading.x * cos(turn) - heading.y * sin(turn), heading.x * sin(turn) + heading.y * cos(turn))
        edge.turning = turning
        return edge
    }
}

nonisolated private struct HoleJoiner {
    private let picture: SeenPicture
    /// The way round the hole, `gap` pixels outside it.
    private let left: Int
    private let top: Int
    private let right: Int
    private let bottom: Int
    private static let gap = 3
    /// The boxes the hole is made of, each `gap` pixels bigger, and what joins them up.
    private let parts: [Part]
    /// Which pixels between `left` and `right`, `top` and `bottom` are in the hole or on the way round it.
    private let isHole: [Bool]
    /// How different two colours are before there is an edge between them.
    private static let faint: Float = 13

    /// Its pixels, first and last.
    private struct Part {
        var x: ClosedRange<Int>
        var y: ClosedRange<Int>
    }

    init?(_ picture: SeenPicture, _ boxes: [(x: Range<Int>, y: Range<Int>)]) {
        self.picture = picture
        parts = Self.parts(boxes)
        guard let first = parts.first else { return nil }
        left = parts.reduce(first.x.lowerBound) { min($0, $1.x.lowerBound) }
        top = parts.reduce(first.y.lowerBound) { min($0, $1.y.lowerBound) }
        right = parts.reduce(first.x.upperBound) { max($0, $1.x.upperBound) }
        bottom = parts.reduce(first.y.upperBound) { max($0, $1.y.upperBound) }
        guard left > 18, top > 18, right < picture.width - 19, bottom < picture.height - 19 else { return nil }
        let across = right - left + 1
        var isHole = Array(repeating: false, count: across * (bottom - top + 1))
        for part in parts {
            for y in part.y {
                for x in part.x { isHole[(y - top) * across + x - left] = true }
            }
        }
        self.isHole = isHole
    }

    /// The boxes with their ends lined up and the narrow gaps between them closed. What can be seen beside a shorter box
    /// stays out of the hole.
    private static func parts(_ boxes: [(x: Range<Int>, y: Range<Int>)]) -> [Part] {
        let near = 14
        func low(_ value: Int, _ all: [Int]) -> Int { all.filter { $0 <= value && $0 > value - near }.min() ?? value }
        func high(_ value: Int, _ all: [Int]) -> Int { all.filter { $0 >= value && $0 < value + near }.max() ?? value }
        let (lefts, rights) = (boxes.map(\.x.lowerBound), boxes.map { $0.x.upperBound - 1 })
        let (tops, bottoms) = (boxes.map(\.y.lowerBound), boxes.map { $0.y.upperBound - 1 })
        var parts = boxes.map { box in
            Part(
                x: low(box.x.lowerBound, lefts) - gap...high(box.x.upperBound - 1, rights) + gap,
                y: low(box.y.lowerBound, tops) - gap...high(box.y.upperBound - 1, bottoms) + gap)
        }
        for (index, one) in parts.enumerated() {
            for other in parts[(index + 1)...] where one.x.overlaps(other.x) != one.y.overlaps(other.y) {
                // Side by side or one above the other, with a gap between them.
                func shared(_ a: ClosedRange<Int>, _ b: ClosedRange<Int>) -> ClosedRange<Int> { a.clamped(to: b) }
                func between(_ a: ClosedRange<Int>, _ b: ClosedRange<Int>) -> ClosedRange<Int> {
                    min(a.upperBound, b.upperBound)...max(a.lowerBound, b.lowerBound)
                }
                let link =
                    one.x.overlaps(other.x)
                    ? Part(x: shared(one.x, other.x), y: between(one.y, other.y))
                    : Part(x: between(one.x, other.x), y: shared(one.y, other.y))
                if min(link.x.count, link.y.count) <= near { parts.append(link) }
            }
        }
        return parts
    }

    /// Whether a pixel is in the hole or on the way round it.
    private func isHole(_ x: Int, _ y: Int) -> Bool {
        x >= left && x <= right && y >= top && y <= bottom && isHole[(y - top) * (right - left + 1) + x - left]
    }

    struct Filled {
        let left: Int
        let top: Int
        let across: Int
        var values: [SIMD3<Float>]
        func value(_ x: Int, _ y: Int) -> SIMD3<Float> { values[(y - top) * across + x - left] }
    }

    func filled() -> Filled? {
        guard let path = path() else { return nil }
        let colours = path.map { picture.at(SIMD2(Float($0.x), Float($0.y))) }
        // Something else is in the way, such as a logo: the edges there can't be seen.
        guard colours.count(where: { $0 == nil }) * 12 < path.count else { return nil }
        guard let crossings = crossings(path, colours), crossings.count <= 40 else { return nil }
        // An edge that only clips a corner of the way round has one crossing there, and nothing to join.
        guard let lines = joined(crossings.filter { !clips($0) }, path) else { return nil }
        return coloured(lines, crossings, path)
    }

    /// Whether an edge is out again a few pixels after it came in.
    private func clips(_ crossing: Crossing) -> Bool {
        !isInside(crossing.point + crossing.heading * 12, by: 0)
    }

    // MARK: The edges

    /// The pixels round the hole, clockwise from the top. Nil when the boxes aren't one hole.
    private func path() -> [(x: Int, y: Int)]? {
        guard let first = (left...right).first(where: { isHole($0, top) }) else { return nil }
        let ways = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]
        var path = [(x: first, y: top)]
        var way = 0
        while path.count < 2 * (right - left + bottom - top) * 2 {
            let (x, y) = path[path.count - 1]
            // The outermost one first.
            let turns = (0..<8).map { (way + 6 + $0) % 8 }
            guard let next = turns.first(where: { isHole(x + ways[$0].0, y + ways[$0].1) }) else { return nil }
            way = next
            let spot = (x: x + ways[next].0, y: y + ways[next].1)
            if spot == (first, top) { break }
            path.append(spot)
        }
        let isWhole = parts.allSatisfy { part in
            path.contains { part.x.contains($0.x) && part.y.contains($0.y) }
        }
        return isWhole ? path : nil
    }

    /// Where the colour changes along the way round.
    private func crossings(_ path: [(x: Int, y: Int)], _ colours: [SIMD3<Float>?]) -> [Crossing]? {
        let count = path.count
        func colour(_ place: Int) -> SIMD3<Float>? { colours[(place + count) % count] }
        let steps = (0..<count).map { place -> Float in
            guard let one = colour(place - 3), let other = colour(place + 3) else { return 0 }
            return distance(one, other)
        }
        var places: [Int] = []
        for place in 0..<count where steps[place] > Self.faint {
            let isPeak = (-6...6).allSatisfy { step in
                let other = steps[(place + step + count) % count]
                return step < 0 ? steps[place] > other : steps[place] >= other
            }
            if isPeak { places.append(place) }
        }
        var found: [Crossing] = []
        var rough = 0
        for (index, place) in places.enumerated() {
            let start = SIMD2(Float(path[place].x), Float(path[place].y))
            let previous = places[(index + places.count - 1) % places.count]
            let next = places[(index + 1) % places.count]
            let room =
                places.count > 1 ? min((place - previous + count) % count, (next - place + count) % count) : count
            let far = min(10, max(room / 2, 4))...min(14, max(room / 2, 4))
            let round = (far.compactMap { colour(place - $0) }, far.compactMap { colour(place + $0) })
            guard let line = followed(from: start, strength: steps[place], room: Float(room), round: round) else {
                // A strong edge that can't be followed can't be joined either.
                if steps[place] > Self.faint * 2.5 { return nil }
                continue
            }
            let strength = distance(line.before, line.after)
            // A thin line, or a slope that isn't an edge.
            guard strength > Self.faint else { continue }
            if line.isRough { rough += 1 }
            let slant = max(-(line.heading * outward(start)).sum(), 0.15)
            found.append(
                Crossing(
                    place: place, point: line.point, heading: line.heading, turning: line.turning, back: line.back,
                    soft: Int(5 / slant), before: line.before, after: line.after, strength: strength))
        }
        // With more than a couple of those, it's a texture.
        guard rough < 3 else { return nil }
        return found
    }

    /// Which way is out of the hole at a point on the way round.
    private func outward(_ point: SIMD2<Float>) -> SIMD2<Float> {
        let (x, y) = (Int(point.x), Int(point.y))
        var way = SIMD2<Float>.zero
        if !isHole(x - 1, y) { way.x -= 1 }
        if !isHole(x + 1, y) { way.x += 1 }
        if !isHole(x, y - 1) { way.y -= 1 }
        if !isHole(x, y + 1) { way.y += 1 }
        return way / max(length(way), 1)
    }

    private struct Followed {
        var point: SIMD2<Float>
        var heading: SIMD2<Float>
        var turning: Float
        var isRough = false
        var back: Float = 0
        var before = SIMD3<Float>.zero
        var after = SIMD3<Float>.zero
    }

    /// Follows an edge away from the hole, a pixel at a time, and gives where it meets the hole, the way it was heading
    /// there, how it was turning, and the colours on both sides of it.
    private func followed(
        from start: SIMD2<Float>, strength: Float, room: Float, round: (before: [SIMD3<Float>], after: [SIMD3<Float>])
    ) -> Followed? {
        let out = outward(start)
        // The way the edge runs: the one along which the colour changes least.
        var best: (way: SIMD2<Float>, change: Float)?
        for step in -16...16 {
            let turn = Float(step) * .pi / 36
            let way = SIMD2(out.x * cos(turn) - out.y * sin(turn), out.x * sin(turn) + out.y * cos(turn))
            let side = SIMD2(-way.y, way.x)
            var change: Float = 0
            var seen: Float = 0
            for far in stride(from: Float(1), through: 9, by: 2) {
                // Beside the hole, one side of an edge that comes in at a slant is out of sight.
                guard let one = picture.at(start + way * far + side * 2.5),
                    let other = picture.at(start + way * far - side * 2.5)
                else { continue }
                change += distance(one, other)
                seen += 1
            }
            // The edge is under this line when the two sides of it differ all along.
            if seen > 2, change / seen > best?.change ?? 0 { best = (way, change / seen) }
        }
        guard let first = best?.way else { return nil }
        var way = first
        var point = start
        var points: [SIMD2<Float>] = []
        /// The first colours seen on each side of it.
        var sides: [SIMD3<Float>?] = [nil, nil]
        for _ in 0..<70 {
            let side = SIMD2(-way.y, way.x)
            var weights: Float = 0
            var sum: Float = 0
            var most: Float = 0
            var isSeen = true
            for step in -6...6 {
                let off = Float(step) / 2
                guard let one = picture.at(point + side * (off + 1.5)),
                    let other = picture.at(point + side * (off - 1.5))
                else {
                    isSeen = false
                    continue
                }
                let change = distance(one, other)
                most = max(most, change)
                let weight = change * change * change
                weights += weight
                sum += weight * off
            }
            // Beside the hole one side of a slanted edge can be out of sight. Further off, something else is in the way.
            guard isSeen || points.count < 10, most > strength * 0.35, weights > 0 else { break }
            point += side * (sum / weights)
            // Where it runs into another edge, the colours beside it change.
            let beside = [picture.at(point + side * 4), picture.at(point - side * 4)]
            if points.count > 3 {
                let isOther = zip(beside, sides).contains { now, first in
                    guard let now, let first else { return false }
                    return distance(now, first) > max(strength * 0.4, 25)
                }
                if isOther { break }
            }
            sides = zip(beside, sides).map { now, first in first ?? now }
            points.append(point)
            if points.count > 7 {
                let run = points[points.count - 1] - points[max(0, points.count - 14)]
                way = run / max(length(run), 0.01)
            }
            point += way
        }
        // An edge that is soon behind another one gives only a rough heading.
        let curve = points.count < 8 ? nil : Self.curve(points, from: start, out: out)
        var line = curve ?? Followed(point: start, heading: -first, turning: 0, isRough: true, back: 4)
        if line.isRough { points = (0..<5).map { start + first * Float($0) } }
        // The colours a little to each side of it, back along the edge.
        let across = SIMD2(line.heading.y, -line.heading.x)
        var (before, after) = ([SIMD3<Float>](), [SIMD3<Float>]())
        // Between two edges that run together the colour is there for a few pixels only.
        for point in points.prefix(min(12, max(3, Int(room / 3)))) {
            for off in [min(4, room / 3), min(6, room / 3)] {
                if let colour = picture.at(point - across * off) { before.append(colour) }
                if let colour = picture.at(point + across * off) { after.append(colour) }
            }
        }
        // Out of sight on one side, it's what was seen going round.
        if before.isEmpty { before = round.before }
        if after.isEmpty { after = round.after }
        guard !before.isEmpty, !after.isEmpty else { return nil }
        line.before = before.reduce(.zero, +) / Float(before.count)
        line.after = after.reduce(.zero, +) / Float(after.count)
        if points.count < 20, let heading = beyond(line) { (line.heading, line.back) = (heading, 0) }
        return line
    }

    /// The heading of an edge that is soon behind something, such as a hill behind the sun, from where the same edge comes
    /// out again on the other side.
    private func beyond(_ line: Followed) -> SIMD2<Float>? {
        var best: (heading: SIMD2<Float>, found: Int)?
        for step in -80...80 {
            let turn = Float(step) * .pi / 360
            let (x, y) = (line.heading.x, line.heading.y)
            let heading = SIMD2(x * cos(turn) - y * sin(turn), x * sin(turn) + y * cos(turn))
            let across = SIMD2(heading.y, -heading.x)
            var found = 0
            for far in stride(from: Float(10), through: 220, by: 2) {
                let point = line.point - heading * far
                guard let before = picture.at(point - across * 2), let after = picture.at(point + across * 2) else {
                    continue
                }
                let isSame =
                    distance(before, line.before) < 45 && distance(after, line.after) < 60
                    && distance(before, after) > distance(line.before, line.after) * 0.5
                if isSame { found += 1 }
            }
            if found > best?.found ?? 11 { best = (heading, found) }
        }
        return best?.heading
    }

    /// The even curve through an edge's points: the longest run from the hole that is one.
    private static func curve(_ points: [SIMD2<Float>], from start: SIMD2<Float>, out: SIMD2<Float>) -> Followed? {
        var count = points.count
        while true {
            let run = Array(points.prefix(count))
            let line = Self.line(run)
            var heading = line.way
            if (heading * out).sum() > 0 { heading = -heading }
            let side = SIMD2(-heading.y, heading.x)
            // Along the line and off it, from where the edge meets the hole.
            let base = line.middle + heading * ((start - line.middle) * heading).sum()
            let along = run.map { (($0 - base) * heading).sum() }
            let off = run.map { (($0 - base) * side).sum() }
            let fit = Self.bend(along, off)
            // Too short to tell a curve.
            let isShort = count < 26
            if min(isShort ? .infinity : fit.miss, line.miss) < 0.45 || count <= 12 {
                guard (isShort ? line.miss : fit.miss) < 1.2 else { return nil }
                // A turn this small over so few pixels is the photo's grain.
                let isStraight =
                    isShort || (line.miss < 0.45 && abs(fit.turning) < max(0.0008, 6 / Float(count * count)))
                // A bend that isn't there yet in the first part is a corner further on.
                if !isStraight, count * 3 / 5 > 14 {
                    let first = count * 3 / 5
                    let part = Self.bend(Array(along.prefix(first)), Array(off.prefix(first)))
                    if part.turning / fit.turning < 0.5 {
                        count = count * 3 / 4
                        continue
                    }
                }
                if isStraight {
                    return Followed(
                        point: base, heading: heading, turning: 0, back: isShort ? Float(count) / 2 : 0)
                }
                let turned = heading + side * fit.slope
                return Followed(
                    point: base + side * fit.start, heading: turned / length(turned), turning: fit.turning)
            }
            count = max(12, count * 3 / 4)
        }
    }

    /// off = start + slope * along + turning / 2 * along * along, by least squares.
    private static func bend(
        _ along: [Float], _ off: [Float]
    ) -> (start: Float, slope: Float, turning: Float, miss: Float) {
        var sums = [Double](repeating: 0, count: 5)
        var right = [Double](repeating: 0, count: 3)
        for (one, other) in zip(along, off) {
            var power = 1.0
            for index in 0..<5 {
                sums[index] += power
                if index < 3 { right[index] += power * Double(other) }
                power *= Double(one)
            }
        }
        func minor(_ a: Double, _ b: Double, _ c: Double, _ d: Double) -> Double { a * d - b * c }
        func whole(_ a: [Double], _ b: [Double], _ c: [Double]) -> Double {
            a[0] * minor(b[1], b[2], c[1], c[2]) - a[1] * minor(b[0], b[2], c[0], c[2])
                + a[2] * minor(b[0], b[1], c[0], c[1])
        }
        let rows = (0..<3).map { [sums[$0], sums[$0 + 1], sums[$0 + 2]] }
        let all = whole(rows[0], rows[1], rows[2])
        guard abs(all) > 1e-6 else { return (0, 0, 0, .infinity) }
        let found = (0..<3).map { column -> Double in
            var swapped = rows
            for row in 0..<3 { swapped[row][column] = right[row] }
            return whole(swapped[0], swapped[1], swapped[2]) / all
        }
        var miss = 0.0
        for (one, other) in zip(along, off) {
            let step = found[0] + found[1] * Double(one) + found[2] * Double(one) * Double(one) - Double(other)
            miss += step * step
        }
        return (
            Float(found[0]), Float(found[1]), Float(found[2] * 2), Float((miss / Double(along.count)).squareRoot())
        )
    }

    /// The line through some points, and how far they are from it.
    private static func line(
        _ points: [SIMD2<Float>]
    ) -> (middle: SIMD2<Float>, way: SIMD2<Float>, miss: Float) {
        let middle = points.reduce(.zero, +) / Float(points.count)
        var (xx, xy, yy) = (Float(0), Float(0), Float(0))
        for point in points {
            let step = point - middle
            xx += step.x * step.x
            xy += step.x * step.y
            yy += step.y * step.y
        }
        let turn = 0.5 * atan2(2 * xy, xx - yy)
        let way = SIMD2(cos(turn), sin(turn))
        let misses = points.map { point in
            let step = point - middle
            let off = step.x * way.y - step.y * way.x
            return off * off
        }
        return (middle, way, (misses.reduce(0, +) / Float(points.count)).squareRoot())
    }

    // MARK: Joining them

    /// A line drawn inside the hole, through some points.
    private typealias Line = [SIMD2<Float>]

    private struct Join {
        var cost: Float
        var line: Line
        /// The two ends don't have the same colours on one side, so a third edge has to end at this line.
        var isOpen = false
    }

    /// A way to join all the edges between two places on the way round.
    private struct Plan {
        var cost: Float = 0
        var pairs: [(one: Int, other: Int, join: Join)] = []
        var loose: [Int] = []
    }

    private func isInside(_ point: SIMD2<Float>, by room: Float = 2) -> Bool {
        parts.contains { part in
            point.x > Float(part.x.lowerBound) - room && point.x < Float(part.x.upperBound) + room
                && point.y > Float(part.y.lowerBound) - room && point.y < Float(part.y.upperBound) + room
        }
    }

    /// Whether a line stays in the hole. Outside it the edge would have been seen.
    private func isInside(_ line: Line) -> Bool {
        zip(line, line.dropFirst()).allSatisfy { one, other in
            let steps = max(Int(length(other - one) / 4), 1)
            return (0...steps).allSatisfy { isInside(one + (other - one) * (Float($0) / Float(steps)), by: 6) }
        }
    }

    /// Two edges as one. The end of a round shape can be too short to show that it bends, and then the other end tells.
    private func join(_ one: Crossing, _ other: Crossing) -> Join? {
        let plain = joinAsSeen(one, other)
        var (first, second) = (one, other)
        if one.back > 0, other.turning != 0 {
            first = one.bent(by: -other.turning)
        } else if other.back > 0, one.turning != 0 {
            second = other.bent(by: -one.turning)
        } else {
            return plain
        }
        guard let round = joinAsSeen(first, second) else { return plain }
        return round.cost < plain?.cost ?? .infinity ? round : plain
    }

    /// Straight on, round a bend, or meeting at a corner.
    private func joinAsSeen(_ one: Crossing, _ other: Crossing) -> Join? {
        // Going round, one's far side is the other's near side.
        let sides = [distance(one.before, other.after), distance(one.after, other.before)]
        // A reflection over one end of it shifts both of its colours, but not past each other.
        let limit = min(max(60, min(one.strength, other.strength) * 0.8), 110)
        let (near, far) = (sides.min() ?? 0, sides.max() ?? 0)
        guard near < limit else { return nil }
        let isOpen = far >= limit
        let paint = isOpen ? near / limit * 0.6 + 0.35 : far / limit * 0.6
        return shape(one, other).map { Join(cost: $0.cost + paint, line: $0.line, isOpen: isOpen) }
    }

    /// The line that joins two edges, and how unlikely it is.
    private func shape(_ one: Crossing, _ other: Crossing) -> (cost: Float, line: Line)? {
        let chord = other.point - one.point
        let far = length(chord)
        guard far > 2 else { return nil }
        let way = chord / far
        func turn(_ heading: SIMD2<Float>, _ way: SIMD2<Float>) -> Float {
            atan2(heading.x * way.y - heading.y * way.x, (heading * way).sum())
        }
        let (a, b) = (turn(one.heading, way), turn(other.heading, -way))
        var best: (cost: Float, line: Line) = (.infinity, [])
        // Going on as they were: straight, or round the same bend. What counts is how far that is from what they did.
        let sweep = abs(a - b)
        let bent = abs(a - one.turning * far / 2) + abs(b - other.turning * far / 2)
        if abs(a) < 1.5, abs(b) < 1.5 {
            // As long as the arm of a round bend.
            let arm = sweep < 0.1 ? far / 3 : far * tan(sweep / 4) / sin(sweep / 2) * 2 / 3
            let (c, d) = (one.point + one.heading * arm, other.point + other.heading * arm)
            let line = (0...24).map { step -> SIMD2<Float> in
                let t = Float(step) / 24
                let s = 1 - t
                return one.point * (s * s * s) + c * (3 * s * s * t) + d * (3 * s * t * t) + other.point * (t * t * t)
            }
            if isInside(line) { best = (min(bent, abs(a) + abs(b)) * 1.4, line) }
        }
        // A corner.
        if let corner = meeting(one, other), isInside(corner) {
            let (near, back) = (length(corner - one.point), length(corner - other.point))
            // Edges that were turning don't run straight to a corner.
            let cost = 0.35 + (near + back) / 2000 + (near * abs(one.turning) + back * abs(other.turning)) * 0.7
            let line = [one.point, corner, other.point]
            if cost < best.cost, isInside(line) { best = (cost, line) }
        }
        // A step: two edges side by side that run at each other, such as the walls of two houses.
        let across = SIMD2(-one.heading.y, one.heading.x)
        let aside = (chord * across).sum()
        let ahead = (chord * one.heading).sum()
        if one.turning == 0, other.turning == 0, (one.heading * other.heading).sum() < -0.985, abs(aside) > 12,
            ahead > 8,
            best.cost > 0.7
        {
            let turn = one.point + one.heading * (ahead / 2)
            let line = [one.point, turn, turn + across * aside, other.point]
            if isInside(line) { best = (0.7, line) }
        }
        return best.cost.isFinite ? best : nil
    }

    /// Where two edges would meet, going on as they were.
    private func meeting(_ one: Crossing, _ other: Crossing) -> SIMD2<Float>? {
        let cross = one.heading.x * other.heading.y - one.heading.y * other.heading.x
        guard abs(cross) > 0.05 else { return nil }
        let step = other.point - one.point
        let far = (step.x * other.heading.y - step.y * other.heading.x) / cross
        let back = (step.x * one.heading.y - step.y * one.heading.x) / cross
        guard far > -2, back > -2 else { return nil }
        return one.point + one.heading * far
    }

    /// An edge going on by itself, turning as it did, until it meets one of the lines. `line` is nil when it is out of
    /// the hole first.
    private func run(_ edge: Crossing, to lines: [Line]) -> (path: Line, line: Int?) {
        var (point, heading, turned) = (edge.point, edge.heading, Float(0))
        var path = [point]
        let step: Float = 2
        while isInside(point, by: path.count < 4 ? 5 : 1), path.count < 700 {
            // No more than a half turn: it was only seen for a short way.
            if abs(turned) < .pi {
                let turn = edge.turning * step
                turned += turn
                heading = SIMD2(
                    heading.x * cos(turn) - heading.y * sin(turn), heading.x * sin(turn) + heading.y * cos(turn))
            }
            let next = point + heading * step
            for (index, line) in lines.enumerated() {
                for (one, other) in zip(line, line.dropFirst()) {
                    if let meet = Self.meet(point, next, one, other) { return (path + [meet], index) }
                }
            }
            path.append(next)
            point = next
        }
        // Out right beside another edge, it met it just there, as the sun's edge does where a hill covers it.
        let beside = lines.indices.first { index in
            [lines[index].first, lines[index].last].contains { end in
                guard let end else { return false }
                return length(end - point) < 8 && length(end - edge.point) > 16
            }
        }
        return (path, beside)
    }

    /// Where two short lines cross.
    private static func meet(
        _ a: SIMD2<Float>, _ b: SIMD2<Float>, _ c: SIMD2<Float>, _ d: SIMD2<Float>
    ) -> SIMD2<Float>? {
        let (one, other, step) = (b - a, d - c, c - a)
        let cross = one.x * other.y - one.y * other.x
        guard abs(cross) > 0.0001 else { return nil }
        let along = (step.x * other.y - step.y * other.x) / cross
        let across = (step.x * one.y - step.y * one.x) / cross
        guard along >= 0, along <= 1, across >= -0.01, across <= 1.01 else { return nil }
        return a + one * along
    }

    /// The best way to join every edge so that no two lines cross. An edge without a partner runs on until it meets a
    /// line, as a cloud does behind a hill.
    private func joined(_ crossings: [Crossing], _ path: [(x: Int, y: Int)]) -> [Line]? {
        let count = crossings.count
        guard count > 0 else { return [] }
        var pairs: [Int: Join] = [:]
        for one in 0..<count {
            for other in one + 1..<max(count, one + 1) {
                pairs[one * count + other] = join(crossings[one], crossings[other])
            }
        }
        // Joined badly, it would be a guess.
        let most = 0.55 * Float(count)
        /// The best plan that keeps the colours apart. How many edges have no partner isn't known before they are drawn,
        /// so a few guesses are tried.
        func settled(_ pairs: [Int: Join]) -> (best: (cost: Float, lines: [Line])?, used: Set<Int>) {
            var best: (cost: Float, lines: [Line])?
            var used: Set<Int> = []
            var tried: Set<[Int]> = []
            for loose in [Float(0.3), 0.45, 0.6, 0.9] {
                let plan = plan(count, pairs, loose: loose)
                let keys = plan.pairs.map { $0.one * count + $0.other }
                guard tried.insert(keys.sorted()).inserted else { continue }
                used.formUnion(keys)
                let drawn = drawn(plan, crossings)
                guard drawn.cost < min(best?.cost ?? .infinity, most), !leaks(drawn.lines, crossings, path) else {
                    continue
                }
                best = drawn
            }
            return (best, used)
        }
        let (first, used) = settled(pairs)
        if let first { return first.lines }
        // One wrong pair can keep the others from being right. Then the rest has to be surer.
        var best: (cost: Float, lines: [Line])?
        for key in used.sorted() {
            var others = pairs
            others[key] = nil
            if let next = settled(others).best, next.cost < min(best?.cost ?? .infinity, most / 2) { best = next }
        }
        return best?.lines
    }

    /// Each choice splits the way round into parts, and each part is settled by itself.
    private func plan(_ count: Int, _ pairs: [Int: Join], loose: Float) -> Plan {
        var known: [Int: Plan] = [:]
        func best(_ from: Int, _ to: Int) -> Plan {
            guard from < to else { return Plan() }
            let key = from * (count + 1) + to
            if let plan = known[key] { return plan }
            var found = best(from + 1, to)
            found.cost += loose
            found.loose.append(from)
            for second in from + 1..<max(to, from + 1) {
                guard let pair = pairs[from * count + second] else { continue }
                let (inside, after) = (best(from + 1, second), best(second + 1, to))
                let cost = pair.cost + inside.cost + after.cost
                if cost < found.cost {
                    found = Plan(
                        cost: cost, pairs: [(from, second, pair)] + inside.pairs + after.pairs,
                        loose: inside.loose + after.loose)
                }
            }
            known[key] = found
            return found
        }
        return best(0, count)
    }

    /// Draws a plan, and says how good it is.
    private func drawn(_ plan: Plan, _ crossings: [Crossing]) -> (cost: Float, lines: [Line]) {
        // Two lines that cross can't both be there: the shorter one ends at the other, as a path does at a hilltop.
        var loose = plan.loose
        var pairs = plan.pairs.sorted {
            length(crossings[$0.one].point - crossings[$0.other].point)
                > length(crossings[$1.one].point - crossings[$1.other].point)
        }
        var index = 0
        while index < pairs.count {
            let line = pairs[index].join.line
            let isCut = pairs[..<index].contains { Self.cross($0.join.line, line) }
            if isCut {
                loose += [pairs[index].one, pairs[index].other]
                pairs.remove(at: index)
            } else {
                index += 1
            }
        }
        var lines = pairs.map(\.join.line)
        var cost = pairs.reduce(0) { $0 + $1.join.cost }
        var ends = Array(repeating: 0, count: pairs.count)
        // The nearest first, as the next can end at it.
        while !loose.isEmpty {
            let runs = loose.map { run(crossings[$0], to: lines) }
            let next = runs.indices.min {
                (runs[$0].line == nil ? 1 : 0, runs[$0].path.count) < (
                    runs[$1].line == nil ? 1 : 0, runs[$1].path.count
                )
            }
            guard let next else { break }
            cost += 0.55
            if let line = runs[next].line {
                if line < ends.count { ends[line] += 1 }
                lines.append(runs[next].path)
            } else {
                // It comes out of the hole where no edge was seen. A faint one can fade away inside, and one that only
                // cuts a corner can be too short to see twice.
                cost += 0.4
                if crossings[loose[next]].strength > 30 {
                    guard runs[next].path.count < 16 else { return (.infinity, []) }
                    lines.append(runs[next].path)
                }
            }
            loose.remove(at: next)
        }
        for (pair, count) in zip(pairs, ends) where pair.join.isOpen && count == 0 { cost += 0.5 }
        return (cost, lines)
    }

    private static func cross(_ one: Line, _ other: Line) -> Bool {
        zip(one, one.dropFirst()).contains { a, b in
            zip(other, other.dropFirst()).contains { c, d in meet(a, b, c, d) != nil }
        }
    }

    // MARK: The colours

    /// The pixels the lines go through, each from the way round itself.
    private func walls(_ lines: [Line], _ crossings: [Crossing], _ path: [(x: Int, y: Int)]) -> [Bool] {
        let (across, down) = (right - left + 1, bottom - top + 1)
        var isWall = Array(repeating: false, count: across * down)
        let ends = crossings.map { crossing -> Line in
            let spot = path[crossing.place]
            let start = [SIMD2(Float(spot.x), Float(spot.y)), crossing.point]
            return clips(crossing) ? start + [crossing.point + crossing.heading * 14] : start
        }
        for line in lines + ends {
            for (one, other) in zip(line, line.dropFirst()) {
                let steps = max(Int(length(other - one) * 4), 1)
                for step in 0...steps {
                    let point = one + (other - one) * (Float(step) / Float(steps))
                    let (x, y) = (Int(point.x.rounded()) - left, Int(point.y.rounded()) - top)
                    if x >= 0, y >= 0, x < across, y < down { isWall[y * across + x] = true }
                }
            }
        }
        return isWall
    }

    /// Whether places of different colours are still one place when the lines are drawn.
    private func leaks(_ lines: [Line], _ crossings: [Crossing], _ path: [(x: Int, y: Int)]) -> Bool {
        let (across, down) = (right - left + 1, bottom - top + 1)
        let isWall = walls(lines, crossings, path)
        var place = Array(repeating: 0, count: across * down)
        var found = 0
        func reached(from start: Int) -> Int {
            guard !isWall[start] else { return -start - 1 }
            if place[start] != 0 { return place[start] }
            found += 1
            place[start] = found
            var queue = [start]
            while let at = queue.popLast() {
                let (x, y) = (at % across, at / across)
                for (other, isIn) in [
                    (at - 1, x > 0), (at + 1, x < across - 1), (at - across, y > 0), (at + across, y < down - 1),
                ] where isIn && isHole[other] && !isWall[other] && place[other] == 0 {
                    place[other] = found
                    queue.append(other)
                }
            }
            return found
        }
        var colours: [Int: [SIMD3<Float>]] = [:]
        for crossing in crossings where crossing.strength > 30 {
            for (step, colour) in [(-4, crossing.before), (4, crossing.after)] {
                // Between two edges this near each other neither's colour is seen clean.
                let isCrowded = crossings.contains { other in
                    let far = ((other.place - crossing.place) * step.signum() + path.count) % path.count
                    return far > 0 && far < 12
                }
                if isCrowded { continue }
                let spot = path[(crossing.place + step + path.count) % path.count]
                colours[reached(from: (spot.y - top) * across + spot.x - left), default: []].append(colour)
            }
        }
        // A blend of colours or a reflection can change this much from one end of a place to the other.
        return colours.values.contains { one in
            one.contains { first in one.contains { distance(first, $0) > 85 } }
        }
    }

    /// Colour flows in from the card round the hole, and doesn't cross a line.
    private func coloured(_ lines: [Line], _ crossings: [Crossing], _ path: [(x: Int, y: Int)]) -> Filled {
        let (across, down) = (right - left + 1, bottom - top + 1)
        let count = across * down
        let isWall = walls(lines, crossings, path)
        // The way round itself is known, but for the soft pixels at each edge.
        var isFixed = Array(repeating: false, count: count)
        var values = Array(repeating: SIMD3<Float>.zero, count: count)
        var isSet = Array(repeating: false, count: count)
        // Beside a shorter box the card can be seen.
        for at in 0..<count where !isHole[at] {
            values[at] = picture.values[(at / across + top) * picture.width + at % across + left]
        }
        var queue: [Int] = []
        for (place, spot) in path.enumerated() {
            let isSoft = crossings.contains { crossing in
                let far = abs(crossing.place - place)
                return min(far, path.count - far) < crossing.soft
            }
            guard !isSoft, let colour = picture.at(SIMD2(Float(spot.x), Float(spot.y))) else { continue }
            let at = (spot.y - top) * across + spot.x - left
            guard !isWall[at] else { continue }
            values[at] = colour
            isFixed[at] = true
            isSet[at] = true
            queue.append(at)
        }
        func beside(_ at: Int, _ use: (Int) -> Void) {
            let (x, y) = (at % across, at / across)
            if x > 0, isHole[at - 1] { use(at - 1) }
            if x < across - 1, isHole[at + 1] { use(at + 1) }
            if y > 0, isHole[at - across] { use(at - across) }
            if y < down - 1, isHole[at + across] { use(at + across) }
        }
        // First the nearest colour that can be reached.
        var next = 0
        while next < queue.count {
            let at = queue[next]
            next += 1
            beside(at) { other in
                guard !isSet[other], !isWall[other] else { return }
                values[other] = values[at]
                isSet[other] = true
                queue.append(other)
            }
        }
        // Then smooth between them.
        let free = queue.filter { !isFixed[$0] }
        for round in 0..<260 {
            for step in free.indices {
                let at = round.isMultiple(of: 2) ? free[step] : free[free.count - 1 - step]
                var sum = SIMD3<Float>.zero
                var weight: Float = 0
                beside(at) { other in
                    guard isSet[other] else { return }
                    sum += values[other]
                    weight += 1
                }
                if weight > 0 { values[at] += (sum / weight - values[at]) * 1.7 }
            }
        }
        // The lines themselves, and anything closed off, from what is beside them.
        var open = (0..<count).filter { isHole[$0] && !isSet[$0] }
        while !open.isEmpty {
            var found: [(Int, SIMD3<Float>)] = []
            for at in open {
                var sum = SIMD3<Float>.zero
                var weight: Float = 0
                beside(at) { other in
                    guard isSet[other] else { return }
                    sum += values[other]
                    weight += 1
                }
                if weight > 0 { found.append((at, sum / weight)) }
            }
            guard !found.isEmpty else { break }
            for (at, value) in found {
                values[at] = value
                isSet[at] = true
            }
            open.removeAll { isSet[$0] }
        }
        return Filled(left: left, top: top, across: across, values: softened(values, near: isWall, across: across))
    }

    /// An edge as soft as the photo's own.
    private func softened(_ values: [SIMD3<Float>], near isWall: [Bool], across: Int) -> [SIMD3<Float>] {
        let down = values.count / across
        let weights: [Float] = [0.07, 0.25, 0.36, 0.25, 0.07]
        var isNear = Array(repeating: false, count: values.count)
        for at in isWall.indices where isWall[at] {
            for y in max(0, at / across - 3)...min(down - 1, at / across + 3) {
                for x in max(0, at % across - 3)...min(across - 1, at % across + 3) { isNear[y * across + x] = true }
            }
        }
        var result = values
        for isDown in [false, true] {
            let from = result
            for at in values.indices where isNear[at] {
                let (x, y) = (at % across, at / across)
                var sum = SIMD3<Float>.zero
                for step in -2...2 {
                    let u = isDown ? x : min(max(x + step, 0), across - 1)
                    let v = isDown ? min(max(y + step, 0), down - 1) : y
                    sum += from[v * across + u] * weights[step + 2]
                }
                result[at] = sum
            }
        }
        return result
    }
}

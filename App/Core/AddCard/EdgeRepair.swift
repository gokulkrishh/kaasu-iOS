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
            let whole = group.dropFirst().reduce(group[0]) { $0.union($1) }
            guard let area = picture.pixels(in: whole), let filled = HoleJoiner(seen, area)?.filled() else {
                left += group
                continue
            }
            let places = group.compactMap { picture.pixels(in: $0) }
            for y in area.y {
                for x in area.x where places.contains(where: { $0.x.contains(x) && $0.y.contains(y) }) {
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
        let (across, down) = (10 / CGFloat(picture.width), 10 / CGFloat(picture.height))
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
    /// How different two colours are before there is an edge between them.
    private static let faint: Float = 13

    init?(_ picture: SeenPicture, _ area: (x: Range<Int>, y: Range<Int>)) {
        self.picture = picture
        left = area.x.lowerBound - Self.gap
        top = area.y.lowerBound - Self.gap
        right = area.x.upperBound - 1 + Self.gap
        bottom = area.y.upperBound - 1 + Self.gap
        guard left > 8, top > 8, right < picture.width - 9, bottom < picture.height - 9 else { return nil }
    }

    struct Filled {
        let left: Int
        let top: Int
        let across: Int
        var values: [SIMD3<Float>]
        func value(_ x: Int, _ y: Int) -> SIMD3<Float> { values[(y - top) * across + x - left] }
    }

    func filled() -> Filled? {
        let path = path()
        let colours = path.map { picture.at(SIMD2(Float($0.x), Float($0.y))) }
        // Something else is in the way, such as a logo: the edges there can't be seen.
        guard colours.count(where: { $0 == nil }) * 12 < path.count else { return nil }
        guard let crossings = crossings(path, colours), crossings.count <= 40 else { return nil }
        // An edge that only clips a corner of the way round has one crossing there, and nothing to join.
        guard let lines = joined(crossings.filter { !clips($0) }) else { return nil }
        return coloured(lines, crossings, path)
    }

    /// Whether an edge is out again a few pixels after it came in.
    private func clips(_ crossing: Crossing) -> Bool {
        !isInside(crossing.point + crossing.heading * 12, by: 0)
    }

    // MARK: The edges

    private func path() -> [(x: Int, y: Int)] {
        (left..<right).map { ($0, top) } + (top..<bottom).map { (right, $0) }
            + (left + 1...right).reversed().map { ($0, bottom) } + (top + 1...bottom).reversed().map { (left, $0) }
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
        var way = SIMD2<Float>.zero
        if point.x <= Float(left) { way.x -= 1 }
        if point.x >= Float(right) { way.x += 1 }
        if point.y <= Float(top) { way.y -= 1 }
        if point.y >= Float(bottom) { way.y += 1 }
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
        var line = curve ?? Followed(point: start, heading: -first, turning: 0, isRough: true)
        if line.isRough { points = (0..<5).map { start + first * Float($0) } }
        // The colours a little to each side of it, back along the edge.
        let across = SIMD2(line.heading.y, -line.heading.x)
        var (before, after) = ([SIMD3<Float>](), [SIMD3<Float>]())
        for point in points.prefix(12) {
            for off in [min(4, room / 2), min(6, room / 2)] {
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
                    isShort || (line.miss < 0.45 && abs(fit.turning) < max(0.0008, 3.2 / Float(count * count)))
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
        var lines: [Line]
    }

    private func isInside(_ point: SIMD2<Float>, by room: Float = 2) -> Bool {
        point.x > Float(left) - room && point.x < Float(right) + room && point.y > Float(top) - room
            && point.y < Float(bottom) + room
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
        let off = max(distance(one.before, other.after), distance(one.after, other.before))
        // A reflection over one end of it shifts both of its colours, but not past each other.
        let limit = min(max(60, min(one.strength, other.strength) * 0.8), 110)
        guard off < limit else { return nil }
        let chord = other.point - one.point
        let far = length(chord)
        guard far > 2 else { return nil }
        let way = chord / far
        func turn(_ heading: SIMD2<Float>, _ way: SIMD2<Float>) -> Float {
            atan2(heading.x * way.y - heading.y * way.x, (heading * way).sum())
        }
        let (a, b) = (turn(one.heading, way), turn(other.heading, -way))
        let paint = off / limit
        var best = Join(cost: .infinity, lines: [])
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
            best = Join(cost: min(bent, abs(a) + abs(b)) * 1.4, lines: [line])
        }
        // A corner.
        if let corner = meeting(one, other), isInside(corner) {
            let (near, back) = (length(corner - one.point), length(corner - other.point))
            // Edges that were turning don't run straight to a corner.
            let cost = 0.35 + (near + back) / 2000 + (near * abs(one.turning) + back * abs(other.turning)) * 0.7
            if cost < best.cost { best = Join(cost: cost, lines: [[one.point, corner, other.point]]) }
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
            best = Join(cost: 0.7, lines: [[one.point, turn, turn + across * aside, other.point]])
        }
        best.cost += paint * 0.8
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

    /// Three edges between three colours: two are one line, and the third ends at it.
    private func join(_ all: [Crossing]) -> Join? {
        var best: Join?
        for index in 0..<3 {
            let end = all[index]
            var (one, other) = (all[(index + 1) % 3], all[(index + 2) % 3])
            // The side the third is on has two colours, and they needn't match each other.
            guard distance(end.after, one.before) < 60, distance(other.after, end.before) < 60,
                distance(one.after, other.before) < 60
            else { continue }
            let colour = max(
                distance(end.after, one.before), distance(other.after, end.before), distance(one.after, other.before))
            one.before = end.after
            other.after = one.before
            guard let line = join(one, other), let drawn = line.lines.first else { continue }
            guard let stop = Self.stop(of: end, at: drawn), isInside(stop) else { continue }
            let cost = line.cost + 0.3 + colour / 75 + length(stop - end.point) / 2000
            if cost < best?.cost ?? .infinity { best = Join(cost: cost, lines: [drawn, [end.point, stop]]) }
        }
        return best
    }

    /// Where an edge first meets a line.
    private static func stop(of edge: Crossing, at line: Line) -> SIMD2<Float>? {
        var nearest: Float?
        for (one, other) in zip(line, line.dropFirst()) {
            let run = other - one
            let cross = edge.heading.x * run.y - edge.heading.y * run.x
            guard abs(cross) > 0.001 else { continue }
            let step = one - edge.point
            let far = (step.x * run.y - step.y * run.x) / cross
            let along = (step.x * edge.heading.y - step.y * edge.heading.x) / cross
            guard far > -1, along >= -0.02, along <= 1.02 else { continue }
            nearest = min(nearest ?? .infinity, far)
        }
        return nearest.map { edge.point + edge.heading * $0 }
    }

    /// The best way to join every edge so that no two lines cross: each choice splits the way round into parts, and each
    /// part is settled by itself.
    private func joined(_ crossings: [Crossing]) -> [Line]? {
        let count = crossings.count
        guard count > 0 else { return [] }
        var pairs: [Int: Join] = [:]
        for one in 0..<count {
            for other in one + 1..<max(count, one + 1) {
                pairs[one * count + other] = join(crossings[one], crossings[other])
            }
        }
        var known: [Int: Join] = [:]
        func best(_ from: Int, _ to: Int) -> Join {
            guard from < to else { return Join(cost: 0, lines: []) }
            let key = from * (count + 1) + to
            if let join = known[key] { return join }
            // Left out: a faint edge can fade away inside.
            let rest = best(from + 1, to)
            var found = Join(cost: rest.cost + 0.5 + crossings[from].strength / 20, lines: rest.lines)
            for second in from + 1..<max(to, from + 1) {
                let inside = best(from + 1, second)
                guard inside.cost < found.cost else { continue }
                if let pair = pairs[from * count + second] {
                    let after = best(second + 1, to)
                    let cost = pair.cost + inside.cost + after.cost
                    if cost < found.cost { found = Join(cost: cost, lines: pair.lines + inside.lines + after.lines) }
                }
                for third in second + 1..<max(to, second + 1) {
                    let between = best(second + 1, third)
                    guard inside.cost + between.cost + 0.3 < found.cost,
                        let three = join([crossings[from], crossings[second], crossings[third]])
                    else { continue }
                    let after = best(third + 1, to)
                    let cost = three.cost + inside.cost + between.cost + after.cost
                    if cost < found.cost {
                        found = Join(cost: cost, lines: three.lines + inside.lines + between.lines + after.lines)
                    }
                }
            }
            known[key] = found
            return found
        }
        let all = best(0, count)
        // Joined badly, it would be a guess.
        return all.cost < 0.5 * Float(count) ? all.lines : nil
    }

    // MARK: The colours

    /// Colour flows in from the card round the hole, and doesn't cross a line.
    private func coloured(_ lines: [Line], _ crossings: [Crossing], _ path: [(x: Int, y: Int)]) -> Filled {
        let (across, down) = (right - left + 1, bottom - top + 1)
        let count = across * down
        /// How far each pixel is from the nearest line, up to a few pixels, and on which side of it.
        var isWall = Array(repeating: false, count: count)
        for line in lines {
            for (one, other) in zip(line, line.dropFirst()) {
                let steps = max(Int(length(other - one) * 4), 1)
                for step in 0...steps {
                    let point = one + (other - one) * (Float(step) / Float(steps))
                    let (x, y) = (Int(point.x.rounded()) - left, Int(point.y.rounded()) - top)
                    if x >= 0, y >= 0, x < across, y < down { isWall[y * across + x] = true }
                }
            }
        }
        // The way round itself is known, but for the soft pixels at each edge.
        var isFixed = Array(repeating: false, count: count)
        var values = Array(repeating: SIMD3<Float>.zero, count: count)
        var isSet = Array(repeating: false, count: count)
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
            if x > 0 { use(at - 1) }
            if x < across - 1 { use(at + 1) }
            if y > 0 { use(at - across) }
            if y < down - 1 { use(at + across) }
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
        var open = (0..<count).filter { !isSet[$0] }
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

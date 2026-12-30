import Foundation

/// Takes things out of a card's picture for good: the number, the name, the dates and the CVV.
///
/// Nothing is painted over. The pixels inside a wiped place are thrown away first, and the hole is filled only from
/// what is around it, so the picture that is kept has no trace of what was there. It is done in two parts. The colour
/// flows in from the edges of the hole, and the fine pattern (lines, icons, grain) is copied from the nearest matching
/// parts of the same card.
nonisolated enum PictureWipe {
    /// The picture with `holes` filled. `avoid` are places whose pattern must not be copied into a hole, such as a logo
    /// or printed words. Both are in parts of the picture's width and height. `isPlain` leaves the pattern out, so a hole
    /// is only soft colour, with nothing in it that could be read.
    static func wipe(
        _ picture: CardPixels, holes: [CGRect], avoid: [CGRect] = [], isPlain: Bool = false
    ) -> CardPixels {
        let hole = Mask(picture, holes)
        guard hole.count > 0 else { return picture }
        // A picture that is nothing but hole has nothing to fill it from: one flat grey.
        guard hole.count < hole.flags.count else {
            return CardPixels(
                width: picture.width, height: picture.height,
                bytes: picture.bytes.indices.map { $0 % 4 == 3 ? 255 : 96 }) ?? picture
        }
        let source = Plane(picture, without: hole)
        let colour = source.filled(hole).blurred(radius: 9)
        let pattern =
            isPlain
            ? nil : Pattern.filled(source.minus(colour, without: hole), hole: hole, avoid: Mask(picture, avoid))
        var result = picture
        for index in hole.flags.indices where hole.flags[index] {
            let value = colour.values[index] + (pattern?.values[index] ?? .zero)
            for channel in 0..<3 {
                result.bytes[index * 4 + channel] = UInt8(min(max(value[channel].rounded(), 0), 255))
            }
            result.bytes[index * 4 + 3] = 255
        }
        return result
    }
}

/// True for each pixel in any of some rectangles.
nonisolated private struct Mask {
    let width: Int
    let height: Int
    var flags: [Bool]

    init(width: Int, height: Int, flags: [Bool]) {
        self.width = width
        self.height = height
        self.flags = flags
    }

    init(_ picture: CardPixels, _ parts: [CGRect]) {
        width = picture.width
        height = picture.height
        flags = Array(repeating: false, count: width * height)
        for part in parts {
            guard let area = picture.pixels(in: part) else { continue }
            for y in area.y {
                for x in area.x { flags[y * width + x] = true }
            }
        }
    }

    var count: Int { flags.count(where: \.self) }

    /// Half the size. A pixel is in it when any of its four is.
    var halved: Mask {
        let w = (width + 1) / 2
        let h = (height + 1) / 2
        var half = Array(repeating: false, count: w * h)
        for y in 0..<height {
            for x in 0..<width where flags[y * width + x] { half[y / 2 * w + x / 2] = true }
        }
        return Mask(width: w, height: h, flags: half)
    }

    /// True where a square of `reach` pixels each way touches the mask or leaves the picture.
    func touching(_ reach: Int) -> [Bool] {
        // A running count of the mask, so each square is four look-ups.
        let across = width + 1
        var sums = Array(repeating: 0, count: across * (height + 1))
        for y in 0..<height {
            var row = 0
            for x in 0..<width {
                if flags[y * width + x] { row += 1 }
                sums[(y + 1) * across + x + 1] = sums[y * across + x + 1] + row
            }
        }
        var touched = Array(repeating: true, count: flags.count)
        guard width > reach * 2, height > reach * 2 else { return touched }
        for y in reach..<(height - reach) {
            for x in reach..<(width - reach) {
                let (left, right, top, bottom) = (x - reach, x + reach + 1, y - reach, y + reach + 1)
                let inside =
                    sums[bottom * across + right] - sums[top * across + right] - sums[bottom * across + left]
                    + sums[top * across + left]
                touched[y * width + x] = inside > 0
            }
        }
        return touched
    }
}

/// Colours as decimals, 0 to 255, so they can be added and taken away without rounding.
nonisolated private struct Plane {
    let width: Int
    let height: Int
    var values: [SIMD3<Float>]

    init(width: Int, height: Int, values: [SIMD3<Float>]) {
        self.width = width
        self.height = height
        self.values = values
    }

    /// The hole's pixels are never read into it.
    init(_ picture: CardPixels, without hole: Mask) {
        width = picture.width
        height = picture.height
        values = Array(repeating: .zero, count: width * height)
        for index in values.indices where !hole.flags[index] {
            values[index] = SIMD3(
                Float(picture.bytes[index * 4]), Float(picture.bytes[index * 4 + 1]),
                Float(picture.bytes[index * 4 + 2]))
        }
    }

    func minus(_ other: Plane, without hole: Mask) -> Plane {
        var left = self
        for index in values.indices {
            left.values[index] = hole.flags[index] ? .zero : values[index] - other.values[index]
        }
        return left
    }

    /// Half the size, from the pixels outside the hole.
    func halved(_ hole: Mask) -> Plane {
        let w = (width + 1) / 2
        let h = (height + 1) / 2
        var sums = Array(repeating: SIMD3<Float>.zero, count: w * h)
        var counts = Array(repeating: Float(0), count: w * h)
        for y in 0..<height {
            for x in 0..<width where !hole.flags[y * width + x] {
                sums[y / 2 * w + x / 2] += values[y * width + x]
                counts[y / 2 * w + x / 2] += 1
            }
        }
        for index in sums.indices where counts[index] > 0 { sums[index] /= counts[index] }
        return Plane(width: w, height: h, values: sums)
    }

    /// The hole filled by colour flowing in from its edges. It starts from a smaller copy of the picture, where the hole
    /// is small, and is smoothed at each size on the way back up.
    func filled(_ hole: Mask) -> Plane {
        guard hole.count > 0 else { return self }
        var filled = self
        if width > 8, height > 8 {
            // A half-size pixel is known when any of its four is, so the hole closes as the copies get smaller.
            var smaller = hole.halved
            for y in 0..<height {
                for x in 0..<width where !hole.flags[y * width + x] {
                    smaller.flags[y / 2 * smaller.width + x / 2] = false
                }
            }
            let coarse = halved(hole).filled(smaller)
            for y in 0..<height {
                for x in 0..<width where hole.flags[y * width + x] {
                    filled.values[y * width + x] = coarse.values[y / 2 * coarse.width + x / 2]
                }
            }
        } else {
            var sum = SIMD3<Float>.zero
            var count: Float = 0
            for index in values.indices where !hole.flags[index] {
                sum += values[index]
                count += 1
            }
            let mean = count > 0 ? sum / count : SIMD3(repeating: 96)
            for index in values.indices where hole.flags[index] { filled.values[index] = mean }
        }
        let places = hole.flags.indices.filter { hole.flags[$0] }
        for _ in 0..<24 {
            for index in places {
                let x = index % width
                let y = index / width
                let around =
                    filled.values[x > 0 ? index - 1 : index] + filled.values[x < width - 1 ? index + 1 : index]
                    + filled.values[y > 0 ? index - width : index]
                    + filled.values[y < height - 1 ? index + width : index]
                filled.values[index] = around / 4
            }
        }
        return filled
    }

    /// Two passes of a box blur each way, close enough to a soft one.
    func blurred(radius: Int) -> Plane {
        var plane = self
        for _ in 0..<2 {
            plane.values = Self.box(plane.values, lines: height, length: width, step: 1, next: width, radius: radius)
            plane.values = Self.box(plane.values, lines: width, length: height, step: width, next: 1, radius: radius)
        }
        return plane
    }

    private static func box(
        _ values: [SIMD3<Float>], lines: Int, length: Int, step: Int, next: Int, radius: Int
    ) -> [SIMD3<Float>] {
        var result = values
        let share = 1 / Float(radius * 2 + 1)
        for line in 0..<lines {
            let start = line * next
            func value(_ at: Int) -> SIMD3<Float> { values[start + min(max(at, 0), length - 1) * step] }
            var sum = SIMD3<Float>.zero
            for at in -radius...radius { sum += value(at) }
            for at in 0..<length {
                result[start + at * step] = sum * share
                sum += value(at + radius + 1) - value(at - radius)
            }
        }
        return result
    }
}

/// Fills a hole with the pattern around it. On a small copy of the picture the hole is closed from its edges inwards,
/// a square at a time, each copied from the place on the card that best continues what is already there (Criminisi and
/// others, 2004). That says where each part of the pattern comes from. The larger copies start from it, and each
/// square looks nearby and beside it for a better match (PatchMatch, Barnes and others, 2009).
nonisolated private enum Pattern {
    /// Squares of 9 by 9.
    private static let reach = 4

    static func filled(_ plane: Plane, hole: Mask, avoid: Mask) -> Plane {
        var planes = [plane]
        var holes = [hole]
        var avoids = [avoid]
        while planes.count < 3, let last = planes.last, let gap = holes.last, let bad = avoids.last {
            planes.append(last.halved(gap))
            holes.append(gap.halved)
            avoids.append(bad.halved)
        }
        var matches: [Int32] = []
        var filled = planes[planes.count - 1]
        for level in planes.indices.reversed() {
            if level < planes.count - 1 {
                // Start from what the smaller copy found, at twice the distance.
                let small = filled
                filled = planes[level]
                for index in filled.values.indices where holes[level].flags[index] {
                    filled.values[index] =
                        small.values[index / filled.width / 2 * small.width + index % filled.width / 2]
                }
                matches = doubled(matches, from: small, to: filled)
            }
            var usable = holes[level]
            for index in usable.flags.indices where avoids[level].flags[index] { usable.flags[index] = true }
            var blocked = usable.touching(reach)
            // Nothing on the card is clear of words: match anything that is outside the hole.
            if !blocked.contains(false) { blocked = holes[level].touching(reach) }
            guard blocked.contains(false) else { continue }
            if level == planes.count - 1 {
                matches = close(&filled, hole: holes[level], avoid: avoids[level], blocked: blocked)
            } else {
                search(&filled, &matches, hole: holes[level], blocked: blocked, rounds: level + 1)
            }
        }
        return filled
    }

    /// Closes the hole in the smallest copy. Returns where each of its pixels was copied from, or -1.
    private static func close(_ plane: inout Plane, hole: Mask, avoid: Mask, blocked: [Bool]) -> [Int32] {
        let width = plane.width
        let height = plane.height
        var matches = Array(repeating: Int32(-1), count: plane.values.count)
        var open = hole.flags
        /// How sure each pixel is: 1 outside the hole, less the further in it was copied.
        var trust = open.map { $0 ? Float(0) : 1 }
        // Each with its strongest mark, for `calm` below.
        let sources = blocked.indices.filter { !blocked[$0] }.map {
            ($0, strongest(plane, around: $0, reach, open: open))
        }
        guard let calmest = sources.min(by: { $0.1 < $1.1 }) else { return matches }
        // A logo or the chip beside the hole says nothing about how strong the pattern is.
        var loud = zip(open, avoid.flags).map { $0 || $1 }
        var left = open.count(where: \.self)
        while left > 0 {
            guard let place = next(plane, open: open, trust: trust) else { break }
            let (centre, sure) = place
            // Which pixels of the square are known, and what they are.
            var known: [(offset: Int, value: SIMD3<Float>)] = []
            var missing: [Int] = []
            for y in -reach...reach {
                for x in -reach...reach where (0..<width).contains(centre % width + x) {
                    let row = centre / width + y
                    guard (0..<height).contains(row) else { continue }
                    let offset = y * width + x
                    if open[centre + offset] {
                        missing.append(offset)
                    } else {
                        known.append((offset, plane.values[centre + offset]))
                    }
                }
            }
            // A square can match what is known and still bring in a mark that nothing nearby has, such as the edge of a
            // logo. So its strongest mark can't be much stronger than the ones round the hole here.
            let calm = strongest(plane, around: centre, reach * 4, open: loud) * 1.6 + 60
            var best = calmest.0
            var least = Float.infinity
            plane.values.withUnsafeBufferPointer { values in
                for (source, mark) in sources where mark <= calm {
                    var sum: Float = 0
                    for pixel in known {
                        let step = values[source + pixel.offset] - pixel.value
                        sum += (step * step).sum()
                        if sum >= least { break }
                    }
                    if sum < least { (best, least) = (source, sum) }
                }
            }
            for offset in missing {
                plane.values[centre + offset] = plane.values[best + offset]
                matches[centre + offset] = Int32(best + offset)
                trust[centre + offset] = sure
                open[centre + offset] = false
                loud[centre + offset] = avoid.flags[centre + offset]
            }
            left -= missing.count
        }
        return matches
    }

    /// The strongest mark near a pixel, outside what is still open, as a squared distance from no mark at all.
    private static func strongest(_ plane: Plane, around index: Int, _ reach: Int, open: [Bool]) -> Float {
        let x = index % plane.width
        let y = index / plane.width
        var most: Float = 0
        for v in max(0, y - reach)...min(plane.height - 1, y + reach) {
            for u in max(0, x - reach)...min(plane.width - 1, x + reach) where !open[v * plane.width + u] {
                let value = plane.values[v * plane.width + u]
                most = max(most, (value * value).sum())
            }
        }
        return most
    }

    /// The pixel on the hole's edge to go on from: where most is known, and where a line runs into the hole.
    private static func next(_ plane: Plane, open: [Bool], trust: [Float]) -> (Int, Float)? {
        let width = plane.width
        let height = plane.height
        var found: (index: Int, sure: Float)?
        var most: Float = -1
        for index in open.indices where open[index] {
            let x = index % width
            let y = index / width
            let isEdge =
                (x > 0 && !open[index - 1]) || (x < width - 1 && !open[index + 1])
                || (y > 0 && !open[index - width]) || (y < height - 1 && !open[index + width])
            guard isEdge else { continue }
            var sure: Float = 0
            var detail: Float = 0
            for v in max(0, y - reach)...min(height - 1, y + reach) {
                for u in max(0, x - reach)...min(width - 1, x + reach) where !open[v * width + u] {
                    let value = plane.values[v * width + u]
                    sure += trust[v * width + u]
                    detail += (value * value).sum()
                }
            }
            sure /= Float((reach * 2 + 1) * (reach * 2 + 1))
            let worth = sure * (detail.squareRoot() + 20)
            if worth > most {
                most = worth
                found = (index, sure)
            }
        }
        return found
    }

    private static func doubled(_ matches: [Int32], from small: Plane, to large: Plane) -> [Int32] {
        guard !matches.isEmpty else { return [] }
        var result = Array(repeating: Int32(-1), count: large.values.count)
        for y in 0..<large.height {
            for x in 0..<large.width {
                let match = Int(matches[y / 2 * small.width + x / 2])
                guard match >= 0 else { continue }
                let toX = match % small.width * 2 + x % 2
                let toY = match / small.width * 2 + y % 2
                if toX < large.width, toY < large.height {
                    result[y * large.width + x] = Int32(toY * large.width + toX)
                }
            }
        }
        return result
    }

    private static func search(
        _ plane: inout Plane, _ matches: inout [Int32], hole: Mask, blocked: [Bool], rounds: Int
    ) {
        let width = plane.width
        let height = plane.height
        let near = hole.touching(reach)
        // Only squares wholly on the card are matched. The ones over its edge take their neighbours' match.
        let targets = near.indices.filter { index in
            let x = index % width
            let y = index / width
            return near[index] && x >= reach && x < width - reach && y >= reach && y < height - reach
        }
        let sources = blocked.indices.filter { !blocked[$0] }
        guard !targets.isEmpty, !sources.isEmpty else { return }
        var random = Seeded(state: 0x5EED)
        if matches.count != plane.values.count { matches = Array(repeating: -1, count: plane.values.count) }
        for target in targets where matches[target] < 0 || blocked[Int(matches[target])] {
            matches[target] = Int32(sources[Int(random.next() % UInt64(sources.count))])
        }
        var costs = Array(repeating: Float.infinity, count: plane.values.count)
        for round in 0..<rounds {
            let forward = round.isMultiple(of: 2)
            plane.values.withUnsafeBufferPointer { values in
                func cost(_ target: Int, _ source: Int, under best: Float) -> Float {
                    var sum: Float = 0
                    for y in -reach...reach {
                        for x in -reach...reach {
                            let step = values[target + y * width + x] - values[source + y * width + x]
                            sum += (step * step).sum()
                        }
                        if sum >= best { return .infinity }
                    }
                    return sum
                }
                // The hole has changed since the last round, so what a match was worth has too.
                for target in targets { costs[target] = cost(target, Int(matches[target]), under: .infinity) }
                func offer(_ target: Int, _ source: Int) {
                    guard blocked.indices.contains(source), !blocked[source], source != Int(matches[target]) else {
                        return
                    }
                    let found = cost(target, source, under: costs[target])
                    if found < costs[target] {
                        costs[target] = found
                        matches[target] = Int32(source)
                    }
                }
                let step = forward ? 1 : -1
                for place in targets.indices {
                    let target = targets[forward ? place : targets.count - 1 - place]
                    // A neighbour's match, moved along by one, is often this one's too.
                    if costs[target - step].isFinite { offer(target, Int(matches[target - step]) + step) }
                    if costs[target - step * width].isFinite {
                        offer(target, Int(matches[target - step * width]) + step * width)
                    }
                    var span = max(width, height) / 2
                    while span > 1 {
                        let match = Int(matches[target])
                        let x = match % width + Int(random.next() % UInt64(span * 2 + 1)) - span
                        let y = match / width + Int(random.next() % UInt64(span * 2 + 1)) - span
                        if x >= reach, x < width - reach, y >= reach, y < height - reach {
                            offer(target, y * width + x)
                        }
                        span /= 3
                    }
                }
            }
            vote(&plane, matches, costs, targets: targets, hole: hole, isLast: round == rounds - 1)
        }
    }

    /// Each pixel of the hole takes the average of what the squares over it have there, the good matches counting most.
    /// On the last round it takes the best one alone, so the pattern stays sharp.
    private static func vote(
        _ plane: inout Plane, _ matches: [Int32], _ costs: [Float], targets: [Int], hole: Mask, isLast: Bool
    ) {
        let width = plane.width
        let before = plane.values
        var sums = Array(repeating: SIMD3<Float>.zero, count: before.count)
        var weights = Array(repeating: Float(0), count: before.count)
        let typical = max(1, targets.reduce(Float(0)) { $0 + costs[$1] } / Float(targets.count))
        for target in targets {
            let match = Int(matches[target])
            let weight = exp(-costs[target] / typical * (isLast ? 6 : 2)) + 1e-6
            for y in -reach...reach {
                for x in -reach...reach where hole.flags[target + y * width + x] {
                    let index = target + y * width + x
                    // The middle of a square is the part it knows best.
                    let share = isLast ? weight / Float(1 + x * x + y * y) : weight
                    sums[index] += before[match + y * width + x] * share
                    weights[index] += share
                }
            }
        }
        for index in sums.indices where weights[index] > 0 { plane.values[index] = sums[index] / weights[index] }
    }

    /// The same numbers each time, so a picture is always filled the same way.
    private struct Seeded {
        var state: UInt64
        mutating func next() -> UInt64 {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return state
        }
    }
}

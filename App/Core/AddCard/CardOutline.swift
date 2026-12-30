import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// Draws clean edges between the shapes of a card. The photo's edges are rough, and are hidden in places by words, the
/// chip and the card's rim. Here a straight edge is made straight, a round one smooth, and both run on through what is
/// hidden, as they do on the card.
nonisolated struct Outline {
    /// The shape each pixel is in, or -1 where it is hidden.
    private let labels: [Int]
    private let width: Int
    private let height: Int
    /// The result has this many pixels for each one, each way.
    static let scale = 4

    init(_ labels: [Int], width: Int, height: Int) {
        self.labels = labels
        self.width = width
        self.height = height
    }

    func filled() -> [UInt8] {
        let scale = Self.scale
        let across = width * scale
        let down = height * scale
        var isWall = [Bool](repeating: false, count: across * down)
        let edges = edges()
        for edge in edges {
            for (from, to) in zip(edge.line, edge.line.dropFirst()) { wall(from, to, &isWall) }
        }
        for edge in edges where !edge.isLoop {
            extend(edge, atEnd: false, &isWall)
            extend(edge, atEnd: true, &isWall)
        }

        // Between the edges each part of the card is one shape: the one most of its pixels are in.
        var smooth: [Int] = []
        var plan = [Int](repeating: -1, count: across * down)
        var isOpen = isWall.map { !$0 }
        for start in isOpen.indices where isOpen[start] {
            var part = [start]
            isOpen[start] = false
            var votes: [Int: Int] = [:]
            var next = 0
            while next < part.count {
                let at = part[next]
                next += 1
                let x = at % across
                let label = labels[at / across / scale * width + x / scale]
                if label >= 0 { votes[label, default: 0] += 1 }
                for (beside, isIn) in [
                    (at - 1, x > 0), (at + 1, x < across - 1), (at - across, at >= across),
                    (at + across, at + across < isOpen.count),
                ] where isIn && isOpen[beside] {
                    isOpen[beside] = false
                    part.append(beside)
                }
            }
            let all = votes.values.reduce(0, +)
            if let most = votes.max(by: { ($0.value, $1.key) < ($1.value, $0.key) }), most.value * 100 >= all * 85 {
                for at in part { plan[at] = most.key }
            } else {
                // An edge that couldn't be followed all the way.
                if smooth.isEmpty { smooth = smoothed() }
                for at in part { plan[at] = smooth[at] }
            }
        }
        return grown(plan, width: across).map { UInt8(clamping: max($0, 0)) }
    }

    /// The shapes without following their edges: each one's share of every place is evened out, the hidden places
    /// included, and the largest share has it. So an edge is smooth, and joins up behind what hides it.
    private func smoothed() -> [Int] {
        let nearest = grown(labels, width: width)
        let isHidden = labels.map { $0 < 0 }
        let hidden = isHidden.indices.filter { isHidden[$0] }
        let names = Set(nearest).sorted()
        var shares: [[Float]] = []
        for name in names {
            var share = nearest.map { $0 == name ? Float(1) : 0 }
            // In the hidden places every pixel settles between the ones beside it.
            for turn in 0..<240 {
                for at in turn.isMultiple(of: 2) ? hidden : hidden.reversed() {
                    let x = at % width
                    var sum: Float = 0
                    var count: Float = 0
                    if x > 0 { sum += share[at - 1]; count += 1 }
                    if x < width - 1 { sum += share[at + 1]; count += 1 }
                    if at >= width { sum += share[at - width]; count += 1 }
                    if at + width < share.count { sum += share[at + width]; count += 1 }
                    share[at] = sum / count
                }
            }
            for _ in 0..<3 { share = evened(share) }
            shares.append(share)
        }
        let scale = Self.scale
        let across = width * scale
        var result = [Int](repeating: 0, count: across * height * scale)
        for y in 0..<(height * scale) {
            let v = min(max((Float(y) + 0.5) / Float(scale) - 0.5, 0), Float(height - 1) - 0.001)
            for x in 0..<across {
                let u = min(max((Float(x) + 0.5) / Float(scale) - 0.5, 0), Float(width - 1) - 0.001)
                let at = Int(v) * width + Int(u)
                let (right, low) = (u - Float(Int(u)), v - Float(Int(v)))
                var most: Float = -1
                for (index, share) in shares.enumerated() {
                    let top = share[at] * (1 - right) + share[at + 1] * right
                    let under = share[at + width] * (1 - right) + share[at + width + 1] * right
                    let value = top * (1 - low) + under * low
                    if value > most {
                        most = value
                        result[y * across + x] = names[index]
                    }
                }
            }
        }
        return result
    }

    private func evened(_ values: [Float]) -> [Float] {
        let radius = 2
        var values = values
        for isDown in [false, true] {
            let from = values
            for y in 0..<height {
                for x in 0..<width {
                    var sum: Float = 0
                    for step in -radius...radius {
                        let u = isDown ? x : min(max(x + step, 0), width - 1)
                        let v = isDown ? min(max(y + step, 0), height - 1) : y
                        sum += from[v * width + u]
                    }
                    values[y * width + x] = sum / Float(radius * 2 + 1)
                }
            }
        }
        return values
    }

    /// Every unknown pixel takes the label of the known one it is nearest to.
    private func grown(_ labels: [Int], width: Int) -> [Int] {
        var labels = labels
        var edge = labels.indices.filter { labels[$0] >= 0 }
        while !edge.isEmpty {
            var next: [Int] = []
            for at in edge {
                let x = at % width
                for (beside, isIn) in [
                    (at - 1, x > 0), (at + 1, x < width - 1), (at - width, at >= width),
                    (at + width, at + width < labels.count),
                ] where isIn && labels[beside] < 0 {
                    labels[beside] = labels[at]
                    next.append(beside)
                }
            }
            edge = next
        }
        return labels
    }

    // MARK: Following

    /// The edges between two shapes, as chains of points on the pixels' corners.
    private func chains() -> [[CGPoint]] {
        let across = width + 1
        var beside: [Int: [Int]] = [:]
        func join(_ one: Int, _ other: Int) {
            beside[one, default: []].append(other)
            beside[other, default: []].append(one)
        }
        for y in 0..<height {
            for x in 0..<width {
                let label = labels[y * width + x]
                guard label >= 0 else { continue }
                if x > 0, labels[y * width + x - 1] >= 0, labels[y * width + x - 1] != label {
                    join(y * across + x, (y + 1) * across + x)
                }
                if y > 0, labels[(y - 1) * width + x] >= 0, labels[(y - 1) * width + x] != label {
                    join(y * across + x, y * across + x + 1)
                }
            }
        }
        var chains: [[CGPoint]] = []
        func follow(_ start: Int) {
            while let first = beside[start]?.first {
                var chain = [start]
                var at = start
                var next: Int? = first
                while let to = next {
                    beside[at]?.removeAll { $0 == to }
                    beside[to]?.removeAll { $0 == at }
                    chain.append(to)
                    at = to
                    next = beside[at]?.count == 1 ? beside[at]?.first : nil
                }
                chains.append(chain.map { CGPoint(x: CGFloat($0 % across), y: CGFloat($0 / across)) })
            }
        }
        for start in beside.keys.sorted() where beside[start]?.count != 2 { follow(start) }
        for start in beside.keys.sorted() { follow(start) }
        return joined(chains.filter { $0.count > 14 }).filter { $0.count > 24 }
    }

    /// Pieces of one edge, with a word or the chip between them, become one: from an end to the next piece that goes the
    /// same way between the same two shapes, along a curve that leaves the one and meets the other in their directions.
    private func joined(_ chains: [[CGPoint]]) -> [[CGPoint]] {
        struct Piece {
            var line: [CGPoint]
            var sides: Set<Int>
        }
        var pieces: [Piece] = []
        var rest: [[CGPoint]] = []
        for chain in chains {
            let line = Array(chain.dropFirst(5).dropLast(5))
            if away(chain[0], chain[chain.count - 1]) < 1.5 || line.count < 5 {
                rest.append(chain)
            } else {
                pieces.append(Piece(line: smoothed(line, reach: 2, isLoop: false), sides: sides(of: chain)))
            }
        }
        /// Which way a piece goes at its end.
        func way(_ line: [CGPoint]) -> CGPoint {
            let end = line[line.count - 1]
            let from = line[max(line.count - 26, 0)]
            let length = max(away(from, end), 0.001)
            return CGPoint(x: (end.x - from.x) / length, y: (end.y - from.y) / length)
        }
        while true {
            var best: (gap: CGFloat, line: [CGPoint], one: Int, other: Int)?
            for one in pieces.indices {
                for other in pieces.indices where other > one && pieces[one].sides == pieces[other].sides {
                    for isFirstTurned in [false, true] {
                        for isLastTurned in [false, true] {
                            let from = isFirstTurned ? pieces[one].line.reversed() : pieces[one].line
                            let to = isLastTurned ? pieces[other].line.reversed() : pieces[other].line
                            guard let end = from.last, let start = to.first else { continue }
                            let gap = away(end, start)
                            guard gap < CGFloat(width) * 0.75, gap < best?.gap ?? .infinity else { continue }
                            let out = way(from)
                            let back = way(to.reversed())
                            let step = CGPoint(
                                x: (start.x - end.x) / max(gap, 0.001), y: (start.y - end.y) / max(gap, 0.001))
                            // Next to each other, the directions of short ends say little.
                            let least: CGFloat = gap < 6 ? -1 : 0.72
                            guard out.x * step.x + out.y * step.y > least, -(back.x * step.x + back.y * step.y) > least
                            else { continue }
                            var bridge: [CGPoint] = []
                            let count = max(Int(gap), 1)
                            for index in 1..<max(count, 2) {
                                let t = CGFloat(index) / CGFloat(count)
                                let (a, b) = (2 * t * t * t - 3 * t * t + 1, t * t * t - 2 * t * t + t)
                                let (c, d) = (3 * t * t - 2 * t * t * t, t * t * t - t * t)
                                let x = a * end.x + b * out.x * gap + c * start.x - d * back.x * gap
                                let y = a * end.y + b * out.y * gap + c * start.y - d * back.y * gap
                                bridge.append(CGPoint(x: x, y: y))
                            }
                            best = (gap, from + bridge + to, one, other)
                        }
                    }
                }
            }
            guard let best else { break }
            pieces[best.one].line = best.line
            pieces.remove(at: best.other)
        }
        return rest + pieces.map(\.line)
    }

    /// The shapes on each side of a chain, at its middle.
    private func sides(of chain: [CGPoint]) -> Set<Int> {
        let middle = chain[chain.count / 2]
        let (x, y) = (Int(middle.x), Int(middle.y))
        var sides: Set<Int> = []
        for (u, v) in [(x - 1, y - 1), (x, y - 1), (x - 1, y), (x, y)]
        where u >= 0 && v >= 0 && u < width && v < height && labels[v * width + u] >= 0 {
            sides.insert(labels[v * width + u])
        }
        return sides
    }

    // MARK: Cleaning

    /// An edge as it is drawn: straight between corners, part of a circle, or a smooth line.
    private struct Edge {
        var line: [CGPoint]
        var circle: (middle: CGPoint, radius: CGFloat)?
        var isLoop = false
    }

    /// The longest first. A short piece on the way of a longer one is the same edge, seen again past what hides it.
    private func edges() -> [Edge] {
        var edges: [Edge] = []
        for chain in chains().sorted(by: { $0.count > $1.count }) {
            let middle = chain[chain.count / 2]
            let ends = [chain[min(4, chain.count - 1)], middle, chain[max(chain.count - 5, 0)]]
            let isKnown = edges.contains { edge in
                if let circle = edge.circle {
                    return ends.allSatisfy { abs(away($0, circle.middle) - circle.radius) < 4 }
                }
                guard chain.count < 90, edge.line.count < 12, edge.line.count > 1 else { return false }
                let last = edge.line.count - 1
                return [(1, 0), (last - 1, last)].contains { from, to in
                    ends.allSatisfy { off($0, from: edge.line[from], through: edge.line[to]) < 5 }
                }
            }
            if !isKnown, let edge = cleaned(chain) { edges.append(edge) }
        }
        return edges
    }

    /// How far a point is from a line run on past its end.
    private func off(_ point: CGPoint, from: CGPoint, through end: CGPoint) -> CGFloat {
        let along = CGPoint(x: end.x - from.x, y: end.y - from.y)
        let length = max(hypot(along.x, along.y), 0.001)
        let on = ((point.x - end.x) * along.x + (point.y - end.y) * along.y) / length
        guard on > -4 else { return .infinity }
        return abs((point.x - end.x) * along.y - (point.y - end.y) * along.x) / length
    }

    private func cleaned(_ chain: [CGPoint]) -> Edge? {
        guard let first = chain.first, let last = chain.last else { return nil }
        let isLoop = away(first, last) < 1.5
        // The ends are where something hides the edge, and bend towards it.
        let line = smoothed(isLoop ? chain : Array(chain.dropFirst(2).dropLast(2)), reach: 2, isLoop: isLoop)
        guard line.count > 8 else { return nil }
        // As good as straight from end to end, whatever its rough places say.
        if !isLoop, let from = line.first, let to = line.last {
            let along = CGPoint(x: to.x - from.x, y: to.y - from.y)
            var far: CGFloat = 0
            for point in line {
                let across = (point.x - from.x) * along.y - (point.y - from.y) * along.x
                far = max(far, abs(across))
            }
            let length = max(away(from, to), 0.001)
            if far / length < max(2.5, length * 0.014) { return Edge(line: [from, to]) }
        }
        var corners: [CGPoint]
        if isLoop, let far = line.indices.max(by: { away(line[$0], line[0]) < away(line[$1], line[0]) }), far > 1 {
            corners = simplified(line[0...far]) + simplified(line[far...]).dropFirst()
        } else {
            corners = simplified(line[...])
        }
        if line.count / max(corners.count - 1, 1) >= 30, isStraight(corners) {
            return Edge(line: corners, isLoop: isLoop)
        }
        if let circle = circle(through: line) {
            let round = line.map { point in
                let far = max(away(point, circle.middle), 0.001)
                return CGPoint(
                    x: circle.middle.x + (point.x - circle.middle.x) * circle.radius / far,
                    y: circle.middle.y + (point.y - circle.middle.y) * circle.radius / far)
            }
            return Edge(line: round, circle: circle, isLoop: isLoop)
        }
        corners = smoothed(line, reach: 9, isLoop: isLoop)
        return Edge(
            line: corners.enumerated().filter { $0.offset % 3 == 0 || $0.offset == corners.count - 1 }.map(\.element),
            isLoop: isLoop)
    }

    /// Whether a line is straight from corner to corner. A curve cut into pieces turns only a little at each one.
    private func isStraight(_ corners: [CGPoint]) -> Bool {
        zip(zip(corners, corners.dropFirst()), corners.dropFirst(2)).allSatisfy { ends, next in
            let (from, at) = ends
            let one = CGPoint(x: at.x - from.x, y: at.y - from.y)
            let other = CGPoint(x: next.x - at.x, y: next.y - at.y)
            let lengths = max(hypot(one.x, one.y) * hypot(other.x, other.y), 0.001)
            return (one.x * other.x + one.y * other.y) / lengths < 0.85
        }
    }

    /// The circle a line is part of, if it is one (Kasa's fit), within a pixel and a half.
    private func circle(through line: [CGPoint]) -> (middle: CGPoint, radius: CGFloat)? {
        let count = CGFloat(line.count)
        let mean = CGPoint(x: line.reduce(0) { $0 + $1.x } / count, y: line.reduce(0) { $0 + $1.y } / count)
        var (xx, xy, yy, xz, yz, zz) = (0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        for point in line {
            let x = Double(point.x - mean.x)
            let y = Double(point.y - mean.y)
            let z = x * x + y * y
            xx += x * x
            xy += x * y
            yy += y * y
            xz += x * z
            yz += y * z
            zz += z
        }
        let whole = xx * yy - xy * xy
        guard abs(whole) > 1 else { return nil }
        let x = (xz * yy - yz * xy) / whole / 2
        let y = (yz * xx - xz * xy) / whole / 2
        let radius = CGFloat((x * x + y * y + zz / Double(line.count)).squareRoot())
        let middle = CGPoint(x: mean.x + CGFloat(x), y: mean.y + CGFloat(y))
        guard radius < CGFloat(width) * 2 else { return nil }
        let off = line.reduce(0) { $0 + pow(away($1, middle) - radius, 2) } / count
        return off < 2.2 ? (middle, radius) : nil
    }

    private func away(_ one: CGPoint, _ other: CGPoint) -> CGFloat { hypot(one.x - other.x, one.y - other.y) }

    private func smoothed(_ line: [CGPoint], reach: Int, isLoop: Bool) -> [CGPoint] {
        guard line.count > 2 else { return line }
        var line = line
        for _ in 0..<2 {
            let from = line
            let count = from.count - (isLoop ? 1 : 0)
            for index in line.indices {
                // Shorter near an end, so the ends stay where they are.
                let near = isLoop ? reach : min(reach, index, from.count - 1 - index)
                var sum = CGPoint.zero
                for step in -near...near {
                    let point = from[isLoop ? (index + step + count * 2) % count : index + step]
                    sum.x += point.x
                    sum.y += point.y
                }
                line[index] = CGPoint(x: sum.x / CGFloat(near * 2 + 1), y: sum.y / CGFloat(near * 2 + 1))
            }
        }
        return line
    }

    /// The fewest corners that stay within a pixel and a half of the line (Douglas and Peucker).
    private func simplified(_ line: ArraySlice<CGPoint>) -> [CGPoint] {
        guard let first = line.first, let last = line.last, line.count > 2 else { return Array(line) }
        let along = CGPoint(x: last.x - first.x, y: last.y - first.y)
        let length = max(hypot(along.x, along.y), 0.001)
        var far = line.startIndex
        var most: CGFloat = 0
        for index in line.indices {
            let point = line[index]
            let off = abs((point.x - first.x) * along.y - (point.y - first.y) * along.x) / length
            if off > most { (far, most) = (index, off) }
        }
        guard most > 1.5 else { return [first, last] }
        return simplified(line[line.startIndex...far]) + simplified(line[far...]).dropFirst()
    }

    // MARK: Drawing

    /// A wall one pixel wide with no gaps at its corners.
    private func wall(_ from: CGPoint, _ to: CGPoint, _ isWall: inout [Bool]) {
        let steps = Int(away(from, to) * CGFloat(Self.scale) * 2) + 1
        for step in 0...steps {
            let part = CGFloat(step) / CGFloat(steps)
            mark(CGPoint(x: from.x + (to.x - from.x) * part, y: from.y + (to.y - from.y) * part), &isWall)
        }
    }

    private func mark(_ point: CGPoint, _ isWall: inout [Bool]) {
        let across = width * Self.scale
        let x = Int(point.x * CGFloat(Self.scale))
        let y = Int(point.y * CGFloat(Self.scale))
        for v in y...(y + 1) where v >= 0 && v < height * Self.scale {
            for u in x...(x + 1) where u >= 0 && u < across { isWall[v * across + u] = true }
        }
    }

    /// Runs an edge on through what is hidden, to the card's own edge or another line.
    private func extend(_ edge: Edge, atEnd: Bool, _ isWall: inout [Bool]) {
        let line = atEnd ? edge.line : edge.line.reversed()
        // A smooth edge has many points, and the last few say which way it goes.
        guard let end = line.last, line.count > 1 else { return }
        let from = line[line.count - 1 - (line.count > 12 ? 5 : 1)]
        let length = away(from, end)
        guard length > 0.01 else { return }
        var step = CGPoint(x: (end.x - from.x) / length / 4, y: (end.y - from.y) / length / 4)
        let across = width * Self.scale
        var point = end
        var out: [CGPoint] = []
        var seen = 0
        while seen < 40, out.count < width * 12 {
            if let circle = edge.circle {
                let out = CGPoint(x: point.x - circle.middle.x, y: point.y - circle.middle.y)
                let far = max(hypot(out.x, out.y), 0.001)
                let side: CGFloat = -out.y * step.x + out.x * step.y < 0 ? -1 : 1
                step = CGPoint(x: -out.y / far * side / 4, y: out.x / far * side / 4)
                // Kept on the circle, or the small steps would lead off it.
                point = CGPoint(
                    x: circle.middle.x + out.x * circle.radius / far, y: circle.middle.y + out.y * circle.radius / far)
            }
            point = CGPoint(x: point.x + step.x, y: point.y + step.y)
            guard point.x >= 0, point.y >= 0, point.x < CGFloat(width), point.y < CGFloat(height) else { break }
            out.append(point)
            // In sight, with the same shape on both sides: this is no longer an edge.
            func label(_ side: CGFloat) -> Int {
                let x = Int(point.x + step.y * 16 * side)
                let y = Int(point.y - step.x * 16 * side)
                return x >= 0 && y >= 0 && x < width && y < height ? labels[y * width + x] : -1
            }
            let (one, other) = (label(1), label(-1))
            seen = one >= 0 && one == other ? seen + 1 : 0
            let at = Int(point.y * CGFloat(Self.scale)) * across + Int(point.x * CGFloat(Self.scale))
            if out.count > 12, isWall[at] { break }
        }
        if seen >= 40 { out.removeLast(40) }
        for point in out { mark(point, &isWall) }
    }
}

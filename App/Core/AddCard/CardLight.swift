import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// Puts a photo of a card right before anything is made from it: the strip of table round it goes, and so does the light
/// it was taken in.
///
/// A glossy card in a room is seen as (its own colour + a veil) × the light. The veil is the room mirrored in the
/// surface, much the same all over, and it is what turned a black card blue. Both are worked out in linear light from
/// things whose real colour is known: Mastercard's inks, and the chip.
nonisolated enum CardLight {
    /// The scan in its own colours, with every place moved to where it now is.
    static func fixed(_ scan: CardDrawing.Scan) -> CardDrawing.Scan {
        var scan = scan
        if let merged = CardFrames.merged(scan.frames, secrets: scan.secrets) {
            scan.fine = merged
            if merged.width == scan.photo.width * 2 { scan.photo = merged.halved }
            scan.frames = []
        }
        let mark = Mastercard.find(in: scan.photo)
        let rim = Rim(scan.photo, without: scan.secrets)
        var fixed = scan
        fixed.photo = rim.trimmed(scan.photo)
        fixed.words = scan.words.map(rim.moved)
        fixed.bank = scan.bank.map(rim.moved)
        fixed.secrets = scan.secrets.map(rim.moved)
        fixed.unsure = scan.unsure.map(rim.moved)
        fixed.mark = mark.map(rim.moved)
        // Nothing here may depend on the owner's details, so what is under them is never looked at.
        let hidden = fixed.secrets.map { $0.insetBy(dx: -0.012, dy: -0.018) }
        let small = Small(fixed.photo, without: hidden)
        let chip = Chip.find(small)
        fixed.chip = chip?.place
        let light = Lamp(fixed.photo, small: small, mark: fixed.mark, chip: chip?.colour)
        fixed.hasGoldChip = light.hasGoldChip
        let glow = Glow(small, light: light)
        fixed.photo = light.lit(fixed.photo, glow: glow)
        fixed.hasGold = glow != nil && light.hasGoldChip
        fixed.fine = light.lit(rim.trimmed(scan.fine), glow: glow, setsGold: false)
        return fixed
    }

    // MARK: Linear light

    static func linear(_ value: Float) -> Float {
        value <= 0.04045 ? value / 12.92 : Float(pow(Double((value + 0.055) / 1.055), 2.4))
    }

    static func linear(_ hex: Int) -> SIMD3<Float> {
        SIMD3(
            linear(Float(hex >> 16 & 255) / 255), linear(Float(hex >> 8 & 255) / 255), linear(Float(hex & 255) / 255))
    }

    static let toLinear: [Float] = (0..<256).map { linear(Float($0) / 255) }
    /// Back again, in 4096 steps.
    static let fromLinear: [Float] = (0...4096).map { step in
        let value = Double(step) / 4096
        return Float(value <= 0.0031308 ? value * 12.92 : 1.055 * pow(value, 1 / 2.4) - 0.055)
    }

    /// From linear light to a picture's numbers.
    static func shown(_ value: SIMD3<Float>) -> SIMD3<Float> {
        let step = (value.clamped(lowerBound: .zero, upperBound: .one) * 4096)
        return SIMD3(fromLinear[Int(step.x)], fromLinear[Int(step.y)], fromLinear[Int(step.z)])
    }

    fileprivate static func lightness(_ value: SIMD3<Float>) -> Float {
        0.2126 * value.x + 0.7152 * value.y + 0.0722 * value.z
    }
}

nonisolated extension CardPixels {
    fileprivate func linear(_ at: Int) -> SIMD3<Float> {
        SIMD3(
            CardLight.toLinear[Int(bytes[at * 4])], CardLight.toLinear[Int(bytes[at * 4 + 1])],
            CardLight.toLinear[Int(bytes[at * 4 + 2])])
    }

    /// The middle value of each channel over a part, in linear light.
    fileprivate func middle(in part: CGRect) -> SIMD3<Float>? {
        guard let area = pixels(in: part) else { return nil }
        var values: [SIMD3<Float>] = []
        for y in area.y { for x in area.x { values.append(linear(y * width + x)) } }
        var middle = SIMD3<Float>.zero
        for channel in 0..<3 { middle[channel] = values.map { $0[channel] }.sorted()[values.count / 2] }
        return middle
    }
}

/// How far the table reaches into the picture on each side, in parts of it. The finder's corners are a little outside a
/// real card, whose edge is round and catches the light.
nonisolated private struct Rim {
    /// The part of the picture that is card.
    private var card = CGRect(x: 0, y: 0, width: 1, height: 1)

    init(_ photo: CardPixels, without secrets: [CGRect]) {
        let left = Self.depth(photo, secrets, isDown: false, isFar: false)
        let right = Self.depth(photo, secrets, isDown: false, isFar: true)
        let top = Self.depth(photo, secrets, isDown: true, isFar: false)
        let bottom = Self.depth(photo, secrets, isDown: true, isFar: true)
        let (w, h) = (CGFloat(photo.width), CGFloat(photo.height))
        card = CGRect(
            x: CGFloat(left) / w, y: CGFloat(top) / h, width: 1 - CGFloat(left + right) / w,
            height: 1 - CGFloat(top + bottom) / h)
    }

    /// The last step in colour that runs along most of a side, within a twentieth of it. A few pixels more, for its blur.
    private static func depth(_ photo: CardPixels, _ secrets: [CGRect], isDown: Bool, isFar: Bool) -> Int {
        let long = isDown ? photo.width : photo.height
        let deep = isDown ? photo.height : photo.width
        let reach = 3
        func value(_ along: Int, _ depth: Int) -> (SIMD3<Float>, CGPoint) {
            let far = isFar ? deep - 1 - depth : depth
            let (x, y) = isDown ? (along, far) : (far, along)
            let at = (y * photo.width + x) * 4
            return (
                SIMD3(Float(photo.bytes[at]), Float(photo.bytes[at + 1]), Float(photo.bytes[at + 2])),
                CGPoint(x: CGFloat(x) / CGFloat(photo.width), y: CGFloat(y) / CGFloat(photo.height))
            )
        }
        var last = 0
        for depth in reach..<(deep / 20) {
            var steps: [Float] = []
            for along in stride(from: long / 8, to: long * 7 / 8, by: 3) {
                let (before, _) = value(along, depth - reach)
                let (after, spot) = value(along, depth + reach)
                if secrets.contains(where: { $0.insetBy(dx: -0.01, dy: -0.015).contains(spot) }) { continue }
                let step = after - before
                steps.append(abs(step.x) + abs(step.y) + abs(step.z))
            }
            guard steps.count > 30 else { continue }
            steps.sort()
            if steps[steps.count / 2] > 18 { last = depth }
        }
        return last == 0 ? 0 : last + reach
    }

    func moved(_ box: CGRect) -> CGRect {
        CGRect(
            x: (box.minX - card.minX) / card.width, y: (box.minY - card.minY) / card.height,
            width: box.width / card.width, height: box.height / card.height)
    }

    func trimmed(_ picture: CardPixels) -> CardPixels {
        guard card.width < 1 || card.height < 1 else { return picture }
        var result = picture
        let (w, h) = (picture.width, picture.height)
        for y in 0..<h {
            let v = min(
                max((card.minY + (CGFloat(y) + 0.5) / CGFloat(h) * card.height) * CGFloat(h) - 0.5, 0), CGFloat(h - 1))
            let (row, down) = (min(Int(v), h - 2), Float(v) - Float(min(Int(v), h - 2)))
            for x in 0..<w {
                let u = min(
                    max((card.minX + (CGFloat(x) + 0.5) / CGFloat(w) * card.width) * CGFloat(w) - 0.5, 0),
                    CGFloat(w - 1))
                let (column, across) = (min(Int(u), w - 2), Float(u) - Float(min(Int(u), w - 2)))
                let at = (row * w + column) * 4
                for channel in 0..<3 {
                    let top =
                        Float(picture.bytes[at + channel]) * (1 - across) + Float(picture.bytes[at + 4 + channel])
                        * across
                    let low =
                        Float(picture.bytes[at + w * 4 + channel]) * (1 - across)
                        + Float(picture.bytes[at + w * 4 + 4 + channel]) * across
                    result.bytes[(y * w + x) * 4 + channel] = UInt8((top * (1 - down) + low * down).rounded())
                }
            }
        }
        return result
    }
}

/// The photo in small squares, each one's average in linear light, without its rim and the owner's details.
nonisolated private struct Small {
    static let cell = 5
    let width: Int
    let height: Int
    private(set) var values: [SIMD3<Float>] = []
    private(set) var isSeen: [Bool] = []

    init(_ photo: CardPixels, without hidden: [CGRect]) {
        width = photo.width / Self.cell
        height = photo.height / Self.cell
        for y in 0..<height {
            for x in 0..<width {
                var sum = SIMD3<Float>.zero
                for v in 0..<Self.cell {
                    for u in 0..<Self.cell {
                        sum += photo.linear((y * Self.cell + v) * photo.width + x * Self.cell + u)
                    }
                }
                values.append(sum / Float(Self.cell * Self.cell))
                let box = CGRect(
                    x: CGFloat(x) / CGFloat(width), y: CGFloat(y) / CGFloat(height), width: 1 / CGFloat(width),
                    height: 1 / CGFloat(height))
                isSeen.append(
                    x > 6 && y > 6 && x < width - 7 && y < height - 7 && !hidden.contains { $0.intersects(box) })
            }
        }
    }
}

/// The chip: a plate of one colour, near the place the standard gives it (ISO 7816), with an edge on all four sides.
nonisolated private enum Chip {
    static func find(_ small: Small) -> (place: CGRect, colour: SIMD3<Float>)? {
        let (w, h) = (small.width, small.height)
        // Steps are told in what the eye sees, so one on a dark card counts as much as one on a light card.
        let seen = small.values.map { value in
            SIMD3(value.x.squareRoot(), value.y.squareRoot(), value.z.squareRoot())
        }
        func mean(_ x: Range<Int>, _ y: Range<Int>) -> SIMD3<Float> {
            var sum = SIMD3<Float>.zero
            for v in y { for u in x { sum += seen[v * w + u] } }
            return sum / Float(x.count * y.count)
        }
        func size(_ step: SIMD3<Float>) -> Float { (step * step).sum().squareRoot() }
        var best: (score: Float, x: Range<Int>, y: Range<Int>)?
        for (part, deep) in [(0.105, 0.128), (0.115, 0.14), (0.126, 0.152), (0.135, 0.165)] {
            let (across, down) = (Int((part * Double(w)).rounded()), Int((deep * Double(h)).rounded()))
            for top in Int(0.28 * Double(h))...Int(0.48 * Double(h)) {
                for left in Int(0.05 * Double(w))...Int(0.17 * Double(w)) {
                    let (x, y) = (left..<(left + across), top..<(top + down))
                    guard small.isSeen[y.lowerBound * w + x.lowerBound],
                        small.isSeen[(y.upperBound - 1) * w + x.lowerBound],
                        small.isSeen[(y.upperBound - 1) * w + x.upperBound - 1]
                    else { continue }
                    // Just inside and just outside each side, clear of the round corners.
                    let (innerX, innerY) = ((left + 4)..<(left + across - 4), (top + 4)..<(top + down - 4))
                    let sides = [
                        (mean((left + 1)..<(left + 3), innerY), mean((left - 3)..<(left - 1), innerY)),
                        (
                            mean((left + across - 3)..<(left + across - 1), innerY),
                            mean((left + across + 1)..<(left + across + 3), innerY)
                        ),
                        (mean(innerX, (top + 1)..<(top + 3)), mean(innerX, (top - 3)..<(top - 1))),
                        (
                            mean(innerX, (top + down - 3)..<(top + down - 1)),
                            mean(innerX, (top + down + 1)..<(top + down + 3))
                        ),
                    ]
                    let middle = mean(innerX, innerY)
                    let edge = sides.map { size($0.0 - $0.1) }.min() ?? 0
                    // One plate: all four sides are of its own colour.
                    let uneven = sides.map { size($0.0 - middle) }.max() ?? 1
                    let score = edge - uneven * 0.7
                    if score > best?.score ?? 0.05 { best = (score, x, y) }
                }
            }
        }
        guard let best else { return nil }
        var colour = SIMD3<Float>.zero
        for channel in 0..<3 {
            var values: [Float] = []
            for y in best.y.dropFirst(2).dropLast(2) {
                for x in best.x.dropFirst(2).dropLast(2) { values.append(small.values[y * w + x][channel]) }
            }
            values.sort()
            // Its lines and their shadows are darker than its plate.
            colour[channel] = values[values.count * 6 / 10]
        }
        guard colour.max() > 0.08 else { return nil }
        return (
            CGRect(
                x: CGFloat(best.x.lowerBound) / CGFloat(w), y: CGFloat(best.y.lowerBound) / CGFloat(h),
                width: CGFloat(best.x.count) / CGFloat(w), height: CGFloat(best.y.count) / CGFloat(h)), colour
        )
    }
}

/// The light, and the veil over the card.
nonisolated private struct Lamp {
    private(set) var gain = SIMD3<Float>(1, 1, 1)
    private(set) var veil: Float = 0
    private(set) var hasGoldChip = false

    init(_ photo: CardPixels, small: Small, mark: CGRect?, chip: SIMD3<Float>?) {
        var known: [(seen: SIMD3<Float>, real: SIMD3<Float>)] = []
        if let mark {
            // Mastercard's red, yellow and orange, each from the middle of its part.
            let r = mark.height / 2 * CGFloat(photo.height) / CGFloat(photo.width)
            for (x, half, hex) in [
                (mark.minX + r * 0.7, 0.3, 0xEB001B), (mark.maxX - r * 0.7, 0.3, 0xF79E1B), (mark.midX, 0.12, 0xFF5F00),
            ] {
                let box = CGRect(
                    x: x - r * half, y: mark.midY - mark.height * 0.15, width: r * half * 2, height: mark.height * 0.3)
                if let seen = photo.middle(in: box) { known.append((seen, CardLight.linear(hex))) }
            }
        }
        // How dark it gets: the veil can't be more than that.
        var low = SIMD3<Float>(repeating: 1)
        let seen = small.values.indices.filter { small.isSeen[$0] }.map { small.values[$0] }
        guard seen.count > 200 else { return }
        for channel in 0..<3 { low[channel] = seen.map { $0[channel] }.sorted()[seen.count / 60] }
        defer { hold(seen) }
        let middle = seen.map(CardLight.lightness).sorted()[seen.count / 2]
        // On a light card the darkest part is only ink, which says little.
        let most: Float = middle > 0.35 ? 0.02 : known.isEmpty ? 0.07 : 0.12
        if !known.isEmpty { solve(known, low: low, most: most) }
        guard let chip else { return }
        // Gold or silver is told in the light found so far.
        let own = chip / gain - veil
        hasGoldChip = own.x > own.z * 1.35 || own.y > own.z * 1.35
        known.append((chip, CardLight.linear(hasGoldChip ? 0xDEBA76 : 0xBEBEBE)))
        solve(known, low: low, most: most)
        // A chip alone says less: it may be another gold, or in its own shadow. Three quarters of what it says is done.
        if mark == nil {
            let mean = (gain.x + gain.y + gain.z) / 3
            for channel in 0..<3 {
                gain[channel] = mean * Float(pow(Double(min(max(gain[channel] / mean, 0.6), 1.6)), 0.75))
            }
        }
    }

    /// Nothing printed is lighter than white paper. A chip in its own shadow would have the card burn out.
    private mutating func hold(_ seen: [SIMD3<Float>]) {
        let light = seen.map { CardLight.lightness($0 / gain - veil) }.sorted()[seen.count * 9 / 10]
        if light > 0.88 { gain *= light / 0.88 }
    }

    /// The gain of each channel and the veil that fit best, by trying each veil in turn.
    private mutating func solve(
        _ known: [(seen: SIMD3<Float>, real: SIMD3<Float>)], low: SIMD3<Float>, most: Float
    ) {
        var best = Float.infinity
        for step in 0...24 {
            let veil = most * Float(step) / 24
            var gain = SIMD3<Float>.zero
            var off: Float = 0
            for channel in 0..<3 {
                var top: Float = 0
                var bottom: Float = 0
                for one in known {
                    let real = one.real[channel] + veil
                    top += one.seen[channel] * real
                    bottom += real * real
                }
                gain[channel] = min(max(top / max(bottom, 1e-6), 0.15), 2.5)
                for one in known {
                    let miss = (one.seen[channel] - gain[channel] * (one.real[channel] + veil)) / gain[channel]
                    off += miss * miss
                }
            }
            let floor = (low / gain).min()
            // Nothing is darker than the veil, and a dark card is likely to have some near-black on it.
            let over = max(veil - floor, 0)
            off += over * over * 400 + (floor - veil) * (floor - veil) * 2
            if off < best {
                best = off
                self.gain = gain
                self.veil = veil
            }
        }
    }

    func own(_ seen: SIMD3<Float>) -> SIMD3<Float> {
        let colour = (seen / gain - veil).clamped(lowerBound: .zero, upperBound: SIMD3(repeating: 1))
        // Nearly black with a tint is black: what is left of the veil shows there first.
        let light = CardLight.lightness(colour)
        guard light < 0.06 else { return colour }
        let grey = SIMD3<Float>(repeating: light)
        return grey + (colour - grey) * (light / 0.06).squareRoot()
    }

    /// `setsGold` is off for the picture that letters are cut from: gold set pixel by pixel makes their soft edges bolder.
    func lit(_ picture: CardPixels, glow: Glow?, setsGold: Bool = true) -> CardPixels {
        var result = picture
        let (w, h) = (picture.width, picture.height)
        for y in 0..<h {
            for x in 0..<w {
                let at = y * w + x
                var colour = own(picture.linear(at))
                if let glow {
                    colour = colour - glow.over(Float(x) / Float(w), Float(y) / Float(h))
                    colour = colour.clamped(lowerBound: .zero, upperBound: SIMD3(repeating: 1))
                }
                var value = SIMD3<Float>(
                    CardLight.fromLinear[Int(colour.x * 4096)], CardLight.fromLinear[Int(colour.y * 4096)],
                    CardLight.fromLinear[Int(colour.z * 4096)])
                if setsGold, glow != nil, hasGoldChip { value = Foil.set(value) }
                for channel in 0..<3 { result.bytes[at * 4 + channel] = UInt8((value[channel] * 255).rounded()) }
            }
        }
        return result
    }
}

/// The light lying on a dark card without a colour of its own, which shows there and is the same over all that is printed
/// on it: a window's blue on one side, a lamp on the other. Other cards have none that can be told from their design.
nonisolated private struct Glow {
    private static let count = 8
    private var terms: [SIMD3<Float>]
    private var base = SIMD3<Float>.zero
    private var least = SIMD3<Float>.zero
    private var most = SIMD3<Float>.zero

    init?(_ small: Small, light: Lamp) {
        let (w, h) = (small.width, small.height)
        var dark: [(at: SIMD2<Float>, value: SIMD3<Float>)] = []
        var seen = 0
        for y in 0..<h {
            for x in 0..<w where small.isSeen[y * w + x] {
                seen += 1
                let value = light.own(small.values[y * w + x])
                if CardLight.lightness(value) < 0.13, value.max() - value.min() < 0.09 {
                    dark.append((SIMD2(Float(x) / Float(w), Float(y) / Float(h)), value))
                }
            }
        }
        guard dark.count * 100 > seen * 40 else { return nil }
        terms = Self.fit(dark)
        // Letters and edges that got in are left out the second time.
        for _ in 0..<2 {
            let kept = dark.filter { point in
                let step = point.value - Self.value(terms, point.at)
                return abs(step.x) + abs(step.y) + abs(step.z) < 0.05
            }
            guard kept.count * 2 > dark.count else { return nil }
            dark = kept
            terms = Self.fit(dark)
        }
        for channel in 0..<3 {
            let values = dark.map { $0.value[channel] }.sorted()
            least[channel] = values[values.count / 50]
            most[channel] = values[values.count - 1 - values.count / 50]
            base[channel] = values[values.count / 8]
        }
        // The card's own dark: nearly grey.
        base = base * 0.35 + SIMD3<Float>(1.08, 1, 0.92) * ((base.x + base.y + base.z) / 3 * 0.65)
    }

    func over(_ x: Float, _ y: Float) -> SIMD3<Float> {
        Self.value(terms, SIMD2(x, y)).clamped(lowerBound: least, upperBound: most) - base
    }

    private static func powers(_ at: SIMD2<Float>) -> [Float] {
        let (x, y) = (at.x * 2 - 1, at.y * 2 - 1)
        return [1, x, y, x * x, x * y, y * y, x * x * x, y * y * y]
    }

    private static func value(_ terms: [SIMD3<Float>], _ at: SIMD2<Float>) -> SIMD3<Float> {
        let (x, y) = (at.x * 2 - 1, at.y * 2 - 1)
        var sum = terms[0]
        sum += terms[1] * x
        sum += terms[2] * y
        sum += terms[3] * (x * x)
        sum += terms[4] * (x * y)
        sum += terms[5] * (y * y)
        sum += terms[6] * (x * x * x)
        sum += terms[7] * (y * y * y)
        return sum
    }

    /// Least squares, by Gauss.
    private static func fit(_ points: [(at: SIMD2<Float>, value: SIMD3<Float>)]) -> [SIMD3<Float>] {
        var a = [[Double]](repeating: Array(repeating: 0, count: count), count: count)
        var b = [SIMD3<Double>](repeating: .zero, count: count)
        for point in points {
            let row = powers(point.at).map(Double.init)
            for i in 0..<count {
                b[i] += SIMD3<Double>(point.value) * row[i]
                for j in 0..<count { a[i][j] += row[i] * row[j] }
            }
        }
        for i in 1..<count { a[i][i] += Double(points.count) * 0.001 }
        for i in 0..<count {
            for row in (i + 1)..<max(count, i + 1) {
                let part = a[row][i] / a[i][i]
                for j in i..<count { a[row][j] -= a[i][j] * part }
                b[row] -= b[i] * part
            }
        }
        for i in (0..<count).reversed() {
            for j in (i + 1)..<max(count, i + 1) { b[i] -= b[j] * a[i][j] }
            b[i] /= a[i][i]
        }
        return b.map { SIMD3<Float>($0) }
    }
}

/// Gold foil on a dark card mirrors the room more than it shows itself, and comes out pink, tan or olive. A card with a
/// gold chip has its dull warm parts set back to gold, each as light as it was.
nonisolated enum Foil {
    static func set(_ value: SIMD3<Float>) -> SIMD3<Float> {
        let (most, least) = (value.max(), value.min())
        let range = most - least
        guard most > 0.32, range > 0.01 else { return value }
        let strength = range / most
        let hue: Float =
            most == value.x
            ? (value.y - value.z) / range * 60
            : most == value.y ? 120 + (value.z - value.x) / range * 60 : 240 + (value.x - value.y) / range * 60
        guard hue > -20, hue < 62 else { return value }
        func ramp(_ from: Float, _ to: Float) -> Float { min(max((strength - from) / (to - from), 0), 1) }
        let part = ramp(0.06, 0.11) * (1 - ramp(0.52, 0.62)) * min((most - 0.32) / 0.12, 1)
        guard part > 0 else { return value }
        // Hue 41, at least 0.56 strong.
        let strong = max(strength, 0.56)
        let gold = SIMD3<Float>(most, most * (1 - strong * (1 - 41.0 / 60)), most * (1 - strong))
        return value + (gold - value) * part
    }
}

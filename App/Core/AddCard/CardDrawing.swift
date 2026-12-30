import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// Draws a card from the photo of its front, as kaasu's other cards are drawn: clean colours, sharp edges and the bank's
/// own lettering, with none of the photo's glare, grain or table.
///
/// Nothing of the photo is kept as it is. The card's large shapes are found and filled again with their own colours. Of
/// everything else only two things are drawn: the words that the reader says are the bank's, as flat shapes in one ink,
/// and the marks every card has (the chip, the contactless sign, Mastercard's circles), from kaasu's own drawings. So a
/// number or a name can only be left out, never left in.
nonisolated enum CardDrawing {
    /// What to draw from. Places are in parts of the picture's width and height.
    struct Scan: Sendable {
        var photo: CardPixels
        /// The same picture, larger, for the edges of the letters.
        var fine: CardPixels
        /// The bank's words.
        var words: [CGRect]
        /// The bank's name, which often has its logo beside it.
        var bank: CGRect?
        /// The owner's own details, which nothing is drawn from.
        var secrets: [CGRect]
        /// A place the number may be in, unread. Only a pattern could show it, so there is none there.
        var unsure: CGRect?
    }

    struct Drawn: Sendable {
        var face: CardPixels
        /// Words whose letters couldn't be told from what is behind them. They are set in type instead.
        var missing: [CGRect]
        /// The chip, the contactless sign and Mastercard's circles.
        var marks: [CGRect]
    }

    /// `hasPattern` is whether a fine pattern over the whole card is drawn too. It is the one thing taken from the photo
    /// without knowing what it is, so it is left out if anything private can be read on the result.
    static func draw(_ scan: Scan, hasPattern: Bool = true) -> Drawn {
        var missing: [CGRect] = []
        let mark = Mastercard.find(in: scan.photo)
        let white = Light(scan.photo)
        let small = Canvas(scan.photo, light: white, halved: true)
        let sheet = Sheet(small, scan: scan, mark: mark)
        var face = sheet.painted()
        let print = hasPattern ? sheet.pattern(scan: scan, light: white, mark: mark, on: &face) : .plain
        for word in scan.words {
            let isBank = word == scan.bank
            let isDrawn = sheet.letter(
                word, reaches: isBank, isOnPicture: print == .picture, scan: scan, light: white, mark: mark, on: &face)
            if !isDrawn { missing.append(word) }
        }
        let marks = sheet.marks(small, avoiding: scan.words + scan.secrets, mark: mark)
        if let chip = marks.chip { Stamp.chip(chip, isGold: white.hasGoldChip, on: &face) }
        // On a pattern the sign is already there, as part of it.
        if let waves = marks.waves, print == .plain {
            Stamp.waves(waves.box, ink: sheet.tone.set(waves.ink), isTurned: waves.isTurned, on: &face)
        }
        if let mark { Stamp.mastercard(mark, on: &face) }
        Stamp.finish(&face)
        return Drawn(
            face: face.pixels, missing: missing, marks: [marks.chip, marks.waves?.box, mark].compactMap(\.self))
    }
}

/// The light the photo was taken in, from the one thing whose colour is known: a card's chip is gold or silver.
nonisolated private struct Light {
    var gain = SIMD3<Float>(1, 1, 1)
    var hasGoldChip = false

    init(_ photo: CardPixels) {
        // The chip is what differs most from the card just above it.
        func average(_ part: CGRect) -> SIMD3<Float> {
            let colour = photo.average(in: part)
            return SIMD3(Float(colour.x), Float(colour.y), Float(colour.z))
        }
        let above = average(CGRect(x: 0.08, y: 0.22, width: 0.2, height: 0.06))
        var parts: [(colour: SIMD3<Float>, step: Float)] = []
        for row in 0..<9 {
            for column in 0..<12 {
                let colour = average(
                    CGRect(x: 0.06 + Double(column) * 0.018, y: 0.35 + Double(row) * 0.018, width: 0.018, height: 0.018)
                )
                let step = colour - above
                parts.append((colour, (step * step).sum()))
            }
        }
        parts.sort { $0.step > $1.step }
        let chip = parts.prefix(24)
        let seen = chip.reduce(SIMD3<Float>.zero) { $0 + $1.colour } / Float(chip.count)
        guard chip[0].step > 0.02 else { return }
        // A chip is one colour. Anything else there is the card's own picture.
        let uneven = chip.reduce(Float(0)) { sum, part in
            let step = part.colour - seen
            return sum + (step * step).sum()
        }
        guard uneven / Float(chip.count) < 0.02 else {
            let middle = average(CGRect(x: 0.13, y: 0.38, width: 0.1, height: 0.1))
            hasGoldChip = middle.x > middle.z * 1.15
            return
        }
        guard seen.min() > 0.05, seen.max() > 0.3 else { return }
        let isWarm = seen.x > seen.z * 1.04 || seen.y > seen.z * 1.12
        hasGoldChip = isWarm
        let known = isWarm ? SIMD3<Float>(222, 186, 118) / 255 : SIMD3<Float>(repeating: 0.75)
        let wanted: SIMD3<Float> = known * (seen.sum() / known.sum()) / seen
        // Chips differ a little. Only a cast that shows is put right.
        guard wanted.max() / wanted.min() > 1.4 else { return }
        // Only so far: a chip under a coloured lamp says less than one in daylight.
        let low = SIMD3<Float>(repeating: 0.6)
        gain = (wanted / wanted.max()).clamped(lowerBound: low, upperBound: SIMD3<Float>(repeating: 1))
    }
}

/// The step from a photo's tones to a drawing's. A photo of a glossy card has a haze over it, which is taken off, and its
/// colours are a little dull.
nonisolated private struct Tone {
    let haze: Float

    init(_ canvas: Canvas) {
        var lights: [Float] = []
        for y in stride(from: canvas.height / 12, to: canvas.height * 11 / 12, by: 4) {
            for x in stride(from: canvas.width / 14, to: canvas.width * 13 / 14, by: 4) {
                lights.append(Shape.lightness(canvas.values[y * canvas.width + x]))
            }
        }
        lights.sort()
        // On a light card the darkest part is ink, and only a true black says how much haze there is.
        let isLight = lights[lights.count / 2] > 0.5
        haze = min(lights[isLight ? lights.count / 200 : lights.count / 25], 0.3) * (isLight ? 0.3 : 0.32)
    }

    func set(_ colour: SIMD3<Float>) -> SIMD3<Float> {
        let none = SIMD3<Float>(repeating: 0)
        let all = SIMD3<Float>(repeating: 1)
        let low = colour.clamped(lowerBound: none, upperBound: all)
        let light = Shape.lightness(low)
        guard light > 0.001 else { return none }
        let deep = max(light - haze, light * 0.25) / (1 - haze)
        let grey = SIMD3<Float>(repeating: deep)
        let coloured = grey + (low * (deep / light) - grey) * 1.12
        return coloured.clamped(lowerBound: none, upperBound: all)
    }
}

/// A picture in decimals, 0 to 1.
nonisolated private struct Canvas {
    let width: Int
    let height: Int
    var values: [SIMD3<Float>]

    init(width: Int, height: Int, values: [SIMD3<Float>]) {
        self.width = width
        self.height = height
        self.values = values
    }

    init(_ picture: CardPixels, light: Light, halved: Bool) {
        let step = halved ? 2 : 1
        width = picture.width / step
        height = picture.height / step
        values = Array(repeating: .zero, count: width * height)
        let share = 1 / Float(step * step * 255)
        for y in 0..<height {
            for x in 0..<width {
                var sum = SIMD3<Float>.zero
                for v in 0..<step {
                    for u in 0..<step {
                        let at = ((y * step + v) * picture.width + x * step + u) * 4
                        sum += SIMD3(
                            Float(picture.bytes[at]), Float(picture.bytes[at + 1]), Float(picture.bytes[at + 2]))
                    }
                }
                values[y * width + x] = sum * share * light.gain
            }
        }
    }

    var pixels: CardPixels {
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        for index in values.indices {
            let value = (values[index] * 255).rounded(.toNearestOrAwayFromZero)
            for channel in 0..<3 { bytes[index * 4 + channel] = UInt8(min(max(value[channel], 0), 255)) }
        }
        return CardPixels(width: width, height: height, bytes: bytes) ?? CardPixels.blank
    }

    /// Grain and scratches go, edges stay: each pixel takes the middle value of the 25 round it.
    func settled() -> Canvas {
        var result = self
        var near = [Float](repeating: 0, count: 25)
        for y in 0..<height {
            for x in 0..<width {
                for channel in 0..<3 {
                    var count = 0
                    for v in max(0, y - 2)...min(height - 1, y + 2) {
                        for u in max(0, x - 2)...min(width - 1, x + 2) {
                            let value = values[v * width + u][channel]
                            var place = count
                            while place > 0, near[place - 1] > value {
                                near[place] = near[place - 1]
                                place -= 1
                            }
                            near[place] = value
                            count += 1
                        }
                    }
                    result.values[y * width + x][channel] = near[count / 2]
                }
            }
        }
        return result
    }

    func blurred(_ radius: Int) -> Canvas {
        var result = self
        for isDown in [false, true] {
            let from = result.values
            for y in 0..<height {
                for x in 0..<width {
                    var sum = SIMD3<Float>.zero
                    for step in -radius...radius {
                        let u = isDown ? x : min(max(x + step, 0), width - 1)
                        let v = isDown ? min(max(y + step, 0), height - 1) : y
                        sum += from[v * width + u]
                    }
                    result.values[y * width + x] = sum / Float(radius * 2 + 1)
                }
            }
        }
        return result
    }
}

nonisolated extension CardPixels {
    fileprivate static var blank: CardPixels { CardPixels(size: faceWidth, faceHeight) }

    fileprivate init(size width: Int, _ height: Int) {
        self.width = width
        self.height = height
        bytes = Array(repeating: 255, count: width * height * 4)
    }
}

/// One of the card's large shapes, and its colour at each place. Most are one hue in a light that changes slowly across
/// them, and are drawn so, which leaves the photo's glare out. One whose hue changes too is drawn as it changes.
nonisolated private struct Shape {
    /// The powers of x and y in the fits: a slope, a soft bend, and a surface that can curve more than once.
    private static let slope = 3
    private static let bend = 6
    private static let curve = 15

    private var light: [Float] = []
    private var hue = SIMD3<Float>(repeating: 1)
    private var range: ClosedRange<Float> = 0...1
    /// The photo's own colour, to tell what is printed on top.
    private var seen: [SIMD3<Float>] = []
    /// What is drawn when one hue isn't enough, and how light and dark each colour gets in the photo.
    private var drawn: [SIMD3<Float>]?
    private var least = SIMD3<Float>(repeating: 0)
    private var most = SIMD3<Float>(repeating: 1)

    /// By least squares over the shape's own pixels.
    init(_ canvas: Canvas, _ places: [Int]) {
        var points: [(at: SIMD2<Float>, value: SIMD3<Float>)] = []
        for place in stride(from: 0, to: places.count, by: max(1, places.count / 4000)) {
            let index = places[place]
            points.append((Self.at(index % canvas.width, index / canvas.width, canvas), canvas.values[index]))
        }
        guard !points.isEmpty else { return }
        // A small shape says too little to bend.
        let isLarge = places.count > canvas.values.count / 12
        seen = Self.fit(points, isLarge ? Self.curve : Self.slope)
        let mean = points.reduce(SIMD3<Float>.zero) { $0 + $1.value } / Float(points.count)
        hue = mean / max(Self.lightness(mean), 0.01)
        light = Self.fit(points, Self.slope).map(Self.lightness)
        var lights = points.map { Self.lightness($0.value) }
        lights.sort()
        range = lights[lights.count / 12]...lights[lights.count - 1 - lights.count / 12]
        func off(_ colour: (SIMD2<Float>) -> SIMD3<Float>) -> Float {
            points.reduce(Float(0)) { sum, point in
                let step = point.value - colour(point.at)
                return sum + (step * step).sum()
            } / Float(points.count)
        }
        let isOneHue = !isLarge || off(flat) < 0.0025
        guard !isOneHue else { return }
        // The gentlest surface that will do: one that bends more runs wild where words and the rim hide the card.
        let soft = Self.fit(points, Self.bend)
        let softOff = off { Self.value(soft, $0) }
        drawn = softOff < max(0.004, off { Self.value(seen, $0) } * 1.8) ? soft : seen
        for channel in 0..<3 {
            let values = points.map { $0.value[channel] }.sorted()
            least[channel] = values[values.count / 33]
            most[channel] = values[values.count - 1 - values.count / 33]
        }
    }

    static func lightness(_ value: SIMD3<Float>) -> Float { 0.299 * value.x + 0.587 * value.y + 0.114 * value.z }

    /// -1 to 1 across the card, and never quite on its rim, where a curve would run wild.
    static func at(_ x: Int, _ y: Int, _ canvas: Canvas) -> SIMD2<Float> {
        at(x, y, canvas.width, canvas.height)
    }

    static func at(_ x: Int, _ y: Int, _ width: Int, _ height: Int) -> SIMD2<Float> {
        let place = SIMD2(Float(x) / Float(width) * 2 - 1, Float(y) / Float(height) * 2 - 1)
        return place.clamped(lowerBound: SIMD2(-0.96, -0.94), upperBound: SIMD2(0.96, 0.94))
    }

    func seen(at place: SIMD2<Float>) -> SIMD3<Float> { Self.value(seen, place) }

    func painted(at place: SIMD2<Float>) -> SIMD3<Float> {
        guard let drawn else { return flat(at: place) }
        return Self.value(drawn, place).clamped(lowerBound: least, upperBound: most)
    }

    private static func value(_ terms: [SIMD3<Float>], _ place: SIMD2<Float>) -> SIMD3<Float> {
        var sum = SIMD3<Float>.zero
        powers(place, terms.count) { sum += terms[$0] * $1 }
        return sum
    }

    private func flat(at place: SIMD2<Float>) -> SIMD3<Float> {
        guard light.count == Self.slope else { return hue }
        let bright = light[0] + light[1] * place.x + light[2] * place.y
        return hue * min(max(bright, range.lowerBound), range.upperBound)
    }

    private static func powers(_ place: SIMD2<Float>, _ count: Int, _ use: (Int, Float) -> Void) {
        var index = 0
        var degree = 0
        while index < count {
            for down in 0...degree where index < count {
                var value: Float = 1
                for _ in 0..<(degree - down) { value *= place.x }
                for _ in 0..<down { value *= place.y }
                use(index, value)
                index += 1
            }
            degree += 1
        }
    }

    private static func fit(_ points: [(at: SIMD2<Float>, value: SIMD3<Float>)], _ count: Int) -> [SIMD3<Float>] {
        var a = [Double](repeating: 0, count: count * count)
        var b = [SIMD3<Double>](repeating: .zero, count: count)
        var terms = [Double](repeating: 0, count: count)
        for point in points {
            powers(point.at, count) { terms[$0] = Double($1) }
            let value = SIMD3<Double>(point.value)
            for i in 0..<count {
                b[i] += value * terms[i]
                for j in 0..<count { a[i * count + j] += terms[i] * terms[j] }
            }
        }
        // A little weight against wild bends where the shape has no pixels.
        for i in 1..<count { a[i * count + i] += Double(points.count) * 0.0006 }
        a[0] += 1e-9
        // Gauss: each row in turn is taken out of the ones after it.
        for i in 0..<count {
            for row in (i + 1)..<max(count, i + 1) {
                let part = a[row * count + i] / a[i * count + i]
                for j in i..<count { a[row * count + j] -= a[i * count + j] * part }
                b[row] -= b[i] * part
            }
        }
        for i in (0..<count).reversed() {
            for j in (i + 1)..<max(count, i + 1) { b[i] -= b[j] * a[i * count + j] }
            b[i] /= a[i * count + i]
        }
        return b.map { SIMD3<Float>($0) }
    }
}

/// The card laid out in its large shapes.
nonisolated private struct Sheet {
    /// Half the face's size, settled.
    let canvas: Canvas
    let shapes: [Shape]
    let tone: Tone
    /// Which shape each pixel of the finished face is in.
    let plan: [UInt8]
    /// The face's size.
    let width: Int
    let height: Int

    init(_ small: Canvas, scan: CardDrawing.Scan, mark: CGRect?) {
        canvas = small.settled()
        tone = Tone(canvas)
        width = small.width * 2
        height = small.height * 2
        let (w, h) = (small.width, small.height)

        // What isn't the card's own colour: the rim, with the table and the round corners, and everything on top.
        var isHidden = [Bool](repeating: false, count: w * h)
        func hide(_ box: CGRect, _ more: CGFloat) {
            let box = box.insetBy(dx: -more, dy: -more * 1.4)
            for y in max(0, Int(box.minY * CGFloat(h)))..<max(1, min(h, Int(box.maxY * CGFloat(h)) + 1)) {
                for x in max(0, Int(box.minX * CGFloat(w)))..<max(1, min(w, Int(box.maxX * CGFloat(w)) + 1)) {
                    isHidden[y * w + x] = true
                }
            }
        }
        for box in scan.words + scan.secrets { hide(box, 0.01) }
        hide(Marks.chip, 0.005)
        if let mark { hide(mark, 0.012) }
        let rim = 11
        let corner = 26
        for y in 0..<h {
            for x in 0..<w {
                let dx = max(corner - x, x - (w - 1 - corner), 0)
                let dy = max(corner - y, y - (h - 1 - corner), 0)
                let isRim = min(x, y, w - 1 - x, h - 1 - y) < rim
                if isRim || (dx > 0 && dy > 0 && dx * dx + dy * dy > (corner - rim) * (corner - rim)) {
                    isHidden[y * w + x] = true
                }
            }
        }

        // Shapes are where colour changes slowly. An edge is where it doesn't.
        let soft = canvas.blurred(1)
        var isFlat = [Bool](repeating: false, count: w * h)
        for y in 1..<(h - 1) {
            for x in 1..<(w - 1) where !isHidden[y * w + x] {
                let at = y * w + x
                let across = soft.values[at + 1] - soft.values[at - 1]
                let down = soft.values[at + w] - soft.values[at - w]
                isFlat[at] = (across * across).sum() + (down * down).sum() < 0.0011
            }
        }
        var found = Self.patches(isFlat, width: w).filter { $0.count > w * h / 110 }
        found.sort { $0.count > $1.count }
        found = Array(found.prefix(10))
        if found.isEmpty { found = [Array(0..<(w * h)).filter { !isHidden[$0] }] }
        let settled = canvas
        var shapes = found.map { Shape(settled, $0) }

        // Two patches with the same colour where they meet are one shape that something was printed across.
        var owner = Array(found.indices)
        for one in found.indices {
            for other in found.indices where other > one && owner[other] == other {
                let middle = Self.middle(found[other], width: w)
                let place = Shape.at(middle.0, middle.1, settled)
                let step = shapes[owner[one]].seen(at: place) - shapes[other].seen(at: place)
                if (step * step).sum() < 0.006 { owner[other] = owner[one] }
            }
        }
        var labels = [Int](repeating: -1, count: w * h)
        for (index, patch) in found.enumerated() { for at in patch { labels[at] = owner[index] } }
        // A piece of a shape that is cut off by a word, or by the rim, is small, and is known by its colour.
        var isFree = isFlat
        for at in labels.indices where labels[at] >= 0 { isFree[at] = false }
        for patch in Self.patches(isFree, width: w) where patch.count > 40 {
            let middle = Self.middle(patch, width: w)
            let place = Shape.at(middle.0, middle.1, settled)
            let colour = patch.reduce(SIMD3<Float>.zero) { $0 + settled.values[$1] } / Float(patch.count)
            func cost(_ label: Int) -> Float {
                let step = shapes[label].painted(at: place) - colour
                return (step * step).sum()
            }
            guard let best = Set(owner).min(by: { (cost($0), $0) < (cost($1), $1) }), cost(best) < 0.012 else {
                continue
            }
            for at in patch { labels[at] = best }
        }
        for one in Set(owner) where owner.count(where: { $0 == one }) > 1 {
            shapes[one] = Shape(settled, labels.indices.filter { labels[$0] == one })
        }

        // The pixels between shapes go to the nearest one of their colour. Under what is hidden nothing is known.
        labels = Self.spread(labels, isHidden: isHidden, canvas: settled, shapes: shapes)
        self.shapes = shapes
        plan = Outline(labels, width: w, height: h).filled()
    }

    private static func middle(_ patch: [Int], width: Int) -> (Int, Int) {
        var x = 0
        var y = 0
        for at in patch {
            x += at % width
            y += at / width
        }
        return (x / patch.count, y / patch.count)
    }

    /// The connected patches of a mask.
    static func patches(_ mask: [Bool], width: Int) -> [[Int]] {
        var left = mask
        var patches: [[Int]] = []
        for start in mask.indices where left[start] {
            var patch = [start]
            left[start] = false
            var next = 0
            while next < patch.count {
                let at = patch[next]
                next += 1
                let x = at % width
                if x > 0, left[at - 1] {
                    left[at - 1] = false
                    patch.append(at - 1)
                }
                if x < width - 1, left[at + 1] {
                    left[at + 1] = false
                    patch.append(at + 1)
                }
                if at >= width, left[at - width] {
                    left[at - width] = false
                    patch.append(at - width)
                }
                if at + width < left.count, left[at + width] {
                    left[at + width] = false
                    patch.append(at + width)
                }
            }
            patches.append(patch)
        }
        return patches
    }

    /// Each unknown pixel in sight joins a shape beside it, the best match first come.
    private static func spread(_ labels: [Int], isHidden: [Bool], canvas: Canvas, shapes: [Shape]) -> [Int] {
        let w = canvas.width
        var labels = labels
        var edge = labels.indices.filter { labels[$0] >= 0 }
        while !edge.isEmpty {
            var claims: [Int: (label: Int, cost: Float)] = [:]
            for at in edge {
                let x = at % w
                for (next, isIn) in [
                    (at - 1, x > 0), (at + 1, x < w - 1), (at - w, at >= w), (at + w, at + w < labels.count),
                ] where isIn && labels[next] < 0 && !isHidden[next] {
                    let place = Shape.at(next % w, next / w, canvas)
                    let step = shapes[labels[at]].seen(at: place) - canvas.values[next]
                    let cost = (step * step).sum()
                    if cost < claims[next]?.cost ?? .infinity { claims[next] = (labels[at], cost) }
                }
            }
            for (at, claim) in claims { labels[at] = claim.label }
            edge = Array(claims.keys)
        }
        // Then once more, by colour alone, next to an edge: both sides reached it at the same time.
        let before = labels
        for at in labels.indices where before[at] >= 0 {
            let x = at % w
            let y = at / w
            guard x > 3, x < w - 4, y > 3, y < labels.count / w - 4 else { continue }
            var near: Set<Int> = [before[at]]
            for step in [-3, 3, -3 * w, 3 * w] where before[at + step] >= 0 { near.insert(before[at + step]) }
            guard near.count > 1 else { continue }
            let place = Shape.at(x, y, canvas)
            func cost(_ label: Int) -> Float {
                let step = shapes[label].seen(at: place) - canvas.values[at]
                return (step * step).sum()
            }
            labels[at] = near.min { cost($0) < cost($1) } ?? before[at]
        }
        return labels
    }

    /// The shapes in their colours, with soft edges a pixel wide.
    func painted() -> Canvas {
        var face = Canvas(width: width, height: height, values: Array(repeating: .zero, count: width * height))
        for y in 0..<height {
            for x in 0..<width {
                let place = Shape.at(x, y, width, height)
                var sum = SIMD3<Float>.zero
                // `plan` is twice the face's size each way.
                for at in [0, 1, width * 2, width * 2 + 1] {
                    sum += tone.set(shapes[Int(plan[(y * 2) * width * 2 + x * 2 + at])].painted(at: place))
                }
                face.values[y * width + x] = sum / 4
            }
        }
        return face
    }

    /// The photo's own colour behind what is printed at a place on the face.
    func behind(_ x: Int, _ y: Int) -> SIMD3<Float> {
        let place = Shape.at(x, y, width, height)
        return shapes[Int(plan[(y * 2) * width * 2 + x * 2])].seen(at: place)
    }

    /// One of the bank's words, cut out of the photo as a flat shape and laid on the face in its own ink.
    func letter(
        _ word: CGRect, reaches: Bool, isOnPicture: Bool, scan: CardDrawing.Scan, light: Light, mark: CGRect?,
        on face: inout Canvas
    ) -> Bool {
        let high = word.height * CGFloat(height) / CGFloat(width)
        var box = word.insetBy(dx: -high * 0.6, dy: -word.height * 0.22)
        if high > word.width {
            // A card held upright: its words run up or down, and the logo may be at either end.
            let size = word.width * CGFloat(width) / CGFloat(height)
            box = word.insetBy(dx: -word.width * (reaches ? 0.75 : 0.22), dy: -size * (reaches ? 3.2 : 0.6))
        } else if reaches {
            // A bank's logo stands before its name, and a frame round them both.
            box = word.insetBy(dx: -high * 0.8, dy: -word.height * 0.75)
            box.origin.x -= high * 2.4
            box.size.width += high * 2.4
        }
        box = box.intersection(CGRect(x: 0.024, y: 0.038, width: 0.952, height: 0.924))
        guard !box.isNull, let area = face.pixels(in: box) else { return false }
        let others = scan.secrets.map { $0.insetBy(dx: -0.004, dy: -0.006) } + [Marks.chip] + (mark.map { [$0] } ?? [])
        let fine = scan.fine
        let scale = fine.width / width
        let across = area.x.count * scale
        let down = area.y.count * scale

        // How far each pixel is from what is behind it.
        var steps = [SIMD3<Float>](repeating: .zero, count: across * down)
        var sizes: [Float] = []
        for y in 0..<down {
            for x in 0..<across {
                let u = area.x.lowerBound * scale + x
                let v = area.y.lowerBound * scale + y
                let spot = CGPoint(x: CGFloat(u) / CGFloat(fine.width), y: CGFloat(v) / CGFloat(fine.height))
                if others.contains(where: { $0.contains(spot) }) { continue }
                let at = (v * fine.width + u) * 4
                let raw = SIMD3<Float>(Float(fine.bytes[at]), Float(fine.bytes[at + 1]), Float(fine.bytes[at + 2]))
                let value: SIMD3<Float> = raw / 255 * light.gain
                let step: SIMD3<Float> = value - behind(u / scale, v / scale)
                steps[y * across + x] = step
                sizes.append((step * step).sum())
            }
        }
        guard sizes.count > 20 else { return false }
        if isOnPicture {
            return printed(area: area, scan: scan, light: light, on: &face)
        }
        sizes.sort()
        // The ink is what the strongest marks are made of. Too faint to be sure of is not drawn.
        let strong = sizes[sizes.count * 95 / 100]
        guard strong > 0.004 else { return false }
        var ink = SIMD3<Float>.zero
        var count: Float = 0
        for step in steps where (step * step).sum() > strong * 0.7 {
            ink += step
            count += 1
        }
        guard count > 0 else { return false }
        ink /= count
        let length = (ink * ink).sum()
        guard length > 0.003 else { return false }
        let amounts: [Float] = steps.map { step in (step * ink).sum() / length }
        let cover = Self.smooth(amounts, across: across, radius: scale)
        for y in area.y {
            for x in area.x {
                var part: Float = 0
                for v in 0..<scale {
                    for u in 0..<scale {
                        let at =
                            ((y - area.y.lowerBound) * scale + v) * across + (x - area.x.lowerBound) * scale + u
                        let edge: Float = (cover[at] - 0.48) * 3.2 + 0.5
                        part += min(max(edge, 0), 1)
                    }
                }
                part /= Float(scale * scale)
                guard part > 0 else { continue }
                let ground = behind(x, y)
                // Taking the haze off coloured ink on a light card would leave it almost black.
                let colour: SIMD3<Float> =
                    Shape.lightness(ground) > 0.5
                    ? (ground + ink * 1.04).clamped(lowerBound: .zero, upperBound: .one) : tone.set(ground + ink * 1.12)
                let at = y * width + x
                face.values[at] = face.values[at] * (1 - part) + colour * part
            }
        }
        return true
    }

    /// A word on a picture. What is behind it isn't known, so its ink is looked for instead: white, or nearly black.
    private func printed(
        area: (x: Range<Int>, y: Range<Int>), scan: CardDrawing.Scan, light: Light, on face: inout Canvas
    ) -> Bool {
        let fine = scan.fine
        let scale = fine.width / width
        func value(_ u: Int, _ v: Int) -> SIMD3<Float> {
            let at = (v * fine.width + u) * 4
            return SIMD3<Float>(Float(fine.bytes[at]), Float(fine.bytes[at + 1]), Float(fine.bytes[at + 2])) / 255
                * light.gain
        }
        let across = area.x.count * scale
        let down = area.y.count * scale
        func cover(_ ink: Float) -> [Float] {
            var amounts = [Float](repeating: 0, count: across * down)
            for y in 0..<down {
                for x in 0..<across {
                    let step = value(area.x.lowerBound * scale + x, area.y.lowerBound * scale + y) - ink
                    amounts[y * across + x] = min(max(1.3 - (step * step).sum().squareRoot() * 3.2, 0), 1)
                }
            }
            return Self.smooth(amounts, across: across, radius: scale)
        }
        // Letters fill between a tenth and a half of their box. More than that is the picture.
        let covers = [Float(0.98), 0.06].map { (ink: $0, cover: cover($0)) }
        let known = covers.filter { choice in
            let share = Float(choice.cover.count { $0 > 0.5 }) / Float(choice.cover.count)
            guard share > 0.06, share < 0.5 else { return false }
            // Letters stand clear of their box's edge. The picture runs over it.
            let rim = choice.cover.indices.filter { $0 < across || $0 >= across * (down - 1) || $0 % across == 0 }
            return rim.count { choice.cover[$0] > 0.5 } * 50 < rim.count
        }
        guard let best = known.first else { return false }
        for y in area.y {
            for x in area.x {
                var part: Float = 0
                for v in 0..<scale {
                    for u in 0..<scale {
                        let at = ((y - area.y.lowerBound) * scale + v) * across + (x - area.x.lowerBound) * scale + u
                        part += min(max((best.cover[at] - 0.48) * 3.2 + 0.5, 0), 1)
                    }
                }
                part /= Float(scale * scale)
                let at = y * width + x
                face.values[at] = face.values[at] * (1 - part) + SIMD3(repeating: best.ink) * part
            }
        }
        return true
    }

    enum Print { case plain, pattern, picture }

    /// A fine pattern printed all over the card, such as icons or thin lines, in its own colours, or a picture that fills it.
    /// Where words, the chip and the owner's details were, a pattern fades out, and a picture is continued from what is
    /// round them (`PictureWipe`).
    func pattern(scan: CardDrawing.Scan, light: Light, mark: CGRect?, on face: inout Canvas) -> Print {
        let photo = Canvas(scan.photo, light: light, halved: false)
        let holes =
            scan.secrets.map { $0.insetBy(dx: -0.006, dy: -0.01) }
            + scan.words.map { $0.insetBy(dx: -0.006, dy: -0.01) }
            + [scan.unsure, Marks.chip.insetBy(dx: 0.01, dy: 0.02)].compactMap(\.self)
            + (mark.map { [$0.insetBy(dx: -0.01, dy: -0.015)] } ?? [])
        func strength(_ picture: Canvas, _ x: Int, _ y: Int) -> Float {
            let step = picture.values[y * width + x] - behind(x, y)
            return (step * step).sum()
        }
        // It is a pattern only when most parts of the card have some of it.
        let cell = 55
        var cells = 0
        var full = 0
        var printed = 0
        for top in stride(from: cell / 2, to: height - cell, by: cell) {
            for left in stride(from: cell / 2, to: width - cell, by: cell) {
                let place = CGRect(
                    x: CGFloat(left) / CGFloat(width), y: CGFloat(top) / CGFloat(height),
                    width: CGFloat(cell) / CGFloat(width), height: CGFloat(cell) / CGFloat(height))
                if holes.contains(where: { $0.intersects(place) }) { continue }
                var strong = 0
                for y in stride(from: top, to: top + cell, by: 2) {
                    for x in stride(from: left, to: left + cell, by: 2) where strength(photo, x, y) > 0.007 {
                        strong += 1
                    }
                }
                cells += 1
                if strong * 80 > cell * cell { full += 1 }
                printed += strong
            }
        }
        guard cells > 0, full * 100 > cells * 45 else { return .plain }
        // Icons and lines leave most of the card's own colour in sight. A picture doesn't.
        let isPicture = printed * 4 * 100 > cells * cell * cell * 60
        let whole =
            isPicture ? Canvas(PictureWipe.wipe(scan.photo, holes: holes), light: light, halved: false) : photo
        for y in 0..<height {
            for x in 0..<width {
                let (u, v) = inside(x, y)
                if isPicture {
                    face.values[y * width + x] = tone.set(whole.values[v * width + u])
                    continue
                }
                // Continued through the number's place its icons and rings came out broken. It fades out there instead,
                // so nothing of the photo inside a hole is used.
                let spot = CGPoint(x: CGFloat(u) / CGFloat(width), y: CGFloat(v) / CGFloat(height))
                let clear = holes.reduce(Float(1)) { min($0, Self.clearance(of: spot, from: $1)) }
                guard clear > 0 else { continue }
                let step = whole.values[v * width + u] - behind(u, v)
                let part = clear * min(max(((step * step).sum().squareRoot() - 0.035) / 0.05, 0), 1)
                if part > 0 { face.values[y * width + x] += step * part }
            }
        }
        return isPicture ? .picture : .pattern
    }

    /// The place itself, or for the outermost pixels, where the table may show, the nearest one that is surely the card's.
    private func inside(_ x: Int, _ y: Int) -> (Int, Int) {
        let rim = 9
        let round = 34
        let near = rim + round
        let (cx, cy) = (min(max(x, near), width - 1 - near), min(max(y, near), height - 1 - near))
        let far = hypot(Double(x - cx), Double(y - cy))
        guard far > Double(round) else { return (x, y) }
        let part = Double(round) / far
        return (cx + Int(Double(x - cx) * part), cy + Int(Double(y - cy) * part))
    }

    /// 0 in a hole, rising to 1 a little way from it.
    private static func clearance(of spot: CGPoint, from hole: CGRect) -> Float {
        let dx = max(hole.minX - spot.x, spot.x - hole.maxX, 0) * 1.59
        let dy = max(hole.minY - spot.y, spot.y - hole.maxY, 0)
        let part = min(Float(hypot(dx, dy)) / 0.07, 1)
        return part * part * (3 - 2 * part)
    }

    private static func smooth(_ values: [Float], across: Int, radius: Int) -> [Float] {
        let down = values.count / across
        var result = values
        for isDown in [false, true] {
            let from = result
            for y in 0..<down {
                for x in 0..<across {
                    var sum: Float = 0
                    var weights: Float = 0
                    for step in -radius...radius {
                        let u = isDown ? x : x + step
                        let v = isDown ? y + step : y
                        guard u >= 0, u < across, v >= 0, v < down else { continue }
                        let weight = Float(radius + 1 - abs(step))
                        sum += from[v * across + u] * weight
                        weights += weight
                    }
                    result[y * across + x] = sum / weights
                }
            }
        }
        return result
    }

    /// The chip, where there is one, and the contactless sign.
    func marks(_ canvas: Canvas, avoiding words: [CGRect], mark: CGRect?) -> Marks {
        let (w, h) = (canvas.width, canvas.height)
        var isPrinted = [Bool](repeating: false, count: w * h)
        // A gold chip on an orange card is hardly there.
        var isFaint = isPrinted
        for y in 12..<(h - 12) {
            for x in 12..<(w - 12) {
                let step = canvas.values[y * w + x] - behind(x * 2, y * 2)
                let size = (step * step).sum()
                isPrinted[y * w + x] = size > 0.012
                isFaint[y * w + x] = size > 0.003
            }
        }
        let isAny = isPrinted
        // A name printed beside the chip isn't part of it. The chip's own lines, read as a word, are.
        for word in words {
            let middle = CGPoint(x: word.midX, y: word.midY)
            if Marks.chip.contains(middle), word.width < 0.15, word.height > 0.08 { continue }
            guard let area = canvas.pixels(in: word.insetBy(dx: -0.004, dy: -0.006)) else { continue }
            for y in area.y {
                for x in area.x {
                    isFaint[y * w + x] = false
                    isPrinted[y * w + x] = false
                }
            }
        }
        return Marks(
            isPrinted, isFaint: isFaint, isAny: isAny, canvas: canvas, words: words + (mark.map { [$0] } ?? []))
    }
}

nonisolated extension Canvas {
    fileprivate func pixels(in part: CGRect) -> (x: Range<Int>, y: Range<Int>)? {
        CardPixels(size: width, height).pixels(in: part)
    }
}

/// The marks kaasu draws itself, found by where they are and what they are like.
nonisolated private struct Marks {
    /// The chip's place on every card (ISO 7816), with room round it.
    static let chip = CGRect(x: 0.05, y: 0.31, width: 0.24, height: 0.26)

    var chip: CGRect?
    var waves: (box: CGRect, ink: SIMD3<Float>, isTurned: Bool)?

    private static let usual = CGPoint(x: 0.182, y: 0.43)

    private static func chip(at middle: CGPoint) -> CGRect {
        CGRect(x: middle.x - 0.063, y: middle.y - 0.076, width: 0.126, height: 0.152)
    }

    /// The columns and rows of its place that are mostly something else than the card.
    private static func chip(_ isPrinted: [Bool], canvas: Canvas) -> CGRect? {
        let (w, h) = (canvas.width, canvas.height)
        guard let area = canvas.pixels(in: chip) else { return nil }

        let columns = area.x.filter { x in
            area.y.count { isPrinted[$0 * w + x] } > area.y.count * 2 / 5
        }
        let rows = area.y.filter { y in
            area.x.count { isPrinted[y * w + $0] } > area.x.count * 2 / 5
        }
        if let left = columns.first, let right = columns.last, let top = rows.first, let bottom = rows.last,
            right - left > w / 12, bottom - top > h / 10
        {
            // Its size is the same on every card. Its place is not quite.
            let middle = CGPoint(
                x: CGFloat(left + right + 1) / 2 / CGFloat(w), y: CGFloat(top + bottom + 1) / 2 / CGFloat(h))
            // Found with something else beside it, it says nothing, and the usual place is taken.
            let isAlone = CGFloat(right - left) < CGFloat(w) * 0.16 && CGFloat(bottom - top) < CGFloat(h) * 0.2
            return chip(at: isAlone ? middle : usual)
        }
        return nil
    }

    init(_ isPrinted: [Bool], isFaint: [Bool], isAny: [Bool], canvas: Canvas, words: [CGRect]) {
        let (w, h) = (canvas.width, canvas.height)
        chip = Self.chip(isPrinted, canvas: canvas) ?? Self.chip(isFaint, canvas: canvas)
        // With a word read over it, only that it is there can be told, and it gets the usual place.
        if chip == nil, Self.chip(isAny, canvas: canvas) != nil { chip = Self.chip(at: Self.usual) }
        // The contactless sign: three or four strokes side by side, each taller than the one before.
        var free = isPrinted
        let taken = chip?.insetBy(dx: -0.008, dy: -0.012)
        for y in 0..<h {
            for x in 0..<w where free[y * w + x] {
                let spot = CGPoint(x: CGFloat(x) / CGFloat(w), y: CGFloat(y) / CGFloat(h))
                if spot.y < 0.2 || spot.y > 0.75 || taken?.contains(spot) == true
                    || words.contains(where: { $0.contains(spot) })
                {
                    free[y * w + x] = false
                }
            }
        }
        struct Stroke {
            var left: Int, right: Int, top: Int, bottom: Int
            var places: [Int]
            var height: Int { bottom - top + 1 }
            var middle: Int { (top + bottom) / 2 }
        }
        let strokes = Sheet.patches(free, width: w).compactMap { patch -> Stroke? in
            guard patch.count >= 8, patch.count < w * h / 200 else { return nil }
            let xs = patch.map { $0 % w }
            let ys = patch.map { $0 / w }
            guard let left = xs.min(), let right = xs.max(), let top = ys.min(), let bottom = ys.max() else {
                return nil
            }
            let stroke = Stroke(left: left, right: right, top: top, bottom: bottom, places: patch)
            return stroke.height >= 5 && stroke.height < h / 5 && stroke.height * 2 > (right - left) * 3 ? stroke : nil
        }
        .sorted { $0.left < $1.left }
        for start in strokes.indices {
            var run = [strokes[start]]
            for next in strokes[(start + 1)...] {
                guard let last = run.last, next.left - last.right < w / 40, abs(next.middle - last.middle) < h / 40
                else { continue }
                run.append(next)
            }
            let heights = run.map(\.height)
            let grows = zip(heights, heights.dropFirst()).allSatisfy { $0 < $1 }
            let shrinks = zip(heights, heights.dropFirst()).allSatisfy { $0 > $1 }
            guard (3...5).contains(run.count), grows || shrinks, let last = run.last else { continue }
            let tallest = grows ? last : run[0]
            var ink = SIMD3<Float>.zero
            for at in tallest.places { ink += canvas.values[at] }
            waves = (
                CGRect(
                    x: CGFloat(run[0].left) / CGFloat(w), y: CGFloat(tallest.top) / CGFloat(h),
                    width: CGFloat(last.right - run[0].left + 1) / CGFloat(w),
                    height: CGFloat(tallest.height) / CGFloat(h)),
                ink / Float(tallest.places.count), shrinks
            )
            break
        }
    }
}

/// Mastercard's two circles, which have no word for Vision to read on most cards.
nonisolated enum Mastercard {
    /// Where they are, or nil. A red circle, with an orange or yellow one of the same size over its right side.
    static func find(in picture: CardPixels) -> CGRect? {
        // On a card that is itself red or orange only the purest red is the mark's.
        find(in: picture, red: 18, blue: 16) ?? find(in: picture, red: 30, blue: 20)
    }

    /// `red` and `blue` are how many tenths redder than green and than blue a pixel is.
    private static func find(in picture: CardPixels, red: Int, blue: Int) -> CGRect? {
        let step = 3
        let w = picture.width / step
        let h = picture.height / step
        func colour(_ x: Int, _ y: Int) -> (Int, Int, Int)? {
            guard x >= 0, x < w, y >= 0, y < h else { return nil }
            let at = (y * step * picture.width + x * step) * 4
            return (Int(picture.bytes[at]), Int(picture.bytes[at + 1]), Int(picture.bytes[at + 2]))
        }
        var isRed = [Bool](repeating: false, count: w * h)
        for y in 0..<h {
            for x in 0..<w {
                guard let (r, g, b) = colour(x, y) else { continue }
                isRed[y * w + x] = r > 100 && r * 10 > g * red && r * 10 > b * blue
            }
        }
        for patch in Sheet.patches(isRed, width: w).sorted(by: { $0.count > $1.count }).prefix(4) {
            let xs = patch.map { $0 % w }
            let ys = patch.map { $0 / w }
            guard let left = xs.min(), let top = ys.min(), let bottom = ys.max() else { continue }
            let high = bottom - top + 1
            guard high > h / 14, high < h * 2 / 5, patch.count * 100 > high * high * 38, left > w / 50,
                bottom < h * 49 / 50
            else { continue }
            let r = Double(high) / 2
            let (cx, cy) = (Double(left) + r, Double(top) + r)
            // It is round: hardly any of the red is outside the circle.
            let stray = patch.count { hypot(Double($0 % w) - cx, Double($0 / w) - cy) > r * 1.1 }
            guard stray * 12 < patch.count else { continue }
            // The other circle: its middle is somewhat over one radius further on.
            var best = (part: 0.0, away: 0.0)
            for away in stride(from: 1.0, through: 1.7, by: 0.05) {
                var inside = 0.0
                var yellow = 0.0
                var outside = 0.0
                for y in Int(cy - r)...Int(cy + r) {
                    for x in Int(cx + r)...Int(cx + r * 3) {
                        let far = hypot(Double(x) - cx - away * r, Double(y) - cy)
                        guard far < r * 1.18, hypot(Double(x) - cx, Double(y) - cy) > r * 1.05,
                            let (red, green, blue) = colour(x, y)
                        else { continue }
                        let isYellow = red > 140 && green * 100 > red * 38 && green < red && blue * 100 < red * 48
                        if far < r * 0.95 {
                            inside += 1
                            if isYellow { yellow += 1 }
                        } else if far > r * 1.06, isYellow {
                            outside += 1
                        }
                    }
                }
                let part = inside > 0 ? (yellow - outside * 0.5) / inside : 0
                if part > best.part { best = (part, away) }
            }
            guard best.part > 0.6 else { continue }
            return CGRect(
                x: Double(left) / Double(w), y: Double(top) / Double(h), width: (best.away * r + r * 2) / Double(w),
                height: Double(high) / Double(h))
        }
        return nil
    }
}

/// kaasu's own drawings of the marks, the same as on its other cards (`scripts/art/shot.js`).
nonisolated private enum Stamp {
    private static func hex(_ value: Int) -> SIMD3<Float> {
        SIMD3(Float(value >> 16 & 255), Float(value >> 8 & 255), Float(value & 255)) / 255
    }

    /// Lays a colour on the face wherever `cover` gives some of it, over a box in pixels.
    private static func lay(
        _ box: CGRect, on face: inout Canvas, _ colour: (CGPoint) -> SIMD3<Float>, cover: (CGPoint) -> CGFloat
    ) {
        let (w, h) = (face.width, face.height)
        for y in max(0, Int(box.minY) - 2)..<max(1, min(h, Int(box.maxY) + 3)) {
            for x in max(0, Int(box.minX) - 2)..<max(1, min(w, Int(box.maxX) + 3)) {
                let spot = CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(y) + 0.5)
                let part = Float(min(max(cover(spot), 0), 1))
                if part > 0 { face.values[y * w + x] = face.values[y * w + x] * (1 - part) + colour(spot) * part }
            }
        }
    }

    /// The finish of the app's other cards: a soft sheen across, and a hair of light round the edge.
    static func finish(_ face: inout Canvas) {
        let (w, h) = (CGFloat(face.width), CGFloat(face.height))
        for y in 0..<face.height {
            for x in 0..<face.width {
                // Along the line from the top left to the right, four fifths of the way down.
                let along = (CGFloat(x) / w + CGFloat(y) / h * 0.8) / 1.64
                let up = min(max((along - 0.25) / 0.17, 0), 1)
                let down = min(max((0.55 - along) / 0.13, 0), 1)
                let sheen = Float(min(up, down)) * 0.1
                let at = y * face.width + x
                face.values[at] += (SIMD3<Float>(repeating: 1) - face.values[at]) * sheen
            }
        }
    }

    private static func inPixels(_ box: CGRect, _ face: Canvas) -> CGRect {
        CGRect(
            x: box.minX * CGFloat(face.width), y: box.minY * CGFloat(face.height),
            width: box.width * CGFloat(face.width), height: box.height * CGFloat(face.height))
    }

    static func mastercard(_ mark: CGRect, on face: inout Canvas) {
        let box = inPixels(mark, face)
        let r = box.height / 2
        let left = CGPoint(x: box.minX + r, y: box.midY)
        let right = CGPoint(x: box.maxX - r, y: box.midY)
        func circle(_ middle: CGPoint) -> (CGPoint) -> CGFloat {
            { r - hypot($0.x - middle.x, $0.y - middle.y) + 0.5 }
        }
        lay(box, on: &face, { _ in hex(0xEB001B) }, cover: circle(left))
        lay(box, on: &face, { _ in hex(0xF79E1B) }, cover: circle(right))
        lay(box, on: &face, { _ in hex(0xFF5F00) }, cover: { min(circle(left)($0), circle(right)($0)) })
    }

    static func chip(_ place: CGRect, isGold: Bool, on face: inout Canvas) {
        let box = inPixels(place, face)
        let unit = box.width / 42
        let tones = (isGold ? [0xEBD9A0, 0xCBA95A, 0xE6CF8E] : [0xE6E7E9, 0xB3B6BA, 0xDCDEE0]).map(hex)
        let line = hex(isGold ? 0x8E7430 : 0x7C7F85)
        let radius = 6 * unit
        func plate(_ spot: CGPoint) -> CGFloat {
            let dx = abs(spot.x - box.midX) - box.width / 2 + radius
            let dy = abs(spot.y - box.midY) - box.height / 2 + radius
            return radius - hypot(max(dx, 0), max(dy, 0)) - min(max(dx, dy), 0) + 0.5
        }
        lay(
            box, on: &face,
            { spot in
                let part = Float((spot.x - box.minX) / box.width + (spot.y - box.minY) / box.height)
                return part < 1
                    ? tones[0] + (tones[1] - tones[0]) * max(part, 0)
                    : tones[1] + (tones[2] - tones[1]) * min(part - 1, 1)
            }, cover: plate)
        let ways: [[(CGFloat, CGFloat)]] = [
            [(0, 11), (13, 11), (16, 14)], [(0, 21), (13, 21), (16, 18)], [(42, 11), (29, 11), (26, 14)],
            [(42, 21), (29, 21), (26, 18)], [(16, 0), (16, 32)], [(26, 0), (26, 32)], [(16, 5), (26, 5)],
        ]
        let lines = ways.map { $0.map { CGPoint(x: box.minX + $0.0 * unit, y: box.minY + $0.1 * box.height / 32) } }
        lay(box, on: &face, { _ in line }) { spot in
            min(plate(spot), 0.5 * unit - distance(spot, to: lines) + 0.5)
        }
    }

    static func waves(_ place: CGRect, ink: SIMD3<Float>, isTurned: Bool, on face: inout Canvas) {
        let box = inPixels(place, face)
        // As drawn: four strokes, 21.6 across and 28.7 high with their round ends.
        let unit = box.height / 28.7
        let arcs: [(CGFloat, CGFloat, CGFloat)] = [(0, 4, 3), (5.5, 7, 4.5), (11, 10, 6), (16.5, 13, 7.5)]
        let left = box.midX - 10.1 * unit
        let lines = arcs.map { x, reach, bend in
            (0...12).map { step -> CGPoint in
                let part = CGFloat(step) / 12
                let across = x + 2 * part * (1 - part) * bend
                let spot = left + (isTurned ? 20.2 - across : across) * unit
                return CGPoint(x: spot, y: box.midY + (part * 2 - 1) * reach * unit)
            }
        }
        lay(box.insetBy(dx: -4 * unit, dy: -unit), on: &face, { _ in ink }) { spot in
            1.35 * unit - distance(spot, to: lines) + 0.5
        }
    }

    private static func distance(_ spot: CGPoint, to lines: [[CGPoint]]) -> CGFloat {
        var least = CGFloat.infinity
        for line in lines {
            for (from, to) in zip(line, line.dropFirst()) {
                let along = CGPoint(x: to.x - from.x, y: to.y - from.y)
                let length = max(along.x * along.x + along.y * along.y, 1e-9)
                let part = min(max(((spot.x - from.x) * along.x + (spot.y - from.y) * along.y) / length, 0), 1)
                least = min(least, hypot(spot.x - from.x - along.x * part, spot.y - from.y - along.y * part))
            }
        }
        return least
    }
}

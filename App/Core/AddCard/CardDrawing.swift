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
        /// Mastercard's circles, if they were seen. `CardLight` fills it in.
        var mark: CGRect?
        /// More pictures of the same side, each as large as `fine`, to take the glare out with.
        var frames: [CardPixels] = []
        /// A dark card with gold on it. `CardLight` fills it in.
        var hasGold = false
        var hasGoldChip = false
        var chip: CGRect?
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
        let printed = scan.words
        let scan = CardLight.fixed(scan)
        var missing: [CGRect] = []
        let mark = scan.mark
        let small = Canvas(scan.photo, halved: true)
        let sheet = Sheet(small, scan: scan, mark: mark)
        var face = sheet.painted()
        let print = hasPattern ? sheet.artwork(scan: scan, mark: mark, on: &face) : .plain
        if print == .artwork {
            // The bank's words are in it already.
            // Drawn a little over its own place, so none of the photo's chip shows round it.
            let chip = scan.chip?.insetBy(dx: -0.004, dy: -0.006)
            if let chip { Stamp.chip(chip, isGold: scan.hasGoldChip || scan.chip == nil, on: &face) }
            if let mark { Stamp.mastercard(mark, on: &face) }
            Stamp.finish(&face)
            return Drawn(face: face.pixels, missing: [], marks: [chip, mark].compactMap(\.self))
        }
        for (index, word) in scan.words.enumerated() {
            let isBank = word == scan.bank
            let isDrawn = sheet.letter(
                word, reaches: isBank, scan: scan, mark: mark, on: &face)
            if !isDrawn { missing.append(printed[index]) }
        }
        let marks = sheet.marks(small, avoiding: scan.words + scan.secrets, mark: mark)
        let chip = scan.chip ?? marks.chip
        if hasPattern {
            // Whatever else the bank printed, such as a small logo, that has no words in it.
            let known = scan.words + [chip, marks.waves?.box, mark, scan.unsure].compactMap(\.self)
            for place in sheet.leftOver(known: known, bank: scan.bank, secrets: scan.secrets) {
                _ = sheet.letter(place, reaches: false, scan: scan, mark: mark, on: &face)
            }
        }
        if let chip { Stamp.chip(chip, isGold: scan.hasGoldChip || scan.chip == nil, on: &face) }
        // On a pattern the sign is already there, as part of it.
        if let waves = marks.waves, print == .plain {
            Stamp.waves(waves.box, ink: sheet.clean(waves.ink, at: waves.box), isTurned: waves.isTurned, on: &face)
        }
        if let mark { Stamp.mastercard(mark, on: &face) }
        Stamp.finish(&face)
        return Drawn(
            face: face.pixels, missing: missing, marks: [chip, marks.waves?.box, mark].compactMap(\.self))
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

    /// The colour between pixels.
    func at(_ place: SIMD2<Float>) -> SIMD3<Float> {
        let (x, y) = (min(max(Int(place.x), 0), width - 2), min(max(Int(place.y), 0), height - 2))
        let (u, v) = (place.x - Float(x), place.y - Float(y))
        let index = y * width + x
        let top = values[index] * (1 - u) + values[index + 1] * u
        let bottom = values[index + width] * (1 - u) + values[index + width + 1] * u
        return top * (1 - v) + bottom * v
    }

    init(_ picture: CardPixels, halved: Bool) {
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
                values[y * width + x] = sum * share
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

    /// Grain goes and edges are a little crisper, without the photo turning into a drawing: each pixel takes the mean of
    /// the ones round it that are like it, then a little of what sets it apart from its surroundings is added again.
    func calmed() -> Canvas {
        var result = self
        for y in 0..<height {
            for x in 0..<width {
                let own = values[y * width + x]
                var sum = SIMD3<Float>.zero
                var weight: Float = 0
                for v in max(0, y - 2)...min(height - 1, y + 2) {
                    for u in max(0, x - 2)...min(width - 1, x + 2) {
                        let near = values[v * width + u]
                        let step = near - own
                        let part = max(1 - (step * step).sum() * 160, 0)
                        sum += near * part
                        weight += part
                    }
                }
                result.values[y * width + x] = sum / weight
            }
        }
        let soft = result.blurred(2)
        for at in values.indices {
            let sharp = result.values[at] + (result.values[at] - soft.values[at]) * 0.8
            result.values[at] = sharp.clamped(lowerBound: .zero, upperBound: SIMD3(repeating: 1))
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

    /// A panel of gold foil, which is drawn as metal.
    private(set) var isGold = false

    /// Whether one hue tells it, and so it can be drawn flat with nothing lost.
    var isOneHue: Bool { drawn == nil }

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
    init(_ canvas: Canvas, _ places: [Int], hasGold: Bool = false) {
        var points: [(at: SIMD2<Float>, value: SIMD3<Float>)] = []
        for place in stride(from: 0, to: places.count, by: max(1, places.count / 4000)) {
            let index = places[place]
            points.append((Self.at(index % canvas.width, index / canvas.width, canvas), canvas.values[index]))
        }
        guard !points.isEmpty else { return }
        defer { isGold = hasGold && Metal.isGold(hue * light[0]) }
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
        var shapes = found.map { Shape(settled, $0, hasGold: scan.hasGold) }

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
            shapes[one] = Shape(settled, labels.indices.filter { labels[$0] == one }, hasGold: scan.hasGold)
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
                    let shape = shapes[Int(plan[(y * 2) * width * 2 + x * 2 + at])]
                    sum += shape.isGold ? Metal.gold(at: place) : tone.set(shape.painted(at: place))
                }
                face.values[y * width + x] = sum / 4
            }
        }
        return face
    }

    /// The contactless sign's ink. Dark ink takes on the colour of the light more than any other, so it keeps little of it.
    func clean(_ ink: SIMD3<Float>, at box: CGRect) -> SIMD3<Float> {
        let at = (Int(box.midY * CGFloat(height)) * 2) * width * 2 + Int(box.midX * CGFloat(width)) * 2
        if shapes[Int(plan[at])].isGold { return SIMD3(0.16, 0.11, 0.07) }
        let set = tone.set(ink)
        let light = Shape.lightness(set)
        guard light < 0.35 else { return set }
        let grey = SIMD3<Float>(repeating: light * 0.6)
        return grey + (set * 0.6 - grey) * 0.25
    }

    /// The photo's own colour behind what is printed at a place on the face.
    func behind(_ x: Int, _ y: Int) -> SIMD3<Float> {
        let place = Shape.at(x, y, width, height)
        return shapes[Int(plan[(y * 2) * width * 2 + x * 2])].seen(at: place)
    }

    /// One of the bank's words, cut out of the photo as a flat shape and laid on the face in its own ink.
    func letter(
        _ word: CGRect, reaches: Bool, scan: CardDrawing.Scan, mark: CGRect?,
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

        // Measured in linear light, where a letter's edge is halfway between ink and card however soft the photo is.
        var grounds: [SIMD3<Float>] = []
        for y in area.y {
            for x in area.x {
                let ground = behind(x, y)
                grounds.append(
                    SIMD3(CardLight.linear(ground.x), CardLight.linear(ground.y), CardLight.linear(ground.z)))
            }
        }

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
                let value = SIMD3<Float>(
                    CardLight.toLinear[Int(fine.bytes[at])], CardLight.toLinear[Int(fine.bytes[at + 1])],
                    CardLight.toLinear[Int(fine.bytes[at + 2])])
                let step: SIMD3<Float> = value - grounds[(y / scale) * area.x.count + x / scale]
                steps[y * across + x] = step
                sizes.append((step * step).sum())
            }
        }
        guard sizes.count > 20 else { return false }
        sizes.sort()
        // The ink is what the strongest marks are made of. Too faint to be sure of is not drawn.
        let strong = sizes[sizes.count * 95 / 100]
        guard strong > 0.0012 else { return false }
        var ink = SIMD3<Float>.zero
        var count: Float = 0
        for step in steps where (step * step).sum() > strong * 0.7 {
            ink += step
            count += 1
        }
        guard count > 0 else { return false }
        ink /= count
        let length = (ink * ink).sum()
        guard length > 0.001 else { return false }
        let amounts: [Float] = steps.map { step in (step * ink).sum() / length }
        let even = Self.smooth(amounts, across: across, radius: scale + 1)
        // The lens and the print's own spread round off corners and fill small holes. Part of that is undone.
        let wide = Self.smooth(even, across: across, radius: scale * 3)
        let cover = zip(even, wide).map { $0 + ($0 - $1) * 1.1 }
        // Thin letters never reach their full ink in a soft photo. Their middles say how much is missing.
        let solid = cover.filter { $0 > 0.5 }.sorted()
        if !solid.isEmpty { ink *= min(max(solid[solid.count * 85 / 100], 1), 1.4) }
        let under = grounds[grounds.count / 2 + area.x.count / 2]
        let shown = CardLight.shown(under + ink)
        let isGold = scan.hasGold && Metal.isGold(Foil.set(shown))
        // From here on in the picture's own numbers.
        ink = shown - CardLight.shown(under)
        for y in area.y {
            for x in area.x {
                var part: Float = 0
                for v in 0..<scale {
                    for u in 0..<scale {
                        let at =
                            ((y - area.y.lowerBound) * scale + v) * across + (x - area.x.lowerBound) * scale + u
                        let edge: Float = (cover[at] - 0.47) * 3.6 + 0.5
                        part += min(max(edge, 0), 1)
                    }
                }
                part /= Float(scale * scale)
                guard part > 0 else { continue }
                let ground = behind(x, y)
                // Taking the haze off coloured ink on a light card would leave it almost black.
                let colour: SIMD3<Float> =
                    Shape.lightness(ground) > 0.5
                    ? (ground + ink * 1.04).clamped(lowerBound: .zero, upperBound: .one)
                    : isGold ? Metal.ink : tone.set(ground + ink * 1.12)
                let at = y * width + x
                face.values[at] = face.values[at] * (1 - part) + colour * part
            }
        }
        return true
    }

    /// Marks that the shapes don't tell and that are nothing known: each one's box, in parts of the card.
    func leftOver(known: [CGRect], bank: CGRect?, secrets: [CGRect]) -> [CGRect] {
        let (w, h) = (canvas.width, canvas.height)
        let taken =
            known.map { $0.insetBy(dx: -0.02, dy: -0.03) } + secrets.map { $0.insetBy(dx: -0.02, dy: -0.03) }
            + (bank.map { [$0.insetBy(dx: -0.09, dy: -0.06)] } ?? [])
        var isMark = [Bool](repeating: false, count: w * h)
        for y in 16..<(h - 16) {
            for x in 16..<(w - 16) {
                let spot = CGPoint(x: CGFloat(x) / CGFloat(w), y: CGFloat(y) / CGFloat(h))
                if taken.contains(where: { $0.contains(spot) }) { continue }
                let own = plan[(y * 4) * width * 2 + x * 4]
                // An edge between two shapes is never quite where it was found.
                let isEdge = [(-5, 0), (5, 0), (0, -5), (0, 5), (-3, -3), (3, 3), (-3, 3), (3, -3)].contains {
                    plan[((y + $0.1) * 4) * width * 2 + (x + $0.0) * 4] != own
                }
                if isEdge { continue }
                let step = canvas.values[y * w + x] - behind(x * 2, y * 2)
                isMark[y * w + x] = (step * step).sum() > 0.02
            }
        }
        // The letters and parts of one mark stand close together.
        var isNear = isMark
        for y in 4..<(h - 4) {
            for x in 4..<(w - 4) where isMark[y * w + x] {
                for v in -3...3 { for u in -3...3 { isNear[(y + v) * w + x + u] = true } }
            }
        }
        return Self.patches(isNear, width: w).compactMap { patch in
            let marks = patch.count { isMark[$0] }
            // Dust and scratches are smaller.
            guard marks > 60, patch.count < w * h / 12 else { return nil }
            // Print ends at an edge. A shadow, a glare or a worn place fades out.
            let ring = patch.filter { !isMark[$0] }.map { at -> Float in
                let step = canvas.values[at] - behind(at % w * 2, at / w * 2)
                return (step * step).sum()
            }.sorted()
            guard ring.isEmpty || ring[ring.count / 2] < 0.005 else { return nil }
            let xs = patch.map { $0 % w }
            let ys = patch.map { $0 / w }
            guard let left = xs.min(), let right = xs.max(), let top = ys.min(), let bottom = ys.max(),
                right - left > 8, bottom - top > 8
            else { return nil }
            return CGRect(
                x: CGFloat(left) / CGFloat(w), y: CGFloat(top) / CGFloat(h),
                width: CGFloat(right - left + 1) / CGFloat(w),
                height: CGFloat(bottom - top + 1) / CGFloat(h))
        }
    }

    enum Print { case plain, artwork }

    /// Whether the shapes tell the whole card, and if they don't, the bank's own artwork from the photo in their place.
    ///
    /// The drawing is held against the photo wherever neither words nor the owner's details are. A pattern, a picture or a
    /// blend of colours that flat shapes can't tell shows up as parts that differ. Then the photo is kept, in its own
    /// colours, with the owner's details taken out and filled from the rest of the card (`PatternRepair`,
    /// `EdgeRepair`, `PictureWipe`).
    func artwork(scan: CardDrawing.Scan, mark: CGRect?, on face: inout Canvas) -> Print {
        let holes = scan.secrets.map { $0.insetBy(dx: -0.006, dy: -0.01) } + [scan.unsure].compactMap(\.self)
        let others =
            holes + scan.words.map { $0.insetBy(dx: -0.02, dy: -0.03) } + [Marks.chip]
            + (scan.bank.map { [$0.insetBy(dx: -0.09, dy: -0.05)] } ?? [])
            + (mark.map { [$0.insetBy(dx: -0.012, dy: -0.018)] } ?? [])
        var seen = 0
        var off = 0
        var parts = [Int](repeating: 0, count: shapes.count)
        for y in stride(from: 24, to: height - 24, by: 3) {
            for x in stride(from: 24, to: width - 24, by: 3) {
                let spot = CGPoint(x: CGFloat(x) / CGFloat(width), y: CGFloat(y) / CGFloat(height))
                if others.contains(where: { $0.contains(spot) }) { continue }
                let part = Int(plan[(y * 2) * width * 2 + x * 2])
                let shape = shapes[part]
                parts[part] += 1
                let step =
                    canvas.values[y / 2 * canvas.width + x / 2] - shape.painted(at: Shape.at(x, y, width, height))
                seen += 1
                if (step * step).sum() > 0.012 { off += 1 }

            }
        }
        let blends = shapes.indices.contains { parts[$0] * 33 > seen && !shapes[$0].isOneHue }
        guard blends || off * 100 > seen * 5 else { return .plain }
        // A pattern is put back as it was. Anything else is filled from what is beside the hole.
        let chip = scan.chip.map { [$0.insetBy(dx: -0.012, dy: -0.018)] } ?? []
        let notPattern =
            scan.words.map { $0.insetBy(dx: -0.008, dy: -0.012) } + chip
            + (mark.map { [$0.insetBy(dx: -0.012, dy: -0.018)] } ?? [])
        let repaired = PatternRepair.repaired(scan.photo, holes: holes, avoid: notPattern, edge: Self.rim + 1)
        let whole = Canvas(repaired ?? Self.filled(scan.photo, holes: holes, avoid: notPattern), halved: false).calmed()
        for y in 0..<height {
            for x in 0..<width {
                // A repaired pattern already runs to the edge.
                face.values[y * width + x] =
                    repaired == nil ? whole.at(inside(x, y)) : whole.values[y * width + x]
            }
        }
        return .artwork
    }

    /// A picture with its holes filled: the edges of its shapes joined up where they can be followed, and the rest copied
    /// from beside the hole.
    private static func filled(_ photo: CardPixels, holes: [CGRect], avoid: [CGRect]) -> CardPixels {
        let (joined, left) = EdgeRepair.repaired(photo, holes: holes, avoid: avoid)
        return left.isEmpty ? joined : PictureWipe.wipe(joined, holes: left)
    }

    /// How many pixels at the card's edge may show the table.
    private static let rim = 9

    /// The place itself, or near the edge, where the table may show, one a little further in. The card's last pixels are
    /// stretched over the rim, so a line that runs to the edge goes on to it.
    private func inside(_ x: Int, _ y: Int) -> SIMD2<Float> {
        // Nothing moves further in than four times the rim.
        let (still, near) = (Float(14), Float(14 + Self.rim * 4))
        let spot = SIMD2(Float(x), Float(y))
        let middle = SIMD2(
            min(max(spot.x, near), Float(width - 1) - near), min(max(spot.y, near), Float(height - 1) - near))
        let step = spot - middle
        let far = (step * step).sum().squareRoot()
        guard far > still else { return spot }
        let moved = still + (min(far, near) - still) * 0.75
        return middle + step * (moved / far)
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
/// Gold as the example cards have it: light and dark across it, as brushed metal under one lamp.
nonisolated private enum Metal {
    static let ink = SIMD3<Float>(0.91, 0.74, 0.38)

    private static let stops: [(at: Float, colour: SIMD3<Float>)] = [
        (0, SIMD3(0.70, 0.52, 0.20)), (0.42, SIMD3(0.62, 0.45, 0.14)), (0.62, SIMD3(0.94, 0.78, 0.41)),
        (0.78, SIMD3(0.74, 0.55, 0.22)), (1, SIMD3(0.57, 0.40, 0.10)),
    ]

    /// `place` is -1 to 1 across the card.
    static func gold(at place: SIMD2<Float>) -> SIMD3<Float> {
        let along = ((place.x + 1) / 2 + (place.y + 1) / 2 * 0.8) / 1.8
        for (from, to) in zip(stops, stops.dropFirst()) where along <= to.at {
            let part = min(max((along - from.at) / (to.at - from.at), 0), 1)
            return from.colour + (to.colour - from.colour) * (part * part * (3 - 2 * part))
        }
        return stops[stops.count - 1].colour
    }

    /// The hue `CardLight` sets gold to, or near it, and not dark.
    static func isGold(_ value: SIMD3<Float>) -> Bool {
        let range = value.max() - value.min()
        guard value.max() > 0.38, value.x == value.max(), range > value.max() * 0.35 else { return false }
        let hue = (value.y - value.z) / range * 60
        return hue > 30 && hue < 52
    }
}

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

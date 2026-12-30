import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// Several pictures of the same card made into one, so a glare that moved with the hand is gone.
///
/// Glare only ever adds light. Once the pictures are laid over each other, the darker ones at each place are the card, and
/// their mean has less grain than any of them.
nonisolated enum CardFrames {
    /// `frames` are of one size, the sharpest first, which the others are laid over. `secrets` aren't looked at for that.
    static func merged(_ frames: [CardPixels], secrets: [CGRect]) -> CardPixels? {
        guard let first = frames.first else { return nil }
        let base = Grey(first)
        let others = frames.dropFirst().compactMap { frame -> (CardPixels, Shift)? in
            guard frame.width == first.width, frame.height == first.height,
                let shift = Shift(from: Grey(frame), onto: base, without: secrets)
            else { return nil }
            return (frame, shift)
        }
        guard others.count > 1 else { return first }
        var result = first
        let (w, h) = (first.width, first.height)
        let kept = (others.count + 1) * 3 / 5
        var values = [SIMD4<Float>](repeating: .zero, count: others.count + 1)
        for y in 0..<h {
            for x in 0..<w {
                let at = (y * w + x) * 4
                values[0] = first.weighed(at)
                for (index, (frame, shift)) in others.enumerated() {
                    let place = shift.place(x, y)
                    values[index + 1] = frame.weighed(x: place.x, y: place.y)
                }
                // The darkest few, by their fourth number, which is how light they are.
                var sum = SIMD4<Float>.zero
                for slot in 0..<kept {
                    var least = slot
                    for other in (slot + 1)..<values.count where values[other].w < values[least].w { least = other }
                    values.swapAt(slot, least)
                    sum += values[slot]
                }
                sum /= Float(kept)
                for channel in 0..<3 { result.bytes[at + channel] = UInt8(min(max(sum[channel], 0), 255)) }
            }
        }
        return result
    }

    /// A picture at a quarter of its size, without colour.
    fileprivate struct Grey {
        static let step = 4
        let width: Int
        let height: Int
        var values: [Float] = []

        init(_ picture: CardPixels) {
            let step = Self.step
            width = picture.width / step
            height = picture.height / step
            values.reserveCapacity(width * height)
            for y in 0..<height {
                for x in 0..<width {
                    var sum: Float = 0
                    for v in 0..<step {
                        for u in 0..<step {
                            sum += picture.weighed(((y * step + v) * picture.width + x * step + u) * 4).w
                        }
                    }
                    values.append(sum / Float(step * step))
                }
            }
        }
    }

    /// Where each place of the first picture is in another: a shift that changes evenly across the card, since each
    /// picture was laid flat by corners a few pixels out.
    fileprivate struct Shift {
        private var across = SIMD3<Float>.zero
        private var down = SIMD3<Float>.zero

        init?(from other: Grey, onto base: Grey, without secrets: [CGRect]) {
            let size = 40
            let reach = 5
            var found: [(at: SIMD2<Float>, shift: SIMD2<Float>)] = []
            for top in stride(from: reach + 4, to: base.height - size - reach - 4, by: 24) {
                for left in stride(from: reach + 4, to: base.width - size - reach - 4, by: 40) {
                    let box = CGRect(
                        x: CGFloat(left) / CGFloat(base.width), y: CGFloat(top) / CGFloat(base.height),
                        width: CGFloat(size) / CGFloat(base.width), height: CGFloat(size) / CGFloat(base.height))
                    if secrets.contains(where: { $0.insetBy(dx: -0.03, dy: -0.045).intersects(box) }) { continue }
                    var misses = [Float](repeating: 0, count: (reach * 2 + 1) * (reach * 2 + 1))
                    for v in -reach...reach {
                        for u in -reach...reach {
                            misses[(v + reach) * (reach * 2 + 1) + u + reach] = Self.miss(
                                other, base, left: left, top: top, size: size, by: (u, v))
                        }
                    }
                    let row = reach * 2 + 1
                    guard let least = misses.indices.min(by: { misses[$0] < misses[$1] }) else { continue }
                    let (u, v) = (least % row, least / row)
                    // At the end of its reach, or on a part with nothing printed on it, it says nothing.
                    guard u > 0, v > 0, u < row - 1, v < row - 1 else { continue }
                    let sides = (misses[least - 1], misses[least + 1], misses[least - row], misses[least + row])
                    guard min(sides.0, sides.1, sides.2, sides.3) > misses[least] + 0.6 else { continue }
                    func between(_ low: Float, _ high: Float) -> Float {
                        let bend = low + high - 2 * misses[least]
                        return bend > 0 ? min(max((low - high) / (2 * bend), -0.5), 0.5) : 0
                    }
                    found.append(
                        (
                            SIMD2(
                                Float(left + size / 2) / Float(base.width), Float(top + size / 2) / Float(base.height)),
                            SIMD2(
                                Float(u - reach) + between(sides.0, sides.1),
                                Float(v - reach) + between(sides.2, sides.3))
                                * Float(Grey.step)
                        ))
                }
            }
            guard found.count >= 5 else { return nil }
            // Those that a moving glare led astray are left out.
            let middle = SIMD2(
                found.map(\.shift.x).sorted()[found.count / 2], found.map(\.shift.y).sorted()[found.count / 2])
            found.removeAll { abs($0.shift.x - middle.x) > 9 || abs($0.shift.y - middle.y) > 9 }
            guard found.count >= 5 else { return nil }
            across = Self.fit(found.map { ($0.at, $0.shift.x) })
            down = Self.fit(found.map { ($0.at, $0.shift.y) })
            let off = found.map { one in
                let step = SIMD2(Self.value(across, one.at), Self.value(down, one.at)) - one.shift
                return (step * step).sum()
            }.sorted()
            // Pictures that don't lie over each other would only blur the letters.
            guard off[off.count / 2] < 2.5 else { return nil }
            (width, height) = (Float(base.width * Grey.step), Float(base.height * Grey.step))
        }

        private var width: Float = 1
        private var height: Float = 1

        func place(_ x: Int, _ y: Int) -> SIMD2<Float> {
            let at = SIMD2(Float(x) / width, Float(y) / height)
            return SIMD2(Float(x) + Self.value(across, at), Float(y) + Self.value(down, at))
        }

        /// The mean difference of two squares, each without its own mean, so a light over one of them counts for less.
        private static func miss(_ other: Grey, _ base: Grey, left: Int, top: Int, size: Int, by step: (Int, Int))
            -> Float
        {
            var sum: Float = 0
            var squares: Float = 0
            var count: Float = 0
            for y in stride(from: top, to: top + size, by: 2) {
                for x in stride(from: left, to: left + size, by: 2) {
                    let value =
                        other.values[(y + step.1) * other.width + x + step.0] - base.values[y * base.width + x]
                    sum += value
                    squares += value * value
                    count += 1
                }
            }
            return squares / count - (sum / count) * (sum / count)
        }

        private static func value(_ terms: SIMD3<Float>, _ at: SIMD2<Float>) -> Float {
            terms.x + terms.y * (at.x - 0.5) + terms.z * (at.y - 0.5)
        }

        /// A plane through the shifts, by least squares.
        private static func fit(_ points: [(SIMD2<Float>, Float)]) -> SIMD3<Float> {
            var a = [[Float]](repeating: [0, 0, 0, 0], count: 3)
            for (at, value) in points {
                let row = [1, at.x - 0.5, at.y - 0.5, value]
                for i in 0..<3 { for j in 0..<4 { a[i][j] += row[i] * row[j] } }
            }
            for i in 1..<3 { a[i][i] += Float(points.count) * 0.002 }
            for i in 0..<3 {
                for row in 0..<3 where row != i {
                    let part = a[row][i] / a[i][i]
                    for j in 0..<4 { a[row][j] -= a[i][j] * part }
                }
            }
            return SIMD3(a[0][3] / a[0][0], a[1][3] / a[1][1], a[2][3] / a[2][2])
        }
    }
}

nonisolated extension CardPixels {
    /// A pixel's red, green and blue, and how light it is.
    fileprivate func weighed(_ at: Int) -> SIMD4<Float> {
        let (r, g, b) = (Float(bytes[at]), Float(bytes[at + 1]), Float(bytes[at + 2]))
        return SIMD4(r, g, b, 0.299 * r + 0.587 * g + 0.114 * b)
    }

    /// Between four pixels.
    fileprivate func weighed(x: Float, y: Float) -> SIMD4<Float> {
        let u = min(max(x, 0), Float(width) - 1.001)
        let v = min(max(y, 0), Float(height) - 1.001)
        let (left, top) = (Int(u), Int(v))
        let (across, down) = (u - Float(left), v - Float(top))
        let at = (top * width + left) * 4
        let above = weighed(at) * (1 - across) + weighed(at + 4) * across
        let below = weighed(at + width * 4) * (1 - across) + weighed(at + width * 4 + 4) * across
        return above * (1 - down) + below * down
    }

    /// Half the size, each pixel the mean of four.
    var halved: CardPixels {
        var half = [UInt8](repeating: 255, count: (width / 2) * (height / 2) * 4)
        for y in 0..<(height / 2) {
            for x in 0..<(width / 2) {
                for channel in 0..<3 {
                    let at = (y * 2 * width + x * 2) * 4 + channel
                    let sum =
                        Int(bytes[at]) + Int(bytes[at + 4]) + Int(bytes[at + width * 4])
                        + Int(bytes[at + width * 4 + 4])
                    half[(y * (width / 2) + x) * 4 + channel] = UInt8((sum + 2) / 4)
                }
            }
        }
        return CardPixels(width: width / 2, height: height / 2, bytes: half) ?? self
    }
}

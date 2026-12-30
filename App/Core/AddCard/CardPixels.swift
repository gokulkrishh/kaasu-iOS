import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// A small picture as numbers, four bytes a pixel (red, green, blue, alpha), rows from the top. The card's picture is
/// worked on in this form, so the work can be tested without a camera or an iPhone.
nonisolated struct CardPixels: Equatable, Sendable {
    let width: Int
    let height: Int
    var bytes: [UInt8]

    /// The size a card's face is kept at: three pixels for each design point (`WalletPose.card`).
    static let faceWidth = 990
    static let faceHeight = 624

    init?(width: Int, height: Int, bytes: [UInt8]) {
        guard width > 0, height > 0, bytes.count == width * height * 4 else { return nil }
        self.width = width
        self.height = height
        self.bytes = bytes
    }

    /// The same picture upside down.
    var turnedOver: CardPixels {
        var turned = self
        let count = width * height
        for index in 0..<count {
            for channel in 0..<4 { turned.bytes[index * 4 + channel] = bytes[(count - 1 - index) * 4 + channel] }
        }
        return turned
    }

    /// A part of the picture in whole pixels, from a rectangle in parts of its width and height. Nil when none of it is
    /// inside.
    func pixels(in part: CGRect) -> (x: Range<Int>, y: Range<Int>)? {
        let left = max(0, Int((part.minX * CGFloat(width)).rounded(.down)))
        let right = min(width, Int((part.maxX * CGFloat(width)).rounded(.up)))
        let top = max(0, Int((part.minY * CGFloat(height)).rounded(.down)))
        let bottom = min(height, Int((part.maxY * CGFloat(height)).rounded(.up)))
        guard left < right, top < bottom else { return nil }
        return (left..<right, top..<bottom)
    }

    /// The average colour of a part of the picture, each channel from 0 to 1.
    func average(in part: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)) -> SIMD3<Double> {
        guard let area = pixels(in: part) else { return .zero }
        var sum = SIMD3<Double>.zero
        var count = 0.0
        // Every third pixel is plenty for an average.
        for y in stride(from: area.y.lowerBound, to: area.y.upperBound, by: 3) {
            for x in stride(from: area.x.lowerBound, to: area.x.upperBound, by: 3) {
                let at = (y * width + x) * 4
                sum += SIMD3(Double(bytes[at]), Double(bytes[at + 1]), Double(bytes[at + 2]))
                count += 1
            }
        }
        return sum / (count * 255)
    }

    /// How bright a colour looks, 0 to 1.
    static func brightness(_ colour: SIMD3<Double>) -> Double {
        0.299 * colour.x + 0.587 * colour.y + 0.114 * colour.z
    }

    /// Whether dark words read better than white ones over a part of the picture.
    func wantsDarkInk(in part: CGRect) -> Bool { Self.brightness(average(in: part)) > 0.62 }

    /// The card's own colour, dark enough for white words, for its back.
    var backTone: SIMD3<Double> {
        let colour = average()
        let brightness = Self.brightness(colour)
        return brightness > 0.2 ? colour * (0.2 / brightness) : colour
    }
}

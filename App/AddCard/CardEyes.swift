import CoreImage
import CoreImage.CIFilterBuiltins
import NaturalLanguage
import Vision

/// One side of a card, cut out of the camera's picture and laid flat. It lives only until the card is made.
nonisolated struct CardSide: @unchecked Sendable {
    /// At the size a card's face is kept.
    var face: CardPixels
    /// Larger, for reading the small print.
    var large: CGImage
    let glance: CardGlance
}

/// What Vision does for add card, all of it on the iPhone: finds the card, lays it flat, and reads its words.
nonisolated enum CardEyes {
    /// Core Image's drawing, which may be used from any thread.
    private struct Renderer: @unchecked Sendable {
        let context = CIContext(options: [.cacheIntermediates: false])
        let colours = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    }

    private static let renderer = Renderer()

    // MARK: Finding

    /// The card in a picture. Rectangles first, which are exact at the corners; then Apple's document finder, which
    /// copes with a card and a table of much the same colour.
    static func findCard(in picture: CIImage) -> CardQuad? {
        let handler = VNImageRequestHandler(ciImage: picture)
        let rectangles = VNDetectRectanglesRequest()
        // The short side over the long one: 0.63 for a card seen straight on.
        rectangles.minimumAspectRatio = 0.5
        rectangles.maximumAspectRatio = 0.78
        rectangles.minimumSize = 0.25
        rectangles.minimumConfidence = 0.6
        rectangles.quadratureTolerance = 20
        rectangles.maximumObservations = 4
        try? handler.perform([rectangles])
        let found = (rectangles.results ?? []).compactMap { quad($0, in: picture.extent.size) }
        if let largest = found.max(by: { $0.width < $1.width }) { return largest }
        let document = VNDetectDocumentSegmentationRequest()
        try? handler.perform([document])
        guard let page = document.results?.first, page.confidence > 0.8 else { return nil }
        return quad(page, in: picture.extent.size)
    }

    private static func quad(_ seen: VNRectangleObservation, in size: CGSize) -> CardQuad? {
        // Vision counts up from the bottom.
        let corners = [seen.topLeft, seen.topRight, seen.bottomRight, seen.bottomLeft].map {
            CGPoint(x: $0.x, y: 1 - $0.y)
        }
        return CardQuad(corners: corners, in: size)
    }

    // MARK: Laying flat

    static func glance(_ picture: CIImage, _ quad: CardQuad) -> CardGlance? {
        pixels(flat(picture, quad), width: CardGlance.width, height: CardGlance.height).map(CardGlance.init)
    }

    static func side(_ picture: CIImage, _ quad: CardQuad, glance: CardGlance) -> CardSide? {
        let flat = flat(picture, quad)
        guard let face = pixels(flat, width: CardPixels.faceWidth, height: CardPixels.faceHeight),
            let large = pixels(flat, width: CardPixels.faceWidth * 2, height: CardPixels.faceHeight * 2)?.image
        else { return nil }
        return CardSide(face: face, large: large, glance: glance)
    }

    private static func flat(_ picture: CIImage, _ quad: CardQuad) -> CIImage {
        // A hair inside the edge, so none of the table comes along.
        let middle = CGPoint(
            x: quad.corners.map(\.x).reduce(0, +) / 4, y: quad.corners.map(\.y).reduce(0, +) / 4)
        func corner(_ point: CGPoint) -> CGPoint {
            let x = middle.x + (point.x - middle.x) * 0.992
            let y = middle.y + (point.y - middle.y) * 0.992
            return CGPoint(
                x: picture.extent.minX + x * picture.extent.width, y: picture.extent.maxY - y * picture.extent.height)
        }
        let filter = CIFilter.perspectiveCorrection()
        filter.inputImage = picture
        filter.topLeft = corner(quad.topLeft)
        filter.topRight = corner(quad.topRight)
        filter.bottomRight = corner(quad.bottomRight)
        filter.bottomLeft = corner(quad.bottomLeft)
        return filter.outputImage ?? picture
    }

    private static func pixels(_ picture: CIImage, width: Int, height: Int) -> CardPixels? {
        guard !picture.extent.isInfinite else { return nil }
        // Its outermost pixels are half see-through, which showed as a dashed line along the card's edge.
        let from = picture.extent.insetBy(dx: 2, dy: 2)
        guard from.width >= 1, from.height >= 1 else { return nil }
        let sized =
            picture
            .transformed(by: CGAffineTransform(translationX: -from.minX, y: -from.minY))
            .transformed(
                by: CGAffineTransform(scaleX: CGFloat(width) / from.width, y: CGFloat(height) / from.height),
                highQualityDownsample: true
            )
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let start = buffer.baseAddress else { return }
            renderer.context.render(
                sized, toBitmap: start, rowBytes: width * 4, bounds: CGRect(x: 0, y: 0, width: width, height: height),
                format: .RGBA8, colorSpace: renderer.colours)
        }
        return CardPixels(width: width, height: height, bytes: bytes)
    }

    // MARK: Reading

    /// The words on a side, which way round they read, and whether that is beyond doubt.
    static func read(_ side: CardSide) -> (lines: [PrintedLine], turn: CardTurn, isSure: Bool) {
        var ways = [CardTurn.none, .half].map { ($0, lines(in: side.large, turn: $0)) }
        if ways.allSatisfy({ $0.1.forward < 8 }) {
            // Some cards are printed to be held upright.
            ways += [CardTurn.left, .right].map { ($0, lines(in: side.large, turn: $0)) }
        }
        ways.sort { $0.1.forward > $1.1.forward }
        let (turn, best) = ways[0]
        return (
            merged(best.lines, lines(in: sharpened(side.large), turn: turn).lines), turn,
            best.forward >= 8 && best.forward >= ways[1].1.forward * 3
        )
    }

    /// The words on a face that has been wiped.
    static func read(_ face: CardPixels, turn: CardTurn) -> [PrintedLine] {
        guard let image = face.image else { return [] }
        return merged(lines(in: image, turn: turn).lines, lines(in: sharpened(image), turn: turn).lines)
    }

    /// The lines, and how many of their letters run from left to right this way round. Vision reads words that are upside
    /// down just as well, so how much it reads says nothing about which way up a card is.
    private static func lines(in image: CGImage, turn: CardTurn) -> (lines: [PrintedLine], forward: Int) {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        // Names and numbers aren't words to be corrected.
        request.usesLanguageCorrection = false
        request.recognitionLanguages = ["en-US"]
        let orientation: CGImagePropertyOrientation =
            switch turn {
            case .none: .up
            case .half: .down
            case .left: .left
            case .right: .right
            }
        try? VNImageRequestHandler(cgImage: image, orientation: orientation).perform([request])
        var forward = 0
        let lines = (request.results ?? []).compactMap { seen -> PrintedLine? in
            guard let text = seen.topCandidates(1).first, text.confidence > 0.25 else { return nil }
            if seen.topRight.x - seen.topLeft.x > abs(seen.topRight.y - seen.topLeft.y) {
                forward += text.string.count { $0.isLetter || $0.isNumber }
            }
            let box = seen.boundingBox
            return PrintedLine(
                text: text.string, box: CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height))
        }
        return (lines, forward)
    }

    /// Without colour and with more contrast: raised digits in silver on silver are easily missed.
    private static func sharpened(_ image: CGImage) -> CGImage {
        let filter = CIFilter.colorControls()
        filter.inputImage = CIImage(cgImage: image)
        filter.saturation = 0
        filter.contrast = 1.7
        guard let strong = filter.outputImage else { return image }
        return renderer.context.createCGImage(strong, from: strong.extent) ?? image
    }

    /// The first look, with what only the second one saw. Where the two disagree, the private reading wins.
    private static func merged(_ first: [PrintedLine], _ second: [PrintedLine]) -> [PrintedLine] {
        var lines = first
        for line in second {
            let same = lines.indices.filter { index in
                let shared = lines[index].box.intersection(line.box)
                let smaller = min(
                    lines[index].box.width * lines[index].box.height, line.box.width * line.box.height)
                return !shared.isNull && shared.width * shared.height > smaller * 0.5
            }
            if same.isEmpty {
                lines.append(line)
            } else if CardWords.isPrivate(line.text), !same.contains(where: { CardWords.isPrivate(lines[$0].text) }) {
                lines[same[0]] = line
            }
        }
        return lines
    }

    /// The lines that iOS takes for a person's name.
    static func people(in lines: [PrintedLine]) -> Set<String> {
        let tagger = NLTagger(tagSchemes: [.nameType])
        return Set(
            lines.map(\.text).filter { text in
                // Names are found by their capitals, so "A SAMPLE" is looked at as "A Sample".
                let name = text.capitalized
                tagger.string = name
                let (tag, _) = tagger.tag(at: name.startIndex, unit: .word, scheme: .nameType)
                return tag == .personalName
            })
    }
}

nonisolated extension CardPixels {
    var image: CGImage? {
        guard let data = CGDataProvider(data: Data(bytes) as CFData), let space = CGColorSpace(name: CGColorSpace.sRGB)
        else { return nil }
        return CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: space,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: data, decode: nil,
            shouldInterpolate: true, intent: .defaultIntent)
    }
}

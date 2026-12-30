import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// The making of the card as a function of time, with no drawing in it. A line of light goes over the photo while it is
/// read, as long as that takes. Then it crosses once more, and behind it the photo turns liquid and sets as the bank's
/// own artwork, without the number, the name or the dates. The words it read rise from their places on the card and
/// settle under it, and the last four digits are pressed in. Seconds from when the reading is done.
nonisolated enum CardMaking {
    /// The line's crossing.
    static let crossing = 1.15
    /// How long a place takes to set after the line has passed.
    static let setting = 0.95
    static let press = 1.65...2.05
    static let edge = 1.55...2.35
    static let length = 2.5

    /// The line goes a little past each side, so it isn't seen to start or stop. 0 to 1 across the card.
    static let margin = 0.08

    /// Where the line is while the card is read: to and fro, slower at each end. A crossing takes 1.4 seconds.
    static func reading(at time: Double) -> Double {
        let part = (1 - cos(time / 1.4 * .pi)) / 2
        return -margin + part * (1 + margin * 2)
    }

    /// The end of a crossing nearest to `time`, so the making starts from the left with the line out of sight.
    static func readingEnds(after time: Double) -> Double { (time / 2.8).rounded(.up) * 2.8 }

    static func line(at time: Double) -> Double { -margin + clamp(time / crossing) * (1 + margin * 2) }

    /// When the line gets to a place across the card.
    static func found(_ x: Double) -> Double { (x + margin) / (1 + margin * 2) * crossing }

    /// A word's way from the card to its place under it, 0 to 1. It rises as the line finds it.
    static func travelled(from x: Double, at time: Double) -> Double {
        let part = clamp((time - found(x) - 0.12) / 0.75)
        return part < 0.5 ? 4 * part * part * part : 1 - pow(-2 * part + 2, 3) / 2
    }

    static func pressed(at time: Double) -> Double { smooth(press, time) }
    static func edged(at time: Double) -> Double {
        clamp((time - edge.lowerBound) / (edge.upperBound - edge.lowerBound))
    }

    private static func smooth(_ range: ClosedRange<Double>, _ time: Double) -> Double {
        let part = clamp((time - range.lowerBound) / (range.upperBound - range.lowerBound))
        return part * part * (3 - 2 * part)
    }

    private static func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }
}

/// Where CREDIT or DEBIT goes when the card doesn't print it: the top right corner, as on kaasu's other cards, or the
/// next place the bank's design leaves free. In parts of the card's size.
nonisolated struct FacePlan: Equatable, Sendable {
    /// Nil when the card prints it, or when there is no room.
    var kind: CGRect?

    /// `marks` are the chip, the contactless sign and Mastercard's circles.
    init(_ reading: CardReading, marks: [CGRect]) {
        guard reading.kindBox == nil else { return }
        let taken = reading.printed + marks
        let size = CGSize(width: 0.2, height: 0.08)
        kind = [CGPoint(x: 0.74, y: 0.07), CGPoint(x: 0.065, y: 0.85), CGPoint(x: 0.74, y: 0.17)]
            .map { CGRect(origin: $0, size: size) }
            .first { place in !taken.contains { $0.intersects(place) } }
    }
}

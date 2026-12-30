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

/// Where kaasu's own words go on the artwork: on places the bank's design leaves free, in parts of the card's size.
nonisolated struct FacePlan: Equatable, Sendable {
    /// The last four digits.
    var number: CGRect
    /// CREDIT or DEBIT, where the card doesn't print it. Nil when it does, or when there is no room.
    var kind: CGRect?

    init(_ reading: CardReading) {
        let printed = reading.printed
        func isFree(_ place: CGRect) -> Bool { !printed.contains { $0.intersects(place) } }
        let size = CGSize(width: 0.32, height: 0.11)
        // Low on the left, where the holder's name was; else where the number was; else anywhere down the left side.
        var places = [CGPoint(x: 0.065, y: 0.8)]
        if let box = reading.numberBox { places.append(CGPoint(x: 0.065, y: min(max(box.midY - 0.055, 0.05), 0.84))) }
        places += [0.68, 0.56, 0.44].map { CGPoint(x: 0.065, y: $0) }
        let frames = places.map { CGRect(origin: $0, size: size) }
        number = frames.first(where: isFree) ?? frames[0]
        if reading.kindBox == nil {
            let corner = CGRect(x: 0.74, y: 0.07, width: 0.2, height: 0.08)
            let low = CGRect(x: 0.74, y: 0.17, width: 0.2, height: 0.08)
            kind = [corner, low].first(where: isFree)
        }
    }
}

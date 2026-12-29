import Foundation

/// An amount in one currency, held in its smallest unit (paise, cents), so adding never picks up a rounding error.
nonisolated struct Money: Hashable, Sendable {
    enum Currency: String, Sendable {
        case rupees = "INR"
        case dollars = "USD"
    }

    var minorUnits: Int
    var currency: Currency = .rupees

    static func rupees(_ whole: Int) -> Money { Money(minorUnits: whole * 100) }
    static func dollars(_ whole: Int) -> Money { Money(minorUnits: whole * 100, currency: .dollars) }

    /// The Indian way of writing it, "₹64,59,170". Whole units for rupees; dollars keep their cents only when there are
    /// some.
    var text: String {
        let hasCents = currency == .dollars && !minorUnits.isMultiple(of: 100)
        let amount = Decimal(abs(minorUnits)) / 100
        let digits = amount.formatted(
            .number.locale(Locale(identifier: currency == .rupees ? "en_IN" : "en_US"))
                .precision(.fractionLength(hasCents ? 2 : 0)))
        let symbol = currency == .rupees ? "₹" : "$"
        return (minorUnits < 0 ? "−" : "") + symbol + digits
    }

    /// `text`, with "≈" in front of an amount that was calculated or estimated.
    func text(estimate: Bool) -> String { (estimate ? "≈ " : "") + text }
}

nonisolated extension Sequence<Money> {
    /// The sum in rupees. Amounts in another currency are converted before they get here.
    var total: Money { reduce(.rupees(0)) { Money(minorUnits: $0.minorUnits + $1.minorUnits) } }
}

import Foundation

/// An amount as an email prints it, in any currency. `Money` has only the two the app shows.
nonisolated struct EmailAmount: Hashable, Sendable {
    /// Paise or cents. Yen have none.
    let minorUnits: Int
    /// "INR".
    let currency: String

    /// Nil for another currency: what it cost in rupees isn't known until the statement says.
    var rupees: Money? { currency == "INR" ? Money(minorUnits: minorUnits) : nil }

    init(minorUnits: Int, currency: String) {
        self.minorUnits = minorUnits
        self.currency = currency
    }

    /// "1,48,076.50" in `currency`. Nil when it isn't exactly a number: nothing is rounded or repaired.
    init?(digits: String, currency: String) {
        let places = Self.places[currency] ?? 2
        let parts = digits.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count <= 2, let head = parts.first else { return nil }
        let groups = head.split(separator: ",", omittingEmptySubsequences: false)
        if groups.count > 1 {
            // 1,48,076 or 148,076. Never 1,5 or 1,48,07.
            guard groups.last?.count == 3, (1...3).contains(groups[0].count),
                groups.dropFirst().dropLast().allSatisfy({ $0.count == 2 || $0.count == 3 })
            else { return nil }
        }
        let whole = groups.joined()
        var part = parts.count == 2 ? String(parts[1]) : ""
        while part.count > places, part.last == "0" { part.removeLast() }
        guard part.count <= places, !whole.isEmpty, whole.count <= 12 else { return nil }
        part += String(repeating: "0", count: places - part.count)
        guard (whole + part).allSatisfy({ $0.isASCII && $0.isNumber }), let units = Int(whole + part) else {
            return nil
        }
        self.init(minorUnits: units, currency: currency)
    }

    private static let places = ["JPY": 0, "KRW": 0, "VND": 0, "KWD": 3, "BHD": 3, "OMR": 3]
}

/// One payment or refund, read from an email.
nonisolated struct EmailSpend: Equatable, Sendable {
    enum Direction: Equatable, Sendable { case spent, refund }
    enum Reader: Equatable, Sendable { case rules, model }

    var amount: EmailAmount
    var direction = Direction.spent
    /// As the email prints it. Nil when it doesn't say.
    var shop: String?
    /// The day printed in the email, or the day it came when it prints none.
    var day: Day
    var isDayPrinted = true
    let received: Date
    /// The end of the card's or account's number, as printed: usually four digits, three from ICICI's accounts.
    var digits: String?
    /// UPI's 12-digit number for the payment. Every email about the payment carries the same one.
    var reference: String?
    var isUPI = false
    /// The date and time as printed, to know an email that was sent twice.
    var stamp: String?
    var source: EmailSender
    /// Who found the shop. The amount, the date and the numbers are always read by plain code.
    var reader = Reader.rules
    /// Every email that tells of it.
    var emails: [BankEmail.ID]
}

/// What came of reading an email.
nonisolated enum EmailReading: Equatable, Sendable {
    /// Every part was read and checked. Only these count in a total.
    case spend(EmailSpend)
    /// For the owner to answer, with what was read so far. It is never counted.
    case review(EmailSpend?, Set<Doubt>)
    case notSpend(Reason)

    enum Reason: Equatable, Sendable {
        case otp, declined, statement, reminder, cardBill, moneyIn, offer, upcoming, request
        /// It names no amount, or none that was paid.
        case noPayment
        /// The on-device model says so, and nothing in the words says otherwise.
        case model
    }

    enum Doubt: Hashable, Sendable {
        case unprovenSender, notFromABank, noShop, oddDate, severalAmounts
        /// It says both that it was paid and that it failed or came back.
        case contradiction
        /// A card's bill, a loan or an investment: maybe not spending.
        case maybeNotSpending
        /// The words are new to the rules, and there is no model, or it couldn't say.
        case unfamiliar
        /// The model and the plain rules don't agree.
        case disagreement
        /// It has words meant for an AI, not for the owner.
        case steering
        /// It may be a payment another email already told of.
        case maybeTwice
    }
}

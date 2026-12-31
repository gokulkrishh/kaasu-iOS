import Foundation

/// What a search in plain words asks for: "food last week" is the kind Food, from Monday to Sunday. It only says which
/// expenses to show. Plain code finds them (`matches`), and adds up.
nonisolated struct SpendFilter: Equatable, Sendable {
    /// Any of these. Empty is every kind.
    var kinds: [Category] = []
    /// Any of these. Empty is every shop.
    var shops: [Shop] = []
    var days: DayRange?
    /// All of these.
    var amounts: [AmountLimit] = []
    var refundsOnly = false

    var isEmpty: Bool { self == SpendFilter() }

    struct Shop: Hashable, Sendable {
        /// The words typed, each of which is in the shop's name.
        let words: [String]
        /// The shop's own name when only one has those words, or the words as typed.
        let name: String

        func matches(_ merchant: String) -> Bool {
            let merchant = SpendWords.plain(merchant)
            return words.allSatisfy { Self.has($0, in: merchant) }
        }

        /// In a phrase, one or two letters have to be a whole word, and up to four the start of one, or "running kit" would
        /// be Blinkit.
        static func has(_ word: String, in merchant: String) -> Bool {
            guard word.count < 5 else { return merchant.contains(word) }
            return merchant.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
                .contains { word.count > 2 ? $0.hasPrefix(word) : $0 == word }
        }
    }

    func matches(_ expense: Expense) -> Bool {
        (kinds.isEmpty || kinds.contains(expense.category))
            && (shops.isEmpty || shops.contains { $0.matches(expense.merchant) })
            && (days?.contains(expense.date) ?? true)
            && amounts.allSatisfy { $0.allows(expense.amount) }
            && (!refundsOnly || expense.amount.minorUnits < 0)
    }

    /// What was understood, for a small line under the field: "Food, 21 to 27 Dec".
    func text(today: Day) -> String {
        var parts: [String] = []
        if refundsOnly { parts.append("Refunds") }
        if !kinds.isEmpty { parts.append(Self.list(kinds.map(\.rawValue))) }
        if !shops.isEmpty { parts.append(Self.list(shops.map(\.name))) }
        if let days { parts.append(days.text(today: today)) }
        parts += amounts.map(\.text)
        // "Food, over ₹1,000", and "Over ₹1,000" by itself.
        return parts.enumerated().map { index, part in
            let isPhrase = ["Over ", "Under ", "Since ", "Up to ", "From ", "Exactly "].contains { part.hasPrefix($0) }
            return index > 0 && isPhrase ? part.prefix(1).lowercased() + part.dropFirst() : part
        }
        .joined(separator: ", ")
    }

    private static func list(_ names: [String]) -> String {
        guard names.count > 2, let last = names.last else { return names.joined(separator: " and ") }
        return names.dropLast().joined(separator: ", ") + " and " + last
    }
}

/// How much a payment has to be. Money that came back is never "under" anything.
nonisolated enum AmountLimit: Hashable, Sendable {
    case over(Money)
    case atLeast(Money)
    case under(Money)
    case atMost(Money)
    case between(Money, Money)
    case exactly(Money)

    func allows(_ amount: Money) -> Bool {
        let paise = amount.minorUnits
        guard paise >= 0 else { return false }
        return switch self {
        case .over(let limit): paise > limit.minorUnits
        case .atLeast(let limit): paise >= limit.minorUnits
        case .under(let limit): paise < limit.minorUnits
        case .atMost(let limit): paise <= limit.minorUnits
        case .between(let low, let high): paise >= low.minorUnits && paise <= high.minorUnits
        // The list shows whole rupees, so ₹1,240.40 is found by 1240.
        case .exactly(let asked): abs(paise - asked.minorUnits) <= 50
        }
    }

    var text: String {
        switch self {
        case .over(let limit): "Over \(limit.text)"
        case .atLeast(let limit): "From \(limit.text)"
        case .under(let limit): "Under \(limit.text)"
        case .atMost(let limit): "Up to \(limit.text)"
        case .between(let low, let high): "\(low.text) to \(high.text)"
        case .exactly(let asked): "Exactly \(asked.text)"
        }
    }
}

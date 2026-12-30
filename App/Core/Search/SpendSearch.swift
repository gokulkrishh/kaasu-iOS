import Foundation

/// What to do with the words typed in a card's search.
///
/// The words as they are come first, as they always have: a shop's name never waits. Only when nothing has them in its name or
/// kind are they read as a phrase, by the rules (`SpendReader`). Only what the rules can't read goes to the model on the iPhone.
nonisolated enum SpendSearch: Equatable, Sendable {
    /// Look for the words themselves. Also when nothing is typed.
    case plain
    case read(SpendFilter)
    /// The rules don't understand all of it. They have the part in `SpendReader.Reading`.
    case unclear(SpendReader.Reading, asksModel: Bool)

    init(_ typed: String, in history: CardHistory, today: Day, firstWeekday: Int) {
        guard typed.contains(where: { !$0.isWhitespace }), history.shown(search: typed).isEmpty else {
            self = .plain
            return
        }
        let reading = SpendReader.read(
            typed, merchants: Set(history.expenses.map(\.merchant)), today: today, firstWeekday: firstWeekday)
        if reading.isWhole {
            self = .read(reading.filter)
        } else {
            // One word nothing has is most likely a shop that isn't on this card, and the model could only guess at it.
            let hasPhrase = typed.split(whereSeparator: \.isWhitespace).count > 1
            self = .unclear(reading, asksModel: hasPhrase && !reading.isBeyondAFilter && !reading.unread.isEmpty)
        }
    }
}

/// The model's answer, before it is checked. It only puts the words into places. What they come to, and which expenses that is,
/// is worked out here.
nonisolated struct SpendHint: Equatable, Sendable {
    /// A kind's name, such as "Food".
    var kind: String?
    var shop: String?
    /// In words the rules know, such as "last week" or "November".
    var when: String?
    var over: Int?
    var under: Int?

    /// With what the rules had read, which stands. Nil when the answer adds nothing that can be trusted.
    func filter(
        completing reading: SpendReader.Reading, typed: String, in history: CardHistory, today: Day, firstWeekday: Int
    ) -> SpendFilter? {
        var filter = reading.filter
        let typed = SpendWords.plain(typed)
        func read(_ words: String?) -> SpendFilter? {
            let reading = words.map {
                SpendReader.read(
                    $0, merchants: Set(history.expenses.map(\.merchant)), today: today, firstWeekday: firstWeekday)
            }
            return reading?.isWhole == true ? reading?.filter : nil
        }
        if filter.kinds.isEmpty, let kind = Category.allCases.first(where: { $0.rawValue == kind }) {
            filter.kinds = [kind]
        }
        // Only a shop that was typed. One that isn't on this card stays, so nothing is found, which is the truth.
        if filter.shops.isEmpty, let shop, !SpendWords.plain(shop).isEmpty, typed.contains(SpendWords.plain(shop)) {
            let words = SpendWords.plain(shop).split(separator: " ").map(String.init)
            filter.shops = [SpendFilter.Shop(words: words, name: shop.capitalized)]
        }
        if filter.days == nil { filter.days = read(when)?.days }
        // A number with figures in it has to be one that was typed. "A few hundred" has none, and is seen in the line.
        if filter.amounts.isEmpty, !typed.contains(where: \.isNumber) {
            if let over, over > 0 { filter.amounts.append(.over(.rupees(over))) }
            if let under, under > 0, under > over ?? 0 { filter.amounts.append(.under(.rupees(under))) }
        }
        return filter == reading.filter ? nil : filter
    }
}

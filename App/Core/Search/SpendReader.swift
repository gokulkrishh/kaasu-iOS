import Foundation

/// Reads a search in plain words with rules alone, with no model: at once, and on every iPhone. It works through the words
/// from the left and takes the longest thing it knows at each: a date, an amount, a kind of spend, a shop.
nonisolated struct SpendReader {
    struct Reading: Equatable, Sendable {
        var filter = SpendFilter()
        /// The words it could make nothing of.
        var unread: [String] = []
        /// "not food", "the biggest": a filter can't say that, and a model asked for one would only get it wrong.
        var isBeyondAFilter = false

        /// All of it was understood, and it asks for something.
        var isWhole: Bool { unread.isEmpty && !isBeyondAFilter && !filter.isEmpty }

        /// All that is left are a few words that may name a kind of spend. With a kind or a shop already read, what is left
        /// is something else, and leaving it out would show the wrong list.
        var isAboutAKind: Bool {
            !unread.isEmpty && unread.count <= 4 && !isBeyondAFilter && filter.kinds.isEmpty && filter.shops.isEmpty
                && unread.allSatisfy { $0.count > 1 && $0.allSatisfy(\.isLetter) }
        }

        /// With the model's answer for the words left over. The rest stays as the rules read it.
        func filter(with kind: Category) -> SpendFilter {
            var filter = filter
            filter.kinds = [kind]
            return filter
        }
    }

    private let words: [String]
    private let today: Day
    private let firstWeekday: Int
    /// The shops' names in plain letters, and as they are written.
    private let shops: [(plain: String, name: String)]
    private var at = 0

    /// `firstWeekday` is 1 for Sunday to 7 for Saturday, as `Calendar.firstWeekday` has it.
    static func read(_ typed: String, merchants: Set<String>, today: Day, firstWeekday: Int) -> Reading {
        var reader = SpendReader(typed, merchants: merchants, today: today, firstWeekday: firstWeekday)
        return reader.read()
    }

    private init(_ typed: String, merchants: Set<String>, today: Day, firstWeekday: Int) {
        shops = merchants.sorted().map { (SpendWords.plain($0), $0) }
        self.today = today
        self.firstWeekday = firstWeekday
        words = Self.split(typed, shops: shops.map(\.plain))
    }

    // MARK: Words

    /// Numbers, words and signs each by themselves: "rs.1,500" is rs and 1500, "10-20" is 10 to 20. A name such as "7eleven"
    /// stays whole when it is one of the shops.
    private static func split(_ typed: String, shops: [String]) -> [String] {
        let text = typed.lowercased()
            .replacing("'s ", with: " ").replacing("\u{2019}s ", with: " ")
        var words: [String] = []
        for piece in SpendWords.plain(text).split(whereSeparator: \.isWhitespace) {
            let piece = String(piece)
            if piece.contains(where: \.isLetter), piece.contains(where: \.isNumber),
                shops.contains(where: { $0.contains(piece) })
            {
                words.append(piece)
            } else {
                words += split(piece: Array(piece))
            }
        }
        return words
    }

    private static func split(piece: [Character]) -> [String] {
        func isDigit(_ index: Int) -> Bool {
            piece.indices.contains(index) && piece[index].isASCII && piece[index].isNumber
        }
        var words: [String] = []
        var index = 0
        while index < piece.count {
            let start = index
            if isDigit(index) {
                var number = ""
                while index < piece.count {
                    if isDigit(index) || (piece[index] == "." && isDigit(index + 1)) {
                        number.append(piece[index])
                    } else if !(piece[index] == "," && isDigit(index + 1)) {
                        break
                    }
                    index += 1
                }
                words.append(number)
            } else if piece[index].isLetter {
                while index < piece.count, piece[index].isLetter { index += 1 }
                words.append(String(piece[start..<index]))
            } else {
                let sign = piece[index]
                index += 1
                switch sign {
                case "-", "–", "—": if isDigit(start - 1), isDigit(index) { words.append("to") }
                case "&": words.append("and")
                case "₹", "$", "<", ">", "=", "+", ",": words.append(String(sign))
                case "/": if isDigit(start - 1), isDigit(index) { words.append("/") }
                default: break
                }
            }
        }
        return words
    }

    private func word(_ ahead: Int = 0) -> String? { words.indices.contains(at + ahead) ? words[at + ahead] : nil }

    private mutating func take(_ options: String...) -> Bool {
        for option in options {
            let wanted = option.split(separator: " ").map(String.init)
            if words[at...].starts(with: wanted) {
                at += wanted.count
                return true
            }
        }
        return false
    }

    /// What `read` makes of the words from here, or nil with nothing taken.
    private mutating func attempt<Found>(_ read: (inout SpendReader) -> Found?) -> Found? {
        let start = at
        if let found = read(&self) { return found }
        at = start
        return nil
    }

    // MARK: The whole search

    private mutating func read() -> Reading {
        var reading = Reading()
        var wasKind = false
        while let word = word() {
            // "Grocery bills" are groceries.
            let isAfterKind = wasKind
            wasKind = false
            if isAfterKind, take("bill", "bills", "shopping") { continue }
            if let days = attempt({ $0.days() }) {
                guard let before = reading.filter.days else {
                    reading.filter.days = days
                    continue
                }
                // "October and November" are one. Two that don't touch can't be.
                if let both = before.joined(with: days) {
                    reading.filter.days = both
                } else {
                    reading.isBeyondAFilter = true
                }
            } else if let limit = attempt({ $0.amount() }) {
                reading.filter.amounts.append(limit)
            } else if let kind = attempt({ $0.kind() }) {
                if !reading.filter.kinds.contains(kind) { reading.filter.kinds.append(kind) }
                wasKind = true
            } else if take("refund", "refunds", "refunded") {
                reading.filter.refundsOnly = true
            } else if SpendWords.beyondAFilter.contains(word) {
                reading.isBeyondAFilter = true
                at += 1
            } else if SpendWords.joiners.contains(word) || SpendWords.filler.contains(word) {
                at += 1
            } else if let shop = shop() {
                if !reading.filter.shops.contains(shop) { reading.filter.shops.append(shop) }
            } else if SpendWords.vague.contains(word) {
                reading.isBeyondAFilter = true
                at += 1
            } else if let kind = misspeltKind() {
                if !reading.filter.kinds.contains(kind) { reading.filter.kinds.append(kind) }
                wasKind = true
            } else {
                reading.unread.append(word)
                at += 1
            }
        }
        return reading
    }

    private mutating func kind() -> Category? {
        for (words, kind, isName) in SpendWords.kinds where self.words[at...].starts(with: words) {
            // A shop with that word in its name is what was meant, unless it is the kind's own name.
            if !isName, words.count == 1, isShop(words[0]) { continue }
            at += words.count
            return kind
        }
        return nil
    }

    private func isShop(_ word: String) -> Bool { shops.contains { SpendFilter.Shop.has(word, in: $0.plain) } }

    /// "Grocries". Not while a shop is spelt like it, which `shop` has looked for by then.
    private mutating func misspeltKind() -> Category? {
        // Under eight letters there are too many real words one letter away: "classes" isn't "glasses".
        guard let word = word(), word.count > 7,
            let near = SpendWords.kinds.first(where: { $0.words.count == 1 && Self.isMisspelt(word, $0.words[0]) })
        else { return nil }
        at += 1
        return near.kind
    }

    /// One letter too many, too few, wrong or swapped, in a word long enough for that to mean nothing else.
    static func isMisspelt(_ typed: String, _ word: String) -> Bool {
        let (typed, word) = (Array(typed), Array(word))
        guard typed.count > 5, word.count > 5, abs(typed.count - word.count) <= 1, typed != word else { return false }
        let start = zip(typed, word).prefix { $0 == $1 }.count
        let (one, other) = (typed.dropFirst(start), word.dropFirst(start))
        return switch typed.count - word.count {
        case 1: one.dropFirst() == other
        case -1: one == other.dropFirst()
        default:
            one.dropFirst() == other.dropFirst()
                || (one.count > 1 && Array(one.prefix(2)) == other.prefix(2).reversed()
                    && one.dropFirst(2) == other.dropFirst(2))
        }
    }

    private mutating func shop() -> SpendFilter.Shop? { shopHere() ?? knownShop() ?? misspeltShop() }

    /// A shop everyone knows that isn't on this card, so nothing is found, which is the truth.
    private mutating func knownShop() -> SpendFilter.Shop? {
        for length in (1...3).reversed() where at + length <= words.count {
            let taken = Array(words[at..<(at + length)])
            let name = taken.joined(separator: " ")
            guard ShopRules.match(name)?.brand == name else { continue }
            at += length
            return SpendFilter.Shop(words: taken, name: name.capitalized)
        }
        return nil
    }

    /// "Decathalon" is Decathlon, when that is on this card.
    private mutating func misspeltShop() -> SpendFilter.Shop? {
        guard let word = word() else { return nil }
        for shop in shops {
            let parts = shop.plain.split(whereSeparator: { !$0.isLetter }).map(String.init)
            guard let part = parts.first(where: { Self.isMisspelt(word, $0) }) else { continue }
            at += 1
            return SpendFilter.Shop(words: [part], name: shop.name)
        }
        return nil
    }

    /// As many words as are together in one shop's name: "Saravana Bhavan" is one, "Amazon Croma" is two.
    private mutating func shopHere() -> SpendFilter.Shop? {
        var taken: [String] = []
        var found = shops
        while let word = word() {
            let left = found.filter { SpendFilter.Shop.has(word, in: $0.plain) }
            guard !left.isEmpty else { break }
            found = left
            taken.append(word)
            at += 1
        }
        // "Big spends" isn't BigBasket.
        guard !taken.isEmpty, taken != ["big"] else { return nil }
        let name = found.count == 1 ? found[0].name : taken.joined(separator: " ").capitalized
        return SpendFilter.Shop(words: taken, name: name)
    }

    // MARK: Amounts

    private mutating func amount() -> AmountLimit? {
        if take("between") {
            guard let low = money(), take("and", "to"), let high = money(), low.minorUnits <= high.minorUnits else {
                return nil
            }
            return .between(low, high)
        }
        if take("more than", "greater than", "higher than", "bigger than", "larger than", "above", "over", "exceeding")
        {
            return money().map(AmountLimit.over)
        }
        if take("around", "about", "roughly", "nearly") {
            return money().map { near in
                let tenth = near.minorUnits / 10
                return .between(Money(minorUnits: near.minorUnits - tenth), Money(minorUnits: near.minorUnits + tenth))
            }
        }
        if take("at least", "minimum", "min", "> =") { return money().map(AmountLimit.atLeast) }
        if take("less than", "lower than", "smaller than", "cheaper than", "below", "under") {
            return money().map(AmountLimit.under)
        }
        if take("at most", "up to", "upto", "maximum", "max", "within", "< =") {
            return money().map(AmountLimit.atMost)
        }
        if take(">") { return money().map(AmountLimit.over) }
        if take("<") { return money().map(AmountLimit.under) }
        // By itself it has to be written in figures.
        let start = at
        guard let low = money() else { return nil }
        let figure = words[start..<at]
        guard
            figure.contains(where: { $0.first?.isNumber == true })
                || (figure.count > 1 && figure.contains { SpendWords.multipliers[$0] != nil })
        else { return nil }
        if take("+", "or more", "and above", "or above", "and more") { return .atLeast(low) }
        if take("or less", "and below", "or below", "and under", "or under") { return .atMost(low) }
        if let high = attempt({ $0.take("to") ? $0.money().flatMap { $0.minorUnits < low.minorUnits ? nil : $0 } : nil }
        ) {
            return .between(low, high)
        }
        // "7 nights" isn't ₹7. A small figure is an amount only when it is written as one.
        let isBare = at - start == 1
        return isBare && low.minorUnits < 3_200 ? nil : .exactly(low)
    }

    /// "₹1,000", "rs 500", "1.5k", "2 lakh", "a thousand".
    private mutating func money() -> Money? {
        let hasSign = take("₹", "rs", "inr")
        var figure: Decimal?
        if let word = word() {
            if word.first?.isNumber == true,
                let number = Decimal(string: word, locale: Locale(identifier: "en_US_POSIX"))
            {
                figure = number
                at += 1
            } else if let number = SpendWords.numbers[word], !hasSign {
                figure = Decimal(number)
                at += 1
            } else if word == "couple", !hasSign {
                figure = 2
                at += 1
                _ = take("of")
            } else if word == "a", self.word(1).map({ SpendWords.multipliers[$0] != nil }) == true {
                at += 1
            }
        }
        while let word = word(), let times = SpendWords.multipliers[word] {
            figure = (figure ?? 1) * times
            at += 1
        }
        // "5 days" and "14/12" aren't money.
        let notMoney: Set<String> = [
            "day", "days", "week", "weeks", "month", "months", "year", "years", "/", "st", "nd", "rd", "th",
        ]
        guard var figure, figure < 10_000_000_000, word().map(notMoney.contains) != true else { return nil }
        if let word = word(), SpendWords.rupees.contains(word) { at += 1 }
        figure *= 100
        return Money(minorUnits: NSDecimalNumber(decimal: figure).intValue)
    }

    // MARK: Days

    private mutating func days() -> DayRange? {
        while take("in", "on", "during", "for", "from", "of", "at", "the", "within") {}
        if take("since") { return piece().map { DayRange(first: $0.first, last: today) } }
        if take("after") { return piece().map { DayRange(first: $0.last?.back(-1), last: today) } }
        if take("before") { return piece().map { DayRange(first: nil, last: $0.first?.back(1)) } }
        if take("until", "till", "upto", "up to") { return piece().map { DayRange(first: nil, last: $0.last) } }
        if take("between") { return range(joinedBy: "and", "to") }
        if let range = attempt({ $0.range(joinedBy: "to", "until", "till") }) { return range }
        // "over the weekend", but "over 2020" is an amount.
        if take("over") {
            while take("the") {}
            guard word()?.first?.isNumber != true else { return nil }
        }
        return piece()
    }

    /// "10 to 20 Dec", "Nov 10 to 20", "Oct to Dec", "28 Dec to 5 Jan".
    /// "October and November" isn't one here: `read` puts those together.
    private mutating func range(joinedBy joiners: String...) -> DayRange? {
        func join(_ reader: inout SpendReader) -> Bool { joiners.contains { reader.take($0) } }
        if let inOneMonth = attempt({ reader -> DayRange? in
            guard let from = reader.dayNumber(), join(&reader), let last = reader.calendarDay(), from <= last.day else {
                return nil
            }
            return DayRange(first: Day(last.year, last.month, from), last: last)
        }) {
            return inOneMonth
        }
        let isYear = word()?.first?.isNumber == true
        let isWeekday = word().map { SpendWords.weekdays[$0] != nil } == true
        guard let start = piece(), join(&self) else { return nil }
        if start.first == start.last, let first = start.first,
            let last = attempt({ reader -> Int? in
                let number = reader.dayNumber()
                return reader.word().map { SpendWords.months[$0] != nil } == true ? nil : number
            })
        {
            guard last >= first.day, let day = Self.day(first.year, first.month, last) else { return nil }
            return DayRange(first: first, last: day)
        }
        guard let end = piece(), var first = start.first, let last = end.last else { return nil }
        // "Nov to Feb" is over the new year. Two years are more likely two amounts, and are read as those.
        if first > last, isWeekday { first = first.back(7) }
        if first > last { first = Day(first.year - 1, first.month, first.day) }
        guard first <= last, !(isYear && start == .year(first.year)) else { return nil }
        return DayRange(first: first, last: last)
    }

    /// One date, or one stretch with a name.
    private mutating func piece() -> DayRange? {
        while take("the") {}
        if take("today") { return .only(today) }
        if take("yesterday") { return .only(today.back(1)) }
        if take("day before yesterday") { return .only(today.back(2)) }
        if take("week before last") {
            let week = weekStart.back(14)
            return DayRange(first: week, last: week.back(-6))
        }
        if let part = attempt({ $0.weekOfMonth() }) { return part }
        if let ago = attempt({ $0.ago() }) { return ago }
        if let day = attempt({ $0.calendarDay() }) { return .only(day) }
        if let named = attempt({ $0.named() }) { return named }
        // "the 14th" is the last one there was.
        if let number = attempt({ reader -> Int? in
            guard let number = reader.dayNumber() else { return nil }
            return ["st", "nd", "rd", "th"].contains(reader.words[reader.at - 1]) ? number : nil
        }) {
            return (0..<3).compactMap { back in
                let month = today.yearMonth.back(back)
                return Self.day(month.year, month.month, number)
            }
            .first { $0 <= today }.map(DayRange.only)
        }
        return attempt { $0.year() }.map(DayRange.year)
    }

    /// "this week", "last 7 days", "last month", "Friday", "November", "last weekend".
    private mutating func named() -> DayRange? {
        let isLast = take("last", "previous")
        let isPast = !isLast && take("past")
        let isThis = !isLast && !isPast && take("this", "current")

        if isLast || isPast {
            let count = attempt { $0.count() }
            // "last 7 days" ends today. "last week" is the calendar's, and "past week" the last 7 days.
            if let count = count ?? (isPast ? 1 : nil) {
                if take("day", "days") { return DayRange(first: today.back(count - 1), last: today) }
                if take("week", "weeks") { return DayRange(first: today.back(count * 7 - 1), last: today) }
                if take("month", "months") {
                    let month = today.yearMonth.back(count)
                    let same = Day(month.year, month.month, min(today.day, month.last.day))
                    return DayRange(first: same.back(-1), last: today)
                }
                if take("year", "years") {
                    let month = YearMonth(year: today.year - count, month: today.month)
                    return DayRange(
                        first: Day(month.year, month.month, min(today.day, month.last.day)).back(-1), last: today)
                }
                return nil
            }
        }
        if isLast || isThis {
            let back = isLast ? 1 : 0
            let week = weekStart.back(back * 7)
            // Up to today, as home and the card's page count it. The days left have nothing in them.
            if take("week") { return DayRange(first: week, last: isLast ? week.back(-6) : today) }
            if take("month") { return .month(today.yearMonth.back(back)) }
            if take("year") { return .year(today.year - back) }
        }
        if take("weekend", "weekends") {
            let saturday = today.back(today.weekday % 7)
            // On a Saturday or a Sunday, "last weekend" is the one before.
            let isNow = today.weekday == 7 || today.weekday == 1
            let start = isLast && isNow ? saturday.back(7) : saturday
            return DayRange(first: start, last: start.back(-1))
        }
        if let word = word(), let weekday = SpendWords.weekdays[word] {
            at += 1
            let back = (today.weekday - weekday + 7) % 7
            return .only(today.back(isLast && back == 0 ? 7 : back))
        }
        if let word = word(), let month = SpendWords.months[word] {
            at += 1
            if let year = attempt({ $0.year() }) { return .month(YearMonth(year: year, month: month)) }
            if take("last year") { return .month(YearMonth(year: today.year - 1, month: month)) }
            _ = take("this year")
            let isNow = isLast && month == today.month
            return .month(YearMonth(year: today.year - (month > today.month || isNow ? 1 : 0), month: month))
        }
        return nil
    }

    /// "first week of December" is its first 7 days.
    private mutating func weekOfMonth() -> DayRange? {
        let isFirst = take("first week of")
        guard isFirst || take("last week of"), let month = named(), let first = month.first, let last = month.last,
            month == .month(first.yearMonth)
        else { return nil }
        return isFirst ? DayRange(first: first, last: first.back(-6)) : DayRange(first: last.back(6), last: last)
    }

    /// "3 days ago" is that day, "2 weeks ago" that week, "a month ago" that month.
    private mutating func ago() -> DayRange? {
        guard let count = take("a", "an") ? 1 : count() else { return nil }
        if take("day ago", "days ago", "days back") { return .only(today.back(count)) }
        if take("week ago", "weeks ago", "weeks back") {
            let start = weekStart.back(count * 7)
            return DayRange(first: start, last: start.back(-6))
        }
        if take("month ago", "months ago", "months back") { return .month(today.yearMonth.back(count)) }
        if take("year ago", "years ago", "years back") { return .year(today.year - count) }
        return nil
    }

    /// "14 Dec", "14th of December 2025", "Dec 14". With no year it is the last one there was.
    private mutating func calendarDay() -> Day? {
        let number: Int
        let month: Int
        if let first = dayNumber() {
            // "14/12" is the 14th of December, as India writes it.
            if take("/") {
                guard let month = word().flatMap({ Int($0) }), (1...12).contains(month) else { return nil }
                at += 1
                return take("/") ? year().flatMap { Self.day($0, month, first) } : latest(month, first)
            }
            _ = take("of")
            guard let word = word(), let named = SpendWords.months[word] else { return nil }
            at += 1
            (number, month) = (first, named)
        } else {
            guard let word = word(), let named = SpendWords.months[word] else { return nil }
            at += 1
            guard let last = dayNumber() else { return nil }
            (number, month) = (last, named)
        }
        _ = take(",")
        if let year = attempt({ $0.year() }) { return Self.day(year, month, number) }
        return latest(month, number)
    }

    /// The last such day there was. The 29th of February isn't there every year.
    private func latest(_ month: Int, _ number: Int) -> Day? {
        (0..<8).compactMap { Self.day(today.year - $0, month, number) }.first { $0 <= today }
    }

    private mutating func dayNumber() -> Int? {
        guard let word = word(), let number = Int(word), (1...31).contains(number) else { return nil }
        at += 1
        _ = take("st", "nd", "rd", "th")
        return number
    }

    private mutating func count() -> Int? {
        // The line under the field says how many days that came to.
        if take("couple of", "couple") { return 2 }
        if take("few") { return 3 }
        guard let word = word(), let count = Int(word) ?? SpendWords.numbers[word], (1...999).contains(count) else {
            return nil
        }
        at += 1
        return count
    }

    /// One of the last ten. Anything else with four figures is an amount, and so is "2025 rupees".
    private mutating func year() -> Int? {
        guard let word = word(), let year = Int(word), (today.year - 10...today.year).contains(year) else { return nil }
        let isAmount = self.word(1).map { SpendWords.rupees.contains($0) || ["to", "+"].contains($0) } ?? false
        guard !isAmount else { return nil }
        at += 1
        return year
    }

    private var weekStart: Day { today.back((today.weekday - firstWeekday + 7) % 7) }

    /// Nil for a day the month doesn't have.
    private static func day(_ year: Int, _ month: Int, _ day: Int) -> Day? {
        (1...YearMonth(year: year, month: month).last.day).contains(day) ? Day(year, month, day) : nil
    }
}

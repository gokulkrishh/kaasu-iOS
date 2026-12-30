import Foundation

/// An email's words, cleaned, with the amounts, dates and numbers in them. All of it is plain code: these are the only
/// values a spend can be made from.
nonisolated struct EmailText: Sendable {
    /// One sentence, or one line of a list.
    struct Sentence: Sendable {
        let text: String
        let amounts: [Found]
    }

    struct Found: Equatable, Sendable {
        let amount: EmailAmount
        /// "available limit", "cashback up to": an amount that wasn't paid.
        let isAside: Bool
    }

    let sentences: [Sentence]
    /// The body in one line, for the rules that know a bank's whole sentence.
    let flat: String

    init(subject: String, body: String) {
        let body = Self.clean(body)
        flat = Self.spaces.removed(from: body)
        // The subject often repeats the amount, so it is only read when the body has none (`EmailReader`).
        sentences = Self.split(body).map { Sentence(text: $0, amounts: Self.amounts(in: $0)) }
        self.subject = Self.spaces.removed(from: Self.clean(subject))
    }

    let subject: String

    var hasAmount: Bool { sentences.contains { !$0.amounts.isEmpty } }

    /// A sentence with those around it, for a list that has its label on another line.
    func around(_ index: Int) -> String {
        sentences[max(0, index - 1)...min(sentences.count - 1, index + 1)].map(\.text).joined(separator: "\n")
    }

    // MARK: Cleaning

    /// The words of an email that only has HTML.
    static func plain(html: String) -> String {
        var text = unread.removed(from: html)
        text = breaks.removed(from: text, with: "\n")
        text = tags.removed(from: text)
        for (code, letter) in entities { text = text.replacingOccurrences(of: code, with: letter) }
        for match in numbered.all(in: text).reversed() {
            let code = match["hex"].flatMap { UInt32($0, radix: 16) } ?? match["ten"].flatMap { UInt32($0) }
            text.replaceSubrange(
                match.range, with: code.flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? " ")
        }
        // Last, or "&amp;lt;" would be read twice.
        return clean(text.replacingOccurrences(of: "&amp;", with: "&"))
    }

    private static let unread = TextPattern(#"<!--[\s\S]*?-->|<(style|script|head|title)\b[\s\S]*?</\1\s*>"#)
    private static let breaks = TextPattern(#"<br\s*/?>|</(?:p|div|tr|li|h[1-6]|table)\s*>"#)
    private static let tags = TextPattern(#"<[^<>]*>"#)
    private static let numbered = TextPattern(#"&#(?:x(?<hex>[0-9a-f]{1,6})|(?<ten>\d{1,7}));"#)
    private static let entities = [
        ("&nbsp;", " "), ("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&apos;", "'"), ("&rsquo;", "’"),
    ]

    private static let spaces = TextPattern(#"\s+"#)
    private static let sideSpaces = TextPattern(#"[^\S\n]+"#)
    private static let links = TextPattern(#"https?://\S+"#)

    /// Without links, characters that don't show, or runs of spaces.
    private static func clean(_ text: String) -> String {
        let seen = String(
            String.UnicodeScalarView(
                text.unicodeScalars.filter { $0.properties.generalCategory != .format }.map {
                    $0 == "\r" ? "\n" : $0
                }))
        return sideSpaces.removed(from: links.removed(from: seen))
    }

    /// At each new line, and after a full stop that ends a sentence: not the one in "Rs. 500" or "no. XX4410".
    private static let ends = TextPattern(#"(?<!\b(?:rs|no|ref|txn|avl|st|dr|mr|ms|info|a/c))[.!?]\s+(?=[A-Z₹*])"#)

    private static func split(_ text: String) -> [String] {
        text.split(separator: "\n").flatMap { line -> [String] in
            let line = String(line)
            var from = line.startIndex
            var parts: [String] = []
            for match in ends.all(in: line) {
                parts.append(String(line[from..<match.range.upperBound]))
                from = match.range.upperBound
            }
            parts.append(String(line[from...]))
            return parts
        }
        .map { $0.trimmingCharacters(in: .whitespaces) }
        .filter { !$0.isEmpty }
    }

    // MARK: Amounts

    private static let currencies: [String: String] = [
        "rs": "INR", "₹": "INR", "rupees": "INR", "us$": "USD", "$": "USD", "€": "EUR", "£": "GBP",
    ]
    private static let mark =
        #"(?:rs\.?|₹|us\$|\$|€|£|\b(?:inr|usd|eur|gbp|aed|sgd|thb|myr|jpy|aud|cad|chf|lkr|idr|vnd|krw|hkd|nzd|kwd|bhd|omr|qar|sar)\b)"#
    /// What an amount looks like, for the rules' own patterns.
    static let amount = mark + #"[:\s]*\d[\d,]*(?:\.\d+)?"#

    private static let money = TextPattern(
        #"(?<![a-z])(?<mark>"# + mark
            + #")(?:[:\s]*inr)?[:\s]*(?<digits>\d[\d,]*(?:\.\d+)?)(?<rough>\s*(?:lakhs?|crores?|lacs?|cr|k)\b)?"#)

    private static let asideBefore = TextPattern(
        #"\b(?:limit|bal|balance|outstanding|due|cashback|up ?to|reward|rewards|worth|save|fee|fees|tax|gst|charges|minimum|over|starting at)\b[^.₹]{0,45}$"#
    )
    private static let asideAfter = TextPattern(#"^\s*(?:cashback|off\b|or more|left\b|reward|per month|a month)"#)

    static func amounts(in sentence: String) -> [Found] {
        money.all(in: sentence).compactMap { match in
            guard match["rough"] == nil, let digits = match["digits"], let mark = match["mark"] else { return nil }
            guard let amount = amount(digits, mark) else { return nil }
            let before = String(sentence[..<match.range.lowerBound])
            let after = String(sentence[match.range.upperBound...])
            return Found(amount: amount, isAside: asideBefore.matches(before) || asideAfter.matches(after))
        }
    }

    /// The one amount in a few words that a rule has already picked out. Without a currency it is rupees.
    static func amount(in words: String) -> EmailAmount? {
        amounts(in: words).first?.amount ?? amount(words, "INR")
    }

    private static func amount(_ digits: String, _ mark: String) -> EmailAmount? {
        let mark = mark.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        // The comma or dot of the sentence: "Rs.500, on".
        let digits = digits.trimmingCharacters(in: CharacterSet(charactersIn: ",."))
        return EmailAmount(digits: digits, currency: currencies[mark] ?? mark.uppercased())
    }

    // MARK: Dates and numbers

    private static let months = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]
    private static let month = #"(?<name>jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*"#
    private static let dates = [
        TextPattern(#"(?<![\d-])(?<y>20\d\d)-(?<m>\d\d)-(?<d>\d\d)(?!\d)"#),
        // The day is first, as every Indian bank writes it. "12/29/26" is no date.
        TextPattern(#"(?<![\d/-])(?<d>\d{1,2})[-/](?<m>\d{1,2})[-/](?<y>20\d\d|\d\d)(?![\d/-])"#),
        TextPattern(#"(?<!\d)(?<d>\d{1,2})(?:st|nd|rd|th)?[-\s]*"# + month + #"[-,\s']*(?<y>20\d\d|\d\d)(?!\d)"#),
        TextPattern(#"\b"# + month + #"\s+(?<d>\d{1,2})(?:st|nd|rd|th)?,?\s+(?<y>20\d\d)(?!\d)"#),
    ]
    private static let clock = TextPattern(#"\b\d{1,2}:\d\d:\d\d\b"#)

    static func days(in text: String) -> [Day] {
        dates.flatMap { $0.all(in: text) }.compactMap { match in
            guard let day = match["d"].flatMap({ Int($0) }), let year = match["y"].flatMap({ Int($0) }) else {
                return nil
            }
            let named = match["name"].flatMap { months.firstIndex(of: $0.lowercased()) }.map { $0 + 1 }
            guard let month = named ?? match["m"].flatMap({ Int($0) }) else { return nil }
            return Day(real: year < 100 ? year + 2000 : year, month, day)
        }
    }

    /// The date with the time to the second, so that two payments of the same amount aren't taken for one.
    static func stamp(in text: String) -> String? {
        guard let day = days(in: text).first, let time = clock.first(in: text)?.whole else { return nil }
        return "\(day.year)-\(day.month)-\(day.day) \(time)"
    }

    private static let ending = TextPattern(
        #"(?:card|a/c|account|acct|debited from)\b[^.;\n]{0,45}?(?:ending(?: in| with)?\s*[x*•]*|\b[x*•]*[x•]|\*+|no\.?\s*:?\s*[x*•]*)\s*(?<end>\d{3,4})(?!\d)"#
    )

    /// The end of the card's or account's number. Nil when there are two and no telling which.
    static func digits(in text: String) -> String? {
        let found = Set(ending.all(in: text).compactMap { $0["end"] })
        return found.count == 1 ? found.first : nil
    }

    /// With its label: a phone number with 91 in front has 12 digits too, and it is in every email's footer.
    private static let upiNumber = TextPattern(
        #"\b(?:ref\w*|rrn|utr|upi|p2[ma])\b[^\d\n]{0,30}(?<!\d)(?<ref>\d{12})(?!\d)"#)
    private static let upi = TextPattern(#"\b(?:upi|vpa|rrn)\b"#)

    static func isUPI(_ text: String) -> Bool { upi.matches(text) }

    static func reference(in text: String) -> String? {
        let found = Set(upiNumber.all(in: text).compactMap { $0["ref"] })
        return found.count == 1 ? found.first : nil
    }
}

nonisolated extension Day {
    /// Nil when there is no such day.
    init?(real year: Int, _ month: Int, _ day: Int) {
        guard (1...12).contains(month) else { return nil }
        let lengths = [31, year.isMultiple(of: 4) ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        guard (1...lengths[month - 1]).contains(day) else { return nil }
        self.init(year, month, day)
    }

    init(_ date: Date, in zone: TimeZone) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(parts.year ?? 0, parts.month ?? 1, parts.day ?? 1)
    }
}

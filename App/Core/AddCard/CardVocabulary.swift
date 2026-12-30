import Foundation

/// The words kaasu knows from the front of a card, and the ones that mark a private line.
nonisolated enum CardWords {
    /// Banks and card issuers: what is printed, and how kaasu writes it. Longer names come before ones they contain.
    private static let banks: [(printed: String, name: String)] = [
        ("HDFC", "HDFC Bank"), ("ICICI", "ICICI Bank"), ("STATE BANK OF INDIA", "SBI"), ("SBI CARD", "SBI Card"),
        ("SBI", "SBI"), ("AXIS", "Axis Bank"), ("KOTAK", "Kotak"), ("IDFC", "IDFC FIRST Bank"),
        ("INDUSIND", "IndusInd Bank"), ("YES BANK", "YES Bank"), ("RBL", "RBL Bank"), ("FEDERAL BANK", "Federal Bank"),
        ("AU SMALL FINANCE", "AU Bank"), ("AU BANK", "AU Bank"), ("BANK OF BARODA", "Bank of Baroda"),
        ("BOBCARD", "BOBCARD"), ("PUNJAB NATIONAL", "PNB"), ("PNB", "PNB"), ("CANARA", "Canara Bank"),
        ("UNION BANK", "Union Bank"), ("INDIAN OVERSEAS", "Indian Overseas Bank"), ("INDIAN BANK", "Indian Bank"),
        ("BANK OF INDIA", "Bank of India"), ("CENTRAL BANK", "Central Bank of India"), ("IDBI", "IDBI Bank"),
        ("BANDHAN", "Bandhan Bank"), ("SOUTH INDIAN BANK", "South Indian Bank"), ("KARUR VYSYA", "KVB"),
        ("CITY UNION", "City Union Bank"), ("TAMILNAD MERCANTILE", "TMB"), ("KARNATAKA BANK", "Karnataka Bank"),
        ("DBS", "DBS Bank"), ("HSBC", "HSBC"), ("STANDARD CHARTERED", "Standard Chartered"), ("CITIBANK", "Citibank"),
        ("CITI", "Citibank"), ("AMERICAN EXPRESS", "American Express"), ("DEUTSCHE", "Deutsche Bank"),
        ("ONECARD", "OneCard"), ("SCAPIA", "Scapia"), ("JUPITER", "Jupiter"), ("NIYO", "Niyo"), ("SLICE", "slice"),
        ("WISE", "Wise"), ("REVOLUT", "Revolut"), ("AIRTEL PAYMENTS", "Airtel Payments Bank"),
        ("PAYTM", "Paytm"), ("BARCLAYS", "Barclays"), ("CHASE", "Chase"),
    ]

    /// Levels the networks give a card. A card may have no other name.
    static let tiers: Set<String> = [
        "PLATINUM", "GOLD", "SILVER", "TITANIUM", "CLASSIC", "SIGNATURE", "INFINITE", "WORLD", "ELITE", "SELECT",
        "BLACK",
        "PREFERRED", "PREMIUM", "STANDARD", "ELECTRON", "RESERVE",
    ]

    /// Words that say what sort of card it is, and nothing of its own name.
    static let plain: Set<String> = [
        "BANK", "BANKS", "LTD", "LIMITED", "CARD", "CARDS", "CREDIT", "DEBIT", "PREPAID", "FOREX", "ATM", "VISA",
        "MASTERCARD", "MASTER", "RUPAY", "MAESTRO", "CIRRUS", "DISCOVER", "DINERS", "CLUB", "INTERNATIONAL", "DOMESTIC",
        "GLOBAL", "CONTACTLESS", "PAY", "WAVE", "TAP", "CHIP", "INDIA", "THE", "OF", "AND", "VALID", "ONLY", "PAYWAVE",
        "PAYPASS", "NCMC", "UPI", "FINANCE", "SMALL",
    ]

    /// Card names seen often enough to be sure they are not a person's.
    private static let products: Set<String> = [
        "MILLENNIA", "REGALIA", "INFINIA", "MONEYBACK", "FREEDOM", "DINERS", "SWIGGY", "TATA", "NEU", "PLUS",
        "SAPPHIRO",
        "CORAL", "RUBYX", "EMERALDE", "AMAZON", "FLIPKART", "MYNTRA", "MAGNUS", "ATLAS", "ACE", "MY", "ZONE", "VISTARA",
        "CASHBACK", "SIMPLYCLICK", "SIMPLYSAVE", "SIMPLY", "CLICK", "SAVE", "PRIME", "AURUM", "WEALTH", "MILLENNIUM",
        "MILES", "REWARDS", "REWARD", "TRAVEL", "BUSINESS", "CORPORATE", "PRIVILEGE", "SAVINGS", "SALARY", "WOMEN",
        "PIXEL", "PLAY", "EASYSHOP", "INDIANOIL", "HPCL", "BPCL", "OCTANE", "IRCTC", "LEAGUE", "ZEN", "MOJO", "WHITE",
        "LIVE", "LEGEND", "PINNACLE", "TIMES", "MAKEMYTRIP", "AIRTEL", "SAMSUNG", "811",
    ]

    static let known: Set<String> = tiers.union(plain).union(products)
        .union(banks.flatMap { $0.printed.split(separator: " ").map(String.init) }).union(["FIRST"])

    /// Words printed beside a date, a CVV or a customer number.
    private static let marks: Set<String> = [
        "VALID", "THRU", "FROM", "UPTO", "EXPIRES", "EXPIRY", "EXP", "MONTH", "YEAR", "MM", "YY", "CVV", "CVC", "CVV2",
        "CID", "MEMBER", "SINCE", "CUSTOMER", "SIGNATORY", "AUTHORISED", "AUTHORIZED", "MR", "MRS", "MS", "DR",
    ]

    /// A line with a number, a date or a word that goes with one.
    static func isPrivate(_ text: String) -> Bool {
        let words = text.uppercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
        if words.contains(where: marks.contains) { return true }
        // "08/31", "08-31", also when the stroke is read as a letter.
        if text.contains(/\d{1,2}\s?[\/\-|lI]\s?\d{2}/) { return true }
        let runs = text.split(separator: " ").map(String.init).filter { !known.contains($0.uppercased()) }.map(digits)
        return runs.contains { $0.count >= 3 } || runs.map(\.count).reduce(0, +) >= 4
    }

    /// The digits in a word, with the letters that raised digits are misread as put right. Empty for a word that is
    /// mostly letters.
    static func digits(in word: String) -> String {
        let count = word.count(where: \.isNumber)
        guard count > 0, count * 2 >= word.count(where: { $0.isLetter || $0.isNumber }) else { return "" }
        let mistaken: [Character: Character] = [
            "O": "0", "o": "0", "D": "0", "Q": "0", "I": "1", "l": "1", "|": "1", "Z": "2", "S": "5", "G": "6",
            "B": "8",
        ]
        return String(word.compactMap { $0.isASCII && $0.isNumber ? $0 : mistaken[$0] })
    }

    /// The bank a line names, as kaasu writes it.
    static func bank(in text: String) -> String? {
        let line = " " + words(text) + " "
        return banks.first {
            line.contains(" \($0.printed) ") || line.contains(" \($0.printed.filter { $0 != " " }) ")
        }?
        .name
    }

    /// The words of a bank's name, to take out of the card's name.
    static func bankWords(_ bank: String?) -> Set<String> {
        guard let bank else { return [] }
        let printed = banks.filter { $0.name == bank }.map(\.printed) + [bank.uppercased()]
        return Set(printed.flatMap { $0.split(separator: " ").map(String.init) })
    }

    static func kind(in words: [String]) -> CreditCard.Kind? {
        if words.contains("PREPAID") || words.contains("FOREX") { return .prepaid }
        switch (words.contains("CREDIT"), words.contains("DEBIT")) {
        case (true, false): return .credit
        case (false, true): return .debit
        default: return nil
        }
    }

    static func network(in words: [String], tier: [String]) -> CreditCard.Network? {
        let all = words.joined()
        let found: CreditCard.Network? =
            if all.contains("RUPAY") { .rupay } else if words.contains("VISA") || all.contains("PAYWAVE") {
                .visa
            } else if all
                .contains("MASTERCARD") || words.contains("MAESTRO")
            { .mastercard } else if all.contains("AMERICANEXPRESS") {
                .americanExpress
            } else if all.contains("DINERSCLUB") {
                .dinersClub
            } else { nil }
        return found?.with(tier: tier)
    }

    /// Whether every word of `part` is in `text`.
    static func says(_ text: String, _ part: String) -> Bool {
        let all = Set(words(text).split(separator: " "))
        let some = words(part).split(separator: " ")
        return !some.isEmpty && some.allSatisfy(all.contains)
    }

    /// Whether the two have a word of three letters or more in common.
    static func shares(_ text: String, with other: String) -> Bool {
        let long = words(other).split(separator: " ").filter { $0.count > 2 }
        return !Set(words(text).split(separator: " ")).isDisjoint(with: long)
    }

    private static func words(_ text: String) -> String {
        text.uppercased().split { !$0.isLetter && !$0.isNumber }.joined(separator: " ")
    }
}

nonisolated extension CreditCard.Network {
    /// With the level printed near its mark: "world" beside Mastercard's.
    func with(tier words: [String]) -> Self {
        switch self {
        case .visa where words.contains("SIGNATURE"): .visaSignature
        case .visa where words.contains("INFINITE"): .visaInfinite
        case .visa where words.contains("PLATINUM"): .visaPlatinum
        case .mastercard where words.contains("WORLD"): .mastercardWorld
        default: self
        }
    }
}

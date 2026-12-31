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
        // The banks' own lines, such as "We understand your world".
        "WE", "UNDERSTAND", "YOUR", "BANKING", "FIRST", "TO", "FOR", "A", "IN", "BY", "WITH", "POWERED", "HUM", "HAI",
        "NA",
        "KHAYAAL", "AAPKA", "DIL", "SE", "OPEN", "LET", "MAKE", "MONEY", "SIMPLE", "ALWAYS", "ON", "ELECTRONIC", "USE",
    ]

    /// Words of card names. A word that isn't on these lists is wiped off the card's picture unless the back prints it too,
    /// so add to them freely, but never a word that is someone's first name.
    private static let products: Set<String> = [
        "MILLENNIA", "REGALIA", "INFINIA", "MONEYBACK", "FREEDOM", "DINERS", "SWIGGY", "TATA", "NEU", "PLUS",
        "SAPPHIRO",
        "CORAL", "RUBYX", "EMERALDE", "AMAZON", "FLIPKART", "MYNTRA", "MAGNUS", "ATLAS", "ACE", "MY", "ZONE", "VISTARA",
        "CASHBACK", "SIMPLYCLICK", "SIMPLYSAVE", "SIMPLY", "CLICK", "SAVE", "PRIME", "AURUM", "WEALTH", "MILLENNIUM",
        "MILES", "REWARDS", "REWARD", "TRAVEL", "BUSINESS", "CORPORATE", "PRIVILEGE", "SAVINGS", "SALARY", "WOMEN",
        "PIXEL", "PLAY", "EASYSHOP", "INDIANOIL", "HPCL", "BPCL", "OCTANE", "IRCTC", "LEAGUE", "ZEN", "MOJO", "WHITE",
        "LIVE", "LEGEND", "PINNACLE", "TIMES", "MAKEMYTRIP", "AIRTEL", "SAMSUNG", "811", "MAHINDRA", "BIZ", "BIZBLACK",
        "BIZGROW", "BIZPOWER", "MARRIOTT", "BONVOY", "INDIGO", "BLUCHIP", "6E", "XL", "PRIVILEGE", "SHOPPERS", "STOP",
        "PHARMEASY", "PAYZAPP", "TITANIUM", "TEENS", "SPECIAL", "GIGA", "MONEY", "BACK", "SAPPHIRE", "RUBYX",
        "PARAKRAM",
        "MANCHESTER", "UNITED", "CHENNAI", "SUPER", "KINGS", "EXPRESSIONS", "HPCL", "ELITE", "APAY", "EMIRATES",
        "SKYWARDS", "CASHBACK", "CLUB", "BPCL", "YATRA", "RAILWAY", "UNNATI", "APOLLO", "RELIANCE", "PHONEPE", "TITAN",
        "ETIHAD", "GUEST", "KRISFLYER", "LANDMARK", "FABINDIA", "PULSE", "GOOGLE", "FLEX", "HORIZON", "OLYMPUS",
        "BURGUNDY", "PRIVATE", "NEO", "REWARDS", "LIC", "SHRIRAM", "FREECHARGE", "SAMSUNG", "PRIORITY", "EASY",
        "ROYALE",
        "ROYAL", "LEAF", "INFINITY", "INDULGE", "VEERA", "SOLITAIRE", "ESSENTIA", "SAVOUR", "PVR", "INOX", "ZOMATO",
        "MOJO", "URBANE", "FORTUNE", "FEAST", "GOLD", "MILLENNIA", "MAYURA", "ASHVA", "WOW", "SWYP", "POWER", "WEALTH",
        "DIAMOND", "EDGE", "MARQUEE", "KIWI", "YES", "RESERV", "KLICK", "BYOC", "ALTURA", "ZENITH", "LIT", "VETTA",
        "IXIGO",
        "NOMO", "SPONT", "SHOPRITE", "WORLDSAFARI", "SAFARI", "NOVIO", "COOKIES", "MONTHLY", "TREATS", "INSIGNIA",
        "MASTER", "FUEL", "SAVER", "ADVANTAGE", "ETERNA", "PREMIER", "EMPOWER", "CMA", "ICAI", "VIKRAM", "YODDHA",
        "EXCLUSIVE", "CASH", "ULTIMATE", "RAPID", "SMART", "DIGI", "DIGITAL", "VIRTUAL", "METAL", "ONE", "PRO", "MAX",
        "ULTRA", "MINI", "LITE", "ACCOUNT", "CURRENT", "FAMILY", "SENIOR", "CITIZEN", "STUDENT", "YOUTH", "JUNIOR",
        "EXPLORER", "VOYAGE", "GLOBE", "TROTTER", "MULTI", "CURRENCY", "MULTICURRENCY", "FOREXPLUS", "REGALIAGOLD",
        "MEMBERSHIP", "GREEN", "CENTURION", "SMARTEARN", "BLUE", "RED", "IMPERIA", "PREFERRED", "CLASSIC",
    ]

    static let known: Set<String> = tiers.union(plain).union(products)
        .union(banks.flatMap { $0.printed.split(separator: " ").map(String.init) }).union(["FIRST"])

    /// Whether banks print this word on cards. Long ones may have one letter misread, and two may be read as one.
    static func isKnown(_ word: String) -> Bool {
        if known.contains(word) { return true }
        if word.count >= 7, known.contains(where: { $0.count >= 7 && isOneOff($0, word) }) { return true }
        return word.indices.contains { cut in
            let (first, second) = (word[..<cut], word[cut...])
            return first.count >= 3 && second.count >= 3 && known.contains(String(first))
                && known.contains(String(second))
        }
    }

    /// Whether one letter changed, added or left out makes one word the other.
    private static func isOneOff(_ one: String, _ other: String) -> Bool {
        guard abs(one.count - other.count) <= 1 else { return false }
        let start = zip(one, other).prefix { $0 == $1 }.count
        let (first, second) = (one.dropFirst(start), other.dropFirst(start))
        if first.count == second.count { return first.dropFirst() == second.dropFirst() }
        return first.count > second.count ? first.dropFirst() == second : first == second.dropFirst()
    }

    /// The words on the back that name the card, such as "Zephyr credit card". Only a short line that says it is a card
    /// counts, never the holder's name, which newer cards have on the back.
    static func named(on back: [PrintedLine]) -> Set<String> {
        let lines = back.filter { line in
            (2...5).contains(line.words.count) && !isPrivate(line.text)
                && !Set(line.words).isDisjoint(with: ["CARD", "CREDITCARD", "DEBITCARD"])
        }
        return Set(lines.flatMap(\.words))
    }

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

    static func network(in words: [String], tier: [String]) -> CreditCard.Network? {
        let all = words.joined()
        let marks: [(isThere: Bool, network: CreditCard.Network)] = [
            (all.contains("RUPAY"), .rupay), (words.contains("VISA") || all.contains("PAYWAVE"), .visa),
            (all.contains("MASTERCARD"), .mastercard), (words.contains("MAESTRO"), .maestro),
            (all.contains("AMERICANEXPRESS"), .americanExpress), (all.contains("DINERSCLUB"), .dinersClub),
        ]
        return marks.first(where: \.isThere)?.network.with(tier: tier)
    }

    /// A network's mark, from what Vision makes of it. They are drawings more than words, so a letter may be off: "V1SA",
    /// "RuPay>", "RuPoy". Only when there is nothing else in it, as a name can hold the same letters.
    static func mark(readAs text: String) -> CreditCard.Network? {
        let likely: [Character: Character] = ["1": "I", "|": "I", "!": "I", "5": "S", "$": "S", "0": "O", "4": "A"]
        let letters = text.uppercased().map { likely[$0] ?? $0 }.filter(\.isLetter)
        if ["VISA", "VLSA", "VISAPLATINUM", "VISASIGNATURE", "VISAINFINITE"].contains(String(letters)) { return .visa }
        let marks: [(String, CreditCard.Network)] = [
            ("RUPAY", .rupay), ("MASTERCARD", .mastercard), ("MAESTRO", .maestro),
            ("AMERICANEXPRESS", .americanExpress), ("DINERSCLUB", .dinersClub),
            ("DINERSCLUBINTERNATIONAL", .dinersClub),
        ]
        return marks.first { mark, _ in
            mark.count == letters.count && zip(mark, letters).count { $0 != $1 } <= 1
        }?.1
    }

    /// A name without its bank's words, the kind and the network. Everyday words stay, as in "Diners Club Black".
    static func own(_ name: String, without bank: String? = nil) -> String {
        let taken = Set(["BANK", "CARD", "CREDIT", "DEBIT", "PREPAID", "VISA", "MASTERCARD", "RUPAY", "MAESTRO"]).union(
            bankWords(bank)
        ).union(
            bank.map { Set(words($0).split(separator: " ").map(String.init)) } ?? [])
        return name.split(separator: " ").filter { !taken.contains(words(String($0))) }.joined(separator: " ")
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

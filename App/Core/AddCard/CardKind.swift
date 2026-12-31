import Foundation

/// Credit, debit or prepaid, from what is printed on a card. It is never guessed: when nothing on the card settles it,
/// the owner is asked.
nonisolated extension CardWords {
    static func kind(in words: [String]) -> CreditCard.Kind? {
        // Letters set wide apart are read one by one: "C R E D I T".
        let all = words + (words.count > 1 ? [words.joined()] : [])
        let kinds = Set(all.compactMap(kind(of:)))
        // "This credit card", "debit or credit": only when it names one.
        if kinds.contains(.prepaid) { return .prepaid }
        return kinds.count == 1 ? kinds.first : nil
    }

    private static func kind(of word: String) -> CreditCard.Kind? {
        let likely: [Character: Character] = ["1": "I", "8": "B", "0": "O"]
        let word = String(word.map { likely[$0] ?? $0 })
        switch word {
        case "FOREX", "FOREXPLUS", "FOREXCARD": return .prepaid
        // Too short for a letter to be off, except an I that is read as an L.
        case "DEBIT", "DEBLT": return .debit
        default: break
        }
        let printed: [(String, CreditCard.Kind)] = [
            ("CREDIT", .credit), ("CREDITCARD", .credit), ("CREDITCARDS", .credit), ("DEBITCARD", .debit),
            ("DEBITCARDS", .debit), ("PREPAID", .prepaid), ("PREPAIDCARD", .prepaid),
        ]
        return printed.first { name, _ in
            name.count == word.count && zip(name, word).count { $0 != $1 } <= 1
        }?.1
    }

    /// What the back says the card is. Its small print can name the other kind too ("not a credit card"), so what names
    /// the card itself counts before the rest: a short line such as "HDFC Bank Credit Card", then "this credit card".
    static func kind(onBack lines: [PrintedLine]) -> CreditCard.Kind? {
        func agreed(_ lines: [PrintedLine]) -> CreditCard.Kind? {
            let kinds = Set(lines.compactMap { kind(in: $0.words) })
            return kinds.count == 1 ? kinds.first : nil
        }
        let titles = lines.filter { $0.words.count <= 5 && !$0.words.contains("NOT") }
        let own = lines.filter { line in
            zip(line.words, line.words.dropFirst()).contains { ["THIS", "YOUR"].contains($0) && kind(of: $1) != nil }
        }
        return agreed(titles) ?? agreed(own) ?? agreed(lines)
    }

    /// Cards that their bank gives out as one kind only, as the banks' own lists had them on 30 December 2026. A name
    /// that is on both a credit and a debit card, such as Millennia, MoneyBack, Coral or Flipkart, must not be here.
    private static let single: [(bank: String, name: [String], kind: CreditCard.Kind)] = [
        ("HDFC Bank", ["REGALIA"], .credit), ("HDFC Bank", ["INFINIA"], .credit), ("HDFC Bank", ["DINERS"], .credit),
        ("HDFC Bank", ["SWIGGY"], .credit), ("HDFC Bank", ["TATA", "NEU"], .credit),
        ("HDFC Bank", ["EASYSHOP"], .debit), ("Axis Bank", ["MAGNUS"], .credit), ("Axis Bank", ["ATLAS"], .credit),
        ("Axis Bank", ["MY", "ZONE"], .credit), ("SBI Card", ["SBI", "CARD"], .credit),
        ("SBI", ["SIMPLYCLICK"], .credit), ("SBI", ["SIMPLYSAVE"], .credit),
        ("ICICI Bank", ["AMAZON", "PAY"], .credit), ("BOBCARD", ["BOBCARD"], .credit),
        ("OneCard", ["ONECARD"], .credit),
    ]

    /// The kind that goes with the card's name, from the words on its front.
    static func kind(named front: [PrintedLine], bank: String?) -> CreditCard.Kind? {
        guard let bank else { return nil }
        let words = Set(front.flatMap(\.words))
        // HDFC's Regalia is a prepaid card too, and then it says so: "Regalia ForexPlus".
        let kinds = Set(single.filter { $0.bank == bank && $0.name.allSatisfy(words.contains) }.map(\.kind))
        return kinds.count == 1 ? kinds.first : nil
    }
}

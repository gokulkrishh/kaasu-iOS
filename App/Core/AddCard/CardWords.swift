import Foundation

#if canImport(CoreGraphics)
    import CoreGraphics
#endif

/// A line of words on a card, as Vision read it, and where it is in parts of the card's width and height from its top
/// left corner.
nonisolated struct PrintedLine: Equatable, Sendable {
    var text: String
    var box: CGRect

    var words: [String] {
        text.uppercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }
}

/// What the card says about itself, for the owner to check. Nil is what couldn't be read: it is asked for, never guessed.
nonisolated struct CardDraft: Equatable, Sendable {
    var bank: String?
    var name: String?
    var kind: CreditCard.Kind?
    var network: CreditCard.Network?
    var lastFour: String?

    /// Enough to go in the wallet. A card may have no name but its bank's, and a network that kaasu doesn't know.
    var isComplete: Bool { bank != nil && kind != nil && lastFour != nil }
}

/// What Apple's on-device model made of the card. It only names what is printed: `CardReader` checks it against the
/// words Vision read.
nonisolated struct CardHint: Equatable, Sendable {
    var bank: String?
    var name: String?
    /// The owner's name as printed, only so that it is wiped.
    var holder: String?
}

/// Everything taken from the two pictures. The full number, the dates and the holder's name are used here to find their
/// places and are not in it.
nonisolated struct CardReading: Equatable, Sendable {
    var draft: CardDraft
    /// The parts of the front that are the owner's alone: number, name, dates, CVV. All of it is wiped.
    var secrets: [CGRect]
    /// The words that stay because they are the bank's design.
    var printed: [CGRect]
    /// Where on the front each part of the draft was read, for the words to rise from.
    var bankBox: CGRect?
    var nameBox: CGRect?
    var kindBox: CGRect?
    var networkBox: CGRect?
    var numberBox: CGRect?
}

/// Sorts a card's words into what the card is and what is private, by plain rules. When it can't tell, it is private.
nonisolated enum CardReader {
    /// `people` are lines that iOS takes for a person's name. `isSure` is false when it isn't clear which way up the card
    /// was. Then where a line stands says nothing, and only words that banks print are kept.
    static func read(
        front: [PrintedLine], back: [PrintedLine], hint: CardHint? = nil, people: Set<String> = [], isSure: Bool = true
    ) -> CardReading {
        let frontNumber = CardNumber.find(in: front)
        let backNumber = CardNumber.find(in: back)
        let number = [frontNumber, backNumber].compactMap(\.self).first { $0.isWhole } ?? frontNumber ?? backNumber
        let sorting = Sorting(
            front: front, number: frontNumber?.box, hint: hint, people: people, isSure: isSure)

        var secrets = sorting.secrets.map(\.box)
        if let frontNumber { secrets.append(frontNumber.isWhole ? frontNumber.box : band(at: frontNumber.box)) }
        // No number read on either side: it may be there unread, so the place the standard gives it (ISO 7811) is wiped.
        if frontNumber == nil, backNumber?.isWhole != true {
            secrets.append(CGRect(x: 0.04, y: 0.53, width: 0.92, height: 0.17))
        }

        let kept = sorting.kept
        let bank = findBank(kept, back, hint)
        let name = findName(kept, bank: bank?.value, hint: hint)
        let kind = findKind(kept, back)
        let network = findNetwork(kept, back, number: number)
        return CardReading(
            draft: CardDraft(
                bank: bank?.value, name: name?.value, kind: kind?.value, network: network?.value,
                lastFour: number?.lastFour),
            secrets: secrets.map(grown), printed: kept.map(\.box), bankBox: bank?.box, nameBox: name?.box,
            kindBox: kind?.box, networkBox: network?.box, numberBox: frontNumber?.box)
    }

    /// The parts of an already wiped picture that still hold something private. Anything read where a wipe was counts,
    /// and so does any line the first reading missed and can't be told to be the bank's.
    static func leftovers(
        in lines: [PrintedLine], after reading: CardReading, hint: CardHint? = nil, people: Set<String> = [],
        isSure: Bool = true
    ) -> [CGRect] {
        let left = lines.filter { line in
            if CardWords.isPrivate(line.text) || reading.secrets.contains(where: { covers($0, line.box, 0.3) }) {
                return true
            }
            if reading.printed.contains(where: { covers($0, line.box, 0.5) }) { return false }
            return !Sorting.isDesign(line, number: reading.numberBox, hint: hint, people: people, isSure: isSure)
        }
        return left.map { grown($0.box) }
    }

    /// Whether `place` has more than `part` of `box` in it.
    private static func covers(_ place: CGRect, _ box: CGRect, _ part: Double) -> Bool {
        let shared = place.intersection(box)
        return !shared.isNull && shared.width * shared.height > box.width * box.height * part
    }

    /// Raised digits throw a shadow and Vision's boxes are tight, so a wipe reaches past them on each side.
    private static func grown(_ box: CGRect) -> CGRect {
        box.insetBy(dx: -max(0.012, box.height * 0.2), dy: -max(0.014, box.height * 0.28))
    }

    /// Only part of the number was read: the rest is somewhere on the same line.
    private static func band(at box: CGRect) -> CGRect {
        CGRect(x: 0.04, y: box.minY, width: 0.92, height: box.height)
    }

    // MARK: What the card is

    private typealias Found<Value> = (value: Value, box: CGRect?)

    private static func findBank(_ front: [PrintedLine], _ back: [PrintedLine], _ hint: CardHint?) -> Found<String>? {
        for line in front {
            if let bank = CardWords.bank(in: line.text) { return (bank, line.box) }
        }
        if let named = hint?.bank {
            if let line = front.first(where: { CardWords.says($0.text, named) }) { return (tidy(named), line.box) }
        }
        // "SAMPLE BANK": a bank that isn't on kaasu's list.
        if let line = front.first(where: { $0.words.count > 1 && $0.words.contains("BANK") }) {
            return (tidy(line.text), line.box)
        }
        // A logo has no words for Vision to read, but the back names its bank. The model's own guess at a logo isn't taken.
        for line in back {
            if let bank = CardWords.bank(in: line.text) { return (bank, nil) }
        }
        return nil
    }

    private static func findName(_ front: [PrintedLine], bank: String?, hint: CardHint?) -> Found<String>? {
        if let named = hint?.name, CardWords.bank(in: named) != named {
            let lines = front.filter { CardWords.shares($0.text, with: named) }
            if !lines.isEmpty, CardWords.says(front.map(\.text).joined(separator: " "), named) {
                return (tidy(named), lines.map(\.box).reduce(CGRect.null) { $0.union($1) })
            }
        }
        // What is left once the bank, the kind and the network are taken out.
        let left = front.compactMap { line -> PrintedLine? in
            let words = line.words.filter { word in
                word.contains(where: \.isLetter) && word.count > 1 && !CardWords.plain.contains(word)
                    && !CardWords.bankWords(bank).contains(word)
            }
            guard !words.isEmpty, !(line.words.contains("BANK") && CardWords.bank(in: line.text) == nil) else {
                return nil
            }
            return PrintedLine(text: words.joined(separator: " "), box: line.box)
        }
        // The largest words, unless they are only a tier of the network's, such as "World".
        let own = left.filter { !$0.words.allSatisfy(CardWords.tiers.contains) }
        guard let main = (own.isEmpty ? left : own).max(by: { $0.box.height < $1.box.height }) else { return nil }
        // "REGALIA" with "GOLD" just under it.
        let under = left.filter { line in
            line != main && line.box.minY > main.box.midY && line.box.minY - main.box.maxY < main.box.height
                && line.box.minX < main.box.maxX && line.box.maxX > main.box.minX
        }
        let lines = [main] + under.prefix(1)
        return (
            tidy(lines.map(\.text).joined(separator: " ")), lines.map(\.box).reduce(CGRect.null) { $0.union($1) }
        )
    }

    /// Only as printed: the model named kinds and networks that were nowhere on the card.
    private static func findKind(_ front: [PrintedLine], _ back: [PrintedLine]) -> Found<CreditCard.Kind>? {
        for line in front {
            if let kind = CardWords.kind(in: line.words) { return (kind, line.box) }
        }
        // The small print names it, but may name the other kind too: only when it is of one mind.
        let kinds = Set(back.compactMap { CardWords.kind(in: $0.words) })
        return kinds.count == 1 ? kinds.first.map { ($0, nil) } : nil
    }

    private static func findNetwork(
        _ front: [PrintedLine], _ back: [PrintedLine], number: CardNumber?
    ) -> Found<CreditCard.Network>? {
        let frontWords = front.flatMap(\.words)
        for line in front {
            if let network = CardWords.network(in: line.words, tier: frontWords) { return (network, line.box) }
        }
        // The number's first digits belong to one network, by the standard, so this is no guess.
        if let network = number?.network { return (network.with(tier: frontWords), nil) }
        for line in back {
            if let network = CardWords.network(in: line.words, tier: frontWords) { return (network, nil) }
        }
        return nil
    }

    /// "REGALIA GOLD" as "Regalia Gold". Words that aren't all capitals keep the bank's own spelling.
    static func tidy(_ text: String) -> String {
        text.split(separator: " ").map { word in
            guard word.count > 3 || CardWords.tiers.contains(String(word)), word == word.uppercased() else {
                return String(word)
            }
            return word.prefix(1) + word.dropFirst().lowercased()
        }.joined(separator: " ")
    }
}

/// The front's lines, sorted into the bank's design and the owner's own details.
nonisolated private struct Sorting {
    var kept: [PrintedLine] = []
    var secrets: [PrintedLine] = []

    init(front: [PrintedLine], number: CGRect?, hint: CardHint?, people: Set<String>, isSure: Bool) {
        for line in front {
            if Self.isDesign(line, number: number, hint: hint, people: people, isSure: isSure) {
                kept.append(line)
            } else {
                secrets.append(line)
            }
        }
    }

    static func isDesign(
        _ line: PrintedLine, number: CGRect?, hint: CardHint?, people: Set<String>, isSure: Bool
    ) -> Bool {
        if CardWords.isPrivate(line.text) { return false }
        let words = line.words.filter { $0.count > 1 }
        // A stray mark or single letter: part of the picture, unless it sits on the number.
        if words.isEmpty { return number.map { !$0.intersects(line.box) } ?? true }
        if words.allSatisfy(CardWords.known.contains) { return true }
        if let holder = hint?.holder, CardWords.shares(line.text, with: holder) { return false }
        if people.contains(line.text) { return false }
        if CardWords.bank(in: line.text) != nil { return true }
        guard isSure else { return line.words.contains("BANK") }
        // The holder's name is under the number, or low on a card with its number on the back.
        if let number { return line.box.midY < number.midY }
        if let name = hint?.name, CardWords.says(name, line.text) { return true }
        return line.box.midY < 0.5
    }
}

/// The card's number, while the card is being read. Only the last four digits leave this file.
nonisolated struct CardNumber: Equatable {
    fileprivate let digits: String
    /// Everything the number covers.
    let box: CGRect
    /// The right count of digits, and they add up (Luhn's check, which every card number passes).
    let isWhole: Bool

    /// Also when one digit was misread and the sum is off, as the owner checks it.
    var lastFour: String? { isWhole || (15...16).contains(digits.count) ? String(digits.suffix(4)) : nil }

    /// By the digits each network's numbers start with.
    var network: CreditCard.Network? {
        guard isWhole, let two = Int(digits.prefix(2)), let three = Int(digits.prefix(3)) else { return nil }
        switch two {
        case 34, 37: return .americanExpress
        case 36, 38, 39: return .dinersClub
        case 40...49: return .visa
        case 51...55, 22...27: return .mastercard
        case 60, 65, 81, 82: return .rupay
        default: return three == 508 ? .rupay : nil
        }
    }

    static func find(in lines: [PrintedLine]) -> CardNumber? {
        let parts = lines.flatMap(parts)
        var best: CardNumber?
        // Along a line, then down a column of four fours, as some banks set it.
        for group in rows(parts) + columns(parts) {
            let digits = group.map(\.digits).joined()
            guard digits.count >= 8 else { continue }
            let box = group.map(\.box).reduce(CGRect.null) { $0.union($1) }
            let number = whole(in: digits, box: box) ?? CardNumber(digits: digits, box: box, isWhole: false)
            if best == nil || (number.isWhole && best?.isWhole == false) { best = number }
        }
        return best
    }

    private struct Part {
        let digits: String
        let box: CGRect
    }

    /// The runs of digits in a line. Each takes the line's box, which is all Vision is asked for.
    private static func parts(_ line: PrintedLine) -> [Part] {
        let digits = line.text.split(separator: " ").map { CardWords.digits(in: String($0)) }
        // A date or a CVV on the same line is not part of the number.
        let groups = digits.filter { $0.count >= 3 }
        return groups.isEmpty ? [] : [Part(digits: groups.joined(), box: line.box)]
    }

    private static func rows(_ parts: [Part]) -> [[Part]] {
        var rows: [[Part]] = []
        for part in parts.sorted(by: { $0.box.midY < $1.box.midY }) {
            if let last = rows.last?.last,
                abs(last.box.midY - part.box.midY) < min(last.box.height, part.box.height) * 0.6
            {
                rows[rows.count - 1].append(part)
            } else {
                rows.append([part])
            }
        }
        return rows.map { $0.sorted { $0.box.minX < $1.box.minX } }
    }

    private static func columns(_ parts: [Part]) -> [[Part]] {
        let fours = parts.filter { $0.digits.count == 4 }.sorted { $0.box.minY < $1.box.minY }
        return fours.map { first in
            Array(fours.filter { abs($0.box.minX - first.box.minX) < 0.03 && $0.box.minY >= first.box.minY }.prefix(4))
        }
        .filter { $0.count == 4 }
    }

    private static func whole(in digits: String, box: CGRect) -> CardNumber? {
        for count in [16, 15, 14, 19] where digits.count >= count {
            for start in 0...(digits.count - count) {
                let run = String(digits.dropFirst(start).prefix(count))
                if addsUp(run) { return CardNumber(digits: run, box: box, isWhole: true) }
            }
        }
        return nil
    }

    private static func addsUp(_ digits: String) -> Bool {
        guard Set(digits).count > 1 else { return false }
        let sum = digits.reversed().enumerated().reduce(0) { sum, digit in
            let value = digit.element.wholeNumberValue ?? 0
            guard !digit.offset.isMultiple(of: 2) else { return sum + value }
            return sum + (value > 4 ? value * 2 - 9 : value * 2)
        }
        return sum.isMultiple(of: 10)
    }
}

/// Which way a card's words read when it lies flat with a long side on top.
nonisolated enum CardTurn: Sendable {
    case none, half
    /// The card is one held upright, and its words read up or down the picture. Named as Apple names a picture's
    /// orientation: its top row is on the left or on the right.
    case left, right

    /// Where a place found in the words' own direction is on the card as it lies. A `half` turn is made to the picture
    /// itself, so nothing is left to work out for it.
    func flat(_ box: CGRect) -> CGRect {
        switch self {
        case .none, .half: box
        case .left: CGRect(x: 1 - box.maxY, y: box.minX, width: box.height, height: box.width)
        case .right: CGRect(x: box.minY, y: 1 - box.maxX, width: box.height, height: box.width)
        }
    }
}

nonisolated extension CardReading {
    func turned(by turn: CardTurn) -> CardReading {
        CardReading(
            draft: draft, secrets: secrets.map(turn.flat), printed: printed.map(turn.flat),
            bankBox: bankBox.map(turn.flat), nameBox: nameBox.map(turn.flat), kindBox: kindBox.map(turn.flat),
            networkBox: networkBox.map(turn.flat), numberBox: numberBox.map(turn.flat))
    }
}

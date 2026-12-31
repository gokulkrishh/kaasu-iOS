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
}

/// Everything taken from the two pictures. The full number, the dates and the holder's name are used here to find their
/// places and are not in it.
nonisolated struct CardReading: Equatable, Sendable {
    var draft: CardDraft
    /// The parts of the front that are the owner's alone: number, name, dates, CVV. Nothing is drawn from them.
    var secrets: [CGRect]
    /// Where the number may stand when it wasn't read on either side.
    var unsure: CGRect?
    /// The words that stay because they are the bank's design.
    var kept: [PrintedLine]
    /// Words that name the card, from its back, so they are told from the owner's when the picture is read again.
    var named: Set<String>
    /// Where on the front each part of the draft was read, for the words to rise from.
    var bankBox: CGRect?
    var nameBox: CGRect?
    var kindBox: CGRect?
    var networkBox: CGRect?
    var numberBox: CGRect?

    var printed: [CGRect] { kept.map(\.box) }
}

/// Sorts a card's words into what the card is and what is private, by plain rules. When it can't tell, it is private.
nonisolated enum CardReader {
    /// `hasMastercard` is whether Mastercard's circles were seen on the front (`Mastercard`), which most cards print
    /// without a word. `mark` is the network whose mark was found on a closer look (`CardWords.mark`), for when nothing
    /// else says it, and `seenKind` the same for credit or debit (`CardWords.kind`). `said` are the words the owner typed for the bank and the card, which may be on it.
    static func read(
        front: [PrintedLine], back: [PrintedLine], hint: CardHint? = nil, hasMastercard: Bool = false,
        mark: CreditCard.Network? = nil, seenKind: CreditCard.Kind? = nil, said: Set<String> = []
    ) -> CardReading {
        let frontNumber = CardNumber.find(in: front)
        let backNumber = CardNumber.find(in: back)
        let named = CardWords.named(on: back).union(said)
        let sorting = Sorting(front: front, number: frontNumber?.box, named: named)

        var secrets = sorting.secrets.map(\.box)
        if let frontNumber { secrets.append(frontNumber.isWhole ? frontNumber.box : band(at: frontNumber.box)) }
        // No number read on either side: it may be there unread, in the place the standard gives it (ISO 7811).
        let isMissing = frontNumber == nil && backNumber?.isWhole != true

        let kept = sorting.kept
        let bank = findBank(kept, back, hint)
        let name = findName(kept, bank: bank?.value, hint: hint)
        let kind = findKind(front, kept: kept, back, bank: bank?.value, seen: seenKind)
        let seen = seenNetwork(kept, hasMastercard: hasMastercard)
        // A number that can't be of the network printed on the card was misread, and so may its last four be.
        let numbers = [frontNumber, backNumber].compactMap(\.self).filter { $0.fits(seen?.value) }
        let number = numbers.first { $0.isWhole } ?? numbers.first { $0.lastFour != nil }
        let network =
            seen
            ?? (numbers.compactMap(\.network).first ?? mark ?? markAlone(on: back)).map {
                ($0.with(tier: kept.flatMap(\.words)), nil)
            }
        return CardReading(
            draft: CardDraft(
                bank: bank?.value, name: name?.value, kind: kind?.value, network: network?.value,
                lastFour: number?.lastFour),
            secrets: secrets.map(grown), unsure: isMissing ? CGRect(x: 0.04, y: 0.53, width: 0.92, height: 0.17) : nil,
            kept: kept, named: named, bankBox: bank?.box, nameBox: name?.box, kindBox: kind?.box,
            networkBox: network?.box, numberBox: frontNumber?.box)
    }

    /// The parts of a drawn card that still hold something private. Anything read where a secret was counts,
    /// and so does any line the first reading missed and can't be told to be the bank's.
    static func leftovers(in lines: [PrintedLine], after reading: CardReading) -> [CGRect] {
        let left = lines.filter { line in
            if CardWords.isPrivate(line.text) || reading.secrets.contains(where: { covers($0, line.box, 0.3) }) {
                return true
            }
            if reading.printed.contains(where: { covers($0, line.box, 0.5) }) { return false }
            return !Sorting.isDesign(line, number: reading.numberBox, named: reading.named)
        }
        return left.map { grown($0.box) }
    }

    /// Whether `place` has more than `part` of `box` in it.
    private static func covers(_ place: CGRect, _ box: CGRect, _ part: Double) -> Bool {
        let shared = place.intersection(box)
        return !shared.isNull && shared.width * shared.height > box.width * box.height * part
    }

    /// Raised digits throw a shadow and Vision's boxes are tight, so a secret reaches past them on each side.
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
        // The model has given the network as the bank ("RuPay"). A bank's name has a word of its own in it.
        if let named = hint?.bank, !CardWords.own(named).isEmpty {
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
        // The model has put the bank and the kind in the name: "Sample Bank Credit Platinum".
        if let named = hint?.name.map({ CardWords.own($0, without: bank) }), !named.isEmpty,
            CardWords.bank(in: named) != named
        {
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

    /// Only as printed: the model named kinds and networks that were nowhere on the card. `seen` was read on a closer
    /// look. A name that is only ever one kind settles it when neither side says it.
    private static func findKind(
        _ front: [PrintedLine], kept: [PrintedLine], _ back: [PrintedLine], bank: String?, seen: CreditCard.Kind?
    ) -> Found<CreditCard.Kind>? {
        for line in kept {
            if let kind = CardWords.kind(in: line.words) { return (kind, line.box) }
        }
        // It may share a line with a date or a name. The line stays private, and the kind isn't.
        let kind =
            front.lazy.compactMap { CardWords.kind(in: $0.words) }.first ?? CardWords.kind(onBack: back) ?? seen
            ?? CardWords.kind(named: kept, bank: bank)
        return kind.map { ($0, nil) }
    }

    /// Whether the words settle the kind, or the card has to be looked at more closely for it.
    static func knowsKind(front: [PrintedLine], back: [PrintedLine]) -> Bool {
        read(front: front, back: back).draft.kind != nil
    }

    /// From the front alone. The back's small print names networks that the card isn't on.
    private static func seenNetwork(_ front: [PrintedLine], hasMastercard: Bool) -> Found<CreditCard.Network>? {
        let words = front.flatMap(\.words)
        for line in front {
            if let network = CardWords.network(in: line.words, tier: words) { return (network, line.box) }
        }
        return hasMastercard ? (CreditCard.Network.mastercard.with(tier: words), nil) : nil
    }

    /// A network's mark by itself on the back, where some cards have it. Its name in a sentence of small print is not one.
    private static func markAlone(on back: [PrintedLine]) -> CreditCard.Network? {
        let marks = Set(back.compactMap { CardWords.mark(readAs: $0.text) })
        return marks.count == 1 ? marks.first : nil
    }

    /// Whether the network is already plain from the front's words or from the number, so that nobody has to look closer.
    static func knowsNetwork(front: [PrintedLine], back: [PrintedLine]) -> Bool {
        front.contains { CardWords.network(in: $0.words, tier: []) != nil }
            || [front, back].contains { CardNumber.find(in: $0)?.network != nil }
    }

    /// "REGALIA GOLD" as "Regalia Gold". Words that aren't all capitals keep the bank's own spelling.
    static func tidy(_ text: String) -> String {
        // A logo beside the words is often read as a dot or a bar.
        text.split(separator: " ").filter { $0.contains { $0.isLetter || $0.isNumber } }.map { word in
            guard word.count > 3 || CardWords.tiers.contains(String(word)), word == word.uppercased() else {
                return String(word)
            }
            return word.prefix(1) + word.dropFirst().lowercased()
        }.joined(separator: " ")
    }
}

/// The front's lines, sorted into the bank's design and the owner's own details.
///
/// A line is the bank's only when its words are ones banks print, or ones the back uses to name the card. Everything else
/// goes. Neither where a line stands nor iOS's own idea of a person's name is enough to go by: a made-up "PRIYA RAMAN"
/// above the number got past both.
nonisolated private struct Sorting {
    var kept: [PrintedLine] = []
    var secrets: [PrintedLine] = []

    init(front: [PrintedLine], number: CGRect?, named: Set<String>) {
        for line in front {
            if Self.isDesign(line, number: number, named: named) { kept.append(line) } else { secrets.append(line) }
        }
    }

    static func isDesign(_ line: PrintedLine, number: CGRect?, named: Set<String>) -> Bool {
        if CardWords.isPrivate(line.text) { return false }
        let words = line.words
        // A stray mark or two, such as the waves of the contactless sign: part of the picture, unless on the number.
        if words.joined().count <= 2 { return number.map { !$0.intersects(line.box) } ?? true }
        if words.allSatisfy({ CardWords.isKnown($0) || named.contains($0) }) { return true }
        // A bank that isn't on kaasu's list.
        return (2...4).contains(words.count) && words.last == "BANK"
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

    /// Whether its first digit is one that network's numbers start with.
    func fits(_ network: CreditCard.Network?) -> Bool {
        guard let network, digits.count >= 13, let first = digits.first else { return true }
        switch network {
        case .visa, .visaPlatinum, .visaSignature, .visaInfinite: return !"2356".contains(first)
        case .mastercard, .mastercardWorld: return !"346".contains(first)
        case .maestro: return "56".contains(first)
        case .rupay: return "3568".contains(first)
        case .americanExpress, .dinersClub: return first == "3"
        }
    }

    /// By the digits each network's numbers start with. They need only be the first ones: the rest of a worn number can
    /// be missing. Where RuPay and Discover share numbers it is RuPay, as the owner is in India.
    var network: CreditCard.Network? {
        guard isWhole || (15...16).contains(digits.count) || startsAtTheLeft, let four = Int(digits.prefix(4)) else {
            return nil
        }
        switch four {
        case 3400...3499, 3700...3799: return .americanExpress
        // Shared with JCB.
        case 3530...3539, 3560...3569: return .rupay
        case 3000...3099, 3600...3699, 3800...3999: return .dinersClub
        case 4000...4999: return .visa
        case 2221...2720, 5100...5599: return .mastercard
        case 5080...5089, 6000...6099, 6500...6599, 8100...8299: return .rupay
        case 5018, 5020, 5038, 5893, 6304, 6759, 6761...6763: return .maestro
        default: return nil
        }
    }

    /// Part of a number across the card, with its first four digits, which stand under the chip.
    private var startsAtTheLeft: Bool { (8...14).contains(digits.count) && box.minX < 0.16 && box.width > 0.3 }

    static func find(in lines: [PrintedLine]) -> CardNumber? {
        let parts = lines.flatMap(parts)
        var best: CardNumber?
        // Along a line, then down a column of four fours, as some banks set it.
        for group in rows(parts) + columns(parts) {
            let groups = group.flatMap(\.groups)
            let digits = groups.joined()
            guard digits.count >= 8 else { continue }
            let box = group.map(\.box).reduce(CGRect.null) { $0.union($1) }
            let number = whole(in: groups, box: box) ?? CardNumber(digits: digits, box: box, isWhole: false)
            if best == nil || (number.isWhole && best?.isWhole == false) { best = number }
        }
        return best
    }

    private struct Part {
        /// As they are set apart on the card.
        let groups: [String]
        let box: CGRect
    }

    /// The runs of digits in a line. Each takes the line's box, which is all Vision is asked for.
    private static func parts(_ line: PrintedLine) -> [Part] {
        let digits = line.text.split(separator: " ").map { CardWords.digits(in: String($0)) }
        // A date or a CVV on the same line is not part of the number.
        let groups = digits.filter { $0.count >= 3 }
        return groups.isEmpty ? [] : [Part(groups: groups, box: line.box)]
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
        let fours = parts.filter { $0.groups.joined().count == 4 }.sorted { $0.box.minY < $1.box.minY }
        return fours.map { first in
            Array(fours.filter { abs($0.box.minX - first.box.minX) < 0.03 && $0.box.minY >= first.box.minY }.prefix(4))
        }
        .filter { $0.count == 4 }
    }

    /// A number starts where a group of digits does and ends where one does. One run in ten adds up by chance, so a run
    /// from the middle of a group is no number.
    private static func whole(in groups: [String], box: CGRect) -> CardNumber? {
        for count in [16, 15, 14, 19] {
            for first in groups.indices {
                var run = ""
                for group in groups[first...] where run.count < count { run += group }
                if run.count == count, addsUp(run) { return CardNumber(digits: run, box: box, isWhole: true) }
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

    /// Where the chip is on the card as it lies (ISO 7816 gives its place), so that nothing of it is copied into a hole.
    /// A card held upright may lie with its chip at either end.
    var chips: [CGRect] {
        let chip = CGRect(x: 0.1, y: 0.31, width: 0.19, height: 0.27)
        let across = CGRect(x: 1 - chip.maxX, y: 1 - chip.maxY, width: chip.width, height: chip.height)
        return self == .left || self == .right ? [chip, across] : [chip]
    }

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
            draft: draft, secrets: secrets.map(turn.flat), unsure: unsure.map(turn.flat),
            kept: kept.map { PrintedLine(text: $0.text, box: turn.flat($0.box)) }, named: named,
            bankBox: bankBox.map(turn.flat), nameBox: nameBox.map(turn.flat), kindBox: kindBox.map(turn.flat),
            networkBox: networkBox.map(turn.flat), numberBox: numberBox.map(turn.flat))
    }
}

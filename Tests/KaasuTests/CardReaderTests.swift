import Foundation
import Testing

@testable import Kaasu

/// Reading a card's words. Every bank card here is made up, and the numbers are ones no bank gives out.
struct CardReaderTests {
    private func line(_ text: String, _ x: Double, _ y: Double, _ width: Double = 0.3, _ height: Double = 0.06)
        -> PrintedLine
    {
        PrintedLine(text: text, box: CGRect(x: x, y: y, width: width, height: height))
    }

    /// With room to spare on every side.
    private func covers(_ wipe: CGRect, _ box: CGRect) -> Bool {
        wipe.minX < box.minX - 0.01 && wipe.maxX > box.maxX + 0.01 && wipe.minY < box.minY - 0.01
            && wipe.maxY > box.maxY + 0.01
    }

    private var front: [PrintedLine] {
        [
            line("SAMPLE BANK", 0.12, 0.1), line("CREDIT", 0.83, 0.11, 0.1, 0.03),
            line("PLATINUM", 0.73, 0.45, 0.2, 0.04),
            line("1234 5678 9012 3452", 0.06, 0.61, 0.58, 0.07), line("VALID THRU 08/31", 0.06, 0.7, 0.16, 0.04),
            line("A SAMPLE", 0.06, 0.85, 0.16, 0.04), line("VISA", 0.8, 0.85, 0.14, 0.09),
        ]
    }

    @Test func aPlainCardIsRead() {
        let reading = CardReader.read(front: front, back: [])
        #expect(
            reading.draft
                == CardDraft(
                    bank: "Sample Bank", name: "Platinum", kind: .credit, network: .visaPlatinum, lastFour: "3452"))
        #expect(reading.draft.isComplete)
        #expect(reading.printed.count == 4)
    }

    /// The number, the date and the name are wiped, each with room to spare. The bank's words are not.
    @Test func whatIsPrivateIsWiped() {
        let reading = CardReader.read(front: front, back: [])
        for secret in [3, 4, 5] {
            #expect(reading.secrets.contains { covers($0, front[secret].box) })
        }
        for design in [0, 1, 2, 6] { #expect(!reading.secrets.contains { $0.intersects(front[design].box) }) }
    }

    /// Nothing that leaves the reader has the number, the date or the holder's name in it.
    @Test func theReadingHoldsNothingPrivate() {
        let said = String(describing: CardReader.read(front: front, back: front))
        for secret in ["1234", "5678", "9012", "08/31", "A SAMPLE"] { #expect(!said.contains(secret)) }
    }

    @Test func theNumberMayBeInPartsOrInAColumn() {
        let parts = [line("1234 5678", 0.06, 0.6, 0.25), line("9012", 0.35, 0.605, 0.1), line("3452", 0.5, 0.6, 0.1)]
        let inParts = CardReader.read(front: parts, back: [])
        #expect(inParts.draft.lastFour == "3452")
        #expect(inParts.secrets.contains { $0.minX < 0.06 && $0.maxX > 0.6 })
        let column = ["1234", "5678", "9012", "3452"].enumerated().map { line($1, 0.1, 0.2 + Double($0) * 0.12, 0.15) }
        #expect(CardReader.read(front: [], back: column).draft.lastFour == "3452")
    }

    /// Raised digits are easily taken for letters.
    @Test func misreadDigitsArePutRight() {
        let reading = CardReader.read(front: [line("I234 S678 9OI2 34S2", 0.06, 0.6)], back: [])
        #expect(reading.draft.lastFour == "3452")
    }

    /// With half the number read, the whole width of its line goes. With none, the place the standard gives it goes.
    @Test func aNumberNotFullyReadIsStillWiped() {
        let half = CardReader.read(front: [line("1234 5678", 0.06, 0.6, 0.25)], back: [])
        #expect(half.draft.lastFour == nil)
        #expect(half.secrets.contains { $0.minX < 0.05 && $0.maxX > 0.95 })
        let none = CardReader.read(front: [line("SAMPLE BANK", 0.1, 0.1)], back: [])
        #expect(none.unsure.map { $0.minX < 0.06 && $0.maxX > 0.86 && $0.minY < 0.58 && $0.maxY > 0.66 } == true)
        // A word the bank printed there is still the bank's.
        let gold = CardReader.read(front: [line("REGALIA", 0.3, 0.46), line("GOLD", 0.31, 0.57)], back: [])
        #expect(gold.printed.count == 2 && gold.secrets.isEmpty)
        #expect(CardReader.leftovers(in: [line("GOLD", 0.31, 0.57)], after: gold).isEmpty)
    }

    /// The number is on the back of many newer cards. Then the front keeps all of its artwork.
    @Test func aNumberOnTheBackLeavesTheFrontAlone() {
        let reading = CardReader.read(
            front: [line("HDFC BANK", 0.05, 0.08), line("MILLENNIA", 0.3, 0.45)],
            back: [line("5555 5555 5555 4444", 0.1, 0.3), line("CVV 123", 0.7, 0.4), line("Debit card", 0.1, 0.9)])
        #expect(reading.secrets.isEmpty)
        #expect(
            reading.draft
                == CardDraft(bank: "HDFC Bank", name: "Millennia", kind: .debit, network: .mastercard, lastFour: "4444")
        )
    }

    /// Both seen on the Mac on made-up cards, 31 December 2026.
    @Test func theModelsNetworkIsNoBankAndItsNameIsOnlyTheName() {
        let rupay = CardReader.read(
            front: [line("TAMARIND", 0.3, 0.4), line("RuPay", 0.8, 0.8)], back: [],
            hint: CardHint(bank: "RuPay", name: "Tamarind"))
        #expect(rupay.draft.bank == nil && rupay.draft.network == .rupay)
        let whole = CardReader.read(
            front: [line("SAMPLE BANK", 0.05, 0.08), line("CREDIT", 0.7, 0.08), line("PLATINUM", 0.7, 0.4)], back: [],
            hint: CardHint(bank: "Sample Bank", name: "Sample Bank Credit Platinum"))
        #expect(whole.draft.bank == "Sample Bank" && whole.draft.name == "Platinum")
        let club = CardReader.read(
            front: [line("HDFC BANK", 0.05, 0.08), line("DINERS CLUB BLACK", 0.3, 0.4)], back: [],
            hint: CardHint(bank: "HDFC Bank", name: "Diners Club Black"))
        #expect(club.draft.name == "Diners Club Black")
        let gold = CardReader.read(
            front: [line("HDFC BANK", 0.05, 0.08), line("REGALIA", 0.3, 0.4), line("GOLD", 0.3, 0.5)], back: [],
            hint: CardHint(bank: "HDFC Bank", name: "HDFC Bank Regalia Gold"))
        #expect(gold.draft.name == "Regalia Gold")
    }

    // MARK: Credit or debit

    /// However it is set and wherever it stands, the card's own word for its kind is taken.
    @Test(arguments: [
        ("CREDIT", CreditCard.Kind.credit), ("C R E D I T", .credit), ("CreditCard", .credit), ("CREDlT", .credit),
        ("CRED1T", .credit), ("World Credit", .credit), ("DEBIT", .debit), ("DEB1T", .debit), ("DEBlT", .debit),
        ("DebitCard", .debit), ("ForexPlus", .prepaid),
    ])
    func theKindIsReadHoweverItIsSet(printed: String, kind: CreditCard.Kind) {
        #expect(CardReader.read(front: [line(printed, 0.8, 0.1)], back: []).draft.kind == kind)
    }

    @Test(arguments: ["EDIT", "DEBUT", "CREDO", "ORBIT", "DEBIT CREDIT", "ACCREDITED"])
    func otherWordsAreNoKind(printed: String) {
        #expect(CardReader.read(front: [line(printed, 0.8, 0.1)], back: []).draft.kind == nil)
    }

    /// Read in one line with something private, which stays private.
    @Test func theKindBesideADateCounts() {
        let reading = CardReader.read(front: [line("VALID THRU 08/31 CREDIT", 0.1, 0.7, 0.6)], back: [])
        #expect(reading.draft.kind == .credit)
        #expect(reading.kindBox == nil && reading.printed.isEmpty && !reading.secrets.isEmpty)
    }

    /// The small print on the back names other kinds of card too.
    @Test func theBackNamesItsOwnKind() {
        let print = line("This debit card is not a credit card and must be returned to the bank", 0.1, 0.8)
        let use = line("Use of this credit card is subject to the terms", 0.1, 0.85)
        let help = line("For lost debit cards call the bank at any hour", 0.1, 0.9)
        #expect(CardReader.read(front: [], back: [print]).draft.kind == nil)
        #expect(CardReader.read(front: [], back: [use, help]).draft.kind == .credit)
        #expect(CardReader.read(front: [], back: [help, line("Zephyr Credit Card", 0.1, 0.7)]).draft.kind == .credit)
        #expect(CardReader.read(front: [], back: [use, line("this debit card", 0.1, 0.7)]).draft.kind == .debit)
    }

    /// Nothing says it, but the bank gives this card out as one kind only. A name on both kinds leaves it open.
    @Test func aNameCanSettleTheKind() {
        func kind(_ front: String..., back: [PrintedLine] = [], seen: CreditCard.Kind? = nil) -> CreditCard.Kind? {
            let lines = front.enumerated().map { line($1, 0.1, 0.1 + 0.2 * Double($0)) }
            return CardReader.read(front: lines, back: back, seenKind: seen).draft.kind
        }
        #expect(kind("HDFC BANK", "REGALIA", "GOLD") == .credit)
        #expect(kind("HDFC BANK", "REGALIA", "ForexPlus") == .prepaid)
        #expect(kind("HDFC BANK", "MILLENNIA") == nil)
        #expect(kind("HDFC BANK", "MILLENNIA", seen: .debit) == .debit)
        #expect(kind("SAMPLE BANK", "REGALIA") == nil)
        // What is printed comes before what the name says.
        #expect(kind("AXIS BANK", "ATLAS", back: [line("Debit Card", 0.1, 0.9)]) == .debit)
    }

    @Test func theModelOnlyNamesWhatIsPrinted() {
        let words = [line("ZEPHYR", 0.3, 0.3), line("J DOE", 0.06, 0.3), line("5555 5555 5555 4444", 0.06, 0.6, 0.6)]
        let hint = CardHint(bank: "Axis", name: "Zephyr")
        let back = [line("Zephyr credit card", 0.1, 0.9), line("J DOE", 0.1, 0.6)]
        let reading = CardReader.read(front: words, back: back, hint: hint)
        // Its bank is printed nowhere, so it is asked for. The network is the number's, and the holder's name goes.
        #expect(
            reading.draft
                == CardDraft(name: "Zephyr", kind: .credit, network: .mastercard, lastFour: "4444"))
        #expect(reading.secrets.contains { covers($0, words[1].box) })
        let wrong = CardReader.read(front: words, back: [], hint: CardHint(bank: "Nowhere Bank", name: "Gold"))
        #expect(wrong.draft.bank == nil && wrong.draft.name != "Gold" && !wrong.draft.isComplete)
    }

    /// The fault the second Simulator run showed: "PRIYA RAMAN", a made-up name printed above the number, was kept and
    /// became the card's name. Where a name stands makes no difference now, nor does the way up the card was read.
    @Test(arguments: [
        "PRIYA RAMAN", "JANE DOE", "A SAMPLE", "UDAY KOTAK", "MAX RAO", "Priya", "S K IYER", "R. GOLD-SEN",
    ])
    func aPersonsNameGoesWhereverItIs(name: String) {
        for y in [0.03, 0.25, 0.53, 0.8] {
            let reading = CardReader.read(
                front: front.filter { $0.text != "A SAMPLE" } + [line(name, 0.4, y)], back: [])
            #expect(reading.secrets.contains { covers($0, line(name, 0.4, y).box) })
            #expect(reading.draft.name == "Platinum" && reading.draft.bank == "Sample Bank")
            #expect(
                CardReader.leftovers(in: [line(name, 0.4, 0.3)], after: CardReader.read(front: front, back: [])).count
                    == 1)
        }
    }

    /// The bank's words stay, also with a letter misread or a space missed.
    @Test(arguments: [
        "REGALIA GOLD", "REGAL1A", "MILLENNlA", "HDFCBANK", "We understand your world", "Kotak Mahindra Bank", "))",
        "811",
    ])
    func theBanksWordsStay(text: String) {
        #expect(CardReader.read(front: [line(text, 0.4, 0.3)], back: []).printed.count == 1)
    }

    /// A bank kaasu doesn't know is left out like a person's name, until the owner says it is the bank.
    @Test func aBankTheOwnerTypesIsKept() {
        let card = [line("NORTHSTAR", 0.05, 0.08), line("PRIYA RAMAN", 0.06, 0.85)]
        #expect(CardReader.read(front: card, back: []).printed.isEmpty)
        let reading = CardReader.read(front: card, back: [], said: ["NORTHSTAR"])
        #expect(reading.printed == [card[0].box])
        #expect(reading.secrets.contains { covers($0, card[1].box) })
        #expect(CardReader.leftovers(in: [card[0]], after: reading).isEmpty)
    }

    @Test func aLogoReadAsADotIsNotInTheBanksName() {
        #expect(CardReader.read(front: [line("• SAMPLE BANK", 0.1, 0.1)], back: []).draft.bank == "Sample Bank")
    }

    @Test(arguments: [
        ("08/31", true), ("VALID FROM", true), ("4021", true), ("CVV", true), ("MEMBER SINCE 19", true),
        ("REGALIA GOLD", false), ("Kotak 811", false), ("world", false), ("HDFC BANK", false),
    ])
    func aLineIsPrivate(text: String, isPrivate: Bool) { #expect(CardWords.isPrivate(text) == isPrivate) }

    @Test func anythingLeftAfterAWipeIsFound() {
        let reading = CardReader.read(front: front, back: [])
        #expect(CardReader.leftovers(in: [front[0], front[2], front[6]], after: reading).isEmpty)
        #expect(CardReader.leftovers(in: [front[0], line("9012", 0.3, 0.62, 0.1)], after: reading).count == 1)
        // Not a number any more, but still where one was.
        #expect(CardReader.leftovers(in: [line("gol", 0.3, 0.62, 0.1)], after: reading).count == 1)
    }

    @Test func aCardNameTakesTheLineUnderIt() {
        let reading = CardReader.read(
            front: [
                line("HDFC BANK", 0.05, 0.08), line("REGALIA", 0.3, 0.45, 0.3, 0.09),
                line("GOLD", 0.31, 0.56, 0.1, 0.05),
            ],
            back: [line("5555 5555 5555 4444", 0.1, 0.3)])
        #expect(reading.draft.name == "Regalia Gold")
    }

    @Test func kaasusWordsKeepOffTheBanks() {
        #expect(FacePlan(CardReader.read(front: front, back: []), marks: []).kind == nil)
        let plain = CardReader.read(front: [line("HDFC BANK", 0.05, 0.08)], back: [])
        #expect(FacePlan(plain, marks: []).kind?.minX == 0.74)
        let busy = CardReader.read(front: [line("REWARDS", 0.7, 0.08)], back: [])
        let mark = CGRect(x: 0.75, y: 0.16, width: 0.2, height: 0.2)
        let moved = FacePlan(busy, marks: [mark])
        #expect(moved.kind.map { !$0.intersects(mark) && !$0.intersects(busy.printed[0]) } == true)
    }

    /// Seen on a real Mastercard, which was called a Visa twice.
    @Test func theNetworkIsTheOneSeenOnTheFront() {
        let front = [line("HDFC BANK", 0.05, 0.08), line("WORLD", 0.8, 0.7)]
        let back = [line("Visa and other marks belong to their owners", 0.1, 0.9)]
        #expect(CardReader.read(front: front, back: back).draft.network == nil)
        let seen = CardReader.read(front: front, back: back, hasMastercard: true)
        #expect(seen.draft.network == .mastercardWorld)
        // A number that can't be a Mastercard's was misread, and is asked for.
        let misread = back + [line("4000 0000 1111 2220", 0.1, 0.3)]
        let doubted = CardReader.read(front: front, back: misread, hasMastercard: true)
        #expect(doubted.draft.network == .mastercardWorld && doubted.draft.lastFour == nil)
    }

    /// Made-up numbers with each network's first digits. The last digit makes them add up.
    @Test(arguments: [
        ("4000 0000 1111 2226", CreditCard.Network.visa), ("5555 5555 5555 4444", .mastercard),
        ("2221 0000 0000 0009", .mastercard), ("6521 0000 0000 0007", .rupay), ("6073 0000 0000 0009", .rupay),
        ("5085 0000 0000 0007", .rupay), ("8172 0000 0000 0005", .rupay), ("3536 0000 0000 0007", .rupay),
        ("6759 0000 0000 0000", .maestro), ("5018 0000 0000 0009", .maestro), ("3782 822463 10005", .americanExpress),
    ])
    func theNumberSaysTheNetwork(number: String, network: CreditCard.Network) {
        let back = [line(number, 0.1, 0.3)]
        #expect(CardReader.read(front: [], back: back).draft.network == network)
        #expect(CardReader.knowsNetwork(front: [], back: back))
    }

    /// A worn number of which only the start was read still says it, and one without its start doesn't.
    @Test func theFirstDigitsAreEnough() {
        func number(_ text: String, x: CGFloat) -> [PrintedLine] {
            [PrintedLine(text: text, box: CGRect(x: x, y: 0.6, width: 0.45, height: 0.07))]
        }
        let start = CardReader.read(front: number("4000 0000 11", x: 0.07), back: [])
        #expect(start.draft.network == .visa && start.draft.lastFour == nil)
        #expect(CardReader.read(front: number("4000 0000 11", x: 0.4), back: []).draft.network == nil)
    }

    @Test func aMarkIsKnownWithALetterOff() {
        let marks = ["VISA": CreditCard.Network.visa, "V1SA": .visa, "RuPay>": .rupay, "RuPoy": .rupay]
        for (text, network) in marks { #expect(CardWords.mark(readAs: text) == network) }
        for text in ["VISHA", "VISAKH RAO", "PAY", "Visa and other marks", "MASTER"] {
            #expect(CardWords.mark(readAs: text) == nil)
        }
        // By itself on the back it counts. In a sentence, or beside another one, it doesn't.
        #expect(CardReader.read(front: [], back: [line("RuPay", 0.8, 0.8)]).draft.network == .rupay)
        let two = [line("RuPay", 0.8, 0.8), line("VISA", 0.1, 0.8)]
        #expect(CardReader.read(front: [], back: two).draft.network == nil)
        #expect(CardReader.read(front: [], back: two, mark: .visa).draft.network == .visa)
    }

    /// "0 1111 2220 ..." adds up by chance one time in ten, so a number starts and ends with a group of digits.
    @Test func aNumberIsNotCutOutOfTheMiddleOfAGroup() {
        // The customer care number stands before it, on the same line.
        let line = line("18001600 5555 5555 5555 4444", 0.1, 0.3)
        let reading = CardReader.read(front: [], back: [line])
        #expect(reading.draft.lastFour == "4444" && reading.draft.network == .mastercard)
        let shifted = CardReader.read(front: [], back: [self.line("9400 0000 1111 22204", 0.1, 0.3)])
        #expect(shifted.draft.network == nil && shifted.draft.lastFour == nil)
    }

    @Test func onlyACompleteCardIsKept() throws {
        var draft = CardDraft(bank: "Sample Bank", kind: .debit, lastFour: "3452")
        let added = try #require(AddedCard(draft: draft, backTone: SIMD3(0.1, 0.2, 0.3)))
        #expect(added.name == "Sample Bank")
        #expect(added.card.due == nil && added.card.network == nil)
        let kept = try JSONDecoder().decode(AddedCard.self, from: JSONEncoder().encode(added))
        #expect(kept == added)
        draft.lastFour = "34"
        #expect(AddedCard(draft: draft, backTone: .zero) == nil)
    }

    /// A card with no statement adds nothing to what is due, and nothing breaks.
    @Test func anAddedCardOwesNothingYet() throws {
        var page = Overview.sample
        let draft = CardDraft(bank: "Sample Bank", kind: .debit, lastFour: "3452")
        let added = try #require(AddedCard(draft: draft, backTone: .zero)).card
        page.cards.append(added)
        #expect(page.cardDues == Overview.sample.cardDues && page.netWorth == Overview.sample.netWorth)
        #expect(page.homePages == Overview.sample.homePages)
        #expect(page.nextBill(for: added) == .rupees(0) && page.history(of: added).expenses.isEmpty)
    }
}

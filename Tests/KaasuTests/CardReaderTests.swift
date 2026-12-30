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
        #expect(none.secrets.contains { $0.contains(CGRect(x: 0.06, y: 0.58, width: 0.8, height: 0.08)) })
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

    @Test func theModelOnlyNamesWhatIsPrinted() {
        let words = [line("ZEPHYR", 0.3, 0.3), line("J DOE", 0.06, 0.3), line("5555 5555 5555 4444", 0.06, 0.6, 0.6)]
        let hint = CardHint(bank: "Axis", name: "Zephyr", holder: "J Doe")
        let reading = CardReader.read(front: words, back: [], hint: hint)
        // Its bank is printed nowhere, so it is asked for. The network is the number's, and the holder's name goes.
        #expect(
            reading.draft
                == CardDraft(name: "Zephyr", network: .mastercard, lastFour: "4444"))
        #expect(reading.secrets.contains { covers($0, words[1].box) })
        let wrong = CardReader.read(front: words, back: [], hint: CardHint(bank: "Nowhere Bank", name: "Gold"))
        #expect(wrong.draft.bank == nil && wrong.draft.name != "Gold" && !wrong.draft.isComplete)
    }

    /// A name above the number, or on a card with no number in front, is found by what it is or where it is.
    @Test func aPersonsNameGoesWhereverItIs() {
        let words = [line("JANE DOE", 0.06, 0.3), line("5555 5555 5555 4444", 0.06, 0.6, 0.6)]
        #expect(CardReader.read(front: words, back: [], people: ["JANE DOE"]).printed.isEmpty)
        #expect(CardReader.read(front: [line("JANE DOE", 0.06, 0.8)], back: []).printed.isEmpty)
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

    /// The fault the Simulator showed: the card taken for upside down, so its holder's name stood above the number. When
    /// the way up isn't clear, a name goes wherever it stands, and the bank's own words stay.
    @Test func whenTheWayUpIsInDoubtOnlyTheBanksWordsStay() {
        let over = front.map { line in
            PrintedLine(
                text: line.text,
                box: CGRect(
                    x: 1 - line.box.maxX, y: 1 - line.box.maxY, width: line.box.width, height: line.box.height))
        }
        let reading = CardReader.read(front: over, back: [], isSure: false)
        #expect(reading.secrets.contains { covers($0, over[5].box) })
        for design in [0, 1, 2, 6] { #expect(reading.printed.contains(over[design].box)) }
        #expect(reading.draft.name == "Platinum")
    }

    /// A line the first reading missed is judged like any other. A second look at the bank's words changes nothing.
    @Test func aNameFoundOnlyAfterTheWipeGoesToo() {
        let reading = CardReader.read(front: front.filter { $0.text != "A SAMPLE" }, back: [])
        #expect(CardReader.leftovers(in: [front[5]], after: reading).count == 1)
        let above = line("JANE DOE", 0.06, 0.3)
        #expect(CardReader.leftovers(in: [above], after: reading, people: ["JANE DOE"]).count == 1)
        #expect(CardReader.leftovers(in: [above], after: reading, isSure: false).count == 1)
        let misread = PrintedLine(text: "SAMPIE BANX", box: front[0].box)
        #expect(CardReader.leftovers(in: [misread], after: reading, isSure: false).isEmpty)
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
        let plan = FacePlan(CardReader.read(front: front, back: []))
        #expect(plan.kind == nil)
        #expect(plan.number.minY > 0.75)
        let busy = CardReader.read(
            front: [line("REWARDS", 0.06, 0.8), line("5555 5555 5555 4444", 0.06, 0.6, 0.6)], back: [])
        let moved = FacePlan(busy)
        #expect(!busy.printed.contains { $0.intersects(moved.number) })
        #expect(moved.kind != nil)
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

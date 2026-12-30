import Testing

@testable import Kaasu

struct OverviewTests {
    let sample = Overview.sample

    @Test func totalsAddUp() {
        #expect(sample.cardDues == .rupees(27_080))
        #expect(sample.banksTotal == .rupees(304_250))
        #expect(sample.investments.map(\.value).total == .rupees(3_352_000))
        #expect(sample.bankAndInvestments == .rupees(3_629_170))
        #expect(sample.netWorth == .rupees(6_459_170))
    }

    /// Net worth is what the page's lines say, less what the wallet says is due.
    @Test func netWorthIsTheSumOfTheLines() {
        let totals = Dictionary(uniqueKeysWithValues: sample.ledger.map { ($0.id, $0.total.minorUnits) })
        let owned = [LedgerLine.Kind.bank, .investments, .things].compactMap { totals[$0] }.reduce(0, +)
        #expect(owned - (totals[.loans] ?? 0) - sample.cardDuesLine.total.minorUnits == sample.netWorth.minorUnits)
    }

    @Test func theMonthsExpensesAddUpToItsTotal() {
        let listed = sample.spending.expenses.filter { $0.date.yearMonth == sample.today.yearMonth }
        #expect(listed.map(\.amount).total == sample.spending.thisMonth)
        #expect(sample.spending.expenses.map(\.date) == sample.spending.expenses.map(\.date).sorted(by: >))
    }

    @Test func theLedgerHasFiveLines() {
        let lines = sample.ledger
        #expect(
            lines.map { "\($0.title) \($0.total.text(estimate: $0.isEstimate))" } == [
                "Bank ≈ ₹3,04,250", "Spent in December ₹48,320", "Investments ≈ ₹33,52,000",
                "Things you own ≈ ₹32,40,000", "Loans ≈ ₹4,10,000",
            ])
        #expect(lines.map(\.items.count) == [3, 5, 7, 2, 1])
        for line in lines + [sample.cardDuesLine] {
            #expect(Set(line.items.map(\.id)).count == line.items.count, "\(line.title)")
            // The page shows only the latest expenses.
            if line.id != .spent { #expect(line.items.map(\.amount).total == line.total, "\(line.title)") }
        }
        #expect(sample.cardDuesLine.items.first?.detail == "Due 12 Jan")
        #expect(lines[1].items.first?.detail == "Today")
    }

    @Test func theLedgersNotes() {
        #expect(
            sample.ledger.map(\.note) == [
                "From alerts, 29 Dec. Wise from a file added 20 Dec, $640.", "₹5,780 below November so far.",
                "Prices from 28 Dec. EPF and PPF are calculated.",
                "Land at what you paid. Estimate today ≈ ₹29,50,000. Car from its insurance, March 2026.",
                "Next EMI 5 Jan, ₹14,200.",
            ])
    }

    @Test func spendingIsComparedWithTheMonthBefore() {
        #expect(sample.spending.thisMonth == .rupees(48_320))
        #expect(sample.spending.comparison == "₹5,780 below November so far")
    }

    @Test func upiWithoutAnAppAsksWhichOne() {
        let asking = sample.spending.expenses.filter(\.needsApp)
        #expect(asking.map(\.merchant) == ["Chennai Metro"])
        #expect(asking.first?.note(today: sample.today) == "Travel · UPI · Yesterday")
        #expect(sample.spending.expenses.first?.note(today: sample.today) == "Food · UPI, Google Pay · Today")
    }

    /// While locked only the rows marked `sourceShowsAmount` or `noteShowsAmount` hide their note, so no other note may name an amount.
    @Test func noVisibleNoteNamesAnAmount() {
        let holdings = sample.investments + sample.things + sample.loans
        let visible =
            holdings.filter { !$0.sourceShowsAmount }.map(\.source) + sample.banks.map(\.source)
            + sample.spending.expenses.map { $0.note(today: sample.today) }
            + sample.reviews.map(\.found)
            + sample.ledger.filter { !$0.noteShowsAmount }.compactMap(\.note)
        for note in visible {
            #expect(!note.contains("₹") && !note.contains("$"), "\(note)")
        }
    }

    @Test(arguments: [(2, false, 2, false), (3, false, 3, false), (5, false, 3, true), (5, true, 5, true)])
    func listsShowThree(count: Int, isOpen: Bool, shown: Int, hasButton: Bool) {
        let fold = Fold(count: count, isOpen: isOpen)
        #expect(fold.shown == shown)
        #expect(fold.hasButton == hasButton)
    }

    @Test func foldSaysHowManyMore() {
        #expect(Fold(count: 7, isOpen: false).label == "Show 4 more")
        #expect(Fold(count: 7, isOpen: true).label == "Show less")
    }
}

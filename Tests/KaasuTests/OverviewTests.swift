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

    /// While locked only the rows marked `sourceShowsAmount` hide their note, so no other note may name an amount.
    @Test func noVisibleNoteNamesAnAmount() {
        let holdings = sample.investments + sample.things + sample.loans
        let visible =
            holdings.filter { !$0.sourceShowsAmount }.map(\.source) + sample.banks.map(\.source)
            + sample.spending.expenses.map { $0.note(today: sample.today) }
            + sample.reviews.map(\.found)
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

import Testing

@testable import Kaasu

struct HomePagesTests {
    let sample = Overview.sample

    @Test func sevenPagesInOrder() {
        #expect(sample.homePages.map(\.id) == HomePage.Kind.allCases)
        #expect(
            sample.homePages.map { "\($0.figure.text(estimate: $0.isEstimate)) / \($0.line.text)" } == [
                "≈ ₹64,59,170 / Net worth up ₹41,300 this month", "₹27,080 / Card dues, next on 12 Jan",
                "₹48,320 / Spent in December, ₹5,780 below November", "≈ ₹3,04,250 / Bank, from alerts on 29 Dec",
                "≈ ₹33,52,000 / Investments, prices from 28 Dec", "≈ ₹32,40,000 / Things you own, land and car",
                "≈ ₹4,10,000 / Loans, next EMI on 5 Jan",
            ])
    }

    @Test func aFallIsSaid() {
        var page = sample
        page.changeThisMonth = .rupees(-900)
        #expect(page.homePages.first?.line.text == "Net worth down ₹900 this month")
    }

    @Test func figuresAreTheLedgersTotals() {
        let figures = Dictionary(uniqueKeysWithValues: sample.homePages.map { ($0.id, $0.figure.minorUnits) })
        let totals = ([sample.cardDuesLine] + sample.ledger).map(\.total.minorUnits)
        let kinds: [HomePage.Kind] = [.cardDues, .bank, .spent, .investments, .things, .loans]
        #expect(kinds.map { figures[$0] } == totals)
        let owned = [HomePage.Kind.bank, .investments, .things].compactMap { figures[$0] }.reduce(0, +)
        let owed = [HomePage.Kind.loans, .cardDues].compactMap { figures[$0] }.reduce(0, +)
        #expect(figures[.netWorth] == owned - owed)
    }

    /// Only the amount part of a line is hidden, so its words may not name one.
    @Test func theWordsNameNoAmount() {
        for line in sample.homePages.map(\.line) {
            #expect(!(line.start + line.end).contains { "₹$".contains($0) }, "\(line.text)")
        }
    }

    @Test func swipesStopAtTheEndsAndATapGoesRound() {
        var caption = HomeCaption()
        caption.swipe(forward: false)
        #expect(caption.page == .netWorth)
        for _ in 0..<9 { caption.swipe(forward: true) }
        #expect(caption.page == .loans)
        caption.tap()
        #expect(caption.page == .netWorth && !caption.wentBack)
    }

    @Test func theCaptionFollowsTheWallet() {
        var caption = HomeCaption()
        caption.swipe(forward: true)
        caption.swipe(forward: true)
        caption.walletChanged(isOpen: true)
        #expect(caption.page == .cardDues && caption.wentBack)
        caption.walletChanged(isOpen: false)
        #expect(caption.page == .spent)

        caption.walletChanged(isOpen: true)
        caption.tap()
        caption.tap()
        caption.walletChanged(isOpen: false)
        #expect(caption.page == .bank)
    }
}

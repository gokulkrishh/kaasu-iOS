import Testing

@testable import Kaasu

struct HomeTilesTests {
    let sample = Overview.sample

    @Test func sixTilesInOrder() {
        #expect(
            sample.homeTiles.map { "\($0.name) \($0.figure.text(estimate: $0.isEstimate))" } == [
                "Card dues ₹27,080", "Spent in Dec ₹48,320", "Bank ≈ ₹3,04,250", "Invested ≈ ₹33,52,000",
                "Things ≈ ₹32,40,000", "Loans ≈ ₹4,10,000",
            ])
    }

    @Test func whichAreEstimates() {
        #expect(sample.homeTiles.filter(\.isEstimate).map(\.id) == [.bank, .investments, .things, .loans])
    }

    /// The month is the data's, not the day's it was written.
    @Test func theMonthIsTheLastOne() {
        var page = sample
        page.spending.months.append(.init(month: YearMonth(year: 2027, month: 1), spent: .rupees(1_200)))
        #expect(page.homeTiles[1].name == "Spent in Jan")
        #expect(page.homeTiles[1].figure == .rupees(1_200))
    }
}

import Testing

@testable import Kaasu

/// Measures like Geist SemiBold's at 23 points.
struct HiddenStarsTests {
    private let stars = HiddenStars(capHeight: 16, inkWidth: 8, inkHeight: 8, cell: 15, before: 1, after: 2)

    @Test func areSevenTenthsOfTheCapitalsAndAtTheirMiddle() {
        #expect(abs(stars.height - 11.2) < 0.001)
        #expect(abs(stars.width - 11.2) < 0.001)
        #expect(abs(stars.rise + stars.height / 2 - 8) < 0.001)
    }

    @Test func standAsFarApartAsFigures() {
        #expect(abs(stars.span - (15 * 3 + 11.2)) < 0.001)
    }

    @Test func endWhereTheFiguresEnd() {
        #expect(abs(stars.start(in: 100, place: .trailing) + stars.span - 98) < 0.001)
        #expect(stars.start(in: 100, place: .leading) == 1)
        #expect(abs(stars.start(in: 100, place: .centre) + stars.span / 2 - 50) < 0.001)
    }

    @Test func reachOutsideASpaceNarrowerThanTheyAre() {
        #expect(stars.start(in: 30, place: .trailing) < 0)
        #expect(stars.start(in: 30, place: .centre) < 0)
        #expect(abs(stars.start(in: 30, place: .trailing) + stars.span - 28) < 0.001)
    }

    @Test func shrinkWithTheAmount() {
        #expect(abs(stars.start(in: 50, place: .trailing, scale: 0.5) + stars.span / 2 - 49) < 0.001)
    }

    @Test func aFontWithNoAsteriskDrawsNone() {
        let none = HiddenStars(capHeight: 16, inkWidth: 0, inkHeight: 0, cell: 15, before: 1, after: 2)
        #expect(none.width == 0)
    }

    @Test(arguments: [
        ("₹18,460", true), ("₹0", true), ("$640.50", true), ("—", false), ("≈ ₹8,400", false), ("−₹4,100", false),
        ("Paid ₹486", false),
    ])
    func onlyATextThatIsOneAmountHasThem(text: String, isOne: Bool) {
        #expect(HiddenText.isOneAmount(text) == isOne)
    }
}

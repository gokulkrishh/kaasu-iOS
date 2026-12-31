import Testing

@testable import Kaasu

struct MoneyTests {
    @Test func rupeesUseIndianGrouping() {
        #expect(Money.rupees(6_459_170).text == "₹64,59,170")
        #expect(Money.rupees(486).text == "₹486")
        #expect(Money.rupees(0).text == "₹0")
        #expect(Money.rupees(-410_000).text == "−₹4,10,000")
        #expect(Money.rupees(10_000_000).text == "₹1,00,00,000")
    }

    @Test func dollarsKeepCentsOnlyWhenThereAreSome() {
        #expect(Money.dollars(7_000).text == "$7,000")
        #expect(Money(minorUnits: 64_050, currency: .dollars).text == "$640.50")
    }

    @Test func estimatesAreMarked() {
        #expect(Money.rupees(840_000).text(estimate: true) == "≈ ₹8,40,000")
        #expect(Money.rupees(840_000).text(estimate: false) == "₹8,40,000")
    }

    @Test(arguments: [
        ("≈ ₹64,59,170", "≈ ****"), ("$7,000 at ₹90.00, 9:00 am", "**** at ****, **** am"),
        // A short and a long amount look the same.
        ("₹8", "****"), ("₹1,00,00,000", "****"),
        // What only ends the number stays, and so do the words.
        ("Paid ₹486.", "Paid ****."), ("−₹4,10,000, so far", "−****, so far"), ("Hidden", "Hidden"),
        ("€ 1,200.50 paid", "**** paid"),
        ("Who was ₹1,250 paid to?", "Who was **** paid to?"),
    ])
    func hiddenTextShowsNoDigitAndNoSize(text: String, hidden: String) {
        #expect(HiddenText.mask(text) == hidden)
    }
}

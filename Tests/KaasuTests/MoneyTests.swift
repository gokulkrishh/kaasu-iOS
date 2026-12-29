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

    @Test func hiddenTextKeepsItsShapeAndNoRealDigit() {
        #expect(HiddenText.mask("≈ ₹64,59,170") == "≈ ₹88,88,888")
        #expect(HiddenText.mask("$7,000 at ₹90.00, 9:00 am") == "$8,888 at ₹88.88, 8:88 am")
    }
}

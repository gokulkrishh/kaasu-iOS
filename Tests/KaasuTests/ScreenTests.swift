import Testing

@testable import Kaasu

/// The card page, Search, Add and Needs review, without their screens.
struct ScreenTests {
    var page = Overview.sample

    @Test func cardPageAddsUp() {
        let regalia = page.cards[0]
        #expect(page.expenses(on: regalia).map(\.amount).total == .rupees(21_340))
        #expect(page.nextBill(for: regalia) == .rupees(8_431))
        #expect(regalia.dueDate.distance(from: page.today) == "in 14 days")
    }

    @Test(arguments: [
        ("Swiggy", 1, 5, 2_721), ("november", 0, 1, 540), ("swiggy december", 0, 4, 2_181), ("Regalia", 1, 7, 21_340),
        ("upi", 0, 3, 1_334), ("  ", 0, 0, 0), ("nobody", 0, 0, 0),
    ])
    func searchFinds(typed: String, cards: Int, expenses: Int, total: Int) {
        let found = page.search(typed)
        #expect(found.cards.count == cards)
        #expect(found.expenses.count == expenses)
        #expect(found.total == .rupees(total))
    }

    @Test(arguments: [
        ("₹1120000", "₹11,20,000"), ("320", "₹320"), ("₹", ""), ("000", ""), ("12a3", "₹123"), ("௧௨", "₹12"),
    ])
    func rupeesAreTidiedAsTyped(typed: String, tidy: String) {
        #expect(RupeeInput.tidy(typed) == tidy)
        #expect(RupeeInput.tidy(tidy) == tidy)
    }

    @Test(arguments: [
        ("Tea and snacks", Category.food), ("Auto to work", .travel), ("Something", .other), ("", .other),
    ])
    func categoryIsPicked(text: String, category: Category) {
        #expect(Category.guess(for: text) == category)
    }

    @Test mutating func anExpenseGoesInItsPlaceAndItsMonth() {
        let before = page.spending.thisMonth.minorUnits
        page.addExpense(expense(.rupees(320), on: Day(2026, 12, 23)))
        #expect(page.spending.thisMonth.minorUnits == before + 32_000)
        #expect(page.spending.expenses.map(\.date) == page.spending.expenses.map(\.date).sorted(by: >))
        page.addExpense(expense(.rupees(100), on: Day(2020, 1, 1)))
        #expect(page.spending.thisMonth.minorUnits == before + 32_000)
    }

    @Test mutating func cashExpensesComeOffTheCash() {
        let before = page.netWorth.minorUnits
        page.setCash(.rupees(4_000), keptIn: "Purse")
        page.addExpense(expense(.rupees(320), on: page.today), isCash: true)
        page.addExpense(expense(.rupees(500), on: Day(2026, 12, 20)), isCash: true)
        #expect(page.things.last?.value == .rupees(3_680))
        #expect(page.netWorth.minorUnits == before + 368_000)
        page.setCash(.rupees(5_000), keptIn: "purse")
        #expect(page.things.filter { $0.name == "Cash" }.map(\.value) == [.rupees(5_000)])
    }

    @Test mutating func aCarBoughtThisMonthCountsAsSpending() {
        let before = page.spending.thisMonth.minorUnits
        page.addCar("", paid: .rupees(1_120_000), bought: Day(2026, 12, 2), insuredFor: .rupees(1_000_000))
        #expect(page.things.last?.name == "Car")
        #expect(page.things.last?.value == .rupees(1_000_000))
        #expect(page.spending.thisMonth.minorUnits == before + 112_000_000)
        page.addCar("Old one", paid: .rupees(300_000), bought: Day(2019, 5, 2), insuredFor: nil)
        #expect(page.spending.thisMonth.minorUnits == before + 112_000_000)
        #expect(page.things.last?.value == .rupees(300_000))
    }

    @Test mutating func landCountsAtWhatWasPaid() {
        page.addLand(in: "Salem", paid: .rupees(900_000), bought: nil, worthNow: .rupees(1_200_000))
        #expect(page.things.last?.value == .rupees(900_000))
        #expect(page.things.last?.detail == "Estimate ≈ ₹12,00,000")
    }

    @Test mutating func aLoanComesOffNetWorth() {
        let before = page.netWorth.minorUnits
        page.addLoan("", left: .rupees(50_000), terms: LoanTerms(emi: .rupees(5_000), paidOn: 5, yearlyInterest: nil))
        #expect(page.netWorth.minorUnits == before - 5_000_000)
        #expect(page.loans.last?.source == "Next EMI 5 Jan")
    }

    @Test(arguments: [
        ("a", ReviewItem.Answer.named("Tea stall"), 1_250), ("a", .second, 0), ("b", .first, 0), ("c", .first, 0),
        ("c", .second, 10_800), ("d", .first, 0), ("d", .second, 5_000), ("e", .second, 0),
    ])
    func anAnswerCountsOnlyWhatWasSpent(id: String, answer: ReviewItem.Answer, spent: Int) {
        var page = page
        let before = page.spending.thisMonth.minorUnits
        page.answer(id, answer)
        #expect(page.reviews.count == 4)
        #expect(page.spending.thisMonth.minorUnits == before + spent * 100)
    }

    private func expense(_ amount: Money, on date: Day) -> Expense {
        Expense(
            id: "new-\(amount.minorUnits)", merchant: "Tea", category: .food, paidWith: "Cash", date: date,
            amount: amount)
    }
}

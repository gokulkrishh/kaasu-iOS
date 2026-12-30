import Testing

@testable import Kaasu

/// The card page, Search and Needs review, without their screens.
struct ScreenTests {
    var page = Overview.sample

    @Test func cardPageAddsUp() {
        let regalia = page.cards[0]
        #expect(page.expenses(on: regalia).map(\.amount).total == .rupees(21_340))
        #expect(page.nextBill(for: regalia) == .rupees(8_431))
        #expect(regalia.dueDate?.distance(from: page.today) == "in 14 days")
    }

    @Test(arguments: [
        ("Swiggy", 1, 5, 2_721), ("november", 0, 9, 14_964), ("swiggy december", 0, 4, 2_181),
        ("Regalia", 1, 15, 35_764),
        ("upi", 0, 3, 1_334), ("  ", 0, 0, 0), ("nobody", 0, 0, 0),
    ])
    func searchFinds(typed: String, cards: Int, expenses: Int, total: Int) {
        let found = page.search(typed)
        #expect(found.cards.count == cards)
        #expect(found.expenses.count == expenses)
        #expect(found.total == .rupees(total))
    }

    @Test(arguments: [
        ("Tea and snacks", Category.food), ("Auto to work", .travel), ("Something", .other), ("", .other),
    ])
    func categoryIsPicked(text: String, category: Category) {
        #expect(Category.guess(for: text) == category)
    }

    @Test mutating func anExpenseGoesInItsPlaceAndItsMonth() {
        let before = page.spending.thisMonth.minorUnits
        page.spending.add(expense(.rupees(320), on: Day(2026, 12, 23)))
        #expect(page.spending.thisMonth.minorUnits == before + 32_000)
        #expect(page.spending.expenses.map(\.date) == page.spending.expenses.map(\.date).sorted(by: >))
        page.spending.add(expense(.rupees(100), on: Day(2020, 1, 1)))
        #expect(page.spending.thisMonth.minorUnits == before + 32_000)
    }

    @Test(arguments: [
        ("a", ReviewItem.Answer.named("Tea stall"), 1_250), ("a", .second, 0), ("b", .first, 0), ("c", .first, 0),
        ("c", .second, 10_800), ("d", .first, 0), ("d", .second, 5_000),
    ])
    func anAnswerCountsOnlyWhatWasSpent(id: String, answer: ReviewItem.Answer, spent: Int) {
        var page = page
        let before = page.spending.thisMonth.minorUnits
        page.answer(id, answer)
        #expect(page.reviews.count == 3)
        #expect(page.spending.thisMonth.minorUnits == before + spent * 100)
    }

    private func expense(_ amount: Money, on date: Day) -> Expense {
        Expense(
            id: "new-\(amount.minorUnits)", merchant: "Tea", category: .food, paidWith: "Cash", date: date,
            amount: amount)
    }
}

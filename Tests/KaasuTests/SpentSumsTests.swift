import Testing

@testable import Kaasu

struct SpentSumsTests {
    let sample = Overview.sample
    private let sunday = 1
    private let monday = 2

    private func sums(_ today: Day? = nil, from first: Int) -> [Int] {
        let sums = SpentSums(sample.spending.expenses, today: today ?? sample.today, firstWeekday: first)
        return [sums.today, sums.week, sums.month].map { $0.minorUnits / 100 }
    }

    @Test func theSampleDay() {
        #expect(sums(from: sunday) == [2_418, 4_445, 48_320])
        #expect(sums(from: monday) == [2_418, 3_266, 48_320])
        #expect(sums(from: sunday)[2] == sample.spending.thisMonth.minorUnits / 100)
    }

    @Test func aDayWithNothingSpent() {
        #expect(sums(Day(2026, 12, 30), from: sunday) == [0, 4_445, 48_320])
    }

    /// The week began in the month before, so it is more than the month.
    @Test func theStartOfAMonth() {
        #expect(sums(Day(2027, 1, 2), from: sunday) == [0, 4_445, 0])
    }

    /// 29 Dec 2026 is a Tuesday.
    @Test func theWeeksFirstDay() {
        #expect(sums(from: 3) == [2_418, 2_418, 48_320])
    }

    /// The same three sums, over one card's own expenses.
    @Test(arguments: [
        ("regalia", [1_932, 1_932, 21_340]), ("millennia", [0, 1_179, 1_179]), ("swiggy", [0, 0, 1_695]),
    ])
    func oneCard(id: String, expected: [Int]) throws {
        let card = try #require(sample.cards.first { $0.id == id })
        let sums = try #require(sample.spent(on: card, firstWeekday: sunday))
        #expect([sums.today, sums.week, sums.month].map { $0.minorUnits / 100 } == expected)
    }

    @Test func aCardWithNoExpensesHasNoSums() throws {
        var bare = sample
        bare.spending.expenses = []
        #expect(bare.spent(on: try #require(bare.cards.first), firstWeekday: sunday) == nil)
    }

    @Test func tomorrowCountsNowhere() {
        var expenses = sample.spending.expenses
        expenses.append(
            Expense(
                id: "tomorrow", merchant: "Made up", category: .food, date: Day(2026, 12, 30), amount: .rupees(999)))
        #expect(
            SpentSums(expenses, today: sample.today, firstWeekday: sunday)
                == SpentSums(sample.spending.expenses, today: sample.today, firstWeekday: sunday))
    }
}

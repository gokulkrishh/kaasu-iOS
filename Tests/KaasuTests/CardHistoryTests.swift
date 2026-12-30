import Testing

@testable import Kaasu

struct CardHistoryTests {
    private func history(_ card: String) throws -> CardHistory {
        let overview = Overview.sample
        return overview.history(of: try #require(overview.cards.first { $0.id == card }))
    }

    private func names(_ expenses: [Expense]) -> [String] { expenses.map(\.merchant) }

    @Test func itHasEveryMonthNewestFirst() throws {
        let swiggy = try history("swiggy")
        #expect(swiggy.expenses.map(\.date.short) == ["21 Dec", "16 Dec", "8 Dec", "28 Nov"])
        #expect(names(try history("millennia").expenses) == ["Airtel"])
    }

    @Test func searchReadsTheMerchantAndTheCategoryInAnyCase() throws {
        let regalia = try history("regalia")
        #expect(names(regalia.shown(search: "bigb")) == ["BigBasket"])
        #expect(names(regalia.shown(search: "SHOPPING")) == ["Croma", "Myntra", "Decathlon", "Amazon"])
        #expect(names(regalia.shown(search: " shopping  cro ")) == ["Croma"])
        #expect(regalia.shown(search: "  ").count == regalia.expenses.count)
        #expect(regalia.shown(search: "rent").isEmpty)
    }

    /// The bill runs from the day after one statement to the next.
    @Test func whatIsDueIsWhatWasSpentBeforeTheStatement() throws {
        let card = try #require(Overview.sample.cards.first)
        let statementDate = try #require(card.statementDate)
        let billed = try history("regalia").expenses.filter {
            $0.date >= Day(2026, 11, 24) && $0.date <= statementDate
        }
        #expect(billed.map(\.amount).total == card.due)
    }

    @Test func itSortsFourWays() throws {
        #expect(CardHistory.Sort.allCases.map(\.rawValue) == ["Newest", "Oldest", "Highest", "Lowest"])
        let regalia = try history("regalia")
        #expect(names(regalia.shown(sort: .newest)).first == "BigBasket")
        #expect(names(regalia.shown(sort: .oldest)).first == "Netflix")
        #expect(names(regalia.shown(sort: .highest)).prefix(2) == ["Croma", "Decathlon"])
        #expect(names(regalia.shown(sort: .lowest)).prefix(2) == ["Netflix", "Blinkit"])
    }

    @Test func itIsByMonthInTheListsOrder() throws {
        let regalia = try history("regalia")
        let december = YearMonth(year: 2026, month: 12)
        let november = YearMonth(year: 2026, month: 11)
        let newest = regalia.groups()
        #expect(newest.map(\.month) == [december, november])
        #expect(newest.flatMap(\.expenses).map(\.id) == regalia.shown().map(\.id))
        let oldest = regalia.groups(sort: .oldest)
        #expect(oldest.map(\.month) == [november, december])
        #expect(oldest.flatMap(\.expenses).map(\.id) == regalia.shown(sort: .oldest).map(\.id))
        #expect(try history("millennia").groups().map(\.month) == [december])
    }

    @Test func byAmountItIsOneListWithNoMonth() throws {
        let regalia = try history("regalia")
        for sort in [CardHistory.Sort.highest, .lowest] {
            let groups = regalia.groups(sort: sort)
            #expect(groups.map(\.month) == [nil])
            #expect(groups.first?.title(today: Overview.sample.today) == nil)
            #expect(groups.first?.expenses.map(\.id) == regalia.shown(sort: sort).map(\.id))
        }
    }

    @Test func aMonthWithNothingToShowIsNotThere() throws {
        let regalia = try history("regalia")
        #expect(regalia.groups(search: "netflix").map(\.month) == [YearMonth(year: 2026, month: 11)])
        #expect(regalia.groups(search: "rent").isEmpty)
        #expect(regalia.groups(search: "croma", only: .food).isEmpty)
    }

    @Test func aMonthHasItsYearOnlyWhenItIsNotThisOne() {
        let months = [Day(2027, 1, 2), Day(2026, 12, 30), Day(2025, 12, 30)]
        let history = CardHistory(
            expenses: months.enumerated().map {
                Expense(id: "\($0)", merchant: "a", category: .food, date: $1, amount: .rupees(100))
            })
        let titles = history.groups().map { $0.title(today: Day(2027, 1, 5)) }
        #expect(titles == ["January", "December 2026", "December 2025"])
    }

    @Test func aMonthShowsItsFirstFive() throws {
        let regalia = try history("regalia")
        for group in regalia.groups() {
            let count = group.expenses.count
            #expect(count > 5)
            let fold = try #require(CardHistory.fold(group, isOpen: false, search: "", only: nil))
            #expect(fold.shown == 5)
            #expect(fold.label == "Show \(count - 5) more")
            #expect(CardHistory.fold(group, isOpen: true, search: " ", only: nil)?.shown == count)
        }
        let december = try #require(try history("swiggy").groups().first)
        #expect(CardHistory.fold(december, isOpen: false, search: "", only: nil)?.hasButton == false)
    }

    @Test func aSearchAFilterAndAnOrderByAmountShowAll() throws {
        let regalia = try history("regalia")
        let december = try #require(regalia.groups().first)
        #expect(CardHistory.fold(december, isOpen: false, search: "a", only: nil) == nil)
        #expect(CardHistory.fold(december, isOpen: false, search: "", only: .food) == nil)
        let highest = try #require(regalia.groups(sort: .highest).first)
        #expect(CardHistory.fold(highest, isOpen: false, search: "", only: nil) == nil)
    }

    @Test func tiesStayNewestFirstUnlessOldestIsAsked() {
        func expense(_ id: String, _ day: Int) -> Expense {
            Expense(id: id, merchant: id, category: .food, date: Day(2026, 12, day), amount: .rupees(100))
        }
        let history = CardHistory(expenses: [expense("a", 1), expense("c", 3), expense("b", 2)])
        #expect(names(history.shown(sort: .highest)) == ["c", "b", "a"])
        #expect(names(history.shown(sort: .lowest)) == ["c", "b", "a"])
        #expect(names(history.shown(sort: .oldest)) == ["a", "b", "c"])
    }

    @Test func itFiltersByTheCategoriesTheCardHas() throws {
        let regalia = try history("regalia")
        #expect(regalia.categories == [.food, .groceries, .fuel, .travel, .health, .shopping, .bills, .entertainment])
        #expect(try history("swiggy").categories == [.food])
        #expect(names(regalia.shown(only: .bills)) == ["ACT Fibernet"])
        #expect(names(regalia.shown(search: "croma", only: .food)) == [])
        #expect(names(regalia.shown(sort: .lowest, only: .shopping)) == ["Amazon", "Myntra", "Decathlon", "Croma"])
    }
}

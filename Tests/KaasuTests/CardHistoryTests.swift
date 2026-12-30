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
        #expect(regalia.categories == [.food, .groceries, .travel, .health, .shopping, .bills, .other])
        #expect(try history("swiggy").categories == [.food])
        #expect(names(regalia.shown(only: .bills)) == ["ACT Fibernet", "Netflix"])
        #expect(names(regalia.shown(search: "croma", only: .food)) == [])
        #expect(names(regalia.shown(sort: .lowest, only: .shopping)) == ["Amazon", "Myntra", "Decathlon", "Croma"])
    }
}

import Testing

@testable import Kaasu

/// What the rules make of a search in plain words. Today is Tuesday 29 December 2026, and the week starts on Monday.
struct SpendSearchTests {
    private static let today = Day(2026, 12, 29)

    private func regalia() throws -> CardHistory {
        let overview = Overview.sample
        return overview.history(of: try #require(overview.cards.first { $0.id == "regalia" }))
    }

    private func search(_ typed: String, firstWeekday: Int = 2) throws -> SpendSearch {
        SpendSearch(typed, in: try regalia(), today: Self.today, firstWeekday: firstWeekday)
    }

    /// The line under the field, or nil when the words are looked for as they are, or can't be read.
    private func line(_ typed: String, firstWeekday: Int = 2) throws -> String? {
        guard case .read(let filter) = try search(typed, firstWeekday: firstWeekday) else { return nil }
        return filter.text(today: Self.today)
    }

    @Test(arguments: [
        ("food last week", "Food, 21 to 27 Dec"),
        ("Food this week", "Food, 28 to 29 Dec"),
        ("today", "Today"),
        ("yesterday", "Yesterday"),
        ("day before yesterday", "27 Dec"),
        ("this month", "December"),
        ("last month", "November"),
        ("how much did I spend on food last month?", "Food, November"),
        ("groceries in november", "Groceries, November"),
        ("nov", "November"),
        ("last november", "November"),
        ("last december", "December 2025"),
        ("november last year", "November 2025"),
        ("march 2025", "March 2025"),
        ("in 2025", "2025"),
        ("last year", "2025"),
        ("last 7 days", "23 to 29 Dec"),
        ("past week", "23 to 29 Dec"),
        ("last two weeks", "16 to 29 Dec"),
        ("last 3 months", "30 Sep to 29 Dec"),
        ("past month", "30 Nov to 29 Dec"),
        ("3 days ago", "26 Dec"),
        ("2 weeks ago", "14 to 20 Dec"),
        ("a month ago", "November"),
        ("weekend", "26 to 27 Dec"),
        ("over the weekend", "26 to 27 Dec"),
        ("friday", "25 Dec"),
        ("last tuesday", "22 Dec"),
        ("14 dec", "14 Dec"),
        ("on the 14th", "14 Dec"),
        ("the 30th", "30 Nov"),
        ("14th of november", "14 Nov"),
        ("Dec 24, 2026", "24 Dec"),
        ("10 to 20 dec", "10 to 20 Dec"),
        ("10-20 dec", "10 to 20 Dec"),
        ("nov 10 to 20", "10 to 20 Nov"),
        ("between 25 nov and 5 dec", "25 Nov to 5 Dec"),
        ("oct to nov", "1 Oct to 30 Nov"),
        ("october and november", "1 Oct to 30 Nov"),
        ("28 dec to 5 jan", "28 Dec 2025 to 5 Jan 2026"),
        ("since november", "1 Nov to 29 Dec"),
        ("after 20 dec", "21 to 29 Dec"),
        ("14/12", "14 Dec"),
        ("monday to friday", "21 to 25 Dec"),
        ("first week of december", "1 to 7 Dec"),
        ("last week of november", "24 to 30 Nov"),
        ("the week before last", "14 to 20 Dec"),
        ("two weeks back", "14 to 20 Dec"),
        ("before december", "Up to 30 Nov"),
    ])
    func dates(typed: String, read: String) throws { #expect(try line(typed) == read) }

    @Test(arguments: [
        ("over 1000", "Over ₹1,000"),
        ("over ₹1,000 last month", "November, over ₹1,000"),
        ("more than 2k", "Over ₹2,000"),
        ("above 1.5k", "Over ₹1,500"),
        ("over a thousand", "Over ₹1,000"),
        ("over 1 lakh", "Over ₹1,00,000"),
        ("> 500", "Over ₹500"),
        ("under rs.500", "Under ₹500"),
        ("less than 500 rupees", "Under ₹500"),
        ("at least 500", "From ₹500"),
        ("500+", "From ₹500"),
        ("up to 700", "Up to ₹700"),
        ("between 500 and 1000", "₹500 to ₹1,000"),
        ("500 to 1000", "₹500 to ₹1,000"),
        ("2000 to 2020", "₹2,000 to ₹2,020"),
        ("between 2020 and 2500", "₹2,020 to ₹2,500"),
        ("over 2020", "Over ₹2,020"),
        ("2020 rupees", "Exactly ₹2,020"),
        ("around 2000", "₹1,800 to ₹2,200"),
        ("6499", "Exactly ₹6,499"),
        ("₹6,499", "Exactly ₹6,499"),
    ])
    func amounts(typed: String, read: String) throws { #expect(try line(typed) == read) }

    @Test(arguments: [
        ("shopping over 3000", "Shopping, over ₹3,000"),
        ("petrol last month", "Fuel, November"),
        ("movies last month", "Entertainment, November"),
        ("eating out in december", "Food, December"),
        ("food and groceries last month", "Food and Groceries, November"),
        ("grocery bills for november", "Groceries, November"),
        ("train tickets last month", "Travel, November"),
        ("amazon last month", "Amazon, November"),
        ("apollo over 500", "Apollo Pharmacy, over ₹500"),
        ("saravana bhavan this month", "Saravana Bhavan, December"),
        ("amazon and croma", "Amazon and Croma"),
        ("book my show last month", "BookMyShow, November"),
        ("refunds last month", "Refunds, November"),
        ("what did I buy at Decathlon this month", "Decathlon, December"),
    ])
    func kindsAndShops(typed: String, read: String) throws { #expect(try line(typed) == read) }

    /// What is on the list is found by its own words first, so a shop's name is never read as something else.
    @Test(arguments: ["", "  ", "food", "bigb", "dec", "cro", "apollo pharmacy", "SHOPPING", "shell"])
    func plainWordsStayPlain(typed: String) throws { #expect(try search(typed) == .plain) }

    /// A shop that isn't on the card finds nothing at once. A phrase the rules can't read may go to the model.
    @Test(arguments: [
        ("zomato", false), ("zomato last week", true), ("stuff for the house", true), ("everything except food", false),
        ("not food", false), ("24-12", false), ("tomorrow", false), ("november and last week", false),
        ("biggest purchase last month", false), ("big spends this month", true),
    ])
    func whatIsUnclear(typed: String, asks: Bool) throws {
        guard case .unclear(_, let asksModel) = try search(typed) else {
            Issue.record("\(typed) was read as \(try search(typed))")
            return
        }
        #expect(asksModel == asks)
    }

    @Test func theWeekStartsWhereThePhoneSaysItDoes() throws {
        #expect(try line("last week", firstWeekday: 1) == "20 to 26 Dec")
        #expect(try line("this week", firstWeekday: 1) == "27 to 29 Dec")
    }

    @Test func plainCodeFindsTheRows() throws {
        let regalia = try regalia()
        func names(_ typed: String) throws -> [String] {
            guard case .read(let filter) = try search(typed) else { return ["unread"] }
            return regalia.shown(search: typed, as: filter).map(\.merchant)
        }
        #expect(try names("shopping last week") == ["Croma"])
        #expect(try names("over 3000 last month") == ["IRCTC", "Lenskart"])
        #expect(try names("over 2500") == ["Croma", "Myntra", "Decathlon", "IRCTC", "Lenskart"])
        #expect(try names("at least 2500").contains("Indian Oil"))
        #expect(try names("6499") == ["Croma"])
        #expect(try names("amazon and croma") == ["Croma", "Amazon"])
        #expect(try names("refunds") == [])
        #expect(try names("food last week") == [])
    }

    @Test func moneyThatCameBackIsOnlyARefund() {
        let back = Expense(
            id: "r", merchant: "Amazon", category: .shopping, date: Self.today, amount: .rupees(-500))
        #expect(SpendFilter(refundsOnly: true).matches(back))
        #expect(!SpendFilter(amounts: [.under(.rupees(1_000))]).matches(back))
        #expect(SpendFilter(kinds: [.shopping]).matches(back))
    }

    // MARK: The model's answer

    private func completed(_ typed: String, _ hint: SpendHint) throws -> String? {
        guard case .unclear(let reading, _) = try search(typed) else { return "read by the rules" }
        return hint.filter(
            completing: reading, typed: typed, in: try regalia(), today: Self.today, firstWeekday: 2)?
            .text(today: Self.today)
    }

    @Test func theModelOnlyFillsWhatTheRulesLeft() throws {
        #expect(try completed("pizza nights last month", SpendHint(kind: "Food", when: "today")) == "Food, November")
        #expect(try completed("the festival month shopping", SpendHint(when: "October")) == "Shopping, October")
        #expect(try completed("a few hundred on pizza", SpendHint(kind: "Food", under: 1_000)) == "Food, under ₹1,000")
    }

    @Test func theModelsAnswerIsChecked() throws {
        // A shop nobody typed, a kind that isn't one, a date the rules can't read, and an amount that wasn't written.
        #expect(try completed("pizza nights", SpendHint(shop: "Dominos")) == nil)
        #expect(try completed("pizza nights", SpendHint(kind: "Pizza")) == nil)
        #expect(try completed("pizza nights", SpendHint(when: "some time ago")) == nil)
        #expect(try completed("pizza 7 nights", SpendHint(kind: "Food", over: 7)) == "Food")
        // A shop that isn't on this card: it says so, and finds nothing.
        #expect(try completed("zomato last week", SpendHint(shop: "Zomato")) == "Zomato, 21 to 27 Dec")
    }

    @Test func noneAndZeroSayNothing() throws {
        let hint = SpendQuestion.hint(kind: "none", shop: " None ", when: "", over: 0, under: 0)
        #expect(try completed("pizza nights", hint) == nil)
        #expect(SpendQuestion.choices.contains("Food") && SpendQuestion.choices.last == SpendQuestion.none)
    }
}

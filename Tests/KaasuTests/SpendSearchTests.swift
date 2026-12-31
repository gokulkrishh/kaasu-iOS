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
        ("last few days", "27 to 29 Dec"),
        ("last couple of weeks", "16 to 29 Dec"),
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
        ("a couple thousand or more", "From ₹2,000"),
        ("five thousand", "Exactly ₹5,000"),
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
        ("grocries last month", "Groceries, November"),
        ("decathalon this month", "Decathlon, December"),
        ("decathalon", "Decathlon"),
        ("zomato", "Zomato"),
        ("zomato orders in november", "Zomato, November"),
        ("filled the tank in december", "Fuel, December"),
        ("new laptop this month", "Shopping, December"),
        ("hotel stay in november", "Travel, November"),
        ("gas cylinder last month", "Bills, November"),
        ("atta and dal last month", "Groceries, November"),
        ("uber rides", "Travel, Uber"),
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
        ("momo", false), ("stuff for the house", true), ("last few", false), ("everything except food", false),
        ("not food", false), ("24-12", false), ("tomorrow", false), ("november and last week", false),
        ("biggest purchase last month", false), ("big spends this month", false),
    ])
    func whatIsUnclear(typed: String, asks: Bool) throws {
        guard case .unclear(_, let asksModel) = try search(typed) else {
            Issue.record("\(typed) was read as \(try search(typed))")
            return
        }
        #expect(asksModel == asks)
    }

    /// The app closed at "shopping over", on the way to "shopping over 2000" (31 Dec 2026). A search is read again at every
    /// letter, so it can stop after any word.
    @Test func aSearchCanStopAnywhere() throws {
        #expect(try line("shopping over 2000") == "Shopping, over ₹2,000")
        let words = [
            "food", "shopping", "big", "over", "under", "above", "below", "between", "since", "after", "before",
            "until", "up",
            "from", "to", "and", "of", "or", "in", "on", "the", "a", "last", "past", "this", "first", "week", "month",
            "year",
            "days", "ago", "back", "weekend", "friday", "today", "dec", "november", "couple", "few", "more", "than",
            "less",
            "not", "except", "refund", "upi", "new", "filled", "fees", "tank", "hotel", "eye", "gas", "cylinder",
            "laptop", "swiggy", "2", "14", "31", "2000", "2026", "999", "99999999999999999999",
            "1.5",
            "k", "lakh", "st", "th", "/", ",", "₹", "rs", "<", ">", "=", "+", "-",
        ]
        let history = try regalia()
        for one in words {
            for other in words {
                for typed in [one, "\(one) \(other)", "food \(one) \(other)"] {
                    let search = SpendSearch(typed, in: history, today: Self.today, firstWeekday: 2)
                    if case .read(let filter) = search { _ = filter.text(today: Self.today) }
                }
            }
        }
    }

    /// Each of the words for a kind, letter by letter, as it is typed.
    @Test func everyKindCanBeTypedLetterByLetter() throws {
        let history = try regalia()
        for (words, _, _) in SpendWords.kinds {
            let whole = "since the \(words.joined(separator: " ")) over 2000 last month"
            for count in 10...whole.count {
                let search = SpendSearch(
                    String(whole.prefix(count)), in: history, today: Self.today, firstWeekday: 2)
                if case .read(let filter) = search { _ = filter.text(today: Self.today) }
            }
        }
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

    // MARK: The model's part

    /// What is sent to the model, or nil when nothing is.
    private func asked(_ typed: String) throws -> String? {
        guard case .unclear(let reading, asksModel: true) = try search(typed) else { return nil }
        return SpendQuestion.prompt(for: reading.unread)
    }

    @Test func onlyTheWordsLeftOverAreSent() throws {
        #expect(try asked("momo nights last month") == "Words: momo nights")
        #expect(try asked("boxing kit under 5000") == "Words: boxing kit")
        #expect(try asked("momo nights in december over 2000") == "Words: momo nights")
    }

    /// A kind or a shop is there already, or what is left is a time, a size or a figure.
    @Test(arguments: [
        "diwali shopping", "croma with ravi", "start of december", "big spends this month", "a few hundred on veggies",
        "momo 7 nights", "not momo nights", "momo",
    ])
    func theRestIsNeverSent(typed: String) throws { #expect(try asked(typed) == nil) }

    @Test func theModelOnlyNamesAKind() throws {
        guard case .unclear(let reading, _) = try search("momo nights last month over 500") else {
            Issue.record("The rules read it")
            return
        }
        let kind = try #require(SpendQuestion.kind(for: "Food"))
        #expect(reading.filter(with: kind).text(today: Self.today) == "Food, November, over ₹500")
        for answer in ["None", "Pizza", "", "Other"] { #expect(SpendQuestion.kind(for: answer) == nil) }
    }

    @Test func oneWrongLetterIsForgiven() {
        for typed in ["decathalon", "decathln", "decatlhon", "decathlom", "decathlons"] {
            #expect(SpendReader.isMisspelt(typed, "decathlon"), "\(typed)")
        }
        #expect(!SpendReader.isMisspelt("decathlon", "decathlon"))
        #expect(!SpendReader.isMisspelt("dekatalon", "decathlon"))
        #expect(!SpendReader.isMisspelt("shell", "shelf"))
    }
}

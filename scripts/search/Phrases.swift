import Foundation

/// Asks Apple's model on a Mac about searches the rules can't read, through the app's own code, on the made-up data. It needs
/// a Mac with Apple Intelligence on. `scripts/search/run.sh` builds and runs it.
@main
struct Phrases {
    /// What is typed on the Regalia Gold card, and the line it should give. Nil is no reading, so nothing matches.
    ///
    /// The first 20 as on 31 Dec 2026, when the model also gave dates and amounts and 11 were right. Four now want something
    /// else: "from" says "or more" better than "over" did, and Decathlon is found in spite of its spelling. "Diwali shopping" and "a few hundred on veggies" want nothing: part of each can't be read, and a list that
    /// leaves it out without a word is the wrong list.
    static let first: [(typed: String, wanted: String?)] = [
        ("pizza nights last month", "Food, November"),
        ("grocries last week", "Groceries, 21 to 27 Dec"),
        ("swiggy last week", "Swiggy, 21 to 27 Dec"),
        ("zomato orders in november", "Zomato, November"),
        ("uber rides", "Travel, Uber"),
        ("spectacles last month", "Health, November"),
        ("sports stuff", "Shopping"),
        ("tablets for my cold", "Health"),
        ("filled the tank in december", "Fuel, December"),
        ("diwali shopping", nil),
        ("last few days", "27 to 29 Dec"),
        ("vacation bookings in november", "Travel, November"),
        ("series and films last month", "Entertainment, November"),
        ("things for the house this month", "Shopping, December"),
        ("a few hundred on veggies", nil),
        ("spends of a couple thousand or more", "From ₹2,000"),
        ("decathalon last month", "Decathlon, November"),
        ("big spends this month", nil),
        ("start of december", nil),
        ("hello there", nil),
    ]

    /// Written after that run and before any other, so the fix wasn't made to fit them.
    static let fresh: [(typed: String, wanted: String?)] = [
        ("biryani last month", "Food, November"),
        ("haircut in december", nil),
        ("new laptop this month", "Shopping, December"),
        ("blood test last month", "Health, November"),
        ("hotel stay in november", "Travel, November"),
        ("badminton racket over 1000", "Shopping, over ₹1,000"),
        ("atta and dal last week", "Groceries, 21 to 27 Dec"),
        ("cricket match in november", "Entertainment, November"),
        ("gas cylinder last month", "Bills, November"),
        ("ice cream this month", "Food, December"),
        ("eye checkup last month", "Health, November"),
        ("bike service in december", nil),
        ("running kit under 5000", "Shopping, under ₹5,000"),
        ("ravi last month", nil),
        ("chennai in november", nil),
        ("office stuff last month", nil),
        ("important ones last month", nil),
        ("thank you", nil),
        ("asdf qwer", nil),
        ("my trip to goa", nil),
    ]

    static func main() async {
        guard PhoneModel.isReady else { return print("This Mac has no model ready.") }
        let overview = Overview.sample
        let card = overview.cards[0]
        let history = overview.history(of: card)
        for (name, phrases) in [("The first 20", first), ("20 new ones", fresh)] {
            print("\n" + name)
            var right = 0
            var hides = 0
            for (typed, wanted) in phrases {
                // A new one each time, as when the page opens.
                let searcher = SpendSearcher()
                let search = SpendSearch(typed, in: history, today: overview.today, firstWeekday: 2)
                let start = ContinuousClock.now
                await searcher.ask(typed, card: card.id, in: history, today: overview.today, firstWeekday: 2)
                let took = (ContinuousClock.now - start).formatted(.units(allowed: [.milliseconds]))
                let read = searcher.filter(typed, card: card.id, in: history, today: overview.today, firstWeekday: 2)?
                    .text(today: overview.today)
                let by = if case .unclear(_, asksModel: true) = search { "model, \(took)" } else { "rules" }
                if read == wanted { right += 1 } else if read != nil { hides += 1 }
                print(
                    "\(read == wanted ? "right" : "WRONG")  \(typed): \(read ?? "nothing"), wanted \(wanted ?? "nothing") (\(by))"
                )
            }
            print("\(right) of \(phrases.count) right. \(hides) wrong ones show a list that wasn't asked for.")
        }
        print("\nThe model's times have the half second the app waits after the last letter.")
    }
}

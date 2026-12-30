import Foundation

/// Asks Apple's model on a Mac about searches the rules can't read, through the app's own code, on the made-up data. It needs
/// a Mac with Apple Intelligence on. `scripts/search/run.sh` builds and runs it.
@main
struct Phrases {
    /// What is typed on the Regalia Gold card, and the line it should give. Nil is no reading, so nothing matches.
    static let all: [(typed: String, wanted: String?)] = [
        ("pizza nights last month", "Food, November"),
        ("grocries last week", "Groceries, 21 to 27 Dec"),
        ("swiggy last week", "Swiggy, 21 to 27 Dec"),
        ("zomato orders in november", "Zomato, November"),
        ("uber rides", "Travel, Uber"),
        ("spectacles last month", "Health, November"),
        ("sports stuff", "Shopping"),
        ("tablets for my cold", "Health"),
        ("filled the tank in december", "Fuel, December"),
        ("diwali shopping", "Shopping"),
        ("last few days", "27 to 29 Dec"),
        ("vacation bookings in november", "Travel, November"),
        ("series and films last month", "Entertainment, November"),
        ("things for the house this month", "Shopping, December"),
        ("a few hundred on veggies", "Groceries"),
        ("spends of a couple thousand or more", "Over ₹2,000"),
        ("decathalon last month", nil),
        ("big spends this month", nil),
        ("start of december", nil),
        ("hello there", nil),
    ]

    static func main() async {
        guard PhoneModel.isReady else { return print("This Mac has no model ready.") }
        let overview = Overview.sample
        let card = overview.cards[0]
        let history = overview.history(of: card)
        var right = 0
        for (typed, wanted) in all {
            // A new one each time, as when the page opens.
            let searcher = SpendSearcher()
            let start = ContinuousClock.now
            await searcher.ask(typed, card: card.id, in: history, today: overview.today, firstWeekday: 2)
            let took = (ContinuousClock.now - start).formatted(.units(allowed: [.milliseconds]))
            let read = searcher.filter(typed, card: card.id, in: history, today: overview.today, firstWeekday: 2)?
                .text(today: overview.today)
            if read == wanted { right += 1 }
            print(
                "\(read == wanted ? "right" : "WRONG")  \(typed): \(read ?? "nothing"), wanted \(wanted ?? "nothing"). \(took)"
            )
        }
        print("\(right) of \(all.count) right. Each time has the half second the app waits after the last letter.")
    }
}

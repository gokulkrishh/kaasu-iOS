import Foundation

/// What the model on the iPhone is asked about a search the rules can't read: what kind of spend the words left over name.
/// It isn't asked for a date, an amount or a shop. On 31 Dec 2026 it made those up when it was: "last few days" came back as
/// Food, and "a couple thousand" as Groceries in November, which hides spends without a word.
///
/// It gets those words and nothing else: no expense, amount or shop from the list.
nonisolated enum SpendQuestion {
    static let none = "None"

    /// The only answers it can give.
    static let choices = Category.forShops.filter { $0 != .other }.map(\.rawValue) + [none]

    static let instructions = """
        Someone in India searches their card payments. You get a few words of the search and say which kind of spend \
        they name.
        Food: eating out, food delivery, dishes and drinks.
        Groceries: food to cook at home.
        Fuel: petrol, diesel, filling a vehicle.
        Travel: taxis, trains, flights, hotels, holidays.
        Health: medicines, doctors, glasses, gyms.
        Shopping: clothes, gadgets, sports goods, things for the home.
        Bills: phone, internet, electricity, rent, insurance.
        Entertainment: films, series, games, events.
        None: words that don't name something to buy, such as a greeting, a time, a size, a person or a place.
        """

    static func prompt(for words: [String]) -> String { "Words: \(words.joined(separator: " "))" }

    static func kind(for answer: String) -> Category? {
        choices.contains(answer) ? Category(rawValue: answer) : nil
    }
}

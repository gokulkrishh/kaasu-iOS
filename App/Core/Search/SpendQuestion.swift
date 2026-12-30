import Foundation

/// What the model on the iPhone is asked about a search the rules can't read. It is told the words typed and nothing else: no
/// expense, amount or shop from the list.
nonisolated enum SpendQuestion {
    static let none = "none"

    static let choices = Category.allCases.map(\.rawValue) + [none]

    static let instructions = """
        You sort the words of a search through someone's card payments into places. You never answer the search. \
        Write "none" for a place the words say nothing about, and 0 for an amount they don't give. Never guess.
        Kinds: Food is eating out and food delivery. Groceries is food to cook at home. Fuel is petrol and diesel. \
        Travel is cabs, trains and flights. Health is medicines, doctors and glasses. Shopping is clothes, gadgets and \
        things for the home. Bills is phone, internet, power and rent. Entertainment is films, shows and games.
        Correct a misspelt word first. "grocries last week" has the kind Groceries and the time "last week".
        "swiggy orders last month" has the shop Swiggy and the time "last month", and the kind "none", because a shop's \
        name isn't a kind.
        """

    static func prompt(for typed: String) -> String { "Search: \(typed.prefix(120))" }

    static func hint(kind: String, shop: String, when: String, over: Int, under: Int) -> SpendHint {
        SpendHint(kind: known(kind), shop: known(shop), when: known(when), over: over, under: under)
    }

    private static func known(_ word: String) -> String? {
        let word = word.trimmingCharacters(in: .whitespacesAndNewlines)
        return word.isEmpty || word.lowercased() == none ? nil : word
    }
}

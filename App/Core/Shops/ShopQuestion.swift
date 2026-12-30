import Foundation

/// What the model on the phone is asked about a shop the rules don't know, and what its answer means. The words are here, away
/// from the model itself, so they are tested with the rest.
nonisolated enum ShopQuestion {
    static let unsure = "Unsure"

    /// The only answers it can give.
    static let choices = Category.forShops.filter { $0 != .other }.map(\.rawValue) + [unsure]

    static let instructions = """
        You sort shops in India by what they sell. You get a name from a bank statement, which may be cut short or have a \
        city in it.
        Food: restaurants, hotels that serve meals, cafes, bakeries, sweet shops.
        Groceries: supermarkets, provision stores, vegetables, milk, meat.
        Fuel: petrol pumps and vehicle charging.
        Travel: taxis, trains, buses, flights, places to stay, parking, tolls.
        Health: pharmacies, hospitals, doctors, labs, opticians, gyms.
        Shopping: clothes, electronics, jewellery, books, things for the home.
        Bills: phone, internet, electricity, gas, insurance, rent, school fees.
        Entertainment: films, streaming, games, events.
        Unsure: a person's name, or a name that doesn't say what is sold.
        """

    static func prompt(for shop: String) -> String { "Name: \(shop)" }

    /// A person or an unclear name is "Other": better than a wrong one.
    static func category(for answer: String) -> Category {
        Category.forShops.first { $0.rawValue == answer } ?? .other
    }
}

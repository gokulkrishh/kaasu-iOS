import Foundation

/// Which category each shop has. In order (owner, 29 Dec 2026): what the owner said, the rules, and what the model on the
/// phone answered once. The same shop always gets the same one.
nonisolated struct ShopBook: Codable, Equatable, Sendable {
    /// The owner's own, by shop. These win over everything, from then on.
    private(set) var corrections: [String: Category] = [:]
    /// The model's, by shop. It is asked once, also when its answer was that it doesn't know.
    private(set) var answers: [String: Category] = [:]

    /// `other` when nobody knows.
    func category(of shop: String) -> Category {
        let name = ShopName(shop)
        let match = ShopRules.match(name)
        let key = Self.key(name, match)
        return corrections[key] ?? match?.category ?? answers[key] ?? .other
    }

    /// Every expense at this shop, before and after, is this from now on.
    mutating func correct(_ shop: String, to category: Category) {
        corrections[Self.key(shop)] = category
    }

    mutating func remember(_ answer: Category, for shop: String) {
        answers[Self.key(shop)] = answer
    }

    /// The names to ask the model about, each shop once, as `ShopName` has them.
    func unknown(in shops: [String]) -> [String] {
        var seen: Set<String> = []
        return shops.compactMap { shop in
            let name = ShopName(shop)
            guard !name.text.isEmpty, ShopRules.match(name) == nil, corrections[name.text] == nil,
                answers[name.text] == nil, seen.insert(name.text).inserted
            else { return nil }
            return name.text
        }
    }

    /// A known name stands for all its branches, so "SWIGGY LIMITED" and "Swiggy Bangalore" are corrected together. A shop
    /// known only by a word such as "pharmacy" goes by its whole name.
    private static func key(_ name: ShopName, _ match: ShopRules.Match?) -> String { match?.brand ?? name.text }

    private static func key(_ shop: String) -> String {
        let name = ShopName(shop)
        return key(name, ShopRules.match(name))
    }
}

nonisolated extension Overview {
    /// With each expense in its shop's category. A big purchase goes by its amount, so it stays one.
    func sorted(by category: (_ shop: String) -> Category) -> Overview {
        var sorted = self
        for index in sorted.spending.expenses.indices where sorted.spending.expenses[index].category != .bigPurchase {
            sorted.spending.expenses[index].category = category(sorted.spending.expenses[index].merchant)
        }
        return sorted
    }
}

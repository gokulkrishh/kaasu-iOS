import Foundation

/// What an expense was for. The app picks it, and the owner can change it (owner, 29 Dec 2026).
nonisolated enum Category: String, CaseIterable, Identifiable, Sendable {
    case food = "Food"
    case groceries = "Groceries"
    case travel = "Travel"
    case health = "Health"
    case shopping = "Shopping"
    case bills = "Bills"
    case bigPurchase = "Big purchase"
    case other = "Other"

    var id: Self { self }

    /// The SF Symbol beside an expense of this kind.
    var symbol: String {
        switch self {
        case .food: "fork.knife"
        case .groceries: "cart"
        case .travel: "car"
        case .health: "cross.case"
        case .shopping: "bag"
        case .bills: "doc.text"
        case .bigPurchase: "shippingbox"
        case .other: "tag"
        }
    }

    /// From the first word of `text` that is on a short list, on the phone. `other` when none is.
    static func guess(for text: String) -> Category {
        for word in text.lowercased().split(whereSeparator: { !$0.isLetter }) {
            if let match = words[String(word)] { return match }
        }
        return .other
    }

    private static let words: [String: Category] = {
        let lists: [(Category, String)] = [
            (.food, "tea coffee snacks lunch dinner breakfast food meals biryani juice restaurant hotel swiggy zomato"),
            (.groceries, "groceries grocery vegetables fruit fruits milk rice bigbasket blinkit zepto kirana"),
            (.travel, "auto cab taxi bus train metro petrol diesel fuel parking toll fastag flight uber ola rapido"),
            (.health, "medicine medicines pharmacy doctor hospital clinic dentist gym"),
            (.shopping, "clothes shirt shoes gift book books amazon flipkart myntra croma decathlon"),
            (.bills, "rent electricity water gas internet phone recharge airtel jio broadband insurance"),
        ]
        return Dictionary(
            lists.flatMap { category, words in words.split(separator: " ").map { (String($0), category) } },
            uniquingKeysWith: { first, _ in first })
    }()
}

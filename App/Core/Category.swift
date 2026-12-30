import Foundation

/// What an expense was for. The app picks it, and the owner can change it (owner, 29 Dec 2026).
nonisolated enum Category: String, CaseIterable, Codable, Identifiable, Sendable {
    case food = "Food"
    case groceries = "Groceries"
    case fuel = "Fuel"
    case travel = "Travel"
    case health = "Health"
    case shopping = "Shopping"
    case bills = "Bills"
    case entertainment = "Entertainment"
    case bigPurchase = "Big purchase"
    case other = "Other"

    var id: Self { self }

    /// The SF Symbol beside an expense of this kind.
    var symbol: String {
        switch self {
        case .food: "fork.knife"
        case .groceries: "cart"
        case .fuel: "fuelpump"
        case .travel: "car"
        case .health: "cross.case"
        case .shopping: "bag"
        case .bills: "doc.text"
        case .entertainment: "film"
        case .bigPurchase: "shippingbox"
        case .other: "tag"
        }
    }

    /// What a shop can be. A big purchase goes by the amount and not by the shop, so no shop is one.
    static let forShops = allCases.filter { $0 != .bigPurchase }

    /// From the rules alone, on the phone. `other` when none fits.
    static func guess(for text: String) -> Category { ShopRules.match(text)?.category ?? .other }
}

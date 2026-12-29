import Foundation

/// Whole rupees as they are typed: "₹11,20,000", with the commas kept in the Indian places.
nonisolated enum RupeeInput {
    /// Enough for ₹999 crore.
    private static let longest = 10

    static func tidy(_ typed: String) -> String { money(typed)?.text ?? "" }

    /// Nil while there is nothing but zeros or nothing at all.
    static func money(_ typed: String) -> Money? {
        let digits = typed.compactMap(\.wholeNumberValue).prefix(longest)
        let rupees = digits.reduce(0) { $0 * 10 + $1 }
        return rupees > 0 ? .rupees(rupees) : nil
    }
}

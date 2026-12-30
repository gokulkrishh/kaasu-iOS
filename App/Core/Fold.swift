import Foundation

/// Every list shows 3 items; a longer one ends in "Show 4 more", which becomes "Show less" (owner, 29 Dec 2026). A month on a
/// card's page shows 5 (owner, 30 Dec 2026).
nonisolated struct Fold: Equatable, Sendable {
    let count: Int
    let isOpen: Bool
    var limit = 3

    var shown: Int { isOpen ? count : min(count, limit) }
    var hasButton: Bool { count > limit }
    var label: String { isOpen ? "Show less" : "Show \(count - limit) more" }
}

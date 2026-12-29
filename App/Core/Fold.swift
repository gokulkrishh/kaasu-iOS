import Foundation

/// Every list shows 3 items; a longer one ends in "Show 4 more", which becomes "Show less" (owner, 29 Dec 2026).
nonisolated struct Fold: Equatable, Sendable {
    static let limit = 3

    let count: Int
    let isOpen: Bool

    var shown: Int { isOpen ? count : min(count, Self.limit) }
    var hasButton: Bool { count > Self.limit }
    var label: String { isOpen ? "Show less" : "Show \(count - Self.limit) more" }
}

import Foundation

/// What is drawn while amounts are locked: every number becomes four asterisks, whatever its length, so not even the
/// size of an amount shows (owner, 29 Dec 2026). A text that is one amount and nothing more has stars drawn in its place
/// instead, as large as its figures (`HiddenStars`).
nonisolated enum HiddenText {
    static func mask(_ text: String) -> String {
        // A number with its commas, decimal point or colon, but not a comma or full stop that only ends it.
        // A currency sign in front of it goes too (owner, 30 Dec 2026).
        text.replacing(/(?:\p{Sc}\s?)?\p{Nd}+(?:[,.:]\p{Nd}+)*/, with: "****")
    }

    static func isOneAmount(_ text: String) -> Bool { mask(text) == "****" }
}

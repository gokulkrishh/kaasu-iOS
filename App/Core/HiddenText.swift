import Foundation

/// What is drawn while amounts are locked. A blur alone can be undone, since the font and the size are known, so the
/// blurred digits aren't the real ones: every digit becomes an 8, which keeps the width.
nonisolated enum HiddenText {
    static func mask(_ text: String) -> String {
        String(text.map { $0.isNumber ? "8" : $0 })
    }
}

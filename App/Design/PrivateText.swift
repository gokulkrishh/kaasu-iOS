import SwiftUI

extension EnvironmentValues {
    /// Amounts are hidden unless something says otherwise.
    @Entry var amountsHidden = true
}

/// An amount, or any text with one in it. While amounts are hidden, asterisks stand in for its numbers (`HiddenText`).
struct PrivateText: View {
    let text: String
    /// What VoiceOver says instead, where the text has a sign in it.
    let spoken: String?

    @Environment(\.amountsHidden) private var isHidden

    init(_ text: String, spoken: String? = nil) {
        self.text = text
        self.spoken = spoken
    }

    var body: some View {
        // Verbatim, or asterisks could be read as Markdown.
        Text(verbatim: isHidden ? HiddenText.mask(text) : text)
            .monospacedDigit()
            .accessibilityLabel(isHidden ? "Hidden" : spoken ?? text.replacingOccurrences(of: "≈ ", with: "about "))
    }
}

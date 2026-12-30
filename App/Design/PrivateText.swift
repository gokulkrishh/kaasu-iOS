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
    /// The font of a "≈" in front, which is then smaller and softer than the amount. Nil draws it as the rest.
    let signFont: Font?
    /// How far that "≈" is lifted, to stand at the middle of large figures.
    let signRise: CGFloat

    @Environment(\.amountsHidden) private var isHidden

    init(_ text: String, spoken: String? = nil, signFont: Font? = nil, signRise: CGFloat = 0) {
        self.text = text
        self.spoken = spoken
        self.signFont = signFont
        self.signRise = signRise
    }

    var body: some View {
        words(isHidden ? HiddenText.mask(text) : text)
            .monospacedDigit()
            .accessibilityLabel(isHidden ? "Hidden" : spoken ?? text.replacingOccurrences(of: "≈ ", with: "about "))
    }

    /// Verbatim, or asterisks could be read as Markdown.
    private func words(_ shown: String) -> Text {
        let sign = "≈ "
        guard let signFont, shown.hasPrefix(sign) else { return Text(verbatim: shown) }
        let small = Text(verbatim: sign).font(signFont).baselineOffset(signRise).foregroundStyle(Color(.inkSoft))
        return Text("\(small)\(Text(verbatim: String(shown.dropFirst(sign.count))))")
    }
}

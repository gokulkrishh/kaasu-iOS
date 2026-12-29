import SwiftUI

extension EnvironmentValues {
    /// Amounts are hidden unless something says otherwise.
    @Entry var amountsHidden = true
}

/// An amount, or any text with one in it. While amounts are hidden it is blurred, and what is under the blur isn't the
/// real figure (`HiddenText`).
struct PrivateText: View {
    let text: String
    let blur: CGFloat
    /// What VoiceOver says instead, where the text has a sign in it.
    let spoken: String?

    @Environment(\.amountsHidden) private var isHidden
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(_ text: String, blur: CGFloat = 8, spoken: String? = nil) {
        self.text = text
        self.blur = blur
        self.spoken = spoken
    }

    var body: some View {
        Text(isHidden ? HiddenText.mask(text) : text)
            .monospacedDigit()
            .contentTransition(.identity)
            .blur(radius: isHidden ? blur : 0)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.5), value: isHidden)
            .accessibilityLabel(isHidden ? "Hidden" : spoken ?? text.replacingOccurrences(of: "≈ ", with: "about "))
    }
}

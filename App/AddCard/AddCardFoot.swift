import SwiftUI

/// What the scanner and the page after it have at the bottom, in one place on both, so nothing jumps between them: a
/// button, and one line under it.
enum AddCardFoot {
    static let spacing: CGFloat = 12
    static let bottom: CGFloat = 10
}

/// The line under the button.
struct AddCardNote: View {
    let words: String

    init(_ words: String) { self.words = words }

    var body: some View {
        Text(words)
            .font(Typeface.regular.font(14, relativeTo: .footnote))
            .foregroundStyle(Color(.inkSoft))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}

/// Words that change as a counter does: the old ones roll up and out, and the new ones come from below.
struct RollingWords: View {
    let words: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Text(words)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .id(words)
                .transition(
                    reduceMotion
                        ? .opacity
                        : .asymmetric(
                            insertion: .modifier(active: Rolled(by: 1), identity: Rolled(by: 0)),
                            removal: .modifier(active: Rolled(by: -1), identity: Rolled(by: 0))))
        }
        .animation(.spring(duration: 0.5, bounce: 0.18), value: words)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words)
    }
}

private struct Rolled: ViewModifier {
    /// -1 is above, 0 in place and 1 below.
    let by: CGFloat

    func body(content: Content) -> some View {
        content
            .offset(y: by * 24)
            .blur(radius: abs(by) * 4)
            .opacity(1 - abs(by))
    }

    init(by: CGFloat) { self.by = by }
}

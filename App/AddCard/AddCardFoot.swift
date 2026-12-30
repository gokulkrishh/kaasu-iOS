import SwiftUI

/// The bottom of the scanner and of the page after it. Both end on one line in the same place, and the page after has
/// its button over it.
enum AddCardFoot {
    static let spacing: CGFloat = 12
    static let bottom: CGFloat = 10
}

/// That line.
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

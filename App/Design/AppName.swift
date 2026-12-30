import SwiftUI

/// The app's name, "kaasu" or காசு, at the size and place its page gives it: in the middle of the first screen, and at the
/// top left of home. The letters roll from one word to the other like a counter's figures, and back the other way. Both
/// words stand on the same line: Anek's letters are given more room below their line than Geist's, so the Tamil word is
/// moved down by the difference.
struct AppName: View {
    let isTamil: Bool
    let size: CGFloat
    var alignment: HorizontalAlignment = .center

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Text(isTamil ? "காசு" : "kaasu")
            .font((isTamil ? Typeface.tamil : .bold).font(fixed: size))
            .tracking(isTamil ? -0.5 : -0.034 * size)
            .contentTransition(Self.roll(toTamil: isTamil, reduceMotion: reduceMotion))
            .offset(y: isTamil ? 0.13 * size : 0)
            .lineLimit(1)
            .foregroundStyle(Color(.ink))
            .frame(height: 1.22 * size, alignment: .bottom)
            // As wide as its page allows, so the box doesn't cut the end of the wider word as one changes to the other.
            .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
            .clipped()
            // Both words are read as "kaasu".
            .accessibilityElement()
            .accessibilityLabel("kaasu")
            .accessibilityAddTraits(.isHeader)
    }

    /// Wraps the change of word, and of a line that changes with it.
    static func change(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.6)
    }

    static func roll(toTamil: Bool, reduceMotion: Bool) -> ContentTransition {
        reduceMotion ? .opacity : .numericText(countsDown: toTamil)
    }
}

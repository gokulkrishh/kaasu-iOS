import SwiftUI

/// The one number under the wallet, the line that says what it is, and a dot for each page. A swipe or a tap changes
/// the page. Nothing slides: the figure and the line roll over like a counter, as the name does on the first screen.
struct HomeCaptionView: View {
    let pages: [HomePage]
    @Binding var caption: HomeCaption

    /// Changes by the owner's hand. The wallet's own haptic goes with the others.
    @State private var changes = 0
    @Environment(\.amountsHidden) private var isHidden
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var page: HomePage? { pages.first { $0.id == caption.page } }

    var body: some View {
        VStack(spacing: 0) {
            if let page {
                PrivateText(
                    page.figure.text(estimate: page.isEstimate),
                    signFont: Typeface.regular.font(28, relativeTo: .largeTitle), signRise: 9
                )
                .font(Typeface.bold.font(54, relativeTo: .largeTitle))
                .tracking(-1.4)
                .foregroundStyle(Color(.ink))
                .contentTransition(roll)
                // As wide as the page, so a wider figure isn't cut as it rolls in.
                .frame(maxWidth: .infinity)
                words(page.line)
                    .font(Typeface.regular.font(17))
                    .foregroundStyle(Color(.inkSoft))
                    .contentTransition(roll)
                    .frame(maxWidth: .infinity)
                    // Just after the figure, so the two roll one after the other.
                    .animation(change.delay(reduceMotion ? 0 : 0.06), value: caption)
                    .padding(.top, 8)
            }
            dots
                .padding(.top, 22)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .animation(change, value: caption)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        .onTapGesture { turn { $0.tap() } }
        .gesture(
            DragGesture(minimumDistance: 16).onEnded { drag in
                let across = drag.predictedEndTranslation.width
                guard abs(across) > 40, abs(across) > abs(drag.predictedEndTranslation.height) else { return }
                turn { $0.swipe(forward: across < 0) }
            }
        )
        .sensoryFeedback(.selection, trigger: changes)
    }

    /// The amount in a line stands out from its words, with a green arrow where it went up.
    private func words(_ line: HomePage.Line) -> Text {
        guard let amount = line.amount else { return Text(verbatim: line.start) }
        let shown = Text(verbatim: isHidden ? HiddenText.mask(amount.text) : amount.text)
            .font(Typeface.medium.font(17)).foregroundStyle(Color(.ink))
        let start = Text(verbatim: line.start)
        let end = Text(verbatim: line.end)
        guard let isUp = line.isUp else { return Text("\(start)\(shown)\(end)").monospacedDigit() }
        let arrow = Text(Image(systemName: isUp ? "arrow.up" : "arrow.down"))
            .font(.system(size: 14, weight: .bold)).foregroundStyle(Color(isUp ? .gain : .inkSoft))
        return Text("\(start)\(arrow) \(shown)\(end)").monospacedDigit()
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(pages) { page in
                Circle()
                    .fill(page.id == caption.page ? Color(.ink) : Color(.inkSoft).opacity(0.38))
                    .frame(width: 6, height: 6)
            }
        }
        .accessibilityHidden(true)
    }

    private func turn(_ change: (inout HomeCaption) -> Void) {
        let before = caption.page
        change(&caption)
        if caption.page != before { changes += 1 }
    }

    private var change: Animation { reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.5) }
    private var roll: ContentTransition { reduceMotion ? .opacity : .numericText(countsDown: caption.wentBack) }
}

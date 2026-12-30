import SwiftUI

/// Not shown for now: home is three numbers (`HomeSpentView`).
///
/// Every figure on home, in sight at once (owner, 30 Dec 2026): net worth with its change this month, and six tiles.
/// Nothing here is a button. The tiles stand in until the owner picks how home looks.
struct HomeFigures: View {
    let netWorth: HomePage?
    let tiles: [HomeTile]

    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 48
    @Environment(\.amountsHidden) private var isHidden

    private static let gap: CGFloat = 8

    var body: some View {
        VStack(spacing: 0) {
            if let netWorth {
                PrivateText(
                    netWorth.figure.text(estimate: netWorth.isEstimate),
                    signFont: Typeface.regular.font(25, relativeTo: .largeTitle), signRise: 8
                )
                .font(Typeface.bold.font(48, relativeTo: .largeTitle))
                .tracking(-1.25)
                .foregroundStyle(Color(.ink))
                .minimumScaleFactor(0.6)
                // As tall as its digits, so the spaces around it are the ones seen.
                .fixedSize(horizontal: false, vertical: true)
                .frame(height: size * 0.75)
                netWorth.line.words(isHidden: isHidden)
                    .font(Typeface.regular.font(17))
                    .foregroundStyle(Color(.inkSoft))
                    .minimumScaleFactor(0.6)
                    .padding(.top, 6)
            }
            Grid(horizontalSpacing: Self.gap, verticalSpacing: Self.gap) {
                ForEach(Array(stride(from: 0, to: tiles.count, by: 2)), id: \.self) { first in
                    GridRow {
                        ForEach(tiles[first..<min(first + 2, tiles.count)], content: Tile.init)
                    }
                }
            }
            .padding(.top, 19)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity)
    }
}

private struct Tile: View {
    let tile: HomeTile

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(tile.name)
                .font(Typeface.regular.font(12.5, relativeTo: .caption))
                .foregroundStyle(Color(.inkSoft))
            PrivateText(tile.figure.text(estimate: tile.isEstimate), signFont: Typeface.regular.font(16))
                .font(Typeface.semibold.font(19))
                .foregroundStyle(Color(.ink))
        }
        .minimumScaleFactor(0.7)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, minHeight: 60, alignment: .topLeading)
        .overlay {
            RoundedRectangle(cornerRadius: 16).strokeBorder(Color(.line), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

extension HomePage.Line {
    /// The amount in a line stands out from its words, with a green arrow where it went up.
    func words(isHidden: Bool) -> Text {
        guard let amount else { return Text(verbatim: start) }
        let shown = Text(verbatim: isHidden ? HiddenText.mask(amount.text) : amount.text)
            .font(Typeface.medium.font(17)).foregroundStyle(Color(.ink))
        let start = Text(verbatim: start)
        let end = Text(verbatim: end)
        guard let isUp else { return Text("\(start)\(shown)\(end)").monospacedDigit() }
        let arrow = Text(Image(systemName: isUp ? "arrow.up" : "arrow.down"))
            .font(.system(size: 14, weight: .bold)).foregroundStyle(Color(isUp ? .gain : .inkSoft))
        return Text("\(start)\(arrow) \(shown)\(end)").monospacedDigit()
    }
}

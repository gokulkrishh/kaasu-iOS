import SwiftUI

/// The lines under the wallet, with a hairline between them. Each opens in place, and several can be open at once.
struct LedgerList: View {
    let lines: [LedgerLine]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(lines) { line in
                VStack(spacing: 0) {
                    if line.id != lines.first?.id { RowLine() }
                    LedgerRow(line: line)
                }
            }
        }
    }
}

private struct LedgerRow: View {
    let line: LedgerLine

    @State private var isOpen = false
    @State private var showsAll = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fold: Fold { Fold(count: line.items.count, isOpen: showsAll) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .snappy) { isOpen.toggle() }
            } label: {
                heading
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? "expanded" : "collapsed")
            if isOpen {
                inside.transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // What opens comes out from under its own line and not over the next one.
        .clipped()
        .sensoryFeedback(.selection, trigger: isOpen)
    }

    private var heading: some View {
        HStack(spacing: 10) {
            pair {
                Text(line.title)
                    .font(Typeface.regular.font(19))
                    // A single word shrinks a little at the largest sizes, where it would break in two.
                    .lineLimit(line.title.contains(" ") ? nil : 1)
                    .minimumScaleFactor(0.5)
            } amount: {
                PrivateText(line.total.text(estimate: line.isEstimate), signFont: Typeface.regular.font(15))
                    .font(Typeface.semibold.font(19))
            }
            chevron
                .rotationEffect(.degrees(isOpen ? 180 : 0))
        }
        .foregroundStyle(Color(.ink))
        .padding(.vertical, 8)
        .frame(minHeight: 50)
        .contentShape(.rect)
    }

    private var inside: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(line.items.prefix(fold.shown)) { row($0) }
            if fold.hasButton {
                FoldButton(fold: fold, what: line.title.lowercased(), isOpen: $showsAll)
            }
            if let note = line.note {
                Group {
                    if line.noteShowsAmount { PrivateText(note) } else { Text(note) }
                }
                .font(Typeface.regular.font(13, relativeTo: .footnote))
                .foregroundStyle(Color(.inkSoft))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            }
        }
        .padding(.bottom, 16)
    }

    private func row(_ item: LedgerLine.Item) -> some View {
        HStack(spacing: 10) {
            pair {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) { name(of: item) }
                    VStack(alignment: .leading, spacing: 0) { name(of: item) }
                }
            } amount: {
                PrivateText(
                    item.amount.text(estimate: item.isEstimate),
                    signFont: Typeface.regular.font(13, relativeTo: .footnote)
                )
                .font(Typeface.regular.font(16))
                .foregroundStyle(Color(.ink))
            }
            // The amounts end level with the total, which has the chevron after it.
            chevron.hidden()
        }
        .padding(.vertical, typeSize.isAccessibilitySize ? 8 : 4)
        .frame(minHeight: 38)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func name(of item: LedgerLine.Item) -> some View {
        Text(item.name)
            .font(Typeface.regular.font(16))
            .foregroundStyle(Color(.inkSoft))
        if let detail = item.detail {
            Text(detail)
                .font(Typeface.regular.font(13, relativeTo: .footnote))
                .foregroundStyle(Color(.inkSoft))
        }
    }

    /// A name, then its amount at the far side. At the largest text sizes the name goes above the amount.
    private func pair(
        @ViewBuilder _ name: () -> some View, @ViewBuilder amount: () -> some View
    ) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout =
            isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            name()
                .frame(maxWidth: .infinity, alignment: .leading)
            amount()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: !isLarge, vertical: false)
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.down")
            .font(Typeface.semibold.font(14, relativeTo: .footnote))
            .foregroundStyle(Color(.inkSoft).opacity(0.6))
            // It stops growing before it takes the words' room.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityHidden(true)
    }
}

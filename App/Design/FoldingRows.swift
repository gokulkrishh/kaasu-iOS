import SwiftUI

/// Rows with a line between them: 3 at first, and a button for the rest (`Fold`).
struct FoldingRows<Item: Identifiable, Row: View>: View {
    let items: [Item]
    /// What the rows are, for VoiceOver: "Show 4 more, investments".
    let what: String
    @ViewBuilder let row: (Item) -> Row

    @State private var isOpen = false

    private var fold: Fold { Fold(count: items.count, isOpen: isOpen) }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(items.prefix(fold.shown)) { item in
                VStack(spacing: 0) {
                    if item.id != items.first?.id { RowLine() }
                    row(item)
                }
            }
            if fold.hasButton {
                RowLine()
                FoldButton(fold: fold, what: what, isOpen: $isOpen)
            }
        }
    }
}

/// "Show 4 more", then "Show less", in the smallest Liquid Glass (owner, 29 Dec 2026). The glass is about 30 points tall,
/// and a tap up to 44 points still counts.
struct FoldButton: View {
    let fold: Fold
    let what: String
    @Binding var isOpen: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .snappy) { isOpen.toggle() }
        } label: {
            HStack(spacing: 5) {
                Text(fold.label)
                Image(systemName: "chevron.down")
                    .imageScale(.small)
                    .rotationEffect(.degrees(isOpen ? 180 : 0))
            }
            .font(.footnote.bold())
            .foregroundStyle(Color(.blueText))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .frame(minHeight: 30)
            .glassEffect(.regular.interactive(), in: .capsule)
            .padding(.vertical, 7)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(fold.label), \(what)")
        .frame(maxWidth: .infinity)
    }
}

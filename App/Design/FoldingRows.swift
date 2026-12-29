import SwiftUI

/// Rows with a line between them: 3 at first, and a button for the rest (`Fold`).
struct FoldingRows<Item: Identifiable, Row: View>: View {
    let items: [Item]
    /// What the rows are, for VoiceOver: "Show 4 more, investments".
    let what: String
    @ViewBuilder let row: (Item) -> Row

    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
                Button {
                    withAnimation(reduceMotion ? nil : .snappy) { isOpen.toggle() }
                } label: {
                    HStack(spacing: 6) {
                        Text(fold.label)
                        Image(systemName: "chevron.down")
                            .imageScale(.small)
                            .rotationEffect(.degrees(isOpen ? 180 : 0))
                    }
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(.blueText))
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(fold.label), \(what)")
            }
        }
    }
}

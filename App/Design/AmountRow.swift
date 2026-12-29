import SwiftUI

/// A name and where the figure came from, then the figure. At the largest text sizes the figure goes under the name.
struct AmountRow<Leading: View>: View {
    let name: String
    let note: String
    var noteShowsAmount = false
    let value: String
    var detail: String?
    @ViewBuilder let leading: Leading

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout =
            isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            leading
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .fontWeight(.medium)
                    .foregroundStyle(Color(.ink))
                Group {
                    if noteShowsAmount { PrivateText(note) } else { Text(note) }
                }
                .font(.footnote)
                .foregroundStyle(Color(.inkSoft))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: isLarge ? .leading : .trailing, spacing: 2) {
                PrivateText(value)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color(.ink))
                if let detail {
                    PrivateText(detail)
                        .font(.footnote)
                        .foregroundStyle(Color(.inkSoft))
                }
            }
            .fixedSize(horizontal: !isLarge, vertical: false)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

extension AmountRow where Leading == EmptyView {
    init(_ holding: Holding) {
        self.init(
            name: holding.name, note: holding.source, noteShowsAmount: holding.sourceShowsAmount,
            value: holding.value.text(estimate: holding.isEstimate), detail: holding.detail
        ) { EmptyView() }
    }
}

import SwiftUI

/// The three numbers under the wallet: what the owner spent today, this week and this month (owner, 30 Dec 2026). All
/// are in sight, and nothing here is swiped or tapped.
struct HomeSpentView: View {
    let spent: SpentSums

    var body: some View {
        VStack(spacing: 30) {
            VStack(spacing: 4) {
                name("Today", size: 17)
                figure(spent.today)
                    .font(Typeface.bold.font(54, relativeTo: .largeTitle))
                    .tracking(-1.4)
            }
            .accessibilityElement(children: .combine)
            HStack(spacing: 0) {
                SpentPart(title: "This week", amount: spent.week)
                SpentPart(title: "This month", amount: spent.month)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func name(_ title: String, size: CGFloat) -> some View {
        Text(title)
            .font(Typeface.regular.font(size))
            .foregroundStyle(Color(.inkSoft))
    }

    private func figure(_ amount: Money) -> some View {
        PrivateText(amount.text).foregroundStyle(Color(.ink))
    }
}

/// One of the sums that stand side by side, here and on a card's page: its name, and the figure under it.
struct SpentPart: View {
    let title: String
    /// Nil isn't known, and shows a dash.
    let amount: Money?
    var size: CGFloat = 26
    var tracking: CGFloat = -0.5

    var body: some View {
        VStack(spacing: 3) {
            Text(title)
                .font(Typeface.regular.font(15))
                .foregroundStyle(Color(.inkSoft))
            PrivateText(amount?.text ?? "—")
                .foregroundStyle(amount == nil ? Color(.inkSoft) : Color(.ink))
                .font(Typeface.semibold.font(size, relativeTo: .title))
                .tracking(tracking)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

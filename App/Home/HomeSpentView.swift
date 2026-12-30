import SwiftUI

/// The three numbers under the wallet: what the owner spent today, this week and this month (owner, 30 Dec 2026). They
/// stand in one line, as on a card's page (owner, the same day), and nothing here is swiped or tapped. The line is as
/// tall as `HomeList.sums` says, which places the list under it.
struct HomeSpentView: View {
    let spent: SpentSums

    var body: some View {
        HStack(spacing: 0) {
            part("Today", spent.today)
            part("This week", spent.week)
            part("This month", spent.month)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, minHeight: HomeList.sums)
    }

    private func part(_ title: String, _ amount: Money) -> some View {
        SpentPart(title: title, amount: amount, size: 23, tracking: -0.45)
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
            PrivateText(amount?.text ?? "—", stars: .centre)
                .foregroundStyle(amount == nil ? Color(.inkSoft) : Color(.ink))
                .font(Typeface.semibold.font(size, relativeTo: .title))
                .tracking(tracking)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

import SwiftUI

/// The three numbers under the wallet: what the owner spent today, this week and this month (owner, 30 Dec 2026). They
/// stand in one line, as on a card's page (owner, the same day), and nothing here is swiped or tapped.
struct HomeSpentView: View {
    let spent: SpentSums

    /// Where the line's middle is in the space under the wallet: a little above that space's own.
    private static let middle = 0.45

    var body: some View {
        GeometryReader { space in
            HStack(spacing: 0) {
                part("Today", spent.today)
                part("This week", spent.week)
                part("This month", spent.month)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: space.size.width)
            .position(x: space.size.width / 2, y: space.size.height * Self.middle)
        }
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

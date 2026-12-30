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
                half("This week", spent.week)
                half("This month", spent.month)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func half(_ title: String, _ amount: Money) -> some View {
        VStack(spacing: 3) {
            name(title, size: 15)
            figure(amount)
                .font(Typeface.semibold.font(26, relativeTo: .title))
                .tracking(-0.5)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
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

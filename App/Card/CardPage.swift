import SwiftUI

/// One credit card: its picture, what is due and when, what the next bill has so far, and this month's expenses on it.
struct CardPage: View {
    let card: CreditCard
    let overview: Overview
    let lock: AppLock

    var body: some View {
        let expenses = overview.expenses(on: card)
        let nextBill = overview.nextBill(for: card)
        ScrollView {
            VStack(spacing: 30) {
                VStack(spacing: 12) {
                    Image(card.art.image)
                        .resizable()
                        .aspectRatio(WalletPose.card.width / WalletPose.card.height, contentMode: .fit)
                        .clipShape(.rect(cornerRadius: 14))
                        .shadow(color: .black.opacity(0.26), radius: 12, y: 10)
                        .accessibilityLabel("\(card.bank) \(card.name) card")
                    Text("\(card.bank) ·· \(card.lastFour)")
                        .font(.subheadline)
                        .foregroundStyle(Color(.inkSoft))
                        .multilineTextAlignment(.center)
                        .accessibilityLabel("\(card.bank), ending \(card.lastFour)")
                }
                due(nextBill)
                PageSection(
                    title: "Spent in \(overview.spending.monthName)", total: expenses.map(\.amount).total.text
                ) {
                    if expenses.isEmpty {
                        Text("Nothing yet.")
                            .foregroundStyle(Color(.inkSoft))
                            .padding(.vertical, 14)
                    }
                    FoldingRows(items: expenses, what: "expenses") { expense in
                        AmountRow(
                            name: expense.merchant,
                            note: "\(expense.category.rawValue) · \(expense.date.text(today: overview.today))",
                            value: expense.amount.text
                        ) { EmptyView() }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .background(Color(.page))
        .navigationTitle(card.name)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) { if lock.isLocked { UnlockBar(lock: lock) } }
    }

    private func due(_ nextBill: Money) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Due \(card.dueDate.short), \(card.dueDate.distance(from: overview.today))")
                    .font(.subheadline)
                PrivateText(card.due.text)
                    .font(.title.bold())
                    .foregroundStyle(Color(.ink))
                Text("From your statement, \(card.statementDate.short)").font(.footnote)
            }
            .foregroundStyle(Color(.inkSoft))
            .padding(.vertical, 14)
            .accessibilityElement(children: .combine)
            RowLine()
            AmountRow(
                name: "On the next bill", note: "From alerts, \(overview.today.short)",
                value: nextBill.text(estimate: nextBill != .rupees(0))
            ) { EmptyView() }
        }
        .pageCard()
    }
}

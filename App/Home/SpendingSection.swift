import Charts
import SwiftUI

/// This month's spending, the months before it, and the latest expenses.
struct SpendingSection: View {
    @Binding var spending: Spending

    var body: some View {
        PageSection(title: "Spent in \(spending.monthName)") {
            VStack(alignment: .leading, spacing: 0) {
                PrivateText(spending.thisMonth.text)
                    .font(.title.bold())
                    .foregroundStyle(Color(.ink))
                    .padding(.top, 14)
                if let comparison = spending.comparison {
                    PrivateText(comparison)
                        .font(.subheadline)
                        .foregroundStyle(Color(.inkSoft))
                        .padding(.top, 4)
                }
                MonthBars(months: spending.months)
                    .padding(.vertical, 16)
                RowLine()
                FoldingRows(items: spending.expenses, what: "expenses", row: row)
            }
        }
    }

    private func row(_ expense: Expense) -> some View {
        HStack(spacing: 12) {
            AmountRow(name: expense.merchant, note: expense.note, value: expense.amount.text) { EmptyView() }
            if expense.needsApp {
                Menu {
                    ForEach(["Google Pay", "PhonePe", "Paytm", "BHIM"], id: \.self) { app in
                        Button(app) { set(app, for: expense.id) }
                    }
                } label: {
                    Text("Which app?")
                        .font(.footnote.bold())
                        .foregroundStyle(Color(.blueText))
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(Color.accentColor.opacity(0.12), in: .rect(cornerRadius: 22))
                }
                .accessibilityLabel("Which app paid \(expense.merchant)?")
            }
        }
    }

    private func set(_ app: String, for id: Expense.ID) {
        guard let index = spending.expenses.firstIndex(where: { $0.id == id }) else { return }
        spending.expenses[index].paidWith = app
    }
}

/// Six months as bars, this month in the accent colour. While amounts are hidden the bars are all one height: their
/// pattern would show through a blur.
private struct MonthBars: View {
    let months: [Spending.Month]

    @Environment(\.amountsHidden) private var isHidden
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Chart(months) { month in
            BarMark(
                x: .value("Month", month.id),
                y: .value("Spent", isHidden ? 1 : Double(month.spent.minorUnits) / Double(highest)),
                width: .ratio(0.82)
            )
            .cornerRadius(7)
            .foregroundStyle(month.id == months.last?.id ? Color.accentColor : Color(.barQuiet))
        }
        .chartYScale(domain: 0...1)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel().font(.footnote).foregroundStyle(Color(.inkSoft))
            }
        }
        .frame(height: 104)
        .blur(radius: isHidden ? 6 : 0)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.5), value: isHidden)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Spending by month")
        .accessibilityValue(isHidden ? "Hidden" : months.map { "\($0.id) \($0.spent.text)" }.joined(separator: ", "))
    }

    private var highest: Int { max(months.map(\.spent.minorUnits).max() ?? 1, 1) }
}

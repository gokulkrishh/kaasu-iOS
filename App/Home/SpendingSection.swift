import Charts
import SwiftUI

/// This month's spending, the months before it, and the latest expenses.
struct SpendingSection: View {
    @Binding var spending: Spending
    let today: Day

    /// The page shows the latest few. Search finds the rest.
    private static let latest = 5

    @Environment(\.dynamicTypeSize) private var typeSize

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
                FoldingRows(items: Array(spending.expenses.prefix(Self.latest)), what: "expenses", row: row)
            }
        }
    }

    private func row(_ expense: Expense) -> some View {
        let layout =
            typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            AmountRow(name: expense.merchant, note: expense.note(today: today), value: expense.amount.text) {
                EmptyView()
            }
            if expense.needsApp {
                Menu {
                    ForEach(Expense.upiApps, id: \.self) { app in
                        Button(app) { set(app, for: expense.id) }
                    }
                } label: {
                    Text("Which app?").smallGlassWords()
                }
                .menuStyle(.button)
                .smallGlass()
                .accessibilityLabel("Which app paid \(expense.merchant)?")
                .padding(.bottom, typeSize.isAccessibilitySize ? 12 : 0)
            }
        }
    }

    private func set(_ app: String, for id: Expense.ID) {
        guard let index = spending.expenses.firstIndex(where: { $0.id == id }) else { return }
        spending.expenses[index].paidWith = app
    }
}

/// Six months as bars, this month in the accent colour. While amounts are hidden the bars are all one height and one
/// colour, so nothing shows.
private struct MonthBars: View {
    let months: [Spending.Month]

    @Environment(\.amountsHidden) private var isHidden
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Chart(months) { month in
            BarMark(
                x: .value("Month", month.month.short),
                y: .value("Spent", isHidden ? 1 : Double(month.spent.minorUnits) / Double(highest)),
                width: .ratio(0.82)
            )
            .cornerRadius(7)
            .foregroundStyle(month.id == months.last?.id && !isHidden ? Color.accentColor : Color(.barQuiet))
        }
        .chartYScale(domain: 0...1)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel().font(.footnote).foregroundStyle(Color(.inkSoft))
            }
        }
        .frame(height: 104)
        // Six months side by side: larger names would run into each other. VoiceOver reads them in full.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.5), value: isHidden)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Spending by month")
        .accessibilityValue(
            isHidden ? "Hidden" : months.map { "\($0.month.name) \($0.spent.text)" }.joined(separator: ", "))
    }

    private var highest: Int { max(months.map(\.spent.minorUnits).max() ?? 1, 1) }
}

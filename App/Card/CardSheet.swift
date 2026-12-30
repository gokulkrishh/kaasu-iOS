import SwiftUI

/// What stands under one card: what is due, what was spent on it today, this week and this month, and its activity
/// (owner, 30 Dec 2026). It moves with its card.
struct CardSheet: View {
    let card: CreditCard
    let overview: Overview
    let typed: String
    /// The search field is in use. What is over the title folds away, so the results start at the top.
    let isSearching: Bool
    /// Only the front card's sheet is read out.
    let isFront: Bool
    @Binding var sort: CardHistory.Sort
    /// Nil shows every category.
    @Binding var category: Category?
    let remove: () -> Void

    @State private var asksToRemove = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let sides: CGFloat = 24

    var body: some View {
        let history = overview.history(of: card)
        VStack(spacing: 0) {
            VStack(spacing: 22) {
                due
                // The app doesn't know that nothing was spent on a card just added, so it doesn't say ₹0.
                if !history.expenses.isEmpty { sums(history.expenses) }
            }
            .padding(.top, 20)
            .padding(.bottom, 31)
            .foldsAway(isSearching, isHeard: isFront, reduceMotion: reduceMotion)
            Group {
                if history.expenses.isEmpty {
                    nothingYet
                } else {
                    title(history.categories)
                    rows(history.shown(search: typed, sort: sort, only: category))
                        .padding(.top, 8)
                }
            }
            .accessibilityHidden(!isFront)
        }
        .padding(.horizontal, Self.sides)
    }

    /// One quiet line: the sums under it are what the page is about.
    private var due: some View {
        HStack(spacing: 0) {
            if let due = card.due, let date = card.dueDate {
                PrivateText(due.text)
                    .font(Typeface.medium.font(16))
                    .foregroundStyle(Color(.ink))
                Text(" due on \(date.short)")
            } else {
                Text("No statement yet")
            }
        }
        .font(Typeface.regular.font(16))
        .foregroundStyle(Color(.inkSoft))
        .lineLimit(1)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func sums(_ expenses: [Expense]) -> some View {
        let spent = SpentSums(expenses, today: overview.today, firstWeekday: Calendar.current.firstWeekday)
        return HStack(spacing: 0) {
            SpentPart(title: "Today", amount: spent.today, size: 23, tracking: -0.45)
            SpentPart(title: "This week", amount: spent.week, size: 23, tracking: -0.45)
            SpentPart(title: "This month", amount: spent.month, size: 23, tracking: -0.45)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private func title(_ categories: [Category]) -> some View {
        HStack(spacing: 0) {
            Text("Activity")
                .font(Typeface.bold.font(22, relativeTo: .title2))
                .tracking(-0.4)
                .foregroundStyle(Color(.ink))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 12)
            HStack(spacing: 0) {
                Menu {
                    Picker("Sort", selection: $sort) {
                        ForEach(CardHistory.Sort.allCases, id: \.self) { Text($0.rawValue) }
                    }
                } label: {
                    sign("arrow.up.arrow.down")
                }
                .accessibilityLabel("Sort")
                Menu {
                    Picker("Filter", selection: $category) {
                        Text("All").tag(Category?.none)
                        ForEach(categories, id: \.self) { Text($0.rawValue).tag(Category?.some($0)) }
                    }
                } label: {
                    // So a filter that is on shows.
                    sign("line.3.horizontal.decrease")
                        .foregroundStyle(category == nil ? Color(.ink) : Color.accentColor)
                }
                .accessibilityLabel("Filter")
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color(.ink))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .glassEffect(.regular.interactive(), in: MiddleCapsule(inset: Self.overGlass))
            .padding(.vertical, -Self.overGlass)
        }
        .frame(height: Self.glass)
    }

    private static let glass: CGFloat = 36
    /// How far a tap reaches over and under the glass, which makes 44 points.
    private static let overGlass: CGFloat = 4

    private func sign(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 15, weight: .semibold))
            .frame(width: 42, height: Self.glass + Self.overGlass * 2)
            .contentShape(.rect)
    }

    /// Not folded to 3 items: this page is the list.
    private func rows(_ expenses: [Expense]) -> some View {
        // With Reduce Motion the list fades into its place as a search starts, and doesn't move there.
        let fades = reduceMotion && isSearching
        return ZStack(alignment: .top) {
            LazyVStack(spacing: 0) {
                ForEach(expenses) { expense in
                    ActivityRow(expense: expense, today: overview.today, hasLine: expense.id != expenses.last?.id)
                }
                if expenses.isEmpty {
                    Text("Nothing matches.")
                        .font(Typeface.regular.font(17))
                        .foregroundStyle(Color(.inkSoft))
                        .frame(maxWidth: .infinity, minHeight: 54)
                }
            }
            .id(fades)
            .transition(.opacity)
        }
        .animation(.easeOut(duration: 0.3), value: fades)
    }

    /// A card the owner has just added has no spending, and here it can be taken out again.
    private var nothingYet: some View {
        VStack(spacing: 20) {
            Text("No spending yet.")
                .font(Typeface.regular.font(17))
                .foregroundStyle(Color(.inkSoft))
            if case .scanned = card.art {
                SmallButton("Remove card") { asksToRemove = true }
                    .confirmationDialog("Remove \(card.name)?", isPresented: $asksToRemove, titleVisibility: .visible) {
                        Button("Remove card", role: .destructive, action: remove)
                    } message: {
                        Text("Its picture is deleted from this iPhone.")
                    }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

extension View {
    /// Kept while it is folded, so it comes back as it was. It goes upwards, or with Reduce Motion fades where it is.
    func foldsAway(_ isFolded: Bool, isHeard: Bool = true, reduceMotion: Bool) -> some View {
        // One picture, so all of it fades together.
        compositingGroup()
            .opacity(isFolded ? 0 : 1)
            .animation(.easeOut(duration: 0.25), value: isFolded)
            .frame(height: isFolded ? 0 : nil, alignment: reduceMotion ? .top : .bottom)
            .allowsHitTesting(!isFolded)
            .accessibilityHidden(isFolded || !isHeard)
    }
}

/// A capsule across the middle of a taller area, so a tap can land a little over or under the glass.
nonisolated private struct MiddleCapsule: Shape {
    let inset: CGFloat

    func path(in rect: CGRect) -> Path { Capsule().path(in: rect.insetBy(dx: 0, dy: inset)) }
}

/// One expense on one line (owner, 30 Dec 2026), with a symbol for the kind of spend.
private struct ActivityRow: View {
    let expense: Expense
    let today: Day
    let hasLine: Bool

    private static let circle: CGFloat = 36
    private static let gap: CGFloat = 12

    var body: some View {
        HStack(spacing: Self.gap) {
            Image(systemName: expense.category.symbol)
                .font(.system(size: 16))
                .foregroundStyle(Color(.inkSoft))
                .frame(width: Self.circle, height: Self.circle)
                .background(Color(.card), in: .circle)
                .accessibilityHidden(true)
            Text(verbatim: expense.merchant)
                .foregroundStyle(Color(.ink))
            Spacer(minLength: 0)
            Text(verbatim: expense.date.text(today: today))
                .font(Typeface.regular.font(15))
                .foregroundStyle(Color(.inkSoft))
            PrivateText(expense.amount.text)
                .font(Typeface.medium.font(17))
                .foregroundStyle(Color(.ink))
                .frame(minWidth: 64, alignment: .trailing)
        }
        .font(Typeface.regular.font(17))
        .lineLimit(1)
        .frame(minHeight: 54)
        .overlay(alignment: .bottom) {
            if hasLine { RowLine().padding(.leading, Self.circle + Self.gap) }
        }
        .accessibilityElement(children: .combine)
    }
}

import SwiftUI

/// One card's activity: its expenses, under the head that all the cards share (`CardHead`). It moves with its card
/// (owner, 30 Dec 2026).
struct CardSheet: View {
    let card: CreditCard
    let history: CardHistory
    let today: Day
    let typed: String
    /// What the words typed were read as, when they aren't looked for as they are.
    let filter: SpendFilter?
    /// The words are with the model on the iPhone.
    let isAsking: Bool
    /// The search field is in use.
    let isSearching: Bool
    let sort: CardHistory.Sort
    /// Nil shows every category.
    let category: Category?
    /// The screen's height, and how much of it the keyboard covers.
    let screen: CGFloat
    let keyboard: CGFloat
    let remove: () -> Void

    @State private var asksToRemove = false
    /// The months that show more than their first 5.
    @State private var openMonths: Set<YearMonth?> = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// The space on each side, of the head too.
    static let sides: CGFloat = 24

    var body: some View {
        Group {
            if history.expenses.isEmpty {
                nothingYet
            } else {
                rows(history.groups(search: typed, as: filter, sort: sort, only: category))
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, Self.sides)
    }

    /// By month, each with its first 5 and a button for the rest. No lines between them (owner, 30 Dec 2026).
    private func rows(_ groups: [CardHistory.Group]) -> some View {
        // With Reduce Motion the list fades into its place as a search starts, and doesn't move there.
        let fades = reduceMotion && isSearching
        return ZStack(alignment: .top) {
            VStack(spacing: 0) {
                if let filter { ReadAs(text: filter.text(today: today)) }
                ForEach(groups) { group in
                    let fold = CardHistory.fold(
                        group, isOpen: openMonths.contains(group.id), search: typed, only: category)
                    // Each month's rows soften by themselves: glass doesn't draw inside that effect, and the button is glass.
                    RowStack(isLazy: fold == nil) {
                        if let title = group.title(today: today) {
                            MonthTitle(title: title, isFirst: group.id == groups.first?.id)
                        }
                        ForEach(group.expenses.prefix(fold?.shown ?? group.expenses.count)) { expense in
                            ActivityRow(expense: expense, today: today)
                        }
                    }
                    .softensAtBottom(screen: screen, keyboard: keyboard, reduceTransparency: reduceTransparency)
                    if let fold, fold.hasButton {
                        FoldButton(fold: fold, what: group.title(today: today) ?? "", isOpen: isOpen(group.id))
                            .softensWholeAtBottom(
                                screen: screen, keyboard: keyboard, reduceTransparency: reduceTransparency)
                    }
                }
                if groups.isEmpty {
                    Text(isAsking ? "Looking…" : "Nothing matches.")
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

    private func isOpen(_ month: YearMonth?) -> Binding<Bool> {
        Binding {
            openMonths.contains(month)
        } set: {
            if $0 { openMonths.insert(month) } else { openMonths.remove(month) }
        }
    }

    /// A card the owner has just added has no spending, and here it can be taken out again.
    private var nothingYet: some View {
        VStack(spacing: 8) {
            Text("No spending yet.")
                .font(Typeface.regular.font(17))
                .foregroundStyle(Color(.inkSoft))
                .frame(minHeight: 54)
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
    /// `atOnce` is for a page that is scrolled down, where it would flash by.
    func foldsAway(_ isFolded: Bool, atOnce: Bool, reduceMotion: Bool) -> some View {
        // One picture, so all of it fades together.
        compositingGroup()
            .opacity(isFolded ? 0 : 1)
            .animation(atOnce ? nil : .easeOut(duration: 0.25), value: isFolded)
            // It keeps its own height while the frame closes, or its lines would be pushed into each other.
            .fixedSize(horizontal: false, vertical: true)
            .frame(height: isFolded ? 0 : nil, alignment: reduceMotion ? .top : .bottom)
            .allowsHitTesting(!isFolded)
            .accessibilityHidden(isFolded)
    }
}

/// What a search in plain words was read as, "Food, 21 to 27 Dec", so a wrong reading is easy to see. The field's own Clear
/// takes it away.
private struct ReadAs: View {
    let text: String

    var body: some View {
        Text(verbatim: text)
            .font(Typeface.medium.font(17))
            .foregroundStyle(Color(.ink))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 2)
            .padding(.bottom, 10)
    }
}

/// A month's name over its expenses (owner, 30 Dec 2026). It goes with them: it isn't pinned to the top, where the back and
/// search buttons are.
private struct MonthTitle: View {
    let title: String
    let isFirst: Bool

    var body: some View {
        Text(verbatim: title)
            .font(Typeface.medium.font(15))
            .foregroundStyle(Color(.inkSoft))
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            // The sheet has 8 points of its own over the first.
            .padding(.top, isFirst ? 2 : 22)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A lazy stack takes a row away as soon as a month opening above it will push the row off the screen, so it blinks out before
/// it has moved. Only a list that shows everything, which can be long, is lazy.
private struct RowStack<Rows: View>: View {
    let isLazy: Bool
    @ViewBuilder let rows: Rows

    var body: some View {
        if isLazy { LazyVStack(spacing: 0) { rows } } else { VStack(spacing: 0) { rows } }
    }
}

/// One expense on one line (owner, 30 Dec 2026), with a symbol for the kind of spend. Nothing in it goes by its place in the
/// list: a lazy list may keep a row as it was when the order changes.
private struct ActivityRow: View {
    let expense: Expense
    let today: Day

    @Environment(ShopShelf.self) private var shops

    private static let circle: CGFloat = 36
    /// How far a tap reaches round the symbol, which makes 44 points.
    private static let roundCircle: CGFloat = 4

    var body: some View {
        HStack(spacing: 12) {
            kind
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
        .accessibilityElement(children: .combine)
    }

    /// The symbol, and a tap on it to say the shop is another kind. It counts for every spend there, from now on.
    private var kind: some View {
        Menu {
            Picker("Category", selection: category) {
                ForEach(Category.forShops) { Label($0.rawValue, systemImage: $0.symbol) }
            }
        } label: {
            Image(systemName: expense.category.symbol)
                .font(.system(size: 16))
                .foregroundStyle(Color(.inkSoft))
                .frame(width: Self.circle, height: Self.circle)
                .background(Color(.card), in: .circle)
                .padding(Self.roundCircle)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .menuOrder(.fixed)
        .padding(-Self.roundCircle)
        .accessibilityLabel(expense.category.rawValue)
        .accessibilityHint("Changes the category")
    }

    private var category: Binding<Category> {
        Binding {
            expense.category
        } set: {
            shops.correct(expense.merchant, to: $0)
        }
    }
}

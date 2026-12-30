import SwiftUI

/// What stands still under the row of cards (owner, 30 Dec 2026): what is due on the front card, what was spent on it
/// today, this week and this month, and the title of its activity with sort and filter. There is one for all the cards,
/// so when another comes to the front, its figures roll to that card's.
struct CardHead: View {
    /// The card nearest the front, also during a swipe.
    let card: CreditCard
    /// Nil while nothing is known to be spent on it.
    let spent: SpentSums?
    /// The categories of the card the last swipe ended on. None turns sort and filter off.
    let categories: [Category]
    /// The search field is in use. What is over the title folds away, so the results start at the top.
    let isSearching: Bool
    /// The page is scrolled down, so nothing is seen to fold away.
    let foldsAtOnce: Bool
    @Binding var sort: CardHistory.Sort
    /// Nil shows every category.
    @Binding var category: Category?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 22) {
                due
                sums
            }
            // Only here, so the cards and the lists keep their own movement.
            .animation(reduceMotion ? .easeOut(duration: 0.3) : .snappy(duration: 0.35), value: card.id)
            .padding(.top, 20)
            .padding(.bottom, 31)
            .foldsAway(isSearching, atOnce: foldsAtOnce, reduceMotion: reduceMotion)
            title
        }
        .padding(.horizontal, CardSheet.sides)
    }

    /// Apple's counter. A figure that grows rolls one way, and one that falls the other.
    private func roll(_ amount: Money?) -> ContentTransition {
        reduceMotion ? .opacity : .numericText(value: Double(amount?.minorUnits ?? 0))
    }

    /// The line that goes is gone before the other one shows, so they are never read over each other.
    private static let oneAfterTheOther = AnyTransition.asymmetric(
        insertion: .opacity.animation(.easeOut(duration: 0.15).delay(0.15)),
        removal: .opacity.animation(.easeOut(duration: 0.15)))

    /// One quiet line: the sums under it are what the page is about.
    private var due: some View {
        ZStack {
            if let due = card.due, let date = card.dueDate {
                HStack(spacing: 0) {
                    PrivateText(due.text)
                        .font(Typeface.medium.font(16))
                        .foregroundStyle(Color(.ink))
                        .contentTransition(roll(due))
                    Text(" due on \(date.short)")
                        .contentTransition(reduceMotion ? .opacity : .numericText())
                }
                .transition(Self.oneAfterTheOther)
            } else {
                Text("No statement yet").transition(Self.oneAfterTheOther)
            }
        }
        .font(Typeface.regular.font(16))
        .foregroundStyle(Color(.inkSoft))
        .lineLimit(1)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var sums: some View {
        HStack(spacing: 0) {
            sum("Today", spent?.today)
            sum("This week", spent?.week)
            sum("This month", spent?.month)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityHidden(spent == nil)
        .overlay {
            if spent == nil {
                Color.clear.accessibilityElement().accessibilityLabel("No spending known")
            }
        }
    }

    private func sum(_ name: String, _ amount: Money?) -> some View {
        SpentPart(title: name, amount: amount, size: 23, tracking: -0.45).contentTransition(roll(amount))
    }

    private var title: some View {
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
            .disabled(categories.isEmpty)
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
}

/// A capsule across the middle of a taller area, so a tap can land a little over or under the glass.
nonisolated private struct MiddleCapsule: Shape {
    let inset: CGFloat

    func path(in rect: CGRect) -> Path { Capsule().path(in: rect.insetBy(dx: 0, dy: inset)) }
}

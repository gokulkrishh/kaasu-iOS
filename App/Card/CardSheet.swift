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
    /// The page has come to rest on this card.
    let isInFront: Bool
    /// Where the page blurs into its top and its bottom.
    let edges: SoftEdges

    /// The months that show more than their first 5.
    @State private var openMonths: Set<YearMonth?> = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// The space on each side, of the head too.
    static let sides: CGFloat = 24
    /// More rows than any iPhone shows at once.
    private static let inSight = 24

    var body: some View {
        Group {
            if history.expenses.isEmpty {
                NothingYet(isInFront: isInFront, isSearching: isSearching, edges: edges)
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
                if let filter {
                    // It goes under the top bar with the rows.
                    ReadAs(text: filter.text(today: today)).softens(at: edges, reduceTransparency: reduceTransparency)
                }
                ForEach(groups) { group in
                    let fold = CardHistory.fold(
                        group, isOpen: openMonths.contains(group.id), search: typed, only: category)
                    // Each month's rows soften by themselves: glass doesn't draw inside that effect, and the button is glass.
                    // A list that is drawn away from its place can't be lazy, or the rows in sight wouldn't be made.
                    RowStack(isLazy: fold == nil && isInFront) {
                        if let title = group.title(today: today) {
                            MonthTitle(title: title, isFirst: group.id == groups.first?.id)
                        }
                        ForEach(group.expenses.prefix(fold?.shown ?? (isInFront ? group.expenses.count : Self.inSight)))
                        { expense in
                            ActivityRow(expense: expense, today: today)
                        }
                    }
                    .softens(at: edges, reduceTransparency: reduceTransparency)
                    // Over the rows and not in them: inside that effect a menu is drawn as a yellow sign, and opens nothing.
                    .overlayPreferenceValue(SymbolPlaces.self) { CategoryMenus(places: $0) }
                    if let fold, fold.hasButton {
                        FoldButton(fold: fold, what: group.title(today: today) ?? "", isOpen: isOpen(group.id))
                            .softensWhole(at: edges, reduceTransparency: reduceTransparency)
                    }
                }
                if groups.isEmpty {
                    Text(isAsking ? "Looking…" : "Nothing matches.")
                        .font(Typeface.regular.font(17))
                        .foregroundStyle(Color(.inkSoft))
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .standsInTheMiddle(above: edges)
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
}

/// A card the owner has just added has no spending. The words and the coin over them stand together in the middle of the
/// empty space (`EmptyCardPlace`). A search takes the coin away, and the words go to the middle of what the keyboard leaves.
/// The bin that takes the card out again is at the top of the page, beside Search (owner, 30 Dec 2026).
private struct NothingYet: View {
    let isInFront: Bool
    let isSearching: Bool
    let edges: SoftEdges

    /// Where the coin goes.
    @State private var place: EmptyCardPlace?
    /// The page has come to rest on this card since, at its top. From then on the place stays, so the coin doesn't change
    /// size while the page is pulled or folded.
    @State private var isKept = false
    /// Where the space begins on the screen.
    @State private var top: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let row: CGFloat = 54

    var body: some View {
        Text("No spending yet.")
            .font(Typeface.regular.font(17))
            .foregroundStyle(Color(.inkSoft))
            .frame(maxWidth: .infinity, minHeight: Self.row)
            .offset(y: isSearching ? 0 : CGFloat(place?.words ?? 0))
            .overlay {
                if let place {
                    EmptyCardCoin(place: place, isInFront: isInFront && !isSearching)
                        // As wide as the page: it rolls in from the edge.
                        .padding(.horizontal, -CardSheet.sides)
                        .offset(y: -CGFloat(place.coin))
                        .opacity(isSearching ? 0 : 1)
                }
            }
            .animation(reduceMotion ? nil : CardTopBar.movement, value: isSearching)
            .standsInTheMiddle(above: edges)
            // Down to the bottom of the coin, so a tap on it is a tap on the page's content. That is above the bottom of the
            // screen, so the page still doesn't scroll.
            .frame(minHeight: place.map { max(Self.row, CGFloat($0.reach)) }, alignment: .top)
            .onGeometryChange(for: CGFloat.self) {
                $0.frame(in: .global).minY
            } action: {
                find(top: $0)
            }
            .onChange(of: edges.screen) { find(top: top) }
            .onChange(of: isInFront) { find(top: top) }
    }

    private func find(top: CGFloat) {
        guard !isKept else { return }
        self.top = top
        guard !isSearching, edges.keyboard == 0, top > 0, edges.screen > top else { return }
        place = EmptyCardPlace(room: Double(edges.screen - top))
        isKept = isInFront
    }
}

extension View {
    /// For the one line that says a card's activity has nothing to show (owner, 31 Dec 2026: "move this text to center").
    /// It is drawn in the middle of the empty space under the Activity row, down to the screen's bottom edge, or to the
    /// keyboard. In the page it stays where a first row would be, so the page is no taller for it and doesn't scroll.
    fileprivate func standsInTheMiddle(above edges: SoftEdges) -> some View { modifier(InTheMiddle(edges: edges)) }
}

private struct InTheMiddle: ViewModifier, Animatable {
    var edges: SoftEdges

    /// The keyboard comes up under it frame by frame, as it does under the soft edge.
    var animatableData: CGFloat {
        get { edges.keyboard }
        set { edges.keyboard = newValue }
    }

    func body(content: Content) -> some View {
        content.visualEffect { [edges] content, proxy in
            let frame = proxy.frame(in: .global)
            let room = edges.screen - edges.keyboard - frame.minY
            return content.offset(y: max(0, (room - frame.height) / 2))
        }
    }
}

extension View {
    /// Kept while it is folded, so it comes back as it was. It goes up under the top bar, and what is under it comes along,
    /// frame by frame, so the soft edge sees where it is. With Reduce Motion it fades where it is.
    func foldsAway(_ isFolded: Bool, reduceMotion: Bool) -> some View {
        FoldsUp(folded: isFolded ? 1 : 0, staysPut: reduceMotion) {
            // One picture, so all of it fades together.
            compositingGroup()
                .modifier(GoneAtTheEnd(folded: isFolded && !reduceMotion ? 1 : 0))
                .opacity(isFolded && reduceMotion ? 0 : 1)
                .animation(.easeOut(duration: 0.3), value: isFolded && reduceMotion)
        }
        .allowsHitTesting(!isFolded)
        .accessibilityHidden(isFolded)
    }
}

/// Closes over its one view from below, which keeps its own height.
private struct FoldsUp: Layout {
    /// 0 is open, 1 folded.
    var folded: CGFloat
    let staysPut: Bool

    var animatableData: CGFloat {
        get { folded }
        set { folded = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let size = subviews.first?.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)) ?? .zero
        return CGSize(width: size.width, height: size.height * (1 - folded))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(
            at: CGPoint(x: bounds.minX, y: staysPut ? bounds.minY : bounds.maxY),
            anchor: staysPut ? .topLeading : .bottomLeading,
            proposal: ProposedViewSize(width: bounds.width, height: nil))
    }
}

/// The end of the fold is behind the top bar's glass, where the soft edge leaves a little of it to be seen.
private struct GoneAtTheEnd: ViewModifier, Animatable {
    var folded: CGFloat

    var animatableData: CGFloat {
        get { folded }
        set { folded = newValue }
    }

    func body(content: Content) -> some View { content.opacity(min(1, (1 - folded) / 0.07)) }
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

    private static let circle: CGFloat = 36

    var body: some View {
        HStack(spacing: 12) {
            symbol
            Text(verbatim: expense.merchant)
                .foregroundStyle(Color(.ink))
                // A name that nearly fits gets a little smaller before it is cut.
                .minimumScaleFactor(0.85)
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

    /// Only the picture. The menu that changes the kind lies over it, outside the list's soft edges (`CategoryMenus`).
    private var symbol: some View {
        Image(systemName: expense.category.symbol)
            .font(.system(size: 16))
            .foregroundStyle(Color(.inkSoft))
            .frame(width: Self.circle, height: Self.circle)
            .background(Color(.card), in: .circle)
            .accessibilityHidden(true)
            .anchorPreference(key: SymbolPlaces.self, value: .bounds) { [SymbolPlace(expense: expense, bounds: $0)] }
    }
}

/// Where one row's round symbol is.
nonisolated private struct SymbolPlace {
    let expense: Expense
    let bounds: Anchor<CGRect>
}

/// The symbols of a month's rows, for the menus that lie over them.
nonisolated private struct SymbolPlaces: PreferenceKey {
    static var defaultValue: [SymbolPlace] { [] }

    static func reduce(value: inout [SymbolPlace], nextValue: () -> [SymbolPlace]) {
        value.append(contentsOf: nextValue())
    }
}

/// A tap on a row's symbol says the shop is another kind. It counts for every spend there, from now on. Each menu is clear
/// and lies over its symbol, which the row draws: a menu can't be drawn inside the shader that blurs the list's edges. In
/// build 26 SwiftUI put a yellow sign in its place there, and a tap opened nothing (31 Dec 2026).
private struct CategoryMenus: View {
    let places: [SymbolPlace]

    @Environment(ShopShelf.self) private var shops

    /// How far a tap reaches round the symbol, which makes 44 points.
    private static let reach: CGFloat = 4

    var body: some View {
        GeometryReader { proxy in
            ForEach(places, id: \.expense.id) { place in
                let frame = proxy[place.bounds].insetBy(dx: -Self.reach, dy: -Self.reach)
                Menu {
                    Picker("Category", selection: category(of: place.expense)) {
                        ForEach(Category.forShops) { Label($0.rawValue, systemImage: $0.symbol) }
                    }
                } label: {
                    Color.clear.contentShape(.rect)
                }
                .buttonStyle(.plain)
                .menuOrder(.fixed)
                .frame(width: frame.width, height: frame.height)
                .position(x: frame.midX, y: frame.midY)
                .accessibilityLabel("\(place.expense.merchant), \(place.expense.category.rawValue)")
                .accessibilityHint("Changes the category")
            }
        }
    }

    private func category(of expense: Expense) -> Binding<Category> {
        Binding {
            expense.category
        } set: {
            shops.correct(expense.merchant, to: $0)
        }
    }
}

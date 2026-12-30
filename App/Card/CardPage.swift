import SwiftUI

/// The details page (owner, 30 Dec 2026): the cards side by side, what is due on the one in front, and every expense on
/// it, to search, sort and filter. A swipe goes to the next card, and a tap turns the card over.
struct CardPage: View {
    let overview: Overview
    /// The card in front.
    @State private var current: CreditCard.ID
    @State private var position = ScrollPosition(idType: CreditCard.ID.self)
    @State private var isFlipped = false
    /// Turns by a tap, so the one a swipe undoes isn't felt.
    @State private var flips = 0
    @State private var typed = ""
    /// The search field is in use. The card and what is due fold away, so the results start at the top.
    @State private var isSearching = false
    @State private var scroll = ScrollPosition(edge: .top)
    @State private var sort = CardHistory.Sort.newest
    /// Nil shows every category.
    @State private var category: Category?
    @State private var asksToRemove = false
    @Environment(CardShelf.self) private var shelf
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// On each side of the card in front: the space between two cards, and the edge of the next.
    private static let aside: CGFloat = 36
    private static let gap: CGFloat = 12
    private static let sides: CGFloat = 24

    /// 0 opens the row on the first card, 1 on the last.
    private let opensAt: Double

    init(card: CreditCard.ID, overview: Overview) {
        self.overview = overview
        _current = State(initialValue: card)
        let index = overview.cards.firstIndex { $0.id == card } ?? 0
        opensAt = Double(index) / Double(max(1, overview.cards.count - 1))
    }

    private var card: CreditCard? { overview.cards.first { $0.id == current } ?? overview.cards.first }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 28) {
                        row(width: max(0, proxy.size.width - Self.aside * 2))
                        if let card { due(card) }
                    }
                    .padding(.bottom, 28)
                    // One picture, so the row of cards fades with the figure under it.
                    .compositingGroup()
                    .opacity(isSearching ? 0 : 1)
                    .animation(.easeOut(duration: 0.25), value: isSearching)
                    // Kept while it is folded, so the row stays on its card. It goes upwards, or with Reduce Motion fades
                    // where it is.
                    .frame(height: isSearching ? 0 : nil, alignment: reduceMotion ? .top : .bottom)
                    .allowsHitTesting(!isSearching)
                    .accessibilityHidden(isSearching)
                    if let card {
                        if overview.history(of: card).expenses.isEmpty { nothingYet(card) } else { history(card) }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            // The list leaves through a soft blur under the search field.
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .scrollPosition($scroll)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: isSearching)
            .onChange(of: isSearching) { scroll.scrollTo(edge: .top) }
        }
        .background(Color(.page))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $typed, isPresented: $isSearching, prompt: "Search")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                sortMenu
                filterMenu
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
        .onChange(of: current) {
            isFlipped = false
            // The next card has other categories. The order stays.
            typed = ""
            category = nil
        }
    }

    private var sortMenu: some View {
        Menu("Sort", systemImage: "arrow.up.arrow.down") {
            Picker("Sort", selection: $sort) {
                ForEach(CardHistory.Sort.allCases, id: \.self) { Text($0.rawValue) }
            }
        }
    }

    private var filterMenu: some View {
        Menu("Filter", systemImage: "line.3.horizontal.decrease") {
            Picker("Filter", selection: $category) {
                Text("All").tag(Category?.none)
                ForEach(card.map { overview.history(of: $0).categories } ?? [], id: \.self) {
                    Text($0.rawValue).tag(Category?.some($0))
                }
            }
        }
        // So a filter that is on shows.
        .tint(category == nil ? nil : Color.accentColor)
    }

    private func row(width: CGFloat) -> some View {
        let size = CGSize(width: width, height: width * WalletPose.card.height / WalletPose.card.width)
        return ScrollView(.horizontal) {
            HStack(spacing: Self.gap) {
                ForEach(overview.cards) { card in
                    FlippingCard(card: card, size: size, isFlipped: isFlipped && card.id == current) {
                        // The edge of a card beside it does nothing: a swipe is what brings that one here.
                        guard card.id == current else { return }
                        isFlipped.toggle()
                        flips += 1
                    }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, Self.aside, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
        .scrollPosition($position)
        // Where the tapped card is along the row. A position set by the card's id before the row is laid out isn't kept.
        .defaultScrollAnchor(UnitPoint(x: opensAt, y: 0.5), for: .initialOffset)
        .onChange(of: position.viewID(type: CreditCard.ID.self)) { _, card in
            if let card { current = card }
        }
        .scrollIndicators(.hidden)
        // A card turning over comes nearer than its frame.
        .scrollClipDisabled()
        .frame(height: size.height)
    }

    private func due(_ card: CreditCard) -> some View {
        VStack(spacing: 4) {
            PrivateText(card.due?.text ?? "—")
                .font(Typeface.bold.font(34, relativeTo: .largeTitle))
                .foregroundStyle(Color(.ink))
            Text(card.dueDate.map { "Due on \($0.short)" } ?? "No statement yet")
                .font(Typeface.regular.font(16))
                .monospacedDigit()
                .foregroundStyle(Color(.inkSoft))
        }
        .contentTransition(reduceMotion ? .opacity : .numericText())
        .frame(maxWidth: .infinity)
        .animation(change, value: card.id)
    }

    /// A card the owner has just added has no spending, and here it can be taken out again.
    private func nothingYet(_ card: CreditCard) -> some View {
        VStack(spacing: 20) {
            Text("No spending yet.")
                .font(Typeface.regular.font(17))
                .foregroundStyle(Color(.inkSoft))
            if case .scanned = card.art {
                SmallButton("Remove card") { asksToRemove = true }
                    .confirmationDialog("Remove \(card.name)?", isPresented: $asksToRemove, titleVisibility: .visible) {
                        Button("Remove card", role: .destructive) { remove(card.id) }
                    } message: {
                        Text("Its picture is deleted from this iPhone.")
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 24)
    }

    /// Once the page has gone back, so another card isn't seen in its place on the way.
    private func remove(_ card: CreditCard.ID) {
        dismiss()
        Task {
            try? await Task.sleep(for: .seconds(0.45))
            withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .spring(duration: 0.5, bounce: 0.2)) {
                shelf.remove(card)
            }
        }
    }

    /// Not folded to 3 items: this page is the list.
    private func history(_ card: CreditCard) -> some View {
        // With Reduce Motion the list fades into its place as a search starts, and doesn't move there.
        let id = "\(card.id) \(reduceMotion && isSearching)"
        return ZStack(alignment: .top) {
            LazyVStack(spacing: 0) {
                let expenses = overview.history(of: card).shown(search: typed, sort: sort, only: category)
                ForEach(expenses) { expense in
                    HistoryRow(expense: expense, today: overview.today, hasLine: expense.id != expenses.last?.id)
                }
                if expenses.isEmpty {
                    Text("Nothing matches.")
                        .font(Typeface.regular.font(17))
                        .foregroundStyle(Color(.inkSoft))
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
            }
            .id(id)
            .transition(.opacity)
        }
        .padding(.horizontal, Self.sides)
        .animation(change, value: id)
    }

    private var change: Animation { reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.5) }
}

/// One expense on one line (owner, 30 Dec 2026).
private struct HistoryRow: View {
    let expense: Expense
    let today: Day
    let hasLine: Bool

    var body: some View {
        HStack(spacing: 12) {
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
        .frame(minHeight: 48)
        .overlay(alignment: .bottom) { if hasLine { RowLine() } }
        .accessibilityElement(children: .combine)
    }
}

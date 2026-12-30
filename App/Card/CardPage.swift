import SwiftUI

/// The details page (owner, 30 Dec 2026): the cards side by side, what is due and what was spent on the front one
/// (`CardHead`), and its expenses (`CardSheet`). A swipe on the cards or anywhere under them goes to the next card. Its
/// expenses come with it, under the finger, and the figures roll to its own. A tap turns the card over.
struct CardPage: View {
    let overview: Overview
    /// For the blur at the bottom.
    @State private var screen: CGFloat = 0
    @State private var keyboard: CGFloat = 0
    /// The card nearest the front, also during a swipe.
    @State private var current: CreditCard.ID
    /// The card the last swipe ended on. The page is as tall as its list, and the search and the filter are for it, so
    /// neither changes in the middle of a swipe.
    @State private var landed: CreditCard.ID
    @State private var swipe: CardSwipe
    @State private var isFlipped = false
    /// Turns by a tap, so the one a swipe undoes isn't felt.
    @State private var flips = 0
    @State private var typed = ""
    /// The search field is in use. The cards fold away, so the results start at the top.
    @State private var isSearching = false
    /// Where the page was when the search began, to go back there.
    @State private var wasAt: CGFloat = 0
    @State private var scroll = ScrollPosition(edge: .top)
    /// The page is on its way to its top after a swipe. A finger can't scroll it meanwhile.
    @State private var isGliding = false
    @State private var sort = CardHistory.Sort.newest
    /// Nil shows every category.
    @State private var category: Category?
    @Environment(CardShelf.self) private var shelf
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Above the row of cards.
    private static let top: CGFloat = 8

    /// 0 opens the row on the first card, 1 on the last.
    private let opensAt: Double

    init(card: CreditCard.ID, overview: Overview) {
        self.overview = overview
        _current = State(initialValue: card)
        _landed = State(initialValue: card)
        let index = overview.cards.firstIndex { $0.id == card } ?? 0
        _swipe = State(initialValue: CardSwipe(progress: Double(index)))
        opensAt = Double(index) / Double(max(1, overview.cards.count - 1))
    }

    var body: some View {
        GeometryReader { proxy in
            let place = CardsRow.Place(page: proxy.size.width)
            ScrollView {
                VStack(spacing: 0) {
                    // They fold away as one piece, so nothing in it passes over the rest.
                    VStack(spacing: 0) {
                        CardsRow(
                            cards: overview.cards, current: current, isFlipped: isFlipped, place: place,
                            opensAt: opensAt, swipe: swipe
                        ) {
                            isFlipped.toggle()
                            flips += 1
                        } moved: {
                            moved(to: $0)
                        } rested: {
                            rest()
                        }
                        head
                    }
                    .foldsAway(isSearching, atOnce: wasAt >= 1, reduceMotion: reduceMotion)
                    ActivityTitle(
                        categories: overview.cards.first { $0.id == landed }.map { overview.history(of: $0).categories }
                            ?? [],
                        sort: $sort, category: $category)
                    sheets(width: proxy.size.width, top: proxy.frame(in: .global).minY)
                }
                .padding(.top, Self.top)
                // The last row clears the soft edge.
                .padding(.bottom, SoftEdge.depth - SoftEdge.homeIndicator(in: proxy.safeAreaInsets.bottom) + 10)
            }
            .scrollPosition($scroll)
            .scrollDisabled(isGliding)
            .gesture(swipesCards(in: proxy, row: place))
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: {
                swipe.scrolled = $1
            }
            // The cards fold away from the top of the page. Further down they are out of sight, so the results are just there.
            .animation(reduceMotion || wasAt >= 1 ? nil : .easeOut(duration: 0.25), value: isSearching)
            .onChange(of: isSearching) {
                guard !isSearching else { return scroll.scrollTo(edge: .top) }
                // Once the page has its full height again, or it would stop where the results end.
                Task { wasAt < 1 ? scroll.scrollTo(edge: .top) : scroll.scrollTo(y: wasAt) }
            }
        }
        .background(Color(.page))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Search", systemImage: "magnifyingglass") {
                    wasAt = max(0, swipe.scrolled)
                    isSearching = true
                }
            }
        }
        // The page's own field, in the top bar's place and as tall. Apple's (`searchable`) also comes with a pull on the
        // page, which the owner doesn't want (30 Dec 2026), and one added only for a search goes to the bottom.
        .toolbarVisibility(isSearching ? .hidden : .automatic, for: .navigationBar)
        .readsEdge(screen: $screen, keyboard: $keyboard)
        .safeAreaBar(edge: .top, spacing: 0) {
            if isSearching {
                SearchBar(text: $typed) {
                    typed = ""
                    isSearching = false
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
        .sensoryFeedback(.selection, trigger: current)
        .onChange(of: current) { isFlipped = false }
    }

    @ViewBuilder private var head: some View {
        if let front = overview.cards.first(where: { $0.id == current }) {
            CardHead(card: front, spent: overview.spent(on: front, firstWeekday: Calendar.current.firstWeekday))
        }
    }

    /// The front card's sheet and the ones beside it. The rest aren't made. `top` is where the top bar ends on the screen.
    private func sheets(width: CGFloat, top: CGFloat) -> some View {
        let front = overview.cards.firstIndex { $0.id == current } ?? 0
        return SheetStack {
            ForEach(Array(overview.cards.enumerated()), id: \.element.id) { index, card in
                if abs(index - front) <= 1 || card.id == landed {
                    CardSheet(
                        card: card, history: overview.history(of: card), today: overview.today,
                        typed: card.id == landed ? typed : "", isSearching: isSearching, isLanded: card.id == landed,
                        sort: sort,
                        category: card.id == landed ? category : nil, screen: screen, keyboard: keyboard
                    ) { remove(card.id) }
                    .staysBelow(card.id == landed ? nil : top)
                    .travels(with: index, in: swipe, width: width, reduceMotion: reduceMotion)
                    .allowsHitTesting(card.id == landed)
                    .accessibilityHidden(card.id != current)
                    .layoutValue(key: SheetStack.SetsHeight.self, value: card.id == landed)
                }
            }
        }
    }

    /// A swipe has ended. The page goes to its top before it takes the new sheet's height, or a shorter one would make it
    /// jump.
    private func land() {
        let card = current
        guard card != landed else { return }
        let settle = {
            landed = card
            // The next card has other categories. The order stays.
            typed = ""
            category = nil
        }
        guard swipe.scrolled >= 1 else { return settle() }
        isGliding = true
        swipe.glideToTop {
            scroll.scrollTo(y: $0)
        } done: {
            scroll.scrollTo(edge: .top)
            isGliding = false
            settle()
        }
    }

    /// The movement from either place, frame by frame: the front card changes a little past half way.
    private func moved(to progress: Double) {
        swipe.progress = progress
        let cards = overview.cards
        guard let front = cards.firstIndex(where: { $0.id == current }),
            let next = FrontCard.next(after: front, progress: progress, count: cards.count), next != front
        else { return }
        current = cards[next].id
    }

    /// A swipe on the activity (owner, 30 Dec 2026: "swiping activity shouls also swipe the cards to next one"). It begins
    /// anywhere under the row, and a second one can begin while the first is landing.
    private func swipesCards(in page: GeometryProxy, row: CardsRow.Place) -> SwipesCards {
        let count = overview.cards.count
        let width = page.size.width
        let bottom = page.frame(in: .global).minY + Self.top + row.size.height
        return SwipesCards { [swipe] at in
            !isSearching && at.x > SwipesCards.edge && at.y > bottom - swipe.scrolled
        } begins: { [swipe] speed in
            !swipe.isRowHeld && ListSwipe.begins(x: speed.x, y: speed.y, card: swipe.card, count: count)
        } moved: { [swipe] across in
            if swipe.drag == nil {
                swipe.drag = (swipe.card, swipe.landing?.progress(at: .now) ?? swipe.progress)
                swipe.landing = nil
                swipe.isMoving = true
            }
            guard let drag = swipe.drag else { return }
            let progress = ListSwipe.progress(
                start: drag.start, card: drag.card, moved: across, width: width, count: count)
            swipe.row.scrollTo(x: progress * row.pitch)
            moved(to: progress)
        } ended: { [swipe] speed in
            guard let drag = swipe.drag else { return }
            swipe.drag = nil
            let from = swipe.progress
            let card = ListSwipe.target(
                start: drag.start, card: drag.card, progress: from, speed: speed, count: count)
            let landing = CardSwipe.Landing(
                card: card, from: from, push: ListSwipe.push(from: from, to: card, speed: speed, width: width),
                began: .now)
            swipe.land(landing) { progress in
                swipe.row.scrollTo(x: progress * row.pitch)
                moved(to: progress)
            } landed: {
                rest()
            }
        }
    }

    private func rest() {
        swipe.isMoving = false
        swipe.landing = nil
        land()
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
}

/// The search field while it is in use, and the button that ends the search. The keyboard is up at once.
private struct SearchBar: View {
    @Binding var text: String
    let close: () -> Void
    @FocusState private var isTyping: Bool

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color(.inkSoft))
                    .accessibilityHidden(true)
                TextField("Search", text: $text)
                    .focused($isTyping)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .accessibilityAddTraits(.isSearchField)
                if !text.isEmpty {
                    Button("Clear", systemImage: "xmark.circle.fill") { text = "" }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.plain)
                        .foregroundStyle(Color(.inkSoft))
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .contentShape(.capsule)
            .onTapGesture { isTyping = true }
            .glassEffect(.regular.interactive(), in: .capsule)
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Color(.ink))
                    .frame(width: 44, height: 44)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Close")
        }
        .font(.body)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .onAppear { isTyping = true }
    }
}

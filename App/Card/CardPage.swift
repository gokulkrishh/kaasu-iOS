import SwiftUI

/// The details page (owner, 30 Dec 2026): the cards side by side, what is due and what was spent on the front one
/// (`CardHead`), and its expenses (`CardSheet`). A swipe on the cards or anywhere under them goes to the next card. Its
/// expenses come with it, under the finger, and the figures roll to its own. A tap turns the card over. A card the owner
/// added has a bin at the top, beside Search, which takes it out again, and the page stays, on the card next to it (owner,
/// 30 Dec 2026).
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
    /// Reads words such as "food last week".
    @State private var searcher = SpendSearcher()
    /// The search field is in use. The cards fold away, so the results start at the top.
    @State private var isSearching = false
    /// Where the page was when the search began, to go back there.
    @State private var wasAt: CGFloat = 0
    @State private var scroll = ScrollPosition(edge: .top)
    @State private var sort = CardHistory.Sort.newest
    /// Nil shows every category.
    @State private var category: Category?
    @State private var asksToRemove = false
    /// The card on its way out of the wallet, while the row goes to the card before it. It is taken out once that one is
    /// in front.
    @State private var leaving: CreditCard.ID?
    /// The page's width, for what begins outside its layout: the bin is in the top bar.
    @State private var width: CGFloat = 0
    @Environment(CardShelf.self) private var shelf
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Above the row of cards.
    private static let top: CGFloat = 8

    /// 0 opens the row on the first card, 1 on the last. Kept as it was when the page opened: the page is made again
    /// with the card it opened on, which may have been taken out since.
    @State private var opensAt: Double

    init(card: CreditCard.ID, overview: Overview) {
        self.overview = overview
        _current = State(initialValue: card)
        _landed = State(initialValue: card)
        let index = overview.cards.firstIndex { $0.id == card } ?? 0
        _swipe = State(initialValue: CardSwipe(progress: Double(index)))
        _opensAt = State(initialValue: Double(index) / Double(max(1, overview.cards.count - 1)))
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
                        } go: { isOnward in
                            let card = swipe.card + (isOnward ? 1 : -1)
                            guard leaving == nil, overview.cards.indices.contains(card) else { return }
                            glide(to: card, speed: 0, width: proxy.size.width, row: place)
                        }
                        head
                    }
                    .foldsAway(isSearching, atOnce: wasAt >= 1, reduceMotion: reduceMotion)
                    ActivityTitle(
                        categories: overview.cards.first { $0.id == landed }.map { overview.history(of: $0).categories }
                            ?? [],
                        sort: $sort, category: $category)
                    sheets(width: proxy.size.width)
                }
                .padding(.top, Self.top)
                // The last row clears the soft edge.
                .padding(.bottom, SoftEdge.depth - SoftEdge.homeIndicator(in: proxy.safeAreaInsets.bottom) + 10)
            }
            .scrollPosition($scroll)
            .gesture(swipesCards(in: proxy, row: place))
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: {
                swipe.scrolled = $1
            }
            // The cards fold away from the top of the page. Further down they are out of sight, so the results are just there.
            .animation(reduceMotion || wasAt >= 1 ? nil : .easeOut(duration: 0.25), value: isSearching)
            .task(id: typed) { await ask() }
            .onChange(of: isSearching) {
                if isSearching { searcher.prepare() }
                guard !isSearching else { return scroll.scrollTo(edge: .top) }
                // Once the page has its full height again, or it would stop where the results end.
                Task { wasAt < 1 ? scroll.scrollTo(edge: .top) : scroll.scrollTo(y: wasAt) }
            }
        }
        .onGeometryChange(for: CGFloat.self) {
            $0.size.width
        } action: {
            width = $0
        }
        .background(Color(.page))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Beside Search (owner, 30 Dec 2026), in a piece of glass of its own, so a tap for one can't land on the other.
            if let card = removable {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Remove card", systemImage: "trash") { asksToRemove = true }
                        // It stays while the card goes, so the question has the bin to close into.
                        .disabled(leaving != nil)
                        .confirmationDialog(
                            "Remove \(card.name)?", isPresented: $asksToRemove, titleVisibility: .visible
                        ) {
                            // As under "Sign out of kaasu?" (owner, 30 Dec 2026): the question has the action's name.
                            Button("Confirm", role: .destructive) { remove(card.id) }
                        } message: {
                            Text("Its picture is deleted from this iPhone.")
                        }
                }
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
            }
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
        // Gone back while the card was still on its way out: it is taken out all the same.
        .onDisappear {
            guard let card = leaving else { return }
            leaving = nil
            shelf.remove(card)
        }
    }

    /// The card the page is on, when it is one the owner added: only those can be taken out again. As with the search and
    /// the filter, it is the card the last swipe ended on, so the top bar doesn't change in the middle of a swipe.
    private var removable: CreditCard? {
        guard let card = overview.cards.first(where: { $0.id == landed }), case .scanned = card.art else { return nil }
        return card
    }

    @ViewBuilder private var head: some View {
        if let front = overview.cards.first(where: { $0.id == current }) {
            CardHead(card: front, spent: overview.spent(on: front, firstWeekday: Calendar.current.firstWeekday))
        }
    }

    /// What the words typed mean, on this card. Nil looks for them as they are.
    private var filter: SpendFilter? {
        guard let card = overview.cards.first(where: { $0.id == landed }) else { return nil }
        return searcher.filter(
            typed, card: card.id, in: overview.history(of: card), today: overview.today,
            firstWeekday: Calendar.current.firstWeekday)
    }

    private func ask() async {
        guard let card = overview.cards.first(where: { $0.id == landed }) else { return }
        await searcher.ask(
            typed, card: card.id, in: overview.history(of: card), today: overview.today,
            firstWeekday: Calendar.current.firstWeekday)
    }

    /// The front card's sheet and the ones beside it. The rest aren't made.
    private func sheets(width: CGFloat) -> some View {
        let front = overview.cards.firstIndex { $0.id == current } ?? 0
        return SheetStack {
            ForEach(Array(overview.cards.enumerated()), id: \.element.id) { index, card in
                if abs(index - front) <= 1 || card.id == landed {
                    CardSheet(
                        card: card, history: overview.history(of: card), today: overview.today,
                        typed: card.id == landed ? typed : "", filter: card.id == landed ? filter : nil,
                        isAsking: card.id == landed && searcher.isAsking, isSearching: isSearching, sort: sort,
                        category: card.id == landed ? category : nil, screen: screen, keyboard: keyboard
                    )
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
        guard card != landed else { return takeOut() }
        let settle = {
            landed = card
            // The next card has other categories. The order stays.
            typed = ""
            category = nil
            takeOut()
        }
        guard swipe.scrolled >= 1 else { return settle() }
        withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.35)) {
            scroll.scrollTo(edge: .top)
        } completion: {
            settle()
        }
    }

    /// The movement, frame by frame: the front card changes a little past half way.
    private func moved(to progress: Double) {
        swipe.progress = progress
        let cards = overview.cards
        guard let front = cards.firstIndex(where: { $0.id == current }),
            let next = FrontCard.next(after: front, progress: progress, count: cards.count), next != front
        else { return }
        current = cards[next].id
    }

    /// The one swipe of the page, on the cards or anywhere under them (owner, 30 Dec 2026: "swiping activity shouls also
    /// swipe the cards to next one"). It goes one card, however fast or long it is (owner, the same day: "one swipe shoudl
    /// only swipe 1 card"). A second one can begin while the first is landing. What is swiped stays under the finger: a
    /// card's activity is a page wide, and a card is narrower.
    private func swipesCards(in page: GeometryProxy, row: CardsRow.Place) -> SwipesCards {
        let count = overview.cards.count
        let width = page.size.width
        let bottom = page.frame(in: .global).minY + Self.top + row.size.height
        return SwipesCards { [swipe] at in
            swipe.isOnCards = at.y <= bottom - swipe.scrolled
            // Not while a card is on its way out: the row is moving by itself.
            return !isSearching && leaving == nil && at.x > SwipesCards.edge
        } begins: { [swipe] speed in
            ListSwipe.begins(x: speed.x, y: speed.y, card: swipe.card, count: count)
        } moved: { [swipe] across in
            if swipe.drag == nil {
                swipe.drag = (swipe.card, swipe.landing?.progress(at: .now) ?? swipe.progress)
                swipe.landing = nil
            }
            guard let drag = swipe.drag else { return }
            let progress = ListSwipe.progress(
                start: drag.start, card: drag.card, moved: across, width: swipe.isOnCards ? row.pitch : width,
                count: count)
            swipe.row.scrollTo(x: progress * row.pitch)
            moved(to: progress)
        } ended: { [swipe] speed in
            guard let drag = swipe.drag else { return }
            swipe.drag = nil
            let card = ListSwipe.target(
                start: drag.start, card: drag.card, progress: swipe.progress, speed: speed, count: count)
            glide(to: card, speed: speed, width: swipe.isOnCards ? row.pitch : width, row: row)
        }
    }

    private func glide(to card: Int, speed: Double, width: Double, row: CardsRow.Place) {
        let from = swipe.progress
        let landing = CardSwipe.Landing(
            card: card, from: from, push: ListSwipe.push(from: from, to: card, speed: speed, width: width), began: .now)
        swipe.land(landing) { [swipe] progress in
            swipe.row.scrollTo(x: progress * row.pitch)
            moved(to: progress)
        } landed: {
            rest()
        }
    }

    private func rest() {
        swipe.landing = nil
        land()
    }

    /// Takes a card the owner added out of the wallet, and stays on the page (owner, 30 Dec 2026: "When I remove the card,
    /// it comes out of the details page. It shouldn't do that. It should move to the next card."). The card after it
    /// takes its place: the row closes over the gap, and that card's figures and activity come in as after a swipe. The
    /// last card of the row has none after it, so the row goes to the one before it first, and the card is taken out
    /// once it is at the row's far end.
    private func remove(_ card: CreditCard.ID) {
        let cards = overview.cards
        guard let index = cards.firstIndex(where: { $0.id == card }) else { return }
        // The only card has none to move to. Without the page's width the row can't be moved, so that goes back too.
        guard let next = FrontCard.afterRemoving(index, of: cards.count), next > index || width > 0 else {
            return leaveWith(card)
        }
        guard next > index else {
            leaving = card
            return glide(to: next, speed: 0, width: width, row: CardsRow.Place(page: width))
        }
        let front = cards[next].id
        withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.4)) {
            current = front
            landed = front
            // As after a swipe: the next card has other categories.
            typed = ""
            category = nil
            shelf.remove(card)
        }
    }

    /// The row has come to rest on the card before the one that is leaving, which is now only an edge at the row's end.
    private func takeOut() {
        guard let card = leaving else { return }
        leaving = nil
        // Never the card in front: the page would have nothing to show.
        guard card != current else { return }
        withAnimation(.easeOut(duration: 0.25)) { shelf.remove(card) }
    }

    /// There is no card to move to. The page goes back first, so nothing is seen in the card's place on the way.
    private func leaveWith(_ card: CreditCard.ID) {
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

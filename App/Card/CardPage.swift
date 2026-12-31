import SwiftUI

/// The details page (owner, 30 Dec 2026): the cards side by side, what is due and what was spent on the front one
/// (`CardHead`), and its expenses (`CardSheet`). A swipe on the cards or anywhere under them goes to the next card. Its
/// expenses come with it, under the finger, and the figures roll to its own. A tap turns the card over. A card the owner
/// added has a bin at the top, next to Search, which takes it out again, and the page stays, on the card next to it (owner,
/// 30 Dec 2026). The top bar is the page's own (`CardTopBar`).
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
    /// The page is on its way to its top after a swipe. A finger can't scroll it meanwhile.
    @State private var isGliding = false
    @State private var sort = CardHistory.Sort.newest
    /// Nil shows every category.
    @State private var category: Category?
    /// With Reduce Motion the page fades to the next card as one is removed.
    @State private var isBetweenCards = false
    @Environment(CardShelf.self) private var shelf
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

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
            let edges = SoftEdges(
                screen: screen, keyboard: keyboard, top: proxy.safeAreaInsets.top - CardTopBar.under)
            ScrollView {
                VStack(spacing: 0) {
                    // They fold away as one piece, so nothing in it passes over the rest.
                    VStack(spacing: 0) {
                        CardsRow(
                            cards: overview.cards, current: current, isFlipped: isFlipped, place: place,
                            edges: edges, opensAt: opensAt, swipe: swipe
                        ) {
                            isFlipped.toggle()
                            flips += 1
                        } go: { isOnward in
                            let card = swipe.card + (isOnward ? 1 : -1)
                            guard overview.cards.indices.contains(card) else { return }
                            glide(to: card, speed: 0, width: proxy.size.width, row: place)
                        }
                        head.softens(at: edges, reduceTransparency: reduceTransparency)
                    }
                    .foldsAway(isSearching, reduceMotion: reduceMotion)
                    ActivityTitle(
                        categories: overview.cards.first { $0.id == landed }.map { overview.history(of: $0).categories }
                            ?? [],
                        sort: $sort, category: $category
                    )
                    .softensWhole(at: edges, reduceTransparency: reduceTransparency)
                    sheets(width: proxy.size.width, top: proxy.frame(in: .global).minY, edges: edges)
                }
                .opacity(isBetweenCards ? 0 : 1)
                .padding(.top, Self.top)
                // The last row clears the soft edge.
                .padding(.bottom, SoftEdge.depth - SoftEdge.homeIndicator(in: proxy.safeAreaInsets.bottom) + 10)
            }
            .scrollPosition($scroll)
            // The page has its own, the same at the top as at the bottom.
            .scrollEdgeEffectHidden(true, for: .top)
            .scrollDisabled(isGliding)
            .gesture(swipesCards(in: proxy, row: place))
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: {
                swipe.scrolled = $1
            }
            // The cards fold away from the top of the page. Further down they are out of sight, so the results are just there.
            .animation(reduceMotion || wasAt >= 1 ? nil : CardTopBar.movement, value: isSearching)
            .onChange(of: place.pitch, initial: true) { swipe.pitch = $1 }
            .task(id: typed) { await ask() }
            .onChange(of: isSearching) {
                if isSearching { searcher.prepare() }
                guard !isSearching else { return scroll.scrollTo(edge: .top) }
                // Once the page has its full height again, or it would stop where the results end.
                Task { wasAt < 1 ? scroll.scrollTo(edge: .top) : scroll.scrollTo(y: wasAt) }
            }
        }
        .background(Color(.page))
        // The page's own, so its height never changes and the glass can turn into the field. Apple's search (`searchable`)
        // also comes with a pull on the page, which the owner doesn't want (30 Dec 2026).
        .toolbarVisibility(.hidden, for: .navigationBar)
        .swipesBack(true)
        .readsEdge(screen: $screen, keyboard: $keyboard)
        .safeAreaBar(edge: .top, spacing: 0) {
            CardTopBar(text: $typed, isSearching: isSearching, removable: removable) {
                dismiss()
            } search: {
                wasAt = max(0, swipe.scrolled)
                isSearching = true
            } close: {
                typed = ""
                isSearching = false
            } remove: {
                remove($0)
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
        .sensoryFeedback(.selection, trigger: current)
        .onChange(of: current) { isFlipped = false }
    }

    /// The front card, when it is one the owner added.
    private var removable: CreditCard? {
        guard let front = overview.cards.first(where: { $0.id == current }), case .scanned = front.art else {
            return nil
        }
        return front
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

    /// The front card's sheet and the ones beside it. The rest aren't made. `top` is where the top bar ends on the screen.
    private func sheets(width: CGFloat, top: CGFloat, edges: SoftEdges) -> some View {
        let front = overview.cards.firstIndex { $0.id == current } ?? 0
        return SheetStack {
            ForEach(Array(overview.cards.enumerated()), id: \.element.id) { index, card in
                if abs(index - front) <= 1 || card.id == landed {
                    CardSheet(
                        card: card, history: overview.history(of: card), today: overview.today,
                        typed: card.id == landed ? typed : "", filter: card.id == landed ? filter : nil,
                        isAsking: card.id == landed && searcher.isAsking, isSearching: isSearching, sort: sort,
                        category: card.id == landed ? category : nil, isInFront: card.id == landed, edges: edges
                    )
                    .staysBelow(card.id == landed ? nil : top)
                    .travels(with: index, in: swipe, width: width, reduceMotion: reduceMotion)
                    .allowsHitTesting(card.id == landed)
                    .accessibilityHidden(card.id != current)
                    .layoutValue(key: SheetStack.SetsHeight.self, value: card.id == landed)
                    // A removed card's goes before the next one is there.
                    .transition(.opacity.animation(.easeOut(duration: 0.15)))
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
        guard !reduceMotion else {
            // Nothing moves: what is under the bar fades out, goes to its top and fades in, as when a card is removed.
            withAnimation(.easeOut(duration: 0.15)) {
                isBetweenCards = true
            } completion: {
                scroll.scrollTo(edge: .top)
                settle()
                withAnimation(.easeOut(duration: 0.2)) { isBetweenCards = false }
            }
            return
        }
        isGliding = true
        swipe.glideToTop {
            scroll.scrollTo(y: $0)
        } done: {
            scroll.scrollTo(edge: .top)
            isGliding = false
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
            return !isSearching && at.x > SwipesCards.edge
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

    /// The next card comes to the front (owner, 30 Dec 2026): the row closes over the place of the one that goes, and the
    /// figures and the activity change as after a swipe. After a swipe right behind Confirm, the card swiped to stays.
    private func remove(_ card: CreditCard.ID) {
        let cards = overview.cards
        guard let index = cards.firstIndex(where: { $0.id == card }) else { return }
        guard let next = FrontCard.afterRemoving(index, count: cards.count) else {
            dismiss()
            return shelf.remove(card)
        }
        let left = cards.filter { $0.id != card }
        let front = card == current ? left[next].id : current
        let place = Double(left.firstIndex { $0.id == front } ?? next)
        let change = {
            shelf.remove(card)
            current = front
            landed = front
            typed = ""
            category = nil
            scroll.scrollTo(edge: .top)
            // The last one, or one before the front card: the row goes back by one.
            guard swipe.progress != place else { return }
            swipe.progress = place
            swipe.row.scrollTo(x: place * swipe.pitch)
        }
        swipe.drag = nil
        swipe.landing = nil
        guard reduceMotion else { return withAnimation(.smooth(duration: 0.35).delay(0.1), change) }
        withAnimation(.easeOut(duration: 0.15)) {
            isBetweenCards = true
        } completion: {
            change()
            withAnimation(.easeOut(duration: 0.2)) { isBetweenCards = false }
        }
    }
}

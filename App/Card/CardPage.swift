import SwiftUI

/// The details page (owner, 30 Dec 2026): the cards side by side, and under each its sheet (`CardSheet`), with what is
/// due, what was spent and every expense. A swipe goes to the next card, and its sheet comes with it, under the finger. A
/// tap turns the card over.
struct CardPage: View {
    let overview: Overview
    /// The card nearest the front, also during a swipe.
    @State private var current: CreditCard.ID
    /// The card the last swipe ended on. The page is as tall as its sheet, and the search and the filter are for it, so
    /// neither changes in the middle of a swipe.
    @State private var landed: CreditCard.ID
    @State private var swipe: CardSwipe
    @State private var isFlipped = false
    /// Turns by a tap, so the one a swipe undoes isn't felt.
    @State private var flips = 0
    @State private var typed = ""
    /// The search field is in use. The cards fold away, so the results start at the top.
    @State private var isSearching = false
    @State private var scroll = ScrollPosition(edge: .top)
    @State private var sort = CardHistory.Sort.newest
    /// Nil shows every category.
    @State private var category: Category?
    @Environment(CardShelf.self) private var shelf
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// On each side of the card in front: the space between two cards, and the edge of the next.
    private static let aside: CGFloat = 36
    private static let gap: CGFloat = 12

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
            ScrollView {
                VStack(spacing: 0) {
                    row(width: max(0, proxy.size.width - Self.aside * 2))
                        .foldsAway(isSearching, reduceMotion: reduceMotion)
                    sheets(width: proxy.size.width)
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .scrollPosition($scroll)
            .onScrollGeometryChange(for: Bool.self) {
                $0.contentOffset.y + $0.contentInsets.top < 1
            } action: {
                swipe.isAtTop = $1
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: isSearching)
            .onChange(of: isSearching) { scroll.scrollTo(edge: .top) }
        }
        .background(Color(.page))
        .navigationBarTitleDisplayMode(.inline)
        // Apple's own field, under the top bar and out of sight until it is asked for. The system's own search button
        // (`DefaultToolbarItem`) stays at the bottom on iPhone wherever it is put, so the way in is a button here.
        .searchable(
            text: $typed, isPresented: $isSearching, placement: .navigationBarDrawer(displayMode: .automatic),
            prompt: "Search"
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Search", systemImage: "magnifyingglass") { isSearching = true }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
        .sensoryFeedback(.selection, trigger: current)
        .onChange(of: current) { isFlipped = false }
    }

    /// The front card's sheet and the ones beside it. The rest aren't made.
    private func sheets(width: CGFloat) -> some View {
        let front = overview.cards.firstIndex { $0.id == current } ?? 0
        return SheetStack {
            ForEach(Array(overview.cards.enumerated()), id: \.element.id) { index, card in
                if abs(index - front) <= 1 || card.id == landed {
                    CardSheet(
                        card: card, overview: overview, typed: card.id == landed ? typed : "", isSearching: isSearching,
                        isFront: card.id == current, sort: $sort,
                        category: card.id == landed ? $category : .constant(nil)
                    ) { remove(card.id) }
                    .travels(with: index, in: swipe, width: width, reduceMotion: reduceMotion)
                    .allowsHitTesting(card.id == landed)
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
        guard !swipe.isAtTop else { return settle() }
        withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.35)) {
            scroll.scrollTo(edge: .top)
        } completion: {
            settle()
        }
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
        // Where the tapped card is along the row.
        .defaultScrollAnchor(UnitPoint(x: opensAt, y: 0.5), for: .initialOffset)
        .onScrollGeometryChange(for: Double?.self) {
            guard $0.contentSize.width > 0, width > 0 else { return nil }
            return ($0.contentOffset.x + $0.contentInsets.leading) / (width + Self.gap)
        } action: { _, progress in
            // The system says 0 just after it has opened the row on another card, so only a swipe is listened to.
            guard let progress, swipe.isMoving else { return }
            swipe.progress = progress
            let nearest = min(max(Int(progress.rounded()), 0), overview.cards.count - 1)
            if overview.cards.indices.contains(nearest), overview.cards[nearest].id != current {
                current = overview.cards[nearest].id
            }
        }
        .onScrollPhaseChange { _, phase in
            swipe.isMoving = phase != .idle
            if phase == .idle { land() }
        }
        .scrollIndicators(.hidden)
        // A card turning over comes nearer than its frame.
        .scrollClipDisabled()
        .frame(height: size.height)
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

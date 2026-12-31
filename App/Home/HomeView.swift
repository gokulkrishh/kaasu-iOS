import SwiftUI

/// The screens the page opens. Only a card's page, for now.
nonisolated enum HomeRoute: Hashable, Sendable {
    case card(CreditCard.ID)
    case search
    case review
}

/// The main page (owner, 30 Dec 2026: "it should be super simple"): the wallet, the app's name at the top left, three
/// numbers under the wallet (spent today, this week and this month), and under them the latest spends, five where they
/// fit (owner, the same day). Nothing scrolls, and nothing is swiped or tapped to see a figure. The wallet stands a little
/// higher than on the other pages, by what the rows need (`HomeList`). While it is open, the list first says what is due
/// on each card, with the spends under that (owner, 31 Dec 2026), and only then does it scroll.
struct HomeView: View {
    let overview: Overview
    let lock: AppLock
    /// Off until the splash's wallet sets off for its place. Then everything here but the wallet fades in.
    let isIn: Bool
    /// Off while the splash's own wallet stands in for this one. The wallet is never faded.
    let showsWallet: Bool
    /// On when the page before had the app's name and the Settings button in these same places. Those two are then
    /// whole from the first frame, as the wallet is, and only the rest comes in.
    var nameAndSettingsAreThere = false
    @Binding var walletFrame: CGRect
    let disconnectMail: () -> Void
    let signOut: () -> Void

    /// The name at the top is காசு, from a tap on that word on the leather to the next one.
    @State private var isNameTamil = false
    @State private var nameTaps = 0
    @State private var showsSettings = false
    @State private var isAddingCard = DebugLaunch.samplesCard
    /// What Settings asked for as it closed. Both of its answers take this page away, so the sheet goes first.
    @State private var afterSettings: (() -> Void)?
    /// The wallet is open: the list under the sums begins with the cards' dues then.
    @State private var walletIsOpen = DebugLaunch.walletOpen
    /// The cards put down in the open wallet, to see the ones behind them. Closing it forgets them.
    @State private var tucked: Set<CreditCard.ID> = []
    /// Goes up with each card put down or brought back.
    @State private var tucks = 0
    /// The page before was the one that connects Gmail. It stays a moment under this one (`RootView`), so the wallet
    /// waits for it to go before it moves up, and the sums and the list come in as it does.
    @State private var followsGmail = false
    /// On once Settings has asked for a page that has the wallet lower: the one that connects Gmail, or the first
    /// screen. The wallet goes back down first and the sums and the list go, so two wallets are never in sight.
    @State private var isLeaving = false
    /// It is the first screen, which has no top row.
    @State private var signsOut = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let sides: CGFloat = 24
    private static let glass: CGFloat = 44
    private static let name: CGFloat = 31
    private static let gap: CGFloat = 10
    /// The space above the glass, and the row down to the glass's bottom edge.
    private static let aboveGlass: CGFloat = 4
    private static let topRow = aboveGlass + glass
    /// The open wallet's top card comes no closer to that row, however many cards there are.
    private static let underTopRow: CGFloat = 12
    /// What stays free under the rows on an iPhone whose screen ends at the page's bottom edge.
    private static let bottomAir: CGFloat = 12
    /// How long the page that connects Gmail is still there under this one.
    private static let afterGmail = 0.3
    /// How long the wallet takes back down, before the page goes.
    private static let leaving = 0.3

    var body: some View {
        NavigationStack {
            page
                .background(Color(.page))
                .toolbarVisibility(.hidden, for: .navigationBar)
                .navigationDestination(for: HomeRoute.self) { route in
                    switch route {
                    case .card(let id): CardPage(card: id, overview: overview)
                    // Not opened from anywhere: there are no such pages (owner, 30 Dec 2026).
                    case .search, .review: EmptyView()
                    }
                }
        }
    }

    private var page: some View {
        GeometryReader { proxy in
            let place = WalletPlace(in: proxy.size, sides: Self.sides, cards: overview.cards.count)
            let list = HomeList(
                in: proxy.size, place: place, top: Self.topRow + Self.underTopRow,
                bottom: proxy.safeAreaInsets.bottom > 0 ? 0 : Self.bottomAir)
            // The space above the open wallet. Less than nothing when many cards and the lift leave it none.
            let top = place.top - (isLifted ? list.lift : 0)
            VStack(spacing: 0) {
                wallet(width: place.width, tallest: top + place.height - Self.topRow - Self.underTopRow)
                    // The room it has open, so the pocket stays where it is as the cards come up.
                    .frame(height: place.height + min(0, top), alignment: .bottom)
                    .padding(.top, max(0, top))
                VStack(spacing: HomeList.gap) {
                    HomeSpentView(spent: spent)
                    if list.rows > 0 {
                        HomeListView(
                            spends: overview.spending.latest(list.rows, upTo: overview.today), cards: overview.cards,
                            today: overview.today, isOpen: walletIsOpen, tucked: tucked,
                            indicator: proxy.safeAreaInsets.bottom,
                            air: proxy.safeAreaInsets.bottom > 0 ? 0 : Self.bottomAir, tuck: tuck)
                    }
                }
                .padding(.top, HomeList.gap)
                .padding(.horizontal, Self.sides)
                .arrives(isIn && !isLeaving, after: followsGmail && !isLeaving ? Self.afterGmail : 0)
            }
            .frame(maxWidth: .infinity)
            // Up from where the page before had the wallet, and back down for the page after. Never at a launch: the
            // splash's wallet flies to where this one already is.
            .animation(lifting, value: isLifted)
        }
        .overlay(alignment: .top) { topBar }
        // As on the first screen.
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.6), trigger: nameTaps)
        // As a card landing in the splash.
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.6), trigger: tucks)
        .onChange(of: nameAndSettingsAreThere, initial: true) { _, areThere in
            if areThere { followsGmail = true }
        }
        .safeAreaInset(edge: .bottom) {
            if AppLock.isOffered, lock.isLocked { UnlockBar(lock: lock).arrives(isIn) }
        }
        // Sign out is in Settings, which asks first.
        .sheet(isPresented: $showsSettings, onDismiss: leave) {
            SettingsPage(
                lock: lock, disconnectMail: { afterSettings = disconnectMail },
                signOut: {
                    signsOut = true
                    afterSettings = signOut
                })
        }
        .addsCard(isPresented: $isAddingCard)
    }

    private var spent: SpentSums {
        SpentSums(overview.spending.expenses, today: overview.today, firstWeekday: Calendar.current.firstWeekday)
    }

    /// Whether the wallet stands higher than on the other pages. At a launch it does from the first frame. After the
    /// page that connects Gmail, the first frame has it where that page had it.
    private var isLifted: Bool { (isIn || !nameAndSettingsAreThere) && !isLeaving }

    /// How the wallet goes up and comes back down. With Reduce Motion it is there in one step, at the same moment.
    private var lifting: Animation {
        let wait = isLifted ? Self.afterGmail : 0
        if reduceMotion { return .linear(duration: 0.01).delay(wait) }
        return isLifted ? .smooth(duration: 0.45).delay(wait) : .smooth(duration: Self.leaving)
    }

    /// Runs what Settings asked for, once the wallet is back where the next page has it.
    private func leave() {
        guard let afterSettings else { return }
        isLeaving = true
        Task {
            try? await Task.sleep(for: .seconds(Self.leaving))
            afterSettings()
        }
    }

    /// Puts a card down in the open wallet, or brings it back up.
    private func tuck(_ card: CreditCard.ID) {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22)) {
            if tucked.remove(card) == nil { tucked.insert(card) }
        }
        tucks += 1
    }

    private func wallet(width: CGFloat, tallest: CGFloat) -> some View {
        WalletView(
            cards: overview.cards, width: width, tallest: tallest, opensCards: true, tucked: $tucked,
            tapsWord: changeName, changed: { walletIsOpen = $0 }
        )
        .compositingGroup()
        .opacity(showsWallet ? 1 : 0)
        .onGeometryChange(for: CGRect.self) {
            $0.frame(in: .global)
        } action: {
            walletFrame = $0
        }
    }

    /// The name, and the buttons at the other end. The name has all the room up to them, and never goes past it.
    private var topBar: some View {
        HStack(spacing: Self.gap) {
            AppName(isTamil: isNameTamil, size: Self.name, alignment: .leading)
                .frame(height: Self.glass)
                .allowsHitTesting(false)
                .arrives(showsTopRow)
            // Closer than the gap, so the two pieces of glass don't run together.
            GlassEffectContainer(spacing: Self.gap / 2) {
                HStack(spacing: Self.gap) {
                    // Too far from the other glass to grow out of it, so it comes in by itself, as Apple asks.
                    if showsPlusAndEye { plus.glassEffectTransition(.materialize) }
                    topButtons
                }
            }
            .animation(.easeOut(duration: 0.35), value: showsPlusAndEye)
            .arrives(showsTopRow)
        }
        .padding(.leading, Self.sides)
        .padding(.trailing, 16)
        .padding(.top, Self.aboveGlass)
    }

    /// After a page that had only the name and the Settings button, the plus and the eye come in with the rest of this
    /// page, beside the button that is already there: the glass grows to take the eye in. Otherwise the glass is whole
    /// and comes in as one.
    /// They go again before the page that connects Gmail, which has neither.
    private var showsPlusAndEye: Bool { (isIn || !nameAndSettingsAreThere) && (!isLeaving || signsOut) }

    private var showsTopRow: Bool { (isIn || nameAndSettingsAreThere) && !(isLeaving && signsOut) }

    private func changeName() {
        nameTaps += 1
        withAnimation(AppName.change(reduceMotion: reduceMotion)) { isNameTamil.toggle() }
    }

    /// By itself, in the same clear glass as the eye and Settings (owner, 30 Dec 2026).
    private var plus: some View {
        Button {
            isAddingCard = true
        } label: {
            Image(systemName: "plus")
                .frame(width: Self.glass, height: Self.glass)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(.ink))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel("Add a card")
    }

    /// The eye and Settings, side by side in one piece of glass. Settings was three dots with a menu until the owner
    /// took Sign out off it (30 Dec 2026): `SettingsButton`.
    private var topButtons: some View {
        HStack(spacing: 0) {
            if showsPlusAndEye {
                Button {
                    if lock.isLocked { Task { await lock.unlock() } } else { lock.hide() }
                } label: {
                    Image(systemName: lock.isLocked ? "eye.slash" : "eye")
                        .frame(width: 46, height: Self.glass)
                        .contentShape(.rect)
                }
                .accessibilityLabel(lock.isLocked ? "Show amounts" : "Hide amounts")
            }
            SettingsButton { showsSettings = true }
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(.ink))
        // As in Apple's own toolbars, the icons stop growing where they would leave the glass.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}

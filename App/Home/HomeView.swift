import SwiftUI

/// The screens the page opens. Only a card's page, for now.
nonisolated enum HomeRoute: Hashable, Sendable {
    case card(CreditCard.ID)
    case search
    case review
}

/// The main page (owner, 30 Dec 2026: "it should be super simple"): the wallet where the first screen has it, the app's
/// name at the top left, and three numbers under the wallet: spent today, this week and this month. Nothing scrolls, and
/// nothing is swiped or tapped to see a figure.
struct HomeView: View {
    let overview: Overview
    let lock: AppLock
    /// Off until the splash's wallet sets off for its place. Then everything here but the wallet fades in.
    let isIn: Bool
    /// Off while the splash's own wallet stands in for this one. The wallet is never faded.
    let showsWallet: Bool
    /// On when the page before had the app's name in this same place. It is then whole from the first frame, as the wallet
    /// is, and only the rest fades in.
    var nameIsThere = false
    @Binding var walletFrame: CGRect
    let disconnectMail: () -> Void
    let signOut: () -> Void

    /// The name at the top is காசு, from a tap on that word on the leather to the next one.
    @State private var isNameTamil = false
    @State private var nameTaps = 0
    @State private var asksToSignOut = false
    @State private var showsSettings = false
    @State private var isAddingCard = DebugLaunch.samplesCard
    /// What Settings asked for as it closed. Both of its answers take this page away, so the sheet goes first.
    @State private var afterSettings: (() -> Void)?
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
            VStack(spacing: 0) {
                wallet(width: place.width, tallest: place.top + place.height - Self.topRow - Self.underTopRow)
                    // The room it has open, so the pocket stays where it is as the cards come up.
                    .frame(height: place.height, alignment: .bottom)
                    .padding(.top, place.top)
                HomeSpentView(spent: spent)
                    .padding(.horizontal, Self.sides)
                    .arrives(isIn)
            }
            .frame(maxWidth: .infinity)
        }
        .overlay(alignment: .top) { topBar }
        // As on the first screen.
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.6), trigger: nameTaps)
        .safeAreaInset(edge: .bottom) {
            if AppLock.isOffered, lock.isLocked { UnlockBar(lock: lock).arrives(isIn) }
        }
        .confirmationDialog("Sign out of kaasu?", isPresented: $asksToSignOut, titleVisibility: .visible) {
            Button("Confirm", role: .destructive, action: signOut)
        }
        .sheet(isPresented: $showsSettings, onDismiss: { afterSettings?() }) {
            SettingsPage(
                lock: lock, disconnectMail: { afterSettings = disconnectMail }, signOut: { afterSettings = signOut })
        }
        .addsCard(isPresented: $isAddingCard)
    }

    private var spent: SpentSums {
        SpentSums(overview.spending.expenses, today: overview.today, firstWeekday: Calendar.current.firstWeekday)
    }

    private func wallet(width: CGFloat, tallest: CGFloat) -> some View {
        WalletView(
            cards: overview.cards, showsDues: true, width: width, tallest: tallest, opensCards: true,
            tapsWord: changeName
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
                .arrives(isIn || nameIsThere)
            // Closer than the gap, so the two pieces of glass don't run together.
            GlassEffectContainer(spacing: Self.gap / 2) {
                HStack(spacing: Self.gap) {
                    plus
                    topButtons
                }
            }
            .arrives(isIn)
        }
        .padding(.leading, Self.sides)
        .padding(.trailing, 16)
        .padding(.top, Self.aboveGlass)
    }

    private func changeName() {
        nameTaps += 1
        withAnimation(AppName.change(reduceMotion: reduceMotion)) { isNameTamil.toggle() }
    }

    /// By itself, in the same clear glass as the eye and the menu (owner, 30 Dec 2026).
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

    /// The eye and the menu, side by side in one piece of glass.
    private var topButtons: some View {
        HStack(spacing: 0) {
            Button {
                if lock.isLocked { Task { await lock.unlock() } } else { lock.hide() }
            } label: {
                Image(systemName: lock.isLocked ? "eye.slash" : "eye")
                    .frame(width: 46, height: Self.glass)
                    .contentShape(.rect)
            }
            .accessibilityLabel(lock.isLocked ? "Show amounts" : "Hide amounts")
            Menu {
                Button("Settings", systemImage: "gearshape") { showsSettings = true }
                Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive) {
                    asksToSignOut = true
                }
            } label: {
                Image(systemName: "ellipsis")
                    .frame(width: 46, height: Self.glass)
                    .contentShape(.rect)
            }
            .accessibilityLabel("More")
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(.ink))
        // As in Apple's own toolbars, the icons stop growing where they would leave the glass.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}

/// Where the first screen (`SignUpView`) has its wallet, worked out here for a page without its words and its button.
private struct WalletPlace {
    let width: CGFloat
    /// The wallet's height when open.
    let height: CGFloat
    /// The space above the open wallet.
    let top: CGFloat

    /// The Apple button and the space under it.
    private static let button: CGFloat = 54 + 40
    /// The name and its line, with the space under them.
    private static let words: CGFloat = 107 + 26
    private static let widest: CGFloat = 340

    init(in page: CGSize, sides: CGFloat, cards: Int) {
        let open = WalletPose.open(cards).height / WalletPose.width
        let room = max(300, page.height - Self.button - Self.words)
        width = max(200, min(Self.widest, page.width - sides * 2, (room - 24) / open))
        height = open * width
        top = max(0, room - height) * 0.68
    }
}

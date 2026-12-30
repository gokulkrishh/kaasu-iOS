import SwiftUI

/// The screens the page opens. Only a card's page, for now.
nonisolated enum HomeRoute: Hashable, Sendable {
    case card(CreditCard.ID)
    case search
    case review
}

/// The main page (owner, 30 Dec 2026: "it should be super simple"): the wallet where the first screen has it, and one
/// number under it. Nothing scrolls.
struct HomeView: View {
    let overview: Overview
    let lock: AppLock
    /// Off while the splash's own wallet stands in for this one.
    let showsWallet: Bool
    @Binding var walletFrame: CGRect
    let disconnectMail: () -> Void
    let signOut: () -> Void

    @State private var caption = HomeCaption()
    @State private var asksToSignOut = false
    @State private var showsSettings = false
    @State private var isAddingCard = DebugLaunch.samplesCard
    /// What Settings asked for as it closed. Both of its answers take this page away, so the sheet goes first.
    @State private var afterSettings: (() -> Void)?

    private static let sides: CGFloat = 24
    private static let glass: CGFloat = 44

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
                wallet(width: place.width)
                    // The room it has open, so the pocket stays where it is as the cards come up.
                    .frame(height: place.height, alignment: .bottom)
                    .padding(.top, place.top)
                HomeCaptionView(pages: overview.homePages, caption: $caption)
                    .padding(.horizontal, Self.sides)
            }
            .frame(maxWidth: .infinity)
        }
        .overlay(alignment: .topTrailing) { topButtons }
        .safeAreaInset(edge: .bottom) {
            if AppLock.isOffered, lock.isLocked { UnlockBar(lock: lock) }
        }
        .confirmationDialog("Sign out of kaasu?", isPresented: $asksToSignOut, titleVisibility: .visible) {
            Button("Sign out", role: .destructive, action: signOut)
        }
        .sheet(isPresented: $showsSettings, onDismiss: { afterSettings?() }) {
            SettingsPage(
                lock: lock, disconnectMail: { afterSettings = disconnectMail }, signOut: { afterSettings = signOut })
        }
        .addsCard(isPresented: $isAddingCard)
    }

    private func wallet(width: CGFloat) -> some View {
        WalletView(
            cards: overview.cards, showsDues: true, width: width, opensCards: true,
            changed: { caption.walletChanged(isOpen: $0) }
        )
        .compositingGroup()
        .opacity(showsWallet ? 1 : 0)
        .onGeometryChange(for: CGRect.self) {
            $0.frame(in: .global)
        } action: {
            walletFrame = $0
        }
    }

    /// The plus, the eye and the menu, side by side in one piece of glass.
    private var topButtons: some View {
        HStack(spacing: 0) {
            Button {
                isAddingCard = true
            } label: {
                Image(systemName: "plus")
                    .frame(width: 46, height: Self.glass)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Add a card")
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
                Divider()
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
        .padding(.trailing, 16)
        .padding(.top, 4)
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

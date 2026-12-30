import SwiftUI

/// The page after sign-in for now: slide to connect Gmail (owner, 29 Dec 2026). It is a sample: `connector`
/// makes its answer up. Once it says Connected, the main page follows by itself.
///
/// The first screen's wallet stays on it (owner, 30 Dec 2026, who found the page "super blank" and said "this is fine"
/// to the drawing "The wallet stays"). Blank cards come up in it, the slider pushes them in, and once Gmail is connected
/// the owner's own cards come up one by one (`ConnectWallet`). Then they tuck in and everything else fades, which
/// leaves the main page's closed wallet where that page has it (`WalletPlace`), so the main page arrives around a
/// wallet that never moves. That is all this page knows of the main page.
struct ConnectGmailPage: View {
    /// The owner's cards, from the back of the wallet to the front. They are blank until Gmail is connected.
    let cards: [CreditCard.Art]
    let connector: any MailConnecting
    let signOut: () -> Void
    let finish: () -> Void

    @State private var phase = SlideToConfirm.Phase.ready
    @State private var problem: String?
    /// Goes up with each slide to the end, which starts a connect.
    @State private var attempt = 0
    /// How far the slider's knob is, 0 at rest and 1 at the end.
    @State private var slid = 0.0
    /// The blank cards have come up.
    @State private var hasOpened = false
    /// How many of the owner's own cards have come up, once connected.
    @State private var risen = 0
    /// Connected, with the main page next: the cards tuck in and everything but the wallet fades.
    @State private var isLeaving = false
    @State private var turn = CGSize.zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let sides: CGFloat = 24
    /// The space under the slider, as under the first screen's button. Always there, so nothing moves when a problem is written in it.
    private static let underSlider: CGFloat = 40

    private static let slider = SlideToConfirm.Words(
        label: "slide to connect", working: "Connecting", done: "Connected", name: "Connect Gmail",
        spokenDone: "Connected, sample only")

    /// With only the wallet left, the page stays until the main page is in around it, and the wallet is never seen to
    /// fade: both pages draw the same wallet in the same place. `RootView` takes 0.3 seconds to bring a page in.
    private static let staysForTheMainPage = AnyTransition.asymmetric(
        insertion: .opacity, removal: .opacity.animation(.easeOut(duration: 0.15).delay(0.3)))

    var body: some View {
        // The whole page, as the main page measures it, so the wallet is where that page has it.
        GeometryReader { page in
            let place = WalletPlace(in: page.size, sides: Self.sides, cards: cards.count)
            // What the slider leaves of it. The words sit just above the slider, and with large text the page scrolls.
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        wallet(scale: place.width / WalletPose.width)
                            .padding(.top, place.top)
                        Spacer(minLength: 20)
                        words
                    }
                    .padding(.horizontal, Self.sides)
                    .padding(.bottom, 26)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .safeAreaInset(edge: .bottom) { bar }
        }
        .overlay(alignment: .topTrailing) {
            SmallButton("Sign out", action: signOut)
                .padding(.trailing, Self.sides)
                .opacity(isLeaving ? 0 : 1)
        }
        .allowsHitTesting(!isLeaving)
        .transition(isLeaving ? Self.staysForTheMainPage : .opacity)
        // As a card landing in the splash, and lighter: the slider has just said "Connected" with a haptic of its own.
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.5), trigger: risen)
        .task { await open() }
        // It stops if the owner signs out meanwhile.
        .task(id: attempt) { await connect() }
    }

    /// Where the cards are. Until they have come up, and on the way to the main page, they are tucked in.
    private var step: ConnectWallet.Step {
        guard hasOpened, !isLeaving else { return .tucked }
        return switch phase {
        case .ready: .standing(slid: slid)
        case .working: .inside
        case .done: .risen(risen)
        }
    }

    /// As the wallet's cards move everywhere else.
    private var cardsMove: Animation? { reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22) }

    /// The first screen's wallet, in the room it takes open at every step, so the leather stays where it is. It turns
    /// with a finger as it does there. Taps do nothing: here the slider moves the cards.
    private func wallet(scale: CGFloat) -> some View {
        WalletArt(
            cards: cards, pose: ConnectWallet.pose(step, cards: cards.count), plain: phase != .done, scale: scale,
            isOpen: step.isOut, turn: turn
        ) { EmptyView() }
        .modifier(TurnsWithFinger(turn: $turn) {})
        .accessibilityHidden(true)
    }

    private var words: some View {
        VStack(spacing: 6) {
            Text("Connect Gmail")
                .font(Typeface.bold.font(34, relativeTo: .largeTitle))
                .foregroundStyle(Color(.ink))
                .accessibilityAddTraits(.isHeader)
            Text("kaasu finds what you spent in your bank's emails.")
                .font(Typeface.regular.font(19))
                .foregroundStyle(Color(.inkSoft))
        }
        .multilineTextAlignment(.center)
        .opacity(isLeaving ? 0 : 1)
    }

    private var bar: some View {
        VStack(spacing: 0) {
            SlideToConfirm(
                words: Self.slider, knob: .gmailLogo, phase: phase, slid: $slid, grabbed: { problem = nil },
                action: start)
            note
        }
        .padding(.horizontal, Self.sides)
        .opacity(isLeaving ? 0 : 1)
    }

    private var note: some View {
        ZStack(alignment: .top) {
            if let problem {
                Text(problem)
                    .font(Typeface.regular.font(13, relativeTo: .footnote))
                    .foregroundStyle(Color(.ink))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                    .padding(.top, 8)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.underSlider, alignment: .top)
        .animation(.easeOut(duration: 0.25), value: problem)
    }

    /// The wallet arrives as the first screen leaves it, its cards tucked in, and then they come up.
    private func open() async {
        if !reduceMotion { try? await Task.sleep(for: .seconds(ConnectWallet.opensAfter)) }
        guard !Task.isCancelled else { return }
        withAnimation(cardsMove) { hasOpened = true }
    }

    private func start() {
        problem = nil
        phase = .working
        attempt += 1
    }

    private func connect() async {
        guard attempt > 0 else { return }
        let outcome = await connector.connect()
        guard !Task.isCancelled else { return }
        problem = outcome.problem
        phase = outcome.problem == nil ? .done : .ready
        if let problem {
            AccessibilityNotification.Announcement(problem).post()
            return
        }
        do {
            try await showCards()
        } catch {
            // Signed out meanwhile: the page is gone.
            return
        }
        finish()
    }

    /// The owner's own cards come up one by one and stand a moment. Then they tuck in and all else fades, which
    /// leaves the main page's wallet for that page to arrive around.
    private func showCards() async throws {
        try await Task.sleep(for: .seconds(ConnectWallet.risesAfter))
        for card in cards.indices {
            if card > 0 { try await Task.sleep(for: .seconds(ConnectWallet.riseEvery)) }
            withAnimation(cardsMove) { risen = card + 1 }
        }
        try await Task.sleep(for: .seconds(ConnectWallet.stands))
        withAnimation(.easeOut(duration: 0.3)) { isLeaving = true }
        try await Task.sleep(for: .seconds(ConnectWallet.tuck))
    }
}

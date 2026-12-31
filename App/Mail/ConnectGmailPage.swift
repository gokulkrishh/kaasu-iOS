import SwiftUI

/// The page after sign-in for now: slide to connect Gmail (owner, 29 Dec 2026). It is a sample: `connector`
/// makes its answer up. Once it says Connected, the main page follows by itself.
///
/// The first screen's wallet stays on it (owner, 30 Dec 2026, who found the page "super blank" and said "this is fine"
/// to the drawing "The wallet stays"), closed, with its blank cards tucked in (owner, the same day: "keep the cards
/// tucked in here"). The slider pushes them the rest of the way in, and closes to a circle with a spinner while Gmail
/// connects. Once it is connected the circle has a tick, and the owner's own cards come back up to the same place,
/// one by one (`ConnectWallet`). Then the words and the circle fade, which leaves the main page's closed wallet where
/// that page has it (`WalletPlace`), and its top row's name and Settings button where it has them. That is all this
/// page knows of the main page.
///
/// `RootView` then puts the main page in this one's place in a single frame, with no fade between the two: a wallet
/// that fades into another dims, and can show its cards through the leather. So the wallet, the name and the button
/// are never seen to move or blink, and the main page's own parts come in around them.
struct ConnectGmailPage: View {
    /// The owner's cards, from the back of the wallet to the front. They are blank until Gmail is connected.
    let cards: [CreditCard.Art]
    let connector: any MailConnecting
    /// For Settings, which has the switch that hides amounts.
    let lock: AppLock
    let signOut: () -> Void
    /// Told as the page starts to leave for the main page. From then on only the wallet, the name and the Settings
    /// button are left of it.
    let leaving: () -> Void
    /// Asked once those two are at rest, for the main page to take their place.
    let finish: () -> Void
    /// Home was the page before. This one is then there at once, and its words and its slider fade in (`RootView`).
    let followsHome: Bool

    @State private var phase = SlideToConfirm.Phase.ready
    @State private var problem: String?
    /// Goes up with each slide to the end, which starts a connect.
    @State private var attempt = 0
    /// How far the slider's knob is, 0 at rest and 1 at the end.
    @State private var slid = 0.0
    /// How many of the owner's own cards have come back up, once connected.
    @State private var risen = 0
    /// Connected, with the main page next: the words and the slider fade.
    @State private var isLeaving = false
    /// The words and the slider are in, or coming in.
    @State private var isIn = false
    @State private var turn = CGSize.zero
    @State private var showsSettings = false
    /// Settings was asked to sign out. That takes this page away, so the sheet goes first.
    @State private var signsOutAfterSettings = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let sides: CGFloat = 24
    /// The top row is the main page's (`HomeView`), so the name and the Settings button are where that page has them:
    /// the space above the glass, the glass's height, the name's size, and the space between the name and the glass.
    private static let aboveGlass: CGFloat = 4
    private static let glass: CGFloat = 44
    private static let name: CGFloat = 31
    private static let gap: CGFloat = 10
    /// The space under the slider, as under the first screen's button. Always there, so nothing moves when a problem is written in it.
    private static let underSlider: CGFloat = 40

    private static let slider = SlideToConfirm.Words(
        label: "slide to connect", name: "Connect Gmail", working: "Connecting",
        spokenDone: "Connected, sample only")

    /// How the page's own parts go: as long as `RootView` takes to change a page.
    private static let fade = Animation.easeOut(duration: 0.3)

    var body: some View {
        // The whole page, as the main page measures it, so the wallet is where that page has it.
        GeometryReader { page in
            let place = WalletPlace(in: page.size, sides: Self.sides, cards: cards.count)
            // What the slider leaves of it. The words sit just above the slider, and with large text the page scrolls.
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        wallet(width: place.width)
                            // The room it has open on the main page, so the pocket is where that page has it.
                            .frame(height: place.height, alignment: .bottom)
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
        .overlay(alignment: .top) { topRow }
        .allowsHitTesting(!isLeaving)
        // As on the main page. Sign out is in Settings, which asks first.
        .sheet(isPresented: $showsSettings, onDismiss: { if signsOutAfterSettings { signOut() } }) {
            // Gmail isn't connected yet, so there is nothing to disconnect.
            SettingsPage(lock: lock, disconnectMail: nil, signOut: { signsOutAfterSettings = true })
        }
        // As a card landing in the splash, and lighter: the slider has just drawn its tick with a haptic of its own.
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.5), trigger: risen)
        .onAppear { withAnimation(followsHome ? Self.fade : nil) { isIn = true } }
        // It stops if the owner signs out meanwhile.
        .task(id: attempt) { await connect() }
    }

    private var showsParts: Bool { !isLeaving && (isIn || !followsHome) }

    /// Where the cards are. Until Gmail is connected they are as far in as the slider's knob is along, and they move
    /// with it, under a finger and when it goes by itself. While Gmail connects the knob is at the end, so they are
    /// all the way in.
    private var step: ConnectWallet.Step {
        phase == .done ? .risen(risen) : .pushed(slid: slid)
    }

    /// As the wallet's cards move everywhere else.
    private var cardsMove: Animation? { reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22) }

    /// The first screen's wallet, closed. It is as tall as the main page's closed wallet at every step, and with the
    /// knob at rest or every card up again it is that very wallet: its place is rounded to a pixel, so another height,
    /// or a card a hair off, would move it by one as that page follows this one. It turns with a finger as on the first
    /// screen. Taps do nothing: here the slider moves the cards.
    private func wallet(width: CGFloat) -> some View {
        WalletArt(
            cards: cards, pose: ConnectWallet.pose(step, cards: cards.count), plain: phase != .done,
            scale: width / WalletPose.width, turn: shownTurn.wrappedValue
        ) { EmptyView() }
        .modifier(TurnsWithFinger(turn: shownTurn) {})
        // One picture, as on the other two pages, so that where a page fades the cards don't show through the leather.
        .compositingGroup()
        .accessibilityHidden(true)
    }

    /// How far a finger has turned the wallet. On the way to the main page it faces front, as that page's wallet does,
    /// whatever a finger still on it does.
    private var shownTurn: Binding<CGSize> {
        Binding {
            isLeaving ? .zero : turn
        } set: {
            turn = $0
        }
    }

    /// The main page's top row (owner, 30 Dec 2026: "title of app is missing", then "show dot doot and settings and
    /// sigout here pls", then "remove signout from dddot ddot dot meny and keep only settings icon"): the name where
    /// that page has it, and its Settings button where it has it, in the same glass. Both stay as the main page
    /// arrives, as the wallet does. That page's plus and eye are not here: there is no card to add before Gmail is
    /// connected, and no amount to hide.
    private var topRow: some View {
        HStack(spacing: Self.gap) {
            AppName(isTamil: false, size: Self.name, alignment: .leading)
                .frame(height: Self.glass)
                .allowsHitTesting(false)
            SettingsButton { showsSettings = true }
                .buttonStyle(.plain)
                .foregroundStyle(Color(.ink))
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .glassEffect(.regular.interactive(), in: .capsule)
                // From the slide until the main page is in, the page is on its way and opens nothing. The same
                // button is on that page.
                .allowsHitTesting(phase == .ready)
        }
        .padding(.leading, Self.sides)
        .padding(.trailing, 16)
        .padding(.top, Self.aboveGlass)
        // After home this row only has to be there: home had the name and the button in the same places a frame
        // before. Glass that is put in while an animation is going comes in with a transition of its own, as Apple
        // has it, and the Settings button was seen to go and form again over about a third of a second (on the Mac,
        // 31 Dec 2026). `RootView` changes the page with no animation then, and none reaches this row either: this
        // page's own, for its words, starts in the same moment.
        .transaction { transaction in
            if followsHome { transaction.animation = nil }
        }
    }

    private var words: some View {
        VStack(spacing: 6) {
            Text("Connect Gmail")
                .font(Typeface.bold.font(34, relativeTo: .largeTitle))
                .foregroundStyle(Color(.ink))
                .accessibilityAddTraits(.isHeader)
            // On one line (owner, 30 Dec 2026: "this should be one line"), a little smaller where it has to be. The
            // app's name is at the top of the page, so the line doesn't start with it.
            Text("Finds what you spent in bank emails.")
                .font(Typeface.regular.font(19))
                .foregroundStyle(Color(.inkSoft))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .multilineTextAlignment(.center)
        .opacity(showsParts ? 1 : 0)
    }

    private var bar: some View {
        VStack(spacing: 0) {
            SlideToConfirm(
                words: Self.slider, knob: .gmailLogo, phase: phase, slid: $slid, grabbed: { problem = nil },
                action: start)
            note
        }
        .padding(.horizontal, Self.sides)
        .opacity(showsParts ? 1 : 0)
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

    /// The owner's own cards come back up one by one, to where the blank ones were tucked. Then the words and the
    /// slider fade, which leaves the main page's wallet, name and Settings button. That page takes their place once
    /// the fade is over, and by then the last card is at rest (`ConnectWallet.fades`).
    private func showCards() async throws {
        try await Task.sleep(for: .seconds(ConnectWallet.risesAfter))
        for card in cards.indices {
            if card > 0 { try await Task.sleep(for: .seconds(ConnectWallet.riseEvery)) }
            withAnimation(cardsMove) { risen = card + 1 }
        }
        try await Task.sleep(for: .seconds(ConnectWallet.rests))
        withAnimation(Self.fade) { isLeaving = true }
        leaving()
        try await Task.sleep(for: .seconds(ConnectWallet.fades))
    }
}

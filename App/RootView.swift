import SwiftUI

/// The splash over the first screen, the sample page to connect Gmail, and the main page, with the lock over its amounts.
/// It is a demo on made-up data, with no server (owner, 30 Dec 2026). The page the splash ends on is laid out from the
/// start, so the splash knows where its wallet has to end up. That page is never faded, only its parts (`isIn`): its
/// wallet appears whole, in the frame the splash's own wallet goes. All three pages have the wallet in the same place
/// (`WalletPlace`), so it stands still as one follows another. From the Connect Gmail page to the main page nothing
/// fades between the two either (`handsOver`).
struct RootView: View {
    private enum Stage { case splash, arriving, done }
    private enum Place { case signUp, connect, home }

    @State private var lock = AppLock()
    @State private var isMailConnected = MailFlag.isConnected
    @State private var session = Session()
    @State private var shelf = CardShelf()
    @State private var shops = ShopShelf()
    @State private var stage = Stage.splash
    @State private var walletFrame = CGRect.zero
    /// Kept here so the cards slide into the first screen's wallet once a launch, not again after Sign out.
    @State private var walletHasSettled = false
    @State private var wasSkipped = false
    /// Amounts are hidden until the app is in front, so at a launch they show only then.
    @State private var hasBeenActive = false
    /// On from when the Connect Gmail page starts to leave for the main page until that page is in. By then the first
    /// is down to its wallet, the app's name and the Settings button, which the main page has in the same places. So
    /// the main page comes whole, in one frame, with no fade: one wallet fading into another dims, and the main page's
    /// shows its cards through the leather as it fades. Its other parts come in after that.
    @State private var handsOver = false
    /// On as home gives way to one of the other two pages. Its `NavigationStack` empties the moment it is taken away, so
    /// it can't fade: the next page then comes at once, with its wallet where home has just put its own, and only its
    /// other parts fade in.
    @State private var followsHome = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How the Connect Gmail page goes then: it stays a moment more, with the main page's same wallet, name and button
    /// over it, so no frame is without a wallet and nothing of it is seen to go.
    private static let staysAMoment = AnyTransition.asymmetric(
        insertion: .opacity, removal: .opacity.animation(.easeOut(duration: 0.15).delay(0.2)))

    /// The made-up cards, and in front of them the ones the owner has added.
    private var overview: Overview {
        var overview = Overview.sample
        if session.isSignedIn { overview.cards += shelf.cards }
        return overview.sorted(by: shops.category(of:))
    }

    private var place: Place {
        guard session.isSignedIn else { return .signUp }
        return isMailConnected ? .home : .connect
    }

    var body: some View {
        ZStack {
            Color(.page).ignoresSafeArea()
            Group {
                switch place {
                case .signUp:
                    SignUpView(
                        session: session, cards: overview.cards, isIn: isIn, showsWallet: showsWallet, rest: rest,
                        walletFrame: $walletFrame, hasSettled: $walletHasSettled, followsHome: followsHome
                    )
                    .transition(followsHome ? .identity : .opacity)
                case .connect:
                    ConnectGmailPage(
                        cards: overview.cards.map(\.art), connector: DebugLaunch.mailConnector, lock: lock,
                        signOut: session.signOut, leaving: { handsOver = true }, finish: connectMail,
                        followsHome: followsHome
                    )
                    // The splash doesn't end on its wallet, so at a launch it fades in whole.
                    .opacity(isIn ? 1 : 0)
                    // Written here: a transition in the page's own body isn't used as the page goes.
                    .transition(handsOver ? Self.staysAMoment : followsHome ? .identity : .opacity)
                case .home:
                    HomeView(
                        overview: overview, lock: lock, isIn: isIn && !handsOver, showsWallet: showsWallet,
                        nameAndSettingsAreThere: handsOver, walletFrame: $walletFrame,
                        disconnectMail: {
                            followsHome = true
                            disconnectMail()
                        },
                        signOut: {
                            followsHome = true
                            // Home's wallet is closed, so the first screen's is too.
                            walletHasSettled = true
                            session.signOut()
                        }
                    )
                    // Its figures are there at once at a launch, not rolling in as the app comes to the front.
                    .transaction {
                        guard stage != .done || !hasBeenActive else { return }
                        $0.animation = nil
                        $0.disablesAnimations = true
                    }
                    // After the Connect Gmail page it is in at once, its wallet, its name and its Settings button
                    // whole. Its other parts come in a moment later, so that they are seen to.
                    .task(id: handsOver) {
                        guard handsOver else { return }
                        try? await Task.sleep(for: .seconds(0.05))
                        handsOver = false
                    }
                    .transition(handsOver ? AnyTransition.identity : .opacity)
                }
            }
            // With no wallet to end on it only fades the launch picture out, which Reduce Motion allows.
            if stage != .done, place == .connect || !reduceMotion {
                SplashView(
                    cards: overview.cards.map(\.art), home: walletFrame, ending: ending, settle: arrive,
                    finish: finish
                )
                .compositingGroup()
                .transition(.opacity)
            }
        }
        // After home nothing fades (`followsHome`), so that change of page has no animation. With one going, glass
        // that is put in comes in with a transition of its own, as Apple has it: the next page's Settings button, in
        // the place of home's, was seen to go and form again (on the Mac, 31 Dec 2026).
        .animation(followsHome ? nil : .easeOut(duration: 0.3), value: place)
        // The Connect Gmail page went another way than to the main page: signed out by Apple as it left, for one.
        .onChange(of: place) { _, place in
            if place != .home { handsOver = false }
        }
        .task(id: followsHome) {
            guard followsHome else { return }
            try? await Task.sleep(for: .seconds(0.5))
            followsHome = false
        }
        .environment(shelf)
        .environment(shops)
        // The app switcher's picture is taken while the scene is inactive, so amounts are hidden then too.
        .environment(\.amountsHidden, lock.isLocked || scenePhase != .active)
        // Here and not on the first screen, which is gone by then.
        .sensoryFeedback(.success, trigger: session.isSignedIn) { _, isSignedIn in isSignedIn }
        .onChange(of: followsTilt, initial: true) { _, follows in
            if follows { Tilt.shared.start() } else { Tilt.shared.stop() }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { hasBeenActive = true }
            if phase == .background { lock.leave() }
        }
        // Also when Apple says the owner has stopped using their sign-in, and at a launch signed out.
        .onChange(of: session.isSignedIn, initial: true) { wasSignedIn, isSignedIn in
            if !isSignedIn { forget() }
            // Only when the owner signs out here, never at a launch that couldn't read who is signed in.
            if wasSignedIn, !isSignedIn {
                shelf.removeAll()
                shops.forget()
            }
        }
        .task { await session.check() }
        // The shops the rules don't know, once the page is in and only while the app is in front.
        .task(id: stage == .done && place == .home && scenePhase == .active) {
            guard stage == .done, place == .home, scenePhase == .active else { return }
            await shops.learn(overview.spending.expenses.map(\.merchant))
        }
        .task {
            Typeface.checkInstalled()
            if DebugLaunch.skipsSplash {
                stage = .done
            } else if reduceMotion, place != .connect {
                withAnimation(.easeOut(duration: 0.3)) { finish() }
            }
        }
    }

    /// Whether everything on the page but its wallet has come in, or is coming in.
    private var isIn: Bool { stage != .splash }

    private var showsWallet: Bool { stage == .done || reduceMotion }

    private var ending: SplashView.Ending {
        switch place {
        case .signUp: .open
        case .connect: .fade
        case .home: .closed
        }
    }

    /// With Reduce Motion there is no splash for the cards to have stood through.
    private var rest: Double {
        if reduceMotion { return SplashTimeline.rest }
        return wasSkipped ? SplashTimeline.restAfterSkip : SplashTimeline.restAfterSplash
    }

    /// The light on the wallet follows how the phone is held, only while the app is in front, and never with Reduce
    /// Motion. Every page has the wallet, and the light on it must not jump as one follows another.
    private var followsTilt: Bool { scenePhase == .active && !reduceMotion }

    private func arrive() {
        withAnimation(.easeOut(duration: 0.35)) { stage = .arriving }
    }

    private func finish() {
        // Before the wallet has moved to its place, only a tap ends the splash.
        wasSkipped = stage == .splash
        stage = .done
        if place == .home { Task { await lock.arrive() } }
    }

    private func connectMail() {
        isMailConnected = true
        MailFlag.save(true)
        Task { await lock.arrive() }
    }

    /// Back to the page that connects it. The owner stays signed in.
    private func disconnectMail() {
        isMailConnected = false
        MailFlag.save(false)
    }

    /// Signed out: the next owner starts with the lock off and no Gmail.
    private func forget() {
        lock.reset()
        disconnectMail()
    }
}

/// Whether the owner has been through the Connect Gmail page. Only that: nothing is connected yet.
private enum MailFlag {
    private static let key = "mailIsConnected"

    /// `-signedIn` goes by `-mailConnected` alone, whatever an earlier run saved.
    static var isConnected: Bool {
        DebugLaunch.signedIn ? DebugLaunch.mailConnected : UserDefaults.standard.bool(forKey: key)
    }

    static func save(_ isConnected: Bool) { UserDefaults.standard.set(isConnected, forKey: key) }
}

/// Launch arguments for screenshots: `-signedIn`, which shows the Connect Gmail page, or with `-mailConnected` the main
/// page, `-locked`, `-openWallet`, `-skipSplash`, and `-turned`, which shows
/// the wallet turned 20 degrees with the light where that puts it. `-sampleCard` opens add card on a made-up card, for the
/// Simulator, which has no camera. `-mailOutcome` followed by `cancelled`,
/// `permissionMissing` or `failed` picks how connecting Gmail ends. A release build ignores them, and the data is made up
/// either way.
enum DebugLaunch {
    static let signedIn = has("-signedIn")
    static let mailConnected = has("-mailConnected")
    static let locked = has("-locked")
    static let walletOpen = has("-openWallet")
    static let skipsSplash = has("-skipSplash")
    static let turned = has("-turned")
    /// Opens add card with a made-up card in place of the camera.
    static let samplesCard = has("-sampleCard")

    static var mailConnector: SampleMailConnector {
        #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            if let flag = arguments.firstIndex(of: "-mailOutcome"), arguments.indices.contains(flag + 1) {
                switch arguments[flag + 1] {
                case "cancelled": return SampleMailConnector(outcome: .cancelled)
                case "permissionMissing": return SampleMailConnector(outcome: .permissionMissing)
                case "failed": return SampleMailConnector(outcome: .failed)
                default: break
                }
            }
        #endif
        return SampleMailConnector()
    }

    private static func has(_ argument: String) -> Bool {
        #if DEBUG
            ProcessInfo.processInfo.arguments.contains(argument)
        #else
            false
        #endif
    }
}

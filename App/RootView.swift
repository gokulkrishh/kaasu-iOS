import SwiftUI

/// The splash over the first screen, and the lock over everything. The first screen is laid out from the start, unseen,
/// so the splash knows where its wallet has to end up.
struct RootView: View {
    private enum Stage { case splash, arriving, done }
    private enum Place { case signUp, home }

    @State private var overview = Overview.sample
    @State private var lock = AppLock()
    @State private var session = Session()
    @State private var stage = Stage.splash
    @State private var walletFrame = CGRect.zero
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var place: Place { session.isSignedIn ? .home : .signUp }

    var body: some View {
        ZStack {
            Color(.page).ignoresSafeArea()
            Group {
                switch place {
                case .signUp:
                    SignUpView(
                        session: session, cards: overview.cards, showsWallet: showsWallet,
                        walletFrame: $walletFrame)
                case .home:
                    HomeView(
                        overview: $overview, lock: lock, showsWallet: showsWallet, walletFrame: $walletFrame,
                        signOut: signOut)
                }
            }
            .transition(.opacity)
            .opacity(stage == .splash ? 0 : 1)
            if stage != .done, !reduceMotion {
                SplashView(
                    cards: overview.cards.map(\.art), home: walletFrame, isSignedIn: place == .home,
                    settle: arrive, finish: finish
                )
                .compositingGroup()
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.3), value: place)
        // The app switcher's picture is taken while the scene is inactive, so amounts are hidden then too.
        .environment(\.amountsHidden, lock.isLocked || scenePhase != .active)
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { lock.leave() }
            watchTilt(inFront: phase == .active, still: reduceMotion)
        }
        .onChange(of: reduceMotion) { _, still in
            watchTilt(inFront: scenePhase == .active, still: still)
        }
        .task { await session.check() }
        .task {
            Typeface.checkInstalled()
            watchTilt(inFront: scenePhase == .active, still: reduceMotion)
            if DebugLaunch.skipsSplash {
                stage = .done
            } else if reduceMotion {
                withAnimation(.easeOut(duration: 0.3)) { finish() }
            }
        }
    }

    private var showsWallet: Bool { stage == .done || reduceMotion }

    /// The light on the wallet follows how the phone is held, only while the app is in front, and never with Reduce
    /// Motion.
    private func watchTilt(inFront: Bool, still: Bool) {
        if inFront, !still { Tilt.shared.start() } else { Tilt.shared.stop() }
    }

    private func arrive() {
        withAnimation(.easeOut(duration: 0.35)) { stage = .arriving }
    }

    private func finish() {
        guard stage != .done else { return }
        stage = .done
        if place == .home { Task { await lock.unlock() } }
    }

    private func signOut() {
        session.signOut()
        lock.reset()
        overview = .sample
    }
}

/// Launch arguments for screenshots: `-signedIn`, `-locked`, `-openWallet`, `-skipSplash`, and `-turned`, which shows
/// the wallet turned 20 degrees with the light where that puts it. A release build ignores them, and the data is made
/// up either way.
enum DebugLaunch {
    static let signedIn = has("-signedIn")
    static let locked = has("-locked")
    static let walletOpen = has("-openWallet")
    static let skipsSplash = has("-skipSplash")
    static let turned = has("-turned")

    private static func has(_ argument: String) -> Bool {
        #if DEBUG
            ProcessInfo.processInfo.arguments.contains(argument)
        #else
            false
        #endif
    }
}

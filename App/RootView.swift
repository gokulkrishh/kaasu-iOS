import SwiftUI

/// The splash over the first screen, and an empty page after sign-in. That is all kaasu shows for now (owner, 29 Dec
/// 2026): the main page, card page, Search, Needs review and the lock are written but not shown, so nothing here may
/// make an `AppLock`, or a lock switched on by an earlier build would come back with no switch to turn it off.
/// The first screen is laid out from the start, unseen, so the splash knows where its wallet has to end up.
struct RootView: View {
    private enum Stage { case splash, arriving, done }

    @State private var session = Session()
    @State private var stage = Stage.splash
    @State private var walletFrame = CGRect.zero
    /// Kept here so the cards slide into the first screen's wallet once a launch, not again after Sign out.
    @State private var walletHasSettled = false
    @State private var wasSkipped = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let cards = Overview.sample.cards

    var body: some View {
        ZStack {
            Color(.page).ignoresSafeArea()
            Group {
                if session.isSignedIn {
                    EmptyPage(signOut: signOut)
                } else {
                    SignUpView(
                        session: session, cards: cards, showsWallet: showsWallet, rest: rest,
                        walletFrame: $walletFrame, hasSettled: $walletHasSettled)
                }
            }
            .transition(.opacity)
            .opacity(stage == .splash ? 0 : 1)
            // Signed in, it only fades the launch picture out, which Reduce Motion allows.
            if stage != .done, session.isSignedIn || !reduceMotion {
                SplashView(
                    cards: cards.map(\.art), home: walletFrame, isSignedIn: session.isSignedIn, settle: arrive,
                    finish: finish
                )
                .compositingGroup()
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.3), value: session.isSignedIn)
        // Here and not on the first screen, which is gone by then.
        .sensoryFeedback(.success, trigger: session.isSignedIn) { _, isSignedIn in isSignedIn }
        .onChange(of: followsTilt, initial: true) { _, follows in
            if follows { Tilt.shared.start() } else { Tilt.shared.stop() }
        }
        .task { await session.check() }
        .task {
            Typeface.checkInstalled()
            if DebugLaunch.skipsSplash {
                stage = .done
            } else if reduceMotion, !session.isSignedIn {
                withAnimation(.easeOut(duration: 0.3)) { finish() }
            }
        }
    }

    private var showsWallet: Bool { stage == .done || reduceMotion }

    /// With Reduce Motion there is no splash for the cards to have stood through.
    private var rest: Double {
        if reduceMotion { return SplashTimeline.rest }
        return wasSkipped ? SplashTimeline.restAfterSkip : SplashTimeline.restAfterSplash
    }

    /// The light on the wallet follows how the phone is held, only while the app is in front with a wallet to light,
    /// and never with Reduce Motion.
    private var followsTilt: Bool { scenePhase == .active && !reduceMotion && !session.isSignedIn }

    private func arrive() {
        withAnimation(.easeOut(duration: 0.35)) { stage = .arriving }
    }

    private func finish() {
        // Before the wallet has moved to its place, only a tap ends the splash.
        wasSkipped = stage == .splash
        stage = .done
    }

    private func signOut() {
        session.signOut()
        // The next owner starts with the lock off, once there is a lock again.
        AppLock().reset()
    }
}

/// What is after sign-in until the main page is built again: nothing, and a way back to the first screen.
private struct EmptyPage: View {
    let signOut: () -> Void

    var body: some View {
        SmallButton("Sign out", action: signOut)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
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

import SwiftUI

/// The splash over the main screen, and the lock over both. The main screen is laid out from the start, unseen, so the
/// splash knows where its wallet has to end up.
struct RootView: View {
    private enum Stage { case splash, arriving, home }

    @State private var overview = Overview.sample
    @State private var lock = AppLock()
    @State private var stage = Stage.splash
    @State private var walletFrame = CGRect.zero
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color(.page).ignoresSafeArea()
            HomeView(
                overview: $overview, lock: lock, showsWallet: stage == .home || reduceMotion,
                walletFrame: $walletFrame
            )
            .opacity(stage == .splash ? 0 : 1)
            if stage != .home, !reduceMotion {
                SplashView(cards: overview.cards.map(\.art), home: walletFrame, settle: arrive, finish: finish)
            }
        }
        // The app switcher's picture is taken while the scene is inactive, so amounts are hidden then too.
        .environment(\.amountsHidden, lock.isLocked || scenePhase != .active)
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { lock.lock() }
        }
        .task {
            if DebugLaunch.unlocked { lock.showForScreenshot() }
            if DebugLaunch.skipsSplash {
                stage = .home
            } else if reduceMotion {
                withAnimation(.easeOut(duration: 0.3)) { finish() }
            }
        }
    }

    private func arrive() {
        withAnimation(.easeOut(duration: 0.35)) { stage = .arriving }
    }

    private func finish() {
        guard stage != .home else { return }
        stage = .home
        Task { await lock.unlock() }
    }
}

/// Launch arguments for screenshots: `-showAmounts`, `-openWallet` and `-skipSplash`. A release build ignores them, and the
/// data is made up either way.
enum DebugLaunch {
    static let unlocked = has("-showAmounts")
    static let walletOpen = has("-openWallet")
    static let skipsSplash = has("-skipSplash")

    private static func has(_ argument: String) -> Bool {
        #if DEBUG
            ProcessInfo.processInfo.arguments.contains(argument)
        #else
            false
        #endif
    }
}

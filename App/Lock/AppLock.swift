import LocalAuthentication
import Observation

/// Whether amounts are locked. They are from launch, and again each time the app goes to the background, until Face ID,
/// Touch ID or the iPhone's passcode opens them (owner, 29 Dec 2026).
@Observable
final class AppLock {
    enum Method { case faceID, touchID, passcode }

    private(set) var isLocked = true
    /// Why amounts can't be shown, in words for the owner.
    private(set) var problem: String?
    /// What this iPhone unlocks with.
    let method: Method

    @ObservationIgnored private var isAsking = false

    init() {
        let context = LAContext()
        // `biometryType` is only set once the policy has been asked about.
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        switch context.biometryType {
        case .faceID: method = .faceID
        case .touchID: method = .touchID
        default: method = .passcode
        }
    }

    func lock() { isLocked = true }

    func unlock() async {
        guard isLocked, !isAsking else { return }
        isAsking = true
        defer { isAsking = false }
        problem = nil

        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else {
            problem = "Set a passcode in iPhone Settings to show your amounts."
            return
        }
        // A cancel or a failed match throws: amounts stay hidden and the button stays, so there is nothing to say.
        let passed = try? await context.evaluatePolicy(
            .deviceOwnerAuthentication, localizedReason: "Show your amounts")
        if passed == true { isLocked = false }
    }

    /// For `-showAmounts`, which only a debug build has.
    func showForScreenshot() {
        #if DEBUG
            isLocked = false
        #endif
    }
}

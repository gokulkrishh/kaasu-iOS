import Foundation
import LocalAuthentication
import Observation

/// Whether amounts are locked. They are from launch, and again each time the app goes to the background, until Face ID,
/// Touch ID or the iPhone's passcode opens them (owner, 29 Dec 2026). The owner can turn the lock off, which itself
/// needs Face ID once it is on.
@Observable
final class AppLock {
    enum Method { case faceID, touchID, passcode }

    private(set) var isLocked = true
    /// Why amounts can't be shown, in words for the owner.
    private(set) var problem: String?
    /// Off, amounts show without asking. On unless the owner chose otherwise.
    private(set) var isEnabled: Bool
    /// The lock step of signing up is done.
    private(set) var isChosen: Bool
    /// What this iPhone unlocks with.
    let method: Method

    @ObservationIgnored private var isAsking = false

    private static let offKey = "lockIsOff"
    private static let chosenKey = "lockIsChosen"

    init() {
        isEnabled = !UserDefaults.standard.bool(forKey: Self.offKey)
        isChosen = DebugLaunch.signedIn || UserDefaults.standard.bool(forKey: Self.chosenKey)
        let context = LAContext()
        // `biometryType` is only set once the policy has been asked about.
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        switch context.biometryType {
        case .faceID: method = .faceID
        case .touchID: method = .touchID
        default: method = .passcode
        }
    }

    /// The eye button: hides amounts even with the lock off.
    func hide() { isLocked = true }

    /// The app went to the background.
    func leave() { if isEnabled { isLocked = true } }

    func unlock() async {
        guard isLocked else { return }
        if await passes("Show your amounts") { isLocked = false }
    }

    /// The choice made while signing up.
    func choose(_ isOn: Bool) {
        save(isEnabled: isOn)
        isChosen = true
        UserDefaults.standard.set(true, forKey: Self.chosenKey)
    }

    /// The choice changed later. Turning the lock off asks for Face ID first, or anyone holding the phone could.
    func setEnabled(_ isOn: Bool) async {
        if isOn { save(isEnabled: true) } else if await passes("Turn the lock off") { save(isEnabled: false) }
    }

    /// Signed out: the next sign-up asks about the lock again.
    func reset() {
        isLocked = true
        problem = nil
        isEnabled = true
        isChosen = false
        UserDefaults.standard.removeObject(forKey: Self.offKey)
        UserDefaults.standard.removeObject(forKey: Self.chosenKey)
    }

    private func save(isEnabled isOn: Bool) {
        isEnabled = isOn
        UserDefaults.standard.set(!isOn, forKey: Self.offKey)
    }

    private func passes(_ reason: String) async -> Bool {
        guard isEnabled else { return true }
        guard !isAsking else { return false }
        isAsking = true
        defer { isAsking = false }
        problem = nil

        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else {
            problem = "Set a passcode in iPhone Settings to show your amounts."
            return false
        }
        // A cancel or a failed match throws: amounts stay hidden and the button stays, so there is nothing to say.
        return (try? await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
    }

    /// For `-showAmounts`, which only a debug build has.
    func showForScreenshot() {
        #if DEBUG
            isLocked = false
        #endif
    }
}

extension AppLock.Method {
    var name: String {
        switch self {
        case .faceID: "Face ID"
        case .touchID: "Touch ID"
        case .passcode: "passcode"
        }
    }

    var symbol: String {
        switch self {
        case .faceID: "faceid"
        case .touchID: "touchid"
        case .passcode: "lock.open"
        }
    }

    var unlockLabel: String { self == .passcode ? "Unlock" : "Unlock with \(name)" }

    var promise: String {
        switch self {
        case .faceID: "They stay blurred until Face ID sees you."
        case .touchID: "They stay blurred until Touch ID knows you."
        case .passcode: "They stay blurred until you enter your passcode."
        }
    }
}

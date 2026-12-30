import Foundation
import LocalAuthentication
import Observation
import SwiftUI

/// Whether amounts are locked. Face ID isn't offered for now (owner, 30 Dec 2026), so only the eye hides amounts, until
/// it is tapped again. What follows is how the lock works once it is offered (`isOffered`).
///
/// The lock is off until the owner turns it on in Settings (owner, 29 Dec 2026).
/// On, amounts are locked from launch, and again each time the app goes to the background, until Face ID, Touch ID or
/// the iPhone's passcode opens them. Turning it off again needs Face ID too.
@Observable
final class AppLock {
    enum Method { case faceID, touchID, passcode }

    private(set) var isLocked: Bool
    /// Why amounts can't be shown, in words for the owner.
    private(set) var problem: String?
    /// Off, amounts show without asking.
    private(set) var isEnabled: Bool
    /// What this iPhone unlocks with.
    let method: Method

    @ObservationIgnored private var isAsking = false

    /// Off, Settings has no switch for the lock, and one switched on in an earlier build counts for nothing.
    static let isOffered = false

    private static let onKey = "lockIsOn"
    /// Amounts hidden by the eye, or by the switch in Settings, stay hidden until one of them shows them again.
    private static let hiddenKey = "amountsAreHidden"

    /// Figures and stars fade across in place, with Reduce Motion too. Only here: when the app leaves the front amounts are
    /// hidden at once, so the app switcher's picture can't catch a figure.
    private static let fade = Animation.easeOut(duration: 0.15)

    init() {
        let isOn = DebugLaunch.locked || (Self.isOffered && UserDefaults.standard.bool(forKey: Self.onKey))
        isEnabled = isOn
        isLocked = isOn || UserDefaults.standard.bool(forKey: Self.hiddenKey)
        let context = LAContext()
        // `biometryType` is only set once the policy has been asked about.
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        switch context.biometryType {
        case .faceID: method = .faceID
        case .touchID: method = .touchID
        default: method = .passcode
        }
    }

    /// The eye button and the switch in Settings, which are one setting: hides amounts even with the lock off.
    func hide() {
        withAnimation(Self.fade) { isLocked = true }
        UserDefaults.standard.set(true, forKey: Self.hiddenKey)
    }

    /// The app went to the background.
    func leave() { if isEnabled { isLocked = true } }

    /// The main page has come up: a lock asks for Face ID by itself. Amounts that are only hidden wait for the eye.
    func arrive() async { if isEnabled { await unlock() } }

    func unlock() async {
        guard isLocked else { return }
        guard await passes("Show your amounts") else { return }
        withAnimation(Self.fade) { isLocked = false }
        UserDefaults.standard.removeObject(forKey: Self.hiddenKey)
    }

    /// The switch in Settings. Turning the lock off asks for Face ID first, or anyone holding the phone could.
    func setEnabled(_ isOn: Bool) async {
        if isOn { save(isEnabled: true) } else if await passes("Turn the lock off") { save(isEnabled: false) }
    }

    /// Signed out: the next owner starts with the lock off and amounts showing.
    func reset() {
        isLocked = false
        problem = nil
        isEnabled = false
        UserDefaults.standard.removeObject(forKey: Self.hiddenKey)
        UserDefaults.standard.removeObject(forKey: Self.onKey)
    }

    private func save(isEnabled isOn: Bool) {
        isEnabled = isOn
        UserDefaults.standard.set(isOn, forKey: Self.onKey)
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
}

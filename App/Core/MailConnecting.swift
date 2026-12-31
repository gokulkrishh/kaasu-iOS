import Foundation

/// How connecting an inbox ended.
nonisolated enum MailOutcome: Equatable, Sendable {
    case connected(address: String?)
    case cancelled
    case permissionMissing
    case failed

    /// Why it didn't connect, in words for the owner. Nil when it did.
    var problem: String? {
        switch self {
        case .connected: nil
        case .cancelled: "Gmail sign-in was cancelled."
        case .permissionMissing: "kaasu needs permission to read email."
        case .failed: "Gmail didn't connect. Try again."
        }
    }
}

/// Connects the owner's inbox. The page only knows this, so a real sign-in can take the sample's place without a change
/// to the page.
nonisolated protocol MailConnecting: Sendable {
    func connect() async -> MailOutcome
}

/// Stands in for Gmail until the real sign-in is decided (owner, 29 Dec 2026: "ignore how its going to work for now").
/// It waits a moment and gives its answer. It asks for nothing and reaches nothing: no network, no Google, no mail.
nonisolated struct SampleMailConnector: MailConnecting {
    var outcome = MailOutcome.connected(address: nil)
    var wait = Duration.seconds(1.2)

    func connect() async -> MailOutcome {
        do {
            try await Task.sleep(for: wait)
            return outcome
        } catch {
            return .cancelled
        }
    }
}

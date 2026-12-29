import AuthenticationServices
import Observation

/// Who is signed in, with Apple only (owner, 29 Dec 2026). There is no server yet, so nothing is sent: the app keeps
/// Apple's ID for this owner in the Keychain, and asks for no name or email.
@Observable
final class Session {
    private(set) var isSignedIn: Bool
    /// Why signing in didn't work, in words for the owner.
    private(set) var problem: String?

    @ObservationIgnored private let user = KeychainText(name: "apple-user")

    init() { isSignedIn = DebugLaunch.signedIn || user.read() != nil }

    /// Another try starts: what went wrong before is no longer said.
    func begin() { problem = nil }

    func finish(_ result: Result<ASAuthorization, any Error>) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else { return }
            user.save(credential.user)
            isSignedIn = true
        case .failure(let error):
            if (error as? ASAuthorizationError)?.code != .canceled {
                problem = "Sign in with Apple didn't work. Try again."
            }
        }
    }

    /// The owner can stop using Apple's sign-in for kaasu in iPhone Settings. Then they are signed out here too.
    func check() async {
        guard let id = user.read() else { return }
        let state = try? await ASAuthorizationAppleIDProvider().credentialState(forUserID: id)
        if state == .revoked { signOut() }
    }

    func signOut() {
        user.remove()
        isSignedIn = false
    }
}

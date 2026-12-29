import AuthenticationServices
import SwiftUI

/// The first screen: the wallet the splash filled, what kaasu does, and Sign in with Apple.
struct SignUpView: View {
    let session: Session
    let cards: [CreditCard.Art]
    /// Off while the splash's own wallet stands in for this one.
    let showsWallet: Bool
    @Binding var walletFrame: CGRect

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                WalletArt(cards: cards, pose: .closed(cards.count), scale: 0.8) { EmptyView() }
                    .accessibilityHidden(true)
                    .opacity(showsWallet ? 1 : 0)
                    .onGeometryChange(for: CGRect.self) {
                        $0.frame(in: .global)
                    } action: {
                        walletFrame = $0
                    }
                StepWords(title: "All your money\non one page", note: "kaasu only reads. It never moves money.")
                    .padding(.top, 52)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.top, 88)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fadesUnderClock()
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if let problem = session.problem {
                    Text(problem).font(.footnote).foregroundStyle(Color(.ink)).multilineTextAlignment(.center)
                }
                // Apple's own button: its rules don't allow a glass one.
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = []
                } onCompletion: { result in
                    session.finish(result)
                }
                .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                // Apple's button keeps the style it was made with, so a change of look makes a new one.
                .id(colorScheme)
                .frame(maxWidth: 375)
                .frame(height: 54)
                .clipShape(.capsule)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 10)
        }
    }
}

/// The large words of a sign-up step.
struct StepWords: View {
    let title: String
    let note: String

    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(Color(.ink))
                .accessibilityAddTraits(.isHeader)
            Text(note).foregroundStyle(Color(.inkSoft))
        }
        .multilineTextAlignment(.center)
    }
}

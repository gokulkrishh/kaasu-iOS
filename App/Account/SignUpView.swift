import AuthenticationServices
import SwiftUI

/// The first screen: the wallet the splash filled, what kaasu does, and Sign in with Apple.
struct SignUpView: View {
    let session: Session
    let cards: [CreditCard]
    /// Off while the splash's own wallet stands in for this one.
    let showsWallet: Bool
    @Binding var walletFrame: CGRect

    @State private var wordsHeight: CGFloat = 0
    @Environment(\.colorScheme) private var colorScheme

    private static let scale: CGFloat = 0.8

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                // The words sit just above the button and the wallet in the middle of what is left, so no empty gap
                // opens up on a tall iPhone. With large text the page scrolls instead. The room for the wallet doesn't
                // change when it opens, so the words stay where they are.
                let room = max(closedHeight, proxy.size.height - 32 - wordsHeight - 56)
                VStack(spacing: 0) {
                    WalletView(cards: cards, width: WalletPose.width * Self.scale, openWidth: openWidth(in: room))
                        .opacity(showsWallet ? 1 : 0)
                        .onGeometryChange(for: CGRect.self) {
                            $0.frame(in: .global)
                        } action: {
                            walletFrame = $0
                        }
                        .frame(height: room + 56)
                    StepWords(title: "kaasu", note: "Your money, at a glance.")
                        .onGeometryChange(for: CGFloat.self) {
                            $0.size.height
                        } action: {
                            wordsHeight = $0
                        }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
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
            .padding(.bottom, 40)
        }
    }

    private var closedHeight: CGFloat { WalletPose.closed(cards.count).height * Self.scale }

    /// As wide as when closed, or less where the open wallet would be taller than its room.
    private func openWidth(in room: CGFloat) -> CGFloat {
        WalletPose.width * min(Self.scale, room / WalletPose.open(cards.count).height)
    }
}

/// The large words of the sign-up screen.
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

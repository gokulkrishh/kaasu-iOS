import AuthenticationServices
import SwiftUI

/// The first screen: the wallet, with its cards standing out of it as the splash leaves them until they slide in, the
/// name with a line under it, and Sign in with Apple. The name is காசு at first, and three seconds later its letters roll over to "kaasu". A
/// tap on it brings the other word, and the line under it follows (owner, 29 Dec 2026).
struct SignUpView: View {
    let session: Session
    let cards: [CreditCard]
    /// Off while the splash's own wallet stands in for this one.
    let showsWallet: Bool
    @Binding var walletFrame: CGRect
    /// The cards have slid into the wallet, or the owner has touched it (`WalletView`).
    @Binding var hasSettled: Bool

    @State private var wordsHeight: CGFloat = 0
    @State private var showsEnglish = false
    /// Taps on the name. Each is felt, and after one before the three seconds are up it changes only by hand.
    @State private var titleTaps = 0
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 58
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The wallet is never drawn wider than this here, however wide the iPhone.
    private static let widest: CGFloat = 340
    private static let sides: CGFloat = 24
    /// How much of the empty space around the wallet is kept above it before the rest is shared: 0 is the middle.
    private static let lowered: CGFloat = 0.36

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                // The words sit just above the button and the wallet a little below the middle of what is left, so no
                // empty gap opens up on a tall iPhone. With large text the page scrolls instead. The room for the
                // wallet doesn't change when it closes, so the words stay where they are.
                let room = max(300, proxy.size.height - wordsHeight - 26)
                let width = walletWidth(across: proxy.size.width - Self.sides * 2, in: room)
                let spare = max(0, room - openHeight(width))
                VStack(alignment: .leading, spacing: 0) {
                    wallet(width: width)
                        .frame(maxWidth: .infinity)
                        .padding(.top, spare * Self.lowered)
                        .frame(height: room)
                    words
                        .onGeometryChange(for: CGFloat.self) {
                            $0.size.height
                        } action: {
                            wordsHeight = $0
                        }
                }
                .padding(.horizontal, Self.sides)
                .padding(.bottom, 26)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .fadesUnderClock()
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if let problem = session.problem {
                    Text(problem)
                        .font(Typeface.regular.font(13, relativeTo: .footnote))
                        .foregroundStyle(Color(.ink))
                        .multilineTextAlignment(.center)
                }
                // Apple's own button: its rules don't allow a glass one, or another font.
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
            .padding(.horizontal, Self.sides)
            .padding(.bottom, 40)
        }
        .task(id: showsWallet) { await showEnglish() }
    }

    /// A tap puts the cards in, and another brings them out. The pocket stays where it is as they go in: the wallet
    /// keeps the height it has open, and the closed one sits at the bottom of that.
    private func wallet(width: CGFloat) -> some View {
        WalletView(cards: cards, width: width, isSignUp: true, isShown: showsWallet, hasSettled: $hasSettled)
            .compositingGroup()
            .opacity(showsWallet ? 1 : 0)
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                walletFrame = $0
            }
            .frame(height: openHeight(width), alignment: .bottom)
    }

    private func openHeight(_ width: CGFloat) -> CGFloat {
        WalletPose.open(cards.count).height * width / WalletPose.width
    }

    /// As wide as the page allows, and never so tall that the open wallet doesn't fit its room.
    private func walletWidth(across: CGFloat, in room: CGFloat) -> CGFloat {
        let tallest = (room - 24) * WalletPose.width / WalletPose.open(cards.count).height
        return max(200, min(Self.widest, across, tallest))
    }

    private var words: some View {
        VStack(spacing: 2) {
            title
            subtitle
        }
        .frame(maxWidth: .infinity)
    }

    /// The letters roll from one word to the other like a counter's figures, and back the other way. Both words stand
    /// on the same line: Anek's letters are given more room below their line than Geist's, so the Tamil word is moved
    /// down by the difference.
    private var title: some View {
        Text(showsEnglish ? "kaasu" : "காசு")
            .font((showsEnglish ? Typeface.bold : .tamil).font(fixed: titleSize))
            .tracking(showsEnglish ? -0.034 * titleSize : -0.5)
            .contentTransition(roll)
            .offset(y: showsEnglish ? 0 : 0.13 * titleSize)
            .lineLimit(1)
            .foregroundStyle(Color(.ink))
            .frame(height: 1.22 * titleSize, alignment: .bottom)
            // As wide as the page, so the box doesn't cut the end of the wider word as one changes to the other.
            .frame(maxWidth: .infinity)
            .clipped()
            .contentShape(.rect)
            .onTapGesture {
                titleTaps += 1
                changeTitle(toEnglish: !showsEnglish)
            }
            .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.6), trigger: titleTaps)
            // Both words are read as "kaasu", so the tap changes nothing for VoiceOver.
            .accessibilityElement()
            .accessibilityLabel("kaasu")
            .accessibilityAddTraits(.isHeader)
    }

    /// The line under the name, in the name's language. It keeps room for the longer of the two, at a size where both
    /// fit, so nothing else moves as they change. On one line, a little smaller if it has to be. The largest text sizes
    /// take a second line, and shrink rather than take a third, which would run under the button.
    private var subtitle: some View {
        ViewThatFits(in: .horizontal) {
            line(19)
            line(17)
            line(14.25)
            line(16, lines: 2)
        }
        .frame(maxWidth: .infinity)
        .foregroundStyle(Color(.inkSoft))
        .accessibilityElement()
        .accessibilityLabel("Your money, at a glance.")
    }

    private func line(_ size: CGFloat, lines: Int = 1) -> some View {
        ZStack {
            words(inEnglish: true, size: size, lines: lines).hidden()
            words(inEnglish: false, size: size, lines: lines).hidden()
        }
        .overlay {
            words(inEnglish: showsEnglish, size: size, lines: lines)
                .contentTransition(roll)
                // Just after the name, so the two roll one after the other.
                .animation(change.delay(reduceMotion ? 0 : 0.06), value: showsEnglish)
        }
    }

    private func words(inEnglish: Bool, size: CGFloat, lines: Int) -> some View {
        Text(inEnglish ? "Your money, at a glance." : "உங்கள் பணம், ஒரே பார்வையில்.")
            .font((inEnglish ? Typeface.regular : .tamilRegular).font(size))
            .lineLimit(lines)
            .minimumScaleFactor(lines > 1 ? 0.4 : 1)
            .multilineTextAlignment(.center)
    }

    private var change: Animation {
        reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.6)
    }

    private var roll: ContentTransition { reduceMotion ? .opacity : .numericText(countsDown: !showsEnglish) }

    /// Three seconds after the screen is there to be seen, which the splash's time doesn't count towards.
    private func showEnglish() async {
        guard showsWallet, !showsEnglish else { return }
        try? await Task.sleep(for: .seconds(3))
        guard !Task.isCancelled, titleTaps == 0 else { return }
        changeTitle(toEnglish: true)
    }

    private func changeTitle(toEnglish: Bool) {
        withAnimation(change) {
            showsEnglish = toEnglish
        }
    }
}

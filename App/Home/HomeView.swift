import SwiftUI

/// The screens the page opens. None is opened for now: the card page is built again next.
nonisolated enum HomeRoute: Hashable, Sendable {
    /// From the wallet, where the card grows into its page.
    case walletCard(CreditCard.ID)
    case card(CreditCard.ID)
    case search
    case review
}

/// The main page, in direction A (owner, 30 Dec 2026): one number, the wallet, and five lines that open. Nothing has a
/// card behind it.
struct HomeView: View {
    let overview: Overview
    let lock: AppLock
    /// Off while the splash's own wallet stands in for this one.
    let showsWallet: Bool
    @Binding var walletFrame: CGRect
    let signOut: () -> Void

    @State private var asksToSignOut = false
    @Environment(\.amountsHidden) private var isHidden
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let sides: CGFloat = 24
    private static let walletSides: CGFloat = 22
    /// The height of the first row and of the glass that floats level with it.
    private static let topRow: CGFloat = 46
    private static let top: CGFloat = 4

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, Self.sides)
                    wallet(width: min(WalletPose.width, proxy.size.width - Self.walletSides * 2))
                        .padding(.top, 18)
                    LedgerList(lines: lines)
                        .padding(.horizontal, Self.sides)
                        .padding(.top, 22)
                    Text("Every amount here is made up.")
                        .font(Typeface.regular.font(13, relativeTo: .footnote))
                        .foregroundStyle(Color(.inkSoft))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Self.sides)
                        .padding(.top, 30)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, Self.top)
                .padding(.bottom, 32)
            }
        }
        .fadesUnderClock()
        .overlay(alignment: .topTrailing) { topButtons }
        .safeAreaInset(edge: .bottom) {
            if lock.isLocked { UnlockBar(lock: lock) }
        }
        .confirmationDialog("Sign out of kaasu?", isPresented: $asksToSignOut, titleVisibility: .visible) {
            Button("Sign out", role: .destructive, action: signOut)
        }
    }

    /// The words on the leather don't grow with the text size, so at the largest sizes a line says the same.
    private var lines: [LedgerLine] {
        (typeSize.isAccessibilitySize ? [overview.cardDuesLine] : []) + overview.ledger
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Net worth")
                .font(Typeface.regular.font(15, relativeTo: .subheadline))
                .foregroundStyle(Color(.inkSoft))
                .accessibilityAddTraits(.isHeader)
                .frame(minHeight: Self.topRow)
                // Room for the two buttons that float over the corner.
                .padding(.trailing, 100)
            PrivateText(
                overview.netWorth.text(estimate: true), signFont: Typeface.regular.font(28, relativeTo: .largeTitle)
            )
            .font(Typeface.bold.font(54, relativeTo: .largeTitle))
            .tracking(-1.4)
            .foregroundStyle(Color(.ink))
            .padding(.top, 6)
            change
        }
        .lineLimit(1)
        .minimumScaleFactor(0.3)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var change: some View {
        let amount = overview.changeThisMonth
        let isUp = amount.minorUnits >= 0
        let size = Money(minorUnits: abs(amount.minorUnits)).text
        return HStack(spacing: 5) {
            Image(systemName: isUp ? "arrow.up" : "arrow.down")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color(isUp ? .gain : .inkSoft))
            PrivateText(size)
                .font(Typeface.semibold.font(15, relativeTo: .subheadline))
                .foregroundStyle(Color(.ink))
            Text("this month")
                .font(Typeface.regular.font(15, relativeTo: .subheadline))
                .foregroundStyle(Color(.inkSoft))
        }
        .frame(minHeight: 22)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isHidden ? "Hidden" : "\(isUp ? "Up" : "Down") \(size) this month")
    }

    private func wallet(width: CGFloat) -> some View {
        WalletView(cards: overview.cards, dues: overview.cardDues, width: width)
            .compositingGroup()
            .opacity(showsWallet ? 1 : 0)
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                walletFrame = $0
            }
    }

    /// The eye and the menu, side by side in one piece of glass.
    private var topButtons: some View {
        HStack(spacing: 0) {
            Button {
                if lock.isLocked { Task { await lock.unlock() } } else { lock.hide() }
            } label: {
                Image(systemName: lock.isLocked ? "eye.slash" : "eye")
                    .frame(width: 46, height: Self.topRow)
                    .contentShape(.rect)
            }
            .accessibilityLabel(lock.isLocked ? "Show amounts" : "Hide amounts")
            Menu {
                if AppLock.isOffered {
                    Toggle(
                        "Lock with \(lock.method.name)",
                        isOn: Binding {
                            lock.isEnabled
                        } set: { isOn in
                            Task { await lock.setEnabled(isOn) }
                        })
                }
                Button("Sign out", role: .destructive) { asksToSignOut = true }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .frame(width: 46, height: Self.topRow)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Settings")
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(.ink))
        // As in Apple's own toolbars, the icons stop growing where they would leave the glass.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .glassEffect(.regular.interactive(), in: .capsule)
        .padding(.trailing, 16)
        .padding(.top, Self.top)
    }
}

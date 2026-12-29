import SwiftUI

/// The screens the page opens.
nonisolated enum HomeRoute: Hashable, Sendable {
    /// From the wallet, where the card grows into its page.
    case walletCard(CreditCard.ID)
    case card(CreditCard.ID)
    case search
    case review
}

/// The one page: net worth, the wallet, bank accounts, spending, investments, things you own and loans.
struct HomeView: View {
    @Binding var overview: Overview
    let lock: AppLock
    /// Off while the splash's own wallet stands in for this one.
    let showsWallet: Bool
    @Binding var walletFrame: CGRect
    let signOut: () -> Void

    @State private var path: [HomeRoute] = []
    @State private var isAdding = false
    @State private var asksToSignOut = false
    @Namespace private var zoom
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        NavigationStack(path: $path) {
            page
                .background(Color(.page))
                .navigationTitle("kaasu")
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: HomeRoute.self) { screen($0) }
        }
        .sheet(isPresented: $isAdding) { AddView(overview: $overview, lock: lock) }
        .confirmationDialog("Sign out of kaasu?", isPresented: $asksToSignOut, titleVisibility: .visible) {
            Button("Sign out", role: .destructive, action: signOut)
        }
    }

    @ViewBuilder private func screen(_ route: HomeRoute) -> some View {
        switch route {
        case .walletCard(let id):
            if let card = card(id) {
                CardPage(card: card, overview: overview, lock: lock)
                    .navigationTransition(.zoom(sourceID: card.art, in: zoom))
            }
        case .card(let id):
            if let card = card(id) { CardPage(card: card, overview: overview, lock: lock) }
        case .search: SearchView(overview: overview, lock: lock, close: closeSearch)
        case .review: NeedsReviewView(overview: $overview, lock: lock)
        }
    }

    /// Only while Search is on top: a card opened from it stays. A moment later, because a step back asked for while
    /// the search field is still closing is dropped.
    private func closeSearch() {
        Task {
            if path.last == .search { path.removeLast() }
        }
    }

    private func card(_ id: CreditCard.ID) -> CreditCard? { overview.cards.first { $0.id == id } }

    private var page: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    header
                    WalletView(
                        cards: overview.cards, dues: overview.cardDues, width: proxy.size.width - 32, zoom: zoom
                    )
                    .opacity(showsWallet ? 1 : 0)
                    .onGeometryChange(for: CGRect.self) {
                        $0.frame(in: .global)
                    } action: {
                        walletFrame = $0
                    }
                    if typeSize > .xLarge { CardDuesList(cards: overview.cards, dues: overview.cardDues) }
                    if !overview.reviews.isEmpty { reviewRow }
                    banks
                    SpendingSection(spending: $overview.spending, today: overview.today)
                    holdings("Investments", overview.investments)
                    holdings("Things you own", overview.things)
                    holdings("Loans", overview.loans)
                    Text("Every amount here is made up, and what you add is cleared when kaasu closes.")
                        .font(.footnote)
                        .foregroundStyle(Color(.inkSoft))
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
        }
        .fadesUnderClock()
        .overlay(alignment: .topTrailing) { topButtons }
        .safeAreaInset(edge: .bottom) {
            if lock.isLocked { UnlockBar(lock: lock) } else { bottomButtons }
        }
    }

    private var reviewRow: some View {
        let count = overview.reviews.count
        return NavigationLink(value: HomeRoute.review) {
            HStack(spacing: 12) {
                Text(count == 1 ? "1 email to review" : "\(count) emails to review")
                    .fontWeight(.medium)
                    .foregroundStyle(Color(.ink))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.bold())
                    .foregroundStyle(Color(.inkSoft))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 48)
            .pageCard()
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Net worth")
                .font(.headline)
                .foregroundStyle(Color(.inkSoft))
                .accessibilityAddTraits(.isHeader)
            PrivateText(overview.netWorth.text(estimate: true))
                .font(.system(.largeTitle, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(Color(.ink))
            PrivateText(
                "↑ \(overview.changeThisMonth.text) this month",
                spoken: "Up \(overview.changeThisMonth.text) this month")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 4) { afterDues }
                VStack(alignment: .leading, spacing: 2) { afterDues }
            }
        }
        .font(.subheadline)
        .foregroundStyle(Color(.inkSoft))
        .padding(.horizontal, 4)
        // Room for the two buttons that float over the top corner.
        .padding(.trailing, 100)
    }

    @ViewBuilder private var afterDues: some View {
        Text("Bank and investments, after dues")
        PrivateText(overview.bankAndInvestments.text)
            .fontWeight(.semibold)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(Color(.ink))
    }

    private var banks: some View {
        PageSection(title: "Bank accounts", total: overview.banksTotal.text(estimate: true)) {
            FoldingRows(items: overview.banks, what: "bank accounts") { account in
                AmountRow(
                    name: account.name, note: account.source,
                    value: account.balance.text(estimate: account.isEstimate), detail: account.detail
                ) { BankMark(bank: account.bank) }
            }
        }
    }

    private func holdings(_ title: String, _ items: [Holding]) -> some View {
        PageSection(
            title: title, total: items.map(\.value).total.text(estimate: items.contains(where: \.isEstimate))
        ) {
            FoldingRows(items: items, what: title.lowercased()) { AmountRow($0) }
        }
    }

    /// The eye and the menu, side by side in one piece of glass.
    private var topButtons: some View {
        HStack(spacing: 0) {
            Button {
                if lock.isLocked { Task { await lock.unlock() } } else { lock.hide() }
            } label: {
                Image(systemName: lock.isLocked ? "eye.slash" : "eye")
                    .frame(width: 46, height: 46)
                    .contentShape(.rect)
            }
            .accessibilityLabel(lock.isLocked ? "Show amounts" : "Hide amounts")
            Menu {
                Toggle(
                    "Lock with \(lock.method.name)",
                    isOn: Binding {
                        lock.isEnabled
                    } set: { isOn in
                        Task { await lock.setEnabled(isOn) }
                    })
                Button("Sign out", role: .destructive) { asksToSignOut = true }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .frame(width: 46, height: 46)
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
        .padding(.top, 4)
    }

    private var bottomButtons: some View {
        GlassEffectContainer(spacing: 16) {
            HStack {
                Button {
                    path.append(.search)
                } label: {
                    Image(systemName: "magnifyingglass")
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .accessibilityLabel("Search")
                Spacer()
                Button {
                    isAdding = true
                } label: {
                    Label("Add", systemImage: "plus").fontWeight(.bold)
                }
                .buttonStyle(.glassProminent)
            }
            .font(.headline)
            .controlSize(.extraLarge)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

private struct BankMark: View {
    let bank: BankAccount.Bank

    var body: some View {
        Text(letter)
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 38, height: 38)
            .background(colour, in: .rect(cornerRadius: 12))
            .accessibilityHidden(true)
    }

    private var letter: String {
        switch bank {
        case .hdfc: "H"
        case .icici: "I"
        case .wise: "W"
        }
    }

    private var colour: Color {
        switch bank {
        case .hdfc: Color(.bankHDFC)
        case .icici: Color(.bankICICI)
        case .wise: Color(.bankWise)
        }
    }
}

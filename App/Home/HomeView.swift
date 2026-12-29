import SwiftUI

/// The one page: net worth, the wallet, bank accounts, spending, investments, things you own and loans.
struct HomeView: View {
    @Binding var overview: Overview
    let lock: AppLock
    /// Off while the splash's own wallet stands in for this one.
    let showsWallet: Bool
    @Binding var walletFrame: CGRect

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    header
                    WalletView(cards: overview.cards, dues: overview.cardDues, width: proxy.size.width - 32)
                        .opacity(showsWallet ? 1 : 0)
                        .onGeometryChange(for: CGRect.self) {
                            $0.frame(in: .global)
                        } action: {
                            walletFrame = $0
                        }
                    if typeSize > .xLarge { CardDuesList(cards: overview.cards, dues: overview.cardDues) }
                    banks
                    SpendingSection(spending: $overview.spending)
                    holdings("Investments", overview.investments)
                    holdings("Things you own", overview.things)
                    holdings("Loans", overview.loans)
                    Text("Every amount here is made up. Your own accounts come next.")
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
        .overlay(alignment: .topTrailing) { eye }
        .safeAreaInset(edge: .bottom) { unlock }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Net worth")
                .font(.headline)
                .foregroundStyle(Color(.inkSoft))
                .accessibilityAddTraits(.isHeader)
            PrivateText(overview.netWorth.text(estimate: true), blur: 14)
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
        // Room for the eye button, which floats over the top corner.
        .padding(.trailing, 52)
    }

    @ViewBuilder private var afterDues: some View {
        Text("Bank and investments, after dues")
        PrivateText(overview.bankAndInvestments.text)
            .fontWeight(.semibold)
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

    private var eye: some View {
        Button {
            if lock.isLocked { Task { await lock.unlock() } } else { lock.lock() }
        } label: {
            Image(systemName: lock.isLocked ? "eye.slash" : "eye")
                .frame(width: 32, height: 32)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .accessibilityLabel(lock.isLocked ? "Show amounts" : "Hide amounts")
        .padding(.trailing, 16)
        .padding(.top, 4)
    }

    @ViewBuilder private var unlock: some View {
        if lock.isLocked {
            VStack(spacing: 10) {
                if let problem = lock.problem {
                    Text(problem)
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .glassEffect()
                }
                Button {
                    Task { await lock.unlock() }
                } label: {
                    Label(lock.method.label, systemImage: lock.method.symbol)
                        .font(.headline)
                }
                .buttonStyle(.glass)
                .controlSize(.extraLarge)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
        }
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

extension AppLock.Method {
    fileprivate var label: String {
        switch self {
        case .faceID: "Unlock with Face ID"
        case .touchID: "Unlock with Touch ID"
        case .passcode: "Unlock"
        }
    }

    fileprivate var symbol: String {
        switch self {
        case .faceID: "faceid"
        case .touchID: "touchid"
        case .passcode: "lock.open"
        }
    }
}

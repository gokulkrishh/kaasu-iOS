import SwiftUI

/// Finds a card or an expense by shop, category, app, card or month. The system's own search field: at the bottom, by
/// the thumb, with its own X, which goes back to the page.
struct SearchView: View {
    let overview: Overview
    let lock: AppLock
    let close: () -> Void

    @State private var typed = ""
    @State private var isSearching = true

    private let ideas = ["Groceries", "UPI", "Regalia", "November"]

    var body: some View {
        let found = overview.search(typed)
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { chips }
                    VStack(alignment: .leading, spacing: 8) { chips }
                }
                if !found.cards.isEmpty { cards(found.cards) }
                if !found.expenses.isEmpty {
                    PageSection(title: found.countText, total: found.total.text) {
                        FoldingRows(items: found.expenses, what: "expenses") { expense in
                            AmountRow(
                                name: expense.merchant, note: expense.note(today: overview.today),
                                value: expense.amount.text
                            ) { EmptyView() }
                        }
                        // A new search starts folded again.
                        .id(typed)
                    }
                }
                if found.isEmpty, !typed.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text("Nothing matches that.")
                        .foregroundStyle(Color(.inkSoft))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color(.page))
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Search")
        .searchable(text: $typed, isPresented: $isSearching, prompt: "Shop, card or month")
        .searchPresentationToolbarBehavior(.avoidHidingContent)
        .autocorrectionDisabled()
        .onChange(of: isSearching) { _, searching in
            if !searching { close() }
        }
        .safeAreaInset(edge: .bottom) { if lock.isLocked { UnlockBar(lock: lock) } }
    }

    private var chips: some View {
        ForEach(ideas, id: \.self) { idea in
            SmallButton(idea) { typed = idea }
        }
    }

    private func cards(_ cards: [CreditCard]) -> some View {
        PageSection(title: "Cards") {
            FoldingRows(items: cards, what: "cards") { card in
                NavigationLink(value: HomeRoute.card(card.id)) {
                    AmountRow(
                        name: "\(card.name) ·· \(card.lastFour)",
                        note: card.dueDate.map { "Due \($0.short)" } ?? "Nothing due yet",
                        value: card.due?.text ?? "—"
                    ) {
                        card.art.picture
                            .resizable()
                            .frame(width: 54, height: 34)
                            .clipShape(.rect(cornerRadius: 4))
                            .accessibilityHidden(true)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

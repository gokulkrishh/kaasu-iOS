import SwiftUI

/// The top of a card's page: Back and Search, and while searching the field and Close (owner, 30 Dec 2026). It is the page's
/// own, always there and always as tall as the system's, so nothing under it moves when a search begins. Back's glass
/// stretches into the field, and Search's symbol turns into the cross. A card the owner added has Remove too, next to Search.
struct CardTopBar: View {
    @Binding var text: String
    let isSearching: Bool
    /// The card in front, when it can be removed.
    let removable: CreditCard?
    let back: () -> Void
    let search: () -> Void
    let close: () -> Void
    let remove: (CreditCard.ID) -> Void

    @State private var asksToRemove = false
    /// The card the question is about. Confirm is heard only once the question has closed, and by then a swipe may have
    /// brought another card to the front.
    @State private var asked: CreditCard?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isTyping: Bool

    static let glass: CGFloat = 44
    /// Between two pieces of glass.
    private static let between: CGFloat = 10
    /// Under the glass, as in the system's bar.
    static let under: CGFloat = 10
    /// The one movement of a search: the glass, the cards and the list.
    static let movement = Animation.smooth(duration: 0.4)

    var body: some View {
        HStack(spacing: Self.between) {
            ZStack(alignment: .leading) {
                if isSearching { field.transition(.opacity) } else { backButton.transition(.opacity) }
            }
            .frame(maxWidth: isSearching ? .infinity : Self.glass, minHeight: Self.glass, alignment: .leading)
            .clipShape(.capsule)
            .contentShape(.capsule)
            .glassEffect(.regular.interactive(), in: .capsule)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let removable, !isSearching { removeButton(removable).transition(.opacity) }
            Button {
                guard isSearching else { return search() }
                // The keyboard goes down with the rest. Left to the field, it would stay until that has faded.
                isTyping = false
                close()
            } label: {
                sign(isSearching ? "xmark" : "magnifyingglass")
                    .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel(isSearching ? "Close" : "Search")
        }
        .background(alignment: .trailing) { question }
        .animation(reduceMotion ? .easeOut(duration: 0.25) : Self.movement, value: isSearching)
        .animation(.easeOut(duration: 0.25), value: removable == nil)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 16)
        .frame(height: Self.glass)
        .padding(.bottom, Self.under)
    }

    private var backButton: some View {
        Button(action: back) { sign("chevron.backward") }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
    }

    /// A piece of glass of its own, so a tap meant for Search can't hit it. It asks first, and the button there says Confirm,
    /// as at Sign out (owner, 30 Dec 2026).
    private func removeButton(_ card: CreditCard) -> some View {
        Button {
            asked = card
            asksToRemove = true
        } label: {
            sign("trash")
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel("Remove card")
    }

    /// The question, on a clear place as big as the bin and right behind it. The bin goes when a bank's card comes to the
    /// front, and a question on the bin would go with it, before Confirm is heard.
    private var question: some View {
        Color.clear
            .frame(width: Self.glass, height: Self.glass)
            .confirmationDialog(
                "Remove \(asked?.name ?? "")?", isPresented: $asksToRemove, titleVisibility: .visible, presenting: asked
            ) { asked in
                Button("Confirm", role: .destructive) { remove(asked.id) }
            } message: { _ in
                Text("Its picture is deleted from this iPhone.")
            }
            .padding(.trailing, Self.glass + Self.between)
    }

    private func sign(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 22, weight: .medium))
            .foregroundStyle(Color(.ink))
            .frame(width: Self.glass, height: Self.glass)
            .contentShape(.circle)
    }

    /// The keyboard is up at once.
    private var field: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color(.inkSoft))
                .accessibilityHidden(true)
            TextField("Search", text: $text)
                .focused($isTyping)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .accessibilityAddTraits(.isSearchField)
            if !text.isEmpty {
                Button("Clear", systemImage: "xmark.circle.fill") { text = "" }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(Color(.inkSoft))
            }
        }
        .font(.body)
        .padding(.horizontal, 14)
        .frame(height: Self.glass)
        .contentShape(.capsule)
        .onTapGesture { isTyping = true }
        .onAppear { isTyping = true }
    }
}

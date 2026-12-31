import SwiftUI

/// The top of a card's page: Back and Search, and while searching the field and Close (owner, 30 Dec 2026). It is the page's
/// own, always there and always as tall as the system's, so nothing under it moves when a search begins. Back's glass
/// stretches into the field, and Search's symbol turns into the cross.
struct CardTopBar: View {
    @Binding var text: String
    let isSearching: Bool
    let back: () -> Void
    let search: () -> Void
    let close: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isTyping: Bool

    static let glass: CGFloat = 44
    /// Under the glass, as in the system's bar.
    static let under: CGFloat = 10
    /// The one movement of a search: the glass, the cards and the list.
    static let movement = Animation.smooth(duration: 0.4)

    var body: some View {
        HStack(spacing: 10) {
            ZStack(alignment: .leading) {
                if isSearching { field.transition(.opacity) } else { backButton.transition(.opacity) }
            }
            .frame(maxWidth: isSearching ? .infinity : Self.glass, minHeight: Self.glass, alignment: .leading)
            .clipShape(.capsule)
            .contentShape(.capsule)
            .glassEffect(.regular.interactive(), in: .capsule)
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: isSearching ? close : search) {
                sign(isSearching ? "xmark" : "magnifyingglass")
                    .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel(isSearching ? "Close" : "Search")
        }
        .animation(reduceMotion ? .easeOut(duration: 0.25) : Self.movement, value: isSearching)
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

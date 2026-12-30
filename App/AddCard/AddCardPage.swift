import SwiftUI

extension View {
    /// The one way into add card: opens it over this view. When the owner keeps the card, the page closes and the card
    /// drops into the wallet behind it.
    ///
    ///     .addsCard(isPresented: $isAddingCard)
    func addsCard(isPresented: Binding<Bool>) -> some View { modifier(AddsCard(isPresented: isPresented)) }
}

private struct AddsCard: ViewModifier {
    @Binding var isPresented: Bool
    @State private var finished: FinishedCard?
    @State private var couldNotKeep = false
    @Environment(CardShelf.self) private var shelf
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $isPresented, onDismiss: drop) {
                AddCardPage { finished = $0 }
            }
            .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.85), trigger: shelf.drops)
            .alert("The card couldn't be saved", isPresented: $couldNotKeep) {
            } message: {
                Text("Your iPhone may be out of space. Try again.")
            }
    }

    /// Once the page is out of the way, so the card is seen to fall.
    private func drop() {
        guard let finished else { return }
        self.finished = nil
        withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .spring(duration: 0.55, bounce: 0.24)) {
            couldNotKeep = !shelf.add(finished.card, face: finished.face)
        }
    }
}

/// A card ready for the wallet, with its face as it will be kept.
struct FinishedCard {
    let card: AddedCard
    let face: UIImage
}

/// Add card (owner, 30 Dec 2026): the camera takes the front and the back by itself, kaasu makes the card from them, and
/// the owner checks it. Nothing leaves the iPhone.
struct AddCardPage: View {
    let finish: (FinishedCard) -> Void

    @State private var sides: (front: CardSide, back: CardSide?)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            Color(.page).ignoresSafeArea()
            if let sides {
                MakingPage(front: sides.front, back: sides.back, again: scanAgain) { card in
                    finish(card)
                    dismiss()
                }
                .transition(.opacity)
            } else {
                ScannerPage { front, back in
                    withAnimation(.easeOut(duration: 0.35)) { sides = (front, back) }
                }
                .transition(.opacity)
            }
        }
        .overlay(alignment: .top) {
            HStack {
                glass("xmark", "Close") { dismiss() }
                Spacer()
                if sides != nil {
                    glass("arrow.counterclockwise", "Scan again", action: scanAgain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
        }
        // The camera and the photo show the whole number, so the app switcher's picture has neither.
        .overlay {
            if scenePhase != .active { Color(.page).ignoresSafeArea() }
        }
    }

    private func scanAgain() {
        withAnimation(.easeOut(duration: 0.3)) { sides = nil }
    }

    private func glass(_ symbol: String, _ name: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color(.ink))
                .frame(width: 44, height: 44)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel(name)
    }
}

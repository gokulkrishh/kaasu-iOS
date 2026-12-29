import SwiftUI

/// Clear Liquid Glass with small blue words, for a button inside the page: "Add a name", "Groceries".
struct SmallButton: View {
    let label: String
    let isWide: Bool
    let action: () -> Void

    init(_ label: String, isWide: Bool = false, action: @escaping () -> Void) {
        self.label = label
        self.isWide = isWide
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(label).smallGlassWords().frame(maxWidth: isWide ? .infinity : nil)
        }
        .smallGlass()
    }
}

extension View {
    /// The glass of a `SmallButton`, for a button or menu with a label of its own.
    func smallGlass() -> some View { buttonStyle(.glass).buttonBorderShape(.capsule) }

    /// The words on it. With the glass's own edge they make a button at least 44 points tall.
    func smallGlassWords() -> some View {
        modifier(SmallGlassWords())
    }
}

private struct SmallGlassWords: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content
            .font(.subheadline.bold())
            // Blue says "tap me", so a button that can't be tapped is grey.
            .foregroundStyle(Color(isEnabled ? .blueText : .inkSoft))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(minHeight: 32)
    }
}

/// Shows amounts again after a lock, with why it couldn't. Every screen with amounts has it at the bottom while locked.
struct UnlockBar: View {
    let lock: AppLock

    var body: some View {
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
                // With the lock off, amounts hidden by the eye come back without asking.
                Label(
                    lock.isEnabled ? lock.method.unlockLabel : "Show amounts",
                    systemImage: lock.isEnabled ? lock.method.symbol : "eye"
                )
                .font(.headline)
            }
            .buttonStyle(.glass)
            .controlSize(.extraLarge)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

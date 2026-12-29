import SwiftUI

/// The one thing a screen is for, in blue Liquid Glass across the bottom: "Continue", "Add expense".
struct MainButton: View {
    let label: String
    let action: () -> Void

    init(_ label: String, action: @escaping () -> Void) {
        self.label = label
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(label).font(.headline.bold()).frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .controlSize(.extraLarge)
        .padding(.bottom, 10)
    }
}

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
        font(.subheadline.bold()).foregroundStyle(Color(.blueText)).lineLimit(1).frame(minHeight: 32)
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
                Label(lock.method.unlockLabel, systemImage: lock.method.symbol)
                    .font(.headline)
            }
            .buttonStyle(.glass)
            .controlSize(.extraLarge)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

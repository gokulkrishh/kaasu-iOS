import SwiftUI

/// A name and what goes with it: a field, a picker or a date. At the largest text sizes one is under the other.
struct FieldRow<Value: View>: View {
    let name: String
    let value: Value

    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ name: String, @ViewBuilder value: () -> Value) {
        self.name = name
        self.value = value()
    }

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout =
            isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Text(name)
                .foregroundStyle(Color(.inkSoft))
                .fixedSize(horizontal: !isLarge, vertical: false)
                .accessibilityHidden(true)
            value
                .labelsHidden()
                .fontWeight(.medium)
                .foregroundStyle(Color(.ink))
                .tint(Color(.ink))
                .multilineTextAlignment(isLarge ? .leading : .trailing)
                .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .trailing)
        }
        .frame(minHeight: 52)
    }
}

/// Whole rupees, tidied as they are typed. While amounts are hidden it shows what `PrivateText` would.
struct RupeeField: View {
    let label: String
    @Binding var text: String
    let prompt: String
    var alignment = TextAlignment.trailing

    @Environment(\.amountsHidden) private var isHidden

    var body: some View {
        TextField(label, text: $text, prompt: Text(prompt))
            .keyboardType(.numberPad)
            .multilineTextAlignment(alignment)
            .monospacedDigit()
            .foregroundStyle(Color(.ink))
            .onChange(of: text) { _, typed in
                let tidy = RupeeInput.tidy(typed)
                if tidy != typed { text = tidy }
            }
            .opacity(isHidden ? 0 : 1)
            .accessibilityLabel(label)
            .accessibilityHidden(isHidden)
            .overlay(alignment: alignment == .center ? .center : .trailing) {
                if isHidden, !text.isEmpty { PrivateText(text) }
            }
    }
}

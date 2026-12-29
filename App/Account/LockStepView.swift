import SwiftUI

/// The second step of signing up: the lock, on unless the owner turns it off. The switch shows what it does on a
/// made-up amount.
struct LockStepView: View {
    let lock: AppLock
    let finish: (Bool) -> Void

    @State private var isOn = true
    @Environment(\.amountsHidden) private var isHidden
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize: CGFloat = 80

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image(systemName: lock.method.symbol)
                    .font(.system(size: symbolSize, weight: .light))
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
                StepWords(title: "Only you see\nthe amounts", note: lock.method.promise)
                    .padding(.top, 32)
                VStack(spacing: 0) {
                    LabeledContent("Net worth") {
                        PrivateText(Overview.sample.netWorth.text(estimate: true))
                            .fontWeight(.semibold)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .foregroundStyle(Color(.ink))
                            .environment(\.amountsHidden, isOn || isHidden)
                    }
                    .frame(minHeight: 60)
                    RowLine()
                    Toggle("Lock with \(lock.method.name)", isOn: $isOn)
                        .tint(Color.accentColor)
                        .frame(minHeight: 60)
                }
                .fontWeight(.medium)
                .foregroundStyle(Color(.ink))
                .pageCard()
                .padding(.top, 40)
                if lock.method != .passcode {
                    Text("No \(lock.method.name)? Your iPhone passcode works too.")
                        .font(.footnote)
                        .foregroundStyle(Color(.inkSoft))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 60)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fadesUnderClock()
        .safeAreaInset(edge: .bottom) {
            MainButton("Continue") { finish(isOn) }.padding(.horizontal, 24)
        }
    }
}

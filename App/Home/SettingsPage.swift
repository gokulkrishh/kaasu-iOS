import SwiftUI

/// Settings, from the menu on the main page (owner, 30 Dec 2026). Apple's own form, over the wallet. Signing out is in
/// the menu, not here.
struct SettingsPage: View {
    let lock: AppLock
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    row("Gmail", value: "Connected")
                } footer: {
                    note("Sample only. No mail is read.")
                }
                if AppLock.isOffered {
                    Section {
                        Toggle(
                            "Lock with \(lock.method.name)",
                            isOn: Binding {
                                lock.isEnabled
                            } set: { isOn in
                                Task { await lock.setEnabled(isOn) }
                            })
                    }
                }
                Section {
                    row("Version", value: Self.version)
                } footer: {
                    note("Every amount here is made up.")
                }
            }
            .font(Typeface.regular.font(17))
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func row(_ name: String, value: String) -> some View {
        LabeledContent {
            Text(verbatim: value).foregroundStyle(Color(.inkSoft))
        } label: {
            Text(verbatim: name).foregroundStyle(Color(.ink))
        }
    }

    private func note(_ words: String) -> some View {
        Text(verbatim: words).font(Typeface.regular.font(13, relativeTo: .footnote))
    }

    /// Such as "0.1.0 (5)", so a build on the iPhone can be told from the one before.
    private static var version: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "\(version) (\(build))"
    }
}

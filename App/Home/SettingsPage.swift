import SwiftUI

/// Settings, from the menu on the main page (owner, 30 Dec 2026): Apple's own form in a sheet only as tall as its rows,
/// so the wallet stays in sight. The sheet and its buttons are the system's Liquid Glass. The rows are not, as Apple's
/// guidelines ask. Signing out is in the menu, not here.
struct SettingsPage: View {
    @Bindable var lock: AppLock
    /// Called before the sheet closes, once the owner has said yes.
    let disconnectMail: () -> Void

    @State private var asksToDisconnect = false
    @Environment(\.dismiss) private var dismiss

    /// The title, the two rows and the line under them.
    private static let height: CGFloat = 270

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    mail
                    Toggle(isOn: $lock.hidesAtStart) {
                        label("Hide amounts at start") { Image(systemName: "eye.slash") }
                    }
                    if AppLock.isOffered { faceID }
                } footer: {
                    Text(verbatim: "kaasu \(Self.version), with made-up amounts")
                        .font(Typeface.regular.font(13, relativeTo: .footnote))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                }
            }
            .font(Typeface.regular.font(17))
            .scrollBounceBehavior(.basedOnSize)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([AppLock.isOffered ? .medium : .height(Self.height)])
    }

    private var mail: some View {
        HStack {
            label("Gmail", note: "Connected") {
                Image(.gmailLogo).resizable().scaledToFit().frame(width: 26, height: 26)
            }
            Spacer()
            Button {
                asksToDisconnect = true
            } label: {
                Text("Disconnect").font(.subheadline.bold()).foregroundStyle(Color(.blueText))
            }
            .smallGlass()
            .confirmationDialog("Disconnect Gmail?", isPresented: $asksToDisconnect, titleVisibility: .visible) {
                Button("Disconnect", role: .destructive) {
                    disconnectMail()
                    dismiss()
                }
            } message: {
                Text("kaasu goes back to the Connect Gmail page.")
            }
        }
    }

    private var faceID: some View {
        Toggle(
            isOn: Binding {
                lock.isEnabled
            } set: { isOn in
                Task { await lock.setEnabled(isOn) }
            }
        ) {
            label("Lock with \(lock.method.name)") { Image(systemName: lock.method.symbol) }
        }
    }

    private func label(_ name: String, note: String? = nil, @ViewBuilder icon: () -> some View) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: name).foregroundStyle(Color(.ink))
                if let note {
                    Text(verbatim: note)
                        .font(Typeface.regular.font(13, relativeTo: .footnote))
                        .foregroundStyle(Color(.inkSoft))
                }
            }
        } icon: {
            icon().foregroundStyle(Color(.ink))
        }
    }

    /// Such as "0.1.0 (5)", so a build on the iPhone can be told from the one before.
    private static var version: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "\(version) (\(build))"
    }
}

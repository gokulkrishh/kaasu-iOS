import SwiftUI

/// Settings, from the menu on the main page: a full sheet with the account, privacy, and the app's logo and build
/// number at the bottom (owner, 30 Dec 2026). Apple's own form. Its buttons are the system's Liquid Glass and its rows
/// are not, as Apple's guidelines ask.
struct SettingsPage: View {
    /// A page the owner asked for that has no words yet.
    private enum Unwritten: String, Hashable {
        case privacy = "Privacy Policy"
        case terms = "Terms and Conditions"
    }

    @Bindable var lock: AppLock
    /// Both are called just before the sheet closes, once the owner has said yes.
    let disconnectMail: () -> Void
    let signOut: () -> Void

    @State private var asksToDisconnect = false
    @State private var asksToSignOut = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent {
                        Text("Signed in").foregroundStyle(Color(.inkSoft))
                    } label: {
                        label("Apple Account") { Image(systemName: "apple.logo") }
                    }
                    mail
                    signOutRow
                } header: {
                    header("Account")
                }
                Section {
                    Toggle(isOn: $lock.hidesAtStart) {
                        label("Hide amounts at start") { Image(systemName: "eye.slash") }
                    }
                    if AppLock.isOffered { faceID }
                } header: {
                    header("Privacy")
                }
                Section {
                    link(.privacy, symbol: "hand.raised")
                    link(.terms, symbol: "doc.text")
                } header: {
                    header("About")
                } footer: {
                    logo
                }
            }
            .font(Typeface.regular.font(17))
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Unwritten.self) { page in
                ContentUnavailableView("Not written yet", systemImage: "doc.text")
                    .navigationTitle(page.rawValue)
                    .navigationBarTitleDisplayMode(.inline)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    /// The app's own icon, its name and its line, and which build this is.
    private var logo: some View {
        VStack(spacing: 4) {
            Image(.appLogo)
                .clipShape(.rect(cornerRadius: 16, style: .continuous))
                .padding(.bottom, 8)
                .accessibilityHidden(true)
            Text(verbatim: "kaasu")
                .font(Typeface.semibold.font(17))
                .foregroundStyle(Color(.ink))
            Text("Your money, at a glance.")
            Text(verbatim: Self.version)
        }
        .font(Typeface.regular.font(13, relativeTo: .footnote))
        .foregroundStyle(Color(.inkSoft))
        .frame(maxWidth: .infinity)
        .padding(.top, 36)
    }

    private var signOutRow: some View {
        Button(role: .destructive) {
            asksToSignOut = true
        } label: {
            Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
        }
        .foregroundStyle(.red)
        .confirmationDialog("Sign out of kaasu?", isPresented: $asksToSignOut, titleVisibility: .visible) {
            Button("Sign out", role: .destructive) {
                signOut()
                dismiss()
            }
        }
    }

    private func header(_ name: String) -> some View {
        Text(verbatim: name).font(Typeface.medium.font(15, relativeTo: .subheadline))
    }

    private func link(_ page: Unwritten, symbol: String) -> some View {
        NavigationLink(value: page) {
            label(page.rawValue) { Image(systemName: symbol) }
        }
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

    /// Such as "Version 0.1.0 (5)", so a build on the iPhone can be told from the one before.
    private static var version: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "Version \(version) (\(build))"
    }
}

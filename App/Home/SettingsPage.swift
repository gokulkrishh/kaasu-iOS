import SwiftUI

/// Settings, from the menu on the main page and on the Connect Gmail page: a full sheet with the account, privacy, and
/// the app's logo and build number at the bottom (owner, 30 Dec 2026). Apple's own form. Its buttons are the system's
/// Liquid Glass and its rows are not, as Apple's guidelines ask.
struct SettingsPage: View {
    /// A page the owner asked for that has no words yet.
    private enum Unwritten: String, Hashable {
        case privacy = "Privacy Policy"
        case terms = "Terms and Conditions"
    }

    let lock: AppLock
    /// Both are called just before the sheet closes, once the owner has said yes. There is nothing to disconnect before
    /// Gmail is connected: its row then says so, and opens nothing.
    let disconnectMail: (() -> Void)?
    let signOut: () -> Void

    /// Above the logo.
    @State private var space = Self.least
    @State private var asksToSignOut = false
    @Environment(\.dismiss) private var dismiss

    private static let least: CGFloat = 8

    private var menuSign: some View { Image(systemName: "chevron.up.chevron.down").font(.footnote) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent {
                        HStack(spacing: 6) {
                            Text("Connected")
                            // Gmail's sign for a menu, unseen, so the two words end at the same point.
                            menuSign.hidden()
                        }
                        .foregroundStyle(Color(.inkSoft))
                    } label: {
                        label("Apple Account") { Image(systemName: "apple.logo") }
                    }
                    mail
                } header: {
                    header("Account")
                }
                Section {
                    Toggle(isOn: hidesAmounts) {
                        label("Hide amounts") { Image(systemName: "eye.slash") }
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
                }
                Section {
                    signOutRow
                } footer: {
                    logo
                }
            }
            .font(Typeface.regular.font(17))
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.containerSize.height - $0.contentInsets.top - $0.contentInsets.bottom - $0.contentSize.height
            } action: { _, spare in
                settle(spare)
            }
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

    /// The app's wallet, its name and its line, and which build this is.
    private var logo: some View {
        VStack(spacing: 4) {
            LogoWallet().padding(.bottom, 10)
            Text(verbatim: "kaasu")
                .font(Typeface.semibold.font(17))
                .foregroundStyle(Color(.ink))
            Text("Your money, at a glance.")
            Text(verbatim: Self.version)
        }
        .font(Typeface.regular.font(13, relativeTo: .footnote))
        .foregroundStyle(Color(.inkSoft))
        .frame(maxWidth: .infinity)
        .padding(.top, space)
    }

    /// Last and on its own, in plain red words with no icon, as Apple Fitness has its actions.
    private var signOutRow: some View {
        Button(role: .destructive) {
            asksToSignOut = true
        } label: {
            Text("Sign out").frame(maxWidth: .infinity)
        }
        .foregroundStyle(.red)
        .confirmationDialog("Sign out of kaasu?", isPresented: $asksToSignOut, titleVisibility: .visible) {
            Button("Confirm", role: .destructive) {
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

    /// A row like the one above it. Disconnecting is rare, so it waits in a menu behind the row (owner, 30 Dec 2026).
    @ViewBuilder
    private var mail: some View {
        if let disconnectMail {
            Menu {
                Button("Disconnect Gmail", systemImage: "minus.circle", role: .destructive) {
                    disconnectMail()
                    dismiss()
                }
            } label: {
                mailRow("Connected", opens: true).contentShape(.rect)
            }
            .buttonStyle(.plain)
        } else {
            mailRow("Not connected", opens: false)
        }
    }

    /// Where the row opens nothing its sign for a menu is unseen, so its words still end where the row above's do.
    private func mailRow(_ state: LocalizedStringKey, opens: Bool) -> some View {
        LabeledContent {
            HStack(spacing: 6) {
                Text(state)
                menuSign.opacity(opens ? 1 : 0).accessibilityHidden(true)
            }
            .foregroundStyle(Color(.inkSoft))
        } label: {
            label("Gmail") {
                Image(.gmailLogo).resizable().scaledToFit().frame(width: 26, height: 26)
            }
        }
    }

    /// One setting with the eye on the main page.
    private var hidesAmounts: Binding<Bool> {
        Binding {
            lock.isLocked
        } set: { hides in
            if hides { lock.hide() } else { Task { await lock.unlock() } }
        }
    }

    /// Fills the space left on the page, so the logo ends at its bottom. Where the page is short, the logo comes after
    /// the rows and scrolls with them.
    private func settle(_ spare: CGFloat) {
        let space = max(Self.least, space + spare)
        if abs(space - self.space) > 0.5 { self.space = space }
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

    private func label(_ name: String, @ViewBuilder icon: () -> some View) -> some View {
        Label {
            Text(verbatim: name).foregroundStyle(Color(.ink))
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

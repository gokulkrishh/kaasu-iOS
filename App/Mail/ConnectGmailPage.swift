import SwiftUI

/// The page after sign-in for now: slide to connect Gmail (owner, 29 Dec 2026). It is a sample. `connector` makes its
/// answer up, and the line under the slider says so.
struct ConnectGmailPage: View {
    let connector: any MailConnecting
    let signOut: () -> Void

    @State private var phase = SlideToConfirm.Phase.ready
    @State private var problem: String?
    /// Goes up with each slide to the end, which starts a connect.
    @State private var attempt = 0

    private static let sides: CGFloat = 24
    /// The space under the slider, as under the first screen's button. One line is always in it, so nothing moves.
    private static let underSlider: CGFloat = 40

    private static let slider = SlideToConfirm.Words(
        label: "slide to connect", working: "Connecting", done: "Connected", name: "Connect Gmail",
        spokenDone: "Connected, sample only")

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                words
                    .padding(.horizontal, Self.sides)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .bottom)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .top) {
            SmallButton("Sign out", action: signOut)
                .padding(.horizontal, Self.sides)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                startAgain
                SlideToConfirm(
                    words: Self.slider, knob: .gmailLogo, phase: phase, grabbed: { problem = nil }, action: start
                )
                .frame(maxWidth: 375)
                note
            }
            .padding(.horizontal, Self.sides)
        }
        // It stops if the owner signs out meanwhile.
        .task(id: attempt) { await connect() }
    }

    private var words: some View {
        VStack(spacing: 6) {
            Text("Connect Gmail")
                .font(Typeface.bold.font(34, relativeTo: .largeTitle))
                .foregroundStyle(Color(.ink))
                .accessibilityAddTraits(.isHeader)
            Text("kaasu finds what you spent in your bank's emails.")
                .font(Typeface.regular.font(19))
                .foregroundStyle(Color(.inkSoft))
        }
        .multilineTextAlignment(.center)
    }

    /// Its room is kept while it is away.
    private var startAgain: some View {
        SmallButton("Start again") { phase = .ready }
            .opacity(phase == .done ? 1 : 0)
            .disabled(phase != .done)
            .accessibilityHidden(phase != .done)
            .animation(.easeOut(duration: 0.25), value: phase)
            .padding(.vertical, 12)
    }

    private var note: some View {
        ZStack(alignment: .top) {
            Text(problem ?? "Sample only. No mail is read.")
                .font(Typeface.regular.font(13, relativeTo: .footnote))
                .foregroundStyle(Color(problem == nil ? .inkSoft : .ink))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .padding(.top, 8)
                .id(problem)
                .transition(.opacity)
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.underSlider, alignment: .top)
        .animation(.easeOut(duration: 0.25), value: problem)
    }

    private func start() {
        problem = nil
        phase = .working
        attempt += 1
    }

    private func connect() async {
        guard attempt > 0 else { return }
        let outcome = await connector.connect()
        guard !Task.isCancelled else { return }
        problem = outcome.problem
        phase = outcome.problem == nil ? .done : .ready
        if let problem { AccessibilityNotification.Announcement(problem).post() }
    }
}

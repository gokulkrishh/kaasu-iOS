import SwiftUI

/// The photo becomes the card (`CardMaking`), then the card is the owner's to check: a tap on anything it says changes
/// it. The artwork is the bank's own, from the owner's picture.
struct MakingPage: View {
    let front: CardSide
    let back: CardSide?
    let again: () -> Void
    let finish: (FinishedCard) -> Void

    @State private var read: CardMaker.Read?
    @State private var made: MadeCard?
    @State private var photo: CGImage?
    @State private var artwork: CGImage?
    /// When the reading began, and when the making does.
    @State private var began = Date.now
    @State private var making: Date?
    @State private var isDone = false
    /// Something private could still be read on the picture, so there is no card.
    @State private var hasFailed = false
    @State private var draft = CardDraft()
    @State private var editing: Field?
    @State private var typed = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    nonisolated enum Field: Sendable { case bank, name, kind, network, lastFour }

    var body: some View {
        if hasFailed { failure } else { page }
    }

    private var page: some View {
        GeometryReader { proxy in
            let width = min(WalletPose.card.width, proxy.size.width - 48)
            let size = CGSize(width: width, height: width * WalletPose.card.height / WalletPose.card.width)
            ScrollView {
                VStack(spacing: 0) {
                    TimelineView(.animation(paused: isDone)) { context in
                        card(size, at: context.date)
                    }
                    caption.padding(.top, 34)
                }
                .padding(.top, max(76, proxy.size.height * 0.16))
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom) { keep }
        .sensoryFeedback(.success, trigger: isDone) { _, isDone in isDone }
        .alert(title, isPresented: isTyping, presenting: editing) { field in
            TextField(field == .lastFour ? "4 digits" : "Name", text: $typed)
                .keyboardType(field == .lastFour ? .numberPad : .default)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
            Button("Cancel", role: .cancel) {}
            Button("Done") { set(field) }
        }
        .task { await make() }
    }

    // MARK: The work

    private func make() async {
        photo = front.face.image
        began = .now
        let read = await CardMaker.read(front: front, back: back)
        guard !Task.isCancelled else { return }
        // Taken upside down, it is turned the right way up here, before the line has gone far.
        if read.front.face != front.face { withAnimation(.smooth(duration: 0.4)) { photo = read.front.face.image } }
        let hint = await CardModel.hint(front: read.front.large, words: read.frontLines, back: read.backLines)
        guard !Task.isCancelled else { return }
        let made = await CardMaker.make(read, hint: hint)
        guard !Task.isCancelled else { return }
        guard let made else {
            photo = nil
            withAnimation(.easeOut(duration: 0.3)) { hasFailed = true }
            return
        }
        self.made = made
        draft = made.draft
        artwork = made.artwork.image
        if !reduceMotion {
            // The line finishes its way back first, so the making starts from the left.
            let time = Date.now.timeIntervalSince(began)
            let start = began.addingTimeInterval(CardMaking.readingEnds(after: time))
            try? await Task.sleep(for: .seconds(start.timeIntervalSinceNow))
            guard !Task.isCancelled else { return }
            making = start
            try? await Task.sleep(for: .seconds(CardMaking.length))
            guard !Task.isCancelled else { return }
        }
        withAnimation(.easeOut(duration: 0.35)) { isDone = true }
        // The photo has the number on it, and is no longer needed.
        photo = nil
    }

    private var failure: some View {
        VStack(spacing: 20) {
            Text("The number or name couldn't be fully removed from the picture, so it wasn't kept.")
                .font(Typeface.regular.font(19))
                .foregroundStyle(Color(.ink))
                .multilineTextAlignment(.center)
            SmallButton("Scan again", action: again)
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: The card

    /// The card with its words under it, `time` being the clock. Every part's place is a function of it.
    private func card(_ size: CGSize, at date: Date) -> some View {
        let since = isDone ? CardMaking.length : (making.map { date.timeIntervalSince($0) } ?? -1)
        let clock = date.timeIntervalSince(began)
        let radius = 13 * size.width / WalletPose.card.width
        return ZStack(alignment: .topLeading) {
            face(size, since: since, clock: clock)
                .frame(width: size.width, height: size.height)
                .clipShape(.rect(cornerRadius: radius))
                .overlay {
                    RoundedRectangle(cornerRadius: radius)
                        .trim(from: 0, to: since < 0 ? 0 : CardMaking.edged(at: since))
                        .stroke(.white.opacity(0.3), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.5), radius: 14, y: 10)
            if let made {
                if isDone {
                    // The digits on the card, where a tap changes them.
                    let place = made.plan.number
                    Button {
                        edit(.lastFour)
                    } label: {
                        Color.clear.contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .frame(width: place.width * size.width, height: max(44, place.height * size.height))
                    .offset(
                        x: place.minX * size.width,
                        y: place.midY * size.height - max(44, place.height * size.height) / 2
                    )
                    .accessibilityLabel("Last four digits, \(draft.lastFour ?? "missing")")
                    .accessibilityHint("Changes them")
                }
                ForEach(Self.words, id: \.self) { field in
                    word(field, made: made, size: size, since: since)
                }
            }
        }
        .frame(width: size.width, height: size.height + Self.underCard, alignment: .topLeading)
    }

    @ViewBuilder private func face(_ size: CGSize, since: Double, clock: Double) -> some View {
        if isDone || reduceMotion && artwork != nil {
            if let made, let artwork {
                CardArtwork(artwork: artwork, plan: made.plan, ink: ink(made), draft: draft, size: size, pressed: 1)
            }
        } else if let photo {
            let pressed = since < 0 ? 0 : CardMaking.pressed(at: since)
            Image(decorative: photo, scale: 3)
                .resizable()
                .frame(width: size.width, height: size.height)
                .layerEffect(
                    ShaderLibrary.cardMaking(
                        .float2(size), .float(clock.truncatingRemainder(dividingBy: 600)),
                        .float(since < 0 ? CardMaking.reading(at: clock) : CardMaking.line(at: since)), .float(since),
                        .image(Image(decorative: artwork ?? photo, scale: 3))),
                    maxSampleOffset: CGSize(width: 24, height: 72), isEnabled: !reduceMotion
                )
                .overlay {
                    if let made, pressed > 0 {
                        CardWordsOnFace(plan: made.plan, ink: ink(made), draft: draft, size: size, pressed: pressed)
                    }
                }
        }
    }

    private func ink(_ made: MadeCard) -> CardInk { CardInk(made) }

    // MARK: The words under it

    private static let words: [Field] = [.bank, .name, .kind, .network]
    private static let underCard: CGFloat = 158

    /// A word rises off the card where the line of light finds it, and settles in its place under the card.
    private func word(_ field: Field, made: MadeCard, size: CGSize, since: Double) -> some View {
        let column = size.width / 2
        let index = Self.words.firstIndex(of: field) ?? 0
        let home = CGPoint(x: CGFloat(index % 2) * column, y: size.height + 32 + CGFloat(index / 2) * 66)
        let box = box(field, in: made.reading)
        // What wasn't read off the front comes up from the card's lower edge.
        let from =
            box.map { CGPoint(x: $0.minX * size.width, y: $0.midY * size.height - 32) }
            ?? CGPoint(x: home.x, y: size.height - 40)
        let start = Double(box?.midX ?? 0.5)
        let part: CGFloat =
            isDone || reduceMotion ? 1 : (since < 0 ? 0 : CardMaking.travelled(from: start, at: since))
        let lift = sin(part * .pi)
        return WordTile(
            name: name(field), value: value(field), isSettled: part >= 1, lift: lift,
            choices: choices(field), choose: { choose($0, for: field) }, edit: { edit(field) }
        )
        .frame(width: column - 8, alignment: .leading)
        .scaleEffect(1 + 0.12 * lift, anchor: .leading)
        .offset(x: from.x + (home.x - from.x) * part, y: from.y + (home.y - from.y) * part)
        .opacity(min(1, part * 6))
        .allowsHitTesting(isDone)
    }

    private func box(_ field: Field, in reading: CardReading) -> CGRect? {
        switch field {
        case .bank: reading.bankBox
        case .name: reading.nameBox
        case .kind: reading.kindBox
        case .network: reading.networkBox
        case .lastFour: reading.numberBox
        }
    }

    private func name(_ field: Field) -> String {
        switch field {
        case .bank: "Bank"
        case .name: "Card"
        case .kind: "Kind"
        case .network: "Network"
        case .lastFour: "Last four digits"
        }
    }

    private func value(_ field: Field) -> String? {
        switch field {
        case .bank: draft.bank
        case .name: draft.name
        case .kind: draft.kind?.rawValue
        case .network: draft.network?.rawValue
        case .lastFour: draft.lastFour
        }
    }

    // MARK: Changing it

    private func choices(_ field: Field) -> [String] {
        switch field {
        case .kind: CreditCard.Kind.allCases.map(\.rawValue)
        case .network: CreditCard.Network.allCases.map(\.rawValue)
        case .bank, .name, .lastFour: []
        }
    }

    private func choose(_ choice: String, for field: Field) {
        if field == .kind { draft.kind = CreditCard.Kind(rawValue: choice) }
        if field == .network { draft.network = CreditCard.Network(rawValue: choice) }
    }

    private func edit(_ field: Field) {
        typed = value(field) ?? ""
        editing = field
    }

    private func set(_ field: Field) {
        let text = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        switch field {
        case .bank: draft.bank = text.isEmpty ? nil : String(text.prefix(28))
        case .name: draft.name = text.isEmpty ? nil : String(text.prefix(28))
        case .lastFour:
            // The last four of whatever was typed, so a whole number typed by mistake isn't kept.
            let digits = text.filter { $0.isASCII && $0.isNumber }
            if digits.count >= 4 { draft.lastFour = String(digits.suffix(4)) }
        case .kind, .network: break
        }
        typed = ""
    }

    private var title: String {
        switch editing {
        case .bank: "Bank"
        case .name: "Card name"
        default: "Last four digits"
        }
    }

    private var isTyping: Binding<Bool> {
        Binding {
            editing != nil
        } set: { isShown in
            if !isShown { editing = nil }
        }
    }

    // MARK: Under it all

    private var caption: some View {
        Text(
            isDone
                ? (draft.isComplete ? "Tap anything to change it." : "Add what's missing.")
                : making == nil ? "Reading the card" : "Making your card"
        )
        .font(Typeface.regular.font(17))
        .foregroundStyle(Color(.inkSoft))
        .contentTransition(reduceMotion ? .opacity : .numericText())
        .animation(.smooth(duration: 0.35), value: isDone)
        .animation(.smooth(duration: 0.35), value: making)
    }

    private var keep: some View {
        VStack(spacing: 18) {
            Label("The number, name and dates are wiped. If you still see one, scan again.", systemImage: "lock")
                .font(Typeface.regular.font(14))
                .foregroundStyle(Color(.inkSoft))
                .multilineTextAlignment(.center)
            Button(action: add) {
                Text("Add to wallet")
                    .font(Typeface.semibold.font(17, relativeTo: .headline))
                    .frame(maxWidth: .infinity, minHeight: 38)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            .disabled(!draft.isComplete)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .opacity(isDone ? 1 : 0)
        .offset(y: isDone || reduceMotion ? 0 : 14)
        .allowsHitTesting(isDone)
        .accessibilityHidden(!isDone)
    }

    private func add() {
        guard let made, let artwork, let card = AddedCard(draft: draft, backTone: made.artwork.backTone) else { return }
        // Drawn once at three pixels a point, words and all, and kept as a picture from then on.
        let picture = ImageRenderer(
            content: CardArtwork(
                artwork: artwork, plan: made.plan, ink: ink(made), draft: draft, size: WalletPose.card, pressed: 1))
        picture.scale = 3
        picture.isOpaque = true
        guard let face = picture.uiImage else { return }
        finish(FinishedCard(card: card, face: face))
    }
}

/// White or near black for kaasu's own words, by what is under each.
private struct CardInk {
    let number: Color
    let kind: Color

    init(_ made: MadeCard) {
        func ink(_ place: CGRect) -> Color {
            made.artwork.wantsDarkInk(in: place) ? Color(white: 0.09) : Color(white: 0.97)
        }
        number = ink(made.plan.number)
        kind = made.plan.kind.map(ink) ?? .white
    }
}

/// The finished face: the bank's artwork, with the last four digits and, where the card doesn't print it, its kind.
private struct CardArtwork: View {
    let artwork: CGImage
    let plan: FacePlan
    let ink: CardInk
    let draft: CardDraft
    let size: CGSize
    let pressed: Double

    var body: some View {
        Image(decorative: artwork, scale: 3)
            .resizable()
            .frame(width: size.width, height: size.height)
            .overlay { CardWordsOnFace(plan: plan, ink: ink, draft: draft, size: size, pressed: pressed) }
    }
}

/// Words pressed into the card: they come down onto it, and end with a hair of light under them.
private struct CardWordsOnFace: View {
    let plan: FacePlan
    let ink: CardInk
    let draft: CardDraft
    let size: CGSize
    let pressed: Double

    private var scale: CGFloat { size.width / WalletPose.card.width }

    var body: some View {
        ZStack(alignment: .topLeading) {
            word("•••• \(draft.lastFour ?? "")", .medium, 17, ink.number, in: plan.number, .leading, tracking: 1)
            if let kind = draft.kind, let place = plan.kind {
                word(kind.rawValue.uppercased(), .semibold, 11, ink.kind, in: place, .trailing, tracking: 1.4)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func word(
        _ text: String, _ face: Typeface, _ points: CGFloat, _ colour: Color, in place: CGRect, _ side: Alignment,
        tracking: CGFloat
    ) -> some View {
        Text(verbatim: text)
            .font(face.font(fixed: points * scale))
            .tracking(tracking * scale)
            .monospacedDigit()
            .lineLimit(1)
            .foregroundStyle(colour)
            .shadow(color: .black.opacity(0.35 * pressed), radius: 0.5, y: 0.6 * scale)
            .scaleEffect(1.35 - 0.35 * pressed)
            .blur(radius: 3 * (1 - pressed))
            .opacity(pressed)
            .frame(width: place.width * size.width, height: place.height * size.height, alignment: side)
            .offset(x: place.minX * size.width, y: place.minY * size.height)
    }
}

/// A word under the card, with what it is over it. Until it is in its place it is only the word, on a dark pill.
private struct WordTile: View {
    let name: String
    let value: String?
    let isSettled: Bool
    let lift: Double
    /// For a menu. Empty for a word that is typed.
    let choices: [String]
    let choose: (String) -> Void
    let edit: () -> Void

    var body: some View {
        Group {
            if choices.isEmpty {
                Button(action: edit) { label }
            } else {
                Menu {
                    ForEach(choices, id: \.self) { choice in Button(choice) { choose(choice) } }
                } label: {
                    label
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name), \(value ?? "missing")")
        .accessibilityHint("Changes it")
    }

    private var label: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: name)
                .font(Typeface.regular.font(14))
                .foregroundStyle(Color(.inkSoft))
                .opacity(isSettled ? 1 : 0)
                .animation(.easeOut(duration: 0.25), value: isSettled)
            Text(verbatim: value ?? "Add")
                .font(Typeface.semibold.font(19))
                .foregroundStyle(Color(value == nil ? .blueText : .ink))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .background {
                    Capsule().fill(.black.opacity(0.62)).padding(.horizontal, -10).padding(.vertical, -5).opacity(lift)
                }
        }
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(.rect)
    }
}

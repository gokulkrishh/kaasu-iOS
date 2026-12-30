import SwiftUI

/// The photo becomes the card (`CardMaking`), then the card is the owner's to check. The card is drawn from the photo,
/// in the style of kaasu's other cards, and a tap turns it over. What it is stands under it as a list, where a tap on a
/// row changes it (owner, 30 Dec 2026).
struct MakingPage: View {
    let front: CardSide
    let back: CardSide?
    let finish: (FinishedCard) -> Void

    @State private var made: MadeCard?
    /// What the pictures showed, for as long as the page is open: the card is drawn again when its bank is typed.
    @State private var read: CardMaker.Read?
    @State private var hint: CardHint?
    /// Goes up with each redraw, so only the last one counts.
    @State private var redraws = 0
    @State private var photo: CGImage?
    @State private var artwork: CGImage?
    /// When the reading began, and when the making does.
    @State private var began = Date.now
    @State private var making: Date?
    /// The photos are read, and the card is being made from them.
    @State private var isProcessing = false
    @State private var isDone = false
    @State private var isFlipped = false
    /// An iPhone SE has no room to spare. Drawn a little closer it all fits, without scrolling.
    @State private var isShort = false
    @State private var draft = CardDraft()
    @State private var editing: Field?
    @State private var typed = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    nonisolated enum Field: Sendable { case bank, name, kind, network, lastFour }

    /// The space on each side. The card, the list, the note and the button all keep to it.
    private static let margin: CGFloat = 24

    var body: some View {
        GeometryReader { proxy in
            let width = min(proxy.size.width - Self.margin * 2, 460)
            let size = CGSize(width: width, height: width * WalletPose.card.height / WalletPose.card.width)
            ScrollView {
                TimelineView(.animation(paused: isDone)) { context in
                    let since = isDone ? CardMaking.length : (making.map { context.date.timeIntervalSince($0) } ?? -1)
                    VStack(spacing: isShort ? 18 : 32) {
                        card(size, since: since, clock: context.date.timeIntervalSince(began))
                        rows(since: since, height: isShort ? 47 : 54)
                    }
                    .frame(width: width)
                }
                .padding(.top, isShort ? 60 : max(72, proxy.size.height * 0.1))
                .padding(.bottom, isShort ? 10 : 24)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom) { keep }
        .onGeometryChange(for: Bool.self) {
            $0.size.height < 700
        } action: {
            isShort = $0
        }
        .sensoryFeedback(.success, trigger: isDone) { _, isDone in isDone }
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.6), trigger: isFlipped)
        .alert(title, isPresented: isTyping, presenting: editing) { field in
            TextField(field == .lastFour ? "4 digits" : "Name", text: $typed)
                .keyboardType(field == .lastFour ? .numberPad : .default)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
            Button("Cancel", role: .cancel) {}
            Button("Done") { set(field) }
        }
        .task { await make() }
        .task(id: redraws) { await redraw() }
    }

    // MARK: The work

    private func make() async {
        photo = front.face.image
        began = .now
        let read = await CardMaker.read(front: front, back: back)
        guard !Task.isCancelled else { return }
        // Taken upside down, it is turned the right way up here, before the line has gone far.
        if read.front.face != front.face { withAnimation(.smooth(duration: 0.4)) { photo = read.front.face.image } }
        self.read = read
        isProcessing = true
        if let large = read.front.fine.image {
            hint = await CardModel.hint(front: large, words: read.frontLines, back: read.backLines)
        }
        guard !Task.isCancelled else { return }
        let made = await CardMaker.make(read, hint: hint)
        guard !Task.isCancelled else { return }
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

    /// A bank or a card that kaasu doesn't know can't be told from a person's name, so its words are left off the card.
    /// Once the owner has typed them, the card is drawn again with them.
    private func redraw() async {
        guard redraws > 0, isDone, let read else { return }
        let said = Set(
            PrintedLine(text: [draft.bank, draft.name].compactMap(\.self).joined(separator: " "), box: .zero).words)
        let again = await CardMaker.make(read, hint: hint, said: said)
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.35)) {
            made = again
            artwork = again.artwork.image
        }
    }

    // MARK: The card

    /// A tap turns it over, as on its own page later.
    private func card(_ size: CGSize, since: Double, clock: Double) -> some View {
        let radius = 13 * size.width / WalletPose.card.width
        return Button {
            isFlipped.toggle()
        } label: {
            TwoSides(turn: isFlipped ? 1 : 0, fades: reduceMotion) {
                face(size, since: since, clock: clock)
                    .frame(width: size.width, height: size.height)
                    .clipShape(.rect(cornerRadius: radius))
                    .overlay {
                        if !isDone {
                            RoundedRectangle(cornerRadius: radius)
                                .trim(from: 0, to: since < 0 ? 0 : CardMaking.edged(at: since))
                                .stroke(.white.opacity(CardArtwork.edge), lineWidth: 1)
                        }
                    }
            } back: {
                let tone = made?.backTone ?? .zero
                CardBack(
                    draft: draft, tone: Color(red: tone.x, green: tone.y, blue: tone.z), ink: .white, size: size,
                    radius: radius)
            }
            .contentShape(.rect(cornerRadius: radius))
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.5), radius: 14, y: 10)
        .animation(reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.5), value: isFlipped)
        .allowsHitTesting(isDone)
        .accessibilityLabel([draft.bank, draft.name].compactMap(\.self).joined(separator: " "))
        .accessibilityHint("Turns the card over")
        .accessibilityHidden(!isDone)
    }

    @ViewBuilder private func face(_ size: CGSize, since: Double, clock: Double) -> some View {
        if let made, let artwork, isDone || reduceMotion {
            CardArtwork(artwork: artwork, made: made, kind: draft.kind, size: size)
        } else if let photo {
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
                    if let made, since > 0 {
                        CardWordsOnFace(
                            made: made, kind: draft.kind, size: size, pressed: CardMaking.pressed(at: since))
                    }
                }
        }
    }

    // MARK: What it is

    /// All of them are there from the start, so nothing moves. A value comes in as the line of light finds it.
    private func rows(since: Double, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(Self.fields, id: \.self) { field in
                CardRow(
                    name: name(field), value: value(field), shown: shown(field, since: since), isAsked: isDone,
                    height: height,
                    choices: choices(field), choose: { choose($0, for: field) }, edit: { edit(field) })
                if field != Self.fields.last {
                    Color(.line).frame(height: 1).padding(.leading, CardRow.padding)
                }
            }
        }
        .background(Color(.card), in: .rect(cornerRadius: 26))
        .allowsHitTesting(isDone)
    }

    private static let fields: [Field] = [.bank, .name, .kind, .network, .lastFour]

    /// How much of a row's value is in sight, 0 to 1.
    private func shown(_ field: Field, since: Double) -> Double {
        if isDone || reduceMotion && made != nil { return 1 }
        guard let made, since >= 0 else { return 0 }
        return CardMaking.travelled(from: Double(box(field, in: made.reading)?.midX ?? 0.5), at: since)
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
        if field == .bank || field == .name { redraws += 1 }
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

    /// The button says how far the card is, and is always there: it can be used once the card has all it needs. The note
    /// is one line, under it (owner, 30 Dec 2026).
    private var keep: some View {
        VStack(spacing: AddCardFoot.spacing) {
            Button(action: add) {
                HStack(spacing: 10) {
                    // One spinner for all the work: it turns on as the words beside it change.
                    if !isDone {
                        ProgressView()
                            .controlSize(.small)
                            .tint(Self.inkOnColour)
                            .transition(.scale(scale: 0.4).combined(with: .opacity))
                            .accessibilityHidden(true)
                    }
                    RollingWords(words: words)
                        .font(Typeface.semibold.font(17, relativeTo: .headline))
                        .foregroundStyle(inkOnButton)
                }
                .frame(maxWidth: .infinity, minHeight: 38)
                .animation(.smooth(duration: 0.4), value: words)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            .tint(tint)
            // Grey only when something is missing. While it works it keeps its colour, and does nothing.
            .disabled(isDone && !draft.isComplete)
            .allowsHitTesting(isDone)
            .accessibilityRemoveTraits(isDone ? [] : .isButton)
            .animation(.smooth(duration: 0.5), value: isDone)
            .animation(.smooth(duration: 0.5), value: draft.isComplete)
            // Green comes slowly, as the card does.
            .animation(.easeInOut(duration: reduceMotion ? 0.3 : CardMaking.length * 0.8), value: making)
            AddCardNote("Photos are processed on device")
        }
        .frame(maxWidth: 460)
        .padding(.horizontal, Self.margin)
        .padding(.top, 8)
        .padding(.bottom, AddCardFoot.bottom)
        .frame(maxWidth: .infinity)
        // With large text the list scrolls, and goes out of sight under this.
        .background(alignment: .top) {
            VStack(spacing: 0) {
                LinearGradient(colors: [Color(.page).opacity(0), Color(.page)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 16)
                Color(.page)
            }
            .padding(.top, -16)
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    private var words: String { isDone ? "Add to wallet" : isProcessing ? "Processing" : "Reading card" }

    /// Yellow while it works, green as the finished card appears, and blue when it can be added. A card with something
    /// missing stays yellow until the end, as green would say that all is well.
    private var tint: Color {
        if isDone { return .accentColor }
        return Color(making != nil && draft.isComplete ? .gain : .busy)
    }

    private static let inkOnColour = Color(white: 0.08)

    /// Dark on yellow and green. The system's own on blue, and on grey.
    private var inkOnButton: AnyShapeStyle {
        isDone ? AnyShapeStyle(draft.isComplete ? Color.white : Color(.inkSoft)) : AnyShapeStyle(Self.inkOnColour)
    }

    private func add() {
        guard isDone, draft.isComplete else { return }
        guard let made, let artwork, let card = AddedCard(draft: draft, backTone: made.backTone) else { return }
        // Drawn once at three pixels a point, words and all, and kept as a picture from then on.
        let picture = ImageRenderer(
            content: CardArtwork(artwork: artwork, made: made, kind: draft.kind, size: WalletPose.card))
        picture.scale = 3
        picture.isOpaque = true
        guard let face = picture.uiImage else { return }
        finish(FinishedCard(card: card, face: face))
    }
}

/// The finished face, with the thin edge of light that kaasu's other cards have.
private struct CardArtwork: View {
    /// How strong the edge is.
    static let edge = 0.26

    let artwork: CGImage
    let made: MadeCard
    let kind: CreditCard.Kind?
    let size: CGSize

    var body: some View {
        Image(decorative: artwork, scale: 3)
            .resizable()
            .frame(width: size.width, height: size.height)
            .overlay { CardWordsOnFace(made: made, kind: kind, size: size, pressed: 1) }
            .overlay {
                RoundedRectangle(cornerRadius: 13 * size.width / WalletPose.card.width)
                    .strokeBorder(.white.opacity(Self.edge), lineWidth: 1)
            }
    }
}

/// Words pressed into the card: CREDIT or DEBIT where the card doesn't print it, and any word of the bank's that couldn't
/// be cut out of the photo.
private struct CardWordsOnFace: View {
    let made: MadeCard
    let kind: CreditCard.Kind?
    let size: CGSize
    let pressed: Double

    private var scale: CGFloat { size.width / WalletPose.card.width }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let kind, let place = made.plan.kind {
                word(
                    kind.rawValue.uppercased(), 11 * scale, in: place, place.midX > 0.5 ? .trailing : .leading,
                    tracking: 1.4)
            }
            ForEach(made.typeset, id: \.text) { line in
                // The letters of a line fill about four fifths of the box Vision gives it.
                word(line.text, line.box.height * size.height * 1.1, in: line.box, .leading, tracking: 0.3)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func word(_ text: String, _ points: CGFloat, in place: CGRect, _ side: Alignment, tracking: CGFloat)
        -> some View
    {
        Text(verbatim: text)
            .font(Typeface.semibold.font(fixed: points))
            .tracking(tracking * scale)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(made.artwork.wantsDarkInk(in: place) ? Color(white: 0.09) : Color(white: 0.97))
            .scaleEffect(1.35 - 0.35 * pressed)
            .blur(radius: 3 * (1 - pressed))
            .opacity(pressed)
            .frame(width: place.width * size.width, height: place.height * size.height, alignment: side)
            .offset(x: place.minX * size.width, y: place.minY * size.height)
    }
}

/// One thing the card is: its name on the left, what it is on the right, and Apple's sign that it can be changed. What
/// is missing says "Add", in blue.
private struct CardRow: View {
    static let padding: CGFloat = 18

    let name: String
    let value: String?
    /// How much of the value is in sight, 0 to 1.
    let shown: Double
    /// Whether a missing value is asked for yet.
    let isAsked: Bool
    let height: CGFloat
    /// For a menu. Empty for a value that is typed.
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
        // At the largest text sizes the value goes under the name.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                title
                Spacer(minLength: 0)
                answer
            }
            VStack(alignment: .leading, spacing: 4) {
                title
                answer
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(Typeface.regular.font(17))
        .padding(.horizontal, Self.padding)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: height)
        .contentShape(.rect)
    }

    private var title: some View {
        Text(verbatim: name).foregroundStyle(Color(.ink)).lineLimit(1)
    }

    private var answer: some View {
        HStack(spacing: 7) {
            if let value {
                Text(verbatim: value).monospacedDigit().foregroundStyle(Color(.inkSoft)).lineLimit(1)
                Image(systemName: choices.isEmpty ? "chevron.right" : "chevron.up.chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(.inkSoft).opacity(0.7))
            } else {
                Text("Add").foregroundStyle(Color(.blueText)).opacity(isAsked ? 1 : 0)
            }
        }
        .opacity(shown)
        .offset(y: 8 * (1 - shown))
        .blur(radius: 4 * (1 - shown))
    }
}

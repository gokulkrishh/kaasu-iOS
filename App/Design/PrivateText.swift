import SwiftUI

extension EnvironmentValues {
    /// Amounts are hidden unless something says otherwise.
    @Entry var amountsHidden = true
}

/// An amount, or any text with one in it. While amounts are hidden, a text that is one amount keeps its space, with four
/// stars as large as its figures drawn there, so nothing around it moves (owner, 30 Dec 2026). In a longer text, asterisks
/// stand in for the numbers (`HiddenText`).
struct PrivateText: View {
    let text: String
    /// What VoiceOver says instead, where the text has a sign in it.
    let spoken: String?
    /// The font of a "≈" in front, which is then smaller and softer than the amount. Nil draws it as the rest.
    let signFont: Font?
    /// How far that "≈" is lifted, to stand at the middle of large figures.
    let signRise: CGFloat
    /// Where the stars stand in the amount's space.
    let stars: HiddenStars.Place

    @Environment(\.amountsHidden) private var isHidden

    init(
        _ text: String, spoken: String? = nil, signFont: Font? = nil, signRise: CGFloat = 0,
        stars: HiddenStars.Place = .trailing
    ) {
        self.text = text
        self.spoken = spoken
        self.signFont = signFont
        self.signRise = signRise
        self.stars = stars
    }

    var body: some View {
        figures
            .accessibilityLabel(isHidden ? "Hidden" : spoken ?? text.replacingOccurrences(of: "≈ ", with: "about "))
    }

    @ViewBuilder private var figures: some View {
        if HiddenText.isOneAmount(text) {
            Starred(isHidden: isHidden, place: stars) { words(text).monospacedDigit() }
                .accessibilityElement()
                .accessibilityAddTraits(.isStaticText)
        } else {
            words(isHidden ? HiddenText.mask(text) : text).monospacedDigit()
        }
    }

    /// Verbatim, or asterisks could be read as Markdown.
    private func words(_ shown: String) -> Text {
        let sign = "≈ "
        guard let signFont, shown.hasPrefix(sign) else { return Text(verbatim: shown) }
        let small = Text(verbatim: sign).font(signFont).baselineOffset(signRise).foregroundStyle(Color(.inkSoft))
        return Text("\(small)\(Text(verbatim: String(shown.dropFirst(sign.count))))")
    }
}

/// An amount with its stars over it, one of the two in sight. The amount is laid out either way, and it alone sets the size.
private struct Starred<Amount: View>: View {
    let isHidden: Bool
    let place: HiddenStars.Place
    @ViewBuilder let amount: Amount

    @Environment(\.font) private var font
    @Environment(\.fontResolutionContext) private var context

    var body: some View {
        let star = Star((font ?? .body).monospacedDigit().resolve(in: context).ctFont)
        StarsOverAmount(stars: star.stars, place: place) {
            amount.opacity(isHidden ? 0 : 1)
            StarRow(star: star).opacity(isHidden ? 1 : 0)
        }
    }
}

/// The font's own asterisk, and the measures of its figures.
nonisolated private struct Star: Sendable {
    let stars: HiddenStars
    /// Its ink's box is `ink`, with y upwards.
    let path: Path
    let ink: CGRect

    init(_ font: CTFont) {
        var glyph = CGGlyph()
        var letter = Array("*".utf16)
        CTFontGetGlyphsForCharacters(font, &letter, &glyph, 1)
        let outline = CTFontCreatePathForGlyph(font, glyph, nil)
        path = outline.map { Path($0) } ?? Path()
        ink = outline?.boundingBoxOfPath ?? .zero
        // As a line of text, so it is the figure that is as wide as every other.
        let zero = CTLineCreateWithAttributedString(
            NSAttributedString(string: "0", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]))
        let cell = CTLineGetTypographicBounds(zero, nil, nil, nil)
        let figure = CTLineGetBoundsWithOptions(zero, .useGlyphPathBounds)
        stars = HiddenStars(
            capHeight: CTFontGetCapHeight(font), inkWidth: ink.width, inkHeight: ink.height, cell: cell,
            before: figure.minX, after: cell - figure.maxX)
    }
}

/// Four of them in a row, from the first one's ink to the last one's, in the colour of the amount.
nonisolated private struct StarRow: Shape {
    let star: Star

    func path(in rect: CGRect) -> Path {
        guard star.ink.height > 0, star.stars.span > 0 else { return Path() }
        let size = rect.height / star.ink.height
        let cell = star.stars.cell * rect.width / star.stars.span
        var row = Path()
        for index in 0..<HiddenStars.count {
            row.addPath(
                star.path,
                transform: CGAffineTransform(
                    a: size, b: 0, c: 0, d: -size,
                    tx: rect.minX + cell * CGFloat(index) - star.ink.minX * size,
                    ty: rect.maxY + star.ink.minY * size))
        }
        return row
    }
}

/// The first view is the amount, and all the layout knows of. The second is its stars, which may reach outside it.
nonisolated private struct StarsOverAmount: Layout {
    let stars: HiddenStars
    let place: HiddenStars.Place

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews[0].sizeThatFits(proposal)
    }

    func spacing(subviews: Subviews, cache: inout ()) -> ViewSpacing { subviews[0].spacing }

    func explicitAlignment(
        of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews,
        cache: inout ()
    ) -> CGFloat? {
        bounds.minY + subviews[0].dimensions(in: ProposedViewSize(bounds.size))[guide]
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let fits = ProposedViewSize(bounds.size)
        subviews[0].place(at: bounds.origin, proposal: fits)
        let amount = subviews[0].dimensions(in: fits)
        let whole = subviews[0].sizeThatFits(.unspecified).height
        // Below 1 where the amount was made smaller to fit its space. A line's height is rounded, so not for a hair.
        let ratio = whole > 0 ? amount.height / whole : 1
        let scale = ratio < 0.98 ? ratio : 1
        subviews[1].place(
            at: CGPoint(
                x: bounds.minX + stars.start(in: bounds.width, place: place, scale: scale),
                y: bounds.minY + amount[.firstTextBaseline] - (stars.rise + stars.height) * scale),
            proposal: ProposedViewSize(width: stars.span * scale, height: stars.height * scale))
    }
}

import SwiftUI

/// Slide the knob to the end to start something, as the iPhone's lock screen once had it and its power-off screen still
/// does (owner, 29 Dec 2026). It starts nothing by itself: past 85% of the way it calls `action`, and whoever shows it
/// moves `phase` on. Set back to `.ready`, the knob goes back. VoiceOver gets a plain button.
///
/// It has the size and the look of iOS 26's "slide to power off" (owner, 30 Dec 2026: "follow slide to power off latest
/// ios style", "same size as in image"): a soft grey track 336 points by 84, a knob of clear glass 74 points across, and
/// grey words that a band of light crosses. It keeps one size at every text size, as Apple's does.
///
/// The knob leaves blue behind it as it goes, and slid to the end the track draws in from both ends to a blue circle
/// in the middle (owner, 30 Dec 2026: "On sliding to rigth, it should shirk to middle with tick", with a film of a
/// slider that does). The circle holds a spinner while `phase` is `.working`, and a tick that draws itself once it is
/// `.done`: never a tick for work that isn't done. Back at `.ready`, the circle opens into the track again. The knob is
/// inside the track all the way: it goes to the middle as the track closes, fading, and comes back to the start with
/// the opening end.
///
/// A debug build takes two launch arguments, to compare knobs in the Simulator: `-knobTint` and a number from 0 to 1
/// darkens its glass, and `-knobSwells` gives it the glass's own answer to a finger in place of ours.
struct SlideToConfirm: View {
    enum Phase { case ready, working, done }

    struct Words {
        /// On the track.
        let label: String
        /// What VoiceOver calls the button, and what it says while the work goes on and at the end. Nothing is
        /// written on the screen for those two: the track is a circle by then, with a spinner and then a tick.
        let name: String
        let working: String
        let spokenDone: String
    }

    let words: Words
    /// Shown on the knob in its own colours. A square picture, with the clear space a logo needs already in it.
    let knob: ImageResource
    let phase: Phase
    /// Kept up to date with how far the knob is, 0 at rest and 1 at the end, for a page that moves with it. It follows
    /// the finger, and when the knob goes by itself it changes inside the knob's own animation.
    var slid: Binding<Double>?
    let grabbed: () -> Void
    let action: () -> Void

    @State private var progress = 0.0
    @State private var knobOpacity = 1.0
    /// Slid to the end, with the work started: the track is a circle in the middle.
    @State private var isShut = false
    /// With Reduce Motion the slider fades out as it is and comes back as it will be.
    @State private var isDim = false
    /// What it will be then: shut or open, as last asked.
    @State private var shutNext = false
    @State private var landings = 0
    @State private var confirms = 0
    @GestureState private var isHeld = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var direction

    /// Measured on the owner's picture of the power-off slider, on an iPhone 402 points wide.
    private static let width: CGFloat = 336
    private static let height: CGFloat = 84
    private static let edge: CGFloat = 5
    private static let knobSize = height - edge * 2
    /// The picture on the knob, with its own clear space. Apple's power symbol is 30 points of its 74.
    private static let pictureSize: CGFloat = 40
    /// How far outside the knob a finger still takes hold of it.
    private static let reach: CGFloat = 8
    /// How much the knob grows under a finger. It stays inside the track.
    private static let held: CGFloat = 1.06
    /// The tick in the circle: about half as wide as the circle, with a thin stroke, as on the owner's picture.
    private static let tickSize: CGFloat = 34
    /// The app's own blue, as on its other buttons that are filled.
    private static let blue = Color.accentColor
    /// What the knob leaves behind it: faint where it set off and strongest at the knob.
    private static let trail = LinearGradient(
        colors: [blue.opacity(0.18), blue.opacity(0.75)], startPoint: .leading, endPoint: .trailing)

    var body: some View {
        GeometryReader { proxy in
            let room = proxy.size.width - Self.knobSize - Self.edge * 2
            ZStack(alignment: .leading) {
                track(width: proxy.size.width, room: room)
                picture
                    .opacity(isShut ? 0 : knobOpacity)
                    // It goes once it has landed at the end, as the track starts to close. This animation is for
                    // more than the fade: see `knobGoes`.
                    .animation(knobGoes, value: isShut)
                    .scaleEffect(isHeld && !reduceMotion && !KnobGlass.swells ? Self.held : 1)
                    .animation(.spring(duration: 0.3, bounce: 0.3), value: isHeld)
                    .padding(Self.reach)
                    .contentShape(.circle)
                    .gesture(slide(room: room), isEnabled: phase == .ready)
                    .padding(-Self.reach)
                    .padding(.leading, Self.edge + progress * room)
                    // Shut, the knob is in the middle, where the circle forms round it, so it is never left
                    // outside the track. Like the padding, the offset is towards the leading side wherever the
                    // page reads from. What times this move is `knobGoes`.
                    .offset(x: isShut ? -CGFloat(SlideClose.carries(room: room)) : 0)
                mark
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: Self.height)
        .frame(maxWidth: Self.width)
        .opacity(isDim ? 0 : 1)
        .onChange(of: isHeld) { _, held in
            // Also when the system takes the touch away, which ends no gesture.
            if held { grabbed() } else if phase == .ready, confirms == 0 { goBack() }
        }
        .onChange(of: phase) { _, phase in
            switch phase {
            case .ready:
                confirms = 0
                if isShut, !reduceMotion {
                    comeBack()
                } else {
                    shut(false)
                    goBack()
                }
            case .working:
                shut(true)
                AccessibilityNotification.Announcement(words.working).post()
            case .done:
                shut(true)
                AccessibilityNotification.Announcement(words.spokenDone).post()
            }
        }
        .sensoryFeedback(.impact(flexibility: .soft), trigger: isHeld) { _, held in held }
        .sensoryFeedback(trigger: SlideProgress.tick(at: progress)) { _, _ in
            // Only under a finger: not as the knob goes by itself.
            guard isHeld, confirms == 0 else { return nil }
            return .impact(weight: .light, intensity: SlideProgress.tickStrength(at: progress))
        }
        // Firmer than the ticks, as letting go counts from here.
        .sensoryFeedback(.impact(weight: .medium), trigger: isFarEnough) { _, isFar in isFar }
        .sensoryFeedback(.impact(flexibility: .soft), trigger: landings)
        .sensoryFeedback(.impact(flexibility: .rigid), trigger: confirms) { _, count in count > 0 }
        .sensoryFeedback(.success, trigger: phase) { _, phase in phase == .done }
        .accessibilityElement()
        .accessibilityLabel(words.name)
        .accessibilityValue(spokenState)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { confirm() }
    }

    /// Only a finger is told it has gone far enough: a confirm has its own haptic.
    private var isFarEnough: Bool { isHeld && SlideProgress.isEnough(progress) }

    private var spokenState: String {
        switch phase {
        case .ready: ""
        case .working: words.working
        case .done: words.spokenDone
        }
    }

    /// Clear glass with a light rim, as the power-off slider's knob. Under the glass is the page's own colour and not
    /// the track's, so the knob is a little darker than the track: glass lightens what is under it. The picture lies
    /// over the glass in its own colours, and nothing washes over it. The glass's own answer to a finger did: it
    /// turned the knob milky grey, logo and all, and swelled it past the track. So the knob only grows a little.
    private var picture: some View {
        Image(knob)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: Self.pictureSize, height: Self.pictureSize)
            .frame(width: Self.knobSize, height: Self.knobSize)
            .background {
                Color.clear
                    .glassEffect(KnobGlass.glass, in: .circle)
                    .background(Color(.page), in: .circle)
            }
    }

    /// The track: a quiet fill, the blue the knob leaves behind it, and the words. Only the knob is glass, so no glass
    /// lies on glass. Slid to the end it is blue all over, and draws in from both ends to a circle in the middle.
    private func track(width: CGFloat, room: CGFloat) -> some View {
        ZStack(alignment: .leading) {
            Rectangle().fill(.fill.tertiary)
            Capsule()
                .fill(Self.trail)
                .frame(width: CGFloat(SlideProgress.trail(at: progress, room: room, height: Self.height)))
                .opacity(SlideProgress.trailOpacity(at: progress))
            Rectangle()
                .fill(Self.blue)
                .opacity(isShut ? 1 : 0)
            label
        }
        .mask { Capsule().frame(width: isShut ? Self.height : width) }
    }

    /// The words that say what to do sit beside the knob, where "slide to power off" has its own: on the owner's
    /// picture their middle is 31 points past the track's. They have faded out a third of the way along, long before
    /// the track closes. Nothing is written while the work goes on or once it is done (owner, 30 Dec 2026): the circle
    /// has a spinner and then a tick, and VoiceOver is told in words.
    private var label: some View {
        ShimmeringText(text: words.label, isMoving: !reduceMotion && phase == .ready)
            .opacity(phase == .ready ? SlideProgress.labelOpacity(at: progress) : 0)
            .padding(.leading, Self.edge + Self.knobSize + 7)
            .padding(.trailing, 24)
            .font(Typeface.regular.font(20))
            .lineLimit(1)
            .minimumScaleFactor(0.3)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// In the circle: the system's spinner while the work goes on, then a tick, drawn from its short stroke to its
    /// long one as the spinner goes. The tick is only ever there for work that is done.
    private var mark: some View {
        ZStack {
            ProgressView()
                .controlSize(.large)
                .tint(Color.white)
                .opacity(phase == .working ? 1 : 0)
                .animation(spinnerGoes, value: phase)
            Image(systemName: "checkmark")
                .font(.system(size: Self.tickSize, weight: .medium))
                .foregroundStyle(Color.white)
                .mask(alignment: .leading) {
                    Rectangle()
                        .scaleEffect(x: phase == .done ? 1 : 0, anchor: .leading)
                        .animation(tickDraws, value: phase)
                }
                // Drawn the same way round wherever the page reads from.
                .environment(\.layoutDirection, .leftToRight)
        }
        .opacity(isShut ? 1 : 0)
        .animation(markComes, value: isShut)
        .frame(maxWidth: .infinity)
        .allowsHitTesting(false)
    }

    /// What the knob goes by when the track shuts or opens: its fade, and its move to the middle and back as well.
    /// SwiftUI moves a view where it is drawn, with the animation that reaches it there, whichever modifier outside
    /// it asked for the move. So an animation put on the knob for its fade also times its padding and its offset
    /// whenever `isShut` changes in the same change.
    ///
    /// Shutting, it fades once it has landed, and is on its way to the middle meanwhile, at the closing end's pace
    /// or ahead of it: inside the track either way. Opening, it has the track's own animation, so it stays inside
    /// the opening end all the way to the start. On the quick one it has for shutting it would be back in 0.15
    /// seconds while the track took 0.4, and stand outside that end until the track caught up.
    private var knobGoes: Animation? {
        guard !reduceMotion else { return nil }
        guard isShut else { return opens }
        return Animation.easeOut(duration: SlideClose.knobFades).delay(SlideClose.waits)
    }

    /// How the track opens again if the work fails, and how the knob comes back with it.
    private var opens: Animation { .smooth(duration: SlideClose.takes) }

    /// The spinner comes in as the circle forms. If the track opens again it goes as fast as it does before a tick, so
    /// it has gone as the knob comes out of the circle.
    private var markComes: Animation? {
        guard !reduceMotion else { return nil }
        guard isShut else { return Animation.easeOut(duration: SlideClose.spinnerGoes) }
        return Animation.easeOut(duration: 0.2).delay(SlideClose.waits + SlideClose.markAfter)
    }

    private var spinnerGoes: Animation? {
        reduceMotion ? nil : Animation.easeOut(duration: SlideClose.spinnerGoes)
    }

    /// As the spinner has gone. With Reduce Motion the tick is there at once.
    private var tickDraws: Animation? {
        guard !reduceMotion else { return nil }
        return Animation.easeOut(duration: SlideClose.tickDraws).delay(SlideClose.spinnerGoes)
    }

    private func slide(room: CGFloat) -> some Gesture {
        // Measured on the screen, as the knob moves with the finger.
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($isHeld) { _, held, _ in held = true }
            .onChanged { set(value($0, room)) }
            .onEnded { if SlideProgress.isEnough(value($0, room)) { confirm() } }
    }

    private func value(_ drag: DragGesture.Value, _ room: CGFloat) -> Double {
        let moved = direction == .rightToLeft ? -drag.translation.width : drag.translation.width
        return SlideProgress.progress(moved: moved, room: room)
    }

    private func confirm() {
        guard phase == .ready, confirms == 0 else { return }
        confirms = 1
        move(to: 1)
        action()
    }

    /// The track closes to a circle once the knob has landed at the end, and opens again if the work fails. With
    /// Reduce Motion the slider fades out as it is and in as it will be.
    private func shut(_ shuts: Bool) {
        guard reduceMotion else {
            guard shuts != isShut else { return }
            let closes = Animation.smooth(duration: SlideClose.takes).delay(shuts ? SlideClose.waits : 0)
            withAnimation(closes) { isShut = shuts }
            return
        }
        shutNext = shuts
        // Asked again while it fades out, by work that failed at once: it comes back as last asked, and not shut
        // with the knob at rest.
        guard !isDim, shuts != isShut else { return }
        withAnimation(.easeOut(duration: 0.15)) {
            isDim = true
        } completion: {
            isShut = shutNext
            withAnimation(.easeOut(duration: 0.2)) { isDim = false }
        }
    }

    /// The work failed: the circle opens into the track again, and the knob goes back to the start with the track's
    /// leading end. One animation moves both, and the knob's own is the same one then (`knobGoes`), which keeps the
    /// knob inside that end all the way. On its own spring it came in at the far end, outside the circle, and then
    /// ran ahead of the opening track.
    private func comeBack() {
        withAnimation(opens, completionCriteria: .logicallyComplete) {
            isShut = false
            set(0)
        } completion: {
            if !isHeld { landings += 1 }
        }
    }

    private func goBack() {
        guard progress > 0 else { return }
        // A knob that was only touched has nowhere to land from.
        let isFelt = progress > 0.02
        move(to: 0) { if isFelt, !isHeld { landings += 1 } }
    }

    /// With Reduce Motion it fades out where it is and in where it goes.
    private func move(to end: Double, then landed: @escaping () -> Void = {}) {
        guard reduceMotion else {
            let spring = SlideProgress.knobSpring
            withAnimation(
                .spring(duration: spring.duration, bounce: spring.bounce), completionCriteria: .logicallyComplete
            ) {
                set(end)
            } completion: {
                landed()
            }
            return
        }
        withAnimation(.easeOut(duration: 0.15)) {
            knobOpacity = 0
        } completion: {
            set(end)
            withAnimation(.easeOut(duration: 0.2)) {
                knobOpacity = 1
            } completion: {
                landed()
            }
        }
    }

    /// The knob's place, and the page's copy of it in the same change, so both move as one.
    private func set(_ value: Double) {
        progress = value
        slid?.wrappedValue = value
    }
}

/// The knob's glass. Plain clear glass, unless a debug build is launched to try another (`SlideToConfirm`).
private enum KnobGlass {
    static let tint = number(after: "-knobTint") ?? 0
    static let swells = has("-knobSwells")

    static var glass: Glass {
        let glass: Glass = tint > 0 ? .clear.tint(.black.opacity(tint)) : .clear
        return swells ? glass.interactive() : glass
    }

    private static func number(after argument: String) -> Double? {
        #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            guard let flag = arguments.firstIndex(of: argument), arguments.indices.contains(flag + 1) else {
                return nil
            }
            return Double(arguments[flag + 1])
        #else
            return nil
        #endif
    }

    private static func has(_ argument: String) -> Bool {
        #if DEBUG
            ProcessInfo.processInfo.arguments.contains(argument)
        #else
            false
        #endif
    }
}

/// A line of grey words with a band of light crossing the letters from the leading side, as on the old lock screen and
/// on "slide to power off" (owner, 30 Dec 2026: "text should simmer"). The words are half as bright as the band, as
/// Apple's are, so the band is seen. With Reduce Motion they are plain grey and nothing crosses them.
private struct ShimmeringText: View {
    let text: String
    let isMoving: Bool
    @Environment(\.layoutDirection) private var direction

    private static let every = 2.5
    /// How bright the words are beside the band. Measured on the owner's picture: 140 of 250.
    private static let quiet = 0.55

    var body: some View {
        Text(text)
            .foregroundStyle(isMoving ? Color(.ink).opacity(Self.quiet) : Color(.inkSoft))
            .overlay {
                if isMoving {
                    TimelineView(.animation(minimumInterval: 1.0 / 60)) { context in
                        Text(text)
                            .foregroundStyle(Color(.ink))
                            .mask { highlight(at: context.date) }
                    }
                }
            }
    }

    /// Off the words at both ends, so it comes and goes unseen.
    private func highlight(at date: Date) -> some View {
        let part = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: Self.every) / Self.every
        let middle = -0.3 + 1.6 * (direction == .rightToLeft ? 1 - part : part)
        return LinearGradient(
            colors: [.clear, .black, .clear], startPoint: UnitPoint(x: middle - 0.25, y: 0.5),
            endPoint: UnitPoint(x: middle + 0.25, y: 0.5))
    }
}

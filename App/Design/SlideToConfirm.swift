import SwiftUI

/// Slide the knob to the end to start something, as the iPhone's lock screen once had it and its power-off screen still
/// does (owner, 29 Dec 2026). It starts nothing by itself: past 85% of the way it calls `action`, and whoever shows it
/// moves `phase` on. Set back to `.ready`, the knob goes back. VoiceOver gets a plain button.
///
/// It has the size and the look of iOS 26's "slide to power off" (owner, 30 Dec 2026: "follow slide to power off latest
/// ios style", "same size as in image"): a soft grey track 336 points by 84, a knob of clear glass 74 points across, and
/// grey words that a band of light crosses. It keeps one size at every text size, as Apple's does.
///
/// A debug build takes two launch arguments, to compare knobs in the Simulator: `-knobTint` and a number from 0 to 1
/// darkens its glass, and `-knobSwells` gives it the glass's own answer to a finger in place of ours.
struct SlideToConfirm: View {
    enum Phase { case ready, working, done }

    struct Words {
        /// On the track.
        let label: String
        let working: String
        let done: String
        /// What VoiceOver calls the button, and what it says at the end.
        let name: String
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

    var body: some View {
        GeometryReader { proxy in
            let room = proxy.size.width - Self.knobSize - Self.edge * 2
            ZStack(alignment: .leading) {
                label
                picture
                    .opacity(knobOpacity)
                    .scaleEffect(isHeld && !reduceMotion && !KnobGlass.swells ? Self.held : 1)
                    .animation(.spring(duration: 0.3, bounce: 0.3), value: isHeld)
                    .padding(Self.reach)
                    .contentShape(.circle)
                    .gesture(slide(room: room), isEnabled: phase == .ready)
                    .padding(-Self.reach)
                    .padding(.leading, Self.edge + progress * room)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: Self.height)
        // The track is a quiet fill and only the knob is glass, so no glass lies on glass.
        .background(.fill.tertiary, in: .capsule)
        .frame(maxWidth: Self.width)
        .onChange(of: isHeld) { _, held in
            // Also when the system takes the touch away, which ends no gesture.
            if held { grabbed() } else if phase == .ready, confirms == 0 { goBack() }
        }
        .onChange(of: phase) { _, phase in
            switch phase {
            case .ready:
                confirms = 0
                goBack()
            case .working: AccessibilityNotification.Announcement(words.working).post()
            case .done: AccessibilityNotification.Announcement(words.spokenDone).post()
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

    /// What is going on is said in the middle of the whole track, whichever end the knob is at (owner, 30 Dec 2026:
    /// "connecting etc in gmail page is not center aligned"). The words that say what to do sit beside the knob, where
    /// "slide to power off" has its own: on the owner's picture their middle is 31 points past the track's. They have
    /// faded out before the others come, so nothing is seen to shift.
    private var label: some View {
        ZStack {
            switch phase {
            case .ready:
                ShimmeringText(text: words.label, isMoving: !reduceMotion)
                    .opacity(SlideProgress.labelOpacity(at: progress))
                    .padding(.leading, Self.edge + Self.knobSize + 7)
                    .padding(.trailing, 24)
                    .transition(.opacity)
            case .working:
                HStack(spacing: 10) {
                    ProgressView().tint(Color(.inkSoft))
                    Text(words.working)
                }
                .padding(.horizontal, Self.height + 8)
                .transition(.opacity)
            case .done:
                HStack(spacing: 8) {
                    Image(systemName: "checkmark")
                    Text(words.done)
                }
                .foregroundStyle(Color(.ink))
                .padding(.horizontal, Self.height + 8)
                .transition(.opacity)
            }
        }
        .font(Typeface.regular.font(20))
        .foregroundStyle(Color(.inkSoft))
        .lineLimit(1)
        .minimumScaleFactor(0.3)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.25), value: phase)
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

    private func goBack() {
        guard progress > 0 else { return }
        // A knob that was only touched has nowhere to land from.
        let isFelt = progress > 0.02
        move(to: 0) { if isFelt, !isHeld { landings += 1 } }
    }

    /// With Reduce Motion it fades out where it is and in where it goes.
    private func move(to end: Double, then landed: @escaping () -> Void = {}) {
        guard reduceMotion else {
            withAnimation(.spring(duration: 0.35, bounce: 0.15), completionCriteria: .logicallyComplete) {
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

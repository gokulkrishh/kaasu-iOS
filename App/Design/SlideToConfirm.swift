import SwiftUI

/// Slide the knob to the end to start something, as the iPhone's lock screen once had it and its power-off screen still
/// does (owner, 29 Dec 2026). It starts nothing by itself: past 85% of the way it calls `action`, and whoever shows it
/// moves `phase` on. Set back to `.ready`, the knob goes back. VoiceOver gets a plain button.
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
    let grabbed: () -> Void
    let action: () -> Void

    @State private var progress = 0.0
    @State private var knobOpacity = 1.0
    @State private var landings = 0
    @State private var confirms = 0
    @GestureState private var isHeld = false
    @ScaledMetric(relativeTo: .largeTitle) private var scaledHeight: CGFloat = 64
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var direction

    private static let edge: CGFloat = 4
    /// How much of the knob the picture is across: 34 points of 56.
    private static let pictureShare: CGFloat = 34.0 / 56
    /// How far outside the knob a finger still takes hold of it.
    private static let reach: CGFloat = 8

    private var height: CGFloat { min(max(scaledHeight, 64), 88) }
    private var knobSize: CGFloat { height - Self.edge * 2 }

    var body: some View {
        GeometryReader { proxy in
            let room = proxy.size.width - knobSize - Self.edge * 2
            ZStack(alignment: .leading) {
                label
                picture
                    .opacity(knobOpacity)
                    .padding(Self.reach)
                    .contentShape(.circle)
                    .gesture(slide(room: room), isEnabled: phase == .ready)
                    .padding(-Self.reach)
                    .padding(.leading, Self.edge + progress * room)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: height)
        .glassEffect(.regular, in: .capsule)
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

    private var picture: some View {
        Circle()
            .fill(.white)
            .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
            .frame(width: knobSize, height: knobSize)
            .overlay {
                Image(knob)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: knobSize * Self.pictureShare)
            }
    }

    /// In the middle of the whole track, whichever end the knob is at, so the words don't shift as they change.
    private var label: some View {
        ZStack {
            switch phase {
            case .ready:
                ShimmeringText(text: words.label, isMoving: !reduceMotion)
                    .opacity(SlideProgress.labelOpacity(at: progress))
                    .transition(.opacity)
            case .working:
                HStack(spacing: 10) {
                    ProgressView().tint(Color(.inkSoft))
                    Text(words.working)
                }
                .transition(.opacity)
            case .done:
                HStack(spacing: 8) {
                    Image(systemName: "checkmark")
                    Text(words.done)
                }
                .foregroundStyle(Color(.ink))
                .transition(.opacity)
            }
        }
        .font(Typeface.regular.font(19))
        .foregroundStyle(Color(.inkSoft))
        .lineLimit(1)
        .minimumScaleFactor(0.3)
        .padding(.horizontal, height + 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.25), value: phase)
    }

    private func slide(room: CGFloat) -> some Gesture {
        // Measured on the screen, as the knob moves with the finger.
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($isHeld) { _, held, _ in held = true }
            .onChanged { progress = value($0, room) }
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
                progress = end
            } completion: {
                landed()
            }
            return
        }
        withAnimation(.easeOut(duration: 0.15)) {
            knobOpacity = 0
        } completion: {
            progress = end
            withAnimation(.easeOut(duration: 0.2)) {
                knobOpacity = 1
            } completion: {
                landed()
            }
        }
    }
}

/// A line of words with a soft highlight crossing the letters from the leading side, as on the old lock screen.
private struct ShimmeringText: View {
    let text: String
    let isMoving: Bool
    @Environment(\.layoutDirection) private var direction

    private static let every = 2.5

    var body: some View {
        Text(text)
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

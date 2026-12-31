import AVFoundation
import SwiftUI

/// The camera over the whole screen. A line closes round the card while it is held still, and the picture is taken by
/// itself: the front, then the back.
struct ScannerPage: View {
    /// Both sides, once it has them. The back is nil when the owner skips it.
    let done: (CardSide, CardSide?) -> Void

    @State private var camera = CardCamera()
    @State private var access: CardCamera.Access?
    @State private var sight: CardCamera.Sight?
    @State private var front: CardSide?
    @State private var back: CardSide?
    /// The picture on its way from the card to its slot.
    @State private var flying: Flight?
    @State private var hasLanded = false
    @State private var slots: [Side: CGRect] = [:]
    /// The camera's place on the screen, all of it.
    @State private var screen = CGSize.zero
    @State private var takes = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    nonisolated fileprivate enum Side: Sendable { case front, back }

    private struct Flight {
        let side: Side
        let picture: CGImage
        let from: CGRect
        let lean: Angle
    }

    private var side: Side { front == nil ? .front : .back }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                CameraPicture(camera: camera)
                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0), location: 0.45),
                        .init(color: .black.opacity(0.92), location: 0.72),
                        .init(color: .black, location: 1),
                    ], startPoint: .top, endPoint: .bottom
                )
                .allowsHitTesting(false)
                // No line while the front still shows: nothing is being taken until the card is turned.
                if flying == nil, !isWaitingForTurn, let quad = placed(in: proxy.size) {
                    CardLine(quad: quad, progress: sight?.progress ?? 0)
                        .transition(.opacity)
                }
                if let flying { flight(flying) }
            }
            .onChange(of: proxy.size, initial: true) { screen = $1 }
            .animation(.linear(duration: 0.1), value: sight?.quad)
            .animation(.linear(duration: 0.1), value: sight?.progress)
        }
        .ignoresSafeArea()
        .overlay(alignment: .bottom) { words }
        .overlay(alignment: .topTrailing) { skip.animation(.easeOut(duration: 0.25), value: flying == nil) }
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.8), trigger: takes)
        .task { await watch() }
        .onChange(of: scenePhase) { _, phase in
            // Back from Settings, where the camera may have been allowed.
            if phase == .active, access == .denied { Task { await open() } }
        }
        .onDisappear { camera.stop() }
    }

    // MARK: The camera

    private func open() async {
        #if DEBUG
            if DebugLaunch.samplesCard {
                camera.look(for: nil)
                pretend(.front)
                access = .allowed
                return
            }
        #endif
        access = await CardCamera.access()
        if access == .allowed {
            camera.start()
            camera.look(for: front)
        }
    }

    private func watch() async {
        await open()
        for await sight in camera.sights {
            guard !Task.isCancelled else { return }
            if let taken = sight.taken {
                self.sight = sight
                await take(taken)
            } else if flying == nil {
                self.sight = sight
            }
        }
    }

    private func take(_ taken: CardSide) async {
        takes += 1
        let side = side
        await fly(taken, to: side)
        if side == .front {
            withAnimation(.easeOut(duration: 0.25)) { front = taken }
            camera.look(for: taken)
            #if DEBUG
                if DebugLaunch.samplesCard { pretend(.back) }
            #endif
        } else if let front {
            withAnimation(.easeOut(duration: 0.25)) { back = taken }
            camera.stop()
            try? await Task.sleep(for: .seconds(0.35))
            done(front, taken)
        }
    }

    #if DEBUG
        private func pretend(_ side: Side) {
            guard let picture = UIImage(named: side == .front ? "SampleCardFront.jpg" : "SampleCardBack.jpg"),
                let image = CIImage(image: picture)
            else { return }
            camera.pretend(image)
        }
    #endif

    // MARK: The picture flying to its slot

    private func fly(_ taken: CardSide, to side: Side) async {
        guard !reduceMotion, let picture = taken.face.image, let slot = slots[side], slot != .zero,
            let quad = placed(in: screen)
        else { return }
        let wide = hypot(quad.topRight.x - quad.topLeft.x, quad.topRight.y - quad.topLeft.y)
        let middle = CGPoint(
            x: quad.corners.map(\.x).reduce(0, +) / 4, y: quad.corners.map(\.y).reduce(0, +) / 4)
        let high = wide * WalletPose.card.height / WalletPose.card.width
        hasLanded = false
        flying = Flight(
            side: side, picture: picture,
            from: CGRect(x: middle.x - wide / 2, y: middle.y - high / 2, width: wide, height: high),
            lean: .radians(atan2(quad.topRight.y - quad.topLeft.y, quad.topRight.x - quad.topLeft.x)))
        try? await Task.sleep(for: .seconds(0.12))
        withAnimation(.spring(duration: 0.55, bounce: 0.14)) { hasLanded = true }
        try? await Task.sleep(for: .seconds(0.5))
        flying = nil
    }

    private func flight(_ flight: Flight) -> some View {
        let slot = slots[flight.side] ?? flight.from
        let place = hasLanded ? slot : flight.from
        return Image(decorative: flight.picture, scale: 3)
            .resizable()
            .frame(width: place.width, height: place.height)
            .clipShape(.rect(cornerRadius: place.width * 13 / WalletPose.card.width))
            .shadow(color: .black.opacity(0.5), radius: 16, y: 10)
            .rotationEffect(hasLanded ? .zero : flight.lean)
            .position(x: place.midX, y: place.midY)
    }

    private func placed(in size: CGSize) -> CardQuad? {
        guard let sight, let quad = sight.quad else { return nil }
        return quad.placed(from: sight.size, filling: size)
    }

    // MARK: The words under it

    private var words: some View {
        VStack(spacing: 0) {
            if access == .denied || isStuck {
                refused
            } else {
                VStack(spacing: 6) {
                    Text(title)
                        .font(Typeface.bold.font(28, relativeTo: .title))
                        .foregroundStyle(Color(.ink))
                    Text(advice)
                        .font(Typeface.regular.font(17))
                        .foregroundStyle(Color(.inkSoft))
                }
                .contentTransition(reduceMotion ? .opacity : .numericText())
                .animation(.smooth(duration: 0.35), value: advice)
                .animation(.smooth(duration: 0.4), value: title)
                .accessibilityElement(children: .combine)
                HStack(spacing: 20) {
                    slot(.front)
                    slot(.back)
                }
                .padding(.top, 28)
                AddCardNote("Stays on this iPhone").padding(.top, 24)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.bottom, AddCardFoot.bottom)
    }

    private var isStuck: Bool { access == .noCamera }

    /// The front is taken, and the back isn't in sight yet.
    private var isWaitingForTurn: Bool {
        side == .back && (sight?.quad == nil || sight?.advice == .otherSide)
    }

    private var title: String {
        if side == .front { return "Front of the card" }
        return isWaitingForTurn ? "Turn the card over" : "Now the back"
    }

    private var advice: String {
        switch sight?.advice ?? .none {
        case .closer: "Move closer."
        case .further: "Move back a little."
        case .glare: "Tilt it away from the light."
        case .darkerPlace: "Try it on a plain, darker surface."
        case .otherSide: "kaasu waits for the back."
        case .none: isWaitingForTurn ? "kaasu waits for the back." : "Hold it steady."
        }
    }

    /// At the top, small, and only once the front is taken: the back often has the number, so skipping it is the lesser
    /// choice, and nothing at the bottom competes with the camera (owner, 30 Dec 2026).
    @ViewBuilder private var skip: some View {
        if front != nil, back == nil, flying == nil {
            Button {
                guard let front else { return }
                camera.stop()
                done(front, nil)
            } label: {
                Text("Skip")
                    .font(Typeface.semibold.font(fixed: 17))
                    .foregroundStyle(Color(.ink))
                    .padding(.horizontal, 18)
                    .frame(height: 44)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .capsule)
            .accessibilityLabel("Skip the back")
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .transition(.opacity)
        }
    }

    private var refused: some View {
        VStack(spacing: 18) {
            Text(
                access == .denied ? "kaasu needs the camera to scan a card." : "This iPhone has no camera to scan with."
            )
            .font(Typeface.regular.font(19))
            .foregroundStyle(Color(.ink))
            if access == .denied {
                SmallButton("Open Settings") {
                    if let settings = URL(string: UIApplication.openSettingsURLString) { openURL(settings) }
                }
            }
        }
        .padding(.bottom, 120)
    }

    private func slot(_ side: Side) -> some View {
        let taken = side == .front ? front : back
        let isNow = side == self.side
        let shape = RoundedRectangle(cornerRadius: 6)
        return VStack(spacing: 8) {
            ZStack {
                if let picture = taken?.face.image {
                    Image(decorative: picture, scale: 3).resizable().clipShape(shape)
                } else {
                    shape.strokeBorder(
                        Color(.ink).opacity(isNow ? 1 : 0.35),
                        style: StrokeStyle(lineWidth: isNow ? 1.5 : 1, dash: isNow ? [] : [3, 3]))
                }
            }
            .frame(width: 66, height: 42)
            .overlay(alignment: .topTrailing) {
                if taken != nil {
                    Image(systemName: "checkmark.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.black, .white)
                        .font(.system(size: 17))
                        .offset(x: 7, y: -7)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                slots[side] = $0
            }
            Text(side == .front ? "Front" : "Back")
                .font(Typeface.regular.font(14))
                .foregroundStyle(Color(isNow || taken != nil ? .ink : .inkSoft))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(side == .front ? "Front" : "Back")
        .accessibilityValue(taken == nil ? "Not taken" : "Taken")
    }
}

/// The line round the card: thick and white from when the card is found, and green as far as it has closed. All green is
/// when the picture is taken. A dark line under it shows it on a white card and a white table too.
private struct CardLine: View {
    let quad: CardQuad
    let progress: Double

    var body: some View {
        let shape = CardOutline(quad: quad)
        let width: CGFloat = 6.5
        ZStack {
            shape.stroke(.black.opacity(0.35), lineWidth: width + 3)
            shape.stroke(.white, lineWidth: width)
            shape.trim(from: 0, to: progress)
                .stroke(Color(.gain), style: StrokeStyle(lineWidth: width, lineCap: .round))
                .opacity(progress > 0 ? 1 : 0)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A card's outline as the camera sees it, a little outside its edge, with round corners.
nonisolated private struct CardOutline: Shape {
    var quad: CardQuad

    typealias Pair = AnimatablePair<CGPoint.AnimatableData, CGPoint.AnimatableData>

    var animatableData: AnimatablePair<Pair, Pair> {
        get {
            AnimatablePair(
                Pair(quad.topLeft.animatableData, quad.topRight.animatableData),
                Pair(quad.bottomRight.animatableData, quad.bottomLeft.animatableData))
        }
        set {
            quad.topLeft.animatableData = newValue.first.first
            quad.topRight.animatableData = newValue.first.second
            quad.bottomRight.animatableData = newValue.second.first
            quad.bottomLeft.animatableData = newValue.second.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let corners = quad.corners
        let middle = CGPoint(x: corners.map(\.x).reduce(0, +) / 4, y: corners.map(\.y).reduce(0, +) / 4)
        let out = corners.map { corner in
            let away = max(hypot(corner.x - middle.x, corner.y - middle.y), 1)
            return CGPoint(
                x: corner.x + (corner.x - middle.x) / away * 9, y: corner.y + (corner.y - middle.y) / away * 9)
        }
        let radius = hypot(out[1].x - out[0].x, out[1].y - out[0].y) * 0.05
        var path = Path()
        path.move(to: CGPoint(x: (out[0].x + out[1].x) / 2, y: (out[0].y + out[1].y) / 2))
        for index in 1...4 {
            path.addArc(tangent1End: out[index % 4], tangent2End: out[(index + 1) % 4], radius: radius)
        }
        path.closeSubpath()
        return path
    }
}

/// The camera's picture. It shows the very frames the card is looked for in, so the line is always on the card, also
/// when the picture is held steady. Apple's own preview has a steadying of its own, which can be cut differently.
private struct CameraPicture: UIViewRepresentable {
    let camera: CardCamera

    final class Screen: UIView {
        override class var layerClass: AnyClass { AVSampleBufferDisplayLayer.self }
        var display: AVSampleBufferDisplayLayer? { layer as? AVSampleBufferDisplayLayer }
    }

    func makeUIView(context: Context) -> Screen {
        let screen = Screen()
        screen.backgroundColor = .black
        screen.display?.videoGravity = .resizeAspectFill
        if let display = screen.display { camera.show(on: display.sampleBufferRenderer) }
        return screen
    }

    func updateUIView(_ screen: Screen, context: Context) {}
}

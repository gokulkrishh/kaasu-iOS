import CoreMotion
import Observation

/// How the iPhone is held, for the light on the wallet: tip the phone and the light moves over the leather, the
/// stitches and the cards, as it would on a real one (`TiltLight`). It reads the motion sensor, which asks for no
/// permission; nothing is kept or sent. `RootView` starts it while the app is in front and stops it otherwise, and
/// never starts it with Reduce Motion. The Simulator has no sensor, so there it stays still.
@Observable
final class Tilt {
    static let shared = Tilt()

    /// Sideways and up and down, 1 for as much as turning the wallet 40 degrees by hand. Zero while stopped.
    private(set) var turn = CGSize.zero

    @ObservationIgnored private let motion = CMMotionManager()
    @ObservationIgnored private var light = TiltLight()
    @ObservationIgnored private var last: TimeInterval?

    func start() {
        guard motion.isDeviceMotionAvailable, !motion.isDeviceMotionActive else { return }
        light = TiltLight()
        last = nil
        motion.deviceMotionUpdateInterval = 1.0 / 60
        motion.startDeviceMotionUpdates(to: .main) { [weak self] sample, _ in
            guard let sample else { return }
            let x = sample.gravity.x
            let y = sample.gravity.y
            let time = sample.timestamp
            // The readings arrive on the main queue, as asked for above.
            MainActor.assumeIsolated { self?.take(x: x, y: y, at: time) }
        }
    }

    func stop() {
        guard motion.isDeviceMotionActive else { return }
        motion.stopDeviceMotionUpdates()
        turn = .zero
    }

    private func take(x: Double, y: Double, at time: TimeInterval) {
        let seconds = last.map { time - $0 } ?? 0
        last = time
        if light.take(x: x, y: y, after: seconds) {
            turn = CGSize(width: light.turn.x, height: light.turn.y)
        }
    }
}

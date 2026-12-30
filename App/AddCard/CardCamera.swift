import AVFoundation
import CoreImage

/// The camera, watched for a card (`CardCatch`). Frames are looked at one at a time on a queue of its own and thrown
/// away. Only the frame that is taken goes on, as a `CardSide`. Nothing is written to the phone or to Photos.
///
/// Everything below `queue` is touched on that queue alone, which is what makes this safe to share.
nonisolated final class CardCamera: NSObject, @unchecked Sendable {
    /// What one frame showed.
    struct Sight: Sendable {
        var quad: CardQuad?
        /// The camera's picture, in pixels, to place the line on the screen.
        var size: CGSize
        var progress: Double
        var advice: CardCatch.Advice
        /// The picture, when this frame is the one.
        var taken: CardSide?
    }

    enum Access: Sendable { case allowed, denied, noCamera }

    let session = AVCaptureSession()
    let sights: AsyncStream<Sight>

    private let queue = DispatchQueue(label: "kaasu.card-camera", qos: .userInitiated)
    private let send: AsyncStream<Sight>.Continuation
    private var device: AVCaptureDevice?
    private var watch = CardCatch()
    private var isWatching = false

    override init() {
        // Every sight counts, as one of them carries the picture. They are few and small.
        (sights, send) = AsyncStream.makeStream(of: Sight.self)
        super.init()
    }

    /// Asks once, the first time. After that iOS remembers the answer.
    static func access() async -> Access {
        guard AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) != nil else {
            return .noCamera
        }
        return await AVCaptureDevice.requestAccess(for: .video) ? .allowed : .denied
    }

    func start() {
        queue.async { [self] in
            if session.inputs.isEmpty { setUp() }
            if !session.isRunning { session.startRunning() }
        }
    }

    func stop() {
        queue.async { [self] in
            isWatching = false
            if session.isRunning { session.stopRunning() }
        }
    }

    /// Starts looking for a side. `taken` is the side it already has.
    func look(for taken: CardGlance?) {
        queue.async { [self] in
            watch = CardCatch(taken: taken)
            isWatching = true
        }
    }

    private func setUp() {
        // Two cameras in one on phones that have it: it moves to the close-up one by itself when a card is near.
        guard
            let camera = AVCaptureDevice.default(.builtInDualWideCamera, for: .video, position: .back)
                ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
            let input = try? AVCaptureDeviceInput(device: camera)
        else { return }
        session.beginConfiguration()
        connect(input)
        // Before the camera's own settings, which a change of picture size would undo.
        session.commitConfiguration()
        device = camera
        guard (try? camera.lockForConfiguration()) != nil else { return }
        defer { camera.unlockForConfiguration() }
        // Two cameras count the wide one as 1: start where the main camera is.
        if let main = camera.virtualDeviceSwitchOverVideoZoomFactors.first {
            camera.videoZoomFactor = CGFloat(truncating: main)
        }
        // Light and focus are set for the middle of the screen's upper part, where the card is held.
        let middle = CGPoint(x: 0.38, y: 0.5)
        if camera.isFocusPointOfInterestSupported { camera.focusPointOfInterest = middle }
        if camera.isFocusModeSupported(.continuousAutoFocus) { camera.focusMode = .continuousAutoFocus }
        if camera.isAutoFocusRangeRestrictionSupported { camera.autoFocusRangeRestriction = .near }
        if camera.isExposurePointOfInterestSupported { camera.exposurePointOfInterest = middle }
        if camera.isExposureModeSupported(.continuousAutoExposure) { camera.exposureMode = .continuousAutoExposure }
    }

    private func connect(_ input: AVCaptureDeviceInput) {
        guard session.canAddInput(input) else { return }
        session.addInput(input)
        // The small print needs the pixels.
        session.sessionPreset = session.canSetSessionPreset(.hd4K3840x2160) ? .hd4K3840x2160 : .high
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: queue)
        guard session.canAddOutput(output) else { return }
        session.addOutput(output)
        // Upright, as the app is.
        if let connection = output.connection(with: .video), connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
    }

    private func see(_ picture: CIImage, isFocused: Bool, at time: Double) {
        guard isWatching else { return }
        let quad = CardEyes.findCard(in: picture)
        let glance = quad.flatMap { CardEyes.glance(picture, $0) }
        let isTheOne = watch.look(quad, glance: glance, isFocused: isFocused, at: time)
        var sight = Sight(
            quad: watch.quad, size: picture.extent.size, progress: watch.progress, advice: watch.advice)
        if isTheOne, let quad, let glance, let side = CardEyes.side(picture, quad, glance: glance) {
            sight.taken = side
            isWatching = false
        }
        send.yield(sight)
    }
}

nonisolated extension CardCamera: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection
    ) {
        guard let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        // Each frame's own memory is freed before the next one comes.
        autoreleasepool {
            see(
                CIImage(cvPixelBuffer: buffer), isFocused: device?.isAdjustingFocus != true,
                at: CMSampleBufferGetPresentationTimeStamp(sampleBuffer).seconds)
        }
    }
}

#if DEBUG
    nonisolated extension CardCamera {
        /// For the Simulator, which has no camera: looks at a still picture as if through one. Everything after the lens
        /// is the real thing.
        func pretend(_ picture: CIImage) {
            queue.async { [self] in
                step(picture)
            }
        }

        private func step(_ picture: CIImage) {
            autoreleasepool {
                see(picture, isFocused: true, at: Date().timeIntervalSinceReferenceDate)
            }
            guard isWatching else { return }
            queue.asyncAfter(deadline: .now() + 1.0 / 15) { [self] in step(picture) }
        }
    }
#endif

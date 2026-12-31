import AVFoundation
import CoreImage

#if DEBUG
    import QuartzCore
#endif

/// The camera, watched for a card (`CardCatch`). Every frame is shown, and one at a time is looked at, on a queue of its
/// own, and thrown away. Only the sharpest goes on, as a `CardSide`. Nothing is written to the phone or to Photos.
///
/// Everything below `queue` is touched on that queue alone, and everything below `eyes` on that one, which is what makes
/// this safe to share.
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
    private var screen: AVSampleBufferVideoRenderer?
    /// Whether the last frame handed to `eyes` is still being looked at. Frames that come meanwhile are only shown.
    private var isLooking = false

    private let eyes = DispatchQueue(label: "kaasu.card-eyes", qos: .userInitiated)
    private var watch = CardCatch()
    private var isWatching = false
    private var isHolding = false
    /// What is printed on the side it already has. Kept only while the other one is looked for.
    private var takenWords: [PrintedLine] = []
    /// The sharpest pictures since the card was found.
    private var best = SharpestFrames<CardSide>()

    /// A frame on its way from one queue to the other. Nothing changes it.
    private struct Frame: @unchecked Sendable {
        let picture: CIImage
        let isFocused: Bool
        let time: Double
    }

    private struct Screen: @unchecked Sendable { let renderer: AVSampleBufferVideoRenderer }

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

    /// Where the frames are shown.
    func show(on renderer: AVSampleBufferVideoRenderer) {
        let screen = Screen(renderer: renderer)
        queue.async { [self] in self.screen = screen.renderer }
    }

    func start() {
        queue.async { [self] in
            if session.inputs.isEmpty { setUp() }
            if !session.isRunning { session.startRunning() }
        }
    }

    func stop() {
        eyes.async { [self] in
            isWatching = false
            takenWords = []
            hold(false)
            best = SharpestFrames()
        }
        queue.async { [self] in
            if session.isRunning { session.stopRunning() }
        }
    }

    /// Starts looking for a side. `taken` is the side it already has, which it won't take again.
    func look(for taken: CardSide?) {
        eyes.async { [self] in
            watch = CardCatch(taken: taken?.glance)
            takenWords = taken.map(CardEyes.words) ?? []
            best = SharpestFrames()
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
        steady(camera)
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
        // A short exposure keeps a shaking hand from blurring the print. A dark room gets a little more grain instead.
        let shortest = camera.activeFormat.minExposureDuration
        let longest = camera.activeFormat.maxExposureDuration
        camera.activeMaxExposureDuration = min(max(CMTime(value: 1, timescale: 60), shortest), longest)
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

    /// After the picture size is set, as what a camera can do depends on it.
    private func steady(_ camera: AVCaptureDevice) {
        // Held steady by the system. The first of these the camera has: the one with no delay, then the one with the
        // least. The cinematic ones are steadier, but run further behind.
        let format = camera.activeFormat
        if let connection = session.outputs.first?.connection(with: .video), connection.isVideoStabilizationSupported,
            let mode = [AVCaptureVideoStabilizationMode.lowLatency, .standard]
                .first(where: { format.isVideoStabilizationModeSupported($0) })
        {
            connection.preferredVideoStabilizationMode = mode
        }
    }

    /// On `queue`. Shows a frame, and has it looked at if the last one is done with.
    private func pass(_ sample: CMSampleBuffer, isFocused: Bool) {
        // Made before the screen gets the frame. The screen writes notes on the same buffer, and making the picture reads
        // them: done at the same time on `eyes`, that crashed.
        let picture = isLooking ? nil : CMSampleBufferGetImageBuffer(sample).map { CIImage(cvPixelBuffer: $0) }
        if let screen {
            if screen.status == .failed || screen.requiresFlushToResumeDecoding { screen.flush() }
            // Now, not at the time it was taken.
            if let notes = CMSampleBufferGetSampleAttachmentsArray(sample, createIfNecessary: true),
                CFArrayGetCount(notes) > 0
            {
                let note = unsafeBitCast(CFArrayGetValueAtIndex(notes, 0), to: CFMutableDictionary.self)
                CFDictionarySetValue(
                    note, Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque(),
                    Unmanaged.passUnretained(kCFBooleanTrue).toOpaque())
            }
            screen.enqueue(sample)
        }
        guard let picture else { return }
        isLooking = true
        let frame = Frame(
            picture: picture, isFocused: isFocused, time: CMSampleBufferGetPresentationTimeStamp(sample).seconds)
        eyes.async { [self] in
            // Each frame's own memory is freed before the next one comes.
            autoreleasepool {
                see(frame.picture, isFocused: frame.isFocused, at: frame.time)
            }
            queue.async { [self] in isLooking = false }
        }
    }

    /// On `eyes`. Keeps the light as it is while the pictures are taken, so that they agree, and lets it follow again.
    private func hold(_ isHeld: Bool) {
        guard isHeld != isHolding else { return }
        isHolding = isHeld
        queue.async { [self] in
            guard let device, (try? device.lockForConfiguration()) != nil else { return }
            defer { device.unlockForConfiguration() }
            let exposure: AVCaptureDevice.ExposureMode = isHeld ? .locked : .continuousAutoExposure
            if device.isExposureModeSupported(exposure) { device.exposureMode = exposure }
            let white: AVCaptureDevice.WhiteBalanceMode = isHeld ? .locked : .continuousAutoWhiteBalance
            if device.isWhiteBalanceModeSupported(white) { device.whiteBalanceMode = white }
        }
    }

    private func see(_ picture: CIImage, isFocused: Bool, at time: Double) {
        guard isWatching else { return }
        let quad = CardEyes.findCard(in: picture)
        let glance = quad.flatMap { CardEyes.glance(picture, $0) }
        let verdict = watch.look(quad, glance: glance, isFocused: isFocused, at: time)
        var sight = Sight(
            quad: watch.quad, size: picture.extent.size, progress: watch.progress, advice: watch.advice)
        switch verdict {
        case .no: best = SharpestFrames()
        case .skip: break
        case .keep, .take:
            if let quad, let glance, let sharpness = CardEyes.sharpness(picture, quad) {
                best.offer(sharpness, at: watch.progress) { CardEyes.side(picture, quad, glance: glance) }
            }
        }
        // The last check before a picture is the back's: it doesn't say what the front says.
        if verdict == .take, !takenWords.isEmpty, let side = best.sorted.first,
            CardWords.isOneSide(takenWords, CardEyes.words(side))
        {
            watch.refuse(side.glance)
            best = SharpestFrames()
            sight.progress = 0
            sight.advice = watch.advice
        }
        hold(watch.progress > 0.1)
        if verdict == .take, var side = best.sorted.first {
            side.frames = best.sorted.map(\.fine)
            sight.taken = side
            isWatching = false
            takenWords = []
            hold(false)
            best = SharpestFrames()
        }
        send.yield(sight)
    }
}

nonisolated extension CardCamera: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection
    ) {
        autoreleasepool { pass(sampleBuffer, isFocused: device?.isAdjustingFocus != true) }
    }
}

#if DEBUG
    nonisolated extension CardCamera {
        /// For the Simulator, which has no camera: a still picture as if seen through one, in a hand that shakes a
        /// little. Everything after the lens is the real thing, the showing of the frames too.
        func pretend(_ picture: CIImage) {
            let lens = PretendLens(picture)
            eyes.async { [self] in
                queue.async { [self] in step(lens) }
            }
        }

        private func step(_ lens: PretendLens) {
            autoreleasepool {
                if let sample = lens.frame(at: CACurrentMediaTime()) { pass(sample, isFocused: true) }
            }
            eyes.async { [self] in
                guard isWatching else { return }
                queue.asyncAfter(deadline: .now() + 1.0 / 30) { [self] in step(lens) }
            }
        }
    }

    /// Frames as a camera gives them, from one picture. Used on one queue only.
    nonisolated private final class PretendLens: @unchecked Sendable {
        private let picture: CIImage
        private let context = CIContext()
        private var pool: CVPixelBufferPool?

        init(_ picture: CIImage) {
            let start = picture.extent.origin
            self.picture = picture.transformed(by: CGAffineTransform(translationX: -start.x, y: -start.y))
            let shape: [CFString: Any] = [
                kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey: Int(picture.extent.width),
                kCVPixelBufferHeightKey: Int(picture.extent.height),
                kCVPixelBufferIOSurfacePropertiesKey: [CFString: Any](),
            ]
            CVPixelBufferPoolCreate(nil, nil, shape as CFDictionary, &pool)
        }

        func frame(at time: Double) -> CMSampleBuffer? {
            var made: CVPixelBuffer?
            guard let pool, CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made) == kCVReturnSuccess, let made else {
                return nil
            }
            let size = picture.extent.width
            let shaken = picture.clampedToExtent().transformed(
                by: CGAffineTransform(
                    translationX: sin(time * 31) * size * 0.004 + sin(time * 5) * size * 0.006,
                    y: cos(time * 27) * size * 0.004))
            context.render(shaken, to: made, bounds: picture.extent, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
            var format: CMVideoFormatDescription?
            CMVideoFormatDescriptionCreateForImageBuffer(
                allocator: nil, imageBuffer: made, formatDescriptionOut: &format)
            guard let format else { return nil }
            var timing = CMSampleTimingInfo(
                duration: .invalid, presentationTimeStamp: CMTime(seconds: time, preferredTimescale: 1000),
                decodeTimeStamp: .invalid)
            var sample: CMSampleBuffer?
            CMSampleBufferCreateReadyWithImageBuffer(
                allocator: nil, imageBuffer: made, formatDescription: format, sampleTiming: &timing,
                sampleBufferOut: &sample)
            return sample
        }
    }
#endif

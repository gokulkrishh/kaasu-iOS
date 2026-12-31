import SwiftUI

/// A sideways pan under the row of cards. The page's scrolling and the system's back swipes wait the few points it takes to
/// see which way the finger goes, so one drag never does two things. SwiftUI's own drag would hold up the scrolling.
struct SwipesCards: UIGestureRecognizerRepresentable {
    /// This much at the left edge always goes back.
    static let edge: CGFloat = 30

    /// Whether a touch here, on the screen, may become one.
    let takes: (CGPoint) -> Bool
    let begins: (CGPoint) -> Bool
    /// How far across the finger is from where it began.
    let moved: (CGFloat) -> Void
    /// How fast it went across as it let go, in points a second.
    let ended: (CGFloat) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator(self) }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.swipe = self
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        switch pan.state {
        case .began, .changed:
            let across = pan.translation(in: pan.view).x
            context.coordinator.follow(across)
            moved(across)
        case .ended: ended(context.coordinator.isStill ? 0 : pan.velocity(in: pan.view).x)
        case .cancelled, .failed: ended(0)
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var swipe: SwipesCards

        /// Where the finger last was, and when it got there.
        private var last: (across: CGFloat, at: Date)?

        init(_ swipe: SwipesCards) { self.swipe = swipe }

        /// The finger rested before it let go. The recognizer would still give the speed it had before that.
        var isStill: Bool { last.map { -$0.at.timeIntervalSinceNow > 0.1 } ?? false }

        func follow(_ across: CGFloat) {
            if last?.across != across { last = (across, .now) }
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            swipe.takes(touch.location(in: nil))
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return false }
            return swipe.begins(pan.velocity(in: pan.view))
        }

        func gestureRecognizer(
            _ recognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer
        ) -> Bool {
            other is UIPanGestureRecognizer
        }
    }
}

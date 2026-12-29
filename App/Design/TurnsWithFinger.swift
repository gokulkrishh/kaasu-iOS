import SwiftUI

/// Turns a view in 3D with the finger, as one object, and springs it back on release. Only a mostly sideways drag turns
/// it, so a page still scrolls from here, and a drag never counts as a tap. With Reduce Motion it stays still.
struct TurnsWithFinger: ViewModifier {
    /// How far the view is turned, in degrees: `width` sideways, `height` up and down. Whoever draws the view keeps it,
    /// so the light on the view can move with the turn.
    @Binding var turn: CGSize
    /// A drag is under way, with Reduce Motion too.
    let dragged: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(turn.height), axis: (x: 1, y: 0, z: 0), perspective: 0.4)
            .rotation3DEffect(.degrees(turn.width), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
            .gesture(
                SidewaysPan {
                    dragged()
                    // Still caught with Reduce Motion, or the button underneath would take the drag for a tap.
                    if !reduceMotion { turn = Self.turn(for: $0) }
                } ended: {
                    withAnimation(.spring(duration: 0.55, bounce: 0.3)) { turn = .zero }
                })
    }

    /// Follows the finger closely at first, then less and less, and never passes 35 degrees sideways or 14 up and down.
    private static func turn(for drag: CGSize) -> CGSize {
        CGSize(width: 35 * tanh(drag.width / 150), height: 14 * tanh(-drag.height / 150))
    }
}

/// A pan that only starts sideways. SwiftUI's own drag would hold up a scroll view, or be held up by it.
private struct SidewaysPan: UIGestureRecognizerRepresentable {
    let changed: (CGSize) -> Void
    let ended: () -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        switch pan.state {
        case .began, .changed:
            let moved = pan.translation(in: pan.view)
            changed(CGSize(width: moved.x, height: moved.y))
        case .ended, .cancelled, .failed: ended()
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return false }
            let speed = pan.velocity(in: pan.view)
            return abs(speed.x) > abs(speed.y) * 1.2
        }

        /// The page waits the few points it takes to see which way the finger goes.
        func gestureRecognizer(
            _ recognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer
        ) -> Bool {
            other.view is UIScrollView && other is UIPanGestureRecognizer
        }
    }
}

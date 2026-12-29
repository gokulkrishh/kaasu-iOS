import SwiftUI

/// Turns a view in 3D with the finger, as one object, and springs it back on release. Only a mostly sideways drag turns
/// it, so a page still scrolls from here, and a drag never counts as a tap. With Reduce Motion it stays still.
struct TurnsWithFinger: ViewModifier {
    @State private var drag = CGSize.zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(Self.angle(-drag.height, limit: 14), axis: (x: 1, y: 0, z: 0), perspective: 0.4)
            .rotation3DEffect(Self.angle(drag.width, limit: 35), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
            .gesture(
                SidewaysPan {
                    // Still caught with Reduce Motion, or the button underneath would take the drag for a tap.
                    if !reduceMotion { drag = $0 }
                } ended: {
                    withAnimation(.spring(duration: 0.55, bounce: 0.3)) { drag = .zero }
                })
    }

    /// Follows the finger closely at first, then less and less, and never passes the limit.
    private static func angle(_ distance: CGFloat, limit: Double) -> Angle {
        .degrees(limit * tanh(distance / 150))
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

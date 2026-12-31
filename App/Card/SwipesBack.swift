import SwiftUI

extension View {
    /// The system stops both of its swipes back on a page without its own bar. This lets them begin again, as they are: from
    /// the left edge, and from anywhere on the page.
    func swipesBack(_ isOn: Bool) -> some View {
        background { SwipesBack(isOn: isOn).frame(width: 0, height: 0).accessibilityHidden(true) }
    }
}

private struct SwipesBack: UIViewControllerRepresentable {
    let isOn: Bool

    func makeUIViewController(context: Context) -> Finder { Finder() }
    func updateUIViewController(_ finder: Finder, context: Context) { finder.isOn = isOn }

    /// Finds the navigation controller it is in, and gives the swipes back as they were when the page goes.
    final class Finder: UIViewController {
        var isOn = true
        private var begins: [Begins] = []

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard begins.isEmpty, let navigation = navigationController else { return }
            begins = [navigation.interactivePopGestureRecognizer, navigation.interactiveContentPopGestureRecognizer]
                .compactMap { $0 }
                .map { swipe in
                    let begins = Begins(swipe: swipe, usual: swipe.delegate) { [weak self, weak navigation] in
                        self?.isOn == true && (navigation?.viewControllers.count ?? 0) > 1
                    }
                    swipe.delegate = begins
                    return begins
                }
        }

        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            for each in begins { each.swipe?.delegate = each.usual }
            begins = []
        }
    }

    /// Says when a swipe may begin, and leaves the rest to the system's own delegate.
    final class Begins: NSObject, UIGestureRecognizerDelegate {
        weak var swipe: UIGestureRecognizer?
        nonisolated(unsafe) weak var usual: UIGestureRecognizerDelegate?
        private let may: () -> Bool

        init(swipe: UIGestureRecognizer, usual: UIGestureRecognizerDelegate?, may: @escaping () -> Bool) {
            self.swipe = swipe
            self.usual = usual
            self.may = may
        }

        /// Without its bar the system turns the touch away already here.
        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            may()
        }

        /// Asked as the finger lands. Which way it goes, the recognizer sees by itself.
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool { may() }

        /// Only what is in UIKit's public protocol goes to the system's delegate. By a method of its own it turns every touch
        /// away while the bar is hidden.
        nonisolated override func responds(to selector: Selector!) -> Bool {
            super.responds(to: selector) || (isPublic(selector) && usual?.responds(to: selector) == true)
        }

        nonisolated override func forwardingTarget(for selector: Selector!) -> Any? {
            isPublic(selector) ? usual : nil
        }

        nonisolated private func isPublic(_ selector: Selector) -> Bool {
            !NSStringFromSelector(selector).hasPrefix("_")
        }
    }
}

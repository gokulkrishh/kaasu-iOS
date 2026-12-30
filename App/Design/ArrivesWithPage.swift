import SwiftUI

extension View {
    /// How a part of home comes in at a launch: a fade of its own, whatever stops the page's other animations then. The
    /// wallet never has this. A faded wallet shows its cards through the leather, as the page's `NavigationStack` fades
    /// each of its layers by itself.
    func arrives(_ isIn: Bool) -> some View {
        transaction {
            $0.disablesAnimations = false
            $0.animation = .easeOut(duration: 0.35)
        } body: {
            $0.opacity(isIn ? 1 : 0)
        }
    }
}

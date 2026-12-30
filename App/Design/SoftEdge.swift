import SwiftUI

extension View {
    /// For a list that goes to the bottom of the screen: its rows blur and dim into the edge (owner, 30 Dec 2026). Not the
    /// system's scroll edge effect: without a control over it, that one only dims. Not a material either, which would
    /// turn the black page grey.
    ///
    /// `screen` is the screen's height, and `keyboard` how much of it the keyboard covers: the edge is then its top.
    func softensAtBottom(screen: CGFloat, keyboard: CGFloat, reduceTransparency: Bool) -> some View {
        modifier(SoftBottom(keyboard: keyboard, screen: screen, reduceTransparency: reduceTransparency))
    }

    /// The same for one small piece of glass among those rows, which doesn't draw inside a shader's effect: all of it blurs
    /// and dims by how deep its middle is.
    func softensWholeAtBottom(screen: CGFloat, keyboard: CGFloat, reduceTransparency: Bool) -> some View {
        modifier(SoftPiece(keyboard: keyboard, screen: screen, reduceTransparency: reduceTransparency))
    }

    /// The screen's height and how much of it the keyboard covers, for `softensAtBottom`. From the keyboard's own notice,
    /// because the safe area hears of it too early or too late, and the blur would jump.
    func readsEdge(screen: Binding<CGFloat>, keyboard: Binding<CGFloat>) -> some View {
        background {
            Color.clear
                .onGeometryChange(for: CGFloat.self) {
                    $0.size.height
                } action: {
                    screen.wrappedValue = $0
                }
                .ignoresSafeArea()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) {
            notice in
            guard let frame = notice.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            withAnimation(.smooth(duration: 0.35)) {
                keyboard.wrappedValue = max(0, screen.wrappedValue - frame.minY)
            }
        }
    }
}

nonisolated enum SoftEdge {
    /// A little over one row.
    static let depth: CGFloat = 62
    static let radius: CGFloat = 8
    /// The brightness at the edge.
    static let dim: CGFloat = 0.15

    /// The home indicator's height, from the page's safe area. With the keyboard up that is the keyboard's, and there is no
    /// home indicator to go under.
    static func homeIndicator(in inset: CGFloat) -> CGFloat { inset < 60 ? inset : 0 }
}

private struct SoftPiece: ViewModifier, Animatable {
    var keyboard: CGFloat
    let screen: CGFloat
    let reduceTransparency: Bool

    var animatableData: CGFloat {
        get { keyboard }
        set { keyboard = newValue }
    }

    func body(content: Content) -> some View {
        content.visualEffect { [keyboard, screen, reduceTransparency] content, proxy in
            let edge = screen - keyboard - proxy.frame(in: .global).midY
            let into = min(max(1 - edge / SoftEdge.depth, 0), 1)
            // As `softEdge` dims.
            let dim = 1 - (1 - SoftEdge.dim) * into * into * (3 - 2 * into)
            return content.blur(radius: reduceTransparency ? 0 : SoftEdge.radius * into).opacity(dim)
        }
    }
}

private struct SoftBottom: ViewModifier, Animatable {
    var keyboard: CGFloat
    let screen: CGFloat
    let reduceTransparency: Bool

    var animatableData: CGFloat {
        get { keyboard }
        set { keyboard = newValue }
    }

    func body(content: Content) -> some View {
        content.visualEffect { [keyboard, screen, reduceTransparency] content, proxy in
            let edge = screen - keyboard - proxy.frame(in: .global).minY
            let radius = reduceTransparency ? 0 : SoftEdge.radius
            let isOn = edge - SoftEdge.depth < proxy.size.height
            let reach = SoftEdge.radius * 2
            return
                content
                .layerEffect(
                    ShaderLibrary.softEdge(
                        .float(edge), .float(SoftEdge.depth), .float(radius), .float2(1, 0), .float(1)),
                    maxSampleOffset: CGSize(width: reach, height: 0), isEnabled: isOn && radius > 0
                )
                .layerEffect(
                    ShaderLibrary.softEdge(
                        .float(edge), .float(SoftEdge.depth), .float(radius), .float2(0, 1), .float(SoftEdge.dim)),
                    maxSampleOffset: CGSize(width: 0, height: reach), isEnabled: isOn)
        }
    }
}

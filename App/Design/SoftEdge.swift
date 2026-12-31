import SwiftUI

/// Where a page's soft edges are, on the screen.
nonisolated struct SoftEdges: Equatable, Sendable {
    /// The screen's height, and how much of it the keyboard covers: the bottom edge is then its top.
    var screen: CGFloat
    var keyboard: CGFloat
    /// The bottom of what floats at the top. The band goes up from there.
    var top: CGFloat
}

extension View {
    /// For what goes under the top and the bottom of the screen: it blurs and dims into the edge (owner, 30 Dec 2026). Not
    /// the system's scroll edge effect: without a control over it, that one only dims. Not a material either, which would
    /// turn the black page grey.
    func softens(at edges: SoftEdges, reduceTransparency: Bool) -> some View {
        modifier(SoftBands(edges: edges, reduceTransparency: reduceTransparency))
    }

    /// The same for one small piece with glass in it, which doesn't draw inside a shader's effect: all of it blurs and dims
    /// by how deep its middle is.
    func softensWhole(at edges: SoftEdges, reduceTransparency: Bool) -> some View {
        modifier(SoftPiece(edges: edges, reduceTransparency: reduceTransparency))
    }

    /// The screen's height and how much of it the keyboard covers, for `SoftEdges`. From the keyboard's own notice,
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
    var edges: SoftEdges
    let reduceTransparency: Bool

    var animatableData: CGFloat {
        get { edges.keyboard }
        set { edges.keyboard = newValue }
    }

    func body(content: Content) -> some View {
        content.visualEffect { [edges, reduceTransparency] content, proxy in
            let middle = proxy.frame(in: .global).midY
            let deep = max(middle - (edges.screen - edges.keyboard - SoftEdge.depth), edges.top - middle)
            let into = min(max(deep / SoftEdge.depth, 0), 1)
            // As `softEdge` dims.
            let dim = 1 - (1 - SoftEdge.dim) * into * into * (3 - 2 * into)
            return content.blur(radius: reduceTransparency ? 0 : SoftEdge.radius * into).opacity(dim)
        }
    }
}

private struct SoftBands: ViewModifier, Animatable {
    var edges: SoftEdges
    let reduceTransparency: Bool

    var animatableData: CGFloat {
        get { edges.keyboard }
        set { edges.keyboard = newValue }
    }

    func body(content: Content) -> some View {
        content.visualEffect { [edges, reduceTransparency] content, proxy in
            let start = proxy.frame(in: .global).minY
            let edge = edges.screen - edges.keyboard - start
            let top = edges.top - start
            let radius = reduceTransparency ? 0 : SoftEdge.radius
            // Off while nothing is in a band, so a card turning over isn't cut at its own frame.
            let isOn = edge - SoftEdge.depth < proxy.size.height || top > 0
            let reach = SoftEdge.radius * 2
            return
                content
                .layerEffect(
                    ShaderLibrary.softEdge(
                        .float(edge), .float(top), .float(SoftEdge.depth), .float(radius), .float2(1, 0), .float(1)),
                    maxSampleOffset: CGSize(width: reach, height: 0), isEnabled: isOn && radius > 0
                )
                .layerEffect(
                    ShaderLibrary.softEdge(
                        .float(edge), .float(top), .float(SoftEdge.depth), .float(radius), .float2(0, 1),
                        .float(SoftEdge.dim)),
                    maxSampleOffset: CGSize(width: 0, height: reach), isEnabled: isOn)
        }
    }
}

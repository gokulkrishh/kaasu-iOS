import SwiftUI

extension View {
    /// For a list that goes to the bottom of the screen: its rows blur and dim into the edge (owner, 30 Dec 2026). Not the
    /// system's scroll edge effect: without a control over it, that one only dims. Not a material either, which would
    /// turn the black page grey.
    ///
    /// `under` is how far the page goes on under the scroll view's safe area.
    func softensAtBottom(under: CGFloat, reduceTransparency: Bool) -> some View {
        visualEffect { content, proxy in
            let edge = (proxy.bounds(of: .scrollView)?.maxY ?? .infinity) + under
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
                        .float(edge), .float(SoftEdge.depth), .float(radius), .float2(0, 1), .float(0.15)),
                    maxSampleOffset: CGSize(width: 0, height: reach), isEnabled: isOn)
        }
    }
}

nonisolated enum SoftEdge {
    /// A little over one row.
    static let depth: CGFloat = 62
    static let radius: CGFloat = 8

    /// What is under the page's safe area. The keyboard counts as safe area too, and there the edge is its top.
    static func under(_ inset: CGFloat) -> CGFloat { inset < 60 ? inset : 0 }
}

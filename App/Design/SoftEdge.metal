#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

/// A list that leaves through the top and the bottom of the page: the deeper a point is in a band, the more it is blurred
/// and dimmed. `edge` is where the bottom band ends, `top` where the top one begins, and `depth` how tall both are, in
/// points. Above the top band it stays as at its end. It is drawn twice, blurring across and
/// then down, `along` says which. `radius` is the blur at the edge, and `dim` the brightness there.
[[stitchable]] half4 softEdge(
    float2 position, SwiftUI::Layer layer, float edge, float top, float depth, float radius, float2 along, float dim
) {
    float into = clamp(max(position.y - (edge - depth), top - position.y) / depth, 0.0, 1.0);
    half4 sum = layer.sample(position);
    if (into <= 0.0) {
        return sum;
    }
    float blur = radius * into;
    if (blur > 0.05) {
        float total = 1.0;
        for (int i = 1; i <= 12; i++) {
            float far = float(i) / 6.0;
            float weight = exp(-0.5 * far * far);
            float2 step = along * far * blur;
            sum += (layer.sample(position + step) + layer.sample(position - step)) * half(weight);
            total += 2.0 * weight;
        }
        sum /= half(total);
    }
    return sum * half(mix(1.0, dim, smoothstep(0.0, 1.0, into)));
}

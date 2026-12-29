#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

/// A band of light that crosses a card once, corner to corner, as a card catches the light when it moves. `size` is the
/// card's size in points and `progress` runs from 0 to 1; at both ends the light is off the card. The colour is
/// premultiplied, so the light is scaled by alpha and the card's rounded corners stay clear.
[[stitchable]] half4 cardLight(float2 position, half4 colour, float2 size, float progress) {
    float along = (position.x + position.y * 0.6) / (size.x + size.y * 0.6);
    float away = abs(along - mix(-0.3, 1.3, progress));
    float glow = 1.0 - smoothstep(0.0, 0.22, away);
    float core = 1.0 - smoothstep(0.0, 0.05, away);
    half light = half(glow * 0.18 + core * 0.24);
    return half4(colour.rgb + light * colour.a, colour.a);
}

/// Leather pressed down where the cards drop in: deepest at the middle of the pocket's mouth, nothing at its sides.
/// `depth` is in points, and below zero as the leather springs back past flat. The surface is lit from above, so the
/// slope that turns away from the light darkens and the one that turns to it brightens.
[[stitchable]] half4 leatherPress(float2 position, SwiftUI::Layer layer, float2 size, float depth) {
    float2 centre = float2(size.x * 0.5, size.y * 0.18);
    float2 reach = float2(size.x * 0.42, size.y * 0.5);
    float2 from = (position - centre) / reach;
    float bell = exp(-2.2 * dot(from, from));
    float2 shift = float2(from.x * 0.3, 1.0) * bell * depth;
    half4 colour = layer.sample(position - shift);
    float slope = -4.4 * from.y / reach.y * bell * depth;
    float shade = clamp(1.0 - slope * 1.6 - bell * depth * 0.012, 0.6, 1.35);
    return half4(min(colour.rgb * half(shade), half3(colour.a)), colour.a);
}

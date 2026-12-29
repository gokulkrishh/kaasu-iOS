#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

/// The light on a card. `size` is the card's size in points.
///
/// A narrow band crosses the card once, corner to corner, as a card catches the light when it moves: `progress` runs
/// from 0 to 1, and at both ends the band is off the card. A wider, softer sheen sits where the wallet's turn puts it:
/// `turn` is how far the wallet is turned, sideways and up and down, 1 for 40 degrees, and at 0 there is no sheen. The
/// colour is premultiplied, so the light is scaled by alpha and the card's rounded corners stay clear.
[[stitchable]] half4 cardLight(float2 position, half4 colour, float2 size, float progress, float2 turn) {
    float along = (position.x + position.y * 0.6) / (size.x + size.y * 0.6);
    float away = abs(along - mix(-0.3, 1.3, progress));
    float glow = 1.0 - smoothstep(0.0, 0.22, away);
    float core = 1.0 - smoothstep(0.0, 0.05, away);
    float light = glow * 0.18 + core * 0.24;

    float from = abs(along - (0.5 + turn.x * 0.9 - turn.y * 0.5));
    float sheen = 1.0 - smoothstep(0.0, 0.36, from);
    light += sheen * sheen * 0.15 * smoothstep(0.0, 0.25, length(turn));
    return half4(colour.rgb + half(light) * colour.a, colour.a);
}

/// The light on the leather, moved by how far the wallet is turned. `size` is the pocket's size in points, `turn` is
/// sideways and up and down, 1 for 40 degrees, and `bumps` is the leather's surface (`WalletBumps`, drawn by
/// `scripts/art/leather.py`): which way each point of the grain, the creases and the stitches faces, x and y as
/// 0.5 + 0.5n and z as n.
///
/// The picture of the leather already has a wide, soft window of light on it, from the upper left. That window is taken
/// out and put back where the turn moves it. Then the surface catches the lamp in a band that moves with it, brightest
/// on whatever faces the lamp, so the grain and each stitch glint as the wallet turns. At a turn of 0 the picture comes
/// back unchanged.
[[stitchable]] half4 leatherLight(
    float2 position, half4 colour, float2 size, float2 turn, texture2d<half> bumps
) {
    constexpr sampler surface(address::clamp_to_edge, filter::linear);
    float alpha = float(colour.a);
    if (alpha <= 0.0) {
        return colour;
    }
    float2 at = position / size;
    float3 leather = float3(colour.rgb) / alpha;

    float2 was = float2((at.x - 0.33) / 0.42, (at.y - 0.16) / 0.60);
    float2 now = float2((at.x - 0.33 - turn.x * 1.15) / 0.42, (at.y - 0.16 + turn.y * 0.8) / 0.60);
    float3 lit = leather * (0.80 + 0.34 * exp(-dot(now, now))) / (0.80 + 0.34 * exp(-dot(was, was)));

    half4 bump = bumps.sample(surface, at);
    float3 facing = normalize(float3(float2(bump.xy) * 2.0 - 1.0, float(bump.z)));
    float3 lamp = normalize(float3(-0.18 + turn.x * 0.9 * (1.0 - 0.3 * at.x), -0.33 - turn.y * 0.6, 0.93));
    float across = (at.x - 0.33 - turn.x * 1.15 + (at.y + turn.y * 0.8) * 0.18) / 0.26;
    float band = exp(-across * across);
    float shine = pow(max(dot(facing, lamp), 0.0), 26.0);
    lit += float3(1.0, 0.84, 0.66) * shine * band * 0.17 * smoothstep(0.0, 0.25, length(turn));

    return half4(half3(min(lit, float3(1.0)) * alpha), colour.a);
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

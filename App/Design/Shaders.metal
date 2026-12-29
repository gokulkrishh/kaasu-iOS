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

/// How much of the lamp a point of the leather mirrors to the eye. `leans` is which way the point's surface faces, `at`
/// is where it is, in parts of the pocket's width and height, and `moved` is how far a turn has carried the place
/// where a flat, level pocket would mirror the lamp. Two lobes: a wide, soft one, as satin has, and a tight, bright one
/// from the wax. `scripts/art/leather.py` works the same sum from the same numbers (`SHEEN`) when it draws the
/// picture: change both together.
static float leatherSheen(float3 leans, float2 at, float2 moved) {
    float2 centre = float2(0.26, -0.08) + moved;
    float3 mirror = normalize(float3((centre - at) * float2(0.95, 0.56), 1.0));
    float catches = max(dot(leans, mirror), 0.0);
    return 0.22 * pow(catches, 11.0) + 0.26 * pow(catches, 70.0);
}

/// The light on the leather, moved by how far the wallet is turned. `size` is the pocket's size in points, `turn` is
/// sideways and up and down, 1 for 40 degrees, and `bumps` is the leather's surface (`WalletBumps`, drawn by
/// `scripts/art/leather.py`): red and green are which way each point of the grain, the creases and the stitches
/// leans, as 0.5 + 0.5n, and blue is how much it shines, so the thread and the open grain shine less than the
/// burnished edge.
///
/// The picture of the leather is already lit, from the upper left: a wide, soft window of light, and the shine the
/// lamp leaves on the grain. Both are taken out where the picture has them and put back where the turn moves them, so
/// the shine slides over the grain and each stitch as the wallet turns or the iPhone is tipped. At a turn of 0 the
/// picture comes back unchanged.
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

    float2 moved = float2(turn.x * 1.15, -turn.y * 0.8);
    float2 was = (at - float2(0.33, 0.16)) / float2(0.42, 0.60);
    float2 now = (at - float2(0.33, 0.16) - moved) / float2(0.42, 0.60);
    float3 lit = leather * (0.80 + 0.34 * exp(-dot(now, now))) / (0.80 + 0.34 * exp(-dot(was, was)));

    half4 bump = bumps.sample(surface, at);
    float2 lean = float2(bump.xy) * 2.0 - 1.0;
    float3 leans = float3(lean, sqrt(max(1.0 - dot(lean, lean), 0.0)));
    float shine = float(bump.z) * (leatherSheen(leans, at, moved) - leatherSheen(leans, at, float2(0.0)));
    lit += float3(1.0, 0.84, 0.66) * shine;

    return half4(half3(clamp(lit, 0.0, 1.0) * alpha), colour.a);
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

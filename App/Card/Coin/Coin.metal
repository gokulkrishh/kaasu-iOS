#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// The brass coin on the page of a card with no spending. Each pixel sends a ray to the coin, a short round bar, and shows
// what the metal mirrors there: a room with a wide window up on the left, a strip of light on the right and a low, soft one
// in front. The table is black and mirrors the coin faintly. Lengths are in the coin's radius, z up from the table.
// `scripts/art/coin.py` draws its two sides (`CoinFaces`).

/// Half the thickness, as `CoinTrack.half`, and how wide the rounded edge is.
constant float coinHalf = 0.075;
constant float coinEdge = 0.03;

/// The three white lines and the red stone on the vel, on the coin's back: their middle, half a line's length without its
/// round ends, half its height, how far apart the lines are, and the stone's radius. `vel` in coin.py strikes them there.
constant float2 velMiddle = float2(0.0, 0.3240);
constant float3 velLines = float3(0.1096, 0.0216, 0.0515);
constant float velStone = 0.0581;

struct Coin {
    float3 middle;
    float3 right;
    float3 up;
    float3 front;
};

/// A soft-edged panel of light at `middle`, `wide` and `tall` as slopes from there.
static float panel(float3 way, float3 middle, float wide, float tall, float soft) {
    float ahead = dot(way, middle);
    if (ahead <= 0.0) {
        return 0.0;
    }
    float3 across = normalize(cross(float3(0.0, 0.0, 1.0), middle));
    float3 along = cross(middle, across);
    float3 at = way / ahead;
    return (1.0 - smoothstep(wide - soft, wide + soft, abs(dot(at, across))))
        * (1.0 - smoothstep(tall - soft, tall + soft, abs(dot(at, along))));
}

/// The light that comes from `way`. `turn` is how the iPhone is tipped, which moves the room. `rough` blurs it.
static float3 room(float3 way, float2 turn, float rough) {
    way = normalize(way + float3(-turn.x, turn.y, 0.0) * 0.55);
    float3 light = float3(0.02, 0.018, 0.017);
    light += float3(1.0, 0.965, 0.90) * 2.3 * panel(way, normalize(float3(-0.42, 0.50, 0.76)), 0.42, 0.30, 0.10 + rough);
    light += float3(1.0, 0.86, 0.70) * 1.5 * panel(way, normalize(float3(0.80, 0.30, 0.42)), 0.13, 0.8, 0.07 + rough);
    light += float3(1.0, 0.93, 0.84) * 0.95 * panel(way, normalize(float3(-0.30, -0.80, -0.42)), 0.55, 0.42, 0.30 + rough);
    light += float3(0.36, 0.31, 0.27) * smoothstep(-0.1, 1.0, way.z);
    return light;
}

/// How much of a point of the back is white enamel, and how much red glass. `from` is from the stone's middle.
static float2 velEnamel(float2 from) {
    const float soft = 0.004;
    float line = abs(from.y) - velLines.z * clamp(round(abs(from.y) / velLines.z), 0.0, 1.0);
    float away = length(float2(max(abs(from.x) - velLines.x, 0.0), line));
    float red = 1.0 - smoothstep(velStone - soft, velStone + soft, length(from));
    float white = 1.0 - smoothstep(velLines.y - soft, velLines.y + soft, away);
    float clear = smoothstep(velStone + 0.007, velStone + 0.007 + soft, length(from));
    return float2(white * clear, red);
}

/// What a ray from `eye` along `way` sees of the coin, with 1 as the fourth where it meets it.
static float4 seen(Coin coin, float3 eye, float3 way, float2 turn, texture2d<half> faces) {
    constexpr sampler surface(address::clamp_to_edge, filter::linear);
    float3 off = eye - coin.middle;
    float3 from = float3(dot(off, coin.right), dot(off, coin.up), dot(off, coin.front));
    float3 to = float3(dot(way, coin.right), dot(way, coin.up), dot(way, coin.front));

    float nearest = 1e9;
    float3 leans = float3(0.0);
    float shine = 1.0;
    float2 enamel = float2(0.0);

    // The side that faces the eye.
    float side = to.z < 0.0 ? 1.0 : -1.0;
    float reach = (side * coinHalf - from.z) / to.z;
    float2 spot = from.xy + to.xy * reach;
    float out = length(spot);
    if (reach > 0.0 && out < 1.0) {
        nearest = reach;
        // The two sides are next to each other in the picture, the name on the left.
        // The back is upside down to the front, as on a real coin, so it is upright once it has turned over.
        float2 place = float2(spot.x, side * spot.y);
        float2 at = float2(place.x * 0.499 + 0.5, 0.5 - place.y * 0.5);
        half4 relief = faces.sample(surface, float2((at.x + (side > 0.0 ? 0.0 : 1.0)) * 0.5, at.y));
        float2 lean = float2(relief.xy) * 2.0 - 1.0;
        leans = float3(lean.x, side * lean.y, side * sqrt(max(1.0 - dot(lean, lean), 0.05)));
        shine = float(relief.z);
        float edge = smoothstep(1.0 - coinEdge * 1.6, 1.0, out);
        if (side < 0.0) {
            enamel = velEnamel(place - velMiddle);
        }
        leans = normalize(mix(leans, float3(spot / max(out, 0.001) * 0.95, side * 0.45), edge));
    }

    // Its milled edge.
    float a = dot(to.xy, to.xy);
    float b = dot(from.xy, to.xy);
    float under = b * b - a * (dot(from.xy, from.xy) - 1.0);
    if (under > 0.0 && a > 1e-6) {
        float close = (-b - sqrt(under)) / a;
        float3 rim = from + to * close;
        if (close > 0.0 && abs(rim.z) < coinHalf && close < nearest) {
            nearest = close;
            enamel = float2(0.0);
            float ridge = atan2(rim.y, rim.x) * 90.0;
            float high = rim.z / coinHalf;
            float milled = 1.0 - smoothstep(0.72, 0.98, abs(high));
            float2 round = rim.xy + float2(-rim.y, rim.x) * sin(ridge) * 0.55 * milled;
            leans = normalize(float3(round, high * high * high * 0.9));
            shine = mix(1.0, 0.77 + 0.225 * cos(ridge), milled);
        }
    }
    if (nearest > 1e8) {
        return float4(0.0);
    }

    float3 faced = normalize(coin.right * leans.x + coin.up * leans.y + coin.front * leans.z);
    float3 mirrored = reflect(way, faced);
    // Aged brass, brighter where it is rubbed.
    float3 brass = mix(float3(0.50, 0.28, 0.10), float3(0.88, 0.60, 0.26), shine);
    brass += (1.0 - brass) * pow(1.0 - max(-dot(faced, way), 0.02), 5.0);
    float3 light = brass
        * (room(mirrored, turn, 0.10) * 0.72 + room(normalize(mirrored + faced * 0.55), turn, 0.42) * 0.34);
    light *= mix(0.22, 1.0, shine);
    if (enamel.x + enamel.y > 0.0) {
        // Enamel and glass have a colour of their own under a thin, clear gloss.
        float3 lit = room(faced, turn, 0.9) * 0.55 + 0.10;
        float3 gloss = room(mirrored, turn, 0.05);
        light = mix(light, float3(0.95, 0.93, 0.89) * lit + gloss * 0.05, enamel.x);
        light = mix(light, float3(0.62, 0.015, 0.03) * lit * 1.3 + gloss * float3(0.16, 0.07, 0.07), enamel.y);
    }
    // What faces the table is darker the nearer it is.
    if (mirrored.z <= 0.0) {
        light *= 0.45 + 0.55 * smoothstep(-0.1, 0.7, eye.z + way.z * nearest);
    }
    return float4(light, 1.0);
}

/// `rest` is where the coin lies when it is at rest, and `radius` its size, in points. `pixels` is how many pixels a point
/// has. The other four say where the coin is and how it is turned (`CoinPose`).
[[stitchable]] half4 brassCoin(
    float2 position, half4 colour, float2 rest, float radius, float pixels, float3 middle, float3 right, float3 up,
    float3 front, float2 turn, texture2d<half> faces
) {
    // The eye is 44 degrees over the table and 16 radii away.
    const float over = 0.768;
    const float away = 16.0;
    const float3 back = float3(0.0, -cos(over), sin(over));
    const float3 above = float3(0.0, sin(over), cos(over));

    // Nothing to work out far from the coin and from its mirror image.
    float2 here = (position - rest) / radius * float2(1.0, -1.0);
    float3 raised = middle - float3(0.0, 0.0, coinHalf);
    float3 sunk = float3(middle.xy, -middle.z - coinHalf);
    float2 coinAt = float2(raised.x, dot(raised, above));
    float2 imageAt = float2(sunk.x, dot(sunk, above));
    if (min(distance(here, coinAt), distance(here, imageAt)) > 1.6) {
        return half4(0.0);
    }

    Coin coin = {middle, right, up, front};
    float3 eye = back * away + float3(0.0, 0.0, coinHalf);
    float3 sum = float3(0.0);
    float cover = 0.0;
    for (int i = 0; i < 4; i++) {
        float2 nudge = (float2(float(i % 2), float(i / 2)) - 0.5) * 0.5 / pixels;
        float2 at = (position + nudge - rest) / radius;
        float3 way = normalize(above * -at.y + float3(at.x, 0.0, 0.0) - back * away);
        float4 hit = seen(coin, eye, way, turn, faces);
        float3 light = hit.rgb;
        if (hit.a < 0.5) {
            float3 table = eye - way * (eye.z / way.z);
            float4 image = seen(coin, table, way * float3(1.0, 1.0, -1.0), turn, faces);
            light = image.rgb * image.a * 0.09 * exp(-max(0.0, distance(table.xy, middle.xy) - 0.9) * 1.4)
                * exp(-max(0.0, middle.z - 1.0) * 1.2);
        }
        // Bright light bends towards white, as a camera's does, and then the screen's own curve.
        light *= 1.08;
        light = light * (2.51 * light + 0.03) / (light * (2.43 * light + 0.59) + 0.14);
        sum += pow(clamp(light, 0.0, 1.0), float3(1.0 / 2.2)) * 0.25;
        cover += hit.a * 0.25;
    }
    // Premultiplied. The mirror image only adds light to the black page.
    float alpha = max(cover, max(sum.r, max(sum.g, sum.b)));
    return half4(half3(sum), half(alpha));
}

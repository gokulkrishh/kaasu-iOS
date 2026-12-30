#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

static float makingHash(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

static float makingNoise(float2 p) {
    float2 cell = floor(p);
    float2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(makingHash(cell), makingHash(cell + float2(1, 0)), f.x),
        mix(makingHash(cell + float2(0, 1)), makingHash(cell + float2(1, 1)), f.x), f.y);
}

/// Noise with no edges in its slopes, about -0.7 to 0.7: the light on the liquid would show them as squares.
static float makingSwell(float2 p) {
    float2 cell = floor(p);
    float2 f = fract(p);
    float2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    float corners[4];
    for (int i = 0; i < 4; i++) {
        float2 corner = float2(float(i % 2), float(i / 2));
        float angle = makingHash(cell + corner) * 6.2831853;
        corners[i] = dot(float2(cos(angle), sin(angle)), f - corner);
    }
    return mix(mix(corners[0], corners[1], u.x), mix(corners[2], corners[3], u.x), u.y);
}

/// A slow, liquid surface: its height at a point.
static float makingSurface(float2 p, float clock) {
    float2 pull = float2(makingSwell(p * 1.7 + float2(0.0, clock * 0.5)), makingSwell(p * 1.7 + float2(5.2, -clock * 0.4)));
    return 0.55 * makingSwell(p * 2.6 + pull * 0.9 + float2(clock * 0.7, -clock * 0.5))
        + 0.18 * makingSwell(p * 5.4 + pull * 1.4 + float2(-clock * 0.8, clock * 0.9));
}

/// The making of a card (`CardMaking`). `layer` is the photo as it was taken, and `art` is the card kaasu drew from it,
/// without the number, the name and the dates. `size` is the card's in points, `clock` runs on, `line` is where the line of
/// light is, 0 to 1 across, and `since` is the seconds the making has run, or below 0 while the card is only being read.
///
/// Behind the line the surface turns to liquid metal and sets again as the artwork. What is written on the
/// photo and not on the drawing, which is what is private, comes off as dust and drifts up.
[[stitchable]] half4 cardMaking(
    float2 position, SwiftUI::Layer layer, float2 size, float clock, float line, float since, texture2d<half> art
) {
    constexpr sampler smooth(address::clamp_to_edge, filter::linear);
    float2 uv = position / size;
    float2 p = float2(uv.x * size.x / size.y, uv.y);

    // How long ago the line crossed this point: the same numbers as in `CardMaking`.
    float passed = since < 0.0 ? -1.0 : since - (uv.x + 0.08) / 1.16 * 1.15;
    // The edge of the change is ragged, as a liquid's is.
    float ragged = passed - 0.16 * makingNoise(p * 7.0);
    float liquid = smoothstep(0.0, 0.16, passed) * (1.0 - smoothstep(0.35, 0.95, passed));

    float here = makingSurface(p, clock);
    float2 slope = float2(makingSurface(p + float2(0.02, 0.0), clock) - here,
                          makingSurface(p + float2(0.0, 0.02), clock) - here) / 0.02;
    // The card keeps its own edge while its face moves.
    float edge = min(min(position.x, size.x - position.x), min(position.y, size.y - position.y));
    float2 bent = clamp(position + slope * liquid * 7.0 * smoothstep(0.0, 22.0, edge), float2(0.5), size - 0.5);

    half3 photo = layer.sample(bent).rgb;
    half3 artwork = art.sample(smooth, bent / size).rgb;
    half changed = half(smoothstep(0.06, 0.34, ragged));
    half3 colour = mix(photo, artwork, changed);

    // Light runs over the liquid's slopes, in the card's own colour going to white.
    float shine = pow(saturate(dot(normalize(float3(-slope * 1.1, 1.0)), normalize(float3(-0.5, -0.62, 0.72)))), 7.0);
    colour += (artwork * 0.9h + 0.3h) * half(shine * liquid * 0.75);
    colour *= half(1.0 - liquid * (0.10 - 0.35 * here));

    // Dust. Each grain looks back along its way to where it came from, and is only there if that place had something
    // private on it.
    for (int sheet = 0; sheet < 2; sheet++) {
        float grain = sheet == 0 ? 1.7 : 2.5;
        float rise = max(passed, 0.0) * (sheet == 0 ? 34.0 : 52.0);
        float sway = sin(clock * 3.0 + position.y * 0.09) * 5.0 * saturate(passed);
        float2 from = position + float2(sway, rise);
        float2 cell = floor(from / grain);
        float seed = makingHash(cell + float(sheet) * 17.0);
        float2 middle = (cell + 0.5 + 0.5 * (float2(seed, fract(seed * 57.3)) - 0.5)) * grain;
        // The photo's rim has some of the table in it, which the drawing has not.
        if (middle.y >= size.y - 9.0 || middle.y < 9.0 || middle.x < 9.0 || middle.x >= size.x - 9.0) { continue; }
        half3 was = layer.sample(middle).rgb;
        half3 is = art.sample(smooth, middle / size).rgb;
        // The drawing's colours are a little cleaner than the photo's everywhere. Only a mark differs from place to place.
        float2 beside = float2(middle.x, middle.y - 9.0);
        half3 wasBeside = layer.sample(beside).rgb;
        half3 isBeside = art.sample(smooth, beside / size).rgb;
        float private_ = smoothstep(0.14, 0.36, float(length((was - is) - (wasBeside - isBeside))));
        float life = smoothstep(0.08, 0.2, passed) * (1.0 - smoothstep(0.35 + seed * 0.3, 0.6 + seed * 0.5, passed));
        float dot_ = smoothstep(grain * 0.42, grain * 0.12, length(from - middle));
        colour += (mix(was, half3(1.0h), 0.55h)) * half(private_ * life * dot_ * step(0.45, seed) * 1.1);
    }

    // The line of light, with a glow in the card's colour, longer behind it.
    float from = uv.x - line;
    float behind = since < 0.0 ? 0.045 : (from < 0.0 ? 0.075 : 0.03);
    float strength = since < 0.0 ? 0.55 : 1.0;
    float shown = smoothstep(-0.08, -0.03, line) * (1.0 - smoothstep(1.03, 1.08, line));
    float core = exp(-pow(from / 0.0045, 2.0));
    float glow = exp(-pow(from / behind, 2.0)) * (0.8 + 0.3 * makingNoise(float2(uv.y * 16.0, clock * 8.0)));
    colour += half3(half(core * 0.95 * strength * shown))
        + (artwork * 1.5h + 0.22h) * half(glow * 0.5 * strength * shown);

    return half4(clamp(colour, 0.0h, 1.0h), 1.0h);
}

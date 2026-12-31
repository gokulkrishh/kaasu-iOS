"""The surface of the brass coin on an empty card's page: CoinFaces, for the shader that lights it (App/Card/Coin/Coin.metal).

Both sides are next to each other, the name on the left. Red and green are which way each point leans, as 0.5 + 0.5n with
green up, and blue is how bright the brass is there: rubbed on the high places, dark in the corners. Each side is a height
field: what is struck on it (the name, or a vel), a rim, a ring of beads, a slightly domed field, small knocks, scratches.

    node scripts/art/coin.js && python3 scripts/art/coin.py        (needs numpy, scipy and pillow)
"""
import os

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, gaussian_filter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '../../App/Resources/Assets.xcassets/CoinFaces.imageset/CoinFaces.png')
SIZE = 1024
SHOWN = 384     # pixels a side in the app, where the coin is 100 points wide

yy, xx = np.mgrid[0:SIZE, 0:SIZE]
x = (xx + 0.5) / SIZE * 2 - 1
y = (yy + 0.5) / SIZE * 2 - 1
out = np.hypot(x, y)
round_ = np.arctan2(y, x)
rng = np.random.default_rng(7)


def smooth(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def struck(mask, shoulder, height):
    """Flat on top with rounded shoulders."""
    t = np.clip(distance_transform_edt(mask > 0.5) / shoulder, 0, 1)
    return height * np.sqrt(1 - (1 - t) ** 2)


def middled(mask):
    ys, xs = np.where(mask > 0.5)
    middle = (SIZE - 1) / 2
    return np.roll(mask, (int(round(middle - (ys.min() + ys.max()) / 2)),
                          int(round(middle - (xs.min() + xs.max()) / 2))), (0, 1))


def word():
    """The app's name, as coin.js wrote it."""
    return struck(middled(np.asarray(Image.open(os.path.join(HERE, 'coin-front.png')).convert('L')) / 255.0), 11, 17.0)


def vel():
    """Murugan's spear, after the owner's picture (31 Dec 2026): the leaf, the three lines with the red stone, three
    fluted leaves, a ball, the ringed shaft, shortened so the head is large enough to read, and its foot. Measured on that
    picture in pixels from the tip, `K` of these to one of its, less 40 of the shaft. The shader colours the lines and the stone: `velLines` and
    `velStone` in Coin.metal have these same places."""
    K = 1.7
    TOP = SIZE / 2 - 358
    u = (xx + 0.5 - SIZE / 2) / K       # from the middle line
    v = (yy + 0.5 - TOP) / K            # down from the tip
    high = np.zeros((SIZE, SIZE))

    def shape(points):
        big = Image.new('L', (SIZE, SIZE), 0)
        ImageDraw.Draw(big).polygon([(SIZE / 2 + a * K, TOP + b * K) for a, b in points], fill=255)
        return np.asarray(big) / 255.0

    def curve(p0, p1, p2, p3):
        t = np.linspace(0, 1, 40)[:, None]
        p0, p1, p2, p3 = (np.array(p, float) for p in (p0, p1, p2, p3))
        return (1 - t) ** 3 * p0 + 3 * (1 - t) ** 2 * t * p1 + 3 * (1 - t) * t * t * p2 + t ** 3 * p3

    def mirrored(half):
        half = [tuple(p) for p in half]
        return half + [(-a, b) for a, b in reversed(half)]

    def over(added):
        nonlocal high
        high = np.maximum(high, added)

    # The leaf: a low bevel at its edge, then a slow rise to the ridge down its middle.
    leaf = shape(mirrored(np.concatenate([
        curve((0, 0), (17, 32), (68, 74), (68, 116)), curve((68, 116), (68, 150), (44, 166), (20, 176))])))
    edge = distance_transform_edt(leaf > 0.5)
    over((leaf > 0.5) * (12 + 15 * np.sqrt(1 - (1 - np.clip(edge / 85, 0, 1)) ** 2)))
    high -= 5 * np.exp(-((edge - 11) / 3.0) ** 2) * (leaf > 0.5)

    # Three lines in a frame, and the stone.
    for middle in (97.5, 113, 128.5):
        away = np.hypot(np.clip(np.abs(u) - 33, 0, None), v - middle)
        rim = np.exp(-((away - 7.6) / 1.1) ** 2)
        high += 6 * rim + 3 * (1 - smooth(5.5, 7.6, away))
    away = np.hypot(u, v - 113)
    stone = away < 17.5
    high = np.where(away < 20, high.max() - 1, high)
    high += 9 * np.sqrt(np.clip(1 - (away / 17.5) ** 2, 0, 1)) * stone
    high += 5 * np.exp(-((away - 18.6) / 1.3) ** 2)

    # The leaves under it, fluted, the middle one on top.
    for tilt, wide, long, foot in ((-1, 17, 52, 206), (1, 17, 52, 206), (0, 22, 62, 208)):
        angle = tilt * 1.02
        a = u * np.cos(angle) + (v - foot) * np.sin(angle)
        b = -(-u * np.sin(angle) + (v - foot) * np.cos(angle))
        part = np.clip(b / long, 0, 1)
        half = wide * (0.28 + 0.72 * np.sin(np.clip(part * 1.25, 0, 1) * np.pi / 2)) * np.sqrt(
            np.clip(1 - (np.clip(part - 0.72, 0, 1) / 0.28) ** 2, 0, 1))
        inside = (b > 0) & (b < long) & (np.abs(a) < half)
        round_top = np.sqrt(np.clip(1 - (a / np.maximum(half, 0.01)) ** 2, 0, 1))
        flutes = 3.2 * np.cos(a / np.maximum(half, 0.01) * np.pi * 3.5)
        base = 30 if tilt == 0 else 22
        over(inside * (base * (0.55 + 0.45 * round_top) + flutes * round_top))

    # What was turned on a lathe: how wide it is at each height.
    turned = [(204, 13), (212, 14), (217, 26), (224, 32), (232, 33), (240, 28), (245, 18), (247, 20.5), (264, 20.5),
              (266, 17.5), (368, 17.5), (371, 21), (378, 24), (388, 23.5), (397, 17), (401, 9), (406, 10.5), (412, 10.5),
              (418, 6), (421, 0)]
    half = np.interp(v, [a for a, _ in turned], [b for _, b in turned], left=0, right=0)
    bar = np.abs(u) < half
    thick = np.sqrt(np.clip(half ** 2 - u ** 2, 0, None))
    rings = 2.6 * np.cos((v - 266) / 9.4 * 2 * np.pi) * ((v > 268) & (v < 367)) * np.clip(thick / 9, 0, 1)
    over(bar * (7 + thick * 0.85 + rings))
    return high


def side(high):
    high += 20 * smooth(0.865, 0.895, out)
    step = 2 * np.pi / 64
    nearest = np.round(round_ / step) * step
    bead = np.hypot(x - 0.80 * np.cos(nearest), y - 0.80 * np.sin(nearest))
    high += 11 * np.sqrt(np.clip(1 - (bead / 0.0235) ** 2, 0, 1))
    high += 34 * (1 - out ** 2).clip(0)
    high = gaussian_filter(high, 1.5)

    dirt = np.clip((gaussian_filter(high, 12) - high) / 7 + 0.25, 0, 1)
    knocks = np.zeros((SIZE, SIZE))
    for _ in range(70):
        cx, cy = rng.uniform(0, SIZE, 2)
        wide = rng.uniform(1.2, 3.2)
        knocks -= rng.uniform(0.6, 1.8) * np.exp(-((xx - cx) ** 2 + (yy - cy) ** 2) / (2 * wide * wide))
    lines = Image.new('L', (SIZE, SIZE), 0)
    draw = ImageDraw.Draw(lines)
    for _ in range(120):
        cx, cy = rng.uniform(0, SIZE, 2)
        way, long = rng.uniform(0, np.pi), rng.uniform(15, 120)
        draw.line((cx, cy, cx + long * np.cos(way), cy + long * np.sin(way)), fill=int(rng.uniform(60, 200)), width=1)
    scratches = gaussian_filter(np.asarray(lines) / 255.0, 0.7)
    grain = (gaussian_filter(rng.normal(size=(SIZE, SIZE)), 1.3) * 0.55
             + gaussian_filter(rng.normal(size=(SIZE, SIZE)), 6) * 2.2)
    high = high + knocks - scratches * 0.8 + grain * 0.35

    down, right = np.gradient(high)
    long = np.sqrt(right ** 2 + down ** 2 + 1)
    tone = np.clip(0.5 + gaussian_filter(rng.normal(size=(SIZE, SIZE)), 22) * 9, 0, 1)
    bright = np.clip(1 - 0.75 * dirt, 0, 1) * (0.66 + 0.34 * tone)
    return np.stack([0.5 - 0.5 * right / long, 0.5 + 0.5 * down / long, bright], -1)


both = np.concatenate([side(word()), side(vel())], 1)
picture = Image.fromarray((both * 255 + 0.5).clip(0, 255).astype('uint8'))
picture.resize((SHOWN * 2, SHOWN), Image.LANCZOS).save(OUT, optimize=True)
print(OUT, picture.size)

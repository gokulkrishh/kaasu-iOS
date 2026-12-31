"""The surface of the brass coin on an empty card's page: CoinFaces, for the shader that lights it (App/Card/Coin/Coin.metal).

Both sides are next to each other, the name on the left. Red and green are which way each point leans, as 0.5 + 0.5n with
green up, and blue is how bright the brass is there: rubbed on the high places, dark in the corners. Each side is a height
field: what is struck on it (coin.js draws that), a rim, a ring of beads, a slightly domed field, small knocks, scratches.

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


def side(name):
    mask = middled(np.asarray(Image.open(os.path.join(HERE, name)).convert('L')) / 255.0)
    high = struck(mask, 11, 17.0)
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


both = np.concatenate([side('coin-front.png'), side('coin-back.png')], 1)
picture = Image.fromarray((both * 255 + 0.5).clip(0, 255).astype('uint8'))
picture.resize((SHOWN * 2, SHOWN), Image.LANCZOS).save(OUT, optimize=True)
print(OUT, picture.size)

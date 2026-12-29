"""Draws kaasu's app icon: the wallet close up, with three plain cards in it and காசு pressed into the leather.

    python3 scripts/art/icon.py            writes AppIcon.png into the app's asset catalog
    python3 scripts/art/icon.py out/       also writes sheet.png into out/: the icon at the Home Screen's sizes

The leather and the thread are leather.py's, drawn closer: the icon is a wallet 160 points across where the app's is
358. Its stitches are a little smaller than the app's and its word is small, low on the leather as on the app's wallet
(owner, 29 Dec 2026: "stich is too tall. make it smaller", "text here should be small too"). The front's lower
corners are the Home Screen's own corner, so the stitching runs alongside the icon's edge.

The cards have only their colours, with no bank's name or mark, so the icon carries nobody's logo. The picture is
square with nothing see-through: iOS cuts the corners itself.

It reads stamp-icon.png, the Tamil word, which stamp.js draws. Needs numpy, scipy and pillow.
"""

import os
import sys

import numpy as np
from PIL import Image, ImageDraw

import leather as art

SIDE = 160  # the icon, in points
SCALE = 7  # pixels a point while drawing; the picture is then brought down to 1024
CORNER = 0.2237 * SIDE  # the Home Screen's corner
POCKET = 92  # the front's height: it covers the lower part of the icon
MOUTH = (88, 15)  # the mouth's width and depth
CARD = dict(width=138, height=87, corner=7, first=19, step=16)
# The word is larger here than on the app's wallet, and pressed harder, so it can still be made out on a Home Screen.
WORD = dict(picture='stamp-icon.png', up=30, wide=44, press=1.6, dark=0.42)
# The same calf, seen closer, so its grain is kept a little shallower, and the face rises less and sooner: the icon's
# wallet is less than half as wide. It is drawn new: on a Home Screen the app's wear is too fine to see, and this
# close its scratches would be out of scale.
LOOK = dict(art.LEATHER, grain=0.8, swell=2.2, reach=20, wear=0)
# The app's stitches, a little smaller and closer together.
THREAD = dict(art.THREAD, pitch=7.2, width=1.35)


def blend(stops):
    """A colour for each place across a card, from a list of (place, colour)."""
    places = [place for place, _ in stops]
    return lambda u, v: np.stack([np.interp(u, places, [colour[i] for _, colour in stops]) for i in range(3)], -1)


def dark_with_gold(u, v):
    """Near black, with a slanted gold end."""
    gold = np.array([176, 130, 46.0]) + np.array([70, 64, 52.0]) * np.exp(-((u - 0.91) / 0.09) ** 2)[..., None]
    turn = art.smooth(-0.002, 0.002, u - 0.71 - 0.19 * v)[..., None]
    return np.array([48, 33, 23.0]) * (1 - turn) + gold * turn


CARDS = [
    dark_with_gold,
    blend([(0, (27, 84, 146)), (1, (52, 148, 216))]),
    blend([(0, (226, 88, 44)), (0.28, (240, 140, 52)), (0.5, (196, 62, 96)), (0.7, (84, 48, 146)), (1, (34, 66, 164))]),
]


def card(paint):
    """One card: its colours, a soft band of light across it, and its top edge catching the lamp."""
    w, h = CARD['width'] * SCALE, CARD['height'] * SCALE
    y, x = np.mgrid[0:h, 0:w] / SCALE  # points
    colour = paint(x / CARD['width'], y / CARD['height'])
    band = np.exp(-((x * 0.8 + y - CARD['width'] * 0.42) / 14) ** 2)[..., None]
    colour += (255 - colour) * band * 0.20
    edge = np.clip(1 - np.abs(y - 0.5) / 0.5, 0, 1)[..., None]
    colour += (255 - colour) * edge * 0.45
    corners = Image.new('L', (w * 2, h * 2))
    ImageDraw.Draw(corners).rounded_rectangle([0, 0, w * 2 - 1, h * 2 - 1], CARD['corner'] * SCALE * 2, fill=255)
    picture = Image.fromarray(np.clip(colour, 0, 255).astype('uint8')).convert('RGBA')
    picture.putalpha(corners.resize((w, h), Image.LANCZOS))
    return picture


def icon():
    side = SIDE * SCALE
    # The back of the wallet fills the square: the lining, in the wallet's own shade.
    back, _ = art.finish(art.leather(
        h=SIDE, top=CORNER, bottom=CORNER, scoop=0, front=False, seed=30, width=SIDE, scale=SCALE, look=LOOK,
    ))
    canvas = back.convert('RGB').convert('RGBA')

    left = (SIDE - CARD['width']) // 2 * SCALE
    for index, paint in enumerate(CARDS):
        piece = card(paint)
        at = (left, (CARD['first'] + index * CARD['step']) * SCALE)
        art.shadow_of(canvas, piece, at, -1.1, 2.2, 0.62, SCALE)
        canvas.alpha_composite(piece, at)

    front, _ = art.finish(art.leather(
        h=POCKET, top=2, bottom=CORNER, scoop=MOUTH[1], seed=1, width=SIDE, scale=SCALE, mouth=MOUTH[0], word=WORD,
        look=LOOK, thread=THREAD,
    ))
    at = (0, side - POCKET * SCALE)
    art.shadow_of(canvas, front, at, -1.4, 1.9, 0.66, SCALE)
    # The front runs off the icon's sides and bottom, so it is laid whole: its own edge is what iOS cuts along.
    canvas.paste(front.convert('RGB'), at, front.getchannel('A').point(lambda value: 255 if value > 0 else 0))
    canvas.alpha_composite(front, at)
    return canvas.convert('RGB').resize((1024, 1024), Image.LANCZOS)


def cut(picture, size):
    """The icon as the Home Screen shows it, near enough: iOS's corner is close to this curve."""
    big = picture.resize((size * 4, size * 4), Image.LANCZOS) if size * 4 < picture.width else picture
    n = big.width
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1
    inside = (np.abs(x) ** 5 + np.abs(y) ** 5) <= 1
    big = big.convert('RGBA')
    big.putalpha(Image.fromarray((inside * 255).astype('uint8')))
    return big.resize((size, size), Image.LANCZOS)


def sheet(picture):
    """The icon large, and at the sizes it is seen: 180 and 120 pixels on a Home Screen, 87 in Settings, 60 in a list.

    A dark page stands in for a dark Home Screen.
    """
    page = Image.new('RGB', (1500, 1064), (18, 18, 20))
    large = cut(picture, 1024)
    page.paste(large, (20, 20), large)
    y = 20
    for size in (360, 180, 120, 87, 60):
        small = cut(picture, size)
        page.paste(small, (1090, y), small)
        y += size + 28
    return page


def main():
    picture = icon()
    picture.save(os.path.join(art.ASSETS, 'AppIcon.appiconset', 'AppIcon.png'), optimize=True)
    if len(sys.argv) > 1:
        os.makedirs(sys.argv[1], exist_ok=True)
        sheet(picture).save(os.path.join(sys.argv[1], 'sheet.png'))


if __name__ == '__main__':
    main()

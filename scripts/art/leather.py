"""Draws kaasu's wallet: tan saddle calf with small white stitches (owner, 29 Dec 2026).

    python3 scripts/art/leather.py            writes the four pictures into the app's asset catalog
    python3 scripts/art/leather.py out/       also writes pictures to look at into out/

What it writes, each at 3 pixels a point:

    WalletPocket   the front of the wallet, 358 by 208 points
    WalletBack     the lining behind the cards, 358 by 120
    WalletBumps    the front's surface, for the light that moves (App/Design/Shaders.metal): red and green are which
                   way each point leans, as 0.5 + 0.5n, and blue is how much it shines
    LaunchWallet2  the empty wallet, as the launch picture: what the splash starts from. Its colours are stored for
                   the launch screen only (`unconverted`), and its name has a number that goes up with every change
                   to it (`LAUNCH`)

The leather is a height field, as a hide is: grain cells with fine creases between them, pores, the face rising from
the seam over the cards inside, the rolled edge, the hot crease, the seam drawn down by the thread, the pressed word.
It is lit in
two steps. `leather` gives it its colour and the soft light from the upper left. `finish` adds the shine, worked out
from WalletBumps exactly as the app's shader works it out, so the app can take that shine off and put it back where a
turn of the wallet moves it.

The stitches are small and separate, with a gap between them (owner: "i like this one more gap and small stich").
Each is modelled, not painted: a short length of waxed linen thread that comes up out of one hole, lies over the
leather and goes down into the next. The leather dimples round each hole, the thread throws a shadow, and its surface
goes into WalletBumps so it catches the light as the wallet turns.

It reads stamp.png, the Tamil word, which stamp.js draws. Needs numpy, scipy and pillow. Nothing here is copied from
a maker's product or photo: no logo, no signature stitch.

icon.py draws the app icon with the same leather and thread, so every size here can be given: a piece's width, how
many pixels a point it is drawn at, its mouth, the thread, and the word's size and place.
"""

import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import distance_transform_edt, gaussian_filter
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(HERE, '../../App/Resources/Assets.xcassets')

S = 4  # pixels a point while drawing
T = 2  # the thread is drawn this many times finer again
W, H = 358, 208  # the front, in points
BACK = 120  # the lining's height
LIP = 2.6  # how much of the back layer shows under the front one
EDGE_UNDER = (56, 27, 17)  # that layer's colour: `WalletEdge` in the app

# The soft light, from the upper left.
LAMP = np.array([-0.34, -0.60, 0.72])

# The shine, which `leatherLight` in App/Design/Shaders.metal repeats number for number: change both together.
# `centre` is where a flat, level piece would mirror the lamp, in parts of the piece's width and height (so it is
# above and left of the wallet); `reach` is how fast the light leaves that mirror angle across the piece; each lobe is
# how tight it is and how bright; `colour` is the lamp's.
SHEEN = dict(centre=(0.26, -0.08), reach=(0.95, 0.56), lobes=((11.0, 0.22), (70.0, 0.26)), colour=(255, 214, 168))
# The soft light's window: its middle and its size, in parts of the piece. The shader moves this too.
WINDOW = dict(centre=(0.33, 0.16), size=(0.42, 0.60), floor=0.80, gain=0.34)

# The launch picture's name, which App/Info.plist gives to iOS. iOS goes on showing a launch picture it has shown
# before, even after the app is replaced, until the name changes. So the number goes up with every change to the
# picture: rename its folder and file in the asset catalog, and change this and Info.plist's UIImageName.
LAUNCH = 'LaunchWallet2'
# sRGB to Display P3, for colours in linear light.
TO_P3 = np.array([[0.8224621, 0.1775380, 0.0], [0.0331941, 0.9668058, 0.0], [0.0170827, 0.0723974, 0.9105199]])

LEATHER = dict(
    base=(146, 78, 42), dark=(92, 43, 20), edge=(70, 34, 22), inner=(148, 84, 46),
    grain=1.0,  # how deep the grain is
    swell=3.4,  # how far the face rises over the cards inside, in points
    reach=32,  # how far in from the seam that rise takes: most of it is done by twice this
    age=0.9,  # how much the edges and corners have darkened
)

# The stitches: small, slanted, with a gap between them. Linen thread, waxed.
THREAD = dict(
    colour=(232, 222, 200),  # unbleached linen
    pitch=8.4,  # from one stitch to the next, in points
    length=0.62,  # from the hole a stitch comes out of to the hole it goes into, as a part of the pitch
    width=1.45,  # the thread's thickness
    slant=19,  # how far each stitch leans from the seam's line, in degrees, as an awl leaves it
    inset=9.6,  # the seam's distance from the edge
)


def noise(sigma, seed, shape, stretch=1.0):
    field = gaussian_filter(np.random.default_rng(seed).standard_normal(shape), (sigma, sigma * stretch))
    field -= field.mean()
    return field / field.std()


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def outline(h, top, bottom, scoop, width=W, mouth=184):
    """The piece's edge, clockwise from the top left: rounded corners, and a scooped mouth in the top if asked."""

    def arc(cx, cy, r, a0, a1):
        a = np.radians(np.linspace(a0, a1, 24))
        return np.c_[cx + r * np.cos(a), cy + r * np.sin(a)]

    parts = [arc(top, top, top, 180, 270)]
    if scoop:
        x = np.linspace(-mouth / 2, mouth / 2, 160)
        parts.append(np.c_[width / 2 + x, scoop * np.cos(np.pi * x / mouth) ** 2])
    parts += [arc(width - top, top, top, 270, 360), arc(width - bottom, h - bottom, bottom, 0, 90),
              arc(bottom, h - bottom, bottom, 90, 180)]
    points = np.concatenate(parts)
    return np.vstack([points, points[:1]])


def resample(curve, step):
    along = np.r_[0, np.cumsum(np.hypot(*np.diff(curve, axis=0).T))]
    at = np.linspace(0, along[-1], int(along[-1] / step), endpoint=False)
    return np.c_[np.interp(at, along, curve[:, 0]), np.interp(at, along, curve[:, 1])]


def coverage(points, h, width=W, scale=S):
    big = Image.new('L', (width * scale * 3, h * scale * 3))
    ImageDraw.Draw(big).polygon([tuple(p * scale * 3) for p in points], fill=255)
    return np.asarray(big.resize((width * scale, h * scale), Image.LANCZOS)) / 255.0


def shrink(field):
    """From the thread's finer grid to the leather's, averaging."""
    h, w = field.shape[0] // T, field.shape[1] // T
    return field.reshape(h, T, w, T, *field.shape[2:]).mean(axis=(1, 3))


def finer(field):
    """The leather's grid, repeated onto the thread's finer one."""
    return np.repeat(np.repeat(field, T, axis=0), T, axis=1)


def cells(shape, scale, size, seed, stretch=1.0, bend=None):
    """A hide's grain: the surface divided into small uneven cells, as skin is.

    Returns, for each pixel, how far it is from the nearest line between two cells and how far from its own cell's
    middle, both in parts of a cell, and a number for the cell it is in. `size` is a cell's width in points, `stretch`
    how much wider than tall, and `bend` moves the pattern about so the cells do not sit in rows.
    """
    rows, columns = shape[0] / scale / size, shape[1] / scale / (size * stretch)
    rng = np.random.default_rng(seed)
    gx, gy = np.meshgrid(np.arange(-3, columns + 4), np.arange(-3, rows + 4))
    middles = np.c_[gx.ravel(), gy.ravel()] + rng.uniform(-0.5, 0.5, (gx.size, 2))
    yy, xx = np.mgrid[0:shape[0], 0:shape[1]]
    qx, qy = (xx + 0.5) / scale / (size * stretch), (yy + 0.5) / scale / size
    if bend is not None:
        qx, qy = qx + bend[0], qy + bend[1]
    away, which = cKDTree(middles).query(np.c_[qx.ravel(), qy.ravel()], k=2, workers=-1)
    apart = np.linalg.norm(middles[which[:, 0]] - middles[which[:, 1]], axis=1)
    line = (away[:, 1] ** 2 - away[:, 0] ** 2) / (2 * apart)
    return line.reshape(shape), away[:, 0].reshape(shape), which[:, 0].reshape(shape)


def grain(shape, scale, seed):
    """The grain's height, in points, and how much of each pixel is a crease or a pore.

    Calf this smooth has small cells with hair-fine creases between them, finer wrinkles inside those, and pores in
    loose groups. The cells here are about 1.45 points across, a little under 0.4 mm on the phone, which is coarser
    than the hide's own so that they can be made out. None of it is even: some patches are closer grained than others.
    """
    g = scale / S
    rng = np.random.default_rng(seed + 40)
    bend = (0.55 * noise(18 * g, seed + 11, shape), 0.55 * noise(18 * g, seed + 12, shape))
    patchy = smooth(-1.6, 1.4, noise(34 * g, seed + 13, shape))  # 0 where the hide is smoother
    line, middle, which = cells(shape, scale, 1.45, seed + 14, 1.22, bend)
    level = rng.normal(0, 1, which.max() + 1)[which]
    deep = 0.55 + 0.45 * rng.uniform(0, 1, which.max() + 1)[which]
    crease = (1 - smooth(0.0, 0.17, line)) * deep
    fine_line, _, _ = cells(shape, scale, 0.70, seed + 15, 1.15, (bend[0] * 2.0, bend[1] * 2.0))
    wrinkle = 1 - smooth(0.0, 0.24, fine_line)

    # Pores: tiny pits, more of them where the hide is closer grained.
    chance = 0.0035 / g ** 2 * (0.35 + 0.65 * patchy)
    pits = (rng.uniform(0, 1, shape) < chance).astype(float)
    pore = np.clip(gaussian_filter(pits, 0.95 * g) * (2 * np.pi * (0.95 * g) ** 2), 0, 1)

    strength = 0.62 + 0.38 * patchy
    height = strength * (-0.050 * crease - 0.016 * wrinkle + 0.022 * (1 - np.clip(middle / 0.6, 0, 1) ** 2)
                         + 0.008 * level) - 0.05 * pore
    height += 0.010 * noise(1.1 * g, seed + 16, shape)  # the nap: what is left when the grain is too fine to see
    marks = np.clip(strength * (crease + 0.45 * wrinkle) + 0.9 * pore, 0, 1)
    return gaussian_filter(height, 0.55 * g), gaussian_filter(marks, 0.5 * g), level


def seam(h, bottom, width=W, thread=THREAD):
    """Where the stitches go: down the left side, round the bottom and up the right, a step in from the edge.

    They are evenly spaced, each leans the same way along the seam, and no two are quite alike, as from a hand.
    Returns each stitch as the hole it comes out of, the hole it goes into and how light it is.
    """
    inset = thread['inset']
    r = bottom - inset
    q = np.linspace(0, np.pi / 2, 14)
    line = np.vstack([
        [inset, 7.5],
        np.c_[inset + r - r * np.cos(q), h - inset - r + r * np.sin(q)],
        np.c_[width - inset - r + r * np.sin(q), h - inset - r + r * np.cos(q)],
        [width - inset, 7.5],
    ])
    step = 0.25
    points = resample(line, step)
    count = int(round(len(points) * step / thread['pitch']))
    rng = np.random.default_rng(4)
    lean = np.radians(thread['slant'])
    result = []
    for index in range(count):
        i = int(round((index + 0.5) * len(points) / count))
        along = points[min(i + 4, len(points) - 1)] - points[max(i - 4, 0)]
        along /= np.linalg.norm(along)
        angle = lean + rng.normal(0, 0.035)
        way = np.array([along[0] * np.cos(angle) + along[1] * np.sin(angle),
                        -along[0] * np.sin(angle) + along[1] * np.cos(angle)])
        half = thread['pitch'] * thread['length'] / 2 * (1 + rng.normal(0, 0.03))
        middle = points[i] + rng.normal(0, 0.06, 2)
        result.append((middle - way * half, middle + way * half, 1 + rng.normal(0, 0.02)))
    return result


def stitches(h, window, bottom=14, width=W, scale=S, thread=THREAD):
    """The thread, on a grid T times finer than the leather's.

    A stitch is one round thread, waxed and pulled tight: it rises out of its hole, lies a little into the leather
    along its middle, and goes down into the next hole, so it looks like a grain of rice and not a bar. Returns, on
    the leather's grid: the thread's colour times how much of each pixel it covers, that cover, how far it stands
    above the leather, which way its surface leans, the shadow it throws, the holes, and how far the leather is
    pulled down round them.
    """
    k = scale * T
    g = scale / S
    shape = (h * k, width * k)
    radius = thread['width'] / 2
    height = np.full(shape, -9.0)
    lean_x, lean_y = np.zeros(shape), np.zeros(shape)
    tone = np.ones(shape)
    hole = np.zeros(shape)
    dip = np.zeros(shape)
    bed = np.zeros(shape)
    for start, end, shade in seam(h, bottom, width, thread):
        vector = end - start
        length = np.linalg.norm(vector)
        way = vector / length
        side = np.array([-way[1], way[0]])
        pad = 3.4
        x0, x1 = int((min(start[0], end[0]) - pad) * k), int((max(start[0], end[0]) + pad) * k) + 1
        y0, y1 = int((min(start[1], end[1]) - pad) * k), int((max(start[1], end[1]) + pad) * k) + 1
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, shape[1]), min(y1, shape[0])
        yy, xx = np.mgrid[y0:y1, x0:x1]
        px, py = (xx + 0.5) / k - (start[0] + end[0]) / 2, (yy + 0.5) / k - (start[1] + end[1]) / 2
        along = px * way[0] + py * way[1]
        across = px * side[0] + py * side[1]
        part = np.abs(along) / (length / 2)  # 0 at the stitch's middle, 1 over each hole

        # The thread's middle line: just proud of the leather in the middle, diving steeply at each hole.
        axis = radius * (0.34 - 2.6 * part ** 2.4)
        fall = -radius * 2.6 * 2.4 * part ** 1.4 / (length / 2) * np.sign(along)
        # Round, pressed a little flat. Two plies twisted together show as soft ridges winding round it.
        inside = np.abs(across) < radius
        body = 0.84 * np.sqrt(np.clip(radius ** 2 - across ** 2, 0, None))
        roll = -0.84 * across / np.sqrt(np.clip(radius ** 2 - across ** 2, 0.02 * radius ** 2, None))
        wind = 2 * np.pi * (along / (1.3 * thread['width']) - 0.55 * across / thread['width'])
        ridge = 0.09 * radius * np.cos(wind)
        ridge_along = -0.09 * radius * np.sin(wind) * 2 * np.pi / (1.3 * thread['width'])
        z = np.where(inside & (part < 1.1), axis + body + ridge, -9.0)
        top = z > height[y0:y1, x0:x1]
        # Which way the thread's surface leans, as a slope along x and along y.
        slope_along, slope_across = fall + ridge_along, np.clip(roll, -2.6, 2.6)
        lean_x[y0:y1, x0:x1] = np.where(top, slope_along * way[0] + slope_across * side[0], lean_x[y0:y1, x0:x1])
        lean_y[y0:y1, x0:x1] = np.where(top, slope_along * way[1] + slope_across * side[1], lean_y[y0:y1, x0:x1])
        tone[y0:y1, x0:x1] = np.where(top, shade, tone[y0:y1, x0:x1])
        height[y0:y1, x0:x1] = np.maximum(height[y0:y1, x0:x1], z)

        # The thread beds into the leather along its length.
        lying = np.exp(-(across / 1.05) ** 2) * (1 - smooth(0.75, 1.15, part))
        bed[y0:y1, x0:x1] = np.maximum(bed[y0:y1, x0:x1], lying)
        # The hole at each end, and the leather pulled down into it.
        for a in (along + length / 2, along - length / 2):
            hole[y0:y1, x0:x1] = np.maximum(hole[y0:y1, x0:x1], np.exp(-(a / 0.62) ** 2 - (across / 0.62) ** 2))
            dip[y0:y1, x0:x1] = np.maximum(dip[y0:y1, x0:x1], np.exp(-(a / 1.35) ** 2 - (across / 1.25) ** 2))

    # The thread shows where it stands above the leather, which is lower round each hole.
    ground = -0.62 * dip - 0.20 * bed
    above = height - ground
    cover = smooth(0.0, 0.10, above)
    proud = np.clip(above, 0, None) * cover

    n = 1 / np.sqrt(lean_x ** 2 + lean_y ** 2 + 1)
    nx, ny = -lean_x * n, -lean_y * n
    facing = (nx * LAMP[0] + ny * LAMP[1] + n * LAMP[2]) / LAMP[2]
    # Linen is matt, so the light wraps round it.
    lit = 0.42 + 0.58 * np.clip((facing + 0.35) / 1.35, 0, 1.0)
    # Darker where it meets the leather and where it goes under.
    low = 0.60 + 0.40 * smooth(0.0, 0.8 * radius, proud)
    fibre = 1 + 0.06 * noise(0.8 * g, 71, shape)
    # The side turned from the lamp is lit by the leather beside it, so its shade is warm.
    warmth = np.clip(1.0 - lit, 0, 1)[..., None] * np.array([0.0, 0.12, 0.26])
    colour = np.array(thread['colour'], float) * (lit * low * fibre * tone)[..., None] * (1 - warmth)
    colour = colour * light(finer(window))[..., None]

    # The thread's shadow on the leather: a point is in shadow if, looking towards the lamp, the thread stands
    # higher than the lamp's ray.
    flat = np.hypot(LAMP[0], LAMP[1])
    rise = LAMP[2] / flat
    shadow = np.zeros(shape)
    for t in np.arange(0.08, 1.3, 0.08):
        dx, dy = int(round(t * LAMP[0] / flat * k)), int(round(t * LAMP[1] / flat * k))
        ahead = np.roll(proud, (-dy, -dx), axis=(0, 1))
        shadow = np.maximum(shadow, smooth(0.0, 0.2, ahead - t * rise))
    shadow = gaussian_filter(shadow, 1.3 * g)
    # And the closeness of thread to leather, with no lamp in it.
    near = gaussian_filter(cover, 2.0 * g)

    return dict(
        colour=shrink(colour * cover[..., None]), cover=shrink(cover), height=shrink(proud),
        lean=(shrink(nx * cover), shrink(ny * cover)), shadow=shrink(shadow), near=shrink(near),
        hole=shrink(hole * (1 - cover)), dip=shrink(dip), bed=shrink(bed),
    )


def light(window):
    """How bright the soft light makes a point, from how far into its window the point is."""
    return WINDOW['floor'] + WINDOW['gain'] * window


# The word pressed into the wallet: its picture, how far its middle sits above the bottom edge, how wide its ink is
# (None: as drawn, at the wallet's 4 pixels a point), how deep it is pressed and how much darker the pressed leather is.
WORD = dict(picture='stamp.png', up=28.4, wide=None, press=1.15, dark=0.26)



def leather(h=H, top=5, bottom=14, scoop=22, front=True, seed=1, width=W, scale=S, mouth=184, word=WORD,
            look=LEATHER, thread=THREAD):
    """One piece of leather under the soft light, before its shine.

    Returns its colour, how much of each pixel it covers, which way its surface leans and how much it shines.
    `finish` turns those into the picture and, for the front, WalletBumps.
    """
    m = look
    g = scale / S  # blurs and grain are given in the wallet's own pixels
    edge_line = outline(h, top, bottom, scoop, width, mouth)
    alpha = coverage(edge_line, h, width, scale)
    inward = distance_transform_edt(np.pad(alpha > 0.5, 1))[1:-1, 1:-1] / scale  # points in from the edge
    yy, xx = np.mgrid[0:h * scale, 0:width * scale] / scale
    shape = (h * scale, width * scale)
    cloud, pull = noise(130 * g, seed + 2, shape), noise(26 * g, seed + 3, shape, 2.4)
    skin, marks, level = grain(shape, scale, seed)

    u = (xx / width - WINDOW['centre'][0]) / WINDOW['size'][0]
    v = (yy / h - WINDOW['centre'][1]) / WINDOW['size'][1]
    window = np.exp(-(u * u + v * v))

    # The shape of the piece, in points of height: the rolled, burnished edge, and a hide's own slight unevenness.
    form = -2.6 * np.exp(-inward / 1.5) + 0.16 * noise(52 * g, seed + 5, shape) + 0.10 * pull
    pressed = np.zeros(shape)
    stitch = None
    if front:
        form -= 0.75 * np.exp(-((inward - 5.2) / 0.42) ** 2)  # the hot crease
        # The leather drawn down along the seam, which runs round the sides and the bottom but not along the mouth.
        roof = scoop * np.cos(np.pi * np.clip((xx - width / 2) / mouth, -0.5, 0.5)) ** 2
        form -= 0.42 * np.exp(-((inward - thread['inset']) / 1.9) ** 2) * smooth(6, 18, yy - roof)
        # The cards inside lift the face. Leather this thick doesn't show their edge: it rises from the seam at the
        # sides and the bottom, levels off well inside, and no two places rise quite alike. A rise that kept to the
        # cards' outline read as a panel set into the face, most of all when the light moved.
        sides = width / 2 - thread['inset'] - np.abs(xx - width / 2)
        foot = h - thread['inset'] - yy
        risen = [1 - np.exp(-(np.clip(inside, 0, None) / m['reach']) ** 1.5) for inside in (sides, foot)]
        form += m['swell'] * risen[0] * risen[1] * (1 + 0.10 * np.clip(cloud, -1.5, 1.5))

        stamp = Image.open(os.path.join(HERE, word['picture'])).convert('L')
        if word['wide']:
            left, _, right, _ = stamp.point(lambda value: 255 if value > 64 else 0).getbbox()
            by = word['wide'] * scale / (right - left)
            stamp = stamp.resize((round(stamp.width * by), round(stamp.height * by)), Image.LANCZOS)
        stamp = np.asarray(stamp) / 255.0
        rows, columns = np.where(stamp > 0.25)
        # The word's middle sits this far above the bottom edge, in the middle of the width.
        y = int(round((h - word['up']) * scale - (rows.min() + rows.max()) / 2))
        x = int(round(width * scale / 2 - (columns.min() + columns.max()) / 2))
        pressed[y:y + stamp.shape[0], x:x + stamp.shape[1]] = stamp
        form -= word['press'] * gaussian_filter(pressed, 1.6 * g)
        stitch = stitches(h, window, bottom, width, scale, thread)
        form -= gaussian_filter(0.62 * stitch['dip'] + 0.20 * stitch['bed'], 0.8 * g)

    # A hot stamp and a burnisher both flatten the grain.
    flat = np.clip(gaussian_filter(pressed, 1.0 * g) + (1 - smooth(1.6, 3.6, inward)), 0, 1)
    height = form + m['grain'] * skin * (1 - 0.85 * flat)
    marks = marks * (1 - 0.85 * flat)

    gy, gx = np.gradient(gaussian_filter(height, 0.6 * g) * scale)
    k = 0.62
    n = 1 / np.sqrt((gx * k) ** 2 + (gy * k) ** 2 + 1)
    nx, ny = -gx * k * n, -gy * k * n
    diffuse = np.clip(nx * LAMP[0] + ny * LAMP[1] + n * LAMP[2], 0, 2) / LAMP[2]
    # What sits in a hollow sees less of the light: the creases, the seam, the foot of the swell.
    hollow = np.clip(gaussian_filter(form, 5 * g) - form, 0, None)

    base, dark, edge = (np.array(m[name], float) for name in ('inner' if not front else 'base', 'dark', 'edge'))
    corners = np.hypot(np.minimum(xx, width - xx), h - yy)
    age = np.clip(0.10 + 0.09 * cloud + 0.05 * pull + 0.55 * np.exp(-inward / 13) + 0.35 * np.exp(-corners / 34), 0, 1)
    age = age * (m['age'] if front else 0.5)
    colour = base * (1 - age[..., None]) + dark * age[..., None]
    # Dye sits deeper in the creases and pores, and no two cells took it quite alike.
    colour *= ((1 - 0.09 * marks) * (1 + 0.012 * level * (1 - flat)))[..., None]
    burnish = (1 - smooth(2.3, 3.4, inward))[..., None] * (1 if front else 0.8)
    colour = colour * (1 - burnish) + edge * burnish
    colour *= ((light(window) - 0.10 * (yy / h)) * np.clip(diffuse, 0.3, 1.6) * (1 - 0.30 * np.clip(hollow, 0, 1)))[
        ..., None]

    # How much each point shines: the open grain less than the smooth tops, the burnished edge most.
    gloss = (0.72 + 0.10 * np.clip(cloud, -1.5, 1.5)) * (1 - 0.55 * marks)
    gloss = np.clip(gloss * (1 - burnish[..., 0]) + 1.0 * burnish[..., 0] + 0.12 * gaussian_filter(pressed, g), 0, 1)

    if front:
        colour *= (1 - word['dark'] * gaussian_filter(pressed, 1.0 * g))[..., None]
        # The holes, the thread's shadow and the shade close to it, and then the thread itself on top.
        cover = stitch['cover']
        colour *= (1 - 0.86 * np.clip(stitch['hole'] * 1.25, 0, 1))[..., None]
        colour *= (1 - 0.50 * stitch['shadow'] * (1 - cover))[..., None]
        colour *= (1 - 0.10 * np.clip(stitch['near'] * 1.7 - cover, 0, 1))[..., None]
        colour = colour * (1 - cover[..., None]) + stitch['colour']
        nx, ny = nx * (1 - cover) + stitch['lean'][0], ny * (1 - cover) + stitch['lean'][1]
        gloss = gloss * (1 - cover) * (1 - np.clip(stitch['hole'] * 1.25, 0, 1)) + 0.14 * cover
    else:
        colour *= 0.62  # the lining sits in the wallet's own shade
        gloss *= 0.5
    return dict(colour=colour, alpha=alpha, lean=(nx, ny), gloss=gloss)


def sheen(lean_x, lean_y, moved=(0.0, 0.0)):
    """How much of the lamp each point mirrors to the eye. `leatherLight` in Shaders.metal is the same sum.

    `moved` is how far a turn of the wallet has carried the lamp's mirror point, in parts of the piece.
    """
    rows, columns = lean_x.shape
    yy, xx = np.mgrid[0:rows, 0:columns]
    ax, ay = (xx + 0.5) / columns, (yy + 0.5) / rows
    hx = (SHEEN['centre'][0] + moved[0] - ax) * SHEEN['reach'][0]
    hy = (SHEEN['centre'][1] + moved[1] - ay) * SHEEN['reach'][1]
    by = 1 / np.sqrt(hx * hx + hy * hy + 1)
    lean_z = np.sqrt(np.clip(1 - lean_x ** 2 - lean_y ** 2, 0, None))
    catches = np.clip((lean_x * hx + lean_y * hy + lean_z) * by, 0, 1)
    return sum(weight * catches ** tight for tight, weight in SHEEN['lobes'])


def finish(piece, size=None, moved=(0.0, 0.0)):
    """The piece's picture, with its shine, and its surface as WalletBumps: lean in red and green, shine in blue.

    The shine is worked out from the bumps as they are stored, at the picture's own size, so the app's shader, which
    has only that picture, gets the same answer.
    """
    rows, columns = piece['alpha'].shape
    size = size or (columns, rows)

    def sized(field):
        return np.asarray(Image.fromarray(field.astype('float32'), 'F').resize(size, Image.LANCZOS), float)

    colour = np.dstack([sized(piece['colour'][..., c]) for c in range(3)])
    alpha = np.clip(sized(piece['alpha']), 0, 1)
    stored = np.dstack([np.clip(sized(piece['lean'][0]) * 0.5 + 0.5, 0, 1),
                        np.clip(sized(piece['lean'][1]) * 0.5 + 0.5, 0, 1), np.clip(sized(piece['gloss']), 0, 1)])
    stored = np.round(stored * 255).astype('uint8')
    lean_x, lean_y, gloss = stored[..., 0] / 255 * 2 - 1, stored[..., 1] / 255 * 2 - 1, stored[..., 2] / 255
    colour = colour + (gloss * sheen(lean_x, lean_y, moved))[..., None] * np.array(SHEEN['colour'], float)
    picture = Image.fromarray(np.dstack([np.clip(colour, 0, 255), alpha * 255]).astype('uint8'))
    return picture, Image.fromarray(stored)


def lip(size, pocket, scale):
    """The back layer where it shows under the front one: only under its lower part, so none shows in the mouth."""
    big = 4
    cover = Image.new('L', (size[0] * big, size[1] * big), 0)
    top, bottom = (pocket + 60 + LIP) * scale * big, (pocket + H + LIP) * scale * big
    draw = ImageDraw.Draw(cover)
    draw.rounded_rectangle([0, top - 60 * scale * big, size[0] * big - 1, bottom], 14 * scale * big, fill=255)
    draw.rectangle([0, 0, size[0] * big, top], fill=0)
    layer = Image.new('RGBA', size, EDGE_UNDER + (255,))
    layer.putalpha(cover.resize(size, Image.LANCZOS))
    return layer


def shadow_of(canvas, piece, at, down, blur, strength, scale=S):
    """Darkens the canvas round a piece laid at `at`: its shape, blurred, moved `down` points."""
    pad = 80 * scale
    spread = Image.new('L', (piece.width + pad * 2, piece.height + pad * 2))
    spread.paste(piece.getchannel('A'), (pad, pad))
    spread = spread.filter(ImageFilter.GaussianBlur(blur * scale)).point(lambda value: int(value * strength))
    cover = Image.new('L', canvas.size)
    cover.paste(spread, (at[0] - pad, at[1] - pad + int(down * scale)))
    layer = Image.new('RGBA', canvas.size)
    layer.putalpha(cover)
    canvas.alpha_composite(layer)


def scene(front, back, cards, step, scale=3):
    """The wallet with its cards on black, to look at: `step` points of each card showing."""
    left, top = 30, 26
    gap = step + 16 if step > 20 else 16
    pocket = top + (len(cards) - 1) * step + gap
    canvas = Image.new('RGBA', ((W + left * 2) * scale, (pocket + H + 40) * scale), (0, 0, 0, 255))
    canvas.alpha_composite(back, (left * scale, (pocket - 9) * scale))
    for index, name in enumerate(cards):
        card = Image.open(name).convert('RGBA').resize((330 * scale, 208 * scale), Image.LANCZOS)
        corners = Image.new('L', (card.width * 2, card.height * 2))
        ImageDraw.Draw(corners).rounded_rectangle([0, 0, corners.width - 1, corners.height - 1], 13 * scale * 2,
                                                  fill=255)
        card.putalpha(corners.resize(card.size, Image.LANCZOS))
        at = ((left + 14) * scale, (top + index * step) * scale)
        shadow_of(canvas, card, at, -2, 4, 0.55, scale)
        canvas.alpha_composite(card, at)
    shadow_of(canvas, front, (left * scale, pocket * scale), -3, 3.5, 0.6, scale)
    under = lip((W * scale, canvas.height), pocket, scale)
    canvas.alpha_composite(under, (left * scale, 0))
    canvas.alpha_composite(front, (left * scale, pocket * scale))
    return canvas.convert('RGB')


def launch(front, back):
    """The empty wallet where the closed one sits: the pocket 44 points down, 3 points of room above and below."""
    scale, pad, pocket = 3, 3, 44
    size = (W * scale, (pocket + H + pad * 2) * scale)
    canvas = Image.new('RGBA', size, (0, 0, 0, 0))
    canvas.alpha_composite(back, (0, (pad + pocket - 9) * scale))
    canvas.alpha_composite(lip(size, pad + pocket, scale))
    canvas.alpha_composite(front, (0, (pad + pocket) * scale))
    return canvas


def unconverted(picture):
    """The picture as iOS's launch screen needs it, so that it has the colours it has inside the app.

    Inside the app iOS converts a picture's sRGB numbers for the iPhone's wide-colour screen. It puts a launch
    picture's numbers on that screen as they are, which made the same wallet more orange at launch than a moment later
    (measured in the iOS 26.4 Simulator, and reported for iPhones since iOS 18). So the launch picture holds the
    numbers that are right when shown that way: each colour converted to Display P3 here, and no profile in the file.
    Anywhere else this picture looks a little dull, and nothing else may use it.
    """
    values = np.asarray(picture, float) / 255
    colour, alpha = values[..., :3], values[..., 3:]
    linear = np.where(colour <= 0.04045, colour / 12.92, ((colour + 0.055) / 1.055) ** 2.4)
    wide = np.clip(linear @ TO_P3.T, 0, 1)
    stored = np.where(wide <= 0.0031308, wide * 12.92, 1.055 * wide ** (1 / 2.4) - 0.055)
    return Image.fromarray(np.round(np.dstack([stored, alpha]) * 255).astype('uint8'))


def main():
    front, bumps = finish(leather(), (W * 3, H * 3))
    back, _ = finish(leather(h=BACK, top=7, bottom=5, scoop=0, front=False, seed=30), (W * 3, BACK * 3))
    with open(os.path.join(HERE, '../../App/Info.plist'), encoding='utf-8') as plist:
        if f'<string>{LAUNCH}</string>' not in plist.read():
            sys.exit(f'App/Info.plist does not name {LAUNCH} as its launch picture (UIImageName).')
    for name, picture in (('WalletPocket', front), ('WalletBack', back), ('WalletBumps', bumps),
                          (LAUNCH, unconverted(launch(front, back)))):
        picture.save(os.path.join(ASSETS, f'{name}.imageset', f'{name}.png'), optimize=True)
    if len(sys.argv) > 1:
        out = sys.argv[1]
        os.makedirs(out, exist_ok=True)
        front.save(os.path.join(out, 'front.png'))
        back.save(os.path.join(out, 'back.png'))
        bumps.save(os.path.join(out, 'bumps.png'))
        cards = [os.path.join(ASSETS, f'Card{name}.imageset', f'Card{name}.png')
                 for name in ('RegaliaGold', 'Millennia', 'Swiggy')]
        scene(front, back, cards, 48).save(os.path.join(out, 'open.png'))
        scene(front, back, cards, 14).save(os.path.join(out, 'closed.png'))


if __name__ == '__main__':
    main()

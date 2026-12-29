"""Draws kaasu's wallet: tan saddle calf with white saddle stitching (owner, 29 Dec 2026).

    python3 scripts/art/leather.py            writes the four pictures into the app's asset catalog
    python3 scripts/art/leather.py out/       also writes pictures to look at into out/

What it writes, each at 3 pixels a point:

    WalletPocket   the front of the wallet, 358 by 208 points
    WalletBack     the lining behind the cards, 358 by 120
    WalletBumps    which way each point of the front's surface faces, for the light (App/Design/Shaders.metal):
                   x and y as 0.5 + 0.5n, z as n
    LaunchWallet   the empty wallet, as the launch picture and the splash's first frame

The leather is a height field: grain, the rolled edge, the hot crease, the cards felt through it, the pressed word.
It is lit once, from the upper left, and the same heights go into WalletBumps so the app can move the light.

The stitches are modelled, not painted, and laid as a saddler lays them by hand (see `seam`): each one leans, and
starts beside the end of the one before it. Each is a length of waxed linen thread: round, three plies twisted
together, lying a little into the leather and pulled down into a slit at each end. The thread is lit by the same lamp
as the leather, throws its shadow on it, and the leather dips where the thread goes in. Its height goes into
WalletBumps too, so the thread glints as the wallet turns.

It reads stamp.png, the Tamil word, which stamp.js draws. Needs numpy, scipy and pillow. Nothing here is copied from
a maker's product or photo: no logo, no signature stitch.

icon.py draws the app icon with the same leather and thread, so every size here can be given: a piece's width, how
many pixels a point it is drawn at, its mouth, and the word's size and place.
"""

import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import distance_transform_edt, gaussian_filter

HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(HERE, '../../App/Resources/Assets.xcassets')

S = 4  # pixels a point while drawing
T = 2  # the thread is drawn this many times finer again
W, H = 358, 208  # the front, in points
BACK = 120  # the lining's height
LIP = 2.6  # how much of the back layer shows under the front one
EDGE_UNDER = (56, 27, 17)  # that layer's colour: `WalletEdge` in the app

# Light from the upper left: towards the lamp, and halfway between the lamp and the eye.
LAMP = np.array([-0.34, -0.60, 0.72])
HALF = np.array([-0.18, -0.33, 0.93])

LEATHER = dict(
    base=(146, 78, 42), dark=(92, 43, 20), edge=(70, 34, 22), light=(255, 214, 170), inner=(148, 84, 46),
    grain=0.36, gloss=0.13, tight=30, rim=0.55, age=0.9,
)

# Saddle stitching by hand: about nine stitches to the inch on a wallet this size, in linen thread.
THREAD = dict(
    colour=(238, 228, 206),  # unbleached linen, waxed
    pitch=8.4,  # from one hole to the next, in points
    width=1.9,  # the thread's thickness
    slit=(0.16, 0.24),  # half of the awl's slanted slit, along the seam and across it, as parts of the pitch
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


def seam(h, bottom, width=W):
    """Where the stitches run: down the left side, round the bottom and up the right, a step in from the edge.

    The awl leaves a slanted slit at each step. A stitch comes up at the near end of one slit and goes down at the far
    end of the next. So every stitch leans, about 20 degrees, and starts beside the end of the one before it, not after
    it: that overlap is what hand saddle stitching looks like. Returns the stitches, each as where it starts, where it
    ends and how light it is, and the slits, each as its two ends.
    """
    inset = THREAD['inset']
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
    # A hole sits in the middle of each corner, as a saddler places one, and the rest are spaced evenly between them.
    lean = r * np.sqrt(0.5)
    low = h - inset - r + lean
    corners = [np.array([inset + r - lean, low]), np.array([width - inset - r + lean, low])]
    marks = [6] + [int(np.argmin(np.hypot(*(points - corner).T))) for corner in corners] + [len(points) - 7]
    places = [marks[0]]
    for first, last in zip(marks, marks[1:]):
        count = max(1, int(round((last - first) * step / THREAD['pitch'])))
        places += [int(round(first + (last - first) * (index + 1) / count)) for index in range(count)]
    part_along, part_across = THREAD['slit']
    reach = int(THREAD['pitch'] / 2 / step)
    rng = np.random.default_rng(4)
    slits = []
    for i in places:
        along = points[min(i + 4, len(points) - 1)] - points[max(i - 4, 0)]
        along /= np.linalg.norm(along)
        inward = np.array([along[1], -along[0]])
        # Where the seam turns sharply the awl makes a round hole, not a slit, and both threads meet in it.
        before = points[i] - points[max(i - reach, 0)]
        after = points[min(i + reach, len(points) - 1)] - points[i]
        cosine = before @ after / (np.linalg.norm(before) * np.linalg.norm(after) + 1e-9)
        slit = np.clip(1.6 - np.degrees(np.arccos(np.clip(cosine, -1, 1))) / 30, 0, 1)
        # A hand is never quite exact.
        centre = points[i] + rng.normal(0, 0.05, 2)
        half = THREAD['pitch'] * slit * (part_along * along + part_across * (1 + rng.normal(0, 0.03)) * inward)
        slits.append((centre - half, centre + half))
    threads = [(near, far, 1 + rng.normal(0, 0.022)) for (near, _), (_, far) in zip(slits, slits[1:])]
    return threads, slits


def stitches(h, window, bottom=14, width=W, scale=S):
    """The thread, on a grid T times finer than the leather's.

    Returns, on the leather's grid: the thread's colour times how much of each pixel it covers, that cover, its height
    in points, the shadow it throws on the leather, the slits it goes into, and how far the leather dips round them.
    """
    k = scale * T
    g = scale / S  # how much finer than the wallet's own drawing: blurs are given in the wallet's pixels
    shape = (h * k, width * k)
    radius = THREAD['width'] / 2
    threads, slits = seam(h, bottom, width)
    height = np.zeros(shape)
    tone = np.ones(shape)
    slit = np.zeros(shape)
    dip = np.zeros(shape)
    for start, end, shade in threads:
        vector = end - start
        length = np.linalg.norm(vector)
        way = vector / length
        side = np.array([-way[1], way[0]])
        pad = 3.2
        x0, x1 = int((min(start[0], end[0]) - pad) * k), int((max(start[0], end[0]) + pad) * k) + 1
        y0, y1 = int((min(start[1], end[1]) - pad) * k), int((max(start[1], end[1]) + pad) * k) + 1
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, shape[1]), min(y1, shape[0])
        yy, xx = np.mgrid[y0:y1, x0:x1]
        px, py = (xx + 0.5) / k - start[0], (yy + 0.5) / k - start[1]
        along = px * way[0] + py * way[1]
        across = px * side[0] + py * side[1]
        inside = (along > 0) & (along < length)
        from_end = np.minimum(along, length - along)

        # Round, but hammered a little flat as a saddler leaves it, and a touch thinner where it turns down into the
        # slit. Its middle lies a little into the leather; its ends go under.
        cap = radius * 1.15
        turn = np.clip((cap - from_end) / cap, 0, 1)
        thick = radius * np.sqrt(np.clip(1 - turn ** 2, 0, None))
        body = 0.66 * np.sqrt(np.clip(thick ** 2 - across ** 2, 0, None))
        axis = radius * 0.34 * smooth(0.0, 1.6, from_end) - 0.5 * (1 - smooth(0, 1.0, from_end))
        # Three plies twisted together and waxed: rounded ridges with a crease between them, a little more than the
        # thread's width apart, winding round it at a slant.
        turns = along / (1.17 * THREAD['width']) - across / THREAD['width'] * 1.18
        twist = 0.15 * radius * (np.abs(np.cos(np.pi * turns)) - 0.64)
        z = np.where(inside & (np.abs(across) < thick), axis + body + twist * (body > 0.2 * radius), -1.0)
        part = height[y0:y1, x0:x1]
        tone[y0:y1, x0:x1] = np.where(z > part, shade, tone[y0:y1, x0:x1])
        height[y0:y1, x0:x1] = np.maximum(part, z)

        # Where it goes into the leather at each end, and the leather pulled down round that.
        for a in (along, along - length):
            slit[y0:y1, x0:x1] = np.maximum(slit[y0:y1, x0:x1], np.exp(-(a / 0.8) ** 2 - (across / 0.7) ** 2))
            dip[y0:y1, x0:x1] = np.maximum(dip[y0:y1, x0:x1], np.exp(-(a / 1.9) ** 2 - (across / 1.5) ** 2))

    # The awl's slit runs from where one stitch goes in to where the next comes out. Pulled tight it nearly closes,
    # and shows as a fine dark line between the two.
    for first, last in slits[1:-1]:
        if np.linalg.norm(last - first) < 1:
            continue
        x0, x1 = int((min(first[0], last[0]) - 1.5) * k), int((max(first[0], last[0]) + 1.5) * k) + 1
        y0, y1 = int((min(first[1], last[1]) - 1.5) * k), int((max(first[1], last[1]) + 1.5) * k) + 1
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, shape[1]), min(y1, shape[0])
        yy, xx = np.mgrid[y0:y1, x0:x1]
        px, py = (xx + 0.5) / k - last[0], (yy + 0.5) / k - last[1]
        line = first - last
        part = np.clip((px * line[0] + py * line[1]) / (line @ line), 0, 1)
        away = np.hypot(px - part * line[0], py - part * line[1])
        slit[y0:y1, x0:x1] = np.maximum(slit[y0:y1, x0:x1], 0.42 * np.exp(-(away / 0.26) ** 2))

    soft = gaussian_filter(height, 0.7 * g)
    gy, gx = np.gradient(soft * k)
    n = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
    nx, ny = -gx * n, -gy * n
    facing = (nx * LAMP[0] + ny * LAMP[1] + n * LAMP[2]) / LAMP[2]
    # Linen is matt: the light wraps round it, and the wax gives it only a soft shine.
    lit = 0.30 + 0.72 * np.clip((facing + 0.30) / 1.30, 0, 1.25)
    shine = np.clip(nx * HALF[0] + ny * HALF[1] + n * HALF[2], 0, 1) ** 14
    # Darker where it meets the leather and where it goes under.
    low = 0.58 + 0.42 * smooth(0.0, 0.75 * radius, height)
    fibre = 1 + 0.05 * noise(0.8 * g, 71, shape)
    cover = smooth(0.0, 0.10, height)
    # The side turned from the lamp is lit by the leather beside it, so its shade is warm.
    warmth = np.clip(1.02 - lit, 0, 1)[..., None] * np.array([0.0, 0.10, 0.22])
    colour = np.array(THREAD['colour'], float) * (lit * low * fibre * tone)[..., None] * (1 - warmth)
    colour += 24 * shine[..., None]
    colour = colour * (0.86 + 0.17 * finer(window))[..., None]

    # The thread's shadow on the leather: a point is in shadow if, looking towards the lamp, the thread stands
    # higher than the lamp's ray.
    flat = np.hypot(LAMP[0], LAMP[1])
    rise = LAMP[2] / flat
    shadow = np.zeros(shape)
    for t in np.arange(0.08, 1.45, 0.08):
        dx, dy = int(round(t * LAMP[0] / flat * k)), int(round(t * LAMP[1] / flat * k))
        ahead = np.roll(np.clip(height, 0, None), (-dy, -dx), axis=(0, 1))
        shadow = np.maximum(shadow, smooth(0.0, 0.16, ahead - t * rise))
    shadow = gaussian_filter(shadow, 1.2 * g)
    # And the closeness of thread to leather, with no lamp in it.
    near = gaussian_filter(cover, 2.4 * g)

    return dict(
        colour=shrink(colour * cover[..., None]), cover=shrink(cover), height=shrink(np.clip(height, 0, None)),
        shadow=shrink(shadow), near=shrink(near), slit=shrink(slit), dip=shrink(dip),
    )


def finer(field):
    """The leather's grid, repeated onto the thread's finer one."""
    return np.repeat(np.repeat(field, T, axis=0), T, axis=1)


# The word pressed into the wallet: its picture, how far its middle sits above the bottom edge, how wide its ink is
# (None: as drawn, at the wallet's 4 pixels a point), how deep it is pressed and how much darker the pressed leather is.
WORD = dict(picture='stamp.png', up=28.4, wide=None, press=1.15, dark=0.26)

# The cards inside, felt through the front: half their width, how far above the bottom edge they end, their corner.
CARDS = (165, 19, 13)


def leather(h=H, top=5, bottom=14, scoop=22, front=True, seed=1, width=W, scale=S, mouth=184, word=WORD, cards=CARDS,
            look=LEATHER):
    """One piece of leather, lit. Returns its picture and, for the front, its surface as a normal map."""
    m = look
    g = scale / S  # blurs and grain are given in the wallet's own pixels
    edge_line = outline(h, top, bottom, scoop, width, mouth)
    alpha = coverage(edge_line, h, width, scale)
    inward = distance_transform_edt(np.pad(alpha > 0.5, 1))[1:-1, 1:-1] / scale  # points in from the edge
    yy, xx = np.mgrid[0:h * scale, 0:width * scale] / scale
    shape = (h * scale, width * scale)
    fine, pore = noise(1.3 * g, seed, shape), noise(2.6 * g, seed + 1, shape)
    cloud, pull = noise(130 * g, seed + 2, shape), noise(26 * g, seed + 3, shape, 2.4)

    # A wide soft window of light from the upper left.
    u, v = (xx - width * 0.33) / (width * 0.42), (yy - h * 0.16) / (h * 0.60)
    window = np.exp(-(u * u + v * v))

    height = m['grain'] * (fine * 0.05 + pore * 0.075) + 0.10 * pull * m['grain']
    height -= 2.6 * np.exp(-inward / 1.5)  # the rolled, burnished edge
    if front:
        height -= 0.75 * np.exp(-((inward - 5.2) / 0.42) ** 2)  # the hot crease
        seam_line = np.minimum(np.minimum(xx, width - xx), h - yy) - THREAD['inset']
        height -= 0.35 * np.exp(-(seam_line / 1.7) ** 2)  # the leather drawn down along the seam
        # The cards inside, just felt through the leather.
        half, above, corner = cards
        q = np.maximum(np.abs(xx - width / 2) - half + corner, 0) ** 2
        q = q + np.maximum(yy - (h - above) + corner, 0) ** 2
        height += 0.9 * (1 - smooth(-5, 4, np.sqrt(q) - corner))

    pressed = np.zeros(shape)
    thread = None
    if front:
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
        height -= word['press'] * gaussian_filter(pressed, 1.6 * g)
        thread = stitches(h, window, bottom, width, scale)
        height -= 0.9 * gaussian_filter(thread['dip'], 1.0 * g)

    gy, gx = np.gradient(gaussian_filter(height, 0.7 * g) * scale)
    k = 0.62
    n = 1 / np.sqrt((gx * k) ** 2 + (gy * k) ** 2 + 1)
    nx, ny = -gx * k * n, -gy * k * n
    diffuse = np.clip(nx * LAMP[0] + ny * LAMP[1] + n * LAMP[2], 0, 2) / LAMP[2]
    shine = np.clip(nx * HALF[0] + ny * HALF[1] + n * HALF[2], 0, 1)

    base, dark, edge = (np.array(m[name], float) for name in ('inner' if not front else 'base', 'dark', 'edge'))
    corners = np.hypot(np.minimum(xx, width - xx), h - yy)
    age = np.clip(0.10 + 0.09 * cloud + 0.05 * pull + 0.55 * np.exp(-inward / 13) + 0.35 * np.exp(-corners / 34), 0, 1)
    age = age * (m['age'] if front else 0.5)
    colour = base * (1 - age[..., None]) + dark * age[..., None]
    colour *= (1 + 0.010 * m['grain'] * pore + 0.012 * fine * m['grain'])[..., None]
    burnish = (1 - smooth(2.3, 3.4, inward))[..., None] * (1 if front else 0.8)
    colour = colour * (1 - burnish) + edge * burnish
    colour *= (0.80 + 0.34 * window - 0.10 * (yy / h))[..., None] * np.clip(diffuse, 0.3, 1.6)[..., None]
    rim = np.exp(-((inward - 1.35) / 0.55) ** 2) * np.clip(-ny * 1.6 + 0.15, 0, 1)
    glow = shine ** m['tight'] * m['gloss'] * (0.25 + 0.95 * window) + rim * m['rim']
    colour += glow[..., None] * np.array(m['light'], float)

    bumps = None
    if front:
        colour *= (1 - word['dark'] * gaussian_filter(pressed, 1.0 * g))[..., None]
        # The slits, the thread's shadow, and then the thread itself on top.
        colour *= (1 - 0.8 * thread['slit'])[..., None]
        colour *= (1 - 0.52 * thread['shadow'] * (1 - thread['cover']))[..., None]
        colour *= (1 - 0.10 * np.clip(thread['near'] * 1.6 - thread['cover'], 0, 1))[..., None]
        colour = colour * (1 - thread['cover'][..., None]) + thread['colour']

        # The same surface for the app's moving light, with the thread standing on it.
        whole = gaussian_filter(height, 0.7 * g) * k + gaussian_filter(thread['height'], 0.6 * g) * 1.15
        gy, gx = np.gradient(whole * scale)
        n = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
        bumps = np.dstack([np.clip(-gx * n * 0.5 + 0.5, 0, 1), np.clip(-gy * n * 0.5 + 0.5, 0, 1), n])
        bumps = Image.fromarray((bumps * 255).astype('uint8'))
    else:
        colour *= 0.62  # the lining sits in the wallet's own shade
    picture = Image.fromarray(np.dstack([np.clip(colour, 0, 255), alpha * 255]).astype('uint8'))
    return picture, bumps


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


def scene(front, back, cards, step):
    """The wallet with its cards on black, to look at: `step` points of each card showing."""
    left, top = 30, 26
    gap = step + 16 if step > 20 else 16
    pocket = top + (len(cards) - 1) * step + gap
    canvas = Image.new('RGBA', ((W + left * 2) * S, (pocket + H + 40) * S), (0, 0, 0, 255))
    canvas.alpha_composite(back, (left * S, (pocket - 9) * S))
    for index, name in enumerate(cards):
        card = Image.open(name).convert('RGBA').resize((330 * S, 208 * S), Image.LANCZOS)
        corners = Image.new('L', (card.width * 2, card.height * 2))
        ImageDraw.Draw(corners).rounded_rectangle([0, 0, corners.width - 1, corners.height - 1], 13 * S * 2, fill=255)
        card.putalpha(corners.resize(card.size, Image.LANCZOS))
        at = ((left + 14) * S, (top + index * step) * S)
        shadow_of(canvas, card, at, -2, 4, 0.55)
        canvas.alpha_composite(card, at)
    shadow_of(canvas, front, (left * S, pocket * S), -3, 3.5, 0.6)
    under = lip((W * S, canvas.height), pocket, S)
    canvas.alpha_composite(under, (left * S, 0))
    canvas.alpha_composite(front, (left * S, pocket * S))
    return canvas.convert('RGB')


def launch(front, back):
    """The empty wallet where the closed one sits: the pocket 44 points down, 3 points of room above and below."""
    scale, pad, pocket = 3, 3, 44
    size = (W * scale, (pocket + H + pad * 2) * scale)
    canvas = Image.new('RGBA', size, (0, 0, 0, 0))
    canvas.alpha_composite(back.resize((W * scale, BACK * scale), Image.LANCZOS), (0, (pad + pocket - 9) * scale))
    canvas.alpha_composite(lip(size, pad + pocket, scale))
    canvas.alpha_composite(front.resize((W * scale, H * scale), Image.LANCZOS), (0, (pad + pocket) * scale))
    return canvas


def main():
    front, bumps = leather()
    back, _ = leather(h=BACK, top=7, bottom=5, scoop=0, front=False, seed=30)
    three = lambda picture, h: picture.resize((W * 3, h * 3), Image.LANCZOS)
    for name, picture in (('WalletPocket', three(front, H)), ('WalletBack', three(back, BACK)),
                          ('WalletBumps', three(bumps, H)), ('LaunchWallet', launch(front, back))):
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

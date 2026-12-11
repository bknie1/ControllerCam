"""Draws Tinderbox's textures (ControllerCam_HUD_Cards/Media, 32-bit TGA, power-of-two sizes) with Pillow and numpy:

  leather     the table the cards are played on: saddle leather, a stitched seam round it, darker to the edges
  wood        the window behind it: dark walnut, its grain running across
  felt        the green baize of the poker and Blackjack tables, with a gilt line near its edge
  card_face   a card's parchment, its corners rounded
  card_frame  the frame round a face: white, tinted in the game with the card's colour (its class's, its set's)
  card_back   a card's back: oxblood leather, gilt lines, a flame in a lozenge
  gem         the round stone a card's cost is written on, and an energy pip: white, tinted in the game
  slash       a blow landing: three claw strokes, white, tinted
  burst       a spell landing, or a blow turned by block: a star of light, white, tinted
  hourglass   the turn's timer: the glass, and beside it the sand the game cuts to the time left

Every picture is made from a fixed seed, so running this again gives the same files.

    python docs/make_tinderbox_art.py ControllerCam_HUD_Cards/Media

The card pictures are drawn at a card's own shape (W.CARD.wide: 0.72 wide for 1 high) and then squeezed into
256 x 512; the game stretches them back over the card.
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
RNG = np.random.default_rng(1911)


def save(img, name):
    img.convert("RGBA").save(os.path.join(OUT, name + ".tga"), compression=None)
    print(name, img.size)


def blur(a, sx, sy=None):
    """A float array blurred (wrapping at the edges is not needed: nothing here is tiled)."""
    img = Image.fromarray(np.uint8(np.clip(a, 0, 1) * 255), "L")
    if sy is None or sy == sx:
        img = img.filter(ImageFilter.GaussianBlur(sx))
    else:                                              # (wider one way: blurred small, stretched back)
        w, h = img.size
        k = max(1, int(round(sx / max(sy, 0.01))))
        img = img.resize((max(1, w // k), h), Image.BILINEAR).filter(ImageFilter.GaussianBlur(sy))
        img = img.resize((w, h), Image.BICUBIC)
    return np.asarray(img, dtype=np.float32) / 255.0


def noise(h, w):
    return RNG.random((h, w), dtype=np.float32)


def spread(a):
    """Stretched to fill 0-1."""
    lo, hi = float(a.min()), float(a.max())
    return (a - lo) / max(1e-6, hi - lo)


def lit(height, strength):
    """A height field lit from the top left: how much brighter or darker each point is (-1..1 times strength)."""
    gy, gx = np.gradient(height)
    shade = -(gx + gy)
    return np.clip(shade / max(1e-6, np.abs(shade).max()) * strength, -1, 1)


def rgb(base, k):
    """base colour (0-1) times a brightness field."""
    out = np.zeros(k.shape + (3,), dtype=np.float32)
    for i in range(3):
        out[..., i] = base[i] * k
    return out


def to_image(a, alpha=None):
    a = np.uint8(np.clip(a, 0, 1) * 255)
    img = Image.fromarray(a, "RGB").convert("RGBA")
    if alpha is not None:
        img.putalpha(Image.fromarray(np.uint8(np.clip(alpha, 0, 1) * 255), "L"))
    return img


def pebble(h, w, fine=1.1, coarse=3.2):
    """The pebbled grain of leather: small bumps on larger ones, as a height field 0-1."""
    a = spread(blur(noise(h, w), fine))
    b = spread(blur(noise(h, w), coarse))
    c = spread(blur(noise(h, w), coarse * 4))
    return spread(a * 0.5 + b * 0.35 + c * 0.3)


def vignette(h, w, power=2.2, reach=1.0):
    """1 in the middle, falling to 0 at the edges."""
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = np.abs(x / (w - 1) * 2 - 1)
    dy = np.abs(y / (h - 1) * 2 - 1)
    d = np.maximum(dx ** power, dy ** power) * reach
    return 1 - np.clip(d, 0, 1)


# ---------------------------------------------------------------------------
# leather: the table
# ---------------------------------------------------------------------------
def leather():
    w, h = 1024, 512
    grain = pebble(h, w)
    mottle = spread(blur(noise(h, w), 40))                       # (worn lighter and darker in places)
    crease = spread(blur(noise(h, w), 60, 1.2))                  # (a few long creases)
    k = 0.86 + 0.2 * mottle + lit(grain, 0.16) - 0.07 * (crease > 0.72)
    v = vignette(h, w, 2.6)
    k = k * (0.62 + 0.38 * v ** 0.6)
    img = rgb((0.44, 0.26, 0.13), k)
    img[..., 0] += 0.03 * mottle                                 # (warmer where it is worn)
    out = to_image(img)

    # the seam: a pressed groove a little in from the edge, and the thread's stitches along it
    d = ImageDraw.Draw(out, "RGBA")
    inset = 13
    d.rectangle([inset - 2, inset - 2, w - inset + 1, h - inset + 1], outline=(30, 16, 8, 150), width=3)
    d.rectangle([inset + 2, inset + 2, w - inset - 3, h - inset - 3], outline=(150, 100, 60, 40), width=1)
    thread, dark = (214, 178, 120, 235), (40, 22, 10, 170)
    step, run = 15, 9
    x = inset + 8
    while x + run < w - inset - 6:
        for yy in (inset, h - inset - 1):
            d.line([(x, yy + 1), (x + run, yy + 1)], fill=dark, width=2)
            d.line([(x, yy), (x + run, yy)], fill=thread, width=2)
        x += step
    y = inset + 8
    while y + run < h - inset - 6:
        for xx in (inset, w - inset - 1):
            d.line([(xx + 1, y), (xx + 1, y + run)], fill=dark, width=2)
            d.line([(xx, y), (xx, y + run)], fill=thread, width=2)
        y += step
    save(out, "leather")


# ---------------------------------------------------------------------------
# felt: the baize of the poker and Blackjack tables
# ---------------------------------------------------------------------------
def felt():
    w, h = 512, 256
    fibre = spread(blur(noise(h, w), 0.7))                       # (the nap: fine, a little brushed one way)
    brushed = spread(blur(noise(h, w), 5, 0.8))
    mottle = spread(blur(noise(h, w), 30))
    k = 0.8 + 0.22 * fibre + 0.1 * brushed + 0.12 * mottle
    v = vignette(h, w, 2.4)
    k = k * (0.6 + 0.4 * v ** 0.55)                              # (the lamp over the middle of the table)
    img = rgb((0.07, 0.3, 0.19), k)
    out = to_image(img)
    d = ImageDraw.Draw(out, "RGBA")                              # (a gilt line let into the cloth, near the edge)
    d.rounded_rectangle([9, 9, w - 10, h - 10], radius=10, outline=(214, 170, 86, 110), width=2)
    d.rounded_rectangle([12, 12, w - 13, h - 13], radius=8, outline=(10, 30, 18, 120), width=1)
    save(out, "felt")


# ---------------------------------------------------------------------------
# wood: the window
# ---------------------------------------------------------------------------
def wood():
    w, h = 512, 256
    streak = spread(blur(noise(h, w), 90, 0.9))                  # (the grain: long, thin, across)
    band = spread(blur(noise(h, w), 160, 7))                     # (boards' lighter and darker runs)
    fine = spread(blur(noise(h, w), 14, 0.5))
    k = 0.72 + 0.36 * band + 0.22 * (streak - 0.5) + 0.1 * (fine - 0.5)
    k = k * (0.8 + 0.2 * vignette(h, w, 2.0) ** 0.5)
    img = rgb((0.115, 0.07, 0.042), k)
    out = to_image(img)
    d = ImageDraw.Draw(out, "RGBA")
    for y in (64, 128, 192):                                     # (the joins between boards)
        d.line([(0, y), (w, y)], fill=(0, 0, 0, 90), width=1)
        d.line([(0, y + 1), (w, y + 1)], fill=(90, 60, 38, 14), width=1)
    save(out, "wood")


# ---------------------------------------------------------------------------
# The cards: drawn at their own shape, then squeezed to 256 x 512
# ---------------------------------------------------------------------------
CW, CH = 360, 500                                                # (0.72 : 1)
RADIUS = 18
FRAME = 21                                                       # (the frame's width: a little under 6% of the card's)


def card_mask(inset=0, radius=RADIUS):
    m = Image.new("L", (CW * 2, CH * 2), 0)
    ImageDraw.Draw(m).rounded_rectangle([inset * 2, inset * 2, CW * 2 - 1 - inset * 2, CH * 2 - 1 - inset * 2],
                                        radius=radius * 2, fill=255)
    return np.asarray(m.resize((CW, CH), Image.LANCZOS), dtype=np.float32) / 255.0


def squeeze(img):
    return img.resize((256, 512), Image.LANCZOS)


def card_face():
    fibre = spread(blur(noise(CH, CW), 9, 0.7))
    mottle = spread(blur(noise(CH, CW), 26))
    speck = spread(blur(noise(CH, CW), 0.8))
    k = 0.94 + 0.07 * (mottle - 0.5) + 0.03 * (fibre - 0.5) + 0.03 * (speck - 0.5)
    k = k * (0.86 + 0.14 * vignette(CH, CW, 3.0) ** 0.45)        # (darker at its edges, as old paper is)
    img = rgb((0.95, 0.89, 0.76), k)
    img[..., 2] -= 0.04 * (1 - mottle)                           # (yellowed in places)
    save(squeeze(to_image(img, card_mask())), "card_face")


def card_frame():
    outer, inner = card_mask(), card_mask(FRAME, RADIUS - 8)
    ring = np.clip(outer - inner, 0, 1)
    y, x = np.mgrid[0:CH, 0:CW].astype(np.float32)
    # a bevel: bright along the top and left of the frame, dark along the bottom and right, a rib down its middle
    edge = np.minimum(np.minimum(x, CW - 1 - x), np.minimum(y, CH - 1 - y))        # (how far in from the outside)
    rib = np.exp(-((edge - FRAME * 0.5) / (FRAME * 0.42)) ** 2)
    light = (CW - x) / CW * 0.5 + (CH - y) / CH * 0.5
    k = 0.6 + 0.3 * rib + 0.2 * (light - 0.5)
    k -= 0.28 * (edge < 2.2)                                                        # (a dark line outside)
    k -= 0.3 * np.clip(1 - np.abs(edge - FRAME + 1.5) / 1.6, 0, 1)                  # (and one inside)
    grain = spread(blur(noise(CH, CW), 1.0))
    k += 0.05 * (grain - 0.5)
    img = rgb((1.0, 1.0, 1.0), k)
    # a soft shadow the frame throws on the face inside it
    shadow = np.clip(1 - (edge - FRAME) / 9.0, 0, 1) * inner
    alpha = np.clip(ring + shadow * 0.28, 0, 1)
    img = img * ring[..., None]                                                     # (the shadow is black)
    save(squeeze(to_image(img, alpha)), "card_frame")


def flame_points(cx, cy, s, lean=0.0):
    """A flame's outline: a teardrop with a curled tip."""
    pts = []
    for i in range(0, 361, 6):
        t = math.radians(i)
        r = 1.0
        yy = -math.cos(t)                                         # (-1 at the top)
        width = (0.5 + 0.5 * yy) ** 0.85 if yy > -1 else 0        # (wide at the bottom, a point at the top)
        px = math.sin(t) * 0.62 * (0.25 + 0.75 * width)
        py = yy * (1.0 if yy > 0 else 1.35)
        px += lean * max(0, -yy) ** 2                             # (the tip leans)
        pts.append((cx + px * s * r, cy + py * s * 0.78))
    return pts


def card_back():
    grain = pebble(CH, CW, 1.0, 2.6)
    mottle = spread(blur(noise(CH, CW), 34))
    k = 0.84 + 0.22 * mottle + lit(grain, 0.2)
    k = k * (0.6 + 0.4 * vignette(CH, CW, 2.4) ** 0.6)
    img = to_image(rgb((0.40, 0.085, 0.07), k))
    S = 3
    over = Image.new("RGBA", (CW * S, CH * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    gold, pale, deep = (214, 170, 82, 255), (246, 216, 140, 255), (120, 84, 30, 255)

    def rr(inset, width, colour, radius):
        d.rounded_rectangle([inset * S, inset * S, (CW - inset) * S - 1, (CH - inset) * S - 1],
                            radius=radius * S, outline=colour, width=width * S)
    rr(0, 9, deep, RADIUS)                                        # the gilt edge: dark, gold, a bright line
    rr(2, 6, gold, RADIUS - 2)
    rr(4, 1, pale, RADIUS - 4)
    rr(22, 2, gold, 8)                                            # a line inside it
    rr(27, 1, deep, 6)
    for cx, cy in ((22, 22), (CW - 22, 22), (22, CH - 22), (CW - 22, CH - 22)):   # studs at its corners
        d.ellipse([(cx - 7) * S, (cy - 7) * S, (cx + 7) * S, (cy + 7) * S], fill=deep)
        d.ellipse([(cx - 5) * S, (cy - 5) * S, (cx + 5) * S, (cy + 5) * S], fill=gold)
        d.ellipse([(cx - 3) * S, (cy - 4) * S, (cx + 1) * S, (cy) * S], fill=pale)
    # the lozenge, and rays from it
    mx, my = CW / 2, CH / 2
    for a in range(0, 360, 30):
        t = math.radians(a + 15)
        r0, r1 = 128, 168
        d.line([((mx + math.sin(t) * r0 * 0.8) * S, (my - math.cos(t) * r0) * S),
                ((mx + math.sin(t) * r1 * 0.8) * S, (my - math.cos(t) * r1) * S)], fill=gold, width=2 * S)
    loz = [(mx, my - 122), (mx + 92, my), (mx, my + 122), (mx - 92, my)]
    d.polygon([(x * S, y * S) for x, y in loz], fill=(52, 10, 9, 235), outline=None)
    d.line([(x * S, y * S) for x, y in loz + [loz[0]]], fill=gold, width=4 * S, joint="curve")
    small = [(mx, my - 108), (mx + 81, my), (mx, my + 108), (mx - 81, my)]
    d.line([(x * S, y * S) for x, y in small + [small[0]]], fill=deep, width=1 * S)
    # the flame: three tongues, each brighter than the one it stands in
    for scale, lean, colour, dy in ((74, 0.16, (196, 84, 24, 255), 8), (54, -0.14, (236, 150, 44, 255), 20),
                                    (32, 0.1, (255, 226, 150, 255), 32)):
        d.polygon([(x * S, y * S) for x, y in flame_points(mx, my + dy, scale, lean)], fill=colour)
    over = over.resize((CW, CH), Image.LANCZOS)
    # the gilt catches the light a little unevenly
    wear = spread(blur(noise(CH, CW), 5))
    oa = np.asarray(over, dtype=np.float32) / 255.0
    oa[..., :3] *= (0.86 + 0.28 * wear)[..., None]
    over = Image.fromarray(np.uint8(np.clip(oa, 0, 1) * 255), "RGBA")
    img.alpha_composite(over)
    img.putalpha(Image.fromarray(np.uint8(card_mask() * 255), "L"))
    save(squeeze(img), "card_back")


# ---------------------------------------------------------------------------
# gem, slash, burst
# ---------------------------------------------------------------------------
def gem():
    n, S = 64, 4
    big = Image.new("RGBA", (n * S, n * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    c = n * S / 2
    d.ellipse([2 * S, 2 * S, (n - 2) * S, (n - 2) * S], fill=(26, 26, 30, 255))                   # its setting
    d.ellipse([5 * S, 5 * S, (n - 5) * S, (n - 5) * S], fill=(150, 150, 150, 255))
    for i in range(22, 0, -1):                                                                     # the stone
        t = i / 22
        v = int(120 + 120 * (1 - t) ** 1.2)
        r = (n / 2 - 7) * S * t
        d.ellipse([c - r - 4 * S * (1 - t), c - r - 5 * S * (1 - t), c + r - 4 * S * (1 - t), c + r - 5 * S * (1 - t)],
                  fill=(v, v, v, 255))
    d.ellipse([16 * S, 12 * S, 30 * S, 22 * S], fill=(255, 255, 255, 235))                         # the light on it
    d.arc([8 * S, 8 * S, (n - 8) * S, (n - 8) * S], 20, 110, fill=(235, 235, 235, 200), width=2 * S)
    out = big.filter(ImageFilter.GaussianBlur(S * 0.6)).resize((n, n), Image.LANCZOS)
    save(out, "gem")


def slash():
    n, S = 128, 4
    a = Image.new("L", (n * S, n * S), 0)
    d = ImageDraw.Draw(a)
    for off, length in ((-26, 0.82), (0, 1.0), (26, 0.86)):       # three strokes, corner to corner, thin at the ends
        x0, y0 = (n * 0.82 + off * 0.5) * S, (n * 0.12 + off * 0.9) * S
        x1, y1 = (n * 0.16 + off * 0.5) * S, (n * 0.9 + off * 0.9) * S
        mx, my = (x0 + x1) / 2, (y0 + y1) / 2
        hx, hy = (x1 - x0) / 2 * length, (y1 - y0) / 2 * length
        nx, ny = -hy, hx
        ln = math.hypot(nx, ny)
        nx, ny = nx / ln * 5.2 * S, ny / ln * 5.2 * S
        d.polygon([(mx - hx, my - hy), (mx + nx, my + ny), (mx + hx, my + hy), (mx - nx, my - ny)], fill=255)
    a = a.filter(ImageFilter.GaussianBlur(S * 0.9)).resize((n, n), Image.LANCZOS)
    glow = a.filter(ImageFilter.GaussianBlur(5))
    alpha = Image.fromarray(np.uint8(np.clip(np.asarray(a, np.float32) + np.asarray(glow, np.float32) * 0.55, 0, 255)))
    white = Image.new("L", (n, n), 255)
    save(Image.merge("RGBA", (white, white, white, alpha)), "slash")


def burst():
    n, S = 128, 4
    a = Image.new("L", (n * S, n * S), 0)
    d = ImageDraw.Draw(a)
    c = n * S / 2
    for i in range(12):                                           # long and short rays, turn about
        t = math.radians(i * 30 + 8)
        r = (0.47 if i % 2 == 0 else 0.3) * n * S
        wdt = math.radians(7)
        d.polygon([(c, c), (c + math.cos(t - wdt) * r * 0.35, c + math.sin(t - wdt) * r * 0.35),
                   (c + math.cos(t) * r, c + math.sin(t) * r),
                   (c + math.cos(t + wdt) * r * 0.35, c + math.sin(t + wdt) * r * 0.35)], fill=255)
    d.ellipse([c - 15 * S, c - 15 * S, c + 15 * S, c + 15 * S], fill=255)
    a = a.filter(ImageFilter.GaussianBlur(S * 1.1)).resize((n, n), Image.LANCZOS)
    glow = a.filter(ImageFilter.GaussianBlur(7))
    alpha = Image.fromarray(np.uint8(np.clip(np.asarray(a, np.float32) + np.asarray(glow, np.float32) * 0.6, 0, 255)))
    white = Image.new("L", (n, n), 255)
    save(Image.merge("RGBA", (white, white, white, alpha)), "burst")


def hourglass():
    """128 x 64: on the left the glass (two bulbs in a frame), on the right the sand that fills both bulbs. The game
    draws the left over a part of the right: the top bulb's sand cut from above, the bottom bulb's cut to its height
    (DuelWindow.lua: W.GLASS has the bulbs' places)."""
    n, S = 64, 4
    def bulbs(d, fill, outline=None, width=0, inset=0):
        c = n * S / 2
        top, neck, floor = (9 + inset) * S, 32 * S, (55 - inset) * S
        half, nk = (19 - inset) * S, max(1.2, 2.2 - inset * 0.3) * S
        up = [(c - half, top), (c + half, top), (c + nk, neck - inset * S * 0.4), (c - nk, neck - inset * S * 0.4)]
        down = [(c - nk, neck + inset * S * 0.4), (c + nk, neck + inset * S * 0.4), (c + half, floor), (c - half, floor)]
        for poly in (up, down):
            d.polygon(poly, fill=fill)
            if outline:
                d.line(poly + [poly[0]], fill=outline, width=width, joint="curve")
    glass = Image.new("RGBA", (n * S, n * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(glass)
    bulbs(d, (255, 255, 255, 46), (255, 255, 255, 255), int(1.6 * S))
    for y0 in (4, 56):                                            # the wooden ends
        d.rounded_rectangle([8 * S, y0 * S, 56 * S, (y0 + 5) * S], radius=2 * S, fill=(255, 255, 255, 255))
    for x in (11, 51):                                            # and the posts between them
        d.line([(x * S, 9 * S), (x * S, 56 * S)], fill=(255, 255, 255, 190), width=int(1.4 * S))
    sand = Image.new("RGBA", (n * S, n * S), (0, 0, 0, 0))
    bulbs(ImageDraw.Draw(sand), (255, 255, 255, 255), inset=2.6)
    out = Image.new("RGBA", (128, 64), (0, 0, 0, 0))
    out.paste(glass.resize((n, n), Image.LANCZOS), (0, 0))
    out.paste(sand.resize((n, n), Image.LANCZOS), (64, 0))
    save(out, "hourglass")


leather()
hourglass()
wood()
card_face()
card_frame()
card_back()
gem()
slash()
burst()
felt()                                  # (last: the pictures before it stay as they were drawn)

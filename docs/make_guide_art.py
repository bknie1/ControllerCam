"""Draws the Field Guide's textures (ControllerCam_HUD_Guide/Media, 32-bit TGA, power-of-two sizes) with Pillow
and numpy:

  cover     the dark look's page: blue-black vellum, pebbled, lit from the top left, darker to its edges
  paper     the book look's page where the client has no spellbook parchment: fibres, stains, burnt edges
  grain     the panels' fill: fine leather grain, grey, tiled and tinted in the game (it wraps at its edges)
  shade     a panel's inner shadow: black, strongest at the edge, cut in nine by the game
  glow      the light on the chosen row: white, strongest at its left, tinted and added
  tab       a tab's plate: its top corners rounded, lighter at the top, cut in three by the game
  rule      the rule under the title: a line that fades at both ends, a lozenge in its middle; white, tinted
  plinth    behind a creature's likeness: a soft light from above and the ground's shadow under its feet
  corner    the gilt bracket in each corner of the window: white, tinted, turned by the game
  pip       the mark of a new entry: a four-pointed star, white, tinted
  ring      a ring of light that opens out when something is learned: white, tinted

Every picture is made from a fixed seed, so running this again gives the same files.

    python docs/make_guide_art.py ControllerCam_HUD_Guide/Media
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
RNG = np.random.default_rng(1203)


def save(img, name):
    img.convert("RGBA").save(os.path.join(OUT, name + ".tga"), compression=None)
    print(name, img.size)


def blur(a, s):
    img = Image.fromarray(np.uint8(np.clip(a, 0, 1) * 255), "L").filter(ImageFilter.GaussianBlur(s))
    return np.asarray(img, dtype=np.float32) / 255.0


def wrap_blur(a, s):
    """Blurred so that the picture still meets itself at its edges (for a texture the game tiles)."""
    h, w = a.shape
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    k = np.exp(-2 * (np.pi * s) ** 2 * (fx * fx + fy * fy))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * k)).astype(np.float32)


def noise(h, w):
    return RNG.random((h, w), dtype=np.float32)


def spread(a):
    lo, hi = float(a.min()), float(a.max())
    return (a - lo) / max(1e-6, hi - lo)


def lit(height, strength):
    """A height field lit from the top left: how much brighter or darker each point is."""
    gy, gx = np.gradient(height)
    shade = -(gx + gy)
    return np.clip(shade / max(1e-6, np.abs(shade).max()) * strength, -1, 1)


def rgb(base, k):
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


def white(alpha):
    """A white picture with this alpha (0-1): the game tints it."""
    a = np.ones(alpha.shape + (3,), dtype=np.float32)
    return to_image(a, alpha)


def edge_dist(h, w):
    """How far each point is from the nearest edge, in pixels."""
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    return np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y))


def pebble(h, w, fine=1.0, coarse=3.0, blurer=blur):
    a = spread(blurer(noise(h, w), fine))
    b = spread(blurer(noise(h, w), coarse))
    c = spread(blurer(noise(h, w), coarse * 4))
    return spread(a * 0.5 + b * 0.35 + c * 0.3)


# ---------------------------------------------------------------------------
def cover():
    """Blue-black vellum: the dark page. Quiet enough for pale words anywhere on it."""
    n = 512
    height = pebble(n, n, 0.9, 2.6)
    k = 1 + lit(height, 0.22) + (spread(blur(noise(n, n), 40)) - 0.5) * 0.16
    y, x = np.mgrid[0:n, 0:n].astype(np.float32) / (n - 1)
    k *= 1.1 - 0.22 * y - 0.06 * x                              # (a lamp over its top left)
    d = edge_dist(n, n)
    k *= 0.62 + 0.38 * np.clip(d / 70.0, 0, 1) ** 0.7            # darker to its edges
    save(to_image(rgb((0.098, 0.104, 0.122), k)), "cover")


def paper():
    """Parchment: fibres, a few stains, and edges the years have browned."""
    n = 512
    fibres = spread(blur(noise(n, n), 0.7)) * 0.5 + spread(np.asarray(
        Image.fromarray(np.uint8(noise(n // 8, n) * 255), "L").resize((n, n), Image.BICUBIC), dtype=np.float32) / 255) * 0.5
    cloud = spread(blur(noise(n, n), 26))
    stain = np.clip(spread(blur(noise(n, n), 14)) - 0.62, 0, 1) * 2.2
    k = 0.93 + (fibres - 0.5) * 0.09 + (cloud - 0.5) * 0.14 - stain * 0.12
    d = edge_dist(n, n) + (cloud - 0.5) * 30
    burn = np.clip(1 - d / 46.0, 0, 1) ** 1.6
    base = rgb((0.87, 0.79, 0.62), k)
    dark = np.array((0.42, 0.29, 0.14), dtype=np.float32)
    out = base * (1 - burn[..., None] * 0.62) + dark * burn[..., None] * 0.62
    save(to_image(out), "paper")


def grain():
    """Fine leather grain, grey: the game tiles it over a panel and tints it."""
    n = 256
    height = pebble(n, n, 0.9, 2.4, wrap_blur)
    k = 0.62 + lit(height, 0.2) + (spread(wrap_blur(noise(n, n), 22)) - 0.5) * 0.1
    save(to_image(rgb((1, 1, 1), k)), "grain")


def shade():
    """A panel's inner shadow: black, deepest at its edge."""
    n = 64
    d = edge_dist(n, n)
    a = np.clip(1 - d / 18.0, 0, 1) ** 1.8 * 0.85
    save(to_image(np.zeros((n, n, 3), dtype=np.float32), a), "shade")


def glow():
    """The chosen row's light: from its left edge, dying to the right, soft above and below."""
    w, h = 256, 64
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    along = np.clip(1 - x / (w - 1), 0, 1) ** 1.5
    across = np.clip(1 - np.abs(y / (h - 1) * 2 - 1) ** 2.4, 0, 1)
    save(white(along * (0.35 + 0.65 * across)), "glow")


def tab():
    """A tab's plate: rounded at the top, lighter there, open at its foot."""
    w, h, r = 64, 64, 9
    mask = Image.new("L", (w * 4, h * 4), 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle((2, 2, w * 4 - 3, h * 4 + r * 8), radius=r * 4, fill=255)
    mask = np.asarray(mask.resize((w, h), Image.LANCZOS), dtype=np.float32) / 255
    y = np.mgrid[0:h, 0:w][0].astype(np.float32) / (h - 1)
    k = 1.0 - 0.55 * y                                        # (lighter at the top, into the page at its foot)
    edge = np.clip(1 - edge_dist(h, w) / 2.0, 0, 1) * (y < 0.9)   # a brighter rim
    a = mask * np.clip(0.55 * k + edge * 0.35, 0, 1)
    save(white(a), "tab")


def rule():
    """A line that fades at both ends, with a lozenge in the middle."""
    w, h = 512, 16
    img = Image.new("L", (w * 2, h * 2), 0)
    d = ImageDraw.Draw(img)
    cy = h
    d.rectangle((0, cy - 1, w * 2, cy), fill=255)
    cx = w
    d.polygon([(cx - 18, cy), (cx, cy - 9), (cx + 18, cy), (cx, cy + 9)], fill=255)
    d.polygon([(cx - 9, cy), (cx, cy - 4), (cx + 9, cy), (cx, cy + 4)], fill=70)
    for off in (-34, 34):
        d.ellipse((cx + off - 3, cy - 3, cx + off + 3, cy + 3), fill=255)
    a = np.asarray(img.resize((w, h), Image.LANCZOS), dtype=np.float32) / 255
    x = np.mgrid[0:h, 0:w][1].astype(np.float32) / (w - 1)
    fade = np.clip(1 - np.abs(x * 2 - 1) ** 3.0, 0, 1)
    save(white(a * fade), "rule")


def plinth():
    """Behind a likeness: light from above, and the ground's shadow under its feet."""
    n = 256
    y, x = np.mgrid[0:n, 0:n].astype(np.float32) / (n - 1)
    light = np.clip(1 - np.sqrt(((x - 0.5) / 0.52) ** 2 + ((y - 0.4) / 0.6) ** 2), 0, 1) ** 1.5
    ground = np.clip(1 - np.sqrt(((x - 0.5) / 0.36) ** 2 + ((y - 0.88) / 0.07) ** 2), 0, 1) ** 0.8
    col = np.zeros((n, n, 3), dtype=np.float32)
    warm = np.array((1.0, 0.93, 0.78), dtype=np.float32)
    a_light, a_ground = light * 0.2, ground * 0.6
    a = a_light * (1 - a_ground) + a_ground
    col[:] = warm
    col *= (a_light * (1 - a_ground) / np.maximum(a, 1e-6))[..., None]   # (the shadow is black)
    save(to_image(col, a), "plinth")


def corner():
    """A gilt bracket for a corner (drawn for the top left): two lines that meet, a small leaf where they do."""
    n = 64
    img = Image.new("L", (n * 4, n * 4), 0)
    d = ImageDraw.Draw(img)
    s = 4
    d.rectangle((6 * s, 6 * s, 58 * s, 7 * s + 2), fill=255)             # along the top
    d.rectangle((6 * s, 6 * s, 7 * s + 2, 58 * s), fill=255)             # down the side
    d.rectangle((11 * s, 11 * s, 40 * s, 11 * s + 3), fill=150)          # a fainter pair inside
    d.rectangle((11 * s, 11 * s, 11 * s + 3, 40 * s), fill=150)
    d.polygon([(6 * s, 6 * s), (19 * s, 9 * s), (15 * s, 15 * s), (9 * s, 19 * s)], fill=255)   # the leaf
    d.ellipse((11 * s, 11 * s, 14 * s, 14 * s), fill=60)
    a = np.asarray(img.resize((n, n), Image.LANCZOS), dtype=np.float32) / 255
    y, x = np.mgrid[0:n, 0:n].astype(np.float32) / (n - 1)
    a *= np.clip(1.25 - np.maximum(x, y) * 1.1, 0, 1)                    # (dying away from the corner)
    save(white(a), "corner")


def pip():
    """A four-pointed star: something new."""
    n = 32
    y, x = np.mgrid[0:n, 0:n].astype(np.float32)
    dx, dy = np.abs(x - (n - 1) / 2) / (n / 2), np.abs(y - (n - 1) / 2) / (n / 2)
    star = np.clip(1 - (dx ** 0.55 + dy ** 0.55) ** 1.8, 0, 1)
    core = np.clip(1 - np.sqrt(dx * dx + dy * dy) * 2.6, 0, 1)
    save(white(np.clip(star * 1.6 + core * 0.6, 0, 1)), "pip")


def ring():
    """A ring of light."""
    n = 128
    y, x = np.mgrid[0:n, 0:n].astype(np.float32)
    r = np.sqrt((x - (n - 1) / 2) ** 2 + (y - (n - 1) / 2) ** 2) / (n / 2)
    a = np.clip(1 - np.abs(r - 0.78) / 0.14, 0, 1) ** 1.6
    save(white(a), "ring")


for fn in (cover, paper, grain, shade, glow, tab, rule, plinth, corner, pip, ring):
    fn()

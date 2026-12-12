"""Draws the dice of Liar's Dice (ControllerCam_HUD_Cards/Media, 32-bit TGA, power-of-two sizes) with Pillow and
numpy:

  die1 .. die6   a bone die seen from above, its pips burnt in. The one is the wild face: a single large pip in
                 oxblood with a gilt ring, so it is told apart at a glance
  cup            an oxblood leather dice cup, mouth down on the table: stitched near its rim, a gilt band near its top

Every picture is made from a fixed seed, so running this again gives the same files.

    python docs/make_dice_art.py ControllerCam_HUD_Cards/Media
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
RNG = np.random.default_rng(2611)
S = 4                                   # everything is drawn this many times larger, then brought down


def save(img, name):
    img.convert("RGBA").save(os.path.join(OUT, name + ".tga"), compression=None)
    print(name, img.size)


def grain(n, strength, blur):
    """A little unevenness, as a grey picture round 128."""
    a = RNG.random((n, n), dtype=np.float32)
    img = Image.fromarray(np.uint8(a * 255), "L").filter(ImageFilter.GaussianBlur(blur))
    a = np.asarray(img, dtype=np.float32) / 255.0
    a = (a - a.min()) / max(1e-6, a.max() - a.min())
    return np.uint8(np.clip(128 + (a - 0.5) * 2 * strength, 0, 255))


def tint(img, grey):
    """img lighter and darker by a grey picture round 128."""
    a = np.asarray(img.convert("RGBA"), dtype=np.float32).copy()
    k = grey.astype(np.float32) - 128.0
    for i in range(3):
        a[..., i] = np.clip(a[..., i] + k, 0, 255)
    return Image.fromarray(np.uint8(a), "RGBA")


# ---------------------------------------------------------------------------
# The dice
# ---------------------------------------------------------------------------
BONE, BONE_EDGE = (236, 224, 196), (120, 96, 66)
PIP, PIP_LIGHT = (50, 34, 24), (96, 72, 52)
WILD, GILT = (150, 28, 24), (222, 176, 84)
# where the pips are, in thirds of the face
SPOTS = {
    1: [(1, 1)],
    2: [(0, 0), (2, 2)],
    3: [(0, 0), (1, 1), (2, 2)],
    4: [(0, 0), (2, 0), (0, 2), (2, 2)],
    5: [(0, 0), (2, 0), (1, 1), (0, 2), (2, 2)],
    6: [(0, 0), (2, 0), (0, 1), (2, 1), (0, 2), (2, 2)],
}


def die(face):
    n = 64 * S
    m, r = 3 * S, 13 * S                                      # room round it, and its corners
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([m, m, n - m - 1, n - m - 1], radius=r, fill=BONE + (255,))
    # rounded over at the edges: lit from the top left, in shade at the bottom right
    shape = Image.new("L", (n, n), 0)
    ImageDraw.Draw(shape).rounded_rectangle([m, m, n - m - 1, n - m - 1], radius=r, fill=255)
    soft = shape.filter(ImageFilter.GaussianBlur(5 * S))
    a = np.asarray(soft, dtype=np.float32) / 255.0
    gy, gx = np.gradient(a)
    light = np.clip((gx + gy) * 34, -1, 1)                    # (rising towards the middle from the top left: lit)
    rgb = np.asarray(img, dtype=np.float32)
    for i in range(3):
        rgb[..., i] = np.clip(rgb[..., i] + light * (58 if i < 2 else 46), 0, 255)
    img = Image.fromarray(np.uint8(rgb), "RGBA")
    img = tint(img, grain(n, 7, 2.2 * S))
    img.putalpha(shape)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([m, m, n - m - 1, n - m - 1], radius=r, outline=BONE_EDGE + (255,), width=int(1.2 * S))
    # the pips
    step = (n - 2 * m) * 0.25                                 # (the pips sit a quarter of the face apart)
    for (cx, cy) in SPOTS[face]:
        x, y = n / 2 + step * (cx - 1), n / 2 + step * (cy - 1)
        if face == 1:
            pr = 11.5 * S
            d.ellipse([x - pr - 2.4 * S, y - pr - 2.4 * S, x + pr + 2.4 * S, y + pr + 2.4 * S], fill=GILT + (255,))
            d.ellipse([x - pr, y - pr, x + pr, y + pr], fill=WILD + (255,))
            d.ellipse([x - pr * 0.55, y - pr * 0.7, x + pr * 0.1, y - pr * 0.15], fill=(196, 70, 60, 255))
        else:
            pr = 5.2 * S
            d.ellipse([x - pr, y - pr, x + pr, y + pr], fill=PIP + (255,))
            d.ellipse([x - pr * 0.35, y + pr * 0.1, x + pr * 0.7, y + pr * 0.8], fill=PIP_LIGHT + (255,))
            d.ellipse([x - pr * 0.8, y - pr * 0.8, x + pr * 0.55, y + pr * 0.45], fill=PIP + (255,))
    save(img.resize((64, 64), Image.LANCZOS), "die%d" % face)


# ---------------------------------------------------------------------------
# The cup
# ---------------------------------------------------------------------------
def cup():
    n = 128 * S
    top, rim = 14 * S, 116 * S                                # its closed end (up), its mouth (down, on the table)
    half_top, half_rim = 34 * S, 52 * S
    c = n / 2
    shape = Image.new("L", (n, n), 0)
    sd = ImageDraw.Draw(shape)
    sd.polygon([(c - half_top, top + 8 * S), (c + half_top, top + 8 * S), (c + half_rim, rim), (c - half_rim, rim)], fill=255)
    sd.ellipse([c - half_top, top, c + half_top, top + 16 * S], fill=255)             # the rounded closed end
    sd.ellipse([c - half_rim, rim - 7 * S, c + half_rim, rim + 7 * S], fill=255)      # the mouth's curve
    # leather: darker at both sides (it is round), a little grain
    y, x = np.mgrid[0:n, 0:n].astype(np.float32)
    across = np.clip(np.abs(x - c) / half_rim, 0, 1)
    k = 1.08 - 0.62 * across ** 1.8 + 0.1 * np.exp(-((x - (c - 16 * S)) / (9 * S)) ** 2)   # (a sheen left of the middle)
    k = k * (1.05 - 0.2 * (y - top) / (rim - top))
    base = (112, 40, 30)                                      # (oxblood, as the deck's back is)
    rgb = np.zeros((n, n, 3), dtype=np.float32)
    for i in range(3):
        rgb[..., i] = np.clip(base[i] * k, 0, 255)
    img = Image.fromarray(np.uint8(rgb), "RGB").convert("RGBA")
    img = tint(img, grain(n, 12, 1.4 * S))
    img.putalpha(shape)
    d = ImageDraw.Draw(img)

    def band(y0, y1, half0, half1, fill, sag):
        """A band round the cup: a strip that sags in the middle, as a ring seen from a little above."""
        pts = []
        for i in range(25):
            t = i / 24.0
            pts.append((c - half0 + 2 * half0 * t, y0 + sag * (1 - (2 * t - 1) ** 2)))
        for i in range(25):
            t = 1 - i / 24.0
            pts.append((c - half1 + 2 * half1 * t, y1 + sag * (1 - (2 * t - 1) ** 2)))
        d.polygon(pts, fill=fill)

    def half_at(yy):
        return half_top + (half_rim - half_top) * (yy - top - 8 * S) / (rim - top - 8 * S)

    # a gilt band near the closed end, a darker strap near the mouth with its stitches
    band(30 * S, 35 * S, half_at(30 * S), half_at(35 * S), (206, 160, 72, 255), 3 * S)
    band(31 * S, 32.2 * S, half_at(31 * S) - S, half_at(32.2 * S) - S, (248, 216, 140, 255), 3 * S)
    band(96 * S, 108 * S, half_at(96 * S), half_at(108 * S), (58, 20, 14, 255), 5 * S)
    for i in range(13):
        t = (i + 0.5) / 13.0
        hx = half_at(102 * S) - 4 * S
        x0 = c - hx + 2 * hx * t
        y0 = 102 * S + 5 * S * (1 - (2 * t - 1) ** 2)
        d.line([(x0 - 2.2 * S, y0), (x0 + 2.2 * S, y0)], fill=(222, 186, 128, 255), width=int(1.3 * S))
    alpha = img.getchannel("A")
    out = img.resize((128, 128), Image.LANCZOS)
    out.putalpha(shape.resize((128, 128), Image.LANCZOS))
    # a dark line round it, so it stands off the leather of the table
    edge = shape.filter(ImageFilter.FIND_EDGES).filter(ImageFilter.GaussianBlur(1.2 * S)).resize((128, 128), Image.LANCZOS)
    dark = Image.new("RGBA", (128, 128), (36, 18, 8, 255))
    out = Image.composite(dark, out, edge.point(lambda v: min(255, int(v * 2.2))))
    out.putalpha(shape.resize((128, 128), Image.LANCZOS))
    save(out, "cup")


for face in range(1, 7):
    die(face)
cup()

"""Builds the ControllerCam gallery (docs/gallery/NN-name.jpg) from the screenshots in docs/gallery/shots, in the look
of main-image.png and hud-image.png: graded, the logo and a short title top left, the feature lifted out and enlarged
where it is small, one or two callouts, chips of what it does along the bottom. Other players' names and the chat are
painted out. The last one is a joke on purpose.

    python docs/make_gallery.py                 every image
    python docs/make_gallery.py 05 09           only these, by number
    python docs/make_gallery.py --sheet out.jpg every image, then a contact sheet of them all

Needs Pillow and numpy, and the Windows fonts (Bahnschrift, Segoe UI, Segoe UI Emoji, Impact, Comic Sans).
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageFont, ImageStat

HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.path.join(HERE, "gallery", "shots")
OUT = os.path.join(HERE, "gallery")
LOGO = os.path.join(HERE, "logo.png")
FONTS = r"C:\Windows\Fonts"
BW, BH = 2000, 1125
S = 2                                                   # the overlay is drawn at 2x and scaled down
NAVY = (24, 34, 78)
INK = (14, 18, 40)
RED = (234, 84, 96)
GOLD = (250, 196, 78)
WHITE = (255, 255, 255)
CHAT = (36, 812, 640, 1052)                             # the chat, bottom left, in every shot taken with it on


def font(name, size):
    return ImageFont.truetype(os.path.join(FONTS, name), int(size * S))


def shot(name):
    return Image.open(os.path.join(SHOTS, name)).convert("RGB")


def scaled(box, k):
    return tuple(int(round(v * k)) for v in box)


# ---------------------------------------------------------------------------------------------------- the scene

def grade(img, contrast=1.08, color=1.10, bright=1.05, vig=0.55, title=(1000, 300, 0.8), foot=930, foot_k=0.9):
    """A little richer, a vignette, a dark wash top left for the title and along the bottom for the chips."""
    img = img.resize((BW, BH), Image.LANCZOS) if img.size != (BW, BH) else img.copy()
    img = ImageEnhance.Contrast(img).enhance(contrast)
    img = ImageEnhance.Color(img).enhance(color)
    img = ImageEnhance.Brightness(img).enhance(bright)
    y, x = np.mgrid[0:BH, 0:BW].astype(np.float32)
    dx, dy = (x - BW / 2) / (BW / 2), (y - BH / 2) / (BH / 2)
    m = np.clip((np.sqrt(dx * dx * 0.8 + dy * dy) - 0.62) / 0.9, 0, 1) ** 1.6 * vig
    if title:
        m += np.clip(1 - x / title[0], 0, 1) * np.clip(1 - y / title[1], 0, 1) * title[2]
    if foot:
        m += np.clip((y - foot) / (BH - foot), 0, 1) ** 1.2 * foot_k
    mask = Image.fromarray((np.clip(m, 0, 1) * 215).astype(np.uint8), "L")
    return Image.composite(Image.new("RGB", (BW, BH), INK), img, mask)


def feathered(boxes, feather=8, radius=18):
    m = Image.new("L", (BW, BH), 0)
    d = ImageDraw.Draw(m)
    g = int(feather * 1.6)                              # grown first, so the box itself is fully covered
    for x0, y0, x1, y1 in boxes:
        d.rounded_rectangle((x0 - g, y0 - g, x1 + g, y1 + g), radius=radius + g, fill=255)
    return m.filter(ImageFilter.GaussianBlur(feather))


def hide(img, boxes, blur=22, k=0.6, feather=18):
    """Blurred past reading and a little darker, so the scene still shows through."""
    if not boxes:
        return img
    hidden = ImageEnhance.Brightness(img.filter(ImageFilter.GaussianBlur(blur))).enhance(k)
    return Image.composite(hidden, img, feathered(boxes, feather))


def dim(img, boxes, k=0.5, blur=2, feather=24):
    """UI that is not the point of the picture, pushed back."""
    pushed = ImageEnhance.Brightness(ImageEnhance.Color(img.filter(ImageFilter.GaussianBlur(blur))).enhance(0.6))
    return Image.composite(pushed.enhance(k), img, feathered(boxes, feather))


def lift(img, boxes, letter=172, depth=170):
    """Bright text over a busy ground: a soft dark bed under it, its letters kept as bright as they were."""
    bed = Image.new("L", (BW, BH), 0)
    bd = ImageDraw.Draw(bed)
    for x0, y0, x1, y1 in boxes:
        bd.rounded_rectangle((x0 - 30, y0 - 22, x1 + 30, y1 + 22), radius=40, fill=depth)
    bed = bed.filter(ImageFilter.GaussianBlur(26))
    letters = img.convert("L").point(lambda v: 255 if v > letter else 0).filter(ImageFilter.MaxFilter(3))
    bed = ImageChops.subtract(bed, letters)
    return Image.composite(ImageEnhance.Brightness(img).enhance(0.42), img, bed)


def pop(img, boxes):
    """Faint text over a busy ground: the ground muted and darkened, the lighter letters pulled apart from it."""
    for x0, y0, x1, y1 in boxes:
        crop = img.crop((x0, y0, x1, y1))
        grey = ImageEnhance.Color(crop).enhance(0.5)
        mean = ImageStat.Stat(grey.convert("L")).mean[0]
        popped = grey.point(lambda v: max(0, min(255, int(mean * 0.55 + (v - mean) * 2.6))))
        mask = Image.new("L", crop.size, 0)
        ImageDraw.Draw(mask).rounded_rectangle((24, 18, crop.width - 24, crop.height - 18), radius=30, fill=255)
        img.paste(Image.composite(popped, crop, mask.filter(ImageFilter.GaussianBlur(16))), (x0, y0))
    return img


def rounded_mask(size, radius, ss=4):
    w, h = size
    m = Image.new("L", (w * ss, h * ss), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, w * ss - 1, h * ss - 1), radius=radius * ss, fill=255)
    return m.resize(size, Image.LANCZOS)


# ---------------------------------------------------------------------------------------------------- the canvas

class Canvas:
    def __init__(self, base):
        self.base = base.convert("RGB")
        self.ov = Image.new("RGBA", (BW * S, BH * S), (0, 0, 0, 0))

    @property
    def d(self):
        return ImageDraw.Draw(self.ov)

    # -- things drawn into the scene itself (under the overlay)
    def card(self, crop, box, radius=14, edge=GOLD, shadow=0.7):
        """A part of a screenshot, enlarged and set over the scene with a shadow and a gold hairline."""
        x0, y0, x1, y1 = box
        w, h = x1 - x0, y1 - y0
        grow = w / crop.width
        img = crop.resize((w, h), Image.LANCZOS)
        if grow > 1.05:
            img = img.filter(ImageFilter.UnsharpMask(radius=1.4, percent=70, threshold=2))
        if shadow:
            sh = Image.new("L", (BW, BH), 0)
            ImageDraw.Draw(sh).rounded_rectangle((x0 - 4, y0 + 8, x1 + 4, y1 + 18), radius=radius + 6,
                                                 fill=int(255 * shadow))
            self.base = Image.composite(Image.new("RGB", (BW, BH), (6, 8, 20)), self.base,
                                        sh.filter(ImageFilter.GaussianBlur(22)))
        self.base.paste(img, (x0, y0), rounded_mask((w, h), radius))
        if edge:
            self.d.rounded_rectangle([x0 * S, y0 * S, x1 * S, y1 * S], radius=radius * S, outline=edge + (215,),
                                     width=int(2.5 * S))

    def zoom(self, src, dst):
        """The two outer lines from where a thing sits to its enlarged card, with a faint fill between."""
        a = [(src[0], src[1], 0), (src[2], src[1], 0), (src[2], src[3], 0), (src[0], src[3], 0)]
        b = [(dst[0], dst[1], 1), (dst[2], dst[1], 1), (dst[2], dst[3], 1), (dst[0], dst[3], 1)]
        hull = convex_hull(a + b)
        layer = Image.new("RGBA", (BW * S, BH * S), (0, 0, 0, 0))
        ld = ImageDraw.Draw(layer)
        ld.polygon([(p[0] * S, p[1] * S) for p in hull], fill=(255, 255, 255, 30))
        for i in range(len(hull)):
            p, q = hull[i], hull[(i + 1) % len(hull)]
            if p[2] != q[2]:
                ld.line([(p[0] * S, p[1] * S), (q[0] * S, q[1] * S)], fill=(255, 255, 255, 170), width=int(2 * S))
        layer = layer.resize((BW, BH), Image.LANCZOS)
        base = self.base.convert("RGBA")
        base.alpha_composite(layer)
        self.base = base.convert("RGB")
        self.d.rounded_rectangle([(src[0] - 4) * S, (src[1] - 4) * S, (src[2] + 4) * S, (src[3] + 4) * S],
                                 radius=10 * S, outline=(255, 255, 255, 200), width=int(2 * S))

    # -- the overlay
    def text(self, xy, s, fnt, fill=WHITE + (255,), glow=(30, 42, 96, 255), off=3, anchor="la"):
        x, y = xy[0] * S, xy[1] * S
        d = self.d
        l, t, r, b = d.textbbox((x, y), s, font=fnt, anchor=anchor)
        pad = 40 * S
        patch = Image.new("RGBA", (r - l + pad * 2, b - t + pad * 2), (0, 0, 0, 0))
        ImageDraw.Draw(patch).text((x - l + pad + off * S, y - t + pad + off * S), s, font=fnt,
                                   fill=(10, 14, 34, 200), anchor=anchor)
        self.ov.alpha_composite(patch.filter(ImageFilter.GaussianBlur(5 * S)), (l - pad, t - pad))
        d = self.d
        d.text((x, y), s, font=fnt, fill=fill, anchor=anchor, stroke_width=int(2 * S), stroke_fill=glow)
        d.text((x, y), s, font=fnt, fill=fill, anchor=anchor)
        return (r - l) / S

    def title(self, title, sub, compact=False, accent=None):
        if compact:                                     # fits the 124 px top band of a cinematic shot
            ls, lx, ly, ty, ts, sy, ss, by = 92, 56, 16, 12, 58, 80, 23, 112
        else:
            ls, lx, ly, ty, ts, sy, ss, by = 118, 70, 44, 40, 68, 122, 27, 176
        logo = Image.open(LOGO).convert("RGBA").resize((ls * S, ls * S), Image.LANCZOS)
        self.ov.alpha_composite(logo, (lx * S, ly * S))
        tx = lx + ls + 20
        w = self.text((tx, ty), title, font("bahnschrift.ttf", ts), off=4)
        if accent:
            self.text((tx + w + 16, ty), accent, font("bahnschrift.ttf", ts), fill=GOLD + (255,), off=4)
        self.text((tx + 4, sy), sub, font("segoeuib.ttf", ss), fill=(232, 240, 255, 255), glow=(24, 34, 84, 255))
        d = self.d
        d.rounded_rectangle([(lx + 4) * S, by * S, (lx + 260) * S, (by + 7) * S], radius=4 * S, fill=GOLD + (255,))
        d.rounded_rectangle([(lx + 272) * S, by * S, (lx + 322) * S, (by + 7) * S], radius=4 * S, fill=RED + (255,))

    def pill(self, x, y, label, fnt=None, h=50, bg=NAVY + (232,), fg=WHITE + (255,), edge=(255, 255, 255, 130)):
        fnt = fnt or font("segoeuib.ttf", 26)
        d = self.d
        w = d.textlength(label, font=fnt) / S + 40
        d.rounded_rectangle([x * S, y * S, (x + w) * S, (y + h) * S], radius=(h / 2) * S, fill=bg, outline=edge,
                            width=2 * S)
        d.text(((x + 20) * S, (y + h / 2) * S), label, font=fnt, fill=fg, anchor="lm")
        return w

    def tab(self, x, y, label):
        """A gold label sitting on the top edge of a card."""
        return self.pill(x, y, label, font("segoeuib.ttf", 22), h=40, bg=GOLD + (245,), fg=NAVY + (255,),
                         edge=(255, 240, 200, 200))

    def ring(self, x, y):
        d = self.d
        d.ellipse([(x - 6) * S, (y - 6) * S, (x + 6) * S, (y + 6) * S], fill=WHITE + (255,))
        d.ellipse([(x - 15) * S, (y - 15) * S, (x + 15) * S, (y + 15) * S], outline=GOLD + (255,), width=int(3.5 * S))

    def callout(self, point, pill, label, side="left", fnt=None):
        """A ringed dot on the thing, a line, and a labelled pill (pill: its top left; side: where the line leaves)."""
        fnt = fnt or font("segoeuib.ttf", 26)
        h = 50
        w = self.d.textlength(label, font=fnt) / S + 40
        px, py = pill
        start = {"left": (px, py + h / 2), "right": (px + w, py + h / 2), "top": (px + w / 2, py),
                 "bottom": (px + w / 2, py + h)}[side]
        self.d.line([(start[0] * S, start[1] * S), (point[0] * S, point[1] * S)], fill=(255, 255, 255, 235),
                    width=int(3.5 * S))
        self.ring(*point)
        self.pill(px, py, label, fnt)

    def side_label(self, edge_xy, x, label, fnt=None):
        """A label beside a card, joined to the row it names by a short line."""
        ex, ey = edge_xy
        fnt = fnt or font("segoeuib.ttf", 24)
        self.d.line([(ex * S, ey * S), (x * S, ey * S)], fill=(255, 255, 255, 235), width=int(3 * S))
        self.d.ellipse([(ex - 7) * S, (ey - 7) * S, (ex + 7) * S, (ey + 7) * S], fill=GOLD + (255,),
                       outline=WHITE + (255,), width=int(2 * S))
        self.pill(x, ey - 23, label, fnt, h=46)

    def footer(self, chips, tag="WoW: Forever  ·  Gamepad UI", y=1046):
        fnt = font("segoeuib.ttf", 26)
        x = 44
        for c in chips:
            x += self.pill(x, y, c, fnt, h=48, bg=NAVY + (215,), edge=(255, 255, 255, 90)) + 10
        if tag:
            tf = font("segoeui.ttf", 24)
            w = self.d.textlength(tag, font=tf) / S + 40
            self.pill(BW - 44 - w, y + 2, tag, tf, h=44, bg=NAVY + (180,), edge=(255, 255, 255, 90))

    def save(self, name):
        out = self.base.convert("RGBA")
        out.alpha_composite(self.ov.resize((BW, BH), Image.LANCZOS))
        path = os.path.join(OUT, name + ".jpg")
        out.convert("RGB").save(path, quality=90, optimize=True)
        print("saved", path)
        return path


def convex_hull(pts):
    pts = sorted(set(pts), key=lambda p: (p[0], p[1]))

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


# ---------------------------------------------------------------------------------------------------- the images

def camera():
    src = shot("in-town-over-the-shoulder.jpg")
    k = src.width / BW
    base = grade(src)
    base = hide(base, [CHAT, (262, 425, 385, 458), (1835, 990, 2000, 1125)])   # chat, a name, the tooltip
    base = dim(base, [(1645, 370, 2000, 600)])
    c = Canvas(base)
    fp = shot("first-person-wrath.jpg")
    c.card(fp.crop(scaled((300, 430, 1300, 993), fp.width / BW)), (1352, 606, 1932, 932))
    c.tab(1352, 566, "FIRST PERSON, ALL THE WAY IN")
    c.callout((1195, 137), (1250, 172), "YOUR TARGET, WHERE YOU LOOK", "left")
    c.callout((700, 905), (812, 840), "OVER THE SHOULDER IN TOWN", "left")
    c.title("Action camera", "Every zoom has its own view")
    c.footer(["Town stroll in cities", "Action out in the world", "Every view tuned on its own"])
    return c.save("01-action-camera")


def cast_bars():
    src = shot("entangling-roots-cast.jpg")
    base = grade(src)
    base = hide(base, [CHAT])
    base = dim(base, [(1640, 370, 2000, 900)])
    c = Canvas(base)
    bar = (770, 770, 1232, 874)                         # every cast bar shot sits in the same place on the screen
    y = 292
    for name in ("first-person-wrath.jpg", "hearthstone-cast.jpg", "entangling-roots-cast.jpg"):
        im = shot(name)
        c.card(im.crop(scaled(bar, im.width / BW)), (70, y, 710, y + 144), radius=12)
        y += 172
    c.callout((1226, 832), (1290, 868), "ON YOUR OWN CAST BAR", "left")
    c.title("Cast bars", "Each kind of spell plays out on the bar")
    c.footer(["Lightning for nature, flames for fire", "Brighter as it fills", "Rumbles with the cast"])
    return c.save("02-cast-bars")


def nameplates():
    src = shot("nameplate-entangling-roots.jpg")
    k = src.width / BW
    base = grade(src)
    base = hide(base, [CHAT, (1700, 962, 2000, 1125)])
    base = dim(base, [(1640, 370, 2000, 880)])
    c = Canvas(base)
    plate = (820, 418, 1115, 492)
    card = (684, 236, 1251, 378)
    c.zoom((828, 424, 1108, 487), card)
    c.card(src.crop(scaled(plate, k)), card, radius=12)
    c.tab(684, 196, "YOUR TARGET'S NAMEPLATE, UP CLOSE")
    c.callout((1212, 138), (1290, 196), "SAME ON YOUR TARGET", "left")
    c.title("Nameplates", "Health, threat and quest marks at a glance")
    c.footer(["Full, minimal or mini", "Crowd control always shows", "Low health throbs red"])
    return c.save("03-nameplates")


def stories_flight():
    src = shot("flight-story-dialogue.jpg")
    base = grade(src, vig=0.35, title=None, foot=None)
    base = lift(base, [(1160, 728, 1690, 840)])
    base = pop(base, [(262, 290, 860, 400)])          # the line still fading in: faint, so pulled apart
    c = Canvas(base)
    c.tab(300, 252, "SAID OUT LOUD")
    c.tab(1178, 672, "THEN THOUGHT, ACROSS THE SCREEN")
    c.callout((1222, 56), (1290, 32), "WHERE YOU LAND, AND WHEN", "left")
    c.title("Stories", "Your character talks it over on the flight", compact=True)
    c.footer(["Far left, then far right", "Tales of the land below", "Passengers talk on rides"])
    return c.save("04-stories-flight")


def commentary_tirisfal():
    src = shot("tirisfal-mist-narration.webp")
    base = grade(src, color=1.06, bright=1.14, vig=0.4, title=(1000, 300, 0.7))
    base = hide(base, [(36, 800, 640, 1052)], k=0.45, feather=34)
    base = dim(base, [(1645, 370, 2000, 975)], k=0.45)
    c = Canvas(base)
    box = (58, 680, 648, 792)
    c.card(src.crop(box), (50, 650, 50 + 885, 650 + 168), radius=8)
    c.tab(50, 608, "A THOUGHT FOR EVERY ZONE")
    c.title("Commentary", "A few words on where you are, in your people's voice")
    c.footer(["Ten peoples, ten voices", "Weather, visits and landings", "Never the same twice"])
    return c.save("05-commentary-tirisfal")


def commentary_lordaeron():
    src = shot("ruins-of-lordaeron-bread.webp")
    base = grade(src)
    base = hide(base, [(36, 672, 652, 1052)], k=0.45, feather=34)              # the box moves up, the chat goes
    base = dim(base, [(1645, 370, 2000, 975)], k=0.45)
    c = Canvas(base)
    box = (58, 680, 648, 831)
    card = (50, 300, 50 + 885, 300 + 227)
    c.card(src.crop(box), card, radius=8)
    c.side_label((935, 366), 975, "SAID OUT LOUD")
    c.side_label((935, 466), 975, "THEN THOUGHT")
    c.title("Commentary", "Something said, then something remembered")
    c.footer(["Over a thousand tales", "Rain, mist and snow noticed", "What you know follows where you are from"])
    return c.save("06-commentary-lordaeron")


def mentor():
    src = shot("mentor-leatherworking.png")
    base = grade(src, title=(1100, 160, 0.85))
    base = hide(base, [(36, 990, 640, 1062)])
    base = dim(base, [(1500, 300, 2000, 990)], k=0.35, blur=6)
    c = Canvas(base)
    panel = (1020, 150, 1440, 772)
    card = (955, 118, 955 + 546, 118 + 809)
    c.card(src.crop(panel), card, radius=10)
    for row, label in ((426, "WHAT TO MAKE, AND HOW MANY"), (681, "WHAT YOU STILL NEED"),
                       (820, "WORTH MAKING TO SELL")):
        c.side_label((card[2], row), 1530, label, font("segoeuib.ttf", 22))
    c.title("The Mentor", "A plan for your profession, from what you hold", compact=True)
    c.footer(["Steps from the well-known guides", "Counts what you already hold"])
    return c.save("07-mentor")


def field_guide():
    name = "field-guide-herbalism.png"
    for ext in (".png", ".webp", ".jpg"):
        if os.path.exists(os.path.join(SHOTS, "field-guide-herbalism" + ext)):
            name = "field-guide-herbalism" + ext
            break
    else:
        print("skipped 08-field-guide: put the screenshot in docs/gallery/shots/field-guide-herbalism.png")
        return None
    src = shot(name)
    if src.size != (BW, BH):
        src = src.resize((BW, BH), Image.LANCZOS)
    back = ImageEnhance.Brightness(src.filter(ImageFilter.GaussianBlur(14))).enhance(0.55)
    base = grade(back, vig=0.7)
    c = Canvas(base)
    win = (262, 113, 1740, 1012)
    sc = 0.9
    ox, oy = 610, 200
    card = (ox, oy, ox + int((win[2] - win[0]) * sc), oy + int((win[3] - win[1]) * sc))
    c.card(src.crop(win), card, radius=10)

    def at(x, y):
        return ox + (x - win[0]) * sc, oy + (y - win[1]) * sc

    c.callout(at(290, 294), (60, 340), "BEASTS, PLANTS, FISH, ORE, PLACES", "right")
    c.callout(at(468, 542), (60, 562), "PRICES AND THE SKILL IT NEEDS", "right")
    x, y = at(1380, 530)                                # after "1. The Barrens 25% of your 109 here"
    c.callout((x, y), (x + 30, y - 25), "WHERE IT GROWS", "left", font("segoeuib.ttf", 22))
    c.title("Field Guide", "A wiki of the world, written as you play")
    c.footer(["Built from what you gather and see", "Auction prices and odds to sell", "A bestiary with lore"])
    return c.save("08-field-guide")


# ---------------------------------------------------------------------------------------------------- the joke

def ai_slop():
    """Everything a machine-made banner overdoes, all at once. It says so in the corner."""
    rnd = random.Random(7)
    src = shot("hearthstone-cast.jpg")
    img = src.resize((BW, BH), Image.LANCZOS)
    img = hide(img, [CHAT, (100, 180, 620, 350), (1320, 360, 2000, 600)], blur=24, k=1.0)
    hsv = np.array(img.convert("HSV")).astype(np.int16)
    hsv[..., 0] = (hsv[..., 0] + 18) % 256
    img = Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB")
    img = ImageEnhance.Color(img).enhance(2.1)
    img = ImageEnhance.Contrast(img).enhance(1.35)
    img = img.filter(ImageFilter.UnsharpMask(radius=8, percent=220, threshold=0))     # the "HDR" halo
    a = np.asarray(img).astype(np.float32) / 255

    def screen(a, layer):
        return 1 - (1 - a) * (1 - np.clip(layer, 0, 1))

    # bloom
    hi = np.clip((a - 0.55) * 2.2, 0, 1)
    bloom = np.asarray(Image.fromarray((hi * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(28))) / 255
    a = screen(a, bloom * 0.9)
    # god rays from the top right
    rays = Image.new("L", (BW, BH), 0)
    rd = ImageDraw.Draw(rays)
    ox, oy = 1640, -120
    for i in range(16):
        ang = math.radians(95 + i * 4.2 + rnd.uniform(-1, 1))
        spread = math.radians(rnd.uniform(0.8, 2.0))
        L = 2600
        p1 = (ox + L * math.cos(ang - spread), oy + L * math.sin(ang - spread))
        p2 = (ox + L * math.cos(ang + spread), oy + L * math.sin(ang + spread))
        rd.polygon([(ox, oy), p1, p2], fill=rnd.randint(40, 90))
    rays = np.asarray(rays.filter(ImageFilter.GaussianBlur(18))) / 255
    a = screen(a, rays[..., None] * np.array([1.0, 0.85, 0.55]))
    # lens flares, plural
    yy, xx = np.mgrid[0:BH, 0:BW].astype(np.float32)

    def glow(cx, cy, r, color, k=1.0):
        g = np.exp(-((xx - cx) ** 2 + (yy - cy) ** 2) / (2 * r * r)) * k
        return g[..., None] * np.array(color)

    for fx, fy in ((1600, 150), (520, 420)):
        a = screen(a, glow(fx, fy, 90, (1, 0.95, 0.8), 1.2) + glow(fx, fy, 260, (1, 0.6, 0.3), 0.55))
        star = Image.new("L", (BW, BH), 0)
        sd = ImageDraw.Draw(star)
        for i in range(12):
            t = math.radians(i * 15 + 7)
            L = 520 if i % 2 == 0 else 260
            sd.line([(fx - L * math.cos(t), fy - L * math.sin(t)), (fx + L * math.cos(t), fy + L * math.sin(t))],
                    fill=200, width=3)
        a = screen(a, (np.asarray(star.filter(ImageFilter.GaussianBlur(2))) / 255)[..., None] * 0.8)
        for t, r, col in ((0.35, 50, (0.4, 1, 0.6)), (0.6, 90, (0.6, 0.5, 1)), (1.25, 140, (1, 0.4, 0.8)),
                          (1.55, 40, (0.3, 0.9, 1)), (1.8, 70, (1, 0.9, 0.3))):
            gx, gy = fx + (BW / 2 - fx) * t * 2, fy + (BH / 2 - fy) * t * 2
            ring = np.clip(1 - np.abs(np.sqrt((xx - gx) ** 2 + (yy - gy) ** 2) - r) / 8, 0, 1) * 0.35
            disc = (np.sqrt((xx - gx) ** 2 + (yy - gy) ** 2) < r) * 0.12
            a = screen(a, (ring + disc)[..., None] * np.array(col))
    # bokeh
    bok = Image.new("RGB", (BW, BH), (0, 0, 0))
    bd = ImageDraw.Draw(bok)
    for _ in range(60):
        x, y, r = rnd.randint(0, BW), rnd.randint(0, BH), rnd.randint(10, 46)
        col = rnd.choice([(255, 120, 220), (120, 220, 255), (255, 220, 120), (180, 140, 255)])
        bd.ellipse((x - r, y - r, x + r, y + r), fill=tuple(int(v * rnd.uniform(0.25, 0.55)) for v in col))
    a = screen(a, np.asarray(bok.filter(ImageFilter.GaussianBlur(3))) / 255)
    base = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    c = Canvas(base)

    # the mount: six legs, two tails, three eyes, a horn per eye-ish
    c.ov.alpha_composite(draw_mount(), (1090 * S, 430 * S))
    c.pill(1150, 925, "EPIC MOUNT  (6 LEGS = 50% FASTER)", font("impact.ttf", 28), h=52,
           bg=(120, 20, 140, 235), fg=(255, 240, 120, 255), edge=(255, 140, 255, 255))
    # the hand, waving with what it has
    c.ov.alpha_composite(draw_hand(), (90 * S, 500 * S))
    c.pill(110, 930, "Ergonomic Grip™", font("comicbd.ttf", 26), h=50, bg=(255, 90, 180, 235),
           edge=(255, 255, 255, 255))
    # sparkles, too many
    sp = Image.new("RGBA", (BW * S, BH * S), (0, 0, 0, 0))
    spd = ImageDraw.Draw(sp)
    for _ in range(150):
        x, y = rnd.randint(0, BW) * S, rnd.randint(0, BH) * S
        L = rnd.randint(8, 34) * S
        w = max(2, L // 6)
        col = rnd.choice([(255, 255, 255), (255, 240, 150), (255, 170, 240), (170, 240, 255)])
        spd.polygon([(x, y - L), (x + w, y - w), (x + L, y), (x + w, y + w), (x, y + L), (x - w, y + w),
                     (x - L, y), (x - w, y - w)], fill=col + (255,))
    halo = sp.filter(ImageFilter.GaussianBlur(6 * S))
    c.ov.alpha_composite(halo)
    c.ov.alpha_composite(halo)
    c.ov.alpha_composite(sp)

    # the title: a rainbow, glowing, ultra
    rainbow_text(c, (70, 30), "ControllerCam", font("bahnschrift.ttf", 120))
    chrome_text(c, (78, 172), "ULTRA HD 8K AI EDITION", font("impact.ttf", 72))
    c.text((82, 268), "The Revolutionery Contorller Experiance for Gamerz", font("comicbd.ttf", 34),
           fill=(255, 255, 140, 255), glow=(200, 0, 160, 255))
    c.text((84, 318), "★★★★★★  6/5  “Literally immersive” — Gamers", font("seguisym.ttf", 28),
           fill=(255, 220, 90, 255), glow=(90, 0, 80, 255))
    logo = Image.open(LOGO).convert("RGBA").resize((150 * S, 150 * S), Image.LANCZOS).rotate(-12, expand=True,
                                                                                               resample=Image.BICUBIC)
    lg = Image.new("RGBA", logo.size, (255, 80, 255, 0))
    lg.putalpha(logo.getchannel("A").filter(ImageFilter.GaussianBlur(16 * S)))
    for _ in range(3):
        c.ov.alpha_composite(lg, (1000 * S, 40 * S))
    c.ov.alpha_composite(logo, (1000 * S, 40 * S))
    starburst(c, (1770, 205), "NEW!!", "AI-POWERED")

    # buzzwords
    x = 44
    for label in ("🚀 Revolutionary", "🤝 Synergy", "🔥 Immersive x10", "🧠 AI-Powered", "💯 Next-Gen",
                  "⚡ Paradigm-Shifting"):
        x += gradient_chip(c, x, 1040, label) + 10
    note = "A joke. Yes, this addon was made with AI help. The other pictures are real screenshots."
    c.pill(44, 994, note, font("segoeui.ttf", 22), h=38, bg=(10, 12, 28, 220), edge=(255, 255, 255, 80))
    return c.save("09-ai-slop")


def rainbow_text(c, xy, s, fnt):
    x, y = xy[0] * S, xy[1] * S
    mask = Image.new("L", c.ov.size, 0)
    ImageDraw.Draw(mask).text((x, y), s, font=fnt, stroke_width=3 * S, stroke_fill=255, fill=255)
    l, t, r, b = mask.getbbox()
    hue = np.linspace(0, 255, r - l).astype(np.uint8)
    band = np.zeros((b - t, r - l, 3), np.uint8)
    band[..., 0] = hue[None, :]
    band[..., 1] = 210
    band[..., 2] = 255
    grad = Image.fromarray(band, "HSV").convert("RGBA")
    for blur, col in ((30, (255, 0, 200)), (12, (255, 255, 255))):
        g = Image.new("RGBA", c.ov.size, col + (0,))
        g.putalpha(mask.filter(ImageFilter.GaussianBlur(blur)))
        c.ov.alpha_composite(g)
    layer = Image.new("RGBA", c.ov.size, (0, 0, 0, 0))
    layer.paste(grad, (l, t))
    layer.putalpha(ImageChops.multiply(layer.getchannel("A"), mask))
    c.ov.alpha_composite(layer)


def chrome_text(c, xy, s, fnt):
    x, y = xy[0] * S, xy[1] * S
    mask = Image.new("L", c.ov.size, 0)
    ImageDraw.Draw(mask).text((x, y), s, font=fnt, fill=255)
    l, t, r, b = mask.getbbox()
    rows = np.linspace(0, 1, b - t)
    v = (0.78 + 0.22 * np.cos(rows * 9)) * 255
    band = np.repeat(np.repeat(v[:, None, None], r - l, 1), 3, 2).astype(np.uint8)
    band[..., 2] = np.clip(band[..., 2].astype(int) + 40, 0, 255)
    g = Image.new("RGBA", c.ov.size, (40, 255, 255, 0))
    g.putalpha(mask.filter(ImageFilter.GaussianBlur(14)))
    c.ov.alpha_composite(g)
    c.d.text((x + 6 * S, y + 6 * S), s, font=fnt, fill=(120, 0, 120, 255))
    layer = Image.new("RGBA", c.ov.size, (0, 0, 0, 0))
    layer.paste(Image.fromarray(band, "RGB").convert("RGBA"), (l, t))
    layer.putalpha(mask)
    c.ov.alpha_composite(layer)


def starburst(c, center, big, small):
    cx, cy = center[0] * S, center[1] * S
    pts = []
    for i in range(48):
        r = (150 if i % 2 == 0 else 112) * S
        t = math.radians(i * 7.5)
        pts.append((cx + r * math.cos(t), cy + r * math.sin(t)))
    glow_l = Image.new("RGBA", c.ov.size, (255, 230, 0, 0))
    m = Image.new("L", c.ov.size, 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    glow_l.putalpha(m.filter(ImageFilter.GaussianBlur(20 * S)))
    c.ov.alpha_composite(glow_l)
    d = c.d
    d.polygon(pts, fill=(255, 40, 60, 255), outline=(255, 240, 120, 255), width=4 * S)
    tl = Image.new("RGBA", (360 * S, 220 * S), (0, 0, 0, 0))
    td = ImageDraw.Draw(tl)
    td.text((180 * S, 85 * S), big, font=font("impact.ttf", 76), fill=(255, 255, 120, 255), anchor="mm",
            stroke_width=3 * S, stroke_fill=(120, 0, 40, 255))
    td.text((180 * S, 150 * S), small, font=font("impact.ttf", 30), fill=WHITE + (255,), anchor="mm",
            stroke_width=2 * S, stroke_fill=(120, 0, 40, 255))
    tl = tl.rotate(14, resample=Image.BICUBIC)
    c.ov.alpha_composite(tl, (int(cx - 180 * S), int(cy - 110 * S)))


def gradient_chip(c, x, y, label):
    fe = font("seguiemj.ttf", 24)
    ft = font("segoeuib.ttf", 26)
    emoji, word = label.split(" ", 1)
    d = c.d
    ew = d.textlength(emoji, font=fe) / S
    w = ew + 10 + d.textlength(word, font=ft) / S + 40
    h = 50
    W_, H_ = int(w * S), int(h * S)
    band = np.zeros((H_, W_, 3), np.uint8)
    band[..., 0] = np.linspace(200, 330, W_).astype(np.int32)[None, :] % 256
    band[..., 1] = 200
    band[..., 2] = 240
    grad = Image.fromarray(band, "HSV").convert("RGBA")
    m = Image.new("L", (W_, H_), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, W_ - 1, H_ - 1), radius=H_ // 2, fill=255)
    gl = Image.new("RGBA", (W_ + 60 * S, H_ + 60 * S), (255, 120, 255, 0))
    gm = Image.new("L", gl.size, 0)
    gm.paste(m, (30 * S, 30 * S))
    gl.putalpha(gm.filter(ImageFilter.GaussianBlur(10 * S)))
    c.ov.alpha_composite(gl, (int((x - 30) * S), int((y - 30) * S)))
    grad.putalpha(m)
    c.ov.alpha_composite(grad, (int(x * S), int(y * S)))
    d = c.d
    d.rounded_rectangle([x * S, y * S, (x + w) * S, (y + h) * S], radius=(h / 2) * S, outline=WHITE + (255,),
                        width=2 * S)
    d.text(((x + 18) * S, (y + h / 2) * S), emoji, font=fe, anchor="lm", embedded_color=True)
    d.text(((x + 18 + ew + 10) * S, (y + h / 2) * S), word, font=ft, fill=WHITE + (255,), anchor="lm",
           stroke_width=2 * S, stroke_fill=(90, 0, 110, 255))
    return w


def draw_mount():
    """A glossy horse-ish thing with six legs, two tails, three eyes and two horns, drawn at 2x."""
    W_, H_ = 640 * S, 520 * S
    lay = Image.new("RGBA", (W_, H_), (0, 0, 0, 0))
    m = Image.new("L", (W_, H_), 0)
    md = ImageDraw.Draw(m)

    def P(*pts):
        return [(px * S, py * S) for px, py in pts]

    # legs first (under the body), six of them, not quite agreeing on where the ground is
    legs = [(150, 250, 120, 450), (205, 262, 196, 462), (262, 268, 280, 455), (330, 268, 318, 470),
            (392, 262, 420, 452), (446, 250, 470, 440)]
    ld = ImageDraw.Draw(lay)
    for x0, y0, x1, y1 in legs:
        ld.line(P((x0, y0), (x1, y1)), fill=(70, 10, 90, 255), width=34 * S)
        ld.line(P((x0, y0), (x1, y1)), fill=(210, 90, 230, 255), width=26 * S)
        ld.ellipse(P((x1 - 22, y1 - 10), (x1 + 22, y1 + 14)), fill=(255, 210, 60, 255), outline=(90, 40, 0, 255),
                   width=3 * S)
    # tails, two
    for off, col in ((0, (120, 240, 255, 255)), (40, (255, 160, 230, 255))):
        pts = [(110 - i * 9, 190 + off + 30 * math.sin(i * 0.8)) for i in range(12)]
        ld.line(P(*pts), fill=col, width=16 * S, joint="curve")
    # body, neck, head as one gradient-filled silhouette
    md.ellipse(P((95, 140), (505, 300)), fill=255)
    md.polygon(P((430, 170), (505, 60), (565, 80), (500, 250)), fill=255)
    md.ellipse(P((480, 20), (610, 115)), fill=255)
    md.ellipse(P((560, 55), (640, 120)), fill=255)
    yy = np.linspace(0, 1, H_)[:, None]
    xx = np.linspace(0, 1, W_)[None, :]
    hue = ((0.82 + 0.35 * xx + 0.1 * yy) % 1.0) * 255
    hsv = np.stack([hue * np.ones_like(yy), np.full((H_, W_), 170.0), (235 - 60 * yy) * np.ones_like(xx)], -1)
    body = Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGBA")
    edge = m.filter(ImageFilter.MaxFilter(9))
    outline = Image.new("RGBA", (W_, H_), (70, 10, 90, 255))
    outline.putalpha(edge)
    lay.alpha_composite(outline)
    body.putalpha(m)
    lay.alpha_composite(body)
    ld = ImageDraw.Draw(lay)
    ld.ellipse(P((170, 160), (330, 185)), fill=(255, 255, 255, 90))                     # the gloss
    # mane spikes
    for i in range(7):
        bx = 430 + i * 14
        by = 175 - i * 17
        ld.polygon(P((bx, by), (bx - 40, by - 30 + i * 3), (bx + 8, by - 22)), fill=(255, 230, 80, 255),
                   outline=(120, 60, 0, 255))
    # horns, two
    ld.polygon(P((520, 35), (500, -0 + 2), (540, 28)), fill=(255, 250, 200, 255), outline=(120, 90, 0, 255))
    ld.polygon(P((570, 30), (585, 2), (590, 36)), fill=(255, 250, 200, 255), outline=(120, 90, 0, 255))
    # eyes, three
    for ex, ey in ((530, 55), (558, 48), (585, 62)):
        ld.ellipse(P((ex - 11, ey - 11), (ex + 11, ey + 11)), fill=WHITE + (255,), outline=(40, 0, 40, 255),
                   width=2 * S)
        ld.ellipse(P((ex - 4, ey - 2), (ex + 5, ey + 7)), fill=(20, 0, 30, 255))
    ld.arc(P((585, 80), (630, 110)), 20, 160, fill=(60, 0, 40, 255), width=3 * S)            # the smile
    return lay


def draw_hand():
    """A friendly wave with seven fingers and no thumb to speak of, drawn at 2x."""
    W_, H_ = 420 * S, 420 * S
    lay = Image.new("RGBA", (W_, H_), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    skin, line = (255, 200, 165, 255), (150, 80, 60, 255)
    cx, cy = 210, 300

    def P(x, y):
        return x * S, y * S

    fingers = []
    for i in range(7):
        t = math.radians(-150 + i * 20)
        L = 150 + (25 if i in (2, 3, 4) else 0) - (20 if i in (0, 6) else 0) + (12 if i == 5 else 0)
        fingers.append((t, L))
    for width, col in ((50, line), (42, skin)):
        for t, L in fingers:
            x1, y1 = cx + L * math.cos(t), cy + L * math.sin(t)
            d.line([P(cx, cy), P(x1, y1)], fill=col, width=width * S)
            r = width / 2
            d.ellipse([P(x1 - r, y1 - r), P(x1 + r, y1 + r)], fill=col)
        r = 105 + (4 if col == line else 0)
        d.ellipse([P(cx - r, cy - r + 20), P(cx + r, cy + r)], fill=col)
    for t, L in fingers:                                                                    # nails and knuckles
        x1, y1 = cx + (L - 6) * math.cos(t), cy + (L - 6) * math.sin(t)
        d.ellipse([P(x1 - 12, y1 - 12), P(x1 + 12, y1 + 12)], fill=(255, 140, 200, 255), outline=line)
        kx, ky = cx + (L * 0.55) * math.cos(t), cy + (L * 0.55) * math.sin(t)
        d.arc([P(kx - 12, ky - 8), P(kx + 12, ky + 8)], 200, 340, fill=line, width=2 * S)
    d.ellipse([P(cx - 50, cy + 10), P(cx - 10, cy + 34)], fill=(255, 255, 255, 60))
    return lay


IMAGES = [camera, cast_bars, nameplates, stories_flight, commentary_tirisfal, commentary_lordaeron, mentor,
          field_guide, ai_slop]


def contact_sheet(paths, out):
    tw, th = 640, 360
    cols = 3
    rows = (len(paths) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * tw + (cols + 1) * 16, rows * th + (rows + 1) * 16), (20, 22, 34))
    for i, p in enumerate(paths):
        im = Image.open(p).convert("RGB").resize((tw, th), Image.LANCZOS)
        sheet.paste(im, (16 + (i % cols) * (tw + 16), 16 + (i // cols) * (th + 16)))
    sheet.save(out, quality=88)
    print("saved", out)


if __name__ == "__main__":
    args = sys.argv[1:]
    sheet = None
    if "--sheet" in args:
        i = args.index("--sheet")
        sheet = args[i + 1]
        del args[i:i + 2]
    only = set(args)
    made = []
    for n, fn in enumerate(IMAGES, 1):
        if not only or f"{n:02d}" in only:
            p = fn()
            if p:
                made.append(p)
    if sheet:
        contact_sheet(made, sheet)

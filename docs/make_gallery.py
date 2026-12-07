"""Builds the ControllerCam gallery (docs/gallery/NN-name.jpg) from the screenshots in docs/gallery/shots, in the look
of main-image.png and hud-image.png: graded, the logo and a short title top left, the feature lifted out and enlarged
where it is small, one or two callouts, chips of what it does along the bottom. Other players' names and the chat are
painted out.

    python docs/make_gallery.py                 every image
    python docs/make_gallery.py 02 05           only these, by number
    python docs/make_gallery.py --sheet out.jpg every image, then a contact sheet of them all

Needs Pillow and numpy, and the Windows fonts (Bahnschrift, Segoe UI).
"""
import math
import os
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


def erase_green(img, box, grow=7):
    """Green chat lines seen between figures: each letter filled with the ground around it, the figures untouched."""
    reg = img.crop(box)
    a = np.asarray(reg).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    text = ((g > 40) & (g > r * 1.3) & (g > b * 1.35)).astype(np.uint8) * 255
    m = Image.fromarray(text, "L").filter(ImageFilter.MaxFilter(grow))
    keep = 1 - np.asarray(m, np.float32) / 255
    # the ground: a wide blur of what is not text, weighted so the letters leave no trace in it
    num = np.stack([np.asarray(Image.fromarray((a[..., i] * keep).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9)),
                               np.float32) for i in range(3)], axis=2)
    den = np.asarray(Image.fromarray((keep * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9)), np.float32)
    ground = np.clip(num / np.maximum(den[..., None] / 255, 0.02), 0, 255).astype(np.uint8)
    img.paste(Image.composite(Image.fromarray(ground), reg, m.filter(ImageFilter.GaussianBlur(1.5))), box[:2])
    return img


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
        name = f"{NUMBER:02d}-{name}"                   # numbered by its place in IMAGES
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
    return c.save("action-camera")


def hud():
    """Nameplates and cast bars in one: the scene has both, the other spells' bars sit beside it."""
    src = shot("nameplate-entangling-roots.jpg")
    k = src.width / BW
    base = grade(src)
    base = hide(base, [CHAT, (1700, 962, 2000, 1125), (330, 550, 375, 700)])     # the upright bars behind the cards
    base = dim(base, [(1640, 370, 2000, 880)])
    c = Canvas(base)
    plate = (820, 418, 1115, 492)
    card = (684, 236, 1251, 378)
    c.zoom((828, 424, 1108, 487), card)
    c.card(src.crop(scaled(plate, k)), card, radius=12)
    c.tab(684, 196, "YOUR TARGET'S NAMEPLATE, UP CLOSE")
    c.callout((1212, 138), (1290, 196), "SAME ON YOUR TARGET", "left")
    bar = (770, 770, 1232, 874)                         # every cast bar shot sits in the same place on the screen
    c.tab(60, 404, "EVERY KIND OF SPELL, ITS OWN BAR")
    y = 444
    for name in ("first-person-wrath.jpg", "hearthstone-cast.jpg"):
        im = shot(name)
        c.card(im.crop(scaled(bar, im.width / BW)), (60, y, 580, y + 117), radius=12)
        y += 140
    c.callout((1226, 830), (1290, 868), "ROOTS GROW ALONG IT", "left")
    c.title("The HUD", "Nameplates and cast bars that show the fight")
    c.footer(["Crowd control always shows", "Lightning for nature, flames for fire", "Low health throbs red"])
    return c.save("hud")


def stories():
    """The flight, with the commentary from Tirisfal and Lordaeron laid over the grass below."""
    src = shot("flight-story-dialogue.jpg")
    base = grade(src, vig=0.35, title=None, foot=None)
    base = lift(base, [(1160, 728, 1690, 840)])
    base = pop(base, [(262, 290, 860, 400)])          # the line still fading in: faint, so pulled apart
    c = Canvas(base)
    c.tab(300, 252, "SAID OUT LOUD ON THE FLIGHT")
    c.tab(1178, 672, "THEN THOUGHT, ACROSS THE SCREEN")
    c.callout((1222, 56), (1290, 32), "WHERE YOU LAND, AND WHEN", "left")
    g = 1.3
    tir = shot("tirisfal-mist-narration.webp").crop((58, 680, 648, 792))
    lor = shot("ruins-of-lordaeron-bread.webp").crop((58, 680, 648, 831))
    c.tab(60, 500, "ON FOOT IN TIRISFAL")
    c.card(tir, (60, 540, 60 + int(590 * g), 540 + int(112 * g)), radius=8)
    c.tab(60, 722, "IN THE RUINS OF LORDAERON")
    c.card(lor, (60, 762, 60 + int(590 * g), 762 + int(151 * g)), radius=8)
    c.title("Stories", "Your character talks about the world as you go", compact=True)
    c.footer(["Over a thousand tales", "Ten peoples, ten voices", "Passengers talk on rides"])
    return c.save("stories")


def quest_talk():
    """Quest talk as a scene: the party on the left, the NPC on the right, the words and answers between."""
    src = erase_green(shot("quest-talk-uldaman.webp"), (20, 826, 650, 1060))   # the chat, behind the party
    base = grade(src, vig=0.45, title=(1100, 260, 0.85))
    base = hide(base, [(0, 0, 345, 120),                # damage meter: the party's names
                       (1626, 204, 1712, 230),          # a party member's name at the map's edge
                       (1166, 424, 1272, 446),          # a nameplate
                       (1604, 465, 1640, 488),          # names beside quests in the list ("Whole party" kept)
                       (1554, 546, 1640, 568), (1554, 645, 1640, 668)],
                feather=6)
    base = hide(base, [(70, 470, 232, 493), (70, 517, 232, 540), (70, 564, 232, 586)],
                feather=4)                              # the other party members' names, their bars kept
    c = Canvas(base)
    small = font("segoeuib.ttf", 22)
    c.callout((420, 790), (290, 286), "YOUR WHOLE PARTY, BEHIND YOU", "bottom", small)
    c.callout((1532, 606), (1104, 540), "WHICH OF YOU HAS EACH QUEST", "right", small)
    c.callout((1226, 906), (1372, 960), "WHAT A WILL ANSWER", "left")
    c.title("Quest talk", "Talking to someone plays as a scene")
    c.footer(["All they say at once", "Rewards picked with the pad", "Experimental, switched on in Settings"])
    return c.save("quest-talk")


def market():
    """The Market tab at the auction house: the bag list with the broker's advice, one item's prices beside it, the
    tooltip over the scene. The callouts sit in the empty parts of the window and the room to its right."""
    src = shot("market-broker.webp")
    base = grade(src, vig=0.45, title=(1000, 150, 0.85), foot=1000, foot_k=0.8)
    base = hide(base, [(36, 884, 612, 1046),             # the chat: another player's name and guild talk
                       (40, 857, 74, 890), (368, 860, 398, 890),   # its first line, seen between the tabs
                       (506, 858, 612, 890),
                       (0, 372, 40, 402),                # part of a name at the left edge
                       (1092, 654, 1272, 670)],          # a nameplate under the price window
                feather=8)
    base = dim(base, [(1640, 466, 1990, 540)], k=0.4)  # the quest list, not the point here
    c = Canvas(base)
    small = font("segoeuib.ttf", 22)
    c.callout((1872, 428), (1560, 570), "PRICES IN EVERY TOOLTIP", "top", small)
    c.callout((1495, 345), (1560, 660), "30 DAYS OF PRICES", "left", small)
    c.callout((1478, 566), (1560, 750), "HOW LIKELY IT SELLS, AND WHY", "left", small)
    c.callout((386, 737), (520, 662), "KEEPS WHAT YOUR SKILLS NEED", "left", small)
    c.callout((520, 870), (60, 912), "ITS OWN TAB IN THE AUCTION HOUSE", "right", small)
    c.callout((806, 826), (300, 976), "EVERY ACTION ON A BUTTON", "right", small)
    c.title("Market", "What to sell, where it pays, and why", compact=True)
    c.footer(["Reads every price in one visit", "Profit after the house's cut"])
    return c.save("market")


def tale():
    """A tale in three parts, riding through Orgrimmar: each part lifted from its own shot and set where it showed,
    over the last shot of the three, numbered in the order they came."""
    parts = [shot(f"tale-part-{n}.webp") for n in (1, 2, 3)]
    back = ImageEnhance.Brightness(parts[2]).enhance(0.82)
    back = hide(back, [(40, 812, 625, 1078),           # the chat: another player's yell
                       (165, 610, 290, 636)],          # another player's nameplate
                blur=30, k=0.85, feather=10)
    base = grade(back, vig=0.6, title=(1000, 150, 0.85), foot=1000, foot_k=0.8)
    base = dim(base, [(830, 940, 1165, 1095)], k=0.55)  # the action bar, under the chips
    c = Canvas(base)
    g = 1.08
    spots = [(0, (396, 324, 908, 544)), (1, (1136, 470, 1640, 656)), (2, (396, 586, 904, 798))]
    cards = []
    for n, (x0, y0, x1, y1) in spots:
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        w, h = (x1 - x0) * g, (y1 - y0) * g
        box = tuple(int(round(v)) for v in (cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2))
        c.card(parts[n].crop((x0, y0, x1, y1)), box, radius=12)
        cards.append(box)
    d = c.d
    nf = font("bahnschrift.ttf", 30)
    for n, (x0, y0, x1, y1) in enumerate(cards, 1):
        bx, by = x0 - 34, y0 + 26                      # beside the card, off its words
        d.ellipse([(bx - 22) * S, (by - 22) * S, (bx + 22) * S, (by + 22) * S], fill=GOLD + (250,),
                  outline=(255, 240, 200, 230), width=int(2.5 * S))
        d.text((bx * S, (by + 1) * S), str(n), font=nf, fill=NAVY + (255,), anchor="mm")
    c.callout((702, 340), (770, 214), "A TALE OF THE PLACE YOU ARE IN", "left", font("segoeuib.ttf", 22))
    c.callout((1088, 800), (1180, 850), "TOLD AS YOU RIDE", "left", font("segoeuib.ttf", 22))
    c.title("Tales", "Something you were told, recalled as you ride", compact=True)
    c.footer(["On rides, flights and by the fire", "Each ends with a question"])
    return c.save("tale")


def flight_game():
    """The game on a long flight: the lane over the scene, a rider just netted."""
    src = shot("flight-game.webp")
    base = grade(src, contrast=1.14, color=1.12, bright=1.02, vig=0.5)
    base = hide(base, [(36, 812, 470, 1052)])          # the chat, short of the game's "LB next"
    base = dim(base, [(1645, 370, 2000, 975)], k=0.4)
    c = Canvas(base)
    c.callout((598, 700), (70, 560), "YOU, ON YOUR OWN MOUNT", "right")
    c.callout((1356, 772), (1560, 748), "A NET GROUNDS A RIDER", "left")
    c.callout((1534, 462), (1580, 360), "GOLD FOR UPGRADES", "left")
    c.title("Flight game", "Something to play on a long flight")
    c.footer(["One button to flap", "Riders float down, never slain", "Your side's zeppelins help"])
    return c.save("flight-game")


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
    return c.save("mentor")


def first_shot(stem):
    for ext in (".png", ".webp", ".jpg"):
        if os.path.exists(os.path.join(SHOTS, stem + ext)):
            return stem + ext
    return None


def field_guide():
    """The bestiary page, the window lifted off a darkened copy of its own scene. A portrait shot, if there is one,
    goes beside it."""
    name = first_shot("field-guide-bestiary")
    if not name:
        print("skipped field guide: put the screenshot in docs/gallery/shots/field-guide-bestiary.png")
        return None
    src = shot(name)
    if src.size != (BW, BH):
        src = src.resize((BW, BH), Image.LANCZOS)
    back = hide(src, [CHAT], blur=30, k=1.0)            # the chat names another player: gone before anything else
    back = ImageEnhance.Brightness(back.filter(ImageFilter.GaussianBlur(14))).enhance(0.55)
    base = grade(back, vig=0.7)
    c = Canvas(base)
    win = (262, 113, 1740, 1008)
    sc = 0.9
    ox, oy = 610, 200
    card = (ox, oy, ox + int((win[2] - win[0]) * sc), oy + int((win[3] - win[1]) * sc))
    c.card(src.crop(win), card, radius=10)

    def at(x, y):
        return ox + (x - win[0]) * sc, oy + (y - win[1]) * sc

    # the rings sit in the margins, never on a word or an icon
    c.callout(at(274, 294), (60, 338), "A BESTIARY OF EVERYTHING YOU MEET", "right")
    c.callout(at(274, 440), (60, 452), "PLANTS, FISH, ORE, PLACES", "right")
    x, y = at(1335, 757)                                # just after "reads the rest of their story."
    c.callout((x, y), (x - 215, y + 64), "SIX PARTS OF LORE FOR EACH KIN", "top", font("segoeuib.ttf", 22))
    portrait = first_shot("field-guide-portrait")
    if portrait:
        p = shot(portrait)
        p = p.resize((BW, BH), Image.LANCZOS) if p.size != (BW, BH) else p
        c.card(p.crop((1170, 300, 1570, 790)), (110, 600, 110 + 340, 600 + 417), radius=10)
        c.tab(110, 560, "AND WHAT IT LOOKS LIKE")
    c.title("Field Guide", "A bestiary and a wiki, written as you play")
    c.footer(["Lore at 1, 5, 10, 25, 50 and 100 defeats", "Counts what you defeat", "Prices for what you gather"])
    return c.save("field-guide")


IMAGES = [camera, hud, stories, quest_talk, market, tale, flight_game, mentor, field_guide]
NUMBER = 0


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
            NUMBER = n
            p = fn()
            if p:
                made.append(p)
    if sheet:
        contact_sheet(made, sheet)

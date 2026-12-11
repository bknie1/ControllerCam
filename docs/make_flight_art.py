"""Draws the flight game's textures (FlightGame.lua): a treetop, zeppelins in three liveries, a drake, a cloud, a net,
the wings of the three mounts, a net gun, a gunship's pennant, a necropolis, a lord of the winds, a small wind
elemental, a gust, the goblins' balloon and their bomb (32-bit TGA, power-of-two sizes) with Pillow, in the flat three-tone look of the HUD's other drawings.

    python docs/make_flight_art.py ControllerCam_HUD/Media
"""
import os
import sys
import math
from PIL import ImageChops, Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
S = 4  # supersampling


def save(img, name):
    img.save(os.path.join(OUT, name + ".tga"))
    print(name, img.size)


def sheet(w, h):
    return Image.new("L", (w * S, h * S), 0)


def layer(w, h):
    return Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))


def pts(points):
    return [(x * S, y * S) for x, y in points]


def poly(mask, points):
    ImageDraw.Draw(mask).polygon(pts(points), fill=255)
    return mask


def blob(mask, box):
    ImageDraw.Draw(mask).ellipse([v * S for v in box], fill=255)
    return mask


def box(mask, b, radius=0):
    ImageDraw.Draw(mask).rounded_rectangle([v * S for v in b], radius=radius * S, fill=255)
    return mask


def fatter(mask, r):
    return mask.filter(ImageFilter.GaussianBlur(r * S / 1.2)).point(lambda v: 255 if v >= 29 else 0)


def thinner(mask, r):
    return ImageChops.invert(fatter(ImageChops.invert(mask), r))


def moved(mask, dx, dy):
    out = Image.new("L", mask.size, 0)
    out.paste(mask, (int(dx * S), int(dy * S)))
    return out


def ink(img, color, mask):
    img.paste(tuple(color) + (255,), mask=mask)
    return img


def paint(mask, base, dark, light, line, edge=2.2, depth=3.0, rim=1.4):
    """A shape in three flat tones inside a dark line; the light from the upper left."""
    img = layer(mask.width // S, mask.height // S)
    ink(img, line, fatter(mask, edge))
    ink(img, base, mask)
    ink(img, dark, ImageChops.subtract(mask, moved(mask, -depth, -depth)))
    inner = thinner(mask, rim)
    ink(img, light, ImageChops.subtract(inner, moved(inner, depth, depth)))
    return img


def over(*layers):
    out = layers[0]
    for top in layers[1:]:
        out = Image.alpha_composite(out, top)
    return out


WOOD = dict(base=(150, 98, 54), dark=(98, 60, 32), light=(200, 146, 88), line=(40, 24, 12))
LEAF = dict(base=(74, 150, 70), dark=(40, 98, 52), light=(132, 196, 96), line=(18, 44, 26))
CLOTH = dict(base=(204, 96, 62), dark=(146, 58, 42), light=(238, 150, 104), line=(52, 22, 18))
BAND = dict(base=(232, 196, 110), dark=(176, 136, 66), light=(250, 228, 160), line=(52, 22, 18))
STEEL = dict(base=(170, 184, 206), dark=(104, 118, 150), light=(238, 244, 252), line=(30, 34, 50))

# treetop: a round, leafy tree on its trunk, the trunk's foot at the bottom edge (it rises from below the lane).
# 64 x 128: drawn as tall as it is shown, so a taller tree is a larger one, not a stretched one.
W, H = 64, 128
trunk = box(sheet(W, H), (27, 66, 37, 128), 2)
poly(trunk, [(27, 120), (20, 128), (44, 128), (37, 120)])                   # roots spreading at the foot
crown = sheet(W, H)
for b in ((6, 44, 58, 92), (10, 22, 54, 66), (18, 4, 46, 40), (2, 58, 30, 88), (34, 58, 62, 88)):
    blob(crown, b)
tree = over(paint(trunk, **WOOD), paint(crown, **LEAF))
spots = layer(W, H)                                                          # a few rounder leaf clumps
for b in ((14, 50, 26, 60), (36, 34, 48, 44), (26, 14, 36, 22), (40, 66, 52, 76)):
    ink(spots, LEAF["light"], blob(sheet(W, H), b))
tree = over(tree, spots)
save(tree.resize((W, H), Image.LANCZOS), "treetop")

# zeppelins: a cloth envelope with a band round it, tail fins, a wooden gondola on ropes and a propeller. Facing
# left: they drift towards you. 128 x 64. Three liveries: the goblins' (neutral: olive with brass), the Horde's
# (red with bone) and the Alliance's (blue with gold). The faction's own badge is the game's, put on in play.
OLIVE = dict(base=(118, 132, 70), dark=(78, 90, 44), light=(166, 180, 108), line=(32, 36, 16))
BRASS = dict(base=(196, 156, 74), dark=(142, 104, 42), light=(232, 204, 130), line=(52, 36, 14))
RED = CLOTH
BONE = dict(base=(226, 212, 180), dark=(170, 152, 120), light=(246, 238, 216), line=(52, 22, 18))
BLUE = dict(base=(62, 104, 186), dark=(38, 66, 132), light=(122, 162, 228), line=(16, 24, 52))
GOLD = dict(base=(232, 196, 92), dark=(176, 136, 48), light=(250, 228, 150), line=(16, 24, 52))


def zeppelin(cloth, band, shine):
    W, H = 128, 64
    envelope = blob(sheet(W, H), (6, 4, 110, 42))
    fins = poly(sheet(W, H), [(96, 12), (124, 2), (120, 22), (100, 20)])
    poly(fins, [(96, 34), (124, 46), (120, 28), (100, 28)])
    stripe = ImageChops.multiply(envelope, box(sheet(W, H), (54, 0, 66, 64)))
    ropes = sheet(W, H)
    d = ImageDraw.Draw(ropes)
    for a, b in (((46, 40), (52, 50)), ((74, 40), (68, 50))):
        d.line(pts([a, b]), fill=255, width=int(1.4 * S))
    gondola = box(sheet(W, H), (42, 48, 78, 58), 3)
    prop = blob(sheet(W, H), (82, 44, 88, 62))
    hub = blob(sheet(W, H), (78, 51, 84, 55))
    img = over(paint(fins, **cloth), paint(envelope, **cloth), paint(stripe, **band, edge=1.2, depth=2.0),
               paint(ropes, **WOOD, edge=0.8, depth=0.5, rim=0.3), paint(gondola, **WOOD),
               paint(prop, **STEEL, edge=1.2), paint(hub, **STEEL, edge=1.0))
    gleam = layer(W, H)
    ink(gleam, shine, blob(sheet(W, H), (22, 10, 46, 18)))                    # a shine on the cloth
    return over(img, gleam).resize((W, H), Image.LANCZOS)


save(zeppelin(OLIVE, BRASS, (220, 232, 180)), "zeppelin")
save(zeppelin(RED, BONE, (255, 220, 190)), "zeppelin_horde")
save(zeppelin(BLUE, GOLD, (200, 222, 255)), "zeppelin_alliance")

# dragon: a drake in flight, facing left (it comes the other way): wings raised, a long neck to a horned head
# with its jaw open (its fire is drawn in play), a curling tail. 128 x 64. Our own cartoon, not anyone's dragon.
SCALE = dict(base=(176, 62, 46), dark=(118, 36, 30), light=(222, 112, 78), line=(44, 14, 12))
WING = dict(base=(138, 48, 46), dark=(92, 28, 30), light=(186, 84, 70), line=(44, 14, 12))
BELLY = dict(base=(236, 196, 128), dark=(190, 146, 86), light=(250, 226, 170), line=(44, 14, 12))
HORN = dict(base=(232, 220, 190), dark=(176, 160, 126), light=(250, 246, 230), line=(44, 14, 12))
W, H = 128, 64
far = poly(sheet(W, H), [(62, 30), (78, 2), (88, 8), (96, 4), (100, 16), (108, 14), (84, 34)])   # the far wing
body = blob(sheet(W, H), (40, 24, 92, 48))
poly(body, [(46, 30), (30, 24), (20, 22), (24, 32), (40, 40)])                # the neck, up to the head
poly(body, [(86, 32), (106, 40), (118, 34), (124, 38), (112, 46), (90, 46)])  # the tail, curling up
poly(body, [(118, 34), (126, 28), (124, 40)])                                 # its spade
head = blob(sheet(W, H), (8, 16, 30, 30))
poly(head, [(10, 22), (2, 24), (4, 28), (12, 28)])                             # the snout
jaw = poly(sheet(W, H), [(12, 28), (2, 32), (6, 34), (20, 30)])                # the jaw, open
belly = ImageChops.multiply(body, blob(sheet(W, H), (36, 36, 90, 56)))
legs = poly(sheet(W, H), [(52, 44), (50, 54), (56, 54), (58, 44)])
poly(legs, [(74, 44), (76, 54), (82, 54), (80, 44)])
near = poly(sheet(W, H), [(52, 32), (60, 2), (70, 10), (78, 4), (82, 16), (92, 14), (70, 38)])   # the near wing
horns = poly(sheet(W, H), [(22, 18), (30, 6), (26, 20)])
poly(horns, [(18, 18), (22, 8), (21, 19)])
spines = sheet(W, H)
for x in (44, 52, 60, 68, 76):
    poly(spines, [(x, 27), (x + 3, 21), (x + 6, 27)])
dragon = over(paint(far, **WING), paint(spines, **HORN, edge=1.0, depth=1.0, rim=0.5), paint(body, **SCALE),
              paint(belly, **BELLY, edge=0.8, depth=1.5), paint(legs, **SCALE), paint(jaw, **SCALE),
              paint(head, **SCALE), paint(horns, **HORN, edge=1.0, depth=1.0, rim=0.5), paint(near, **WING))
eye = layer(W, H)
ink(eye, (255, 226, 96), blob(sheet(W, H), (14, 19, 19, 23)))
ink(eye, (30, 10, 8), blob(sheet(W, H), (15, 20, 17, 22)))
for a, b in (((62, 30), (64, 6)), ((66, 32), (76, 8)), ((70, 34), (86, 16))):   # the near wing's bones
    ImageDraw.Draw(eye).line(pts([a, b]), fill=WING["dark"] + (255,), width=int(1.2 * S))
dragon = over(dragon, eye)
save(dragon.resize((W, H), Image.LANCZOS), "dragon")

# cloud: soft and white (tinted in the game), only scenery behind the game. 128 x 64.
W, H = 128, 64
puff = sheet(W, H)
for b in ((8, 28, 52, 58), (30, 12, 76, 54), (60, 18, 102, 56), (86, 30, 122, 58), (20, 40, 110, 60)):
    blob(puff, b)
a = puff.filter(ImageFilter.GaussianBlur(2.5 * S)).resize((W, H), Image.LANCZOS)
white = Image.new("L", (W, H), 255)
save(Image.merge("RGBA", (white, white, white, a)), "cloud")

# net: a round throwing net seen face on, a rope rim, a diamond mesh and weights round the rim; white (tinted in
# the game: yours pale blue, theirs red), with a thin dark edge so it reads against a bright sky. 64 x 64.
import math
W = H = 64
cx = cy = 32
R = 26
rim = sheet(W, H)
ImageDraw.Draw(rim).ellipse([(cx - R) * S, (cy - R) * S, (cx + R) * S, (cy + R) * S], outline=255, width=int(3 * S))
inside = blob(sheet(W, H), (cx - R + 1, cy - R + 1, cx + R - 1, cy + R - 1))
mesh = sheet(W, H)
d = ImageDraw.Draw(mesh)
for k in range(-4, 5):                                            # two sets of strands, crossing in diamonds
    o = k * 14
    d.line(pts([(cx + o - 40, cy - 40), (cx + o + 40, cy + 40)]), fill=255, width=int(2.2 * S))
    d.line(pts([(cx + o - 40, cy + 40), (cx + o + 40, cy - 40)]), fill=255, width=int(2.2 * S))
mesh = ImageChops.multiply(mesh, inside)
weights = sheet(W, H)
for i in range(6):
    a = i * math.pi / 3 + math.pi / 6
    x, y = cx + R * math.cos(a), cy + R * math.sin(a)
    blob(weights, (x - 3.2, y - 3.2, x + 3.2, y + 3.2))
strands = ImageChops.lighter(ImageChops.lighter(rim, mesh), weights)
net = layer(W, H)
ink(net, (20, 24, 30), fatter(strands, 0.8))                       # the dark edge
ink(net, (225, 230, 235), mesh)
ink(net, (255, 255, 255), rim)
ink(net, (190, 196, 205), weights)
save(net.resize((W, H), Image.LANCZOS), "net")

# wings, one for each mount, seen from the side and swept back (to the left: the mounts fly right) from the root at
# the middle of the picture, so each turns about its root as it is drawn turned (gliding, beating). 128 x 64, the
# right half empty. A gryphon's: an eagle's broad wing, a golden arm, rows of rounded coverts, brown flight
# feathers splayed into fingers at the tip. A wind rider's: leather stretched between long finger bones, tan. A
# bat's: the same leather, dark and thin, deeply scalloped.
W, H = 128, 64


def capsule(a, b, width):
    """A round-ended strip from a to b (a feather, a bone)."""
    m = sheet(W, H)
    d = ImageDraw.Draw(m)
    d.line(pts([a, b]), fill=255, width=int(width * S))
    for x, y in (a, b):
        r = width / 2
        d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=255)
    return m


def gryphon_wing():
    ARM = dict(base=(222, 182, 110), dark=(170, 128, 66), light=(248, 220, 156), line=(46, 30, 16))
    COVERT = dict(base=(194, 146, 82), dark=(144, 100, 52), light=(230, 192, 126), line=(46, 30, 16))
    SECOND = dict(base=(154, 104, 60), dark=(110, 70, 38), light=(198, 150, 96), line=(40, 24, 12))
    PRIME = dict(base=(112, 74, 44), dark=(76, 48, 26), light=(166, 124, 80), line=(34, 20, 10))
    wing = layer(W, H)
    # the long flight feathers at the tip, splayed like fingers (the far ones first, under the rest)
    for base, tip in (((34, 9), (2, 5)), ((36, 13), (2, 14)), ((37, 17), (5, 23)), ((38, 21), (10, 31)),
                      ((40, 25), (17, 38)), ((42, 28), (25, 44))):
        wing = over(wing, paint(capsule(base, tip, 7), **PRIME, edge=1.1, depth=1.4, rim=0.7))
    # the shorter, broad ones along the back edge, from the wrist in to the body
    for i in range(6):
        k = i / 5
        base = (42 + 20 * k, 24 + 8 * k)
        wing = over(wing, paint(capsule(base, (base[0] - 8 + 2 * k, 48 - 3 * k), 8.5), **SECOND, edge=1.1,
                                depth=1.4, rim=0.7))
    # two scalloped rows of coverts over them
    for row, (x0, y0, y1, size) in enumerate(((36, 24, 34, 5.5), (32, 15, 27, 5))):
        coverts = sheet(W, H)
        for i in range(7):
            k = i / 6
            x, y = x0 + 28 * k, y0 + (y1 - y0) * k
            blob(coverts, (x - size, y - 2, x + size * 0.7, y + size * 1.5))
        wing = over(wing, paint(coverts, **(COVERT if row else SECOND), edge=1.0, depth=1.2, rim=0.6))
    # the arm along the front, arched up from the body to the wrist
    arm = poly(sheet(W, H), [(66, 26), (56, 14), (44, 7), (34, 5), (28, 7), (32, 11), (42, 13), (52, 19), (60, 27),
                              (66, 34)])
    wing = over(wing, paint(arm, **ARM, edge=1.3, depth=1.8, rim=0.8))
    return wing


def leather_wing(skin, bone, tips, scoop):
    wing = layer(W, H)
    wrist, elbow = (36, 6), (52, 12)
    # the leather between the bones: from the body along the arm to the wrist, out to each tip, scooped in between
    outline = [(64, 24), elbow, wrist, tips[0]]
    for t0, t1 in zip(tips, tips[1:]):
        mx, my = (t0[0] + t1[0]) / 2, (t0[1] + t1[1]) / 2
        outline.append((mx + (wrist[0] - mx) * scoop, my + (wrist[1] - my) * scoop))
        outline.append(t1)
    last = tips[-1]
    mx, my = (last[0] + 64) / 2, (last[1] + 40) / 2
    outline.append((mx + (wrist[0] - mx) * scoop * 0.6, my + (wrist[1] - my) * scoop * 0.6))
    outline += [(64, 40)]
    wing = over(wing, paint(poly(sheet(W, H), outline), **skin, edge=1.2, depth=2.0, rim=0.9))
    bones = layer(W, H)
    for t in tips:
        bones = over(bones, paint(capsule(wrist, t, 2.2), **bone, edge=0.8, depth=0.8, rim=0.4))
    bones = over(bones, paint(capsule((64, 28), elbow, 4.5), **bone, edge=1.0, depth=1.0, rim=0.5),
                 paint(capsule(elbow, wrist, 3.5), **bone, edge=1.0, depth=1.0, rim=0.5))
    claw = poly(sheet(W, H), [(wrist[0] + 1, wrist[1] - 1), (wrist[0] - 2, wrist[1] - 6), (wrist[0] - 3, wrist[1])])
    return over(wing, bones, paint(claw, **HORN_W, edge=0.8, depth=0.6, rim=0.3))


FEATHER = dict(base=(232, 228, 218), dark=(176, 168, 154), light=(255, 255, 250), line=(40, 34, 30))
HORN_W = dict(base=(232, 220, 190), dark=(176, 160, 126), light=(250, 246, 230), line=(36, 22, 10))
save(gryphon_wing().resize((W, H), Image.LANCZOS), "wing_gryphon")
save(leather_wing(dict(base=(206, 140, 78), dark=(156, 96, 48), light=(236, 184, 120), line=(52, 28, 14)),
                  dict(base=(122, 72, 38), dark=(84, 46, 22), light=(168, 112, 66), line=(40, 20, 8)),
                  [(2, 4), (3, 20), (12, 35), (30, 45)], 0.28).resize((W, H), Image.LANCZOS), "wing_windrider")
save(leather_wing(dict(base=(92, 74, 96), dark=(62, 48, 68), light=(132, 112, 138), line=(20, 14, 24)),
                  dict(base=(52, 40, 58), dark=(30, 22, 34), light=(88, 72, 96), line=(14, 10, 16)),
                  [(2, 3), (2, 16), (8, 29), (20, 40), (38, 46)], 0.4).resize((W, H), Image.LANCZOS), "wing_bat")

# net gun: a short launcher held at its grip (the middle of the picture, so it turns about the hand holding it), a
# wooden stock behind, a steel barrel ahead flaring to a brass mouth with the folded net showing in it. Pointing
# right. 64 x 32, the left half holding only the stock.
W, H = 64, 32
stock = poly(sheet(W, H), [(18, 13), (32, 13), (34, 19), (22, 21), (16, 19)])
grip = box(sheet(W, H), (29, 16, 35, 27), 2)
barrel = box(sheet(W, H), (31, 11, 52, 19), 2)
mouth = poly(sheet(W, H), [(50, 10), (58, 7), (58, 23), (50, 20)])
bundle = blob(sheet(W, H), (53, 10, 60, 20))
gun = over(paint(stock, **WOOD, edge=1.2, depth=1.4, rim=0.7), paint(grip, **WOOD, edge=1.2, depth=1.2, rim=0.6),
           paint(barrel, **STEEL, edge=1.2, depth=1.4, rim=0.7), paint(bundle, **FEATHER, edge=1.0, depth=1.0, rim=0.5),
           paint(mouth, **BAND, edge=1.2, depth=1.4, rim=0.7))
save(gun.resize((W, H), Image.LANCZOS), "netgun")

# pennant: a swallowtailed flag on a short line, streaming to the right (it flies from a gunship's tail). White
# (tinted in the game: each gunship's colour says how it throws). 32 x 16.
W, H = 32, 16
flag = poly(sheet(W, H), [(3, 3), (30, 5), (22, 8), (30, 12), (3, 13)])
save(paint(flag, base=(240, 240, 240), dark=(190, 190, 190), light=(255, 255, 255), line=(30, 30, 34), edge=1.0,
           depth=1.2, rim=0.6).resize((W, H), Image.LANCZOS), "pennant")

# necropolis: a floating fortress of the dead, upside-down: a wide top with spires and a dark gate, tiers of
# stone narrowing to a point below, green light in its slits and glowing beneath it. Our own drawing. 128 x 128.
W, H = 128, 128
SLATE = dict(base=(92, 88, 112), dark=(58, 54, 74), light=(138, 132, 160), line=(18, 16, 26))
TRIM = dict(base=(150, 160, 120), dark=(104, 112, 80), light=(196, 206, 164), line=(18, 16, 26))
glow = sheet(W, H)
blob(glow, (40, 92, 88, 124))
glow_layer = layer(W, H)
ink(glow_layer, (110, 255, 120), glow.filter(ImageFilter.GaussianBlur(6 * S)))
spires = sheet(W, H)
for x, h in ((20, 26), (40, 16), (64, 8), (88, 16), (108, 26)):
    poly(spires, [(x - 6, 44), (x, h), (x + 6, 44)])
tiers = sheet(W, H)
poly(tiers, [(8, 40), (120, 40), (112, 56), (16, 56)])
poly(tiers, [(22, 56), (106, 56), (96, 72), (32, 72)])
poly(tiers, [(36, 72), (92, 72), (82, 88), (46, 88)])
poly(tiers, [(50, 88), (78, 88), (64, 114)])
bands = sheet(W, H)
for y0, x0, x1 in ((54, 16, 112), (70, 32, 96), (86, 46, 82)):
    box(bands, (x0, y0, x1, y0 + 3))
nec = over(glow_layer, paint(spires, **SLATE), paint(tiers, **SLATE, depth=3.5),
           paint(bands, **TRIM, edge=0.8, depth=0.8, rim=0.4))
lights = layer(W, H)
for x, y in ((26, 47), (44, 47), (84, 47), (102, 47), (40, 63), (56, 63), (72, 63), (88, 63), (54, 79), (74, 79)):
    ink(lights, (150, 255, 140), box(sheet(W, H), (x - 2, y - 3, x + 2, y + 3), 1))
gate = box(sheet(W, H), (58, 44, 70, 56), 5)
ink(lights, (20, 40, 22), gate)
ink(lights, (110, 230, 110), ImageChops.subtract(gate, moved(gate, 0, 3)))
save(over(nec, lights).resize((W, H), Image.LANCZOS), "necropolis")

# windlord: a lord of the winds facing left: a crowned head of storm with white eyes, broad shoulders, one arm
# raised with lightning in its fist, the body thinning into a tornado below; wind streaming back from it. Our own
# drawing. 128 x 128.
W, H = 128, 128
STORM = dict(base=(150, 196, 232), dark=(96, 140, 196), light=(222, 240, 255), line=(24, 44, 84))
DEEP = dict(base=(112, 156, 210), dark=(70, 108, 168), light=(176, 214, 246), line=(24, 44, 84))
tail = sheet(W, H)
for i in range(7):
    k = i / 6
    cx, w = 64 + 10 * math.sin(k * 3.2), 34 - 26 * k
    blob(tail, (cx - w, 66 + 9 * i, cx + w, 78 + 9 * i))
streams = sheet(W, H)
for y, x0, rise in ((22, 70, -8), (32, 78, -4), (44, 84, 2)):             # (wisps, curling up at their ends)
    poly(streams, [(x0, y), (x0 + 18, y - 3 + rise / 3), (x0 + 34, y - 2 + rise), (x0 + 42, y - 6 + rise),
                   (x0 + 38, y + rise), (x0 + 20, y + 3 + rise / 3), (x0 + 2, y + 5)])
body = blob(sheet(W, H), (36, 38, 92, 80))
poly(body, [(30, 44), (98, 44), (86, 64), (42, 64)])                      # the shoulders
head = blob(sheet(W, H), (46, 14, 76, 46))
crown = sheet(W, H)
for x, top in ((48, 4), (56, 0), (64, 2), (72, 8)):
    poly(crown, [(x - 4, 20), (x, top), (x + 4, 20)])
arm = poly(sheet(W, H), [(38, 48), (24, 30), (18, 14), (26, 12), (32, 28), (46, 44)])
far_arm = poly(sheet(W, H), [(88, 50), (104, 62), (108, 74), (100, 74), (96, 64), (84, 58)])
lord = over(paint(streams, **DEEP, edge=1.0, depth=1.2), paint(far_arm, **DEEP), paint(tail, **DEEP),
            paint(body, **STORM, depth=3.5), paint(crown, **DEEP), paint(head, **STORM), paint(arm, **STORM))
marks = layer(W, H)
for b in ((50, 26, 58, 31), (62, 26, 70, 31)):
    ink(marks, (255, 255, 255), blob(sheet(W, H), b))
spark = sheet(W, H)
ImageDraw.Draw(spark).line(pts([(24, 18), (14, 10), (22, 8), (12, 1)]), fill=255, width=int(3.2 * S))
ink(marks, (120, 170, 255), fatter(spark, 1.6))
ink(marks, (255, 250, 210), spark)
save(over(lord, marks).resize((W, H), Image.LANCZOS), "windlord")

# windling: a small wind elemental, a whirl of air with two bright eyes, facing left. 64 x 64.
W, H = 64, 64
whirl = sheet(W, H)
for i in range(6):
    k = i / 5
    cx, w = 30 + 5 * math.sin(k * 3.6), 22 - 15 * k
    blob(whirl, (cx - w, 8 + 9 * i, cx + w, 20 + 9 * i))
lines = sheet(W, H)
d = ImageDraw.Draw(lines)
for i in range(5):
    k = i / 4
    cx, w = 30 + 5 * math.sin(k * 3.6), 18 - 12 * k
    d.arc([(cx - w) * S, (12 + 9 * i) * S, (cx + w) * S, (20 + 9 * i) * S], 200, 340, fill=255, width=int(1.4 * S))
wind = over(paint(whirl, **STORM), )
ink(wind, STORM["dark"], lines)
for b in ((18, 11, 24, 16), (28, 11, 34, 16)):
    ink(wind, (255, 255, 255), blob(sheet(W, H), b))
save(wind.resize((W, H), Image.LANCZOS), "windling")

# gust: a curl of thrown air (a spiral), white (tinted in the game). 32 x 32.
W, H = 32, 32
curl = sheet(W, H)
d = ImageDraw.Draw(curl)
prev = None
for i in range(60):
    a = i * 0.2
    r = 2 + i * 0.2
    p = (16 + r * math.cos(a), 16 + r * math.sin(a))
    if prev:
        d.line(pts([prev, p]), fill=255, width=int((1.2 + i * 0.04) * S))
    prev = p
gust = layer(W, H)
ink(gust, (24, 44, 84), fatter(curl, 0.7))
ink(gust, (255, 255, 255), curl)
save(gust.resize((W, H), Image.LANCZOS), "gust")

# balloon: the goblins' hot air balloon, patched and striped, a goblin looking over the side of its basket. 64 x 64.
W, H = 64, 64
env = blob(sheet(W, H), (8, 1, 56, 42))
poly(env, [(14, 30), (50, 30), (38, 46), (26, 46)])                       # (narrowing to its mouth)
stripes = sheet(W, H)
for x in (14, 30, 46):
    poly(stripes, [(x, 0), (x + 7, 0), (x + 5, 48), (x + 2, 48)])
stripes = ImageChops.multiply(stripes, thinner(env, 0.6))
patch = ImageChops.multiply(box(sheet(W, H), (34, 12, 44, 21), 1), env)
ropes = sheet(W, H)
d = ImageDraw.Draw(ropes)
for a, b in (((27, 45), (24, 52)), ((37, 45), (40, 52)), ((32, 46), (32, 52))):
    d.line(pts([a, b]), fill=255, width=int(1.2 * S))
basket = box(sheet(W, H), (22, 51, 42, 63), 2)
head = blob(sheet(W, H), (26, 43, 38, 55))
ears = poly(sheet(W, H), [(27, 48), (18, 44), (27, 52)])
poly(ears, [(37, 48), (46, 44), (37, 52)])
GOBLIN = dict(base=(118, 172, 76), dark=(76, 124, 48), light=(168, 212, 116), line=(24, 40, 16))
balloon = over(paint(env, **CLOTH, depth=3.5), )
ink(balloon, BAND["base"], stripes)
ink(balloon, CLOTH["dark"], patch)
stitch = ImageChops.subtract(fatter(patch, 0.6), patch)
ink(balloon, CLOTH["line"], stitch)
ink(balloon, WOOD["line"], ropes)
balloon = over(balloon, paint(ears, **GOBLIN, edge=1.4, depth=1.2), paint(head, **GOBLIN, edge=1.4, depth=1.5),
               paint(basket, **WOOD, edge=1.6, depth=2))
eyes = layer(W, H)
for b in ((28.5, 47, 31.5, 50), (32.5, 47, 35.5, 50)):
    ink(eyes, (255, 236, 120), blob(sheet(W, H), b))
weave = sheet(W, H)
d = ImageDraw.Draw(weave)
for y in (55, 59):
    d.line(pts([(23, y), (41, y)]), fill=255, width=int(0.8 * S))
ink(eyes, WOOD["dark"], ImageChops.multiply(weave, basket))
save(over(balloon, eyes).resize((W, H), Image.LANCZOS), "balloon")

# bomb: a round black goblin bomb, its fuse lit. 32 x 32.
W, H = 32, 32
ball = blob(sheet(W, H), (5, 9, 27, 31))
cap = box(sheet(W, H), (12, 6, 20, 11), 1)
IRON = dict(base=(58, 60, 70), dark=(30, 30, 38), light=(122, 126, 140), line=(10, 10, 14))
bomb = over(paint(ball, **IRON, edge=1.4, depth=2.5), paint(cap, **BAND, edge=1.2, depth=1))
fuse = sheet(W, H)
ImageDraw.Draw(fuse).line(pts([(16, 7), (18, 3), (22, 2)]), fill=255, width=int(1.4 * S))
ink(bomb, (90, 60, 30), fuse)
spark = blob(sheet(W, H), (19.5, -0.5, 25.5, 5.5))
ink(bomb, (255, 160, 40), spark)
ink(bomb, (255, 250, 200), blob(sheet(W, H), (21, 1, 24, 4)))
save(bomb.resize((W, H), Image.LANCZOS), "bomb")

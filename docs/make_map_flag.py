"""Draws the red flag the Dungeons window puts where a quest giver stands, the cloud it lays over the part of a
zone a giver is in when only that is known, and a boss's numbered mark with the glow round the one picked (32-bit TGAs, 64 x 64 and 128 x 128) with Pillow.

    python docs/make_map_flag.py ControllerCam_HUD_Maps/Media

A pole with a red pennant, like the flag a town guard puts on your map when you ask the way. The foot of the pole is
the bottom middle of the picture: that is the point placed on the giver. The cloud: a see-through blue glow, paler
towards its uneven edge, its middle on the middle of that part of the zone.
"""
import math
import os
import random
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
S = 4                                   # supersampling
W = 64 * S

img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
pole_x = W // 2
# a dark outline first, so the flag reads on any map
d.line([(pole_x, 6 * S), (pole_x, W - 2 * S)], fill=(20, 12, 6, 255), width=7 * S // 2)
d.polygon([(pole_x + S, 7 * S), (pole_x + 27 * S, 15 * S), (pole_x + S, 27 * S)], fill=(20, 12, 6, 255))
# the pole: weathered wood
d.line([(pole_x, 7 * S), (pole_x, W - 3 * S)], fill=(176, 140, 92, 255), width=2 * S)
# the pennant: red, a little lighter along its top edge
d.polygon([(pole_x + 2 * S, 9 * S), (pole_x + 24 * S, 15 * S), (pole_x + 2 * S, 25 * S)], fill=(196, 28, 22, 255))
d.polygon([(pole_x + 2 * S, 9 * S), (pole_x + 24 * S, 15 * S), (pole_x + 2 * S, 13 * S)], fill=(236, 70, 52, 255))
# the knob on top
d.ellipse([(pole_x - 3 * S, 3 * S), (pole_x + 3 * S, 9 * S)], fill=(232, 196, 96, 255), outline=(20, 12, 6, 255))
# a soft shadow where it stands
foot = Image.new("RGBA", (W, W), (0, 0, 0, 0))
ImageDraw.Draw(foot).ellipse([(pole_x - 8 * S, W - 6 * S), (pole_x + 8 * S, W - 1 * S)], fill=(0, 0, 0, 150))
foot = foot.filter(ImageFilter.GaussianBlur(2 * S))
out = Image.alpha_composite(foot, img).resize((64, 64), Image.LANCZOS)
out.save(os.path.join(OUT, "flag.tga"))
print("flag", out.size)

# the cloud over the part of a zone a giver is in: a soft blue glow, as the game shades a quest's area, with an uneven
# edge so it reads as "somewhere in here" and not as a spot
R = 128 * S
random.seed(7)                          # the same cloud every run
shape = Image.new("L", (R, R), 0)
g = ImageDraw.Draw(shape)


def puff(x, y, r):
    g.ellipse([(x - r, y - r), (x + r, y + r)], fill=255)


puff(R / 2, R / 2, R * 0.29)
for i in range(7):
    a = i * 2 * math.pi / 7 + random.uniform(-0.2, 0.2)
    puff(R / 2 + math.cos(a) * R * 0.22, R / 2 + math.sin(a) * R * 0.22, R * random.uniform(0.12, 0.17))
body = shape.filter(ImageFilter.GaussianBlur(R * 0.055))
inner = shape.filter(ImageFilter.GaussianBlur(R * 0.025))
rim = ImageChops.subtract(inner, inner.filter(ImageFilter.MinFilter(8 * S + 1)))
rim = rim.filter(ImageFilter.GaussianBlur(R * 0.02))
cloud = Image.new("RGBA", (R, R), (24, 96, 255, 0))
cloud.putalpha(body.point(lambda v: v * 125 // 255))
edge = Image.new("RGBA", (R, R), (130, 205, 255, 0))
edge.putalpha(rim.point(lambda v: min(v, 125)))
cloud = Image.alpha_composite(cloud, edge).resize((128, 128), Image.LANCZOS)
cloud.save(os.path.join(OUT, "area.tga"))
print("area", cloud.size)

# a boss's numbered mark: a dark disc with a gold rim, the number written over it by the game (64 x 64)
B = 64 * S
disc = Image.new("RGBA", (B, B), (0, 0, 0, 0))
g = ImageDraw.Draw(disc)
g.ellipse([(2 * S, 3 * S), (B - 2 * S, B - 1 * S)], fill=(0, 0, 0, 120))                        # its shadow
g.ellipse([(2 * S, 2 * S), (B - 2 * S, B - 2 * S)], fill=(28, 12, 8, 255))                      # the dark edge
g.ellipse([(5 * S, 5 * S), (B - 5 * S, B - 5 * S)], fill=(214, 172, 84, 255))                   # the gold rim
g.ellipse([(7 * S, 7 * S), (B - 7 * S, B - 7 * S)], fill=(140, 96, 40, 255))
g.ellipse([(10 * S, 10 * S), (B - 10 * S, B - 10 * S)], fill=(52, 20, 14, 255))                 # the face,
shine = Image.new("L", (B, B), 0)                                                                # lit from above
ImageDraw.Draw(shine).ellipse([(14 * S, 11 * S), (B - 14 * S, B * 0.55)], fill=70)
shine = shine.filter(ImageFilter.GaussianBlur(4 * S))
light = Image.new("RGBA", (B, B), (255, 220, 170, 0))
light.putalpha(ImageChops.multiply(shine, disc.getchannel("A")))
disc = Image.alpha_composite(disc, light).resize((64, 64), Image.LANCZOS)
disc.save(os.path.join(OUT, "boss.tga"))
print("boss", disc.size)

# the glow round the boss picked: soft gold, brightest at the rim of the mark (64 x 64, laid larger than the mark)
G = 64 * S
halo = Image.new("L", (G, G), 0)
ImageDraw.Draw(halo).ellipse([(10 * S, 10 * S), (G - 10 * S, G - 10 * S)], fill=255)
halo = halo.filter(ImageFilter.GaussianBlur(7 * S))
glow = Image.new("RGBA", (G, G), (255, 206, 90, 0))
glow.putalpha(halo.point(lambda v: v * 230 // 255))
glow = glow.resize((64, 64), Image.LANCZOS)
glow.save(os.path.join(OUT, "boss_lit.tga"))
print("boss_lit", glow.size)

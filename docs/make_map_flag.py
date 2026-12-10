"""Draws the red flag the Dungeons window puts where a quest giver stands, and the cloud it lays over the part of a
zone a giver is in when only that is known (32-bit TGAs, 64 x 64 and 128 x 128) with Pillow.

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

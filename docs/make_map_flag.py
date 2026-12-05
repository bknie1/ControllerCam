"""Draws the red flag the Dungeons window puts where a quest giver stands (32-bit TGA, 64 x 64) with Pillow.

    python docs/make_map_flag.py ControllerCam_HUD_Maps/Media

A pole with a red pennant, like the flag a town guard puts on your map when you ask the way. The foot of the pole is
the bottom middle of the picture: that is the point placed on the giver.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter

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

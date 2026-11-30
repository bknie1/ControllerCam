"""Makes the dungeon maps of the Maps module (ControllerCam_HUD_Maps/Media/Maps) from Santiago Reyes's maps.

The maps are Santiago Reyes's own (https://sreyesmaps.com, "Proyecto Atlas de Azeroth: Forever"). He lets addons
use them as long as he is credited, their watermark and credits stay as they are, and nobody sells them. So each
map is only scaled, never cropped or painted over: the whole picture, watermark and all, goes into the game.

Each map (3000 x 2000) becomes 1536 x 1024, in two textures the game can load: <key><floor>a.blp, the left
1024 x 1024, and <key><floor>b.blp, the right 512 x 1024. BLP2, DXT1, with mipmaps: the format the game
already reads for dungeon maps of this size.

    python -I docs/make_dungeon_maps.py <folder with the downloaded .jpg maps>

A map whose name is not in FILES below is skipped and said; a floor of FILES with no map is said too.
"""
import io
import os
import struct
import sys
import unicodedata

from PIL import Image

REPO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(REPO, "ControllerCam_HUD_Maps", "Media", "Maps")
SIZE = (1536, 1024)
SPLIT = 1024

# Words in the map's file name (lower case, accents dropped) -> (dungeon key, floor). The first match wins, so the
# longer names come before the shorter ones they contain.
FILES = [
    ("salon de los feudales", "hot", 1),
    ("ruinas de lordaeron", "rol", 1),
    ("cloacas de dalaran", "dal", 2),
    ("ciudad de dalaran", "dal", 1),
    ("sitio de excavacion", "exc", 1),
    ("atal'byzal", "drowned", 2),
    ("ciudad ahogada", "drowned", 1),
    ("krol'dok", "kroldok", 1),
    ("maxima seguridad", "alcaz", 2),
    ("prision de alcaz", "alcaz", 1),
    ("profundidades de la arboleda caida", "blackmaw", 3),
    ("profundidades de los ancianos", "blackmaw", 4),
    ("profundidades de la madriguera", "blackmaw", 5),
    ("profundidades de la magia prohibida", "blackmaw", 6),
    ("gruta pestilente", "blackmaw", 2),
    ("arboleda faucenegra", "blackmaw", 1),
    ("talus prismatico", "shaper", 2),
    ("bancal del creador", "shaper", 1),
]


def plain(name):
    """Lower case, without accents."""
    text = unicodedata.normalize("NFKD", name)
    return "".join(c for c in text if not unicodedata.combining(c)).lower()


def which(name):
    p = plain(name)
    for words, key, floor in FILES:
        if words in p:
            return key, floor
    return None


def dxt1(img):
    """DXT1 blocks of an RGB image (padded to whole 4 x 4 blocks by repeating its edge)."""
    w, h = img.size
    pw, ph = (w + 3) // 4 * 4, (h + 3) // 4 * 4
    if (pw, ph) != (w, h):
        padded = Image.new("RGB", (pw, ph))
        padded.paste(img, (0, 0))
        if pw > w:
            padded.paste(img.crop((w - 1, 0, w, h)).resize((pw - w, h)), (w, 0))
        if ph > h:
            padded.paste(padded.crop((0, h - 1, pw, h)).resize((pw, ph - h)), (0, h))
        img = padded
    buf = io.BytesIO()
    img.save(buf, "DDS", pixel_format="DXT1")
    data = buf.getvalue()[128:]                        # (the DDS header is 128 bytes)
    expect = (pw // 4) * (ph // 4) * 8
    if len(data) != expect:
        raise SystemExit("DXT1: %d bytes for %dx%d, expected %d" % (len(data), pw, ph, expect))
    return data


def blp(img, path):
    """A BLP2 texture, DXT1 with every mipmap down to 1 x 1."""
    levels, level = [], img
    while True:
        levels.append(dxt1(level))
        w, h = level.size
        if w == 1 and h == 1:
            break
        level = level.resize((max(1, w // 2), max(1, h // 2)), Image.LANCZOS)
    header = b"BLP2" + struct.pack("<I4B", 1, 2, 0, 0, 1) + struct.pack("<II", *img.size)
    offsets, sizes, at = [], [], 20 + 64 + 64 + 1024
    for data in levels:
        offsets.append(at)
        sizes.append(len(data))
        at += len(data)
    offsets += [0] * (16 - len(offsets))
    sizes += [0] * (16 - len(sizes))
    with open(path, "wb") as f:
        f.write(header + struct.pack("<16I", *offsets) + struct.pack("<16I", *sizes) + bytes(1024))
        for data in levels:
            f.write(data)


def main():
    if len(sys.argv) != 2 or not os.path.isdir(sys.argv[1]):
        raise SystemExit(__doc__)
    folder = sys.argv[1]
    os.makedirs(OUT, exist_ok=True)
    made = set()
    for name in sorted(os.listdir(folder)):
        if not name.lower().endswith((".jpg", ".jpeg", ".png")):
            continue
        hit = which(name)
        if not hit:
            print("skipped (not a map this module knows): %s" % name)
            continue
        key, floor = hit
        img = Image.open(os.path.join(folder, name)).convert("RGB").resize(SIZE, Image.LANCZOS)
        blp(img.crop((0, 0, SPLIT, SIZE[1])), os.path.join(OUT, "%s%da.blp" % (key, floor)))
        blp(img.crop((SPLIT, 0, SIZE[0], SIZE[1])), os.path.join(OUT, "%s%db.blp" % (key, floor)))
        made.add((key, floor))
        print("made %s floor %d from %s" % (key, floor, name))
    for _, key, floor in FILES:
        if (key, floor) not in made:
            print("no map found for %s floor %d" % (key, floor))
    print("%d maps in %s" % (len(made), OUT))


if __name__ == "__main__":
    main()

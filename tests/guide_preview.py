"""Draw the Field Guide as the test mock lays it out: a rough picture of every page, to look at before the game is.

    python tests/guide_preview.py OUT_DIR [WIDTH HEIGHT [TEXT_SCALE]]

It fills a session with things to show (creatures fought, places walked, fish, herbs and ore with prices), opens
the Field Guide and goes through its pages, in both looks (dark, book), and paints each with the Tinderbox
preview's painter (tests/tinderbox_preview.py: the HUD's own art from its Media folders, flat colours as they
are, the game's icons as plain tiles, 3D models as a grey figure). Not the game: fonts, icons and models are
stand-ins. Good for places, sizes, overlaps and colours.

Pictures: <look>-<page>.png (dark-journal.png, book-bestiary.png ...), and a contact sheet of each look.

The tests use the same session and the same walk through the pages (session, walk) to check that every page
holds its layout; they need no painter, so the painter is only loaded where there is one."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import layout  # noqa: E402

try:                                   # (the painter and its picture library: for pictures only)
    from PIL import Image
    import tinderbox_preview as pv  # noqa: E402
except ImportError:                    # pragma: no cover
    Image = pv = None

WINDOW = "ControllerCamHUD_GuideWindow"

WORLD = """
    function UnitCreatureFamily(unit) local u = mock.units[unit] return u and u.family end
    LOOT_FROM = nil
    function GetLootSourceInfo(slot) return LOOT_FROM end
    COMBATLOG_XPGAIN_FIRSTPERSON = "%s dies, you gain %d experience."
    MAPS = { [1436] = { name = "Westfall", mapType = 3, parentMapID = 13 }, [13] = { name = "Eastern Kingdoms", mapType = 2 },
             [1429] = { name = "Elwynn Forest", mapType = 3, parentMapID = 13 },
             [1413] = { name = "The Barrens", mapType = 3, parentMapID = 12 }, [12] = { name = "Kalimdor", mapType = 2 },
             [1433] = { name = "Redridge Mountains", mapType = 3, parentMapID = 13 } }
    HERE = 1436
    C_Map.GetMapInfo = function(id) return MAPS[id] end
    C_Map.GetBestMapForUnit = function() return HERE end"""

ITEMS = {6358: "Oily Blackmouth", 6359: "Firefin Snapper", 6291: "Raw Brilliant Smallfish", 6289: "Raw Longjaw Mud Snapper",
         3356: "Kingsblood", 2447: "Peacebloom", 765: "Silverleaf", 2449: "Earthroot", 785: "Mageroyal",
         13468: "Black Lotus", 2770: "Copper Ore", 2771: "Tin Ore", 2318: "Light Leather", 2319: "Medium Leather",
         2589: "Linen Cloth", 2592: "Wool Cloth"}

PRICES = """
    local now = time()
    local db = ControllerCamHUD.ns.db
    db.auction = db.auction or {}
    for id, p in pairs({ [6358] = 500, [6359] = 820, [3356] = 300, [2447] = 45, [765] = 38, [785] = 120,
                         [13468] = 90000, [2770] = 200, [2771] = 340, [2318] = 60, [2589] = 28, [2592] = 110 }) do
        db.auction[id] = { p = p, t = now, n = 30 }
    end
    db.auctionReadAt = now"""

# The buttons' names as short marks (the game draws each as its picture, about as wide)
KEYS = """
    local ns = ControllerCamHUD.ns
    local short = { PADDUP = "[^v]", PADDRIGHT = "[<>]", PADRSHOULDER = "[RB]", PADLSHOULDER = "[LB]", PAD1 = "(A)",
                    PAD2 = "(B)", PAD3 = "(X)", PAD4 = "(Y)", PADRTRIGGER = "[RT]", PADBACK = "[Select]",
                    PADFORWARD = "[Start]", PADRSTICK = "[R3]", PADLSTICK = "[L3]" }
    local old = ns.KeyText
    ns.KeyText = function(key) return short[key] or old(key) end"""

TILED = ("grain",)                 # our pictures the game tiles (W.ART.grain): drawn side by side, not stretched
TILE = 256                         # a tile's side, in the game's units


def tiles(items):
    """A tiled picture, as one picture of the size it covers."""
    out = []
    for it in items:
        tex = it.get("texture") or ""
        if it["kind"] == "Texture" and it.get("paint") != "colour" and tex.replace("\\", "/").split("/")[-1] in TILED:
            src = pv.texture(tex)
            w = max(1, int(round((it["x1"] - it["x0"]) * pv.K)))
            h = max(1, int(round((it["y1"] - it["y0"]) * pv.K)))
            key = "tile:%s:%d:%d" % (tex, w, h)
            if src is not None and key not in pv._tex:
                side = int(TILE * pv.K)
                one = src.resize((side, side), Image.LANCZOS)
                big = Image.new("RGBA", (w, h))
                for x in range(0, w, side):
                    for y in range(0, h, side):
                        big.paste(one, (x, y))
                pv._tex[key] = big
            if src is not None:
                it = dict(it, texture=key, ncoord=0)
        out.append(it)
    return out


FOES = [  # (name, npc, defeats, more)
    ("Defias Thug", 38, 6, {}),
    ("Defias Pillager", 589, 3, {}),
    ("Defias Looter", 590, 1, {}),
    ("Riverpaw Gnoll", 117, 5, {}),
    ("Riverpaw Scout", 500, 2, {}),
    ("Harvest Watcher", 114, 11, dict(creature="Mechanical")),
    ("Kolkar Wrangler", 3272, 5, {}),
    ("Murloc Raider", 515, 2, {}),
    ("Young Goretusk", 454, 7, dict(creature="Beast", family="Boar")),
    ("Fleshripper", 1109, 4, dict(creature="Beast", family="Carrion Bird")),
    ("Coyote", 834, 12, dict(creature="Beast", family="Wolf")),
    ("Coyote Packleader", 833, 2, dict(creature="Beast", family="Wolf")),
    ("Shore Crawler", 3106, 3, dict(creature="Beast", family="Crab")),
]


def session(screen, text, look, record=True, more=""):
    """A session with a world to show: `record` keeps what the painter needs of each texture (pictures only);
    `more` goes into the saved settings."""
    def setup(e):
        e.lua.execute(WORLD)
        e.mock.zone = "Westfall"
        if record:
            e.lua.eval("function(...) " + pv.RECORD + " end")(e.mock)

    db = """{ v = 18, asked = true, enabled = true, screenAsked = true, textScale = %s, guideLook = %d,
        guideDarkOnce = true, guideSeenAt = 1, %s fishLog = { total = 76, away = 0, fish = {}, zones = {
            Darkshore = { n = 40, map = 1439, fish = { [6358] = 20, [6291] = 12 } },
            Westfall = { n = 30, map = 1436, fish = { [6291] = 18, [6289] = 9 } },
            Ashenvale = { n = 6, map = 1440, fish = { [6358] = 2 } } } } }""" % (text, look, more)
    e = layout.new_env(screen=screen, game_frames=[], db=db, setup=setup)
    layout.wrap_each_line(e)                               # (long entries: each line wraps on its own)
    e.lay.CHAR = 0.47                                      # (as wide as the painter's font draws a letter)
    T = e.lua.table
    for iid, name in ITEMS.items():
        e.mock["items"][iid] = T(id=iid, name=name, quality=1, price=4, **{"class": 7})
    e.mock.skills = e.lua.table_from([T(name="Professions", header=True), T(name="Fishing", rank=100, cap=150),
                                      T(name="Herbalism", rank=130, cap=150), T(name="Mining", rank=70, cap=150)])
    e.mock.fire("PLAYER_ENTERING_WORLD")
    e.update(4)
    e.lua.execute(PRICES)
    e.lua.execute(KEYS)
    n = 0
    for name, npc, kills, more in FOES:
        if name.startswith("Kolkar"):
            e.mock.zone = "The Barrens"
            e.lua.execute("HERE = 1413")
            e.mock.fire("ZONE_CHANGED_NEW_AREA")
        for _ in range(kills):
            n += 1
            data = dict(name=name, guid="Creature-0-1-0-1-%d-%08X" % (npc, n), creature="Humanoid", level=10 + n % 3,
                        attackable=True, health=100, healthMax=100, combat=True, threat=1)
            data.update(more)
            u = T(**data)
            e.mock.addPlate("nameplate1", u)
            u.dead, u.health = True, 0
            e.mock.fire("UNIT_HEALTH", "nameplate1")
            e.mock.removePlate("nameplate1")
        e.update(4)
    for zone, here, subs in (("Elwynn Forest", 1429, ("Goldshire", "Eastvale Logging Camp")),
                             ("Redridge Mountains", 1433, ("Lakeshire",)),
                             ("Westfall", 1436, ("Sentinel Hill", "Moonbrook"))):
        e.mock.zone = zone
        e.lua.execute("HERE = %d" % here)
        e.mock.fire("ZONE_CHANGED_NEW_AREA")
        e.update(4)
        for sub in subs:
            e.mock.subzone = sub
            e.mock.fire("ZONE_CHANGED")
            e.update(2)
    return e


def models(items):
    """A 3D model's stand-in figure is drawn upright: a wide model frame gets it in its middle, over a faint
    plate that shows the whole of the frame."""
    out = []
    for it in items:
        if it["kind"] == "PlayerModel":
            w, h = it["x1"] - it["x0"], it["y1"] - it["y0"]
            plate = dict(it, kind="Texture", paint="colour", cr=0.5, cg=0.5, cb=0.55, ca=0.012, texture=None,
                         layer="BACKGROUND", sub=-8)
            out.append(plate)
            if w > h * 0.7:
                mid = (it["x0"] + it["x1"]) / 2
                it = dict(it, x0=mid - h * 0.35, x1=mid + h * 0.35)
        out.append(it)
    return out


BLOT = re.compile(r"\|T[^|]*WHITE8x8:\d+:(\d+)[^|]*?:(\d+):(\d+):(\d+)\|t")


def words(items):
    """A smudged word (a small bar of the game's plain white, inked: GuidePages S.Blot) is drawn as a dash of its
    ink about as wide; the painter knows no pictures inside a line of words."""
    def dash(m):
        wide, r, g, b = (int(v) for v in m.groups())
        return "|cff%02x%02x%02x%s|r" % (r, g, b, "\u2014" * max(1, round(wide / 9)))
    def plain(text):
        return re.sub(r"\|c[0-9a-fA-F]{8}|\|r", "", text)
    out = []
    for it in items:
        text = it.get("text")
        if text and "|T" in text:
            text = BLOT.sub(dash, text)
            it = dict(it, text=text)
        # one line with a width and no wrapping: the game cuts it short with dots, and so do we (whole words)
        if text and it.get("wrap") is False and (it.get("width") or 0) > 0 and "\n" not in text:
            f = pv.font(it["size"] * it["scale"] * pv.K * 0.92)
            room = it["width"] * it["scale"] * pv.K
            if f.getlength(plain(text)) > room:
                parts = text.split(" ")
                while len(parts) > 1 and f.getlength(plain(" ".join(parts)) + "...") > room:
                    parts.pop()
                it = dict(it, text=" ".join(parts) + "...")
        out.append(it)
    return out


WASH = """local W = ControllerCamHUD.ns.GuideWindow
    local f, a = W.frame, W.ink and W.ink.wash
    if f and a and f.wash:IsShown() then f.wash:SetColorTexture(a[1], a[2], a[3], 0.16) end"""


def walk(e):
    """The Field Guide put through every state worth a picture, one after the other: each one's name, as it
    stands."""
    W = e.ns.GuideWindow

    def press(key):
        return W.Pad(W, key)

    e.cmd("guide")
    yield "journal"
    for page in list(W.PAGES.values())[1:]:
        W.Page(W, page)
        if page == "bestiary":
            press("PADDDOWN")
            e.db.guideDetails = False
            W.Refresh(W)
            yield "bestiary"                               # the portrait
            e.db.guideDetails = True
            W.Refresh(W)
            yield "bestiary-details"
            # a creature with a story: the Kolkar
            for i, row in enumerate(W.list.values()):
                if "Kolkar" in str(row.name):
                    W.Choose(W, i + 1)
                    break
            yield "bestiary-story"
            press("PAD1")
            if W.reading:
                yield "reading"
                press("PAD2")
            e.db.guideDetails = False
            continue
        if page == "fishing":
            yield "fishing"
            for i in range(4):
                press("PAD3")
                yield "fishing-%d" % (i + 2)
            continue
        yield page
    W.Close(W)


def shots(e, screen, out, tag, only=None):
    W = e.ns.GuideWindow
    made = []

    def shot(name):
        if only and name not in only:
            return
        if W.Settle:
            W.Settle(W)                                    # (every motion at rest: the page as it stands)
        path = os.path.join(out, "%s-%s.png" % (tag, name))
        e.lua.execute(WASH)                                # (the title's wash fades across; here one soft tint)
        pv.draw(words(tiles(models(pv.snap(e, WINDOW)))), screen).save(path)
        made.append(path)
        errs = [x for x in e.errors()] if hasattr(e, "errors") else []
        print("%s-%s" % (tag, name), "errors:", errs)

    for name in walk(e):
        shot(name)
    return made


def sheet(paths, path, cols=4):
    if not paths:
        return
    ims = [Image.open(p) for p in paths]
    w, h = ims[0].size
    k = 0.5
    tw, th = int(w * k), int(h * k)
    rows = (len(ims) + cols - 1) // cols
    out = Image.new("RGB", (cols * tw, rows * th), (20, 20, 20))
    for i, im in enumerate(ims):
        out.paste(im.resize((tw, th), Image.LANCZOS), ((i % cols) * tw, (i // cols) * th))
    out.save(path, quality=88)


def main(argv):
    out = argv[1] if len(argv) > 1 else "."
    screen = (int(argv[2]), int(argv[3])) if len(argv) > 3 else (1024, 576)
    text = float(argv[4]) if len(argv) > 4 else 1.5
    only = set(os.environ["PV_ONLY"].split(",")) if os.environ.get("PV_ONLY") else None
    looks = [int(x) for x in os.environ.get("PV_LOOKS", "1,2").split(",")]
    os.makedirs(out, exist_ok=True)
    for look, tag in ((1, "dark"), (2, "book")):
        if look not in looks:
            continue
        e = session(screen, text, look)
        made = shots(e, screen, out, tag, only)
        sheet(made, os.path.join(out, "%s-sheet.jpg" % tag))


if __name__ == "__main__":
    main(sys.argv)

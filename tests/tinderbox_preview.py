"""Draw the Tinderbox window as the test mock lays it out: a rough picture to look at before the game is.

    python tests/tinderbox_preview.py OUT_DIR [WIDTH HEIGHT]

It plays a practice match in the mock (tests/layout.py gives every frame its place), and paints every texture and
text of the window with Pillow: the module's own art from its Media folder, flat colours as they are, the game's
icons as plain tiles, 3D models as a grey figure. Not the game: fonts, icons and models are stand-ins, and masks
are not cut. Good for places, sizes, overlaps and colours.  Pictures: lobby.png, deck.png, yours.png, theirs.png,
over.png."""
import os
import re
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import layout  # noqa: E402

K = 1.6                     # pixels per unit of the game's screen
FONT = "C:/Windows/Fonts/georgia.ttf"
LAYERS = {"BACKGROUND": 0, "BORDER": 1, "ARTWORK": 2, "OVERLAY": 3, "HIGHLIGHT": 4}

RECORD = r"""
local mock = ...
local n = 0
local function Mark(r, layer, sub)
    if type(r) ~= "table" or r.__pv then return r end
    r.__pv = true
    n = n + 1
    r.__order = n
    r.__layer, r.__sub = layer or "ARTWORK", sub or 0
    local setTexture, setColour = r.SetTexture, r.SetColorTexture
    r.SetTexture = function(self, t, ...) self.__paint = "tex"; return setTexture(self, t, ...) end
    r.SetColorTexture = function(self, ...) self.__paint = "colour"; self.colorTex = { ... } end
    r.SetDrawLayer = function(self, l, s) self.__layer, self.__sub = l, s or 0 end
    r.SetBlendMode = function(self, m) self.__blend = m end
    r.SetRotation = function(self, a) self.__rot = a end
    return r
end
local function Wrap(f)
    if type(f) ~= "table" or f.__pvf then return f end
    f.__pvf = true
    n = n + 1
    f.__order = n
    for _, method in ipairs({ "CreateTexture", "CreateFontString" }) do
        local old = rawget(f, method)
        if old then
            f[method] = function(self, name, layer, inherits, sub)
                return Mark(old(self, name, layer, inherits, sub), layer, sub)
            end
        end
    end
    return f
end
for i = 1, #mock.frames do Wrap(mock.frames[i]) end
local create = CreateFrame
function CreateFrame(kind, ...)
    local f = Wrap(create(kind, ...))
    if kind == "PlayerModel" then f.GetModelFileID = function() return 1 end end   -- (it has something to draw)
    return f
end
"""

SNAP = r"""
local L, mock, root = ...
local memo = {}
local function Under(f)
    local d = 0
    while type(f) == "table" and d < 200 do
        if f == root then return true end
        f, d = f.parent, d + 1
    end
    return false
end
local function Level(f)
    local own = (f.kind == "Texture" or f.kind == "FontString") and f.parent or f
    local total, d = 0, 0
    while type(own) == "table" and d < 200 do                 -- (a child draws over its parent)
        total = total + (tonumber(own.level) or 1)
        if own == root then break end
        own, d = own.parent, d + 1
    end
    return total
end
local out = {}
for i = 1, #mock.frames do
    local f = mock.frames[i]
    local kind = f.kind
    if (kind == "Texture" or kind == "FontString" or kind == "PlayerModel") and Under(f) and L.visible(f) then
        local r = L.rect(f, memo)
        local a = L.alpha(f)
        if r and a > 0.01 then
            local v, c, t, tc = f.vcolor, f.colorTex, f.tcolor, f.texCoord
            local bar = type(f.parent) == "table" and f.parent.barTex == f and f.parent or nil
            if bar then v = bar.color or v end              -- (a status bar's fill: the bar's own colour)
            out[#out + 1] = {
                kind = kind, x0 = r[1], y0 = r[2], x1 = r[3], y1 = r[4], alpha = a, scale = L.scale(f),
                level = Level(f), layer = f.__layer or "ARTWORK", sub = f.__sub or 0, order = f.__order or i,
                paint = bar and "tex" or f.__paint, texture = type(f.texture) == "string" and f.texture or nil,
                blend = f.__blend, rot = f.__rot,
                vr = v and v[1], vg = v and v[2], vb = v and v[3], va = v and v[4],
                cr = c and c[1], cg = c and c[2], cb = c and c[3], ca = c and c[4],
                tr = t and t[1], tg = t and t[2], tb = t and t[3], ta = t and t[4],
                u0 = tc and tc[1], u1 = tc and tc[2], w0 = tc and tc[3], w1 = tc and tc[4], ncoord = tc and #tc or 0,
                text = kind == "FontString" and tostring(f.text or "") or nil,
                size = (tonumber(f.fontSize) or 12) * (tonumber(f.textScale) or 1),
                flags = f.fontFlags, justify = f.justifyH, width = tonumber(f.width), wrap = f.wordWrap,
                anchor = f.points and f.points[1] and f.points[1][1],
            }
        end
    end
end
return out
"""

_tex = {}


def texture(path):
    """One of the HUD's own pictures, or None (the game's)."""
    if path in _tex:
        return _tex[path]
    img = None
    m = re.match(r"(?i)interface[\\/]+addons[\\/]+(.+)$", path or "")
    if m:
        rel = m.group(1).replace("\\", "/")
        for ext in ("", ".tga", ".blp", ".png"):
            p = os.path.join(ROOT, rel + ext)
            if os.path.isfile(p):
                try:
                    img = Image.open(p).convert("RGBA")
                except Exception:
                    img = None
                break
    _tex[path] = img
    return img


_fonts = {}


def font(px):
    px = max(6, int(round(px)))
    if px not in _fonts:
        _fonts[px] = ImageFont.truetype(FONT, px)
    return _fonts[px]


def runs(text, base):
    """The text as lines of (words, colour)."""
    text = text.replace("|n", "\n")
    text = re.sub(r"\|T.-\|t|\|A.-\|a", "", text)
    lines, cur, colour = [[]], "", base
    i = 0
    while i < len(text):
        m = re.match(r"\|c[0-9a-fA-F]{2}([0-9a-fA-F]{6})", text[i:])
        if m:
            if cur:
                lines[-1].append((cur, colour)); cur = ""
            h = m.group(1)
            colour = (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))
            i += len(m.group(0)); continue
        if text.startswith("|r", i):
            if cur:
                lines[-1].append((cur, colour)); cur = ""
            colour = base
            i += 2; continue
        ch = text[i]
        if ch == "\n":
            if cur:
                lines[-1].append((cur, colour)); cur = ""
            lines.append([])
        else:
            cur += ch
        i += 1
    if cur:
        lines[-1].append((cur, colour))
    return lines


def wrap(line, f, width):
    """A line of runs, broken at spaces to the width."""
    out, cur, used = [], [], 0.0
    for words, colour in line:
        for part in re.findall(r"\S+\s*|\s+", words):
            w = f.getlength(part)
            if cur and used + f.getlength(part.rstrip()) > width:
                out.append(cur); cur, used = [], 0.0
                part = part.lstrip() or part
                w = f.getlength(part)
            cur.append((part, colour)); used += w
    out.append(cur)
    return out


def draw(items, screen, world=(34, 40, 46)):
    W, H = int(screen[0] * K), int(screen[1] * K)
    img = Image.new("RGBA", (W, H), world + (255,))

    def box(it):
        return (it["x0"] * K, H - it["y1"] * K, it["x1"] * K, H - it["y0"] * K)

    items = sorted(items, key=lambda it: (it["level"], LAYERS.get(it["layer"], 2), it["sub"] or 0,
                                          1 if it["kind"] == "FontString" else 0, it["order"]))
    for it in items:
        x0, y0, x1, y1 = box(it)
        w, h = int(round(x1 - x0)), int(round(y1 - y0))
        a = it["alpha"]
        if it["kind"] == "PlayerModel":
            if w < 4 or h < 4:
                continue
            layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            d = ImageDraw.Draw(layer)
            g = (150, 150, 158, int(150 * a))
            d.ellipse((w * 0.4, h * 0.1, w * 0.6, h * 0.1 + w * 0.2), fill=g)
            d.rounded_rectangle((w * 0.33, h * 0.1 + w * 0.2, w * 0.67, h * 0.66), radius=w * 0.08, fill=g)
            d.rectangle((w * 0.37, h * 0.66, w * 0.47, h * 0.93), fill=g)
            d.rectangle((w * 0.53, h * 0.66, w * 0.63, h * 0.93), fill=g)
            img.alpha_composite(layer, (int(x0), int(y0)))
            continue
        if it["kind"] == "Texture":
            if w < 1 or h < 1:
                continue
            va = it["va"] if it["va"] is not None else 1
            tint = [it[k] if it[k] is not None else 1 for k in ("vr", "vg", "vb")]
            layer = None
            if it["paint"] == "colour" and it["cr"] is not None:
                ca = it["ca"] if it["ca"] is not None else 1
                col = tuple(int(255 * max(0, min(1, it[k] * t))) for k, t in zip(("cr", "cg", "cb"), tint))
                layer = Image.new("RGBA", (w, h), col + (int(255 * max(0, min(1, ca * va * a))),))
            elif it["texture"]:
                src = texture(it["texture"])
                if src is None:                             # (the game's: an icon, a portrait)
                    layer = Image.new("RGBA", (w, h), (92, 78, 60, int(255 * a * va)))
                    ImageDraw.Draw(layer).rectangle((0, 0, w - 1, h - 1), outline=(40, 32, 24, int(255 * a * va)))
                else:
                    if it["ncoord"] == 4:
                        sw, sh = src.size
                        u0, u1, v0, v1 = it["u0"], it["u1"], it["w0"], it["w1"]
                        flip = u1 < u0
                        if flip:
                            u0, u1 = u1, u0
                        src = src.crop((int(u0 * sw), int(v0 * sh), max(int(u0 * sw) + 1, int(u1 * sw)),
                                        max(int(v0 * sh) + 1, int(v1 * sh))))
                        if flip:
                            src = src.transpose(Image.FLIP_LEFT_RIGHT)
                    layer = src.resize((w, h), Image.LANCZOS)
                    r, g, b, al = layer.split()
                    r = r.point(lambda p, t=tint[0]: int(p * max(0, min(1, t))))
                    g = g.point(lambda p, t=tint[1]: int(p * max(0, min(1, t))))
                    b = b.point(lambda p, t=tint[2]: int(p * max(0, min(1, t))))
                    al = al.point(lambda p, t=max(0, min(1, a * va)): int(p * t))
                    layer = Image.merge("RGBA", (r, g, b, al))
            if layer is None:
                continue
            ox, oy = int(round(x0)), int(round(y0))
            if ox >= W or oy >= H or ox + w <= 0 or oy + h <= 0:
                continue
            crop = (max(0, -ox), max(0, -oy), min(w, W - ox), min(h, H - oy))
            img.alpha_composite(layer.crop(crop), (max(0, ox), max(0, oy)))
            continue
        # text
        text = it["text"] or ""
        if not text.strip():
            continue
        base = tuple(int(255 * (it[k] if it[k] is not None else 1)) for k in ("tr", "tg", "tb"))
        f = font(it["size"] * it["scale"] * K * 0.92)
        width = (it["width"] * it["scale"] * K) if (it["width"] and it["width"] > 0) else None
        lines = []
        for line in runs(text, base):
            if width and it["wrap"] is not False:
                lines.extend(wrap(line, f, width))
            else:
                lines.append(line)
        lh = it["size"] * it["scale"] * K * 1.22
        total = lh * len(lines)
        anchor = it["anchor"] or "CENTER"
        if anchor.startswith("TOP"):
            ty = y0
        elif anchor.startswith("BOTTOM"):
            ty = y1 - total
        else:
            ty = (y0 + y1) / 2 - total / 2
        bx0, bx1 = (x0, x0 + width) if width else (x0, x1)
        justify = it["justify"] or "CENTER"
        d = ImageDraw.Draw(img)
        outline = "OUTLINE" in (it["flags"] or "")
        ta = int(255 * a * (it["ta"] if it["ta"] is not None else 1))
        for ln in lines:
            lw = sum(f.getlength(p) for p, _ in ln)
            if justify == "LEFT":
                tx = bx0
            elif justify == "RIGHT":
                tx = bx1 - lw
            else:
                tx = (bx0 + bx1) / 2 - lw / 2
            for part, colour in ln:
                if outline:
                    d.text((tx, ty), part, font=f, fill=colour + (ta,), stroke_width=max(1, int(K * 0.7)),
                           stroke_fill=(0, 0, 0, ta))
                else:
                    d.text((tx, ty), part, font=f, fill=colour + (ta,))
                tx += f.getlength(part)
            ty += lh
    return img.convert("RGB")


def snap(e, name="ControllerCamHUD_DuelWindow"):
    root = e.g[name]
    rows = e.lua.eval("function(...) " + SNAP + " end")(e.lay, e.mock, root)
    keys = ("vr", "vg", "vb", "va", "cr", "cg", "cb", "ca", "tr", "tg", "tb", "ta", "u0", "u1", "w0", "w1", "paint",
            "texture", "blend", "rot", "text", "flags", "justify", "width", "wrap", "anchor", "sub")
    out = []
    for r in rows.values():
        d = dict.fromkeys(keys)
        d.update(dict(r.items()))
        out.append(d)
    return out


def main(argv):
    out = argv[1] if len(argv) > 1 else "."
    screen = (int(argv[2]), int(argv[3])) if len(argv) > 3 else (1024, 576)
    os.makedirs(out, exist_ok=True)

    def setup(e):
        e.lua.eval("function(...) " + RECORD + " end")(e.mock)

    e = layout.new_env(screen=screen, game_frames=[], modules=["ControllerCam_HUD_Cards"], setup=setup)
    e.mock.units.player["class"] = "SHAMAN"
    D, W, U = e.ns.Duel, e.ns.DuelWindow, e.ns.TableUI
    e.lua.execute("""local D = ControllerCamHUD.ns.Duel
        for _, k in ipairs({ 'wolfpack', 'raptor', 'whelps', 'imp', 'trollsweat', 'gnollpaw', 'jujupower' }) do
            D.Mine().owned[k] = 1 end""")
    D.Bring("wolfpack"); D.Bring("raptor")

    def shot(name):
        W.Refresh(W)
        U.Settle(W.frame)
        W.Refresh(W)
        draw(snap(e), screen).save(os.path.join(out, name + ".png"))
        print(name, "errors:", list(e.errors()) if hasattr(e, "errors") else "")
        if os.environ.get("PV_DEBUG"):
            F = W.frame
            def pt(x):
                p = x.points[1]
                return [v for v in p.values() if not hasattr(v, "values")] if p else None
            print("  body", F.bodyW, F.bodyH, "col", W.col, "card", W.cardW, W.cardH, "lane", list(W.laneCard.values()))
            for label, x in (("turn", F.turn), ("status", F.status), ("why", F.why), ("mine.frame", W.mine.frame),
                             ("mine.fighter", W.mine.fighter.frame),
                             ("them.fighter", W.them.fighter.frame)):
                print("  ", label, pt(x), "h", x.GetHeight(x), "w", x.width, "font", x.fontSize, x.textScale,
                      "text", repr(getattr(x, "text", None)))

    def press(key):
        return W.Pad(W, key)

    e.cmd("duel")
    shot("lobby")
    press("PADRSHOULDER")
    shot("deck")
    press("PADDUP")                                      # the sort: by name, the tabs become letters
    shot("sorted")
    press("PADDDOWN")                                    # (back to the kinds, on the class tab)
    press("PADLSHOULDER")
    press("PAD1")                                        # practice

    def fits():
        f, me = D.view.f, D.MySeat()
        hand = list(D.Hand().values())
        def ok(r):
            return r[0] if isinstance(r, tuple) else r
        return [i + 1 for i, place in enumerate(hand) if ok(D.CanPlay(f, me, place))]

    mine, done = 0, set()
    for _ in range(600):
        v = D.view
        if not v:
            break
        if v.phase == "draft" and D.MyPick():
            free = [i + 1 for i, item in enumerate(D.Row()[1].values()) if not item.taken]
            D.pick = free[0]
            press("PAD1")
        elif v.phase == "play" and D.MyTurn():
            mine += 1
            look = mine == 3 and "yours" not in done
            for n in range(8):
                ok = fits()
                if not ok or (look and n == 2):
                    break
                D.pick = ok[0]
                W.Refresh(W)
                press("PAD1")
                e.update(0.3, 0.1)
                if not (D.view and D.view.phase == "play" and D.MyTurn()):
                    break
            if D.view and D.view.phase == "play" and D.MyTurn():
                if look:
                    D.pick = min(2, len(list(D.Hand().values())))
                    shot("yours"); done.add("yours")
                D.Send("e")
                if look:
                    e.update(0.4, 0.1)
                    shot("theirs0")
                    for i in range(12):
                        e.update(0.5, 0.1)
                        if D.view.f.plays and D.view.f.plays.who != D.MySeat() and len(D.view.f.plays) >= 1:
                            break
                    shot("theirs"); done.add("theirs")
        elif v.phase == "over":
            shot("over")
            e.update(7, 0.5)
            shot("after")
            break
        e.update(1.5, 0.5)


if __name__ == "__main__":
    main(sys.argv)

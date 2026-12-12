"""Where the HUD's pieces land on the screen, a picture of it, and what touches what.

The mock has no layout engine; tests/layout.lua works the rectangles out from the anchors the mock records
(read its first lines for the rules, and for how text is guessed at). This file runs a game session with that
helper switched on, sorts what was made into "elements", looks at every pair of them, and draws the screen.

    python tests/layout.py                  every scenario: pictures and the report
    python tests/layout.py first_person     the scenarios whose name has that in it
    python tests/layout.py --open           ... and open the page of pictures
    python tests/layout.py --list           the scenarios' names

Pictures and the report go to tests/layout_out/ (index.html shows them all).

Words used here:

  element    one thing of ours on the screen: a HUD frame that sits straight on the screen (its parent is
             UIParent, nothing, or one of the game's frames), with everything inside it. A frame that only
             fills another one of ours (SetAllPoints: the unit button over its mover, the party look over
             its button) is the same element as that one. One of the game's own frames that has a declared
             place (tests/layout_game_frames.py) is an element too, marked approximate.
  frame      the element's own rectangle: where it was put, and where it is clicked.
  drawn      what is seen of it: its textures and its words, piece by piece (a hidden piece, one fainter
             than a tenth and a font string with no words are not seen). Its "drawn extent" is the box round the pieces.
             The drawing is not always where the frame is: the vertical bars' drawing follows the camera
             while their frame stays put.
  glow       a soft texture (Media/soft, halo, spark): seen, but it fades to nothing at its edge, so it is
             drawn faintly in the picture and never counts as touching anything.
  backdrop   a piece that covers most of the screen (a film's bars, a dimmed background): left out.

  overlap    drawn pieces of two elements lie over each other.
  tight      they do not, but come closer than the threshold (8 units unless said).
  frames     only the two frames' rectangles cross, nothing drawn does. Said, never a fault.

How far to trust a finding:

  ours         both elements are ours and neither hangs on a game frame: every number comes from the addon's
               own anchors and sizes. Solid, except where the report says "text": then one of the pieces is
               a font string, whose width is a guess (give or take a tenth of it).
  approximate  one of the two is a game frame, or hangs on one: its place is one player's screen as declared
               in tests/layout_game_frames.py. Worth a look in the picture, never a failed test.
"""
import fnmatch
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "layout_out")
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import layout_game_frames as game

TIGHT = 8                       # closer than this (and not touching) is "tight"
SOFT_TEXTURES = ("soft", "halo", "spark")      # Media files that fade out at their edge: glows
BACKDROP_SHARE = 0.4            # a piece over this share of the screen is a backdrop, not a thing
SEEN_ALPHA = 0.1                # fainter than this is taken as not seen (something fading in or out)
REGIONS = ("Texture", "FontString", "MaskTexture", "Line")


# ---------------------------------------------------------------------------
# Rectangles: (left, bottom, right, top)
# ---------------------------------------------------------------------------
def area(r):
    return max(0.0, r[2] - r[0]) * max(0.0, r[3] - r[1])


def union(rects):
    rects = list(rects)
    if not rects:
        return None
    return (min(r[0] for r in rects), min(r[1] for r in rects), max(r[2] for r in rects), max(r[3] for r in rects))


def intersection(a, b):
    r = (max(a[0], b[0]), max(a[1], b[1]), min(a[2], b[2]), min(a[3], b[3]))
    return r if r[2] > r[0] and r[3] > r[1] else None


def gap(a, b):
    """How far apart two rectangles are (0 when they touch or cross): sideways or up and down when they face
    each other, corner to corner otherwise."""
    dx = max(a[0] - b[2], b[0] - a[2], 0.0)
    dy = max(a[1] - b[3], b[1] - a[3], 0.0)
    return (dx * dx + dy * dy) ** 0.5


def union_overlap(rects_a, rects_b):
    """The area that both sets of rectangles cover, and the box round it (a piece counted once however many
    lie over it)."""
    hits = [i for i in (intersection(a, b) for a in rects_a for b in rects_b) if i]
    if not hits:
        return 0.0, None
    xs = sorted({v for r in hits for v in (r[0], r[2])})
    ys = sorted({v for r in hits for v in (r[1], r[3])})
    total = 0.0
    for i in range(len(xs) - 1):
        for j in range(len(ys) - 1):
            cx, cy = (xs[i] + xs[i + 1]) / 2, (ys[j] + ys[j + 1]) / 2
            if any(r[0] < cx < r[2] and r[1] < cy < r[3] for r in hits):
                total += (xs[i + 1] - xs[i]) * (ys[j + 1] - ys[j])
    return total, union(hits)


# ---------------------------------------------------------------------------
# A session with the layout helper on
# ---------------------------------------------------------------------------
def lua_path(p):
    return p.replace("\\", "/")


def new_env(db=None, screen=None, game_frames=None, **kw):
    """A game session (the big test file's Env) in which frames know where they are: the screen has a size,
    the game's own frames have their declared places, and the addon's questions about places (GetCenter,
    GetLeft, GetStringWidth...) get worked-out answers instead of the mock's fixed ones.

    The helper is in e.lay (tests/layout.lua)."""
    from test_controllercam_hud import Env
    screen = screen or game.SCREEN
    frames = game.GAME_FRAMES if game_frames is None else game_frames
    box = {}

    def setup(e):
        lay = e.lua.execute("return dofile('%s')" % lua_path(os.path.join(HERE, "layout.lua")))
        lay.install(e.mock, screen[0], screen[1])
        game.seed(lay, frames)
        box["lay"] = lay
        if kw.get("setup"):
            kw["setup"](e)

    e = Env(db=db, **dict(kw, setup=setup))
    e.lay = box["lay"]
    return e


WRAP_EACH_LINE = r"""
local L = ...
local old = L.textSize
local function Units(line)
    local units = 0
    for i = 1, #line do
        local b = line:byte(i)
        if b == 1 then units = units + 1
        elseif b < 0x80 then units = units + L.CHAR
        elseif b >= 0xE3 and b <= 0xED then units = units + 1
        elseif b >= 0xC0 then units = units + L.CHAR
        end
    end
    return units
end
function L.textSize(f)
    local box, h, ink, inkH, empty = old(f)
    local set = tonumber(f.width)
    if empty or not (set and set > 0) or f.wordWrap == false then return box, h, ink, inkH, empty end
    local size = (tonumber(f.fontSize) or L.FONT) * (tonumber(f.textScale) or 1)
    local lines = 0
    for line in (L.plain(f.text) .. "\n"):gmatch("(.-)\n") do
        lines = lines + math.max(1, math.ceil(Units(line) * size * 1.04 / set))
    end
    local tall = lines * size * L.LINE + math.max(0, lines - 1) * (tonumber(f.spacing) or 0)
    return box, tonumber(f.height) or tall, ink, tall, false
end
"""


def wrap_each_line(e):
    """A closer guess at a wrapped text's height, for a window of long entries (the Field Guide): every line of
    the text wraps on its own (the helper's own guess wraps only the longest), a word that does not fit takes
    a little room with it, and the room between lines that the addon set is counted."""
    e.lua.eval("function(...) " + WRAP_EACH_LINE + " end")(e.lay)
    return e


class Node:
    """One frame, texture or font string of the session, as the snapshot has it."""

    def __init__(self, d):
        self.i = d["i"]
        self.kind = d["k"]
        self.name = d.get("n")
        self.path = d.get("path")
        self.parent_i = d.get("p")
        self.origin = d.get("o")
        self.ours = bool(d.get("ours"))
        self.approx = d.get("approx")                 # a game frame with a declared place: where it is from
        self.on_approx = bool(d.get("on_approx"))     # hangs on such a frame
        self.root = bool(d.get("root"))
        self.rect = tuple(d["r"]) if "r" in d else None
        self.error = d.get("e")
        self.scale = d.get("s", 1)
        self.visible = bool(d.get("vis"))
        self.shown = bool(d.get("shown"))
        self.alpha = d.get("a", 1)
        self.fills = d.get("all")
        self.text = d.get("txt")
        self.ink = tuple(d["ink"]) if "ink" in d else None
        self.font = d.get("font")
        self.texture = d.get("tex")
        self.clear = bool(d.get("clear"))
        self.unit = d.get("unit")
        self.parent = None
        self.children = []

    @property
    def region(self):
        return self.kind in REGIONS

    def label(self):
        return self.name or self.path or ("%s %s" % (self.kind, self.origin or "?"))


class Piece:
    """One drawn rectangle of an element."""

    def __init__(self, rect, node, kind):
        self.rect, self.node, self.kind = rect, node, kind       # kind: "texture", "text", "frame"


class Element:
    def __init__(self, name, members):
        self.name = name
        self.members = members            # the top frames that make it up (the first is the one it is named for)
        self.ours = True
        self.approx = None                # why its place is only roughly known, if so
        self.frame = None                 # its own rectangle
        self.pieces, self.glows, self.backdrops = [], [], []
        self.unplaced = []                # (node, why) of ours that should be seen but could not be placed
        self.visible = False
        self.alpha = 1.0

    @property
    def drawn(self):
        return union(p.rect for p in self.pieces)

    @property
    def seen(self):
        return self.visible and bool(self.pieces)

    def rects(self):
        return [p.rect for p in self.pieces]


class Layout:
    """Everything a session has on the screen at one moment."""

    def __init__(self, data):
        self.screen = tuple(data["screen"])
        self.nodes = {d["i"]: Node(d) for d in data["frames"]}
        for n in self.nodes.values():
            n.parent = self.nodes.get(n.parent_i)
            if n.parent:
                n.parent.children.append(n)
        self.elements = self._elements()

    @classmethod
    def of(cls, e):
        return cls(json.loads(e.lay.snapshot()))

    # -- sorting frames into elements ----------------------------------------
    def _top(self, n):
        """The frame of ours that sits straight on the screen, above this one."""
        seen = 0
        while n.parent and n.parent.ours and not n.parent.root and seen < 200:
            n, seen = n.parent, seen + 1
        return n

    def _elements(self):
        tops = [n for n in self.nodes.values()
                if n.ours and not n.region and (n.parent is None or n.parent.root or not n.parent.ours)]
        group = {n.i: n.i for n in tops}

        def find(i):
            while group[i] != i:
                group[i] = group[group[i]]
                i = group[i]
            return i

        for n in tops:                                   # a frame that only fills another of ours is that one
            other = self.nodes.get(n.fills)
            if other and other.ours and not other.root:
                top = self._top(other)
                if top.i in group and find(top.i) != find(n.i):
                    group[find(n.i)] = find(top.i)
        sets = {}
        for n in tops:
            sets.setdefault(find(n.i), []).append(n)
        elements, used = [], {}
        for members in sets.values():
            named = sorted((m for m in members if m.name),
                           key=lambda m: (m.name.endswith("Mover"), len(m.name), m.name))
            lead = named[0] if named else min(members, key=lambda m: m.i)
            members = [lead] + [m for m in members if m is not lead]
            if lead.name:
                name = lead.name.replace("ControllerCamHUD_", "")
            else:
                unit = next((m.unit for m in members if m.unit), None)
                under = self.nodes.get(lead.fills)
                unit = unit or (under.unit if under else None)
                name = "%s(%s)" % (unit + " " if unit else "", lead.origin or "nameless")
            used[name] = used.get(name, 0) + 1
            if used[name] > 1:
                name = "%s #%d" % (name, used[name])
            elements.append(self._fill(Element(name, members)))
        for n in self.nodes.values():                    # the game's frames that have a declared place
            if n.approx and not n.root and n.rect and area(n.rect) > 0:
                el = Element(n.path or n.name or "?", [n])
                el.ours, el.approx, el.frame = False, n.approx, n.rect
                el.visible, el.alpha = n.visible and n.alpha > SEEN_ALPHA, n.alpha
                # (a holder with member frames inside it is only the box round them: the members are the things)
                if not any(c.approx for c in n.children):
                    el.pieces = [Piece(n.rect, n, "frame")]
                elements.append(el)
        elements.sort(key=lambda el: (not el.ours, el.name))
        return elements

    def _fill(self, el):
        lead = el.members[0]
        el.frame = lead.rect
        el.visible = any(m.visible for m in el.members)
        el.alpha = max(m.alpha for m in el.members)
        if any(m.on_approx for m in el.members):
            el.approx = "hangs on a game frame whose place is declared, not known"
        whole = area((0, 0) + self.screen)
        stack = list(el.members)
        while stack:
            n = stack.pop()
            stack.extend(n.children)
            if not n.region or n.kind == "MaskTexture":
                continue
            if not n.visible or n.alpha <= SEEN_ALPHA or n.clear:
                continue
            if n.kind == "FontString":
                if not n.text:
                    continue
                rect, kind = n.ink, "text"
            else:
                if not n.texture:
                    continue                                   # never given anything to draw
                rect, kind = n.rect, "texture"
            if rect is None:
                if n.error:
                    el.unplaced.append((n, n.error))
                continue
            if area(rect) <= 0:
                continue
            if n.on_approx and not el.approx:
                el.approx = "a piece of it hangs on a game frame whose place is declared, not known"
            base = os.path.basename(str(n.texture or "").replace("\\", "/")).lower()
            if kind == "texture" and base in SOFT_TEXTURES:
                el.glows.append(Piece(rect, n, kind))
            elif area(rect) >= BACKDROP_SHARE * whole:
                el.backdrops.append(Piece(rect, n, kind))
            else:
                el.pieces.append(Piece(rect, n, kind))
        return el

    def element(self, name):
        for el in self.elements:
            if el.name == name:
                return el
        return None

    def seen(self):
        return [el for el in self.elements if el.seen]


# ---------------------------------------------------------------------------
# What touches what
# ---------------------------------------------------------------------------
class Finding:
    def __init__(self, kind, a, b, **kw):
        self.kind = kind                  # "overlap", "tight", "frames"
        self.a, self.b = a, b
        self.area = kw.get("area", 0.0)
        self.box = kw.get("box")          # the box round where their drawn pieces cross
        self.boxes = intersection(a.drawn, b.drawn) if a.pieces and b.pieces else None   # ... and their extents
        self.gap = kw.get("gap")
        self.between = kw.get("between")  # the two closest pieces' rectangles
        self.text = kw.get("text", False)         # a font string is one of the pieces that touch: a guess
        self.allowed = kw.get("allowed")          # why this is meant, when it is on the list
        self.approximate = not (a.ours and b.ours) or bool(a.approx or b.approx)

    @property
    def fault(self):
        """What fails a test: two of ours drawn over each other, and not meant to be."""
        return self.kind == "overlap" and not self.approximate and not self.allowed

    def line(self):
        names = "%s  x  %s" % (self.a.name, self.b.name)
        if self.kind == "overlap":
            w, h = self.box[2] - self.box[0], self.box[3] - self.box[1]
            what = "OVERLAP %6.0f sq units (%.0f wide, %.0f high, at x %.0f..%.0f, y %.0f..%.0f" % (
                self.area, w, h, self.box[0], self.box[2], self.box[1], self.box[3])
            if self.boxes and area(self.boxes) > self.area * 1.5:
                what += "; their extents cross %.0f x %.0f" % (self.boxes[2] - self.boxes[0],
                                                               self.boxes[3] - self.boxes[1])
            what += ")"
        elif self.kind == "tight":
            what = "tight   %6.1f units apart" % self.gap
        else:
            what = "frames  %6.0f sq units of their rectangles cross (nothing drawn does)" % self.area
        notes = []
        if self.text:
            notes.append("text: a guessed width")
        if self.approximate:
            notes.append("approximate")
        if self.allowed:
            notes.append("meant: " + self.allowed)
        return "%s   %s%s" % (what, names, ("   [" + "; ".join(notes) + "]") if notes else "")


def related(a, b):
    """One element is inside the other (ours on a game frame that is drawn as an element too)."""
    def inside(x, y):
        tops = set(m.i for m in y.members)
        for m in x.members:
            n, seen = m.parent, 0
            while n and seen < 200:
                if n.i in tops:
                    return True
                n, seen = n.parent, seen + 1
        return False
    return inside(a, b) or inside(b, a)


def allowed_reason(a, b, allow):
    for one, other, why in allow:
        if (fnmatch.fnmatch(a.name, one) and fnmatch.fnmatch(b.name, other)) or \
           (fnmatch.fnmatch(b.name, one) and fnmatch.fnmatch(a.name, other)):
            return why
    return None


def analyse(layout, allow=(), tight=TIGHT):
    """Every pair of elements that are seen: the overlaps (largest first), then the tight ones (closest
    first), then the pairs whose frames alone cross."""
    seen = layout.seen()
    out = []
    for i, a in enumerate(seen):
        for b in seen[i + 1:]:
            if related(a, b):
                continue
            if not (a.ours or b.ours):
                continue                              # two of the game's: not ours to say
            why = allowed_reason(a, b, allow)
            da, db = a.drawn, b.drawn
            if gap(da, db) >= tight:
                size, box = 0.0, None
            else:
                size, box = union_overlap(a.rects(), b.rects())
            if box and (box[2] - box[0]) > 0.5 and (box[3] - box[1]) > 0.5 and size > 0.5:
                text = all(pa.kind == "text" or pb.kind == "text"
                           for pa in a.pieces for pb in b.pieces if intersection(pa.rect, pb.rect))
                out.append(Finding("overlap", a, b, area=size, box=box, text=text, allowed=why))
                continue
            if gap(da, db) < tight:
                best = min(((gap(pa.rect, pb.rect), pa, pb) for pa in a.pieces for pb in b.pieces),
                           key=lambda t: t[0])
                if best[0] < tight:
                    out.append(Finding("tight", a, b, gap=best[0], between=(best[1].rect, best[2].rect),
                                       text=best[1].kind == "text" or best[2].kind == "text", allowed=why))
                    continue
            cross = a.frame and b.frame and intersection(a.frame, b.frame)
            if cross and a.ours and b.ours:
                out.append(Finding("frames", a, b, area=area(cross), box=cross, allowed=why))
    order = {"overlap": 0, "tight": 1, "frames": 2}
    out.sort(key=lambda f: (order[f.kind], -f.area if f.kind != "tight" else f.gap, f.a.name, f.b.name))
    return out


def unplaced(layout):
    """What of ours should be seen but has no place that could be worked out: (element, node, why)."""
    out = []
    for el in layout.elements:
        if not el.ours or not el.visible:
            continue
        # (a frame that was never anchored is not on the screen at all: a settings page the game places, a
        # frame that only listens for events. Not a fault, and neither is what hangs on it)
        for m in el.members:
            if m.visible and m.rect is None and m.error and not m.error.endswith("no anchors"):
                out.append((el, m, m.error))
        for n, why in el.unplaced:
            if not why.endswith("no anchors"):
                out.append((el, n, why))
    return out


# ---------------------------------------------------------------------------
# The report
# ---------------------------------------------------------------------------
def fmt(r):
    return "x %6.0f..%-6.0f y %6.0f..%-6.0f (%4.0f x %-4.0f)" % (r[0], r[2], r[1], r[3], r[2] - r[0], r[3] - r[1])


def report(name, title, layout, findings, errors=(), tight=TIGHT):
    w, h = layout.screen
    out = ["=" * 100, "%s: %s" % (name, title), "screen %d x %d (UIParent's units; y from the bottom)" % (w, h), ""]
    faults = [f for f in findings if f.fault]
    groups = [
        ("OURS: overlaps that are not on the list of meant ones (these fail the test)", faults),
        ("ours: tight (under %g units apart)" % tight,
         [f for f in findings if f.kind == "tight" and not f.approximate and not f.allowed]),
        ("approximate: one of the two is a game frame, or hangs on one (look at the picture)",
         [f for f in findings if f.approximate and f.kind != "frames" and not f.allowed]),
        ("meant to be so (on the list, with why)", [f for f in findings if f.allowed and f.kind != "frames"]),
        ("frames only: the rectangles cross, nothing drawn does", [f for f in findings if f.kind == "frames"]),
    ]
    for head, rows in groups:
        out.append("%s: %s" % (head, len(rows) or "none"))
        for f in rows:
            out.append("    " + f.line())
    out.append("")
    out.append("elements seen (frame = where it was put; drawn = the box round what is seen of it):")
    for el in layout.seen():
        kind = "ours " if el.ours and not el.approx else "ours~" if el.ours else "game~"
        out.append("  %s %-34s drawn %s" % (kind, el.name[:34], fmt(el.drawn)))
        if el.frame and el.ours:
            d = el.drawn
            away = gap(el.frame, d)
            note = ("   <- its drawing is %.0f units away from its frame" % away) if away > 1 else ""
            out.append("        %-34s frame %s%s" % ("", fmt(el.frame), note))
        if el.approx:
            out.append("        ~ %s" % el.approx)
    off = [el for el in layout.seen() if el.ours and
           (el.drawn[0] < -0.5 or el.drawn[1] < -0.5 or el.drawn[2] > w + 0.5 or el.drawn[3] > h + 0.5)]
    if off:
        out.append("")
        out.append("partly off the screen:")
        for el in off:
            out.append("    %-34s drawn %s" % (el.name[:34], fmt(el.drawn)))
    back = [(el, p) for el in layout.elements if el.visible for p in el.backdrops]
    if back:
        out.append("")
        out.append("left out as backdrops (they cover most of the screen): " +
                   ", ".join(sorted({el.name for el, _ in back})))
    lost = unplaced(layout)
    if lost:
        out.append("")
        out.append("could not be placed (shown, but no rectangle could be worked out):")
        for el, n, why in lost[:40]:
            out.append("    %s: %s (%s): %s" % (el.name, n.label(), n.origin or "?", why))
        if len(lost) > 40:
            out.append("    ... and %d more" % (len(lost) - 40))
    if errors:
        out.append("")
        out.append("the addon's own errors in this session:")
        out.extend("    " + str(e) for e in errors)
    out.append("")
    return "\n".join(out)


def pieces(layout, name):
    """Everything drawn of the elements with this in their name, largest first: for a closer look at a finding."""
    out = []
    for el in layout.elements:
        if name.lower() not in el.name.lower() or not el.seen:
            continue
        out.append("%s%s" % (el.name, ("   frame " + fmt(el.frame)) if el.frame else ""))
        rows = [("piece", p) for p in el.pieces] + [("glow", p) for p in el.glows] + \
               [("backdrop", p) for p in el.backdrops]
        for what, p in sorted(rows, key=lambda t: -area(t[1].rect)):
            n = p.node
            said = ('"%s" at size %s' % (n.text, n.font)) if p.kind == "text" else str(n.texture or "")
            out.append("    %-8s %-7s %s  alpha %.2f  %-22s %s" % (what, p.kind, fmt(p.rect), n.alpha,
                                                                 n.origin or "?", said[-70:]))
    return "\n".join(out)


# ---------------------------------------------------------------------------
# The picture
# ---------------------------------------------------------------------------
PALETTE = ["#5aa9e6", "#7bd389", "#c792ea", "#f2a65a", "#4fd1c5", "#e06c9f", "#b8c35a", "#8c9eff", "#e8875a",
           "#59c9a5"]


def esc(s):
    return str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace('"', "&quot;")


def svg(name, title, layout, findings, tight=TIGHT):
    """One scenario as a picture, with nothing outside itself: the screen, every element seen (its frame a
    solid outline, the box round its drawing dashed, each drawn piece filled), the game's frames in grey,
    overlaps hatched in red and tight gaps in amber with the distance between."""
    W, H = layout.screen
    pad, head = 14, 40

    def box(r):          # the game counts up from the bottom, a picture down from the top
        return r[0], H - r[3], r[2] - r[0], r[3] - r[1]

    def rect(r, **attrs):
        x, y, w, h = box(r)
        a = " ".join('%s="%s"' % (k.replace("_", "-"), v) for k, v in attrs.items())
        return '<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" %s/>' % (x, y, max(w, 0.5), max(h, 0.5), a)

    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="%d %d %d %d" font-family="Segoe UI, Arial, sans-serif">'
           % (-pad, -head, W + 2 * pad, H + head + pad),
           '<defs><pattern id="hatch-%s" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">'
           '<rect width="6" height="6" fill="#ff3b30" fill-opacity="0.35"/>'
           '<line x1="0" y1="0" x2="0" y2="6" stroke="#ff3b30" stroke-width="2.5"/></pattern>'
           '<pattern id="rough-%s" width="7" height="7" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">'
           '<line x1="0" y1="0" x2="0" y2="7" stroke="#d98a84" stroke-width="1.2"/></pattern></defs>' % (name, name),
           '<rect x="%d" y="%d" width="%d" height="%d" fill="#101216"/>' % (-pad, -head, W + 2 * pad, H + head + pad),
           '<rect x="0" y="0" width="%d" height="%d" fill="#1b1f27" stroke="#8a93a6" stroke-width="1.5"/>' % (W, H),
           '<line x1="%.1f" y1="0" x2="%.1f" y2="%d" stroke="#2c323d" stroke-dasharray="2 6"/>' % (W / 2, W / 2, H),
           '<line x1="0" y1="%.1f" x2="%d" y2="%.1f" stroke="#2c323d" stroke-dasharray="2 6"/>' % (H / 2, W, H / 2),
           '<text x="0" y="-22" fill="#e6e9ef" font-size="15" font-weight="600">%s</text>' % esc(title),
           '<text x="0" y="-7" fill="#8a93a6" font-size="10.5">%s   %d x %d   solid: frame   dashed: drawn extent   '
           'grey: a game frame (approx)   red hatch: overlap (thin hatch: approximate)   amber: tight, with the gap</text>'
           % (esc(name), W, H)]
    seen = layout.seen()
    colors, k = {}, 0
    for el in seen:
        if el.ours:
            colors[el.name] = PALETTE[k % len(PALETTE)]
            k += 1
    labels = []                              # (rect in picture space) taken by labels so far
    taken = [box(el.drawn) for el in seen]   # ... and by the things themselves

    def crosses(a, b):
        return a[0] < b[0] + b[2] and b[0] < a[0] + a[2] and a[1] < b[1] + b[3] and b[1] < a[1] + a[3]

    def place_label(text, around, size):
        w, h = len(text) * size * 0.56 + 4, size + 3
        x, y, bw, bh = around
        tries = [(x, y - h - 1), (x, y + bh + 1), (x + bw + 3, y), (x - w - 3, y), (x + bw - w, y - h - 1),
                 (x + bw - w, y + bh + 1), (x + bw + 3, y + bh - h), (x - w - 3, y + bh - h),
                 (x, y - 2 * h - 2), (x, y + bh + h + 2), (x + bw + 3, y + h + 1), (x - w - 3, y + h + 1)]
        best, cost = None, None
        for tx, ty in tries:
            tx = min(max(tx, 0), W - w)
            ty = min(max(ty, 0), H - h)
            cand = (tx, ty, w, h)
            c = 4 * sum(crosses(cand, l) for l in labels) + sum(crosses(cand, t) for t in taken if t != around)
            if cost is None or c < cost:
                best, cost = cand, c
            if c == 0:
                break
        labels.append(best)
        return best

    # the game's frames first, underneath
    for el in seen:
        if el.ours:
            continue
        r = el.drawn
        out.append('<g><title>%s (a game frame, approximate: %s)\n%s</title>%s</g>' % (
            esc(el.name), esc(el.approx), esc(fmt(r)),
            rect(r, fill="#8a93a6", fill_opacity="0.13", stroke="#8a93a6", stroke_width="1", stroke_dasharray="5 3")))
    for el in seen:
        if not el.ours:
            continue
        c = colors[el.name]
        tip = "%s\ndrawn %s" % (el.name, fmt(el.drawn))
        if el.frame:
            tip += "\nframe %s" % fmt(el.frame)
        if el.approx:
            tip += "\napproximate: " + el.approx
        out.append("<g><title>%s</title>" % esc(tip))
        for p in el.glows:
            out.append(rect(p.rect, fill=c, fill_opacity="0.05"))
        for p in el.pieces:
            out.append(rect(p.rect, fill=c, fill_opacity="0.30" if p.kind == "texture" else "0.18",
                            stroke=c, stroke_width="0.4", stroke_opacity="0.6"))
        if el.frame and area(el.frame) > 0:
            out.append(rect(el.frame, fill="none", stroke=c, stroke_width="1.2"))
        out.append(rect(el.drawn, fill="none", stroke=c, stroke_width="1", stroke_dasharray="4 3"))
        if el.frame and gap(el.frame, el.drawn) > 1:            # the drawing is away from the frame: tie them
            fx, fy, fw, fh = box(el.frame)
            dx, dy, dw, dh = box(el.drawn)
            out.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="0.8" '
                       'stroke-dasharray="1 3"/>' % (fx + fw / 2, fy + fh / 2, dx + dw / 2, dy + dh / 2, c))
        out.append("</g>")
    # what touches
    for f in findings:
        solid = not f.approximate and not f.allowed          # (ours, and not meant: the ones that matter)
        if f.kind == "overlap":
            for pa in f.a.pieces:
                for pb in f.b.pieces:
                    hit = intersection(pa.rect, pb.rect)
                    if hit and solid:
                        out.append(rect(hit, fill="url(#hatch-%s)" % name, stroke="#ff3b30", stroke_width="0.8"))
                    elif hit:
                        out.append(rect(hit, fill="url(#rough-%s)" % name, stroke="#d98a84", stroke_width="0.5"))
            out.append('<g><title>%s</title>%s</g>' % (esc(f.line()), rect(
                f.box, fill="none", stroke="#ff3b30" if solid else "#d98a84", stroke_width="1.6" if solid else "0.9",
                **({} if solid else {"stroke_dasharray": "3 2"}))))
        elif f.kind == "tight":
            ra, rb = f.between
            ax, ay = min(max((rb[0] + rb[2]) / 2, ra[0]), ra[2]), min(max((rb[1] + rb[3]) / 2, ra[1]), ra[3])
            bx, by = min(max(ax, rb[0]), rb[2]), min(max(ay, rb[1]), rb[3])
            ax, ay = min(max(bx, ra[0]), ra[2]), min(max(by, ra[1]), ra[3])
            out.append('<g><title>%s</title><line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#ffb020" '
                       'stroke-width="2"/><circle cx="%.1f" cy="%.1f" r="2.2" fill="#ffb020"/>'
                       '<circle cx="%.1f" cy="%.1f" r="2.2" fill="#ffb020"/></g>'
                       % (esc(f.line()), ax, H - ay, bx, H - by, ax, H - ay, bx, H - by))
    # the names, last, so they lie on top
    for el in seen:
        c = colors.get(el.name, "#aab2c0")
        text = el.name + ("" if el.ours and not el.approx
                          else " (measured)" if str(el.approx).startswith("measured") else " (approx)")
        x, y, w, h = place_label(text, box(el.drawn), 10)
        out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#101216" fill-opacity="0.78" rx="2"/>'
                   '<text x="%.1f" y="%.1f" fill="%s" font-size="10">%s</text>'
                   % (x, y, w, h, x + 2, y + h - 3.5, c, esc(text)))
    for f in findings:
        if f.kind == "tight":
            ra, rb = f.between
            cx, cy = (max(ra[0], rb[0]) + min(ra[2], rb[2])) / 2, (max(ra[1], rb[1]) + min(ra[3], rb[3])) / 2
            text = "%.1f" % f.gap
            x, y, w, h = place_label(text, (cx - 1, H - cy - 1, 2, 2), 10)
            out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#3a2a00" rx="2"/>'
                       '<text x="%.1f" y="%.1f" fill="#ffb020" font-size="10" font-weight="600">%s</text>'
                       % (x, y, w, h, x + 2, y + h - 3.5, text))
        elif f.kind == "overlap":
            x, y, w, h = box(f.box)
            text = "%.0f x %.0f" % (w, h)
            lx, ly, lw, lh = place_label(text, (x, y, w, h), 10)
            solid = not f.approximate and not f.allowed
            out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" rx="2"/>'
                       '<text x="%.1f" y="%.1f" fill="%s" font-size="10" font-weight="%s">%s</text>'
                       % (lx, ly, lw, lh, "#3a0d0a" if solid else "#2a1f1e", lx + 2, ly + lh - 3.5,
                          "#ff6b60" if solid else "#d98a84", "600" if solid else "400", text))
    out.append("</svg>")
    return "\n".join(out)


def index_html(results):
    """One page with every picture and its report."""
    parts = ['<!doctype html><html><head><meta charset="utf-8"><title>ControllerCam HUD: layout</title>',
             "<style>body{background:#101216;color:#d7dbe3;font-family:Segoe UI,Arial,sans-serif;margin:16px}"
             "a{color:#5aa9e6}h2{margin:28px 0 6px;font-size:16px}svg{width:100%;max-width:1536px;height:auto;"
             "display:block;border:1px solid #2c323d}pre{background:#171a20;padding:10px;overflow:auto;"
             "font-size:12px;line-height:1.35}.bad{color:#ff6b60}.warn{color:#ffb020}.ok{color:#7bd389}"
             "li{margin:2px 0}</style></head><body>",
             "<h1 style='font-size:19px'>ControllerCam HUD: where things land</h1>",
             "<p>Worked out from the anchors the test mock records (tests/layout.lua); text widths are guesses; "
             "the game's own frames (grey) are one player's screen as declared in tests/layout_game_frames.py. "
             "Hover over a box for its numbers.</p><ul>"]
    for r in results:
        faults = sum(1 for f in r["findings"] if f.fault)
        tights = sum(1 for f in r["findings"] if f.kind == "tight" and not f.approximate and not f.allowed)
        rough = sum(1 for f in r["findings"] if f.approximate and f.kind != "frames" and not f.allowed)
        mark = ('<span class="bad">%d overlap%s</span>' % (faults, "" if faults == 1 else "s")) if faults else \
            '<span class="ok">no overlap of ours</span>'
        parts.append('<li><a href="#%s">%s</a>: %s, <span class="warn">%d tight</span>, %d approximate</li>'
                     % (r["name"], esc(r["title"]), mark, tights, rough))
    parts.append("</ul>")
    for r in results:
        parts.append('<h2 id="%s">%s</h2>' % (r["name"], esc(r["title"])))
        parts.append(r["svg"])
        parts.append("<pre>%s</pre>" % esc(r["report"]))
    parts.append("</body></html>")
    return "\n".join(parts)


# ---------------------------------------------------------------------------
# Running scenarios
# ---------------------------------------------------------------------------
def run(scenario, screen=None, game_frames=None, tight=TIGHT, allow=None):
    """One scenario from tests/layout_scenarios.py: its session, layout, findings, report and picture."""
    import layout_scenarios as S
    e = S.session(scenario, screen=screen, game_frames=game_frames)
    layout = Layout.of(e)
    findings = analyse(layout, S.MEANT_TO_OVERLAP if allow is None else allow, tight)
    errors = e.errors()
    return dict(name=scenario.name, title=scenario.title, env=e, layout=layout, findings=findings, errors=errors,
                report=report(scenario.name, scenario.title, layout, findings, errors, tight),
                svg=svg(scenario.name, scenario.title, layout, findings, tight))


def write(results, out=OUT):
    """The pictures, the report and the page, into tests/layout_out/. Returns the page's path."""
    os.makedirs(out, exist_ok=True)
    for r in results:
        with open(os.path.join(out, r["name"] + ".svg"), "w", encoding="utf-8") as f:
            f.write(r["svg"])
    with open(os.path.join(out, "report.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(r["report"] for r in results))
    page = os.path.join(out, "index.html")
    with open(page, "w", encoding="utf-8") as f:
        f.write(index_html(results))
    return page


def main(argv=None):
    import argparse
    import layout_scenarios as S
    ap = argparse.ArgumentParser(description="Where the HUD's pieces land: pictures and a report.")
    ap.add_argument("scenario", nargs="?", help="only the scenarios with this in their name")
    ap.add_argument("--open", action="store_true", help="open the page of pictures afterwards")
    ap.add_argument("--list", action="store_true", help="list the scenarios and stop")
    ap.add_argument("--tight", type=float, default=TIGHT, help="closer than this is tight (default %g)" % TIGHT)
    ap.add_argument("--screen", help="the screen's size in UIParent's units, as 1536x864")
    ap.add_argument("--pieces", metavar="NAME",
                    help="also list every drawn piece of the elements with this in their name")
    ap.add_argument("--report", nargs="?", const="auto",
                    help="the game frames' places from a saved ControllerCam_HUD.lua (its probe) instead of the "
                         "declared table; without a path: the one found on this machine")
    args = ap.parse_args(argv)
    if args.list:
        for s in S.SCENARIOS:
            print("%-34s %s" % (s.name, s.title))
        return 0
    screen, frames = None, None
    if args.report:
        path = game.find_report() if args.report == "auto" else args.report
        if not path or not os.path.isfile(path):
            print("no saved ControllerCam_HUD.lua found: the declared table is used")
        else:
            screen, frames, notes = game.frames_from_report(path)
            print("game frames from %s (screen %dx%d)" % (path, screen[0], screen[1]))
            for n in notes:
                print("  " + n)
    if args.screen:
        screen = tuple(int(v) for v in args.screen.lower().split("x"))
    chosen = [s for s in S.SCENARIOS if not args.scenario or args.scenario in s.name]
    if not chosen:
        print("no scenario has %r in its name; --list shows them" % args.scenario)
        return 2
    results = []
    for s in chosen:
        r = run(s, screen=screen, game_frames=frames, tight=args.tight)
        results.append(r)
        print(r["report"])
        if args.pieces:
            print(pieces(r["layout"], args.pieces))
            print()
    page = write(results)
    faults = sum(1 for r in results for f in r["findings"] if f.fault)
    print("%d scenario(s); %d overlap(s) of ours; pictures: %s" % (len(results), faults, page))
    if args.open:
        import webbrowser
        webbrowser.open("file:///" + lua_path(page))
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())

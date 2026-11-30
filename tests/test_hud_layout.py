"""Where the HUD's pieces land on the screen: the rules that work it out, and the scenarios.

    pip install lupa
    python tests/test_hud_layout.py

Three parts:

  Rules       tests/layout.lua on frames built by hand: anchors, sizes from two anchors, scale, hidden
              parents, anchors that go round in a circle, the guess at a text's width.
  Looking     tests/layout.py on layouts built by hand: what an element is, what counts as touching.
  Scenarios   the real addon brought to a handful of moments (tests/layout_scenarios.py). The pictures and
              the report are always written to tests/layout_out/ (open index.html). The run FAILS only when
              two of our own elements are drawn over each other and the pair is not on the list of meant ones.
              What is merely tight, and whatever involves one of the game's own frames (whose places are one
              player's screen, tests/layout_game_frames.py), is printed as a warning.
"""
import os
import sys
import unittest
import warnings
import xml.etree.ElementTree as ET

from lupa.lua51 import LuaRuntime

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import layout
import layout_game_frames as game
import layout_scenarios as S


class Rules(unittest.TestCase):
    """The resolver alone, on plain tables: no mock, no addon. The screen is 1000 wide and 500 high."""

    def setUp(self):
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        self.L = self.lua.execute("return dofile('%s')" % layout.lua_path(os.path.join(HERE, "layout.lua")))
        self.lua.globals().L = self.L
        self.lua.execute("""
            Screen = { __name = "Screen", points = {} }
            L.root, L.screen = Screen, { w = 1000, h = 500 }
            -- a frame as the mock keeps one: F{ parent = , w = , h = , scale = , { point... }, { point... } }
            function F(t)
                local f = { points = {}, parent = t.parent, width = t.w, height = t.h, scale = t.scale,
                            shown = t.shown, alpha = t.alpha, kind = t.kind, text = t.text, fontSize = t.size,
                            __name = t.name, wordWrap = t.wrap, justifyH = t.justify,
                            ignoreParentAlpha = t.ignoreParentAlpha }
                if f.parent == nil and not t.orphan then f.parent = Screen end
                for i, p in ipairs(t) do f.points[i] = p end
                return f
            end
        """)

    def rect(self, code):
        """The rectangle of the frame this Lua code returns: a tuple, or (None, why)."""
        f = self.lua.execute(code)
        r, why = self.L.rect(f)
        if r is None:
            return None, why
        return tuple(round(r[i], 3) for i in range(1, 5))

    def test_one_anchor_and_a_size(self):
        # 44 in from the left, 44 down from the top, 240 by 18
        self.assertEqual(self.rect('return F{ w = 240, h = 18, { "TOPLEFT", Screen, "TOPLEFT", 44, -44 } }'),
                         (44, 438, 284, 456))
        self.assertEqual(self.rect('return F{ w = 100, h = 20, { "CENTER", Screen, "CENTER", -280, -30 } }'),
                         (170, 210, 270, 230))
        self.assertEqual(self.rect('return F{ w = 300, h = 34, { "TOP", Screen, "TOP", 0, -78 } }'),
                         (350, 388, 650, 422))
        self.assertEqual(self.rect('return F{ w = 10, h = 10, { "BOTTOMRIGHT", Screen, "BOTTOMRIGHT", -5, 5 } }'),
                         (985, 5, 995, 15))

    def test_every_form_of_setpoint(self):
        self.lua.execute('Box = F{ name = "Box", w = 200, h = 100, { "BOTTOMLEFT", Screen, "BOTTOMLEFT", 100, 100 } }')
        want = (110, 180, 130, 190)                                   # 10 in, 10 down from Box's top left
        for form in ('{ "TOPLEFT", Box, "TOPLEFT", 10, -10 }',        # all five
                     '{ "TOPLEFT", nil, "TOPLEFT", 10, -10 }',        # no frame named: the parent
                     '{ "TOPLEFT", 10, -10 }',                        # the point and the offsets
                     '{ "TOPLEFT", Box, 10, -10 }',                   # no relative point: the same point
                     '{ "TOPLEFT", "Box", "TOPLEFT", 10, -10 }'):     # a frame by its global name
            self.assertEqual(self.rect("return F{ parent = Box, w = 20, h = 10, %s }" % form), want, form)
        # the point alone: on the same point of the parent
        self.assertEqual(self.rect('return F{ parent = Box, w = 20, h = 10, { "CENTER" } }'), (190, 145, 210, 155))
        # beside another frame: its left edge on the other's right edge, 5 apart
        self.assertEqual(self.rect('return F{ w = 20, h = 10, { "LEFT", Box, "RIGHT", 5, 0 } }'), (305, 145, 325, 155))
        # a frame with no parent hangs on the screen
        self.assertEqual(self.rect('return F{ orphan = true, w = 20, h = 10, { "BOTTOMLEFT", 7, 9 } }'),
                         (7, 9, 27, 19))

    def test_two_anchors_give_the_size(self):
        self.lua.execute('Box = F{ w = 200, h = 100, { "BOTTOMLEFT", Screen, "BOTTOMLEFT", 100, 100 } }')
        # a glow 12 past the box on every side
        self.assertEqual(self.rect('return F{ { "TOPLEFT", Box, "TOPLEFT", -12, 12 }, '
                                   '{ "BOTTOMRIGHT", Box, "BOTTOMRIGHT", 12, -12 } }'), (88, 88, 312, 212))
        # two anchors along the top give the width; the height is the set one
        self.assertEqual(self.rect('return F{ h = 8, { "TOPLEFT", Box, "BOTTOMLEFT", 8, -5 }, '
                                   '{ "TOPRIGHT", Box, "BOTTOMRIGHT", -44, -5 } }'), (108, 87, 256, 95))
        # the anchors win over a size that was also set, as in the game
        self.assertEqual(self.rect('return F{ w = 999, h = 999, { "TOPLEFT", Box, "TOPLEFT", 0, 0 }, '
                                   '{ "BOTTOMRIGHT", Box, "BOTTOMRIGHT", 0, 0 } }'), (100, 100, 300, 200))
        # anchors that cross leave nothing, not a negative size
        self.assertEqual(self.rect('return F{ h = 8, { "LEFT", Box, "RIGHT", 0, 0 }, { "RIGHT", Box, "LEFT", 0, 0 } }'),
                         (300, 146, 300, 154))

    def test_set_all_points(self):
        self.lua.execute('Box = F{ w = 200, h = 100, { "BOTTOMLEFT", Screen, "BOTTOMLEFT", 100, 100 } }')
        self.assertEqual(self.rect('return F{ { "ALL", Box } }'), (100, 100, 300, 200))
        self.assertEqual(self.rect('return F{ parent = Box, { "ALL" } }'), (100, 100, 300, 200))   # no other: the parent
        self.assertEqual(self.rect('return F{ { "ALL" } }'), (0, 0, 1000, 500))                    # (the screen)

    def test_scale_runs_down_the_parents(self):
        # a frame's offsets and size are in its own units: at scale 2 everything it says is doubled
        self.lua.execute('Big = F{ w = 100, h = 50, scale = 2, { "BOTTOMLEFT", Screen, "BOTTOMLEFT", 10, 10 } }')
        self.assertEqual(self.rect("return Big"), (20, 20, 220, 120))
        # its child inherits that, and its own scale multiplies in
        self.assertEqual(self.rect('return F{ parent = Big, w = 10, h = 10, { "TOPLEFT", Big, "TOPLEFT", 5, -5 } }'),
                         (30, 90, 50, 110))
        self.lua.execute('Kid = F{ parent = Big, scale = 0.5, w = 10, h = 10, { "TOPLEFT", Big, "TOPLEFT", 5, -5 } }')
        self.assertEqual(self.rect("return Kid"), (25, 105, 35, 115))
        self.assertEqual(self.L.scale(self.lua.globals().Kid), 1)
        # a frame at scale 1 that hangs on a scaled one: the other's place is real, the offsets are its own
        self.assertEqual(self.rect('return F{ w = 10, h = 10, { "BOTTOMLEFT", Big, "TOPRIGHT", 3, 3 } }'),
                         (223, 123, 233, 133))
        # two anchors on a scaled frame span the same screen distance whatever its scale
        self.assertEqual(self.rect('return F{ parent = Big, { "TOPLEFT", Big, "TOPLEFT", 0, 0 }, '
                                   '{ "BOTTOMRIGHT", Big, "BOTTOMRIGHT", 0, 0 } }'), (20, 20, 220, 120))

    def test_hidden_parents_and_alpha(self):
        self.lua.execute("""
            Top = F{ w = 10, h = 10, alpha = 0.5, { "CENTER" } }
            Mid = F{ parent = Top, alpha = 0.5, { "ALL" } }
            Leaf = F{ parent = Mid, { "ALL" } }
            Own = F{ parent = Mid, alpha = 0.8, ignoreParentAlpha = true, { "ALL" } }
        """)
        g = self.lua.globals()
        self.assertTrue(self.L.visible(g.Leaf))
        self.assertAlmostEqual(self.L.alpha(g.Leaf), 0.25)
        self.assertAlmostEqual(self.L.alpha(g.Own), 0.8)              # keeps its own, whatever is above it
        g.Mid.shown = False                                           # a hidden parent hides what is in it,
        self.assertFalse(self.L.visible(g.Leaf))
        self.assertTrue(self.L.visible(g.Top))
        self.assertEqual(self.rect("return Leaf"), (495, 245, 505, 255))    # ... which still has its place
        g.Mid.shown, g.Top.alpha = True, 0
        self.assertEqual(self.L.alpha(g.Leaf), 0)                     # alpha 0 above: not seen

    def test_a_circle_of_anchors_is_said_not_followed(self):
        self.lua.execute("""
            A = F{ name = "A", w = 10, h = 10 }
            B = F{ name = "B", w = 10, h = 10, { "LEFT", A, "RIGHT", 0, 0 } }
            A.points[1] = { "LEFT", B, "RIGHT", 0, 0 }
            C = F{ name = "C", w = 10, h = 10, { "TOP", A, "BOTTOM", 0, 0 } }
            Me = F{ name = "Me", w = 10, h = 10 }
            Me.points[1] = { "ALL", Me }
        """)
        for name in ("A", "B", "C", "Me"):
            r, why = self.rect("return " + name)
            self.assertIsNone(r, name)
            self.assertIn("anchor cycle", why, name)
        # and a whole pass over them (as for a picture) comes back, with the reason on each
        self.lua.execute("Fine = F{ w = 10, h = 10, { 'CENTER' } }")
        import json
        data = json.loads(self.L.snapshot(self.lua.eval("{ Screen, A, B, C, Me, Fine }")))
        self.assertEqual([("e" in d) for d in data["frames"]], [False, True, True, True, True, False])

    def test_what_cannot_be_placed_says_why(self):
        r, why = self.rect("return F{ w = 10, h = 10 }")
        self.assertIsNone(r)
        self.assertEqual(why, "no anchors")
        self.lua.execute('Lost = F{ name = "Lost", w = 10, h = 10 }')
        r, why = self.rect('return F{ w = 10, h = 10, { "TOP", Lost, "BOTTOM", 0, -4 } }')
        self.assertIsNone(r)
        self.assertEqual(why, "anchored to Lost: no anchors")
        r, why = self.rect('return F{ w = 10, h = 10, { "MIDDLE", Screen, "CENTER", 0, 0 } }')
        self.assertIsNone(r)
        self.assertIn("MIDDLE", why)
        self.assertEqual(self.L.rect(None)[0], None)                 # (not a frame at all: no error either)

    def test_a_status_bars_fill_is_the_bar_cut_to_its_value(self):
        self.lua.execute("""
            Bar = F{ w = 200, h = 10, { "BOTTOMLEFT", Screen, "BOTTOMLEFT", 100, 100 } }
            Bar.min, Bar.max, Bar.value = 0, 1000, 250
            Bar.barTex = F{ parent = Bar, kind = "Texture" }
            Spark = F{ parent = Bar, kind = "Texture", w = 14, h = 14, { "CENTER", Bar.barTex, "RIGHT", 0, 0 } }
        """)
        self.assertEqual(self.rect("return Bar.barTex"), (100, 100, 150, 110))
        self.assertEqual(self.rect("return Spark"), (143, 98, 157, 112))       # the spark rides the fill's end
        self.lua.execute('Bar.orientation = "VERTICAL"')
        self.assertEqual(self.rect("return Bar.barTex"), (100, 100, 300, 102.5))
        self.lua.execute("Bar.value = { secret = true }")                      # a value the game keeps: the whole bar
        self.assertEqual(self.rect("return Bar.barTex"), (100, 100, 300, 110))

    def test_text_is_a_declared_guess(self):
        L = self.L
        self.assertEqual((L.CHAR, L.LINE), (0.55, 1.2))
        # five characters at size 10: 5 x 10 x 0.55 wide, 10 x 1.2 high, hung by its top left
        self.assertEqual(self.rect('return F{ kind = "FontString", text = "Hello", size = 10, '
                                   '{ "TOPLEFT", Screen, "TOPLEFT", 0, 0 } }'), (0, 488, 27.5, 500))
        # colour codes are not characters; a picture is a square of the font's size
        self.assertEqual(L.plain("|cff66ccffHi|r there"), "Hi there")
        box, _, ink, ink_h, empty = L.textSize(self.lua.eval(
            'F{ kind = "FontString", text = "|cffff0000Hi|r |TInterface\\\\Icons\\\\x:0:0|t", size = 20 }'))
        self.assertAlmostEqual(ink, (3 * 0.55 + 1) * 20)
        self.assertAlmostEqual(ink_h, 24)
        self.assertFalse(empty)
        # no words: nothing to see
        self.assertTrue(L.textSize(self.lua.eval('F{ kind = "FontString", text = "", size = 20 }'))[4])
        # a set width wins; longer text wraps onto more lines, unless wrapping is off
        long = "x" * 40                                                 # 40 x 10 x 0.55 = 220 wide
        box, h, ink, ink_h, _ = L.textSize(self.lua.eval('F{ kind = "FontString", text = "%s", size = 10, w = 100 }' % long))
        self.assertEqual((box, ink, ink_h), (100, 100, 36))             # three lines
        box, h, ink, ink_h, _ = L.textSize(self.lua.eval(
            'F{ kind = "FontString", text = "%s", size = 10, w = 100, wrap = false }' % long))
        self.assertEqual((box, ink, ink_h), (100, 100, 12))             # one line, cut short
        # two lines by a line break
        self.assertEqual(L.textSize(self.lua.eval('F{ kind = "FontString", text = "ab\\ncdef", size = 10 }'))[2:4],
                         (22, 24))

    def test_where_the_words_are_inside_their_box(self):
        # a label between two side anchors is as wide as they say; its words sit at the justified end
        self.lua.execute("""
            Box = F{ w = 200, h = 10, { "BOTTOMLEFT", Screen, "BOTTOMLEFT", 100, 100 } }
            function Label(justify)
                return F{ kind = "FontString", text = "Hello", size = 10, justify = justify,
                          { "TOPLEFT", Box, "BOTTOMLEFT", 0, -2 }, { "TOPRIGHT", Box, "BOTTOMRIGHT", 0, -2 } }
            end
        """)
        for justify, left in (("LEFT", 100), ("RIGHT", 272.5), ("CENTER", 186.25)):
            f = self.lua.execute('return Label("%s")' % justify)
            r = self.L.rect(f)[0]
            self.assertEqual((r[1], r[3], r[4] - r[2]), (100, 300, 12), justify)
            ink = self.L.ink(f, r)
            self.assertEqual((ink[1], ink[3] - ink[1]), (left, 27.5), justify)


def frame(i, **kw):
    """One frame of a hand-built layout, as the snapshot writes it."""
    d = dict(i=i, k=kw.pop("kind", "Frame"), s=1, vis=kw.pop("vis", True), shown=True, a=kw.pop("alpha", 1))
    if "rect" in kw:
        d["r"] = list(kw.pop("rect"))
    d.update(kw)
    return d


def built(frames, screen=(1000, 500)):
    root = frame(1, n="UIParent", root=True, rect=(0, 0) + screen)
    return layout.Layout({"screen": list(screen), "frames": [root] + frames})


class Looking(unittest.TestCase):
    """What an element is and what counts as touching, on layouts built by hand."""

    def bar(self, i, name, rect, **kw):
        """An element of ours: a frame and one texture that fills it."""
        return [frame(i, n=name, p=1, ours=True, rect=rect, **kw),
                frame(i + 1, kind="Texture", p=i, ours=True, rect=rect, tex="bar", **kw)]

    def test_rectangles(self):
        a, b = (0, 0, 10, 10), (14, 0, 20, 10)
        self.assertEqual(layout.gap(a, b), 4)                         # side by side
        self.assertEqual(layout.gap(a, (0, 13, 10, 20)), 3)           # one above the other
        self.assertEqual(layout.gap(a, (13, 14, 20, 20)), 5)          # corner to corner
        self.assertEqual(layout.gap(a, (5, 5, 20, 20)), 0)
        self.assertEqual(layout.intersection(a, (5, 5, 20, 20)), (5, 5, 10, 10))
        self.assertIsNone(layout.intersection(a, (10, 0, 20, 10)))   # touching edges do not cross
        # two pieces of one element over the same spot of the other count once
        size, box = layout.union_overlap([(0, 0, 10, 10), (0, 0, 10, 10)], [(5, 0, 20, 10)])
        self.assertEqual((size, box), (50, (5, 0, 10, 10)))

    def test_an_element_is_a_top_frame_of_ours_with_what_is_in_it(self):
        lay = built([
            frame(2, n="ControllerCamHUD_playerMover", p=1, ours=True, rect=(40, 400, 280, 418)),
            frame(3, n="ControllerCamHUD_player", p=1, ours=True, rect=(40, 400, 280, 418), all=2),   # fills the mover
            frame(4, p=3, ours=True, rect=(40, 400, 280, 418), all=3),                                # its drawing
            frame(5, kind="Texture", p=4, ours=True, rect=(40, 408, 280, 418), tex="Media\\bar"),
            frame(6, kind="FontString", p=4, ours=True, rect=(290, 404, 330, 416), ink=[290, 404, 330, 416], txt="100%"),
            frame(7, kind="Texture", p=4, ours=True, rect=(20, 390, 300, 430), tex="Interface\\AddOns\\X\\Media\\soft"),
            frame(8, kind="Texture", p=4, ours=True, rect=(40, 400, 280, 404), tex="bar", vis=False),   # hidden
            frame(9, kind="Texture", p=4, ours=True, rect=(40, 400, 280, 404), tex="bar", alpha=0),     # faded out
            frame(10, kind="FontString", p=4, ours=True, rect=(0, 0, 50, 10)),                          # no words
            frame(11, kind="Texture", p=4, ours=True, rect=(0, 0, 900, 480), tex="colour"),             # a backdrop
            frame(12, kind="Texture", p=4, ours=True, rect=(0, 0, 50, 50)),                             # never given art
            frame(13, n="PlayerFrame", p=1, rect=(600, 100, 832, 200), approx="probe"),
            frame(14, kind="Texture", p=13, ours=True, rect=(600, 100, 832, 200), tex="bar"),   # our art on a game frame
        ])
        ours = [el for el in lay.elements if el.ours]
        self.assertEqual([el.name for el in ours], ["player"])       # the button and its mover: one thing
        el = ours[0]
        self.assertEqual(el.frame, (40, 400, 280, 418))
        self.assertEqual(sorted(p.node.i for p in el.pieces), [5, 6])
        self.assertEqual([p.node.i for p in el.glows], [7])           # the soft glow: seen, never touching
        self.assertEqual([p.node.i for p in el.backdrops], [11])
        self.assertEqual(el.drawn, (40, 404, 330, 418))               # the box round the bar and the words
        game_frames = [el for el in lay.elements if not el.ours]
        self.assertEqual([(g.name, g.approx, g.drawn) for g in game_frames],
                         [("PlayerFrame", "probe", (600, 100, 832, 200))])

    def test_nameless_frames_are_named_by_who_made_them(self):
        lay = built([frame(2, p=1, ours=True, rect=(0, 0, 10, 10), o="Group.lua:92", unit="party1"),
                     frame(3, p=1, ours=True, rect=(0, 20, 10, 30), o="Group.lua:92", unit="party2"),
                     frame(4, p=1, ours=True, rect=(0, 40, 10, 50), o="Rest.lua:10"),
                     frame(5, p=1, ours=True, rect=(0, 60, 10, 70), o="Rest.lua:10")])
        self.assertEqual(sorted(el.name for el in lay.elements),
                         ["(Rest.lua:10)", "(Rest.lua:10) #2", "party1 (Group.lua:92)", "party2 (Group.lua:92)"])

    def test_overlap_tight_and_clear(self):
        lay = built(self.bar(2, "ControllerCamHUD_A", (100, 100, 200, 120))
                    + self.bar(4, "ControllerCamHUD_B", (190, 110, 300, 130))       # over A: 10 x 10
                    + self.bar(6, "ControllerCamHUD_C", (100, 125, 180, 140))       # 5 above A
                    + self.bar(8, "ControllerCamHUD_D", (600, 300, 700, 320)))      # far from everything
        found = layout.analyse(lay)
        self.assertEqual([(f.kind, f.a.name, f.b.name) for f in found],
                         [("overlap", "A", "B"), ("tight", "A", "C")])
        over, tight = found
        self.assertEqual((over.area, over.box), (100, (190, 110, 200, 120)))
        self.assertTrue(over.fault)
        self.assertEqual(tight.gap, 5)
        self.assertFalse(tight.fault)                                 # tight is a warning, never a fault
        self.assertEqual([f.kind for f in layout.analyse(lay, tight=3)], ["overlap"])
        self.assertIn("OVERLAP", over.line())
        self.assertIn("5.0 units apart", tight.line())

    def test_worst_first(self):
        lay = built(self.bar(2, "ControllerCamHUD_A", (100, 100, 200, 120))
                    + self.bar(4, "ControllerCamHUD_B", (198, 100, 300, 120))       # 2 x 20 over A
                    + self.bar(6, "ControllerCamHUD_C", (150, 90, 250, 110))        # over both: 50 x 10, 52 x 10
                    + self.bar(8, "ControllerCamHUD_D", (100, 121, 200, 130))       # 1 above A and B
                    + self.bar(10, "ControllerCamHUD_E", (160, 80, 200, 84)))       # 6 under C, 16 under A
        found = layout.analyse(lay)
        self.assertEqual([(f.kind, f.a.name + f.b.name) for f in found],
                         [("overlap", "BC"), ("overlap", "AC"), ("overlap", "AB"),
                          ("tight", "AD"), ("tight", "BD"), ("tight", "CE")])
        self.assertEqual([f.area for f in found if f.kind == "overlap"], [520, 500, 40])
        self.assertEqual([round(f.gap, 1) for f in found if f.kind == "tight"], [1, 1, 6])

    def test_a_game_frame_makes_a_finding_approximate(self):
        lay = built(self.bar(2, "ControllerCamHUD_A", (100, 100, 200, 120))
                    + [frame(4, n="ChatFrame1", p=1, rect=(150, 90, 400, 200), approx="probe"),
                       frame(5, n="Minimap", p=1, rect=(390, 90, 500, 200), approx="probe")]
                    + self.bar(6, "ControllerCamHUD_B", (150, 100, 160, 110), on_approx=True))
        found = layout.analyse(lay)
        # (two of the game's own are not ours to judge: ChatFrame1 x Minimap is not said)
        self.assertEqual([(f.a.name, f.b.name, f.approximate, f.fault) for f in found],
                         [("A", "ChatFrame1", True, False), ("A", "B", True, False), ("B", "ChatFrame1", True, False)])
        # a game frame that holds declared member frames is only the box round them
        lay = built([frame(2, n="PartyFrame", p=1, rect=(0, 0, 120, 240), approx="probe"),
                     frame(3, path="PartyFrame.MemberFrame1", p=2, rect=(0, 187, 120, 240), approx="guess")])
        self.assertEqual([el.name for el in lay.seen()], ["PartyFrame.MemberFrame1"])

    def test_the_list_of_meant_ones(self):
        lay = built(self.bar(2, "ControllerCamHUD_A", (100, 100, 200, 120))
                    + self.bar(4, "ControllerCamHUD_B", (190, 110, 300, 130)))
        f, = layout.analyse(lay, allow=[("B", "A", "B is A's own badge")])     # either way round
        self.assertEqual((f.kind, f.allowed, f.fault), ("overlap", "B is A's own badge", False))
        f, = layout.analyse(lay, allow=[("party*", "A", "not this pair")])
        self.assertTrue(f.fault)
        self.assertIn("meant: B is A's own badge", layout.analyse(lay, allow=[("?", "B", "B is A's own badge")])[0].line())

    def test_only_the_frames_cross(self):
        # two movers whose boxes cross while what is drawn in them does not
        lay = built([frame(2, n="ControllerCamHUD_A", p=1, ours=True, rect=(100, 100, 300, 300)),
                     frame(3, kind="Texture", p=2, ours=True, rect=(100, 280, 150, 300), tex="bar"),
                     frame(4, n="ControllerCamHUD_B", p=1, ours=True, rect=(200, 100, 400, 300)),
                     frame(5, kind="Texture", p=4, ours=True, rect=(350, 100, 400, 120), tex="bar")])
        f, = layout.analyse(lay)
        self.assertEqual((f.kind, f.area, f.fault), ("frames", 100 * 200, False))

    def test_the_picture_and_the_report(self):
        lay = built(self.bar(2, "ControllerCamHUD_A", (100, 100, 200, 120))
                    + self.bar(4, "ControllerCamHUD_B", (190, 110, 300, 130))
                    + self.bar(6, "ControllerCamHUD_C & <D>", (100, 125, 180, 140))
                    + [frame(8, n="ChatFrame1", p=1, rect=(600, 20, 900, 200), approx="probe"),
                       frame(9, n="ControllerCamHUD_Lost", p=1, ours=True, e="anchored to X: anchor cycle")])
        found = layout.analyse(lay)
        text = layout.report("made_up", "A made-up screen", lay, found)
        self.assertIn("OURS: overlaps that are not on the list of meant ones (these fail the test): 1", text)
        self.assertIn("ours: tight (under 8 units apart): 1", text)
        self.assertIn("Lost: ControllerCamHUD_Lost (?): anchored to X: anchor cycle", text)
        picture = layout.svg("made_up", "A made-up screen", lay, found)
        root = ET.fromstring(picture)                                 # well formed, names with & and < included
        ns = "{http://www.w3.org/2000/svg}"
        self.assertEqual(root.get("viewBox").split()[2:], ["1028", "554"])
        words = [t.text for t in root.iter(ns + "text")]
        for name in ("A", "B", "C & <D>", "ChatFrame1 (approx)", "10 x 10", "5.0"):
            self.assertIn(name, words)
        self.assertIn("hatch-made_up", picture)


_RAN = {}


def scenarios():
    """Every scenario, run once for the whole file: name -> what layout.run gives."""
    if not _RAN:
        with warnings.catch_warnings():        # (the big test file's own warnings as it is loaded: not ours to show)
            warnings.simplefilter("ignore")
            import test_controllercam_hud      # noqa: F401
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", ResourceWarning)
            for s in S.SCENARIOS:
                _RAN[s.name] = layout.run(s)
    return _RAN


class Scenarios(unittest.TestCase):
    """The addon itself, at the moments of tests/layout_scenarios.py. The pictures are written first, pass or fail."""

    @classmethod
    def setUpClass(cls):
        cls.results = scenarios()
        cls.page = layout.write([cls.results[s.name] for s in S.SCENARIOS])
        warn = []
        for s in S.SCENARIOS:
            for f in cls.results[s.name]["findings"]:
                if f.kind != "frames" and not f.fault and not f.allowed:
                    warn.append("  %-32s %s" % (s.name, f.line()))
        sys.stderr.write("\nlayout pictures and report: %s\n" % cls.page)
        if warn:
            sys.stderr.write("layout warnings (tight, or approximate because a game frame is involved; "
                             "never a failure):\n%s\n" % "\n".join(warn))

    def faults(self, name):
        return [f for f in self.results[name]["findings"] if f.fault]

    def waiting(self, name, f):
        return any(w[0] == name and {w[1], w[2]} == {f.a.name, f.b.name} for w in S.WAITING)

    def test_every_scenario_runs_without_an_error_of_the_addons(self):
        for name, r in self.results.items():
            self.assertEqual(r["errors"], [], name)
            self.assertTrue(r["layout"].seen(), name)                 # something of ours or the game's is there
            self.assertEqual(layout.unplaced(r["layout"]), [], name)  # and everything shown of ours has a place

    def test_the_pictures_and_the_report_are_written(self):
        out = os.path.dirname(self.page)
        for s in S.SCENARIOS:
            root = ET.parse(os.path.join(out, s.name + ".svg")).getroot()
            self.assertTrue(root.tag.endswith("svg"), s.name)
        with open(self.page, encoding="utf-8") as f:
            page = f.read()
        with open(os.path.join(out, "report.txt"), encoding="utf-8") as f:
            report = f.read()
        for s in S.SCENARIOS:
            self.assertIn('id="%s"' % s.name, page)
            self.assertIn(s.name + ": " + s.title, report)

    def test_frames_know_where_they_are_in_a_session(self):
        # the addon's own questions get worked-out answers (the vertical bars follow the camera by them)
        r = self.results["at_rest"]
        e, (w, h) = r["env"], r["layout"].screen
        self.assertEqual((w, h), game.SCREEN)
        self.assertEqual(tuple(e.g.UIParent.GetCenter(e.g.UIParent)), (w / 2, h / 2))
        mover = e.g.ControllerCamHUD_verticalMover
        self.assertEqual(tuple(mover.GetCenter(mover)), (w / 2 - 280, h / 2 - 30))     # CENTER -280, -30
        self.assertEqual(mover.GetLeft(mover), w / 2 - 280 - 8)
        self.assertEqual(tuple(mover.GetSize(mover)), (16, 96))
        el = r["layout"].element("vertical")
        self.assertEqual(el.frame, (w / 2 - 288, h / 2 - 78, w / 2 - 272, h / 2 + 18))
        self.assertTrue(e.g.ControllerCamHUD_vertical["__ours"])
        self.assertFalse(e.g.PlayerFrame["__ours"])
        self.assertEqual(e.g.PlayerFrame["__approx"], "probe")

    def test_the_layout_sees_the_bars_follow_the_camera(self):
        # First person: the vertical bars' drawing eases out from the middle while their frame stays put. This
        # is what brings them to the party frames on the left; see the warnings and the picture for how close.
        rest = self.results["at_rest_hurt"]["layout"].element("vertical")
        near = self.results["first_person_solo"]["layout"].element("vertical")
        far = self.results["far_party"]["layout"].element("vertical")
        self.assertEqual(rest.frame, near.frame)                      # the frame you click has not moved
        self.assertLess(layout.gap(rest.frame, rest.drawn), 1)        # at the distance they were placed for: on it
        self.assertLess(near.drawn[2], rest.drawn[0] - 100)           # first person: well out to the left
        self.assertGreater(far.drawn[0], rest.drawn[0])               # far out: in towards the middle
        self.assertGreaterEqual(near.drawn[0], 0)                     # and still on the screen

    def test_the_bars_stop_short_of_the_party_frames(self):
        # First person brought the vertical bars (and the pet's beside them) out over the party frames at the
        # screen's left. Over the game's own frames that was only ever a warning here (a game frame's place is
        # declared, not known), so it is asked outright: nothing of the bars lies over a party frame, ours or
        # the game's, and they keep a little way off it.
        for s in S.SCENARIOS:
            lay = self.results[s.name]["layout"]
            bars = [el for el in lay.seen() if el.name in ("vertical", "vpet")]
            party = [el for el in lay.seen() if el.name.startswith("party")]
            for a in bars:
                for b in party:
                    with self.subTest(scenario=s.name, bars=a.name, party=b.name):
                        self.assertEqual(layout.union_overlap(a.rects(), b.rects())[0], 0)
        near = self.results["first_person_party_game_frames"]["layout"]
        self.assertGreaterEqual(layout.gap(near.element("vertical").drawn, near.element("party4 (Group.lua:92)").drawn), 8)
        self.assertLess(near.element("vertical").drawn[0], 300)      # and they still came out towards the edge
        # stopping just short still all but touched them: in first person there is clear room between, and the
        # bars are in the same place whether you have a party or not
        self.assertGreater(layout.gap(near.element("vertical").drawn, near.element("party4 (Group.lua:92)").drawn), 80)
        solo = self.results["first_person_solo"]["layout"].element("vertical")
        self.assertAlmostEqual(near.element("vertical").drawn[0], solo.drawn[0], delta=2)

    def test_none_of_ours_is_drawn_over_another_of_ours(self):
        for s in S.SCENARIOS:
            with self.subTest(scenario=s.name):
                new = [f.line() for f in self.faults(s.name) if not self.waiting(s.name, f)]
                self.assertEqual(new, [], "\n%s: two of our own elements are drawn over each other. Look at %s; "
                                 "then move one, or, if it is meant, add the pair to MEANT_TO_OVERLAP in "
                                 "tests/layout_scenarios.py with why." % (s.name, self.page))

    @unittest.expectedFailure
    def test_nothing_waits_for_a_decision(self):
        # The overlaps of ours found when this was written wait for the owner to look at the picture: fixed, or
        # put on the list of meant ones. Until then this is an expected failure; once none of them shows any
        # more it "unexpectedly succeeds": take the stale lines out of WAITING in tests/layout_scenarios.py
        # (and take this decorator off when the list is empty).
        still = [w for w in S.WAITING
                 if any({w[1], w[2]} == {f.a.name, f.b.name} for f in self.faults(w[0]))]
        self.assertEqual(still, [])

    def test_the_waiting_list_names_real_things(self):
        names = {s.name for s in S.SCENARIOS}
        for scenario, a, b, why in S.WAITING:
            self.assertIn(scenario, names)
            self.assertTrue(why)
            self.assertIsNotNone(self.results[scenario]["layout"].element(a), a)
            self.assertIsNotNone(self.results[scenario]["layout"].element(b), b)


class GameFrames(unittest.TestCase):
    """The declared places of the game's own frames (tests/layout_game_frames.py)."""

    def test_every_declared_frame_says_where_its_numbers_are_from(self):
        seen = set()
        for g in game.GAME_FRAMES:
            self.assertTrue(g.get("source"), g["name"])
            self.assertTrue(g["source"].split()[0].rstrip(":") in ("probe", "derived", "guess"), g["name"])
            self.assertNotIn(g["name"], seen)
            seen.add(g["name"])
            rel = g["point"][1]
            self.assertTrue(rel == "UIParent" or rel in seen, "%s hangs on %s, declared after it" % (g["name"], rel))

    def test_every_declared_frame_is_one_the_mock_has_and_gets_a_place(self):
        e = scenarios()["at_rest"]["env"]
        for g in game.GAME_FRAMES:
            f = e.lay.find(g["name"])
            self.assertIsNotNone(f, g["name"])
            placed = e.lay.rect(f)
            self.assertIsNotNone(placed[0] if isinstance(placed, tuple) else placed, g["name"])
            self.assertEqual(f["__approx"], g["source"])

    def test_a_saved_report_can_stand_in_for_the_table(self):
        # a probe as the HUD saves it (Probe.lua): first anchor, size, scale
        path = os.path.join(layout.OUT, "_made_up_saved.lua")
        os.makedirs(layout.OUT, exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write('''ControllerCamHUDDB = {
                probe = { when = "2026-01-02 03:04:05", frames = {
                    PlayerFrame = { point = "TOPLEFT UIParent TOPLEFT 10 -20", size = "232x100", scale = 1 },
                    FocusFrame = { point = "CENTER UIParent CENTER -5 6.5", size = "232x100", scale = 0.5 },
                    BuffFrame = { point = "TOPRIGHT ? TOPRIGHT 0 0", size = "400x135" },
                    PartyFrame = { point = "TOPLEFT CompactRaidFrameManager TOPRIGHT 30 -170", size = "4x2" },
                } },
                debugReport = { login = { screen = { "UIParent 1280x720 scale 1 effective 1", "screen 2560x1440" } } },
            }''')
        try:
            screen, frames, notes = game.frames_from_report(path)
        finally:
            os.remove(path)
        self.assertEqual(screen, (1280, 720))
        by = {g["name"]: g for g in frames}
        self.assertEqual([g["name"] for g in frames], [g["name"] for g in game.GAME_FRAMES])
        self.assertEqual(by["PlayerFrame"]["point"], ("TOPLEFT", "UIParent", "TOPLEFT", 10.0, -20.0))
        self.assertIn("probe of 2026-01-02", by["PlayerFrame"]["source"])
        self.assertEqual((by["FocusFrame"]["scale"], by["FocusFrame"]["point"][3:]), (0.5, (-5.0, 6.5)))
        self.assertEqual(by["BuffFrame"]["source"], "probe (the whole frame: the buffs fill it from the right)")
        self.assertTrue(by["PartyFrame"]["source"].startswith("derived"))     # too small to be it, and hangs
        self.assertEqual(by["TargetFrame"]["source"], "probe")                # on a frame the mock lacks: kept

    def test_a_report_with_measured_rectangles_wins_over_probe_and_table(self):
        # the debug report's geometry section (Debug.lua): whole rectangles in UIParent's units
        path = os.path.join(layout.OUT, "_made_up_measured.lua")
        os.makedirs(layout.OUT, exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write('''ControllerCamHUDDB = {
                probe = { when = "2026-01-02 03:04:05", frames = {
                    PlayerFrame = { point = "TOPLEFT UIParent TOPLEFT 10 -20", size = "232x100", scale = 1 },
                    TargetFrame = { point = "TOPLEFT UIParent TOPLEFT 300 -20", size = "232x100", scale = 1 },
                } },
                debugReport = {
                    login = { when = "old", geometry = { "PlayerFrame: 1.0 2.0 3.0 4.0, scale 1.000, shown, alpha 1.00" } },
                    logout = { when = "2026-12-01 10:00:00", screen = { "UIParent 1536x864 scale 1 effective 1" },
                        geometry = {
                            "in UIParent's units, 1536x864, from the lower left: left bottom right top",
                            "PlayerFrame: 100.0 200.0 332.0 300.0, scale 1.000, shown, alpha 1.00",
                            "FocusFrame: 400.0 300.0 574.0 375.0, scale 0.750, hidden, alpha 1.00",
                            "the party's frames as last seen in a party (2026-11-30 21:00:00):",
                            "PartyFrame.MemberFrame3: 52.0 375.0 172.0 428.0, scale 1.000, shown, alpha 1.00",
                            "ours ControllerCamHUD_player: 10.0 20.0 40.0 60.0, scale 1.000, shown, alpha 0.30",
                        } },
                },
            }''')
        try:
            screen, frames, notes = game.frames_from_report(path)
        finally:
            os.remove(path)
        by = {g["name"]: g for g in frames}
        self.assertEqual([g["name"] for g in frames], [g["name"] for g in game.GAME_FRAMES])
        player = by["PlayerFrame"]                                    # the newest report's rectangle, whole
        self.assertEqual((player["point"], player["size"]),
                         (("BOTTOMLEFT", "UIParent", "BOTTOMLEFT", 100.0, 200.0), (232.0, 100.0)))
        self.assertTrue(player["source"].startswith("measured on your screen (logout report of 2026-12-01"))
        focus = by["FocusFrame"]                                      # a scaled frame: in its own units,
        self.assertEqual(focus["scale"], 0.75)                        # so that it is drawn where it was measured
        self.assertAlmostEqual(focus["size"][0] * 0.75, 174.0)
        self.assertAlmostEqual(focus["point"][3] * 0.75, 400.0)
        member = by["PartyFrame.MemberFrame3"]                        # a party member's frame, no longer a guess
        self.assertEqual(member["point"][3:], (52.0, 375.0))
        self.assertTrue(by["PartyFrame.MemberFrame1"]["source"].startswith("guess"))   # not in the report: as declared
        self.assertIn("probe of 2026-01-02", by["TargetFrame"]["source"])              # not measured: the probe's
        self.assertNotIn("ControllerCamHUD_player", by)               # ours are not the game's: read apart
        # and placed in a session, it stands exactly where it was measured
        e = layout.new_env(screen=screen, game_frames=frames)
        r = e.lay.rect(e.lay.find("FocusFrame"))
        r = r[0] if isinstance(r, tuple) else r
        self.assertEqual([round(v) for v in list(r.values())[:4]], [400, 300, 574, 375])


if __name__ == "__main__":
    unittest.main()

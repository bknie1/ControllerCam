"""Where the game's own frames are, for the layout pictures (tests/layout.py).

The mock has the game's frames (PlayerFrame, PartyFrame, ChatFrame1, the minimap, the gamepad bars...) but
not where they sit: only the game knows that. This is the ONE place that says where, and every number in it
is an APPROXIMATION of one player's screen, not something the addon may rely on. A finding that involves one
of these frames is marked "approximate" in the report and never fails a test.

Where the numbers come from, best first:

  probe    the HUD's own probe (ControllerCam_HUD/Probe.lua, kept in ControllerCamHUDDB.probe): each frame's
           first anchor, its size and its scale, as the game answered on 2026-11-25 (build 1.60.1, a 3840x2160
           screen whose UIParent is 1536x864, the Edit Mode layout "CCHUD" the addon ships). Real, but only the
           first anchor of each frame, and only as that one screen had it.
  derived  worked out from two probe lines (said beside each).
  guess    not measured at all: from how the game's interface files lay such a frame out, as remembered.
           The party member frames are the important ones here, and the weakest.

  measured the debug report's "geometry" section (ControllerCam_HUD/Debug.lua): the whole rectangle of each
           frame as the game drew it, party member frames included once you have been in a party with
           debug reports on. Where a saved report has it, it wins over all of the above.

A newer report can be read instead of this table: frames_from_report(path) below, or
`python tests/layout.py --report <SavedVariables/ControllerCam_HUD.lua>`.
"""
import glob
import os
import re

# The screen the numbers below were read on: UIParent's size (the debug report's "screen" section).
SCREEN = (1536, 864)

# name (a path from the globals) -> size, first anchor (point, relative frame, relative point, x, y), scale,
# and where the numbers come from. Frames are placed in this order, so one may hang on an earlier one.
GAME_FRAMES = [
    dict(name="PlayerFrame", size=(232, 100), point=("BOTTOMRIGHT", "UIParent", "BOTTOM", -185, 295),
         source="probe"),
    dict(name="TargetFrame", size=(232, 100), point=("BOTTOMLEFT", "UIParent", "BOTTOM", 185, 295),
         source="probe"),
    dict(name="FocusFrame", size=(232, 100), point=("BOTTOMLEFT", "UIParent", "BOTTOM", 515, 421), scale=0.75,
         source="probe"),
    dict(name="ChatFrame1", size=(430, 150), point=("BOTTOM", "UIParent", "BOTTOM", -519, 66),
         source="probe (the mock has its own anchor for it, which is kept; the size is the probe's)"),
    # PartyFrame hangs on CompactRaidFrameManager (TOPLEFT to its TOPRIGHT, 30, -170), which is at TOPLEFT
    # -200, -140 and 222 wide: 22 + 30 = 52 from the left, 140 + 170 = 310 from the top.
    dict(name="PartyFrame", size=(120, 242), point=("TOPLEFT", "UIParent", "TOPLEFT", 52, -310),
         source="derived from two probe lines (PartyFrame, CompactRaidFrameManager); the height is a guess: "
                "four members"),
    # The four party member frames: the probe saw none (nobody was in a party). The game's party member
    # frame is 120 by 53 (the mock agrees on the 120), and they stack downwards with a gap between them.
    dict(name="PartyFrame.MemberFrame1", size=(120, 53), point=("TOPLEFT", "PartyFrame", "TOPLEFT", 0, 0),
         source="guess: the game's party member frame is 120x53; first at the top of PartyFrame"),
    dict(name="PartyFrame.MemberFrame2", size=(120, 53), point=("TOPLEFT", "PartyFrame", "TOPLEFT", 0, -63),
         source="guess: 120x53, 10 below the one above"),
    dict(name="PartyFrame.MemberFrame3", size=(120, 53), point=("TOPLEFT", "PartyFrame", "TOPLEFT", 0, -126),
         source="guess: 120x53, 10 below the one above"),
    dict(name="PartyFrame.MemberFrame4", size=(120, 53), point=("TOPLEFT", "PartyFrame", "TOPLEFT", 0, -189),
         source="guess: 120x53, 10 below the one above"),
    # The gamepad bars: the frame is far bigger than what is drawn in it, so the frame is only the holder and
    # the page inside it stands for the bars. The debug report's pad section has the bar that is active as
    # 266x86, its middle 58 screen pixels up at a UI scale of 0.889: 65 units, which puts its lower edge on
    # the frame's own. (The probe's scale of 0.85 for the frame was the HUD's own slim bars at work: the HUD
    # sets it again in a session that has them on.)
    dict(name="GamepadMainActionBarFrame", size=(656, 202), point=("BOTTOM", "UIParent", "BOTTOM", 0, 34),
         source="probe (the whole frame; what is drawn is the page inside it)"),
    dict(name="GamepadMainActionBarFramePageUnit", size=(266, 86), keep=True,
         point=("BOTTOM", "GamepadMainActionBarFrame", "BOTTOM", 0, 0),
         source="derived from the debug report's pad section (the active bar, 266x86, at the frame's lower "
                "edge); the class buttons beside it and a second row of bars are not in it"),
    dict(name="PlayerCastingBarFrame", size=(208, 11),
         point=("BOTTOM", "GamepadMainActionBarFrame", "TOP", 0, 20), source="probe"),
    dict(name="StatusTrackingBarManager", size=(596, 17), point=("BOTTOM", "UIParent", "BOTTOM", 0, 0),
         scale=0.8, source="probe"),
    dict(name="MinimapCluster", size=(273, 283), point=("TOPRIGHT", "UIParent", "TOPRIGHT", 0, 0),
         source="probe"),
    dict(name="Minimap", size=(198, 198), point=("CENTER", "MinimapCluster", "CENTER", 0, -12),
         source="probe for the size; its place inside the cluster is a guess"),
    dict(name="BuffFrame", size=(400, 135), point=("TOPRIGHT", "UIParent", "TOPRIGHT", -255, -10),
         source="probe (the whole frame: the buffs fill it from the right)"),
    dict(name="ObjectiveTrackerFrame", size=(260, 455), point=("TOPRIGHT", "UIParent", "TOPRIGHT", -5, -309),
         source="probe for the size; it hangs 26 under the top of a container the probe did not list, taken "
                "to start under the minimap cluster (283): a guess"),
]


def seed(lay, frames=GAME_FRAMES):
    """Give the mock's game frames these places. lay: the Lua layout helper of a session."""
    for g in frames:
        point = g.get("point") or (None, None, None, None, None)
        w, h = g.get("size") or (None, None)
        lay.seed(g["name"], g["source"], w, h, point[0], point[1], point[2], point[3], point[4], g.get("scale"))


def find_report():
    """The newest saved HUD settings with a probe in them, if this machine has any: the path in the
    CCHUD_SAVED environment variable, or the WTF folder of the game this checkout sits in."""
    given = os.environ.get("CCHUD_SAVED")
    if given and os.path.isfile(given):
        return given
    game = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", ".."))
    found = glob.glob(os.path.join(game, "WTF", "Account", "*", "SavedVariables", "ControllerCam_HUD.lua"))
    return max(found, key=os.path.getmtime) if found else None


GEOMETRY_LINE = re.compile(r"^(ours )?([\w.]+): (-?[\d.]+) (-?[\d.]+) (-?[\d.]+) (-?[\d.]+), scale ([\d.]+), "
                           r"(shown|hidden)")


def measured_from_report(report, ours=False):
    """The rectangles of the debug report's geometry section: name -> (left, bottom, right, top, scale), and
    which report they are from. The newest of the reports that has one. ours=True: our own frames' lines
    instead of the game's."""
    for part in ("logout", "asked", "login"):
        rep = report[part] if report else None
        section = rep["geometry"] if rep else None
        if not section:
            continue
        out = {}
        for line in section.values():
            m = GEOMETRY_LINE.match(str(line))
            if m and bool(m.group(1)) == ours:
                out[m.group(2)] = tuple(float(m.group(i)) for i in range(3, 8))
        if out:
            return out, "%s report of %s" % (part, rep["when"])
    return {}, None


def frames_from_report(path, names=None):
    """The same list as GAME_FRAMES, read from a saved ControllerCam_HUD.lua (its probe), and the screen's
    size from its debug report. Only read, never written. Frames the probe does not have keep their entry
    from the table above (still marked with where it came from); so does an entry marked keep, which
    stands for something the probe's line does not say (the bars drawn inside the gamepad bars' frame).

    Returns (screen, frames, notes)."""
    from lupa.lua51 import LuaRuntime
    lua = LuaRuntime(unpack_returned_tuples=True)
    with open(path, encoding="utf-8", errors="replace") as f:
        lua.execute(f.read())
    db = lua.globals().ControllerCamHUDDB
    notes, screen = [], SCREEN
    report = db.debugReport if db else None
    for part in ("logout", "login"):
        section = report and report[part] and report[part]["screen"]
        for line in (section.values() if section else []):
            m = re.match(r"UIParent ([\d.]+)x([\d.]+)", str(line))
            if m:
                screen = (int(float(m.group(1)) + 0.5), int(float(m.group(2)) + 0.5))
                break
    measured, taken = measured_from_report(report)
    probe = db.probe if db else None
    seen = probe.frames if probe else None
    if not seen and not measured:
        return screen, list(GAME_FRAMES), ["%s has neither a geometry section nor a probe: the declared table "
                                           "is used" % path]
    when = "probe of %s in %s" % (probe.when if probe else "?", os.path.basename(path))
    frames = []
    for g in GAME_FRAMES:
        m = measured.get(g["name"])
        if m and not (names and g["name"] not in names):
            # the whole rectangle, as the game drew it: placed by its lower left corner. Its numbers are the
            # screen's, so they are given back in the frame's own units (its scale against the screen's).
            left, bottom, right, top, k = m
            if right - left > 4 and top - bottom > 4:
                new = dict(name=g["name"], size=((right - left) / k, (top - bottom) / k),
                           point=("BOTTOMLEFT", "UIParent", "BOTTOMLEFT", left / k, bottom / k),
                           source="measured on your screen (%s, %s)" % (taken, os.path.basename(path)))
                if abs(k - 1) > 0.001:
                    new["scale"] = k
                frames.append(new)
                continue
        d = seen[g["name"]] if seen and "." not in g["name"] else None
        if g.get("keep") or (names and g["name"] not in names) or not d or not d.point or not d.size:
            frames.append(g)
            continue
        m = re.match(r"(\w+) (\S+) (\w+) (-?[\d.]+) (-?[\d.]+)$", str(d.point))
        size = [float(v) for v in str(d.size).split("x")]
        if not m or m.group(2) in ("?", "nil") or size[0] <= 4 or size[1] <= 4:
            frames.append(g)                     # hangs on something nameless, or has no size yet
            continue
        rel = m.group(2)
        if rel != "UIParent" and not any(o["name"] == rel for o in frames):
            frames.append(g)                     # hangs on a frame the mock does not have
            notes.append("%s hangs on %s, which the mock does not have: the declared place is kept"
                         % (g["name"], rel))
            continue
        new = dict(name=g["name"], size=(size[0], size[1]), source=when,
                   point=(m.group(1), rel, m.group(3), float(m.group(4)), float(m.group(5))))
        if g.get("scale") and d.scale:
            new["scale"] = float(d.scale)
        frames.append(new)
    return screen, frames, notes

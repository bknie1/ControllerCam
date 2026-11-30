"""Checks the lines written for the player's character (docs/narrative/WRITING.md).

    python docs/narrative/check_voice.py                 every Voice_*.lua and Tales_*.lua of the Stories module
    python docs/narrative/check_voice.py FILE [FILE...]  only these

Each file is run in a Lua 5.1 interpreter with a stand-in for the Stories module, so a file that does not parse
is said too. Exit code 0 when nothing is wrong. Warnings (words to look at again) do not fail it.
"""
import glob
import os
import re
import sys

from lupa.lua51 import LuaRuntime

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FOLDER = os.path.join(ROOT, "ControllerCam_HUD_Stories")

SAID = ("arrive", "new", "record", "boss", "treasure", "quest", "level", "rest", "ride", "flight")
THOUGHT = ("level", "rest", "ride", "flight", "water")
MAPS = set(range(1411, 1414)) | set(range(1416, 1459))
SAID_LEN, THOUGHT_LEN, PLACE_LEN = (14, 85), (20, 150), (20, 160)
PASSAGE_LEN, ASK_LEN, TITLE_LEN = (90, 250), (15, 150), (3, 50)
# the shelves of tales about each zone, and the maps each must cover (so many tales for each at least)
PLACE_SHELVES = {
    "Kalimdor": [1411, 1412, 1413] + list(range(1438, 1453)) + [1454, 1456, 1457],
    "Eastern": list(range(1416, 1438)) + [1453, 1455, 1458],
}
PLACE_TALES = 3
FORBIDDEN = ('|', '%', '\\', '"', '\n', '\t')
# game words, and a hero's words: looked for as whole words, in lower case
GAME_WORDS = ("level", "levels", "quest", "quests", "xp", "experience points", "respawn", "npc", "mob", "mobs",
              "cooldown", "addon", "instance", "loot table")
HERO_WORDS = ("hero", "champion", "chosen one", "destiny", "legendary")

STUB = """
local got = { voices = {}, shelves = {} }
ControllerCamHUD = { ns = { Stories = {
    Wants = function() return true end,
    Voice = function(race, t) got.voices[#got.voices + 1] = { race = race, data = t } end,
    Shelf = function(tag, t) got.shelves[#got.shelves + 1] = { tag = tag, tales = t } end,
} } }
return got
"""


def lua_list(t):
    """A Lua array as a Python list (None when it is not a table)."""
    if t is None or isinstance(t, (str, int, float, bool)):
        return None
    out, i = [], 1
    while t[i] is not None:
        out.append(t[i])
        i += 1
    return out


def check_line(problems, where, text, limits):
    if not isinstance(text, str):
        problems.append("%s: not a text: %r" % (where, text))
        return
    for ch in FORBIDDEN:
        if ch in text:
            problems.append("%s: has a %r in it: %s" % (where, ch, text))
    if text != text.strip() or "  " in text:
        problems.append("%s: stray spaces: %r" % (where, text))
    if not (limits[0] <= len(text) <= limits[1]):
        problems.append("%s: %d characters (wants %d to %d): %s" % (where, len(text), limits[0], limits[1], text))


def words_in(text):
    return set(re.findall(r"[a-z']+", text.lower()))


def look_again(warnings, where, text):
    low = text.lower()
    have = words_in(text)
    for w in GAME_WORDS + HERO_WORDS:
        if (" " in w and w in low) or (" " not in w and w in have):
            warnings.append("%s: the word '%s': %s" % (where, w, text))


def check_file(path):
    problems, warnings, counts = [], [], {}
    lua = LuaRuntime(unpack_returned_tuples=True)
    got = lua.execute(STUB)
    try:
        lua.execute("dofile(%r)" % path.replace("\\", "/"))
    except Exception as err:                                   # noqa: BLE001 (any Lua error is the finding)
        return ["does not run: %s" % err], [], {}
    seen = {}

    def once(where, text):
        if isinstance(text, str):
            key = text.strip().lower()
            if key in seen:
                problems.append("%s: said already at %s: %s" % (where, seen[key], text))
            seen[key] = where

    for v in lua_list(got.voices) or []:
        race, data = v.race, v.data
        for part, names, limits in (("said", SAID, SAID_LEN), ("thought", THOUGHT, THOUGHT_LEN)):
            table = data[part]
            if table is None:
                problems.append("%s: no '%s'" % (race, part))
                continue
            for key in list(table.keys()):
                if key not in names:
                    problems.append("%s.%s: unknown occasion '%s'" % (race, part, key))
            for name in names:
                lines = lua_list(table[name])
                if not lines:
                    problems.append("%s.%s.%s: no lines" % (race, part, name))
                    continue
                counts["%s.%s" % (part, name)] = len(lines)
                for i, text in enumerate(lines, 1):
                    where = "%s.%s.%s[%d]" % (race, part, name, i)
                    check_line(problems, where, text, limits)
                    once(where, text)
                    if isinstance(text, str):
                        look_again(warnings, where, text)
                        if part == "said" and text[:1] in "“'":
                            problems.append("%s: no quote marks round a line said out loud: %s" % (where, text))
        places = data.places
        n_places = n_lines = 0
        if places is None:
            problems.append("%s: no 'places'" % race)
        else:
            for key in list(places.keys()):
                lines = lua_list(places[key])
                if isinstance(key, (int, float)):
                    if int(key) not in MAPS:
                        problems.append("%s.places[%s]: not a map number of the guide" % (race, key))
                elif not isinstance(key, str):
                    problems.append("%s.places: a key that is neither a map number nor a name: %r" % (race, key))
                if not lines or len(lines) < 2:
                    problems.append("%s.places[%s]: wants at least 2 lines" % (race, key))
                    continue
                n_places += 1
                n_lines += len(lines)
                for i, text in enumerate(lines, 1):
                    where = "%s.places[%s][%d]" % (race, key, i)
                    check_line(problems, where, text, PLACE_LEN)
                    once(where, text)
                    if isinstance(text, str):
                        look_again(warnings, where, text)
            missing = sorted(m for m in MAPS if places[m] is None)
            if missing:
                problems.append("%s.places: no lines for map %s" % (race, ", ".join(str(m) for m in missing)))
        counts["places"], counts["place lines"] = n_places, n_lines
        abroad = lua_list(data.abroad)
        if not abroad or len(abroad) < 10:
            problems.append("%s.abroad: wants at least 10 lines" % race)
        for i, text in enumerate(abroad or [], 1):
            where = "%s.abroad[%d]" % (race, i)
            check_line(problems, where, text, PLACE_LEN)
            once(where, text)
            if isinstance(text, str):
                look_again(warnings, where, text)
        counts["abroad"] = len(abroad or [])

    for s in lua_list(got.shelves) or []:
        tag, ids = s.tag, {}
        tales = lua_list(s.tales) or []
        counts["tales (%s)" % tag] = len(tales)
        shape = {}
        for n, tale in enumerate(tales, 1):
            tid = tale.id
            where = "%s tale %s" % (tag, tid if isinstance(tid, str) else "#%d" % n)
            if not (isinstance(tid, str) and re.fullmatch(r"[a-z0-9_]{2,24}", tid)):
                problems.append("%s: id wants 2 to 24 of a-z, 0-9, _" % where)
            elif tid in ids:
                problems.append("%s: the id is used twice" % where)
            ids[tid] = True
            check_line(problems, where + " title", tale.title, TITLE_LEN)
            once(where + " title", tale.title)
            passages = lua_list(tale) or []
            if not (2 <= len(passages) <= 5):
                problems.append("%s: %d passages (wants 2 to 5)" % (where, len(passages)))
            shape[len(passages)] = shape.get(len(passages), 0) + 1
            for i, text in enumerate(passages, 1):
                check_line(problems, "%s [%d]" % (where, i), text, PASSAGE_LEN)
                once("%s [%d]" % (where, i), text)
                if isinstance(text, str):
                    look_again(warnings, "%s [%d]" % (where, i), text)
            check_line(problems, where + " ask", tale.ask, ASK_LEN)
            if isinstance(tale.ask, str) and not tale.ask.endswith("?"):
                problems.append("%s: the ask does not end with a question mark: %s" % (where, tale.ask))
            once(where + " ask", tale.ask)
            at = tale.at
            if at is not None and not (isinstance(at, str) or int(at) in MAPS):
                problems.append("%s: at = %s is not a map number of the guide" % (where, at))
            for key in list(tale.keys()):
                if not isinstance(key, (int, float)) and key not in ("id", "title", "ask", "at"):
                    problems.append("%s: unknown field '%s'" % (where, key))
        counts["tales by passages (%s)" % tag] = dict(sorted(shape.items()))
        if tag in PLACE_SHELVES:                                 # every tale is about a zone, every zone has its tales
            per = {}
            for n, tale in enumerate(tales, 1):
                at = tale.at
                if not isinstance(at, (int, float)) or int(at) not in PLACE_SHELVES[tag]:
                    problems.append("%s tale %s: wants at = one of this shelf's map numbers" % (tag, tale.id or n))
                else:
                    per[int(at)] = per.get(int(at), 0) + 1
            for m in PLACE_SHELVES[tag]:
                if per.get(m, 0) < PLACE_TALES:
                    problems.append("%s: map %d has %d tales (wants %d at least)" % (tag, m, per.get(m, 0), PLACE_TALES))

    if not (lua_list(got.voices) or lua_list(got.shelves)):
        problems.append("registers nothing (no S.Voice and no S.Shelf)")
    return problems, warnings, counts


def main(argv):
    files = argv or sorted(glob.glob(os.path.join(FOLDER, "Voice_*.lua")) + glob.glob(os.path.join(FOLDER, "Tales_*.lua")))
    bad = 0
    for path in files:
        problems, warnings, counts = check_file(os.path.abspath(path))
        print("%s: %d problems, %d to look at again" % (os.path.basename(path), len(problems), len(warnings)))
        for k, v in counts.items():
            print("    %s: %s" % (k, v))
        for p in problems:
            print("  PROBLEM " + p)
        for w in warnings:
            print("  look again: " + w)
        bad += len(problems)
    return 1 if bad else 0


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.exit(main(sys.argv[1:]))

"""Checks the lines written for the player's character (docs/narrative/WRITING.md).

    python docs/narrative/check_voice.py                 every Voice_*.lua, Tales_*.lua, Chatter_*.lua, Class_*.lua
                                                         and Flyover_*.lua
    python docs/narrative/check_voice.py FILE [FILE...]  only these
    add --tells to list each line that reads as written by a machine (WRITING.md rule 12; counted, never a failure)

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
# overheard chatter: what other passengers say on a zeppelin, a boat or the tram (Chatter_*.lua)
CHAT_LEN, WHO_LEN = (15, 150), (4, 40)
CHAT_AT = ("zeppelin", "boat", "tram")
# the field guide's lore of the peoples you fight (ControllerCam_HUD_Guide/BestiaryLore.lua): a paragraph a part,
# six parts a kin (its people's and its own together)
LORE_FILE = os.path.join(ROOT, "ControllerCam_HUD_Guide", "BestiaryLore.lua")
LORE_LEN, LORE_PARTS = (250, 900), 6          # (a bestiary part: a real paragraph, four to eight sentences)
# class voices: the moments a class has (said and thought), besides the occasions every voice has
CLASS_OCC = ("trainer", "learned", "hard", "pet", "form", "totem", "seal")
CLASSES = ("WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID")
# thoughts of the zone below on a flight (Flyover_*.lua): by map number, four kinds, a line or { line, conditions }
FLY_KINDS = ("seen", "heard", "news", "memory")
FLY_LEN = (20, 175)
FLY_KEYS = ("side", "before", "after", "quest", "jobs", "been")
# a thought of the road or the air kept to the lands it describes: { line, lands = name or map number }; the
# names are S.LANDS in Stories.lua
STORIES_FILE = os.path.join(ROOT, "ControllerCam_HUD_Stories", "Stories.lua")
PEOPLES = ("Human", "Dwarf", "Gnome", "NightElf", "Orc", "Troll", "Tauren", "Scourge", "HighOrder", "Windshaper")
SIDES = {"Horde": ("Orc", "Troll", "Tauren", "Scourge", "Windshaper"),
         "Alliance": ("Human", "Dwarf", "Gnome", "NightElf", "HighOrder")}
FORBIDDEN = ('|', '%', '\\', '"', '\n', '\t')
# game words, and a hero's words: looked for as whole words, in lower case
GAME_WORDS = ("level", "levels", "quest", "quests", "xp", "experience points", "respawn", "npc", "mob", "mobs",
              "cooldown", "addon", "instance", "loot table")
HERO_WORDS = ("hero", "champion", "chosen one", "destiny", "legendary")

STUB = """
local got = { voices = {}, shelves = {}, chatter = {}, classes = {}, lore = {}, flyover = {} }
ControllerCamHUD = { ns = { Bestiary = {
    Lore = function(kind, key, t) got.lore[#got.lore + 1] = { kind = kind, key = key, data = t } end,
}, Stories = {
    Wants = function() return true end,
    Voice = function(race, t) got.voices[#got.voices + 1] = { race = race, data = t } end,
    Shelf = function(tag, t) got.shelves[#got.shelves + 1] = { tag = tag, tales = t } end,
    Chatter = function(tag, t) got.chatter[#got.chatter + 1] = { tag = tag, talks = t } end,
    WantsClass = function() return true end,
    ClassVoice = function(class, t) got.classes[#got.classes + 1] = { class = class, data = t } end,
    Flyover = function(tag, t) got.flyover[#got.flyover + 1] = { tag = tag, zones = t } end,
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


def land_names():
    src = open(STORIES_FILE, encoding="utf-8").read()
    block = re.search(r"\nS\.LANDS = \{\n(.*?)\n\}", src.replace("\r\n", "\n"), re.S)
    return set(re.findall(r"^    (\w+) = \{", block.group(1), re.M)) if block else set()


LANDS = land_names()


SKIES = ("rain", "snow", "dry")


def unwrap(problems, where, line, part):
    """A thought may be kept to some lands and to a sky: { line, lands = name or map number, sky = "rain" | "snow" |
    "dry" }. Its text (a plain line as is)."""
    if isinstance(line, str) or line is None or not hasattr(line, "keys"):
        return line
    if part != "thought":
        problems.append("%s: only thoughts are kept to lands or a sky; a line said out loud stays plain" % where)
    for k in list(line.keys()):
        if k not in (1, "lands", "sky"):
            problems.append("%s: unknown key '%s'" % (where, k))
    lands, sky = line["lands"], line["sky"]
    if lands is None and sky is None:
        problems.append("%s: a line in braces needs lands or sky" % where)
    if lands is not None and not ((isinstance(lands, str) and lands in LANDS) or
            (isinstance(lands, (int, float)) and not isinstance(lands, bool) and int(lands) in MAPS)):
        problems.append("%s: lands '%s' is not one of %s, nor a map number" % (where, lands, ", ".join(sorted(LANDS))))
    if sky is not None and sky not in SKIES:
        problems.append("%s: sky '%s' is not one of %s" % (where, sky, ", ".join(SKIES)))
    return line[1]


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


# What makes a line read as written by a machine (WRITING.md rule 12). Counted for each file, never a failure:
# a few are fine, a habit is not. --tells lists the lines.
TELLS = {
    "hedge": re.compile(r"\b(they say|the story goes|so the story goes|as it is told|as the story goes|the tale goes|"
                        r"by all accounts|so they say|people say|the old ones say|or so it is told|so it is said)\b", re.I),
    "colon reveal": re.compile(r"[a-z]: [a-z]"),
    "not X but Y": re.compile(r"\bnot (just |only |merely )?[^.,;]{1,40}(, but| but rather|\. (It|That|This) (is|was))\b"),
    "stock phrase": re.compile(r"\b(what would it take|what is owed|the old ones say|there is a tale of|nobody agrees|"
                               r"nobody knows why|which is the point|that is the point|for as long as anyone|"
                               r"if anyone (asked|asks))\b", re.I),
}
ASK_YOU = re.compile(r"\b(you|your)\b", re.I)


def tells_in(text):
    return [name for name, rx in TELLS.items() if isinstance(text, str) and rx.search(text)]


def check_file(path):
    problems, warnings, counts = [], [], {}
    tells, flagged = {name: 0 for name in TELLS}, []
    lines_seen, asks_you, asks = [0], [0], [0]

    def tell(where, text, ask=False):
        if not isinstance(text, str):
            return
        if ask:
            asks[0] += 1
            if ASK_YOU.search(text):
                asks_you[0] += 1
            return
        lines_seen[0] += 1
        for name in tells_in(text):
            tells[name] += 1
            flagged.append("%s (%s): %s" % (where, name, text))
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
                    text = unwrap(problems, where, text, part)
                    check_line(problems, where, text, limits)
                    once(where, text)
                    tell(where, text)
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
                    text = unwrap(problems, where, text, "thought")   # (a place's thought may wait for its sky)
                    check_line(problems, where, text, PLACE_LEN)
                    once(where, text)
                    tell(where, text)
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
            tell(where, text)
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
                tell("%s [%d]" % (where, i), text)
                if isinstance(text, str):
                    look_again(warnings, "%s [%d]" % (where, i), text)
            if tale.ask is not None:                            # (optional: a question now and then)
                check_line(problems, where + " ask", tale.ask, ASK_LEN)
            if isinstance(tale.ask, str) and not tale.ask.endswith("?"):
                problems.append("%s: the ask does not end with a question mark: %s" % (where, tale.ask))
            once(where + " ask", tale.ask)
            tell(where + " ask", tale.ask, ask=True)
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

    for c in lua_list(got.chatter) or []:
        tag, ids = c.tag, {}
        talks = lua_list(c.talks) or []
        if tag not in SIDES:
            problems.append("chatter for '%s': wants Horde or Alliance" % tag)
        counts["exchanges (%s)" % tag] = len(talks)
        for n, talk in enumerate(talks, 1):
            tid = talk.id
            where = "%s chatter %s" % (tag, tid if isinstance(tid, str) else "#%d" % n)
            if not (isinstance(tid, str) and re.fullmatch(r"[a-z0-9_]{2,24}", tid)):
                problems.append("%s: id wants 2 to 24 of a-z, 0-9, _" % where)
            elif tid in ids:
                problems.append("%s: the id is used twice" % where)
            ids[tid] = True
            lines = lua_list(talk) or []
            if not (2 <= len(lines) <= 4):
                problems.append("%s: %d lines (wants 2 to 4)" % (where, len(lines)))
            for i, text in enumerate(lines, 1):
                check_line(problems, "%s [%d]" % (where, i), text, CHAT_LEN)
                once("%s [%d]" % (where, i), text)
                tell("%s [%d]" % (where, i), text)
                if isinstance(text, str):
                    look_again(warnings, "%s [%d]" % (where, i), text)
            who = lua_list(talk.who)
            if talk.who is not None:
                if not who or not (1 <= len(who) <= 3):
                    problems.append("%s: who wants 1 to 3 names of who speaks" % where)
                for i, w in enumerate(who or [], 1):
                    check_line(problems, "%s who[%d]" % (where, i), w, WHO_LEN)
            if talk.race is not None and talk.race not in SIDES.get(tag, ()):
                problems.append("%s: race '%s' is not one of this side's peoples" % (where, talk.race))
            if talk.at is not None and talk.at not in CHAT_AT:
                problems.append("%s: at = '%s' wants one of %s" % (where, talk.at, ", ".join(CHAT_AT)))
            for key in list(talk.keys()):
                if not isinstance(key, (int, float)) and key not in ("id", "who", "race", "at"):
                    problems.append("%s: unknown field '%s'" % (where, key))

    for c in lua_list(got.classes) or []:
        cls, data = c["class"], c.data
        if cls not in CLASSES:
            problems.append("class voice for '%s': not one of %s" % (cls, ", ".join(CLASSES)))

        def pools(where, d):
            for part, names, limits in (("said", SAID + CLASS_OCC, SAID_LEN), ("thought", THOUGHT + CLASS_OCC, THOUGHT_LEN)):
                table = d[part]
                if table is None:
                    continue
                for key in list(table.keys()):
                    if key not in names:
                        problems.append("%s.%s: unknown occasion '%s'" % (where, part, key))
                        continue
                    lines = lua_list(table[key]) or []
                    counts["%s.%s.%s" % (where, part, key)] = len(lines)
                    for i, text in enumerate(lines, 1):
                        w = "%s.%s.%s[%d]" % (where, part, key, i)
                        text = unwrap(problems, w, text, part)
                        check_line(problems, w, text, limits)
                        once(w, text)
                        tell(w, text)
                        if isinstance(text, str):
                            look_again(warnings, w, text)
                            if part == "said" and text[:1] in "\u201c'":
                                problems.append("%s: no quote marks round a line said out loud: %s" % (w, text))
            for key in list(d.keys()):
                if key not in ("said", "thought", "races"):
                    problems.append("%s: unknown part '%s'" % (where, key))

        pools(str(cls), data)
        races = data.races
        for race in (list(races.keys()) if races is not None else []):
            if race not in PEOPLES:
                problems.append("%s.races: '%s' is not one of the playable peoples" % (cls, race))
                continue
            pools("%s.%s" % (cls, race), races[race])

    # the field guide's lore: B.Lore("race" or "kin", key, { paragraphs..., race = , parent = , ask = { [n] = } })
    lore = lua_list(got.lore) or []
    kinds = {"race": {}, "kin": {}}
    for entry in lore:
        kind, key, data = entry.kind, entry.key, entry.data
        where = "lore %s %s" % (kind, key)
        if kind not in kinds:
            problems.append("%s: the kind wants race or kin" % where)
            continue
        if not (isinstance(key, str) and re.fullmatch(r"[a-z']{3,24}", key)):
            problems.append("%s: the key wants the kin's word in lower case" % where)
        elif key in kinds[kind]:
            problems.append("%s: written twice" % where)
        parts = lua_list(data) or []
        kinds[kind][key] = (len(parts), data)
        if not 1 <= len(parts) <= LORE_PARTS:
            problems.append("%s: %d parts (wants 1 to %d)" % (where, len(parts), LORE_PARTS))
        for i, text in enumerate(parts, 1):
            check_line(problems, "%s [%d]" % (where, i), text, LORE_LEN)
            once("%s [%d]" % (where, i), text)
            tell("%s [%d]" % (where, i), text)
            if isinstance(text, str):
                look_again(warnings, "%s [%d]" % (where, i), text)
        asked = data.ask
        for n in (list(asked.keys()) if asked is not None else []):
            if not (isinstance(n, int) and 1 <= n <= len(parts)):
                problems.append("%s: an ask for part %s, which it does not have" % (where, n))
            check_line(problems, "%s ask %s" % (where, n), asked[n], ASK_LEN)
            if isinstance(asked[n], str) and not asked[n].endswith("?"):
                problems.append("%s ask %s: does not end with a question mark" % (where, n))
            once("%s ask %s" % (where, n), asked[n])
            tell("%s ask %s" % (where, n), asked[n], ask=True)
        for k in list(data.keys()):
            if not isinstance(k, (int, float)) and k not in ("race", "parent", "ask"):
                problems.append("%s: unknown field '%s'" % (where, k))
    for key, (n, data) in kinds["kin"].items():                 # every kin comes to its six parts with its people's
        race, parent, total, seen_ = data.race, data.parent, n, set()
        while isinstance(parent, str) and parent not in seen_:
            seen_.add(parent)
            if parent not in kinds["kin"]:
                problems.append("lore kin %s: its parent '%s' is not written" % (key, parent))
                break
            total += kinds["kin"][parent][0]
            race = race or kinds["kin"][parent][1].race
            parent = kinds["kin"][parent][1].parent
        if race is not None and race not in kinds["race"]:
            problems.append("lore kin %s: its people '%s' is not written" % (key, race))
        elif race is not None:
            total += kinds["race"][race][0]
        if total < LORE_PARTS:
            warnings.append("lore kin %s: %d parts in all (six milestones want %d)" % (key, total, LORE_PARTS))
    if lore:
        counts["lore (peoples, kins)"] = "%d, %d" % (len(kinds["race"]), len(kinds["kin"]))

    # thoughts of the zone below: S.Flyover(tag, { [map] = { seen =, heard =, news =, memory = } })
    flyover = lua_list(got.flyover) or []
    fly_zones, fly_lines = 0, 0
    for entry in flyover:
        zones = entry.zones
        for m in (list(zones.keys()) if zones is not None else []):
            where = "flyover %s" % m
            fly_zones += 1
            if m not in MAPS:
                problems.append("%s: not a zone's map number" % where)
            z = zones[m]
            plain_seen = 0
            for kind in list(z.keys()):
                if kind not in FLY_KINDS:
                    problems.append("%s: unknown kind '%s'" % (where, kind))
                    continue
                for i, line in enumerate(lua_list(z[kind]) or [], 1):
                    w = "%s %s [%d]" % (where, kind, i)
                    fly_lines += 1
                    text = line if isinstance(line, str) else line[1]
                    check_line(problems, w, text, FLY_LEN)
                    once(w, text)
                    tell(w, text)
                    if isinstance(text, str):
                        look_again(warnings, w, text)
                    if isinstance(line, str):
                        if kind == "memory":
                            problems.append("%s: a memory wants quest, jobs or been (only of what you did)" % w)
                        if kind == "seen":
                            plain_seen += 1
                        continue
                    for k in list(line.keys()):
                        if k != 1 and k not in FLY_KEYS:
                            problems.append("%s: unknown field '%s'" % (w, k))
                    if line.side is not None and line.side not in SIDES:
                        problems.append("%s: side wants Alliance or Horde" % w)
                    if line.jobs is not None and not (isinstance(line.jobs, int) and 1 <= line.jobs <= 30):
                        problems.append("%s: jobs wants a number" % w)
                    for k in ("before", "after", "quest"):
                        v = line[k]
                        if v is not None and not (isinstance(v, str) and 3 <= len(v) <= 60):
                            problems.append("%s: %s wants a quest's title" % (w, k))
                    if kind == "memory" and not (line.quest or line.jobs or line.been):
                        problems.append("%s: a memory wants quest, jobs or been (only of what you did)" % w)
            if not plain_seen:
                problems.append("%s: no seen line for everyone" % where)
    if flyover:
        counts["flyover (zones, lines)"] = "%d, %d" % (fly_zones, fly_lines)

    if not (lua_list(got.voices) or lua_list(got.shelves) or lua_list(got.chatter) or lua_list(got.classes) or lore
            or flyover):
        problems.append("registers nothing (no S.Voice, S.Shelf, S.Chatter, S.ClassVoice, S.Flyover or B.Lore)")
    if lines_seen[0]:
        summary = ", ".join("%s %d" % (k, v) for k, v in tells.items())
        if asks[0]:
            summary += ", questions to 'you' %d of %d" % (asks_you[0], asks[0])
        counts["machine tells (WRITING.md 12) in %d lines" % lines_seen[0]] = summary
    counts["_flagged"] = flagged
    return problems, warnings, counts


def main(argv):
    listing = "--tells" in argv
    argv = [a for a in argv if a != "--tells"]
    files = argv or sorted(glob.glob(os.path.join(FOLDER, "Voice_*.lua")) + glob.glob(os.path.join(FOLDER, "Tales_*.lua"))
                           + glob.glob(os.path.join(FOLDER, "Chatter_*.lua"))
                           + glob.glob(os.path.join(FOLDER, "Class_*.lua"))
                           + glob.glob(os.path.join(FOLDER, "Flyover_*.lua"))
                           + glob.glob(LORE_FILE))
    bad = 0
    for path in files:
        problems, warnings, counts = check_file(os.path.abspath(path))
        print("%s: %d problems, %d to look at again" % (os.path.basename(path), len(problems), len(warnings)))
        flagged = counts.pop("_flagged", [])
        for k, v in counts.items():
            print("    %s: %s" % (k, v))
        if listing:
            for f in flagged:
                print("  tell: " + f)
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

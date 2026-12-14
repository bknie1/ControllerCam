"""Tinderbox's match grid: every deck in DECKS against every other, both played as the Target Dummy plays
(DuelBot.lua: Bot.Simulate), many matches each way, so a deck or a card that wins too much (or never) shows.

    python tinderbox_grid.py              # 20 matches a pairing, the report to docs/tinderbox/grid.md
    python tinderbox_grid.py 50           # more matches a pairing (slower, steadier numbers)
    python tinderbox_grid.py 8 --try      # overall results only, docs/tinderbox/grid.md left alone (for tuning)
    python tinderbox_grid.py 8 --try --first-less 0  # the same with D.FIRST_LESS set (0: the first player's full energy)

Each deck's row plays in its own process, so the grid takes about as long as its longest row.

The dummy is a plain player: it plays the card that leaves it best off once its turn is over. The grid tells how
the decks do when played that way, not how a clever player would do with them. Read a big gap (70% and more) as
worth a look, a small one as noise. No draft: each deck is its core alone.
"""
import os
import sys
import time
from collections import defaultdict
from multiprocessing import Pool

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from test_controllercam_hud import Env  # noqa: E402  (the test harness: the addon in a mock game)

S, G = "strike", "guard"
# The decks: a name, a class, a core of ten (attack / block / ability in the name where it is a build)
DECKS = [
    ("Warrior", "WARRIOR", None),
    ("Hunter", "HUNTER", None),
    ("Rogue", "ROGUE", None),
    ("Priest", "PRIEST", None),
    ("Shaman", "SHAMAN", None),
    ("Mage", "MAGE", None),
    ("Warlock", "WARLOCK", None),
    ("Druid", "DRUID", None),
    ("Paladin (start)", "PALADIN", None),
    ("Paladin Judgement 5/3/2", "PALADIN",
     [S, S, S, "seal", "judgement", "judgement", G, G, "holyshield", "sealcommand"]),
    ("Paladin wall 2/5/3", "PALADIN",
     [S, "judgement", G, G, "holyshield", "divineshield", "sacrifice", "devotion", "seal", "flash"]),
    ("Paladin holy 4/4/2", "PALADIN",
     [S, "holyshock", "holyshock", "exorcism", G, G, "divineprot", "salvation", "sanctity", "seallight"]),
    ("Paladin crusader 5/4/1", "PALADIN",
     [S, S, S, "hoj", "hoj", G, G, G, "protection", "crusader"]),
    ("Hunter traps 4/4/2", "HUNTER",
     [S, "arcaneshot", "arcaneshot", "raptorstrike", G, G, "freezingtrap", "explosivetrap", "pet", "aspecthawk"]),
    ("Druid cat 5/3/2", "DRUID",
     ["catform", "prowl", "ravage", "claw", "claw", "claw", "ferociousbite", G, G, "barkskin"]),
    ("Mage fire 5/3/2", "MAGE",
     ["fireblast", "fireblast", "scorch", "scorch", "fireball", G, "frostnova", "fireward", "presence", "pyroblast"]),
    ("Rogue combo 5/3/2", "ROGUE",
     ["sinister", "sinister", "sinister", "eviscerate", "eviscerate", G, G, "evasion", "sliceanddice", "instantpoison"]),
    ("Rogue stealth 5/3/2", "ROGUE",
     ["stealth", "stealth", "ambush", "ambush", "cheapshot", "sinister", "eviscerate", G, G, "evasion"]),
    ("Shaman totems 3/3/4", "SHAMAN",
     ["searing", "healingstream", "stoneskin", "sentry", "bolt", "bolt", "chainlightning", "chainlightning", G,
      "totemicrecall"]),
    ("Shaman shocks 5/3/2", "SHAMAN",
     ["earthshock", "flameshock", "frostshock", "bolt", "bolt", "stormstrike", G, G, "searing", "rockbiter"]),
    ("Priest shadow 4/4/2", "PRIEST",
     ["shadowform", "mindblast", "mindblast", "swpain", "mindflay", G, G, "shield", "fade", "innerfocus"]),
    # with a mercenary band (six of its cards: half the deck, the common cards' most; the rest the class's)
    ("Warrior + gnolls", "WARRIOR",
     [S, S, G, G, G, "execute", "runt", "runt", "gnollbrute", "gnollbrute", "rally", "packleader"]),
    ("Rogue + kobolds", "ROGUE",
     [S, S, S, G, G, "backstab", "tunneler", "miner", "geomancer", "geomancer", "candletrade", "candle"]),
    ("Priest + troggs", "PRIEST",
     [S, S, S, G, G, "shield", "splinter", "troggdigger", "troggdigger", "throwrock", "troggbrute", "earthcaller"]),
    # with goods (docs/tinderbox/items.md): five of them, half the deck
    ("Mage + goods", "MAGE",
     [S, G, G, "fireball", "frostnova", "gnollpaw", "jujupower", "worgheart", "marbles", "largecandle"]),
]


def load():
    """The addon in a mock game and the decks as Lua tables: (env, D, Bot, decks)."""
    e = Env(modules=["ControllerCam_HUD_Cards"])
    D, Bot, lua = e.ns.Duel, e.ns.Duel.Bot, e.lua
    for key in ("FIRST_LESS", "FIRST_DRAW", "SECOND_MORE", "SECOND_DRAW"):
        if os.environ.get("TINDERBOX_" + key):
            D[key] = int(os.environ["TINDERBOX_" + key])
    decks = []
    for name, cls, core in DECKS:
        core = core or list(D.StartCore(cls).values())
        clean = list(D.CleanCore(cls, lua.table_from(core)).values())
        assert sorted(clean) == sorted(core), (name, clean)
        decks.append((name, lua.table(**{"class": cls, "core": lua.table_from(core)}), core))
    return e, D, Bot, decks


def row(job):
    """Deck i against every deck from i on, n matches each: a list of (i, j, winner, first, turns, used)."""
    i, n = job
    e, D, Bot, decks = load()
    out = []
    for j in range(i, len(decks)):
        for k in range(n):
            seed = "%d.%d.%d" % (i, j, k)
            r = Bot.Simulate(decks[i][1], decks[j][1], seed)
            assert r.ok, (decks[i][0], decks[j][0], seed)
            used = {seat: dict(r.used[seat].items()) for seat in (1, 2)}
            out.append((i, j, r.winner, r.first, r.turns, used))
    errors = e.errors()
    assert not errors, errors
    return out


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    trying = "--try" in sys.argv
    if "--first-less" in sys.argv:
        os.environ["TINDERBOX_FIRST_LESS"] = sys.argv[sys.argv.index("--first-less") + 1]
        args.remove(os.environ["TINDERBOX_FIRST_LESS"])
    n = int(args[0]) if args else 20
    e, D, Bot, decks = load()

    wins = defaultdict(int)          # (i, j): matches deck i won against deck j
    played = defaultdict(int)
    turns = []
    first_won = [0, 0]
    used = defaultdict(lambda: [0, 0])   # card: [times played in a won match, in a lost one]
    started = time.time()
    with Pool(min(len(decks), os.cpu_count() or 1)) as pool:
        results = [r for rows in pool.map(row, [(i, n) for i in range(len(decks))]) for r in rows]
    for i, j, w, first, length, seats in results:
        turns.append(length)
        if w in (1, 2):
            first_won[0 if w == first else 1] += 1
        for seat in (1, 2):
            for key, times in seats[seat].items():
                used[key][0 if w == seat else 1] += times
        played[(i, j)] += 1
        played[(j, i)] += 1 if i != j else 0
        if w == 1:
            wins[(i, j)] += 1
        elif w == 2:
            wins[(j, i)] += 1
        else:
            wins[(i, j)] += 0.5
            wins[(j, i)] += 0.5
    took = time.time() - started

    names = [d[0] for d in decks]
    lines = ["# Tinderbox match grid", "",
             "Made by `tests/tinderbox_grid.py`: %d matches a pairing, both decks played as the Target Dummy "
             "plays. Each cell: how often the row's deck beat the column's. No draft." % n, "",
             "| | " + " | ".join("%d" % (c + 1) for c in range(len(names))) + " | overall |",
             "|---|" + "---|" * (len(names) + 1)]
    overall = []
    for i, name in enumerate(names):
        cells, w_all, p_all = [], 0, 0
        for j in range(len(names)):
            p = played[(i, j)] if i != j else n
            w = wins[(i, j)] if i != j else n / 2
            cells.append("%d%%" % round(100 * w / p) if p else "")
            if i != j:
                w_all += w
                p_all += p
        overall.append((w_all / p_all if p_all else 0, name))
        lines.append("| %d %s | %s | **%d%%** |" % (i + 1, name, " | ".join(cells), round(100 * w_all / max(1, p_all))))
    lines += ["", "## Overall, best first", ""]
    for share, name in sorted(overall, reverse=True):
        flag = "  (worth a look)" if share >= 0.65 or share <= 0.35 else ""
        lines.append("- %s: %d%%%s" % (name, round(100 * share), flag))
    total = sum(first_won)
    lines += ["", "## The match", "",
              "- turns a match: %.1f on average (%d at the shortest, %d at the longest)" % (
                  sum(turns) / len(turns), min(turns), max(turns)),
              "- the player who goes first won %d%% of the decided matches" % round(100 * first_won[0] / max(1, total)),
              "", "## Cards: how often a card played was in the winner's hand", "",
              "| card | played | won with |", "|---|---|---|"]
    for key, (w, l) in sorted(used.items(), key=lambda kv: -(kv[1][0] + kv[1][1])):
        lines.append("| %s | %d | %d%% |" % (D.Name(key), w + l, round(100 * w / max(1, w + l))))
    lines += ["", "(%d matches in %.0f s)" % (len(turns), took)]
    out = "\n".join(lines) + "\n"
    if trying:
        print("\n".join(lines[lines.index("## Overall, best first"):lines.index("## Cards: how often a card played "
                                                                            "was in the winner's hand")]))
        print("(%d matches in %.0f s)" % (len(turns), took))
        return
    path = os.path.join(HERE, "..", "docs", "tinderbox", "grid.md")
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(out)
    print(out)
    errors = e.errors()
    if errors:
        print("Lua errors:", errors)


if __name__ == "__main__":
    main()

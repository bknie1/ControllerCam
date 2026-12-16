"""The translation pass before a release: every HUD text added since the last release must be translated.

    python docs/locales/untranslated.py            new texts since the newest release tag
    python docs/locales/untranslated.py v1.6.19    new texts since that tag
    python docs/locales/untranslated.py --all      every text, old ones too

gen_hud_locales.py --check already finds missing, empty and mismatched lines. This finds the line that was
copied over in English and never translated. Names and words a language really does use as they are (Gnomeregan,
Boss, Chat) are listed in KEEP below; anything else it prints should be translated, or added to KEEP on purpose.
Exits 1 when something is left, so it can stop a release.
"""
import os
import re
import subprocess
import sys

HUD = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hud")
LOCALES = ["deDE", "esES", "frFR", "itIT", "koKR", "ptBR", "ruRU", "zhCN", "zhTW"]

# Kept in English everywhere: places, people, coins, genre names, HUD, "min" and the Exchange's "Put" (the market's own word).
KEEP_ALL = {
    "ARPG", "Skyborne", "Mrglcoin", "Soulslike", "Crossbar", "Atal'Byzal", "Gnomeregan", "Uldaman",
    "Zul'Farrak", "Maraudon", "HUD", "%d min", "Put: %s", "Scholomance", "Stratholme", "Zan'jiri", "Merrow Vane", "Aldous Penhallow", "Naxxramas",
    "Tinderbox",           # (the card game's name, kept as a name)
    "Draft",               # (the card game's draft: the word those languages use for it)
    "MyPlace: %s", "MyPlace",
}
# Kept by one language: words it really does use as they are (checked when they were first left).
KEEP = {
    "deDE": {"Wild", "Blackjack", "Blackjack!", "Bank", "Quest", "Quest: %s", "Ring", "Auto", "Tooltips", "Buffs", "Chat", "Minimal", "Shooter",
             "Modern", "Presets", "Monitor", "Vibration", "Controller", "Gold", "Offline", "Elite", "Boss",
             "Dungeon", "Arena", "Fauna", "Flora", "Details", "West", "Dungeons", "Quests", "Quest %d", "Horde",
             "Normal", "Minimal mini", "Okay", "Pause", "Poker", "Pot %d", "Block %d", "Boss %d: %s",
             "Aura", "Frost", "Combo %d"},
    "esES": {"Social", "Blackjack", "gnolls", "troggs", "error:", "Total", "Auto", "Chat", "Shooter", "Monitor", "General", "Arena", "Fauna", "Flora",
             "tauren", "goblin", "Normal", "Honor", "Infernal",
             "Aura", "Combo %d"},
    "frFR": {"Social", "Blackjack", "ogres", "furbolgs", "kobolds", "gnolls", "troggs", "Total", "mana", "Chevron", "Auto", "Chat", "Action", "Minimal", "Raid", "Modules", "Vibration",
             "Artisan", "Expert", "Rare", "Boss", "Page", "Portrait", "tauren", "troll", "gnome", "murloc", "orc", "Horde",
             "Alliance", "diversification", "Patient", "Pages", "Minimal mini", "Pause", "Poker", "Pot %d", "Infernal", "murlocs",
             "Aspect", "Aura", "Poison", "Ignore %d", "Combo %d", "poisons +%d", "+%d combo", "poison -%d",
             "Options", "Options > AddOns > ControllerCam > HUD", "totems +%d"},
    "itIT": {"Social", "Blackjack", "Blackjack!", "Focus", "mana", "Auto", "Chat", "preset: %s", "Monitor", "Controller", "Round %d", "Offline", "Boss",
             "Arena", "Fauna", "Flora", "tauren", "troll", "goblin", "murloc", "Check", "Poker", "Imp", "Boss %d: %s",
             "Aura", "Combo %d", "+%d combo", "totem: +%d"},
    "ptBR": {"furbolgs", "Social", "Blackjack", "kobolds", "gnolls", "troggs", "Blackjack!", "1 item", "Total", "mana", "Auto", "Buffs", "Chat", "Monitor", "Offline", "Elite", "Arena", "Fauna",
             "Flora", "tauren", "troll", "goblin", "murloc", "orc", "Usual", "Farm", "Normal", "Royal flush", "Infernal", "murlocs", "Item %d",
             "Aura", "Combo %d", "totem: +%d", "trolls", "worgs"},
}


def lines(loc):
    return open(os.path.join(HUD, loc + ".txt"), encoding="utf-8").read().split("\n")


def git(*args):
    return subprocess.run(["git"] + list(args), cwd=HUD, capture_output=True, text=True, encoding="utf-8").stdout


def released(tag):
    """The English texts the HUD had at that release."""
    return set(git("show", "%s:docs/locales/hud/enUS.txt" % tag).split("\n"))


def main(args):
    english = lines("enUS")
    if "--all" in args:
        new, since = set(english), "the start"
    else:
        tag = args[0] if args else git("describe", "--tags", "--abbrev=0", "--match", "v*").strip()
        new, since = set(english) - released(tag), tag
    print("new texts since %s: %d" % (since, len([e for e in new if e.strip()])))
    left = 0
    for loc in LOCALES:
        keep = KEEP_ALL | KEEP.get(loc, set())
        for i, (en, tr) in enumerate(zip(english, lines(loc)), 1):
            if en in new and en.strip() and tr == en and en not in keep and re.search(r"[A-Za-z]{3,}", en):
                print("%s line %d: still English: %s" % (loc, i, en))
                left += 1
    print("left in English: %d" % left)
    return 1 if left else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

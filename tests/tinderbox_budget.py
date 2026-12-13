"""Tinderbox's card budget: what each card gives, in points, against what its energy buys.

    python tinderbox_budget.py            # the table to docs/tinderbox/budget.md

Every energy buys BUDGET.each points and a card itself is worth BUDGET.card (it takes a place in your hand), so
a card of cost c may give BUDGET.card + c * BUDGET.each: a free card still gives a little (2), and each energy about
3.5 more. Strike (5 attack for 1) and Guard (4 block for 1) set the scale. Each effect has a price (PRICE): an attack point is 1, a block point a little less (it can go unused), a
card drawn or an energy is worth a few. A Lasting card's effect counts for the turns it is likely to work
(LASTING_TURNS, or its own duration). A card that needs something first (a Seal, a pet, Stealth, combo points)
pays for that with a smaller budget (NEEDS).

The budget is the first look; the match grid (tinderbox_grid.py) is the judge: a card can be on budget and still
win too much, when its effects work together. Read "over" and "under" as worth a look, not as wrong.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from test_controllercam_hud import Env  # noqa: E402

BUDGET = {"card": 2.0, "each": 3.5}
LASTING_TURNS = 4
POINTS = 3                       # combo points a finisher is likely to spend
OVER, UNDER = 1.3, 0.75          # value / budget beyond these: worth a look

# The price of one point of each effect (keys as in DuelCards.lua)
PRICE = {
    "attack": 1.0, "block": 0.9, "mend": 0.8, "draw": 2.5, "daze": 2.5, "chill": 0.6, "evade": 3.0,
    "dodge": 2.5, "counter": 2.5, "immune": 8.0, "saves": 6.0, "spikes": 1.0, "fury": 0.9, "surge": 2.5,
    "energy": 3.0, "hurt": -0.8, "cp": 1.5, "stealth": 1.5, "sure": 1.5, "mark": 2.0, "rapid": 3.0,
    "focus": 3.5, "redeem": 3.0, "raise": 2.0, "cleanse": 1.5, "free": 1.5, "strip": 3.0, "steal": 6.0,
    "dullTurn": 1.0, "pierceTurn": 0.8, "petUp": 2.0, "both": 3.0, "hold": 2.0, "tax": 2.5,
}
# Lasting effects: their price for one turn in play
PER_TURN = {
    "heal": 0.8, "ward": 0.9, "each": 1.0, "sharpen": 1.5, "harden": 1.0, "thorns": 1.2, "dull": 1.2,
    "evadeEach": 2.5, "mana": 3.0, "cheap": 1.0, "magicUp": 1.0, "shadowUp": 1.0, "holyUp": 1.0, "chillOn": 0.8,
    "firstDraw": 2.5, "lightMend": 1.0, "coat": 1.2, "poisonUp": 1.0, "flurry": 1.5, "cpUp": 1.5, "finUp": 0.8,
    "finKeep": 1.0, "finEnergy": 1.0, "stealthUp": 0.8, "attackBlock": 1.5, "petSharpen": 1.0, "echo": 0.8,
    "kinSharpen": 1.0, "holyTax": -1.0, "income": 1.0, "findsEach": 1.5, "kinHarden": 0.8,
}
NEEDS = {"needsStealth": 1.5, "finisher": 1.0, "opener": 1.0, "command": 1.5}   # budget taken off
# Coin (docs/tinderbox/mercenaries.md): 1 coin is 1 point, as 3 coin buy 1 energy. Coin a card pays is budget
# added (it costs that much more); income counts for the Lasting turns, as other Lasting effects do
COIN = {"gain": 1.0, "die": (-1 + 2 + 3) / 3.0, "plunder": 1.5, "ruin": 0.5, "buy": 4.0, "boom": 2.0, "crash": 1.5,
        "held": 5}                    # (held: the coin a Pay Day is likely to spend)
# Bands: a find is worth a little more than a coin (it turns into 2 coin or a card). Kin counts the band's cards
# likely played before it: this turn (KIN_TURN) or this match (KIN_MATCH); Throw Rock the block likely held
FIND = 1.5
KIN_TURN, KIN_MATCH, HELD_BLOCK = 1.0, 3.0, 5.0
SPECIAL = ("seal", "judge", "trap", "formUp", "school", "reckon", "roll", "pack", "kin", "finish", "bane")


def value(c):
    """A card's points, or None when it is too special for the price list (Seals, Judgement, traps...)."""
    g = lambda k: c[k] if c[k] is not None else 0
    if c["rollTable"]:                            # (a die picks its effect: the faces' average)
        return sum(value(face) for face in c["rollTable"].values()) / 6.0
    if any(c[k] for k in ("seal", "judge", "trap", "reckon", "roll")):
        return None
    attack = g("attack")
    if c["command"] is not None:                  # (the pet's swing now: about 3, doubled by Bestial Wrath)
        attack += 3 * (c["commandX"] or 1) + c["command"]
    if c["perPoint"]:
        attack += c["perPoint"] * POINTS
    swings = g("multi") or 1
    v = attack * swings * PRICE["attack"]
    if c["pierce"]:
        v += min(c["pierce"], 4) * 0.5 * swings
    if c["burn"]:
        v += attack * 0.4
    if c["leech"]:
        v += attack * 0.6
    if c["sting"]:
        v += c["sting"] * (c["stingTurns"] or 3) * 0.6
    if c["venom"] or c["pointVenom"]:
        v += (g("venom") + g("pointVenom") * POINTS) * (c["turns"] or 1) * 0.9
    if c["pointChill"]:
        v += min(8, c["pointChill"] * POINTS) * PRICE["chill"]
    if c["pointPierce"]:
        v += c["pointPierce"] * POINTS * 0.5
    for key, price in PRICE.items():
        if key in ("attack",):
            continue
        x = c[key]
        if x is True:
            v += price
        elif isinstance(x, (int, float)):
            v += min(x, 8) * price if key == "chill" else x * price
    if c["gain"] and c["gain"]["coin"]:
        v += c["gain"]["coin"] * COIN["gain"]
    if c["gain"] and c["gain"]["finds"]:
        v += c["gain"]["finds"] * FIND
    v += (c["kinFind"] or 0) * KIN_TURN * FIND + (c["kin"] or 0) * KIN_TURN + (c["kinBlock"] or 0) * KIN_TURN * 0.9
    v += (c["kinMatch"] or 0) * KIN_MATCH + (c["kinMatchBlock"] or 0) * KIN_MATCH * 0.9
    v += (c["orders"] or 0) * KIN_TURN * 2          # (on the attacks still to come this turn: about two)
    if c["hurl"]:
        v += HELD_BLOCK * 0.8
    if c["findRoll"]:
        v += 1.5
    if c["pack"] and c["tribe"] is None and c["cost"] <= 1:   # (a borrowed skill's "after an attack card": likely)
        v += c["pack"] * 0.6
    if c["coinDie"]:
        v += COIN["die"]
    if c["plunder"]:
        v += c["plunder"] * COIN["plunder"]
    if c["ruin"]:
        v += c["ruin"] * COIN["ruin"]
    if c["buy"]:
        v += COIN["buy"]
    if c["market"] is not None:
        v += COIN["crash"] if c["market"] == 0 else COIN["boom"]
    if c["hireAll"]:
        v += COIN["held"] / c["hireAll"] * COIN["buy"]
    if c["banner"]:
        turns = c["lasts"] or LASTING_TURNS
        if c["pointLasts"]:
            turns = 1 + POINTS
        for key, price in PER_TURN.items():
            x = c[key]
            if isinstance(x, (int, float)) and not isinstance(x, bool):
                v += x * price * turns
        if c["pet"]:
            v += 2.0 * turns          # (it swings each turn; Beast Mastery cards build on it)
    if c["exhaust"]:
        v *= 1.0                      # (once a match: its power is the point, so no discount)
    return v


def budget(c):
    b = BUDGET["card"] + c["cost"] * BUDGET["each"]
    if c["pay"] and c["pay"]["coin"]:
        b += c["pay"]["coin"] * COIN["gain"]
    if c["pay"] and c["pay"]["finds"]:
        b += c["pay"]["finds"] * FIND
    for key, less in NEEDS.items():
        if c[key]:
            b -= less
    return max(0.5, b)


def main():
    e = Env(modules=["ControllerCam_HUD_Cards"])
    D = e.ns.Duel
    lines = ["# Tinderbox card budget", "",
             "Made by `tests/tinderbox_budget.py`. A card of cost c may give %.1f + %.1f c points (Strike: 5 "
             "attack for 1). Over %.0f%% or under %.0f%% of that: worth a look. The grid (`grid.md`) "
             "is the judge; this is the first look." % (BUDGET["card"], BUDGET["each"], OVER * 100, UNDER * 100),
             ""]
    groups = [("Strike and Guard", ["strike", "guard"])]
    for cls in sorted(D.ROAD.keys()):
        groups.append((cls.title(), list(D.ROAD[cls].values())))
    for s in D.SETS.values():
        if s.key == "trade":
            groups.append(("Goblin trade (coin)", list(s.cards.values())))
    for b in D.BANDS.values():
        groups.append(("Band: %s" % b.key.title(), list(b.cards.values())))
    groups.append(("Goods (common)", [g.key for g in D.GOODS.values()]))
    groups.append(("Goods (draft)", [k for st in D.SETS.values() if st.key == "goods" for k in st.cards.values()]))
    groups.append(("Borrowed skills", ["gnollshout", "troggwall", "net", "tunnelcurse", "tiderenew", "tidestream",
                                       "shank", "firebomb"]))
    flagged = []
    for title, keys in groups:
        lines += ["## %s" % title, "", "| card | cost | points | budget | share | |", "|---|---|---|---|---|---|"]
        for key in keys:
            c = D.CARDS[key]
            v = value(c)
            b = budget(c)
            if v is None:
                lines.append("| %s | %d | special | %.1f | | |" % (D.Name(key), c.cost, b))
                continue
            share = v / b
            flag = "over" if share > OVER else "under" if share < UNDER else ""
            if flag:
                flagged.append((share, D.Name(key), title, flag))
            lines.append("| %s | %d | %.1f | %.1f | %d%% | %s |" % (D.Name(key), c.cost, v, b, round(share * 100), flag))
        lines.append("")
    lines += ["## Worth a look, furthest out first", ""]
    for share, name, title, flag in sorted(flagged, key=lambda x: -abs(x[0] - 1)):
        lines.append("- %s (%s): %d%%, %s" % (name, title, round(share * 100), flag))
    out = "\n".join(lines) + "\n"
    with open(os.path.join(HERE, "..", "docs", "tinderbox", "budget.md"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(out)
    print("\n".join(lines[lines.index("## Worth a look, furthest out first"):]))


if __name__ == "__main__":
    main()

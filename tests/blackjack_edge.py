"""What each Blackjack rule is worth (ControllerCam_HUD_Cards/Blackjack.lua): the player's edge, in percent of
the first bet, by playing millions of hands; and this house's book for a pair and for a hand of four cards.

Not a test (nothing here runs in the suite). It was written to choose the house rules to add to this table: a
split, Kodo's Charge (five cards win) and the Lucky Coin. Those are NOT built on this table yet (they were built on
the table before it, commit 461d933); the numbers and the book's rows for a pair and for four cards are for when
they are. With no rules given it plays the table as it is: "no split (the table before)".

    python tests/blackjack_edge.py [hands in millions, default 2] [part of a table's name ...]
    python tests/blackjack_edge.py book

The table: you alone against the house, a shoe of four decks shuffled again when fewer than 52 cards are left, the
house looks at its hidden card, blackjack pays 3 to 2, a double on any first two cards. The house plays to beat
you: it draws while it has under 17 or less than the best hand still standing, and stands level with it. The
player plays well: for every total, soft or hard, card count and house card the move worth most (worked out once
with every card as likely as in a full deck), which knows about the five-card rule. Nobody counts cards, the bank
always pays, and no NPC players sit down. The Lucky Coin is not part of that working: its player hits as before
and the coin saves the first bust.
"""
import random
import sys
from functools import lru_cache
from multiprocessing import Pool

CARDS = [2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 10, 1]            # by rank: 2..9, T J Q K, A (an Ace counts 1 here)
P = {v: CARDS.count(v) / 13.0 for v in set(CARDS)}
DECKS, CUT = 4, 52


def value(hard, ace):
    return hard + 10 if ace and hard + 10 <= 21 else hard


class Rules:
    def __init__(self, **kw):
        self.split = True          # a pair may be split, once
        self.das = True            # a double after a split
        self.charge = 0            # this many cards and not bust: you win at once (0: no such rule)
        self.house_charge = 0      # the same for the house
        self.spare = 1.5           # what a blackjack of one faction pays while the Lucky Coin is held
        self.coin = None           # how a Lucky Coin is earned: "faction" (a blackjack of one faction)
        self.plain = False         # the player moves as at a table without the five-card rule
        self.__dict__.update(kw)


# ---- the move worth most, with every card as likely as in a full deck -------------------------------------------
@lru_cache(maxsize=None)
def house(hard, ace, n, target, charge):
    """What the house ends on from here, against a hand of target standing: {17..21, "bust", "charge"}."""
    v = value(hard, ace)
    if v > 21:
        return {"bust": 1.0}
    if charge and n >= charge:
        return {"charge": 1.0}
    if v >= 17 and v >= target:
        return {v: 1.0}
    out = {}
    for c, p in P.items():
        for k, q in house(hard + c, ace or c == 1, n + 1, target, charge).items():
            out[k] = out.get(k, 0.0) + p * q
    return out


@lru_cache(maxsize=None)
def stand_ev(v, up, charge):
    """Worth of standing on v against the house's open card, given it has no blackjack."""
    ev, total = 0.0, 0.0
    for c, p in P.items():
        if (up == 1 and c == 10) or (up == 10 and c == 1):
            continue
        total += p
        for k, q in house(up + c, up == 1 or c == 1, 2, v, charge).items():
            if k == "bust":
                ev += p * q
            elif k == "charge" or v < k:
                ev -= p * q
            elif v > k:
                ev += p * q
    return ev / total


class Play:
    """The best move for each hand under one set of rules."""

    def __init__(self, r):
        self.r = r
        self.memo = {}
        self.moves = {}

    def stand(self, v, up):
        return stand_ev(v, up, self.r.house_charge)

    def ev(self, hard, ace, n, up, may_double):
        """(worth, move, {move: worth}) of a hand of n cards that is not over."""
        key = (hard, ace, n, up, may_double)
        if key in self.memo:
            return self.memo[key]
        v = value(hard, ace)
        all_ = {"s": self.stand(v, up)}
        if v < 21:
            all_["h"] = sum(p * self.after(hard + c, ace or c == 1, n + 1, up) for c, p in P.items())
            if may_double and n == 2:
                all_["d"] = sum(p * (-2.0 if hard + c > 21 else 2.0 * self.stand(value(hard + c, ace or c == 1), up))
                                for c, p in P.items())
        m = max(all_, key=lambda k: all_[k])
        self.memo[key] = (all_[m], m, all_)
        return self.memo[key]

    def after(self, hard, ace, n, up):
        """Worth of the hand after a card was drawn to it."""
        if hard > 21:
            return -1.0
        if self.r.charge and n >= self.r.charge:
            return 1.0
        return self.ev(hard, ace, n, up, False)[0]

    def split_ev(self, pair, up):
        if pair == 1:                                            # Aces: one card each, and that is the hand
            return 2 * sum(p * self.stand(value(1 + c, True), up) for c, p in P.items())
        return 2 * sum(p * self.ev(pair + c, c == 1, 2, up, self.r.das)[0] for c, p in P.items())

    def move(self, hard, ace, n, up, may_double, pair, may_split):
        key = (hard, ace, n, up, may_double, pair if may_split else 0)
        m = self.moves.get(key)
        if m:
            return m
        worth, m, _ = self.ev(hard, ace, n, up, may_double)
        if may_split and pair and self.split_ev(pair, up) > worth:
            m = "p"
        self.moves[key] = m
        return m


# ---- hands played from a shoe ---------------------------------------------------------------------------------------
def run(args):
    kw, hands, seed = args
    r = Rules(**kw)
    play = Play(Rules(**dict(kw, charge=0, house_charge=0)) if r.plain else r)
    rng = random.Random(seed)
    shoe = list(range(52)) * DECKS
    at = len(shoe)
    total = 0.0
    coin, coins = False, 0
    val = [CARDS[i % 13] for i in range(52)]
    for _ in range(hands):
        if len(shoe) - at < CUT:
            rng.shuffle(shoe)
            at = 0
        p1, d1, p2, d2 = shoe[at], shoe[at + 1], shoe[at + 2], shoe[at + 3]
        at += 4
        up = val[d1]
        mine = (val[p1] == 1 and val[p2] == 10) or (val[p1] == 10 and val[p2] == 1)
        theirs = (val[d1] == 1 and val[d2] == 10) or (val[d1] == 10 and val[d2] == 1)
        net = 0.0
        if theirs:
            net = 0.0 if mine else -1.0
        elif mine:
            net = 1.5
            if r.coin == "faction" and p1 // 13 == p2 // 13:
                if not coin:
                    coin, coins = True, coins + 1
                else:
                    net = r.spare                                # (a coin held already: it pays this instead)
        else:
            todo = [[[p1, p2], 1.0, False]]                      # the hands to play: [cards, bet, split]
            stood = []                                           # (value, bet) of each hand that waits for the house
            while todo:
                cards, bet, was_split = todo.pop()
                hard = sum(val[c] for c in cards)
                ace = any(val[c] == 1 for c in cards)
                lone_ace = was_split and val[cards[0]] == 1
                while True:
                    n = len(cards)
                    if hard > 21:
                        if coin:                                 # the Lucky Coin: that card goes back, another comes
                            coin = False
                            hard -= val[cards.pop()]
                            ace = any(val[c] == 1 for c in cards)
                            c = shoe[at]; at += 1
                            cards.append(c); hard += val[c]; ace = ace or val[c] == 1
                            continue
                        net -= bet
                        break
                    if r.charge and n >= r.charge:
                        net += bet
                        break
                    if lone_ace or bet > 1.0 or value(hard, ace) == 21:
                        stood.append((value(hard, ace), bet))
                        break
                    pair = val[cards[0]] if n == 2 and cards[0] % 13 == cards[1] % 13 else 0
                    m = play.move(hard, ace, n, up, (not was_split) or r.das, pair,
                                  r.split and not was_split and n == 2)
                    if m == "s":
                        stood.append((value(hard, ace), bet))
                        break
                    if m == "p":
                        a, b = cards
                        c1, c2 = shoe[at], shoe[at + 1]
                        at += 2
                        todo.append([[b, c2], 1.0, True])
                        cards, was_split = [a, c1], True
                        hard = val[a] + val[c1]
                        ace = val[a] == 1 or val[c1] == 1
                        lone_ace = val[a] == 1
                        continue
                    if m == "d":
                        bet = 2.0
                    c = shoe[at]; at += 1
                    cards.append(c); hard += val[c]; ace = ace or val[c] == 1
            if stood:
                best = max(v for v, _ in stood)
                dh = val[d1] + val[d2]
                da = val[d1] == 1 or val[d2] == 1
                dn = 2
                while True:
                    dv = value(dh, da)
                    if dv > 21 or (r.house_charge and dn >= r.house_charge) or (dv >= 17 and dv >= best):
                        break
                    c = shoe[at]; at += 1
                    dh += val[c]; da = da or val[c] == 1; dn += 1
                dv = value(dh, da)
                for v, bet in stood:
                    if dv > 21:
                        net += bet
                    elif r.house_charge and dn >= r.house_charge:
                        net -= bet
                    else:
                        net += ((v > dv) - (v < dv)) * bet
        total += net
    return total, hands, coins


CHARGE = dict(charge=5, house_charge=5)
TABLE = dict(charge=5, coin="faction", spare=2.0)               # the table as it is played
TABLES = [
    ("no split (the table before)", dict(split=False)),
    ("a split, a double after it", dict()),
    ("+ Kodo's Charge, yours alone", dict(charge=5)),
    ("+ Kodo's Charge, the house's alone", dict(house_charge=5)),
    ("+ Kodo's Charge, yours and the house's", dict(CHARGE)),
    ("+ Kodo's Charge at 6 cards, yours and the house's", dict(charge=6, house_charge=6)),
    ("+ the Lucky Coin from a blackjack of one faction", dict(coin="faction", spare=2.0)),
    ("THE TABLE: a split, Kodo's Charge (yours), the Lucky Coin", dict(TABLE)),
    ("THE TABLE by a player who never thinks of five cards", dict(TABLE, plain=True)),
]


def edges(millions, names):
    tables = [t for t in TABLES if not names or any(n in t[0] for n in names)]
    parts, per = 8, int(millions * 1e6 / 8)
    jobs = [(kw, per, 1000 * i + j) for i, (_, kw) in enumerate(tables) for j in range(parts)]
    with Pool() as pool:
        got = pool.map(run, jobs)
    base = None
    for i, (name, _) in enumerate(tables):
        rows = got[i * parts:(i + 1) * parts]
        total, hands, coins = sum(r[0] for r in rows), sum(r[1] for r in rows), sum(r[2] for r in rows)
        edge = 100.0 * total / hands
        if name.startswith("a split"):
            base = edge
        extra = "" if base is None or name.startswith(("a split", "no split")) else "  (%+.2f)" % (edge - base)
        coin = "  a coin every %d hands" % (hands / coins) if coins else ""
        print("%-58s %+6.2f%%%s%s" % (name, edge, extra, coin))


# ---- the book: rows as B.BOOK writes them, against the house's 2, 3, ..., 10, Ace ----------------------------------
UPS = [2, 3, 4, 5, 6, 7, 8, 9, 10, 1]


def book():
    for label, kw in (("without the five-card rule (B.BOOK as it was)", dict()), ("this table", dict(TABLE))):
        play = Play(Rules(**kw))
        print("== %s" % label)

        def letter(hard, ace, n, up, may_double):
            _, m, all_ = play.ev(hard, ace, n, up, may_double)
            if m == "d":
                return "D" if all_["h"] >= all_["s"] else "d"
            return m.upper()

        for n, name in ((2, "two cards"), (3, "three cards"), (4, "four cards")):
            print("  %s, hard:" % name)
            for t in range(max(5, 2 * n), 20):
                print("    [%d] = \"%s\"" % (t, "".join(letter(t, False, n, up, n == 2) for up in UPS)))
            print("  %s, soft:" % name)
            for t in range(13, 21):
                print("    [%d] = \"%s\"" % (t, "".join(letter(t - 10, True, n, up, n == 2) for up in UPS)))
        print("  a pair (P split, else what the total says):")
        for pair in (2, 3, 4, 5, 6, 7, 8, 9, 10, 1):
            row = ""
            for up in UPS:
                hard, ace = (2, True) if pair == 1 else (2 * pair, False)
                row += "P" if play.split_ev(pair, up) > play.ev(hard, ace, 2, up, True)[0] else "-"
            print("    [%s] = \"%s\"" % ("11" if pair == 1 else pair, row))


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "book":
        book()
    else:
        edges(float(sys.argv[1]) if len(sys.argv) > 1 else 2.0, sys.argv[2:])

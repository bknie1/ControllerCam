"""What each Blackjack house rule is worth (ControllerCam_HUD_Cards/Blackjack.lua): the player's edge, in percent
of the first bet, by playing millions of hands.

Not a test (nothing here runs in the suite): the numbers in Blackjack.lua's header come from it.

    python tests/blackjack_edge.py [hands in millions, default 2]

The table: one deck of 52 shuffled fresh for every hand, the house looks at its hidden card, stands on every 17,
blackjack pays 3 to 2, a double on any first two cards. The player plays well: for every total, soft or hard, card
count and house card the move worth most (worked out once with every card as likely as in a full deck), which
knows about the five-card rule. The Lucky Coin is not part of that working: its player hits as before and the
coin saves the first bust, so its worth there is the least it is worth; the rows marked "played to the coin" hit
harder while it is held.
"""
import random
import sys
from functools import lru_cache
from multiprocessing import Pool

CARDS = [2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 10, 1]            # by rank: 2..9, T J Q K, A (an Ace counts 1 here)
P = {v: CARDS.count(v) / 13.0 for v in set(CARDS)}


def value(hard, ace):
    return hard + 10 if ace and hard + 10 <= 21 else hard


class Rules:
    def __init__(self, **kw):
        self.split = True          # a pair may be split, once
        self.das = True            # a double after a split
        self.charge = 0            # this many cards and not bust: you win at once (0: no such rule)
        self.house_charge = 0      # the same for the house
        self.banner = 1.5          # what a blackjack of one faction pays
        self.h17 = False           # the house hits a soft 17
        self.sevens = 0            # what three sevens pay, on top of the win (0: nothing)
        self.spare = 1.5           # what a blackjack that would earn a coin pays while one is held
        self.plain = False         # the player moves as at a table without the house rules
        self.wise = False          # the player knows the coin saves a bust, and hits harder while it is held
        self.coin = None           # how a Lucky Coin is earned: "banner", "goblin", "charge", a number of wins in a row
        self.__dict__.update(kw)
        self.key = tuple(sorted(self.__dict__.items()))


# ---- the move worth most, with every card as likely as in a full deck -------------------------------------------
@lru_cache(maxsize=None)
def house(hard, ace, n, h17, charge):
    """What the house ends on from here: {17..21, "bust", "charge"} -> how likely."""
    v = value(hard, ace)
    if v > 21:
        return {"bust": 1.0}
    if charge and n >= charge:
        return {"charge": 1.0}
    soft = ace and hard + 10 <= 21
    if v > 17 or (v == 17 and not (h17 and soft)):
        return {v: 1.0}
    out = {}
    for c, p in P.items():
        for k, q in house(hard + c, ace or c == 1, n + 1, h17, charge).items():
            out[k] = out.get(k, 0.0) + p * q
    return out


@lru_cache(maxsize=None)
def house_from(up, h17, charge):
    """From its open card, given it has no blackjack."""
    out, total = {}, 0.0
    for c, p in P.items():
        if (up == 1 and c == 10) or (up == 10 and c == 1):
            continue
        total += p
        for k, q in house(up + c, up == 1 or c == 1, 2, h17, charge).items():
            out[k] = out.get(k, 0.0) + p * q
    return {k: q / total for k, q in out.items()}


def stand_ev(v, up, r):
    ev = 0.0
    for k, q in house_from(up, r.h17, r.house_charge).items():
        if k == "bust":
            ev += q
        elif k == "charge":
            ev -= q
        elif v > k:
            ev += q
        elif v < k:
            ev -= q
    return ev


class Play:
    """The best move for each hand under one set of rules."""

    def __init__(self, r):
        self.r = r
        self.memo = {}
        self.moves = {}

    def ev(self, hard, ace, n, up, may_double, coin=False):
        """(worth, move) of a hand of n cards that is not over; coin: the Lucky Coin is held (it saves a bust)."""
        key = (hard, ace, n, up, may_double, coin)
        if key in self.memo:
            return self.memo[key]
        r = self.r
        v = value(hard, ace)
        if v == 21:
            best = (stand_ev(21, up, r), "s")
        else:
            best = (stand_ev(v, up, r), "s")
            again = coin and sum(p * self.after(hard + c, ace or c == 1, n + 1, up, False) for c, p in P.items())
            hit = sum(p * (again if coin and hard + c > 21 else self.after(hard + c, ace or c == 1, n + 1, up, coin))
                      for c, p in P.items())
            if hit > best[0]:
                best = (hit, "h")
            if may_double and n == 2:
                def one(c):
                    h2, a2 = hard + c, ace or c == 1
                    return -2.0 if h2 > 21 else 2.0 * stand_ev(value(h2, a2), up, r)
                again = coin and sum(p * one(c) for c, p in P.items())
                dbl = sum(p * (again if coin and hard + c > 21 else one(c)) for c, p in P.items())
                if dbl > best[0]:
                    best = (dbl, "d")
        self.memo[key] = best
        return best

    def after(self, hard, ace, n, up, coin=False):
        """Worth of the hand after a card was drawn to it."""
        if hard > 21:
            return -1.0
        if self.r.charge and n >= self.r.charge:
            return 1.0
        return self.ev(hard, ace, n, up, False, coin)[0]

    def move(self, hard, ace, n, up, may_double, pair, may_split, coin=False):
        key = (hard, ace, n, up, may_double, pair if may_split else 0, coin)
        m = self.moves.get(key)
        if m:
            return m
        worth, m = self.ev(hard, ace, n, up, may_double, coin)
        if may_split and pair:
            r = self.r
            if pair == 1:                                        # Aces: one card each, and that is the hand
                one = sum(p * stand_ev(value(1 + c, True), up, r) for c, p in P.items())
            else:
                one = sum(p * self.ev(pair + c, c == 1, 2, up, r.das)[0] for c, p in P.items())
            if 2 * one > worth:
                m = "p"
        self.moves[key] = m
        return m


# ---- hands played with a real deck ---------------------------------------------------------------------------------
def run(args):
    kw, hands, seed = args
    r = Rules(**kw)
    play = Play(Rules() if r.plain else r)                       # (plain: the moves of a table without house rules)
    rng = random.Random(seed)
    deck = list(range(52))
    total = 0.0
    coin, streak, coins, saved = False, 0, 0, 0
    val = [CARDS[i % 13] for i in range(52)]
    for _ in range(hands):
        rng.shuffle(deck)
        at = 4
        p1, d1, p2, d2 = deck[0], deck[1], deck[2], deck[3]
        up = val[d1]
        mine = (val[p1] == 1 and val[p2] == 10) or (val[p1] == 10 and val[p2] == 1)
        theirs = (val[d1] == 1 and val[d2] == 10) or (val[d1] == 10 and val[d2] == 1)
        net = 0.0
        if theirs:
            net = 0.0 if mine else -1.0
        elif mine:
            one = p1 // 13 == p2 // 13
            net = r.banner if one else 1.5
            if one and (r.coin == "banner" or (r.coin == "goblin" and p1 // 13 == 2)):
                if not coin:
                    coin, coins = True, coins + 1
                else:
                    net = r.spare                                # (a coin held already: it pays this instead)
        else:
            # the hands to play: [cards, bet, split]
            todo = [[[p1, p2], 1.0, False]]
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
                            coin, saved = False, saved + 1
                            hard -= val[cards.pop()]
                            ace = any(val[c] == 1 for c in cards)
                            c = deck[at]; at += 1
                            cards.append(c); hard += val[c]; ace = ace or val[c] == 1
                            continue
                        net -= bet
                        break
                    if r.charge and n >= r.charge:
                        net += bet
                        if r.coin == "charge" and not coin:
                            coin, coins = True, coins + 1
                        break
                    if lone_ace or bet > 1.0 or value(hard, ace) == 21:
                        stood.append((value(hard, ace), bet, cards))
                        break
                    pair = val[cards[0]] if n == 2 and val[cards[0]] == val[cards[1]] and \
                        cards[0] % 13 == cards[1] % 13 else 0
                    m = play.move(hard, ace, n, up, (not was_split) or r.das, pair,
                                  r.split and not was_split and n == 2, coin and r.wise)
                    if m == "s":
                        stood.append((value(hard, ace), bet, cards))
                        break
                    if m == "p":
                        a, b = cards
                        c1, c2 = deck[at], deck[at + 1]
                        at += 2
                        todo.append([[b, c2], 1.0, True])
                        cards, was_split = [a, c1], True
                        hard = val[a] + val[c1]
                        ace = val[a] == 1 or val[c1] == 1
                        lone_ace = val[a] == 1
                        continue
                    if m == "d":
                        bet = 2.0
                    c = deck[at]; at += 1
                    cards.append(c); hard += val[c]; ace = ace or val[c] == 1
            if stood:
                dh = val[d1] + val[d2]
                da = val[d1] == 1 or val[d2] == 1
                dn = 2
                while True:
                    dv = value(dh, da)
                    if dv > 21 or (r.house_charge and dn >= r.house_charge):
                        break
                    if dv > 17 or (dv == 17 and not (r.h17 and da and dh + 10 <= 21)):
                        break
                    c = deck[at]; at += 1
                    dh += val[c]; da = da or val[c] == 1; dn += 1
                dv = value(dh, da)
                for v, bet, cards in stood:
                    if dv > 21:
                        won = 1
                    elif r.house_charge and dn >= r.house_charge:
                        won = -1
                    else:
                        won = (v > dv) - (v < dv)
                    net += won * bet
                    if won > 0 and r.sevens and len(cards) == 3 and all(c % 13 == 5 for c in cards):
                        net += r.sevens * bet
        total += net
        if isinstance(r.coin, int):
            streak = streak + 1 if net > 0 else (streak if net == 0 else 0)
            if streak >= r.coin:
                streak = 0
                if not coin:
                    coin, coins = True, coins + 1
    return total, hands, coins, saved


TABLES = [
    ("no split (the game before)", dict(split=False)),
    ("a split, a double after it", dict()),
    ("+ Kodo's Charge at 5 cards", dict(charge=5)),
    ("+ Kodo's Charge at 6 cards", dict(charge=6)),
    ("+ Kodo's Charge at 5, the house's too", dict(charge=5, house_charge=5)),
    ("+ a blackjack of one faction pays 2 to 1", dict(banner=2.0)),
    ("+ three sevens pay 3 more", dict(sevens=3)),
    ("+ the house hits a soft 17", dict(h17=True)),
    ("+ Lucky Coin from a blackjack of one faction", dict(coin="banner")),
    ("+ Lucky Coin from a goblin blackjack", dict(coin="goblin")),
    ("+ Lucky Coin from 4 wins in a row", dict(coin=4)),
    ("+ Lucky Coin from 5 wins in a row", dict(coin=5)),
    ("+ Kodo's Charge at 5, which earns the Lucky Coin", dict(charge=5, coin="charge")),
]


def main():
    millions = float(sys.argv[1]) if len(sys.argv) > 1 else 2.0
    names = sys.argv[2:]
    tables = [t for t in TABLES + EXTRA if not names or any(n in t[0] for n in names)]
    parts, per = 8, int(millions * 1e6 / 8)
    jobs = [(kw, per, 1000 * i + j) for i, (_, kw) in enumerate(tables) for j in range(parts)]
    with Pool() as pool:
        got = pool.map(run, jobs)
    base = None
    for i, (name, _) in enumerate(tables):
        rows = got[i * parts:(i + 1) * parts]
        total, hands = sum(r[0] for r in rows), sum(r[1] for r in rows)
        coins, saved = sum(r[2] for r in rows), sum(r[3] for r in rows)
        edge = 100.0 * total / hands
        if name.startswith("a split"):
            base = edge
        extra = "" if base is None or name.startswith(("a split", "no split")) else "  (%+.2f)" % (edge - base)
        coin = "  a coin every %d hands" % (hands / coins) if coins else ""
        print("%-52s %+6.2f%%%s%s" % (name, edge, extra, coin))


EXTRA = [
    ("THE TABLE: Kodo's Charge for both, the coin from a blackjack of one faction",
     dict(charge=5, house_charge=5, coin="banner", spare=2.0)),
    ("THE TABLE, played to the coin", dict(charge=5, house_charge=5, coin="banner", spare=2.0, wise=True)),
    ("THE TABLE by a player who never thinks of five cards or the coin", dict(charge=5, house_charge=5, coin="banner",
                                                                           spare=2.0, plain=True)),
]

if __name__ == "__main__":
    main()

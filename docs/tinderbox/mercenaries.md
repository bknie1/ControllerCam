# Tinderbox: mercenaries, coin and a wider common pool (design, for a pick)

Status: picked by the user 2026-12-12, then revised the same day (see "Open for the user": coin kept between turns
but never turned into energy; bands may mix, one band rewarded; kobolds, gnolls and troggs first; Mrglcoin from
murloc kills; road cards by Embers or by level). Being built in the order under "What it takes"; "Built so far" says how far. It replaces the "Gold" plan in [cards.md](cards.md) (coin that
had to be spent the same turn): the user now wants a coin that is kept from turn to turn.

What the user asked for (2026-12-12):
- Many more common cards, of similar kinds, so there are a lot of fun choices.
- Common cards can carry mechanics that are usually another class's: a Mercenary could use Battle Shout, or cast a
  Priest's Renew. Nothing as strong as a class's core (no Seals).
- Mercenaries as lesser creatures, each kind its own sub-deck: Goblins, Gnolls, Troggs, Kobolds, Murlocs. They
  build on each other, and not always as damage. Kobolds dig up things to spend (an extra die, extra coin for
  Goblin cards). Gnolls swarm and are militaristic and physical. Murlocs are shamanistic.
- A currency that is kept between turns, for class mechanics, and a coin one for commerce. Every match starts with
  no income. Coin comes from pirate, bandit and goblin cards, and from Alliance and Horde commerce cards. There is a
  personal income and a shared, Exchange-like one.
- Mrglcoin: 1 energy. Roll a d3: on a 2 or 3, gain that much coin; on a 1, lose 1 coin.
- Cards come from playing the game wherever they can: reputation, quests, kills.
- A floor for Embers: at least 1 per level from level 10, in case saved data is lost. Rebuild from what the game
  itself keeps (kills, achievements) where the client has it.

House rules that still hold: goblins are a faction and a creature kind here, never a playable race (only the
eight original races and Skyborne are playable). Coin is a resource inside a match: it is never gold and never the
table games' tokens, and nothing real is ever at stake. Big card moments come first; the grid and the budget keep
the floor fair.

## Kept between turns: stores

One rule covers coin, kobold finds and the class counters still to come (the Warlock's Soul Shards, the Death
Knight's runes, the Warrior's Rage).

- A **store** is a named count on your side. It starts at 0 each match, is kept from turn to turn, and is never
  carried out of the match.
- Cards add to a store or spend from it. A card that would spend more than you hold can't be played.
- Each store has a top (coin 20, finds 5; a class's own as its design says).
- The window shows a store as a small counter with its icon by your bar, and the other player sees it too.
- Combo points already work this way. The engine's combo-point counter becomes the first store.

## Coin

Coin is the commerce store. You start each match with 0 coin and 0 income.

- **Getting coin.** You make it with Goblin, Pirate and Bandit cards. Some Alliance and Horde cards are commerce
  cards (a caravan, a trade charter): you make it with those the slower, safer way.
- **Income.** With a few Lasting cards you are paid coin at the start of each of your turns (a Trade Charter: +1
  coin a turn). That is your personal income. It starts at 0, and you raise it only with cards.
- **The Market.** The shared, Exchange-like income. A Market card goes in the middle, the way the planned field
  cards do, and while it is out **both** players' income pays more: each coin a turn pays Market times over.
  With commerce cards you push the Market up (a boom) or knock it down (a crash), for both sides. The fun is in the read:
  if they start a boom, they must be ready to use it. One Market at a time.
- **Spending coin.** Coin moves people and makes things happen; it never becomes energy or attack (the user,
  2026-12-12: "You spend coin to move people, make things happen, not generate power").
  - *Hire*: Pay Day spends your coin 3 at a time, a card off the market into your hand for each.
  - *Buy*: take a card from the draft pool that no one took, for coin.
  - *Bribe*: remove their newest Lasting card.
- **Taking coin.** With Pirate and Bandit cards you can take coin from the other player (a Pickpocket for 2 coin
  instead of a card). Coin never goes below 0.

**Mrglcoin** (Goblin suit, 1 energy): roll a d3. On a 2 or 3, gain that much coin. On a 1, lose 1 coin. The art is
a murloc biting a coin. It comes from defeating murlocs (see Sources).

Price in the budget: 1 coin is worth 1 point (3 of it hire about a card); 1 income a turn
counts for 4 turns, as other Lasting effects do.

## Mercenary bands

A **band** is a kind of lesser creature, with its own small set of cards and a way they build on each other. A
deck can carry up to 6 band cards, in the common part of the deck. Bands may mix, but Kin counts only a card's own
band, so one band does more: mixing is allowed, never rewarded. Band cards are commons (grey
frame, the band's emblem in the gem), so any class can hire them.

Every band uses one rule, **Kin**: a band card is stronger "for each other card of its band you played this turn"
or "for each one in play". The murlocs already work this way (Tidehunter, Oracle, Warleader); the other bands copy
the shape, with a different kind of bonus each.

| Band | Plays like | Its Kin bonus | A big moment |
|---|---|---|---|
| **Kobolds** | diggers: small, cheap, greedy | **Finds** (a store, 5 at most): kobolds dig up finds. Spend a find to roll one more die on a dice card and keep the best, or to turn it into 2 coin, or to draw a card. Kin: each other kobold this turn digs one more | *You No Take Candle!*: Lasting. While it burns, every find you spend gives 1 more coin |
| **Gnolls** | a warband: many small physical swings, ranks and orders | Kin: +1 attack for each other gnoll played this turn. *Orders* cards (a gnoll Battle Shout) are cheap and only good in a swarm | *Hogger's Charge*: a swing for each gnoll you played this match, 2 each |
| **Troggs** | stone and patience | Kin: +1 block for each trogg in play. *Throw Rock*: turn your block into an attack (Rend) | *Stonevault Rush*: block 3 for each trogg played this match, and keep it a turn longer |
| **Murlocs** | shamanistic, tides and noise | Kin draws and heals (as now). New: small *tide* totems (Lasting, 2 turns) that a Shaman's totem cards also count | *Mrglglgl!*: every murloc in your discards comes back to your hand |
| **Goblins** | commerce and explosions | Kin: each other goblin card this turn makes 1 coin. Explosives hurt you too (as the Sapper does) | *Gadgetzan Auction*: both players bid coin, hidden, for the top card of the draft pool |

Later bands, in the same shape: **Quilboar** (thorns, Razorfen), **Harpies** (fast, take their energy), **Centaur**
(raids that land a turn sooner), **Furbolgs** (Timbermaw standing: mending), **Ogres** (brutes that take hits for
you; these lead into the Warlord secret class).

Kinds stay with the classic world: kobolds, gnolls, troggs and murlocs are the world's lesser peoples, and goblins
are the neutral traders of Booty Bay, Gadgetzan, Ratchet and Everlook. None of them is a playable race.

## Borrowed skills (cross-class commons)

Mercenaries learn a little from everyone. A **borrowed skill** is a common card with a smaller, one-off version of
another class's effect, tagged with the band that "learned" it:

| Borrowed skill | From | What it does | Who carries it |
|---|---|---|---|
| Battle Shout | Warrior | your attacks this turn +1 | Gnolls (an *Order*) |
| Renew | Priest | mend 2 at the start of your next 3 turns | Murlocs (a tide-priest) |
| Sinister Shank | Rogue | attack 3; +2 if you played an attack card before it this turn (no combo points) | Bandits |
| Firebomb | Mage | attack 3 and Burn 2 | Goblins |
| Healing Stream | Shaman | a 2-turn tide totem: mend 1 a turn | Murlocs |
| Shield Wall, the cheap kind | Warrior | block 6, Exhaust | Troggs |
| Net | Hunter | their next attack does 3 less | Kobolds |
| Curse of the Tunnel | Warlock | their next card costs 1 more | Kobolds |

The line they never cross: no Seal, no combo points, no pet, no form, no totem element, no Stealth, no Soul Shard.
A borrowed skill is one card that does one thing. The class's own card stays better: a borrowed skill costs about
half an energy more than the class's version, by the budget.

## Sources: earned by playing the game

Everything here comes from something done in the world, read from the game's own data where the client keeps it,
and never from the combat log (closed on this client). No unlock depends on another HUD game (the user,
2026-12-12): kills, reputation, quests and level only.

**Unlocks add, they never gate.** Someone may make a character just to play the card game, and that must work:
a new level 1 character plays full matches straight away, solo and at a party table, with a starter collection
that can win. That includes a taste of coin and the Market: a new character's draft fill always holds a Goblin
trade card. Levelling, kills, quests and reputation add cards, bands and options on top, so a player who spends
more time in the world has more toys when they come back.

| Cards | Earned by | Read from |
|---|---|---|
| A band's cards | defeating its kind, as the Field Guide counts them (1, 5, 10, 25 kills for its cards in turn) | the Field Guide's kills. Kinds are told apart by their names in the game's languages (as murlocs are now), plus a small hand-gathered list of the ones whose names don't say ("Redridge Mongrel" is a gnoll) |
| Goblin suit | standing with the goblin towns (Booty Bay, Gadgetzan, Ratchet, Everlook): a card at Friendly, more at Honored, the showpiece at Revered. Or the towns' quests done | the game's reputation, and its record of quests done (both kept by the game, so they never need our saved data) |
| Alliance and Horde commerce cards | standing with your faction's cities | the game's reputation |
| Pirate cards | standing with the Bloodsail Buccaneers (which costs goblin standing, so a player picks a side) | the game's reputation |
| Mrglcoin | defeating 5 murlocs | the Field Guide's kills (as the bands') |
| Borrowed skills | each comes with its band's cards, one per band, at the band's 10-kill card | the Field Guide's kills |

## Embers: a restore by level

- A road card is yours at its Embers, or at its Embers plus 9 in levels: "Earn 2 Embers, or reach level 11", up
  to "Earn 51 Embers, or reach level 60". The level is read from the game, so a lost or damaged save loses none of
  what levelling earned, and nothing is written to the save. Cards past 51 Embers take Embers only.
- Embers themselves are untouched: earned as now, kept as now.
- What else can be rebuilt from the game's own records:
  - **Reputation and quests done** are kept by the game, so the cards that come from them always come back.
  - **Achievements**: this client has them (the HUD's campfire already hears when one is earned). An achievement
    earned can stand as a source for cards later, and can be read back after a lost save.
  - **Kills**: the Field Guide counts them itself, in saved data. Whether this client keeps kill statistics by
    creature kind (the game's own statistics page) has to be checked in the game first. If it does, they give a
    floor for creature and band cards too.

## Shown, not told

- For a card you haven't earned, you see what it takes and never what it does (as now).
- Coin and finds are counters by your bar, with the other player's by theirs. The Market, when out, sits in the
  middle of the field with its number large.
- Mercenary cards have a grey frame with the band's emblem in the gem (a candle, a gnoll's paw, a stone, a fish, a
  gear), so they never look like a class card or one of the four suits.

## Built so far

1. **Stores** (stage 1). As designed, except that combo points stay their own count: they run through the Rogue's
   cards, the Target Dummy and many tests, and moving them would change nothing a player sees.
2. **Coin and the Market** (stage 2). Income (Trade Charter, 2 a turn), the Market (Gadgetzan Boom x2, Market Crash
   none; 4 turns, both players' turns counted), Bribe, Black Market, Plunder, Pay Day, Goblin Bruiser, Caravan and
   Mrglcoin: the ten cards of the Goblin trade set. After the user's answers, coin no longer pays for energy: the
   exchange (3 coin for 1 energy) and the Bruiser's hire price are gone. The Bruiser takes a coin from them as it
   hits, and Pay Day hires a market card for every 3 coin you hold instead of turning coin into attack.
   The kobolds had leaned on the exchange (their finds became coin, their coin energy) and fell to 17% in the grid
   without it. Candle Trade now trades a find for 2 cards drawn, and the Geomancer hits for 5: back to 51%. Candle
   Trade is over its budget (143%); at cost 1 the deck won 1 match in 48, so the grid's number stands. Two changes from the design:
   - The Black Market sells a random card of every card a draft can bring, not a card of this draft's pool left
     untaken: the match's log doesn't keep the pool in a form the rules can read yet.
   - Until stage 5 gives each its own source, the trade set is earned as the goblin set is, by defeating mechanical
     foes (5 for its commons, 25 for the next four, 100 or an elite for Pay Day).
   - Mrglcoin keeps what the user gave it (1 energy, a d3: that much coin, or lose 1 on a 1), and on top of it gives
     1 coin and draws a card. The die alone gave a quarter of its cost by the budget; with these it gives 88%.

3. **Kin and three bands** (stage 3). Kobolds (finds: Tunneler, Miner, Geomancer, Candle Trade, Prospector, You No
   Take Candle!), Gnolls (a swarm: Runt, Brute, Rally the Pack, Packleader, Mauler, Hogger's Charge) and Troggs
   (block: Stonesplinter Trogg, Tunneler, Throw Rock, Brute, Earthcaller, Stonevault Rush). Kin counts the band's
   cards played before it this turn, or for the two showpieces this match. Band cards go in your own deck, from the
   deck tab: 6 band cards at most, of any bands, within the deck's 20. They are earned by defeating the kind, told by
   its name in the game's languages (any creature type), at 3, 3, 5, 10, 15 and 25 defeats. All within 80-129% of
   the budget. Defaults taken where the doc left a choice:
   - The thresholds start at 3, not 1 ("Defeat 1 kobolds" reads badly in several languages); 25 stays the top.
   - Murlocs and Goblins stay creature sets brought to the draft, as they were; they don't become deck bands yet.
     Their Kin cards keep their words. Making them bands is a later step if the user wants it.
   - Kin "in play" for troggs became "played before it this turn", the one rule every band uses.
   - The Gadgetzan Auction (both players bid coin) and the murlocs' tide totems are left for later: each needs a new
     kind of turn or field card.

4. **Borrowed skills** (stage 4). As the table above: Battle Shout (gnolls), Shield Wall (troggs), Net and Curse of
   the Tunnel (kobolds), each at its band's 10-defeat mark; Renew and Healing Stream (murlocs), Sinister Shank
   (bandits) and Firebomb (goblins), each at its set's 25-defeat mark. All at 87-125% of the budget. Battle Shout,
   Shield Wall and Renew take the game's own names. Healing Stream is a 3-turn Lasting card for now, not a tide totem.
   A deck's code now carries its band cards apart ("_" between), so the bands can grow past 62 codes.

5. **Sources** (stage 5). Built so far:
   - A hand list of the kinds whose names don't say (Riverpaw, Mosshide, Shadowhide and Redridge gnolls, Hogger;
     Tunnel Rat kobolds; Rockjaw, Stonesplinter and Stonevault troggs). The list holds the game's English names,
     so on other languages a kind counts by the words in its name only.
   - The Goblin trade cards come from your best standing with Booty Bay, Gadgetzan, Ratchet or Everlook (Friendly
     for the first five, Honored for the next four, Revered for Pay Day), read from the game's reputation. The
     mechanical-foe defeats still earn them too, so nothing already earned or nearly earned goes away.
   - Mrglcoin comes from defeating 5 murlocs (or Friendly standing with a goblin town, as the trade set's other
     commons). It never reads the Exchange.
   - Not yet: the towns' quests (their quest IDs have to be gathered and checked first), and the Alliance, Horde
     and Pirate commerce cards (those cards aren't made yet).

6. **Road cards by level** (stage 6). First built as a floor on the Ember count; after the user's answer it is "n
   Embers or level n+9" on each road card, which needs no write to the save. Picked over Embers granted per level
   because it is simpler: one check where cards are counted, and no grant to keep track of.
7. **A new character can play.** Checked against the rule above: Strike, Guard and the class's three free road
   cards make a deck from level 1, and the draft fills what a player can't bring with random creature cards. The
   fill now always holds a Goblin trade card, so coin is in a new character's first match. In the grid the start
   decks win 36-55%.

## What it takes

1. **Stores** in the rules engine (Duel.lua), with combo points moved onto them; the counters in the window. Small.
2. **Coin**: the store, income, the Market as the first field card, and the four ways to spend. Medium.
3. **Kin** made general (it is the murlocs' rule today), and the **Kobold**, **Gnoll** and **Trogg** bands with 6
   cards each; the Goblin set grows to a band. Medium.
4. **Borrowed skills**: 8 cards, each one keyword already in the engine. Small.
5. **Sources**: the band name lists, reputation and quests for the suits, murloc kills for Mrglcoin. Medium.
6. **Road cards by level**. Small.
7. The budget gets prices for coin, finds and income; the grid gets band decks. Small.
8. Texts in the ten languages; card names stay the game's own where the game has them.

## Open for the user

Answered by the user 2026-12-12:

- Coin kept between turns: yes. Coin never turns into energy: "You spend coin to move people, make things
  happen, not generate power."
- Bands: a deck may mix them, but it shouldn't be to the player's advantage. Up to 6 band cards.
- The first bands: Kobolds, Gnolls, Troggs: yes.
- Mrglcoin from murloc kills. No unlock relies on another HUD game.
- Embers: a restore in case history is lost; Embers per level, or cards saying "n Embers or Level 25". Built as
  the second.
- New characters: "Someone may make a character just to play the card game, so we don't want to prevent them
  from that. But if someone spends more time leveling we want them to have more toys to play with when they
  return."

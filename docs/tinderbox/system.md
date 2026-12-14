# Tinderbox: the system

This is the game with the theme taken off: the parts, the numbers and the order things happen in, so the game can
be built again in another format (a tabletop prototype, a web page, another engine). The Warcraft words appear only
in the right-hand column of the glossary and as examples. The code that plays these rules is
`ControllerCam_HUD_Cards/Duel.lua` (the match), `DuelCards.lua` (the cards and progression) and `DuelBot.lua` (the
computer opponent). Where this page and the code differ, the code is right and this page needs fixing.

## Glossary

| System term | What it is | In the Warcraft theme |
|---|---|---|
| Life | each player's total; at 0 they lose | Stronghold |
| Energy | spent to play cards, refilled each turn | Energy |
| Swing | an attack waiting to land | a swing |
| Block | a pool that soaks damage, point for point | Block (Guard) |
| Miss | a swing that does nothing | dodge, counter, evade, Divine Shield |
| Ignore | damage taken off a swing before block | a defence chain's "ignore 1" |
| Permanent | a card that stays in play after it is played | Lasting |
| Slot | a permanent kind of which a side holds one; a new one replaces the old | Seal, Aura (and Aspect, Form, Armor, Shadowform), Pet |
| Trap | a hidden card that reacts to the other side's next attack | Trap |
| Counter | a number on a side that cards build and spend | combo points |
| State | an on/off flag on a side that some cards need | Stealth |
| Tag | a word on a card that other rules look for | school (Fire, Frost, Arcane), Holy, Shadow, tribe (Murloc) |
| Spell | a swing that counters stop, and dodges don't | magic, Holy, Shadow cards |
| Melee | a swing that dodges stop, and counters don't | everything else |
| Exhaust | a card removed for the rest of the match once played | once a match |
| Core | the 10 to 20 cards a player builds their deck from | your deck |
| Pool | cards both players draft from at the start | the draft |
| Progress currency | earned by finishing matches; unlocks cards in order | Embers |
| Road | a class's 40 cards in their unlock order | the class road |

## The numbers

| Name in code | Value | Meaning |
|---|---|---|
| `D.HEALTH` | 40 | starting life, and the most it can be mended to |
| `D.ENERGY` | 3 | energy at the start of each turn |
| `D.HAND` | 5 | starting hand, and the hand size drawn back up to each turn |
| `D.CORE_MIN` / `D.CORE_MAX` | 10 / 20 | fewest and most cards in a player's core (`D.CORE` = `D.CORE_MIN`) |
| `D.BRING` | 5 | cards each player may add to the draft pool |
| `D.LAST_TURN` | 40 | after this many turns the match ends: higher life wins, equal is a draw |
| `D.LASTING` | 3 | permanents a side may have, not counting slots |
| `D.TRAPS` | 1 | traps a side may have set |
| `D.POINTS` | 5 | the most a counter can hold |
| `D.FIRST_LESS` | 1 | energy less on the very first turn of the match |
| `D.FIRST_DRAW` | 1 | cards more in the first player's first hand |
| `D.SECOND_MORE` | 1 | energy more on the second player's first turn |
| `D.SECOND_DRAW` | 1 | cards more in the second player's first hand |
| `D.TURN` | 45 s | time for a turn between players (none in practice) |
| `D.MISSED` | 2 | turns in a row let run out: that player gives the match up |
| `D.COPIES` | 4 / 2 / 1 | the most copies of a common card (cost 0-2) / a rare card (cost 3+) / an exhaust card |

Cards cost 0 to 5 energy. Most cost 0 to 3; the 4s and 5s are each class's showpieces.

## A match

### Setup

1. **Classes.** Each player plays their class. Their core is 10 to 20 cards: base attacks (Strike: 1 energy,
   5 attack), base blocks (Guard: 1 energy, 4 block) and the class cards they have unlocked. A new player's core
   is 4 Strikes, 4 Guards and their class's first 2 cards.
2. **Sealed exchange.** Each side picks a secret number for its deck's order and commits to it with a hash, and
   publishes a salt. A deck's order comes from its owner's number joined with the other player's salt, so neither
   player chooses their own order and neither knows the other's. The two salts decide who goes first and every
   die rolled in the match.
3. **Draft.** Each player adds up to 5 of their earned cards to a shared pool. The player who goes second picks
   first, then snake order (A, B, B, A, A, B, ...), until the pool is empty. Drafted cards join that player's deck
   for this match only; every card goes back to its owner afterwards.
4. **Opening hands.** Each player draws 5.

### A turn

**1. The turn begins** (in this order):

1. Block from last turn falls away, unless a card held it (a "hold" card last turn, or a permanent that keeps it).
2. Energy is set to `3 + surge - daze + (permanents' energy)`. Surge and daze are used up.
3. Per-turn flags reset: this turn's attack count, tags, chain, free-card flags, one-turn bonuses.
4. Permanents that give a miss each turn add it (a dodge, or a spell's miss: Grounding Totem).
   With a permanent of each of the four elements in play, energy is 1 more (`D.HARMONY`).
5. Poison on this side ticks: life loses its amount, and one turn of it is used. At 0 life the match ends here.
6. Each permanent acts: mends, adds block, or sends a swing (a companion's swing is its base plus what fed it).
7. Permanents with a duration count down one turn; those at 0 leave play.
8. First turn of the match: `D.FIRST_LESS` energy less. Second turn: 1 energy more, and the hand is drawn up to 6
   instead of 5. (Going first is worth about that much; with both, the first player wins 47-49% of matches.)
9. Draw up to the hand size. When the draw pile is empty, the discards are shuffled into a new one.

**2. The player sees what is coming.** Every swing the other player sent last turn is shown, with its number and
whether it is a spell or melee, and a forecast of what ending the turn now would cost.

**3. The player plays cards**, as many as they can pay for, one at a time (see "A card is played").
Ending the turn with a card still playable, or giving the match up, takes a second press within `D.CONFIRM`
seconds (4).

**4. The turn ends.** The other side's swings land on this player (see "Swings land"). Then the other player's turn
begins, with this player's swings now on their way.

So every attack is answered: the player it is aimed at always has one full turn to see it and meet it.

### The match ends

- A player's life reaches 0 (at the start of a turn, when a card costs life, or when swings land). If both reach
  0 as swings land, the player who was hit loses.
- A "saved" effect leaves life at 1 instead, once.
- After `D.LAST_TURN` turns, higher life wins.
- A player who lets `D.MISSED` turns in a row run out gives the match up.

## A card is played

A card can be played if it is in hand, the side has the energy, and its condition holds: a companion in play (for a
command card), a free trap place, first card of the turn (an opener), the state is on (a "needs state" card), the
counter is above 0 (a spender), more life than it costs, and a free permanent place (for a permanent that is not a
slot).

**Cost.** A "next card is free" effect makes it 0 (used up). A "next N attack cards free" effect makes an attack card
0. A mode can raise the cost of tagged cards (Shadowform: Holy cards +1).

When it is played, the effects are worked out **in this order** (the order matters when recreating the game):

1. **Base numbers.** Attack and block from the card. Some cards replace attack: N per swing that hit last landing
   (Reckoning); the companion's swing times a multiplier plus a bonus (command cards; 0 with no companion); plus N
   for each attack card already played this turn (Ferocious Bite).
2. **Spender.** A spender takes the whole counter: attack + (per point x points). If it attacks, a permanent may add
   a flat bonus. A permanent may let some points stay. A permanent may give energy back when points were spent.
3. **State bonus.** A "needs state" attack card gets the state bonus from permanents.
4. **Slot bonus.** A card naming a slot card (Cat Form) gets its extra attack, block or mend while that slot card is
   in play.
5. **State.** An attack card ends the state; a card that grants the state begins it. (Cards that don't attack keep
   it, so a "needs state" card that doesn't attack can be followed by another.)
6. **Streak tag.** If the card's tag is the same as the last card's, the streak bonus applies (Fire: +1 attack;
   Frost: their next attack 2 smaller, below; Arcane: draw 1). Every card sets the last tag (a card without one
   clears it).
7. **Dice.** N six-sided dice are added to attack.
8. **Turn bonuses.** "Pack": more if an attack card came before this turn. "Kin": more for each card of its tribe
   played before it this turn.
9. **Swap.** If the last card set the swap flag, attack and block both become their sum (Bear's "both").
10. **Attack bonuses**, only if attack > 0: permanents' flat attack, tribe bonus, cheap-card bonus (cost 0-1),
    tag bonuses (Holy, spell, Shadow), the Fire streak, a bonus against a named class, this turn's mark, a one-shot
    fury (used up). Then their **weaken** on this side comes off (and is used up).
11. **Defence chain.** A card that defends (block, any miss, or a counter) after another defence card in a row:
    the same kind again gives +1 block; a different kind gives 1 ignore for this turn. Any other card breaks the
    chain.
12. **Block.** Permanents' block bonus is added to a card with block; permanents may also give block on each attack
    card. Block goes into the side's pool.
13. **Their trap.** If this card attacks and the other side has a trap set, the oldest springs: it may make the
    attack 0, hurt the attacker, poison them, weaken the attack, or take energy from their next turn.
14. **Swings.** If attack > 0: one swing (or N for a multi-swing card); a permanent may add an extra small swing to
    every attack card; another may add a spell swing to cards of cost 2+. Permanents may make each attack weaken
    their next attack, or draw on the turn's first attack.
15. **Invoke.** An invoker (Judgement) calls the slot card's stronger effect without removing it (its own swing,
    mending, energy, draw, daze or turn bonus). With no slot card it is a plain 3 attack.
16. **Slots and traps.** A slot card replaces the side's current one of its kind (the old one goes to the discard).
    A trap is set face down.
17. **Everything else on the card**, each simple: feed the companion; mark this turn's attacks; free attack cards;
    make every swing this turn unmissable (those already sent too); remove the other side's newest permanent; mend;
    next card free; weaken all incoming this turn; pierce on every swing this turn (those already sent too);
    immune to every swing this landing; add misses of each kind; saved once; spikes (thorns this landing); fury;
    clear weaken on yourself; clear poison on yourself; bring back the last exhausted card; poison them (replaces
    any poison they have, it does not add); spender's poison, weaken or pierce per point; add to the counter (a
    permanent may add 1 more on attack cards); weaken their next attack (the largest wins, it doesn't add); the
    Frost streak's 2 more; daze (the largest wins); surge; hold block; lose life; gain energy; set the swap flag;
    draw (more with a tribe card played this turn); bring back the last discarded card.
18. **Permanents.** The card enters play; a duration starts (a spender's duration can grow per point).
19. **Turn counts.** Attack cards played this turn, and each tribe's count, go up.
20. **Steal.** A steal card plays a random card of the other player's deck as if it were yours, free.
21. If the card cost life and life is now 0, the match ends.

The card then goes to the permanents (if it stays), to the exhausted pile (exhaust), or to the discards.

## Swings land

At the end of a player's turn, each swing the other side sent last turn lands on them, oldest first:

1. **Amount.** The swing's number from when it was played. An execute swing becomes at least its number if the
   target's life is at or below it then. Permanent "weaken all incoming" and this turn's weaken come off.
2. **Miss?** Immune: miss. An unmissable swing skips the rest of this step. A spell uses up a counter; a melee swing
   uses up a dodge; either kind uses up an evade.
3. **Hit.** If the amount is above 0: a shatter swing empties block first. Ignore comes off first (and is used up).
   Then block soaks the rest, point for point; pierce N treats block as N smaller; burn goes through all of it. What
   is left comes off life.
4. **On a hit** (any swing that wasn't missed and had an amount): the attacker loses thorns (from permanents and
   this turn's spikes). A poisoning swing sets the target's poison. If damage got through: the target's state ends;
   a draining swing mends the attacker by what got through; a permanent may mend the attacker on each hit.
5. After all swings: the swing list is cleared; "hits taken" is kept for Reckoning-like cards; ignore resets. The
   target is checked for defeat first, then the attacker (thorns).

## Hidden information and fair play

- **The log.** A match is a public string: the draft's picks, then each turn's plays, each play a single character
  naming a card's place in its owner's deck (`123456789abcdefghijk`, so a deck holds 20 cards at most), and "." ending
  a turn. Every client plays the same rules on the same log, so life, block and energy agree everywhere and no
  client can change them.
- **Orders and dice.** A deck's order is a Fisher-Yates shuffle whose random numbers come from hashing
  `number/salt/match` with the position. A reshuffle adds `#n`. Dice hash both salts, the turn and how many dice were
  rolled before.
- **Hands.** A client knows its own hand (it can work out its own draws) and only the size of the other's.
- **The check.** When the match ends, both numbers are revealed, every client replays the log with both decks known,
  and a card played that was not in that player's hand at the time is caught.
- **Collections** live on each player's own machine. The game does not try hard to stop edits and never refuses a
  match over them. Planned: a deck that plainly holds what its player can't have is marked "Wild" for the other
  player to see; near-misses never are.

## Decks

- The **core** is 10 to 20 cards. A class card goes in as an extra card until the core holds 20; then it takes the
  place of a base attack or base block card (whichever there are more of). Taking one out puts a base card back only
  at 10.
- **Copies:** up to 4 of a common card (cost 0-2), 2 of a rare card (cost 3+), 1 of an exhaust card. Base cards: as
  many as fit.
- A good first shape is **4 attack / 4 defence / 2 ability**; aggressive decks go 5/3/2, setup decks 2/5/3.
- The draft's cards go on top of the core for that match.

## Progression

- Finishing a match gives progress currency:

  | | lost | won |
  |---|---|---|
  | against the computer | 1 | 2 |
  | against a player | 2 | 3 |
  | the day's first win | | +2 |
  | a match given up | 0 | |

- A class's 40 cards unlock in a fixed order. The first 3 are free. Card n (after those) needs
  `min(i, 5) x 2 + max(0, i - 5) x 3` in total, where `i = n - 3`: the next five come every 2, the rest every 3.
- A locked card shows only its goal and progress, never what it does.
- Nothing is ever lost: drafted cards go home, currency only goes up.
- Reaching the theme's top level (60) gives gilded versions of your class cards: looks only.
- Earned cards for the draft pool come from the theme's world (defeating creatures, as the Field Guide counts them).

## Class mechanics, as templates

Each class is one mechanic plus 40 cards built on it, mostly costing 0-3. The mechanics, without their theme:

| Template | Rule | Used by |
|---|---|---|
| **Slot and invoker** | one slot card in play; invoker cards call its stronger effect without removing it | Paladin: Seal and Judgement |
| **Mode slot** | one in play at a time; it changes the numbers of tagged cards (better, or a cost tax) | Paladin Aura, Hunter Aspect, Mage Armor, Priest Shadowform, Druid Form |
| **Companion** | one in play; it sends a swing at the start of each of your turns; command cards make it swing now; feed cards grow it | Hunter: pet |
| **Hidden reaction** | set face down; springs on the other side's next attack card | Hunter: traps |
| **Builder and spender** | builder cards add to a counter (5 at most, kept across turns); spender cards take it all for a bigger effect per point and can't be played at 0 | Rogue: combo points and finishers |
| **State and openers** | a state cards turn on; strong cards need it; attacking or being hit ends it | Rogue, Druid: Stealth |
| **Weapon coating** | a permanent that makes every hit of your attack cards poison | Rogue: blade poisons |
| **Streak** | the same tag twice in a row gives the second a bonus | Mage: schools |
| **Momentum** | more for each attack card already played this turn | Druid: Ferocious Bite |
| **Life for power** | cards cost life instead of, or as well as, energy | Warlock: Life Tap |
| **Slots by element** | permanents tagged with one of four elements; one per element in play, a new one replaces the old; they don't use the general permanent places; all four out at once gives +1 energy each turn; cards that grow with the count out, and one that cashes them all in | Shaman: totems (and shocks, one a turn, stronger with their element out) |

Planned for the classes not yet at 40: Warrior **Rage** (a counter built by hitting and being hit, spent instead of
energy) and **Stances** (a mode slot); Shaman **Totems** (up to four slot cards, one per element, each acting every
turn); Warlock **Soul Shards** (a counter from exhausts and finished poisons, spent to summon), several demons at
once and **sacrifice** cards that spend a demon in play.

Every class also has a way past 3 energy (surge, a free next card, a permanent that gives energy each turn), so
its 4s and 5s get played.

## The computer opponent

Plain on purpose. For each card it could play, it replays the log with that card added and its turn ended (so the
player's swings land on it), and scores the result: swings met, its own swings sent, life mended, permanents and
slots early, minus harm to itself. A card that wins comes first. Nothing it is sure of scores below ending the
turn. It never sees the other side's hand, deck or face-down traps: the card it is weighing is replayed "blind" to
traps.

## Balance

Two tools, both in `tests/`:

- **The budget** (`tinderbox_budget.py`, writes [budget.md](budget.md)). A card of cost c may give `2 + 3.5c`
  points. Each effect has a price: 1 per attack point, 0.9 per block point, 2.5 a card drawn, 3 an energy, 2.5 a
  miss; a permanent's effect counts for 4 turns or its duration; a card with a condition gets a smaller budget.
  Over 130% or under 75% means worth a look, not wrong.
- **The grid** (`tinderbox_grid.py`, writes [grid.md](grid.md)). Every deck plays every other deck, both seats, as
  the computer opponent, and the report gives each deck's and each card's win rate, who went first, and how long
  matches ran. Targets: no deck far outside 35-65%, the first player near 50%.

The budget is the first look and the grid is the judge: a card can be on budget and still win too much when its
effects work together. Fun comes first (big moments are welcome), on a fair floor these two keep.

## Planned systems

Written down, not built (see [cards.md](cards.md) for detail):

- **Stores and coin** ([mercenaries.md](mercenaries.md)): named counts kept from turn to turn for the match (coin,
  finds, and class counters), coin from commerce cards, income, and a shared Market both players' income follows.
- **Mercenary bands**: creature sub-decks with a Kin rule, and borrowed skills (one-off versions of other classes'
  effects) as commons.
- **Field cards**: one card in the middle that changes the rules for both players for a turn or two, or until
  cleared.
- **Secret classes**, unlocked outside the normal road.
- **Boss challenges**: a raid-hard computer opponent with its own deck, more life and phases, which drops its card.
- **The Wild mark** for decks that plainly hold what their player can't have.

# Tinderbox: the rules

Tinderbox is the HUD's card game. Two players each have a Stronghold and a deck, and take turns playing cards to
bring the other's Stronghold down. You can play a friend in your party, or the Target Dummy on your own.

The rules below are the ones the code plays (`ControllerCam_HUD_Cards/Duel.lua`). The card list is in
`DuelCards.lua`, and the class design is in [cards.md](cards.md).

## The numbers

| | |
|---|---|
| Stronghold | 40 each |
| Energy | 3 a turn. The first turn of the match: 2 for the player who goes first, 4 for the other on theirs (going first then wins about half the time) |
| Hand | 5 to start, drawn back up to 5 each turn (the second player draws to 6 on their first turn) |
| Deck | your core of 10 to 20, plus what you take in the draft (up to 5) |
| Turn time | 45 seconds, practice too. Out of time, the turn ends; twice running, the match is given up |
| Match length | 40 turns; then the higher Stronghold wins, equal is even |
| Lasting cards | 3 in play at most, plus one Seal and one Aura |

## A turn

1. **Your turn begins.** Your block from last turn falls away (unless a card holds it). Poison on you ticks.
   Your Lasting cards act: mending, block, a pet's swing. You get your energy and draw up to five.
2. **You see what is coming.** The other player's swings from their last turn are on their way to you, in the open:
   each one's number, and whether it is a melee swing or a spell. The window adds them up ("Incoming 12, 2 swings")
   and tells you what ending your turn now would cost ("End your turn now: 8 blocked, 0 missed, you take 4").
3. **You play cards.** Each card costs energy (0 to 5). Defence cards meet the swings coming at you. Attack cards
   send swings of your own. Lasting cards stay in play.
4. **Your turn ends.** The swings coming at you land, against everything you put up this turn. Then it is the
   other player's turn, with your swings on their way to them.

So every attack gets an answer: the player it is aimed at always has a full turn to see it and meet it.

Two presses are hard to take back, so the window asks first. Ending your turn while a card in your hand could
still be played, and giving a match up, each need a second press of the same button within 4 seconds.

## The table

What the window shows, and where, so a player can follow a match without reading a log.

| Where | What |
|---|---|
| Header, right | whose turn it is, the seconds left and an hourglass that runs out; red, with a sound, for the last 10 |
| Bottom left | you: Stronghold bar and number, block as a shield and its total, energy, cards in play as icons with their turns left, what is coming at you, your piles |
| Top right | the other player, the same |
| Beside each | the player as their own character. A card played is an attack, a spell or a guard; a swing that lands is a blow. A creature card brings its creature out for the attack. The winner cheers, the loser falls |
| Middle | the cards played: yours from the left, theirs from the right, with what each did under it. A card they play is shown large for a moment |
| End of each lane | a running total where the cards are, so the table is read in the middle. At the end of theirs: "Incoming 12" (and the swing count), what your block stops, and on your turn what ending it now costs: "You take 4". At the end of yours: "Sending 8" and what they hold against it (their block, dodges, "Every attack misses"). The frames keep their own figures. The cards come first: where the row leaves too little room the totals are narrower, and left out under that |
| Top middle | their hand, face down |
| Bottom middle | your hand, held as a fan: the picked card large and raised, the rest smaller. Small and dim while it is not your turn |
| Top left, your turn | what ending the turn now costs: "End turn: you take 4", and what your block and dodges stop |

Energy reads **left / this turn's total**, with what of the total is extra: `1/4 (+1)`. A turn that starts with 3 and
plays a card that gives 1 reads `4/4 (+1)`; a turn short of energy reads `(-1)` in red.

A card in your hand shows its number **as it would be if played now**: green when something makes it more (a Seal,
a chain, a totem), red when something makes it less.

Block is said once, as its total with what a chain added: `+5 block (+1)`.

When a match ends, the result stays on the table for a moment (any button moves on), then the pre-game window is
back with the result at its top.

## Attacks: swings

An attack card does not hit when you play it. It sends a **swing**, and the swing lands at the end of the other
player's next turn. When it lands:

1. **Misses first.** Divine Shield makes every swing miss. A **dodge** makes the next melee swing miss, a
   **counter** the next spell, and an **evade** the next swing of either kind.
2. **Then ignore.** Damage ignored this turn (from a defence chain) comes off.
3. **Then block.** Block soaks the rest, point for point. **Pierce** goes through some block, **burn** goes through
   all of it, and **shatter** breaks all block first.
4. **Then the Stronghold** takes what is left.

A swing keeps the number it had when it was played, bonuses included. Some things are decided when it lands:
Execute and Hammer of Wrath check the Stronghold then, thorns hurt the attacker then, and mending on a hit happens
then.

Spells are the class's spells (Fireball, Shadow Bolt, the Paladin's Holy cards, Judgement) and a few creature
cards (whelps' fire, Soul Drain). Everything else is melee.

## Defence

| Kind | Cards | What it does |
|---|---|---|
| Block | Guard, Holy Shield, Blessing of Sacrifice | soaks damage, point for point, this turn |
| Dodge | Divine Protection (any), Blessing of Protection (melee), Divine Shield (all) | a swing misses entirely |
| Counter | Counterspell, Fear Ward, the wards | a spell misses |

**Defence chains.** Play defence cards back to back for a small bonus:

- the same kind again (block then block): **+1 block**
- another kind (dodge then block): **ignore 1 damage** this turn

Any other card in between breaks the chain.

## Other effects

| Word | Meaning |
|---|---|
| Lasting | stays in play and works every turn; 3 at most. Some run out: Renew, Rejuvenation, Tranquility (3 turns), Blessing of Light, Lightwell (4), Stoneskin Totem (5). The card says how long, and the side shows the turns left |
| Seal | the Paladin's: one at a time; a new Seal replaces the old |
| Aura | the Paladin's: one at a time |
| Judgement | makes your Seal act at full strength, and the Seal stays (Forever's rule). With no Seal: 3 attack |
| Once a match | gone after you play it (Redemption brings the last one back) |
| Mend | your Stronghold heals, never past 40 |
| Poison | their Stronghold loses some at the start of each of their next turns; block does not stop it |
| Daze | they start their next turn with less energy |
| Chill | their next attack is weaker |
| Surge | you start your next turn with more energy |
| Thorns | an attacker loses that much for each of their swings that hits you |
| Draw | take cards from your draw pile; when it runs out, your discards are shuffled into a new one |
| Divine Intervention | if your Stronghold would fall, it stays at 1, once |
| Stealth | Prowl, Stealth or Vanish puts you in it. Ambush, Cheap Shot, Garrote, Sap, Premeditation, Ravage and Pounce can only be played from Stealth. It lasts across turns until you play an attack card or a hit gets through to you; cards that don't attack keep it |
| Combo points | the Rogue's: builders (Sinister Strike, Backstab, Gouge, Ambush...) add them, 5 at most. They stay across turns until a finisher spends them all |
| Finisher | the Rogue's Eviscerate, Slice and Dice, Rupture, Kidney Shot, Expose Armor: stronger for each combo point; can't be played with none |
| Totem | the Shaman's: one of each element in play at once (Earth, Fire, Water, Air); a new one of an element replaces the old. They last 5 turns (the Elemental Totems 3), don't take one of the three Lasting places, and act at your turn's start. With a totem of all four elements out, you get 1 more energy each turn |
| Shock | the Shaman's Earth, Flame and Frost Shock: one a turn; each does more while its element's totem is out |
| Totemic Recall | takes every totem of yours out of play: mend 2 and 1 energy for each |
| Weapon | the Shaman's Rockbiter, Frostbrand, Flametongue and Windfury Weapon: in the Aura place, one at a time |
| Blade poison | the Rogue's Instant and Deadly Poison: Lasting; your attack cards' hits poison them for 2 turns (spells don't carry it) |
| Pet | the Hunter's: one in play at a time; it swings at your turn's start. Kill Command-style cards (Intimidation, Bestial Wrath) make it swing now |
| Trap | the Hunter's: set face down, one at a time. The other player sees only "a trap". It springs on their next attack card |
| Aspect | the Hunter's Aura: one at a time |
| Form | the Druid's Aura: Cat Form or Bear Form (or Moonkin Form). Cat cards and bear cards do more in their form |
| Combo | Ferocious Bite: more for each attack card played before it this turn |
| School | the Mage's cards are Fire, Frost or Arcane. The same school twice in a row: Fire +2 attack, Frost chills 2 more, Arcane draws 1 |
| Armor | the Mage's Aura: Frost, Ice or Mage Armor |
| Shadowform | the Priest's Aura: Shadow cards +3, Holy cards cost 1 more |
| Free card | Inner Focus or Presence of Mind: your next card costs 0. Rapid Fire: your next 2 attack cards cost 0 |

## Your deck

Your **core** is 10 to 20 cards: Strikes, Guards and your class's cards. You start with four Strikes, four Guards and
your class's two. A good first shape is **4 attack / 4 block / 2 ability**. An aggressive deck might go 5/3/2, and
a deck that sets up big plays might go 2/5/3. The deck tab shows your current shape.

- A class card goes in as an extra card until the core holds 20; at 20 it takes the place of a Strike or a Guard,
  whichever you have more of. Taking one out leaves the core as it is while it holds more than 10; at 10 it puts a
  Strike or a Guard back.
- Copies by rarity: up to **4** of a common card (cost 0-2), **2** of a rare card (cost 3 and up), **1** of a
  once-a-match card. A Rogue might run Sinister Strike x4 and Ambush x2.
- Up to **6 band cards** (kobolds, gnolls, troggs), of any bands. Kin counts only a card's own band, so a deck
  does most with one band.
- On top of the core: the cards you take in the draft.

## The draft

Each player brings 5 creature cards (earned by defeating creatures, as the Field Guide counts them). A player who
has chosen fewer than 5 gets random creature cards for the rest, for that match only, one of them always a Goblin
trade card, so a new character has coin to play with from the first match. Both
players pick from the pool in snake order (A, B, B, A, A, ...), the player who goes second picks first. Every card
goes home with its owner after the match.

## Embers and the class road

Every match finished gives **Embers**:

| | lost | won |
|---|---|---|
| the Target Dummy | 1 | 2 |
| a player | 2 | 3 |
| the day's first win | | +2 |
| a match you gave up | 0 | |

Embers unlock your class's 40 cards in a fixed order (the class road). The first three are yours from the start,
the next five come every 2 Embers, and the rest every 3. Each card up to 51 Embers also comes with your level, at
its Embers plus 9 ("Earn 12 Embers, or reach level 21"), read from the game: a lost save loses nothing levelling
earned. A card you have not earned shows only what it takes, never what it is. Nothing is ever lost: drafted
cards go home, and Embers only go up.

## Where cards come from

Unlocks add, they never gate. Someone may make a character just to play Tinderbox: a new level 1 character plays
full matches straight away, solo and at a party table, with Strikes, Guards, three class cards and a draft fill
that holds coin. Time in the world adds more on top, so a player who levels has more toys when they come back.

Every unlock comes from the game's own record of you, never from another HUD game: defeats (as the Field Guide
counts them), standing with the game's factions, quests done, and your level. Creature cards and band cards come
from defeating their kind, Mrglcoin from 5 murlocs, the Goblin trade cards from mechanical foes or standing with
the goblin towns, and class cards from Embers or level.

The window says this itself, on the **Your deck** tab: "Embers unlock your class cards, one after another. Next
one in 2." and what a match gives. After a match the result reads "+2 Embers, next class card in 3".

## Fair play

Each HUD keeps its own deck. A match begins with a sealed exchange: each side commits to a number for its deck's
order, and neither side chooses its own order or knows the other's. The match is a public log that every HUD plays
by the same rules, so the numbers are the same everywhere. When the match ends, both numbers are shown and every
play is checked against the deck it came from.

Collections are kept on each player's own computer, so a player could edit theirs. Tinderbox doesn't try hard to
stop that, and never refuses a match over it. (Planned: a deck that plainly holds cards its player can't have gets
marked **Wild** for the other player to see; near-misses never do.)

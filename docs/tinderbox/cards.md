# Tinderbox: class cards and the common pool (design, for a pick)

Status: proposed 2026-12-10. Nothing here is built. The user picks the class mechanics first; cards come after.

What the user set (2026-12-10):
- Every class gets its own flavour: one mechanic each, then cards built on it. At least 40 class cards per class to
  start (60 later is fine).
- Class cards unlock by playing Tinderbox, against the Target Dummy or anyone. Not by level.
- Reaching level 60 gives gilded editions of your class cards (gold trim, a shine): looks only.
- Costs run 0 to 5 energy, most cards 0 to 3. Some ways to get more energy, so the 4s and 5s get played.
- Card kinds: Attack, Block, Draw, Discard, Evade, Rend, damage over time (Bleed, Poison). Exhaust: strong cards that
  leave the match once used.
- Colours: one per class; the common pool in the four suits of the poker deck (Alliance, Horde, Scourge, Goblin),
  never confused with a class colour.
- Liked, keep: the shared draft, a gimmick per class, Divine Shield once a match.

## Keywords (the rules every card is written in)

Each keyword is one rule, written the same on every card, so a player learns it once. The window's caption under a
played card and the callout on the side it hit use the same words.

| Keyword | Rule | Notes |
|---|---|---|
| **Attack N** | N damage; their block takes it first, the rest hits their Stronghold | as now |
| **Block N** | soaks attacks until the start of your next turn | as now; the window shows it as a shield by the bar |
| **Draw N** | draw N cards | as now |
| **Discard N** | you discard N cards of your choice (a cost: "Discard 1: Attack 9") | a move of yours, as a play is |
| **Make them discard** | a random card of their hand, picked by the shared dice | no new message: their HUD discards the card the dice name, the other HUDs count one fewer, and the end-of-match check proves it |
| **Evade** | the next attack against you misses, whatever its size | one at a time |
| **Rend** | this attack ignores block | today's "goes through all block"; **Pierce N** for part of it |
| **Bleed N** | they lose N at the start of each of their next 3 turns; Bleeds add up | physical (Warrior, Rogue, Druid in Cat Form, Horde) |
| **Poison N** | they lose N at the start of their turn, then N-1, down to 0 | nature (Rogue, Hunter, Scourge) |
| **Burn N** | they lose N at the start of their next turn, twice as much if they have no block | fire (Mage, Warlock, Goblin) |
| **Lasting** | stays in play and works every turn; 3 at most per side | today's banners; the window lists them by your side with what each does |
| **Exhaust** | gone for the rest of the match once played | today's "once a match" |
| **Surge N** | you start your next turn with N more energy | as now |

Energy stays 3 a turn. More comes from Surge, from each class's own source (below), and from Goblin cards.

## Class mechanics (pick these first)

One mechanic per class, shown as a small counter by your Stronghold bar when the class has one. Names come from the
game's own spells (its name and icon in the player's language, through the client), so card names need no
translation; only the keyword words do.

| Class | Colour (the game's) | Mechanic | How it plays | Its energy source |
|---|---|---|---|---|
| **Warrior** | tan | **Rage**: +1 when an attack of yours lands, +1 when their attack reaches your Stronghold (10 at most). Rage cards cost Rage, not energy. **Stances** (Lasting, one at a time) change how Rage comes: Battle (from your attacks), Defensive (from hits taken, and block cards +2), Berserker (+1 Rage on every card, you take 1 more damage) | take a beating, hit back harder | Rage itself (Bloodrage: lose 3, gain 3 Rage) |
| **Paladin** | pink | **Seal and Judgement**: one Seal in play (Lasting). Judgement cards call the Seal's effect at full strength without using it up (Forever's rule). **Divine** cards once a match (Divine Shield, Lay on Hands, Divine Intervention) | set the Seal, then judge with it | Divine Favor (Surge 2, Exhaust) |
| **Hunter** | green | **Pet**: a companion in play with its own health (it takes hits only from cards that name it). It attacks at the start of your turn; command cards make it act now (Kill Command), mend it, or switch it (a wolf bleeds, a boar blocks, a cat strikes twice). The pet stays until it is replaced or removed. **Beast Mastery** cards grow with the pet in play (Bestial Wrath, Spirit Bond, Feed Pet, Intimidation are the first of these; more to come). **Traps**: set face-down, sprung by their next attack | your pet keeps pressure; traps punish their turn | Rapid Fire (your next 2 attacks cost 0) |
| **Rogue** | yellow | **Combo points**: most Rogue cards add 1 (5 at most). **Finishers** spend all of them (Eviscerate: Attack 4 per point; Slice and Dice: Lasting, +1 attack per point for 3 turns). **Stealth**: Stealth and Vanish put you in it; Ambush and Cheap Shot can only be played from it. It lasts across turns until you attack or a hit gets through, so a card in between that doesn't attack keeps it | build points cheap, cash them in | Adrenaline Rush (Surge 2) and Cold Blood (next card's cost is 0) |
| **Priest** | white | **Light and Shadow**: Holy cards shield and mend; Shadow cards drain and Poison. **Shadowform** (Lasting) makes Shadow cards hit harder and Holy cards cost 1 more. **Ward**: Power Word: Shield gives block that does not fall away until broken (one Ward at a time) | stay alive, or turn dark and drain | Inner Focus (next card costs 0) |
| **Shaman** | blue | **Totems** (built: 40 cards): one per element in play (Earth, Fire, Water, Air), 5 turns each (the Elemental Totems 3), a new one of the same element replaces the old; they don't use the three Lasting places. All four out: +1 energy each turn. Chain Lightning and Chain Heal grow with every totem out; Totemic Recall cashes them all in (mend 2, energy 1 each). **Shocks** (Earth, Flame, Frost): one a turn, stronger with their element's totem out. **Weapons** (Rockbiter, Frostbrand, Flametongue, Windfury) in the Aura place | set the totems, then bolt | Fire Elemental Totem (6 a turn for 3 turns), Bloodlust, Reincarnation |
| **Mage** | light blue | **Schools**: Fire, Frost, Arcane. Two cards of one school in a row give the second a bonus: Fire adds Burn, Frost makes their next attack 3 smaller, Arcane draws a card. **Arcane charges** (from Arcane cards, 4 at most) raise Arcane damage and cost | chain one school, or switch to answer them | Evocation (Surge 3, Exhaust) and Mana Gem (Lasting, once: +2 energy) |
| **Warlock** | purple | **Life for power**: many cards cost Stronghold health instead of energy. **Soul Shards**: you gain one when you Exhaust a card or a Burn/Poison of yours finishes; shards summon demons (Lasting: Imp, Voidwalker, Succubus, Felhunter) and feed big spells. **Demons stay** (the user's wish, 2026-12-11): a Warlock can keep several demons out at once ("zoo"), and **sacrifice** cards (Demonic Sacrifice, Soul Link, Health Funnel) spend a demon in play for a big effect. **Curses** (one on them at a time) | spend your own life to bury theirs | Life Tap (lose 3, gain 1 energy, as now) |
| **Druid** | orange | **Forms**: one at a time (Lasting, changing it costs 0 or 1). Bear: block cards +3 and your attacks give block. Cat: combo points as a Rogue's, and Bleed. Caster (no form): heals over time and nature attacks; Moonkin later. Cards marked with a form are stronger in it | shift to what the turn needs | Innervate (Surge 2) |

## The common pool: four suits

Cards anyone can earn and draft, by adventuring (the creature sets are folded into the suits) and by Tinderbox play.
Each suit has a way of playing, so a deck can lean into one.

| Suit | Colour | Plays like | Creature sets folded in |
|---|---|---|---|
| **Horde** | crimson | aggression: Attack, Bleed, Rend, Rage-like bonuses for attacking twice | the pack (beasts), giants, bandits |
| **Alliance** | deep navy and silver | order: Block, Lasting banners, mending, Draw | dragonkin, murlocs (a Lasting warband) |
| **Scourge** | black frame, toxic green glow | attrition: Poison, raising cards from your discards, Exhaust for value, making them discard | the undead, demons |
| **Goblin** | verdigris (copper gone teal), brass rivets | tricks: dice, energy, Draw and Discard, explosives that hurt you too | goblin works, elementals |

**Never confused with a class.** Class cards have a frame in their class colour and the class crest in the corner.
Suit cards have a dark frame (iron, or bone for the Scourge) with the suit's colour only in the gem and the emblem
(the Horde and Alliance crests, a skull, a gear). The shape tells the kind before the colour does. The suit colours
sit away from the class colours: no class is crimson, navy or teal, and the Scourge green is darker and stronger than
the Hunter's pale green, on black. The poker deck keeps its own two-colour faces; only Tinderbox uses these four.

## Forty cards a class: the shape

The same shape for every class, so classes stay even and each set teaches its mechanic in order.

| Cost | Cards | | Role | Cards |
|---|---|---|---|---|
| 0 | 5 | | attacks | 12 |
| 1 | 13 | | defence (block, evade, mending) | 8 |
| 2 | 11 | | the mechanic's builders and spenders | 8 |
| 3 | 7 | | draw, discard, energy | 6 |
| 4 | 3 | | Lasting | 4 |
| 5 | 1 | | Exhaust (the big ones, Divine Shield's kind) | 2, plus some Exhaust among the rest |

36 of 40 cost 0 to 3. The 4s and 5s are the class's showpieces (Shield Wall, Lay on Hands, Pyroblast, Hurricane...).

## Earning class cards by playing

- **Embers.** Every finished match gives Embers: against the Target Dummy 1 (2 for a win), against a player 2 (3 for
  a win), and 2 more for your first win of the day. A match given up gives none.
- **The class road.** Your class's 40 cards come in a fixed order, about one every 3 Embers (40 cards in about 60
  practice matches, fewer against players). The first ones teach the mechanic (a Rogue gets a builder, then a
  finisher, then Stealth). At some steps you choose one of two cards, and the other comes later.
- **Your deck.** You build it: up to 10 class cards you own, filled to 15 with Strikes and Guards, plus the draft.
  (Today the deck is fixed: 4 Strikes, 4 Guards, 2 class cards.)
- **Level 60.** Your class cards turn gilded: gold trim and a slow shine, in the window and when played. Nothing else
  changes. Later, a single card could also turn gilded after you play it 50 times.
- **Nothing is ever lost.** Cards are never wagered; the draft lends and always returns. If a way to lose cards ever
  comes in, finishing the card's goal again brings it back.
- Earned per character, kept in saved variables. Every HUD can check a deck against the class road (a card in a deck
  must be one its Embers could have earned), the same "as their HUD reports" trust as the boards.

## What it takes

1. **Rules engine** (Duel.lua): the keywords above (Evade, Bleed, Poison, Burn, Discard, forced discard by dice,
   Surge from cards), counters by the bar, Lasting at 3 most. Medium.
2. **One class end to end** to prove the shape: Rogue (combo points are the simplest new counter) or Paladin (Seal
   and Judgement is half built). Its 40 cards, its counter in the window, the dummy playing it. Medium.
3. **Embers, the class road and deck building** (a deck screen in the same window). Medium.
4. **The other eight classes**: each a mechanic and 40 cards. Pet and Traps (Hunter) and Totems (Shaman) need the
   most window work; Traps also need a face-down move in the protocol. Large, in class-sized pieces.
5. **The four suits**, with the 27 creature cards re-coloured into them and new suit cards. Medium.
6. **Art pass** (Fable): suit frames and emblems, class crests, gilded trim, counters. Medium.
7. Texts: card names come from the game's spell names; card words are built from the keywords, so a new card adds
   no new text unless it does something new.

## Later (the user's wishes, 2026-12-11; not built yet)

- **Boss challenges.** Challenge a boss from the game (a dungeon or raid boss) at the table, as another way to earn
  its card. Raid-tough on purpose: a boss has its own deck, more health, and phases, and takes many tries, the way
  a boss does for its loot. Beating it earns the card for good.
- **"Wild".** There is no way to stop someone editing their own saved collection, and the game shouldn't try hard.
  It stays forgiving: a match is never refused. But when a player's deck plainly holds what they can't have (a card
  of another class, more copies than the rule allows, more class cards than their Embers could have bought, a
  creature card the Field Guide has no kills for), the other player sees them marked **Wild**, and the match
  still plays. Near-misses (one Ember short, a card earned a moment ago) never mark anyone.
- **Gold, the Goblin suit's coin.** *Replaced on 2026-12-12 by coin kept between turns: see
  [mercenaries.md](mercenaries.md).* The first plan: a third thing to spend, only on Goblin cards: some Goblin cards make gold, others
  spend it (hire a mercenary for a turn, buy a card from the draft pool, bribe away their newest card in play). Gold
  does **not** carry over: like block, what you don't spend this turn is gone. That keeps it easy to balance and
  keeps the "spend it now" fun; a saving-up version (a strongbox Lasting card that keeps it) could come later as one
  rare card, not the rule.
- **Field cards.** A card played to the middle that changes the game for **both** players, good or bad: "Both
  players get 1 energy more for 2 turns", "No one can mend while this is out", "Every attack goes through 2 block".
  It lasts a turn or two, or until someone clears it. The fun is in the read: why would they give me energy too?
  They must have a plan for it. One field card at a time; a new one replaces the old. Likely as the Goblin and
  Scourge suits' big cards, and a few class showpieces.
- **Big moments first** (the user, 2026-12-11): fun comes first and a little imbalance is fine if it's fun, but
  balance stays critical. Every class and suit should have a few cards that make a big moment (Pyroblast,
  Lay on Hands, Master of Deception, Mind Control) for the player who loves those, a few combos for the player who
  loves building them, and a fair floor for the player who plays to win. The grid and the budget keep the floor.
- **Hunter pets and Warlock demons stay** (see the class table): a Warlock can keep several demons out and
  sacrifice them; Beast Mastery cards build on the pet in play.

## Your class, and secret classes (the user's wishes, 2026-12-11; not built yet)

- **Your class is your character's.** A Rogue plays the Rogue's cards. That stays the rule for the nine classes.
- **Secret classes** are rare and unlock outside the class road, from something done in the world. Once unlocked,
  a character can switch to one.
- **Switching** is in Tinderbox's settings: one portrait per class you have, in gold trim. The portrait is that
  class's card back, so the choice shows what your deck will look like.
- **The maker's key.** The game's maker gets every secret class at once (for testing, and because they're lazy).
  When the maker plays one, the other player is told so: "Unlocked by the maker of Tinderbox, who says so." This
  can only be a hidden switch in the maker's own settings: the addon's code is public, so nothing in it can tell
  the maker apart for sure. Anyone else who flips it gets the Wild mark instead.

| Secret class | How it might unlock (proposals, to check in Forever) | Its mechanic (sketch) |
|---|---|---|
| **Tinker** (goblin) | Friendly with a goblin town (Booty Bay, Gadgetzan, Ratchet or Everlook) | Engineering: gadgets with charges that run down, bombs, devices that can backfire on a die roll; pays in **gold** (see above), the goblin way |
| **Pirate** | Neutral with the Bloodsail Buccaneers (which costs goblin standing: Pirate and Tinker pull against each other) | Plunder: hits take gold from them; gold buys crew (Lasting) and cannon volleys, big swings that land a turn later than usual |
| **Warlord** (ogre) | Ogres defeated, as the Field Guide counts them | A Warrior with a companion: pick an **Ogre Brute** (hits hard, takes hits for you) or an **Ogre Shaman** (totem-like boosts); Rage as the Warrior's |
| **Death Knight** | The Scourge defeated, as the Field Guide counts them, or standing with the Argent Dawn | **Runes** of three kinds (Blood, Frost, Unholy): cards make one kind and spend another; runic power from spending, for combos. A **ghoul** that is meant to die: raise it cheap, sacrifice it for effects, raise it again |
| **Murloc** | Murlocs defeated, and the Murloc creature set complete | The Shaman-murloc deck as a class: tribe cards that grow with every murloc played this turn, murloc totems, a lot of noise |

No hurry on these: the nine classes come first.

## Open for the user

- The nine mechanics above: keep, change, or swap any.
- Deck building (up to 10 class cards, filled with Strikes and Guards): yes?
- Which class first: Rogue or Paladin?

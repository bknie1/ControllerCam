# Tinderbox: item cards (design, for a pick)

Status: proposed 2026-12-13. Built the same day: the nine Character cards (common cards, `D.GOODS`) and Troll
Sweat (the die table, `rollTable`). Still to build: Noggenfogger, the Mind Control Cap, the Dragon Gun, the Land
Mine, the Deviate Delight and the Grog, which need the misfire, the turned-round steal and the mine trap; and the
quest sources (for now every good is earned by defeats alone). The user asked for more items, starting with Troll Sweat
("we don't know what it's used for").

These are sixteen things from the original world, levels 1 to 60: vendor trash, quest leftovers, odd potions and
engineering gadgets that misbehave. Each one comes from the game's own record of the character, the same as every
other card (rules.md, "Where cards come from"): defeats of a kind as the Field Guide counts them, a quest done, or
standing with a faction. Nothing comes from another HUD game.

Two groups:

- **Character** (9): goes in your own core. Steady, middle power, about on budget.
- **Draft** (7): brought to the shared draft. Swingy: a die, a misfire, or a cost you pay later. Whoever drafts
  it takes the risk too.

Points use `tests/tinderbox_budget.py`'s prices: a card of cost c may give 2.0 + 3.5 c (Strike: 5 attack for 1).
A die's points are the average of its faces. "New rule" marks anything `DuelCards.lua` can't say today.

The wiki facts below are from warcraft.wiki.gg, one page read per item, in our own words. Each card gives its page.

## Character cards

### Murloc Eye

- **Wiki:** a poor-quality reagent that murlocs of about level 10 to 29 drop. In Classic it goes into Westfall Stew.
  On Forever it also goes into the Discolored Healing Potions and two quests (My First Real Potion, Wild Eyes).
  <https://warcraft.wiki.gg/wiki/Murloc_Eye>
- **Source:** defeat 10 murlocs (told by name, as the murloc set is).
- **Cost 0.** Draw 1. Counts as a Murloc for your Murlocs' Kin.
- **Fields:** `cost = 0, draw = 1, tribe = "murloc"`
- **Points:** 2.5 of 2.0 (125%). A little over; it gives nothing on its own.
- **Flavour:** It is still looking at you. It will be looking at you in the stew, too.
- **Icon:** `INV_Misc_Eye_01`

### Gnoll Paw

- **Wiki:** a quest item from the Riverpaw gnolls of Westfall, handed in for the Alliance quest Patrolling Westfall.
  Gone from retail since 4.0.3a; still in Classic and Forever. <https://warcraft.wiki.gg/wiki/Gnoll_Paw>
- **Source:** defeat 10 gnolls, or finish Patrolling Westfall.
- **Cost 1.** Attack 4. Gain 1 coin (the bounty).
- **Fields:** `cost = 1, attack = 4, gain = { coin = 1 }`
- **Points:** 5.0 of 5.5 (91%).
- **Flavour:** The Westfall Brigade pays by the paw. It doesn't ask whose.
- **Icon:** `INV_Misc_MonsterClaw_04`

### Large Candle

- **Wiki:** a quest item from the kobolds of Elwynn Forest (Kobold Miner, Tunneler, Geomancer, and Goldtooth).
  William Pestle in Goldshire wants 8 of them for the Kobold Candles quest: his family's Stormwind apothecary
  needs the wax. <https://warcraft.wiki.gg/wiki/Large_Candle>, <https://warcraft.wiki.gg/wiki/Kobold_Candles>
- **Source:** defeat 10 kobolds, or finish Kobold Candles.
- **Cost 1.** Block 2. Draw 1. Gain 1 find (for your kobold cards).
- **Fields:** `cost = 1, block = 2, draw = 1, gain = { finds = 1 }`
- **Points:** 5.8 of 5.5 (105%).
- **Flavour:** An apothecary wants the wax. The kobold wanted the light. You get to decide.
- **Icon:** `INV_Misc_Candle_01`

### Discolored Worg Heart

- **Wiki:** dropped by the worgs of Silverpine Forest (Bloodsnout Worg, Mottled Worg, Worg, and Gorefang). It goes
  to the Horde quest Wild Hearts, and on Forever into the Discolored Healing Potion.
  <https://warcraft.wiki.gg/wiki/Discolored_Worg_Heart>
- **Source:** defeat 15 worgs (told by name), or finish Wild Hearts.
- **Cost 1.** Mend 6. Your Poison ends.
- **Fields:** `cost = 1, mend = 6, cleanse = true`
- **Points:** 6 of 5.5 (109%; mend 5 until the fourth balance pass, 2026-12-13).
- **Flavour:** The potion it makes is the wrong colour. It works anyway.
- **Icon:** `INV_Misc_Organ_02`

### Bloodscalp Tusk

- **Wiki:** a quest item from the Bloodscalp trolls of Stranglethorn Vale, wanted for the Horde quest Hunt for
  Yenniku and the Warrior quest Cyclonian. <https://warcraft.wiki.gg/wiki/Bloodscalp_Tusk>
- **Source:** defeat 15 Bloodscalp trolls (by name), or finish Hunt for Yenniku.
- **Cost 1.** Attack 3. Bleed 1 (they lose 1 at the start of each of their next 3 turns).
- **Fields:** `cost = 1, attack = 3, sting = 1, stingTurns = 3`
- **Points:** 4.8 of 5.5 (87%).
- **Flavour:** Still sharp. The Bloodscalps never were ones for polishing.
- **Icon:** `INV_Misc_Bone_06`

### Ogre Tannin

- **Wiki:** found in a basket on a balcony in Dire Maul North; taking it brings a Gordok Bushwacker down on you. It
  dyes the Gordok Ogre Suit, the disguise from the quest The Gordok Ogre Suit.
  <https://warcraft.wiki.gg/wiki/Ogre_Tannin>
- **Source:** finish The Gordok Ogre Suit, or defeat 25 Gordok ogres (by name).
- **Cost 1.** Evade (the next attack on you misses). Block 2.
- **Fields:** `cost = 1, evade = 1, block = 2`
- **Points:** 4.8 of 5.5 (87%).
- **Flavour:** One coat and you're ogre enough to walk past the guards. Don't talk.
- **Icon:** `INV_Potion_08`

### Bag of Marbles

- **Wiki:** a reward from the Alliance quest Gold Dust Exchange. Thrown, it lowers the target's chance to hit for
  10 seconds; 10 uses to a bag. <https://warcraft.wiki.gg/wiki/Bag_of_Marbles>
- **Source:** finish Gold Dust Exchange, or defeat 15 kobolds (so a Horde character can earn it too).
- **Cost 1.** Chill 4 (their next attack does 4 less). Draw 1.
- **Fields:** `cost = 1, chill = 4, draw = 1`
- **Points:** 4.9 of 5.5 (89%).
- **Flavour:** Ten of them. The kobolds traded their gold dust for this, and they think they won.
- **Icon:** `INV_Misc_Ammo_Bullet_01`

### Flask of Big Mojo

- **Wiki:** carried by the trolls of the Sunken Temple, levels 44 to 54. In Classic it goes into the Big Voodoo
  Pants and Big Voodoo Cloak. <https://warcraft.wiki.gg/wiki/Flask_of_Big_Mojo>
- **Source:** defeat 25 Atal'ai trolls (by name).
- **Cost 2.** Poison 2 for 3 turns. Draw 1.
- **Fields:** `cost = 2, venom = 2, turns = 3, draw = 1`
- **Points:** 7.9 of 9.0 (88%).
- **Flavour:** Ordinary mojo wasn't enough for the Atal'ai.
- **Icon:** `INV_Potion_12`

### Juju Power

- **Wiki:** a battle elixir worth 30 Strength for 30 minutes, the reward of the level 60 quest Winterfall E'ko.
  <https://warcraft.wiki.gg/wiki/Juju_Power>
- **Source:** finish Winterfall E'ko.
- **Cost 1.** Your next attack does 6 more.
- **Fields:** `cost = 1, fury = 6`
- **Points:** 5.4 of 5.5 (98%).
- **Flavour:** The furbolgs wouldn't explain it. They didn't need to.
- **Icon:** `INV_Misc_MonsterScales_11`

## Draft cards

### Troll Sweat

- **Wiki:** gray vendor trash that most trolls in Eastern Kingdoms and Kalimdor carry, in vials, 20 to a stack. It
  sells for 71 copper. The page gives no use, quest, recipe or description. Its icon is the one Flask of Mojo uses.
  <https://warcraft.wiki.gg/wiki/Troll_Sweat>, <https://warcraft.wiki.gg/wiki/Flask_of_Mojo>
- **Source:** defeat 10 trolls (by tribe name).
- **Cost 1.** No one knows what it does, so a die decides:
  - 1: it was only sweat. You lose 2, and Draw 1.
  - 2 or 3: Mend 5.
  - 4 or 5: Block 6.
  - 6: Attack 9.
- **Fields:** new rule: a **die table** (`rollTable`), one effect per face. Each face uses fields that exist
  (`hurt`, `draw`, `mend`, `block`, `attack`). Today `roll` only adds dice to attack.
- **Points:** about 4.8 of 5.5 (87%), the average of the faces.
- **Flavour:** The trolls keep it in vials. Nobody has asked why.
- **Icon:** `INV_Potion_15`

### Noggenfogger Elixir

- **Wiki:** Marin Noggenfogger's elixir from Gadgetzan, made of thistleshrub dew glands and Violet Tragan mushroom
  powder. Each drink does one of three things at random: turns you into a skeleton who breathes underwater, shrinks
  you, or lets you fall slowly. <https://warcraft.wiki.gg/wiki/Noggenfogger_Elixir>
- **Source:** Friendly with Gadgetzan (the goblin towns' standing the trade cards already read), or finish the
  Noggenfogger quests (Delivery for Marin).
- **Cost 1.** A die decides:
  - 1 or 2, temporary undeath: the last card of your discards back to your hand. Draw 1.
  - 3 or 4, world enlargement: you shrink. Evade. Draw 1.
  - 5 or 6, weightlessness: Block 6, kept through your next turn's start.
- **Fields:** new rule: die table (as Troll Sweat). Faces: `raise + draw`, `evade + draw`, `block = 6, hold = true`.
- **Points:** about 5.8 of 5.5 (105%).
- **Flavour:** You might be a skeleton. You might be small. You will be fine, probably.
- **Icon:** `INV_Potion_83`

### Gnomish Mind Control Cap

- **Wiki:** a gnomish engineering helm that tries to take an enemy humanoid's mind for 20 seconds. It can fail and
  do nothing, or backfire and put you under the target's control. Classic needs Engineering 215.
  <https://warcraft.wiki.gg/wiki/Gnomish_Mind_Control_Cap>
- **Source:** defeat 25 leper gnomes (by name; Gnomeregan).
- **Cost 2. Exhaust.** A die decides:
  - 1, backfire: a random card of **your** deck is played for **them**, free.
  - 2, it fails: nothing.
  - 3 to 6: a random card of their deck is played for you, free. Daze 1.
- **Fields:** die table (new rule); the good faces are `steal = true, daze = 1`; the backfire is new rule:
  `stealBack` (steal, turned around).
- **Points:** about 4.7 of 9.0 (52%). The budget prices `steal` low (Pickpocket sits at 67%, Mind Control lower);
  the grid should judge this one.
- **Flavour:** Two minds enter the cap. Check which one leaves.
- **Icon:** `INV_Helmet_49`

### Goblin Dragon Gun

- **Wiki:** a goblin engineering trinket that sprays fire in a cone for 10 seconds, and can explode at any point
  while you use it. When it does, it burns you and sends you running in circles.
  <https://warcraft.wiki.gg/wiki/Goblin_Dragon_Gun>
- **Source:** Honored with any goblin town (Booty Bay, Gadgetzan, Ratchet, Everlook).
- **Cost 2.** 3 swings of Attack 4, spells. Roll a die: on a 1 it explodes instead: no swings, you lose 6.
- **Fields:** `cost = 2, attack = 4, multi = 3, magic = true`; new rule: **misfire** (`misfire = { on = 1, hurt =
  6 }`: a die before the card acts; on that face the card does nothing but the hurt).
- **Points:** about 9.2 of 9.0 (102%): 12 on five faces in six, minus 6 on the other.
- **Flavour:** Point the end with the dragon on it away from you. Both ends have dragons.
- **Icon:** `Spell_Fire_FlameBolt`

### Goblin Land Mine

- **Wiki:** an engineering explosive that sits on the ground and goes off when a hostile creature comes near. It
  lasts one minute. <https://warcraft.wiki.gg/wiki/Goblin_Land_Mine>
- **Source:** defeat 25 Venture Co. goblins (by name).
- **Cost 2.** Trap: when they next play an attack card, they lose 10 (Rend: block doesn't stop it). If it hasn't
  gone off by the start of your turn after next, it goes off under you: you lose 4.
- **Fields:** `trap = "mine"`: new trap kind (the trap code already springs `explode` for 4); new rule: a **trap
  that runs out** and hurts its owner when it does.
- **Points:** about 7.4 of 9.0 (82%), counting it as going off on them most of the time. Traps are "special" to the
  budget script; the grid should judge it.
- **Flavour:** It will go off. The question is who's standing on it.
- **Icon:** `INV_Shield_08`

### Savory Deviate Delight

- **Wiki:** a dish of Deviate Fish. Eaten, it turns you into a ninja or a pirate for an hour (before patch 1.7 it
  had other effects, among them a fake death and a fear). Its text blames a stolen recipe from a pirate named
  Stinkbraid. <https://warcraft.wiki.gg/wiki/Savory_Deviate_Delight>
- **Source:** defeat 15 Deviate creatures (by name; the Wailing Caverns).
- **Cost 1.** A die decides:
  - 1 to 3, flip out: Evade. Attack 3.
  - 4 to 6, pirate: Attack 4. Take up to 2 of their coin.
- **Fields:** die table (new rule). Faces: `evade = 1, attack = 3` and `attack = 4, plunder = 2`.
- **Points:** about 6.5 of 5.5 (118%).
- **Flavour:** Stinkbraid wants his recipe back. You can tell him yourself.
- **Icon:** `INV_Misc_MonsterHead_04`

### Gordok Green Grog

- **Wiki:** sold in Dire Maul by Stomper Kreeg, only to a character the Gordok have made king (by defeating King
  Gordok). It gives 10 Stamina for 15 minutes and gets you drunk. <https://warcraft.wiki.gg/wiki/Gordok_Green_Grog>
- **Source:** defeat King Gordok (a boss; the Field Guide counts it).
- **Cost 1.** Block 5. Your next attack does 3 more. You start your next turn with 1 less energy.
- **Fields:** `cost = 1, block = 5, fury = 3, surge = -1`; new rule (small): a negative `surge`, to check that the
  engine and the window take it.
- **Points:** about 4.7 of 5.5 (85%).
- **Flavour:** The king drinks first. Then the king drinks second.
- **Icon:** `INV_Drink_03`

## All sixteen at a glance

| Card | Group | Cost | Effect | Source | Points |
|---|---|---|---|---|---|
| Murloc Eye | Character | 0 | Draw 1, counts as a Murloc | 10 murlocs | 125% |
| Gnoll Paw | Character | 1 | Attack 4, +1 coin | 10 gnolls / Patrolling Westfall | 91% |
| Large Candle | Character | 1 | Block 2, Draw 1, +1 find | 10 kobolds / Kobold Candles | 105% |
| Discolored Worg Heart | Character | 1 | Mend 6, Poison ends | 15 worgs / Wild Hearts | 109% |
| Bloodscalp Tusk | Character | 1 | Attack 3, Bleed 1 | 15 Bloodscalp trolls / Hunt for Yenniku | 87% |
| Ogre Tannin | Character | 1 | Evade, Block 2 | The Gordok Ogre Suit / 25 Gordok ogres | 87% |
| Bag of Marbles | Character | 1 | Chill 4, Draw 1 | Gold Dust Exchange / 15 kobolds | 89% |
| Flask of Big Mojo | Character | 2 | Poison 2 for 3 turns, Draw 1 | 25 Atal'ai trolls | 88% |
| Juju Power | Character | 1 | next attack +6 | Winterfall E'ko | 98% |
| Troll Sweat | Draft | 1 | die: lose 2 + Draw 1 / Mend 5 / Block 6 / Attack 9 | 10 trolls | ~87% |
| Noggenfogger Elixir | Draft | 1 | die: raise + Draw / Evade + Draw / Block 6 kept | Friendly, Gadgetzan | ~105% |
| Gnomish Mind Control Cap | Draft | 2 | die: theirs for you / nothing / yours for them. Exhaust | 25 leper gnomes | ~52% |
| Goblin Dragon Gun | Draft | 2 | 3 x Attack 4, misfires on a 1 (you lose 6) | Honored, a goblin town | ~102% |
| Goblin Land Mine | Draft | 2 | trap: they lose 10; unsprung, you lose 4 | 25 Venture Co. | ~82% |
| Savory Deviate Delight | Draft | 1 | die: Evade + Attack 3 / Attack 4 + take 2 coin | 15 Deviate creatures | ~118% |
| Gordok Green Grog | Draft | 1 | Block 5, next attack +3, 1 less energy next turn | King Gordok | ~85% |

## What it would take

- **Die table** (`rollTable`): one effect per face of the shared die. Troll Sweat, Noggenfogger, the Mind Control
  Cap and the Deviate Delight use it. The window says each face before the roll, so the player knows the odds.
- **Misfire**: a die before the card acts; on the named face it does nothing but hurt you (Dragon Gun).
- **Steal turned around** (`stealBack`): a random card of your deck played for them (the Cap's backfire).
- **Mine trap**: a new trap kind for 10 that ignores block, and a trap that runs out after a turn and hurts its
  owner.
- **Negative surge**: likely works already (energy is 3 + surge - daze); needs a check, and the window's `(-1)`.
- **Kinds told by name**, in `D.KIN_NAMES` (data, not a rule): troll tribes (Bloodscalp, Skullsplitter, Witherbark,
  Vilebranch, Frostmane, Sandfury, Atal'ai and the rest), worgs, Gordok ogres, leper gnomes, Venture Co., Deviate
  creatures. Gnolls, kobolds and murlocs are told by name already.
- **Quest sources**: read from the game's completed quests, as the plan in mercenaries.md has it.
- **A place in the deck**: whether Character items count against the core's 20, and how many copies of one item a
  core may hold, is the user's call.

## Sources

All read 2026-12-13, one page each.

- <https://warcraft.wiki.gg/wiki/Troll_Sweat>
- <https://warcraft.wiki.gg/wiki/Flask_of_Mojo>
- <https://warcraft.wiki.gg/wiki/Murloc_Eye>
- <https://warcraft.wiki.gg/wiki/Gnoll_Paw>
- <https://warcraft.wiki.gg/wiki/Large_Candle>
- <https://warcraft.wiki.gg/wiki/Kobold_Candles>
- <https://warcraft.wiki.gg/wiki/Discolored_Worg_Heart>
- <https://warcraft.wiki.gg/wiki/Bloodscalp_Tusk>
- <https://warcraft.wiki.gg/wiki/Ogre_Tannin>
- <https://warcraft.wiki.gg/wiki/Bag_of_Marbles>
- <https://warcraft.wiki.gg/wiki/Flask_of_Big_Mojo>
- <https://warcraft.wiki.gg/wiki/Juju_Power>
- <https://warcraft.wiki.gg/wiki/Noggenfogger_Elixir>
- <https://warcraft.wiki.gg/wiki/Gnomish_Mind_Control_Cap>
- <https://warcraft.wiki.gg/wiki/Goblin_Dragon_Gun>
- <https://warcraft.wiki.gg/wiki/Goblin_Land_Mine>
- <https://warcraft.wiki.gg/wiki/Savory_Deviate_Delight>
- <https://warcraft.wiki.gg/wiki/Gordok_Green_Grog>

Read and not used: Elixir of Giant Growth (no recipe source on its page), Discombobulator Ray, Gnomish
Net-o-Matic Projector, Goblin Rocket Boots, Murloc Fin, Gold Dust, Faintly Glowing Skull, Raptor Egg (its page
puts the drop in Cataclysm zones).

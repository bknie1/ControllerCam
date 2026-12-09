# The card game: a design draft

A trading card game played inside the HUD between two players, with cards you earn by fighting in the world. It is
a quick match, closer to a draft than to a long collection game. Every value here is a starting point to play-test,
not a decision. **User:** marks what the user asked for (2026-12-09); **Proposal:** marks a suggestion still open
for the user to accept or change.

## What the user set

- **Deck size.** A deck holds 10 to 20 cards, and you start a match with 5 in hand.
- **Draw pile.** When your draw pile runs out, your discards are shuffled into a new one.
- **Card effects.** Some cards are exhausted (gone for the rest of the match once used). Some give a lasting effect.
- **Attack and block.** Every card builds attack or block (some do both, or something else).
- **Turns.** Players take turns. The first player is the **defender**, who cannot attack on the first turn: they are
  setting up against the raid their watcher spotted (the other player).
- **Energy.** Each turn gives 3 energy, and cards cost 0 to 3. Later cards may give more.
- **Starter cards.** Every player starts with 4 Strikes (1 energy, 5 attack), 4 Guards (1 energy, 4 block) and two
  cards of their class. These ten can never be lost or traded away.
- **Draft.** Each match begins with a draft from a pool both players fill, so every match is fair.
- **Dice.** The user likes dice: perhaps a roll to gamble for extra energy, or to set a turn's energy (which may feel
  bad), or a roll for damage (fun and silly). This is roadmap.

## Proposals

### Winning

- **Proposal:** each player has a **Stronghold** with 40 health, and the first to bring the other's to 0 wins.
  - Why 40: three energy buys about 10 to 15 attack against 4 to 8 block. That is 6 to 8 turns a match, about ten
    minutes with a 45-second turn.
- **Proposal:** block is played on your turn and stands until the start of your next turn. An attack takes away block
  first, then health. Block left over at the start of your turn is gone. This is the familiar deck-builder rule, and
  it makes the defender's first turn (block only) mean something.

### The turn

1. Draw until you hold 5 cards.
2. **Proposal:** your block from last turn falls away, and your lasting effects act.
3. Spend 3 energy on cards, in any order. Attacks hit as they are played.
4. **Proposal:** cards left in hand are kept (up to 7) instead of discarded. A hand can then be built up, which suits
   a game this short.
5. End the turn.

- **Proposal:** the second player (the attacker) draws one extra card on their first turn, to balance the defender's
  free setup.

### Kinds of cards

- **Attack:** hits now. Strike is 1 energy for 5.
- **Block:** stands until your next turn. Guard is 1 energy for 4.
- **Banner (lasting):** stays in play and gives something every turn or to every card of a kind. For example, "+1
  attack on each Strike". **Proposal:** at most 3 banners in play.
- **Exhaust:** a strong card that leaves the match once played. For example, an attack for 14, used once.
- **Roll (roadmap):** a card whose effect is a die roll, such as "a Goblin rocket: roll two six-sided dice, deal the
  total". The dice come from both players' sealed numbers (below), so neither player chooses the roll.
  - **Proposal:** keep the 3 energy fixed, and put the gamble on cards instead. "Risky Brew: roll a die; on 4 or more,
    gain 2 energy" is fun when you choose it, and never takes away a turn you were counting on.

### Class cards (first drafts)

Two cards per class, bound to you: never lost, never traded. They are the HUD's own cards, inspired by each class.

| Class | Card one | Card two |
|---|---|---|
| Warrior | Shield Wall: 2 energy, 11 block | Execute: 1 energy, 4 attack, or 12 if their Stronghold is at 12 or less |
| Paladin | Seal: banner, +1 attack on each attack card (in Forever a Judgement does not use up a Seal, so neither does this) | Divine Shield: 2 energy, 14 block, exhaust |
| Hunter | Aimed Shot: 2 energy, 9 attack that ignores 3 block | Pet: banner, 2 attack at the start of each of your turns |
| Rogue | Backstab: 0 energy, 4 attack if it is the first card you play this turn | Evasion: 1 energy, 6 block |
| Priest | Power Word: Shield: 1 energy, 7 block, exhaust | Renew: banner, +2 Stronghold health at the start of each of your turns |
| Shaman | Lightning Bolt: 1 energy, 6 attack | Stoneskin Totem: banner, +2 block on each block card |
| Mage | Fireball: 2 energy, 10 attack | Frost Nova: 1 energy, 4 block, and their next attack is 3 smaller |
| Warlock | Life Tap: 0 energy, lose 3 Stronghold health, gain 1 energy | Shadow Bolt: 2 energy, 10 attack |
| Druid | Shapeshift: 1 energy, the next card counts as both attack and block | Rejuvenation: banner, +3 Stronghold health at the start of each of your turns |

### Earning cards in the world

- Cards drop from fighting creatures, and each family has its own cards: murlocs, gnolls, the Defias, the Scourge
  and so on.
  - Kills are counted from units and the XP line, as the Field Guide counts them (this client gives addons no combat
    log).
- **Proposal:** tie drops to the Field Guide's bestiary tiers, at 1, 5, 10, 25, 50 and 100 kills of a family.
  - The first kill gives a common card of that family; later tiers give rarer ones.
  - This gives the bestiary a reward, and you know where to go for a card.
  - A small random drop on top keeps grinding fun without making it a lottery.
- Each card belongs to a faction, in the poker deck's colours: Horde and Goblin red, Alliance and Scourge blue, and a
  neutral grey for the wild creatures. It is drawn on the same card face (`ControllerCam_HUD_Cards/Cards.lua`:
  `K.NewFace`), with its art, cost and numbers added.
- **Trading:** a card you earned can be given to another player (the class and starter cards never). A gift is a
  message both HUDs log, and a card has one owner at a time. A HUD's word is still only its word, as with the boards:
  cards are for fun, never for gold.

### The draft

- **Proposal:** each player brings 5 cards from their collection, so the pool holds 10.
  1. A fair roll decides who picks first; the other player is the defender in the match.
  2. Picks go in snake order: A, B, B, A, A, B, B, A, A, B.
  3. Each player ends with 5 drafted cards on top of their 10 own, for a match deck of 15.
  4. Brought cards go back to their owners after the match: the draft lends, it never takes.
- This keeps the deck between 10 and 20, makes every match a little different, and puts a strong card in danger of
  helping your opponent, which is the fun of a draft.
- A larger draft (each brings 10, deck 20) can be an option for longer matches.

## On the table (built on Table.lua)

- Two seats, in a party. The table, seats and messages are the poker table's.
- **Hidden hands need a change from poker.** In poker the host's HUD knows every hand. Here each player's HUD keeps
  its own deck and hand:
  - Each HUD shuffles its deck from its own sealed number. The seal goes to the other player at the start, and the
    number is shown at the end.
  - Every card played is checked against that order when the match ends.
  - Shared random things (who picks first, dice) use both players' sealed numbers together, as poker's deal does.
- The rules run on both HUDs, and each checks the other's moves as they come. A move the rules do not allow is
  refused, and the match says so.

## Built: the first version (2026-12-09)

`ControllerCam_HUD_Cards/Duel.lua` (the rules and the table game) and `DuelWindow.lua` (`/cchud duel`, or its key
binding). It is under the same switch as poker, now named "Card games with your party".

- **Decks and cards.** Each player has their starter deck: 4 Strikes, 4 Guards and the two class cards in the table
  above. A class without its own cards gets a Strike and a Guard. Class cards show the game's own spell name and
  icon, so the names come in the player's language.
- **Rules as built**, with the open points decided:
  - 40-health Strongholds, 3 energy, a hand of 5. The attacker draws to 6 on their first turn.
  - Cards left in hand stay there, and each turn draws up to 5.
  - Block lasts until the start of its owner's next turn.
  - Banner costs: Seal and Renew 1, Stoneskin Totem 1, Call Pet and Rejuvenation 2.
  - Backstab can only be played as the turn's first card.
  - Life Tap can't be played at 3 health or less.
  - Healing stops at 40.
  - The druid's "Shapeshift" is Bear Form.
- **Who defends first** is a fair roll: both players' salts decide it, and neither can steer it.
- **Turns.** A turn not taken in 45 s ends by itself, and two in a row by the same player give the match up. Leaving
  the table during a match also gives it up. After 40 turns the higher Stronghold wins.
- **Hidden hands, as the table section above planned:**
  - Each HUD keeps its own deck.
  - Every HUD plays the same rules on the public log of plays, so the numbers are the same on both screens and no
    HUD can change them.
  - Both sealed decks are shown at the end, and each HUD checks every play against the hand it came from. A test has
    a changed HUD play a card off its draw pile, and the other HUD catches it.
- **The window:**
  - The other player's side runs across the top and yours above your hand. The card just played and its numbers
    are in the middle.
  - Left and right pick a card, A plays it, X ends your turn, Y leaves, and B closes the window.
  - With a mouse, click a card to pick it and click it again to play it.
  - A card that can't be played is dimmed, and the reason shows above your hand.
- **The card face** is `K.NewPlayCard` in `Cards.lua`: cost, name, the game's icon, and what the card does, framed in
  the class's colour, or grey for a starter card. Cards earned later will use the same face.
- **First play-test, by a bot that plays every card it can:**
  - Matches ran 15 to 40 turns across five class pairs, and Rogue against Priest reached the 40-turn cap.
  - Real players who press their attacks should finish sooner. If matches drag, the first things to change are a
    lower Stronghold (30) or Guard at 3 block.
- **Not yet seen in the game:**
  - the window and the card faces;
  - the spell icons;
  - clicking cards with the mouse;
  - two real players' HUDs.

## Roadmap

1. **First version (built 2026-12-09):** starter decks only (the 8 starter cards and 2 class cards). Two players at a table, turns,
   energy, attack and block, and the Stronghold. This proves the rules and the hidden-hand protocol.
2. **Banners and exhaust,** with a first set of about 20 creature cards to draft from, before cards drop in the world.
3. **Drops from the bestiary tiers,** a collection page, and the draft.
4. **Dice cards,** and trading between players.
5. **Later:** Blackjack against a goblin house, on the same card face and the poker deck.

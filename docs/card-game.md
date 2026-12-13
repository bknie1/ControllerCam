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
4. **Not taken (see Built):** cards left in hand are kept (up to 7) instead of discarded. A hand can then be built up, which suits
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
  - **User (2026-12-13):** your hand is discarded when your turn ends, except cards marked **Kept** (the ones that
    wait for Stealth, combo points, a pet or a low Stronghold). Each turn draws up to 5.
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

## Built: creature cards, the draft and practice (2026-12-09)

The user's direction for this step: a bot to learn the game against and to report what is fun and what is not
("even a shitty one"); a game that is competitive and stable at its core, with silly business here and there (dice,
a card that plays the other player's card for you); themed cards, with Murlocs that play off other Murlocs.

The files are now `DuelCards.lua` (the cards, the collection), `Duel.lua` (the rules, the draft, the table and
practice), `DuelBot.lua` (the training dummy) and `DuelWindow.lua`.

- **27 creature cards in nine themed sets of three** (common, uncommon, rare). Each set is earned from one kind of
  creature, as the Field Guide's bestiary counts the character's defeats:

  | Set | Creatures | Common | Uncommon | Rare |
  |---|---|---|---|---|
  | The pack | beasts | Wolf Pack: 1, 4 attack, +3 after another attack card | Venom Spider: 1, 2 attack, poison 2 for 3 turns | Raptor Rush: 2, 7 attack, draw 1 |
  | Dragonkin | dragonkin | Whelp Swarm: 1, 3 attack through all block | Dragon Scales: 2, 8 block that holds a turn longer | Black Drake: 3, 12 attack through all block |
  | Demons | demons | Imp: 0, 3 attack, your Stronghold loses 1 | Voidwalker: 2, banner, 3 block each turn | Infernal: 3, 9 attack, they start next turn with 1 energy less |
  | Elementals | elementals | Wild Spark: 1, a die + 1 | Water Spirit: 2, 5 block, they lose 1 energy | Living Storm: 1, +2 energy next turn, draw 1 |
  | Giants | giants | Giant's Stomp: 2, smash their block, then 6 | Mountain's Bulk: 3, 15 block | Stone Colossus: 3, banner, your block no longer falls away |
  | The Scourge | undead | Risen Ghoul: 1, 3 attack, your last discard back to hand | Plague Cloud: 1, poison 3 for 2 turns | Soul Drain: 2, 7 attack, mends what it deals |
  | Bandits | humanoids | Bandit's Blade: 1, 4 attack through 4 block | Pickpocket: 2, a random card of their deck played for you, free | Warlord's Banner: 3, banner, every attack card +2 |
  | Murlocs | murlocs (by name) | Murloc Tidehunter: 0, 2 attack, +1 per Murloc before it this turn | Murloc Oracle: 1, 2 block, draw 1, 2 after a Murloc | Murloc Warleader: 2, banner, every Murloc +2 |
  | Goblin works | mechanical foes | Goblin Rocket: 2, two dice | Shredder: 2, 5 attack and 5 block | Sapper Charge: 2, 15 attack, your Stronghold loses 5 |

- **Earning them.** A set's common card comes at 5 defeats, its uncommon at 25, its rare at 100 or for one elite,
  rare or boss of the set. An elite counts 3, a rare 5, a boss 10, as the Field Guide counts. Earned cards are kept
  for good per character (`ns.db.cardCollection`), whatever the journal forgets. The HUD looks again after each
  fight and says a new card in chat. With the Field Guide off nothing is counted; the window says so.
- **The draft.** Each player brings up to 5 earned cards (X in the window, between matches). The pool is all of
  them, and the players pick in snake order (A, B, B, A, ...), the attacker first, 20 s a pick. Since 2026-12-13
  (rules 3, `docs/tinderbox/deck.md`) each pick can be a pass (X), a pick let run out passes, a deck takes a quarter
  of the match deck at most, and the draft ends on two passes in a row: nothing is forced into anyone's deck. Every
  card goes home with its owner. With nothing brought, the draft is skipped.
- **Practice against the training dummy.** A plays it when you are not in a party (Y when you are). It runs on your
  HUD alone through the same moves as a guest: its own sealed deck you cannot see, its picks and plays, and its
  number shown at the end, so a practice match is checked like any other. It takes a random class and 5 random
  creature cards each match. It plays the card that does the most for its energy (damage, block valued higher when
  its Stronghold is low, banners early), one move every 1.2 s so you can follow it.
- **Dice** come from both players' salts, the turn and how many dice were rolled before, so every HUD rolls the
  same numbers and neither player can steer them. The window shows the faces.
- **The match record.** The last 30 matches you played are kept (`ns.db.cardDuelLog`): against whom, both classes,
  the result, turns, both Strongholds at the end, every card you played and the ones you drafted. The debug report
  shows the last 8, so a play-test report comes with numbers.
- **Play-test (the dummy against a player who plays the first card that fits):** 10 matches ran 9 to 22 turns,
  shorter than the starter decks alone (15 to 40), and the dummy won 8. A human who picks their cards should do
  better than first-fit.
- **Not built, and why:**
  - **Swapping hands for a turn.** Each HUD knows only its own deck, which is what makes the hands hidden and the
    match checkable. A swap needs one HUD to tell the other its cards in the open, and a way to check that it told
    the truth before the end. That is a reveal step the protocol does not have yet. The Pickpocket gives the same
    joke (their card, your benefit) from the part of the other deck that is public: its list.
- **Not yet seen in the game:** the new card faces and set colours; the creature card icons (paths are guesses
  from the game's icon set); a draft between two real players; the dummy's pace.

## The table games' names and words (2026-12-12)

The three table games must not read as gambling, so they have parody names and one set of parody words, in all ten
languages. Only the text players read changed: the code, the saved keys (`ns.db.poker`, `ns.db.blackjack`),
the file names and the party protocol's game keys stay as they were.

| Game | Name | Command (the old one works quietly) |
| --- | --- | --- |
| Poker | Five Card Squabble | `/cchud squabble` (`poker`) |
| Blackjack | Goblin's Twenty-Two | `/cchud twentytwo` (`blackjack`) |
| Liar's Dice | Fibber's Bones | `/cchud bones` (`dice`, `liarsdice`) |

The words: chips are **tokens**; a bet is a **toss-in** ("Toss in 50"); the pot is the **stash**; the house is **the
goblin** and its bank **the goblin's purse**; the blinds are **opening tosses**; fold, check, call and raise are **Drop
out**, **Pass**, **Match** and **Top it**; all in is **Everything in**; a push is a **tie** and a blackjack a
**natural**; the card count is the **tally**, the shoe a **sack**, a deck a **pack**, and basic strategy is what **the
old hands say**; dice are **bones**, a lie a **fib** and "Liar!" is "Fibber!". Poker hand names (a full house, a
flush) are card terms and stay. The rules are untouched: the Blackjack game still plays to 21.

The games stay off the README and the store page; they are found in play and on the Games page.

## Built: solo table games (2026-12-09)

The user's direction: "even just something like Blackjack or Poker should be playable solo against NPCs or a house."
Both are in `ControllerCam_HUD_Cards`, under the same switch, now named "Card games" (it was "Card games with your
party").

- **Poker against NPC players** (`Poker.lua`, `PokerBot.lua`; `/cchud poker`). Alone, A sits you down with them
  (Y in a party, where A still opens a party table). Before that, left and right choose how many: 1 to 4, kept for
  next time (`ns.db.pokerBots`).
  - The table runs on your HUD alone, as the duel's practice does (`P.practice`, `P.Table`, `P.Send`). Nothing is
    sent to anyone, and there is no seal: there is nobody to cheat.
  - The rules are the party table's. Each NPC player's move goes to the same `P.OnMove` a guest's HUD would send.
    Each gets its own two cards the way you get yours, and none of them sees yours or the deck.
  - They move a second apart (`Bot.WAIT`). Your turn has no clock, because nobody is waiting on you.
  - How they play, plainly: a hand strength from 0 to 1. Before the flop it comes from a pair, high cards, the same
    faction and connected cards. After it, from the best hand with the table's cards. It is less when that hand is
    the table's own, and more with four of a flush to draw to. A strong hand raises; a fair one calls when the price
    is right; a weak one checks when that is free and folds when it is not.
  - Each NPC player is a little looser or bolder than the next, and a little chance keeps the same hand from always
    playing the same way. Their names are everyday folk of the eight peoples.
  - Out of chips, the game is over for you, and A starts a new one with everyone back at 1,000.
- **Blackjack against a goblin house** (`Blackjack.lua`, `BlackjackWindow.lua`; `/cchud blackjack` or its key
  binding). A goblin of the Steamwheedle Cartel deals, and the house is always the dealer. Reworked 2026-12-11 on
  the user's word: "if playing solo, the goal is to bust the house out", "They can't stand on a 17 if the player has
  19", and the card counting they do at real tables.
  - **Matches.** The house sits down with a bank of 1,000 for each player at the table. Losing bets go into it first;
    winners are paid out of it, you first. When it can't cover a bet the match ends, and whoever holds the most chips
    wins it (the user's pick of three endings). Out of chips, you lose the match. A starts a new one.
  - **NPC players sometimes sit with you** (0, 1 or 2; the poker folk). They bet a share of their chips and play a
    plain book: soft hands to 18, hard 11 always, against a 7 or better to 17. A player out of chips leaves.
  - **The house plays to beat you.** It draws while under 17 or under the best hand still standing, so it never
    stands on 17 against your 19. A tie stands (a push).
  - **A shoe of four decks**, shuffled again when fewer than 52 cards are left, so what has been dealt tells you
    what is left.
  - **The coach, in a lesson only** (2026-12-12, the user: "The Blackjack game can't tell people how to play,
    what to play. Remove that unless they're playing a tutorial game on purpose."). A real match, alone or at a
    party's table, gives no advice: no tally, no word on the toss-in, no "old hands say", no switch or command for
    it (the old `blackjackCoach` setting and `bjcoach` command are gone; a saved value is dropped). Y between hands
    takes a **lesson** (alone only): a match of its own against the goblin on a table of its own (a fresh sack, 1,000
    tokens, no NPC players), the title says "a lesson" and the line beside it "Practice only: nothing here is
    kept". The coach speaks there: the Hi-Lo count (2 to 6: +1, 7 to 9: 0, ten to Ace: -1; the house's hidden card
    is counted once shown), the count per deck left, what that means for your toss-in, and on your turn this
    house's book (`B.BOOK`). Because this house draws until it beats you, the casino chart doesn't fit it, so the
    book was worked out for this rule: stand on 13 to 16 against a 2 to 6, double 11 against all but an Ace, double
    soft 18 against a 3 to 6. A lesson keeps nothing: no tokens, hands, debt, matches or achievements, nothing on
    the Games page or in MyPlace. The real table is put aside as it was (its hand, shoe and bet) and comes back
    exactly when you leave (Y again), close the window, or sit at a party's table.
  - **Achievements** (`B.FEATS`, kept in `ns.db.blackjack.feats`, listed on the Field Guide's Games page): Lucky
    Hand (hold 2,000 chips, the user's first), Broke the House, Five-Card Hand, Counted Right (win a bet of 200 or
    more at a count of +2 or better per deck), Last at the Table (win a match with NPC players sitting) and High
    Roller (hold 3,000; unlocks bets up to 1,000).
  - Bets are 10 to 500 chips. The d-pad sets the bet between hands: up and down by 10, left and right by 50.
  - A hits, X stands, Y doubles. Each is bound only while it has a use, and the triggers are never taken.
  - **At your party's table** (`BlackjackParty.lua`, built 2026-12-11): X between hands opens a table for your
    party, or sits you at one a party member opened; up to three players (the window has a place at each edge of
    the felt for the other two). The host's HUD keeps the house, the shoe and the rules; the others send their moves
    and see the table from their own seats. Same match: the house sits down with 1,000 for each player (one who
    joins later brings it 1,000 more); when it can't pay, the richest at the table wins; if everyone is out of
    chips first, the house wins. Each hand everyone sets a bet and A puts it down; the deal waits for all, or 20
    seconds after the first bet (the rest sit that hand out). Players play in seat order, 30 seconds each, then
    stand. The shoe is sealed by every seat's number (Table.lua's T.Seal) and checked by every HUD when it is used
    up and the next is sealed. Every card but the house's hidden one is face up, so each HUD counts what it saw
    (a table gives no advice, though). Chips at a party's table are the table's: not kept, and they earn no
    achievements. The host starts a new match when one ends.
  - A pair splits (RB), alone at the table: two hands side by side, each with its own bet and a second card at
    once; a double after it; split Aces get one card each; a 21 on a split hand is not a blackjack; one split a
    hand. Two house rules of Azeroth, alone at the table too. Kodo's Charge: five cards without a bust win the
    hand at even money, for you and the NPC players, not the house. The Lucky Coin: a blackjack of one faction
    earns it (kept with your chips); it takes back the next card that busts you and another comes; a blackjack
    of one faction while you hold it pays 2 to 1. By `tests/blackjack_edge.py` the player is 6.1% behind without
    any of it and 3.0% behind with all three. Left out on purpose: insurance and surrender (they only cost
    money). Not at a party's table yet: one hand each there, no Charge, no coin.
  - Kept between sessions (`ns.db.blackjack`): chips, bank, seats, hands, won, most, matches, matches won and
    achievements. The debug report shows the line, with the shoe and the count.
- **Not yet seen in the game:** both windows, the NPC players' pace, and whether they feel too loose or too tight.

## Built: one look for every table game (2026-12-11)

The user asked that no table game look rough beside a polished one: "Make sure any card game UI/update work gets
shared with the other table games, too." So the card duel, poker and Blackjack are now drawn from one file,
`ControllerCam_HUD_Cards/TableUI.lua` (`ns.TableUI`). **The rule, written at the top of that file: any change to how
one table game looks, moves or sounds is made there, so it lands on all of them.** A window file only places its own
things and says what they say. `TableLook` in the tests checks that no window file builds its own frame, fonts,
cards, button line or sounds.

- **The window:** the same size (760 by 480), with a dark back, a gold edge all round, a title band at the top and a
  darker foot with the button line.
- **The felt:** one colour for every game, with a faint gold edge. Poker's seats are panels on the felt, with a gold
  line along the foot for the seat whose turn it is.
- **Text sizes by role:** title, subtitle, heading, body, note, small and banner.
- **The score band:** just above the foot. Your chips or score go on the left; your bet or whose turn it is on the
  right, with a muted note above (how much a raise or bet moves by).
- **Cards:** the same sizes everywhere (large, board and small for the deck; large and small for the duel's cards).
  - A card that lands where there was none is dealt: it drops in and fades up, one after another.
  - A card turned from its back to its face flashes: the house's hidden card, a showdown.
  - A picked card stands up, and a card you can't play is dimmed.
- **The banner:** the end of a hand or a match shows across the felt, gold when it's yours, and fades after about
  three seconds.
- **Sounds:** the game's own sound kits, behind the switch "Card games: sounds" (`cardSound`, on by default, no
  slider):
  - opening and closing the window, a rustle for cards dealt or played, coins for chips going in;
  - a tick when it is your turn at a party's table, a chime for a win, a dull note for a loss.

## Roadmap

1. **First version (built 2026-12-09):** starter decks only (the 8 starter cards and 2 class cards). Two players at a table, turns,
   energy, attack and block, and the Stronghold. This proves the rules and the hidden-hand protocol.
2. **Creature cards, the draft and practice (built 2026-12-09):** 27 cards in nine themed sets, earned from the
   Field Guide's defeats; the draft; the training dummy; dice; the match record.
3. **Next for the duel:** play-test reports from the record; more silly cards here and there (a hand swap needs a
   reveal step, see above); more sets (quilboar, gnolls, trolls, the Defias by name); trading between players.
4. **Solo table games (built 2026-12-09):** poker against 1 to 4 NPC players and Blackjack against a goblin house,
   on the same card face and the four-faction deck. See "Built: solo table games" above.

# Tinderbox: your cards, your deck and the draft (2026-12-13)

The user, 2026-12-13: gnolls and kobolds sat under the class cards, which is no longer accurate, and the draft's cards
are personal milestones too. "We should also always show the player's deck total. Players must always bring 5 draft
cards, but are allowed to select or skip on draft cards. Those do not force those unused draft cards into the
opponent's hand." A deck of roughly 50-75% class cards, 25-50% common cards and 0-25% draft cards, the draft's being
high risk, high reward. A lobby more like the Field Guide: browse your cards quickly, by letter or by energy cost,
with a sort that changes the tabs along the top.

## Three kinds of card, named by where they go

Every card is earned by the character, so "personal" can't tell them apart. Where a card goes does.

| Tab | Holds | Goes |
|---|---|---|
| **Class** | Strike, Guard and your class's road (Embers) | your own deck; only your class has them |
| **Common** | the mercenary bands (kobolds, gnolls, troggs) and, next, item cards | your own deck; any class |
| **Draft** | the creature sets and the Goblin trade cards | you bring 5 to each match's draft |

Strike and Guard count as class cards: they are every class's basics.

## The shares

Your own deck holds 10 to 20 cards. The draft adds what you take, for that match only.

- **Common:** at most half of your own deck.
- **Draft:** at most a quarter of the match deck (3 draft cards on a 10-card deck, 5 on 15 or more).
- **Class:** at least half of the match deck. A deck heavy with common cards has less room in the draft.

A full common deck (10 of 20) has no draft room at all, and a pure class deck of 15 takes all 5. That trade is the
choice: steady mercenaries, or the draft's big swings.

The deck total is always on screen in the lobby: the cards in your deck, each kind's share, and the draft room.

## The draft

- You bring 5. Any you haven't chosen are picked at random for that match, one a Goblin trade card.
- Picks still go in snake order, but each pick can be a **pass**. A pick left to run out passes.
- A player whose deck has no draft room left passes by themselves.
- The draft ends when the pool is empty, or when both players pass one after the other. Cards nobody took go home
  with whoever brought them: nothing is forced into anyone's hand.
- Draft rules changed, so both players need this version (rules 3).

## Browsing (the Field Guide's way)

A sort toggles what the tabs along the top are:

| Sort | Tabs |
|---|---|
| Kind (as it opens) | Class, Common, Draft |
| Name | the letters that start a card's name |
| Energy | 0, 1, 2, 3, 4+ |

The cards stay faces, side by side, so they can be read; the tabs make a long collection quick to get through.
Sorted by name or energy, only the cards you have show: a card not earned yet has no name to read. Up on the
d-pad (or a click on its footer button) changes the sort; LB and RB move along the tabs, and a click on a tab opens it.

## Built (2026-12-13)

All of the above, and the first goods (`items.md`): nine common goods for your own deck and Troll Sweat for the
draft, whose die picks what it does. Goods travel in a deck's code after the band cards, so a deck saved before
them reads as it did.

## Balance after the discard rule (2026-12-13)

With hands discarded at each turn's end the grid (8 matches a pairing) ran from 26% (Hunter) to 83% (Paladin
Judgement). Three passes brought it to 35-70%:

| Card | Was | Now |
|---|---|---|
| Seal of Righteousness, judged | 7 attack | 6 |
| Seal of Command, judged | 9 attack | 8 |
| Earth, Flame and Frost Shock, with their totem out | +2 | +1 |
| Earth Shock | 3 attack | 2 |
| Fire Blast | 5 attack | 4 |
| Kobold Geomancer | 5 attack | 4 |
| Gnoll Packleader | 7 attack | 6 |
| Call Pet, each turn | 3 | 4 |
| Aimed Shot | 11 attack | 12 |
| Raptor Strike | 5 attack | 6 |
| Ambush | 8 attack | 10 |

Shaman shocks (70%) is still the one to watch; Mage with goods (35%) and Paladin wall (36%) the low end.

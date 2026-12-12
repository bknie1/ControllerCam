# Tinderbox

Tinderbox is the card game inside the ControllerCam HUD: two players, a life total each, a small deck built from
your class's cards, and a shared draft at the start of each match. Attacks don't hit at once: each one waits in
the open for a turn, so the player it's aimed at always gets to answer it. You can play a friend in your party, or
the Target Dummy on your own.

If Hearthstone is the warm fire you come home to, a tinderbox is the fire you carry on the road, and it can go off.

## The pages

| Page | What it is for |
|---|---|
| [system.md](system.md) | **The game without its theme**: every number, the order things happen in, the card model, fair play, progression, balance. Start here to build Tinderbox in another format. |
| [rules.md](rules.md) | The rules as a player reads them, with the Warcraft names. |
| [cards.md](cards.md) | The class and suit design: each class's mechanic, the four suits, the 40-card shape, unlocking, and the ideas planned for later. |
| [mercenaries.md](mercenaries.md) | Proposed (2026-12-12): mercenary bands (kobolds, gnolls, troggs, murlocs, goblins), borrowed skills, stores and coin kept between turns, the Market, sources from reputation, quests and kills, and the Ember floor by level. |
| [budget.md](budget.md) | Every card's points against what its cost allows (made by `tests/tinderbox_budget.py`). |
| [grid.md](grid.md) | Every deck played against every other deck, with win rates per deck and per card (made by `tests/tinderbox_grid.py`). |

## Where it lives in the code

| File | |
|---|---|
| `ControllerCam_HUD_Cards/Duel.lua` | the match: the log, a turn, a card played, swings landing, the table between players |
| `ControllerCam_HUD_Cards/DuelCards.lua` | the cards, the class roads, decks, copies, progress (Embers) |
| `ControllerCam_HUD_Cards/DuelBot.lua` | the Target Dummy |
| `ControllerCam_HUD_Cards/DuelWindow.lua` | the window |
| `ControllerCam_HUD_Cards/DuelFighters.lua` | the two players as 3D models, and what each card makes them do |
| `ControllerCam_HUD_Cards/Media/` | the table's own art; `docs/make_tinderbox_art.py` draws it |
| `tests/tinderbox_preview.py` | draws the window from the test mock as pictures, to judge a layout without the game |
| `ControllerCam_HUD/Table.lua` | tables between players: seats, messages, the sealed exchange, shuffles |

## Making the reports

```
cd tests
python tinderbox_budget.py
python tinderbox_grid.py              # 20 matches a pairing, about 10 minutes
python tinderbox_grid.py 8 --try      # quicker, the overall results only (for tuning)
```

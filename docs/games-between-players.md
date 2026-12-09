# Games between players: the design

Status: proposed, 2026-12-08. The message layer (`ControllerCam_HUD/Comm.lua`) is built. Everything after it
waits for a pick.

## What the client lets us do

Found on Forever from the code of two addons already installed there (Overlord, GuildMap), not yet seen
by us in the game:

- Custom chat channels refuse addon messages since launch, so no channel reaches everyone.
- The guild carries addon messages. GuildMap, on this client, sends each player's position to the guild every
  3 to 5 seconds. Overlord's notes warn that a player who sends many may lose later ones, so we send to the guild
  rarely.
- Both send nothing inside an instance. Names that arrive by whisper can be secret, and Overlord sends whispers
  through `securecall` so the chat's "last whisper" is not written in its name. We do the same.
- SAY and YELL addon messages reach players nearby. Overlord saw them arrive. It is the only way to reach
  strangers.

So a player can reach their group, their guild, the players near them, and any player whose HUD they have
heard. Only a test with two players proves the rest: `/cchud comm ping <name>` and the debug report's
"messages" section record what came back and where.

## Layer 1: messages (built)

`ns.Comm`: `Send(topic, body, channel, target, opts)`, `Listen(topic, fn)`, `Has(name)`, `Plays(name, game)`.

- Wire: `<version>^<topic>^<body>`. Bodies over 255 bytes go in up to 16 parts. The quest news keeps the
  first HUDs' `done:<id>`, so older HUDs still hear it.
- Channels: PARTY, RAID, GUILD, WHISPER, SAY, YELL.
- Throttling: 6 messages at once, then one every 1.2 s. The guild and YELL get 3 at once, then one every 8 s.
  A send the game refuses as too quick is tried again. A position waiting to go is replaced by the newer one.
- Nothing is sent in a fight, during the game's chat lockdown or in an instance. A message waits and is
  given up after 60 s.
- Players without the HUD: a HUD says hello to a group it joins (and the group answers once), and to the
  guild once a session (nobody answers). A whisper goes only to a group member or a HUD heard lately.
- `/cchud comm` shows what was sent, refused, heard, held back, kept secret by the game, and whether our own
  copy came back from the server.

## Layer 2: the game protocol (proposed)

Every game is built from five kinds of message. A game names itself (`fish`, `flight`, `xchg`...) and a board
(a zone, a route, a week).

1. **Record**: a result of the player's own: game, board, value, detail, time. It is sent when it changes,
   to the group at once, to the guild gathered into one message every few minutes, and nearby by SAY when
   the game is local (fishing).
2. **Sync**: `ask` (game, board, a short checksum of what I hold) and `have` (the records the asker is
   missing). One asks when a board is opened, and once after login. Answers wait a random moment, and a HUD
   that hears someone else answer with the same records stays quiet. Each HUD keeps what it heard in its saved
   variables, the best few per board. That is how a board lasts and spreads without a server: a player who
   groups with someone from another guild trades boards with them, and carries them home.
3. **Presence**: where you are, for the guild map. Map, x and y, sent only when you have moved, never in an
   instance, at most every 10 s, the newer replacing the older. Going invisible sends one "gone" and then
   nothing.
4. **Table**: a live game at the camp fire: open, join, leave, start, move (numbered), end. The player who
   opened it runs the rules. Dice are rolled fairly: each player first sends a sealed number, then shows it,
   and the roll comes from all of them.
5. **Gift**: chits from one player to another, for the Exchange. Never gold.

### Cheating

The server says who sent a message. What it says is only that player's HUD's word, and anyone can change
their own HUD. So:

- every board says "as their HUD reports";
- a record that came straight from its player replaces copies heard through others, and a copy says who it
  came through;
- each game sets limits on what is possible (a fish's weight within what its kind can weigh; a flight score
  within what the route's length allows), and anything past them is not shown;
- players on the game's ignore list are not heard;
- nothing is won but points and chits, so cheating earns nothing worth having.

## The games

| Game | Sent between players | Cheating | Work |
|---|---|---|---|
| **Fishing catches** (bests, by zone, a weekly derby) | Records: kind, weight, rating, zone; sync for the boards | Weight within the kind's range; a rating only from the HUD's own scale | First version (your bests, the zone board heard nearby and in the guild): medium. Lasting shared boards (sync): medium more. Needs the fish qualities the fishing session is adding |
| **Guild map** (guild members on the map as triangles, party stays round, a switch to go invisible) | Presence | Low stakes: someone can only lie about where they are | Medium. Pins on the game's own world map through its API; the gamepad map needs a taint check |
| **Exchange league** (worth against the Skyborne fund over a season) | Records: worth relative to the fund; gifts of chits | A fake worth is possible; shown as "their HUD reports" | Small for the league, small more for gifts |
| **Campfire games** (a short dice or card game with the pad) | Table | Fair dice from everyone's sealed numbers; the host runs the rules | Large: a new game, its screens and pad controls |
| **Field Guide races** (first to an entry or a bestiary tier) | Records with the time | Times are the HUD's word; friendly only | Small |
| **Flight game scores** (best on each route) | Records per route | Score within the route's limit | Small: the bests are already kept |

## Suggested order

1. Records and sync in the protocol, with **fishing catches** as the first game: your bests, then the zone
   board (nearby and guild), then the weekly derby. It is what you asked for first, and it tests every part of
   the protocol that the score games share.
2. **Guild map** next. It uses presence only, and it shows straight away whether the guild channel carries.
3. Flight scores and Field Guide races then cost little, because they are records on the same boards.
4. Campfire games last, because they need the table messages and a new game.

## Needs two players in the game

- Do GUILD, WHISPER, SAY and YELL arrive? Run `/cchud comm ping <name>` both ways, then read "messages".
- Does our own copy come back on each channel, and how fast?
- Does anything arrive as secret in a dungeon, a battleground or a fight? (We send nothing there, but others
  may.)
- Is any send refused, and with which answer (the report names the game's code)?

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

## Built: competing with the guild

The user asked for guild play: fishing, the flight game and places on the map, for the guild only. They were
first built opt-in; on 2026-12-09 the user asked for every multiplayer feature to be on by default, so each is now
on unless the player turns it off (the map's switch is how you go invisible). All three are built on layer 1's guild helpers (`Comm.Gather`, `Comm.AnswerLater`,
`Comm.Said`, `Comm.Pack`).

- **Your guild's fishing board** (`ControllerCam_HUD_Fishing/FishShare.lua`, option `guildFish`, off).
  - The Field Guide's Fish page has a Guild board part (X goes round the parts). Before you join, it says what
    joining sends, and A joins. At the water, the fishing interface says how many of the water's records you
    hold, and a catch is set against your guild's heaviest there.
  - Your own bests are kept whether you join or not: each kind's heaviest and best rated, by water and week.
  - Joined, a new best goes to the guild in one message, at most once every 3 minutes.
  - At login, and when you join, the HUD asks the guild for this week's board and your water's. Each HUD answers
    after a random moment and leaves out what someone else has already said.
  - A catch heavier than its kind allows, a rating off the HUD's scale or a date in the future is not taken.
  - Every score reads "as their own HUD says".
- **The flight game's guild board** (`ControllerCam_HUD_Flights/FlightShare.lua`, option `guildFlight`, off).
  - `FlightGame.lua` is not changed: the share follows `G:Record`.
  - Joined, a run that makes your board goes to the guild. Guildmates' runs come in through `G.TakeRuns`, so
    they show on the board at a flight's end and in `/cchud flightscores`, ranked by rounds cleared.
  - Only your own runs are ever sent. A run with more rounds, gold or deaths than a run can have is not taken.
- **Guildmates on the world map** (`ControllerCam_HUD/GuildPins.lua`, option `guildMap`, off).
  - Each guildmate is a triangle in their class colour with their name under it, laid on the world map's canvas.
    The pins take no mouse and change nothing of the map's own.
  - Group members are left to the game's own round marks.
  - Your map, place and class go when you move, at most every 10 s, and every 60 s when you stand still.
  - You see others only while you share. Going into an instance or turning it off sends "gone" once, and then
    nothing more goes.
  - The debug report counts what the game gave for your place: plain, secret, nothing or refused.

## Two tiers: Friends and Global

- **Friends** is your guild, your group and players near you. It is what is built, and what comes first.
- **Global** would be boards passed from HUD to HUD past your own circle, by sync. That is less predictable, so it
  stays apart from the Friends boards and comes later, if at all.

## Built: the table (layer 3) and poker

`ControllerCam_HUD/Table.lua` (`ns.Table`, topic `tb`) is a table for games played by a party. A game plugs in with
`T.Register(game, handlers)`.

- **The host.** The player who opens a table hosts it, and the host's HUD keeps the rules.
- **Sitting down.** The group hears of the table in chat, and each player sits down with a press.
- **State and moves.** The host's HUD sends the state to the group after every change, so anyone in the group can
  watch. Each seat sends its moves to the host's HUD. A player's own cards go to that player by whisper.
- **A fair deal.**
  - Every seat adds a random number of its own to each deal. It tells the group its seal (a hash) and whispers the
    number to the host's HUD.
  - The deck is shuffled from all the numbers together, so no one HUD chooses the cards.
  - At the hand's end every number is shown. Each HUD checks the numbers against their seals, and the cards it saw
    against the deck the numbers make.
  - The host's HUD knows the cards during the hand, as a dealer does. A dealer's HUD changed to cheat would be
    caught when the hand ends. The hash is not strong cryptography; these games are for chips only.
- **Leaving.** A player who leaves the group or the table is folded, and the seat goes after the hand. When the host
  leaves, the table closes.

Poker (`ControllerCam_HUD_Cards`, switch `cardTable`, on by default; `/cchud poker` or its key binding):
- Texas Hold'em, no limit, for 2 to 6 seats, played for chips and never gold.
- Each player starts with 1000 chips; the blinds are 10 and 20.
- Side pots are kept. A turn not taken in 30 s is checked if it is free, otherwise folded.
- The host can start a new game once one player has every chip.
- One rule is simplified for now: an all-in raise smaller than a full raise still lets the others raise again.
- The deck's suits are four factions in two colours: the Horde and the Goblins red, the Alliance and the Scourge blue.
- `Cards.lua` holds the factions and the card face (`K.NewFace`, `K.Paint`). They are meant for the trading card game
  to come: cards earned by fighting in the world, drawn on the same face in their faction's colour.

## Built: the Games page in the Field Guide (2026-12-10)

Until the games have a home of their own, the Field Guide has a Games page (`ControllerCam_HUD_Guide/GuideGames.lua`),
last in its list of pages. It is the way into the games with the controller, and the place that shows the
multiplayer side is working.

- **The games:** the card duel, poker, Blackjack, the flight game and the guild fishing board. Each shows your score
  (the duel's wins and losses and cards earned, Blackjack chips, your best flight run, the guild's fishing records),
  read from what is saved, so it shows even with that game's module off. A opens the card duel, poker or Blackjack;
  with the Card games switch off, A says how to switch it on.
- **Your pool of players:** every HUD heard this session (`Comm.peers`): its version, the games it plays, how it was
  heard (party, raid, guild, nearby, a whisper) and when. One not heard for `Comm.HEARD` seconds is greyed. Members of
  your group whose HUD has not been heard are listed too, so a missing HUD shows.
- **Proving it works:** "Ask who is around" pings every HUD that can hear you (group, guild, say and yell), and A on
  a player pings that player alone, by whisper. Each answer is said in chat with the way it came back, and its sender
  joins the pool. The page redraws every 2 seconds while open.
- **Made for it:** an answered ping now counts its sender as heard; the table games (card duel, poker) now say in the
  hello that they are played, as fishing and flights did; `Comm.Ping(name, alone)` is the ping the command and the
  page share.
- **Not yet:** guildmates who were online before you only show once they send something (a hello is never answered
  in the guild, so the guild is not flooded); "Ask who is around" is the way to fill the list.

## Built: MyPlace, your own profile (2026-12-11)

The user tried the Games page in the game: "Ask who is around" worked, but it listed their own character as a heard
player. On Forever the server gives our own guild message back from "Name Nightbreeze", with a space where other
clients put "-Realm", so `Comm.Short` did not cut it and the HUD did not know its own message. `Comm.Short` now cuts
at a space too, and `Comm.Me()` is your own name, cut the same way.

Your own character is now your profile, **MyPlace** ("Add me on MyPlace"), first in the page's players
(`ControllerCam_HUD/MyPlace.lua`; the rows in `GuideGames.lua`).

- **What it holds, and nothing more:** your favourite games (picked from the HUD's games), your high scores from
  what the HUD already keeps (card duel won and lost, creature cards, Blackjack's most chips held and hands won, the
  best flight run) and the characters you linked. No gear, place, gold or play time.
- **On the wire:** the hello's third part, after its version and games: `f:duel+poker,d:12+3,c:14,b:160+4+6,r:7,a:Tal`.
  `x` means the player keeps it to themselves; then other HUDs learn only the version and the games the HUD can
  play, which a game at a table needs. An older HUD reads the first two parts and leaves the rest. A ping is now
  answered with a hello too (by whisper), so the asker learns the answering HUD's version, games and profile.
- **Your choices** (A on MyPlace opens them below it, A again folds them): share or not, a favourite on each game,
  and a link on each of your characters. They are the same on all your characters (`ns.db.myPlace`). Your group
  hears a change 5 seconds later. The guild hears it at your next login, because the guild is spoken to rarely.
- **Each character is its own profile.** Characters link only two ways:
  - you link them: "these are my characters", from the characters the HUD keeps a record of on this account. Only
    a linked character names the others;
  - a guild note the game shows, read from the guild roster (public notes only), such as "alt of Remy",
    "Remy's alt", "Remys alt", "alt: Remy" or "Remy alt". The main must be a member.

  The HUD never guesses an alt any other way.
- **Alts are kept light.** The user: alts are "more just for convenience", since you aren't playing with them. A
  player's other characters (linked, or named by a guild note) show only as one small grey line under their name in
  the entry (`detail.aside`, `GuideWindow.lua`), never in the list or among the facts. Nothing lets one player's
  characters interact with each other: no comparing alts, no alt boards.
- **Other players:** their entries show what their HUD tells: its version ("says it is version"), their favourites
  and scores, and under their name the characters they linked and an alt named by a guild note. Numbers are capped and unknown fields are
  dropped, because another HUD can make anything up. A player on your ignore list has their profile dropped.

## Needs two players in the game

- Do GUILD, WHISPER, SAY and YELL arrive? Run `/cchud comm ping <name>` both ways, then read "messages".
- Does our own copy come back on each channel, and how fast?
- Does anything arrive as secret in a dungeon, a battleground or a fight? (We send nothing there, but others
  may.)
- Is any send refused, and with which answer (the report names the game's code)?
- Guild boards: join `guildfish` and `guildflight` on two characters in one guild, land a catch and finish a run,
  and check that each turns up on the other's Guild page and flight board within 3 minutes. Then log the second
  character out and back in, and check that the login ask brings the board back.
- Guild map: turn `guildmap` on for both, open the world map, and check that the triangle stands where the other
  player is, on their own zone and on the continent map. Walk into a dungeon and check that the triangle goes.
  Then read "guild map" in the debug report: are places ever secret outside instances?
- Poker: open a table in a party of two or three, sit down, and play a few hands to a showdown.
  - Do the cards whispered to each player arrive?
  - Does each HUD say the deal matched the sealed numbers?
  - Do the Horde and Alliance emblems sit right on the cards? Their part of the game's textures is a guess, from
    other addons.
  - What happens when a player goes into a dungeon or a fight mid-hand? Nothing is sent from there, so their turns
    time out.

# The player's character: voice, thoughts, dialogue and stories

A rundown for handing this work on: what exists, how it fits together, what is not done, and what to do next.
Written 2026-11-29. The writer's guide for new lines is [WRITING.md](WRITING.md).

## The idea

The player's character is **an everyday adventurer of their people, not a hero**. They say things out loud in
their people's voice, think in plain words, and recall stories they were told. Knowledge follows origin: a
tauren has a lot to say about Feralas and its past, a Forsaken knows it only from this season's news. Nothing
ever decides who the player's character is. There should be so much of it that the player does not see the
same thing twice for a long time.

## What exists

| Piece | Where | What it does |
|---|---|---|
| Characters in the windows | `ControllerCam_HUD_Narrative/Narrative.lua` | Vendor, banker, Postmaster, flight master, and you over your bags and at the water: a portrait and one line. Translated. |
| Commentary | `ControllerCam_HUD_Narrative/Commentary.lua`, `Remarks.lua` | Now and then a remark on a catch, a chest, a first boss kill, a new place, a job done, a level gained. Out loud (quoted, race voice, lips move) or a thought (pale, plain). On the card under your unit frame. Translated lines in `Remarks.lua`. |
| The stage | `ControllerCam_HUD_Narrative/Stage.lua` | Inside a margin as tall as a film's black bars: three rows and five places across (far left, left, centre, right, far right). A dialogue goes far left, far right, stepping down; a tale cascades one of three ways (down the centre; a diagonal through the middle; a wave across the four columns), a different way each time. At most two lines are readable at once. It is not under `UIParent`, so it stays readable while the camp scene or a flight's film fades the screen. |
| Stories module | `ControllerCam_HUD_Stories/Stories.lua` | Load-on-demand module, switch `stories`. Holds the voices and the tales, remembers what each character has heard, and decides when to tell. |
| A voice per people | `ControllerCam_HUD_Stories/Voice_*.lua` | Lines out loud for 10 occasions, thoughts for 5, thoughts about every zone (more for home, fewer for foreign lands), and 20 that fit anywhere. |
| Tales | `ControllerCam_HUD_Stories/Tales_*.lua` | Things the character was told: 2 to 5 passages and a closing question. A shelf per people, per side (Horde, Alliance) and one for the world. |
| Tales of each zone | `Tales_Kalimdor.lua`, `Tales_Eastern.lua` | Three tales for every zone and capital: its past, who lives there now and what troubles them, and a small local story. Told only in or over that zone, to any people and either side. |
| Writer's guide and checker | `docs/narrative/WRITING.md`, `check_voice.py` | The rules, the voices, the file format, the amounts; the checker enforces format and lengths. |

### When things are said

Stories on the stage, tales and exchanges alike, come at most once every 15 to 30 minutes (a new random
gap each time), and none, nor any passing thought, until a fight is 5 minutes behind you (S.GAP,
S.CALM_FOR). The table's own pacing applies within that.

| Moment | What happens | How often |
|---|---|---|
| Walking into a zone | A thought about the place from your people's point of view, sometimes with a word out loud. A zone you know may get another on a later visit until its lines are used up; then thoughts that fit anywhere. | At least 3 minutes apart; half of return visits |
| On a flight | Sometimes a word and a thought on taking off, as a two-spot dialogue. Then one tale, a long one if the flight has time for it. Not while the flight game is being played. Landing ends it. | One tale a flight, at least 2.5 minutes after the last |
| Camp scene | Either a word and a thought on the day, or a short tale that finishes before the camp's buffs come up. | Once a scene |
| A long ride | A thought every few minutes (often about the place), and now and then a short tale. | Thoughts 4 minutes apart, tales 10 |
| Fishing | The same, with thoughts of the water. | Thoughts 5 minutes apart, tales 10 |
| A level gained, a job done | A word out loud and a thought, where your people's voice has them. | |

A fight puts a tale away at once; it picks up at the same line two seconds after. A window does the same while
it is open. `/cchud story` (or its key binding) pauses or resumes, or tells one now. `/cchud storylater` (or its
key binding) stops the tale and puts stories off for half an hour. A tale counts as told once every passage has
come up; cut short, it will be told another time.

### How a tale is chosen (the "bookcases")

1. The character's tags are worked out once: their people, their side, and `World`.
2. Each data file starts with `if not S.Wants("Tag") then return end`, so only the shelves and the voice that
   match stay in memory. The other files stop at their first line.
3. To tell a tale: a shelf is drawn (people 3, side 2, world 2), then a tale from it that this character has not
   heard and that fits the time. A tale whose `at` is the map you are in is taken first 7 times in 10; the two
   zone shelves are used only that way, so a zone's tales are heard there and nowhere else.
4. What was told is saved per character (`storyMemory`). When every tale of the people's, side's and world's
   shelves has been heard, all start over.

### What is written so far

3,250 voice lines and 868 tales, all passing `check_voice.py`. Every playable people of this game has a voice:
the eight original races and both Skyborne.

| Voice | Out loud | Thoughts | Thoughts about places | Fit anywhere | Tales |
|---|---|---|---|---|---|
| Human | 100 | 62 | 148 over 46 zones | 20 | 62 |
| Dwarf | 100 | 62 | 144 over 46 zones | 20 | 62 |
| Gnome | 100 | 62 | 126 over 46 zones | 20 | 60 |
| Night elf (`NightElf`) | 100 | 62 | 154 over 46 zones | 20 | 60 |
| Orc | 100 | 62 | 152 over 46 zones | 20 | 62 |
| Forsaken (`Scourge`) | 100 | 62 | 144 over 46 zones | 20 | 60 |
| Tauren | 100 | 62 | 142 over 46 zones | 20 | 60 |
| Troll | 100 | 62 | 134 over 46 zones | 20 | 62 |
| High Order Skyborne | 100 | 62 | 144 over 51 places | 20 | 33 |
| Windshaper Skyborne | 100 | 62 | 142 over 51 places | 20 | 33 |

Shared shelves: World 70 tales, Horde 55, Alliance 55. Zone shelves: Kalimdor 63 (21 maps), Eastern Kingdoms 75
(25 maps), three a zone.

So a Forsaken character has 326 voice lines and 185 tales of their own to hear (60 Forsaken, 55 Horde, 70
World) before anything repeats, plus three tales in every zone they pass through (138 in all). About 40 of those
185 are long (4 or 5 passages), the ones a flight prefers. At one tale a flight and a few on the road, that is
some weeks of play.

The second round (2026-11-30) added: World +30, Horde +25, Alliance +25, each original people +10 or +12, each
Skyborne +8, and 6 flight and 6 ride thoughts to every voice. The writers' notes on what a person who knows the
lore should check are under "For the player to approve or strike".

Home lands get 6 place lines each, known lands 4, foreign lands 2. For a Forsaken, Tirisfal has 6 and Feralas
2; for a tauren, Feralas has 6.

The files take about 940 KB on disk; only the matching voice and shelves stay in memory (the zone and world
shelves for everyone, then one people's and one side's).

Goblins and worgen are not playable in this game: a goblin voice that was written by mistake is parked in
`docs/narrative/later/`, out of the module.

## Decisions made without asking (easy to change)

- **English only for the new lines.** The HUD's own texts are translated into nine languages; these are not.
  Several thousand lines times nine languages was too much to do well in one go. In another language of the
  game the Stories module stays quiet and the commentary keeps to its translated lines. The option's label,
  tip, key bindings and chat lines are translated.
- **Remarks stay on the card under your unit frame.** Only tales, and the flight and camp exchanges, use the
  four spots.
- **The speaker order is top left, bottom right, top right, bottom left.** One constant, `G.SPOTS` in
  `Stage.lua`.
- **Skyborne tales are mostly what they have been told since arriving.** Nothing is known of their history
  beyond the game's own place names, so nothing is stated. See "What is known about the Skyborne" in
  WRITING.md. Their shelves hold 25 tales, not 50.

- **A Skyborne is quiet until they first stand in the old world** (the player confirmed: they know nothing of
  the outside world until they arrive; the Windshapers in Mulgore). Their lines are a traveller's ("after
  Stormwind I expected home to look smaller"), so `newcomer = true` in their voice files holds everything back
  until the character has been in any of the old world's maps once. Before that they keep the commentary's
  short translated lines.
- **Names from later lore stay out.** The reviewers took out the name of the loa of the Darkspear dead, and
  hedged anything that comes from novels or later expansions as "they say".

## Trying the lines out (rehearsal)

`/cchud storytest` switches a rehearsal on, for the player to hear many lines in one sitting and answer them.
Not for playing with: it is kept until `/cchud storytest off`, and every login says it is on.

- Everything comes far sooner (`S.REHEARSAL` in Stories.lua): a thought of the road every 40 s, a tale every
  90 s, as many tales to a flight as it has time for (20 s apart), always a thought on walking into a zone.
- On foot counts as the road, but only thoughts of the place are thought then (the road's own lines are a
  rider's).
- `/cchud storytest here`: a thought about this place now. `reset`: this character has heard nothing again.
- Everything said or thought, on the stage or the commentary's card, is written down in `storyLog` (the HUD's
  saved variables, the last 300, with the zone, sub-zone and map number, and the tale's key).
  `/cchud storytest flag <a note>` puts a note on the last one. After a `/reload` the file can be read and the
  flagged lines found by their text (`rg` over ControllerCam_HUD_Stories) or the tale's key.

## For the player to approve or strike

The lore reviews listed what a person who knows the game should look at. The short version:

**Invented details about the Skyborne's home** (nothing historical, no named people):
1. Stormapples smell sharp and sweet, a little like the air before thunder, and the smell clings.
2. Pickers leave the last apple on every tree; nobody agrees why.
3. One windstone is said to hum; nobody agrees which. Children say it hums when a promise is about to break.
4. Where the creatures are seen: flutterflies in Thendal Grove and the Lowlands, cirrusflies overhead,
   galestriders on the Highlands ridge, shrieklings and prideclaws in Shadowgale, wind hollows that answer a gale.
5. Falaath's ruins are roofless walls that people walk past and do not talk about.
6. Talk of the Al'Aketh: lowered voices, gates shut at dusk in the Lowlands, nobody alone in Shadowgale, a
   story of a still figure on a ridge.
7. Valanaar is windy at every corner, and the two orders argue in its streets while filling each other's cups.
8. Sayings: "power is lent, never owned" (Windshaper); "a people of books" (High Order of themselves).

**Mild implications about the Skyborne that were left in**: a couple of High Order lines read as if their
people are long-lived ("Humans do not live long"), and one likens their pride to the night elves'.

**One Windshaper tale, `four_lords`**, has Horde shamans describing the elemental lords, shut away in realms
of their own. It is correct old lore told as hearsay, but the game's Skywall is the Skyborne's home, so a
player may connect the two. Strike the tale if that is unwanted.

**Lore the reviewers were less than sure of** (all worded as hearsay now): who spoke up for the Forsaken
joining the Horde (the old sources disagree: Magatha or Hamuul); whether Sen'jin told his tribe of his vision
before the orcs came; the trolls' war with the insect kingdom and the Zandalari's part against Hakkar;
Hammerfall having been an orc camp; refugees turned away at Gilneas's wall; the young prince of Stormwind
sheltering at Lordaeron's court; what each tauren tribe is known for.

**For the newer voices** (orc, human, dwarf, gnome, night elf), reviewers were less than sure of: the
War of the Three Hammers' names and order, which come from older printed sources; Brann as the youngest of the
king's brothers; whether the Deeprun Tram has a stretch under the sea; Ner'zhul's fate as "the darkest
rumour"; Doomhammer kept on show in Lordaeron's capital; who led the expedition through the Portal; when Faol
died; the Silithus war's sealed wall (kept vague). Several dwarf lines said out loud carry little brogue.

**Tauren myths**: five tales retell the Thunder Bluff books. A reviewer found the first drafts too close to
the books' wording and rewrote them from memory. Someone with the books open in the game should compare.

**The second round's writers asked for a look at** (all told as hearsay, names mostly left out):
- World:
  - `floating_city`: the necropolis over the Plaguelands, from the late patches.
  - `ashbringer`: the Mograine betrayal.
  - `black_one`: Deathwing's man-shape and his two children.
  - `eyes_shut`: the four great trees and the green dragons.
  - `elders`: the Lunar Festival.
- Horde:
  - `spirit_rise`: Forsaken trainers in the Pools of Vision.
  - `kargath`: why he cut off his hand.
  - `truce`: Brackenwall and Theramore.
  - `newcomers`: a Horde-shelf tale about the Windshapers arriving. Strike it if the Skyborne should stay out of the shared shelves.
- Alliance:
  - `hyjal_home`: a Lordaeron man at Hyjal with Jaina's people.
  - `three_banners`: battleground envoys in the capitals.
  - `prestor`: court gossip only.
- Orc and troll:
  - `prophet_raven` and `oracle_peak` (tauren): the raven-shaped seer.
  - `left_beyond`: which clans stayed beyond the Portal.
  - `sleepers`: druids asleep under Moonglade.
- Forsaken:
  - `praying`: whether the Light stings a Forsaken priest, which may be later lore.
  - `crusader`: a dreadlord behind the Scarlet Crusade.
- Human:
  - `elves_count`: why the high elves left the Alliance.
  - `players`: the play with no ending since the king went missing.
- Night elf: `circle`, whether the Cenarion Circle "takes no side, not even ours" sits right.
- Gnome: `span`, that the Thandol Span is tagged to the Wetlands.

## Not done

- **The game's weather is not confirmed.** The weather lines read `C_Weather.GetCurrentWeather` and
  `WEATHER_CHANGED`, which no installed addon uses and no debug report has seen yet. Without them nothing breaks:
  no weather thoughts, and the landing report says what the place is usually like. The debug report's Narrative
  section says what the game returned ("weather: rain, heavy (the game's type 1, intensity 0.9)") and how often
  the event came; the API probe lists `C_Weather`. The intensity's scale is a guess (0 to 1); on another scale
  only the kind is used.

- **Not seen in the game.** Everything here runs in the tests only. To look at first: where the four spots sit
  against the HUD (quest list top right, chat bottom left), whether the portrait shows beside a spoken line,
  the timing of lines, and whether the map numbers (1411 to 1458) are this client's.
- **Lore is not checked against a wiki.** Both big wikis' robots.txt bar automated readers, so a second reader
  went over every tale from its own knowledge instead, softening anything shaky to hearsay. A person who knows
  the lore should still read them.
- **The zone tales have had one lore pass by a lighter reviewer.** It only softens or removes; a person who
  knows the zones should read `Tales_Kalimdor.lua` and `Tales_Eastern.lua`.
- **No class shelves** (shaman, paladin and so on). The format allows them: a `Tales_Shaman.lua` with
  `S.Wants("Shaman")` needs one more tag in `S.Tags()`.
- **Celebrations** (a title and a sweep of light for a first boss kill, an upgrade put on, a level, a rare
  find) are planned and not built.
- **The camp scene's own line** (rested experience) still sits in the lower bar; it could move to the stage.
- **The weather is not in the changelog yet**: the changelog's first heading must match the released version (a
  test checks it), and the entry below went out in 1.6.9.

## Next steps, in order

1. Play with it: a flight, a camp, a long ride, a level. Note what sits badly on the screen.
2. More lines for any voice that runs thin in play (one writer per people works well: give it WRITING.md,
   the people's home, known and foreign lands, and a list of tale topics; then run the checker).
3. Class shelves.
4. Celebrations.
5. Translations, if wanted: one file per language and people, loaded the same way.

## Tests

`cd tests; CONTROLLERCAM_WOW_EXE=/nonexistent python -W ignore -m unittest test_controllercam_hud.Stories test_controllercam_hud.StoryBook test_controllercam_hud.Commentary test_controllercam_hud.Narrative`

## Changelog entry for the next release

The stories went out in 1.6.8. In 1.6.9 (in CHANGELOG.md): the weather, the thought on landing, sub-zone thoughts, the new stage, reading time, the rehearsal and the second round of tales. The draft below is kept for reference.

> **Your character notices the weather.** Where the game tells its weather, a quiet thought when it turns: rain
> coming on, a downpour, snow, a blizzard, a sandstorm, and the clearing after. Only once the new weather has
> held a while, at most every ten minutes, never indoors, in a dungeon or in the air. Under **Character
> commentary**.
> **The weather where you land is the game's own.** In the last half minute of a flight your character says
> what the report from where you land says ("Report from Booty Bay says it's pouring."), on screen and a
> different way each time. Once you are over that zone it is the game's weather there now; before that, or in a
> game that does not tell its weather, it is what the place is usually like, and says so. With the narrative
> off it is still said in chat. Not yet seen in the game: whether this game tells addons its weather shows in
> the debug report (Narrative: "weather: ...").
> **Off a flight, a thought about where you landed.** Never the weather once you are down: when you were last
> there and what you did then ("Back in Durotar. Last time was about a week ago, and I was level 14 then. I did a
> few jobs for them while I was here."), or what one of your people thinks of the place.
> **Into another part of a zone, now and then a thought about it** (a town, a lake): your people's lines for
> the place, and nothing where there are none left.
> **`/cchud storytest`** tries the stories out: far sooner, on foot too, every line written down to answer.
> - Fixed: walking into a place you once caught a single fish in (a city, say) got "My journal has 1 catches
>   from here." Your journal is mentioned now only for a place you have fished five times or more, as
>   "Catches from here in my journal: 12."

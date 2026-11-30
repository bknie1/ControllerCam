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
| The stage | `ControllerCam_HUD_Narrative/Stage.lua` | Four spots on the screen, inside a margin as tall as a film's black bars. Lines zig-zag top left, bottom right, top right, bottom left, like a dialogue. At most two are readable at once. It is not under `UIParent`, so it stays readable while the camp scene or a flight's film fades the screen. |
| Stories module | `ControllerCam_HUD_Stories/Stories.lua` | Load-on-demand module, switch `stories`. Holds the voices and the tales, remembers what each character has heard, and decides when to tell. |
| A voice per people | `ControllerCam_HUD_Stories/Voice_*.lua` | Lines out loud for 10 occasions, thoughts for 5, thoughts about every zone (more for home, fewer for foreign lands), and 20 that fit anywhere. |
| Tales | `ControllerCam_HUD_Stories/Tales_*.lua` | Things the character was told: 2 to 5 passages and a closing question. A shelf per people, per side (Horde, Alliance) and one for the world. |
| Tales of each zone | `Tales_Kalimdor.lua`, `Tales_Eastern.lua` | Three tales for every zone and capital: its past, who lives there now and what troubles them, and a small local story. Told only in or over that zone, to any people and either side. |
| Writer's guide and checker | `docs/narrative/WRITING.md`, `check_voice.py` | The rules, the voices, the file format, the amounts; the checker enforces format and lengths. |

### When things are said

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

3,130 voice lines and 688 tales, all passing `check_voice.py`. Every playable people of this game has a voice:
the eight original races and both Skyborne.

| Voice | Out loud | Thoughts | Thoughts about places | Fit anywhere | Tales |
|---|---|---|---|---|---|
| Human | 100 | 50 | 148 over 46 zones | 20 | 50 |
| Dwarf | 100 | 50 | 144 over 46 zones | 20 | 50 |
| Gnome | 100 | 50 | 126 over 46 zones | 20 | 50 |
| Night elf (`NightElf`) | 100 | 50 | 154 over 46 zones | 20 | 50 |
| Orc | 100 | 50 | 152 over 46 zones | 20 | 50 |
| Forsaken (`Scourge`) | 100 | 50 | 144 over 46 zones | 20 | 50 |
| Tauren | 100 | 50 | 142 over 46 zones | 20 | 50 |
| Troll | 100 | 50 | 134 over 46 zones | 20 | 50 |
| High Order Skyborne | 100 | 50 | 144 over 51 places | 20 | 25 |
| Windshaper Skyborne | 100 | 50 | 142 over 51 places | 20 | 25 |

Shared shelves: World 40 tales, Horde 30, Alliance 30. Zone shelves: Kalimdor 63 (21 maps), Eastern Kingdoms 75
(25 maps), three a zone.

So a Forsaken character has 314 voice lines and 120 tales of their own to hear (50 Forsaken, 30 Horde, 40
World) before anything repeats, plus three tales in every zone they pass through (138 in all). At one tale a
flight and a few on the road, that is some weeks of play.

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

## Not done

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
- **No changelog entry yet**: the changelog's first heading must match the released version (a test checks
  it), so the entry below waits for the next version.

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

> **Stories your character recalls.** Your character is an everyday adventurer of their people and has heard
> things. On a flight, by a camp fire, on a long ride or while the line is out, a story they were told comes
> back to them across the screen, a passage at a time, and leaves a question. They also have far more to say
> out loud, and thoughts about each place as one of their people would see it: a tauren knows Feralas, a
> Forsaken knows Tirisfal. Every zone has stories of its own, told there. Nothing repeats until the rest has
> been told. A Skyborne says nothing of the wider world until they have set foot in it. A fight puts a story away and it
> picks up after. `/cchud story` pauses it or tells one now; `/cchud storylater` puts stories off for half an
> hour; both have key bindings. Its own switch, **Stories your character recalls** (`/cchud stories`), under
> the narrative's. Every people has a voice of its own. Written in English only for now. A new module: restart the game, and link its folder
> (`docs/link_modules.ps1`) when playing from a checkout. Not yet seen in the game.

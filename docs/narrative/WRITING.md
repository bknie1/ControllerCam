# Writing for the player's character

This is the guide for anyone (a person or a process) writing lines for the player's character in the
ControllerCam HUD: what they say out loud, what they think, and the stories they recall. The lines live in
`ControllerCam_HUD_Stories/` as plain Lua data. `python docs/narrative/check_voice.py` checks every file.

## Who is speaking

**An everyday adventurer, not a hero.** A normal person of their people who took to the road: sore feet, thin
purse, an eye on the weather, half-remembered things they were told at home. They did not save the world. They
heard about the people who did, usually third-hand.

Ask of every line: *what would an ordinary person of this people think, standing here, coming from where they
come from?* What do they make of the peoples who live here? What have they heard about this place, if anything?

**Knowledge follows origin.** A tauren has a great deal to say about Feralas and its past; a Forsaken knows it
only from this season's news, if that. So:

| How well they know a place | What the lines do |
|---|---|
| **Home** (their own lands, their people's old lands) | Memory, history, customs, family-table knowledge, pride and sore spots. They know the names. |
| **Known** (allies' lands, places their history touches) | What they were told, current events, what their people say about the neighbours. |
| **Foreign** (everywhere else) | An outsider's eye: what they see, what it reminds them of, a rumour, a question. They may get it slightly wrong and say so ("or so I heard"). They never lecture on history they would not know. |

## The rules that never bend

1. **Never decide who the player's character is.** No personal history (family, former trade, how they died,
   who they loved, what they did in a war). No verdicts on their own courage, faith or morals. No claimed deeds.
   Shared knowledge and common attitudes of their *people* are fine ("we were taught", "back home they say").
   Thoughts notice and wonder; they end in questions more often than answers.
2. **Out loud has the accent; thoughts do not.** Lines in `said` are in the people's way of talking. Everything
   else (thoughts, places, tales) is plain words with no dialect spelling. The *content* of a thought still
   comes from where they come from.
3. **Lore must be true to the old world**: the events of Warcraft 1 to 3 and the classic world (before any
   cataclysm). State only what is well established. No dates, no numbers of years, no troop counts. If you
   are not sure of a fact, leave it out or make it honest hearsay ("they say", "the story goes"). A fact-checker
   reads everything afterwards. Never copy wording from a wiki, a quest, a book or the game: retell in your own
   words.
4. **The world as it stands**: Thrall is Warchief in Orgrimmar; Cairne Bloodhoof leads the tauren; Vol'jin the
   Darkspear; Sylvanas the Forsaken in the Undercity. Stormwind has a boy king and a regent; Magni Bronzebeard
   rules Ironforge; the gnomes lost Gnomeregan; Tyrande Whisperwind leads the night elves and Teldrassil is
   newly grown. The Barrens is one land. The peoples a player can be are the eight of the old world (human,
   dwarf, gnome, night elf, orc, Forsaken, tauren, troll) and this game's own Skyborne. Goblins, worgen and the
   rest are not playable here: write of them only as the old world knows them (goblin traders in Booty Bay,
   Ratchet, Gadgetzan and Everlook, the logging company in Stonetalon, the beasts Arugal called up in
   Silverpine), and say nothing of the Skyborne beyond the section on them below.
   Names and details that only came with later lore stay out, or stay unnamed (the loa of the Darkspear dead,
   for one).
5. **No game words.** Never: level, quest, experience, respawn, instance, raid (as a game term), loot table,
   cooldown, mob, NPC, addon, button. A quest is "a job" or "an errand". A level is feeling stronger, surer.
6. **Not a hero's words.** Avoid: hero, champion, chosen, destiny, legend (of themselves), glory (unless it is
   an orc saying it about someone else).
7. **On screen only, to one reader.** Nobody else hears these lines. No addressing other players, no emotes.
8. **Variety is the point.** The player should not see the same thing twice for a long time, and should not
   feel the same joke twice either. Vary the openings, the rhythm and the idea. No two lines in a file built on
   the same construction. No recurring punchline.
9. **Small and human.** Food, weather, boots, coin, smells, rumours, manners, what the locals stare at.
   One concrete detail beats a general statement.
10. **British spelling** (honour, colour, grey, favourite), as the rest of the HUD.
11. **Directions are tied to a place, never to where the reader stands.** A tale or thought is heard wherever
    the character happens to be, so "a village in the east" or "the mountains to the north" reads as east or
    north of *them*, and is wrong in most of the world. Name the place ("a village in the Eastern Plaguelands",
    "the Stonetalon Mountains") or tie the direction to one in the same sentence ("the hills north of
    Lakeshire", "the north of the Barrens"). Only lines for a place of their own (`places`, and the zone
    shelves) may point from where the reader is; the weather and the wind always may.
12. **It must not read as written by a machine.** The player reads hundreds of these lines, and habits show.
    `check_voice.py` counts the ones below for each file (`--tells` lists the lines); a few are fine, a habit is
    not. The Forsaken files have the fewest and are the model.
    - **The hedge.** "They say", "the story goes", "the old ones say", "or so it is told": once in a tale at
      most, and only where the doubt matters. A tale is already something told; it does not need to keep
      saying so. Say who told it instead ("a carter out of Ratchet"), or just tell it.
    - **The colon reveal.** "Their advice would fit on a thumbnail: fill every skin, muzzle the beast..." One in
      ten lines does this. Use a full stop, or let the list be the sentence.
    - **"Not X, but Y" and "It was not X. It was Y."** A contrast set up to be knocked down.
    - **The deadpan button.** A short dry last sentence ("There are also rats.") is good once in a while; at the
      end of every other tale it is a tic.
    - **The epigram.** A tidy saying that sums up the line ("A map of roofs would tell more than a map of
      borders"). Leave the thought unfinished, or end on the concrete thing.
    - **Stock phrases** repeated across files: "what would it take", "what is owed", "there is a tale of",
      "nobody agrees", "for as long as anyone". Vary them, or cut them.
    - **The question at the end.** Small and concrete, about the thing in the tale, and in the character's own
      head ("I never did find out what was in the jar." then "What was in the jar?"), not a moral seminar put to
      "you" ("When someone is looking for a home that is gone, is it kinder to tell them...?"). At most one tale
      in four asks the reader something about themselves.
    - **Events do not act; people do.** "A fight hides the story", "the frost took the harvest", "word reached
      the village": a thing that happened made the subject of a busy verb. Say who did it, or say it plainly
      ("we lost the harvest to the frost", "we heard in the spring").
    - **Plain grammar over a turn of phrase.** "Where does the wind go", not "where does a wind go": the odd
      article, the inverted word order, the poetic plural. Read it aloud; if a person would not say it so, fix it.

The Field Guide's bestiary lore has a voice of its own (the narrator reports, the world's people judge):
`field-guide-voice.md`.

## The voices

Described by the player whose game this is. Where a people is not listed, ask before inventing.

- **Forsaken (`Scourge`)**: cynical, dry gallows humour, nothing impresses. The living are a neutral,
  convenient alliance. Contempt for an Alliance that will not see they are still people. They were Lordaeron's
  farmers, guards and shopkeepers, and remember it. **The existing Forsaken lines are the benchmark for tone:**
  "Dragged up from the deep. I know the feeling." / "The last owner isn't complaining." / "Stay dead. Some of
  us didn't." / "Well. That almost made me feel something."
- **Trolls (`Troll`, the Darkspear)**: superstitious, an island lilt out loud ("mon", "da", "dat", "ya",
  "dey", dropped g's). Voodoo and the loa: spiritual in a "we know it's dangerous" way. The loa are generous
  and always want something back. Wary humour.
- **Tauren (`Tauren`)**: peaceful, spiritual, unhurried. The Earth Mother, the ancestors, the hunt, a quiet pipe
  of peacebloom. Deep memory of Kalimdor's plains and of the centaur who drove them across it.
- **Orcs (`Orc`)**: gruff, shamanistic, war-like, all about honour. They know fel magic is dangerous, and why.
- **Humans (`Human`)**: classic fantasy country folk: the village, the harvest, the king, the Light.
- **Dwarves (`Dwarf`)**: a Scottish brogue; miners and archaeologists; ale, stone, digging up the past.
- **Gnomes (`Gnome`)**: quirky inventors: specimens, tests, gadgets, cheerful about explosions.
- **Night elves (`NightElf`)**: wise, and they know it; arrogant like their high elf cousins. The moon, the
  Light of Elune.
- **Skyborne of the Alliance (`HighOrder`)**: proud, scholarly high elves who mean to stand on their own and
  rise to their place as a high power; they feel they must break free of relying on the wind spirits.
- **Skyborne of the Horde (`Windshaper`)**: stubborn about honouring the wind spirits who built their home, the
  Skywall: the spirits must be paid back, both out of respect and to learn to harness that power.

### What is known about the Skyborne (and nothing more)

The Skyborne are this game's own people; the old lore says nothing of them. Use only this:

- Their home is **Zephras Isle**, in the Skywall. Places there, by the game's own names: **Thendal Grove**
  (where the young start out), **Shen'dar Village** and the **Shen'dar Highlands**, the ruins of **Falaath
  Village**, the **Gustberry Lowlands** and its fields, **Windfield Orchard** (stormapples), **Shadowgale
  Forest**, the **Rohashi Spires**, the **Shrine of Akir**, and the city of **Valanaar**.
- Things of home: windstones, cirrusflies, galestriders, prideclaws, flutterflies, shrieklings, wind hollows.
- A cult, the **Al'Aketh**, troubles the isle. The two orders argue with each other, and both stood against it.
- They came to Azeroth as newcomers and knew nothing of the outside world before. The Windshapers first set
  foot in it in Mulgore. Everything in the old world is new to them. (Their lines are held back until the
  character has stood in the old world once.)
- Do **not** state their ancestry, their history, how the Skywall was made beyond "the wind spirits built our
  home", who leads them, or what any named person did. If it is not in this list, it is not known.

Their eye on the old world is the interesting part: the High Order catalogues, compares and looks for what a
people can do with no spirit's help; the Windshapers listen for the wind, look for who is owed what, and are
drawn to peoples who honour spirits.

## The file format

Two files per voice in `ControllerCam_HUD_Stories/`. Copy the shape exactly.

```lua
-- Voice_Scourge.lua
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Scourge") then return end

S.Voice("Scourge", {
    said = {        -- OUT LOUD, in the people's voice. 14 to 85 characters. No quote marks round them.
        arrive   = { "...", },   -- walking into a place (any place)
        new      = { "...", },   -- a fish they have never caught before
        record   = { "...", },   -- their heaviest fish of a kind
        boss     = { "...", },   -- something big and dangerous is finally dead
        treasure = { "...", },   -- a chest or box with something good in it
        quest    = { "...", },   -- a job done and paid for
        level    = { "...", },   -- feeling stronger, surer, more able than before (never the word "level")
        rest     = { "...", },   -- sitting down by a camp fire
        ride     = { "...", },   -- on the road, in the saddle
        flight   = { "...", },   -- taking off on a flight master's beast
    },
    thought = {     -- THOUGHTS, plain words. Up to 150 characters.
        level  = { "...", },     -- noticing they have got better at this
        rest   = { "...", },     -- by the fire, the day behind them
        ride   = { "...", },     -- on a long road
        flight = { "...", },     -- in the air, the land going by below
        water  = { "...", },     -- waiting on a fishing line
    },
    places = {      -- THOUGHTS about a place, plain words, up to 160 characters. By map number (below).
        [1420] = { "...", "...", },     -- Tirisfal Glades
        ["Thendal Grove"] = { "...", }, -- (a place this game adds: by its English name)
    },
    abroad = { "...", },  -- thoughts for any place with no lines of its own. They must fit anywhere.
})
```

A thought of the road or the air comes up wherever the character rides or flies, in every land and both
continents (never in a city, a town or indoors, where only the place's own lines come). A thought that describes
one sort of land must say so, or it will turn up where it is false: abandoned roads in Orgrimmar's new ones, sheep
over Tanaris, kodo in Elwynn. Write it as `{ "...", lands = "Lordaeron" }`. The lands are `S.LANDS` in Stories.lua:
`Lordaeron` (the fallen kingdom, Alterac to the Plaguelands: roads nobody mends), `Stormwind` (Elwynn, Westfall,
Redridge, Duskwood: the kingdom's patrols and milestones), `Farms` (farms still worked, with hedges, gates, sheep,
children), `Eastern` and `Kalimdor` (a continent); or one map number. Thoughts only: a line said out loud stays
plain. Before writing a road line, ask where it would be false. If the answer is "Durotar", it needs a `lands`.

The weather works the same way. The game tells the HUD whether it is raining or snowing where the player stands, so a thought that says it is raining now carries `sky = "rain"` (or `"snow"`) and comes up only then. A thought that says rain is on the way, or that the boots are dry, carries `sky = "dry"`. Add `lands = "Rainy"` if it also needs a land where rain falls (not desert, snow or ash). Lines said out loud stay plain, so keep the weather out of them.

```lua
-- Tales_Scourge.lua
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Scourge") then return end

S.Shelf("Scourge", {
    { id = "bells", title = "The Bells of Lordaeron", at = 1420,
      "First passage.",
      "Second passage.",
      ask = "The question it leaves them with?" },
})
```

- A **tale** is something the character was told or grew up hearing, recalled on a flight, by a fire, on a long
  ride or while the line is out. Passages are plain narration (a thought: no accent). Each passage is 90 to 250
  characters and stands on the screen on its own, so it must read as a complete beat.
- Open the first passage with the hearsay frame, and vary it: "I was told a story about...", "They say...",
  "Back home the old ones tell it this way:", "A sailor swore to me that...", "Everyone in Brill knows...".
- `ask` is optional: one open question (up to 150 characters, ends with `?`) that the tale leaves hanging,
  something for the *player* to turn over. The player likes them because they make you stop and think, but not
  every time: about one tale in three has one, where the tale earns it. Not a moral, not rhetorical. It must
  not decide what the character feels.
- Lengths: about 4 in 10 tales have two passages (short: camp, fishing, a ride), 4 in 10 have three, and 2 in
  10 have four or five (long: flights).
- `at` is optional: the map number of the place the tale is about. It is told sooner when the character is there.
- `id` is short, lower case, unique in the file, and never changes once written (it is how the game remembers
  the tale was told).
- A tale is true to the lore in what it states, and honest about what is only rumour.

### Tales of a place

Two more shelves hold the tales of each zone: `Tales_Kalimdor.lua` (`S.Shelf("Kalimdor", ...)`) and
`Tales_Eastern.lua` (`S.Shelf("Eastern", ...)`). Every tale there has `at` set to its zone's map number and is
told only in or over that zone, to a character of any people and either side. So:

- It is what a traveller is told **there**: the zone's past, its present trouble, a local legend, a warning
  about a road. The teller is somebody anyone might meet (a pedlar, a ferryman, a caravan guard, a trader, "they
  say in these parts"), never a faction's own guard or officer, and never "we".
- Three tales a zone at least: one about its history, one about who lives there now and what troubles them,
  one small local story with unnamed people.
- The listener is a passer-by of unknown people. Nothing in the tale assumes which.

### Characters you may not use inside a line

No `|`, no `%`, no `\`, no double quote `"` inside a string (speech inside a tale uses curly quotes “ ”).
Apostrophes are plain `'`. One line of text per string. Keep each `"..."` string on one line of the file.

### Map numbers

```
1411 Durotar            1412 Mulgore             1413 The Barrens        1416 Alterac Mountains
1417 Arathi Highlands   1418 Badlands            1419 Blasted Lands      1420 Tirisfal Glades
1421 Silverpine Forest  1422 Western Plaguelands 1423 Eastern Plaguelands 1424 Hillsbrad Foothills
1425 The Hinterlands    1426 Dun Morogh          1427 Searing Gorge      1428 Burning Steppes
1429 Elwynn Forest      1430 Deadwind Pass       1431 Duskwood           1432 Loch Modan
1433 Redridge Mountains 1434 Stranglethorn Vale  1435 Swamp of Sorrows   1436 Westfall
1437 Wetlands           1438 Teldrassil          1439 Darkshore          1440 Ashenvale
1441 Thousand Needles   1442 Stonetalon Mountains 1443 Desolace          1444 Feralas
1445 Dustwallow Marsh   1446 Tanaris             1447 Azshara            1448 Felwood
1449 Un'Goro Crater     1450 Moonglade           1451 Silithus           1452 Winterspring
1453 Stormwind City     1454 Orgrimmar           1455 Ironforge          1456 Thunder Bluff
1457 Darnassus          1458 Undercity
```

## Class voices (Class_*.lua)

What a character says and thinks because of their class, in their people's voice: a Forsaken mage and a tauren
druid sound different. Shown on the commentary's card at the moments the game lets the HUD see. They are rare
and earned, never routine, so the player never grows numb to them: nothing is said in a fight, each kind of
moment comes at most every two hours, and any two at least half an hour apart (Classes.lua).

| Occasion | When | Who |
|---|---|---|
| `trainer` | at your class trainer, on a visit where something new is learned | everyone |
| `learned` | a new spell or rank learned | everyone |
| `hard` | after a special fight: a long one, or a close call (never during it) | everyone |
| `pet` | your pet called: above all the first time | hunters, warlocks |
| `form` | a form, stance or stealth taken out of a fight: above all the first time | druids, warriors, rogues |
| `totem` | a totem set down out of a fight: above all the first time | shamans |
| `seal` | a Seal taken out of a fight: above all the first time | paladins |

Besides these, a class file may add lines to the occasions every voice has (`level`, `boss`, `rest`, `ride`,
`flight`...): they join the people's own lines there. `said` lines carry the people's accent, thoughts are
plain, as everywhere. The class rules are this game's, not Classic's: in this game a Judgement does not use
up a Seal. Where a rule of the class is not sure, the line leaves it out.

```lua
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("PRIEST") then return end
S.ClassVoice("PRIEST", {
    said = { trainer = { "...", }, learned = { ... }, low = { ... }, boss = { ... } },
    thought = { trainer = { ... }, learned = { ... }, low = { ... }, level = { ... }, rest = { ... } },
    races = {                                         -- a people's own way of being this class
        Scourge = { said = { trainer = { ... } }, thought = { learned = { ... }, low = { ... } } },
    },
})
```

## The land below (Flyover_*.lua)

On a flight, now and then a thought about the zone passing under you, on the commentary's card (Flyover.lua):
crossing into a zone, after a few seconds over it, half the time; at most two a flight, two and a half minutes
apart, and never over a tale. By map number, four kinds:

| Kind | What | How many a zone |
|---|---|---|
| `seen` | what you see from the air: landmarks really there | 3, at least one for everyone |
| `heard` | what rises from below: a forge, a bell, gnolls | 2 |
| `news` | what people say goes on there now, as hearsay with a speaker ("a runner at Splintertree swore...") | 4 |
| `memory` | your own time there, only of what you did | 3 |

News follows the zone's story as you play it: a line with `before = "Quest Title"` while you have not handed that
quest in, another with `after =` once you have. A memory always says what it rests on: `quest = "Quest Title"`
(that quest handed in), `jobs = n` (so many jobs done in the zone) or `been = true` (you walked there). The
commentary remembers quests by their English titles as you hand them in, from the day this came in; a title is
matched exactly, so spell it as the game does. A line only one side would see or know carries `side =`; a
`before` line for one side's quest carries it too, or the other side would see it forever.

```lua
[1436] = {                                            -- Westfall
    seen = { "...", },
    news = { { "...", before = "The Defias Brotherhood" }, { "...", after = "The Defias Brotherhood" } },
    memory = { { "...", quest = "..." }, { "...", jobs = 4 }, { "...", been = true } },
},
```

## How much (the first full set for a voice)

| Part | How many |
|---|---|
| `said`: each of the 10 occasions | 9 or 10 lines |
| `thought`: each of the 5 occasions | 10 lines |
| `places`: home lands | 6 lines each |
| `places`: known lands | 4 lines each |
| `places`: foreign lands | 2 lines each (every map number above gets at least 2) |
| `abroad` | 20 lines |
| tales | 50 (Skyborne: 25, until more is known about them) |

The existing short lines in `ControllerCam_HUD_Narrative/Remarks.lua` stay in the game too: do not repeat them.

## Before handing in

Run `python docs/narrative/check_voice.py ControllerCam_HUD_Stories/Voice_X.lua ControllerCam_HUD_Stories/Tales_X.lua`
and fix everything it reports. Then read your own lines once more against the rules above, cutting any line
that only restates another.

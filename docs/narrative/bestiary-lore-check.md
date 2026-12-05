# Field Guide lore: facts to check

The bestiary's lore (`ControllerCam_HUD_Guide/BestiaryLore.lua`) tells the old world before the Cataclysm. On
2026-12-02 the user asked for it to draw hard on the wikis and the game's own lore. Every kin was then checked
page by page against the Warcraft Wiki (warcraft.wiki.gg), including the quests it records. The lore takes facts
only, told in its own words, and copies no wiki or game text. Anything the wiki dates to Cataclysm or later is left
out.

The wiki's robots rules bar AI crawlers and AI training, but allow other agents to read pages for reference. So
the guide reads one page at a time for a fact check, and never runs a bulk or scripted crawl. Wowhead's rules are
the same.

## Corrected after the wiki check (2026-12-02)

| Kin | Was | Now |
|---|---|---|
| moonrage | Gnolls of Silverpine | Worgen: the cursed people of Pyrewood Village. A new people, worgen (Arugal, Shadowfang Keep, the bite, Duskwood's Nightbane). KIN_NAMES says "Moonrage Worgen". |
| centaur | Cairne drove them out of Mulgore | Thrall's orcs and Cairne drove them out of the Barrens, so the tauren could settle Mulgore. |
| razormane | The tribe holds the Kraul and the Downs; a matriarch speaks to thorns | The Kraul is the Razorfen tribe's (Charlga Razorflank) and the Downs the Death's Head's. These moved to the quilboar part. The Razormane hold the Razormane Grounds, Thorn Hill and Blackthorn Ridge. |
| windfury | Also in the canyons of Thousand Needles | Windfury Ridge in Mulgore only. The Needles' harpies are the Screeching. |
| burning | "Drunk on demon fire" | Given over to the demons' corruption. Ragefire Chasm belongs to the Searing Blade, a separate cult. |
| twilight | Ogres and orcs in the clan | A clan of orcs led by the ogre Cho'gall. Silithus has windstones, not standing stones. |
| thistlefur | North Ashenvale; scouts lost from Astranaar | West Ashenvale. The sentinel scouts watched the tribe, and none are said to be lost. |
| foulweald | East Ashenvale by the lumber camps; a totem mound | Greenpaw Village under Chief Murgut. The mound is not found, so it came out. |
| redridge, shadowhide | Armed and fed by the Blackrock; carry Blackrock messages | The Blackrock tie is Cataclysm-only and came out. The Shadowhide serve the mage Morganth. |
| riverpaw | Only the People's Militia | Defias ties added. The Militia stays (Gryan Stoutmantle, Sentinel Hill). |
| mosshide, mudsnout, palemane | The Menethil road; the Alterac foothills; a cave | Mosshide Fen below Dun Algaz; Nethander Stead; Palemane Rock. |
| ogre, gordunni | Some clans were here before the Portal | Not so: the clans came through the Portal and scattered after the Second War. When the Gordunni came is unknown. |
| dunemaul | Raid the Gadgetzan caravans | Not found. The Dunemaul Compound, Gor'marok the Ravager. |
| dreadmaul | By the Portal, watched by Nethergarde | They serve the demon Razelikh under Grol the Destroyer. |
| naga | Murlocs serve them | Not so in the old world; they are allies in Blackfathom Deeps. The tie to the Highborne stays as the night elves' belief. |
| slitherblade | An island temple | Ranazjar Isle with its serpent statue. |
| satyr | The Highborne gave themselves to the Legion | Sargeras cursed Xavius for failing the Legion, and Xavius spread the curse. |
| tunnel | Near the dam | Dens west of Thelsamar and the Silver Stream Mine. |
| southsea | "Southsea Pirates", north of Ratchet | Southsea Freebooters (KIN_NAMES too), on the Merchant Coast around Ratchet. |
| galak | Freewind's tauren at war with them, drums at night | The Splithoof flame, put out only by moonwell water, and Camp E'thok. The drums story came out. |

## The Riverglades and the longer parts (2026-12-04)

The player asked for more lore, so every part is now a paragraph of five to eight sentences (`check_voice.py`:
300 to 900 characters). New tables for WoW: Forever's own land, south-east of Khaz Modan: `riverglades`,
`sunnyglade` and `krol'dok` (ogres), and a Riverglades part for the Twilight's Hammer. Facts from single-page reads
of warcraft.wiki.gg (its pages for World of Warcraft: Forever): Riverglades, Krol'dok Stronghold, Sunnyglade,
Bolder'ok, Twilight's Hammer, Twilight Commander Zarmok, Overlord Mugg.

| Fact | Source | Note |
|---|---|---|
| Sunnyglade: a rich Stormwind town, sacked in the First War; one mage tower spared; survivors enslaved | Sunnyglade | |
| Windstead founded by escaped families; Meadowsbrook and Farholde by freed captives; the town never rebuilt | Sunnyglade | Forever's version, not Warcraft I's |
| Roderick the Unbroken held a bridge, lost an arm; Demar Brant and Sir Howard Armstrong reached the ruins | Sunnyglade | |
| The Hammer holds Sunnyglade and digs in the caves under it; the Brotherhood of the Horse fights on | Sunnyglade, Riverglades | what they dig for: unknown |
| Hammer ogres and Stormreaver orcs fled to the Riverglades after the Tomb of Sargeras; Cho'gall there is only a whisper | Riverglades | |
| Siege of Farholde ended when Fern Crimsonleaf killed the Horde's leaders; the Horde fled to Krol'dok Stronghold | Riverglades | |
| Krol'dok: Overlord Mugg (two centurions), Slavecrusher Grox, War Handler Ashka, Bossman Toof, Nar'gurk, Kroog (rare) | Krol'dok Stronghold, Overlord Mugg | |
| Twilight Commander Zarmok: an orc of the Hammer, enrages; ears and bangles asked for | Twilight Commander Zarmok, Krol'dok Stronghold | the quest-givers are not on the wiki |
| Bolder'ok's ogres left the Hammer and stand with the Horde | Riverglades | Bolder'ok's own page is a stub |
| Alliance: Demar Brant (Farholde Keep); Horde: Krom'rosh (Rog'mar); goblins: Melbin Powderfuse (Powderfuse Port) | Riverglades | Krom'rosh and Rog'mar have no pages yet |
| Blackfathom: Kelris's head wanted in Darnassus and Thunder Bluff; the Earthen Ring at Zoram'gar | classic quests | from memory of the classic quests: check |

The wiki's "Twilight Brute" page is a later Grim Batol creature, not the Riverglades one: not used.

### Written from memory in the long parts (check these first)

Every part is now a paragraph, written in six batches; each batch's facts and their pages are in
`bestiary-lore-sources.md`. These came from memory, not a page read this time:

- Scarlet Crusade: Fairbanks put to death for telling how Renault killed Alexandros Mograine.
- Blackfathom: Kelris's head wanted in Darnassus and Thunder Bluff; the Earthen Ring at Zoram'gar.
- Firegut: Oralius's jobs at Morgan's Vigil. Dreadmaul: the amulet pieces held by Grol, Allistarj and Sevine.
- Ogres: Sandfury trolls and pirates as Gadgetzan's other neighbours.
- Thistlefur: Ruul Snowhoof held at Thistlefur Village. Southsea: Andre Firebeard wanted in Gadgetzan.
- Windfury: "wind witches". Naga: Goldtooth's Maclure necklace, Rackmore's chest keys.
- Removed as Cataclysm-era: Jango Spothide (Riverpaw), Yorla Darksnare and the Ironforge gold (Mosshide).
- Forever's own, kept on purpose: the Shadowhide at Krol'dok Stronghold, Spitelash on Durotar's Deadeye Shore,
  the Brotherhood of the Horse and the siege of Farholde (riverglades parts 5 and 6).

## The voice pass (2026-12-05)

Every part now carries the voices of the world's own people, from the classic quest texts (see
field-guide-voice.md). New corrections: Marshal McBride, not Deputy Willem, gives the Northshire kobold job; the
Thistlefur live north of Astranaar; the Deathknell armbands go to Executor Arren; Or'Kalar serving Mug'thol and
Andi Lynn's Dunemaul job are confirmed by classic quests; Karang's "show of force" against Chief Murgut is in the
classic job after all; the Krom'zar banner and Kolk's spirit are confirmed.

Still doubtful: Fleet Master Firallon as the giver of the Bloodsail's last job ('sea dawg', the admiral's hat);
Baron Vardus's signed contract (from a search summary); Draz'Zilb's race; Korin Fel's husband as Drum Fel; Thule
Ravenclaw on Fenris Isle; Slavecrusher Grox over the slaves; three of the Nightbane kinds; Ashcrombe in a cell;
Dalar's trinkets line; the Windfury and Burning Blade creature kinds; Sputtervalve and Yarrog unnamed on their
pages; Makaba Flathoof as the giver against Grundig Darkcloud; the Abyssal dukes' signets; Je'neu's fathom core.

## The plain-prose pass (2026-12-05)

Every part was rewritten in plain prose, and doubtful facts were checked against warcraft.wiki.gg and Wowhead's
classic pages (each batch's notes are at the end of bestiary-lore-sources.md).

Corrected:
- Goldtooth holds Bernice Stonefield's necklace, not the Maclures'.
- Argent Guard Thaelrid, inside Blackfathom Deeps, asks for Kelris's head; Darnassus and Thunder Bluff don't.
- The cult's Abyssal Council is watched from Cenarion Hold by Bor Wildmane.
- Fairbanks is not executed in the old game; he lies undead in a hidden chamber of the cathedral.
- Andre Firebeard's poster and head belong to Steamwheedle Port and Bilgewhizzle, not Gadgetzan.
- Gor'tesh's head goes on top of Dreadmaul Rock.
- The ogre magi, not the two-headed ogres as such, are the clever ones.
- Uthek the Wise is a woman and the Gelkis shaman.
- The Shadowhide pendants go to Theocritus; Mudsnout blossoms are white mushrooms.
- The Hammer reached the Riverglades during the Second War; only Alden Amberhall survived the charge at Farholde,
  and no page mentions a statue of Fern Crimsonleaf.
- Morin Cloudstalker, not Baine, gives the job against the Venture Company's Mulgore mine.
- The orcs left Sunnyglade's mage tower standing to study human magic.

Cut as later lore: Prince Xavalis of the Jadefire and their range into Moonglade, Krol's disappearance (Outland),
the "show of force" reason for the job against Chief Murgut.

Still doubtful (from memory or from a creature's name only):
- Darsok Swiftdagger as the giver of the Witchwing jobs; the names of the Windfury harpy kinds.
- Burning Blade acolytes summoning imps and voidwalkers.
- The Krom'zar banner job; "the Gelkis are the most civilised and speak Common"; Agama'gor on the old Barrens map.
- Thule Ravenclaw on Fenris Isle; the Elixir of Agony as Apothecary Lydon's job; Calor as the giver against the
  Nightbane; Slavecrusher Grox in charge of the slaves (from his title).
- Varimathras as the Horde's giver for the Scarlet Monastery; Bloodsail warlocks and mages; Lost Rigger Cove's name.
- Who gives the Dunemaul Compound job (perhaps Andi Lynn, unnamed in the text) and the Alliance job against Lord
  Shalzaru (unnamed in the text); the kinds of Tunnel Rat kobold.
- Deputy Willem's job against the Echo Ridge kobolds (added from memory to the kobold part 6).
- The Blackfathom givers in the Twilight's Hammer part 4 (Thaelrid, the Earthen Ring and the sapphires of
  Aku'mai) and Twilight's Shroud, whose direction no page gives.

## Still to check (the wiki did not settle these)

| Kin | Fact | Doubt |
|---|---|---|
| kolkar | The Horde in the Barrens wants Barak Kodobane, Hezrul Bloodmark and Verog dead | Their roles are from quest names only. |
| razormane | Kreenig Snarlsnout leads the raids from Thorn Hill; blood shards are traded for the boar's blessings | From memory of the Crossroads quests. The wiki read gave his name only. |
| bristleback | Red Rocks trespass; Agama'gor in the Barrens | The quest's era. Is Agama'gor from the old world? |
| witchwing, windfury, bloodfury | Serena Bloodfeather, Sister Hatelash, the Bloodfury Ripper; Sun Rock Retreat sends travellers | The leaders are on the wiki. Sun Rock is from memory. |
| venture | Gerenzo Wrenchwhistle, Boss Copperplug, Sputtervalve, the Mulgore mine | All on the wiki. Check that Gerenzo belongs to the old world. |
| burning | Dreadmist Peak's demon seed; Thrall suspects friends in Orgrimmar | Quest memory. |
| grimtotem | Arnak Grimtotem at Darkcloud; Freewind's spies; Magatha on Elder Rise | The wiki gives Elder Rise only in its RPG section. Magatha does stand there in the old game. |
| twilight | Cenarion Hold collects signets and crests | Cenarion Hold is not named on the wiki page that was read. |
| gelkis | Uthek the Wise sends the bold after Khan Jehn | The quest names fit. The quest giver is from memory. |
| bloodsail | Warlocks and mages in the crews | From the mobs' names, not the wiki. |
| syndicate | Perenolde's mistress wears Taretha's necklace | The wiki cites it. Check that the quest is the Horde's. |
| mosshide | Yorla Darksnare and Ironforge's gold | The wiki read gives it, but whether Yorla is a gnoll is unclear. |
| redridge | Yowler; the Everstill bridge supplies; the Gnoll War under Garfang | Yowler and Garfang are on the wiki. The quest's era is not checked. |
| shadowhide | Morganth's pendants, Magistrate Solomon | The wiki gives the pendants. Solomon as the one paying is from memory. |
| boulderfist | Krol led the clan into the Horde and is missing | From the wiki's summary text only. |
| dustbelcher | Tho'grun and the Sign of the Earth | Read on the wiki. |
| firegut | Morgan's Vigil wants them gone | The quest's faction and place. |
| dreadmaul | Grol holds a piece of Razelikh's amulet | From memory of the quest. |
| hatecrest | Feathermoon drove out Lord Shalzaru | The wiki says Shalzaru is "removed". The quest is Alliance. |
| spitelash | Warlord Krellian at Eldarath | On the wiki. |
| jadefire | Prince Xavalis | The wiki does not date him. |
| murloc | Oracles as a rank; the Vile Fin, Greymist, Bluegill and Mirefin tribes | The wiki read has no oracle rank. The game has Murloc Minor Oracles in Redridge. |
| kobold | Kobold tunnelers | A mob name (Fargodeep). The wiki has no such rank. |
| worgen | Duskwood's Nightbane; Arugal "keeps them as his children" | Nightbane is from memory. The phrase is a paraphrase of Arugal's own words. |

## What is not written yet (next batches)

The Blackrock, Dragonmaw and Dark Iron (orcs and dwarves of the Eastern Kingdoms); the trolls (Frostmane,
Bloodscalp, Skullsplitter, Witherbark, Vilebranch, Smolderthorn, Sandfury); the troggs (Rockjaw, Stonesplinter);
the Defias Brotherhood; the leper gnomes; the silithid; the Bloodfeather, Gnarlpine, Blackwood and Deadwood, which
are already in KIN_NAMES; the Razorfen and Death's Head quilboar, which have no kin name yet; and the beasts by
family. Each batch starts with the wiki pages for its kins, read one at a time, and then the writing.

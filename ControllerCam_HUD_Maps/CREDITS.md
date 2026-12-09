# Dungeon maps: credits

## Maps of the dungeons new in WoW: Forever

The maps in `Media/Maps` are by **Santiago Reyes** (WoWMaps, <https://sreyesmaps.com>), from his
"Proyecto Atlas de Azeroth: Forever": Hall of Thanes, Ruins of Lordaeron, City of Dalaran, Excavation Site:
Wetlands, The Drowned City, Krol'dok Stronghold, Alcaz Prison, Blackmaw Hold and Shaper's Terrace.

They are used with his permission, which he gives to addons and other free projects on these terms:

- he is credited (his own credit is on every one of his maps, and he is named here and in the README);
- his watermark and the credits on the maps stay as they are (the maps are only scaled to fit the game, never
  cropped or painted over: `docs/make_dungeon_maps.py`);
- nobody sells them or charges for them.

**They are his, and not covered by the HUD's MIT licence.** Anyone who copies them out of this addon needs his
permission: see his site.

## The classic dungeon maps

The maps of the classic dungeons are the game's own pictures, shown by the game's own file numbers. Nothing of them
is in this addon.

## The quests of each dungeon

The table of dungeon quests in `DungeonQuestData.lua` holds facts gathered by hand from the **Warcraft Wiki**
(<https://warcraft.wiki.gg>), whose text is under CC BY-SA 4.0: each quest's number, name, side, level and the
level it needs, who gives it and where, who takes it back, and which quest comes before it. Where a quest's page gives
no spot for its giver, the spot comes from the giver's own page, and only for a city whose map is still the classic
one. No quest text is copied.
Each entry names its source (`src`). Forever's own quests come from the wiki's pages for World of Warcraft: Forever;
the classic dungeons' quests come from its classic pages.

Where many quest givers stand comes from **Wowhead**'s pages for World of Warcraft: Forever
(<https://www.wowhead.com/forever>): the spot on Forever's own map where each quest starts, read one page at a time at
the user's request, because the wiki's coordinates are retail ones and miss on the zones Cataclysm reshaped. The rest
come from Wowhead's guide "Every Dungeon Quest in WoW Forever"
(<https://www.wowhead.com/forever/guide/dungeons/every-dungeon-quest-location>), which the user opened: its zone, town
and map spot for each giver. Only those coordinates and place names are taken, as facts; nothing else of Wowhead's is
used. The town or part of the zone shown beside a giver (`at`) comes from those pages or from the giver's page on the
Warcraft Wiki, where it names the place plainly (taking where the giver stood before the Cataclysm).

What the game says always wins over this table: a quest you have done, have in your log or are offered is shown as the
game has it.

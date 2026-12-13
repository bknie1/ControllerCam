# ControllerCam + HUD (CCHUD) for Gamepad

**An all-in-one interface for playing World of Warcraft: Forever on a controller.**

The game's Gamepad UI gets you moving and fighting, but plenty still asks for a mouse: sorting and selling from your bags, the bank, reading quest text, finding a dungeon's quests, comparing gear. ControllerCam fills those gaps, so you can play a whole evening without touching the mouse. It is made for controller players, not as one more addon for mouse and keyboard: each part is there because the controller had no good way to do it, or because it reads better from the couch.

It is built in parts, and you keep only the ones you want:

- **The camera** (ControllerCam): an over-the-shoulder Action camera straight away, with a profile for every situation.
- **The HUD** (ControllerCam: HUD, optional): your frames and cast bar, bags, bank and vendor you can work with the controller, button icons for your pad, and a screen that fades out of the way between fights.
- **Modules**, each an addon of its own: nameplates, party and raid frames, dungeon maps, quest talk, the Field Guide, the auction house Market, fishing and more. A module you switch off is not loaded at all: its files are not read and nothing of it runs.
- **Extras**: Tinderbox (a card game), the flight game, campfire scenes and stories. They are for the quiet moments between pulls, not things you need. They are on when you install, and each one is off with a single switch.

## The camera

Install it and you get an **Action camera** straight away: a close third-person view over your shoulder, head tracking, and a camera that follows where you run. Prefer something calmer? `/ccam use hybrid` or `/ccam use classic` and you are there. Every situation (mounted, combat, raid, city, ...) can use its own profile.

## Install

Copy the `ControllerCam` folder into `World of Warcraft\_forever_\Interface\AddOns\`, or install the release zip with WoWUp (GitHub source). **Turn off DynamicCam** (or any other camera addon): two addons changing the same camera settings fight each other. ControllerCam prints a warning if it finds DynamicCam loaded.

## Quick start

| Command | What it does |
| --- | --- |
| `/ccam use recommended` | The recommended mix (default for a new install): Action, with calmer profiles for cities, mounts, flying, raids (also `/ccam starter`) |
| `/ccam use action` | Action camera everywhere |
| `/ccam use hybrid` | Between Classic and Action |
| `/ccam use classic` | The game's camera |
| `/ccam help` | Everything else |

Options: **Options > AddOns > ControllerCam** (a page with the situations, and a *Profiles* page to edit and share). Left-click a profile button to go to the next profile, right-click for the previous one.

## Built-in profiles

| Profile | Feel |
| --- | --- |
| **Action** | Over the right shoulder up close, easing to the middle as you zoom out, turning toward your target most when you are near (see [By zoom view](#by-zoom-view)). Head tracking on, dynamic pitch, camera follows your movement. You run facing your movement out of combat and strafe in combat. |
| **Hybrid** | Medium distance, light shoulder offset, gentle head tracking. |
| **Shooter** | Tight camera, strong shoulder offset, fast stick aim, strafing in combat. |
| **Tactical** | Even closer and steadier; the character always turns with the camera. |
| **Cinematic** | Slow and wide with strong head tracking and dynamic pitch. |
| **Target focus** | The camera leans toward your target and NPCs you talk to. |
| **Raid view** | Far, steady, no offset or head tracking. |
| **Mounted cruise** | Far camera that swings behind you while riding. |
| **Flying** | Far camera that follows your climb and dive. |
| **Town stroll** | Relaxed, slower camera for cities. |
| **Classic** | Every setting ControllerCam manages goes back to the game's default: for those who only want the HUD. |

Built-in profiles are locked by default. Make a copy (`/ccam copy action "My Action"` or the *Make a copy* button) and change that, or tick **Advanced: show and edit every setting** on the Profiles page (`/ccam advanced on`) to change the built-in ones directly. The settings come in groups (Zoom, Shoulder, Targets, Head tracking, Smoothing, Controller, Facing), each setting with a line saying what it does. An edited built-in profile is marked *(edited)*, and *Reset to original* (`/ccam reset <profile>`) brings the original back.

The camera following the terrain (`cameraTerrainTilt`) is off in every built-in profile except Classic. A profile that does not mention it leaves **your own setting** alone and puts it back if another profile changed it; set it per profile in the Profiles page or with `/ccam edit <profile> followTerrain on|off|default` (for this setting, `default` means your own).

A profile lists only what it wants different. **Everything it does not mention goes back to the game's default**, so switching profiles never leaves settings behind. (Camera distance is the exception: a profile without a distance leaves your zoom alone.)

Every profile has a description: hover a profile button in the options (it also lists every setting the profile changes), or type `/ccam describe <profile>`.

## Situations

A profile can be chosen for each situation. The first one that applies, from the top, wins:

1. In a vehicle
2. Flying
3. Swimming
4. Mounted
5. In combat
6. Fishing (from the moment you cast your line, and between casts while the pole stays in your hands)
7. In a raid
8. In a dungeon
9. Indoors
10. In a city or inn
11. Everywhere else (default)

A situation with no profile is skipped, so the next one down applies. The recommended setup leaves *In combat* and *Indoors* empty on purpose: you keep the camera of the place you are in. *Fishing* starts on the Shooter profile, a close view over your shoulder at the float (`/ccam set fishing none` clears it). Assign one with `/ccam set combat shooter`, or `/ccam set indoors shooter` for a closer view inside buildings (use `none` to clear it).

A situation is kept for a moment after it ends (1.5 seconds by default, `/ccam delay <s>`) so the camera does not flicker when you hop on and off a mount.

`/ccam force <profile>` uses a profile no matter what, until `/ccam auto`.

## By zoom view

The over-the-shoulder offset and the target focus can follow your camera distance. Action sets them for six views; each value holds across its view and eases into the next:

| View | Yards | Offset | Target focus |
| --- | --- | --- | --- |
| First person | 0 to 1 | 0 | 0% |
| Over the shoulder | 2 to 3.5 | 1.5 | 100% |
| Upper body | 4.5 to 6 | 1.5 | 100% |
| Whole body | 7 to 10 | 1 | 60% |
| Mid range | 13 to 20 | 0 | 30% |
| Zoomed out | 24 and more | 0 | 0% |

With **Advanced** on, the Shoulder and Targets groups have a switch for each and a slider for each view. The exact points can be edited too (zoom in yards : value), in the same place or, for the offset, with

```
/ccam curve "My Action" 0:2 8:2 20:0
```

Up to 12 points; between points the value changes in a straight line. `/ccam curve "My Action"` with no points removes the curve. `/ccam offset <percent>` (or the slider on the first page) makes every profile's offset stronger or weaker, and `/ccam flip` mirrors every offset to the other shoulder. Positive offsets are meant as the right shoulder; if yours looks like the left, use `/ccam flip`.

**Field of view** can follow the zoom in the same way, if the game has a field of view setting add-ons can change. None is confirmed in the Forever client, so the addon asks while it runs (`/ccam info` says what it found). The values are shares of your own field of view, and no built-in profile sets one.

## Head tracking

Head tracking (the camera moves a little with your character's head and body) is part of Action, Hybrid, Shooter, Cinematic and others. The settings are in the Profiles page: strength, strength while standing, strength while moving, and range. Strength 0 switches it off.

## Sharing profiles

`/ccam export <profile>` shows a string starting with `CC1:`. Give it to someone; they run `/ccam import <string>` (or use *Import* in the Profiles page). Strings are checked before anything is stored: format version, checksum, only known settings, every value inside its allowed range, size limits. A string that fails any check changes nothing and the addon says why. Strings from a newer ControllerCam are refused with a message to update.

## Commands

```
/ccam                                  status
/ccam list                             the profiles, with descriptions
/ccam describe <profile>               what a profile feels like and every setting it changes
/ccam use <profile>                    one profile everywhere
/ccam starter                          the recommended setup
/ccam set <situation> <profile|none>   vehicle, flying, swimming, mounted, combat, raid, dungeon, city, default
/ccam force <profile> | auto
/ccam save <name>                      save your current camera settings as a profile
/ccam copy <profile> [new name]
/ccam edit <profile> <setting> <value|default>     /ccam settings lists the settings
/ccam curve <profile> <zoom:offset ...>
/ccam advanced [on|off]               allow editing the built-in profiles
/ccam reset <profile>                  put an edited built-in profile back to its original
/ccam delete <profile>
/ccam export <profile> | import <string>
/ccam flip | delay <s>
/ccam offset <percent>                 the shoulder offset's strength in every profile
/ccam on | off                         off restores the camera settings you had before
/ccam info                             zoom, shoulder offset and motion settings right now (troubleshooting)
/ccam config | help
```

Profile names can be typed in part (`/ccam use cla`) or quoted (`/ccam use "Town stroll"`). The alias `/controllercam` works too.

## How it behaves

- **UI reloads.** Switching the Gamepad UI on or off reloads the interface. Anything kept only in memory is lost, so ControllerCam saves what matters: your profiles, the profile of each situation, the camera settings you had before it touched them (restored by `/ccam off`), and the motion-sickness settings it had to switch off. Your camera distance is not reset by a reload.
- **Camera distance.** A profile's distance is only where the camera starts when its situation begins; zoom in or out from there as you like. No profile limits how far out you can go: ControllerCam opens the game's maximum zoom-out all the way (and `/ccam off` puts yours back).
- **Combat.** The game refuses to change some CVars during combat. A refused setting is retried when combat ends; the rest are applied right away.
- **Motion-sickness settings.** The shoulder offset, dynamic pitch, target focus and head tracking only work while the game's *Keep Character Centered* and *Reduce Unexpected Movement* settings are off. While a profile uses any of those features, ControllerCam switches them off and puts them back afterwards. In the Gamepad UI the game forces its own temporary values for them, so there the temporary value is overridden instead of your stored one.
- **Camera settings used** (all names were found in the Forever client): `cameraDistanceMaxZoomFactor`, `GamePadCameraYawSpeed`, `GamePadCameraPitchSpeed`, `GamepadCameraFollowOnStick`, `CameraFollowOnStick`, `CameraFollowYawSpeed`, `CameraFollowPitchSpeed`, `CameraFollowGamepadAdjustDelay`, `GamePadFaceMovementMaxAngle`, `GamePadFaceMovementMaxAngleCombat`, `GamePadTurnWithCamera`, `GamePadFaceMovementMount`, `GamePadFaceMovementSwimming`, `GamePadFaceMovementFreeFlying`, `test_cameraOverShoulder`, `test_cameraDynamicPitch`, `test_cameraDynamicPitchBaseFovPad` (how far dynamic pitch tilts, set per profile; this one name is not yet checked against the client), `test_cameraHeadMovement*`, `test_cameraTargetFocus*`, `cameraSmoothStyle`, `cameraTerrainTilt`, plus the two motion-sickness settings above. Speeds are stored as multiples of the game's own default (`x1.25`), so the profiles do not depend on a guessed default value. One name is not confirmed and is only asked for while the game runs: `cameraFov` (see [By zoom view](#by-zoom-view)).

## ControllerCam: HUD

The download has a second, optional addon: **ControllerCam: HUD**, a controller interface for the Gamepad UI. The first time it loads it asks whether you want it (**Camera + HUD**) or the camera alone (**Camera only**), and does nothing until you answer; `/cchud on` and `/cchud off` change your mind later. Once on, it runs while the Gamepad UI is in use (the setting [InputSwap](https://github.com/bknie1/InputSwap) switches) and steps aside in the mouse and keyboard UI. Turning it off, or removing it, leaves the game as it was. The design rules are in [docs/DESIGN.md](docs/DESIGN.md).

Playing with mouse and keyboard? See the [mouse and keyboard guide](docs/mouse-and-keyboard.md).

| Part | What it does |
| --- | --- |
| Unit frames | Slim player, pet, target, target-of-target and focus frames: class colours, a damage trail, hit flashes, low-health pulse, combat glow. Drag them in the game's Edit Mode. |
| Party and raid | Our look drawn over the game's own party and raid frames. The game's frames keep doing the targeting (also the D-pad group targeting) and keep their options and position. |
| Nameplates | Our look on the game's nameplates: name with the player's title, guild or NPC job, level, health and power bars, cast bar with the cast's target, a clear mark on your target. Friends show only their name until they fight. Each part can be switched off. Stands down when another nameplate addon is loaded. Inside dungeons and raids, where the game keeps friendly nameplates to itself, its own options show your party as class-coloured names without bars, like ours, with the game's bars back for a fight (a switch; another hides them). |
| Hit effects | Your hits make the bar they land on flash in the damage school's colour and shake in that school's way; crits hit harder. |
| Cast bar | Yours, drawn where the game's own cast bar sits, with an animation for the kind of cast (`/cchud casttest` plays them all). |
| Shields | A shield flares as a ward round the health bar of whoever has it (your target, your focus, you), in its school's colour, and fades when it breaks. |
| Fishing | With a pole in your hands your interact button casts and hooks (`/cchud fishkey rt` names another button). The cast bar moves to the middle of the screen with a line and a float. Where your target frame sits: the water's name, your skill, its fish ("?" until landed there) and how you stand on your guild's board. At the bottom: bait, catches and the ones that got away. A double press puts your best bait on. `/cchud journal` (or Y between casts) opens the Field Guide at its Fish page: every catch, a made-up weight, your heaviest of each, its stars, lures, the guild board, and lore. Optional: a small game while the float is out (`/cchud fishgame on`). |
| Button icons | The game's own icon style for the controller in use: found by itself, or `/cchud padicons xbox`, `playstation`, `switch`, `steam`, `generic`. |
| Target extras | Your effects on the target, and combo points. |
| Vendor and bank | The vendor's Sell junk button asks what to sell: junk by your rules, or weapons and armor up to a quality (listed and confirmed first). Optional auto-sell. Repairs as soon as a repairing vendor opens (optionally from the guild bank). Items marked for the bank are deposited with `/cchud deposit`. |
| Bags | Sort your bags (and the bank while it is open) with one action, using the game's own sorting. Item tooltips count what you hold in bags and bank and on your other characters; `/cchud gold` totals your gold. |
| Controller actions | While a bank, vendor, trade or mailbox is open, R3 moves the item you point at and sorts when you point at nothing; holding R3 on an item asks what to do with it (try on, mark, details, destroy); L3 is never taken (it stays your auto-run). *Quick move* sells, deposits or withdraws the item you point at. *Mark item* tags it junk, kept or bank. *Sort* tidies your bags. Bind them under Keybindings > AddOns > ControllerCam. |
| Quest list | Optional, each a switch: only the quests of the zone you are in; no group quests while alone; only the nearest few; nearest first; a recommended order. `/cchud questplan` says a recommended order in chat. Your own tracking comes back when they are off. |
| Quests your party shares | In a party, each quest someone else is on too is marked: their names beside it in the quest list, in class colours, and a square in each one's colour before its name in the quest log. |
| Gamepad bars | Optional: hide the heavy art behind the gamepad action bars and draw them smaller. |
| Chat and map | The chat windows fade after a few quiet seconds; channel change notices in one line; gold sellers and repeated adverts hidden (`/cchud spam` shows what was); your coordinates under the world map. |
| Dungeon maps | On the world map, **LB** (or the **Dungeons** button beside the map's path) opens the Dungeons window. Outside a dungeon it opens only when you ask. First a list, over the left of the game's map: the dungeons of this zone, so nothing further on is given away, and **RB** widens it to this continent or all of them (kept). Up and down choose; right goes in, and only then does the dungeon's map show. In a dungeon: its map, up and down the floor, left and right the wing (Scarlet Monastery, Dire Maul), and its log down the right: its quests (yours with what is left to do, as your quest log changes, even when the log files them under the zone; the rest of their chains and the ones the map offers, with where each starts) and its bosses with what you saw them drop. **RB** there marks the next quest on your map. A click of the right stick shows or hides the log, and the stick scrolls it. **B** backs out a level, **LB** closes the window. A, X and Y stay the game's (Y opens a quest's menu in the quest log beside it), and while any menu or pop-up of the game's is open (a quest's Untrack / Abandon menu, say) the window takes no button at all. Inside a dungeon the game has no map for, the world map shows the dungeon's map, at the floor you were last on there. An option (off) marks each dungeon's way in on the zone map, once you have walked in there or the game says where it is. The dungeons new in WoW: Forever are drawn by [Santiago Reyes](https://sreyesmaps.com), the classic ones are the game's own. |
| Look | The game's own frames dressed like the HUD while the Gamepad UI is in use: gamepad buttons, tooltips, buffs, quest tracker, minimap, chat, and a smaller experience bar. Each part has its own switch, and everything goes back as it was when switched off. |
| Native Options | Target of target, the Cooldown Manager and the personal resource display are the game's settings: a switch here flips the game's setting, and the HUD never forces one on. |

Options are under Options > AddOns > ControllerCam > HUD (its main page starts with a Modules list: take only the parts you want). `/cchud help` (or `/chud help`) lists the commands, `/cchud demo` plays a made-up fight to show how the frames react, and `/cchud check` compares what is on screen with the settings.

## What is not verified

- Everything was checked against the names and descriptions inside the Forever client and against a mocked game API, **not in the live game**. In particular: whether a positive shoulder offset is the right shoulder, whether the head-tracking ranges (0 to 1, 0 to 2 and 1 to 10) match what the game accepts, and how the Gamepad UI treats the temporary override.
- Everything is translated into German, Spanish (Spain and Mexico), French, Italian, Korean, Brazilian Portuguese, Russian, Simplified Chinese and Traditional Chinese: the interface, the profile descriptions, the tooltips and the `/ccam help` text. The translations are machine-quality; corrections are welcome. Anything missing falls back to English.

## Testing

```
pip install lupa
python tests/test_controllercam.py
python tests/test_controllercam_hud.py
```

The HUD has its own tests, including a grid that runs every combination of its main switches in both interface styles and checks that turning it off leaves the game untouched.

The tests run the real addon files in a Lua 5.1 interpreter against a mocked WoW API (`tests/wow_mock.lua`). They cover the schema and built-in profiles, import/export validation, situations and priorities, applying and restoring CVars, combat retries, UI-reload persistence, the motion-sickness handling, slash commands, the options panel and localization.

## Credits and license

MIT, see [LICENSE](LICENSE). Copyright (c) 2026 bknie1.

The maps of the dungeons new in WoW: Forever (in `ControllerCam_HUD_Maps/Media/Maps`) are by **Santiago Reyes** ([sreyesmaps.com](https://sreyesmaps.com), "Proyecto Atlas de Azeroth: Forever"), used with his permission: he is credited, his watermark and credits stay on the maps, and they are never sold. They are his, and not covered by the MIT licence; see [ControllerCam_HUD_Maps/CREDITS.md](ControllerCam_HUD_Maps/CREDITS.md). The classic dungeon maps are the game's own, shown by its file numbers.

ControllerCam is an independent implementation. It was inspired by [DynamicCam](https://github.com/mpstark/DynamicCam) (MIT, mpstark and LudiusMaximus), which pioneered per-situation camera settings for WoW, and the HUD by [Improved Forever](https://github.com/markgravity/ImprovedForever) (MIT, markg). No code or presets from either are included.

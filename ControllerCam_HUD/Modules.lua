-- ControllerCam HUD: the modules, each an addon of its own that is loaded only while it is switched on.
-- A part you switch off costs nothing: its files are not read, its frames are never made, nothing of it runs.
--   * The switches are here, in the core, so each is always in the options and in /cchud, loaded or not.
--   * A module is loaded (C_AddOns.LoadAddOn) once the settings are read, when one of its switches is on, and at
--     once when you switch it on during play (after combat). Its other settings register as it loads.
--   * Switched off it stops at once, as every part does; its memory is freed at your next /reload.
--   * Its settings are kept while it is not loaded (Core.lua keeps what no setting claims).
--   * A command or key binding of a module that is off says how to switch it on.
-- The modules' files start with `local ns = ControllerCamHUD.ns`: one namespace for the HUD and its modules.

local ADDON, ns = ...
local L = ns.L

-- Each module: its addon (the folder), the switches that load it, its other settings that /cchud export carries
-- while it is not loaded (with their defaults), what it needs loaded first (its toc's Dependencies, which the
-- game loads by itself), its commands besides the switches', and the key bindings (Bindings.xml) it answers
local MODULES = {
    { addon = "ControllerCam_HUD_Nameplates", switches = { "nameplates" },
      keys = { plateValue = false, plateCrowd = true, plateKin = true, plateDebuffs = true, plateAllDebuffs = false, plateBuffs = true,
               plateCC = true, plateThreat = true, threatPercent = false, plateQuest = true, plateMotion = true,
               plateTitles = true, plateSubtitles = true, plateFriendBars = true, plateFriendsGame = false,
               platePower = true, plateCastTarget = true, platePercent = true, plateTargetName = true,
               plateLevels = true, plateCompact = false, plateCastAlert = true, plateClassIcons = true,
               plateServiceIcons = true, plateHoverNPC = false, plateObjects = false, plateSize = 2,
               plateName = 1, plateLook = 1, plateMini = true, plateFriendsInside = true,
               plateFriendsHide = false },
      commands = { "names", "platealldebuffs", "platebuffs", "platecastalert", "platecasttarget", "platecc",
                   "plateclassicons", "platecompact", "platecrowd", "platedebuffs", "platefriendbars", "platefriendsgame",
                   "platefriendshide", "platefriendsinside", "platehovernpc", "platekin", "platelevels", "platelook", "platemini",
                   "platemotion", "platename", "plateobjects", "platepercent", "platepower", "platequest", "plates",
                   "plateserviceicons", "platesize", "platesubtitles", "platetargetname", "platethreat",
                   "platetitles", "platevalue", "threatpercent" } },
    { addon = "ControllerCam_HUD_Group", switches = { "group" }, keys = { healerFrames = 2, partyCures = true },
      commands = { "healerframes", "partycures" } },
    { addon = "ControllerCam_HUD_Numbers",
      switches = { "numbers", "readyAlerts", "soonCallouts", "soonBuffs", "stackFull", "trackBuffs", "bigMoments",
                   "abilityRumble" },
      keys = { momentPlace = 1 },
      commands = { "momentplace", "momenttest" } },
    { addon = "ControllerCam_HUD_Bags", switches = { "bagWindow" }, keys = { bagOrder = 2 }, commands = { "bagorder" } },
    { addon = "ControllerCam_HUD_Market", switches = { "ahPanel" },
      keys = { ahVoice = true, ahShowKept = false, ahCandles = false, ahTicker = true, ahFirst = true, ahExchange = true,
               ahBagsAway = true },
      commands = { "ahbags", "ahcandles", "ahexchange", "ahfirst", "ahinfo", "ahkept", "ahticker", "ahvoice", "market" }, bindings = { "ControllerCamHUD_Market" } },
    { addon = "ControllerCam_HUD_Mentor", switches = { "skillPlan", "skillBank", "farmList" },
      keys = { farmSide = 1 },
      commands = { "farm", "levelplan" },
      bindings = { "ControllerCamHUD_SkillPlan", "ControllerCamHUD_Farm", "ControllerCamHUD_FarmAdd" } },
    { addon = "ControllerCam_HUD_Transmog", switches = { "transmogSets", "tipAppearance" } },
    { addon = "ControllerCam_HUD_Compass", switches = { "compass" }, keys = { compassPlace = 1 },
      commands = { "compassdemo", "compassplace" } },
    { addon = "ControllerCam_HUD_Fishing", switches = { "fishMode", "fishJournal", "fishPanel" },
      keys = { fishRecast = true, fishBait = true, fishHideBars = true, fishGame = true, fishJournalKey = true,
               guildFish = true },
      commands = { "fish", "fishbait", "fishgame", "fishhidebars", "fishjournalkey", "fishkey", "fishplay",
                   "fishrecast", "guildfish", "journal" },
      bindings = { "ControllerCamHUD_Fishing", "ControllerCamHUD_FishJournal" } },
    { addon = "ControllerCam_HUD_Narrative", switches = { "narrative" }, keys = { commentary = true },
      commands = { "commentary" } },
    { addon = "ControllerCam_HUD_Stories", switches = { "stories" },
      needs = { "ControllerCam_HUD_Narrative" },       -- told on the narrative's stage, in the commentary's voice
      commands = { "story", "storylater", "storytest" },
      bindings = { "ControllerCamHUD_Story", "ControllerCamHUD_StoryLater" } },
    { addon = "ControllerCam_HUD_Campfire", switches = { "campScene" }, commands = { "campfire" } },
    { addon = "ControllerCam_HUD_Flights", switches = { "flights", "flightScene", "flightGame" },
      keys = { flightRider = true, flightWeather = true, flightOrbit = true, guildFlight = true },
      needs = { "ControllerCam_HUD_Campfire" },        -- the flight on film is the camp fire's film
      commands = { "flightorbit", "flightplay", "flightrider", "flightscores", "flightweather", "guildflight", "routes" },
      bindings = { "ControllerCamHUD_FlightGame" } },
    { addon = "ControllerCam_HUD_Guide", switches = { "fieldGuide" }, keys = { guideFills = false, guideScale = 1, guideFullText = 1.6, guideLook = 1, guideMacro = true, guideNews = true,
                                                                       guideChord = true, guideSound = true, guideBagButton = true },
      commands = { "basics", "guide", "guidebar", "guidebagbutton", "guidechord", "guidefull", "guidelook", "guidemacro", "guidenews",
                   "guidesize", "guidesound", "guidetext" },
      bindings = { "ControllerCamHUD_FieldGuide" } },
    { addon = "ControllerCam_HUD_Maps", switches = { "dungeonMaps" }, keys = { dungeonMapsInline = false },
      commands = { "dungeonmenu" } },
    { addon = "ControllerCam_HUD_Talk", switches = { "questTalk" } },
    { addon = "ControllerCam_HUD_Cards", switches = { "cardTable" },
      commands = { "squabble", "twentytwo", "bones", "poker", "blackjack", "dice", "liarsdice", "tinderbox", "duel" },
      bindings = { "ControllerCamHUD_Poker", "ControllerCamHUD_Blackjack", "ControllerCamHUD_LiarsDice", "ControllerCamHUD_Duel" } },
}

local MO = { list = MODULES, byAddon = {}, bySwitch = {}, byCommand = {} }
ns.ModuleList = MO
for _, m in ipairs(MODULES) do
    m.state = "off"           -- off, loaded, missing (no folder), disabled (unticked in the AddOns list) or refused
    MO.byAddon[m.addon] = m
    for _, key in ipairs(m.switches) do MO.bySwitch[key] = m end
    for _, cmd in ipairs(m.commands or {}) do MO.byCommand[cmd] = m end
end

---------------------------------------------------------------------------
-- The switches (their own words, as they were in each module)
---------------------------------------------------------------------------
ns.RegisterSetting({
    key = "nameplates", kind = "boolean", default = true, command = "nameplates", section = "Nameplates",
    label = "Nameplates",
    tip = "our look on nameplates (your nameplate options still apply)",
})

ns.RegisterSetting({
    key = "group", kind = "boolean", default = true, command = "group", section = "Frames",
    label = "Party and raid frames",
    tip = "our look over the party and raid frames (you can still target from them, and their options still apply)",
})

ns.RegisterSetting({
    key = "numbers", kind = "boolean", default = true, command = "numbers", section = "Frames",
    label = "Stylized numbers on you",
    tip = "the damage and healing you take pop up like your own hits, in place of the scrolling combat text (only while combat text on you is turned on in the game's options)",
})

ns.RegisterSetting({
    key = "readyAlerts", kind = "boolean", default = true, command = "ready", section = "Frames",
    label = "Abilities ready",
    tip = "when an ability you can only use for a moment becomes usable (Mongoose Bite, Overpower, Revenge, Riposte, Counterattack) or lights up on your bar, it appears in red at the top of your cooldown callouts and stays there while you can use it",
})

ns.RegisterSetting({
    key = "soonCallouts", kind = "boolean", default = true, command = "cdcallout", section = "Frames",
    label = "Cooldowns coming back",
    tip = "your key abilities rise and grow beside your character in the last two seconds of their cooldown, then pop gold the moment they are ready (in place of a cooldown bar)",
})

ns.RegisterSetting({
    key = "soonBuffs", kind = "boolean", default = true, command = "buffcallout", section = "Frames",
    label = "Buffs wearing off",
    tip = "a buff you cast on yourself (a Seal, Holy Shield, a shout or shield) appears with your cooldowns as it runs out, and in red the moment it is gone, also when it is used up early",
})

ns.RegisterSetting({
    key = "stackFull", kind = "boolean", default = true, command = "stacks", section = "Frames",
    label = "Stacks at full",
    tip = "when a buff of yours that builds in stacks is full (a paladin's Echo of Command at three, a shaman's Maelstrom Weapon at five), it appears in gold at the top of your cooldown callouts, and in a fight stays there until you spend it",
})

ns.RegisterSetting({
    key = "trackBuffs", kind = "boolean", default = true, command = "trackbuffs", section = "Frames",
    label = "Buffs kept in sight",
    tip = "a buff of yours worth acting on (a druid's Clearcasting, a mage's Hot Streak) appears in gold at the top of your cooldown callouts while it is up, and in a fight stays there until you spend it or it fades. Each class starts with a few, and you can add your own",
})

ns.RegisterSetting({
    key = "bigMoments", kind = "boolean", default = true, command = "bigmoments", section = "Effects",
    label = "Big moments",
    tip = "a burst is pinned big and golden in the middle of the screen: crits landing back to back, each within a second of the last (a double swing, Judgement and Holy Strike together), with what they did together (at most twice a fight)",
})

ns.RegisterSetting({
    key = "abilityRumble", kind = "boolean", default = true, command = "abilityrumble", section = "Effects",
    label = "Rumble: your key abilities",
    tip = "each class's key abilities have a feel of their own on the controller (a Judgement splashes, a Holy Strike snaps, Windfury knocks three times)",
})

ns.RegisterSetting({
    key = "bagWindow", kind = "boolean", default = false, command = "bagwindow", section = "Bags, bank and vendor",
    label = "Our own bag window (experimental)",
    tip = "your bags in our own window in place of the game's bags: every item together, the empty slots at the end, your bags in a row, and quick filters along the top (LB and RB). The bank too, while it is open. Off by default: you get the game's bags and bank, with our quick sort (R3), quick deposit and withdraw, and the extra tooltip lines",
})

ns.RegisterSetting({
    key = "ahPanel", kind = "boolean", default = true, command = "ahpanel", section = "Bags, bank and vendor",
    label = "Market tab at the auction house",
    tip = "a Market tab on the auction house: what in your bags is worth selling there and why, a price chart beside it, and posting in one press",
})

ns.RegisterSetting({
    key = "skillPlan", kind = "boolean", default = true, command = "levelhelp", section = "Bags, bank and vendor",
    label = "The Mentor: a levelling plan beside the profession window",
    tip = "while a profession's window is open, a panel beside it lists which recipes to make and how many to reach the cap, and what that takes, down to the ore and herbs; an estimate from the recipes' colours",
})

ns.RegisterSetting({
    key = "skillBank", kind = "boolean", default = true, command = "skillbank", section = "Bags, bank and vendor",
    label = "Profession window: how many you could make with your bank",
    tip = "beside the game's count of a recipe you can make from your bags, a second count in blue includes the reagents in your bank. You see it only when it is higher",
    onChange = function()
        ns.Apply()
        local BK = ns.Levelling and ns.Levelling.Bank
        if BK and BK.Refresh then BK:Refresh() end
    end,
})

ns.RegisterSetting({
    key = "farmList", kind = "boolean", default = true, command = "farmlist", section = "Quests",
    label = "Farm list beside the quest list",
    tip = "things you mean to gather, with how many you have and how many you want: your bags and bank and your other characters' on this realm. Add the reagents of a levelling plan with one button, or any item",
})

ns.RegisterSetting({
    key = "transmogSets", kind = "boolean", default = true, command = "transmogsets", section = "Items and auction house",
    label = "Sets tab at the transmogrifier",
    tip = "a Sets tab in the Transmogrify window: gear from your collection that shares a name (Green Iron Helm, Green Iron Gauntlets...) and the game's sets. Put a set on your outfit in one press, with Undo; nothing is saved or paid for until you press Apply",
})

ns.RegisterSetting({
    key = "tipAppearance", kind = "boolean", default = true, command = "tipappearance", section = "Items and auction house",
    label = "Appearance collected, in item tooltips",
    tip = "under the tooltip of gear and cosmetics: whether its look is in your collection yet, or only through another item that looks the same, so you can tell what is new to you",
})

ns.RegisterSetting({
    key = "compass", kind = "boolean", default = true, command = "compass", section = "Quests",
    label = "Quest compass",
    tip = "a compass along the top of the screen: the way you face, and your quests where they lie, each with how far it is. The quest the game points you to is highlighted",
})

ns.RegisterSetting({
    key = "fishMode", kind = "boolean", default = true, command = "fishmode", section = "Fishing",
    label = "One-button fishing",
    tip = "with a fishing pole in your hands, press your interact button to cast your line when there is nothing to interact with, and again to hook the fish when the float bobs. The catch goes into your bags. Press B to put the pole away and take your weapons back",
})

ns.RegisterSetting({
    key = "fishJournal", kind = "boolean", default = true, command = "fishjournal", section = "Fishing",
    label = "Catches kept in the Field Guide",
    tip = "every catch is written onto the Field Guide's Fish page: how many of each kind, where you first landed it, and a weight made up for fun with your best of each (/cchud journal opens it there)",
})

ns.RegisterSetting({
    key = "fieldGuide", kind = "boolean", default = true, command = "fieldguide", section = "Fishing",
    label = "Field Guide",
    tip = "a journal of everything you learn by playing: the creatures you fight (the more you defeat, the more you learn of their kind), the places you walk, every fish, herb, ore, hide and cloth, and any other item you loot or carry, with where you got it, what it goes into, who sells it and what it pays. Shared by your characters. The Money page lists what is worth your time: what to sell of what you have, what to gather with your skills, what to make with your recipes, each with its reasons (/cchud guide opens it)",
})

ns.RegisterSetting({
    key = "fishPanel", kind = "boolean", default = true, command = "fishpanel", section = "Fishing",
    label = "Fishing interface",
    tip = "with a fishing pole in your hands: the fish of the water you stand at (the ones you have not landed here stay hidden), your Fishing skill and what your bait adds, how many you caught and how many got away, how long your bait lasts, and your latest catches",
})

ns.RegisterSetting({
    key = "narrative", kind = "boolean", default = true, command = "narrative", section = "General",
    label = "Narrative: characters in the windows",
    tip = "each window the HUD adds to has a character who helps you, with a portrait and a short line about what is in front of you and why: you over your bags and at the water, the vendor, the banker, the Postmaster, the flight master, the Broker at the auction house and The Mentor at your profession. Off: the windows have no characters",
})

ns.RegisterSetting({
    key = "stories", kind = "boolean", default = true, command = "stories", section = "General",
    label = "Stories your character recalls",
    tip = "your character is an everyday adventurer of their people and has heard things: on a flight, by a camp fire, on a long ride or while the line is out, a story they were told appears across the screen and ends with a question. They also have far more to say out loud, and thoughts about each place as one of their people would see it. Nothing repeats until the rest has been told. A story pauses during a fight and picks up after; /cchud story pauses it or tells one now, /cchud storylater puts stories off for half an hour. Written in English only for now. Needs Narrative turned on. Hold right on the d-pad to skip one",
})

-- How long what is said and thought stays on screen (the stage, the commentary's card), as a share of
-- the usual: their own timings are by length, this stretches or shortens them all alike
ns.RegisterSetting({
    key = "readingTime", kind = "number", default = 1, min = 0.5, max = 2, percent = true, command = "readingtime",
    section = "General", label = "Reading time",
    tip = "how long what your character says and thinks and the stories stay on screen, in percent: 100 is an unhurried pace, with a few seconds more for a line you did not expect. Raise it if lines fade before you finish reading, lower it if you read quickly",
    onChange = function() end,                           -- (read as each line comes up: nothing to redo)
})
function ns.ReadingTime()
    local v = ns.db and tonumber(ns.db.readingTime)
    return (v and v > 0) and v or 1
end

-- While a story is told, the quest list, the party and your own frame fade away (ControllerCam_HUD_Narrative/Stage.lua)
ns.RegisterSetting({
    key = "storyClear", kind = "boolean", default = true, command = "storyclear", section = "General",
    label = "Clear the screen for stories",
    tip = "while a story is told outside a fight, the quest list, your party's frames and your own fade out to give the story the full width of the screen. They all come back when the story ends or a fight begins. Your target, cast bars and action bars stay",
    onChange = function() if ns.Stage and ns.Stage.Unfade then ns.Stage.Unfade() end end,
})

-- Other passengers talking on a zeppelin, a boat or the tram (ControllerCam_HUD_Stories/Overheard.lua)
ns.RegisterSetting({
    key = "overheard", kind = "boolean", default = true, command = "overheard", section = "General",
    label = "Overheard on the way",
    tip = "on a zeppelin, a boat or the tram, or waiting at a dock or tower for one, you now and then overhear other passengers of your side talking: a few lines between strangers, once a ride at most. Sooner when players of your side are about. Written in English only for now; it needs the stories switched on",
    onChange = function() end,                           -- (looked at as you ride: nothing to redo)
})

ns.RegisterSetting({
    key = "campScene", kind = "boolean", default = true, command = "campscene", section = "Effects",
    label = "Campfire scene",
    tip = "sit still at a camp for a few seconds and the screen turns to film for a minute: the camera circles you, your big moments since the last camp are told (bosses, levels, professions, new mounts), and it ends with the camp's buffs for your class. Move or press any button to end it",
})

ns.RegisterSetting({
    key = "flights", kind = "boolean", default = true, command = "flights", section = "Quests, chat and map",
    label = "Flights: time and countdown",
    tip = "on a flight, where to and how long is said in chat, and a bar at the top of the screen counts down to the landing; each route's time is learned from your flights",
})

ns.RegisterSetting({
    key = "flightScene", kind = "boolean", default = true, command = "flightscene", section = "Effects",
    label = "Cinematic flights",
    tip = "on a flight master's flight the screen turns to film: black bars, the HUD faded back, the camera drawn out wide and swinging slowly round you and your mount, with the flight bar in the top bar. Opening the flight game or a window, or pressing a button, ends it, and it also ends as you come in to land",
})

ns.RegisterSetting({
    key = "flightGame", kind = "boolean", default = true, command = "flightgame", section = "Quests, chat and map",
    label = "Flights: a game on the way",
    tip = "on a flight a small game is offered under the flight bar; press one button to start it (only that button is bound until you do): flap your mount over the treetops and past the zeppelins, and net the riders coming the other way to ground them for flight gold. Press the same button again to climb to high altitude, which puts the game away and gives your buttons back. Never in a fight; it ends when you land",
})

ns.RegisterSetting({
    key = "flightGameEasy", kind = "boolean", default = false, command = "flightgameeasy",
    section = "Quests, chat and map", label = "Flight game: easy",
    tip = "the upgrades you buy in the flight game stay yours from flight to flight, paid for with all the flight gold you ever earned, but no run goes on the board. Off: every run starts without upgrades, they are bought with that run's own gold, and each run goes on the board, ranked by the rounds it cleared",
})

ns.RegisterSetting({
    key = "flightGameScale", kind = "number", default = 1, min = 0.5, max = 1.25, percent = true,
    command = "flightgamesize", section = "Quests, chat and map", label = "Flight game size",
    tip = "how large the flight game is drawn in the middle of the screen, in percent (100 is twice the size it used to be)",
})

ns.RegisterSetting({
    key = "flightGameSound", kind = "boolean", default = true, command = "flightgamesound",
    section = "Quests, chat and map", label = "Flight game: sounds",
    tip = "sounds from the game in the flight game: coins as a rider is netted, a trap shutting as a net lands on something it does not bring down, a chime as a round is cleared, a dull note as you are shot down, and a flourish at the flight's end. They play at your Sound Effects volume",
})

ns.RegisterSetting({
    key = "cardTable", kind = "boolean", default = true, command = "cardtable", section = "Quests, chat and map",
    label = "Card games",
    tip = "Five Card Squabble, Goblin's Twenty-Two, Fibber's Bones and Tinderbox, for tokens, never gold: /cchud squabble, /cchud twentytwo, /cchud bones and /cchud tinderbox (or their key bindings). Play Five Card Squabble against NPC players, Goblin's Twenty-Two against a goblin, Fibber's Bones against goblins and Tinderbox against the Target Dummy, alone; or open a table for your party or guild, and each player sits down with a press. At a table with others the cards are shuffled from sealed numbers, and every player's HUD checks them when the game ends",
})

ns.RegisterSetting({
    key = "tableSize", kind = "number", default = 1, min = 0.5, max = 1, percent = true, command = "tablesize",
    section = "Quests, chat and map", label = "Card games: table size",
    tip = "how much of the screen the card and dice tables take, in percent; 100 fills it",
})

ns.RegisterSetting({
    key = "cardSound", kind = "boolean", default = true, command = "cardsound", section = "Quests, chat and map",
    label = "Card games: sounds",
    tip = "sounds from the game at the card tables: a rustle as cards are dealt or played, coins as tokens go in, a tick when it is your turn at a party table, a chime when you win and a dull note when you lose. They play at your Sound Effects volume",
})

ns.RegisterSetting({
    key = "dungeonMaps", kind = "boolean", default = true, command = "dungeonmaps", section = "Quests, chat and map",
    label = "Dungeon maps",
    tip = "adds a Dungeons step to the path along the top of the world map: on a zone it lists the zone's dungeons, on a continent its zones and their dungeons; pick one to see its map. In a dungeon that has no map in the game, opening the world map shows our map of it, on the floor you were last on. The dungeons new in WoW: Forever are drawn by Santiago Reyes (sreyesmaps.com); the classic ones are the game's maps",
})

ns.RegisterSetting({
    key = "dungeonMapIcons", kind = "boolean", default = false, command = "dungeonicons", section = "Quests, chat and map",
    label = "Dungeon entrances",
    tip = "an icon on the zone map at each dungeon entrance; click it to see the dungeon's map. An entrance is marked once you have walked in there yourself (on any of your characters), or when the game gives its location",
})

ns.RegisterSetting({
    key = "questTalk", kind = "boolean", default = false, command = "questtalk", section = "Quests, chat and map",
    label = "Quest talk (experimental)",
    tip = "talking to an NPC becomes a scene: you and your party on the left, the NPC on the right, and between you all their words at once, what the quest asks, its rewards and your answers, with the one you are on lit. Scroll long text with the right stick or the mouse wheel. The game's quest window still works, hidden underneath, so the controller works there as it always does. With Spoken installed, the voice plays before the text, and you can answer while it speaks; hold right on the d-pad to skip it. Set Spoken to Voice only to hide Spoken's own text",
})

-- Each switch knows its module (Options gives it the line on memory, and greys it while the module's folder is
-- missing or the module is unticked in the game's AddOns list)
for _, def in ipairs(ns.settings) do
    local m = def.key and MO.bySwitch[def.key]
    if m then
        def.module = m
        def.available = function() return m.state ~= "missing" and m.state ~= "disabled" end
    end
end

---------------------------------------------------------------------------
-- Loading
---------------------------------------------------------------------------
local function GameCall(name, ...)
    local fn = (C_AddOns and C_AddOns[name]) or _G[name]
    if type(fn) ~= "function" then return false end
    return pcall(fn, ...)
end

function MO.IsLoaded(m)
    local ok, loaded = GameCall("IsAddOnLoaded", m.addon)
    return ok and loaded == true or false
end

-- Wanted: the HUD is on and one of its switches is, or a module that needs it is wanted
function MO.Wanted(m)
    local db = ns.db
    if not (db and db.enabled) then return false end
    for _, key in ipairs(m.switches) do
        if db[key] then return true end
    end
    for _, other in ipairs(MODULES) do
        for _, need in ipairs(other.needs or {}) do
            if need == m.addon and MO.Wanted(other) then return true end
        end
    end
    return false
end

local function Load(m)
    local ok, loaded, why = GameCall("LoadAddOn", m.addon)
    if not ok then return false, "error" end
    -- (unticked in the game's AddOns list, it is refused with DISABLED: that is your choice, and it is left so)
    return loaded and true or false, why
end

-- Every module that is wanted and not loaded yet, loaded now (the settings must have been read; never in a fight:
-- Core.lua calls this from ns.Apply, which waits for combat to end)
function ns.LoadWanted()
    if not ns.db then return end
    local fresh = false
    for _, m in ipairs(MODULES) do
        if MO.IsLoaded(m) then
            m.state = "loaded"
        elseif m.state ~= "missing" and m.state ~= "disabled" and MO.Wanted(m) then
            local loaded, why = Load(m)
            if loaded then
                m.state, fresh = "loaded", true
                ns.Note("module %s loaded", m.addon)
            else
                m.state = (why == "MISSING") and "missing" or (why == "DISABLED") and "disabled" or "refused"
                ns.Note("module %s not loaded: %s", m.addon, tostring(why))
            end
        end
    end
    for _, m in ipairs(MODULES) do                        -- (one loaded with another, as its dependency)
        if m.state ~= "loaded" and MO.IsLoaded(m) then m.state, fresh = "loaded", true end
    end
    if fresh and ns.OptionsAddNew then ns.OptionsAddNew() end
    return fresh
end

---------------------------------------------------------------------------
-- What a module that is not loaded says
---------------------------------------------------------------------------
local function SwitchOf(m)
    for _, def in ipairs(ns.settings) do
        if def.key == m.switches[1] then return def end
    end
end

-- "One-button fishing is off: /cchud fishmode on", or why it could not be loaded
function MO.Why(m)
    local def = SwitchOf(m)
    local label = def and L[def.label] or m.addon
    if m.state == "missing" then return L["%s is not installed. The folder %s is missing from your AddOns folder."]:format(label, m.addon) end
    if m.state == "disabled" then return L["%s is turned off in the AddOns list. Tick %s there to use it."]:format(label, m.addon) end
    if m.state == "refused" then return L["%s could not be loaded (%s)."]:format(label, m.addon) end
    if InCombatLockdown and InCombatLockdown() and MO.Wanted(m) then return L["Changes are applied when combat ends."] end
    return L["%s is off: /cchud %s on"]:format(label, def and def.command or "")
end

function MO.Off(m) ns.Say(MO.Why(m)) end

-- A command nobody has registered: the module's, when it belongs to one that is not loaded
function ns.ModuleForCommand(cmd)
    local m = MO.byCommand[cmd]
    if m and not MO.IsLoaded(m) then return m end
end

-- A switch's line on memory (for its tip in the options): freed at the next /reload, once nothing else keeps it
function MO.FreeNote(def)
    local m = def.module
    if not m then return nil end
    local others = {}
    local function add(key)
        if key == def.key then return end
        for _, d in ipairs(ns.settings) do
            if d.key == key and d.label then others[#others + 1] = L[d.label] end
        end
    end
    for _, key in ipairs(m.switches) do add(key) end
    for _, other in ipairs(MODULES) do
        for _, need in ipairs(other.needs or {}) do
            if need == m.addon then for _, key in ipairs(other.switches) do add(key) end end
        end
    end
    if #others == 0 then return L["Turning it off frees its memory at your next /reload."] end
    return L["Turning it off frees its memory at your next /reload, once these are off too: %s."]:format(table.concat(others, ", "))
end

-- The key bindings of a module that is not loaded: each says how to switch it on (the module's own takes the
-- name over as it loads)
for _, m in ipairs(MODULES) do
    for _, name in ipairs(m.bindings or {}) do
        if _G[name] == nil then
            _G[name] = function() ns.Protect(function() if not MO.IsLoaded(m) then MO.Off(m) end end)() end
        end
    end
end

-- The settings of the modules that are not loaded: key -> default (for /cchud export and import, and the presets)
function MO.UnloadedKeys()
    local out = {}
    for _, m in ipairs(MODULES) do
        if not MO.IsLoaded(m) then
            for key, default in pairs(m.keys or {}) do out[key] = default end
        end
    end
    return out
end

-- In the debug reports: each module's state
function MO.Describe()
    local out = {}
    for _, m in ipairs(MODULES) do
        out[#out + 1] = ("%s: %s%s"):format(m.addon, m.state, MO.Wanted(m) and "" or " (not wanted)")
    end
    return out
end

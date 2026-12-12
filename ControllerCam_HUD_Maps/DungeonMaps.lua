-- ControllerCam HUD: dungeon maps, a window of ours over the game's own world map.
--
-- On the world map, LB (or our "Dungeons" button beside the map's own path, with the mouse) opens the Dungeons window
-- over the map's picture. It has two levels:
--   the list: the dungeons of a scope you choose with RB (the ones for your level, the default, so nothing further
--     on is given away; this zone; this continent, by zone; all of them), each with its levels (MapData.lua's
--     D.LEVELS, the party finder's), up and down to pick, right to go in;
--   a dungeon: its map in the game's own map picture, edge to edge as the game's maps fill it (over the screen when
--     the map is a small window), its shape kept and never cut, so Santiago Reyes's watermark and credits stay
--     whole. The title, a small bar of the buttons at its foot and the quest panel down one side lie over it. The
--     d-pad's up and down pick a quest (or a boss's drop), its left and right change the floor (and the wing:
--     Scarlet Monastery's, Dire Maul's), and A, which is the game's cursor's, selects: the quest's giver, flagged on
--     their zone's map, or the part of the zone to look in. The right stick's click shows or hides the panel; RB
--     selects the next quest.
-- B backs out a level (dungeon, list, world map); LB closes it. A, X and Y stay the game's (Y is its quests' menu,
-- on the quest log beside ours). With the mouse: click a dungeon, the arrows or the wheel for the floor, right-click
-- to back out.
-- Inside a dungeon the game has no map for, the window opens as the world map does, on the dungeon you are in, at
-- the floor you were last on in that part of it. Where the game has a map of its own for the dungeon, that one
-- shows and ours waits for Y. Nothing else pops up by itself.
--
-- An option, off by default: an icon on the zone map at each dungeon's way in, where the game knows it (its own
-- Adventure Guide, when this client has one) or where you walked in yourself. Clicking one shows its map.
--
-- The maps: Santiago Reyes's of the dungeons new in WoW: Forever (his watermark and credit left on the art, and he
-- is credited in CREDITS.md), and the game's own classic dungeon maps (MapData.lua).
--
-- Quests (DungeonQuests.lua): the quests in your log under the dungeon's heading, with their goals; the rest of their
-- chains (the game's quest lines) as not taken yet or done; quest lines the game offers in the dungeon's zones; where
-- each starts, as you were offered it in play; and the table gathered by hand (DungeonQuestData.lua), facts only.
-- The panel lists them a line each: in your log, not taken yet, done (kept in sight for a friend who still needs
-- one). The one under the cursor is told in full below: how far along you are, and each step of its chain with who
-- gives it and where (Q.Steps).
--
-- Bosses: a boss you defeat in a dungeon (the game's ENCOUNTER_END, won) is remembered for that dungeon, on any of
-- your characters, and listed under the quests with what the field guide's bestiary saw it drop (ns.Bestiary.LootOf:
-- only drops seen in play, nothing shipped). Nothing defeated yet: the panel says so.
--
-- Experimental, off by default: the dungeons also in the game's own list of maps, the menu each step of the map's
-- path opens (Kalimdor's lists its zones, and then its dungeons). Added through the game's own way for addons to add
-- to a menu (Menu.ModifyMenu with that menu's tag), never by changing the menu. The tag is not known ahead: the debug
-- report reads it from the menu the first time you open one on the map's path (only read: nothing is hooked or
-- written), and says whether anything of the world map, its path or the menus is no longer the game's own.
--
-- Native is law: the world map stays the game's. Nothing of it is moved, hidden, switched or opened by us, and
-- nothing is written into its menus (an addon that switches the map, hides its picture or adds to its menus taints
-- it: in a fight the game's own pins then trip over it, and the game's menus have broken that way before). The
-- "Dungeons" button is ours and only sits beside the game's last step; our window is a frame of our own laid over
-- the map's picture and above its pins. The controller: LB is bound to ours only while the world map is open, and
-- the buttons above only while our window is open (ns.PadKeys). Closed, B and all the rest are the game's again.
--
-- Floors: when you pick a floor by hand inside a dungeon, the floor is kept for the part of the dungeon you are in
-- (the game's sub-zone name), so the map opens on it next time you are there; otherwise on the floor you looked at
-- last. Kept per account (dungeonMapFloors), as are the ways in you found (dungeonEntrances).
--
-- Cost: nothing while the world map is closed, but a look at where you stand as a loading screen starts; while it
-- is open, one look every M.LOOK seconds at which map the game shows. Nothing runs in a fight that the game holds
-- back from addons.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local D = ns.DungeonMapData

local M = { running = false, hooked = false, key = nil, floor = 1, mapID = nil, why = nil, gameMap = false,
            heard = {}, probe = {}, heardKeys = {}, byKey = {}, padIndex = {}, taken = {}, letGo = {}, held = {}, wingFloor = {}, opens = {} }
ns.DungeonMaps = M

M.ART = "Interface\\AddOns\\ControllerCam_HUD_Maps\\Media\\Maps\\"
M.RATIO = 1.5                  -- every map is 3:2
M.TILE, M.TILE_W = 256, 1002   -- the game's classic maps: tiles of 256, of which the first 1002 across are the map
M.BAR = 30                     -- the bar along the top of our map
M.EDGE = 8                     -- room around the map
M.ROW = 20                     -- a row of the lists
M.LIST = 232                   -- the list of dungeons, down the window's left (each with its levels)
M.RANGE = 40                   -- room for a dungeon's levels at the end of its row
M.HINT = 20                    -- the line of the controller's buttons, along its bottom
M.INDENT = 14                  -- a dungeon under its zone
M.OPEN_KEY = "PADLSHOULDER"    -- LB, on the world map: opens ours, and closes it again (the user: the game's map
                               -- and quest log leave LB and RB free; Y is the game's, its quests' menu)
-- Ours while ours is open: the d-pad, LB, RB, B, the right stick (its click: the log) and Escape. Never A, X or Y.
-- In the list the d-pad picks a dungeon; in a dungeon its up and down pick a row of the log and its left and right
-- the floor. The game's cursor is put on the row picked, so A, the game's, presses it. (Left to the game, the d-pad
-- never moved its cursor off our first row, and this client passes no right stick direction to an addon.) B backs
-- out a level (a dungeon, the list), and only then is the game's again.
M.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "PADLSHOULDER", "PADRSHOULDER", "PADRSTICK",
           "ESCAPE", "PADRSTICKUP", "PADRSTICKDOWN", "PADRSTICKLEFT", "PADRSTICKRIGHT" }
M.WATCH = M.KEYS
M.ECHO = 0.15                  -- our binding heard this soon after a press was let go: that press, as it came up
M.LOOK = 0.5                   -- seconds between looks at which map the game shows, while it is open
M.SETTLE = 1.5                 -- seconds after the map opens while the game's bars come in: ours keeps the room they
                               -- took last time (dungeonMapView.clear), so it is laid out once, not again a moment on
M.HOLD = 0.25                  -- seconds the game's cursor is held on the row just picked with the d-pad
M.SUBZONES = 40                -- parts of a dungeon remembered, at most, per dungeon
M.LEVELS = 9000                -- the highest frame level we go to
M.DEPTH = 8                    -- maps looked up through, at most, from a map to its continent
M.WALK_IN = 120                -- seconds from leaving a zone to arriving in a dungeon, at most, to call it a way in
M.WAYS = 4                     -- ways in kept per dungeon (Dire Maul has several)
M.SAME_WAY = 0.02              -- ways in nearer than this (a share of the zone map) are one
M.PIN = 20                     -- an icon at a way in
M.SIDE, M.LOOT = 230, 22       -- the dungeon log over a map (quests, bosses): at least this wide; a loot icon in it
M.SIDE_MAX = 360               -- the log at most this wide...
M.SIDE_SHARE = 0.29            -- ...and otherwise this share of the map's width
M.DETAIL = 0.5                 -- of the panel's height: the quest under the cursor, in full, below the list
M.NOTE = 58                    -- room for the short word at the end of a quest's row ("0/20", "turn it in")
M.STEPS = 6                    -- a chain longer than this has its done steps folded into one line
M.BIG = 0.8                    -- the game's map this tall (a share of the screen) or taller: ours fills just that
M.MARK = { avail = "Interface\\GossipFrame\\AvailableQuestIcon",   -- the game's own quest marks: to take,
           going = "Interface\\GossipFrame\\IncompleteQuestIcon",  -- under way,
           ready = "Interface\\GossipFrame\\ActiveQuestIcon",      -- ready to turn in,
           done = "Interface\\RaidFrame\\ReadyCheck-Ready" }       -- and done
M.TICK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:11|t "
M.PANEL = 0.86                 -- how dark the log's panel is over the map (the map shows faintly through it)
M.BOSS_MARK = "Interface\\AddOns\\ControllerCam_HUD_Maps\\Media\\boss"         -- a boss's numbered mark (make_map_flag.py)
M.BOSS_LIT = "Interface\\AddOns\\ControllerCam_HUD_Maps\\Media\\boss_lit"     -- the glow round the one picked
M.MARK_SIZE, M.MARK_LIT = 22, 30   -- a boss's mark on the map, and the one picked (or its quest's)
M.MARK_DIM = 0.55              -- the other marks, while one is picked
M.SKULL = 0.012                -- half a skull of the game's map, a share of its width: the marks start past it
M.LEFTWARD = 0.75              -- a spot this far right: its marks go to the skull's left
M.LOOT_ROW = 16                -- a drop's icon on its boss's line
M.UNSEEN = 0.45                -- a drop not seen yet, on its boss's line
M.BELOW_HIGH = { BACKGROUND = true, LOW = true, MEDIUM = true }   -- layers the quest log's (HIGH) is drawn over
M.OVER = 8800                  -- in a dungeon: ours over the whole of the game's map window (its quest log, its bars),
                               -- still under its menus and pop-ups (a higher strata) and under our own dim's levels
M.BOSSES = 20                  -- bosses remembered, at most, per dungeon
M.LOOT_SHOWN = 40              -- drops shown, at most, per boss (most seen first; as many as the bestiary keeps)
M.BOSS_LOOT = 90               -- seconds after a boss falls in which the next body you loot is taken to be its
M.LOOT_QUALITY = 2             -- the least a boss's drop is noted at (uncommon): what trash also drops is left out
M.TAINT_ROWS = 20              -- values not the game's own, at most, named in the debug report
M.JOURNAL = {                  -- the game's Adventure Guide, looked for (debug report only)
    "EJ_GetInstanceForMap", "EJ_SelectInstance", "EJ_GetEncounterInfoByIndex", "EJ_GetLootInfoByIndex",
}
M.JOURNAL_C = { "GetLootInfoByIndex", "GetDungeonEntrancesForMap", "GetEncountersOnMap", "GetInstanceForGameMap" }
M.GUIDE_LOOT = 600             -- the guide's loot rows read, at most, per dungeon
M.GUIDE_LIST = 200             -- the guide's own list of dungeons, read this far at most
M.GUIDE_TRIES = 3              -- times a dungeon's loot is asked for while the guide still has none to give
M.SCROLL = 3                   -- rows the bosses' column moves a turn of the wheel
M.SEEN = "Interface\\RaidFrame\\ReadyCheck-Ready"   -- the tick on a drop you have seen
M.FLAG = "Interface\\AddOns\\ControllerCam_HUD_Maps\\Media\\flag"   -- where a quest giver stands (docs/make_map_flag.py)
M.FLAG_SIZE = 32               -- the flag on a zone's map
M.AREA = "Interface\\AddOns\\ControllerCam_HUD_Maps\\Media\\area"   -- a cloud over where a giver wanders (make_map_flag.py)
M.AREA_SHARE = 0.2             -- that cloud's width, a share of the map's
M.LOW = 0.7                    -- a giver this far down the map: the name goes above, our buttons to the top
M.DIM = 0.62                   -- in the list: how far the game's map window around it is dimmed (no dungeon open yet)
M.DIM_REACH = 4000             -- how far the dim's outer pieces run past ours (cut to the map window's edges)

ns.RegisterSetting({
    key = "dungeonMapsInline", kind = "boolean", default = false, command = "dungeonmenu", section = "Quests, chat and map",
    label = "Dungeons in the map's list (experimental)",
    tip = "experimental: adds the dungeons to the game's map menu (the list that opens from each step of the world map's path), under their zones, so Kalimdor's list has its dungeons too. It starts once you have opened one of those lists with the HUD loaded. If the game starts blocking actions after you use it, turn it off and report it",
})

local view, crumb
local pins = {}
local watch = CreateFrame("Frame")
watch:Hide()
local events = CreateFrame("Frame")

---------------------------------------------------------------------------
-- What is kept: per dungeon, the floor last looked at and the floor of each part of it; the ways in found
---------------------------------------------------------------------------
ns.RegisterSaved("dungeonMapFloors", function(v)
    local out = {}
    if type(v) ~= "table" then return out end
    for key, rec in pairs(v) do
        local d = D.byKey[key]
        if d and type(rec) == "table" then
            local clean, n = { subzones = {} }, 0
            local last = tonumber(rec.last)
            if last and d.floors[last] then clean.last = last end
            if type(rec.subzones) == "table" then
                for name, floor in pairs(rec.subzones) do
                    floor = tonumber(floor)
                    if type(name) == "string" and name ~= "" and floor and d.floors[floor] and n < M.SUBZONES then
                        clean.subzones[name], n = floor, n + 1
                    end
                end
            end
            out[key] = clean
        end
    end
    return out
end)

local function Share(v)
    v = tonumber(v)
    return v and v > 0 and v < 1 and v or nil
end

ns.RegisterSaved("dungeonEntrances", function(v)
    local out = {}
    if type(v) ~= "table" then return out end
    for key, ways in pairs(v) do
        local d = D.byKey[key]
        if d and type(ways) == "table" then
            local clean = {}
            for _, w in ipairs(ways) do
                local map, x, y = type(w) == "table" and tonumber(w.map), type(w) == "table" and Share(w.x),
                    type(w) == "table" and Share(w.y)
                if map and x and y and #clean < M.WAYS then
                    for _, zone in ipairs(d.zones) do
                        if zone == map then clean[#clean + 1] = { map = map, x = x, y = y }; break end
                    end
                end
            end
            if #clean > 0 then out[key] = clean end
        end
    end
    return out
end)

-- The bosses defeated in each dungeon: { name, id (the game's encounter number), kills }, in the order first defeated
ns.RegisterSaved("dungeonBosses", function(v)
    local out = {}
    if type(v) ~= "table" then return out end
    for key, list in pairs(v) do
        if D.byKey[key] and type(list) == "table" then
            local clean = {}
            for _, b in ipairs(list) do
                local name = type(b) == "table" and b.name
                if type(name) == "string" and name ~= "" and #clean < M.BOSSES then
                    local loot, n = {}, 0
                    for item, count in pairs(type(b.loot) == "table" and b.loot or {}) do
                        item, count = tonumber(item), tonumber(count)
                        if item and count and count > 0 and n < M.LOOT_SHOWN then loot[item], n = count, n + 1 end
                    end
                    clean[#clean + 1] = { name = name, id = tonumber(b.id), kills = math.max(tonumber(b.kills) or 1, 1),
                                          loot = n > 0 and loot or nil, looted = n > 0 and tonumber(b.looted) or nil }
                end
            end
            if #clean > 0 then out[key] = clean end
        end
    end
    return out
end)

-- What the debug report read of the menu on the map's path: its tag, and whether it was surely the path's
ns.RegisterSaved("dungeonMapMenu", function(v)
    local out = {}
    if type(v) ~= "table" then return out end
    if type(v.tag) == "string" and v.tag ~= "" and #v.tag < 100 then out.tag = v.tag end
    out.path = v.path == true or nil
    return out
end)

local function Kept(key)
    local all = ns.db and ns.db.dungeonMapFloors
    if type(all) ~= "table" then return nil end
    all[key] = all[key] or { subzones = {} }
    return all[key]
end

---------------------------------------------------------------------------
-- Where you are, and what the game shows
---------------------------------------------------------------------------
local function Call(fn, ...)
    if type(fn) ~= "function" then return false end
    return pcall(fn, ...)
end

local function Now()
    local ok, t = Call(GetTime)
    return ok and tonumber(t) or 0
end

local function ShowIf(f, on)
    if on then f:Show() else f:Hide() end
end

-- The game's menu manager (its context menus, the path's lists), when this client has one
local function MenuManager()
    local Menu = _G.Menu
    if type(Menu) ~= "table" or type(Menu.GetManager) ~= "function" then return nil end
    local ok, man = pcall(Menu.GetManager)
    return ok and type(man) == "table" and man or nil
end

local function Shown(f)
    if type(f) ~= "table" then return false end
    local ok, yes = Call(f.IsShown, f)
    return ok and yes == true
end

-- The dungeon you are in, when it is one with a map here
function M.Here()
    local ok, inside = Call(IsInInstance)
    if not (ok and ns.Yes(inside)) then return nil end
    local okI, _, _, _, _, _, _, _, id = Call(GetInstanceInfo)
    id = okI and ns.Plain(id)
    return id and D.byInstance[id] or nil
end

-- The part of the dungeon you are in (the game's sub-zone), or nil
local function Part()
    local ok, name = Call(GetSubZoneText)
    name = ok and ns.Plain(name)
    return type(name) == "string" and name ~= "" and name or nil
end

-- The map the world map shows (nil when it cannot be read)
local function MapID()
    local m = _G.WorldMapFrame
    if type(m) ~= "table" then return nil end
    local ok, id = Call(m.GetMapID, m)
    return ok and ns.Plain(id) or nil
end

local function Info(id)
    if id == nil then return nil end
    local ok, info = Call(C_Map and C_Map.GetMapInfo, id)
    return ok and type(info) == "table" and info or nil
end

local function Kind(name, fallback)
    return Enum and Enum.UIMapType and Enum.UIMapType[name] or fallback
end

-- Does the game have a map of its own for where you are (a dungeon map with a picture)?
function M.GameMap()
    local C = C_Map
    if type(C) ~= "table" then return false end
    local ok, map = Call(C.GetBestMapForUnit, "player")
    map = ok and ns.Plain(map)
    if not map then return false end
    local info = Info(map)
    if not (info and ns.Plain(info.mapType) == Kind("Dungeon", 4)) then return false end
    if type(C.GetMapArtLayerTextures) ~= "function" then return true end
    local okA, art = Call(C.GetMapArtLayerTextures, map, 1)
    return okA and type(art) == "table" and #art > 0 or false
end

-- The floor to open a dungeon's map on: the one kept for the part you are in, else the one looked at last
function M.FloorFor(d, inside)
    local kept = ns.db and ns.db.dungeonMapFloors and ns.db.dungeonMapFloors[d.key]
    if not kept then return 1 end
    local part = inside and Part()
    if part and kept.subzones and kept.subzones[part] then return kept.subzones[part] end
    return kept.last or 1
end

---------------------------------------------------------------------------
-- Names, zones and continents (the game's own, in its language)
---------------------------------------------------------------------------
-- The dungeon's name as the game gives it (GetRealZoneText with the dungeon's number), else ours. A game that
-- answers with where you are whatever it is asked is not believed, except inside that dungeon.
local names = {}
function M.Name(d)
    if names[d.key] then return names[d.key] end
    local ok, name = Call(GetRealZoneText, d.instance)
    name = ok and ns.Plain(name)
    local okHere, here = Call(GetRealZoneText)
    here = okHere and ns.Plain(here)
    if type(name) ~= "string" or name == "" or (name == here and M.Here() ~= d) then return d.name end
    names[d.key] = name
    return name
end

function M.MapName(id)
    local info = Info(id)
    local name = info and ns.Plain(info.name)
    return type(name) == "string" and name ~= "" and name or nil
end

-- The continent a map lies on (its number), from the game; nil when it cannot tell
function M.Continent(id)
    local continent = Kind("Continent", 2)
    for _ = 1, M.DEPTH do
        local info = Info(id)
        if not info then return nil end
        local kind = ns.Plain(info.mapType)
        if kind == continent then return id end
        if type(kind) == "number" and kind < continent then return nil end
        id = ns.Plain(info.parentMapID)
    end
end

-- The rows of the list (M.Scope says how far it reaches): { head = continent name }, { zone = zone name },
-- { dungeon = d }; for one zone only its dungeons (the list's heading names the zone). None for a zone with none of
-- ours. Sorted by the game's names.
function M.PlayerLevel()
    local ok, level = Call(UnitLevel, "player")
    return ok and tonumber(ns.Plain(level)) or 0
end

-- Is a dungeon for this level (by the party finder's brackets, D.LEVELS)?
function M.Fits(d, level)
    local r = d and d.levels
    return r ~= nil and level >= r[1] and level <= r[2]
end

function M.Rows(id)
    local kind, at = M.Scope(id)
    if kind == "level" then                                         -- (one list, the lowest first; the one you are
        local here, list, out = M.Here(), {}, {}                    -- in is on it whatever its levels)
        for _, d in ipairs(D.list) do
            if M.Fits(d, at) or d == here then list[#list + 1] = d end
        end
        table.sort(list, function(a, b)
            local x, y = a.levels or { 99, 99 }, b.levels or { 99, 99 }
            if x[1] ~= y[1] then return x[1] < y[1] end
            if x[2] ~= y[2] then return x[2] < y[2] end
            return M.Name(a) < M.Name(b)
        end)
        for _, d in ipairs(list) do out[#out + 1] = { dungeon = d } end
        return out
    end
    local groups = {}
    local function Add(d, zone)
        local continent = M.Continent(zone) or 0
        if kind == "zone" and zone ~= at then return end
        if kind == "continent" and continent ~= at then return end
        local g = groups[continent]
        if not g then
            g = { name = continent ~= 0 and M.MapName(continent) or "", zones = {} }
            groups[continent] = g
        end
        local z = g.zones[zone]
        if not z then
            z = { name = M.MapName(zone) or L["Elsewhere"], list = {} }
            g.zones[zone] = z
        end
        z.list[#z.list + 1] = d
    end
    for _, d in ipairs(D.list) do
        for _, zone in ipairs(d.zones) do Add(d, zone) end
    end
    local sorted = {}
    for _, g in pairs(groups) do sorted[#sorted + 1] = g end
    table.sort(sorted, function(a, b) return a.name < b.name end)
    local rows = {}
    for _, g in ipairs(sorted) do
        if #sorted > 1 or kind == nil then rows[#rows + 1] = { head = g.name ~= "" and g.name or L["Elsewhere"] } end
        local zones = {}
        for _, z in pairs(g.zones) do zones[#zones + 1] = z end
        table.sort(zones, function(a, b) return a.name < b.name end)
        for _, z in ipairs(zones) do
            if kind ~= "zone" then rows[#rows + 1] = { zone = z.name } end
            table.sort(z.list, function(a, b) return M.Name(a) < M.Name(b) end)
            for _, d in ipairs(z.list) do rows[#rows + 1] = { dungeon = d } end
        end
    end
    return rows
end

function M.FloorName(d, i)
    local f = d.floors[i]
    return f and f.name or L["Floor %d"]:format(i)
end

function M.Title(d, i)
    local n, name = #d.floors, M.Name(d)
    if n == 1 then
        local f = d.floors[1].name
        return (f and f ~= d.name) and (name .. "  -  " .. f) or name
    end
    return ("%s  -  %s  (%d/%d)"):format(name, M.FloorName(d, i), i, n)
end

-- The line under a map: nothing. The game's own maps need no credit; Santiago Reyes's carry his watermark and
-- credit on the art itself (he is credited in CREDITS.md and the docs, as his terms ask)
function M.Credit()
    return ""
end

---------------------------------------------------------------------------
-- The Dungeons window: in the list, over the world map's picture, the list of dungeons down its left; in a dungeon,
-- over the whole screen, its map as large as fits, the quests and bosses in a panel over the map's right side; the
-- controller's buttons along its bottom
---------------------------------------------------------------------------
local function Box()
    local m = _G.WorldMapFrame
    local box = type(m) == "table" and m.ScrollContainer or nil
    return type(box) == "table" and box or nil
end

local function Canvas()
    local box = Box()
    local canvas = box and box.Child
    return type(canvas) == "table" and canvas or nil
end

local function Level(f)
    local ok, n = Call(f.GetFrameLevel, f)
    return ok and type(n) == "number" and n or 0
end

-- Above the map's picture and every pin on it (the pins sit on its canvas, one level down; ours not counted)
local function TopLevel(box)
    local top = Level(box)
    local canvas = box.Child
    if type(canvas) == "table" then
        top = math.max(top, Level(canvas))
        local got = { Call(canvas.GetChildren, canvas) }
        if got[1] then
            for i = 2, #got do
                local f = got[i]
                if type(f) == "table" and not f.dungeonPin then top = math.max(top, Level(f)) end
            end
        end
    end
    return top
end

local function Raise()
    local box = Box()
    if not (box and view) then return end
    local ok, strata = Call(box.GetFrameStrata, box)
    if ok and type(strata) == "string" then
        for _, f in ipairs({ view, crumb }) do f:SetFrameStrata(strata) end
        -- Over the whole screen because the map is a window (the Map & Quest Log): the game draws that window's quest
        -- log and border on HIGH, so ours goes there too, above them, still under its menus and pop-ups
        if view.full and view.to == _G.UIParent and M.BELOW_HIGH[strata] then view:SetFrameStrata("HIGH") end
    end
    local top = TopLevel(box)
    M.pinLevel = math.min(top + 1, M.LEVELS)
    local at = view.full and M.OVER or math.min(top + 2, M.LEVELS)
    view:SetFrameLevel(at)
    -- (inside ours: the picture, then the words over it, then our buttons, then the log's panel)
    for f, up in pairs({ [view.art] = 1, [view.over] = 4, [view.back] = 6, [view.prev] = 6, [view.next] = 6,
                         [view.panel] = 8 }) do
        f:SetFrameLevel(at + up)
    end
    crumb:SetFrameLevel(math.min(top + 20, M.LEVELS))
    for i, f in ipairs({ view.dim, view.dim.fill }) do
        if ok and type(strata) == "string" then f:SetFrameStrata(strata) end
        f:SetFrameLevel(M.LEVELS - 2 + i)                  -- (over the game's quest log, bars and buttons alike)
    end
end

-- Where ours reaches: in the list, the map's picture (the game's map and quest log beside it, still usable). In a
-- dungeon or a giver's zone, the same picture, edge to edge as the game's own map fills it, when the game's map is
-- big; when it is a window, the whole screen. Ours is the world map's child either way, so it closes with it, and
-- the game's map under it is left as it is.
local function Tall(f)
    local okH, h = Call(f and f.GetHeight, f)
    local okS, k = Call(f and f.GetEffectiveScale, f)
    h = okH and type(h) == "number" and not ns.IsSecret(h) and h or 0
    k = okS and type(k) == "number" and not ns.IsSecret(k) and k > 0 and k or 1
    return h * k
end

-- Is the game's map big (ours fills just it) or a window (ours, the whole screen)? It grows to its size a moment
-- after it opens (and may open as a window before the game makes it big): until it has settled, one that was big
-- when it last settled is taken as big, so ours is not laid over the whole screen first and then snapped into the
-- map. Kept per account (dungeonMapView.big).
function M.MapBig()
    local big = Tall(Box()) >= Tall(_G.UIParent) * M.BIG
    local v = M.View()
    if Now() < (M.settleUntil or 0) then                            -- (while the game's map opens it dips small for
        return big or v.big == true or M.onMap == true              -- a moment: once laid on it, ours stays there)
    end
    v.big = big
    return big
end

local function Spread(full)
    full = full and true or false
    local box, to = Box(), nil
    to = box
    if full and not M.MapBig() then to = _G.UIParent end
    if full and Now() < (M.settleUntil or 0) then M.onMap = M.onMap or to == box end
    if view.full == full and view.to == to then return false end
    view.full, view.to = full, to
    ns.Note("dungeon map: laid %s (the game's map %d tall of %d%s)", to == box and "on the game's map" or
        "over the whole screen", math.floor(Tall(box)), math.floor(Tall(_G.UIParent)),
        Now() < (M.settleUntil or 0) and ", still settling" or "")
    view:ClearAllPoints()
    view:SetAllPoints(to)
    Raise()
    return true
end

local function Paint(t, r, g, b, a)
    t:SetColorTexture(r, g, b, a)
    return t
end

local function MakeButton(parent, w, h, text, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    Paint(b:CreateTexture(nil, "BACKGROUND"), 0.07, 0.06, 0.05, 0.88):SetAllPoints(b)
    local line = Paint(b:CreateTexture(nil, "BORDER"), 0.86, 0.7, 0.42, 0.7)
    line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    line:SetHeight(1)
    Paint(b:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.16):SetAllPoints(b)
    b.label = ns.FontString(b, 9, "CENTER")
    b.label:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.label:SetText(text)
    b:SetScript("OnClick", ns.Protect(onClick))
    return b
end

-- Our own tooltip (never the game's: Tooltip.lua says why)
local function Tip(owner, fill)
    local tip = ns.Tooltip and ns.Tooltip.Own and ns.Tooltip.Own()
    if not tip then return end
    pcall(function()
        tip:SetOwner(owner, "ANCHOR_RIGHT")
        fill(tip)
        tip:Show()
    end)
end

local function Untip()
    local tip = ns.Tooltip and ns.Tooltip.own
    if tip then pcall(tip.Hide, tip) end
end

-- The game's own things over the map's picture, measured where they are while shown: with the controller, its line
-- of buttons along the bottom (A / X Change Map ... B Back), its search box at the top and its round buttons down the
-- left. Ours keeps clear of each: the title and the columns start below what is at the top, the back button and the
-- list right of what is down the left, our line of buttons above what is along the bottom. Nothing of the game's is
-- moved or changed; with the mouse (none of them shown) ours fills the map as before.
M.CLEAR = { top = 70, left = 90, bottom = 110 }       -- the most room given to each (anything bigger is not a bar)
M.CLEAR_DEPTH = 4                                      -- how far down the world map's own frames are looked through
M.CLEAR_FRAMES = 600                                   -- frames looked at, at most, per measure
local STRATA = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7,
                 TOOLTIP = 8 }

local function Rect(f, scale)
    local ok, l, b, w, h = Call(f.GetRect, f)
    if not ok then return nil end
    for i = 1, 4 do                                    -- (a frame not placed gives none: ipairs would stop at it)
        local v = select(i, l, b, w, h)
        if type(v) ~= "number" or ns.IsSecret(v) then return nil end
    end
    local okS, s = Call(f.GetEffectiveScale, f)
    s = okS and type(s) == "number" and not ns.IsSecret(s) and s > 0 and s or 1
    local k = s / scale
    return l * k, b * k, (l + w) * k, (b + h) * k
end

local function FrameName(f)
    local ok, name = Call(f.GetName, f)
    if ok and type(name) == "string" and not ns.IsSecret(name) then return name end
    local okT, kind = Call(f.GetObjectType, f)
    return okT and type(kind) == "string" and kind or "?"
end

function M.Clear()
    local c = { top = 0, left = 0, bottom = 0, seen = {} }
    if not view then return c end
    local scale = 1
    local okS, s = Call(view.GetEffectiveScale, view)
    if okS and type(s) == "number" and not ns.IsSecret(s) and s > 0 then scale = s end
    local vl, vb, vr, vt = Rect(view, scale)
    if not vl or vr - vl < 50 or vt - vb < 50 then return c end
    local W, H = vr - vl, vt - vb
    local box, map = Box(), _G.WorldMapFrame
    local okM, mapStrata = Call(map and map.GetFrameStrata, map)
    local rank = okM and STRATA[mapStrata] or 0
    -- Over the whole screen (a dungeon), ours is above the game's map window: only what is drawn over ours is in
    -- the way (a higher strata, or a higher level in ours)
    local full = view.full
    local okO, ownStrata = Call(view.GetFrameStrata, view)
    local ownRank, ownLevel = okO and STRATA[ownStrata] or 0, Level(view)
    local function Over(f)
        local okS, s = Call(f.GetFrameStrata, f)
        local r = okS and STRATA[s] or 0
        if r ~= ownRank then return r > ownRank end
        return Level(f) > ownLevel
    end
    local looked = 0
    local function Take(f)
        if full and not Over(f) then return end
        local okN, name = Call(f.GetName, f)                      -- (our own HUD's frames are not the game's)
        if okN and type(name) == "string" and not ns.IsSecret(name) and name:find("^ControllerCamHUD") then return end
        local okA, a = Call(f.GetEffectiveAlpha, f)               -- (nor is one that cannot be seen)
        if okA and type(a) == "number" and not ns.IsSecret(a) and a < 0.05 then return end
        local l, b, r, t = Rect(f, scale)
        if not l then return end
        if r - l < 4 or t - b < 4 or r <= vl + 1 or l >= vr - 1 or t <= vb + 1 or b >= vt - 1 then return end
        if t - b > 120 or r - l > W * 0.9 then return end          -- (not a bar or a button: a window, a pane)
        local kind, room
        if l < vl + 60 and r - vl <= M.CLEAR.left and b > vb + H * 0.5 then
            kind, room = "left", r - vl
        elseif b > vt - H * 0.25 then
            kind, room = "top", vt - b
        elseif t < vb + H * 0.25 then
            kind, room = "bottom", t - vb
        end
        if not kind or room > M.CLEAR[kind] then return end
        room = math.ceil(room + 4)
        if room > c[kind] then c[kind] = room end
        c.seen[#c.seen + 1] = ("%s %s %d"):format(FrameName(f), kind, room)
    end
    local function Walk(f, depth)
        if looked >= M.CLEAR_FRAMES or depth > M.CLEAR_DEPTH then return end
        local got = { Call(f.GetChildren, f) }
        if not got[1] then return end
        for i = 2, #got do
            local k = got[i]
            looked = looked + 1
            if looked >= M.CLEAR_FRAMES then return end
            if type(k) == "table" and k ~= box and k ~= view and k ~= crumb and Shown(k) then
                local okV, visible = Call(k.IsVisible, k)
                if okV and visible then
                    Take(k)
                    Walk(k, depth + 1)
                end
            end
        end
    end
    if type(map) == "table" then Walk(map, 1) end
    -- a bar of the game's own laid over the map from outside it: at the map's own strata, never a pop-up or tooltip
    local parent = _G.UIParent
    local got = parent and { Call(parent.GetChildren, parent) } or {}
    if got[1] then
        for i = 2, #got do
            local k = got[i]
            looked = looked + 1
            if looked >= M.CLEAR_FRAMES then break end
            if type(k) == "table" and k ~= map and Shown(k) and not M.Popup(k) then
                local okK, strata = Call(k.GetFrameStrata, k)
                local okT, kind = Call(k.GetObjectType, k)
                local at = okK and STRATA[strata] or 0                  -- (over the whole screen: any bar above ours)
                if rank > 0 and (at == rank or full and at > rank) and not (okT and kind == "GameTooltip") then
                    Take(k)
                end
            end
        end
    end
    c.looked = looked
    return c
end

-- What M.Clear found, for the debug report
function M.ClearReport()
    local c = M.clear
    local failed = M.clearFailed and (" (measuring failed %d times: %s)"):format(M.clearFailed, M.clearError) or ""
    if not c then return "kept clear of the game's own: not measured yet" .. failed end
    return ("kept clear of the game's own: top %d, left %d, bottom %d (%s; frames looked at %d)"):format(
        c.top, c.left, c.bottom, #c.seen > 0 and table.concat(c.seen, ", ") or "nothing in the way", c.looked or 0)
        .. failed
end

-- The dim in the list: over the whole of the game's map window (its map, its quest log, its bars and buttons), all
-- but the list's column and our line of buttons. Five pieces around those two; the outer edges of each run far past
-- ours and are cut where the map window ends. Without cutting (an old client) they stop at the map's box instead.
local function PlaceDim(c)
    local dim = view.dim
    local far = dim.clips and M.DIM_REACH or 0
    local left = M.EDGE + c.left                                    -- the list's column starts here...
    local right = M.LIST + M.EDGE + left                            -- ...and ends here
    local foot = M.HINT + M.EDGE + c.bottom                         -- our line of buttons' top
    local p = dim.pieces
    for _, t in ipairs(p) do t:ClearAllPoints() end
    p[1]:SetPoint("BOTTOMLEFT", view, "TOPLEFT", -far, -c.top)                    -- above: title, zone bar
    p[1]:SetPoint("TOPRIGHT", view, "TOPRIGHT", far, far)
    p[2]:SetPoint("TOPRIGHT", view, "TOPLEFT", left, -c.top)                      -- left of the list: round buttons
    p[2]:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", -far, -far)
    p[3]:SetPoint("TOPLEFT", view, "TOPLEFT", right, -c.top)                      -- beside the list: map, quest log
    p[3]:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", far, foot)
    p[4]:SetPoint("TOPLEFT", view, "BOTTOMRIGHT", 0, foot)                        -- right of our buttons
    p[4]:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", far, c.bottom)
    p[5]:SetPoint("TOPLEFT", view, "BOTTOMLEFT", left, c.bottom)                  -- under our buttons
    p[5]:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", far, -far)
    ShowIf(p[4], far > 0)
    -- the chosen dungeon named in the middle of the map's picture beside the list
    view.pick:ClearAllPoints()
    view.pick:SetPoint("CENTER", view, "CENTER", right / 2, (foot - c.top) / 2 + 14)
end

-- Ours laid out around what M.Clear found
local function Fit(c)
    local top, left, bottom = M.BAR + M.EDGE + c.top, M.EDGE + c.left, M.EDGE + M.HINT + c.bottom
    view.back:ClearAllPoints()
    view.back:SetPoint("TOPLEFT", view, "TOPLEFT", left, -5 - c.top)
    view.list:ClearAllPoints()
    view.list:SetPoint("TOPLEFT", view, "TOPLEFT", left, -top)
    view.list:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", left, bottom)
    view.listBack:SetWidth(M.LIST + M.EDGE + left)
    PlaceDim(c)
    view.hint:ClearAllPoints()                                      -- (right of the game's round buttons, as the list)
    view.hint:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", left, M.EDGE - 2 + c.bottom)
    view.credit:ClearAllPoints()
    view.credit:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -M.EDGE, M.EDGE - 2 + c.bottom)
    view.foot:SetHeight(M.HINT + M.EDGE + c.bottom)
end

-- Measured again; true when what is in the way changed (and ours was laid out again)
function M.Refit()
    if not view then return false end
    local c = M.Clear()
    local v = M.View()
    if Now() < (M.settleUntil or 0) and type(v.clear) == "table" then   -- (the game's bars still coming in)
        for _, side in ipairs({ "top", "left", "bottom" }) do c[side] = math.max(c[side], v.clear[side] or 0) end
    elseif c.top + c.left + c.bottom > 0 then
        v.clear = { top = c.top, left = c.left, bottom = c.bottom }
    end
    local old = M.clear
    M.clear = c
    if old and old.top == c.top and old.left == c.left and old.bottom == c.bottom then return false end
    Fit(c)
    return true
end

local function Build()
    local box = Box()
    if not box then return false end
    view = CreateFrame("Frame", nil, _G.WorldMapFrame or box)     -- (not the picture's box: that may cut what is
    view:SetAllPoints(box)                                         -- beyond it, and in a dungeon ours may go past)
    view.full, view.to = false, box
    view:EnableMouse(true)
    if view.EnableMouseWheel then view:EnableMouseWheel(true) end
    view:SetScript("OnMouseWheel", ns.Protect(function(_, delta) M.Step(delta < 0 and 1 or -1) end))
    -- A right-click (the mouse's, or the controller's B on the game's cursor) backs out one level, as B does: from a
    -- dungeon to the list, from the list to the world map. Ours takes it; the world map under it stays where it was.
    view:SetScript("OnMouseUp", ns.Protect(function(_, which)
        if which == "RightButton" then M.Pad("PAD2", "mouse") end
    end))
    view:SetScript("OnSizeChanged", ns.Protect(function() M.Draw() end))
    -- In a dungeon ours covers the map's picture; in the list only the list's column and the line of buttons do, and
    -- the game's map stays in view (and under the mouse) beside it
    view.bg = Paint(view:CreateTexture(nil, "BACKGROUND"), 0.05, 0.045, 0.04, 1)
    view.bg:SetAllPoints(view)
    view.listBack = Paint(view:CreateTexture(nil, "BACKGROUND"), 0.05, 0.045, 0.04, 0.96)
    view.listBack:SetPoint("TOPLEFT", view, "TOPLEFT", 0, 0)
    view.listBack:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 0, 0)
    view.listBack:SetWidth(M.LIST + 2 * M.EDGE)
    view.foot = Paint(view:CreateTexture(nil, "BACKGROUND"), 0.05, 0.045, 0.04, 0.96)
    view.foot:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 0, 0)
    view.foot:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", 0, 0)
    view.foot:SetHeight(M.HINT + M.EDGE)
    -- In the list the game's map window around it is dimmed: no dungeon is open until one is chosen with right. The
    -- chosen one is named over it, with the button that opens it. The dim is ours, laid over the game's window above
    -- everything of the game's in it; it takes no clicks, so the game's map and log under it still answer the mouse.
    local dim = CreateFrame("Frame", nil, view)
    dim:SetAllPoints(_G.WorldMapFrame or box)
    if dim.SetClipsChildren then
        dim:SetClipsChildren(true)
        dim.clips = true
    end
    local fill = CreateFrame("Frame", nil, dim)                    -- (a frame under the cutting one: cut for certain)
    fill:SetAllPoints(dim)
    dim.fill = fill
    dim.pieces = {}
    for i = 1, 5 do dim.pieces[i] = Paint(fill:CreateTexture(nil, "BACKGROUND"), 0.02, 0.018, 0.015, M.DIM) end
    view.dim = dim
    view.pick = ns.FontString(fill, 16, "CENTER")
    view.pick:SetTextColor(1, 0.82, 0.3)
    view.pickHow = ns.FontString(fill, 10, "CENTER")
    view.pickHow:SetPoint("TOP", view.pick, "BOTTOM", 0, -8)
    view.pickHow:SetTextColor(0.75, 0.72, 0.65)

    view.art = CreateFrame("Frame", nil, view)
    if view.art.SetClipsChildren then view.art:SetClipsChildren(true) end
    view.tiles, view.halves, view.explored = {}, {}, {}
    for i = 1, 12 do view.tiles[i] = view.art:CreateTexture(nil, "ARTWORK") end
    for i = 1, 2 do view.halves[i] = view.art:CreateTexture(nil, "ARTWORK") end
    -- a quest giver's place on its zone's map: a red flag, as a town guard's directions put on yours, and the name
    view.flag = view.art:CreateTexture(nil, "OVERLAY")
    view.flag:SetSize(M.FLAG_SIZE, M.FLAG_SIZE)
    view.flag:SetTexture(M.FLAG)
    view.flag:Hide()
    -- the part of the zone a giver is in, when only that is known: a ring around it
    view.area = view.art:CreateTexture(nil, "OVERLAY")
    view.area:SetTexture(M.AREA)
    view.area:Hide()
    -- the dungeon's way in on its zone's map: the game's own dungeon icon, as on its world map
    view.wayIn = view.art:CreateTexture(nil, "OVERLAY")
    view.wayIn:SetSize(M.PIN + 6, M.PIN + 6)
    local okA, atlas = Call(C_Texture and C_Texture.GetAtlasInfo, "Dungeon")
    if okA and atlas then view.wayIn:SetAtlas("Dungeon") else view.wayIn:SetTexture("Interface\\Icons\\INV_Misc_Map_01") end
    view.wayIn:Hide()
    view.flagName = ns.FontString(view.art, 10, "LEFT")
    view.flagName:SetTextColor(1, 0.9, 0.75)
    view.flagName:Hide()
    -- no spot known at all: said in words over the map
    view.where = ns.FontString(view.art, 11, "CENTER")
    view.where:SetPoint("BOTTOM", view.art, "BOTTOM", 0, 14)
    view.where:SetTextColor(1, 0.9, 0.75)
    view.where:Hide()

    -- the words laid over the map in a dungeon (its title, our buttons), each on a dark strip so they read on it
    view.over = CreateFrame("Frame", nil, view)
    view.over:SetAllPoints(view)
    view.titleBack = Paint(view.over:CreateTexture(nil, "BACKGROUND"), 0.035, 0.03, 0.025, 0.8)
    view.hintBack = Paint(view.over:CreateTexture(nil, "BACKGROUND"), 0.035, 0.03, 0.025, 0.8)
    view.title = ns.FontString(view.over, 11, "CENTER")
    view.titleBack:SetPoint("TOPLEFT", view.title, "TOPLEFT", -12, 5)
    view.titleBack:SetPoint("BOTTOMRIGHT", view.title, "BOTTOMRIGHT", 12, -5)
    view.prev = MakeButton(view, 24, 20, "<", function() M.Step(-1) end)
    view.next = MakeButton(view, 24, 20, ">", function() M.Step(1) end)
    view.back = MakeButton(view, 96, 20, L["World map"], function() M.BackOut("button") end)
    view.back:SetPoint("TOPLEFT", view, "TOPLEFT", M.EDGE, -5)
    view.credit = ns.FontString(view, 8, "RIGHT")
    view.credit:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -M.EDGE, M.EDGE - 2)
    view.hint = ns.FontString(view.over, 9, "LEFT")
    view.hint:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", M.EDGE, M.EDGE - 2)
    view.hint:SetTextColor(0.62, 0.58, 0.5)

    -- the list of dungeons, down the left
    local list = CreateFrame("Frame", nil, view)
    list:SetPoint("TOPLEFT", view, "TOPLEFT", M.EDGE, -(M.BAR + M.EDGE))
    list:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", M.EDGE, M.EDGE + M.HINT)
    list:SetWidth(M.LIST)
    Paint(list:CreateTexture(nil, "BACKGROUND"), 0.035, 0.03, 0.025, 0.9):SetAllPoints(list)
    list:EnableMouse(true)
    if list.EnableMouseWheel then list:EnableMouseWheel(true) end
    list:SetScript("OnMouseWheel", ns.Protect(function(_, delta) M.ScrollList(delta) end))
    list:SetScript("OnMouseUp", ns.Protect(function(_, which)
        if which == "RightButton" then M.Pad("PAD2", "mouse") end
    end))
    list.head = ns.FontString(list, 10, "LEFT")
    list.head:SetPoint("TOPLEFT", list, "TOPLEFT", 6, -6)
    list.head:SetWidth(M.LIST - 12)
    list.head:SetTextColor(1, 0.82, 0.3)
    list.empty = ns.FontString(list, 10, "LEFT")                      -- what shows when the scope holds none
    list.empty:SetPoint("TOPLEFT", list, "TOPLEFT", 8, -(M.ROW + 10))
    list.empty:SetWidth(M.LIST - 16)
    list.empty:SetTextColor(0.62, 0.58, 0.5)
    list.empty:Hide()
    list.sum = ns.FontString(list, 9, "LEFT")                          -- the chosen dungeon's quests, counted
    list.sum:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", 8, 6)
    list.sum:SetWidth(M.LIST - 16)
    list.sum:SetTextColor(0.75, 0.72, 0.65)
    list.rows = {}
    view.list = list

    -- the dungeon log: one panel laid over the map (placed in M.Draw), dark enough to read, the map faint under it
    local panel = CreateFrame("Frame", nil, view)
    panel:SetPoint("TOPRIGHT", view, "TOPRIGHT", -M.EDGE, -(M.BAR + M.EDGE))
    panel:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -M.EDGE, M.EDGE + M.HINT)
    panel:SetWidth(M.SIDE + 16)
    panel:EnableMouse(true)                                        -- (a click on it is not a click on the map;
    panel:SetScript("OnMouseUp", ns.Protect(function(_, which)     -- a right-click backs out, as on the map)
        if which == "RightButton" then M.Pad("PAD2", "mouse") end
    end))
    panel.back = Paint(panel:CreateTexture(nil, "BACKGROUND"), 0.035, 0.03, 0.025, M.PANEL)
    panel.back:SetAllPoints(panel)
    for i, at in ipairs({ "LEFT", "RIGHT" }) do                    -- a thin gold edge down each side
        local line = Paint(panel:CreateTexture(nil, "BORDER"), 0.86, 0.7, 0.42, 0.55)
        line:SetPoint("TOP" .. at, panel, "TOP" .. at, 0, 0)
        line:SetPoint("BOTTOM" .. at, panel, "BOTTOM" .. at, 0, 0)
        line:SetWidth(1)
        panel["edge" .. i] = line
    end
    panel:Hide()
    view.panel = panel
    view.side = CreateFrame("Frame", nil, panel)
    view.side:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -8)
    view.side:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -6, 8)
    view.side.w = M.SIDE
    if view.side.SetClipsChildren then view.side:SetClipsChildren(true) end
    view.side.content = CreateFrame("Frame", nil, view.side)       -- (moved up and down by the wheel when long)
    view.side.content:SetPoint("TOPLEFT", view.side, "TOPLEFT", 0, 0)
    view.side.content:SetSize(M.SIDE, 1)
    view.side.offset = 0
    view.side:SetScript("OnMouseWheel", ns.Protect(function(_, delta) M.ScrollSide(delta) end))
    view.side.rows, view.side.loot, view.side.marks, view.side.bosses = {}, {}, {}, {}
    view.bossMarks = {}                                            -- the bosses' numbered marks on the map
    view.bossName = ns.FontString(view.art, 10, "LEFT")            -- the picked boss's name beside its mark
    view.bossName:SetTextColor(1, 0.9, 0.75)
    view.bossName:Hide()
    view.side:Hide()
    -- the quest under the cursor, in full, below the list
    local detail = CreateFrame("Frame", nil, panel)
    detail:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 10, 8)
    detail:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -6, 8)
    detail:SetHeight(200)
    if detail.SetClipsChildren then detail:SetClipsChildren(true) end
    local rule = Paint(detail:CreateTexture(nil, "BORDER"), 0.86, 0.7, 0.42, 0.55)
    rule:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, 0)
    rule:SetPoint("TOPRIGHT", detail, "TOPRIGHT", 0, 0)
    rule:SetHeight(1)
    detail.title = ns.FontString(detail, 10, "LEFT")
    detail.title:SetTextColor(1, 0.82, 0.3)
    if detail.title.SetWordWrap then detail.title:SetWordWrap(true) end
    detail.act = ns.FontString(detail, 8, "LEFT")
    detail.act:SetPoint("BOTTOMLEFT", detail, "BOTTOMLEFT", 0, 2)
    detail.act:SetTextColor(0.86, 0.7, 0.42)
    detail.rows = {}
    detail:Hide()
    view.detail = detail
    PlaceDim({ top = 0, left = 0, bottom = 0 })
    view:Hide()

    -- "Dungeons" on the world map: what opens ours with the mouse, and names the controller's button for it
    crumb = MakeButton(box, 104, 22, L["Dungeons"], function() M.Open("button") end)
    crumb:Hide()
    M.view, M.crumb, M.list = view, crumb, list          -- (for the self-check and the tests)
    return true
end

-- The "Dungeons" button: beside the last step of the world map's own path, read where it is (never changed); without
-- one, in the map's bottom-left corner. With the controller it names its button.
local function NavList()
    local m = _G.WorldMapFrame
    local nav = type(m) == "table" and m.NavBar or nil
    local list = type(nav) == "table" and nav.navList or nil
    return type(list) == "table" and list or {}, type(nav) == "table" and nav or nil
end

function M.CrumbText()
    local pad = ns.IsGamepadUI and ns.IsGamepadUI()
    return pad and (ns.KeyText(M.OPEN_KEY) .. " " .. L["Dungeons"]) or L["Dungeons"]
end

function M.PlaceCrumb()
    if not crumb then return end
    local text = M.CrumbText()
    if crumb.label:GetText() ~= text then
        crumb.label:SetText(text)
        local ok, w = Call(crumb.label.GetStringWidth, crumb.label)
        w = ok and type(w) == "number" and not ns.IsSecret(w) and w or 0
        crumb:SetWidth(math.max(104, w + 20))
    end
    local list = NavList()
    local last
    for i = 1, #list do
        if Shown(list[i]) then last = list[i] end
    end
    if last == M.crumbAt and last then return end
    M.crumbAt = last
    crumb:ClearAllPoints()
    if last then
        crumb:SetPoint("LEFT", last, "RIGHT", 6, 0)
    else
        local box = Box()
        crumb:SetPoint("BOTTOMLEFT", box, "BOTTOMLEFT", M.EDGE, M.EDGE)
    end
end

-- The dungeon log beside a map: a line of it, wrapped to the column's width (a long objective takes two lines)
local function SideRow(i, indent, text, r, g, b, room)
    local side = view.side
    local row = side.rows[i]
    if not row then
        row = ns.FontString(side.content, 8, "LEFT")
        if row.SetWordWrap then row:SetWordWrap(true) end
        if row.SetJustifyV then row:SetJustifyV("TOP") end
        side.rows[i] = row
    end
    local width = side.w - indent - 4 - (room or 0)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", side.content, "TOPLEFT", indent, -side.y)
    row:SetWidth(width)
    row:SetText(text)
    row:SetTextColor(r, g, b)
    row:Show()
    local h = ns.TextHeight and ns.TextHeight(row, 8, width) or 0
    side.y = side.y + math.max(h + 4, 14)
    return row
end

-- A quest's row of the log: the game's mark for where it stands, its name, a short word at the end. Picked (the
-- d-pad, or the mouse over it) it is shown in full below; clicked (A): its giver shown (M.ShowQuest)
local function MarkButton(i, q, state, note, at)
    local side = view.side
    local b = side.marks[i]
    if not b then
        b = CreateFrame("Button", nil, side.content)
        b.sel = Paint(b:CreateTexture(nil, "BACKGROUND"), 1, 0.82, 0.3, 0.14)
        b.sel:SetAllPoints(b)
        Paint(b:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.12):SetAllPoints(b)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(10, 10)
        b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 5, -2)
        b.note = ns.FontString(b, 7, "RIGHT")
        b.note:SetPoint("TOPRIGHT", b, "TOPRIGHT", -4, -3)
        b.note:SetTextColor(0.86, 0.7, 0.42)
        b:SetScript("OnClick", ns.Protect(function(self)
            if self.quest then M.PressQuest(self.quest) end
        end))
        b:SetScript("OnEnter", ns.Protect(function(self) M.walkAt = self; M.Focus(self.quest) end))
        side.marks[i] = b
    end
    b.quest, b.at, b.key = q, at, q.final or q.id
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", side.content, "TOPLEFT", 0, -(at - 2))
    b:SetSize(side.w - 2, math.max(side.y - at, 14))
    b.icon:SetTexture(M.MARK[state])
    b.note:SetText(note or "")
    b:Show()
end

-- A drop: the game's own item tooltip, then whether you have seen it drop. One from the game's Adventure Guide that
-- you have seen drop carries a tick (the tooltip says the same in words)
local function LootIcon(i, id, x, count, guide)
    local side = view.side
    local icon = side.loot[i]
    if not icon then
        icon = CreateFrame("Button", nil, side.content)
        icon:SetSize(M.LOOT - 2, M.LOOT - 2)
        icon.art = icon:CreateTexture(nil, "ARTWORK")
        icon.art:SetAllPoints(icon)
        icon.seen = icon:CreateTexture(nil, "OVERLAY")
        icon.seen:SetSize(11, 11)
        icon.seen:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 2, -2)
        icon.seen:SetTexture(M.SEEN)
        icon:SetScript("OnEnter", ns.Protect(function(self)
            Tip(self, function(tip)
                tip:SetItemByID(self.item)
                if self.guide then tip:AddLine(L["In the game's Adventure Guide"], 0.62, 0.66, 0.74) end
                if self.count then tip:AddLine(L["Seen to drop %d times"]:format(self.count), 0.86, 0.7, 0.42)
                elseif self.guide then tip:AddLine(L["Not seen to drop yet"], 0.62, 0.66, 0.74) end
            end)
        end))
        icon:SetScript("OnLeave", ns.Protect(Untip))
        side.loot[i] = icon
    end
    icon.item, icon.count, icon.guide, icon.at, icon.x = id, count, guide or nil, side.y, x
    icon:SetSize(M.LOOT_ROW, M.LOOT_ROW)
    local ok, art = Call(C_Item and C_Item.GetItemIconByID, id)
    icon.art:SetTexture(ok and ns.Plain(art) or 134400)                -- (the game's question mark, not known yet)
    if guide and count then icon.seen:Show() else icon.seen:Hide() end
    icon:ClearAllPoints()
    icon:SetPoint("TOPLEFT", side.content, "TOPLEFT", x, -side.y)
    icon:Show()
end

-- A boss's line of the log: its number (the same as its mark on the map), its name (grey until you defeat it, then
-- ticked) and what you have seen it drop, the icons on the same line. Picked (the d-pad, or the mouse over it): told
-- in full below, its mark lit on the map; clicked (A): the map turned to its floor. Returns the drops placed so far.
local function BossRow(i, boss, n)
    local side = view.side
    local b = side.bosses[i]
    if not b then
        b = CreateFrame("Button", nil, side.content)
        b.sel = Paint(b:CreateTexture(nil, "BACKGROUND"), 1, 0.82, 0.3, 0.14)
        b.sel:SetAllPoints(b)
        Paint(b:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.12):SetAllPoints(b)
        b.badge = b:CreateTexture(nil, "ARTWORK")
        b.badge:SetSize(15, 15)
        b.badge:SetPoint("TOPLEFT", b, "TOPLEFT", 3, -1)
        b.badge:SetTexture(M.BOSS_MARK)
        b.num = ns.FontString(b, 7, "CENTER")
        b.num:SetPoint("CENTER", b.badge, "CENTER", 0, 0)
        b.num:SetTextColor(1, 0.9, 0.7)
        b.tick = b:CreateTexture(nil, "OVERLAY")
        b.tick:SetSize(10, 10)
        b.tick:SetPoint("BOTTOMRIGHT", b.badge, "BOTTOMRIGHT", 3, -2)
        b.tick:SetTexture(M.SEEN)
        b.name = ns.FontString(b, 8, "LEFT")
        b.name:SetPoint("TOPLEFT", b, "TOPLEFT", 22, -3)
        b:SetScript("OnClick", ns.Protect(function(self)
            if self.boss then M.PressBoss(self.boss) end
        end))
        b:SetScript("OnEnter", ns.Protect(function(self) M.walkAt = self; M.FocusBoss(self.boss) end))
        side.bosses[i] = b
    end
    local top = side.y
    b.boss, b.at, b.key, b.x = boss, top, boss.name, 0
    b.num:SetText(tostring(boss.n))
    b.name:SetText(boss.name)
    if boss.kills then b.name:SetTextColor(0.92, 0.88, 0.8) else b.name:SetTextColor(0.62, 0.58, 0.5) end
    ShowIf(b.tick, boss.kills ~= nil)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", side.content, "TOPLEFT", 0, -top)
    b:Show()
    local ok, nw = Call(b.name.GetStringWidth, b.name)
    nw = ok and type(nw) == "number" and not ns.IsSecret(nw) and nw or 0
    local step = M.LOOT_ROW + 2
    local x, y = 22 + nw + 8, top
    for _, e in ipairs(boss.icons or boss.loot) do
        if x + M.LOOT_ROW > side.w - 2 then x, y = 22, y + step end   -- (no room left: on a line of their own)
        n = n + 1
        side.y = y + 1
        LootIcon(n, e.id, x, e.count, e.guide)
        local icon = side.loot[n]
        icon.at = y
        icon:SetAlpha(e.count and 1 or M.UNSEEN)                    -- (one not seen to drop yet: dimmed)
        Call(icon.SetFrameLevel, icon, Level(b) + 2)
        x = x + step
    end
    side.y = y + step + 2
    b:SetSize(side.w - 2, side.y - top - 2)
    return n
end

-- The folded line of the quests you have done: "Done: 5", opened and closed again with A
local function FoldButton(at, open)
    local side = view.side
    local b = side.fold
    if not b then
        b = CreateFrame("Button", nil, side.content)
        b.sel = Paint(b:CreateTexture(nil, "BACKGROUND"), 1, 0.82, 0.3, 0.14)
        b.sel:SetAllPoints(b)
        b.sel:Hide()
        Paint(b:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.12):SetAllPoints(b)
        b.note = ns.FontString(b, 7, "RIGHT")
        b.note:SetPoint("TOPRIGHT", b, "TOPRIGHT", -4, -3)
        b.note:SetTextColor(0.86, 0.7, 0.42)
        b:SetScript("OnClick", ns.Protect(function() M.FoldDone() end))
        b:SetScript("OnEnter", ns.Protect(function(self) M.walkAt = self end))
        side.fold = b
    end
    b.at, b.x, b.key = at, 0, "fold"
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", side.content, "TOPLEFT", 0, -(at - 2))
    b:SetSize(side.w - 2, math.max(side.y - at, 14))
    b.note:SetText(open and L["hide"] or L["show"])
    b:Show()
end

-- A boss's mark on the map: the game's way of numbering a dungeon's bosses on its map, kept to the same numbers as
-- the log. The mouse over it picks the boss, as the log's line does.
local function BossMark(i)
    local m = CreateFrame("Frame", nil, view.art)
    m.glow = m:CreateTexture(nil, "BACKGROUND")
    m.glow:SetPoint("TOPLEFT", m, "TOPLEFT", -10, 10)
    m.glow:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", 10, -10)
    m.glow:SetTexture(M.BOSS_LIT)
    m.glow:Hide()
    m.badge = m:CreateTexture(nil, "ARTWORK")
    m.badge:SetAllPoints(m)
    m.badge:SetTexture(M.BOSS_MARK)
    m.num = ns.FontString(m, 10, "CENTER")
    m.num:SetPoint("CENTER", m, "CENTER", 0, 0)
    m.num:SetTextColor(1, 0.9, 0.7)
    m.tick = m:CreateTexture(nil, "OVERLAY")
    m.tick:SetSize(12, 12)
    m.tick:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", 4, -3)
    m.tick:SetTexture(M.SEEN)
    m:EnableMouse(true)
    m:SetScript("OnEnter", ns.Protect(function(self) if self.boss then M.FocusBoss(self.boss) end end))
    m:SetScript("OnMouseUp", ns.Protect(function(self, which)
        if which == "RightButton" then M.Pad("PAD2", "mouse") elseif self.boss then M.PressBoss(self.boss) end
    end))
    view.bossMarks[i] = m
    return m
end

-- The bosses defeated in a dungeon, in the order first defeated
function M.Bosses(d)
    local all = ns.db and ns.db.dungeonBosses
    return type(all) == "table" and all[d.key] or {}
end

-- What the field guide's bestiary saw a creature drop: { { id, count }, ... } most seen first, and the bodies looted.
-- Nothing when the field guide is not loaded (it loads only while it is on)
function M.LootOf(name)
    local B = ns.Bestiary
    if not (type(B) == "table" and type(B.LootOf) == "function") then return {}, 0 end
    local ok, list, bodies = pcall(B.LootOf, name)
    local out = {}
    if ok and type(list) == "table" then
        for _, e in ipairs(list) do
            local id = type(e) == "table" and tonumber(e.id or e[1])
            if id and #out < M.LOOT_SHOWN then out[#out + 1] = { id = id, count = tonumber(e.count or e[2]) or 1 } end
        end
    end
    return out, ok and tonumber(bodies) or 0
end

-- A boss you defeated (the game's ENCOUNTER_END, won), in one of ours: remembered for the dungeon
function M.Boss(id, name, success)
    M.heard.encounters = (M.heard.encounters or 0) + 1
    local won = ns.Plain(success)
    if not (won == 1 or won == true) then return false end
    local d = M.Here()
    if not d then return false end
    if ns.IsSecret(name) then M.heard.secret = (M.heard.secret or 0) + 1; return false end
    name = type(name) == "string" and name ~= "" and name or nil
    if not name then return false end
    id = tonumber(ns.Plain(id))
    local all = ns.db and ns.db.dungeonBosses
    if type(all) ~= "table" then return false end
    local list = all[d.key] or {}
    local boss
    for _, b in ipairs(list) do
        if b.name == name or (id and b.id == id) then boss = b end
    end
    if boss then
        boss.name, boss.id, boss.kills = name, id or boss.id, boss.kills + 1
    elseif #list < M.BOSSES then
        list[#list + 1] = { name = name, id = id, kills = 1 }
        ns.Note("dungeon maps: %s remembered in %s", name, d.key)
    else
        return false
    end
    all[d.key] = list
    M.heard.bosses = (M.heard.bosses or 0) + 1
    M.lastKill = { key = d.key, name = name, at = Now() }
    if M.Shown() and M.key == d.key then M.Draw() end
    return true
end

-- A boss's drops, noted by us: inside a dungeon this client keeps whose body a loot window is a secret (and so the
-- field guide's bestiary cannot note it), so the first body you loot with anything uncommon or better within
-- M.BOSS_LOOT seconds of a boss falling is taken to be that boss's. Once per kill.
function M.TakeLoot()
    local k = M.lastKill
    if not k or k.taken or Now() - k.at > M.BOSS_LOOT then return false end
    local d = M.Here()
    if not d or d.key ~= k.key then return false end
    local okN, n = Call(GetNumLootItems)
    n = okN and tonumber(ns.Plain(n)) or 0
    local items = {}
    for i = 1, n do
        local okL, link = Call(GetLootSlotLink, i)
        link = okL and ns.Plain(link)
        local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
        if id then
            local okI, _, _, _, _, quality = Call(GetLootSlotInfo, i)
            quality = okI and tonumber(ns.Plain(quality))
            if quality == nil or quality >= M.LOOT_QUALITY then items[#items + 1] = id end
        end
    end
    M.heard.bodies = (M.heard.bodies or 0) + 1
    if #items == 0 then return false end                          -- (trash, most likely: the boss's is still to come)
    local boss
    for _, b in ipairs(M.Bosses(d)) do
        if b.name == k.name then boss = b end
    end
    if not boss then return false end
    boss.loot = boss.loot or {}
    local have = 0
    for _ in pairs(boss.loot) do have = have + 1 end
    for _, id in ipairs(items) do
        if boss.loot[id] or have < M.LOOT_SHOWN then
            if not boss.loot[id] then have = have + 1 end
            boss.loot[id] = (boss.loot[id] or 0) + 1
        end
    end
    boss.looted = (boss.looted or 0) + 1
    k.taken = true
    M.heard.loot = (M.heard.loot or 0) + #items
    ns.Note("dungeon maps: %d drops noted for %s", #items, k.name)
    if M.Shown() and M.key == d.key then M.Draw() end
    return true
end

---------------------------------------------------------------------------
-- The game's own Adventure Guide: which of its dungeons is which of ours, its bosses and their loot. Read only:
-- its window is never opened, and its loot is read only while that window is closed and out of a fight (reading
-- loot means choosing a dungeon in it; what it had chosen is put back). This client's guide may know only some
-- dungeons; what it does not know, you learn by playing (bosses you defeat, drops the field guide sees).
---------------------------------------------------------------------------
M.guide, M.guideHeard = {}, {}

local function Fight()
    local ok, yes = Call(InCombatLockdown)
    return ok and yes == true
end

-- A call that returns many values: { ok, ... }
local function Pack(fn, ...)
    if type(fn) ~= "function" then return { false } end
    return { pcall(fn, ...) }
end

local function GuideRec(d)
    M.guide[d.key] = M.guide[d.key] or { bosses = {}, loot = 0, tries = 0 }
    return M.guide[d.key]
end

-- Ours for one of the guide's dungeons: by the game's number for the place, else by its name
function M.GuideDungeon(jid, name)
    jid = tonumber(ns.Plain(jid))
    local d
    if jid then
        local r = Pack(_G.EJ_GetInstanceInfo, jid)
        local place = r[1] and tonumber(ns.Plain(r[11]))
        d = place and D.byInstance[place]
        if not d and r[1] and name == nil then name = ns.Plain(r[2]) end
    end
    if not d and type(name) == "string" and name ~= "" then
        for _, each in ipairs(D.list) do
            if each.name == name or M.Name(each) == name then d = each; break end
        end
    end
    return d, jid
end

local function Found(d, jid, from)
    if not (d and jid) then return end
    local g = GuideRec(d)
    if g.id then return end
    g.id, g.from = jid, from
end

-- Which of the guide's dungeons is which of ours: from the ways in it marks on our zones, from its own list, and
-- (from inside) from the map you stand on. Once a session; inside a dungeon, again for that one
function M.GuideScan()
    if (M.guideScans or 0) < M.GUIDE_TRIES and not M.guideFound then   -- (asked again while it has found none)
        M.guideScans = (M.guideScans or 0) + 1
        M.guideScanned = true
        local C = _G.C_EncounterJournal
        for zone in pairs(D.byZone) do
            local ok, list = Call(type(C) == "table" and C.GetDungeonEntrancesForMap, zone)
            for _, e in ipairs(ok and type(list) == "table" and list or {}) do
                if type(e) == "table" then
                    local d, jid = M.GuideDungeon(e.journalInstanceID, ns.Plain(e.name))
                    Found(d, jid, "ways in")
                end
            end
        end
        local function List()
            for _, raid in ipairs({ false, true }) do
                for i = 1, M.GUIDE_LIST do
                    local r = Pack(_G.EJ_GetInstanceByIndex, i, raid)
                    local jid = r[1] and tonumber(ns.Plain(r[2]))
                    if not jid then break end
                    local place = tonumber(ns.Plain(r[12]))
                    local d = place and D.byInstance[place] or M.GuideDungeon(jid, ns.Plain(r[3]))
                    Found(d, jid, "its list")
                end
            end
        end
        List()
        -- its other tiers too (this client may open the guide on one with none of ours); its own put back after
        local okT, tiers = Call(_G.EJ_GetNumTiers)
        tiers = okT and tonumber(ns.Plain(tiers)) or 0
        local was = Pack(_G.EJ_GetCurrentTier)
        if tiers > 1 and was[1] and was[2] ~= nil and not Fight() and not Shown(_G.EncounterJournal) then
            for t = 1, math.min(tiers, 20) do
                if t ~= was[2] and Call(_G.EJ_SelectTier, t) then List() end
            end
            Call(_G.EJ_SelectTier, was[2])
        end
        for _, g in pairs(M.guide) do
            if g.id then M.guideFound = true end
        end
    end
    local here = M.Here()
    if here and not GuideRec(here).id then
        local okM, map = Call(C_Map and C_Map.GetBestMapForUnit, "player")
        local ok, jid = Call(_G.EJ_GetInstanceForMap, okM and ns.Plain(map))
        Found(here, ok and tonumber(ns.Plain(jid)), "inside")
    end
end

-- The guide's bosses for a dungeon, in its order: { name, journal (its encounter number), encounter (the number
-- the game's ENCOUNTER_END gives), loot = { itemID, ... } }
function M.GuideBosses(d)
    M.GuideScan()
    local g = GuideRec(d)
    if not g.id or g.bossesRead then return g end
    g.bossesRead = true
    for i = 1, M.BOSSES * 2 do
        local r = Pack(_G.EJ_GetEncounterInfoByIndex, i, g.id)
        local name = r[1] and r[2]
        if name == nil or ns.IsSecret(name) then break end
        name = ns.Plain(name)
        if type(name) == "string" and name ~= "" and #g.bosses < M.BOSSES then
            g.bosses[#g.bosses + 1] = { name = name, journal = tonumber(ns.Plain(r[4])),
                                        encounter = tonumber(ns.Plain(r[8])), loot = {} }
        end
    end
    return g
end

-- The guide's loot for a dungeon, shared out to its bosses. Its window closed and out of a fight only; the dungeon,
-- the loot filters and the tier it had chosen are put back after
function M.GuideLoot(d)
    local g = M.GuideBosses(d)
    if not g.id or g.lootRead or #g.bosses == 0 then return g end
    local C = _G.C_EncounterJournal
    if not (type(C) == "table" and type(C.GetLootInfoByIndex) == "function"
            and type(_G.EJ_SelectInstance) == "function") then
        g.lootRead = true
        return g
    end
    if Fight() then M.guideHeard.fight = (M.guideHeard.fight or 0) + 1; return g end
    if Shown(_G.EncounterJournal) then M.guideHeard.open = (M.guideHeard.open or 0) + 1; return g end
    g.tries = g.tries + 1
    local tier = Pack(_G.EJ_GetCurrentTier)
    local filter = Pack(_G.EJ_GetLootFilter)
    local slot = Pack(C.GetSlotFilter)
    local byJournal = {}
    for _, b in ipairs(g.bosses) do
        b.loot, b.had = {}, {}
        if b.journal then byJournal[b.journal] = b end
    end
    local read = 0
    if Call(_G.EJ_SelectInstance, g.id) then
        Call(_G.EJ_ResetLootFilter)
        Call(C.ResetSlotFilter)
        local okN, n = Call(_G.EJ_GetNumLoot)
        n = okN and tonumber(ns.Plain(n)) or 0
        for i = 1, math.min(n, M.GUIDE_LOOT) do
            local ok, info = Call(C.GetLootInfoByIndex, i)
            local item = ok and type(info) == "table" and tonumber(ns.Plain(info.itemID))
            local b = item and byJournal[tonumber(ns.Plain(info.encounterID))]
            if b and not b.had[item] and #b.loot < M.LOOT_SHOWN then
                b.had[item] = true
                b.loot[#b.loot + 1] = item
                read = read + 1
            end
        end
    end
    -- what the guide had chosen, put back
    if filter[1] and filter[2] ~= nil then Call(_G.EJ_SetLootFilter, filter[2], filter[3]) end
    if slot[1] and slot[2] ~= nil then Call(C.SetSlotFilter, slot[2]) end
    if tier[1] and tier[2] ~= nil then Call(_G.EJ_SelectTier, tier[2]) end
    local ej = _G.EncounterJournal
    local was = type(ej) == "table" and tonumber(rawget(ej, "instanceID"))
    if was then Call(_G.EJ_SelectInstance, was) end
    g.loot = read
    g.lootRead = read > 0 or g.tries >= M.GUIDE_TRIES
    return g
end

-- (the tiers looked through, and how many times it was asked: in the report below)
-- Every dungeon read from the guide (the debug report: one /reload says what this client's guide knows)
function M.GuideReport()
    M.GuideScan()
    local found, bosses, loot, withLoot, from, each = 0, 0, 0, 0, {}, {}
    for _, d in ipairs(D.list) do
        local g = M.GuideLoot(d)
        if g.id then
            found = found + 1
            from[g.from] = (from[g.from] or 0) + 1
            bosses = bosses + #g.bosses
            loot = loot + (g.loot or 0)
            if (g.loot or 0) > 0 then withLoot = withLoot + 1 end
            each[#each + 1] = ("%s %d: %d/%d"):format(d.key, g.id, #g.bosses, g.loot or 0)
        end
    end
    local ways, maps = 0, 0
    for zone in pairs(D.byZone) do
        local n = #M.GameWays(zone)
        if n > 0 then ways, maps = ways + n, maps + 1 end
    end
    local how = {}
    for k, n in pairs(from) do how[#how + 1] = k .. " " .. n end
    table.sort(how)
    return ("the game's Adventure Guide knows %d of our %d dungeons (%s), %d bosses, %d drops (in %d dungeons); "
        .. "ways in from it %d, on %d maps; loot left for later: in a fight %d, its window open %d; "
        .. "each (bosses/drops): %s"):format(found, #D.list, #how > 0 and table.concat(how, ", ") or "none",
        bosses, loot, withLoot, ways, maps, M.guideHeard.fight or 0, M.guideHeard.open or 0,
        #each > 0 and table.concat(each, ", ") or "none")
end

-- The bosses to list beside a dungeon: the guide's, with its loot, when it has them; else the ones you defeated.
-- Each: { name, loot = { { id, count, guide } } }: the guide's drops (with the times you saw each drop) when it has
-- any for that boss, else what the field guide saw it drop
-- What you saw a boss drop: what we noted from its body, and what the field guide's bestiary saw (outside dungeons,
-- or a creature met elsewhere), most seen first
function M.SeenLoot(d, name)
    local count = {}
    for _, e in ipairs((M.LootOf(name))) do count[e.id] = e.count end
    for _, b in ipairs(M.Bosses(d)) do
        if b.name == name and type(b.loot) == "table" then
            for id, n in pairs(b.loot) do count[id] = math.max(count[id] or 0, n) end
        end
    end
    local out = {}
    for id, n in pairs(count) do out[#out + 1] = { id = id, count = n } end
    table.sort(out, function(x, y) if x.count ~= y.count then return x.count > y.count end return x.id < y.id end)
    while #out > M.LOOT_SHOWN do out[#out] = nil end
    return out
end

-- The bosses of a dungeon as the window lists them, numbered: the table's (DungeonBossData.lua: for your side, in
-- the order they are fought, with their spot on a floor's map), then the game's Adventure Guide's, then any you
-- defeated that neither names. Each: { n, name, floor, x, y, rare, kills, loot = { { id, count, guide } } }
function M.SideBosses(d)
    local g = M.GuideLoot(d)
    local out, by = {}, {}
    local okF, faction = Call(UnitFactionGroup, "player")
    faction = okF and ns.Plain(faction)
    local function Add(name)
        name = ns.Plain(name)
        if type(name) ~= "string" or name == "" then return nil end
        if not by[name] then
            by[name] = { name = name, floor = 1 }
            out[#out + 1] = by[name]
        end
        return by[name]
    end
    local table_ = type(D.BOSSES) == "table" and D.BOSSES[d.key]
    for _, r in ipairs(type(table_) == "table" and table_ or {}) do
        if type(r) == "table" and (not r.side or not faction or r.side == faction) then
            local b = Add(r.name)
            if b then
                local floor = tonumber(r.floor) or 1
                b.floor = d.floors[floor] and floor or 1
                local x, y = Share(r.x), Share(r.y)
                if x and y then b.x, b.y = x, y end
                b.id, b.rare, b.quiet = tonumber(r.id), r.rare == true or nil, r.quiet == true or nil
                b.with = type(r.with) == "string" and r.with or nil
                b.shipped = type(r.loot) == "table" and r.loot or nil
            end
        end
    end
    for _, r in ipairs(g.bosses) do
        local b = Add(r.name)
        if b and type(r.loot) == "table" and #r.loot > 0 then b.guideLoot = r.loot end
    end
    for _, k in ipairs(M.Bosses(d)) do
        local b = by[k.name]
        if not b and k.id then
            for _, o in ipairs(out) do
                if o.id == k.id then b = o end
            end
        end
        b = b or Add(k.name)
        if b then b.kills = (b.kills or 0) + (tonumber(k.kills) or 0) end
    end
    for _, b in ipairs(out) do                                      -- (fought together: ticked together)
        if not b.kills and b.with and by[b.with] then b.kills = by[b.with].kills end
    end
    for i, b in ipairs(out) do
        b.n = i
        local seen = M.SeenLoot(d, b.name)
        b.loot = seen
        if b.guideLoot then
            local count = {}
            for _, e in ipairs(seen) do count[e.id] = e.count end
            b.loot = {}
            for _, id in ipairs(b.guideLoot) do b.loot[#b.loot + 1] = { id = id, count = count[id], guide = true } end
        end
        M.Shipped(b)
    end
    return out, #g.bosses > 0
end

-- What the table says a boss drops (DungeonBossData.lua: { name, quality, id }), less what you have seen it drop
-- (matched by the item's number, else its name): boss.also, listed by name in the detail box. Its line's icons
-- (boss.icons): the drops seen, then the table's that have a number, dimmed until seen.
function M.Shipped(b)
    b.also, b.icons = {}, {}
    local seenId, seenName = {}, {}
    for _, e in ipairs(b.loot) do
        b.icons[#b.icons + 1] = e
        seenId[e.id] = true
        local ok, name = Call(C_Item and C_Item.GetItemNameByID, e.id)
        name = ok and ns.Plain(name)
        if type(name) == "string" then seenName[name] = true end
    end
    for _, s in ipairs(type(b.shipped) == "table" and b.shipped or {}) do
        local name = type(s) == "table" and s[1]
        local quality, id = type(s) == "table" and tonumber(s[2]), type(s) == "table" and tonumber(s[3])
        if type(name) == "string" and name ~= "" and not (id and seenId[id]) and not seenName[name] then
            b.also[#b.also + 1] = { name = name, quality = quality, id = id }
            if id and #b.icons < M.LOOT_SHOWN then b.icons[#b.icons + 1] = { id = id, guide = true } end
        end
    end
end

-- A drop the table names, for the detail box: by the game's own item when it has the number, else by its name in its
-- quality's colour
function M.ShippedLine(e)
    if e.id then return M.ItemLine(e.id) end
    local colours = rawget(_G, "ITEM_QUALITY_COLORS")
    local c = e.quality and type(colours) == "table" and colours[e.quality]
    if type(c) == "table" and type(c.hex) == "string" then return c.hex .. e.name .. "|r" end
    return e.name
end

-- The list's boss by name (the one picked), or nil
function M.BossNamed(name)
    for _, b in ipairs(M.bossList or {}) do
        if b.name == name then return b end
    end
end

-- The bosses a quest is about: its name or one of its goals names the boss (the whole name, or its last word when
-- that is a name of its own: "Gahz'rilla", "Zum'rah's Head" for Witch Doctor Zum'rah)
function M.Linked(q)
    local out = {}
    if not (q and M.bossList) then return out end
    local texts = { type(q.title) == "string" and q.title or "" }
    for _, g in ipairs(q.goals or {}) do
        if type(g.text) == "string" then texts[#texts + 1] = g.text end
    end
    local all = table.concat(texts, "\n")
    for _, b in ipairs(M.bossList) do
        local last = b.name:match("(%S+)$")
        if all:find(b.name, 1, true) or (last and #last >= 5 and last:find("^%u") and all:find(last, 1, true)) then
            out[#out + 1] = b
        end
    end
    return out
end

-- The bosses' column moved by the wheel, when it is longer than the map
function M.ScrollSide(delta)
    local side = view and view.side
    if not side then return end
    local room = side:GetHeight() or 0
    local most = math.max((side.y or 0) - room, 0)
    side.offset = math.max(0, math.min(most, (side.offset or 0) - (tonumber(delta) or 0) * M.ROW * M.SCROLL))
    side.content:ClearAllPoints()
    side.content:SetPoint("TOPLEFT", side, "TOPLEFT", 0, side.offset)
end

-- The log moved so a line at (at, down from its top, h high) is in view
function M.SideTo(at, h)
    local side = view and view.side
    if not side then return end
    local room = side:GetHeight() or 0
    local offset = side.offset or 0
    if at < offset then
        offset = at - 4
    elseif at + h > offset + room then
        offset = at + h - room + 4
    else
        return
    end
    side.offset = math.max(0, math.min(math.max((side.y or 0) - room, 0), offset))
    side.content:ClearAllPoints()
    side.content:SetPoint("TOPLEFT", side, "TOPLEFT", 0, side.offset)
end

-- The short word at the end of a quest's row
function M.Note(q, level)
    if q.done then return "" end
    if q.mine then
        if q.ready then return L["turn it in"] end
        local left, first = 0, nil
        for _, g in ipairs(q.goals or {}) do
            if not g.done then left, first = left + 1, first or g end
        end
        local count = first and first.text:match("(%d+/%d+)")
        if left == 1 and count then return count end
        if left > 0 then return L["%d to do"]:format(left) end
        return ""
    end
    if q.min and q.min > level then return L["From level %d"]:format(q.min) end
    if q.chain then return L["step %d of %d"]:format(q.chain.step, q.chain.of) end
    if q.after then return L["1 step first"] end
    if q.inside then return L["inside"] end                          -- (its giver is in the dungeon)
    return ""
end

-- The quest the lower half shows: the one last under the cursor, else the one marked, else the first listed
function M.Focused()
    local marked, first
    for _, list in ipairs({ M.quests and M.quests.mine, M.quests and M.quests.open, M.quests and M.quests.done }) do
        for _, q in ipairs(list or {}) do
            if (q.final or q.id) == M.focusKey then return q end
            if M.Q and q.id == M.Q.marked and not marked then marked = q end
            first = first or q
        end
    end
    return marked or first
end

function M.Focus(q)
    if not (q and view and M.Shown()) then return end
    M.focusKey, M.focusBoss = q.final or q.id, nil
    M.DrawDetail(q)
    M.LightMarks()
end

function M.FocusBoss(boss)
    if not (boss and view and M.Shown()) then return end
    M.focusBoss = boss.name
    M.DrawBossDetail(boss)
    M.LightMarks()
end

-- A (or a click) on a boss: the map turned to the floor its mark is on, the boss picked
function M.PressBoss(boss)
    if not (boss and M.Shown() and M.key and M.mode ~= "list") then return false end
    M.focusBoss = boss.name
    if M.mode == "giver" then M.mode, M.giver = "dungeon", nil end
    if boss.x and boss.floor ~= M.floor then M.floor = boss.floor end
    M.Draw()
    M.Aim()
    ns.Note("dungeon maps: boss picked %s", boss.name)
    return true
end

-- The quests you have done, opened or folded again (the line keeps the cursor)
function M.FoldDone()
    if not M.Shown() then return false end
    M.doneOpen = not M.doneOpen
    M.Draw()
    M.walkAt = view.side.fold
    M.Point(view.side.fold)
    return true
end

-- The detail box as tall as what it says (never more than its share of the panel), the log above it
function M.FitDetail(h)
    local box, side = view.detail, view.side
    h = math.max(math.min(h or 0, box.most or 200), 0)
    if h > 0 then box:SetHeight(h) end
    side:ClearAllPoints()
    side:SetPoint("TOPLEFT", view.panel, "TOPLEFT", 10, -8)
    side:SetPoint("BOTTOMRIGHT", view.panel, "BOTTOMRIGHT", -6, (h > 0 and box:IsShown()) and (h + 12) or 8)
    if side.EnableMouseWheel then side:EnableMouseWheel((side.y or 0) > (side:GetHeight() or 0)) end
    M.ScrollSide(0)
end

-- The lines of the detail box, from y down
local function Writer(box, width, y)
    local n = 0
    local w = {}
    function w.Line(indent, text, r, g, b)
        n = n + 1
        local row = box.rows[n]
        if not row then
            row = ns.FontString(box, 8, "LEFT")
            if row.SetWordWrap then row:SetWordWrap(true) end
            if row.SetJustifyV then row:SetJustifyV("TOP") end
            box.rows[n] = row
        end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", box, "TOPLEFT", indent, -y)
        row:SetWidth(width - indent)
        row:SetText(text)
        row:SetTextColor(r, g, b)
        row:Show()
        local h = ns.TextHeight and ns.TextHeight(row, 8, width - indent) or 0
        y = y + math.max(h + 3, 13)
    end
    function w.Y() return y end
    return w
end

-- An item's name for the detail box, its icon before it, in its quality's colour ("Item 1234" until the game knows it)
function M.ItemLine(id, count)
    local okN, name = Call(C_Item and C_Item.GetItemNameByID, id)
    name = okN and ns.Plain(name)
    if type(name) ~= "string" or name == "" then name = L["Item %d"]:format(id) end
    local okQ, q = Call(C_Item and C_Item.GetItemQualityByID, id)
    q = okQ and tonumber(ns.Plain(q))
    local colours = rawget(_G, "ITEM_QUALITY_COLORS")
    local c = q and type(colours) == "table" and colours[q]
    if type(c) == "table" and type(c.hex) == "string" then name = c.hex .. name .. "|r" end
    local okI, art = Call(C_Item and C_Item.GetItemIconByID, id)
    art = okI and ns.Plain(art) or 134400
    local text = ("|T%s:12|t %s"):format(tostring(art), name)
    if count then text = text .. "  (" .. L["Seen to drop %d times"]:format(count) .. ")" end
    return text
end

-- A boss in full: defeated or not, the floor it is on, whether the map marks it, and what you have seen it drop
function M.DrawBossDetail(boss)
    local box = view.detail
    for _, row in pairs(box.rows) do row:Hide() end
    for _, b in pairs(view.side.marks) do b.sel:Hide() end
    for _, b in pairs(view.side.bosses) do ShowIf(b.sel, b.key == boss.name) end
    if not M.LogOn() then box:Hide(); return end
    local width = view.side.w - 4
    box:Show()
    box.title:ClearAllPoints()
    box.title:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -8)
    box.title:SetWidth(width)
    box.title:SetText(("%d. %s"):format(boss.n, boss.name))
    local th = ns.TextHeight and ns.TextHeight(box.title, 10, width) or 0
    local w = Writer(box, width, 8 + math.max(th + 5, 17))
    if boss.kills then w.Line(0, L["Defeated: %d"]:format(boss.kills), 0.5, 0.85, 0.45)
    elseif boss.quiet then w.Line(0, L["The game gives no word when this boss is defeated, so it is never ticked"], 0.62, 0.58, 0.5)
    else w.Line(0, L["Not defeated yet"], 0.62, 0.58, 0.5) end
    if boss.rare then w.Line(0, L["A rare: not always there"], 0.75, 0.72, 0.65) end
    local d = M.key and D.byKey[M.key]
    if d and #d.floors > 1 then w.Line(0, L["On %s"]:format(M.FloorName(d, boss.floor)), 0.75, 0.72, 0.65) end
    if not boss.x then w.Line(0, L["Not marked on the map yet"], 0.62, 0.58, 0.5) end
    local also = boss.also or {}
    if #boss.loot == 0 and #also == 0 then
        w.Line(0, L["Nothing seen to drop yet"], 0.55, 0.52, 0.46)
    end
    if #boss.loot > 0 then
        w.Line(0, L["Drops"], 1, 0.82, 0.3)
        for _, e in ipairs(boss.loot) do w.Line(6, M.ItemLine(e.id, e.count), 0.95, 0.9, 0.8) end
    end
    if #also > 0 then                                               -- (the table's, not seen yet)
        w.Line(0, #boss.loot > 0 and L["Also drops"] or L["Drops"], 1, 0.82, 0.3)
        for _, e in ipairs(also) do w.Line(6, M.ShippedLine(e), 0.72, 0.68, 0.6) end
    end
    local act = boss.x and boss.floor ~= M.floor and L["Show on the map"] or nil
    if act and ns.IsGamepadUI and ns.IsGamepadUI() then act = ns.KeyText("PAD1") .. " " .. act end
    box.act:SetText(act or "")
    M.FitDetail(w.Y() + (act and 18 or 6))
end

-- The marks lit: the boss picked, else the bosses the quest shown is about; the others dimmed while one is lit; the
-- lit one's name beside its mark
function M.LightMarks()
    if not view then return end
    local lit = {}
    if M.focusBoss then
        lit[M.focusBoss] = true
    else
        for _, b in ipairs(M.Linked(M.Focused())) do lit[b.name] = true end
    end
    local any = next(lit) ~= nil
    local named
    for _, m in pairs(view.bossMarks) do
        if m:IsShown() and m.boss then
            local on = lit[m.boss.name] == true
            local size = on and M.MARK_LIT or M.MARK_SIZE
            m:SetSize(size, size)
            ShowIf(m.glow, on)
            m:SetAlpha((on or not any) and 1 or M.MARK_DIM)
            if on and not named then named = m end
        end
    end
    view.bossName:ClearAllPoints()
    ShowIf(view.bossName, named ~= nil)
    if named then
        view.bossName:SetText(named.boss.name)                     -- (above it: beside it are the others of
        view.bossName:SetPoint("BOTTOM", named, "TOP", 0, 2)        -- its spot)
    end
end

-- The bosses' marks on this floor's map (a dungeon's map only, not a giver's zone)
function M.DrawBossMarks(d, fw, fh)
    for _, m in pairs(view.bossMarks) do m:Hide() end
    view.bossName:Hide()
    if not (d and M.mode == "dungeon") then return 0 end
    if M.bossKey ~= d.key or not M.bossList then M.bossList, M.bossKey = M.SideBosses(d), d.key end
    local n, at = 0, {}
    local gap = math.max(fw * M.SKULL, 10) + M.MARK_SIZE / 2         -- (beside the map's own skull, not over it)
    for _, boss in ipairs(M.bossList) do
        if boss.x and boss.floor == M.floor then
            n = n + 1
            local m = view.bossMarks[n] or BossMark(n)
            m.boss = boss
            local spot = ("%.3f %.3f"):format(boss.x, boss.y)       -- (the bosses of one spot side by side)
            at[spot] = (at[spot] or 0) + 1
            local dx = (gap + (at[spot] - 1) * (M.MARK_SIZE + 2)) * (boss.x > M.LEFTWARD and -1 or 1)
            m:ClearAllPoints()
            m:SetPoint("CENTER", view.art, "TOPLEFT", boss.x * fw + dx, -boss.y * fh)
            m.num:SetText(tostring(boss.n))
            ShowIf(m.tick, boss.kills ~= nil)
            m:Show()
        end
    end
    M.LightMarks()
    return n
end

-- A quest in full: where it stands, what is left, and how to get to it: who to talk to, where, and every step of its
-- chain from the first (the done ones ticked). One you have done too, for a friend who still needs it.
function M.DrawDetail(q)
    local box = view.detail
    for _, row in pairs(box.rows) do row:Hide() end
    for _, b in pairs(view.side.marks) do ShowIf(b.sel, q ~= nil and b.key == (q.final or q.id)) end
    for _, b in pairs(view.side.bosses) do b.sel:Hide() end
    if not (q and M.Q and M.LogOn()) then box:Hide(); M.FitDetail(0); return end
    local width = view.side.w - 4
    box:Show()
    box.title:ClearAllPoints()
    box.title:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -8)
    box.title:SetWidth(width)
    box.title:SetText(M.Q.Label(q))
    local th = ns.TextHeight and ns.TextHeight(box.title, 10, width) or 0
    local y, n = 8 + math.max(th + 5, 17), 0
    local function Line(indent, text, r, g, b)
        n = n + 1
        local row = box.rows[n]
        if not row then
            row = ns.FontString(box, 8, "LEFT")
            if row.SetWordWrap then row:SetWordWrap(true) end
            if row.SetJustifyV then row:SetJustifyV("TOP") end
            box.rows[n] = row
        end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", box, "TOPLEFT", indent, -y)
        row:SetWidth(width - indent)
        row:SetText(text)
        row:SetTextColor(r, g, b)
        row:Show()
        local h = ns.TextHeight and ns.TextHeight(row, 8, width - indent) or 0
        y = y + math.max(h + 3, 13)
    end
    if q.done then Line(0, L["You have done this one."], 0.5, 0.85, 0.45)
    elseif q.ready then Line(0, L["Ready to turn in"], 0.5, 0.85, 0.45)
    elseif q.mine then Line(0, L["In your quest log"], 0.95, 0.9, 0.8)
    else Line(0, L["Not taken yet"], 0.62, 0.58, 0.5) end
    for _, goal in ipairs(q.goals or {}) do
        if goal.done then Line(6, "- " .. goal.text, 0.5, 0.7, 0.45)
        else Line(6, "- " .. goal.text, 0.95, 0.9, 0.8) end
    end
    if q.next then Line(6, q.next, 0.86, 0.7, 0.42) end
    for _, b in ipairs(M.Linked(q)) do Line(0, L["Boss %d: %s"]:format(b.n, b.name), 0.86, 0.7, 0.42) end
    if not (q.mine or q.done) and q.min and q.min > M.PlayerLevel() then
        Line(0, L["From level %d"]:format(q.min), 0.85, 0.45, 0.4)
    end
    local steps = M.Q.Steps(q, M.quests)
    if #steps > 1 then
        Line(0, (q.mine or q.done) and L["The chain"] or L["How to get it"], 1, 0.82, 0.3)
        local fold, folded = #steps > M.STEPS, 0
        if fold then
            for _, s in ipairs(steps) do
                if s.done then folded = folded + 1 end
            end
            if folded > 0 then Line(6, M.TICK .. L["Done: %d"]:format(folded), 0.5, 0.7, 0.45) end
        end
        for i, s in ipairs(steps) do
            local text = ("%d. %s"):format(i, s.title)
            if s.done then
                if not fold then Line(6, M.TICK .. text, 0.5, 0.7, 0.45) end
                if q.done then Line(18, M.Q.Where(s), 0.62, 0.58, 0.5) end   -- (a friend needs to know who)
            else
                if s.here then Line(6, text, 1, 1, 1) else Line(6, text, 0.75, 0.72, 0.65) end
                if s.inLog then Line(18, L["In your quest log"], 0.5, 0.85, 0.45)
                else Line(18, M.Q.Where(s), 0.86, 0.7, 0.42) end
            end
        end
    else
        if not q.mine then Line(0, L["How to get it"], 1, 0.82, 0.3) end
        Line(6, M.Q.Where(q), 0.86, 0.7, 0.42)
        if q.after then Line(6, L["After %s"]:format(q.after), 0.75, 0.72, 0.65) end
    end
    if q.to then Line(0, L["Turn in to %s"]:format(q.to), 0.75, 0.72, 0.65) end
    local who = M.Q.Giver(q, M.quests)
    local act = not who.inside and (who.map or who.zone) and L["Show on the map"] or q.mine and L["Track this quest"]
    if M.Lifts(q) then act = L["Remove the pin"] end
    if act and ns.IsGamepadUI and ns.IsGamepadUI() then act = ns.KeyText("PAD1") .. " " .. act end
    if not act and who.inside and who.npc then act = L["%s is inside the dungeon"]:format(who.npc) end
    box.act:SetText(act or "")
    M.FitDetail(y + (act and 18 or 6))
end

-- The dungeon log, in the panel over the map: its quests, a line each (yours, the ones not taken yet, the ones you
-- have done), then its bosses and what they drop; below, the quest under the cursor in full. Shown or hidden with
-- the right stick's click (kept); false when hidden.
function M.DrawSide(d)
    local side = view.side
    for _, row in pairs(side.rows) do row:Hide() end
    for _, icon in pairs(side.loot) do icon:Hide() end
    for _, b in pairs(side.marks) do b:Hide() end
    if not (d and M.LogOn()) then
        side:Hide()
        view.detail:Hide()
        view.panel:Hide()
        return false
    end
    if side.bosses then for _, b in pairs(side.bosses) do b:Hide() end end
    if side.fold then side.fold:Hide() end
    if side.key ~= d.key then
        side.key, side.offset, M.focusKey, M.walkAt, M.focusBoss, M.doneOpen = d.key, 0, nil, nil, nil, nil
    end
    side.y = 0
    local r, n, m = 0, 0, 0
    local function Line(indent, text, cr, cg, cb, room)
        r = r + 1
        return SideRow(r, indent, text, cr, cg, cb, room)
    end
    local quests = M.Q and M.Q.For(d) or { mine = {}, open = {}, done = {} }
    M.quests = quests
    local marked = M.Q and M.Q.marked
    local level = M.PlayerLevel()
    Line(0, L["Quests"], 1, 0.82, 0.3)
    if #quests.mine + #quests.open + #quests.done == 0 then
        Line(6, L["None known yet. The quests you take for this dungeon show here."], 0.55, 0.52, 0.46)
    end
    local function Quest(q, state, cr, cg, cb)
        local at = side.y
        Line(22, (q.id == marked and "> " or "") .. M.Q.Label(q), cr, cg, cb, M.NOTE)
        m = m + 1
        MarkButton(m, q, state, M.Note(q, level), at)
    end
    if #quests.mine > 0 then
        Line(4, L["In your quest log"], 0.62, 0.58, 0.5)
        for _, q in ipairs(quests.mine) do
            if q.ready then Quest(q, "ready", 0.5, 0.85, 0.45) else Quest(q, "going", 0.95, 0.9, 0.8) end
        end
    end
    if #quests.open > 0 then
        Line(4, L["Not taken yet"], 0.62, 0.58, 0.5)
        for _, q in ipairs(quests.open) do
            if q.min and q.min > level then Quest(q, "avail", 0.62, 0.58, 0.5)
            else Quest(q, "avail", 0.95, 0.9, 0.8) end
        end
    end
    if #quests.done > 0 then                                        -- (folded: one line, A opens it; open
        local open = M.doneOpen                                     -- by itself when the quest shown is one)
        for _, q in ipairs(quests.done) do
            if (q.final or q.id) == M.focusKey and not M.focusBoss then open = true end
        end
        local at = side.y
        Line(4, L["Done: %d"]:format(#quests.done), 0.5, 0.7, 0.45, M.NOTE)
        FoldButton(at, open)
        if open then
            for _, q in ipairs(quests.done) do Quest(q, "done", 0.6, 0.72, 0.55) end
        end
    end
    side.y = side.y + 8
    local bosses = M.SideBosses(d)
    M.bossList, M.bossKey = bosses, d.key
    Line(0, L["Bosses"], 1, 0.82, 0.3)
    if #bosses == 0 then
        Line(6, L["Nothing yet"], 0.55, 0.52, 0.46)
    end
    for i, boss in ipairs(bosses) do n = BossRow(i, boss, n) end
    side:Show()
    view.panel:Show()
    side.content:SetHeight(math.max(side.y, 1))
    local boss = M.focusBoss and M.BossNamed(M.focusBoss)          -- (the boss or quest picked, in full below)
    if boss then M.DrawBossDetail(boss) else M.focusBoss = nil; M.DrawDetail(M.Focused()) end
    return true
end

-- What the window shows is kept per account (dungeonMapView): the list's reach (your level, this zone, this
-- continent or all of them; your level to begin with) and whether the dungeon log shows. A reach kept from before
-- there was a level to pick (no v) starts again on your level.
ns.RegisterSaved("dungeonMapView", function(v)
    local out = { scope = "level", log = true, v = 2 }
    if type(v) ~= "table" then return out end
    if v.v == 2 and (v.scope == "zone" or v.scope == "continent" or v.scope == "all") then out.scope = v.scope end
    if v.log == false then out.log = false end
    if type(v.clear) == "table" then
        local c = {}
        for _, side in ipairs({ "top", "left", "bottom" }) do
            local n = tonumber(v.clear[side])
            c[side] = n and n >= 0 and n <= 200 and math.floor(n) or 0
        end
        out.clear = c
    end
    if type(v.big) == "boolean" then out.big = v.big end           -- (the game's map was big, last it settled)
    return out
end)

function M.View()
    local v = ns.db and ns.db.dungeonMapView
    if type(v) ~= "table" then
        v = { scope = "level", log = true, v = 2 }
        if ns.db then ns.db.dungeonMapView = v end
    end
    return v
end

function M.LogOn() return M.View().log ~= false end
function M.LogShown() return M.Shown() and M.LogOn() end

-- The zone a map lies in: itself or the first map above it that is a zone of ours, else the first zone above it
function M.ZoneOf(id)
    local first
    for _ = 1, M.DEPTH do
        if id == nil then break end
        if D.byZone[id] then return id end
        local info = Info(id)
        if not info then break end
        local kind = ns.Plain(info.mapType)
        if kind == Kind("Zone", 3) and not first then first = id end
        if type(kind) == "number" and kind <= Kind("Continent", 2) then break end
        id = ns.Plain(info.parentMapID)
    end
    return first
end

function M.PlayerZone()
    local ok, map = Call(C_Map and C_Map.GetBestMapForUnit, "player")
    return M.ZoneOf(ok and ns.Plain(map))
end

-- What the list holds for the map the world map is on: "zone" and the zone (the map's, or where you stand when the
-- map shows a continent or the world; inside a dungeon, its own), "continent" and the continent, or nothing (all)
function M.Scope(id)
    local scope = M.View().scope
    if scope == "all" then return nil end
    if scope == "level" then
        local level = M.PlayerLevel()
        if level > 0 then return "level", level end
        return nil
    end
    local here = M.Here()
    if scope == "zone" then
        if here then return "zone", here.zones[1] end
        local zone = M.ZoneOf(id)
        local info = Info(id)
        local kind = info and ns.Plain(info.mapType)
        if not zone or (type(kind) == "number" and kind <= Kind("Continent", 2)) then zone = M.PlayerZone() or zone end
        return "zone", zone
    end
    local continent = M.Continent(here and here.zones[1] or id) or M.Continent(M.PlayerZone())
    if not continent then return nil end
    return "continent", continent
end

function M.ScopeName(kind, at)
    if not kind then return L["All dungeons"] end
    if kind == "level" then return L["For level %d"]:format(at) end
    return (at and M.MapName(at)) or L["Elsewhere"]
end

-- The scope RB goes to next, and its name on the hint: a zone, then its continent, then all of them, then a zone
M.NEXT_SCOPE = { level = "zone", zone = "continent", continent = "all", all = "level" }
function M.NextScopeName()
    local to = M.NEXT_SCOPE[M.View().scope] or "level"
    return to == "continent" and L["This continent"] or to == "all" and L["All dungeons"]
        or to == "zone" and L["This zone"] or L["For your level"]
end

-- The list down the window's left (in the list only): the dungeons of the place, the one chosen lit, the one you
-- are in in gold; kept in view as the choice moves
local function ListRow(i)
    local list = view.list
    local row = list.rows[i]
    if row then return row end
    row = CreateFrame("Button", nil, list)
    row:SetSize(M.LIST - 8, M.ROW)
    row.sel = Paint(row:CreateTexture(nil, "BACKGROUND"), 1, 0.82, 0.3, 0.18)
    row.sel:SetAllPoints(row)
    row.light = Paint(row:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.12)
    row.light:SetAllPoints(row)
    row.label = ns.FontString(row, 9, "LEFT")
    row.range = ns.FontString(row, 9, "RIGHT")
    row.range:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.range:SetTextColor(0.62, 0.58, 0.5)
    row:SetScript("OnClick", ns.Protect(function(self)
        if self.dungeon then M.Choose(self.at, true) end
    end))
    list.rows[i] = row
    return row
end

-- Which row holds the dungeon chosen: the one kept, when it still does (Blackrock is listed under two zones), else
-- its first
local function RowOf(rows, key)
    local at = M.listAt
    if at and rows[at] and rows[at].dungeon and rows[at].dungeon.key == key then return at end
    for i, r in ipairs(rows) do
        if r.dungeon and r.dungeon.key == key then return i end
    end
end

function M.DrawList()
    local list = view.list
    local kind, at = M.Scope(M.mapID)
    local rows = M.Rows(M.mapID)
    M.rows = rows
    local chosen = M.key and RowOf(rows, M.key)
    M.listAt = chosen
    local room = math.max(math.floor(((list:GetHeight() or 0) - 3 * M.ROW - 10) / M.ROW), 3)   -- (heading, count)
    local top = M.listTop or 1
    if chosen and M.follow then
        if chosen < top then top = chosen end
        if chosen > top + room - 1 then top = chosen - room + 1 end
    end
    M.follow = nil
    top = ns.Clamp(top, 1, math.max(#rows - room + 1, 1))
    M.listTop, M.listRoom = top, room
    list.head:SetText(M.ScopeName(kind, at))
    if #rows == 0 then
        list.empty:SetText(kind == "zone" and L["No dungeons in this zone."]
            or kind == "level" and L["No dungeons for your level yet."] or L["No dungeons here."])
        list.empty:Show()
    else
        list.empty:Hide()
    end
    list.sum:SetText(M.QuestCount(chosen and rows[chosen] and rows[chosen].dungeon))
    local here = M.Here()
    for _, row in pairs(list.rows) do row:Hide() end
    for i = 1, room do
        local r = rows[top + i - 1]
        if not r then break end
        local row = ListRow(i)
        row.at, row.dungeon = top + i - 1, r.dungeon
        row:EnableMouse(r.dungeon ~= nil)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 4, -(M.ROW + 6 + (i - 1) * M.ROW))
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", row, "LEFT", r.dungeon and (4 + M.INDENT) or 4, 0)
        row.label:SetWidth(M.LIST - 16 - (r.dungeon and (M.INDENT + M.RANGE) or 0))
        local range = r.dungeon and r.dungeon.levels
        row.range:SetText(range and ("%d-%d"):format(range[1], range[2]) or "")
        ShowIf(row.sel, row.at == chosen)
        if r.head then
            row.label:SetText(r.head)
            row.label:SetTextColor(1, 0.82, 0.3)
        elseif r.zone then
            row.label:SetText(r.zone)
            row.label:SetTextColor(0.62, 0.58, 0.5)
        else
            row.label:SetText(M.Name(r.dungeon))
            if r.dungeon == here then row.label:SetTextColor(1, 0.82, 0.3)
            elseif row.at == chosen then row.label:SetTextColor(1, 1, 1)
            else row.label:SetTextColor(0.85, 0.81, 0.72) end
        end
        row:Show()
    end
end

-- Under the list: how many of the chosen dungeon's quests are in your log and how many you have not taken, so you
-- know before going in whether its log has something for you
function M.QuestCount(d)
    if not (d and M.Q) then return "" end
    local q = M.Q.For(d)
    if #q.mine + #q.open == 0 then return L["No quests known for it yet."] end
    return L["Quests: %d in your log, %d not taken yet"]:format(#q.mine, #q.open)
end

-- The list moved by the wheel (the choice stays where it is)
function M.ScrollList(delta)
    if not (M.Shown() and M.mode == "list") then return end
    M.listTop = (M.listTop or 1) - (tonumber(delta) or 0) * M.SCROLL
    M.DrawList()
end

-- The controller's buttons along the bottom (with the mouse: the ones it has no other way to, as words to click)
function M.DrawHints(d)
    local items = {}
    local inside = M.mode == "giver" or M.mode == "dungeon"
    if inside then                                                  -- (a word or two each, as the game's own bar)
        if #M.Stops() > 1 then
            items[#items + 1] = { "PADDUP", ns.KeyText("PADDDOWN") .. " " .. L["Choose"], mouse = false }
        end
        if M.mode == "dungeon" and #d.floors > 1 then               -- (the mouse: the arrows beside the title)
            items[#items + 1] = { "PADDLEFT", ns.KeyText("PADDRIGHT") .. " " .. L["Floor"], mouse = false }
        elseif M.mode == "dungeon" and d.zones and d.zones[1] then  -- (one floor: left is its zone)
            items[#items + 1] = { "PADDLEFT", M.MapName(d.zones[1]) or "", mouse = false }
        elseif M.ZoneShown() then                                   -- (over its zone: right is the dungeon again)
            items[#items + 1] = { "PADDRIGHT", M.Name(d), mouse = false }
        end
        items[#items + 1] = { "PADRSTICK", L["Quests"] }
        items[#items + 1] = { "PAD2", L["Back"] }
    else
        items[#items + 1] = { "PADDUP", ns.KeyText("PADDDOWN") .. " " .. L["Choose"], mouse = false }
        if d then items[#items + 1] = { "PADDRIGHT", L["Open"], mouse = false } end
        items[#items + 1] = { "PADRSHOULDER", M.NextScopeName() }
        items[#items + 1] = { "PAD2", L["World map"] }
    end
    if not inside then
        local w = view:GetWidth() or 0
        local left = M.clear and M.clear.left or 0
        view.hint:SetWidth(math.max(w - 2 * M.EDGE - left - 230, 120))
        return ns.Hints(view.hint, items, M.Press)
    end
    -- in a dungeon the line is a small bar in the middle: as wide as its words, whichever way they are drawn
    local pad = ns.IsGamepadUI and ns.IsGamepadUI()
    view.hint:SetWidth(pad and 0 or 600)
    local line = ns.Hints(view.hint, items, M.Press)
    if not pad then
        local wide = 0
        for _, chip in ipairs(view.hint.hintChips or {}) do
            if chip:IsShown() then wide = wide + (chip:GetWidth() or 0) + 14 end
        end
        view.hint:SetWidth(math.max(wide - 14, 1))
    end
    return line
end

-- The log's panel over a map fw x fh placed at the art: down its right side (its left, over a giver's zone whose
-- flag is on the right), under the title; its lower half for the quest under the cursor
function M.PlacePanel(fw, fh, onLeft, top, bottom)
    local panel, side = view.panel, view.side
    local w = math.floor(math.max(M.SIDE, math.min(M.SIDE_MAX, fw * M.SIDE_SHARE, fw - 2 * M.EDGE)))
    side.w = w
    side.content:SetWidth(w)
    panel:ClearAllPoints()
    local at = onLeft and "LEFT" or "RIGHT"
    local dx = onLeft and M.EDGE or -M.EDGE
    panel:SetPoint("TOP" .. at, view.art, "TOP" .. at, dx, -top)
    panel:SetPoint("BOTTOM" .. at, view.art, "BOTTOM" .. at, dx, bottom)
    panel:SetWidth(w + 16)
    panel.onLeft = onLeft or nil
    view.detail.most = math.floor(math.max(fh - top - bottom, 200) * M.DETAIL)
    return w
end

-- Our "back" button and our line of buttons. The button is for the mouse (with the controller B backs out, and the
-- line says so). The line: in the list, at the window's bottom left, clear of the game's own; in a dungeon, a small
-- bar in the middle of the map's foot, just above the game's own, as the game lays its own over its map.
function M.PlaceBar(c, listing)
    view.back:ClearAllPoints()
    view.hint:ClearAllPoints()
    view.hintBack:ClearAllPoints()
    if view.hint.SetJustifyH then view.hint:SetJustifyH(listing and "LEFT" or "CENTER") end
    if listing then
        view.back:SetPoint("TOPLEFT", view, "TOPLEFT", M.EDGE + c.left, -5 - c.top)
        view.hint:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", M.EDGE + c.left, M.EDGE - 2 + c.bottom)
    else
        view.back:SetPoint("TOPLEFT", view.art, "TOPLEFT", M.EDGE + c.left, -M.EDGE - c.top)
        view.hint:SetPoint("BOTTOM", view.art, "BOTTOM", 0, M.EDGE + 6 + c.bottom)
        view.hintBack:SetPoint("TOPLEFT", view.hint, "TOPLEFT", -12, 6)
        view.hintBack:SetPoint("BOTTOMRIGHT", view.hint, "BOTTOMRIGHT", 12, -6)
    end
    ShowIf(view.hintBack, not listing)
    ShowIf(view.titleBack, not listing)
    ShowIf(view.back, not (ns.IsGamepadUI and ns.IsGamepadUI()))
end

-- The window: in the list, the list alone down the left, over the game's map; in a dungeon, over the whole screen,
-- its map as large as fits, with the dungeon log in a panel over it while it is on.
function M.Draw()
    if not (view and view:IsShown() and M.open) then return end
    local d = M.key and D.byKey[M.key]
    local listing = M.mode == "list"
    Spread(not listing)                                             -- (the whole screen in a dungeon)
    M.Cover(not listing)                                            -- (the game's map under ours: out of the cursor's way)
    if listing and M.tipped then Untip(); M.tipped, M.cursorAt = nil, nil end
    M.Keys()                                                        -- (the d-pad: the list's, or the game's cursor's)
    local okFit, err = pcall(M.Refit)                               -- (measuring the game's frames never stops ours)
    if not okFit then
        M.clearFailed = (M.clearFailed or 0) + 1
        M.clearError = tostring(err)
    end
    local c = M.clear or { top = 0, left = 0, bottom = 0, seen = {} }
    ShowIf(view.list, listing)
    ShowIf(view.bg, not listing)
    ShowIf(view.listBack, listing)
    ShowIf(view.foot, listing)
    ShowIf(view.dim, listing)
    ShowIf(view.pick, listing)
    ShowIf(view.pickHow, listing)
    view:EnableMouse(not listing)                                   -- (in the list the map beside it is the game's)
    view.back.label:SetText(listing and L["World map"] or M.mode == "giver" and d and M.Name(d) or L["Dungeons"])
    if M.mode ~= "giver" then view.flag:Hide(); view.area:Hide(); view.flagName:Hide(); view.where:Hide() end
    view.wayIn:Hide()
    for _, t in ipairs(view.explored) do t:Hide() end               -- (a giver's zone lays them again)
    for _, m in pairs(view.bossMarks) do m:Hide() end               -- (a dungeon's map lays them again)
    view.bossName:Hide()
    if listing then                                                 -- the list alone: no map until one is chosen
        view.pick:SetText(d and M.Name(d) or "")
        local pad = ns.IsGamepadUI and ns.IsGamepadUI()
        view.pickHow:SetText(d and pad and (ns.KeyText("PADDRIGHT") .. " " .. L["Open"]) or "")
        M.PlaceBar(c, true)
        M.DrawList()
        M.DrawSide(nil)
        view.art:Hide()
        view.prev:Hide()
        view.next:Hide()
        view.title:SetText("")
        view.credit:SetText("")
        M.DrawHints(d)
        return
    end
    -- the map as large as fits, its shape kept (never cut: the artist's watermark and credits stay whole);
    -- everything else laid over it: the title, our buttons, the log
    local w, h = view:GetWidth() or 0, view:GetHeight() or 0
    local fw = math.max(math.min(w, h * M.RATIO), 1)
    local fh = fw / M.RATIO
    view.art:ClearAllPoints()
    view.art:SetSize(fw, fh)
    view.art:SetPoint("CENTER", view, "CENTER", 0, 0)
    view.title:ClearAllPoints()
    view.title:SetPoint("TOP", view.art, "TOP", 0, -M.EDGE - 4 - c.top)
    M.PlaceBar(c, false)
    if not d then
        M.DrawSide(nil)
        view.art:Hide()
        view.prev:Hide()
        view.next:Hide()
        view.title:SetText("")
        view.titleBack:Hide()
        view.credit:SetText("")
        M.DrawHints(nil)
        return
    end
    local floor = d.floors[M.floor] or d.floors[1]
    view.art:Show()
    local q = M.mode == "giver" and M.giver
    M.PlacePanel(fw, fh, q and type(q.x) == "number" and q.x > 0.55,   -- (not over a giver's flag)
        M.BAR + M.EDGE + c.top, M.EDGE + M.HINT + 14 + c.bottom)       -- (above the bar of buttons)
    M.DrawSide(d)
    if M.mode == "giver" then
        M.DrawGiver(fw, fh)
        view.prev:Hide()
        view.next:Hide()
        M.DrawHints(d)
        return
    end
    if floor.art then
        for _, t in ipairs(view.tiles) do t:Hide() end
        local lhalf, rhalf = view.halves[1], view.halves[2]
        lhalf:ClearAllPoints()
        lhalf:SetPoint("TOPLEFT", view.art, "TOPLEFT", 0, 0)
        lhalf:SetSize(fw * 2 / 3, fh)
        lhalf:SetTexture(M.ART .. floor.art .. "a")
        rhalf:ClearAllPoints()
        rhalf:SetPoint("TOPLEFT", view.art, "TOPLEFT", fw * 2 / 3, 0)
        rhalf:SetSize(fw / 3, fh)
        rhalf:SetTexture(M.ART .. floor.art .. "b")
        lhalf:Show()
        rhalf:Show()
    else
        for _, t in ipairs(view.halves) do t:Hide() end
        local s = fw / M.TILE_W * M.TILE
        for i, t in ipairs(view.tiles) do
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", view.art, "TOPLEFT", ((i - 1) % 4) * s, -math.floor((i - 1) / 4) * s)
            t:SetSize(s, s)
            t:SetTexture(floor.tiles[i])
            t:Show()
        end
    end
    view.title:SetText(M.Title(d, M.floor))
    view.credit:SetText(M.Credit(d))
    M.DrawBossMarks(d, fw, fh)
    local many = #d.floors > 1 and not listing
    ShowIf(view.prev, many)
    ShowIf(view.next, many)
    if many then
        local tw = math.min(view.title:GetStringWidth() or 200, math.max(fw - 60, 100))
        view.prev:ClearAllPoints()
        view.prev:SetPoint("RIGHT", view.title, "CENTER", -(tw / 2 + 10), 0)
        view.next:ClearAllPoints()
        view.next:SetPoint("LEFT", view.title, "CENTER", tw / 2 + 10, 0)
    end
    M.DrawHints(d)
end

-- A zone's map as the game draws it, in tiles: { tiles, cols, w, tile } (nil when the game gives no picture)
function M.ZoneArt(map)
    local okA, art = Call(C_Map and C_Map.GetMapArtLayerTextures, map, 1)
    if not (okA and type(art) == "table" and #art > 0) then return nil end
    local okL, layers = Call(C_Map and C_Map.GetMapArtLayers, map)
    local layer = okL and type(layers) == "table" and layers[1] or nil
    local w = layer and tonumber(ns.Plain(layer.layerWidth)) or M.TILE_W
    local tile = layer and tonumber(ns.Plain(layer.tileWidth)) or M.TILE
    if w <= 0 or tile <= 0 then w, tile = M.TILE_W, M.TILE end
    local tileH = layer and tonumber(ns.Plain(layer.tileHeight)) or tile
    if tileH <= 0 then tileH = tile end
    return { tiles = art, cols = math.ceil(w / tile), w = w, tile = tile, tileH = tileH }
end

-- One tile's worth of an explored part, across or down: how much of it is picture, and the size of its file (the
-- last tile is cut short, in a file of the next power of two)
local function Piece(total, tile, i, count)
    if i < count then return tile, tile end
    local picture = total % tile
    if picture == 0 then picture = tile end
    local file = 16
    while file < picture do file = file * 2 end
    return picture, file
end

-- The parts of a zone you have explored, laid over its map as the game lays them on its own: the map's tiles alone
-- are the blank parchment of a zone never visited. The game says which parts are yours (C_MapExplorationInfo); those
-- it only lights under the mouse are left out. scale: ours to a point of the map's picture. Returns the pieces laid.
function M.Explored(map, zone, scale)
    local C = _G.C_MapExplorationInfo
    local ok, list = Call(C and C.GetExploredMapTextures, map)
    local n = 0
    for _, part in ipairs(ok and type(list) == "table" and list or {}) do
        local w, h = tonumber(ns.Plain(part.textureWidth)), tonumber(ns.Plain(part.textureHeight))
        local x, y = tonumber(ns.Plain(part.offsetX)), tonumber(ns.Plain(part.offsetY))
        local files = part.fileDataIDs
        if w and h and x and y and w > 0 and h > 0 and type(files) == "table" and not ns.Yes(part.isShownByMouseOver) then
            local across, down = math.ceil(w / zone.tile), math.ceil(h / zone.tileH)
            for row = 1, down do
                local ph, fileH = Piece(h, zone.tileH, row, down)
                for col = 1, across do
                    local pw, fileW = Piece(w, zone.tile, col, across)
                    local file = files[(row - 1) * across + col]
                    if file then
                        n = n + 1
                        local t = view.explored[n]
                        if not t then
                            t = view.art:CreateTexture(nil, "ARTWORK")
                            if t.SetDrawLayer then t:SetDrawLayer("ARTWORK", 2) end     -- (over the map's tiles,
                            view.explored[n] = t                                        -- under the flag)
                        end
                        t:ClearAllPoints()
                        t:SetPoint("TOPLEFT", view.art, "TOPLEFT", (x + zone.tile * (col - 1)) * scale,
                            -(y + zone.tileH * (row - 1)) * scale)
                        t:SetSize(pw * scale, ph * scale)
                        t:SetTexture(file)
                        t:SetTexCoord(0, pw / fileW, 0, ph / fileH)
                        t:Show()
                    end
                end
            end
        end
    end
    M.explored = n
    return n
end

-- Where a quest's giver stands: the zone's map, a red flag on the giver (when the spot is known: the game's map
-- shows it, you were offered it there, or the table has it), the giver's name beside it; a ring around the part of
-- the zone the giver is in when only that is known; over the map, who and where in words
function M.DrawGiver(fw, fh)
    local q = M.giver
    local d = M.key and D.byKey[M.key]
    if q and d and M.Q then                                         -- as the log has it now (the game's map answers
        local list = M.LogOn() and M.quests or M.Q.For(d)           -- a moment after its zone is asked for)
        for _, o in ipairs(list and list.open or {}) do
            if o.id == q.id and (o.map or o.zone) then q = o; M.giver = o; break end
        end
    end
    local map = q and (q.map or q.zone)
    local zone = M.ZoneArt(map)
    for _, t in ipairs(view.halves) do t:Hide() end
    for _, t in ipairs(view.tiles) do t:Hide() end
    if zone then
        local s = fw / zone.w * zone.tile
        for i, file in ipairs(zone.tiles) do
            local t = view.tiles[i]
            if not t then
                t = view.art:CreateTexture(nil, "ARTWORK")
                view.tiles[i] = t
            end
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", view.art, "TOPLEFT", ((i - 1) % zone.cols) * s, -math.floor((i - 1) / zone.cols) * s)
            t:SetSize(s, s)
            t:SetTexture(file)
            t:Show()
        end
        M.Explored(map, zone, fw / zone.w)
    end
    if q and q.zoneOf then return M.DrawZone(q, fw, fh) end
    local spot = q and q.map and q.x and q.y and true or false
    local exact = spot and not q.near
    ShowIf(view.flag, exact)
    ShowIf(view.area, spot and q.near)
    ShowIf(view.flagName, spot and q.npc)
    view.flagName:ClearAllPoints()
    if exact then
        view.flag:ClearAllPoints()                                  -- (the foot of its pole on the giver)
        view.flag:SetPoint("BOTTOM", view.art, "TOPLEFT", q.x * fw, -q.y * fh)
        view.flagName:SetPoint("LEFT", view.flag, "RIGHT", -6, 4)
        view.flagName:SetText(q.npc or "")
    elseif spot then
        local size = math.max(fw * M.AREA_SHARE, M.FLAG_SIZE)
        view.area:ClearAllPoints()
        view.area:SetPoint("CENTER", view.art, "TOPLEFT", q.x * fw, -q.y * fh)
        view.area:SetSize(size, size)
        if q.y > M.LOW then                                         -- (under it the buttons would cover it)
            view.flagName:SetPoint("BOTTOM", view.area, "TOP", 0, -2)
        else
            view.flagName:SetPoint("TOP", view.area, "BOTTOM", 0, 2)
        end
        view.flagName:SetText(q.npc and L["%s is around here"]:format(q.npc) or "")
    end
    if spot and q.y > M.LOW and q.x > 0.25 and q.x < 0.75 then       -- our bar of buttons off the giver
        view.hint:ClearAllPoints()
        view.hint:SetPoint("TOP", view.title, "BOTTOM", 0, -16)
    end
    local lost = q and not spot and q.npc and not q.item
    ShowIf(view.where, lost)
    local place = lost and (q.at or M.MapName(map))
    view.where:SetText(not lost and "" or place and L["Look for %s in %s"]:format(q.npc, place)
        or L["Where %s stands is not known yet"]:format(q.npc))
    local half = M.LogOn() and (view.side.w + 16) / 2 or 0            -- (in the part of the map the log leaves)
    view.where:ClearAllPoints()
    view.where:SetPoint("BOTTOM", view.art, "BOTTOM", view.panel.onLeft and half or -half,
        M.EDGE + M.HINT + 20 + (M.clear and M.clear.bottom or 0))
    view.title:SetText(q and M.Q.Where(q, q.chain and q.chain.step == 1) or "")
    view.credit:SetText("")
end

-- The dungeon's own zone (drawn as a giver's is: its map, what you explored of it): its way in marked with the game's
-- dungeon icon, where the game or your play knows it
function M.DrawZone(q, fw, fh)
    view.flag:Hide()
    view.area:Hide()
    view.where:Hide()
    local spot = q.x and q.y
    ShowIf(view.wayIn, spot)
    ShowIf(view.flagName, spot)
    if spot then
        view.wayIn:ClearAllPoints()
        view.wayIn:SetPoint("CENTER", view.art, "TOPLEFT", q.x * fw, -q.y * fh)
        view.flagName:ClearAllPoints()
        view.flagName:SetPoint("LEFT", view.wayIn, "RIGHT", 2, 0)
        view.flagName:SetText(M.Name(q.zoneOf))
        if q.y > M.LOW and q.x > 0.25 and q.x < 0.75 then           -- our bar of buttons off the way in
            view.hint:ClearAllPoints()
            view.hint:SetPoint("TOP", view.title, "BOTTOM", 0, -16)
        end
    end
    view.title:SetText(M.MapName(q.map) or "")
    view.credit:SetText("")
end

-- The zone a dungeon lies in, as a giver's zone is shown: the one whose way in is known (the game's or yours), else
-- its first. Nil for a dungeon of no zone.
function M.HomeZone(d)
    for _, zone in ipairs(d and d.zones or {}) do
        for _, w in ipairs(M.Ways(zone)) do
            if w.d == d then return { map = zone, x = w.x, y = w.y, zoneOf = d } end
        end
    end
    local zone = d and d.zones and d.zones[1]
    return zone and { map = zone, zoneOf = d } or nil
end

function M.ShowZone()
    local d = M.Shown() and M.key and D.byKey[M.key]
    local z = d and M.HomeZone(d)
    if not z then return false end
    M.mode, M.giver, M.shownQuest = "giver", z, nil
    M.Draw()
    M.Aim()
    ns.Note("dungeon map: %s's zone %d", d.key, z.map)
    return true
end

function M.ZoneShown() return M.Shown() and M.mode == "giver" and M.giver and M.giver.zoneOf and true or false end

-- A quest of the log selected: its giver shown with a flag on the giver's zone, or the zone and the part of it to
-- look in where the spot is not known. Yours is tracked with the game's quest tracking too; one not taken (or done:
-- for a friend) gets a waypoint. A giver inside the dungeon: the dungeon's map stays.
function M.ShowQuest(q)
    if not (q and M.Shown() and M.key and M.Q) then return false end
    local who = M.Q.Giver(q, M.quests)
    M.Q.Mark(q.mine and q or who)
    M.Q.marked, M.focusKey, M.shownQuest = q.id, q.final or q.id, q.id
    if not who.inside and (who.map or who.zone) then
        M.mode, M.giver = "giver", who
    else
        M.mode, M.giver = "dungeon", nil
    end
    M.Draw()
    M.Aim()
    ns.Note("dungeon quests: showing %s (%d) %s", tostring(q.title), q.id, M.mode)
    return true
end

-- Would A on this quest take its pin off the map? When it is the one shown, not yours (yours is tracked, no pin),
-- and the game's waypoint is on its giver
function M.Lifts(q)
    if not (q and not q.mine and M.Q and M.mode == "giver" and M.shownQuest == q.id) then return false end
    return M.Q.Pinned(M.Q.Giver(q, M.quests))
end

-- A (or a click) on a quest: shown, its pin set; pressed again, the pin taken off (the game's own gamepad map gives no
-- way to clear one)
function M.PressQuest(q)
    if not (M.Shown() and M.Lifts(q) and M.Q.Unpin()) then return M.ShowQuest(q) end
    M.Draw()
    M.Aim()
    ns.Note("dungeon quests: pin taken off %s (%d)", tostring(q.title), q.id)
    return true
end

-- Drawn again a moment later (the quest log changing many times at once is drawn once)
function M.Later()
    if M.laterAsked then return end
    M.laterAsked = true
    local function Again()
        M.laterAsked = nil
        if M.Shown() then M.Draw() end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.3, ns.Protect(Again)) else Again() end
end

---------------------------------------------------------------------------
-- Opening it: the list, a dungeon, backing out
---------------------------------------------------------------------------
function M.Shown() return view ~= nil and view:IsShown() and M.open == true end

local function Opening(why)
    if not view and not Build() then return false end
    local fresh = not M.Shown()
    if fresh then
        M.mapID = MapID()
        M.open = true
        M.opens[why or "?"] = (M.opens[why or "?"] or 0) + 1
    end
    M.why = why
    Raise()
    view:Show()
    crumb:Hide()
    return true
end

local function Opened(why)
    M.Draw()
    M.Pins()
    M.Keys()
    ns.Note("dungeon map: %s %s floor %d (%s), on world map %s", tostring(M.mode), tostring(M.key), M.floor or 0,
        tostring(why), tostring(M.mapID))
end

-- A dungeon's map, in the dungeon (from inside it, an icon at its way in, or the game's own list)
function M.Show(key, floor, why)
    local d = D.byKey[key]
    if not d or not Opening(why) then return false end
    M.key, M.last, M.mode = key, key, "dungeon"
    M.floor = (floor and d.floors[floor]) and floor or 1
    Opened(why)
    M.Aim()
    return true
end

-- The list (from the world map: LB or our button): on the dungeon you are in, in it; else on the one looked at last
-- when it is one of this place's, else the place's first
function M.Open(why)
    if M.Shown() or not M.running or not ns.MapOpen() then return false end
    local here = M.Here()
    if here then return M.Show(here.key, M.FloorFor(here, true), why) end
    if not Opening(why) then return false end
    local rows = M.Rows(M.mapID)
    local d
    for _, r in ipairs(rows) do
        if r.dungeon and (r.dungeon.key == M.last or not d) then d = r.dungeon end
        if d and d.key == M.last then break end
    end
    M.mode, M.listAt, M.listTop, M.follow = "list", nil, 1, true
    M.key = d and d.key or nil
    M.floor = d and M.FloorFor(d, false) or 1
    Opened(why)
    return true
end

-- In the list: into the chosen dungeon, its map and its log (its quests, then its bosses), until you back out
function M.Enter()
    if not (M.Shown() and M.mode == "list" and M.key) then return false end
    M.mode, M.last = "dungeon", M.key
    M.View().log = true                                             -- (a dungeon opens with its quests showing)
    M.Draw()
    M.Aim()
    ns.Note("dungeon map: into %s", M.key)
    return true
end

-- Back one level: from a dungeon to the list, from the list to the world map (as the game left it)
function M.BackOut(why)
    if not M.Shown() then return false end
    if M.mode == "giver" and not M.ZoneShown() then                 -- (from a giver's zone: the dungeon's map again)
        M.mode, M.giver = "dungeon", nil
        M.Draw()
        M.Aim()
        return true
    end
    -- from the dungeon you are in: the zone it lies in (the game's map shows no zone in there); from one chosen in
    -- the list, the list (the game's map beside it already shows the zone)
    if M.mode == "dungeon" and M.Here() and M.Here().key == M.key and M.ShowZone() then return true end
    if M.ZoneShown() then                                           -- (from its zone: the list. The game's map is
        M.mode, M.giver, M.follow = "list", nil, true               -- never moved by us: SetMapID from an addon runs
        M.Draw()                                                    -- the map's whole refresh in our name, and the
        return true                                                 -- game then refused its own gamepad bar)
    end
    if M.mode == "dungeon" then
        M.mode, M.follow = "list", true
        M.Draw()
        return true
    end
    M.Close(why)
    return true
end

function M.Close(why)
    if not M.Shown() then return end
    view:Hide()
    M.open, M.key, M.why, M.mode, M.listAt, M.listTop, M.giver = false, nil, nil, nil, nil, nil, nil
    Untip()
    M.Cover(false)
    M.tipped, M.cursorAt, M.walkAt = nil, nil, nil
    if M.running and ns.MapOpen() and crumb then crumb:Show() end
    M.Pins()
    M.Keys()
    ns.Note("dungeon map closed: %s; the world map shows %s", tostring(why), M.MapChain())
end

-- What the world map shows: its number, its kind, the map above it (0: none, so the game's Back has nowhere to go)
-- and whether it has a picture
function M.MapChain()
    local id = MapID()
    local info = Info(id)
    if not info then return ("map %s (unknown to the game)"):format(tostring(id)) end
    local okA, art = Call(C_Map.GetMapArtLayerTextures, id, 1)
    return ("map %s (kind %s, above it %s, picture %s)"):format(tostring(id), tostring(ns.Plain(info.mapType)),
        tostring(ns.Plain(info.parentMapID)), tostring(okA and type(art) == "table" and #art > 0))
end

---------------------------------------------------------------------------
-- Floors and wings
---------------------------------------------------------------------------
-- The wings of a place, in the order of its floors: { { name, floors = { i, ... } } }; one wing when it has none
function M.Wings(d)
    if d.wingList then return d.wingList end
    local out, by = {}, {}
    for i, f in ipairs(d.floors) do
        local name = f.wing or ""
        local w = by[name]
        if not w then
            w = { name = f.wing, floors = {} }
            by[name] = w
            out[#out + 1] = w
        end
        w.floors[#w.floors + 1] = i
    end
    d.wingList = out
    return out
end

local function WingOf(d, floor)
    for wi, w in ipairs(M.Wings(d)) do
        for j, i in ipairs(w.floors) do
            if i == floor then return wi, j end
        end
    end
    return 1, 1
end

-- The next floor (+1) or the one before (-1); a floor picked by hand inside the dungeon is kept for that part of it
function M.Step(delta)
    if not (M.Shown() and M.key) then return false end
    local d = D.byKey[M.key]
    if M.ZoneShown() and delta < 0 then return false end            -- (the zone is left of the first floor)
    if M.mode == "dungeon" and delta < 0 and M.floor == 1 then return M.ShowZone() end
    local was = M.mode == "giver"                                   -- (the wheel over a giver's zone: the dungeon's)
    if was then M.mode, M.giver = "dungeon", nil end
    local floor = ns.Clamp(M.floor + delta, 1, #d.floors)
    if floor == M.floor then
        if was then M.Draw() end
        return was
    end
    M.floor = floor
    local wing = M.Wings(d)[(WingOf(d, floor))]
    if wing.name then
        M.wingFloor[d.key] = M.wingFloor[d.key] or {}
        M.wingFloor[d.key][wing.name] = floor
    end
    local kept = Kept(d.key)
    if kept then
        kept.last = floor
        local here = M.Here()
        local part = here == d and Part()
        if part then
            local n = 0
            for _ in pairs(kept.subzones) do n = n + 1 end
            if kept.subzones[part] or n < M.SUBZONES then kept.subzones[part] = floor end
        end
    end
    M.Draw()
    return true
end

-- Up and down: the floors of the wing you look at (a wing of one floor: every floor of the place)
function M.Floor(delta)
    if not (M.Shown() and M.key) then return false end
    local d = D.byKey[M.key]
    local wi, j = WingOf(d, M.floor)
    local w = M.Wings(d)[wi]
    if #w.floors < 2 then return M.Step(delta) end
    return M.Step(w.floors[ns.Clamp(j + delta, 1, #w.floors)] - M.floor)
end

-- Left and right: the place's wings (Scarlet Monastery's, Dire Maul's), each on the floor last looked at in it; a
-- place of one wing: its floors
function M.Wing(delta)
    if not (M.Shown() and M.key) then return false end
    local d = D.byKey[M.key]
    local wings = M.Wings(d)
    if #wings < 2 then return M.Step(delta) end
    local wi = WingOf(d, M.floor)
    local to = wings[ns.Clamp(wi + delta, 1, #wings)]
    if to == wings[wi] then return false end
    local kept = M.wingFloor[d.key] and M.wingFloor[d.key][to.name]
    return M.Step((kept or to.floors[1]) - M.floor)
end

---------------------------------------------------------------------------
-- The list: choosing, its reach, the log
---------------------------------------------------------------------------
-- A dungeon of the list chosen (the d-pad, one at a time); clicked with the mouse, straight into it
function M.Choose(at, enter)
    local r = M.rows and M.rows[at]
    if not (r and r.dungeon) then return false end
    M.listAt, M.key, M.follow = at, r.dungeon.key, true
    M.floor = M.FloorFor(r.dungeon, M.Here() == r.dungeon)
    if enter then
        M.mode, M.last = "dungeon", M.key
    end
    M.Draw()
    return true
end

function M.Pick(delta)
    local rows = M.rows or {}
    local i = (M.listAt or 0) + delta
    while rows[i] and not rows[i].dungeon do i = i + delta end
    if not rows[i] then return false end
    return M.Choose(i)
end

-- RB in the list: this zone, its continent, all of them, and round again (kept)
function M.NextScope()
    if not (M.Shown() and M.mode == "list") then return false end
    local v = M.View()
    v.scope = M.NEXT_SCOPE[v.scope] or "level"
    M.listAt, M.listTop, M.follow = nil, 1, true
    local rows = M.Rows(M.mapID)
    local still = false
    for _, r in ipairs(rows) do
        if r.dungeon and r.dungeon.key == M.key then still = true end
    end
    if not still then                                           -- (the chosen one is not in the new list: its first)
        M.key = nil
        for _, r in ipairs(rows) do
            if r.dungeon then M.key = r.dungeon.key; break end
        end
        local d = M.key and D.byKey[M.key]
        M.floor = d and M.FloorFor(d, false) or 1
    end
    M.Draw()
    return true
end

-- X: the dungeon log shown or hidden (kept)
-- The right stick's click in a dungeon: the log's panel over the map shown or hidden (kept). The game's cursor
-- follows: onto the log's first quest as it shows, onto the floor arrows as it hides (none: left where it is)
function M.ToggleLog()
    if not (M.Shown() and (M.mode == "dungeon" or M.mode == "giver")) then return false end
    local v = M.View()
    v.log = not M.LogOn()
    M.Draw()
    M.Aim()
    return true
end

-- RB in a dungeon: the next of its quests marked on the game's map
-- RB in a dungeon or a giver's zone: the next quest of its log shown (M.ShowQuest), round the list
function M.MarkNext()
    if not (M.Shown() and (M.mode == "dungeon" or M.mode == "giver") and M.key and M.Q) then return false end
    local list = M.Q.Showable(M.quests or M.Q.For(D.byKey[M.key]))
    if #list == 0 then return false end
    local at = 0
    for i, q in ipairs(list) do
        if q.id == M.Q.marked then at = i end
    end
    return M.ShowQuest(list[at % #list + 1])
end

---------------------------------------------------------------------------
-- The controller
---------------------------------------------------------------------------
-- While the world map is open: LB opens ours; while ours is open, ours are the d-pad, LB, RB, B, the right stick
-- and Escape. Taken by key bindings of our own (ns.PadKeys) and watched besides (ns.KeyHeld): the game's own window
-- navigation may come before an addon's bindings (a fight clears them too). A press is taken once per hold, from
-- whichever hears it first: the watch sees it go down, the binding is told as it comes up (a button's click), so
-- one press is heard twice, and was taken twice (LB opened ours and shut it; R3 showed the log and hid it again).
function M.Pad(key, how)
    local now = Now()
    if how ~= "mouse" then
        if M.taken[key] then                                        -- (this hold's press: taken already)
            M.repeats = (M.repeats or 0) + 1
            return false
        end
        local up = M.letGo[key]
        if how == "binding" and up and now - up < M.ECHO then       -- (that press again, told as it came up)
            M.repeats = (M.repeats or 0) + 1
            return false
        end
        if how == "held" or ns.KeyHeld(key) then M.taken[key] = true end   -- (let go of: the watch clears it)
    end
    if how ~= "mouse" and M.GameBusy() then                         -- (a menu of the game's is open: the pad is its)
        M.yields = (M.yields or 0) + 1
        M.Keys()
        return false
    end
    M.heardKeys[how] = (M.heardKeys[how] or 0) + 1
    if how ~= "mouse" then M.byKey[key] = (M.byKey[key] or 0) + 1 end
    if key == "PADLSHOULDER" or key == "PADRSHOULDER" then M.shoulderAt = Now() end
    if not M.Shown() then
        if key == M.OPEN_KEY then return M.Open(how == "mouse" and "button" or "key") end
        return false
    end
    if key == "PAD2" or key == "ESCAPE" then return M.BackOut(how == "mouse" and "button" or key) end
    if key == M.OPEN_KEY then M.Close(how == "mouse" and "button" or "LB"); return true end
    if key == "PADRSTICK" then return M.ToggleLog() end
    if key == "PADRSTICKUP" then M.ScrollSide(1); return true end
    if key == "PADRSTICKDOWN" then M.ScrollSide(-1); return true end
    if M.mode == "list" then
        if key == "PADDUP" then return M.Pick(-1)
        elseif key == "PADDDOWN" then return M.Pick(1)
        elseif key == "PADDRIGHT" then return M.Enter()
        elseif key == "PADRSHOULDER" then return M.NextScope()
        end
        return false
    end
    if key == "PADRSHOULDER" then return M.MarkNext() end
    if key == "PADDUP" then return M.Walk(-1) end
    if key == "PADDDOWN" then return M.Walk(1) end
    if key == "PADDLEFT" or key == "PADRSTICKLEFT" then return M.Step(-1) end    -- (over a giver's zone: the
    if key == "PADDRIGHT" or key == "PADRSTICKRIGHT" then return M.Step(1) end   -- dungeon's map again)
    return false
end

function M.Press(key) return M.Pad(key, "mouse") end

-- The bindings as things stand: ours while ours is open; the one that opens it while the world map is open with the
-- controller (both take Y: the one let go first)
function M.Keys()
    if not ns.PadKeys then return end
    if not M.keys then
        M.keys = ns.PadKeys("DungeonMaps", M.KEYS, function(key) M.Pad(key, "binding") end)
        M.openKeys = ns.PadKeys("DungeonMapsOpen", { M.OPEN_KEY }, function(key) M.Pad(key, "binding") end)
    end
    local open = M.running and ns.MapOpen()
    M.busy = open and M.GameBusy() or nil
    if M.busy and M.busy ~= M.lastBusy then
        M.lastBusy = M.busy
        M.busyTimes = (M.busyTimes or 0) + 1
        ns.Note("dungeon maps: the pad given to the game (%s)", M.busy)
    end
    if not M.busy then M.lastBusy = nil end
    if M.busy then                                                  -- a menu or window of the game's has the pad
        M.keys:Set(false)
        M.openKeys:Set(false)
    elseif M.Shown() and open then
        M.openKeys:Set(false)
        M.keys:Set(true)
    else
        M.keys:Set(false)
        M.openKeys:Set(open and ns.IsGamepadUI() and true or false)
    end
end

-- The pad's buttons as the device has them, read once a frame: a second look, for a press neither the binding nor
-- the key's state tells of (nil where the game does not say)
function M.Device()
    local G = C_GamePad
    if not (G and G.GetDeviceMappedState and G.ButtonBindingToIndex) then return nil end
    local ok, state = pcall(G.GetDeviceMappedState)
    local buttons = ok and type(state) == "table" and state.buttons
    return type(buttons) == "table" and buttons or nil
end

function M.Down(key, buttons)
    if ns.KeyHeld(key) then return true end
    if not buttons then return false end
    local i = M.padIndex[key]
    if i == nil then
        local ok, n = pcall(C_GamePad.ButtonBindingToIndex, key)
        i = ok and type(n) == "number" and n or false                -- (a stick's direction, Escape: not a button)
        M.padIndex[key] = i
    end
    return i and buttons[i + 1] == true or false
end

-- Each frame while the world map is open: a press our binding did not hear (the game's navigation kept it, or a
-- fight cleared the bindings) is taken as seen held
function M.WatchKeys()
    local busy = M.GameBusy()
    if M.shoulderAt and Now() - M.shoulderAt < 0.5 and busy then     -- (a menu of the game's opened with our LB/RB)
        M.shoulderAt = nil
        M.heard.shoulderClash = (M.heard.shoulderClash or 0) + 1
        M.heard.shoulderWhat = busy
    end
    if (busy and true) ~= (M.busy and true) then M.Keys() end      -- (given to the game, or back to us)
    local shown = M.Shown()
    local buttons = M.Device()
    for _, key in ipairs(M.WATCH) do
        local down = M.Down(key, buttons)
        local ours = shown or key == M.OPEN_KEY
        if down and not M.held[key] and not M.taken[key] and not busy and ours then
            M.Pad(key, "held")
        end
        if not down and M.taken[key] then M.taken[key], M.letGo[key] = nil, Now() end
        M.held[key] = down
    end
end

-- Is a menu or a window of the game's open, wanting the pad (its name), or nil? Looked at as each key comes in
-- and every frame while the world map is open: the game's menus (a quest's Untrack / Focus / Share / Abandon, the
-- path's lists), its drop-down lists and pop-ups, our own questions, and the game's cursor on anything that is
-- neither the world map nor ours. While one is, ours takes no button at all. The game's cursor counts only in the
-- list (or with ours shut): in a dungeon it may drift onto the game's own bars, which is no menu, and ours keeps its
-- buttons (taking them away left the window deaf, with no way out but the mouse).
M.GAME_POPUPS = { "DropDownList1", "DropDownList2", "StaticPopup1", "StaticPopup2", "StaticPopup3", "StaticPopup4",
                  "GameMenuFrame" }
M.MENU_STRATA = { DIALOG = true, FULLSCREEN = true, FULLSCREEN_DIALOG = true, TOOLTIP = true }   -- (menus, pop-ups)
local function Within(f, root)
    for _ = 1, 40 do
        if type(f) ~= "table" then return false end
        if f == root then return true end
        local ok, parent = Call(f.GetParent, f)
        f = ok and parent or nil
    end
    return false
end

function M.Popup(f)
    for _, name in ipairs(M.GAME_POPUPS) do
        if f == _G[name] then return true end
    end
    return false
end

function M.GameBusy()
    local man = MenuManager()
    if man then
        local ok, any = Call(man.IsAnyMenuOpen, man)
        if ok and ns.Yes(any) then return "a menu" end
        local okO, open = Call(man.GetOpenMenu, man)
        if okO and type(open) == "table" then return "a menu" end
    end
    if type(M.PathMenuOpen()) == "number" then return "the path's list" end
    for _, name in ipairs(M.GAME_POPUPS) do
        if Shown(_G[name]) then return name end
    end
    if ns.Dialog and ns.Dialog.visible then return "a question of ours" end
    local nav = rawget(_G, "SmartNavigation")
    if type(nav) == "table" and not (M.Shown() and M.mode ~= "list") then
        local ok, b = Call(nav.GetCurrentButton, nav)
        if ok and type(b) == "table" then
            local okV, visible = Call(b.IsVisible, b)
            local okS, strata = Call(b.GetFrameStrata, b)
            if okV and visible == true and okS and M.MENU_STRATA[strata] and not Within(b, _G.WorldMapFrame)
                    and not (view and Within(b, view)) then
                return "the game's cursor on a window of its own"
            end
        end
    end
    return nil
end

---------------------------------------------------------------------------
-- The game's cursor over ours
---------------------------------------------------------------------------
-- In a dungeon the d-pad is ours: it picks the rows of the log (M.Walk). The game's cursor (SmartNavigation, its
-- own navigation of its windows) is what presses A, so it is put on the row picked, with the call the game made for
-- addons (SetTargetButtonForFrame). The map's picture under ours, hidden while ours covers it, is kept out of its
-- reach (SmartNavigation_MarkFrameIgnored; given back with SmartNavigation_ClearIgnoreStatus). The game's map is
-- not changed: those calls only tell the cursor where to go. Nothing of it in a fight.
local function Nav()
    local nav = rawget(_G, "SmartNavigation")
    return type(nav) == "table" and nav or nil
end

-- What of ours the game's cursor is on: the button and its kind ("quest", "drop", "floor"), or nil
function M.CursorOn()
    local nav = Nav()
    if not (nav and view) then return nil end
    local ok, b = Call(nav.GetCurrentButton, nav)
    if not (ok and type(b) == "table") then return nil end
    for _, mark in pairs(view.side.marks) do
        if b == mark then return b, "quest" end
    end
    for _, icon in pairs(view.side.loot) do
        if b == icon then return b, "drop" end
    end
    for _, row in pairs(view.side.bosses) do
        if b == row then return b, "boss" end
    end
    if b == view.side.fold then return b, "fold" end
    if b == view.prev or b == view.next then return b, "floor" end
    return nil
end

-- What of the game's map window ours covers in a dungeon (the whole screen): its picture, its path, its round
-- buttons and its quest log. Frames only, and only the map window's own.
function M.Under()
    local map, out = _G.WorldMapFrame, {}
    local function Add(f)
        if type(f) == "table" and type(f.GetObjectType) == "function" and f ~= view and Within(f, map) then
            out[#out + 1] = f
        end
    end
    if type(map) == "table" then
        Add(map.NavBar)
        for _, f in ipairs(type(map.overlayFrames) == "table" and map.overlayFrames or {}) do Add(f) end
    end
    Add(rawget(_G, "QuestMapFrame"))
    local canvas = Canvas()                                         -- (the picture last)
    if canvas then out[#out + 1] = canvas end
    return out
end

-- The game's map window under ours kept out of the cursor's reach while ours covers it (a dungeon, a giver's
-- zone), so the d-pad cannot walk under ours; given back as ours goes. Not in a fight (then given back after it).
function M.Cover(on)
    on = on and true or false
    if on == (M.covered or false) then return end
    if InCombatLockdown() then
        if not on then M.uncoverLater = true end
        return
    end
    local mark = rawget(_G, on and "SmartNavigation_MarkFrameIgnored" or "SmartNavigation_ClearIgnoreStatus")
    if type(mark) ~= "function" then return end
    local list = on and M.Under() or (M.coveredFrames or {})
    if #list == 0 then return end
    local done = 0
    for _, f in ipairs(list) do
        if pcall(mark, f) then done = done + 1 end
    end
    if done == 0 then return end
    M.covered, M.coveredFrames, M.uncoverLater = on, on and list or nil, nil
end

-- The game's cursor onto a button of ours; false when it cannot be told to
function M.Point(b)
    local nav, map = Nav(), _G.WorldMapFrame
    if not (b and nav and type(nav.SetTargetButtonForFrame) == "function" and type(map) == "table" and view)
            or InCombatLockdown() or not ns.IsGamepadUI() then
        return false
    end
    local ok = pcall(nav.SetTargetButtonForFrame, nav, map, b)
    M.aimed = (M.aimed or 0) + (ok and 1 or 0)
    return ok
end

-- The log's rows the d-pad goes through, top to bottom: its quests, then its bosses' drops
function M.Stops()
    local out = {}
    if not (view and M.LogOn()) then return out end
    for kind, set in pairs({ quest = view.side.marks, drop = view.side.loot, boss = view.side.bosses,
                             fold = { view.side.fold } }) do
        for _, b in pairs(set) do
            if b:IsShown() then out[#out + 1] = { b = b, kind = kind, at = b.at or 0, x = b.x or 0 } end
        end
    end
    table.sort(out, function(a, c)                                  -- (top to bottom, a line's left to right)
        if a.at ~= c.at then return a.at < c.at end
        return a.x < c.x
    end)
    return out
end

-- The d-pad's up and down in a dungeon: the next row picked (a quest told in full below, a drop's tooltip shown),
-- the list moved to keep it in view, and the game's cursor put on it
function M.Walk(delta)
    if not (M.Shown() and M.mode ~= "list") then return false end
    local stops = M.Stops()
    if #stops == 0 then return false end
    local at
    for n, stop in ipairs(stops) do
        if stop.b == M.walkAt then at = n; break end
        if not at and ((stop.kind == "quest" and not M.focusBoss and stop.b.key == M.focusKey)
                or (stop.kind == "boss" and stop.b.key == M.focusBoss)) then at = n end
    end
    local stop = stops[ns.Clamp((at or (delta > 0 and 0 or 2)) + delta, 1, #stops)]
    local b = stop.b
    M.walkAt, M.walkUntil, M.walkAgain = b, Now() + M.HOLD, nil
    if M.tipped then Untip(); M.tipped = nil end
    if stop.kind == "quest" then M.Focus(b.quest) end
    if stop.kind == "boss" then M.FocusBoss(b.boss) end
    M.SideTo(b.at or 0, b:GetHeight() or 16)
    M.Point(b)
    if stop.kind == "drop" then
        local enter = b:GetScript("OnEnter")
        if enter then enter(b); M.tipped = b end
    end
    return true
end

-- The cursor onto the quest picked, else the first of the log, else the first drop, else the next floor
function M.Aim()
    if not view then return false end
    local function First(list)
        local best
        for _, b in pairs(list) do
            if b:IsShown() and (not best or (b.at or 0) < (best.at or 0)) then best = b end
        end
        return best
    end
    local picked
    for _, b in pairs(view.side.marks) do
        if b:IsShown() and M.focusKey and not M.focusBoss and b.key == M.focusKey then picked = b end
    end
    for _, b in pairs(view.side.bosses) do
        if b:IsShown() and M.focusBoss and b.key == M.focusBoss then picked = b end
    end
    local to = picked or First(view.side.marks) or First(view.side.bosses) or First(view.side.loot)
        or (view.next:IsShown() and view.next) or nil
    M.walkAt = to
    return M.Point(to)
end

-- Each frame in a dungeon: a drop under the cursor shows its tooltip (as the mouse's does), and the log moves to
-- keep what the cursor is on in view
-- A frame in words for the report: its name, else its parents' ("UIParent > Bar > ?"), and its layer
function M.FrameWords(f)
    local parts = {}
    for _ = 1, 4 do
        if type(f) ~= "table" then break end
        local okN, name = Call(f.GetName, f)
        name = okN and ns.Plain(name)
        table.insert(parts, 1, type(name) == "string" and name or "?")
        if type(name) == "string" then break end
        local okP, parent = Call(f.GetParent, f)
        f = okP and parent or nil
    end
    return table.concat(parts, " > ")
end

function M.Cursor()
    local b, kind = M.CursorOn()
    if M.walkAt and Now() < (M.walkUntil or 0) and b ~= M.walkAt then   -- (just picked with the d-pad: kept there,
        if not M.walkAgain then M.walkAgain = true; M.Point(M.walkAt) end     -- whatever else moved the cursor)
        return
    end
    if not b then                                                   -- (off ours: where, for the report)
        local nav = Nav()
        local ok, at = Call(nav and nav.GetCurrentButton, nav)
        if ok and type(at) == "table" and at ~= M.awayAt then
            M.awayAt = at
            local okS, strata = Call(at.GetFrameStrata, at)
            M.cursorAway = ("%s (%s)"):format(M.FrameWords(at), okS and tostring(strata) or "?")
        end
    end
    if b ~= M.cursorAt then
        if M.tipped then Untip(); M.tipped = nil end
        M.cursorAt = b
        if b then M.cursorSeen, M.walkAt = kind, b end
        if kind == "drop" then
            local enter = b:GetScript("OnEnter")
            if enter then enter(b); M.tipped = b end
        end
        if kind == "quest" then M.Focus(b.quest) end                -- (the quest under it, in full below)
        if kind == "boss" then M.FocusBoss(b.boss) end
        if b and kind ~= "floor" then M.SideTo(b.at or 0, b:GetHeight() or 16) end
    end
end

---------------------------------------------------------------------------
-- The ways in: found by walking in, or told by the game; icons on the zone map (an option, off by default)
---------------------------------------------------------------------------
-- Where you stand outside: the map and where on it (shares of its width and height)
function M.Spot()
    local ok, inside = Call(IsInInstance)
    if ok and ns.Yes(inside) then return nil end
    local okM, map = Call(C_Map and C_Map.GetBestMapForUnit, "player")
    map = okM and ns.Plain(map)
    if type(map) ~= "number" then return nil end
    local okP, pos = Call(C_Map.GetPlayerMapPosition, map, "player")
    if not (okP and type(pos) == "table") then return nil end
    local okXY, x, y = Call(pos.GetXY, pos)
    x, y = okXY and Share(ns.Plain(x)), okXY and Share(ns.Plain(y))
    if not (x and y) then return nil end
    return map, x, y
end

local function ByFinder()
    for _, fn in ipairs({ _G.IsInLFGDungeon, _G.IsPartyLFG }) do
        local ok, yes = Call(fn)
        if ok and ns.Yes(yes) then return true end
    end
    return false
end

-- Arrived in a dungeon: where you stood as the loading screen came is its way in, when that was in its zone, a
-- moment ago, and you walked (the dungeon finder takes you from anywhere)
function M.Learn()
    local left = M.left
    M.left = nil
    local d = M.Here()
    if not (left and d) or Now() - left.at > M.WALK_IN or ByFinder() then return false end
    local fits = false
    for _, zone in ipairs(d.zones) do
        if zone == left.map then fits = true end
    end
    if not fits then return false end
    local all = ns.db and ns.db.dungeonEntrances
    if type(all) ~= "table" then return false end
    local ways = all[d.key] or {}
    for _, w in ipairs(ways) do
        if w.map == left.map and math.abs(w.x - left.x) < M.SAME_WAY and math.abs(w.y - left.y) < M.SAME_WAY then
            w.x, w.y = left.x, left.y
            all[d.key] = ways
            return true
        end
    end
    if #ways >= M.WAYS then table.remove(ways, 1) end
    ways[#ways + 1] = { map = left.map, x = left.x, y = left.y }
    all[d.key] = ways
    ns.Note("dungeon maps: the way into %s found, on map %d at %.3f, %.3f", d.key, left.map, left.x, left.y)
    return true
end

---------------------------------------------------------------------------
-- What this client tells an addon inside a dungeon (the debug report only, nothing drawn): whether you, your party
-- and the places bosses fell could ever be marked on ours honestly. Only on a floor that is the game's own picture
-- (the classic maps: Santiago Reyes's have no known space to put a position on), and only with plain positions.
---------------------------------------------------------------------------
M.INSIDE_LOOKS = 4             -- looks kept, the last ones
M.INSIDE_WAIT = 3              -- seconds after arriving before the first look (the game places you first)
M.PARTY = { "party1", "party2", "party3", "party4" }

local function Said(v)
    if ns.IsSecret(v) then return "secret" end
    return v == nil and "nothing" or "plain"
end

-- Where a unit is on a map, in words ("0.412, 0.630", "secret", "nothing", "refused")
local function OnMap(map, unit)
    local ok, pos = Call(C_Map and C_Map.GetPlayerMapPosition, map, unit)
    if not ok then return "refused" end
    if ns.IsSecret(pos) then return "secret" end
    if type(pos) ~= "table" then return "nothing" end
    local okXY, x, y = Call(pos.GetXY, pos)
    if not okXY then return "refused" end
    if ns.IsSecret(x) or ns.IsSecret(y) then return "secret" end
    if type(x) ~= "number" or type(y) ~= "number" then return "nothing" end
    return ("%.3f, %.3f"):format(x, y)
end

-- Which floor of a dungeon of ours is the game's own picture of a map (the same first tile), else nil and why
function M.SamePicture(d, map)
    local ok, art = Call(C_Map and C_Map.GetMapArtLayerTextures, map, 1)
    if not ok or ns.IsSecret(art) or type(art) ~= "table" then return nil, "no picture" end
    local first = ns.Plain(art[1])
    if first == nil then return nil, "no picture" end
    for i, f in ipairs(d and d.floors or {}) do
        if type(f.tiles) == "table" and f.tiles[1] == first then return i end
    end
    return nil, "a picture not ours (" .. tostring(first) .. ")"
end

function M.InsideLook(why)
    local ok, inside = Call(IsInInstance)
    if not (ok and ns.Yes(inside)) then return nil end
    local d = M.Here()
    local okI, name, _, _, _, _, _, _, id = Call(GetInstanceInfo)
    local parts = { ("%s: %s (instance %s, ours %s)"):format(why, tostring(okI and ns.Plain(name)),
        tostring(okI and ns.Plain(id)), d and d.key or "none") }
    local okB, map = Call(C_Map and C_Map.GetBestMapForUnit, "player")
    local at = okB and ns.Plain(map)
    if type(at) ~= "number" then
        parts[#parts + 1] = "its map " .. (okB and Said(map) or "refused")
    else
        local floor, other = M.SamePicture(d, at)
        parts[#parts + 1] = ("its map %d (%s)"):format(at, floor and ("our floor " .. floor .. ", the same picture") or other)
        parts[#parts + 1] = "you " .. OnMap(at, "player")
        local party = {}
        for _, unit in ipairs(M.PARTY) do
            local okE, there = Call(UnitExists, unit)
            if okE and ns.Yes(there) then party[#party + 1] = unit .. " " .. OnMap(at, unit) end
        end
        parts[#parts + 1] = "party " .. (#party > 0 and table.concat(party, ", ") or "none with you")
        local EJ = rawget(_G, "C_EncounterJournal")
        local okE, list = Call(EJ and EJ.GetEncountersOnMap, at)
        local bosses = not okE and "not on this client" or ns.IsSecret(list) and "secret"
            or type(list) == "table" and tostring(#list) or "nothing"
        parts[#parts + 1] = "bosses on its map " .. bosses
    end
    local where = rawget(_G, "UnitPosition")
    local okP, wy = Call(where, "player")
    parts[#parts + 1] = "world position " .. (type(where) ~= "function" and "not on this client"
        or okP and Said(wy) or "refused")
    local look = table.concat(parts, "; ")
    M.insideLooks = M.insideLooks or {}
    if #M.insideLooks >= M.INSIDE_LOOKS then table.remove(M.insideLooks, 1) end
    M.insideLooks[#M.insideLooks + 1] = look
    return look
end

function M.InsideReport()
    local looks = M.insideLooks or {}
    return "inside a dungeon (marks need plain positions on a floor that is the game's own picture): "
        .. (#looks > 0 and table.concat(looks, " | ") or "not looked yet (no dungeon since the reload)")
end

events:SetScript("OnEvent", ns.Protect(function(_, event, a, b, _, _, e)
    if event == "PLAYER_LEAVING_WORLD" then
        local map, x, y = M.Spot()
        M.left = map and { map = map, x = x, y = y, at = Now() } or nil
    elseif event == "PLAYER_ENTERING_WORLD" then
        M.Learn()
        local okI, inside = Call(IsInInstance)
        if okI and ns.Yes(inside) and C_Timer and C_Timer.After then
            C_Timer.After(M.INSIDE_WAIT, ns.Protect(function() M.InsideLook("arrived") end))
        end
    elseif event == "PLAYER_REGEN_ENABLED" then                     -- (a fight over: the game's map given back)
        if M.uncoverLater then
            M.uncoverLater = nil
            if not (M.Shown() and M.mode ~= "list") then M.Cover(false) end
        end
    elseif event == "ENCOUNTER_END" then
        M.InsideLook("a boss fight ended")
        M.Boss(a, b, e)
    elseif event == "LOOT_OPENED" then
        M.TakeLoot()
    elseif event == "EJ_LOOT_DATA_RECIEVED" then                   -- (the game's spelling) its loot, come late
        for _, g in pairs(M.guide) do
            if (g.loot or 0) == 0 then g.lootRead, g.tries = nil, 0 end
        end
        if M.Shown() then M.Later() end
    end
end))

-- The game's own ways in for a map (its Adventure Guide), when this client has them: { d, x, y }
function M.GameWays(id)
    local C = _G.C_EncounterJournal
    local ok, list = Call(type(C) == "table" and C.GetDungeonEntrancesForMap, id)
    local out = {}
    if not (ok and type(list) == "table") then return out end
    local byName = {}
    for _, d in ipairs(D.byZone[id] or {}) do
        byName[M.Name(d)], byName[d.name] = d, d
    end
    for _, e in ipairs(list) do
        local name = type(e) == "table" and ns.Plain(e.name)
        local d = name and byName[name]
        if not d and type(e) == "table" then                 -- (named otherwise: by the guide's number for it)
            local other = M.GuideDungeon(e.journalInstanceID)
            for _, here in ipairs(D.byZone[id] or {}) do
                if here == other then d = other end
            end
        end
        local pos = d and e.position
        if type(pos) == "table" then
            local okXY, x, y = Call(pos.GetXY, pos)
            x, y = okXY and Share(ns.Plain(x)), okXY and Share(ns.Plain(y))
            if x and y then out[#out + 1] = { d = d, x = x, y = y } end
        end
    end
    return out
end

-- The ways in to show on a map: the game's, then the ones you found that it does not have
function M.Ways(id)
    local out = M.GameWays(id)
    local told = {}
    for _, w in ipairs(out) do told[w.d] = true end
    local found = ns.db and ns.db.dungeonEntrances or {}
    for _, d in ipairs(D.byZone[id] or {}) do
        if not told[d] then
            for _, w in ipairs(found[d.key] or {}) do
                if w.map == id then out[#out + 1] = { d = d, x = w.x, y = w.y } end
            end
        end
    end
    return out
end

local function Pin(i, canvas)
    local pin = pins[i]
    if pin then return pin end
    pin = CreateFrame("Button", nil, canvas)
    pin.dungeonPin = true
    pin:SetSize(M.PIN, M.PIN)
    pin.art = pin:CreateTexture(nil, "ARTWORK")
    pin.art:SetAllPoints(pin)
    local okA, atlas = Call(C_Texture and C_Texture.GetAtlasInfo, "Dungeon")
    if okA and atlas then pin.art:SetAtlas("Dungeon") else pin.art:SetTexture("Interface\\Icons\\INV_Misc_Map_01") end
    pin:SetScript("OnClick", ns.Protect(function(self)
        Untip()
        M.Show(self.dungeon.key, M.FloorFor(self.dungeon, false), "icon")
    end))
    pin:SetScript("OnEnter", ns.Protect(function(self)
        Tip(self, function(tip)
            tip:SetText(M.Name(self.dungeon))
            tip:AddLine(L["Click for its map"], 0.86, 0.7, 0.42)
        end)
    end))
    pin:SetScript("OnLeave", ns.Protect(Untip))
    pins[i] = pin
    return pin
end

-- The icons drawn the same size however far the map is zoomed: the canvas grows, so they are scaled back
function M.PlacePins()
    local canvas = Canvas()
    if not canvas then return end
    local okS, s = Call(canvas.GetScale, canvas)
    s = okS and tonumber(s) or 1
    if s <= 0 then s = 1 end
    M.pinScale = s
    local w, h = canvas:GetWidth() or 0, canvas:GetHeight() or 0
    for _, pin in ipairs(pins) do
        if pin:IsShown() then
            pin:SetScale(1 / s)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", canvas, "TOPLEFT", pin.x * w * s, -pin.y * h * s)
        end
    end
end

function M.Pins()
    for _, pin in ipairs(pins) do pin:Hide() end
    M.pinsShown = 0
    local canvas = Canvas()
    if not (M.running and ns.db and ns.db.dungeonMapIcons and canvas and ns.MapOpen()) or M.Shown() then return end
    local id = MapID()
    if not (id and D.byZone[id]) then return end
    for i, w in ipairs(M.Ways(id)) do
        local pin = Pin(i, canvas)
        pin.dungeon, pin.x, pin.y = w.d, w.x, w.y
        pin:SetFrameLevel(M.pinLevel or (Level(canvas) + 1))
        pin:Show()
        M.pinsShown = i
    end
    M.PlacePins()
end

---------------------------------------------------------------------------
-- The game's own list of maps (experimental): reading its menu's tag, and adding our dungeons to it
---------------------------------------------------------------------------

-- A menu's tag, read in whatever way this client offers (nil when it has none, or none can be read)
function M.TagOf(open)
    if type(open) ~= "table" then return nil end
    local desc
    for _, how in ipairs({ "GetMenuDescription", "GetDescription" }) do
        local ok, d = Call(open[how], open)
        if ok and type(d) == "table" then desc = d; break end
    end
    if not desc and type(open.menuDescription) == "table" then desc = open.menuDescription end
    if not desc then return nil end
    local ok, tag = Call(desc.GetTag, desc)
    tag = ok and ns.Plain(tag) or nil
    if type(tag) ~= "string" and type(desc.tag) == "string" then tag = desc.tag end
    return type(tag) == "string" and tag ~= "" and tag or nil
end

-- Which step of the map's path has its menu open: its place in the path; nil for none; false when this client
-- cannot say
function M.PathMenuOpen()
    local list = NavList()
    local can = false
    for i = 1, #list do
        local step = list[i]
        for _, b in ipairs({ type(step) == "table" and step.MenuArrowButton or nil, step }) do
            if type(b) == "table" and type(b.IsMenuOpen) == "function" then
                can = true
                local ok, open = pcall(b.IsMenuOpen, b)
                if ok and open == true then return i end
            end
        end
    end
    return can and nil or false
end

-- Looked at while the world map is open: a menu open now, and if it is one of the path's, its tag (kept)
function M.Probe()
    local probe = M.probe
    local man = MenuManager()
    probe.manager = man ~= nil
    if not man then return end
    local ok, open = Call(man.GetOpenMenu, man)
    if not (ok and type(open) == "table") then probe.wasOpen = nil; return end
    if probe.wasOpen == open then return end
    probe.wasOpen = open
    probe.menus = (probe.menus or 0) + 1
    local step = M.PathMenuOpen()
    if step == nil then return end                                  -- (someone else's menu)
    local tag = M.TagOf(open)
    probe.lastTag = tag or "none"
    local saved = ns.db and ns.db.dungeonMapMenu
    if type(saved) ~= "table" or (saved.path and step == false) then return end
    if tag then
        saved.tag, saved.path = tag, step ~= false or nil
        ns.Note("dungeon maps: the map's own list goes by the tag %s (%s)", tag,
            step and "its menu, on the path" or "a menu open over the map; whose, the game does not say")
        M.Inline()
    end
end

-- The map a step of the path stands for: by the map number it carries, else by its name (the game's own)
function M.StepMap(step)
    if type(step) ~= "table" then return nil end
    local data = step.data
    local id = type(data) == "table" and tonumber(ns.Plain(data.id)) or tonumber(ns.Plain(step.id))
    if id and Info(id) then return id end
    local ok, text = Call(step.GetText, step)
    text = ok and ns.Plain(text)
    if type(text) ~= "string" or text == "" then return nil end
    for zone in pairs(D.byZone) do
        if M.MapName(zone) == text then return zone end
        local continent = M.Continent(zone)
        if continent and M.MapName(continent) == text then return continent end
    end
end

-- The dungeons for a map's own list: a continent's, or a zone's; sorted by name
function M.ListFor(id)
    local out, seen = {}, {}
    local info = Info(id)
    local kind = info and ns.Plain(info.mapType)
    for _, d in ipairs(D.list) do
        for _, zone in ipairs(d.zones) do
            local fits = zone == id or (kind == Kind("Continent", 2) and M.Continent(zone) == id)
            if fits and not seen[d] then seen[d] = true; out[#out + 1] = d end
        end
    end
    table.sort(out, function(a, b) return M.Name(a) < M.Name(b) end)
    return out
end

-- The game builds the menu and lets us add to it: our dungeons under its own entries, each showing its map
function M.AddToMenu(owner, root)
    if not (M.running and ns.db and ns.db.dungeonMapsInline) or type(root) ~= "table" then return end
    local list = NavList()
    local step = M.PathMenuOpen()
    local at = step and list[step] or nil
    if not at then
        for i = 1, #list do
            local s = list[i]
            if s == owner or (type(s) == "table" and s.MenuArrowButton == owner) then at = s end
        end
    end
    local id = M.StepMap(at)
    local dungeons = id and M.ListFor(id) or {}
    M.heard.menuAsked = (M.heard.menuAsked or 0) + 1
    if #dungeons == 0 then return end
    Call(root.CreateDivider, root)
    Call(root.CreateTitle, root, L["Dungeons"])
    for _, d in ipairs(dungeons) do
        local dungeon = d
        Call(root.CreateButton, root, M.Name(d), function()
            M.Show(dungeon.key, M.FloorFor(dungeon, M.Here() == dungeon), "the map's own list")
        end)
    end
    M.heard.menuAdded = (M.heard.menuAdded or 0) + 1
end

-- Asking the game to let us add to its menu: once, when switched on and the tag is known (it cannot be taken back
-- before a reload; switched off, nothing is added)
function M.Inline()
    if M.inlined or not (M.running and ns.db and ns.db.dungeonMapsInline) then return false end
    local saved = ns.db.dungeonMapMenu
    local tag = type(saved) == "table" and saved.path and saved.tag
    local Menu = _G.Menu
    if not (tag and type(Menu) == "table" and type(Menu.ModifyMenu) == "function") then return false end
    local ok = pcall(Menu.ModifyMenu, tag, ns.Protect(function(owner, root) M.AddToMenu(owner, root) end))
    M.inlined = ok
    ns.Note("dungeon maps: added to the game's menu %s: %s", tag, tostring(ok))
    return ok
end

-- Whether anything of the world map, its path or the menus is no longer the game's own (the game can say who wrote
-- each value last): only looked at, never changed
function M.MapTaint()
    if type(issecurevariable) ~= "function" then return "the game cannot say who wrote a value" end
    local rows, asked = {}, 0
    local function Look(t, label)
        if type(t) ~= "table" then return end
        for k in pairs(t) do
            if type(k) == "string" then
                asked = asked + 1
                local ok, secure, by = pcall(issecurevariable, t, k)
                if ok and not secure and #rows < M.TAINT_ROWS then rows[#rows + 1] = ("%s.%s (%s)"):format(label, k, tostring(by)) end
            end
        end
    end
    local m = _G.WorldMapFrame
    Look(m, "WorldMapFrame")
    local list, nav = NavList()
    Look(nav, "NavBar")
    for i = 1, #list do Look(list[i], "NavBar step " .. i) end
    Look(Box(), "ScrollContainer")
    Look(MenuManager(), "Menu manager")
    table.sort(rows)
    return ("%d values asked about: %s"):format(asked, #rows > 0 and ("not the game's own: " .. table.concat(rows, ", ")) or "all the game's own")
end

function M.MenuReport()
    local Menu, probe = _G.Menu, M.probe
    local saved = ns.db and ns.db.dungeonMapMenu or {}
    return ("map's own list: menus %s, ModifyMenu %s, menu manager %s, menus seen open %d, last tag %s; tag kept %s (%s); inline %s, added %s, asked %d, added to %d"):format(
        type(Menu) == "table" and "yes" or "no", type(Menu) == "table" and type(Menu.ModifyMenu) == "function" and "yes" or "no",
        tostring(probe.manager), probe.menus or 0, tostring(probe.lastTag), tostring(saved.tag),
        saved.path and "from the path" or "not from the path yet", tostring(ns.db and ns.db.dungeonMapsInline),
        tostring(M.inlined or false), M.heard.menuAsked or 0, M.heard.menuAdded or 0)
end

function M.BossReport()
    local parts = {}
    for key, list in pairs(ns.db and ns.db.dungeonBosses or {}) do parts[#parts + 1] = key .. " " .. #list end
    table.sort(parts)
    local drops = 0
    for _, list in pairs(ns.db and ns.db.dungeonBosses or {}) do
        for _, b in ipairs(list) do
            for _ in pairs(type(b.loot) == "table" and b.loot or {}) do drops = drops + 1 end
        end
    end
    return ("bosses remembered: %s; ENCOUNTER_END heard %d, remembered %d, names kept secret %d; field guide asked %s; "
        .. "boss drops kept %d; since reload bodies looted after a boss %d, drops noted %d"):format(
        #parts > 0 and table.concat(parts, ", ") or "none", M.heard.encounters or 0, M.heard.bosses or 0,
        M.heard.secret or 0, tostring(type(ns.Bestiary) == "table" and type(ns.Bestiary.LootOf) == "function"),
        drops, M.heard.bodies or 0, M.heard.loot or 0)
end

---------------------------------------------------------------------------
-- The world map opening, moving and closing
---------------------------------------------------------------------------
-- The world map going to another map (its own path, above ours, still moves it) leaves ours open: the list follows
-- where it went.
local wait = 0
watch:SetScript("OnUpdate", ns.Protect(function(_, elapsed)
    M.WatchKeys()
    if M.Shown() and M.mode ~= "list" then M.Cursor() end
    if (M.pinsShown or 0) > 0 then                                   -- (zoomed: the icons kept their size)
        local canvas = Canvas()
        local okS, s = Call(canvas and canvas.GetScale, canvas)
        if okS and s ~= M.pinScale then M.PlacePins() end
    end
    wait = wait - (elapsed or 0)
    if wait > 0 then return end
    wait = M.LOOK
    M.PlaceCrumb()
    local settled = M.settleUntil and Now() >= M.settleUntil
    if settled then M.settleUntil = nil end                         -- (the map has its size: looked at once more)
    if M.Shown() then                                               -- (the game's bar came or went: the mouse, say)
        local okFit, moved = pcall(M.Refit)
        if okFit and (moved or settled) then M.Draw() end
    end
    M.Probe()
    M.Keys()                                                       -- (a fight cleared them: back when it ends)
    local id = MapID()
    if id ~= M.seen then
        M.seen = id
        M.Pins()
    end
    if not M.Shown() or id == M.mapID then return end
    -- ours stays over it: the list follows where the map went (its path's buttons, above ours, still move it)
    ns.Note("dungeon map stays: the world map went to %s", tostring(id))
    M.mapID = id
    M.follow = true
    M.Draw()
end))

function M.MapShown()
    if not M.running or not Box() then return end
    if not view and not Build() then return end
    Raise()
    M.crumbAt = nil
    M.PlaceCrumb()
    crumb:Show()
    M.seen = MapID()
    M.settleUntil, M.onMap = Now() + M.SETTLE, nil
    M.taken, M.letGo = {}, {}
    for _, key in ipairs(M.WATCH) do M.held[key] = ns.KeyHeld(key) end   -- (a button already held is not a press)
    local here = M.Here()
    M.gameMap = here and M.GameMap() or false
    if here then M.InsideLook("the world map opened") end
    if here and not M.gameMap then
        M.Show(here.key, M.FloorFor(here, true), "inside")
    end
    M.Pins()
    M.Keys()
    M.AskQuestLines()
    wait = M.LOOK
    watch:Show()
end

function M.MapHidden()
    watch:Hide()
    M.Close("the world map closed")
    if crumb then crumb:Hide() end
    for _, pin in ipairs(pins) do pin:Hide() end
    M.pinsShown = 0
    M.Keys()
end

local function Hook()
    local m = _G.WorldMapFrame
    if M.hooked or type(m) ~= "table" or not m.HookScript then return end
    M.hooked = true
    m:HookScript("OnShow", ns.Protect(function() M.MapShown() end))
    m:HookScript("OnHide", ns.Protect(function() M.MapHidden() end))
end

function M:Apply(run)
    local want = run and ns.db.dungeonMaps and true or false
    if want then
        Hook()
        local was = self.running
        self.running = true
        if not was then
            for _, e in ipairs({ "PLAYER_LEAVING_WORLD", "PLAYER_ENTERING_WORLD", "ENCOUNTER_END", "LOOT_OPENED",
                                  "EJ_LOOT_DATA_RECIEVED", "PLAYER_REGEN_ENABLED" }) do
                pcall(events.RegisterEvent, events, e)
            end
            if M.Q then M.Q.Listen(true) end                        -- (DungeonQuests.lua: offers, your log)
            if ns.MapOpen() then M.MapShown() end
            M.AskQuestLines()
        end
        if ns.MapOpen() then M.Pins() end                          -- (the icons switched on or off)
        M.Inline()
    elseif self.running then
        self.running = false
        events:UnregisterAllEvents()
        if M.Q then M.Q.Listen(false) end
        M.MapHidden()
        if crumb then crumb:Hide() end
        M.Keys()
    end
    if not self.listed and ns.Debug and type(ns.Debug.SECTIONS) == "table" then      -- (in the debug reports)
        self.listed = true
        table.insert(ns.Debug.SECTIONS, { "dungeon maps", function()
            return { M.Describe(), M.KeysReport(), M.ShoulderReport(), M.QuestProbe(), M.Q and M.Q.Report() or "quests: not loaded",
                     M.Q and M.Q.LogReport() or "",
                     M.Journal(), M.GuideReport(), M.BossReport(), M.InsideReport(), M.MenuReport(), M.ClearReport(),
                     M.MapTaint() }
        end })
    end
end

---------------------------------------------------------------------------
-- The self-check and the debug report
---------------------------------------------------------------------------
-- Every floor has its picture: two halves of art, or the game's twelve tiles; every dungeon has a zone
function M.Complete()
    for _, d in ipairs(D.list) do
        if #d.floors == 0 or #d.zones == 0 then return false, d.key end
        for i, f in ipairs(d.floors) do
            if not (f.art or (type(f.tiles) == "table" and #f.tiles == 12)) then return false, d.key .. " " .. i end
        end
    end
    return true
end

-- What the game's Adventure Guide offers on this client (a source the bosses and quests could come from)
function M.Journal()
    local have = {}
    for _, name in ipairs(M.JOURNAL) do
        if type(_G[name]) == "function" then have[#have + 1] = name end
    end
    local C = _G.C_EncounterJournal
    for _, name in ipairs(M.JOURNAL_C) do
        if type(C) == "table" and type(C[name]) == "function" then have[#have + 1] = "C_EncounterJournal." .. name end
    end
    local here = "not in a dungeon"
    if M.Here() then
        local okM, map = Call(C_Map and C_Map.GetBestMapForUnit, "player")
        local ok, id = Call(_G.EJ_GetInstanceForMap, okM and ns.Plain(map))
        here = ("its guide entry here: %s"):format(tostring(ok and ns.Plain(id)))
    end
    return ("Adventure Guide: %s; %s"):format(#have > 0 and table.concat(have, ", ") or "none", here)
end

-- The controller on the world map: whether our bindings are set, and which way each press reached us (the game's
-- window navigation may keep a press from an addon's binding; then it is only seen held)
function M.KeysReport()
    local function Set(k) return k and k.on and "set" or "not set" end
    local opens = {}
    for why, n in pairs(M.opens) do opens[#opens + 1] = tostring(why) .. " " .. n end
    table.sort(opens)
    local pressed = {}
    for key, n in pairs(M.byKey) do pressed[#pressed + 1] = key .. " " .. n end
    table.sort(pressed)
    local h = M.heardKeys
    return ("the controller: LB on the world map %s, ours %s; by button: %s; presses heard by our binding %d, seen held %d, clicked %d, heard again and let be %d; window opened: %s; given to the game's menus %d times (now: %s), presses left to it %d; the game's cursor: put on ours %d times, last seen on our %s, off ours last on %s, the map under ours %s"):format(
        Set(M.openKeys), Set(M.keys), #pressed > 0 and table.concat(pressed, ", ") or "none", h.binding or 0, h.held or 0, h.mouse or 0, M.repeats or 0,
        #opens > 0 and table.concat(opens, ", ") or "not yet", M.busyTimes or 0, tostring(M.busy or "none"),
        M.yields or 0, M.aimed or 0, M.cursorSeen or "nothing yet", M.cursorAway or "nothing yet",
        M.covered and "kept out of its reach" or "within its reach")
end

-- Whether LB and RB are free on the world map: what the game binds them to (its own, and the one in effect now),
-- which of the map's frames take the pad's buttons themselves, and any menu of the game's that opened with ours
M.PAD_FRAMES = { "WorldMapFrame", "QuestMapFrame", "QuestScrollFrame", "QuestMapDetailsScrollFrame" }
function M.ShoulderReport()
    local keys = {}
    for _, key in ipairs({ "PADLSHOULDER", "PADRSHOULDER" }) do
        local okB, base = Call(GetBindingAction, key)
        local okN, now = Call(GetBindingAction, key, true)
        keys[#keys + 1] = ("%s the game's %s, in effect %s"):format(key == "PADLSHOULDER" and "LB" or "RB",
            okB and ns.Plain(base) ~= "" and tostring(ns.Plain(base)) or "none",
            okN and ns.Plain(now) ~= "" and tostring(ns.Plain(now)) or "none")
    end
    local pads = {}
    for _, name in ipairs(M.PAD_FRAMES) do
        local f = _G[name]
        if type(f) == "table" then
            local okE, on = Call(f.IsGamePadButtonEnabled, f)
            local okS, script = Call(f.GetScript, f, "OnGamePadButtonDown")
            if (okE and on == true) or (okS and script) then pads[#pads + 1] = name end
        end
    end
    return ("shoulders on the world map: %s; map frames taking the pad's buttons themselves: %s; a menu of the game's "
        .. "opened with our LB/RB %d times (last: %s)"):format(table.concat(keys, "; "),
        #pads > 0 and table.concat(pads, ", ") or "none", M.heard.shoulderClash or 0, tostring(M.heard.shoulderWhat))
end

-- What this client offers for a dungeon's quests (read only; the debug report): the game's quest lines (where a
-- chain starts), quests on a map, waypoints; and the quests in your log under each heading with their tags
M.QUEST_API = {
    C_QuestLine = { "GetAvailableQuestLines", "GetQuestLineInfo", "GetQuestLineQuests", "RequestQuestLinesForMap",
                    "GetForceVisibleQuests", "IsComplete" },
    C_QuestLog = { "GetQuestsOnMap", "GetNextWaypoint", "GetNextWaypointText", "GetQuestObjectives",
                   "GetQuestTagInfo", "GetLogIndexForQuestID", "GetSuggestedGroupSize", "GetQuestAdditionalHighlights" },
    C_TaskQuest = { "GetQuestsForPlayerByMapID", "GetQuestsOnMap" },
    C_Map = { "SetUserWaypoint", "CanSetUserWaypointOnMap", "GetUserWaypoint", "ClearUserWaypoint" },
    C_SuperTrack = { "SetSuperTrackedUserWaypoint", "SetSuperTrackedQuestID" },
}
M.QUEST_LOG = 40               -- quests in the log looked at, at most (the debug report)

function M.QuestMap()
    local id = M.mapID or MapID()
    if id and D.byZone[id] then return id end
    local here = M.Here()
    if here then return here.zones[1] end
    local ok, best = Call(C_Map and C_Map.GetBestMapForUnit, "player")
    return ok and ns.Plain(best) or id
end

-- The game is asked for the quest lines of the place once as the world map opens (they may come later)
function M.AskQuestLines()
    local C = _G.C_QuestLine
    local map = M.QuestMap()
    if type(C) ~= "table" or not map or M.questLinesAsked == map then return end
    M.questLinesAsked = map
    Call(C.RequestQuestLinesForMap, map)
end

function M.QuestProbe()
    local have = {}
    for space, names in pairs(M.QUEST_API) do
        local t = _G[space]
        for _, name in ipairs(names) do
            if type(t) == "table" and type(t[name]) == "function" then have[#have + 1] = space .. "." .. name end
        end
    end
    table.sort(have)
    local map = M.QuestMap()
    local lines = "none asked"
    local C = _G.C_QuestLine
    if type(C) == "table" and type(C.GetAvailableQuestLines) == "function" and map then
        local ok, list = Call(C.GetAvailableQuestLines, map)
        local names = {}
        for i, q in ipairs(ok and type(list) == "table" and list or {}) do
            if i > 6 then break end
            if type(q) == "table" then
                names[#names + 1] = ("%s / %s (%s) at %s,%s"):format(tostring(ns.Plain(q.questLineName)),
                    tostring(ns.Plain(q.questName)), tostring(ns.Plain(q.questID)), tostring(ns.Plain(q.x)),
                    tostring(ns.Plain(q.y)))
            end
        end
        lines = ("%s: %s"):format(ok and (type(list) == "table" and #list or "not a list") or "refused",
            #names > 0 and table.concat(names, "; ") or "-")
    end
    local onMap = "-"
    local ok, qs = Call(C_QuestLog and C_QuestLog.GetQuestsOnMap, map)
    if ok then onMap = type(qs) == "table" and tostring(#qs) or "not a list" end
    local log, header, n = {}, nil, 0
    local okN, count = Call(C_QuestLog and C_QuestLog.GetNumQuestLogEntries)
    for i = 1, math.min(okN and tonumber(ns.Plain(count)) or 0, M.QUEST_LOG) do
        local okI, info = Call(C_QuestLog.GetInfo, i)
        if okI and type(info) == "table" then
            if info.isHeader then
                header = ns.Plain(info.title)
            elseif info.questID then
                local okT, tag = Call(C_QuestLog.GetQuestTagInfo, info.questID)
                tag = okT and type(tag) == "table" and (ns.Plain(tag.tagName) or ns.Plain(tag.tagID)) or nil
                local size = tonumber(ns.Plain(info.suggestedGroup))
                if tag or (size and size > 1) then
                    n = n + 1
                    log[#log + 1] = ("%s: %s [%s%s]"):format(tostring(header), tostring(ns.Plain(info.title)),
                        tostring(tag or "-"), size and size > 1 and (", group " .. size) or "")
                end
            end
        end
    end
    return ("quests: this client has %s; quest lines on map %s: %s; quests on that map %s; in your log for groups (%d): %s"):format(
        #have > 0 and table.concat(have, ", ") or "nothing", tostring(map), lines, onMap, n,
        #log > 0 and table.concat(log, "; ") or "none")
end

function M.Describe()
    local here = M.Here()
    local okI, name, _, _, _, _, _, _, id = Call(GetInstanceInfo)
    local unknown, found = {}, 0
    for zone in pairs(D.byZone) do
        if not M.MapName(zone) then unknown[#unknown + 1] = tostring(zone) end
    end
    table.sort(unknown)
    for _ in pairs(ns.db and ns.db.dungeonEntrances or {}) do found = found + 1 end
    return ("on %s, hooked %s, map canvas %s, path step %s; in %s (instance %s, %s), game map here %s; shown %s; part %s; %d dungeons; zones the game does not name: %s; ways in found %d, icons %s (%d shown); list %s, log %s; the world map shows %s"):format(
        tostring(M.running), tostring(M.hooked), Box() and "found" or "missing",
        M.crumbAt and "beside the game's" or "in the corner",
        here and here.key or "no dungeon of ours", tostring(okI and ns.Plain(id)), tostring(okI and ns.Plain(name)),
        tostring(M.gameMap), M.Shown() and (tostring(M.mode) .. " " .. tostring(M.key) .. " floor " .. tostring(M.floor)
            .. " (" .. tostring(M.why) .. ")") or "no",
        tostring(Part()), #D.list, #unknown > 0 and table.concat(unknown, " ") or "none", found,
        tostring(ns.db and ns.db.dungeonMapIcons), M.pinsShown or 0, tostring(M.View().scope), tostring(M.LogOn()),
        ns.MapOpen() and M.MapChain() or "nothing (closed)")
end

ns.RegisterCheck(function(row, run, db)
    if run and db.dungeonMaps then
        row("dungeon maps watch the world map", M.running and M.hooked)
        row("every dungeon map has its pictures and its zone", (M.Complete()))
    else
        row("dungeon maps are off", not M.running and not M.Shown())
    end
end)

ns.RegisterModule("dungeonMaps", M)

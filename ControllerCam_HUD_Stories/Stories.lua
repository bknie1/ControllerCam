-- ControllerCam HUD: stories, and a wider voice for your character.
-- Your character is an everyday adventurer of their people, and has heard things: at home, in taverns, from
-- whoever shared a fire. This module holds what they have to say about it (docs/narrative/WRITING.md):
--   * a voice for each people (Voice_*.lua): many more lines out loud for the moments the commentary already
--     marks, thoughts for a ride, a flight, a camp and a line in the water, and thoughts about each place, as
--     someone of that people would see it. They know their own lands well and the rest only by what they see;
--   * tales (Tales_*.lua): things they were told, recalled across the screen (Stage.lua) on a flight, by a camp
--     fire, on a long ride or while the line is out, each leaving a question. The tales stand on shelves: one
--     for your people, one for your side, one for the whole world. A shelf is chosen, then a tale from it that
--     has not been told; a tale about the place you are in comes sooner. Two more shelves hold the tales of each
--     zone (Tales_Kalimdor.lua, Tales_Eastern.lua), what a traveller is told there: those are told only in or
--     over the zone they are about.
-- Nothing is said twice until everything like it has been said: what was told is remembered for each character.
-- Only the shelves and the voice that are yours are kept in memory: the other files stop at their first line.
-- A fight puts a tale away and it picks up after; one key or /cchud story pauses it, /cchud storylater puts
-- stories off for half an hour. On screen only. A people new to the old world (the Skyborne) are quiet until
-- the character has first stood in it: their lines are a traveller's. Written in English only, for now: in another language of the
-- game this module stays quiet, and the commentary keeps to its translated lines.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local N = ns.Narrative
local S = { voices = {}, shelves = {} }
ns.Stories = S

S.WAIT = { flight = 20, camp = 4, ride = 90, water = 150 }   -- into a moment this long before a tale may begin
S.GAP = { 1800, 3600 }       -- a story on the stage (a tale, or a word and a thought) at most this often: a new gap
                             -- each time, somewhere between these (seconds), so they never come like a clock
S.CALM_FOR = 300             -- and none (nor a passing thought) until a fight is this long behind you
S.THOUGHT_EVERY = { ride = 480, water = 600 }               -- thoughts of the road, of the water: this far apart
-- ("the stories are so frequent that I'm not paying attention to them as much": twice as far apart as they were)
S.SETTLE = 45                -- in the saddle this long before a thought of the road
S.PLACE = 0.6                -- how often a thought of the road is about the place you ride through
S.ALOUD = 0.3                -- how often a thought comes with a word out loud
S.CAMP_TALE = 0.5            -- by the fire: a tale this often, else a word on the day
S.SHORT = 3                  -- a tale for the road or the water has at most this many passages
S.FLIGHT_MOST = 80           -- a flight of unknown length: a tale no longer than this (seconds)
S.LANDING = 35               -- a tale is over this long before a flight lands (the weather report comes in the last half minute)
S.SNOOZE = 1800              -- /cchud storylater: this long
S.AFTER_WINDOW = 10          -- seconds after the Field Guide or a table game closes before a tale or thought may begin
S.AGAIN = 30 * 86400         -- a place's thoughts, all had, rest this long before they come round again
S.HERE = 0.7                 -- how often a tale about the place you are in goes first
S.WEIGHT = { race = 3, side = 2, world = 2 }                -- which shelf: your people's, your side's, the world's

local Num, Try = N.Num, N.Try
local function Str(v) v = ns.Plain(v); return (type(v) == "string" and v ~= "") and v or nil end
local function Roll() return (S.random or math.random)() end
local function Fighting()
    return ns.Yes(Try(InCombatLockdown)) or ns.Yes(Try(UnitAffectingCombat, "player"))
end

-- The tales and voices are written in English
function S.English()
    local locale = Str(Try(GetLocale))
    return locale ~= nil and locale:sub(1, 2) == "en"
end

function S.On()
    return S.running == true and N.On() and ns.db.stories ~= false and S.Arrived()
end

---------------------------------------------------------------------------
-- Whose shelves: your people, your side, the world
---------------------------------------------------------------------------
-- { [tag] = "race" | "side" | "world" | "place" }
function S.Tags()
    if S.tags then return S.tags end
    local tags = { World = "world", Kalimdor = "place", Eastern = "place" }
    local race = N.Race()
    if race then tags[race] = "race" end
    local side = Str(Try(UnitFactionGroup, "player"))
    if side == "Horde" or side == "Alliance" then tags[side] = "side" end
    if race then S.tags = tags end                      -- (not kept until the game says who you are)
    return tags
end

-- A file of lines asks whether it is wanted before it builds anything: only yours stay in memory
function S.Wants(tag)
    return S.English() and S.Tags()[tag] ~= nil
end

-- A people's voice: { said = { occasion = { lines } }, thought = { occasion = { lines } },
-- places = { [map number or place name] = { lines } }, abroad = { lines } }
function S.Voice(race, data)
    if type(race) == "string" and type(data) == "table" then S.voices[race] = data end
end

-- A shelf of tales: { { id, title, at = map number or place name, "passage", ..., ask = "question" }, ... }
function S.Shelf(tag, tales)
    if not (type(tag) == "string" and type(tales) == "table") then return end
    for _, t in ipairs(tales) do
        t.tag, t.key = tag, tag .. ":" .. tostring(t.id)
    end
    S.shelves[tag] = tales
end

-- Your people's voice, or nil
function S.Own() return S.voices[N.Race() or ""] end

-- Your class, as the game names it (WARRIOR, PRIEST...), or nil
function S.Class()
    local _, class = Try(UnitClass, "player")
    return Str(class)
end

-- A class's voice (Class_*.lua): { said = { occasion = { lines } }, thought = { ... },
-- races = { [people] = { said = { ... }, thought = { ... } } } }: what your character says and thinks because of
-- their class, some lines for anyone of it, some only for their own people. Only yours is kept in memory.
S.classes = {}
function S.WantsClass(class)
    return S.English() and S.Class() == class
end
function S.ClassVoice(class, data)
    if type(class) == "string" and type(data) == "table" then S.classes[class] = data; S.pools = {} end
end

-- A people new to the old world (their voice says newcomer = true) speak as travellers who have seen it: their
-- lines and tales wait until the character has stood in it once (any of the old world's maps), and are quiet
-- at home before that. Everyone else has always been here.
S.OLD_WORLD = { 1411, 1458 }
function S.Arrived()
    local v = S.Own()
    if not (v and v.newcomer) then return true end
    local mine = S.Mine()
    if mine.arrived then return true end
    local map = Num(Try(C_Map and C_Map.GetBestMapForUnit, "player"))
    if map and map >= S.OLD_WORLD[1] and map <= S.OLD_WORLD[2] then
        mine.arrived = true
        return true
    end
    return false
end

---------------------------------------------------------------------------
-- What has been told, for each character
---------------------------------------------------------------------------
local function Clean(old)
    old = type(old) == "table" and old or {}
    local out = { chars = {} }
    for who, c in pairs(type(old.chars) == "table" and old.chars or {}) do
        if type(who) == "string" and type(c) == "table" then
            local mine = { told = {}, seen = {}, done = {}, heard = tonumber(c.heard) or 0,
                           arrived = c.arrived and true or nil }
            for k, v in pairs(type(c.told) == "table" and c.told or {}) do
                if type(k) == "string" and v then mine.told[k] = true end
            end
            for k, set in pairs(type(c.seen) == "table" and c.seen or {}) do
                if type(k) == "string" and type(set) == "table" then
                    mine.seen[k] = {}
                    for i, v in pairs(set) do
                        if type(i) == "number" and v then mine.seen[k][i] = true end
                    end
                end
            end
            for k, v in pairs(type(c.done) == "table" and c.done or {}) do
                if type(k) == "string" and tonumber(v) then mine.done[k] = tonumber(v) end
            end
            out.chars[who] = mine
        end
    end
    return out
end
ns.RegisterSaved("storyMemory", Clean)

function S.Mine()
    if type(ns.db.storyMemory) ~= "table" then ns.db.storyMemory = Clean(nil) end
    local name = Str(Try(UnitName, "player")) or "?"
    local realm = Str(Try(GetNormalizedRealmName)) or Str(Try(GetRealmName)) or ""
    local chars = ns.db.storyMemory.chars
    local key = name .. "-" .. realm
    if not chars[key] then chars[key] = { told = {}, seen = {}, done = {}, heard = 0 } end
    return chars[key]
end

---------------------------------------------------------------------------
-- Lines: out loud, thoughts, and thoughts about a place
---------------------------------------------------------------------------
-- A thought of the road or the air can be kept to the lands it describes: { "line", lands = name or map number }.
-- A Forsaken's old kingdom has roads nobody mends; Stormwind's are patrolled and milestoned; living farm country has
-- hedges, gates and sheep; kodo walk only Kalimdor. Ridden or flown anywhere else, such a line is not thought.
-- A thought of the weather can be kept to its sky as well: sky = "rain" or "snow" (the game says so, now: where it
-- does not say, never), or "dry" (neither, as far as the game says). Rain on the collar only when it is raining;
-- "rain by dusk" only under a dry sky, and only where rain falls (lands = "Rainy").
-- (Thoughts only: the lines said out loud are the commentary's too, and stay plain.)
S.LANDS = {
    Lordaeron = { 1416, 1417, 1420, 1421, 1422, 1423, 1424 },     -- the fallen kingdom: Alterac to the Plaguelands
    Stormwind = { 1429, 1431, 1433, 1436 },                       -- Elwynn, Duskwood, Redridge, Westfall
    Farms = { 1417, 1424, 1429, 1432, 1433, 1436 },               -- farms still worked: Arathi, Hillsbrad, Elwynn,
                                                                  -- Loch Modan, Redridge, Westfall
    Eastern = { 1416, 1417, 1418, 1419, 1420, 1421, 1422, 1423, 1424, 1425, 1426, 1427, 1428, 1429, 1430, 1431,
                1432, 1433, 1434, 1435, 1436, 1437, 1453, 1455, 1458 },
    Kalimdor = { 1411, 1412, 1413, 1438, 1439, 1440, 1441, 1442, 1443, 1444, 1445, 1446, 1447, 1448, 1449, 1450,
                 1451, 1452, 1454, 1456, 1457 },
    Rainy = { 1412, 1417, 1420, 1421, 1422, 1423, 1424, 1425, 1429, 1430, 1431, 1432, 1433, 1434, 1435, 1436,
              1437, 1438, 1439, 1440, 1442, 1444, 1445, 1447, 1448, 1449, 1450 },   -- not desert, snow or ash
}
local landSets = {}
local function InLands(lands, map)
    if type(lands) == "number" then return lands == map end
    local set = landSets[lands]
    if not set then
        set = {}
        for _, m in ipairs(type(S.LANDS[lands]) == "table" and S.LANDS[lands] or {}) do set[m] = true end
        landSets[lands] = set
    end
    return map ~= nil and set[map] == true
end

local function UnderSky(want, sky)
    if want == "dry" then return sky ~= "rain" and sky ~= "snow" end
    return sky ~= nil and sky == want
end

-- The sky as the game tells it where you are: "clear", "rain", "snow", "sand", "other", or nil when it does not say
function S.Sky()
    local now = ns.WeatherNow and ns.WeatherNow()
    return type(now) == "table" and now.kind or nil
end

-- A line as written, where you are (map number) and under what sky (S.Sky): its text when it may be thought
-- there, or nil
function S.Fits(line, map, sky)
    if type(line) == "string" then return line end
    if type(line) ~= "table" or type(line[1]) ~= "string" then return nil end
    if line.lands ~= nil and not InLands(line.lands, map) then return nil end
    if line.sky ~= nil and not UnderSky(line.sky, sky) then return nil end
    return line[1]
end

-- Your lines for an occasion, and the key they are chosen by: part = "said" or "thought". Your people's, then
-- your class's (for anyone of it, and for your people as it), together, less any kept to other lands: worked out
-- once for each set of lands, the same table after
S.pools = {}
local function PoolAndKey(part, occasion)
    if not S.On() then return nil end
    local race = N.Race()
    if not race then return nil end
    local key = part .. ":" .. occasion
    local raw = S.pools["raw:" .. key]
    if raw == nil then
        raw = {}
        local function Add(t)
            local pool = type(t) == "table" and type(t[part]) == "table" and t[part][occasion]
            if type(pool) == "table" then for _, line in ipairs(pool) do raw[#raw + 1] = line end end
        end
        Add(S.Own())
        local class = S.classes[S.Class() or ""]
        if class then
            Add(class)
            Add(type(class.races) == "table" and class.races[race] or nil)
        end
        S.pools["raw:" .. key] = raw
    end
    local map, sky, fit = nil, nil, {}            -- (which of the lines kept to some lands or sky fit here)
    for i, line in ipairs(raw) do
        if type(line) == "table" and (line.lands ~= nil or line.sky ~= nil) then
            if map == nil then map, sky = S.Where() or false, S.Sky() end
            if S.Fits(line, map or nil, sky) then fit[#fit + 1] = i end
        end
    end
    if #fit > 0 then key = key .. ":" .. table.concat(fit, ",") end
    local got = S.pools[key]
    if got == nil then
        local out, at = {}, {}                    -- (at: where each of them stands among all your lines)
        for i, line in ipairs(raw) do
            local text = S.Fits(line, map or nil, sky)
            if text then out[#out + 1] = text; at[#at + 1] = i end
        end
        got = #out > 0 and out or false
        S.pools[key], S.pools["at:" .. key] = got, at
    end
    return got or nil, key, S.pools["at:" .. key]
end
function S.Pool(part, occasion) return (PoolAndKey(part, occasion)) end
function S.Said(occasion) return S.Pool("said", occasion) end

-- One of them: none again until the others that fit here have had their turn, and never the same one twice
-- running. Remembered for the character, by its place among all your lines, so a reload, another day or a ride
-- into other lands does not start the round again.
function S.Line(part, occasion)
    local pool, _, at = PoolAndKey(part, occasion)
    if not (pool and at) then return nil end
    local mine = S.Mine()
    if type(mine.lines) ~= "table" then mine.lines = {} end
    local which = part .. ":" .. occasion
    local rec = mine.lines[which]
    if type(rec) ~= "table" or type(rec.had) ~= "table" then rec = { had = {} }; mine.lines[which] = rec end
    local left = {}
    for n, i in ipairs(at) do if not rec.had[i] then left[#left + 1] = n end end
    if #left == 0 then                            -- all of these had: round again (the others stay remembered)
        for _, i in ipairs(at) do rec.had[i] = nil end
        for n, i in ipairs(at) do if i ~= rec.last or #at == 1 then left[#left + 1] = n end end
    end
    local n = left[math.min(#left, math.floor(Roll() * #left) + 1)]
    rec.had[at[n]], rec.last = true, at[n]
    return pool[n]
end

-- Where you are: the map's number, the zone's name and the smaller place's
function S.Where()
    local map = Num(Try(C_Map and C_Map.GetBestMapForUnit, "player"))
    return map, Str(Try(GetRealZoneText)) or Str(Try(GetZoneText)), Str(Try(GetSubZoneText))
end

-- One of a set of lines that this character has not had: the line and its number, or nil when all are had.
-- A set all had rests (S.AGAIN), then comes round again.
-- A line of a place may be kept to its sky too ({ "...", sky = "rain" }): it waits, unseen, for that weather
-- (2026-12-28: a player's line for a troll in Un'Goro, about its rain)
local function Unseen(key, pool)
    local mine = S.Mine()
    local seen = mine.seen[key]
    if not seen then seen = {}; mine.seen[key] = seen end
    local map, sky
    local function Fit(line)
        if type(line) ~= "table" then return line end
        if map == nil then map, sky = S.Where() or false, S.Sky() end
        return S.Fits(line, map or nil, sky)
    end
    local left, waiting = {}, false
    for i = 1, #pool do
        if not seen[i] then
            if Fit(pool[i]) then left[#left + 1] = i else waiting = true end
        end
    end
    if #left == 0 then
        if waiting then return nil end                       -- (the rest wait for their weather)
        local now = time and time() or 0
        mine.done[key] = mine.done[key] or now
        if now - mine.done[key] < S.AGAIN then return nil end
        mine.seen[key], mine.done[key] = {}, nil
        for i = 1, #pool do if Fit(pool[i]) then left[#left + 1] = i end end
        if #left == 0 then return nil end
    end
    local i = left[math.min(#left, math.floor(Roll() * #left) + 1)]
    return Fit(pool[i]), i
end

-- A thought about the place you are in, as one of your people would have it: the line, and what to call once it
-- has been shown (it is remembered then, not before). A place with lines of its own first; when they are all
-- had, or it has none, a thought that fits anywhere.
function S.PlaceLine()
    local v = S.On() and S.Own() or nil
    if not (v and type(v.places) == "table") then return nil end
    local map, zone, sub = S.Where()
    local tried = {}
    for _, key in ipairs({ map or false, sub or false, zone or false }) do
        local pool = key and v.places[key]
        if type(pool) == "table" then tried[#tried + 1] = { tostring(key), pool } end
    end
    if type(v.abroad) == "table" then tried[#tried + 1] = { "abroad", v.abroad } end
    for _, set in ipairs(tried) do
        local line, i = Unseen(set[1], set[2])
        if line then
            return line, function() S.Mine().seen[set[1]][i] = true end, set[1]
        end
    end
    return nil
end

---------------------------------------------------------------------------
-- Tales
---------------------------------------------------------------------------
-- A tale as the stage tells it: its passages, then the question it leaves
function S.Script(t)
    local lines = {}
    for i = 1, #t do lines[i] = { kind = "tale", text = t[i], title = i == 1 and t.title or nil } end
    if t.ask then lines[#lines + 1] = { kind = "thought", text = t.ask } end
    return { lines = lines, key = t.key }
end

-- How long a tale takes to tell (seconds)
function S.Length(t)
    local pace = ns.ReadingTime()
    if not t.secs or t.secsAt ~= pace then t.secs, t.secsAt = ns.Stage.Duration(S.Script(t)), pace end
    return t.secs
end

-- How many tales are yours to hear, and how many you have
function S.Count()
    local told, all, heard = S.Mine().told, 0, 0
    for tag in pairs(S.Tags()) do
        for _, t in ipairs(S.shelves[tag] or {}) do
            all = all + 1
            if told[t.key] then heard = heard + 1 end
        end
    end
    return heard, all
end

-- A tale not told yet. most: it takes no longer than this (seconds); passages: it has no more than these;
-- long: the longer ones first (a flight has the time). With nothing of yours left untold, all start over.
-- A tale of a zone's own shelf is chosen only in or over that zone.
-- A tale about a place is told only to someone with a tie to it: your own people's tales of their own lands, or
-- a place you are in, have walked (the Field Guide's places, this character's), or hold a quest in (the quest
-- log's zone headings). ("why would this Darkshire quest show up for my character in Orgrimmar?")
function S.MapName(at)
    if type(at) == "string" then return at end
    local info = Try(C_Map and C_Map.GetMapInfo, at)
    return type(info) == "table" and Str(info.name) or nil
end

function S.QuestZones()
    local out = {}
    local log = C_QuestLog
    if not (log and log.GetNumQuestLogEntries and log.GetInfo) then return out end
    for i = 1, tonumber((Try(log.GetNumQuestLogEntries))) or 0 do
        local info = Try(log.GetInfo, i)
        if type(info) == "table" and info.isHeader and Str(info.title) then out[Str(info.title)] = true end
    end
    return out
end

function S.Walked(at)
    local J = ns.GuideJournal
    local ok, mine = pcall(function() return J and J.Mine().places end)
    if not (ok and type(mine) == "table") then return false end
    if mine[at] then return true end
    if type(at) == "string" then
        for _, my in pairs(mine) do
            if type(my) == "table" and type(my.subs) == "table" and my.subs[at] then return true end
        end
    end
    return false
end

-- The continent a map is on (its map number), as the game's map tree has it; nil when it can't say
function S.Land(map)
    map = tonumber(map)
    for _ = 1, 8 do
        local info = map and Try(C_Map and C_Map.GetMapInfo, map)
        if type(info) ~= "table" then return nil end
        if tonumber(info.mapType) == 2 then return map end
        map = tonumber(info.parentMapID)
    end
    return nil
end

-- Is this tale one for here and now? One about a place waits until you are on that place's continent (2026-12-16,
-- the user: a Silverpine tale while waiting for the zeppelin in Durotar), and then until you have some tie to the
-- place: you are there, have walked it, or have work there. Your own people's tales need no tie but the land.
function S.Tied(t, kind, where, quests)
    if not t.at then return true end
    local map, zone, sub = where[1], where[2], where[3]
    if type(t.at) == "number" then
        local theirs, mine = S.Land(t.at), S.Land(map)
        if theirs and mine and theirs ~= mine then return false end
    end
    if kind == "race" then return true end
    if t.at == map or t.at == zone or t.at == sub then return true end
    if S.Walked(t.at) then return true end
    local name = S.MapName(t.at)
    if name and (S.Walked(name) or quests[name]) then return true end
    return false
end

function S.PickTale(most, passages, long)
    local told = S.Mine().told
    local map, zone, sub = S.Where()
    local where, quests = { map, zone, sub }, S.QuestZones()
    local shelves, here, total = {}, {}, 0
    local untold = 0
    for tag, kind in pairs(S.Tags()) do                          -- (a zone's tales wait for you to be there: not counted,
        if kind ~= "place" then                                  -- nor a place's you have no tie to)
            for _, t in ipairs(S.shelves[tag] or {}) do
                if not told[t.key] and S.Tied(t, kind, where, quests) then untold = untold + 1 end
            end
        end
    end
    if untold == 0 then                                          -- every one of yours heard: they come round again
        for tag in pairs(S.Tags()) do
            for _, t in ipairs(S.shelves[tag] or {}) do told[t.key] = nil end
        end
    end
    for tag, kind in pairs(S.Tags()) do
        local tales = S.shelves[tag]
        if tales and #tales > 0 then
            local fit = {}
            for _, t in ipairs(tales) do
                if not told[t.key] and (not most or S.Length(t) <= most) and (not passages or #t <= passages)
                        and S.Tied(t, kind, where, quests) then
                    fit[#fit + 1] = t
                    if t.at and (t.at == map or t.at == zone or t.at == sub) then here[#here + 1] = t end
                end
            end
            if long then                                         -- the longest that fit, where there are any
                local longer = {}
                for _, t in ipairs(fit) do if #t > S.SHORT then longer[#longer + 1] = t end end
                if #longer > 0 then fit = longer end
            end
            if #fit > 0 and kind ~= "place" then                 -- (a zone's tales are told only there: `here`)
                local weight = S.WEIGHT[kind] or 1
                shelves[#shelves + 1] = { fit = fit, upTo = total + weight }
                total = total + weight
            end
        end
    end
    if #here > 0 and Roll() < S.HERE then
        return here[math.min(#here, math.floor(Roll() * #here) + 1)]
    end
    if #shelves == 0 then return nil end
    local at = Roll() * total
    local shelf = shelves[#shelves]
    for _, s in ipairs(shelves) do
        if at < s.upTo then shelf = s; break end
    end
    return shelf.fit[math.min(#shelf.fit, math.floor(Roll() * #shelf.fit) + 1)]
end

-- Tell it on the stage. Once begun it is told to the end, whatever the moment it began in does (the flight lands,
-- the line comes in, the camp scene ends): only a fight puts it away, and it picks up after (Stage.lua). A tale
-- counts as told once every passage has come up; stopped before that, it will be told again another time.
-- A story over: the next one waits a while (S.GAP)
function S.Told()
    S.lastStory = GetTime()
    S.gap = S.GAP[1] + (S.GAP[2] - S.GAP[1]) * (S.paceRandom or math.random)()
end

function S.Tell(t, why)
    local G = ns.Stage
    if not (G and t) then return false end
    local script = S.Script(t)
    script.asked = why == "asked for" or nil                  -- (yours: not held to the pace, Narrative.lua)
    script.onDone = function(_, reached)
        S.telling = nil
        S.lastTale = GetTime()
        S.Told()
        if reached >= #t then
            local mine = S.Mine()
            if not mine.told[t.key] then mine.heard = (mine.heard or 0) + 1 end
            mine.told[t.key] = true
        end
    end
    if not G.Play(script) then return false end
    S.telling = { tale = t, why = why }
    ns.Note("stories: telling %s (%s), %d passages, %.0f s", t.key, tostring(why), #t, S.Length(t))
    return true
end

-- A word and a thought, as a dialogue across the stage (in a scene that fades the screen away, where the
-- commentary's card cannot be seen)
function S.Exchange(occasion)
    local G = ns.Stage
    local said, thought = S.Line("said", occasion), S.Line("thought", occasion)
    local lines = {}
    if said then lines[#lines + 1] = { kind = "said", text = said } end
    if thought then lines[#lines + 1] = { kind = "thought", text = thought } end
    if #lines == 0 or not G then return false end
    return G.Play({ lines = lines, onDone = function() S.Told() end })
end

-- In a city or a town (rested there), or under a roof: the road's own lines (carts, milestones, travellers, rain)
-- are out of place there; the place's own lines still fit
local function InTown() return ns.Yes(Try(IsResting)) or ns.Yes(Try(IsIndoors)) end

-- A passing thought on the commentary's card: of the place you ride through, or of the moment
function S.Think(occasion)
    local C = ns.Commentary
    if not (C and C.On()) then return false end
    local thought, heard
    local afoot = occasion == "ride" and (not ns.Yes(Try(IsMounted))     -- (rehearsing: the road's lines are a rider's)
        or InTown())                                                     -- (and the open road's, not a town's)
    if occasion == "ride" and (afoot or Roll() < S.PLACE) then thought, heard = S.PlaceLine() end
    if not afoot then thought = thought or S.Line("thought", occasion) end
    if not thought then return false end
    local said = not afoot and Roll() < S.ALOUD and S.Line("said", occasion) or nil
    if not C.Say({ said = said, thought = thought, rank = C.RANK.LESSER }) then return false end
    if heard and not Fighting() then heard() end
    C.roadAt = GetTime()                                 -- (the commentary's own thoughts of the road wait their turn)
    return true
end

---------------------------------------------------------------------------
-- When
---------------------------------------------------------------------------
local function OnTaxi() return ns.Yes(Try(UnitOnTaxi, "player")) end
local function Mounted() return ns.Yes(Try(IsMounted)) end
local function Riding() return Mounted() or S.rehearsing == true end          -- (rehearsing: on foot as well)
local function AtWater()
    local f = rawget(_G, "ControllerCamHUD_FishPanel")
    return f ~= nil and ns.ShownPlain(f)
end
local function ByTheFire()
    local CF = ns.Campfire
    return CF ~= nil and CF.scene ~= nil
end
local function Moving()
    local v = Num(Try(GetUnitSpeed, "player"))
    return v ~= nil and v > 0
end
local function InInstance()
    if not IsInInstance then return false end
    local ok, inside, kind = pcall(IsInInstance)
    return ok and ns.Yes(inside) and kind ~= "none" and kind ~= "neighborhood"
end

-- The moment you are in: "flight", "camp", "water", "ride", or nil
function S.Moment()
    if OnTaxi() then return "flight" end
    if ByTheFire() then return "camp" end
    if AtWater() then return "water" end
    if Riding() then return "ride" end
    return nil
end

-- How long the flight still takes, where the flight bar knows (seconds), or nil
function S.FlightLeft()
    local F = ns.Flights
    local fl = F and F.flight
    if fl and tonumber(fl.eta) and tonumber(fl.at) then return fl.eta - (GetTime() - fl.at) end
    return nil
end

local function Since(at) return at and (GetTime() - at) or math.huge end

-- A fight far enough behind you for anything to be said or told
function S.Calm() return Since(S.fightAt) >= S.CALM_FOR end

-- Time for a story: calm, and long enough since the last (the first of a session: as soon as it is calm)
function S.Due() return S.Calm() and Since(S.lastStory) >= (S.gap or 0) end

function S.Step()
    if not S.On() then return end
    local now = GetTime()
    if Fighting() then S.fightAt = now end
    local moment = S.Moment()
    if moment ~= S.moment then S.moment, S.since, S.did = moment, now, {} end
    if not moment then return end
    if S.quietUntil and now < S.quietUntil then return end
    if ns.Engaged() then S.engagedAt = now return end           -- (the Field Guide, a table game: none begins)
    if Since(S.engagedAt) < S.AFTER_WINDOW then return end      -- (and not the moment it closes)
    local G, C = ns.Stage, ns.Commentary
    if not G or G.Playing() or (C and C.Current()) then return end
    if Fighting() or InInstance() or ns.Yes(Try(UnitIsDeadOrGhost, "player")) then return end
    if not S.Calm() then return end
    local t, did = now - S.since, S.did
    if moment == "flight" then
        local game = ns.FlightGame
        if game and game.started then return end                   -- (the flight game has your eyes)
        if (not did.tale or S.rehearsing) and t >= S.WAIT.flight and S.Due()
                and Since(did.tried) >= 10 then                    -- (rehearsing: as many as the flight has time for)
            did.tried = now
            did.tale = true
            local left = S.FlightLeft()
            local tale = S.PickTale(left and (left - S.LANDING) or S.FLIGHT_MOST, nil, true)
            if not (tale and S.Tell(tale, "flight")) then S.Exchange("flight") end   -- (no tale fits: a word)
        end
        if S.Over and not G.Playing() then S.Over.Step(now, did) end   -- (now and then, the land below: Flyover.lua)
    elseif moment == "camp" then
        local CF = ns.Campfire
        local scene = CF.scene
        local into = now - (tonumber(scene.at) or now)
        if not did.camp and into >= S.WAIT.camp and S.Due() then
            did.camp = true
            local room = (tonumber(CF.BUFFS_AT) or 48) - 2 - into    -- (done before the camp's gifts come up)
            local tale = Roll() < S.CAMP_TALE and S.PickTale(room) or nil
            if not (tale and S.Tell(tale, "camp")) then S.Exchange("rest") end
        end
    elseif moment == "water" or moment == "ride" then
        if moment == "ride" and not Moving() then return end
        if t >= S.WAIT[moment] and S.Due() and Since(did.tried) >= 60 then
            did.tried = now
            local tale = S.PickTale(nil, S.SHORT)
            if tale and S.Tell(tale, moment) then return end
        end
        if t >= S.SETTLE and Since(S.lastThought) >= S.THOUGHT_EVERY[moment] then
            S.lastThought = now
            S.Think(moment)
        end
    end
end

local driver, acc = CreateFrame("Frame"), 0
local Tick = ns.Protect(function(_, dt)
    acc = acc + (dt or 0)
    if acc < 1 then return end
    acc = 0
    S.Step()
end)

---------------------------------------------------------------------------
-- Yours to press
---------------------------------------------------------------------------
-- Pause a tale or go on with it; with none on the stage, tell one now
function S.Toggle()
    if not S.English() then ns.Say(L["Stories are written in English only for now."]); return end
    if not S.On() then ns.Say(L["Stories are off: /cchud stories on (they need the narrative on too)."]); return end
    local G = ns.Stage
    if G.Playing() then
        if G.Paused() and Fighting() then ns.Say(L["Stories are held until you are out of combat."]) return end
        G.Toggle()
        return
    end
    if Fighting() then ns.Say(L["Stories are held until you are out of combat."]); return end
    S.quietUntil = nil
    local tale = S.PickTale()
    if not (tale and S.Tell(tale, "asked for")) then ns.Say(L["No story comes to mind just now."]) end
end

-- Not now: whatever is being told stops (to be told another time), and none begins for a while
function S.Later()
    if ns.Stage then ns.Stage.Stop("not now") end
    S.quietUntil = GetTime() + S.SNOOZE
    ns.Say(L["Stories are put off for half an hour. /cchud story tells one sooner."])
end

ControllerCamHUD_Story = ns.Protect(function() S.Toggle() end)
ControllerCamHUD_StoryLater = ns.Protect(function() S.Later() end)
BINDING_NAME_CCHUD_STORY = L["Story: pause, go on, or tell one now"]
BINDING_NAME_CCHUD_STORYLATER = L["Story: not now"]

ns.RegisterCommand("story", function() S.Toggle() end, "/cchud story",
    "pause the story being told or go on with it; with none, tell one now")
ns.RegisterCommand("storylater", function() S.Later() end, "/cchud storylater",
    "stop the story being told and put stories off for half an hour")

---------------------------------------------------------------------------
-- Rehearsal (/cchud storytest): for trying the lines out, not for playing with. Everything comes far sooner
-- (S.REHEARSAL), on foot as well as in the saddle (thoughts of the place only: the road's are a rider's), and
-- as many tales to a flight as it has time for. Whatever your character says or thinks is written down
-- (storyLog, the last S.LOG_MOST, with where it was), to be read back after a /reload; "flag <a note>" marks
-- the last one. Kept until it is switched off, with a reminder at each login.
---------------------------------------------------------------------------
S.REHEARSAL = {
    stories = { WAIT = { flight = 8, camp = 4, ride = 20, water = 30 }, GAP = { 60, 90 }, CALM_FOR = 10,
                THOUGHT_EVERY = { ride = 40, water = 60 }, SETTLE = 10, CAMP_TALE = 1, PLACE = 0.8 },
    commentary = { AMBIENT = 40, RETURN = 1, ARRIVE_ALOUD = 0.5, SUB_CHANCE = 1, SUB_EVERY = 30 },
    overheard = { ABOARD = 8, WAIT = 15 },                 -- (Overheard.lua: passengers talk sooner)
    flyover = { CHANCE = 1, APART = 20, MOST = 8, SETTLE = 4, SETTLE_FROM = 10 },   -- (Flyover.lua: every zone)
}
S.LOG_MOST = 300

ns.RegisterSaved("storyTest", function(v) return v == true or nil end)
ns.RegisterSaved("storyLog", function(old)
    local out = {}
    for _, e in ipairs(type(old) == "table" and old or {}) do
        if type(e) == "table" and type(e.lines) == "table" then out[#out + 1] = e end
    end
    while #out > S.LOG_MOST do table.remove(out, 1) end
    return out
end)

local function Text(v)
    v = ns.Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end

-- Written down: how it was shown ("stage" or "card"), the tale's key where it was one, and its lines
function S.Log(how, lines, key)
    if not (S.rehearsing and #lines > 0) then return end
    local log = ns.db.storyLog
    if type(log) ~= "table" then log = {}; ns.db.storyLog = log end
    local map, zone, sub = S.Where()
    local where = (zone or "?") .. (sub and sub ~= zone and (" / " .. sub) or "") .. (map and (" (" .. map .. ")") or "")
    log[#log + 1] = { at = Text(Try(date, "%Y-%m-%d %H:%M")) or "", where = where, how = how, key = key,
                      moment = S.moment, lines = lines }
    while #log > S.LOG_MOST do table.remove(log, 1) end
end

-- The stage and the commentary's card are listened to while rehearsing (once wrapped, only then written down)
local function Listen()
    if S.listening then return end
    S.listening = true
    local G, C = ns.Stage, ns.Commentary
    if G and G.Play then
        local play = G.Play
        G.Play = function(script, ...)
            local ok = play(script, ...)
            if ok and S.rehearsing and type(script) == "table" and type(script.lines) == "table" then
                local lines = {}
                for _, l in ipairs(script.lines) do
                    local text = Text(l.text)
                    if text then lines[#lines + 1] = tostring(l.kind) .. ": " .. text end
                end
                S.Log("stage", lines, script.key)
            end
            return ok
        end
    end
    if C and C.Say then
        local say = C.Say
        C.Say = function(r, ...)
            local ok = say(r, ...)
            if ok and S.rehearsing and type(r) == "table" then
                local lines = {}
                if Text(r.said) then lines[#lines + 1] = "said: " .. Text(r.said) end
                if Text(r.thought) then lines[#lines + 1] = "thought: " .. Text(r.thought) end
                S.Log("card", lines, r.lore)
            end
            return ok
        end
    end
end

local function Swap(into, values, kept)
    for k, v in pairs(values) do kept[k] = into[k]; into[k] = v end
end

-- Faster, or back to the usual pace
function S.Rehearse(on)
    on = on and true or false
    if on == (S.rehearsing == true) then return end
    local C = ns.Commentary
    if on then
        Listen()
        S.kept = { stories = {}, commentary = {} }
        Swap(S, S.REHEARSAL.stories, S.kept.stories)
        if C then Swap(C, S.REHEARSAL.commentary, S.kept.commentary) end
        if S.Overheard then S.kept.overheard = {}; Swap(S.Overheard, S.REHEARSAL.overheard, S.kept.overheard) end
        if S.Over then S.kept.flyover = {}; Swap(S.Over, S.REHEARSAL.flyover, S.kept.flyover) end
    else
        for k, v in pairs(S.kept.stories) do S[k] = v end
        if S.Overheard and S.kept.overheard then for k, v in pairs(S.kept.overheard) do S.Overheard[k] = v end end
        if S.Over and S.kept.flyover then for k, v in pairs(S.kept.flyover) do S.Over[k] = v end end
        if C then for k, v in pairs(S.kept.commentary) do C[k] = v end end
        S.kept = nil
    end
    S.rehearsing = on
    S.moment = nil                                         -- (the moment is looked at again, as rehearsing sees it)
end

function S.Test(arg, msg)
    if not S.English() then ns.Say(L["Stories are written in English only for now."]); return end
    if not S.On() then ns.Say(L["Stories are off: /cchud stories on (they need the narrative on too)."]); return end
    local word = (arg or ""):match("^(%S*)")
    if word == "flag" then
        local log = ns.db.storyLog
        local last = type(log) == "table" and log[#log]
        if not last then ns.Say(L["Nothing has been shown to mark yet."]); return end
        local note = (msg or ""):match("^%s*%S+%s+%S+%s*(.-)%s*$") or ""
        last.note = note ~= "" and note or "flagged"
        ns.Say(L["Marked: %s"]:format(last.lines[#last.lines]))
    elseif word == "here" then
        local C = ns.Commentary
        local line, heard = S.PlaceLine()
        if not (line and C and C.Say({ thought = line, rank = C.RANK.ROAD })) then
            if S.Over and S.Over.Say(S.Where()) then return end  -- (none left: one of the land below, as from the air)
            ns.Say(L["Nothing more to think about this place for now."])
            return
        end
        heard()
    elseif word == "reset" then
        local mine = S.Mine()
        mine.told, mine.seen, mine.done, mine.heard = {}, {}, {}, 0
        ns.Say(L["This character has heard none of the stories now."])
    else
        local on = ns.Toggle(word, ns.db.storyTest == true)
        ns.db.storyTest = on or nil
        S.Rehearse(on)
        ns.Say(on and L["Story rehearsal: on. Stories come far sooner, on foot too, and each is written down to read back. /cchud storytest flag <a note> marks the last; /cchud storytest off ends it."]
            or L["Story rehearsal: off. Stories are back to their usual pace."])
    end
end

ns.RegisterCommand("storytest", function(arg, msg) S.Test(arg, msg) end,
    "/cchud storytest [on | off | here | flag <a note> | reset]",
    "try the stories out: far sooner, on foot too, each written down. here: a thought about this place now; flag <a note>: mark the last one; reset: hear them all again")

function S:Apply(run)
    local want = run and ns.db.stories ~= false and ns.db.narrative ~= false and S.English() and true or false
    if want == (self.running == true) then return end
    self.running = want
    if want then
        S.moment, S.since, S.did = nil, GetTime(), {}
        driver:SetScript("OnUpdate", Tick)
        if ns.db.storyTest then
            S.Rehearse(true)
            ns.Say(L["Story rehearsal is on: /cchud storytest off ends it."])
        end
    else
        driver:SetScript("OnUpdate", nil)
        S.Rehearse(false)
        if S.telling and ns.Stage then ns.Stage.Stop("off") end
    end
end

function S.Describe()
    if not S.English() then return "stories: quiet (written in English only; this game is in another language)" end
    local shelves = {}
    for tag in pairs(S.Tags()) do shelves[#shelves + 1] = ("%s %d"):format(tag, #(S.shelves[tag] or {})) end
    table.sort(shelves)
    local heard, all = 0, 0
    if ns.db then heard, all = S.Count() end
    return ("stories %s; voice %s; shelves: %s; heard %d of %d; moment %s; %s%s"):format(tostring(S.On()),
        S.Own() and tostring(N.Race()) or "none of its own", table.concat(shelves, ", "), heard, all,
        tostring(S.moment), S.telling and ("telling " .. S.telling.tale.key) or "none being told",
        (S.quietUntil and GetTime() < S.quietUntil) and "; put off" or "")
        .. (S.rehearsing and ("; rehearsing, %d written down"):format(#(ns.db and ns.db.storyLog or {})) or "")
        .. ("; next story %s"):format(not S.Calm() and ("when calm (a fight %.0f s ago)"):format(GetTime() - S.fightAt)
            or S.Due() and "when a moment comes"
            or ("in %.0f s"):format((S.gap or 0) - (GetTime() - (S.lastStory or GetTime()))))
        .. (S.Overheard and ("; " .. S.Overheard.Describe()) or "")
        .. (S.ClassMoments and ("; " .. S.ClassMoments.Describe()) or "")
        .. (S.Over and ("; " .. S.Over.Describe()) or "")
end

ns.RegisterModule("stories", S)

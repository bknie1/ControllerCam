-- ControllerCam HUD: overheard on the way. On a zeppelin, a boat or the tram, or waiting at a dock or a tower for
-- one, other passengers talk now and then, and your character overhears them: a short exchange between strangers
-- of your side (Chatter_*.lua), told across the stage as a conversation, each line under the name of whoever says
-- it. These are other people's words: in their quotes, in a colour of their own, and none of them speaks to you.
--   * Where: as the game puts it in words. The tram's zone, the open sea between the lands (O.SEA), or a dock or a
--     zeppelin tower (O.DOCKS, or a place whose name says so: O.DOCK_WORDS). Whether this client names them so is
--     not known yet: the debug report's overheard line says where you were each time it looked.
--   * When: aboard a while (O.ABOARD), or at a dock or tower once you have stood still a minute (O.WAIT), as your
--     frame's doze waits; sooner with players of your side about (O.COMPANY).
--   * Who: the players of your side the game lets an add-on see (nameplates, party, target, focus, mouseover). An
--     exchange of a people seen about goes first; with nobody seen, any of your side's.
--   * Once a ride at most, and none twice until all of your side's have been heard. Never in a fight (the stage
--     puts it away, as a story). English only, as the stories. A switch: overheard.

local ns = ControllerCamHUD.ns
local S = ns.Stories
local N = ns.Narrative
local O = { pools = {}, seen = {}, via = {}, looks = {} }
S.Overheard, ns.Overheard = O, O

O.ABOARD = 30                    -- aboard this long before anyone is overheard,
O.WAIT = 60                      -- at a dock or a tower: standing still this long,
O.COMPANY = 0.5                  -- and these waits this much shorter with players of your side about
O.SEEN_FOR = 90                  -- a player seen this long ago still counts as about
O.APART = 120                    -- away from any ride this long: the next one is another ride
O.LOOKS = 8                      -- places looked at, kept for the debug report
-- the open sea, the tram (zone names, as the game writes them in English, in lower case)
O.SEA = { ["the great sea"] = true, ["the veiled sea"] = true, ["south seas"] = true, ["the forbidding sea"] = true,
          ["the frozen sea"] = true, ["the north sea"] = true }
O.TRAM = { ["deeprun tram"] = true }
-- docks and towers: places known by name (in lower case), and words that say so in any other's name
O.DOCKS = { ["grom'gol base camp"] = "zeppelin", ["ratchet"] = "boat", ["booty bay"] = "boat",
            ["menethil harbor"] = "boat", ["auberdine"] = "boat", ["theramore isle"] = "boat",
            ["rut'theran village"] = "boat" }
O.DOCK_WORDS = { zeppelin = "zeppelin", tower = "zeppelin", dock = "boat", docks = "boat", harbor = "boat",
                 harbour = "boat", pier = "boat", wharf = "boat" }

local Num, Try = N.Num, N.Try
local function Str(v) v = ns.Plain(v); return (type(v) == "string" and v ~= "") and v or nil end
local function Roll() return (S.random or math.random)() end

-- Your side's exchanges: { { id, who = { names }, race =, at =, "line", ... }, ... }
function S.Chatter(side, talks)
    if not (type(side) == "string" and type(talks) == "table") then return end
    for _, t in ipairs(talks) do t.side, t.key = side, "overheard:" .. side .. ":" .. tostring(t.id) end
    O.pools[side] = talks
end

---------------------------------------------------------------------------
-- Where you are: aboard (the tram, the sea), at a dock or tower, or neither
---------------------------------------------------------------------------
-- kind ("tram", "zeppelin", "boat", or nil where the sea does not say), aboard (true on the way), or nil
function O.Where()
    local zone = (Str(Try(GetRealZoneText)) or Str(Try(GetZoneText)) or ""):lower()
    local sub = (Str(Try(GetSubZoneText)) or ""):lower()
    if O.TRAM[zone] or O.TRAM[sub] then return "tram", true end
    if O.SEA[zone] or O.SEA[sub] then return nil, true end
    if O.DOCKS[sub] then return O.DOCKS[sub], false end
    for word in sub:gmatch("[%a']+") do
        if O.DOCK_WORDS[word] then return O.DOCK_WORDS[word], false end
    end
    return false
end

-- The people of a player you can see, as the stories name them (the Skyborne by their side)
local function RaceOf(unit)
    local _, race, number = Try(UnitRace, unit)
    race = Str(race)
    if not race then return nil end
    if race:lower():find("skyborne", 1, true) then
        return N.SKYBORNE[Num(number) or 0] or N.SKYBORNE[Str(Try(UnitFactionGroup, unit)) or ""]
    end
    return N.KIN[race] or race
end

-- Players of your side about you: who the game lets an add-on see. Kept a while (O.SEEN_FOR)
function O.Look()
    local mine = Str(Try(UnitFactionGroup, "player"))
    local now = GetTime()
    local function Add(unit, via)
        if not ns.Yes(Try(UnitExists, unit)) or not ns.Yes(Try(UnitIsPlayer, unit)) then return end
        if ns.Yes(Try(UnitIsUnit, unit, "player")) then return end
        if Str(Try(UnitFactionGroup, unit)) ~= mine then return end
        local race = RaceOf(unit)
        if not race then return end
        O.seen[race] = now
        O.via[via] = (O.via[via] or 0) + 1
    end
    for _, unit in ipairs({ "target", "focus", "mouseover" }) do Add(unit, unit) end
    for i = 1, 4 do Add("party" .. i, "party") end
    for i = 1, 40 do Add("nameplate" .. i, "nameplates") end
end

-- The peoples of your side seen about lately: { [race] = true } and how many
function O.About()
    local now, out, n = GetTime(), {}, 0
    for race, at in pairs(O.seen) do
        if now - at <= O.SEEN_FOR then out[race], n = true, n + 1 end
    end
    return out, n
end

---------------------------------------------------------------------------
-- What is overheard
---------------------------------------------------------------------------
-- An exchange of your side not heard yet, that fits the ride (kind: "tram", "zeppelin", "boat" or nil) and, where
-- players of a people are about, one of theirs first. All heard: they come round again.
function O.Pick(kind)
    local side = Str(Try(UnitFactionGroup, "player"))
    local pool = side and O.pools[side]
    if not (pool and #pool > 0) then return nil end
    local told = S.Mine().told
    local left = 0
    for _, t in ipairs(pool) do if not told[t.key] then left = left + 1 end end
    if left == 0 then for _, t in ipairs(pool) do told[t.key] = nil end end
    local about = O.About()
    local fit, theirs = {}, {}
    for _, t in ipairs(pool) do
        if not told[t.key] and (t.at == nil or t.at == kind) then
            fit[#fit + 1] = t
            if t.race and about[t.race] then theirs[#theirs + 1] = t end
        end
    end
    local from = #theirs > 0 and theirs or fit
    if #from == 0 then return nil end
    return from[math.min(#from, math.floor(Roll() * #from) + 1)]
end

-- On the stage, each line under the name of who says it; heard once every line has come up
function O.Script(t)
    local lines, who = {}, type(t.who) == "table" and t.who or {}
    for i = 1, #t do
        lines[i] = { kind = "overheard", text = t[i], title = who[(i - 1) % math.max(1, #who) + 1] }
    end
    return { lines = lines, key = t.key }
end

function O.Tell(t, why)
    local G = ns.Stage
    if not (G and t) then return false end
    local script = O.Script(t)
    script.onDone = function(_, reached)
        if reached >= #t then S.Mine().told[t.key] = true end
    end
    if not G.Play(script) then return false end
    O.last = t.key
    ns.Note("stories: overheard %s (%s)", t.key, tostring(why))
    return true
end

---------------------------------------------------------------------------
-- When
---------------------------------------------------------------------------
function O.On() return S.On() and ns.db.overheard ~= false end

local function Fighting()
    return ns.Yes(Try(InCombatLockdown)) or ns.Yes(Try(UnitAffectingCombat, "player"))
end

function O.Step()
    if not O.On() then return end
    local now = GetTime()
    local kind, aboard = O.Where()
    if kind == false then
        if O.ride and now - O.ride.lastAt > O.APART then O.ride = nil end
        O.stillSince = nil
        return
    end
    O.Look()
    local ride = O.ride
    if not ride or now - ride.lastAt > O.APART then
        ride = { start = now, told = false }
        O.ride = ride
    end
    ride.lastAt = now
    if kind then ride.kind = kind end                       -- (the sea does not say which craft: the dock did)
    ride.aboard = aboard
    local ok, speed = pcall(GetUnitSpeed or function() return 0 end, "player")
    speed = ok and ns.Plain(speed)
    if type(speed) == "number" and speed > 0 and not aboard then O.stillSince = nil      -- (a deck moves under you)
    else O.stillSince = O.stillSince or now end
    if #O.looks == 0 or O.looks[#O.looks].where ~= O.Here() then
        O.looks[#O.looks + 1] = { where = O.Here(), at = now }
        while #O.looks > O.LOOKS do table.remove(O.looks, 1) end
    end
    if ride.told then return end
    local _, company = O.About()
    local k = company > 0 and O.COMPANY or 1
    local ready
    if aboard then ready = now - ride.start >= O.ABOARD * k
    else ready = O.stillSince ~= nil and now - O.stillSince >= O.WAIT * k end   -- (walking about: not waiting)
    if not ready or Fighting() then return end
    local G, C = ns.Stage, ns.Commentary
    if not G or G.Playing() or (C and C.Current()) then return end
    local t = O.Pick(ride.kind)
    if t and O.Tell(t, aboard and "aboard" or "waiting") then ride.told = true end
end

-- Where you are, in words (for the debug report)
function O.Here()
    local map = Num(Try(C_Map and C_Map.GetBestMapForUnit, "player"))
    return ("%s / %s (%s)"):format(Str(Try(GetRealZoneText)) or "?", Str(Try(GetSubZoneText)) or "-",
        map and tostring(map) or "no map")
end

function O.Describe()
    if ns.db and ns.db.overheard == false then return "overheard: off" end
    local about, n = O.About()
    local races = {}
    for race in pairs(about) do races[#races + 1] = race end
    table.sort(races)
    local via = {}
    for k, v in pairs(O.via) do via[#via + 1] = ("%s %d"):format(k, v) end
    table.sort(via)
    local looks = {}
    for _, l in ipairs(O.looks) do looks[#looks + 1] = l.where end
    local heard, all = 0, 0
    local side = Str(Try(UnitFactionGroup, "player"))
    for _, t in ipairs(side and O.pools[side] or {}) do
        all = all + 1
        if ns.db and S.Mine().told[t.key] then heard = heard + 1 end
    end
    local ride = O.ride
    return ("overheard: here %s; ride %s; players of your side about: %s (seen by %s); heard %d of %d%s; "
        .. "places seen on rides: %s"):format(O.Here(),
        ride and ("%s, %s, %s"):format(tostring(ride.kind), ride.aboard and "aboard" or "waiting",
            ride.told and "told" or "not yet") or "none",
        n > 0 and table.concat(races, ", ") or "none", #via > 0 and table.concat(via, ", ") or "nothing",
        heard, all, O.last and ("; last " .. O.last) or "", #looks > 0 and table.concat(looks, "; ") or "none yet")
end

local driver, acc = CreateFrame("Frame"), 0
driver:SetScript("OnUpdate", ns.Protect(function(_, dt)
    acc = acc + (dt or 0)
    if acc < 1 then return end
    acc = 0
    O.Step()
end))

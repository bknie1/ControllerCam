-- ControllerCam HUD: the field guide's places (the zones you walked, and the places within them).
-- Each zone you walk into is remembered: its name and the land it lies in, and the places within it you found (the
-- game's sub-zones: a town, a camp, a lake). For the account, what the place is; for each character, when it first
-- came there and at what level, and how often it came back (a visit is a new one after half an hour away).
-- What lives there, what was gathered and fished there and the work done there are read from the rest of the HUD
-- when the page is shown (GuidePages.lua): nothing is copied here.
-- The record is the journal's (Journal.lua).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local J = ns.GuideJournal

local P = { active = false }
ns.GuidePlaces = P

P.MOST = 400                 -- places remembered
P.SUBS_MOST = 40             -- places within one
P.AWAY = 1800                -- seconds away before coming back is another visit
P.CONTINENT = 2              -- the game's map type for a continent (Enum.UIMapType.Continent)

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok then return nil end
    return a, b
end
local function Str(v) v = ns.Plain(v); return (type(v) == "string" and v ~= "") and v or nil end
local function Count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

local function MapInfo(map)
    local info = C_Map and Try(C_Map.GetMapInfo, map)
    return type(info) == "table" and info or nil
end

-- The land a map lies in (its continent): its number and name, or nil
function P.Land(map)
    local seen = 0
    local at = map
    while type(at) == "number" and seen < 8 do
        local info = MapInfo(at)
        if not info then return nil end
        if tonumber(ns.Plain(info.mapType)) == P.CONTINENT then return at, Str(info.name) end
        at = tonumber(ns.Plain(info.parentMapID))
        seen = seen + 1
    end
    return nil
end

-- Where you are: the place's key (the game's map number, else the zone's name), its name, and the place within it
function P.Where()
    local G = ns.Guide
    local key, name = G.Here()
    if not key then return nil end
    local sub = Str(Try(GetSubZoneText))
    if sub == name then sub = nil end
    return key, name or G.ZoneName(key), sub
end

-- Walked into a zone, or into another part of it. quiet: arrived by logging in or through a loading screen, where a
-- new place is noted on the journal's page but not told in chat
function P.Visit(quiet)
    if not P.active then return false end
    if ns.Yes(Try(UnitOnTaxi, "player")) then return false end  -- (flown over is not walked: noted on landing)
    local key, name, sub = P.Where()
    if not (key and name) then return false end
    local places = J.Data().places
    local place = places[key]
    if not place then
        if Count(places) >= P.MOST then return false end
        place = { name = name, first = J.Now(), subs = {} }
        places[key] = place
        J.News("places", key, 1, quiet)
    end
    place.name = name
    if type(key) == "number" then
        local land, landName = P.Land(key)
        place.parent, place.continent = land, landName or place.continent
    end
    local inside, kind = Try(IsInInstance)
    if ns.Yes(inside) and Str(kind) then place.kind = Str(kind) end
    local mine = J.Mine().places
    local my = mine[key]
    local now = J.Now()
    if not my then
        local level = tonumber(ns.Plain(Try(UnitLevel, "player")))
        my = { first = now, level = level, visits = 0, subs = {} }
        mine[key] = my
    end
    if not my.last or now - my.last > P.AWAY then my.visits = my.visits + 1 end
    my.last = now
    if sub and Count(place.subs) < P.SUBS_MOST or (sub and place.subs[sub]) then
        if not place.subs[sub] then
            place.subs[sub] = true
            J.News("places", key, 2, true, sub)                -- (on the page, not in chat: they come thick and fast)
        end
        my.subs[sub] = my.subs[sub] or now
    end
    if ns.GuideWindow then ns.GuideWindow:Refresh() end
    return true
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event)
    local quiet = event == "PLAYER_ENTERING_WORLD"
    local function Visit() P.Visit(quiet) end
    if C_Timer and C_Timer.After then C_Timer.After(1, ns.Protect(Visit)) else Visit() end   -- (the names settle)
end))

function P.Listen(on)
    P.active = on and true or false
    events:UnregisterAllEvents()
    if on then
        for _, e in ipairs({ "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "PLAYER_ENTERING_WORLD",
                             "PLAYER_CONTROL_GAINED" }) do
            pcall(events.RegisterEvent, events, e)
        end
        if ns.Guide and ns.Guide.Unwide then ns.Guide.Unwide() end   -- (once: Guide.lua, G.Wide)
        P.Visit(true)
    end
end

function P.Describe()
    local places, mine = J.Data().places, J.Mine().places
    return ("places: %d known, %d walked by this character"):format(Count(places), Count(mine))
end

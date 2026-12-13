-- ControllerCam HUD: the field guide (what it knows).
-- Every fish, herb, ore and hide the HUD knows a gathering skill brings (RecipeData.lua), each with:
--   * where: the places it is said to be found (GuideData.lua, hearsay), and the places you took it yourself,
--     which come first once you have taken enough there to go by (ten). Your catches are the fish journal's
--     (FishLog.lua); herbs, ore and hides are counted here as you loot them, place by place.
--   * what it takes: the skill, against yours.
--   * what it pays: the auction house's price as you last saw it (Market.lua) and a vendor's, and what you hold.
-- And the Money page's picks: what to sell of what you hold, what to gather with the skills this character has,
-- and what to make with its recipes, each with its reasons. They go by the prices you have seen and nothing
-- else: a price for each one, never gold by the hour, and the guide says so.
-- Only read and counted: nothing is bought, sold, posted or made. The window is GuideWindow.lua.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local G = { active = false }
ns.Guide = G

G.KINDS = { "fishing", "herbalism", "mining", "skinning" }        -- what a gathering skill brings
G.PAGES = { "fishing", "herbalism", "mining", "skinning", "cloth", "item" }   -- and everything else you find
G.FOUND_MOST = 4000          -- other things remembered
G.FROM_MOST = 8              -- creatures remembered for one item
local TRADE_GOODS, CLOTH_SUB = 7, 5
G.ENOUGH = 10                -- taken at a place before your own share of it is gone by
G.TOP = 3                    -- places shown for an item
G.PICKS = 4                  -- picks of each sort on the Money page
G.WORTH = 100                -- a pick brings at least a silver
G.SPOT_YARDS = 30            -- two takings this near each other are one spot
G.SPOTS_MOST = 300           -- spots remembered of a kind on one map
G.MAP_YARDS = 4000           -- a map's width, where the game does not give it
G.MARKS = { 10, 50, 100, 250, 500, 1000 }   -- how many of a herb, ore, hide or fish taken: each mark is news
G.NOTABLE = 2                -- a first find of anything else is news from this quality up (green: uncommon)
local CUT = 0.95             -- what the auction house leaves you of a sale

local GREY, RED = "|cff9aa3b5", "|cffff6060"

-- The inks of the guide's words: pale on the dark look, dark on parchment, warm on the book's brown panel
-- (GuideWindow.lua says which). Coins are in the game's colours on a dark ground and in plain ink on parchment,
-- where silver would not show.
function G.Ink(parchment, brown)
    G.parchment, G.brown = parchment and true or false, brown and true or false
    if G.parchment then GREY, RED = "|cff5c4a32", "|cff8c1a10"
    elseif G.brown then GREY, RED = "|cffbfa984", "|cffff7a5c"
    else GREY, RED = "|cff9aa3b5", "|cffff6060" end
end
function G.Grey() return GREY end
function G.Coin(v)
    if G.parchment then return ns.Money(v) end
    return ns.MoneyColored(v)
end

local function Plain(v) if ns.IsSecret(v) then return nil end return v end
local function Data() return ns.GuideData or { items = {}, ZONES = {}, FISHING = {}, HOW = {} } end
local function Gather() return (ns.RecipeData and ns.RecipeData.gather) or {} end

local cloths
local function ClothRow(id)
    if not cloths then
        cloths = {}
        for _, row in ipairs(Data().CLOTH or {}) do cloths[row[1]] = row end
    end
    return cloths[id]
end

local function IsCloth(id)
    if ClothRow(id) then return true end
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not get then return false end
    local ok, _, _, _, _, _, class, sub = pcall(get, id)
    return ok and Plain(class) == TRADE_GOODS and Plain(sub) == CLOTH_SUB
end

-- Every item has a page: the gathering skill that brings it, "cloth", or "item" (everything else)
function G.Kind(id)
    if type(id) ~= "number" then return nil end
    return Gather()[id] or (IsCloth(id) and "cloth") or "item"
end

-- Is this one of the gathering skills' pages?
function G.Gathered(kind)
    return kind == "fishing" or kind == "herbalism" or kind == "mining" or kind == "skinning"
end

---------------------------------------------------------------------------
-- What you took, and where (herbs, ore and hides; your catches are the fish journal's)
---------------------------------------------------------------------------
-- { items = { [item] = { [place] = n } }, zones = { [kind] = { [place] = n } }, names = { [place] = its name } }
-- A place is the game's map number, or the zone's name where the game gives no number.
local function Counts(old)
    local out = {}
    for key, n in pairs(type(old) == "table" and old or {}) do
        if (type(key) == "number" or type(key) == "string") and tonumber(n) then out[key] = math.max(0, tonumber(n)) end
    end
    return out
end
ns.RegisterSaved("guideSeen", function(old)
    local seen = { items = {}, zones = {}, names = {}, spots = {}, found = {}, from = {}, marks = {} }
    if type(old) ~= "table" then return seen end
    for id, places in pairs(type(old.items) == "table" and old.items or {}) do
        if type(id) == "number" and type(places) == "table" then seen.items[id] = Counts(places) end
    end
    for kind, places in pairs(type(old.zones) == "table" and old.zones or {}) do
        if type(kind) == "string" and type(places) == "table" then seen.zones[kind] = Counts(places) end
    end
    for key, name in pairs(type(old.names) == "table" and old.names or {}) do
        if type(key) == "number" and type(name) == "string" then seen.names[key] = name end
    end
    for kind, maps in pairs(type(old.spots) == "table" and old.spots or {}) do
        if type(kind) == "string" and type(maps) == "table" then
            for map, list in pairs(maps) do
                local out = {}
                for _, s in ipairs(type(map) == "number" and type(list) == "table" and list or {}) do
                    local x, y = type(s) == "table" and tonumber(s.x), type(s) == "table" and tonumber(s.y)
                    if x and y and #out < G.SPOTS_MOST then
                        local items = {}
                        for id, n in pairs(Counts(s.items)) do
                            if type(id) == "number" then items[id] = n end
                        end
                        out[#out + 1] = { x = x, y = y, n = math.max(1, tonumber(s.n) or 1), items = items }
                    end
                end
                if #out > 0 then
                    seen.spots[kind] = seen.spots[kind] or {}
                    seen.spots[kind][map] = out
                end
            end
        end
    end
    for id, yes in pairs(type(old.found) == "table" and old.found or {}) do
        if type(id) == "number" and yes then seen.found[id] = true end
    end
    for id, who in pairs(type(old.from) == "table" and old.from or {}) do
        if type(id) == "number" and type(who) == "table" then
            local out = {}
            for name, n in pairs(who) do
                if type(name) == "string" and tonumber(n) then out[name] = math.max(1, tonumber(n)) end
            end
            if next(out) then seen.from[id] = out end
        end
    end
    for id, n in pairs(type(old.marks) == "table" and old.marks or {}) do
        if type(id) == "number" and tonumber(n) then seen.marks[id] = math.max(0, math.floor(tonumber(n))) end
    end
    return seen
end)

local function Seen()
    local db = ns.db
    if type(db.guideSeen) ~= "table" then db.guideSeen = { items = {}, zones = {}, names = {}, spots = {} } end
    for _, part in ipairs({ "spots", "found", "from", "marks" }) do
        if type(db.guideSeen[part]) ~= "table" then db.guideSeen[part] = {} end
    end
    return db.guideSeen
end

---------------------------------------------------------------------------
-- Spots: the very places on the map where something was taken
---------------------------------------------------------------------------
-- spots = { [kind] = { [map] = { { x, y (on the map, 0 to 1), n = visits, items = { [item] = how many } } } } }
-- The kinds are open: the guide's own are its gathering skills, and any other part of the HUD may keep its own
-- kind of spot here (G.Mark) and ask for the ones near you (G.Near). Merchants, with what they sell, are
-- Sellers.lua's.
local function Yards(map, x1, y1, x2, y2)
    local S = ns.Sellers
    if S and S.World then
        local c1, n1, w1 = S.World(map, x1, y1)
        local c2, n2, w2 = S.World(map, x2, y2)
        if c1 and c1 == c2 then return math.sqrt((n1 - n2) ^ 2 + (w1 - w2) ^ 2) end
    end
    return math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2) * G.MAP_YARDS
end

local function StandingAt()
    local S = ns.Sellers
    if not (S and S.Here) then return nil end
    return S.Here()
end

-- A visit to a spot is remembered: a kind ("mining", or a kind of your own), what was taken there ({ [item] =
-- how many }, or nothing), and the place (where you stand, when none is given). A spot within G.SPOT_YARDS of
-- one already known is that one. Returns the spot, or nil where the game does not say where you are.
function G.Mark(kind, items, map, x, y)
    if type(kind) ~= "string" or kind == "" then return nil end
    if not map then map, x, y = StandingAt() end
    x, y = tonumber(x), tonumber(y)
    if not (type(map) == "number" and x and y) then return nil end
    local spots = Seen().spots
    spots[kind] = spots[kind] or {}
    local list = spots[kind][map] or {}
    spots[kind][map] = list
    local best, dist
    for _, s in ipairs(list) do
        local d = Yards(map, x, y, s.x, s.y)
        if d <= G.SPOT_YARDS and (not dist or d < dist) then best, dist = s, d end
    end
    if not best then
        if #list >= G.SPOTS_MOST then                              -- full: the least visited makes room
            local least = 1
            for i, s in ipairs(list) do
                if s.n < list[least].n then least = i end
            end
            table.remove(list, least)
        end
        best = { x = x, y = y, n = 0, items = {} }
        list[#list + 1] = best
    end
    best.n = best.n + 1
    for id, n in pairs(type(items) == "table" and items or {}) do
        if type(id) == "number" then best.items[id] = (best.items[id] or 0) + math.max(1, tonumber(n) or 1) end
    end
    return best
end

-- The spots of a kind on a map (yours to read, not to change)
function G.Spots(kind, map)
    local maps = Seen().spots[kind or ""]
    return maps and maps[map] or {}
end

-- The nearest spot of a kind on the map you stand on, within so many yards (any distance when not said), and
-- how far. With an item: only spots that gave it.
function G.Near(kind, yards, id)
    local map, x, y = StandingAt()
    if not map then return nil end
    local best, dist
    for _, s in ipairs(G.Spots(kind, map)) do
        if not id or s.items[id] then
            local d = Yards(map, x, y, s.x, s.y)
            if (not yards or d <= yards) and (not dist or d < dist) then best, dist = s, d end
        end
    end
    return best, dist
end

-- The spots you know for an item: how many in all, how many on the map you stand on, how far the nearest of
-- those is, and the map with the most
function G.Known(id)
    local kind = G.Kind(id)
    local hereMap = StandingAt()
    local total, here, most, mostN = 0, 0, nil, 0
    for map, list in pairs(Seen().spots[kind or ""] or {}) do
        local n = 0
        for _, s in ipairs(list) do
            if s.items[id] then n = n + 1 end
        end
        total = total + n
        if map == hereMap then here = n end
        if n > mostN or (n == mostN and n > 0 and most and map < most) then most, mostN = map, n end
    end
    local _, nearest = nil, nil
    if here > 0 then _, nearest = G.Near(kind, nil, id) end
    return total, here, nearest, most
end

-- A map of a whole land (a continent, the world), not of a zone: the game answers with one where it has no map of
-- the zone (in a cave, at sea, in some dungeons, for a moment as you come in), and every such place was once
-- filed under it, named after the last zone it was (the user, 2026-12-13: Kalimdor's map 1414 became "Warsong
-- Gulch", with Wailing Caverns' creatures and Elder Rise in it). Its type, else these known ones
G.WIDE = { [946] = true, [947] = true, [1414] = true, [1415] = true }
G.ZONE_TYPE = 3                                     -- (Enum.UIMapType: 0 cosmic, 1 world, 2 continent, 3 zone)
function G.Wide(map)
    if type(map) ~= "number" then return false end
    local ok, info = false, nil
    if C_Map and C_Map.GetMapInfo then ok, info = pcall(C_Map.GetMapInfo, map) end
    local kind = ok and type(info) == "table" and tonumber(Plain(info.mapType))
    if kind then return kind < G.ZONE_TYPE end
    return G.WIDE[map] or false
end

-- Where you stand: the place's key and its name (the zone's name for a key where the game's map is a land's)
function G.Here()
    local name = Plain(GetRealZoneText and GetRealZoneText()) or Plain(GetZoneText and GetZoneText())
    name = (type(name) == "string" and name ~= "") and name or nil
    local map
    if C_Map and C_Map.GetBestMapForUnit then
        local ok, id = pcall(C_Map.GetBestMapForUnit, "player")
        id = ok and Plain(id)
        if type(id) == "number" and not G.Wide(id) then map = id end
    end
    return map or name, name
end

-- What was filed under a land's map is taken out, once: there is no knowing which zone each part was from
-- (places, the places within them, the creatures seen there, what was gathered there)
function G.Unwide()
    local db = ns.db
    if not db or db.guideUnwide then return 0 end
    local gone = 0
    local function Strip(t)
        if type(t) ~= "table" then return end
        for k in pairs(t) do
            if G.Wide(k) then t[k] = nil; gone = gone + 1 end
        end
    end
    local seen = Seen()
    for _, places in pairs(seen.items) do Strip(places) end
    for _, places in pairs(seen.zones) do Strip(places) end
    for _, maps in pairs(seen.spots or {}) do Strip(maps) end
    Strip(seen.names)
    local J = ns.GuideJournal
    local data = J and J.Data()
    if type(data) == "table" then
        Strip(data.places)
        for _, char in pairs(type(data.chars) == "table" and data.chars or {}) do
            if type(char) == "table" then Strip(char.places) end
        end
        for _, e in pairs(type(data.beasts) == "table" and data.beasts or {}) do
            if type(e) == "table" then Strip(e.maps) end
        end
    end
    db.guideUnwide = true
    if gone > 0 then ns.Note(("field guide: %d records filed under a land's map taken out"):format(gone)) end
    return gone
end

function G.Note(id, count)
    local kind = G.Kind(id)
    local key, name = G.Here()
    if not (kind and key) then return false end
    count = math.max(1, tonumber(count) or 1)
    local seen = Seen()
    seen.items[id] = seen.items[id] or {}
    seen.items[id][key] = (seen.items[id][key] or 0) + count
    if G.Gathered(kind) then                                       -- (a share of the day's gathering means something)
        seen.zones[kind] = seen.zones[kind] or {}
        seen.zones[kind][key] = (seen.zones[kind][key] or 0) + count
    end
    if type(key) == "number" and name then seen.names[key] = name end
    return true
end

-- Something you came across: it has an entry from now on (true: it is new)
local foundCount
function G.Find1(id)
    local found = Seen().found
    if found[id] then return false end
    if not foundCount then
        foundCount = 0
        for _ in pairs(found) do foundCount = foundCount + 1 end
    end
    if foundCount < G.FOUND_MOST then
        found[id] = true
        foundCount = foundCount + 1
        return true
    end
    return false
end

-- Is a first find worth a line on the Recent page? A herb, ore, hide, fish or cloth always (each has a page of its
-- own); anything else when it is green or better, by the colour of its link (or the game's word). Grey and white
-- loot is found by the dozen and would push everything else off the page.
G.QUALITY = { ["9d9d9d"] = 0, ffffff = 1, ["1eff00"] = 2, ["0070dd"] = 3, a335ee = 4, ff8000 = 5, e6cc80 = 6 }
function G.Notable(id, link, kind)
    if kind and kind ~= "item" then return true end
    local hex = type(link) == "string" and link:match("^|c%x%x(%x%x%x%x%x%x)")
    local q = hex and G.QUALITY[hex:lower()]
    if not q and C_Item and C_Item.GetItemQualityByID then
        local ok, v = pcall(C_Item.GetItemQualityByID, id)
        q = ok and tonumber(Plain(v)) or nil
    end
    return (q or 0) >= G.NOTABLE
end

-- How many of a herb, ore, hide or fish you have taken, everywhere; a mark passed (G.MARKS) is news. took: how many
-- this time, so that marks passed before the guide counted them are not told as new.
function G.Tally(id, took)
    local total = 0
    for _, t in pairs(G.Taken(id)) do total = total + t.n end
    local function Reached(n)
        local at = 0
        for i, m in ipairs(G.MARKS) do if n >= m then at = i end end
        return at
    end
    local marks = Seen().marks
    local told = marks[id] or Reached(total - (tonumber(took) or 0))
    local now = Reached(total)
    if now > told and ns.GuideJournal then ns.GuideJournal.News("item", id, now + 1, true, nil, G.MARKS[now]) end
    marks[id] = math.max(told, now)
    return total
end

-- What is already in your bags and banks counts as found
function G.FindHeld()
    for _, rec in pairs((ns.db and ns.db.inventory) or {}) do
        for _, part in ipairs({ type(rec) == "table" and rec.bags or false, type(rec) == "table" and rec.bank or false }) do
            for id in pairs(type(part) == "table" and part or {}) do
                if type(id) == "number" then G.Find1(id) end
            end
        end
    end
end

-- What it dropped from, when the game shows that: the creature you have targeted (or point at) is the one looted
function G.NoteFrom(slot, id)
    if not (GetLootSourceInfo and UnitGUID and UnitName) then return end
    local ok, guid = pcall(GetLootSourceInfo, slot)
    guid = ok and Plain(guid)
    if type(guid) ~= "string" or not guid:find("^Creature%-") then return end
    for _, unit in ipairs({ "target", "mouseover", "npc" }) do
        local okG, theirs = pcall(UnitGUID, unit)
        if okG and not ns.IsSecret(theirs) and theirs == guid then
            local okN, name = pcall(UnitName, unit)
            name = okN and Plain(name)
            if type(name) == "string" and name ~= "" then
                local from = Seen().from
                local who = from[id] or {}
                local n = 0
                for _ in pairs(who) do n = n + 1 end
                if who[name] or n < G.FROM_MOST then
                    who[name] = (who[name] or 0) + 1
                    from[id] = who
                end
            end
            return
        end
    end
end

-- What came up in the loot: a herb, an ore, a stone or a hide is counted where you stand. (Nothing off a
-- fishing line: the fish journal counts those.)
local read = false
function G:Read()
    if read or not self.active then return end
    if not (GetNumLootItems and GetLootSlotLink) then return end
    local fishing = false
    if IsFishingLoot then
        local ok, yes = pcall(IsFishingLoot)
        fishing = ok and ns.Yes(yes) or false
    end
    read = true
    local any = false
    local taken = {}                                               -- [kind] = { [item] = how many }: one spot each
    local okN, n = pcall(GetNumLootItems)
    for i = 1, (okN and tonumber(Plain(n))) or 0 do
        local okL, link = pcall(GetLootSlotLink, i)
        link = okL and Plain(link)
        local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
        local kind = id and G.Kind(id)
        if id and G.Find1(id) and G.Notable(id, link, kind) and ns.GuideJournal then
            ns.GuideJournal.News("item", id, 1, true)               -- (on the Recent page, not in chat)
        end
        if kind and (not fishing or kind == "fishing" or not G.Gathered(kind)) and (fishing or kind ~= "fishing") then
            local count
            if GetLootSlotInfo then
                local ok, _, _, c = pcall(GetLootSlotInfo, i)
                count = ok and tonumber(Plain(c))
            end
            -- the count by place is the fish journal's for fish; the spot on the map is kept here for all
            if kind ~= "fishing" then any = G.Note(id, count) or any end
            if not fishing then
                G.NoteFrom(i, id)
                if ns.Bestiary then ns.Bestiary.Loot(i, id, count, kind) end   -- (what the creature carried)
            end
            if G.Gathered(kind) then
                taken[kind] = taken[kind] or {}
                taken[kind][id] = (taken[kind][id] or 0) + math.max(1, count or 1)
            end
            any = true
        end
    end
    for kind, items in pairs(taken) do
        any = (G.Mark(kind, items) and true) or any
        for id, n in pairs(items) do G.Tally(id, n) end
    end
    if any and ns.GuideWindow then ns.GuideWindow:Refresh() end
end

---------------------------------------------------------------------------
-- Names, skills, what you hold
---------------------------------------------------------------------------
function G.Name(id)
    local P = ns.Professions
    local name = P and P.ItemName(id) or ("item " .. tostring(id))
    if name == "item " .. tostring(id) and C_Item and C_Item.RequestLoadItemDataByID then
        pcall(C_Item.RequestLoadItemDataByID, id)                  -- (not seen yet: asked for, there next time)
    end
    return name
end

function G.ZoneName(map, known)
    if type(map) == "number" then
        if C_Map and C_Map.GetMapInfo then
            local ok, info = pcall(C_Map.GetMapInfo, map)
            local name = ok and type(info) == "table" and Plain(info.name)
            if type(name) == "string" and name ~= "" then return name end
        end
        return Data().ZONES[map] or Seen().names[map] or known or ("map " .. map)
    end
    return known or tostring(map)
end

local function Me() return ns.Inventory and ns.Inventory.Me and ns.Inventory.Me() end

local function Skill(kind)
    local me = Me()
    if not me then return nil end
    if kind == "mining" then
        local rec = ns.db.inventory and ns.db.inventory[me]
        return rec and type(rec.prof) == "table" and rec.prof.mining or nil
    end
    local mine = ns.db.gatherSkills and ns.db.gatherSkills[me]
    return mine and mine[kind] or nil
end

-- Your skill in it on this character (nil: not learned)
function G.MySkill(kind)
    local s = Skill(kind)
    return s and tonumber(s.rank) or nil
end

local KIND_SPELL = { mining = 2575, fishing = 7620, skinning = 8613 }
function G.KindName(kind)
    local s = Skill(kind)
    if s and type(s.name) == "string" then return s.name end
    local get = (C_Spell and C_Spell.GetSpellName) or GetSpellInfo
    if get and KIND_SPELL[kind] then
        local ok, name = pcall(get, KIND_SPELL[kind])
        name = ok and Plain(name)
        if type(name) == "string" and name ~= "" then return name end
    end
    return (kind == "mining" and L["Mining"]) or (kind == "herbalism" and L["Herbalism"])
        or (kind == "skinning" and L["Skinning"]) or L["Fishing"]
end

function G.Need(id)
    local d = Data().items[id]
    return d and d.skill or nil
end

-- How many you hold: all of them, in this character's bank, on your other characters of this realm
function G.Hold(id)
    local me = Me()
    local all = ns.db.inventory or {}
    local own = me and all[me]
    local bags = own and type(own.bags) == "table" and own.bags[id] or 0
    local bank = own and type(own.bank) == "table" and own.bank[id] or 0
    if GetItemCount then
        local ok, n = pcall(GetItemCount, id)
        n = ok and tonumber(Plain(n))
        if n and n > bags then bags = n end
    end
    local realm = me and me:match("%-(.*)$")
    local others = 0
    for who, rec in pairs(all) do
        if who ~= me and type(rec) == "table" and (not realm or who:match("%-(.*)$") == realm) then
            others = others + (type(rec.bags) == "table" and rec.bags[id] or 0)
                + (type(rec.bank) == "table" and rec.bank[id] or 0)
        end
    end
    return bags + bank + others, bank, others
end

---------------------------------------------------------------------------
-- Where
---------------------------------------------------------------------------
-- Your own takings of an item: [place] = { key, map, name, n = of it, total = of everything of its kind there }
function G.Taken(id)
    local out = {}
    local kind = G.Kind(id)
    if kind == "fishing" then
        local log = ns.db.fishLog
        for name, z in pairs(type(log) == "table" and type(log.zones) == "table" and log.zones or {}) do
            if type(z) == "table" then
                local key = tonumber(z.map) or name
                local e = out[key] or { key = key, map = tonumber(z.map), name = name, n = 0, total = 0 }
                e.n = e.n + (type(z.fish) == "table" and tonumber(z.fish[id]) or 0)
                e.total = e.total + (tonumber(z.n) or 0)
                out[key] = e
            end
        end
        return out
    end
    local seen = Seen()
    if not G.Gathered(kind) then
        for key, n in pairs(seen.items[id] or {}) do
            out[key] = { key = key, map = type(key) == "number" and key or nil, name = seen.names[key], n = n, total = 0 }
        end
        return out
    end
    local totals = seen.zones[kind or ""] or {}
    for key, total in pairs(totals) do
        out[key] = { key = key, map = type(key) == "number" and key or nil, name = seen.names[key],
                     n = (seen.items[id] and seen.items[id][key]) or 0, total = total }
    end
    return out
end

-- The places for an item, the best first:
--   1. where you took enough to go by (G.ENOUGH) and it was among them: by its share of what you took there;
--   2. where it is said to be (hearsay), in the order given, with what little you took there so far;
--   3. where you took a few and nobody had said;
--   4. last, where it is said to be but was not in the many you took.
-- Each: { map, name, n, total, share (when there is enough to go by), repute (said to be there), low and sure
-- (fishing: the skill to cast there, and for none to get away), far (beyond your skill), slips (some get away) }
function G.Places(id)
    local D = Data()
    local d = D.items[id]
    local src = d and d.with and D.items[d.with] or d
    local kind = G.Kind(id)
    local taken = G.Taken(id)
    local my = G.MySkill(kind or "")
    local function Row(key, t, repute)
        local map = type(key) == "number" and key or nil
        local r = { key = key, map = map, name = G.ZoneName(key, t and t.name), n = t and t.n or 0,
                    total = t and t.total or 0, repute = repute or false }
        if r.total >= G.ENOUGH then r.share = r.n / r.total end
        local water = kind == "fishing" and map and D.FISHING[map]
        if water then
            r.low, r.sure = water[1], water[2]
            if my then
                r.far = my < r.low
                r.slips = not r.far and my < r.sure
            end
        end
        return r
    end
    local said = {}
    for _, map in ipairs(src and src.at or {}) do said[map] = true end
    local proven, few, empty, out = {}, {}, {}, {}
    for key, t in pairs(taken) do
        if t.n > 0 and t.total >= G.ENOUGH then proven[#proven + 1] = Row(key, t, said[key])
        elseif t.n > 0 and not said[key] then few[#few + 1] = Row(key, t, false) end
    end
    table.sort(proven, function(a, b)
        if a.share ~= b.share then return a.share > b.share end
        return a.name < b.name
    end)
    table.sort(few, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        return a.name < b.name
    end)
    for _, r in ipairs(proven) do out[#out + 1] = r end
    for _, map in ipairs(src and src.at or {}) do
        local t = taken[map]
        if not (t and t.n > 0 and t.total >= G.ENOUGH) then
            local r = Row(map, t, true)
            if r.share == 0 then empty[#empty + 1] = r else out[#out + 1] = r end
        end
    end
    for _, r in ipairs(few) do out[#out + 1] = r end
    for _, r in ipairs(empty) do out[#out + 1] = r end
    return out
end

-- Can this character gather it now? false with "skill" (not learned), "need" (too hard yet) or "far" (every
-- water it swims in is beyond your skill)
function G.Reach(id)
    local kind = G.Kind(id)
    if not G.Gathered(kind) then return true end                    -- (anyone can pick it up)
    local my = G.MySkill(kind)
    if not my then return false, "skill" end
    local need = G.Need(id)
    if need and my < need then return false, "need" end
    if kind == "fishing" then
        local any, near = false, false
        for _, r in ipairs(G.Places(id)) do
            if r.low then
                any = true
                if not r.far then near = true end
            end
        end
        if any and not near then return false, "far" end
    end
    return true
end

-- The first place of an item that is not beyond your skill
function G.BestPlace(id)
    for _, r in ipairs(G.Places(id)) do
        if not r.far and r.share ~= 0 then return r end
    end
end

-- The places in words, and whether any of it is hearsay
function G.WhereLines(id)
    local D = Data()
    local kind = G.Kind(id)
    local lines, hearsay = {}, false
    local places = G.Places(id)
    for i = 1, math.min(G.TOP, #places) do
        local r = places[i]
        local note
        if r.share and r.share > 0 then
            note = L["%d%% of your %d here"]:format(math.floor(r.share * 100 + 0.5), r.total)
        elseif r.share then
            note = L["none in your %d here"]:format(r.total)
        elseif r.n > 0 then
            note = L["%d taken here so far"]:format(r.n)
        else
            note = L["by repute"]
            hearsay = true
        end
        local line = ("%d. %s  %s%s|r"):format(i, r.name, GREY, note)
        if r.far then
            line = line .. "  " .. RED .. L["needs %s %d"]:format(G.KindName("fishing"), r.low) .. "|r"
        elseif r.slips then
            line = line .. "  " .. GREY .. L["some get away below %d"]:format(r.sure) .. "|r"
        end
        lines[#lines + 1] = line
    end
    local d = D.items[id]
    local words = {}
    for _, how in ipairs(d and d.how or {}) do
        if D.HOW[how] then words[#words + 1] = D.HOW[how] end
    end
    if #words > 0 then lines[#lines + 1] = GREY .. table.concat(words, "; ") .. "|r" end
    local total, here, nearest, most = G.Known(id)
    if here > 0 and nearest then
        lines[#lines + 1] = L["Spots you know on this map: %d. The nearest is %d yards off."]:format(here,
            math.floor(nearest + 0.5))
    elseif total > 0 and most then
        lines[#lines + 1] = L["Spots you know: %d, the most of them in %s."]:format(total, G.ZoneName(most))
    end
    local cloth = ClothRow(id)
    if cloth and cloth[2] then
        lines[#lines + 1] = GREY .. L["By repute, off humanoids of about level %d to %d."]:format(cloth[2], cloth[3]) .. "|r"
    end
    if #places == 0 and not G.Gathered(kind) then
        lines[#lines + 1] = GREY .. L["No place noted yet. Loot one and the place is noted."] .. "|r"
    elseif #places == 0 then
        lines[#lines + 1] = GREY .. (kind == "skinning" and L["Beasts live everywhere, so no one place is best."]
            or L["No place known yet. Take one and the place is noted."]) .. "|r"
    end
    return lines, hearsay
end

---------------------------------------------------------------------------
-- What it pays
---------------------------------------------------------------------------
local function Chance(id)
    local M = ns.Market
    return (M.SellChance and M.SellChance(id)) or M.CHANCE or 0.7
end

local function ChanceLine(id)
    local M = ns.Market
    local p, why = M.SellChance(id)
    if not p then return nil end
    local text = L["%d%% likely to sell"]:format(math.floor(p * 100 + 0.5))
    local words = {}
    for i = 1, math.min(2, #(why or {})) do words[#words + 1] = why[i].text end
    if #words > 0 then text = text .. ": " .. table.concat(words, ", ") end
    return GREY .. text .. "|r"
end

local function HoldLine(id)
    local total, bank, others = G.Hold(id)
    if total <= 0 then return nil end
    local parts = {}
    if bank > 0 then parts[#parts + 1] = L["%d in the bank"]:format(bank) end
    if others > 0 then parts[#parts + 1] = L["%d on your other characters"]:format(others) end
    local line = L["You hold %d"]:format(total)
    if #parts > 0 then line = line .. GREY .. "  (" .. table.concat(parts, ", ") .. ")|r" end
    return line
end

-- What an item is, in the game's own words: "Trade Goods, Cloth"
local function TypeLine(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not get then return nil end
    local ok, _, _, _, _, _, class, sub = pcall(get, id)
    class, sub = ok and Plain(class), ok and Plain(sub)
    if type(class) ~= "string" or class == "" then return nil end
    if type(sub) == "string" and sub ~= "" and sub ~= class then return class .. ", " .. sub end
    return class
end

-- What creatures you got it from, the most often first
local function FromLine(id)
    local who = {}
    for name, n in pairs(Seen().from[id] or {}) do who[#who + 1] = { name, n } end
    table.sort(who, function(a, b)
        if a[2] ~= b[2] then return a[2] > b[2] end
        return a[1] < b[1]
    end)
    local parts = {}
    for i = 1, math.min(3, #who) do parts[#parts + 1] = ("%s (%d)"):format(who[i][1], who[i][2]) end
    return #parts > 0 and L["Taken from: %s"]:format(table.concat(parts, ", ")) or nil
end

-- What it goes into: what the HUD's recipes, your professions' and the levelling guides make with it
function G.Into(id)
    local out, have = {}, {}
    local function Add(product)
        if type(product) == "number" and product ~= id and not have[product] then
            have[product] = true
            out[#out + 1] = product
        end
    end
    local P = ns.Professions
    if P and P.GuideIndex then
        for _, u in ipairs(P.GuideIndex().uses[id] or {}) do Add(u.p) end
    end
    for _, book in ipairs({ ns.RecipeData and ns.RecipeData.cooking, ns.RecipeData and ns.RecipeData.firstaid }) do
        for _, r in pairs(book or {}) do
            for i = 1, #(type(r) == "table" and type(r.r) == "table" and r.r or {}) - 1, 2 do
                if r.r[i] == id then Add(r.p) end
            end
        end
    end
    for product, made in pairs((ns.db and ns.db.skillMakes) or {}) do
        if type(made) == "table" and type(made.r) == "table" and made.r[id] then Add(product) end
    end
    table.sort(out)
    return out
end

local function IntoLine(id)
    local products = G.Into(id)
    local names = {}
    for _, product in ipairs(products) do
        local name = G.Name(product)
        if not name:find("^item %d") then names[#names + 1] = name end
    end
    if #names == 0 then return nil end
    return L["Goes into: %s"]:format(ns.NameList(names, 4))
end

-- A merchant you have met who sells it
local function SoldLine(id)
    local S = ns.Sellers
    if not (S and S.All) then return nil end
    local who = {}
    for _, seller in pairs(S.All()) do
        if seller.items[id] then who[#who + 1] = seller.zone and (seller.name .. ", " .. seller.zone) or seller.name end
    end
    table.sort(who)
    if #who == 0 then return nil end
    return L["Sold by: %s"]:format(who[1] .. (#who > 1 and (" +" .. (#who - 1)) or ""))
end

-- An item's facts, a line each: the skill it takes against yours, its prices, what you hold
function G.Facts(id)
    local M = ns.Market
    local lines = {}
    local kind = G.Kind(id)
    lines[#lines + 1] = TypeLine(id)
    if G.Gathered(kind) then
        local my, need = G.MySkill(kind), G.Need(id)
        if not my then
            lines[#lines + 1] = RED .. L["%s: not learned on this character"]:format(G.KindName(kind)) .. "|r"
        elseif need then
            local text = L["Needs %s %d (yours: %d)"]:format(G.KindName(kind), need, my)
            lines[#lines + 1] = (my < need and RED or GREY) .. text .. "|r"
        end
    end
    local price, t = M.Auction(id)
    if price then
        local line = L["Auction"] .. ": " .. G.Coin(price) .. GREY .. "  (" .. M.Ago(t) .. ")|r"
        local usual = M.Usual(id, 7)
        if usual and math.abs(usual - price) > price * 0.1 then
            line = line .. GREY .. "  " .. L["usually %s"]:format(ns.Money(usual)) .. "|r"
        end
        lines[#lines + 1] = line
        lines[#lines + 1] = ChanceLine(id)
    else
        lines[#lines + 1] = L["Auction"] .. ": " .. GREY .. L["no price yet"] .. "|r"
    end
    local vendor = M.Vendor(id)
    if vendor then lines[#lines + 1] = L["Vendor"] .. ": " .. G.Coin(vendor) end
    lines[#lines + 1] = HoldLine(id)
    local n = table.maxn(lines)
    for _, line in ipairs({ FromLine(id) or false, SoldLine(id) or false, IntoLine(id) or false }) do
        if line then n = n + 1; lines[n] = line end
    end
    local out = {}
    for i = 1, table.maxn(lines) do if lines[i] then out[#out + 1] = lines[i] end end
    return out
end

-- Did you ever take one yourself, anywhere?
function G.Took(id)
    for _, t in pairs(G.Taken(id)) do
        if t.n > 0 then return true end
    end
    return false
end

-- A page's items: { id, name, price, need, out (not yours to gather yet) }, by name, or the dearest first.
-- All of them, only those within your skill (2), or only those you have taken yourself (3).
function G.List(kind, byPrice, filter)
    local M = ns.Market
    local out = {}
    local ids = {}
    if G.Gathered(kind) then
        for id, k in pairs(Gather()) do
            if k == kind then ids[#ids + 1] = id end
        end
    else
        G.FindHeld()
        local have = {}
        if kind == "cloth" then                                    -- (the cloths are there before you find them)
            for _, row in ipairs(Data().CLOTH or {}) do have[row[1]] = true; ids[#ids + 1] = row[1] end
        end
        for id in pairs(Seen().found) do
            if not have[id] and G.Kind(id) == kind then ids[#ids + 1] = id end
        end
    end
    for _, id in ipairs(ids) do
            local far = not G.Reach(id)
            if not ((filter == 2 and far) or (filter == 3 and not G.Took(id))) then
                out[#out + 1] = { id = id, name = G.Name(id), price = M.Auction(id), need = G.Need(id), out = far }
            end
    end
    table.sort(out, function(a, b)
        if byPrice and (a.price or -1) ~= (b.price or -1) then return (a.price or -1) > (b.price or -1) end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return out
end

-- Which page an item is on, and where on it: the item by its number, its link or a piece of its name
function G.Find(what)
    if type(what) ~= "string" or what == "" then return nil end
    local id = tonumber(what) or tonumber(what:match("item:(%d+)"))
    local piece = what:lower()
    for _, kind in ipairs(G.PAGES) do
        for i, e in ipairs(G.List(kind)) do
            if e.id == id or (not id and e.name:lower():find(piece, 1, true)) then return kind, i, e.id end
        end
    end
end

---------------------------------------------------------------------------
-- The Money page: what is worth your time, by the prices you have seen
---------------------------------------------------------------------------
local function Top(list)
    table.sort(list, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return a.id < b.id
    end)
    while #list > G.PICKS do table.remove(list) end
    return list
end

-- What you hold (this character's bags and bank) that the auction house pays for
local function SellPicks()
    local M = ns.Market
    local out = {}
    local me = Me()
    local own = me and ns.db.inventory and ns.db.inventory[me]
    if type(own) ~= "table" then return out end
    local counts = {}
    for _, part in ipairs({ own.bags, own.bank }) do
        for id, n in pairs(type(part) == "table" and part or {}) do
            if type(id) == "number" and tonumber(n) then counts[id] = (counts[id] or 0) + n end
        end
    end
    for id, n in pairs(counts) do
        local price = M.Auction(id)
        if price and n > 0 then
            local ok, verdict, _, want = pcall(M.Verdict, id)
            local sells = ok and (verdict == "auction"
                or (verdict == "keep" and type(want) == "table" and want.unsure and want.fetch))
            if sells then
                local chance = (type(want) == "table" and want.chance) or Chance(id)
                local total = price * CUT * n
                if total * chance >= G.WORTH then
                    out[#out + 1] = { group = "sell", id = id, count = n, price = price, chance = chance,
                                      total = total, score = total * chance }
                end
            end
        end
    end
    return Top(out)
end

-- What this character's gathering skills can bring now, by what one of it sells for. Also how many of them
-- have no price to go by.
local function GatherPicks()
    local M = ns.Market
    local out, unpriced = {}, 0
    for id in pairs(Gather()) do
        if G.Reach(id) then
            local price = M.Auction(id)
            if not price then
                unpriced = unpriced + 1
            elseif price >= (M.MIN_PRICE or 25) then
                local chance = Chance(id)
                out[#out + 1] = { group = "gather", id = id, price = price, chance = chance,
                                  score = price * CUT * chance }
            end
        end
    end
    return Top(out), unpriced
end

-- What this character's recipes make for more than the materials cost (Professions.MakeCost)
local function CraftPicks()
    local P = ns.Professions
    local out, seen = {}, {}
    if not (P and P.MakeCost and P.Characters) then return out end
    local function Try(product, name)
        if type(product) ~= "number" or seen[product] then return end
        seen[product] = true
        local c = P.MakeCost(product)
        if c and c.profit and c.profit >= G.WORTH / 2 then
            local chance = Chance(product)
            out[#out + 1] = { group = "craft", id = product, price = c.price, cost = c.cost, profit = c.profit,
                              chance = chance, with = name, at = c.at, score = c.profit * chance }
        end
    end
    for c in P.Characters() do
        if c.mine then
            for _, p in pairs(c.rec.prof) do
                for _, list in pairs(type(p.crafts) == "table" and p.crafts or {}) do
                    for _, k in ipairs(type(list) == "table" and list or {}) do Try(k.p, p.name) end
                end
            end
            local mining = c.rec.prof.mining
            for _, s in pairs(mining and P.SMELT or {}) do Try(s[1], mining.name) end
        end
    end
    return Top(out)
end

-- The picks, in one list: what to sell, then what to gather, then what to make. And how many things you could
-- gather have no price yet.
function G.Picks()
    local out = {}
    local gather, unpriced = GatherPicks()
    for _, list in ipairs({ SellPicks(), gather, CraftPicks() }) do
        for _, row in ipairs(list) do
            row.name = G.Name(row.id)
            out[#out + 1] = row
        end
    end
    return out, unpriced
end

-- A pick in a few words, for its row
function G.PickWords(row)
    if row.group == "sell" then
        return L["Sell: %d to hand, about %s"]:format(row.count, ns.Money(math.floor(row.total + 0.5)))
    elseif row.group == "gather" then
        return L["Gather: %s each"]:format(ns.Money(row.price))
    end
    return L["Make: %s over its materials"]:format(ns.Money(math.floor(row.profit + 0.5)))
end

-- A pick's reasons, a line each
function G.PickLines(row)
    local M = ns.Market
    local lines = {}
    local function add(text) if text then lines[#lines + 1] = text end end
    if row.group == "sell" then
        add(HoldLine(row.id))
        add(L["They sell for %s each: about %s for the lot, after the house's cut."]:format(
            G.Coin(row.price), G.Coin(math.floor(row.total + 0.5))))
        add(ChanceLine(row.id))
    elseif row.group == "gather" then
        add(L["Sells for %s each at the auction house."]:format(G.Coin(row.price)))
        add(ChanceLine(row.id))
        add(HoldLine(row.id))
        add(GREY .. L["These are prices for one of each. How many you gather in an hour is up to you."] .. "|r")
    else
        add(L["Materials"] .. ": " .. G.Coin(math.floor(row.cost + 0.5)))
        add(L["Auction"] .. ": " .. G.Coin(row.price))
        add(L["Profit"] .. ": " .. (G.parchment and "+" or "|cff6fe06a+|r") .. G.Coin(math.floor(row.profit + 0.5))
            .. GREY .. "  " .. L["after the house's cut"] .. "|r")
        add(ChanceLine(row.id))
        if row.with then add(GREY .. L["Made with your %s."]:format(row.with) .. "|r") end
    end
    local _, t = M.Auction(row.id)
    local days = t and math.floor(((time and time() or 0) - t) / 86400) or 0
    if days >= 3 then add(GREY .. L["these prices are %d days old"]:format(days) .. "|r") end
    return lines
end

-- The Money page in a line: what it goes by
function G.MoneyWords(unpriced)
    local M = ns.Market
    if not M.HasData() then
        return L["Few prices to go by yet. Visit an auction house to fill in this page."]
    end
    local text = L["What pays, by the prices you last saw at the auction house."]
    if (unpriced or 0) > 0 then text = text .. "  " .. L["%d things you could gather have no price yet."]:format(unpriced) end
    return text
end

---------------------------------------------------------------------------
-- Listening
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event)
    if event == "LOOT_CLOSED" then read = false else G:Read() end
end))

function G:Apply(run)
    local on = run and ns.db.fieldGuide and true or false
    if ns.GuideWindow then ns.GuideWindow:Layout() end             -- (its size, and whether it fills the screen)
    if on == self.active then
        if ns.GuideBasics then ns.GuideBasics.Watch() end          -- (Select + Start switched, or the interface)
        return
    end
    self.active = on
    if ns.GuideBasics then
        ns.GuideBasics.Watch()
        if on then ns.GuideBasics.Start() end                      -- (the Basics page, on the first run)
    end
    -- the journal: the creatures you fight (Bestiary.lua) and the places you walk (Places.lua)
    for _, part in ipairs({ ns.GuideJournal, ns.Bestiary, ns.GuidePlaces }) do part.Listen(on) end
    if on then
        for _, e in ipairs({ "LOOT_READY", "LOOT_OPENED", "LOOT_CLOSED" }) do pcall(events.RegisterEvent, events, e) end
        if C_Timer and C_Timer.After and not ns.db.guideTold then  -- said once, a while after you arrive: the way in
            C_Timer.After(12, ns.Protect(function()
                if G.active and ns.GuideWindow then ns.GuideWindow:Tell() end
            end))
        end
    else
        events:UnregisterAllEvents()
        read = false
        if ns.GuideWindow then ns.GuideWindow:Close() end
    end
end

function G.Describe()
    local seen = ns.db and ns.db.guideSeen or {}
    local items, places = 0, 0
    for _, list in pairs(seen.items or {}) do
        items = items + 1
        for _ in pairs(list) do places = places + 1 end
    end
    local skills = {}
    for _, kind in ipairs(G.KINDS) do skills[#skills + 1] = kind .. " " .. tostring(G.MySkill(kind)) end
    local spots = {}
    for kind, maps in pairs(type(seen.spots) == "table" and seen.spots or {}) do
        local n = 0
        for _, list in pairs(maps) do n = n + #list end
        spots[#spots + 1] = kind .. " " .. n
    end
    table.sort(spots)
    local W = ns.GuideWindow
    return ("on %s, %d kinds gathered at %d places, spots: %s, skills: %s, window: %s at %s, %s rows"):format(
        tostring(G.active), items, places, #spots > 0 and table.concat(spots, ", ") or "none",
        table.concat(skills, ", "), W and W.full and "full screen" or "windowed",
        tostring(ns.db and ns.db.guideScale), tostring(W and W.shown))
        .. (", bar macro: %s"):format(tostring(ns.GuideMacro and ns.GuideMacro.last or "not tried since reload"))
        .. (", look: %s (%s)"):format(G.parchment and "book" or (G.brown and "book, brown panel" or "dark"),
            tostring(W and W.art or "-"))
        .. (", top: %s"):format(W and W.TopReport and W.TopReport() or "-")
        .. "; " .. (ns.GuideBasics and ns.GuideBasics.Describe() or "no basics")
        .. "; " .. (ns.Bestiary and ns.Bestiary.Describe() or "no bestiary")
        .. "; " .. (ns.GuidePlaces and ns.GuidePlaces.Describe() or "no places")
end

ns.RegisterModule("guide", G)

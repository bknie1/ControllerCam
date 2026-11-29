-- ControllerCam HUD: who sells what, and where they stand.
-- One answer for every part of the HUD that wants to know ("who near me sells arrows?"). You build it as you
-- play: every merchant you open is remembered, with what they sell and where you stood. Nothing is read from
-- another addon: the HUD stands alone.
-- Only read and remembered: nothing is bought, targeted or opened.

local ADDON, ns = ...

local S = {}
ns.Sellers = S

-- The ammunition merchants sell without end: { item, the level it takes }
S.AMMO = {
    arrow = { { 2512, 1 }, { 2515, 10 }, { 3030, 25 }, { 11285, 40 } },      -- Rough, Sharp, Razor, Jagged
    bullet = { { 2516, 1 }, { 2519, 10 }, { 3033, 25 }, { 11284, 40 } },     -- Light, Heavy, Solid, Accurate Slugs
}
local LEVEL = {}
for _, list in pairs(S.AMMO) do
    for _, e in ipairs(list) do LEVEL[e[1]] = e[2] end
end
local PROJECTILE, SUB = 6, { [2] = "arrow", [3] = "bullet" }

local function Plain(v) if ns.IsSecret(v) then return nil end return v end
local function Num(v) v = Plain(v) return type(v) == "number" and v or nil end

-- "arrow" or "bullet" for ammunition, nil for anything else
local kinds = {}
function S.AmmoKind(id)
    if not id then return nil end
    local known = kinds[id]
    if known ~= nil then return known or nil end
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not get then return nil end
    local ok, found, _, _, _, _, class, sub = pcall(get, id)
    if not (ok and Plain(found)) then return nil end                  -- (the game does not say yet: asked again)
    local kind = Num(class) == PROJECTILE and SUB[Num(sub) or 0] or false
    kinds[id] = kind
    return kind or nil
end

-- The level an item takes (1 when nobody says)
function S.Level(id)
    if LEVEL[id] then return LEVEL[id] end
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local ok, _, _, _, _, req = pcall(get or function() end, id)
    return (ok and Num(req)) or 1
end

-- The NPC's number, from its unit's GUID
function S.NpcID(unit)
    local ok, guid = pcall(UnitGUID, unit)
    guid = ok and Plain(guid)
    if type(guid) ~= "string" then return nil end
    return tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)"))
end

local function Side()
    local ok, side = pcall(UnitFactionGroup or function() end, "player")
    side = ok and Plain(side)
    return (side == "Alliance" and "A") or (side == "Horde" and "H") or nil
end

---------------------------------------------------------------------------
-- Places, in yards
---------------------------------------------------------------------------
local function XY(pos)
    if type(pos) ~= "table" then return nil end
    local ok, x, y
    if pos.GetXY then ok, x, y = pcall(pos.GetXY, pos) else ok, x, y = true, pos.x, pos.y end
    if not ok then return nil end
    return Num(x), Num(y)
end

-- A place on a map (0 to 1): its continent (or the map, when only the map's size is known), north, west
function S.World(map, x, y)
    if not (map and x and y) then return nil end
    local get, vec = C_Map and C_Map.GetWorldPosFromMapPos, CreateVector2D
    if get and vec then
        local ok, cont, pos = pcall(get, map, vec(x, y))
        if ok and Num(cont) then
            local n, w = XY(pos)
            if n and w then return cont, n, w end
        end
    end
    local size = C_Map and C_Map.GetMapWorldSize
    if size then
        local ok, w, h = pcall(size, map)
        w, h = ok and Num(w), ok and Num(h)
        if w and h and w > 0 and h > 0 then return "map" .. tostring(map), -y * h, -x * w end
    end
    return nil
end

-- Where you stand: map, x, y (nil where the game does not say, as in an instance)
function S.Here()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
    local ok, map = pcall(C_Map.GetBestMapForUnit, "player")
    map = ok and Num(map)
    if not map then return nil end
    local okP, pos = pcall(C_Map.GetPlayerMapPosition, map, "player")
    if not okP then return nil end
    local x, y = XY(pos)
    if not x or (x == 0 and y == 0) then return nil end
    return map, x, y
end

---------------------------------------------------------------------------
-- What you saw: { [npc] = { name, zone, map, x, y, sides = { A = true }, items = { [item] = true } } }
---------------------------------------------------------------------------
S.MOST = 2000                 -- merchants remembered (far more than there are)
ns.RegisterSaved("sellersSeen", function(old)
    local out, n = {}, 0
    for npc, e in pairs(type(old) == "table" and old or {}) do
        if n >= S.MOST then break end
        if type(npc) == "number" and type(e) == "table" and type(e.name) == "string" and type(e.items) == "table" then
            local items = {}
            for id, sold in pairs(e.items) do
                if type(id) == "number" and sold then items[id] = true end
            end
            local sides = {}
            for _, side in ipairs({ "A", "H" }) do
                if type(e.sides) == "table" and e.sides[side] then sides[side] = true end
            end
            local map, x, y = tonumber(e.map), tonumber(e.x), tonumber(e.y)
            if not (map and x and y) then map, x, y = nil, nil, nil end
            if next(items) then
                out[npc] = { name = e.name, zone = type(e.zone) == "string" and e.zone or nil, map = map, x = x,
                             y = y, sides = sides, items = items }
                n = n + 1
            end
        end
    end
    return out
end)

local all                     -- every seller known, put together once ([npc] = seller); nil: to be done again

-- The open merchant, remembered. Their wares are only ever added to (the merchant's window can be filtered, so
-- what it does not show now may still be sold). True when there was something to remember.
function S.NoteMerchant()
    if not (GetMerchantNumItems and GetMerchantItemLink) then return false end
    local npc = S.NpcID("npc")
    local okU, name = pcall(UnitName, "npc")
    name = okU and Plain(name)
    if not (npc and type(name) == "string" and name ~= "") then return false end
    local okN, n = pcall(GetMerchantNumItems)
    local items, any = {}, false
    for i = 1, (okN and Num(n)) or 0 do
        local ok, link = pcall(GetMerchantItemLink, i)
        link = ok and Plain(link)
        local id = type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
        if id then items[id], any = true, true end
    end
    if not any then return false end
    ns.db.sellersSeen = ns.db.sellersSeen or {}
    local e = ns.db.sellersSeen[npc] or { sides = {}, items = {} }
    ns.db.sellersSeen[npc] = e
    e.name = name
    for id in pairs(items) do e.items[id] = true end
    local side = Side()
    if side then e.sides[side] = true end
    local okZ, zone = pcall(GetRealZoneText or function() end)
    zone = okZ and Plain(zone)
    if type(zone) == "string" and zone ~= "" then e.zone = zone end
    local map, x, y = S.Here()
    if map then e.map, e.x, e.y = map, x, y end
    all = nil
    return true
end

---------------------------------------------------------------------------
-- Asking
---------------------------------------------------------------------------
-- Every seller known: [npc] = { id, name, zone, map, x, y, sides, items = { [item] = true } }
function S.All()
    if all then return all end
    local out = {}
    for npc, e in pairs(ns.db.sellersSeen or {}) do
        out[npc] = { id = npc, name = e.name, zone = e.zone, map = e.map, x = e.x, y = e.y, sides = e.sides or {},
                     items = e.items or {} }
    end
    all = out
    return out
end

-- Does this seller have that kind of ammunition, of a level you can use, for your side?
function S.Sells(seller, kind)
    if not seller then return false end
    local side = Side()
    if side and next(seller.sides) and not seller.sides[side] then return false end
    local ok, level = pcall(UnitLevel, "player")
    level = ok and Num(level) or 0
    for id in pairs(seller.items) do
        if S.AmmoKind(id) == kind and (level <= 0 or S.Level(id) <= level) then return true end
    end
    return false
end

-- The seller a unit is, when known
function S.ByUnit(unit)
    local npc = S.NpcID(unit)
    return npc and S.All()[npc] or nil
end

-- The nearest seller of a kind within so many yards of you, and how far
function S.Near(kind, yards)
    local cont, n, w = S.World(S.Here())
    if not cont then return nil end
    local best, dist
    for _, seller in pairs(S.All()) do
        if seller.cont == nil then
            local c, sn, sw = S.World(seller.map, seller.x, seller.y)
            seller.cont, seller.n, seller.w = c or false, sn, sw
        end
        if seller.cont == cont then
            local d = math.sqrt((seller.n - n) ^ 2 + (seller.w - w) ^ 2)
            if d <= yards and (not dist or d < dist) and S.Sells(seller, kind) then best, dist = seller, d end
        end
    end
    return best, dist
end

local events = CreateFrame("Frame")
for _, e in ipairs({ "MERCHANT_SHOW", "MERCHANT_UPDATE" }) do pcall(events.RegisterEvent, events, e) end
events:SetScript("OnEvent", ns.Protect(function()
    if ns.db then S.NoteMerchant() end
end))

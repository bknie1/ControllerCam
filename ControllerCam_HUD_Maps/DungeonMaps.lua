-- ControllerCam HUD: dungeon maps, on the game's own world map.
--
-- The world map's path along its top (World > Kalimdor > The Barrens) gets one more step of ours: "Dungeons". It
-- opens a list that follows where the map is: on a zone, that zone's dungeons; on a continent, its zones with
-- theirs; anywhere else, all of them, by continent and zone. Picking one shows its map over the world map's
-- picture; the arrows (or the mouse wheel) change the floor, and "World map" (or a right-click) goes back.
-- Inside a dungeon the game has no map for, the world map shows the dungeon's map as you open it, at the floor you
-- were last on in that part of the dungeon. Where the game has a map of its own for the dungeon, that one shows and
-- ours waits in the list. Nothing pops up by itself.
--
-- An option, off by default: an icon on the zone map at each dungeon's way in, where the game knows it (its own
-- Adventure Guide, when this client has one) or where you walked in yourself. Clicking one shows its map.
--
-- The maps: Santiago Reyes's of the dungeons new in WoW: Forever (credited under each, with his watermark left on
-- them), and the game's own classic dungeon maps (MapData.lua). Room is kept beside a map for its bosses' loot and
-- its quests, for when there is a source the HUD may use; until then nothing is shown there.
--
-- Native is law: the world map stays the game's. Nothing of it is moved, hidden, switched or opened by us, and
-- nothing is written into its menus (an addon that switches the map, hides its picture or adds to its menus taints
-- it: in a fight the game's own pins then trip over it, and the game's menus have broken that way before). The
-- "Dungeons" step is a button of our own that only sits beside the game's last one; our map is a frame of our own
-- laid over the map's picture and above its pins. The controller: the game's own cursor clicks our buttons like
-- the map's; no key of the game is taken.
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

local M = { running = false, hooked = false, key = nil, floor = 1, mapID = nil, why = nil, gameMap = false }
ns.DungeonMaps = M

M.ART = "Interface\\AddOns\\ControllerCam_HUD_Maps\\Media\\Maps\\"
M.RATIO = 1.5                  -- every map is 3:2
M.TILE, M.TILE_W = 256, 1002   -- the game's classic maps: tiles of 256, of which the first 1002 across are the map
M.BAR = 30                     -- the bar along the top of our map
M.EDGE = 8                     -- room around the map
M.ROW, M.COLUMN = 20, 220      -- the list of dungeons
M.INDENT = 14                  -- a dungeon under its zone
M.LOOK = 0.5                   -- seconds between looks at which map the game shows, while it is open
M.SUBZONES = 40                -- parts of a dungeon remembered, at most, per dungeon
M.LEVELS = 9000                -- the highest frame level we go to
M.DEPTH = 8                    -- maps looked up through, at most, from a map to its continent
M.WALK_IN = 120                -- seconds from leaving a zone to arriving in a dungeon, at most, to call it a way in
M.WAYS = 4                     -- ways in kept per dungeon (Dire Maul has several)
M.SAME_WAY = 0.02              -- ways in nearer than this (a share of the zone map) are one
M.PIN = 20                     -- an icon at a way in
M.SIDE, M.LOOT = 210, 24       -- the column of bosses and quests beside a map, and a loot icon in it
M.JOURNAL = {                  -- the game's Adventure Guide, looked for (debug report only)
    "EJ_GetInstanceForMap", "EJ_SelectInstance", "EJ_GetEncounterInfoByIndex", "EJ_GetLootInfoByIndex",
}
M.JOURNAL_C = { "GetLootInfoByIndex", "GetDungeonEntrancesForMap", "GetEncountersOnMap", "GetInstanceForGameMap" }

local view, crumb, menu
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

-- What the list shows for the map the world map is on: "zone" and the zone (a zone with dungeons of ours, or one
-- inside it), "continent" and the continent, or nothing (all of them). Inside one of ours: its zone.
function M.Scope(id)
    if M.all then return nil end
    local here = M.Here()
    if here and here.zones[1] then return "zone", here.zones[1] end
    local continent = Kind("Continent", 2)
    for _ = 1, M.DEPTH do
        if id == nil then return nil end
        if D.byZone[id] then return "zone", id end
        local info = Info(id)
        if not info then return nil end
        local kind = ns.Plain(info.mapType)
        if kind == continent then return "continent", id end
        if type(kind) == "number" and kind < continent then return nil end
        id = ns.Plain(info.parentMapID)
    end
end

-- The rows of the list: { head = continent name }, { zone = zone name }, { dungeon = d }, and { all = true } when
-- the list is about one place. Sorted by the game's names.
function M.Rows(id)
    local kind, at = M.Scope(id)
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
    if #sorted == 0 and kind then                                  -- (a place with none of ours: all of them)
        M.all = true
        local rows = M.Rows(id)
        M.all = nil
        return rows
    end
    table.sort(sorted, function(a, b) return a.name < b.name end)
    local rows = {}
    for _, g in ipairs(sorted) do
        if #sorted > 1 or kind == nil then rows[#rows + 1] = { head = g.name ~= "" and g.name or L["Elsewhere"] } end
        local zones = {}
        for _, z in pairs(g.zones) do zones[#zones + 1] = z end
        table.sort(zones, function(a, b) return a.name < b.name end)
        for _, z in ipairs(zones) do
            rows[#rows + 1] = { zone = z.name }
            table.sort(z.list, function(a, b) return M.Name(a) < M.Name(b) end)
            for _, d in ipairs(z.list) do rows[#rows + 1] = { dungeon = d } end
        end
    end
    if kind then rows[#rows + 1] = { all = true } end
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

function M.Credit(d)
    if d.artist then return L["Map by %s, %s"]:format(D.CREDIT, D.SITE) end
    return L["The game's own map"]
end

---------------------------------------------------------------------------
-- Our frames, over the world map's picture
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
        for _, f in ipairs({ view, menu, crumb }) do f:SetFrameStrata(strata) end
    end
    local top = TopLevel(box)
    M.pinLevel = math.min(top + 1, M.LEVELS)
    view:SetFrameLevel(math.min(top + 2, M.LEVELS))
    menu:SetFrameLevel(math.min(top + 12, M.LEVELS))
    crumb:SetFrameLevel(math.min(top + 20, M.LEVELS))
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

local function Build()
    local box = Box()
    if not box then return false end
    view = CreateFrame("Frame", nil, box)
    view:SetAllPoints(box)
    view:EnableMouse(true)
    if view.EnableMouseWheel then view:EnableMouseWheel(true) end
    view:SetScript("OnMouseWheel", ns.Protect(function(_, delta) M.Step(delta < 0 and 1 or -1) end))
    view:SetScript("OnMouseUp", ns.Protect(function(_, which)
        if which == "RightButton" then M.Close("right click") end
    end))
    view:SetScript("OnSizeChanged", ns.Protect(function() M.Draw() end))
    Paint(view:CreateTexture(nil, "BACKGROUND"), 0.05, 0.045, 0.04, 1):SetAllPoints(view)

    view.art = CreateFrame("Frame", nil, view)
    if view.art.SetClipsChildren then view.art:SetClipsChildren(true) end
    view.tiles, view.halves = {}, {}
    for i = 1, 12 do view.tiles[i] = view.art:CreateTexture(nil, "ARTWORK") end
    for i = 1, 2 do view.halves[i] = view.art:CreateTexture(nil, "ARTWORK") end

    view.title = ns.FontString(view, 11, "CENTER")
    view.title:SetPoint("TOP", view, "TOP", 0, -8)
    view.prev = MakeButton(view, 24, 20, "<", function() M.Step(-1) end)
    view.next = MakeButton(view, 24, 20, ">", function() M.Step(1) end)
    view.back = MakeButton(view, 96, 20, L["World map"], function() M.Close("button") end)
    view.back:SetPoint("TOPLEFT", view, "TOPLEFT", M.EDGE, -5)
    view.credit = ns.FontString(view, 8, "RIGHT")
    view.credit:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -M.EDGE, M.EDGE - 2)
    view.side = CreateFrame("Frame", nil, view)
    view.side:SetPoint("TOPRIGHT", view, "TOPRIGHT", -M.EDGE, -(M.BAR + M.EDGE))
    view.side:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -M.EDGE, M.EDGE + 12)
    view.side:SetWidth(M.SIDE)
    view.side.rows, view.side.loot = {}, {}
    view.side:Hide()
    view:Hide()

    menu = CreateFrame("Frame", nil, box)
    menu:SetPoint("TOPLEFT", box, "TOPLEFT", M.EDGE, -M.EDGE)
    menu:EnableMouse(true)
    menu:SetScript("OnMouseUp", ns.Protect(function(_, which)
        if which == "RightButton" then M.Menu(false) end
    end))
    Paint(menu:CreateTexture(nil, "BACKGROUND"), 0.04, 0.035, 0.03, 0.95):SetAllPoints(menu)
    menu.rows = {}
    menu:Hide()

    crumb = MakeButton(box, 104, 22, L["Dungeons"], function() M.Menu(not menu:IsShown()) end)
    crumb:Hide()
    M.view, M.crumb, M.menu = view, crumb, menu          -- (for the self-check and the tests)
    return true
end

-- The "Dungeons" step: beside the last step of the world map's own path, read where it is (never changed); without
-- one, in the map's bottom-left corner
function M.PlaceCrumb()
    if not crumb then return end
    local m = _G.WorldMapFrame
    local nav = type(m) == "table" and m.NavBar or nil
    local list = type(nav) == "table" and nav.navList or nil
    local last
    if type(list) == "table" then
        for i = 1, #list do
            if Shown(list[i]) then last = list[i] end
        end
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

-- The column of bosses and quests beside a map, when the dungeon has any
local function SideRow(i, indent, text, r, g, b)
    local side = view.side
    local row = side.rows[i]
    if not row then
        row = ns.FontString(side, 9, "LEFT")
        side.rows[i] = row
    end
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", side, "TOPLEFT", indent, -side.y)
    row:SetText(text)
    row:SetTextColor(r, g, b)
    row:Show()
    side.y = side.y + M.ROW
end

local function LootIcon(i, id, x)
    local side = view.side
    local icon = side.loot[i]
    if not icon then
        icon = CreateFrame("Button", nil, side)
        icon:SetSize(M.LOOT - 2, M.LOOT - 2)
        icon.art = icon:CreateTexture(nil, "ARTWORK")
        icon.art:SetAllPoints(icon)
        icon:SetScript("OnEnter", ns.Protect(function(self)
            Tip(self, function(tip) tip:SetItemByID(self.item) end)
        end))
        icon:SetScript("OnLeave", ns.Protect(Untip))
        side.loot[i] = icon
    end
    icon.item = id
    local ok, art = Call(C_Item and C_Item.GetItemIconByID, id)
    icon.art:SetTexture(ok and ns.Plain(art) or 134400)                -- (the game's question mark, not known yet)
    icon:ClearAllPoints()
    icon:SetPoint("TOPLEFT", side, "TOPLEFT", x, -side.y)
    icon:Show()
end

function M.QuestTitle(id)
    local ok, title = Call(C_QuestLog and C_QuestLog.GetTitleForQuestID, id)
    title = ok and ns.Plain(title)
    return type(title) == "string" and title ~= "" and title or L["Quest %d"]:format(id)
end

function M.QuestDone(id)
    local ok, done = Call(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, id)
    return ok and ns.Yes(done) or false
end

function M.DrawSide(d)
    local side = view.side
    for _, row in pairs(side.rows) do row:Hide() end
    for _, icon in pairs(side.loot) do icon:Hide() end
    local bosses = type(d.bosses) == "table" and d.bosses or {}
    local quests = type(d.quests) == "table" and d.quests or {}
    if #bosses == 0 and #quests == 0 then side:Hide(); return false end
    side.y = 0
    local r, n = 0, 0
    local per = math.max(math.floor(M.SIDE / M.LOOT), 1)
    if #bosses > 0 then
        r = r + 1; SideRow(r, 0, L["Bosses"], 1, 0.82, 0.3)
        for _, boss in ipairs(bosses) do
            r = r + 1; SideRow(r, 6, tostring(boss.name), 0.9, 0.86, 0.78)
            local loot = type(boss.loot) == "table" and boss.loot or {}
            for i, id in ipairs(loot) do
                n = n + 1
                LootIcon(n, id, 6 + ((i - 1) % per) * M.LOOT)
                if i % per == 0 or i == #loot then side.y = side.y + M.LOOT end
            end
        end
        side.y = side.y + 6
    end
    if #quests > 0 then
        r = r + 1; SideRow(r, 0, L["Quests"], 1, 0.82, 0.3)
        for _, id in ipairs(quests) do
            local done = M.QuestDone(id)
            r = r + 1
            if done then SideRow(r, 6, M.QuestTitle(id) .. "  (" .. L["done"] .. ")", 0.5, 0.8, 0.45)
            else SideRow(r, 6, M.QuestTitle(id), 0.9, 0.86, 0.78) end
        end
    end
    side:Show()
    return true
end

-- The map drawn to fit, 3:2, under the bar (and left of the bosses and quests, when there are any)
function M.Draw()
    if not (view and view:IsShown() and M.key) then return end
    local d = D.byKey[M.key]
    local floor = d.floors[M.floor]
    local beside = M.DrawSide(d) and (M.SIDE + M.EDGE) or 0
    local w, h = view:GetWidth() or 0, view:GetHeight() or 0
    local roomW, roomH = math.max(w - 2 * M.EDGE - beside, 1), math.max(h - M.BAR - 2 * M.EDGE, 1)
    local fw = math.min(roomW, roomH * M.RATIO)
    local fh = fw / M.RATIO
    view.art:ClearAllPoints()
    view.art:SetSize(fw, fh)
    view.art:SetPoint("TOP", view, "TOP", -beside / 2, -(M.BAR + M.EDGE + (roomH - fh) / 2))
    if floor.art then
        for _, t in ipairs(view.tiles) do t:Hide() end
        local left, right = view.halves[1], view.halves[2]
        left:ClearAllPoints()
        left:SetPoint("TOPLEFT", view.art, "TOPLEFT", 0, 0)
        left:SetSize(fw * 2 / 3, fh)
        left:SetTexture(M.ART .. floor.art .. "a")
        right:ClearAllPoints()
        right:SetPoint("TOPLEFT", view.art, "TOPLEFT", fw * 2 / 3, 0)
        right:SetSize(fw / 3, fh)
        right:SetTexture(M.ART .. floor.art .. "b")
        left:Show()
        right:Show()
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
    local many = #d.floors > 1
    view.prev:SetShown(many)
    view.next:SetShown(many)
    if many then
        local tw = math.min(view.title:GetStringWidth() or 200, w - 2 * 140)
        view.prev:ClearAllPoints()
        view.prev:SetPoint("RIGHT", view.title, "CENTER", -(tw / 2 + 10), 0)
        view.next:ClearAllPoints()
        view.next:SetPoint("LEFT", view.title, "CENTER", tw / 2 + 10, 0)
    end
end

---------------------------------------------------------------------------
-- Showing it, the floors, the list
---------------------------------------------------------------------------
function M.Shown() return view ~= nil and view:IsShown() and M.key ~= nil end

function M.Show(key, floor, why)
    local d = D.byKey[key]
    if not d then return false end
    if not view and not Build() then return false end
    M.key, M.last = key, key
    M.floor = (floor and d.floors[floor]) and floor or 1
    M.mapID = MapID()
    M.why = why
    Raise()
    view:Show()
    M.Draw()
    M.Pins()
    ns.Note("dungeon map: %s floor %d (%s), on world map %s", key, M.floor, tostring(why), tostring(M.mapID))
    return true
end

function M.Close(why)
    if not M.Shown() then return end
    view:Hide()
    M.key, M.why = nil, nil
    M.Pins()
    ns.Note("dungeon map closed: %s", tostring(why))
end

-- The next floor (+1) or the one before (-1); a floor picked by hand inside the dungeon is kept for that part of it
function M.Step(delta)
    if not M.Shown() then return end
    local d = D.byKey[M.key]
    local floor = ns.Clamp(M.floor + delta, 1, #d.floors)
    if floor == M.floor then return end
    M.floor = floor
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
end

local function MenuRow(i)
    local row = menu.rows[i]
    if row then return row end
    row = CreateFrame("Button", nil, menu)
    row:SetSize(M.COLUMN - 8, M.ROW)
    row.light = Paint(row:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.16)
    row.light:SetAllPoints(row)
    row.label = ns.FontString(row, 9, "LEFT")
    row:SetScript("OnClick", ns.Protect(function(self)
        if self.all then
            M.all = true
            M.Menu(true)
        elseif self.dungeon then
            local inside = M.Here() == self.dungeon
            M.Show(self.dungeon.key, M.FloorFor(self.dungeon, inside), "list")
            M.Menu(false)
        end
    end))
    menu.rows[i] = row
    return row
end

-- The list, in as many columns as the map's height needs (a heading never last in a column); the dungeon you are
-- in in gold, the one shown in white
function M.Menu(open)
    if not menu then return end
    if not open then
        menu:Hide()
        M.all = nil
        return
    end
    Raise()
    local rows = M.Rows(MapID())
    local here = M.Here()
    local box = Box()
    local perColumn = math.max(math.floor(((box and box:GetHeight() or 400) - 2 * M.EDGE - 8) / M.ROW), 6)
    local col, at, most = 0, 0, 0
    for _, row in pairs(menu.rows) do row:Hide() end
    for i, r in ipairs(rows) do
        local heading = r.head or r.zone
        if at >= perColumn or (heading and at >= perColumn - 1 and at > 0) then col, at = col + 1, 0 end
        local row = MenuRow(i)
        row.dungeon, row.all = r.dungeon, r.all
        row:EnableMouse(r.dungeon ~= nil or r.all == true)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", menu, "TOPLEFT", 4 + col * M.COLUMN, -(4 + at * M.ROW))
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", row, "LEFT", r.dungeon and (6 + M.INDENT) or 6, 0)
        if r.head then
            row.label:SetText(r.head)
            row.label:SetTextColor(1, 0.82, 0.3)
        elseif r.zone then
            row.label:SetText(r.zone)
            row.label:SetTextColor(0.62, 0.58, 0.5)
        elseif r.all then
            row.label:SetText(L["All dungeons"])
            row.label:SetTextColor(0.86, 0.7, 0.42)
        else
            row.label:SetText(M.Name(r.dungeon))
            if r.dungeon == here then row.label:SetTextColor(1, 0.82, 0.3)
            elseif r.dungeon.key == M.key then row.label:SetTextColor(1, 1, 1)
            else row.label:SetTextColor(0.85, 0.81, 0.72) end
        end
        row:Show()
        at = at + 1
        most = math.max(most, at)
    end
    menu:SetSize((col + 1) * M.COLUMN, most * M.ROW + 8)
    menu:Show()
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

local function Now()
    local ok, t = Call(GetTime)
    return ok and tonumber(t) or 0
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

events:SetScript("OnEvent", ns.Protect(function(_, event)
    if event == "PLAYER_LEAVING_WORLD" then
        local map, x, y = M.Spot()
        M.left = map and { map = map, x = x, y = y, at = Now() } or nil
    elseif event == "PLAYER_ENTERING_WORLD" then
        M.Learn()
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
-- The world map opening, moving and closing
---------------------------------------------------------------------------
-- The world map went to another map. You took it to a zone, a continent or the world (its own path above ours), or
-- to a map the game draws itself: that is what you asked to see, and ours goes. The game moving by itself between
-- maps it has no picture for (a dungeon's parts) leaves ours where it is.
function M.MapMoved(id)
    local C = C_Map
    local info = Info(id)
    local kind = info and ns.Plain(info.mapType) or nil
    if kind == nil or kind <= Kind("Zone", 3) then return true end
    local okA, art = Call(C.GetMapArtLayerTextures, id, 1)
    return okA and type(art) == "table" and #art > 0 or false
end

local wait = 0
watch:SetScript("OnUpdate", ns.Protect(function(_, elapsed)
    if (M.pinsShown or 0) > 0 then                                   -- (zoomed: the icons kept their size)
        local canvas = Canvas()
        local okS, s = Call(canvas and canvas.GetScale, canvas)
        if okS and s ~= M.pinScale then M.PlacePins() end
    end
    wait = wait - (elapsed or 0)
    if wait > 0 then return end
    wait = M.LOOK
    M.PlaceCrumb()
    local id = MapID()
    if id ~= M.seen then
        M.seen = id
        if menu and menu:IsShown() then M.Menu(true) end
        M.Pins()
    end
    if not M.Shown() or id == M.mapID then return end
    if M.MapMoved(id) then
        M.Close("the world map went to " .. tostring(id))
    else
        ns.Note("dungeon map stays: the world map went to %s, a map without a picture", tostring(id))
        M.mapID = id
    end
end))

function M.MapShown()
    if not M.running or not Box() then return end
    if not view and not Build() then return end
    Raise()
    M.crumbAt = nil
    M.PlaceCrumb()
    crumb:Show()
    M.seen = MapID()
    local here = M.Here()
    M.gameMap = here and M.GameMap() or false
    if here and not M.gameMap then
        M.Show(here.key, M.FloorFor(here, true), "inside")
    end
    M.Pins()
    wait = M.LOOK
    watch:Show()
end

function M.MapHidden()
    watch:Hide()
    M.Menu(false)
    M.Close("the world map closed")
    for _, pin in ipairs(pins) do pin:Hide() end
    M.pinsShown = 0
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
            for _, e in ipairs({ "PLAYER_LEAVING_WORLD", "PLAYER_ENTERING_WORLD" }) do pcall(events.RegisterEvent, events, e) end
            if ns.MapOpen() then M.MapShown() end
        end
        if ns.MapOpen() then M.Pins() end                          -- (the icons switched on or off)
    elseif self.running then
        self.running = false
        events:UnregisterAllEvents()
        M.MapHidden()
        if crumb then crumb:Hide() end
    end
    if not self.listed and ns.Debug and type(ns.Debug.SECTIONS) == "table" then      -- (in the debug reports)
        self.listed = true
        table.insert(ns.Debug.SECTIONS, { "dungeon maps", function() return { M.Describe(), M.Journal() } end })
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

function M.Describe()
    local here = M.Here()
    local okI, name, _, _, _, _, _, _, id = Call(GetInstanceInfo)
    local unknown, found = {}, 0
    for zone in pairs(D.byZone) do
        if not M.MapName(zone) then unknown[#unknown + 1] = tostring(zone) end
    end
    table.sort(unknown)
    for _ in pairs(ns.db and ns.db.dungeonEntrances or {}) do found = found + 1 end
    return ("on %s, hooked %s, map canvas %s, path step %s; in %s (instance %s, %s), game map here %s; shown %s; part %s; %d dungeons; zones the game does not name: %s; ways in found %d, icons %s (%d shown)"):format(
        tostring(M.running), tostring(M.hooked), Box() and "found" or "missing",
        M.crumbAt and "beside the game's" or "in the corner",
        here and here.key or "no dungeon of ours", tostring(okI and ns.Plain(id)), tostring(okI and ns.Plain(name)),
        tostring(M.gameMap), M.Shown() and (M.key .. " floor " .. M.floor .. " (" .. tostring(M.why) .. ")") or "no",
        tostring(Part()), #D.list, #unknown > 0 and table.concat(unknown, " ") or "none", found,
        tostring(ns.db and ns.db.dungeonMapIcons), M.pinsShown or 0)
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

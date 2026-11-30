-- ControllerCam HUD: dungeon maps, on the game's own world map.
--
-- Inside a dungeon the game has no map for, the world map shows the dungeon's map instead of an empty one: as you
-- open it, at the floor you were last on in that part of the dungeon. A button in the map's bottom-left corner
-- ("Dungeon map" / "World map") switches between the two anywhere, so a dungeon's map can be looked at before you
-- go in; "Dungeons" lists them all, and the arrows (or the mouse wheel) change the floor. Where the game has a map
-- of its own for the dungeon, that one shows and ours waits for the button. Nothing pops up by itself.
--
-- The maps: Santiago Reyes's of the dungeons new in WoW: Forever (credited under each, with his watermark left on
-- them), and the game's own classic dungeon maps (MapData.lua).
--
-- Native is law: the world map stays the game's. Nothing of it is moved, hidden, switched or opened by us (an addon
-- that switches the map, or hides its picture, taints it: in a fight the game's own pins then trip over it). Our map
-- is a frame of our own laid over the map's picture and above its pins, and goes away when the map changes floor or
-- zone, is closed, or you press the button or right-click. The world map's own buttons around it keep working.
-- The controller: the game's own cursor clicks our buttons like the map's; no key of the game is taken.
--
-- Floors: when you pick a floor by hand inside a dungeon, the floor is kept for the part of the dungeon you are in
-- (the game's sub-zone name), so the map opens on it next time you are there; otherwise on the floor you looked at
-- last. Kept per account (dungeonMapFloors).
--
-- Cost: nothing while the world map is closed; while it is open, one look every M.LOOK seconds at which map the game
-- shows. Nothing runs in a fight that the game holds back from addons.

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
M.ROW, M.COLUMN = 20, 210      -- the list of dungeons
M.LOOK = 0.5                   -- seconds between looks at which map the game shows, while it is open
M.SUBZONES = 40                -- parts of a dungeon remembered, at most, per dungeon
M.LEVELS = 9000                -- the highest frame level we go to

local view, button, list
local watch = CreateFrame("Frame")
watch:Hide()

---------------------------------------------------------------------------
-- What is kept: per dungeon, the floor last looked at and the floor of each part of it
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

-- Does the game have a map of its own for where you are (a dungeon map with a picture)?
function M.GameMap()
    local C = C_Map
    if type(C) ~= "table" then return false end
    local ok, map = Call(C.GetBestMapForUnit, "player")
    map = ok and ns.Plain(map)
    if not map then return false end
    local okI, info = Call(C.GetMapInfo, map)
    local dungeon = Enum and Enum.UIMapType and Enum.UIMapType.Dungeon or 4
    if not (okI and type(info) == "table" and ns.Plain(info.mapType) == dungeon) then return false end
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
-- Names
---------------------------------------------------------------------------
-- The dungeon's name as the game gives it (in the game's language: GetRealZoneText with the dungeon's number), else
-- ours. A game that answers with where you are whatever it is asked is not believed, except inside that dungeon.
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
-- Our map, over the world map's picture
---------------------------------------------------------------------------
local function Box()
    local m = _G.WorldMapFrame
    return type(m) == "table" and m.ScrollContainer or nil
end

local function Level(f)
    local ok, n = Call(f.GetFrameLevel, f)
    return ok and type(n) == "number" and n or 0
end

-- Above the map's picture and every pin on it (the pins sit on its canvas, one level down)
local function TopLevel(box)
    local top = Level(box)
    local canvas = box.Child
    if type(canvas) == "table" then
        top = math.max(top, Level(canvas))
        local got = { Call(canvas.GetChildren, canvas) }
        if got[1] then
            for i = 2, #got do
                if type(got[i]) == "table" then top = math.max(top, Level(got[i])) end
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
        view:SetFrameStrata(strata)
        button:SetFrameStrata(strata)
    end
    local level = math.min(TopLevel(box) + 1, M.LEVELS)
    view:SetFrameLevel(level)
    list:SetFrameLevel(math.min(level + 10, M.LEVELS))
    button:SetFrameLevel(math.min(level + 20, M.LEVELS))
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
    view.pick = MakeButton(view, 96, 20, L["Dungeons"], function() M.List(not list:IsShown()) end)
    view.pick:SetPoint("TOPLEFT", view, "TOPLEFT", M.EDGE, -5)
    view.credit = ns.FontString(view, 8, "RIGHT")
    view.credit:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -M.EDGE, M.EDGE - 2)
    view:Hide()

    list = CreateFrame("Frame", nil, view)
    list:SetPoint("TOPLEFT", view, "TOPLEFT", M.EDGE, -(M.BAR + 2))
    list:EnableMouse(true)
    Paint(list:CreateTexture(nil, "BACKGROUND"), 0.04, 0.035, 0.03, 0.94):SetAllPoints(list)
    list.rows = {}
    list:Hide()

    button = MakeButton(box, 116, 22, L["Dungeon map"], function() M.Toggle() end)
    button:SetPoint("BOTTOMLEFT", box, "BOTTOMLEFT", M.EDGE, M.EDGE)
    button:Hide()
    M.view, M.button, M.list = view, button, list          -- (for the self-check and the tests)
    return true
end

-- The map drawn to fit, 3:2, under the bar
function M.Draw()
    if not (view and view:IsShown() and M.key) then return end
    local d = D.byKey[M.key]
    local floor = d.floors[M.floor]
    local w, h = view:GetWidth() or 0, view:GetHeight() or 0
    local roomW, roomH = math.max(w - 2 * M.EDGE, 1), math.max(h - M.BAR - 2 * M.EDGE, 1)
    local fw = math.min(roomW, roomH * M.RATIO)
    local fh = fw / M.RATIO
    view.art:ClearAllPoints()
    view.art:SetSize(fw, fh)
    view.art:SetPoint("TOP", view, "TOP", 0, -(M.BAR + M.EDGE + (roomH - fh) / 2))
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
    if list:IsShown() then M.List(true) end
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
    button.label:SetText(L["World map"])
    M.Draw()
    ns.Note("dungeon map: %s floor %d (%s), on world map %s", key, M.floor, tostring(why), tostring(M.mapID))
    return true
end

function M.Close(why)
    if not M.Shown() then return end
    view:Hide()
    list:Hide()
    M.key, M.why = nil, nil
    if button then button.label:SetText(L["Dungeon map"]) end
    ns.Note("dungeon map closed: %s", tostring(why))
end

-- The button on the world map: ours or the game's. Ours opens on the dungeon you are in, else the one you
-- looked at last with the list of them open.
function M.Toggle()
    if M.Shown() then M.Close("button"); return end
    local here = M.Here()
    if here then
        M.Show(here.key, M.FloorFor(here, true), "button, inside")
        return
    end
    local last = (M.last and D.byKey[M.last]) or D.list[1]
    M.Show(last.key, M.FloorFor(last, false), "button")
    M.List(true)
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

-- The dungeons, sorted by name, in as many columns as the map's height needs; the one you are in in gold
function M.Sorted()
    local out = {}
    for _, d in ipairs(D.list) do out[#out + 1] = d end
    table.sort(out, function(a, b) return M.Name(a) < M.Name(b) end)
    return out
end

function M.List(open)
    if not view then return end
    if not open then list:Hide(); return end
    local all = M.Sorted()
    local here = M.Here()
    local perColumn = math.max(math.floor(((view:GetHeight() or 400) - M.BAR - 3 * M.EDGE) / M.ROW), 5)
    local columns = math.ceil(#all / perColumn)
    for i, d in ipairs(all) do
        local row = list.rows[i]
        if not row then
            row = CreateFrame("Button", nil, list)
            row:SetSize(M.COLUMN - 8, M.ROW)
            Paint(row:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.16):SetAllPoints(row)
            row.label = ns.FontString(row, 9, "LEFT")
            row.label:SetPoint("LEFT", row, "LEFT", 6, 0)
            row:SetScript("OnClick", ns.Protect(function(self)
                local inside = M.Here() == self.dungeon
                M.Show(self.dungeon.key, M.FloorFor(self.dungeon, inside), "list")
                M.List(false)
            end))
            list.rows[i] = row
        end
        row.dungeon = d
        local col, at = math.floor((i - 1) / perColumn), (i - 1) % perColumn
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 4 + col * M.COLUMN, -(4 + at * M.ROW))
        row.label:SetText(M.Name(d))
        if d == here then row.label:SetTextColor(1, 0.82, 0.3)
        elseif d.key == M.key then row.label:SetTextColor(1, 1, 1)
        else row.label:SetTextColor(0.78, 0.74, 0.66) end
        row:Show()
    end
    list:SetSize(columns * M.COLUMN, math.min(#all, perColumn) * M.ROW + 8)
    list:Show()
end

---------------------------------------------------------------------------
-- The world map opening and closing
---------------------------------------------------------------------------
-- The world map went to another map. You took it to a zone, a continent or the world (its own buttons above ours),
-- or to a map the game draws itself: that is what you asked to see, and ours goes. The game moving by itself between
-- maps it has no picture for (a dungeon's parts) leaves ours where it is.
function M.MapMoved(id)
    local C = C_Map
    local zone = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
    local ok, info = Call(C and C.GetMapInfo, id)
    local kind = ok and type(info) == "table" and ns.Plain(info.mapType) or nil
    if kind == nil or kind <= zone then return true end
    local okA, art = Call(C.GetMapArtLayerTextures, id, 1)
    return okA and type(art) == "table" and #art > 0 or false
end

local wait = 0
watch:SetScript("OnUpdate", ns.Protect(function(_, elapsed)
    wait = wait - (elapsed or 0)
    if wait > 0 then return end
    wait = M.LOOK
    if not M.Shown() then return end
    local id = MapID()
    if id == M.mapID then return end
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
    button:Show()
    local here = M.Here()
    M.gameMap = here and M.GameMap() or false
    if here and not M.gameMap then
        M.Show(here.key, M.FloorFor(here, true), "inside")
    end
    wait = M.LOOK
    watch:Show()
end

function M.MapHidden()
    watch:Hide()
    M.Close("the world map closed")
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
        if not was and ns.MapOpen() then M.MapShown() end
    elseif self.running then
        self.running = false
        M.MapHidden()
        if button then button:Hide() end
    end
    if not self.listed and ns.Debug and type(ns.Debug.SECTIONS) == "table" then      -- (in the debug reports)
        self.listed = true
        table.insert(ns.Debug.SECTIONS, { "dungeon maps", function() return { M.Describe() } end })
    end
end

---------------------------------------------------------------------------
-- The self-check and the debug report
---------------------------------------------------------------------------
-- Every floor has its picture: two halves of art, or the game's twelve tiles
function M.Complete()
    for _, d in ipairs(D.list) do
        if #d.floors == 0 then return false, d.key end
        for i, f in ipairs(d.floors) do
            if not (f.art or (type(f.tiles) == "table" and #f.tiles == 12)) then return false, d.key .. " " .. i end
        end
    end
    return true
end

function M.Describe()
    local here = M.Here()
    local okI, name, _, _, _, _, _, _, id = Call(GetInstanceInfo)
    return ("on %s, hooked %s, map canvas %s; in %s (instance %s, %s), game map here %s; shown %s; part %s; %d dungeons"):format(
        tostring(M.running), tostring(M.hooked), Box() and "found" or "missing",
        here and here.key or "no dungeon of ours", tostring(okI and ns.Plain(id)), tostring(okI and ns.Plain(name)),
        tostring(M.gameMap), M.Shown() and (M.key .. " floor " .. M.floor .. " (" .. tostring(M.why) .. ")") or "no",
        tostring(Part()), #D.list)
end

ns.RegisterCheck(function(row, run, db)
    if run and db.dungeonMaps then
        row("dungeon maps watch the world map", M.running and M.hooked)
        row("every dungeon map has its pictures", (M.Complete()))
    else
        row("dungeon maps are off", not M.running and not M.Shown())
    end
end)

ns.RegisterModule("dungeonMaps", M)

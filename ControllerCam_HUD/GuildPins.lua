-- ControllerCam HUD: guildmates on the world map.
-- On unless you turn it off (Show yourself to your guild on the map): off, you are invisible to your guild. On, your HUD tells your guild where you are,
-- by the HUD's quiet messages (Comm.lua), never anyone outside the guild, and you see the guildmates who have it on
-- too: a small triangle in their class's colour, their name under it, on the game's own world map (your group's
-- round marks are the game's and stay as they are; a guildmate in your group is left to them). You see others only
-- while you show yourself.
--   * What is sent: the map you are on and where on it, and your class (for the colour). Only when you have moved,
--     at most once in P.MOVED_EVERY seconds; standing still, once in P.STILL_EVERY. A newer place replaces one
--     still waiting to go.
--   * Never inside an instance (a dungeon, a raid, a battleground: the game hides places there anyway), and never
--     while the HUD's messages wait out a fight. Going into an instance, or turning it off, says "gone" once, and
--     nothing more is sent; a guildmate not heard from for P.FADE seconds leaves the map by itself.
--   * Only read: the game's map, its canvas and the map it shows. The triangles are frames of ours laid on its
--     canvas (as the dungeon maps' ways in are, ControllerCam_HUD_Maps), they take no mouse and no pad cursor, and
--     nothing of the map's own is changed or hooked.
-- What the game says of your own place is counted for the debug report (plain, secret, nothing, refused): whether
-- this client keeps it secret anywhere outside instances is for the game to show.

local ADDON, ns = ...
local L = ns.L

local P = { pins = {}, frames = {}, readings = {}, sent = 0, heard = 0, drawn = 0 }
ns.GuildPins = P

P.TOPIC = "at"
P.TICK = 2              -- seconds between looks at where you are, while it is on
P.IDLE = 10             -- on, but not in a guild yet (or the HUD's messages are off): looked at again this often
P.MOVED_EVERY = 10      -- moving: your place goes at most this often
P.STILL_EVERY = 60      -- standing still: this often
P.MOVED = 0.002         -- this share of the map's width and height counts as moving
P.FADE = 120            -- a guildmate not heard from for this long leaves the map
P.SIZE = 13             -- a triangle on a zone's map, in pixels (the same however far the map is zoomed)
P.SIZE_WIDE = 9         -- on a continent's or the world's map: smaller, and with no name
P.NAME = 12             -- the first name under it, on a zone's map
P.ZONE = 3              -- the game's map types from a zone down (Enum.UIMapType: zone, dungeon, micro, orphan)
P.DRAW = 0.25           -- the map is drawn again this often while it is open
P.TRIANGLE = "Interface\\AddOns\\ControllerCam_HUD\\Media\\arrow_up"

local function Now() return GetTime and GetTime() or 0 end

function P.Joined() return ns.db ~= nil and ns.db.guildMap ~= false end
function P.On() return P.Joined() and ns.db.comm ~= false and ns.Comm ~= nil and ns.Comm.InGuild() end

---------------------------------------------------------------------------
-- Where you are
---------------------------------------------------------------------------
local function Count(what) P.readings[what] = (P.readings[what] or 0) + 1 end

-- Your map and place on it (shares of its width and height), or nil and why
function P.Where()
    if IsInInstance then
        local ok, inside = pcall(IsInInstance)
        if ok and (ns.IsSecret(inside) or inside) then return nil, "instance" end
    end
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil, "no map" end
    local okM, map = pcall(C_Map.GetBestMapForUnit, "player")
    if not okM then Count("refused"); return nil, "refused" end
    if ns.IsSecret(map) then Count("secret"); return nil, "secret" end
    if type(map) ~= "number" then Count("nothing"); return nil, "nothing" end
    local okP, pos = pcall(C_Map.GetPlayerMapPosition, map, "player")
    if not okP then Count("refused"); return nil, "refused" end
    if ns.IsSecret(pos) then Count("secret"); return nil, "secret" end
    if type(pos) ~= "table" or not pos.GetXY then Count("nothing"); return nil, "nothing" end
    local okXY, x, y = pcall(pos.GetXY, pos)
    if not okXY then Count("refused"); return nil, "refused" end
    if ns.IsSecret(x) or ns.IsSecret(y) then Count("secret"); return nil, "secret" end
    if type(x) ~= "number" or type(y) ~= "number" or (x == 0 and y == 0) then Count("nothing"); return nil, "nothing" end
    Count("plain")
    return map, x, y
end

local function Class()
    if not UnitClass then return "" end
    local ok, _, file = pcall(UnitClass, "player")
    return ok and ns.Plain(file) or ""
end

---------------------------------------------------------------------------
-- Telling the guild
---------------------------------------------------------------------------
function P.Gone()
    if P.shown then ns.Comm.Send(P.TOPIC, "g", "GUILD", nil, { replace = "at", inside = true }) end
    P.shown, P.last = false, nil
end

function P.Tick()
    P.ticking = false
    if not P.Joined() then
        if P.shown and ns.Comm and ns.Comm.InGuild() then P.Gone() end
        return
    end
    if not P.On() then                              -- (the guild's roster may come a little after logging in)
        if P.shown and ns.Comm and ns.Comm.InGuild() then P.Gone() end
        return P.Start(P.IDLE)
    end
    local map, x, y = P.Where()
    if not map then
        if P.shown then P.Gone() end
    else
        local now, last = Now(), P.last
        local moved = not last or last.map ~= map or math.abs(last.x - x) + math.abs(last.y - y) > P.MOVED
        if not last or now - last.at >= (moved and P.MOVED_EVERY or P.STILL_EVERY) then
            local body = "p" .. ns.Comm.Pack(map, math.floor(x * 10000 + 0.5), math.floor(y * 10000 + 0.5), Class())
            if ns.Comm.Send(P.TOPIC, body, "GUILD", nil, { replace = "at" }) then
                P.last, P.shown = { map = map, x = x, y = y, at = now }, true
                P.sent = P.sent + 1
            end
        end
    end
    P.Start()
end

function P.Start(wait)
    if P.ticking or not P.Joined() then return end
    P.ticking = true
    C_Timer.After(wait or P.TICK, function() P.Tick() end)
end

---------------------------------------------------------------------------
-- Hearing the guild
---------------------------------------------------------------------------
if ns.Comm then
    ns.Comm.Listen(P.TOPIC, function(body, sender, channel)
        if channel ~= "GUILD" or not P.On() or ns.Comm.Ignored(sender) then return end
        local kind = body:sub(1, 1)
        if kind == "g" then
            P.pins[sender] = nil
        elseif kind == "p" then
            local f = ns.Comm.Unpack(body:sub(2))
            local map, x, y = tonumber(f[1]), tonumber(f[2]), tonumber(f[3])
            if not (map and map > 0 and x and y and x >= 0 and x <= 10000 and y >= 0 and y <= 10000) then return end
            P.pins[sender] = { map = map, x = x / 10000, y = y / 10000, class = f[4] ~= "" and f[4] or nil, at = Now() }
            P.heard = P.heard + 1
        end
        if P.watch and ns.ShownPlain(P.watch) then P.Draw() end
    end)
end

---------------------------------------------------------------------------
-- On the world map
---------------------------------------------------------------------------
local function Map() return _G.WorldMapFrame end
local function Canvas()
    local m = Map()
    local box = type(m) == "table" and m.ScrollContainer or nil
    local canvas = type(box) == "table" and box.Child or nil
    return type(canvas) == "table" and canvas or nil
end
local function Viewed()
    local m = Map()
    if not (m and m.GetMapID) then return nil end
    local ok, id = pcall(m.GetMapID, m)
    return ok and type(id) == "number" and not ns.IsSecret(id) and id or nil
end

-- A guildmate's place on the map shown: the same map, or by way of the world's coordinates (nil when it is not on it)
function P.OnMap(map, x, y, viewed)
    if map == viewed then return x, y end
    if not (viewed and C_Map and C_Map.GetWorldPosFromMapPos and C_Map.GetMapPosFromWorldPos and CreateVector2D) then
        return nil
    end
    local ok, cont, world = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x, y))
    if not (ok and cont and world) then return nil end
    local ok2, _, pos = pcall(C_Map.GetMapPosFromWorldPos, cont, world, viewed)
    if not (ok2 and type(pos) == "table" and pos.GetXY) then return nil end
    local ok3, vx, vy = pcall(pos.GetXY, pos)
    if not (ok3 and type(vx) == "number" and type(vy) == "number") then return nil end
    if vx < 0 or vx > 1 or vy < 0 or vy > 1 then return nil end
    return vx, vy
end

local function Pin(i, canvas)
    local pin = P.frames[i]
    if not pin then
        pin = CreateFrame("Frame", nil, canvas)
        pin:SetSize(P.SIZE, P.SIZE)
        pin:EnableMouse(false)
        pin.mark = pin:CreateTexture(nil, "OVERLAY")
        pin.mark:SetAllPoints(pin)
        pin.mark:SetTexture(P.TRIANGLE)
        pin.name = ns.FontString(pin, P.NAME, "CENTER")
        pin.name:SetPoint("TOP", pin, "BOTTOM", 0, -1)
        P.frames[i] = pin
    end
    return pin
end

local function Colour(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return 0.8, 0.9, 1
end

-- Is the map shown a zone's (names shown), or a continent's or the world's (small marks, no names)?
function P.ZoneMap(viewed)
    local ok, info = pcall(function() return C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(viewed) end)
    local kind = ok and type(info) == "table" and tonumber(ns.Plain(info.mapType)) or nil
    return kind == nil or kind >= P.ZONE
end

-- Over the map's own layers (a zone's explored parts lie over its canvas): where the game puts its group marks
local function Level(canvas)
    local m = Map()
    local ok, level = pcall(function()
        local manager = m.GetPinFrameLevelsManager and m:GetPinFrameLevelsManager()
        return manager and manager:GetValidFrameLevel("PIN_FRAME_LEVEL_GROUP_MEMBER")
    end)
    level = ok and tonumber(level) or nil
    return level or ((canvas.GetFrameLevel and canvas:GetFrameLevel() or 0) + 500)
end

function P.Draw()
    local now = Now()
    for name, p in pairs(P.pins) do
        if now - p.at > P.FADE then P.pins[name] = nil end
    end
    local canvas, viewed = Canvas(), Viewed()
    local n = 0
    if canvas and viewed and P.On() then
        local okS, s = pcall(canvas.GetScale, canvas)
        s = okS and tonumber(s) or 1
        if s <= 0 then s = 1 end
        local w, h = canvas:GetWidth() or 0, canvas:GetHeight() or 0
        local zone, level = P.ZoneMap(viewed), Level(canvas)
        local names = {}
        for name in pairs(P.pins) do
            if not ns.Comm.InGroup(name) then names[#names + 1] = name end     -- (your group: the game's own marks)
        end
        table.sort(names)
        for _, name in ipairs(names) do
            local p = P.pins[name]
            local x, y = P.OnMap(p.map, p.x, p.y, viewed)
            if x then
                n = n + 1
                local pin = Pin(n, canvas)
                pin:SetParent(canvas)
                pin:SetScale(1 / s)
                pin:SetSize(zone and P.SIZE or P.SIZE_WIDE, zone and P.SIZE or P.SIZE_WIDE)
                pin:SetFrameLevel(level)
                pin:SetAlpha(1)
                pin:ClearAllPoints()
                pin:SetPoint("CENTER", canvas, "TOPLEFT", x * w * s, -y * h * s)
                local r, g, b = Colour(p.class)
                pin.mark:SetVertexColor(r, g, b, 1)
                pin.name:SetText(zone and (ns.Comm.First(name) or name) or "")     -- (first name, a zone's map only)
                pin.name:SetTextColor(r, g, b, 1)
                pin.who = name
                pin:Show()
            end
        end
    end
    for i = n + 1, #P.frames do P.frames[i]:Hide(); P.frames[i].who = nil end
    P.drawn = n
end

-- A frame of ours under the world map: shown and hidden with it, so it draws only while the map is open
function P.Watch()
    local m = Map()
    if P.watch or type(m) ~= "table" then return end
    P.watch = CreateFrame("Frame", nil, m)
    P.watch:SetSize(1, 1)
    P.watch:SetPoint("TOPLEFT", m, "TOPLEFT")
    local wait = 0
    P.watch:SetScript("OnUpdate", ns.Protect(function(_, dt)
        wait = wait - (dt or 0)
        if wait > 0 then return end
        wait = P.DRAW
        P.Draw()
    end))
    P.watch:SetScript("OnHide", ns.Protect(function()
        for _, pin in ipairs(P.frames) do pin:Hide() end
    end))
end

function P.Apply(on)
    if on then
        P.Watch()
        P.Start()
    else
        P.Gone()                                    -- (at once: nothing more goes after this)
        P.pins = {}
        P.Draw()
    end
end

ns.RegisterSetting({
    key = "guildMap", kind = "boolean", default = true, command = "guildmap", section = "Quests, chat and map",
    label = "Show yourself to your guild on the map",
    tip = "on, your guildmates who have it on too see you on their world map as a small triangle, and you see them; never inside a dungeon, a raid or a battleground, and nothing more is sent once it is off",
    onChange = function(on) P.Apply(on) end,
})

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function()
    if P.Joined() then P.Apply(true) end
end))
pcall(events.RegisterEvent, events, "PLAYER_ENTERING_WORLD")

function P.Describe()
    local readings = {}
    for what, n in pairs(P.readings) do readings[#readings + 1] = what .. " " .. n end
    table.sort(readings)
    local n = 0
    for _ in pairs(P.pins) do n = n + 1 end
    return ("guild map: joined %s, on %s, showing you %s, sent %d, heard %d, guildmates %d (%d drawn); your place as the game gave it: %s"):format(
        tostring(P.Joined()), tostring(P.On()), tostring(P.shown or false), P.sent, P.heard, n, P.drawn,
        #readings > 0 and table.concat(readings, ", ") or "not read yet")
end

-- ControllerCam HUD: a hunter low on ammunition is told when somebody who sells it is near.
-- Hunters only. With fewer arrows (a bow or crossbow on your back) or bullets (a gun) in your bags than the number
-- you set, coming near a merchant who sells them shows a line near the top of the screen for a few seconds: who,
-- how far, and how many you have left. The same once in chat, and a soft sound.
--   * Who sells what, and where they stand, is Sellers.lua's to know.
--   * A merchant in sight (a nameplate, or your target) counts wherever you met them last, and one you
--     have not opened yet counts by the line under the name, when that says it (Bowyer, Gunsmith, Ammunition Vendor).
--   * Once for each stay: again only after you were away from every seller for a while.
-- Never in a fight (it waits until the fight is over), on a flight, dead or at an open merchant. It only tells:
-- nothing is bought.

local ADDON, ns = ...
local L = ns.L

local AA = { running = false, shown = 0, sight = {} }
ns.AmmoAlert = AA

ns.RegisterSetting({
    key = "ammoAlert", kind = "boolean", default = true, command = "ammoalert", section = "Frames",
    label = "Low on ammunition near a seller (Hunter)",
    tip = "when you are low on arrows or bullets and come near a merchant who sells them, a note near the top of the screen gives who, how far and how many you have. Merchants are learned as you play: once you have opened one, or from the line under their name (Bowyer, Gunsmith). Never in a fight",
})
ns.RegisterSetting({
    key = "ammoLow", kind = "number", default = 200, min = 50, max = 2000, step = 50, command = "ammolow",
    section = "Frames", label = "Low on ammunition below",
    tip = "how many arrows or bullets count as few: with fewer than this in your bags, a merchant near you who sells them is pointed out",
})

AA.TICK = 1
AA.YARDS = 60                 -- near: by where they stand
AA.AWAY = 60                  -- seconds away from every seller before the next stay
AA.ASK = 5                    -- seconds an answer about a nameplate is good for
AA.GAP = 300                  -- and at least this long between two
AA.IN, AA.HOLD, AA.OUT = 0.5, 7, 1.2
AA.GONE = 0.25                   -- put away before its time (a fight, the shop): this quick a fade
AA.Y = -132                   -- (under the pet's hunger cue)
AA.ICON = { arrow = "Interface\\Icons\\INV_Ammo_Arrow_02", bullet = "Interface\\Icons\\INV_Ammo_Bullet_02" }
AA.SOUND = 3081               -- the soft chime of a whisper
local RANGED, WEAPON = 18, 2
local TAKES = { [2] = "arrow", [18] = "arrow", [3] = "bullet" }      -- bow, crossbow, gun

-- What the line under a merchant's name says they sell (lower case; English and the main European languages)
AA.TITLES = {
    arrow = { "bowyer", "fletch", "arrow", "bow merchant", "bow &", "& bow", "ammunition", "ammo", "bogner",
              "bogenmacher", "pfeil", "munition", "flèche", "flechas", "frecce" },
    bullet = { "gunsmith", "gun merchant", "guns", "& gun", "bullet", "ammunition", "ammo", "büchsenmacher",
               "kugel", "munition", "balles", "balas", "proiettili" },
}

local function Plain(v) if ns.IsSecret(v) then return nil end return v end

local function Fighting()
    return InCombatLockdown() or ns.Yes(UnitAffectingCombat and UnitAffectingCombat("player"))
end

function AA.Hunter()
    local ok, _, class = pcall(UnitClass, "player")
    return ok and Plain(class) == "HUNTER"
end

---------------------------------------------------------------------------
-- What you shoot, and how much of it you have
---------------------------------------------------------------------------
-- "arrow" or "bullet", by the weapon in your ranged slot (nil: none there)
function AA.Kind()
    local ok, link = pcall(GetInventoryItemLink, "player", RANGED)
    link = ok and Plain(link)
    if type(link) ~= "string" then return nil end
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local okI, _, _, _, _, _, class, sub = pcall(get or function() end, link)
    if okI and Plain(class) == WEAPON then return TAKES[Plain(sub) or 0] end
end

-- How many of that kind are in your bags, of a level you can use
function AA.Count(kind)
    local C = C_Container
    if not (C and C.GetContainerNumSlots and C.GetContainerItemID and C.GetContainerItemInfo) then return nil end
    local okL, level = pcall(UnitLevel, "player")
    level = okL and Plain(level) or 0
    local total = 0
    for bag = 0, math.max(NUM_BAG_SLOTS or 4, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 0) do
        local okN, slots = pcall(C.GetContainerNumSlots, bag)
        for slot = 1, (okN and tonumber(Plain(slots))) or 0 do
            local ok, id = pcall(C.GetContainerItemID, bag, slot)
            id = ok and Plain(id)
            if id and ns.Sellers.AmmoKind(id) == kind and (level <= 0 or ns.Sellers.Level(id) <= level) then
                local okI, info = pcall(C.GetContainerItemInfo, bag, slot)
                total = total + (okI and type(info) == "table" and tonumber(Plain(info.stackCount)) or 0)
            end
        end
    end
    return total
end

-- What you are short of and how many are left; nil when you are not. Counted again only when your bags change.
local dirty, kindNow, countNow = true, nil, nil
function AA.Short()
    if dirty then
        dirty = false
        kindNow = AA.Kind()
        countNow = kindNow and AA.Count(kindNow)
    end
    if kindNow and countNow and countNow < (ns.db.ammoLow or 200) then return kindNow, countNow end
end

---------------------------------------------------------------------------
-- Who is near
---------------------------------------------------------------------------
-- Does the line under this NPC's name say they sell that kind?
function AA.ByTitle(unit, kind)
    local ok, text = pcall(function()
        if ns.Yes(UnitIsPlayer(unit)) or ns.Yes(UnitCanAttack("player", unit)) then return nil end
        local data = C_TooltipInfo and C_TooltipInfo.GetUnit and C_TooltipInfo.GetUnit(unit)
        local line = data and data.lines and data.lines[2]
        return line and Plain(line.leftText)
    end)
    if not (ok and type(text) == "string") or text:find("%d") then return false end   -- (a number: the level line)
    text = text:lower()
    for _, word in ipairs(AA.TITLES[kind]) do
        if text:find(word, 1, true) then return true end
    end
    return false
end

-- The name of a seller a unit is, or nil. Known sellers by what they sell; anybody else by their title.
function AA.Unit(unit, kind)
    local okE, there = pcall(UnitExists, unit)
    if not (okE and ns.Yes(there)) then return nil end
    local seller = ns.Sellers.ByUnit(unit)
    if seller then return ns.Sellers.Sells(seller, kind) and seller.name or nil end   -- (you saw what they sell)
    if not AA.ByTitle(unit, kind) then return nil end
    local ok, name = pcall(UnitName, unit)
    name = ok and Plain(name)
    return type(name) == "string" and name ~= "" and name or nil
end

-- The seller to point out: the name, and how far when that is known. In sight first, then by where they stand.
function AA.Seller(kind)
    local name = AA.Unit("target", kind)
    if name then return name end
    local now = GetTime()
    for unit, memo in pairs(AA.sight) do                     -- (each asked again every few seconds only)
        if memo.kind ~= kind or now - memo.at >= AA.ASK then
            memo.kind, memo.at, memo.name = kind, now, AA.Unit(unit, kind)
        end
        if memo.name then return memo.name end
    end
    local seller, yards = ns.Sellers.Near(kind, AA.YARDS)
    if seller then return seller.name, yards end
end

---------------------------------------------------------------------------
-- On screen
---------------------------------------------------------------------------
local frame
local function Build()
    frame = CreateFrame("Frame", "ControllerCamHUD_AmmoAlert", UIParent)
    frame:SetFrameStrata("HIGH")
    frame:SetSize(320, 40)
    frame:SetIgnoreParentAlpha(true)                         -- (never faded with the rest of the screen)
    frame.band = frame:CreateTexture(nil, "BACKGROUND")
    frame.band:SetTexture(ns.media.soft)
    frame.band:SetVertexColor(0, 0, 0, 1)
    frame.band:SetPoint("TOPLEFT", frame, "TOPLEFT", -50, 14)
    frame.band:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 50, -14)
    frame.icon = frame:CreateTexture(nil, "ARTWORK")
    frame.icon:SetSize(32, 32)
    frame.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.title = ns.FontString(frame, 14, "LEFT")
    frame.title:SetPoint("TOPLEFT", frame.icon, "TOPRIGHT", 10, -1)
    frame.title:SetTextColor(1, 0.82, 0.25)
    frame.sub = ns.FontString(frame, 11, "LEFT")
    frame.sub:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -3)
    frame:Hide()
    AA.frame = frame
end

local function Clamp01(k) return math.max(0, math.min(1, k)) end

local driver = CreateFrame("Frame")
function AA.Hide()                                       -- (put away early, by a fight or a shop: a short fade)
    AA.live = nil
    driver:SetScript("OnUpdate", nil)
    if frame then ns.FadeOut(frame, AA.GONE) end
end

function AA.Draw(now)
    local m = AA.live
    if not (m and frame) then return end
    local t = now - m.at
    if t >= AA.IN + AA.HOLD + AA.OUT then AA.Hide(); return end
    local k = Clamp01(t / AA.IN)
    frame:SetAlpha(math.min(k, 1 - Clamp01((t - AA.IN - AA.HOLD) / AA.OUT)))
    frame:ClearAllPoints()
    frame:SetPoint("TOP", UIParent, "TOP", 0, AA.Y + (m.calm and 0 or 10 * (1 - k) * (1 - k)))   -- drifts down into place
end
local Tick = ns.Protect(function() AA.Draw(GetTime()) end)

-- The two lines: who sells it; how many you have, and how far they are
function AA.Words(kind, count, name, yards)
    local title = (kind == "bullet" and L["%s sells bullets"] or L["%s sells arrows"]):format(name)
    local sub = count > 0 and L["You have %d left"]:format(count) or L["You have none left"]
    if yards and yards >= 10 then
        sub = sub .. "  -  " .. L["about %d yards away"]:format(math.floor(yards / 5 + 0.5) * 5)
    end
    return title, sub
end

function AA.Show(kind, count, name, yards)
    if not frame then Build() end
    local title, sub = AA.Words(kind, count, name, yards)
    frame.icon:SetTexture(AA.ICON[kind])
    frame.title:SetText(title)
    frame.sub:SetText(sub)
    if count > 0 then frame.sub:SetTextColor(unpack(ns.colors.text)) else frame.sub:SetTextColor(1, 0.38, 0.38) end
    frame.band:SetAlpha(ns.db.textShade ~= false and 0.4 or 0)
    -- icon and words together in the middle, whatever the name's length
    local wide = 0
    for _, fs in ipairs({ frame.title, frame.sub }) do
        wide = math.max(wide, tonumber(fs.GetStringWidth and Plain(fs:GetStringWidth())) or 0)
    end
    frame:SetWidth(math.max(160, 42 + wide))
    frame.icon:ClearAllPoints()
    frame.icon:SetPoint("LEFT", frame, "LEFT", 0, 0)
    AA.live = { at = GetTime(), calm = ns.Calm and ns.Calm() and true or false }
    AA.shown = AA.shown + 1
    ns.FadeStop(frame)
    frame:Show()
    AA.Draw(GetTime())
    driver:SetScript("OnUpdate", Tick)
    ns.Say(title .. ". " .. sub .. ".")
    if PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.TELL_MESSAGE) or AA.SOUND) end
end

---------------------------------------------------------------------------
-- When
---------------------------------------------------------------------------
local function Busy()
    if Fighting() or ns.arranging or AA.merchant then return true end
    local okD, dead = pcall(UnitIsDeadOrGhost, "player")
    if okD and ns.Yes(dead) then return true end
    local okT, taxi = pcall(UnitOnTaxi or function() end, "player")
    return okT and ns.Yes(taxi)
end

function AA.Update()
    local kind, count = AA.Short()
    if not kind then                                         -- enough again (you bought some): nothing to say
        AA.told, AA.last, AA.lastNear = false, nil, nil
        if AA.live then AA.Hide() end
        return
    end
    local now = GetTime()
    if Busy() then
        if AA.live then AA.Hide() end
        return
    end
    local name, yards = AA.Seller(kind)
    if not name then
        if AA.told and now - (AA.lastNear or 0) >= AA.AWAY then AA.told = false end
        return
    end
    AA.lastNear = now
    if AA.told or (AA.last and now - AA.last < AA.GAP) then return end
    AA.told, AA.last = true, now
    AA.Show(kind, count, name, yards)
end

local clock, since = CreateFrame("Frame"), 0
local OnClock = ns.Protect(function(_, dt)
    since = since + (dt or 0)
    if since < AA.TICK then return end
    since = 0
    AA.Update()
end)

local EVENTS = { "BAG_UPDATE", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP",
                 "GET_ITEM_INFO_RECEIVED", "PLAYER_ENTERING_WORLD", "NAME_PLATE_UNIT_ADDED",
                 "NAME_PLATE_UNIT_REMOVED", "MERCHANT_SHOW", "MERCHANT_CLOSED", "PLAYER_REGEN_DISABLED" }
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event, unit)
    if event == "NAME_PLATE_UNIT_ADDED" then
        unit = Plain(unit)
        if unit and not ns.Yes(UnitIsPlayer(unit)) and not ns.Yes(UnitCanAttack("player", unit)) then
            AA.sight[unit] = { at = 0 }
        end
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        unit = Plain(unit)
        if unit then AA.sight[unit] = nil end
    elseif event == "MERCHANT_SHOW" then
        AA.merchant = true
        AA.Hide()
        -- at one who sells it already: no need to be told as the window closes
        local kind = AA.Short()
        if kind and ns.Sellers.Sells(ns.Sellers.ByUnit("npc"), kind) then AA.told, AA.lastNear = true, GetTime() end
    elseif event == "MERCHANT_CLOSED" then
        AA.merchant = false
    elseif event == "PLAYER_REGEN_DISABLED" then
        AA.Hide()
    else
        dirty = true
    end
end))

function AA:Apply(run)
    local want = run and ns.db.ammoAlert and AA.Hunter() and true or false
    dirty = true
    if want and not self.running then
        for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
        clock:SetScript("OnUpdate", OnClock)
    elseif not want and self.running then
        events:UnregisterAllEvents()
        clock:SetScript("OnUpdate", nil)
        self.sight, self.merchant = {}, false
        AA.Hide()
    end
    self.running = want
end

ns.RegisterModule("ammoAlert", AA)

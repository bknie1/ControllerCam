-- ControllerCam HUD: a small mark on each slot of the game's own bags and of the bank's tab you are on.
--   A corner in the colour of the item's kind: gear blue, consumables green, trade goods and reagents amber, quest
--   items gold, junk grey. Other things (bags, recipes, keys) get none.
--   A gold star on a favourite of yours, a coin on what you set as always junk (ItemRules.lua).
--   A green arrow on gear that is clearly better than what you wear in its slot, for the spec you have on, and that
--   you can put on now (Vendor.lua's V.UpgradeMark: the stats weighed for your class and talents, the armour you
--   wear at your level, rings, trinkets and one-handers against the weaker of your two).
-- The game's own quality edge, its coin on grey items and its gold edge on quest items stay its own: the corner
-- tells the kind, which the game does not show. Each mark is a frame of ours laid over a game's item button; nothing
-- is written into the game's buttons or windows (rule 7 of docs/DESIGN.md: turned off, the bags are the game's
-- again). They are redrawn just after the game redraws a bag window of its own (a hook on its UpdateItems), after
-- the bags change, and as a rule is set: once a frame at most, and only for windows that are open.

local ADDON, ns = ...
local L = ns.L

local S = { active = false, marks = setmetatable({}, { __mode = "k" }), hooked = {}, made = 0, passes = 0 }
ns.SlotMarks = S

ns.RegisterSetting({
    key = "slotMarks", kind = "boolean", default = true, command = "slotmarks", section = "Bags, bank and vendor",
    label = "Kind marks on your bag slots",
    tip = "a small corner on each item in the game's own bags and bank, coloured by its kind: gear blue, consumables green, trade goods amber, quest items gold, junk grey. A favourite of yours gets a gold star, and an item you set as always junk a coin, so you can tell at a glance what stays and what goes",
})

ns.RegisterSetting({
    key = "upgradeArrows", kind = "boolean", default = true, command = "upgradearrows", section = "Bags, bank and vendor",
    label = "Upgrade arrows on your bag slots",
    tip = "a small green arrow on gear in your bags that is clearly better than what you wear in its slot, for the spec you have on. Only gear you can put on now, of the armour you wear at your level; rings, trinkets and one-handers are weighed against the weaker of your two",
    onChange = function() if S.active then S:Queue() end end,
})

S.COLOURS = {
    gear = { 0.42, 0.62, 0.92 },
    consumable = { 0.36, 0.80, 0.44 },
    trade = { 0.95, 0.66, 0.24 },
    quest = { 1.00, 0.82, 0.20 },
    junk = { 0.58, 0.58, 0.58 },
}
S.CORNER = 11                         -- the corner's legs, in pixels of a 37 px slot
S.ALPHA = 0.85
S.BADGE = 13
S.STAR = "PetJournal-FavoritesIcon"   -- the game's own favourite star (its pet and mount journals)
S.STAR_FILE = "Interface\\Common\\ReputationStar"
S.COIN = "bags-junkcoin"              -- the game's own junk coin
S.COIN_FILE = "Interface\\MoneyFrame\\UI-CopperIcon"
S.ARROW = "bags-greenarrow"           -- the game's own upgrade arrow (its bags, where it has one)
S.ARROW_FILE = "Interface\\Buttons\\Arrow-Up-Up"
S.ARROW_SIZE = 14

-- The game's windows whose item buttons are marked
S.WINDOWS = { "ContainerFrameCombinedBags" }
for i = 1, 13 do S.WINDOWS[#S.WINDOWS + 1] = "ContainerFrame" .. i end
S.BANK = { window = "BankPanel", redraw = "RefreshAllItemsForSelectedTab" }

local GEAR = { [2] = true, [4] = true }                               -- weapons, armour
local TRADE = { [3] = true, [5] = true, [7] = true, [8] = true }      -- gems, reagents, trade goods, enhancements

local kinds = {}                                                      -- item ID -> its class (false: not known)
local function ClassOf(id)
    local known = kinds[id]
    if known ~= nil then return known or nil end
    local get = (C_Item and C_Item.GetItemInfoInstant) or rawget(_G, "GetItemInfoInstant")
    local classID
    if get then
        local ok, _, _, _, _, _, c = pcall(get, id)
        classID = ok and not ns.IsSecret(c) and type(c) == "number" and c or nil
    end
    kinds[id] = classID or false
    return classID
end

-- The kind an item is shown as: "gear", "consumable", "trade", "quest", "junk" or nil
function S.Kind(id, quality, quest)
    if quality == 0 then return "junk" end
    if quest then return "quest" end
    local classID = ClassOf(id)
    if classID == 12 then return "quest" end
    if GEAR[classID] then return "gear" end
    if classID == 0 then return "consumable" end
    if TRADE[classID] then return "trade" end
end

local function Atlas(tex, atlas, file)
    local info = C_Texture and C_Texture.GetAtlasInfo
    if info and pcall(info, atlas) and info(atlas) then tex:SetAtlas(atlas) else tex:SetTexture(file) end
end

-- The mark over one button of the game's (made once, out of a fight; nil until then)
local function Mark(button)
    local m = S.marks[button]
    if m or InCombatLockdown() then return m end
    local ok, made = pcall(function()
        local f = CreateFrame("Frame", nil, button)
        f:SetAllPoints(button)
        f:SetFrameLevel((button:GetFrameLevel() or 0) + 3)
        f:EnableMouse(false)
        local corner = f:CreateTexture(nil, "OVERLAY")
        corner:SetTexture("Interface\\Buttons\\WHITE8X8")
        corner:SetSize(S.CORNER, S.CORNER)
        corner:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 2, 2)
        -- (a triangle: the square's top right corner folded onto its top left)
        if corner.SetVertexOffset then pcall(corner.SetVertexOffset, corner, 3, -S.CORNER, 0) end
        f.corner = corner
        local badge = f:CreateTexture(nil, "OVERLAY")
        badge:SetSize(S.BADGE, S.BADGE)
        badge:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
        f.badge = badge
        local up = f:CreateTexture(nil, "OVERLAY")
        up:SetSize(S.ARROW_SIZE, S.ARROW_SIZE)
        up:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
        Atlas(up, S.ARROW, S.ARROW_FILE)
        local okT, tex = pcall(up.GetTexture, up)
        if okT and tex == S.ARROW_FILE then up:SetVertexColor(0.35, 1, 0.35, 1) end   -- (the plain arrow, green)
        up:Hide()
        f.up = up
        return f
    end)
    if not ok then
        ns.Note("slot marks: no mark on a button of the game's: %s", tostring(made))
        return nil
    end
    S.marks[button] = made
    S.made = S.made + 1
    return made
end

-- What is in the button's slot, and its mark drawn to match
function S.Draw(button)
    local A = ns.ItemActions
    local bag, slot
    if A and A.SlotOf then bag, slot = A.SlotOf(button) end
    local m
    local info = bag and C_Container and C_Container.GetContainerItemInfo
        and select(2, pcall(C_Container.GetContainerItemInfo, bag, slot))
    local id = type(info) == "table" and ns.Plain(info.itemID) or nil
    if type(id) ~= "number" then
        m = S.marks[button]
        if m then m:Hide() end
        return nil
    end
    m = Mark(button)
    if not m then return nil end
    local quest = C_Container.GetContainerItemQuestInfo
        and select(2, pcall(C_Container.GetContainerItemQuestInfo, bag, slot))
    local quality = ns.Plain(info.quality)
    local kind = S.Kind(id, type(quality) == "number" and quality or nil,
        type(quest) == "table" and ns.Yes(quest.isQuestItem) or false)
    local colour = kind and S.COLOURS[kind]
    if colour then
        m.corner:SetVertexColor(colour[1], colour[2], colour[3], S.ALPHA)
        m.corner:Show()
    else
        m.corner:Hide()
    end
    local rule = ns.ItemRules and ns.ItemRules.Of(id)
    if rule == "fav" then
        Atlas(m.badge, S.STAR, S.STAR_FILE)
        m.badge:SetVertexColor(1, 1, 1, 1)
        m.badge:Show()
    elseif rule == "junk" and quality ~= 0 then     -- (a grey item has the game's own coin)
        Atlas(m.badge, S.COIN, S.COIN_FILE)
        m.badge:SetVertexColor(1, 1, 1, 1)
        m.badge:Show()
    else
        m.badge:Hide()
    end
    local V = ns.Vendor
    local up = ns.db.upgradeArrows ~= false and kind == "gear" and V and V.UpgradeMark
        and V.UpgradeMark(ns.Plain(info.hyperlink) or id) or false
    if m.up then if up then m.up:Show() else m.up:Hide() end end
    m.kind, m.rule, m.upgrade = kind, rule, up
    m:Show()
    return m
end

-- Every item button of an open window of the game's
local function Buttons(window, out)
    if not (window and window.IsShown and window:IsShown()) then return end
    local enum = window.EnumerateValidItems
    if type(enum) ~= "function" then return end
    local ok, err = pcall(function()
        for _, button in enum(window) do out[#out + 1] = button end
    end)
    if not ok then ns.Note("slot marks: the buttons of a window would not list: %s", tostring(err)) end
end

function S:Refresh()
    self.queued = false
    if not self.active then return end
    self:Hook()                                       -- (a window the game made since: hooked as it is first seen)
    local list = {}
    for _, name in ipairs(S.WINDOWS) do Buttons(rawget(_G, name), list) end
    Buttons(rawget(_G, S.BANK.window), list)
    local arrows = 0
    for _, button in ipairs(list) do
        local m = S.Draw(button)
        if m and m.upgrade then arrows = arrows + 1 end
    end
    self.passes, self.last, self.arrows = self.passes + 1, #list, arrows
end

-- Once a frame at most, whatever asked
function S:Queue()
    if not self.active or self.queued then return end
    self.queued = true
    C_Timer.After(0, function() ns.Protect(function() S:Refresh() end)() end)
end

-- The game's own redraw of a window: ours just after it
function S:Hook()
    local function Hook(name, method)
        local window = rawget(_G, name)
        local key = name .. "." .. method
        if self.hooked[key] or type(window) ~= "table" or type(window[method]) ~= "function" then return end
        self.hooked[key] = true
        hooksecurefunc(window, method, function() S:Queue() end)
    end
    for _, name in ipairs(S.WINDOWS) do Hook(name, "UpdateItems") end
    Hook(S.BANK.window, S.BANK.redraw)
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event)
    if event == "BANKFRAME_OPENED" then S:Hook() end
    -- (an item's stats only now known from the server: its arrow is worked out again)
    if event == "GET_ITEM_INFO_RECEIVED" and ns.Vendor and ns.Vendor.ForgetUpgrades then ns.Vendor.ForgetUpgrades() end
    S:Queue()
end)
S.EVENTS = { "BAG_UPDATE_DELAYED", "PLAYERBANKSLOTS_CHANGED", "BANKFRAME_OPENED", "PLAYER_REGEN_ENABLED",
             "QUEST_ACCEPTED", "QUEST_REMOVED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP",
             "ACTIVE_TALENT_GROUP_CHANGED", "CHARACTER_POINTS_CHANGED", "GET_ITEM_INFO_RECEIVED" }

function S:Apply(run)
    local on = run and ns.db.slotMarks and true or false
    if on == self.active then return end
    self.active = on
    if on then
        self:Hook()
        for _, e in ipairs(S.EVENTS) do pcall(events.RegisterEvent, events, e) end
        self:Queue()
    else
        events:UnregisterAllEvents()
        for _, m in pairs(self.marks) do m:Hide() end
    end
end

function S.Describe()
    return {
        ("slot marks %s: %d made, %d passes, %d buttons last, %d upgrade arrows; hooked: %s"):format(tostring(S.active),
            S.made, S.passes, S.last or 0, S.arrows or 0, (function()
                local t = {}
                for key in pairs(S.hooked) do t[#t + 1] = key end
                table.sort(t)
                return #t > 0 and table.concat(t, ", ") or "nothing yet"
            end)()),
    }
end

ns.RegisterModule("slotmarks", S)

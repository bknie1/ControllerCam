-- ControllerCam HUD: the field guide (the window).
-- /cchud guide, or its key binding. Five pages: Money (what is worth your time: what to sell of what you hold,
-- what to gather with your skills, what to make with your recipes, each with its reasons), then Fish, Herbs,
-- Ore and Hides (every kind, with where it is found, what it takes and what it pays).
-- With the controller: up and down choose, left and right jump to the next letter, the shoulder buttons turn
-- the page, Y sorts by name or by price, A puts the chosen thing on your farm list, B closes. With the mouse:
-- point at a row. Those buttons are bound to the window while it is open (ns.PadKeys); every other button
-- stays the game's, and so does a fight. /cchud guide <a piece of a name> opens it at that item.
-- A window of our own: the game has none for this. What it shows is worked out in Guide.lua.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local W = { page = "money", index = 1, top = 1, rows = {}, list = {}, tabs = {}, byPrice = false }
ns.GuideWindow = W

W.PAGES = { "money", "fishing", "herbalism", "mining", "skinning" }
W.TITLES = { money = L["Money"], fishing = L["Fish"], herbalism = L["Herbs"], mining = L["Ore"], skinning = L["Hides"] }
W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD1", "PAD4", "PAD2",
           "ESCAPE" }
local ROWS, ROW, TOP = 8, 36, 74
local WIDTH, HEIGHT, LIST = 720, 480, 300      -- (tall enough for the longest entry: facts, three places, lore)
local RED = "|cffff6060"

local frame

local function KeyName(key)
    if ns.KeyText then return ns.KeyText(key) end                  -- (your controller's own icons: PadIcons.lua)
    local text = GetBindingText and GetBindingText(key) or key
    return (type(text) == "string" and text ~= "") and text or key
end

local function Icon(id)
    if id and C_Item and C_Item.GetItemIconByID then
        local ok, found = pcall(C_Item.GetItemIconByID, id)
        if ok and (type(found) == "number" or type(found) == "string") then return found end
    end
    return 134400
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Build()
    frame = CreateFrame("Frame", "ControllerCamHUD_GuideWindow", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(0.05, 0.05, 0.04, 0.96)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" } }) do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], frame, side[1])
        t:SetPoint(side[2], frame, side[2])
        t:SetHeight(1)
        t:SetColorTexture(0.98, 0.82, 0.3, 0.6)
    end
    frame.title = ns.FontString(frame, 15, "LEFT")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -12)
    frame.title:SetText(L["Field guide"])
    frame.summary = ns.FontString(frame, 9, "LEFT")
    frame.summary:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -4)
    frame.summary:SetWidth(WIDTH - 32)
    frame.summary:SetTextColor(unpack(C.muted))
    local last
    for i = #W.PAGES, 1, -1 do                                     -- the pages' names, along the top right
        local tab = ns.FontString(frame, 11, "RIGHT")
        if last then tab:SetPoint("RIGHT", last, "LEFT", -16, 0)
        else tab:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -14) end
        tab:SetText(W.TITLES[W.PAGES[i]])
        W.tabs[W.PAGES[i]] = tab
        last = tab
    end

    for i = 1, ROWS do
        local r = CreateFrame("Button", nil, frame)
        r:SetSize(LIST, ROW - 2)
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -TOP - (i - 1) * ROW)
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints(r)
        r.hl:SetColorTexture(1, 1, 1, 0.09)
        r.hl:Hide()
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(28, 28)
        r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = ns.FontString(r, 10, "LEFT")
        r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
        r.sub = ns.FontString(r, 8, "LEFT")
        r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 1)
        r.sub:SetTextColor(unpack(C.muted))
        r:SetScript("OnEnter", ns.Protect(function(self) if self.at then W:Choose(self.at) end end))
        r:SetScript("OnClick", ns.Protect(function(self) if self.at then W:Choose(self.at) end end))
        W.rows[i] = r
    end
    frame.count = ns.FontString(frame, 9, "LEFT")
    frame.count:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -TOP - ROWS * ROW - 2)
    frame.count:SetTextColor(unpack(C.muted))

    -- the chosen one, beside the list: its facts, then where, then a few lines about it
    local x = LIST + 28
    local wide = WIDTH - x - 18
    frame.bigIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.bigIcon:SetSize(48, 48)
    frame.bigIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -TOP)
    frame.bigIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.name = ns.FontString(frame, 13, "LEFT")
    frame.name:SetPoint("TOPLEFT", frame.bigIcon, "TOPRIGHT", 10, -4)
    frame.name:SetWidth(wide - 58)
    frame.facts = ns.FontString(frame, 10, "LEFT")
    frame.facts:SetPoint("TOPLEFT", frame.bigIcon, "BOTTOMLEFT", 0, -12)
    frame.whereHead = ns.FontString(frame, 10, "LEFT")
    frame.whereHead:SetPoint("TOPLEFT", frame.facts, "BOTTOMLEFT", 0, -12)
    frame.whereHead:SetTextColor(0.98, 0.82, 0.3)
    frame.where = ns.FontString(frame, 10, "LEFT")
    frame.where:SetPoint("TOPLEFT", frame.whereHead, "BOTTOMLEFT", 0, -4)
    frame.lore = ns.FontString(frame, 9, "LEFT")
    frame.lore:SetPoint("TOPLEFT", frame.where, "BOTTOMLEFT", 0, -12)
    frame.lore:SetTextColor(unpack(C.muted))
    for _, fs in ipairs({ frame.name, frame.facts, frame.where, frame.lore }) do
        if fs ~= frame.name then fs:SetWidth(wide) end
        if fs.SetWordWrap then fs:SetWordWrap(true) end
        if fs.SetJustifyV then fs:SetJustifyV("TOP") end
        if fs.SetSpacing then fs:SetSpacing(3) end
    end
    frame.empty = ns.FontString(frame, 11, "CENTER")
    frame.empty:SetPoint("CENTER", frame, "CENTER", 0, 0)
    frame.empty:SetWidth(WIDTH - 120)
    if frame.empty.SetWordWrap then frame.empty:SetWordWrap(true) end
    frame.empty:SetTextColor(unpack(C.muted))
    frame.hint = ns.FontString(frame, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 8)
    frame.hint:SetTextColor(unpack(C.muted))

    W.keys = ns.PadKeys("Guide", W.KEYS, function(key) W:Pad(key) end, function() frame:Hide() end)
    frame:SetScript("OnHide", ns.Protect(function() W.keys:Set(false) end))
    -- (Escape is one of its keys while it is open. It is not put on the game's list of windows that Escape
    -- closes: the game goes through that list with its own code, and an entry of ours spoils the run.)
    frame:Hide()
    W.frame = frame
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
-- The chosen row beside the list: icon, name, its facts, where it is found, and a few lines about it
local function Detail(item)
    local G = ns.Guide
    local facts, where, hearsay
    if W.page == "money" then
        facts = G.PickLines(item)
        if item.group == "gather" then where, hearsay = G.WhereLines(item.id) end
    else
        facts = G.Facts(item.id)
        where, hearsay = G.WhereLines(item.id)
    end
    local lore = ns.FishLore and ns.FishLore.fish[item.id] or nil
    if hearsay then
        local said = L["By repute: what gatherers say of the old world. What you take yourself sets it right."]
        lore = lore and (lore .. "\n\n" .. said) or said
    end
    return table.concat(facts, "\n"), where and table.concat(where, "\n") or nil, lore
end

local function RowWords(item)
    local G = ns.Guide
    if W.page == "money" then return G.PickWords(item) end
    local text = item.price and ns.MoneyColored(item.price) or L["no price yet"]
    if item.need then
        local need = ("%s %d"):format(G.KindName(W.page), item.need)
        text = text .. "     " .. (item.out and (RED .. need .. "|r") or need)
    end
    return text
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local G = ns.Guide
    local unpriced
    if self.page == "money" then
        self.list, unpriced = G.Picks()
        frame.summary:SetText(G.MoneyWords(unpriced))
    else
        self.list = G.List(self.page, self.byPrice)
        local my = G.MySkill(self.page)
        frame.summary:SetText(my and ("%s %d"):format(G.KindName(self.page), my)
            or L["%s: not learned on this character"]:format(G.KindName(self.page)))
    end
    local n = #self.list
    self.index = ns.Clamp(self.index, 1, math.max(1, n))
    if self.index < self.top then self.top = self.index end
    if self.index > self.top + ROWS - 1 then self.top = self.index - ROWS + 1 end
    self.top = ns.Clamp(self.top, 1, math.max(1, n - ROWS + 1))
    for _, page in ipairs(W.PAGES) do
        W.tabs[page]:SetTextColor(unpack(page == self.page and C.text or C.muted))
    end
    for i, r in ipairs(self.rows) do
        local at = self.top + i - 1
        local item = self.list[at]
        if item then
            r.at = at
            r.icon:SetTexture(Icon(item.id))
            r.name:SetText(item.name)
            r.name:SetTextColor(unpack(item.out and C.muted or C.text))
            r.sub:SetText(RowWords(item))
            if at == self.index then r.hl:Show() else r.hl:Hide() end
            r:Show()
        else
            r.at = nil
            r:Hide()
        end
    end
    frame.count:SetText(n > ROWS and ("%d - %d / %d"):format(self.top, math.min(n, self.top + ROWS - 1), n) or "")
    local chosen = self.list[self.index]
    if chosen then
        local facts, where, lore = Detail(chosen)
        frame.bigIcon:SetTexture(Icon(chosen.id))
        frame.bigIcon:Show()
        frame.name:SetText(chosen.name)
        frame.facts:SetText(facts)
        frame.whereHead:SetText(where and L["Where"] or "")
        frame.where:SetText(where or "")
        frame.lore:SetText(lore or "")
        frame.empty:Hide()
    else
        frame.bigIcon:Hide()
        for _, fs in ipairs({ frame.name, frame.facts, frame.whereHead, frame.where, frame.lore }) do fs:SetText("") end
        frame.empty:SetText(self.page == "money" and G.MoneyWords(unpriced) or "")
        frame.empty:Show()
    end
    local hint = ("%s %s    %s %s"):format(KeyName("PADDUP"), L["Choose"], KeyName("PADRSHOULDER"), L["Page"])
    if self.page ~= "money" then
        hint = hint .. ("    %s %s    %s %s"):format(KeyName("PADDRIGHT"), self.byPrice and L["Further"] or L["Letter"],
            KeyName("PAD4"), self.byPrice and L["By name"] or L["By price"])
    end
    frame.hint:SetText(hint .. ("    %s %s    %s %s"):format(KeyName("PAD1"), L["Farm list"], KeyName("PAD2"), L["Close"]))
end

function W:Choose(at)
    self.index = at
    self:Refresh()
end

function W:Page(page, index)
    if page == self.page and not index then return end
    self.page, self.index, self.top = page, index or 1, 1
    self:Refresh()
end

-- The page before or after this one, round and round
function W:Turn(by)
    for i, page in ipairs(W.PAGES) do
        if page == self.page then
            self:Page(W.PAGES[(i - 1 + by) % #W.PAGES + 1])
            return
        end
    end
end

-- To the next letter of the names (or the one before); by price, or on the Money page, a screenful on
function W:Leap(by)
    local list, at = self.list, self.index
    if self.page == "money" or self.byPrice or not list[at] then
        self:Choose(ns.Clamp(at + by * ROWS, 1, math.max(1, #list)))
        return
    end
    local function Letter(i) return (list[i].name or ""):sub(1, 1):upper() end
    local here = Letter(at)
    local to = at
    if by > 0 then
        while to < #list and Letter(to) == here do to = to + 1 end
        if Letter(to) == here then to = at end                       -- the last letter: stay
    else
        while to > 1 and Letter(to) == here do to = to - 1 end      -- the end of the letter before,
        local before = Letter(to)
        while to > 1 and Letter(to - 1) == before do to = to - 1 end   -- then its first
        if before == here then to = 1 end
    end
    self:Choose(to)
end

-- The chosen thing onto the farm list (Farm.lua, The Mentor's)
function W:Farm()
    local chosen = self.list[self.index]
    if not chosen then return end
    if ns.Farm and ns.db.farmList then
        ns.Farm.Add(chosen.id)
    else
        ns.Say(L["Switch the farm list on first, in the HUD's options."])
    end
end

function W:Pad(button)
    if not (frame and frame:IsShown()) then return false end
    if button == "PADDUP" then self:Choose(self.index - 1)
    elseif button == "PADDDOWN" then self:Choose(self.index + 1)
    elseif button == "PADDLEFT" then self:Leap(-1)
    elseif button == "PADDRIGHT" then self:Leap(1)
    elseif button == "PADLSHOULDER" then self:Turn(-1)
    elseif button == "PADRSHOULDER" then self:Turn(1)
    elseif button == "PAD1" then self:Farm()
    elseif button == "PAD4" then
        if self.page ~= "money" then
            self.byPrice, self.index, self.top = not self.byPrice, 1, 1
            self:Refresh()
        end
    elseif button == "PAD2" or button == "ESCAPE" then self:Close()
    else return false end
    return true
end

function W:Close()
    if frame then frame:Hide() end
    if self.keys then self.keys:Set(false) end
end

function W:Open()
    if not frame then Build() end
    if frame:IsShown() then return end
    frame:Show()
    self.keys:Set(true)
    self:Refresh()
end

function W:Toggle()
    if frame and frame:IsShown() then self:Close(); return false end
    self:Open()
    return true
end

function ControllerCamHUD_FieldGuide() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_FIELDGUIDE = L["Field guide"]
ns.RegisterCommand("guide", function(arg)
    if type(arg) == "string" and arg:match("%S") then
        local kind, at = ns.Guide.Find(arg:match("^%s*(.-)%s*$"))
        if not kind then
            ns.Say(L["The field guide has nothing by that name."])
            return
        end
        W.byPrice = false
        W:Open()
        W:Page(kind, at)
        return
    end
    W:Toggle()
end, "/cchud guide", "open or close the field guide: fish, herbs, ore and hides, where each is found and what it pays, and what is worth your time; with a piece of a name, it opens at that item")

ns.RegisterCheck(function(row, run, db)
    if not (run and db.fieldGuide) then row("the field guide is closed while it is off", not (frame and frame:IsShown())) end
end)

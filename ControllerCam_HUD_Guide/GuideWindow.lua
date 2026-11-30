-- ControllerCam HUD: the field guide (the window).
-- /cchud guide, or its key binding. Five pages: Money (what is worth your time: what to sell of what you hold,
-- what to gather with your skills, what to make with your recipes, each with its reasons), then Fish, Herbs,
-- Ore and Hides (every kind, with where it is found, what it takes and what it pays).
-- With the controller: up and down choose, left and right jump to the next letter (the letters run along the
-- top), the shoulder buttons turn the page, Y sorts by name or by price, X shows everything, what is within
-- your skill, or what you have taken yourself, A puts the chosen thing on your farm list, B closes. With the
-- mouse: point at a row.
-- It fills the screen, or is a window in the middle of it (the option "Field guide fills the screen"), at the
-- game's own interface scale times the size you set. The way in: /cchud guide, its key binding, or the Field
-- guide button under the game's menu (ours, hung under the menu as the Reload button is: nothing is added to it). Those buttons are bound to the window while it is open (ns.PadKeys); every other button
-- stays the game's, and so does a fight. /cchud guide <a piece of a name> opens it at that item.
-- A window of our own: the game has none for this. What it shows is worked out in Guide.lua.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local W = { page = "money", index = 1, top = 1, rows = {}, list = {}, tabs = {}, byPrice = false, filter = 1,
            shown = 8 }
ns.GuideWindow = W

W.PAGES = { "money", "fishing", "herbalism", "mining", "skinning", "cloth", "item" }
W.TITLES = { money = L["Money"], fishing = L["Fish"], herbalism = L["Herbs"], mining = L["Ore"], skinning = L["Hides"],
             cloth = L["Cloth"], item = L["Items"] }
W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD1", "PAD3", "PAD4",
           "PAD2", "ESCAPE" }
W.FILTERS = { L["everything"], L["within your skill"], L["taken by you"] }
local ROW, TOP, FOOT = 36, 78, 100             -- a row's height, the room above the rows and below them
local WIDTH, HEIGHT = 720, 480                 -- as a window, at least (tall enough for the longest entry)
W.PART_WIDE, W.PART_TALL = 0.65, 0.7           -- as a window: this much of the screen, each way
W.MOST_WIDE = 1180                             -- filling the screen, the page is no wider than this (a wide screen)

-- The two looks: the HUD's dark page, and parchment with dark ink (the game's own quest parchment where this
-- client has it, else a plain parchment colour)
W.LOOKS = {
    { text = C.text, muted = C.muted, head = { 0.98, 0.82, 0.3 }, hl = { 1, 1, 1, 0.09 },
      back = { 0.05, 0.05, 0.04, 0.96 }, line = { 0.98, 0.82, 0.3, 0.6 },
      red = "|cffff6060", gold = "|cfffad14d", lit = "|cffffffff", dim = "|cff5a6070" },
    { text = { 0.17, 0.11, 0.05 }, muted = { 0.36, 0.28, 0.18 }, head = { 0.5, 0.1, 0.05 },
      hl = { 0.25, 0.15, 0.05, 0.16 }, back = { 0.87, 0.79, 0.62, 1 }, line = { 0.35, 0.22, 0.1, 0.8 },
      red = "|cff8c1a10", gold = "|cff8c1a10", lit = "|cff2b1c0d", dim = "|cffb39d78", parchment = true },
}
W.PARCHMENT = { "QuestBG-Parchment", "QuestDetailsBackgrounds", "UI-Frame-Parchment" }   -- the game's art, if here
W.ink = W.LOOKS[1]

ns.RegisterSetting({
    key = "guideFills", kind = "boolean", default = false, command = "guidefull", section = "Fishing",
    label = "Field guide fills the screen",
    tip = "the field guide opens over the whole screen, drawn larger; off, it is a window over about two thirds of the screen",
})
ns.RegisterSetting({
    key = "guideFullText", kind = "number", default = 1.6, min = 1, max = 2.4, percent = true,
    command = "guidetext", section = "Fishing", label = "Field guide text, filling the screen",
    tip = "how much larger the field guide's text, rows and icons are drawn when it fills the screen, in percent of their size as a window",
})
ns.RegisterSetting({
    key = "guideLook", kind = "number", default = 1, min = 1, max = 2, command = "guidelook", section = "Fishing",
    choices = { "Dark", "Parchment" },
    label = "Field guide look",
    tip = "the HUD's dark page, or parchment with dark ink, like the game's books and quest pages",
})
ns.RegisterSetting({
    key = "guideScale", kind = "number", default = 1, min = 0.8, max = 2, percent = true,
    command = "guidesize", section = "Fishing", label = "Field guide size",
    tip = "how large the field guide is drawn, in percent of the game's own interface scale (100 is the size of the game's windows)",
})
ns.RegisterSaved("guideTold", function(old) return old and true or false end)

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
    frame:SetFrameStrata("FULLSCREEN_DIALOG")          -- (over the game's menu, when opened from under it)
    if frame.SetFrameLevel then frame:SetFrameLevel(60) end
    frame:EnableMouse(true)
    -- the page: everything is laid out on it. As a window it is the frame; filling the screen it sits in the
    -- middle of the frame, no wider than a book reads well (W:Layout)
    frame.page = CreateFrame("Frame", nil, frame)
    frame.page:SetAllPoints(frame)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.art = frame:CreateTexture(nil, "BORDER")                 -- the parchment's own art, over its colour
    frame.art:SetAllPoints(frame)
    frame.art:Hide()
    frame.lines = {}
    for i, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" } }) do
        local t = frame:CreateTexture(nil, "ARTWORK")
        t:SetPoint(side[1], frame, side[1])
        t:SetPoint(side[2], frame, side[2])
        t:SetHeight(1)
        frame.lines[i] = t
    end
    local page = frame.page
    frame.title = ns.FontString(page, 15, "LEFT")
    frame.title:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -12)
    frame.title:SetText(L["Field guide"])
    frame.summary = ns.FontString(page, 9, "LEFT")
    frame.summary:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -4)
    frame.summary:SetTextColor(unpack(C.muted))
    local last
    for i = #W.PAGES, 1, -1 do                                     -- the pages' names, along the top right
        local tab = ns.FontString(page, 11, "RIGHT")
        if last then tab:SetPoint("RIGHT", last, "LEFT", -16, 0)
        else tab:SetPoint("TOPRIGHT", page, "TOPRIGHT", -16, -14) end
        tab:SetText(W.TITLES[W.PAGES[i]])
        W.tabs[W.PAGES[i]] = tab
        last = tab
    end

    -- On parchment the words are plain ink: no outline, no shadow (and the HUD's outline again on the dark look)
    function W.Plain(fs)
        local file, size = fs:GetFont()
        if not file then return end
        if W.ink.parchment then
            fs:SetFont(file, size, "")
            fs:SetShadowOffset(0, 0)
        else
            fs:SetFont(file, size, "OUTLINE")
            fs:SetShadowOffset(1, -1)
        end
    end
    frame.letters = ns.FontString(page, 10, "LEFT")                -- the letters of this page's names
    frame.letters:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -56)
    function W.Row(i)
        if W.rows[i] then return W.rows[i] end
        local r = CreateFrame("Button", nil, page)
        r:SetSize(300, ROW - 2)                                   -- (its width is the layout's: W:Layout)
        r:SetPoint("TOPLEFT", page, "TOPLEFT", 10, -TOP - (i - 1) * ROW)
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints(r)
        r.hl:SetColorTexture(unpack(W.ink.hl))
        r.hl:Hide()
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(28, 28)
        r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = ns.FontString(r, 10, "LEFT")
        r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
        r.sub = ns.FontString(r, 8, "LEFT")
        r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 1)
        r.sub:SetTextColor(unpack(W.ink.muted))
        W.Plain(r.name)
        W.Plain(r.sub)
        r:SetScript("OnEnter", ns.Protect(function(self) if self.at then W:Choose(self.at) end end))
        r:SetScript("OnClick", ns.Protect(function(self) if self.at then W:Choose(self.at) end end))
        W.rows[i] = r
        return r
    end
    frame.count = ns.FontString(page, 9, "LEFT")
    frame.count:SetTextColor(unpack(C.muted))

    -- the chosen one, beside the list: its facts, then where, then a few lines about it
    frame.bigIcon = page:CreateTexture(nil, "ARTWORK")
    frame.bigIcon:SetSize(48, 48)
    frame.bigIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.name = ns.FontString(page, 13, "LEFT")
    frame.name:SetPoint("TOPLEFT", frame.bigIcon, "TOPRIGHT", 10, -4)
    frame.facts = ns.FontString(page, 10, "LEFT")
    frame.facts:SetPoint("TOPLEFT", frame.bigIcon, "BOTTOMLEFT", 0, -12)
    frame.whereHead = ns.FontString(page, 10, "LEFT")
    frame.whereHead:SetPoint("TOPLEFT", frame.facts, "BOTTOMLEFT", 0, -12)
    frame.whereHead:SetTextColor(0.98, 0.82, 0.3)
    frame.where = ns.FontString(page, 10, "LEFT")
    frame.where:SetPoint("TOPLEFT", frame.whereHead, "BOTTOMLEFT", 0, -4)
    frame.lore = ns.FontString(page, 9, "LEFT")
    frame.lore:SetPoint("TOPLEFT", frame.where, "BOTTOMLEFT", 0, -12)
    frame.lore:SetTextColor(unpack(C.muted))
    for _, fs in ipairs({ frame.name, frame.facts, frame.where, frame.lore }) do
        if fs.SetWordWrap then fs:SetWordWrap(true) end
        if fs.SetJustifyV then fs:SetJustifyV("TOP") end
        if fs.SetSpacing then fs:SetSpacing(3) end
    end
    frame.empty = ns.FontString(page, 11, "CENTER")
    frame.empty:SetPoint("CENTER", page, "CENTER", 0, 0)
    if frame.empty.SetWordWrap then frame.empty:SetWordWrap(true) end
    frame.empty:SetTextColor(unpack(C.muted))
    frame.hint = ns.FontString(page, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 14, 8)
    frame.hint:SetTextColor(unpack(C.muted))

    W.keys = ns.PadKeys("Guide", W.KEYS, function(key) W:Pad(key) end, function() frame:Hide() end)
    frame:SetScript("OnHide", ns.Protect(function() W.keys:Set(false) end))
    -- (Escape is one of its keys while it is open. It is not put on the game's list of windows that Escape
    -- closes: the game goes through that list with its own code, and an entry of ours spoils the run.)
    frame:Hide()
    W.frame = frame
    W:Layout()
end

-- The look: the page's colour and art, and the ink of every word on it
function W:Ink()
    local db = ns.db or {}
    local ink = W.LOOKS[tonumber(db.guideLook) or 1] or W.LOOKS[1]
    W.ink = ink
    if ns.Guide and ns.Guide.Ink then ns.Guide.Ink(ink.parchment) end
    if not frame then return end
    frame.back:SetColorTexture(unpack(ink.back))
    local art
    if ink.parchment and C_Texture and C_Texture.GetAtlasInfo and frame.art.SetAtlas then
        for _, name in ipairs(W.PARCHMENT) do
            local ok, info = pcall(C_Texture.GetAtlasInfo, name)
            if ok and info then art = name; break end
        end
    end
    if art then
        frame.art:SetAtlas(art)
        frame.art:Show()
    else
        frame.art:Hide()
    end
    W.art = ink.parchment and (art or "plain") or nil
    for _, t in ipairs(frame.lines) do t:SetColorTexture(unpack(ink.line)) end
    for _, fs in ipairs({ frame.title, frame.name, frame.facts, frame.where }) do fs:SetTextColor(unpack(ink.text)) end
    for _, fs in ipairs({ frame.summary, frame.count, frame.lore, frame.empty, frame.hint }) do
        fs:SetTextColor(unpack(ink.muted))
    end
    frame.whereHead:SetTextColor(unpack(ink.head))
    for _, fs in ipairs({ frame.title, frame.name, frame.facts, frame.where, frame.summary, frame.count, frame.lore,
                          frame.empty, frame.hint, frame.whereHead, frame.letters }) do W.Plain(fs) end
    for _, tab in pairs(W.tabs) do W.Plain(tab) end
    for _, r in ipairs(W.rows) do
        r.hl:SetColorTexture(unpack(ink.hl))
        r.sub:SetTextColor(unpack(ink.muted))
        W.Plain(r.name)
        W.Plain(r.sub)
    end
end

-- The frame's size and the page's: a window over most of the screen, or the whole screen with everything on
-- the page drawn larger, at the size set. The rows are as many as the page is tall for.
function W:Layout()
    self:Ink()
    if not frame then return end
    local db = ns.db or {}
    local scale = ns.Clamp(tonumber(db.guideScale) or 1, 0.8, 2)
    local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
    if not (type(sw) == "number" and sw > 320 and type(sh) == "number" and sh > 240) then sw, sh = 1024, 768 end
    sw, sh = sw / scale, sh / scale                                -- the screen, in the guide's own measure
    local full = db.guideFills and true or false
    local zoom = full and ns.Clamp(tonumber(db.guideFullText) or 1.6, 1, 2.4) or 1
    local page = frame.page
    frame:SetScale(scale)
    frame:ClearAllPoints()
    page:ClearAllPoints()
    page:SetScale(zoom)                                            -- (the words, rows and icons together)
    local pw, ph
    if full then
        frame:SetSize(sw, sh)
        pw, ph = math.min((sw - 48) / zoom, W.MOST_WIDE), (sh - 40) / zoom
        page:SetSize(pw, ph)
        page:SetPoint("CENTER", frame, "CENTER", 0, 0)
    else
        pw = math.min(sw, math.max(WIDTH, math.floor(sw * W.PART_WIDE)))
        ph = math.min(sh, math.max(HEIGHT, math.floor(sh * W.PART_TALL)))
        frame:SetSize(pw, ph)
        page:SetAllPoints(frame)
    end
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    local list = ns.Clamp(math.floor(pw * 0.42), 280, 400)
    self.full, self.wide, self.tall, self.zoom = full, pw, ph, zoom
    self.shown = math.max(3, math.floor((ph - TOP - FOOT) / ROW))
    for i = 1, self.shown do W.Row(i):SetWidth(list) end
    for i = self.shown + 1, #self.rows do self.rows[i]:Hide() end
    frame.count:ClearAllPoints()
    frame.count:SetPoint("TOPLEFT", page, "TOPLEFT", 16, -TOP - self.shown * ROW - 2)
    local x = list + 28
    local wide = pw - x - 18
    frame.bigIcon:ClearAllPoints()
    frame.bigIcon:SetPoint("TOPLEFT", page, "TOPLEFT", x, -TOP)
    frame.name:SetWidth(wide - 58)
    for _, fs in ipairs({ frame.facts, frame.where, frame.lore }) do fs:SetWidth(wide) end
    frame.summary:SetWidth(pw - 32)
    frame.empty:SetWidth(pw - 120)
    self:Refresh()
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
    local text = item.price and G.Coin(item.price) or L["no price yet"]
    if item.need then
        local need = ("%s %d"):format(G.KindName(W.page), item.need)
        text = text .. "     " .. (item.out and (W.ink.red .. need .. "|r") or need)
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
        self.list = G.List(self.page, self.byPrice, self.filter)
        local words
        if G.Gathered(self.page) then
            local my = G.MySkill(self.page)
            words = my and ("%s %d"):format(G.KindName(self.page), my)
                or L["%s: not learned on this character"]:format(G.KindName(self.page))
        else
            words = L["What you have come across: %d"]:format(#self.list)
        end
        if self.filter ~= 1 then words = words .. "     " .. L["Showing: %s"]:format(W.FILTERS[self.filter]) end
        frame.summary:SetText(words)
    end
    local ROWS = self.shown
    local n = #self.list
    self.index = ns.Clamp(self.index, 1, math.max(1, n))
    if self.index < self.top then self.top = self.index end
    if self.index > self.top + ROWS - 1 then self.top = self.index - ROWS + 1 end
    self.top = ns.Clamp(self.top, 1, math.max(1, n - ROWS + 1))
    for _, page in ipairs(W.PAGES) do
        W.tabs[page]:SetTextColor(unpack(page == self.page and W.ink.text or W.ink.muted))
    end
    for i = 1, ROWS do
        local r = self.rows[i]
        local at = self.top + i - 1
        local item = self.list[at]
        if item then
            r.at = at
            r.icon:SetTexture(Icon(item.id))
            r.name:SetText(item.name)
            r.name:SetTextColor(unpack(item.out and W.ink.muted or W.ink.text))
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
        frame.empty:SetText(self.page == "money" and G.MoneyWords(unpriced) or L["Nothing to show here yet."])
        frame.empty:Show()
    end
    -- the letters this page's names begin with, the chosen one's in gold (by name only: by price they mean nothing)
    local strip = ""
    if self.page ~= "money" and not self.byPrice and n > 0 then
        local has = {}
        for _, item in ipairs(self.list) do has[(item.name or ""):sub(1, 1):upper()] = true end
        local at = chosen and (chosen.name or ""):sub(1, 1):upper()
        local parts = {}
        for b = 65, 90 do
            local c = string.char(b)
            parts[#parts + 1] = (c == at and W.ink.gold or (has[c] and W.ink.lit or W.ink.dim)) .. c .. "|r"
        end
        strip = table.concat(parts, " ")
    end
    frame.letters:SetText(strip)
    local hint = ("%s %s    %s %s"):format(KeyName("PADDUP"), L["Choose"], KeyName("PADRSHOULDER"), L["Page"])
    if self.page ~= "money" then
        hint = hint .. ("    %s %s    %s %s    %s %s"):format(KeyName("PADDRIGHT"),
            self.byPrice and L["Further"] or L["Letter"], KeyName("PAD4"), self.byPrice and L["By name"] or L["By price"],
            KeyName("PAD3"), L["Show: %s"]:format(W.FILTERS[W.NextFilter(self.page, self.filter)]))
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
    if self.filter == 2 and not ns.Guide.Gathered(page) then self.filter = 1 end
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
        self:Choose(ns.Clamp(at + by * self.shown, 1, math.max(1, #list)))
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

-- The filter after this one ("within your skill" says nothing where no skill is needed)
function W.NextFilter(page, filter)
    local to = filter % #W.FILTERS + 1
    if to == 2 and not ns.Guide.Gathered(page) then to = 3 end
    return to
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
    elseif button == "PAD3" then
        if self.page ~= "money" then
            self.filter, self.index, self.top = W.NextFilter(self.page, self.filter), 1, 1
            self:Refresh()
        end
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
    ns.db.guideTold = true
    self:Layout()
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
        W.byPrice, W.filter = false, 1
        W:Open()
        W:Page(kind, at)
        return
    end
    W:Toggle()
end, "/cchud guide", "open or close the field guide: fish, herbs, ore and hides, where each is found and what it pays, and what is worth your time; with a piece of a name, it opens at that item")

---------------------------------------------------------------------------
-- The way in: a Field guide button under the game's menu. Our own button, hung under the menu while it is up, as
-- the Reload button is (World.lua): nothing is added to the menu and nothing of it is hooked or closed. The
-- guide opens over the menu; closing the guide leaves you at the menu.
---------------------------------------------------------------------------
W.MENU_GAP = 64               -- below the menu, as the Reload button is; under that button when it is there
local menuButton
local function MenuButton()
    if menuButton then return menuButton end
    local b = CreateFrame("Button", "ControllerCamHUD_GuideButton", UIParent, "UIPanelButtonTemplate")
    b:SetSize(160, 26)
    b:SetFrameStrata("FULLSCREEN_DIALOG")
    b:SetText(L["Field guide"])
    b:SetScript("OnClick", ns.Protect(function() W:Open() end))
    b:Hide()
    menuButton, W.menuButton = b, b
    return b
end

function W:MenuButton()
    local menu = _G.GameMenuFrame
    local want = ns.Guide and ns.Guide.active and menu and ns.ShownPlain(menu)
        and not (frame and frame:IsShown()) and not InCombatLockdown()
    if want then
        local b = MenuButton()
        local reload = _G.ControllerCamHUD_ReloadButton
        local under = reload and reload:IsShown() and reload or nil
        if not b:IsShown() or b.under ~= under then
            b:ClearAllPoints()
            if under then b:SetPoint("TOP", under, "BOTTOM", 0, -6)
            else b:SetPoint("TOP", menu, "BOTTOM", 0, -W.MENU_GAP) end
            b.under = under
            b:Show()
        end
    elseif menuButton and menuButton:IsShown() then
        menuButton:Hide()
    end
end

local menuWatch, since = CreateFrame("Frame"), 0
menuWatch:SetScript("OnUpdate", ns.Protect(function(_, dt)
    since = since + dt
    if since < 0.1 then return end
    since = 0
    W:MenuButton()
end))

-- Said once, until the guide has been opened: where it is
function W:Tell()
    if ns.db.guideTold then return end
    ns.db.guideTold = true
    ns.Say(L["The Field guide is under the game's menu: fish, herbs, ore and hides, where each is found and what pays. Or give it a button of its own in the game's key bindings."])
end

ns.RegisterCheck(function(row, run, db)
    if not (run and db.fieldGuide) then row("the field guide is closed while it is off", not (frame and frame:IsShown())) end
end)

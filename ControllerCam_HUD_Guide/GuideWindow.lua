-- ControllerCam HUD: the field guide (the window).
-- /cchud guide, or its key binding. The journal of everything you learn by playing, its pages down the left edge as
-- the game's own controller windows keep their tabs:
--   Journal (what it learned lately), Bestiary and Fauna (the creatures you came across, telling more the more you
--   defeat), Flora, Fish and Ore (every herb, fish and ore, where each is found and what it pays), Places (the
--   zones you walked), then Hides, Cloth, Items and Money (what is worth your time: what to sell of what you hold,
--   what to gather with your skills, what to make with your recipes, each with its reasons).
-- With the controller: the shoulder buttons go up and down the pages, the D-pad up and down the list, left and
-- right to the next letter (the letters run along the top), Y orders by name or the other way (price, most
-- defeated, latest visit), X shows everything or a part of it, A puts the chosen thing on your farm list (on the
-- Journal: opens what it learned), B closes. With the mouse: point at a row, click a page.
-- It is a book: the game's own spellbook parchment with dark ink (or the HUD's dark page: "Field guide look"). It
-- fills the screen, or is a window in the middle of it (the option "Field guide fills the screen"), at the game's
-- own interface scale times the size you set. The way in: /cchud guide, its key binding, or the Field guide button
-- under the game's menu (ours, hung under the menu as the Reload button is: nothing is added to it). Those buttons
-- are bound to the window while it is open (ns.PadKeys); every other button stays the game's, and so does a fight.
-- /cchud guide <a piece of a name> opens it at that item, creature or place.
-- A window of our own: the game has none for this. What it shows is worked out in Guide.lua (items) and
-- GuidePages.lua (the journal's pages).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local W = { page = "journal", index = 1, top = 1, rows = {}, list = {}, tabs = {}, byPrice = false, filter = 1,
            shown = 8 }
ns.GuideWindow = W

W.PAGES = { "journal", "bestiary", "fauna", "herbalism", "fishing", "mining", "places", "skinning", "cloth", "item", "money" }
W.GAP_BEFORE = { bestiary = true, skinning = true }  -- the pages come in three parts: the news, the world, the goods
W.TITLES = { journal = L["Journal"], bestiary = L["Bestiary"], fauna = L["Fauna"], herbalism = L["Flora"],
             fishing = L["Fish"], mining = L["Ore"], places = L["Places"], skinning = L["Hides"], cloth = L["Cloth"],
             item = L["Items"], money = L["Money"] }
W.ICONS = { journal = "Interface\\Icons\\INV_Misc_Book_09", bestiary = "Interface\\Icons\\Ability_DualWield",
            fauna = "Interface\\Icons\\Ability_Hunter_Pet_Wolf", herbalism = "Interface\\Icons\\INV_Misc_Flower_02",
            fishing = "Interface\\Icons\\INV_Misc_Fish_02", mining = "Interface\\Icons\\INV_Ore_Copper_01",
            places = "Interface\\Icons\\INV_Misc_Map_01", skinning = "Interface\\Icons\\INV_Misc_LeatherScrap_03",
            cloth = "Interface\\Icons\\INV_Fabric_Linen_01", item = "Interface\\Icons\\INV_Misc_Bag_08",
            money = "Interface\\Icons\\INV_Misc_Coin_01" }
W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD1", "PAD3", "PAD4",
           "PAD2", "ESCAPE" }
W.FILTERS = { L["everything"], L["within your skill"], L["taken by you"] }
local ROW, TOP, FOOT = 36, 78, 100             -- a row's height, the room above the rows and below them
local WIDTH, HEIGHT = 860, 480                 -- as a window, at least (tall enough for the longest entry)
W.TABS_X, W.TABS_WIDE, W.TABS_TOP = 16, 128, 66   -- the pages' tabs, down the left edge, from under the rule
W.TAB_TALL, W.TAB_LEAST, W.TAB_GAP = 32, 16, 8 -- a tab's height (less on a short page), and between the parts
W.PART_WIDE, W.PART_TALL = 0.65, 0.7           -- as a window: this much of the screen, each way
W.MOST_WIDE = 1180                             -- filling the screen, the page is no wider than this (a wide screen)
W.MARGIN = 22                                  -- room between the words and the page's edges
W.RULE_Y = 52                                  -- the rule under the title, this far down the page
W.LIKENESS_EVERY, W.LIKENESS_FADE = 6, 0.5     -- a kin's likenesses in turn: seconds each is shown, and to fade

-- The two looks: the HUD's dark page, and a book: the game's own spellbook parchment (where this client has it,
-- else its quest parchment, else a plain parchment colour) with dark ink. On the book every word is ink: the
-- quieter words a lighter brown, never grey, so they read on the paper; the chosen page's tab in red ink.
W.LOOKS = {
    { text = C.text, muted = C.muted, head = { 0.98, 0.82, 0.3 }, hl = { 1, 1, 1, 0.09 },
      tab = C.muted, tabOn = C.text,
      back = { 0.05, 0.05, 0.04, 0.96 }, line = { 0.98, 0.82, 0.3, 0.6 }, spine = { 0, 0, 0, 0.35 },
      red = "|cffff6060", gold = "|cfffad14d", lit = "|cffffffff", dim = "|cff5a6070" },
    { text = { 0.14, 0.09, 0.03 }, muted = { 0.31, 0.22, 0.12 }, head = { 0.47, 0.09, 0.03 },
      hl = { 0.42, 0.25, 0.08, 0.2 }, tab = { 0.22, 0.15, 0.07 }, tabOn = { 0.47, 0.09, 0.03 },
      back = { 0.87, 0.79, 0.62, 1 }, line = { 0.35, 0.22, 0.1, 0.8 }, spine = { 0.3, 0.18, 0.06, 0.28 },
      red = "|cff8c1a10", gold = "|cff8c1a10", lit = "|cff24170a", dim = "|cffa08a66", parchment = true },
}
W.PARCHMENT = { "spellbook-Page-Right-C60", "QuestBG-Parchment", "QuestDetailsBackgrounds", "UI-Frame-Parchment" }
-- The spellbook's page has a near-black band across its top, where the spellbook puts its tabs (about a tenth of
-- the page), and a shadow under it that fades into the paper. The guide's title sits there, so that part of the
-- art is left off: the page starts below it, still the game's own paper (measured from a screenshot of the guide:
-- the band ends at 9% of the art's height, the shadow is faint by 14%)
W.ART_TOP = { ["spellbook-Page-Right-C60"] = 0.14 }
W.DIVIDER = "spellbook-divider"                -- the spellbook's rule, under the title
W.ink = W.LOOKS[2]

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
    key = "guideLook", kind = "number", default = 2, min = 1, max = 2, command = "guidelook", section = "Fishing",
    choices = { "Dark", "Book" },
    label = "Field guide look",
    tip = "a book: the game's own spellbook parchment with dark ink, as its journal and spellbook are; or the HUD's dark page",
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

local function AtlasInfo(name)
    if not (C_Texture and C_Texture.GetAtlasInfo) then return nil end
    local ok, info = pcall(C_Texture.GetAtlasInfo, name)
    return ok and type(info) == "table" and info or nil
end
local function HasAtlas(name) return AtlasInfo(name) ~= nil end

-- An atlas on a texture, with this much of its top left off (its part of the art's file, from lower down)
local function SetArt(tex, name, cut)
    tex:SetAtlas(name)
    local info = AtlasInfo(name)
    local l, r, t, b = info and info.leftTexCoord, info and info.rightTexCoord, info and info.topTexCoord,
                       info and info.bottomTexCoord
    if cut and cut > 0 and tonumber(l) and tonumber(r) and tonumber(t) and tonumber(b) and tex.SetTexCoord then
        tex:SetTexCoord(l, r, t + (b - t) * cut, b)
        return cut
    end
    return 0
end

-- Whether a texture of ours shows what was asked of it: the atlas it has, and whether its file has loaded
local function Loaded(tex, name)
    if not tex then return "missing" end
    local okA, atlas = pcall(function() return tex.GetAtlas and tex:GetAtlas() end)
    local took = okA and atlas == name
    local okL, loaded = pcall(function() if tex.IsObjectLoaded then return tex:IsObjectLoaded() end end)
    local file = okL and loaded == true and "file loaded" or (okL and loaded == false and "file NOT loaded"
                 or "file ?")
    return (took and "set" or ("NOT set (has " .. tostring(okA and atlas or "?") .. ")")) .. ", " .. file
        .. ", " .. (tex.IsShown and (tex:IsShown() and "shown" or "hidden") or "?")
end

-- The journal's page shown now (GuidePages.lua), or nil on an item page
local function Source(page)
    local S = ns.GuidePages
    return S and S[page or W.page] or nil
end
W.Source = Source

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Tab(page)
    local t = CreateFrame("Button", nil, frame.page)
    t.page = page
    t.sel = t:CreateTexture(nil, "BACKGROUND")
    t.sel:SetAllPoints(t)
    t.bar = t:CreateTexture(nil, "ARTWORK")                        -- the chosen page's mark, along its edge
    t.bar:SetPoint("TOPLEFT", t, "TOPLEFT", 0, 0)
    t.bar:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 0)
    t.bar:SetWidth(3)
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetSize(18, 18)
    t.icon:SetPoint("LEFT", t, "LEFT", 9, 0)
    t.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    t.icon:SetTexture(W.ICONS[page])
    t.name = ns.FontString(t, 10, "LEFT")
    t.name:SetPoint("LEFT", t.icon, "RIGHT", 7, 0)
    t.name:SetText(W.TITLES[page])
    t:SetScript("OnClick", ns.Protect(function(self) W:Page(self.page) end))
    return t
end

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
    frame.art:SetAllPoints(frame)                                  -- (the title on it too: W.ART_TOP)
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
    -- the book's spine between the list and the entry, and the edge of the tabs (W:Layout places them)
    frame.spine = page:CreateTexture(nil, "BORDER")
    frame.spine:SetWidth(10)
    frame.edge = page:CreateTexture(nil, "ARTWORK")
    frame.edge:SetWidth(1)
    frame.rule = page:CreateTexture(nil, "ARTWORK")                -- under the title
    frame.rule:SetHeight(2)
    frame.title = ns.FontString(page, 15, "LEFT")
    frame.title:SetPoint("TOPLEFT", page, "TOPLEFT", W.MARGIN, -14)
    frame.title:SetText(L["Field guide"])
    frame.summary = ns.FontString(page, 9, "LEFT")
    frame.summary:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -5)
    frame.summary:SetTextColor(unpack(C.muted))
    for _, p in ipairs(W.PAGES) do W.tabs[p] = Tab(p) end

    -- On parchment the words are plain ink: no outline, no shadow (and the HUD's outline again on the dark look)
    function W.Plain(fs)
        local file, size = fs:GetFont()
        if not file then return end
        fs.plainInk = W.ink.parchment and true or nil              -- (kept so when the HUD sets its text size)
        if W.ink.parchment then
            fs:SetFont(file, size, "")
            fs:SetShadowOffset(0, 0)
        else
            fs:SetFont(file, size, "OUTLINE")
            fs:SetShadowOffset(1, -1)
        end
    end
    frame.letters = ns.FontString(page, 10, "LEFT")                -- the letters of this page's names
    function W.Row(i)
        if W.rows[i] then return W.rows[i] end
        local r = CreateFrame("Button", nil, page)
        r:SetSize(300, ROW - 2)                                   -- (its width and place are the layout's: W:Layout)
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints(r)
        r.hl:SetColorTexture(unpack(W.ink.hl))
        r.hl:Hide()
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(28, 28)
        r.icon:SetPoint("LEFT", r, "LEFT", 8, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = ns.FontString(r, 10, "LEFT")
        r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 10, -1)
        r.sub = ns.FontString(r, 8, "LEFT")
        r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 10, 1)
        r.sub:SetTextColor(unpack(W.ink.muted))
        for _, fs in ipairs({ r.name, r.sub }) do
            if fs.SetWordWrap then fs:SetWordWrap(false) end
        end
        W.Plain(r.name)
        W.Plain(r.sub)
        r:SetScript("OnEnter", ns.Protect(function(self) if self.at then W:Choose(self.at) end end))
        r:SetScript("OnClick", ns.Protect(function(self) if self.at then W:Choose(self.at) end end))
        W.rows[i] = r
        return r
    end
    frame.count = ns.FontString(page, 9, "LEFT")
    frame.count:SetTextColor(unpack(C.muted))

    -- the chosen one, beside the list: its facts, then where, then a few lines about it; a creature's likeness
    frame.bigIcon = page:CreateTexture(nil, "ARTWORK")
    frame.bigIcon:SetSize(48, 48)
    frame.bigIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local okModel, model = pcall(CreateFrame, "PlayerModel", nil, page)
    frame.model = okModel and model or nil
    if frame.model then frame.model:Hide() end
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
    if frame.empty.SetWordWrap then frame.empty:SetWordWrap(true) end
    frame.empty:SetTextColor(unpack(C.muted))
    frame.hint = ns.FontString(page, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", W.MARGIN, 16)
    frame.hint:SetTextColor(unpack(C.muted))

    -- reading a creature's story (A on its entry): a part to a page, where the list and the entry were
    frame.readTitle = ns.FontString(page, 13, "LEFT")
    frame.read = ns.FontString(page, 11, "LEFT")
    frame.read:SetPoint("TOPLEFT", frame.readTitle, "BOTTOMLEFT", 0, -12)
    frame.readFoot = ns.FontString(page, 9, "LEFT")
    frame.readFoot:SetPoint("TOPLEFT", frame.read, "BOTTOMLEFT", 0, -14)
    for _, fs in ipairs({ frame.read, frame.readFoot }) do
        if fs.SetWordWrap then fs:SetWordWrap(true) end
        if fs.SetJustifyV then fs:SetJustifyV("TOP") end
        if fs.SetSpacing then fs:SetSpacing(4) end
    end
    frame.readClick = CreateFrame("Button", nil, page)             -- (with the mouse: a click turns the page)
    frame.readClick:SetAllPoints(frame.read)
    if frame.readClick.RegisterForClicks then frame.readClick:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    frame.readClick:SetScript("OnClick", ns.Protect(function(_, mouse) W:TurnStory(mouse == "RightButton" and -1 or 1) end))
    for _, x in ipairs({ frame.readTitle, frame.read, frame.readFoot, frame.readClick }) do x:Hide() end
    frame:SetScript("OnUpdate", ns.Protect(function(_, elapsed) W:Turnover(elapsed) end))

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
    local ink = W.LOOKS[tonumber(db.guideLook) or 2] or W.LOOKS[2]
    W.ink = ink
    if ns.Guide and ns.Guide.Ink then ns.Guide.Ink(ink.parchment) end
    if not frame then return end
    frame.back:SetColorTexture(unpack(ink.back))
    local art
    if ink.parchment and frame.art.SetAtlas then
        for _, name in ipairs(W.PARCHMENT) do
            if HasAtlas(name) then art = name; break end
        end
    end
    W.artCut = 0
    if art then
        W.artCut = SetArt(frame.art, art, W.ART_TOP[art])
        frame.art:Show()
    else
        frame.art:Hide()
    end
    W.art = ink.parchment and (art or "plain") or nil
    for _, t in ipairs(frame.lines) do t:SetColorTexture(unpack(ink.line)) end
    frame.spine:SetColorTexture(unpack(ink.spine))
    frame.edge:SetColorTexture(unpack(ink.line))
    if ink.parchment and frame.rule.SetAtlas and HasAtlas(W.DIVIDER) then
        frame.rule:SetAtlas(W.DIVIDER)
        W.ruleArt = W.DIVIDER
    else
        frame.rule:SetColorTexture(ink.line[1], ink.line[2], ink.line[3], 0.5)
        W.ruleArt = nil
    end
    for _, fs in ipairs({ frame.title, frame.name, frame.facts, frame.where, frame.readTitle, frame.read }) do
        fs:SetTextColor(unpack(ink.text))
    end
    for _, fs in ipairs({ frame.summary, frame.count, frame.lore, frame.empty, frame.hint, frame.readFoot }) do
        fs:SetTextColor(unpack(ink.muted))
    end
    frame.whereHead:SetTextColor(unpack(ink.head))
    for _, fs in ipairs({ frame.title, frame.name, frame.facts, frame.where, frame.summary, frame.count, frame.lore,
                          frame.empty, frame.hint, frame.whereHead, frame.letters, frame.readTitle, frame.read,
                          frame.readFoot }) do W.Plain(fs) end
    for _, tab in pairs(W.tabs) do
        W.Plain(tab.name)
        tab.sel:SetColorTexture(unpack(ink.hl))
        tab.bar:SetColorTexture(unpack(ink.tabOn))
    end
    for _, r in ipairs(W.rows) do
        r.hl:SetColorTexture(unpack(ink.hl))
        r.sub:SetTextColor(unpack(ink.muted))
        W.Plain(r.name)
        W.Plain(r.sub)
    end
end

-- For the debug report: what is drawn at the top of the page, and whether each one took ("art <atlas>: set, file
-- loaded, shown, top 14% left off; rule spellbook-divider: set, file loaded, shown"), so a page that looks wrong
-- there says why after one reload
function W.TopReport()
    if not frame then return "not opened since reload" end
    local parts = {}
    if not W.ink.parchment then
        parts[1] = "dark page, colour only"
    elseif W.art and W.art ~= "plain" then
        parts[1] = ("art %s: %s, top %d%% left off"):format(W.art, Loaded(frame.art, W.art),
            math.floor((W.artCut or 0) * 100 + 0.5))
    else
        parts[1] = "no parchment art on this client, plain colour"
    end
    parts[2] = W.ruleArt and ("rule %s: %s"):format(W.ruleArt, Loaded(frame.rule, W.ruleArt)) or "rule: colour"
    return table.concat(parts, "; ")
end

-- The frame's size and the page's: a window over most of the screen, or the whole screen with everything on
-- the page drawn larger, at the size set. The tabs down the left, then the list (as many rows as the page is tall
-- for), the spine, and the chosen one's entry.
-- How tall a text is drawn (at least its size at the text size set, where the game cannot say)
local function Tall(fs, least)
    local ok, v = pcall(fs.GetStringHeight, fs)
    v = ok and ns.Plain(v)
    return math.max(type(v) == "number" and v or 0, least)
end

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
    self.full, self.wide, self.tall, self.zoom = full, pw, ph, zoom
    -- the title and the line under it: as tall as the words are drawn (a larger text size takes more room), and
    -- everything under the rule moved down by as much
    local ts = (ns.db and tonumber(ns.db.textScale)) or 1
    local ruleY = math.max(W.RULE_Y, math.ceil(14 + Tall(frame.title, 15 * ts) + 5 + Tall(frame.summary, 9 * ts) + 10))
    local top, tabsTop = TOP + ruleY - W.RULE_Y, W.TABS_TOP + ruleY - W.RULE_Y
    self.ruleY = ruleY
    -- the tabs: as tall as there is room for
    local gaps = 0
    for _, p in ipairs(W.PAGES) do if W.GAP_BEFORE[p] then gaps = gaps + 1 end end
    local tall = math.floor((ph - tabsTop - 40 - gaps * W.TAB_GAP) / #W.PAGES)   -- (clear of the hints at the foot)
    tall = ns.Clamp(tall, W.TAB_LEAST, W.TAB_TALL)
    self.tabTall = tall
    local y = tabsTop
    for _, p in ipairs(W.PAGES) do
        if W.GAP_BEFORE[p] then y = y + W.TAB_GAP end
        local t = W.tabs[p]
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", page, "TOPLEFT", W.TABS_X, -y)
        t:SetSize(W.TABS_WIDE, tall - 2)
        y = y + tall
    end
    local left = W.TABS_X + W.TABS_WIDE + 12                       -- where the list begins
    frame.edge:ClearAllPoints()
    frame.edge:SetPoint("TOPLEFT", page, "TOPLEFT", left - 6, -tabsTop)
    frame.edge:SetHeight(math.max(1, y - tabsTop))
    self.tabsEnd = y
    local list = ns.Clamp(math.floor((pw - left) * 0.42), 260, 400)
    self.left, self.listWide = left, list
    self.shown = math.max(3, math.floor((ph - top - FOOT) / ROW))
    for i = 1, self.shown do
        local r = W.Row(i)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", page, "TOPLEFT", left, -top - (i - 1) * ROW)
        r:SetWidth(list)
        r.name:SetWidth(list - 52)                                 -- (one line each, cut short: never into the entry)
        r.sub:SetWidth(list - 52)
    end
    for i = self.shown + 1, #self.rows do self.rows[i]:Hide() end
    frame.letters:ClearAllPoints()
    frame.letters:SetPoint("TOPLEFT", page, "TOPLEFT", left + 8, -ruleY - 7)
    frame.count:ClearAllPoints()
    frame.count:SetPoint("TOPLEFT", page, "TOPLEFT", left + 6, -top - self.shown * ROW - 2)
    local x = left + list + 28
    local wide = pw - x - W.MARGIN
    self.x, self.detailWide = x, wide
    frame.spine:ClearAllPoints()
    frame.spine:SetPoint("TOPLEFT", page, "TOPLEFT", x - 19, -top + 8)
    frame.spine:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", x - 19, FOOT - 70)
    frame.rule:ClearAllPoints()
    frame.rule:SetPoint("TOPLEFT", page, "TOPLEFT", W.MARGIN - 6, -ruleY)
    frame.rule:SetPoint("TOPRIGHT", page, "TOPRIGHT", -(W.MARGIN - 6), -ruleY)
    frame.bigIcon:ClearAllPoints()
    frame.bigIcon:SetPoint("TOPLEFT", page, "TOPLEFT", x, -top)
    frame.name:SetWidth(wide - 58)
    self.modelSize = ns.Clamp(math.floor(wide * 0.36), 90, 170)
    if frame.model then
        frame.model:ClearAllPoints()
        frame.model:SetPoint("TOPRIGHT", page, "TOPRIGHT", -W.MARGIN, -top - 56)
        frame.model:SetSize(self.modelSize, self.modelSize)
    end
    frame.empty:ClearAllPoints()
    frame.empty:SetPoint("CENTER", page, "TOPLEFT", left + (pw - left) / 2, -ph / 2)
    frame.readTitle:ClearAllPoints()
    frame.readTitle:SetPoint("TOPLEFT", page, "TOPLEFT", left + 6, -top)
    local readWide = math.max(200, pw - left - 6 - W.MARGIN - (self.modelSize + 24))
    for _, fs in ipairs({ frame.readTitle, frame.read, frame.readFoot }) do fs:SetWidth(readWide) end
    frame.summary:SetWidth(pw - 2 * W.MARGIN)
    frame.empty:SetWidth(pw - left - 60)
    self:Refresh()
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
-- The chosen row beside the list: icon, name, its facts, where it is found, and a few lines about it
local function Detail(item)
    local S = Source()
    if S then
        local d = S.Detail(item)
        if not d then return nil end
        return d.facts or "", d.where, d.lore, d.head, d.icon, d.name, d.npc, d.cycle
    end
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
    return table.concat(facts, "\n"), where and table.concat(where, "\n") or nil, lore, where and L["Where"] or nil,
        Icon(item.id), item.name
end

local function RowWords(item)
    if Source() then return item.sub or "" end
    local G = ns.Guide
    if W.page == "money" then return G.PickWords(item) end
    local text = item.price and G.Coin(item.price) or L["no price yet"]
    if item.need then
        local need = ("%s %d"):format(G.KindName(W.page), item.need)
        text = text .. "     " .. (item.out and (W.ink.red .. need .. "|r") or need)
    end
    return text
end

-- A creature's likeness beside its entry, once you have defeated one (the game draws it from its number). A kin's
-- entry shows each of its kin you came across in turn (cycle: their numbers): W:Turnover changes it, gently
local function Likeness(npc, cycle)
    local m = frame.model
    if type(cycle) == "table" and #cycle > 1 then
        local id = table.concat(cycle, ",")
        if not (W.cycle and W.cycle.id == id) then W.cycle = { id = id, list = cycle, at = 1, wait = 0 } end
        npc = cycle[W.cycle.at]
    else
        W.cycle = nil
        if m and m.SetAlpha then m:SetAlpha(1) end
    end
    if not (m and npc and m.SetCreature) then
        if m then m:Hide() end
        return false
    end
    if m.shownFor ~= npc then
        if m.ClearModel then pcall(m.ClearModel, m) end
        local ok = pcall(m.SetCreature, m, npc)
        if not ok then m:Hide(); return false end
        if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0) end
        if m.SetFacing then pcall(m.SetFacing, m, -0.45) end
        m.shownFor = npc
    end
    m:Show()
    return true
end

-- The next of a kin's likenesses, every few seconds: fading out, the next one drawn, fading in. Never in a fight
-- (the game has better things to draw then), and only while the book is open
function W:Turnover(elapsed)
    local c, m = self.cycle, frame and frame.model
    if not (c and m and frame:IsShown() and m.SetAlpha) then return end
    if (InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and ns.Yes(UnitAffectingCombat("player"))) then
        c.wait = 0
        m:SetAlpha(1)
        return
    end
    c.wait = c.wait + (tonumber(elapsed) or 0)
    local every, fade = W.LIKENESS_EVERY, W.LIKENESS_FADE
    if c.wait < fade then
        m:SetAlpha(c.fresh and math.min(1, c.wait / fade) or 1)
    elseif c.wait < every then
        m:SetAlpha(1)
    elseif c.wait < every + fade then
        m:SetAlpha(math.max(0, 1 - (c.wait - every) / fade))
    else
        c.at = c.at % #c.list + 1
        c.wait, c.fresh = 0, true
        m:SetAlpha(0)
        if m.ClearModel then pcall(m.ClearModel, m) end
        local ok = pcall(m.SetCreature, m, c.list[c.at])
        if ok then
            if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0) end
            if m.SetFacing then pcall(m.SetFacing, m, -0.45) end
            m.shownFor = c.list[c.at]
        end
    end
end

-- Reading a story: its title, its pages (a part each), a word under the last, its likenesses, and how many parts it
-- has in all (those not learned yet too)
function W:Read(title, pages, foot, npcs, total)
    if not (frame and type(pages) == "table" and #pages > 0) then return end
    self.reading = { title = title, pages = pages, foot = foot, npcs = npcs, at = #pages, total = total or #pages }   -- (the newest part first)
    self:Refresh()
end

function W:TurnStory(by)
    local r = self.reading
    if not r then return end
    local at = r.at + by
    if at < 1 or at > #r.pages then
        self.reading = nil                                         -- (past either end: back to the entry)
    else
        r.at = at
    end
    self:Refresh()
end

local function Reading(show)
    for _, x in ipairs({ frame.readTitle, frame.read, frame.readFoot, frame.readClick }) do
        if show then x:Show() else x:Hide() end
    end
end

function W:DrawReading()
    local r = self.reading
    for _, row in ipairs(self.rows) do row:Hide() end
    frame.bigIcon:Hide()
    for _, fs in ipairs({ frame.name, frame.facts, frame.whereHead, frame.where, frame.lore, frame.letters, frame.count }) do
        fs:SetText("")
    end
    frame.empty:Hide()
    Likeness(r.npcs and r.npcs[1], r.npcs)
    frame.readTitle:SetText(r.title or "")
    frame.read:SetText(W.ink.dim .. L["Part %d of %d of their story"]:format(r.at, r.total) .. "|r\n\n" .. r.pages[r.at])
    frame.readFoot:SetText(r.at == #r.pages and r.foot or "")
    Reading(true)
    frame.hint:SetText(("%s %s    %s %s"):format(KeyName("PADDUP"), L["Page"], KeyName("PAD2"), L["Back"]))
end

-- Does this page's list go by name (the letters along the top mean something)?
local function ByName(page)
    local S = Source(page)
    if S then return S.orders ~= nil and not W.byPrice end
    return page ~= "money" and not W.byPrice
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    if self.reading then return self:DrawReading() end
    Reading(false)
    local G = ns.Guide
    local S = Source()
    local unpriced
    if S then
        self.list = S.List(self.byPrice, self.filter)
        frame.summary:SetText(S.Summary(self.list, self.filter, S) or "")
    elseif self.page == "money" then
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
        local t = W.tabs[page]
        local on = page == self.page
        t.name:SetTextColor(unpack(on and W.ink.tabOn or W.ink.tab))
        if on then t.sel:Show(); t.bar:Show() else t.sel:Hide(); t.bar:Hide() end
        if t.icon.SetDesaturated then t.icon:SetDesaturated(false) end   -- (grey icons wash out on the paper)
        t.icon:SetAlpha(on and 1 or 0.8)
    end
    for i = 1, ROWS do
        local r = self.rows[i]
        local at = self.top + i - 1
        local item = self.list[at]
        if item then
            r.at = at
            r.icon:SetTexture(S and item.icon or Icon(item.id))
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
    local facts, where, lore, head, icon, name, npc, cycle
    if chosen then facts, where, lore, head, icon, name, npc, cycle = Detail(chosen) end
    if facts then
        frame.bigIcon:SetTexture(icon)
        frame.bigIcon:Show()
        frame.name:SetText(name or chosen.name)
        local drawn = Likeness(npc, cycle)
        local wide = self.detailWide - (drawn and (self.modelSize + 12) or 0)
        for _, fs in ipairs({ frame.facts, frame.where, frame.lore }) do fs:SetWidth(math.max(120, wide)) end
        frame.facts:SetText(facts)
        frame.whereHead:SetText(head or "")
        frame.where:SetText(where or "")
        frame.lore:SetText(lore or "")
        frame.empty:Hide()
    else
        frame.bigIcon:Hide()
        Likeness(nil)
        for _, fs in ipairs({ frame.name, frame.facts, frame.whereHead, frame.where, frame.lore }) do fs:SetText("") end
        local empty = L["Nothing to show here yet."]
        if self.page == "money" then empty = G.MoneyWords(unpriced)
        elseif S and S.empty and self.filter == 1 then empty = S.empty end
        frame.empty:SetText(empty)
        frame.empty:Show()
    end
    -- the letters this page's names begin with, the chosen one's in gold (by name only: by price they mean nothing)
    local strip = ""
    if ByName(self.page) and n > 0 then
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
    frame.hint:SetText(self:Hint())
end

-- The buttons and what they do here, along the foot
function W:Hint()
    local S = Source()
    local hint = ("%s %s    %s %s"):format(KeyName("PADDUP"), L["Choose"], KeyName("PADRSHOULDER"), L["Page"])
    if S then
        if S.orders then
            hint = hint .. ("    %s %s    %s %s"):format(KeyName("PADDRIGHT"), self.byPrice and L["Further"] or L["Letter"],
                KeyName("PAD4"), self.byPrice and S.orders[1] or S.orders[2])
        end
        if S.filters then
            hint = hint .. ("    %s %s"):format(KeyName("PAD3"), L["Show: %s"]:format(S.filters[W.NextFilter(self.page, self.filter)]))
        end
        if S.Activate and self.list[self.index] then hint = hint .. ("    %s %s"):format(KeyName("PAD1"), S.verb) end
        return hint .. ("    %s %s"):format(KeyName("PAD2"), L["Close"])
    end
    if self.page ~= "money" then
        hint = hint .. ("    %s %s    %s %s    %s %s"):format(KeyName("PADDRIGHT"),
            self.byPrice and L["Further"] or L["Letter"], KeyName("PAD4"), self.byPrice and L["By name"] or L["By price"],
            KeyName("PAD3"), L["Show: %s"]:format(W.FILTERS[W.NextFilter(self.page, self.filter)]))
    end
    return hint .. ("    %s %s    %s %s"):format(KeyName("PAD1"), L["Farm list"], KeyName("PAD2"), L["Close"])
end

function W:Choose(at)
    self.index = at
    self:Refresh()
end

-- To a page (and a place on it). Each page opens in its own order, showing everything.
function W:Page(page, index)
    if self.reading then                                           -- (a tab chosen while reading: the reading ends)
        self.reading = nil
        if page == self.page and not index then return self:Refresh() end
    end
    if page == self.page and not index then return end
    if page ~= self.page then self.filter, self.byPrice = 1, false end
    self.page, self.index, self.top = page, index or 1, 1
    self:Refresh()
end

-- To a page at the entry with this key (the Journal's A, and /cchud guide <a name>)
function W:Show(page, key)
    self:Open()
    self.filter, self.byPrice = 1, false
    self:Page(page, 1)
    for i, row in ipairs(self.list) do
        if row.key == key then self:Choose(i); return true end
    end
    return false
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

-- To the next letter of the names (or the one before); in another order, or on the Money page, a screenful on
function W:Leap(by)
    local list, at = self.list, self.index
    if not ByName(self.page) or not list[at] then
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
    local S = Source(page)
    if S then return S.filters and (filter % #S.filters + 1) or 1 end
    local to = filter % #W.FILTERS + 1
    if to == 2 and not ns.Guide.Gathered(page) then to = 3 end
    return to
end

function W:Pad(button)
    if not (frame and frame:IsShown()) then return false end
    if self.reading then                                           -- (reading a story: the d-pad turns its pages)
        if button == "PADDUP" or button == "PADDLEFT" or button == "PADLSHOULDER" then self:TurnStory(-1)
        elseif button == "PADDDOWN" or button == "PADDRIGHT" or button == "PADRSHOULDER" then self:TurnStory(1)
        elseif button == "PAD2" or button == "ESCAPE" or button == "PAD1" then
            self.reading = nil
            self:Refresh()
        end
        return true
    end
    local S = Source()
    if button == "PADDUP" then self:Choose(self.index - 1)
    elseif button == "PADDDOWN" then self:Choose(self.index + 1)
    elseif button == "PADDLEFT" then self:Leap(-1)
    elseif button == "PADDRIGHT" then self:Leap(1)
    elseif button == "PADLSHOULDER" then self:Turn(-1)
    elseif button == "PADRSHOULDER" then self:Turn(1)
    elseif button == "PAD1" then
        if S then
            local chosen = self.list[self.index]
            if S.Activate and chosen then S.Activate(chosen, self) end
        else
            self:Farm()
        end
    elseif button == "PAD3" then
        if (S and S.filters) or (not S and self.page ~= "money") then
            self.filter, self.index, self.top = W.NextFilter(self.page, self.filter), 1, 1
            self:Refresh()
        end
    elseif button == "PAD4" then
        if (S and S.orders) or (not S and self.page ~= "money") then
            self.byPrice, self.index, self.top = not self.byPrice, 1, 1
            self:Refresh()
        end
    elseif button == "PAD2" or button == "ESCAPE" then self:Close()
    else return false end
    return true
end

function W:Close()
    self.reading, self.cycle = nil, nil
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

-- A creature or a place by a piece of its name: its page and key
local function FindInJournal(piece)
    local J = ns.GuideJournal
    if not J then return nil end
    piece = piece:lower()
    local best
    for key, e in pairs(J.Data().beasts) do
        if e.name:lower():find(piece, 1, true) and (not best or e.name < best.name) then
            best = { page = (ns.Bestiary.FAUNA[e.tid or 0] and "fauna" or "bestiary"), key = key, name = e.name }
        end
    end
    if best then return best.page, best.key end
    for key, p in pairs(J.Data().places) do
        if p.name:lower():find(piece, 1, true) and (not best or p.name < best.name) then
            best = { page = "places", key = key, name = p.name }
        end
    end
    if best then return best.page, best.key end
end

function ControllerCamHUD_FieldGuide() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_FIELDGUIDE = L["Field guide"]
ns.RegisterCommand("guide", function(arg)
    if type(arg) == "string" and arg:match("%S") then
        local what = arg:match("^%s*(.-)%s*$")
        local kind, at = ns.Guide.Find(what)
        if kind then
            W:Open()
            W:Page(kind, 1)
            W.byPrice, W.filter = false, 1
            W:Choose(at)
            return
        end
        local page, key = FindInJournal(what)
        if page then
            W:Show(page, key)
            return
        end
        ns.Say(L["The field guide has nothing by that name."])
        return
    end
    W:Toggle()
end, "/cchud guide", "open or close the field guide: the creatures you met, the places you walked, every fish, herb, ore and hide, where each is found and what it pays, and what is worth your time; with a piece of a name, it opens at that item, creature or place")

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

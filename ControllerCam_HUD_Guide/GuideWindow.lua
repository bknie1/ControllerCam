-- ControllerCam HUD: the Field Guide (the window).
-- /cchud guide, or its key binding. The journal of everything you learn by playing, its pages' tabs in a row across
-- the top (the shoulder buttons go left and right along them, as they do along the game's own tabs):
--   Recent (what it recorded and learned lately, newest first: where it always opens), Bestiary and Fauna (the creatures you came across, telling more the more you
--   defeat), Flora, Fish and Ore (every herb, fish and ore, where each is found and what it pays), Places (the
--   zones you walked), then Hides, Cloth, Items and Money (what is worth your time: what to sell of what you hold,
--   what to gather with your skills, what to make with your recipes, each with its reasons), and Games (the
--   games the HUD plays, your scores, and the players whose HUD yours has heard: GuideGames.lua), and Basics (what
--   the HUD adds to the controller, and why: GuideBasics.lua; where the Field Guide opens on the first run).
-- The Fish page is also the fish journal (FishJournal.lua): X goes round every fish, your catches, the waters,
-- the tackle and your guild's board, and A does what the chosen row is for.
-- With the controller: the shoulder buttons go left and right along the pages, the D-pad up and down the list, left and
-- right to the next letter (the letters run along the top), Y orders by name or the other way (price, most
-- defeated, latest visit), X shows everything or a part of it, A puts the chosen thing on your farm list (on the
-- Recent page: opens the entry), B closes. The Recent page never takes RT (nor does any page take LT). With the mouse: point at a row, click a page.
-- It is a book: the game's own spellbook parchment with dark ink (or the HUD's dark page: "Field Guide look"). It
-- fills the screen, or is a window in the middle of it (the option "Field Guide fills the screen"), at the game's
-- own interface scale times the size you set. The way in: /cchud guide, its key binding, Select + Start (only
-- watched: GuideBasics.lua), or the Field Guide button under the game's menu (ours, hung under the menu as the
-- Reload button is: nothing is added to it). The gear at its top right opens the HUD's options. Those buttons
-- are bound to the window while it is open (ns.PadKeys); every other button stays the game's, and so does a fight.
-- /cchud guide <a piece of a name> opens it at that item, creature or place.
-- Its pictures are the module's own (Media, drawn by docs/make_guide_art.py): the dark look's vellum, the panels'
-- grain, the light on the chosen row. It moves: a page turned slides in, the chosen row's light and the chosen
-- tab's mark glide, an entry fades up, a likeness turns slowly, something new arrives with a star. All of it is
-- short, none of it waits for a button, and it is still with Reduce animations on.
-- A window of our own: the game has none for this. What it shows is worked out in Guide.lua (items) and
-- GuidePages.lua (the journal's pages).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local W = { page = "journal", index = 1, top = 1, rows = {}, list = {}, tabs = {}, byPrice = false, filter = 1,
            shown = 8 }
ns.GuideWindow = W

W.PAGES = { "journal", "bestiary", "fauna", "herbalism", "fishing", "mining", "places", "skinning", "cloth", "item", "money",
            "games", "basics" }
-- five parts: the news, the world, the goods, games, and the basics (last, so LB from the Recent page reaches it)
W.GAP_BEFORE = { bestiary = true, skinning = true, games = true, basics = true }
W.TITLES = { journal = L["Recent"], bestiary = L["Bestiary"], fauna = L["Fauna"], herbalism = L["Flora"],
             fishing = L["Fish"], mining = L["Ore"], places = L["Places"], skinning = L["Hides"], cloth = L["Cloth"],
             item = L["Items"], money = L["Money"], games = L["Social"], basics = L["Basics"] }
W.ICONS = { journal = "Interface\\Icons\\INV_Misc_Book_09", bestiary = "Interface\\Icons\\Ability_DualWield",
            fauna = "Interface\\Icons\\Ability_Hunter_Pet_Wolf", herbalism = "Interface\\Icons\\INV_Misc_Flower_02",
            fishing = "Interface\\Icons\\INV_Misc_Fish_02", mining = "Interface\\Icons\\INV_Ore_Copper_01",
            places = "Interface\\Icons\\INV_Misc_Map_01", skinning = "Interface\\Icons\\INV_Misc_LeatherScrap_03",
            cloth = "Interface\\Icons\\INV_Fabric_Linen_01", item = "Interface\\Icons\\INV_Misc_Bag_08",
            money = "Interface\\Icons\\INV_Misc_Coin_01", games = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Stack_01",
            basics = "Interface\\Icons\\INV_Scroll_03" }
W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD1", "PAD3", "PAD4",
           "PAD2", "PADRTRIGGER", "ESCAPE" }
W.FILTERS = { L["everything"], L["within your skill"], L["taken by you"] }
W.INDENT = 22                                  -- how far a row under another is set in (the Social page's tree)
local ROW = 36                                 -- a row's height at the HUD's own text size (W.rowTall: as drawn)
local WIDTH, HEIGHT = 960, 540                 -- as a window, at least (tall enough for the longest entry)
-- One measure for the whole page (W:Layout), so every page keeps the same margins, gaps and bands
W.SP = { edge = 16,                            -- the tabs and the panels, this far in from the page's sides
         gap = 10,                             -- between the two panels
         pad = 12,                             -- inside a panel, round what is in it
         band = 8 }                            -- over and under a line of words that has a band to itself
W.TABS_X, W.TABS_TOP = W.SP.edge, 9            -- the pages' tabs, in a row across the top: this far in, and under the rule
W.TAB_TALL, W.TAB_GAP = 28, 10                 -- a tab's height, and the room between the three parts
W.TAB_PAD, W.TAB_ICON = 6, 18                  -- room each side of a tab's icon and name, and the icon's size
W.TAB_ROW = W.TABS_TOP + W.TAB_TALL            -- the room the row of tabs takes, under the rule
W.PART_WIDE, W.PART_TALL = 0.74, 0.8           -- as a window: this much of the screen, each way
W.MOST_WIDE = 1180                             -- filling the screen, the page is no wider than this (a wide screen)
W.MARGIN = W.SP.edge + 6                       -- room between the words and the page's edges
W.HEAD_TOP = 10                                -- the title, this far down the page
W.RULE_Y = 35                                  -- the rule under the title, this far down at the HUD's own text size
W.LIKENESS_EVERY, W.LIKENESS_FADE = 6, 0.5     -- a kin's likenesses in turn: seconds each is shown, and to fade
W.SNIPPET_LINES = 3                            -- under a creature's portrait: the first lines of its entry
W.GEAR, W.GEAR_ICON = 20, "Interface\\Icons\\INV_Misc_Gear_01"   -- the options gear, top right: its size and icon
W.ICON, W.ROW_ICON, W.ROW_ICON_ON = 44, 28, 32 -- the entry's icon; a row's, and the chosen row's (it comes forward)
W.CORNER = 40                                  -- the gilt bracket in each corner of the window
-- Motion, in seconds. None of it waits for a button, and each has a still form with Reduce animations on
-- (ns.Calm): what slides, grows or turns is at its place at once, and only a fade is left (W:TurnBody, W:Move)
W.T = { page = 0.24, entry = 0.16, cursor = 0.12, tab = 0.2, letter = 0.12, icon = 0.12, pip = 0.06 }
W.SLIDE, W.RISE = 26, 6                        -- how far a page slides in from, and an entry rises
W.SWAY, W.SWAY_EVERY = 0.3, 13                 -- a likeness turns this far each way (radians), there and back in so long
W.FACING = -0.45                               -- and rests turned this far
local MEDIA = "Interface\\AddOns\\ControllerCam_HUD_Guide\\Media\\"
W.ART = {}                                     -- the module's own pictures (docs/make_guide_art.py)
for _, name in ipairs({ "cover", "paper", "grain", "shade", "glow", "tab", "rule", "plinth", "corner", "pip", "ring" }) do
    W.ART[name] = MEDIA .. name
end
-- The game's own sounds, its book's: for each moment the first of these kits the client has (W.Sound)
W.SOUNDS = { open = { "IG_SPELLBOOK_OPEN", 829 }, close = { "IG_SPELLBOOK_CLOSE", 830 },
             page = { "IG_ABILITY_PAGE_TURN", 836 }, tab = { "IG_CHARACTER_INFO_TAB", 841 },
             fresh = { "IG_QUEST_LIST_OPEN", 875 } }

-- The two looks: the HUD's dark page, and a book: the game's own spellbook parchment (where this client has it,
-- else its quest parchment, else the HUD's own paper) round a dark brown panel, as the game's trainer windows
-- are (2026-12-03: dark ink on the paper read too faintly at these sizes). Only the title and the line under it are
-- on the paper, in dark ink with a pale emboss under them (paperText, paperMuted, emboss) and a soft wash of light
-- behind (wash). Everything else is on the panel (inset): cream words, quieter ones a warm tan, names and heads in
-- the game's gold, each word with a black shadow and no outline, as the game writes on its own dark panels. The
-- panel is a deep brown, with a leather grain over it (ours, tinted warm, faint) and a gilt edge. On both looks
-- the list and the entry each sit in a well of their own (panel: darker, a shadow inside its edge, a gilt line
-- round it), the chosen row is lit from its left (glow) and the chosen tab stands on a plate (plate).
W.LOOKS = {
    { text = C.text, muted = C.muted, head = { 0.98, 0.82, 0.3 }, hl = { 1, 1, 1, 0.09 },
      tab = C.muted, tabOn = C.text,
      back = { 0.05, 0.05, 0.04, 0.96 }, line = { 0.98, 0.82, 0.3, 0.6 }, spine = { 0, 0, 0, 0.35 },
      red = "|cffff6060", gold = "|cfffad14d", lit = "|cffffffff", dim = "|cff5a6070", blot = { 78, 84, 98 },
      tag = { 0.8, 0.8, 0.8 }, gilt = { 0.98, 0.82, 0.3, 1 }, glow = { 1, 0.86, 0.5, 0.26 },
      plate = { 0.8, 0.86, 1, 0.42 },
      panel = { back = { 0.015, 0.018, 0.026, 0.6 }, grain = { 0.6, 0.66, 0.82, 0.08 },
                edge = { 0.98, 0.82, 0.3, 0.3 }, inner = { 1, 1, 1, 0.05 } } },
    { text = { 0.96, 0.91, 0.8 }, muted = { 0.8, 0.7, 0.54 }, head = { 1, 0.82, 0.3 },
      hl = { 1, 0.84, 0.5, 0.13 }, tab = { 0.86, 0.78, 0.63 }, tabOn = { 1, 0.82, 0.3 },
      back = { 0.87, 0.79, 0.62, 1 }, line = { 0.35, 0.22, 0.1, 0.8 }, spine = { 0, 0, 0, 0.3 },
      paperText = { 0.16, 0.09, 0.03 }, paperMuted = { 0.24, 0.15, 0.06 },
      emboss = { 1, 0.96, 0.84, 0.3 }, wash = { 1, 0.95, 0.82 }, mark = { 1, 0.82, 0.3, 0.24 },
      inset = { back = { 0.15, 0.095, 0.05, 0.96 }, grain = { 0.62, 0.44, 0.26, 0.3 },
                edge = { 0.62, 0.46, 0.2, 0.9 }, inner = { 0.6, 0.47, 0.3, 0.35 } },
      red = "|cffff7a5c", gold = "|cffffd24d", lit = "|cfff5e8cc", dim = "|cff7d6a50", blot = { 112, 86, 54 },
      tag = { 0.9, 0.84, 0.71 }, gilt = { 1, 0.82, 0.3, 1 }, glow = { 1, 0.8, 0.4, 0.3 },
      plate = { 1, 0.84, 0.5, 0.45 },
      panel = { back = { 0.085, 0.05, 0.025, 0.6 }, grain = { 0.62, 0.44, 0.26, 0.16 },
                edge = { 0.62, 0.46, 0.2, 0.6 }, inner = { 0.6, 0.47, 0.3, 0.22 } },
      parchment = true },
}
W.INSET_IN = 10                                            -- the panel's edge, this far in from the page's sides
W.PARCHMENT = { "spellbook-Page-Right-C60", "QuestBG-Parchment", "QuestDetailsBackgrounds", "UI-Frame-Parchment" }
-- The spellbook's page has a near-black band across its top, where the spellbook puts its tabs (about a tenth of
-- the page), and a shadow under it that fades into the paper. The guide's title sits there, so that part of the
-- art is left off: the page starts below it, still the game's own paper (measured from a screenshot of the guide:
-- the band ends at 9% of the art's height, the shadow is faint by 14%)
W.ART_TOP = { ["spellbook-Page-Right-C60"] = 0.14 }
W.DIVIDER = "spellbook-divider"                -- the spellbook's rule, under the title
W.ink = W.LOOKS[1]

ns.RegisterSetting({
    key = "guideFills", kind = "boolean", default = false, command = "guidefull", section = "Fishing",
    label = "Field Guide fills the screen",
    tip = "the Field Guide opens over the whole screen, drawn larger; off, it is a window over about two thirds of the screen",
})
ns.RegisterSetting({
    key = "guideFullText", kind = "number", default = 1.6, min = 1, max = 2.4, percent = true,
    command = "guidetext", section = "Fishing", label = "Field Guide text, filling the screen",
    tip = "how much larger the Field Guide's text, rows and icons are drawn when it fills the screen, in percent of their size as a window",
})
ns.RegisterSetting({
    key = "guideLook", kind = "number", default = 1, min = 1, max = 2, command = "guidelook", section = "Fishing",
    choices = { "Dark", "Book" },
    label = "Field Guide look",
    tip = "a book: the game's spellbook parchment round a dark brown panel, as its trainer windows are; or the HUD's dark page",
})
-- The dark page is the look to begin with again (2026-12-03: on the parchment the ink read too faintly; the book
-- waits for its polish). A book chosen before is turned to the dark page once; choose the book again and it stays.
ns.RegisterSaved("guideDarkOnce", function(old) return old and true or false end)
function W.DarkOnce()
    local db = ns.db
    if db and not db.guideDarkOnce then db.guideLook, db.guideDarkOnce = 1, true end
end
W.DarkOnce()
ns.RegisterSetting({
    key = "guideScale", kind = "number", default = 1, min = 0.8, max = 2, percent = true,
    command = "guidesize", section = "Fishing", label = "Field Guide size",
    tip = "how large the Field Guide is drawn, in percent of the game's interface scale (100 is the size of the game's windows)",
})
ns.RegisterSetting({
    key = "guideSound", kind = "boolean", default = true, command = "guidesound", section = "Fishing",
    label = "Field Guide sounds",
    tip = "the game's book sounds as the Field Guide opens, closes and turns a page, and a chime when there is something new in it",
})
ns.RegisterSaved("guideTold", function(old) return old and true or false end)
-- when the Field Guide was last closed: what it learned since is marked as new the next time it opens
ns.RegisterSaved("guideSeenAt", function(old) return tonumber(old) end)
-- a creature's entry as words only (true), or its portrait with the first lines under it (RT turns it)
ns.RegisterSaved("guideDetails", function(old) return old and true or false end)

local frame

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

-- The journal's page shown now (GuidePages.lua), or nil on an item page. The Fish page is the fish journal's while
-- the fishing module is there (FishJournal.lua: your catches, waters, tackle and your guild's board)
local function Source(page)
    page = page or W.page
    if page == "fishing" and ns.FishJournal and ns.FishJournal.Source then return ns.FishJournal.Source end
    local S = ns.GuidePages
    return S and S[page] or nil
end
W.Source = Source

-- With a fishing pole in your hands X and B are fishing's: while the guide is open they are the guide's, and
-- fishing's again the moment it closes (Fishing.lua: F.WindowOpen)
local function Fishing()
    local F = ns.Fishing
    if F and F.active and F.Bind then F:Bind() end
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
-- A picture cut in three along its width: its ends as drawn, its middle stretched (cap: an end's width on the
-- screen; cut: the share of the picture an end takes). Shown, hidden and tinted as one.
local function Three(host, layer, file, cap, cut)
    local g = { parts = {} }
    for i = 1, 3 do
        local t = host:CreateTexture(nil, layer)
        t:SetTexture(file)
        g.parts[i] = t
    end
    local l, m, r = g.parts[1], g.parts[2], g.parts[3]
    l:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
    l:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
    l:SetWidth(cap)
    l:SetTexCoord(0, cut, 0, 1)
    r:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, 0)
    r:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
    r:SetWidth(cap)
    r:SetTexCoord(1 - cut, 1, 0, 1)
    m:SetPoint("TOPLEFT", l, "TOPRIGHT", 0, 0)
    m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT", 0, 0)
    m:SetTexCoord(cut, 1 - cut, 0, 1)
    function g:Show() self.shown = true; for _, t in ipairs(self.parts) do t:Show() end end
    function g:Hide() self.shown = false; for _, t in ipairs(self.parts) do t:Hide() end end
    function g:Tint(red, green, blue, a) for _, t in ipairs(self.parts) do t:SetVertexColor(red, green, blue, a or 1) end end
    return g
end

-- A picture cut in nine and laid round a frame: its corners as drawn, its sides stretched (corner: a corner's
-- size on the screen; cut: the share of the picture a corner takes; hollow: its middle left out)
local function Nine(host, layer, sub, file, corner, cut, hollow)
    local g = { parts = {} }
    local u = { { 0, cut }, { cut, 1 - cut }, { 1 - cut, 1 } }
    local t = {}
    for row = 1, 3 do
        t[row] = {}
        for col = 1, 3 do
            if not (hollow and row == 2 and col == 2) then
                local x = host:CreateTexture(nil, layer, nil, sub)
                x:SetTexture(file)
                x:SetTexCoord(u[col][1], u[col][2], u[row][1], u[row][2])
                t[row][col] = x
                g.parts[#g.parts + 1] = x
            end
        end
    end
    for _, c in ipairs({ { 1, 1, "TOPLEFT" }, { 1, 3, "TOPRIGHT" }, { 3, 1, "BOTTOMLEFT" }, { 3, 3, "BOTTOMRIGHT" } }) do
        local x = t[c[1]][c[2]]
        x:SetSize(corner, corner)
        x:SetPoint(c[3], host, c[3], 0, 0)
    end
    t[1][2]:SetPoint("TOPLEFT", t[1][1], "TOPRIGHT", 0, 0)
    t[1][2]:SetPoint("BOTTOMRIGHT", t[1][3], "BOTTOMLEFT", 0, 0)
    t[3][2]:SetPoint("TOPLEFT", t[3][1], "TOPRIGHT", 0, 0)
    t[3][2]:SetPoint("BOTTOMRIGHT", t[3][3], "BOTTOMLEFT", 0, 0)
    t[2][1]:SetPoint("TOPLEFT", t[1][1], "BOTTOMLEFT", 0, 0)
    t[2][1]:SetPoint("BOTTOMRIGHT", t[3][1], "TOPRIGHT", 0, 0)
    t[2][3]:SetPoint("TOPLEFT", t[1][3], "BOTTOMLEFT", 0, 0)
    t[2][3]:SetPoint("BOTTOMRIGHT", t[3][3], "TOPRIGHT", 0, 0)
    if t[2][2] then
        t[2][2]:SetPoint("TOPLEFT", t[1][1], "BOTTOMRIGHT", 0, 0)
        t[2][2]:SetPoint("BOTTOMRIGHT", t[3][3], "TOPLEFT", 0, 0)
    end
    function g:Tint(red, green, blue, a) for _, x in ipairs(self.parts) do x:SetVertexColor(red, green, blue, a or 1) end end
    return g
end

-- One of our pictures over a texture, side by side as often as it takes (a grain)
local function Tile(tex, file)
    tex:SetTexture(file, "REPEAT", "REPEAT")
    if tex.SetHorizTile then tex:SetHorizTile(true) end
    if tex.SetVertTile then tex:SetVertTile(true) end
end

-- A panel: a well in the page, for the list or for an entry. Its colour, our leather grain over it (tiled and
-- tinted), a shadow inside its edge, a gilt line round it and a fainter one a step inside (W:Ink colours them,
-- W:Panels places them)
local function Panel(parent, level)
    local p = CreateFrame("Frame", nil, parent)
    if p.SetFrameLevel then p:SetFrameLevel(level) end
    p.back = p:CreateTexture(nil, "BACKGROUND", nil, -6)
    p.back:SetAllPoints(p)
    p.grain = p:CreateTexture(nil, "BACKGROUND", nil, -5)
    p.grain:SetAllPoints(p)
    Tile(p.grain, W.ART.grain)
    p.shade = Nine(p, "BACKGROUND", -4, W.ART.shade, 14, 0.3, true)
    p.edges = {}
    for i = 0, 1 do                                                -- (0: the gilt edge, 1: the faint one inside)
        local e = {}
        for n = 1, 4 do e[n] = p:CreateTexture(nil, "BORDER") end
        local top, bottom, left, right = e[1], e[2], e[3], e[4]
        top:SetPoint("TOPLEFT", p, "TOPLEFT", i, -i)
        top:SetPoint("TOPRIGHT", p, "TOPRIGHT", -i, -i)
        top:SetHeight(1)
        bottom:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", i, i)
        bottom:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -i, i)
        bottom:SetHeight(1)
        left:SetPoint("TOPLEFT", p, "TOPLEFT", i, -i)
        left:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", i, i)
        left:SetWidth(1)
        right:SetPoint("TOPRIGHT", p, "TOPRIGHT", -i, -i)
        right:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -i, i)
        right:SetWidth(1)
        for n = 1, 4 do p.edges[#p.edges + 1] = e[n] end
    end
    function p:Ink(look)
        self.back:SetColorTexture(unpack(look.back))
        self.grain:SetVertexColor(unpack(look.grain))
        for n, t in ipairs(self.edges) do t:SetColorTexture(unpack(n <= 4 and look.edge or look.inner)) end
    end
    return p
end

local function Tab(page)
    local t = CreateFrame("Button", nil, frame.page)
    t.page = page
    t.sel = Three(t, "BACKGROUND", W.ART.tab, 10, 0.3)              -- the chosen page's plate (its mark glides: frame.tabMark)
    t.sel:Hide()
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetSize(W.TAB_ICON, W.TAB_ICON)
    t.icon:SetPoint("LEFT", t, "LEFT", W.TAB_PAD, 0)
    t.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    t.icon:SetTexture(W.ICONS[page])
    t.name = ns.FontString(t, 10, "LEFT")
    t.name:SetPoint("LEFT", t.icon, "RIGHT", 6, 0)
    t.name:SetText(W.TITLES[page])
    if t.name.SetWordWrap then t.name:SetWordWrap(false) end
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
    if frame.EnableMouseWheel then frame:EnableMouseWheel(true) end
    frame:SetScript("OnMouseWheel", ns.Protect(function(_, delta) W:Wheel(delta) end))
    -- the page: everything is laid out on it. As a window it is the frame; filling the screen it sits in the
    -- middle of the frame, no wider than a book reads well (W:Layout)
    frame.page = CreateFrame("Frame", nil, frame)
    frame.page:SetAllPoints(frame)
    frame.back = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    frame.back:SetAllPoints(frame)
    frame.cover = frame:CreateTexture(nil, "BACKGROUND", nil, -7)  -- the dark look's vellum, over its colour (ours)
    frame.cover:SetAllPoints(frame)
    frame.cover:SetTexture(W.ART.cover)
    frame.art = frame:CreateTexture(nil, "BORDER")                 -- the book's parchment, over its colour: the game's
    frame.art:SetAllPoints(frame)                                  -- own where it has it (W.ART_TOP), else ours
    frame.art:Hide()
    frame.lines = {}                                               -- a line round the window,
    for i, side in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                            { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = frame:CreateTexture(nil, "ARTWORK")
        t:SetPoint(side[1], frame, side[1])
        t:SetPoint(side[2], frame, side[2])
        if side[3] then t:SetHeight(1) else t:SetWidth(1) end
        frame.lines[i] = t
    end
    frame.corners = {}                                             -- and a gilt bracket in each of its corners
    for i, c in ipairs({ { "TOPLEFT", 0, 1, 0, 1 }, { "TOPRIGHT", 1, 0, 0, 1 }, { "BOTTOMLEFT", 0, 1, 1, 0 },
                         { "BOTTOMRIGHT", 1, 0, 1, 0 } }) do
        local t = frame:CreateTexture(nil, "ARTWORK", nil, 1)
        t:SetTexture(W.ART.corner)
        t:SetSize(W.CORNER, W.CORNER)
        t:SetPoint(c[1], frame, c[1], 0, 0)
        t:SetTexCoord(c[2], c[3], c[4], c[5])
        frame.corners[i] = t
    end
    local page = frame.page
    local level = (page.GetFrameLevel and tonumber(page:GetFrameLevel())) or 61
    frame.edge = page:CreateTexture(nil, "ARTWORK")                -- the line the tabs stand on (W:Layout places it)
    frame.edge:SetHeight(1)
    frame.rule = page:CreateTexture(nil, "ARTWORK")                -- under the title
    -- a soft wash of light behind the title, fading to the right, so it reads where the paper is darkest
    frame.wash = page:CreateTexture(nil, "BACKGROUND")
    frame.wash:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
    frame.title = ns.FontString(page, 17, "LEFT")
    frame.title:SetPoint("TOPLEFT", page, "TOPLEFT", W.MARGIN, -W.HEAD_TOP)
    frame.title:SetText(L["Field Guide"])
    -- what this page holds, in a line under the tabs (one line: W:Refresh draws it smaller where it is long)
    frame.summary = ns.FontString(page, 10, "LEFT")
    frame.summary:SetTextColor(unpack(C.muted))
    if frame.summary.SetWordWrap then frame.summary:SetWordWrap(false) end
    for _, p in ipairs(W.PAGES) do W.tabs[p] = Tab(p) end
    frame.tabMark = page:CreateTexture(nil, "OVERLAY")             -- the chosen tab's mark, along its foot: it
    frame.tabMark:SetHeight(3)                                     -- glides to the tab chosen (W:MarkTab)
    -- the gear at the top right, level with the title: the HUD's options in the game's settings (the Field Guide
    -- closes, as it is drawn over them). The word beside it says what it is; both light as the pointer is on them.
    -- With the controller: the game's cursor clicks it, or A on the Basics page's options row
    frame.gear = CreateFrame("Button", nil, page)
    frame.gear:SetSize(W.GEAR, W.GEAR)
    frame.gear:SetPoint("TOPRIGHT", page, "TOPRIGHT", -W.MARGIN, -12)
    frame.gear.icon = frame.gear:CreateTexture(nil, "ARTWORK")
    frame.gear.icon:SetAllPoints(frame.gear)
    frame.gear.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.gear.icon:SetTexture(W.GEAR_ICON)
    frame.gear.icon:SetAlpha(0.85)
    frame.gear.word = ns.FontString(page, 10, "RIGHT")
    frame.gear.word:SetPoint("RIGHT", frame.gear, "LEFT", -6, 0)
    frame.gear.word:SetText(L["Options"])
    frame.gear.word.onPaper = true
    local function Lit(on)
        frame.gear.icon:SetAlpha(on and 1 or 0.85)
        frame.gear.word:SetTextColor(unpack(on and W.ink.tabOn or W.ink.paperMuted or W.ink.muted))
    end
    frame.gear.Lit = Lit
    frame.gear:SetScript("OnEnter", ns.Protect(function() Lit(true) end))
    frame.gear:SetScript("OnLeave", ns.Protect(function() Lit(false) end))
    frame.gear:SetScript("OnClick", ns.Protect(function() W.Options() end))

    frame.title.onPaper = true
    -- the book's dark board, under everything but the title (W:Layout places it; on the dark look it is hidden)
    frame.inset = page:CreateTexture(nil, "BACKGROUND", nil, -8)
    frame.grain = page:CreateTexture(nil, "BACKGROUND", nil, -7)
    frame.grain:SetAllPoints(frame.inset)
    frame.insetEdges = {}
    for i = 1, 8 do frame.insetEdges[i] = page:CreateTexture(nil, "BORDER") end   -- (four gilt, four faint inside)
    -- the two wells of a page: the list's and the entry's (one, the page's whole width, for a story being read
    -- and for a page with nothing on it yet)
    frame.listPanel = Panel(page, level + 1)
    frame.entryPanel = Panel(page, level + 1)

    -- On the paper the words are ink: no outline, and a pale emboss under each (where the paper is dark it lifts
    -- them off it, where it is light it hardly shows). On the book's dark panel: no outline, a black shadow, as
    -- the game writes on its own panels. The HUD's outline and dark shadow again on the dark look.
    function W.Plain(fs)
        local file, size = fs:GetFont()
        if not file then return end
        fs.plainInk = W.ink.parchment and true or nil              -- (kept so when the HUD sets its text size)
        if W.ink.parchment and (fs.onPaper or not W.ink.inset) then
            fs:SetFont(file, size, "")
            if fs.SetShadowColor then fs:SetShadowColor(unpack(W.ink.emboss)) end
            fs:SetShadowOffset(1, -1)
        elseif W.ink.parchment then
            fs:SetFont(file, size, "")
            if fs.SetShadowColor then fs:SetShadowColor(0, 0, 0, 1) end
            fs:SetShadowOffset(1, -1)
        else
            fs:SetFont(file, size, "OUTLINE")
            if fs.SetShadowColor then fs:SetShadowColor(0, 0, 0, 0.9) end
            fs:SetShadowOffset(1, -1)
        end
    end

    -- The body: all a page shows (its list, its entry, a story being read). It is one frame over the panels, so
    -- a page turned slides in and fades up as one (W:TurnBody) while the panels, the tabs and the hints stay
    frame.body = CreateFrame("Frame", nil, page)
    local body = frame.body
    if body.SetFrameLevel then body:SetFrameLevel(level + 3) end
    body:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
    body:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
    -- the light on the chosen row: it glides from row to row (W:PlaceCursor), under the rows' own words
    frame.cursor = CreateFrame("Frame", nil, body)
    if frame.cursor.SetFrameLevel then frame.cursor:SetFrameLevel(level + 4) end
    frame.cursor.glow = frame.cursor:CreateTexture(nil, "BACKGROUND")
    frame.cursor.glow:SetAllPoints(frame.cursor)
    frame.cursor.glow:SetTexture(W.ART.glow)
    if frame.cursor.glow.SetBlendMode then frame.cursor.glow:SetBlendMode("ADD") end
    frame.cursor:Hide()
    frame.letterBand = body:CreateTexture(nil, "BACKGROUND")       -- a quiet band under the letters,
    frame.letterMark = body:CreateTexture(nil, "ARTWORK")          -- and a plate under the chosen one
    frame.letters = ns.FontString(body, 10, "LEFT")                -- the letters of this page's names
    frame.measure = ns.FontString(body, 10, "LEFT")                -- (how wide the letters before the chosen one are)
    frame.measure:Hide()
    function W.Row(i)
        if W.rows[i] then return W.rows[i] end
        local r = CreateFrame("Button", nil, body)
        if r.SetFrameLevel then r:SetFrameLevel(level + 5) end
        r:SetSize(300, ROW - 2)                                   -- (its size and place are the layout's: W:Layout)
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints(r)
        r.hl:SetColorTexture(unpack(W.ink.hl))
        r.hl:Hide()
        r.bar = r:CreateTexture(nil, "ARTWORK")                   -- the chosen row's mark, along its edge
        r.bar:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
        r.bar:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
        r.bar:SetWidth(3)
        r.bar:SetColorTexture(unpack(W.ink.gilt))
        r.bar:Hide()
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(W.ROW_ICON, W.ROW_ICON)
        r.icon:SetPoint("LEFT", r, "LEFT", 8, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = ns.FontString(r, 10, "LEFT")
        -- the name above the icon's middle and the line under it below: each grows away from the other, so a larger
        -- text scale or a button's icon in the line (the Basics page) never lays one over the other
        r.name:SetPoint("BOTTOMLEFT", r.icon, "RIGHT", 10, 1)
        r.sub = ns.FontString(r, 9, "LEFT")
        r.sub:SetPoint("TOPLEFT", r.icon, "RIGHT", 10, -1)
        r.sub:SetTextColor(unpack(W.ink.muted))
        for _, fs in ipairs({ r.name, r.sub }) do
            if fs.SetWordWrap then fs:SetWordWrap(false) end
        end
        -- something learned since the Field Guide was last open: a small star at the row's end, and a ring of
        -- light that opens out from it once as the row is first seen (W:Arrive)
        r.pip = r:CreateTexture(nil, "OVERLAY")
        r.pip:SetSize(14, 14)
        r.pip:SetPoint("RIGHT", r, "RIGHT", -8, 0)
        r.pip:SetTexture(W.ART.pip)
        r.pip:Hide()
        r.ring = r:CreateTexture(nil, "OVERLAY")
        r.ring:SetSize(30, 30)
        r.ring:SetPoint("CENTER", r.pip, "CENTER", 0, 0)
        r.ring:SetTexture(W.ART.ring)
        if r.ring.SetBlendMode then r.ring:SetBlendMode("ADD") end
        r.ring:SetAlpha(0)
        r.pip:SetVertexColor(unpack(W.ink.gilt))
        r.ring:SetVertexColor(unpack(W.ink.gilt))
        W.Plain(r.name)
        W.Plain(r.sub)
        -- With a mouse, passing over a row only lights it (on the way to a button nothing else is chosen), except
        -- where a click does the thing at once (Games): there the pane follows, to be read before clicking
        r.over = r:CreateTexture(nil, "BACKGROUND")
        r.over:SetAllPoints(r)
        r.over:SetColorTexture(1, 0.82, 0.3, 0.12)
        r.over:Hide()
        r:SetScript("OnEnter", ns.Protect(function(self)
            if not self.at then return end
            local S = Source()
            if ns.IsGamepadUI() or (S and S.click) then W:Choose(self.at) else self.over:Show() end
        end))
        r:SetScript("OnLeave", ns.Protect(function(self) self.over:Hide() end))
        r:SetScript("OnClick", ns.Protect(function(self) if self.at then W:Click(self.at) end end))
        W.rows[i] = r
        return r
    end
    frame.count = ns.FontString(body, 9, "RIGHT")
    frame.count:SetTextColor(unpack(C.muted))

    -- the chosen one, beside the list: its facts, then where, then a few lines about it; a creature's likeness.
    -- All of it on one frame, so an entry chosen fades up and rises a little as one (W:TurnEntry)
    frame.entry = CreateFrame("Frame", nil, body)
    local entry = frame.entry
    if entry.SetFrameLevel then entry:SetFrameLevel(level + 4) end
    entry:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)
    entry:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, 0)
    frame.plinth = entry:CreateTexture(nil, "BACKGROUND")          -- behind a likeness: light from above, and the
    frame.plinth:SetTexture(W.ART.plinth)                          -- ground's shadow under its feet (ours)
    frame.plinth:Hide()
    frame.iconEdge = entry:CreateTexture(nil, "BORDER")            -- a gilt line round the entry's icon
    frame.bigIcon = entry:CreateTexture(nil, "ARTWORK")
    frame.bigIcon:SetSize(W.ICON, W.ICON)
    frame.bigIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.iconEdge:SetPoint("TOPLEFT", frame.bigIcon, "TOPLEFT", -1, 1)
    frame.iconEdge:SetPoint("BOTTOMRIGHT", frame.bigIcon, "BOTTOMRIGHT", 1, -1)
    local okModel, model = pcall(CreateFrame, "PlayerModel", nil, entry)
    frame.model = okModel and model or nil
    if frame.model then frame.model:Hide() end
    frame.name = ns.FontString(entry, 13, "LEFT")
    frame.name:SetPoint("TOPLEFT", frame.bigIcon, "TOPRIGHT", 10, -3)
    -- its kin under its name, as the game writes a guild or a title under a name ("<Twilight's Hammer>")
    frame.tag = ns.FontString(entry, 10, "LEFT")
    frame.tag:SetPoint("TOPLEFT", frame.name, "BOTTOMLEFT", 0, -2)
    if frame.tag.SetWordWrap then frame.tag:SetWordWrap(false) end
    -- an aside under that, small and grey (a page's detail.aside: a player's other characters, there for
    -- convenience only)
    frame.aside = ns.FontString(entry, 8, "LEFT")
    frame.aside:SetPoint("TOPLEFT", frame.tag, "BOTTOMLEFT", 0, -1)
    if frame.aside.SetWordWrap then frame.aside:SetWordWrap(false) end
    frame.facts = ns.FontString(entry, 10, "LEFT")
    frame.facts:SetPoint("TOPLEFT", frame.bigIcon, "BOTTOMLEFT", 0, -12)
    frame.whereHead = ns.FontString(entry, 10, "LEFT")
    frame.whereHead:SetPoint("TOPLEFT", frame.facts, "BOTTOMLEFT", 0, -12)
    frame.whereHead:SetTextColor(0.98, 0.82, 0.3)
    frame.where = ns.FontString(entry, 10, "LEFT")
    frame.where:SetPoint("TOPLEFT", frame.whereHead, "BOTTOMLEFT", 0, -4)
    frame.lore = ns.FontString(entry, 10, "LEFT")
    frame.lore:SetPoint("TOPLEFT", frame.where, "BOTTOMLEFT", 0, -12)
    frame.lore:SetTextColor(unpack(C.muted))
    -- a creature's portrait view: its likeness large, and the first lines of its entry under it (the whole entry,
    -- words only, the other way: RT, or a click on the likeness)
    frame.snippet = ns.FontString(entry, 10, "LEFT")
    frame.snippet:Hide()
    if frame.model then
        frame.model:SetScript("OnMouseUp", ns.Protect(function() W:Pad("PADRTRIGGER") end))
        if frame.model.EnableMouse then frame.model:EnableMouse(true) end
    end
    for _, fs in ipairs({ frame.name, frame.facts, frame.where, frame.lore, frame.snippet }) do
        if fs.SetWordWrap then fs:SetWordWrap(true) end
        if fs.SetJustifyV then fs:SetJustifyV("TOP") end
        if fs.SetSpacing then fs:SetSpacing(3) end
    end
    frame.empty = ns.FontString(body, 11, "CENTER")
    if frame.empty.SetWordWrap then frame.empty:SetWordWrap(true) end
    frame.empty:SetTextColor(unpack(C.muted))
    frame.hint = ns.FontString(page, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", W.MARGIN, W.SP.band + 2)
    frame.hint:SetTextColor(unpack(C.muted))

    -- reading a creature's story (A on its entry): a part to a page, where the list and the entry were
    frame.readTitle = ns.FontString(body, 13, "LEFT")
    frame.readTag = ns.FontString(body, 10, "LEFT")
    frame.readTag:SetPoint("TOPLEFT", frame.readTitle, "BOTTOMLEFT", 0, -2)
    frame.read = ns.FontString(body, 11, "LEFT")
    frame.read:SetPoint("TOPLEFT", frame.readTag, "BOTTOMLEFT", 0, -10)
    frame.readFoot = ns.FontString(body, 9, "LEFT")
    frame.readFoot:SetPoint("TOPLEFT", frame.read, "BOTTOMLEFT", 0, -14)
    for _, fs in ipairs({ frame.read, frame.readFoot }) do
        if fs.SetWordWrap then fs:SetWordWrap(true) end
        if fs.SetJustifyV then fs:SetJustifyV("TOP") end
        if fs.SetSpacing then fs:SetSpacing(4) end
    end
    frame.readClick = CreateFrame("Button", nil, body)             -- (with the mouse: a click turns the page)
    frame.readClick:SetAllPoints(frame.read)
    if frame.readClick.RegisterForClicks then frame.readClick:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    frame.readClick:SetScript("OnClick", ns.Protect(function(_, mouse) W:TurnStory(mouse == "RightButton" and -1 or 1) end))
    for _, x in ipairs({ frame.readTitle, frame.readTag, frame.read, frame.readFoot, frame.readClick }) do x:Hide() end
    frame:SetScript("OnUpdate", ns.Protect(function(_, elapsed)
        W:Turnover(elapsed)
        W:Sway(elapsed)
        W:Live(elapsed)
    end))

    W.keys = ns.PadKeys("Guide", W.KEYS, function(key) W:Pad(key) end, function() frame:Hide() end)
    frame:SetScript("OnHide", ns.Protect(function() W.keys:Set(false); W:Seen(); Fishing() end))
    -- (Escape is one of its keys while it is open. It is not put on the game's list of windows that Escape
    -- closes: the game goes through that list with its own code, and an entry of ours spoils the run.)
    frame:Hide()
    W.frame = frame
    W:Layout()
end

-- The look: the page's colour and art, and the ink of every word on it
function W:Ink()
    local db = ns.db or {}
    W.DarkOnce()
    local ink = W.LOOKS[tonumber(db.guideLook) or 1] or W.LOOKS[1]
    W.ink = ink
    if ns.Guide and ns.Guide.Ink then ns.Guide.Ink(ink.parchment and not ink.inset, ink.inset and true) end
    if not frame then return end
    frame.back:SetColorTexture(unpack(ink.back))
    if ink.parchment then frame.cover:Hide() else frame.cover:Show() end
    -- the book's paper: the game's own parchment where this client has one, else ours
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
    elseif ink.parchment then
        frame.art:SetTexture(W.ART.paper)
        if frame.art.SetTexCoord then frame.art:SetTexCoord(0, 1, 0, 1) end
        frame.art:Show()
    else
        frame.art:Hide()
    end
    W.art = ink.parchment and (art or "drawn") or nil
    for _, t in ipairs(frame.lines) do t:SetColorTexture(unpack(ink.line)) end
    for _, t in ipairs(frame.corners) do t:SetVertexColor(ink.line[1], ink.line[2], ink.line[3], 1) end
    frame.edge:SetColorTexture(ink.line[1], ink.line[2], ink.line[3], 0.35)
    if ink.parchment and frame.rule.SetAtlas and HasAtlas(W.DIVIDER) then
        frame.rule:SetAtlas(W.DIVIDER)
        frame.rule:SetVertexColor(1, 1, 1, 1)
        W.ruleArt = W.DIVIDER
    else
        frame.rule:SetTexture(W.ART.rule)                         -- ours: a line that fades at its ends, a lozenge
        if frame.rule.SetTexCoord then frame.rule:SetTexCoord(0, 1, 0, 1) end   -- in its middle, in the look's ink
        frame.rule:SetVertexColor(ink.line[1], ink.line[2], ink.line[3], 1)
        W.ruleArt = nil
    end
    for _, fs in ipairs({ frame.title, frame.name, frame.facts, frame.where, frame.readTitle, frame.read }) do
        fs:SetTextColor(unpack(ink.text))
    end
    for _, fs in ipairs({ frame.summary, frame.count, frame.lore, frame.empty, frame.hint, frame.readFoot }) do
        fs:SetTextColor(unpack(ink.muted))
    end
    frame.snippet:SetTextColor(unpack(ink.text))
    frame.whereHead:SetTextColor(unpack(ink.head))
    frame.name:SetTextColor(unpack(ink.inset and ink.head or ink.text))   -- (on the panel, a name in gold)
    frame.readTitle:SetTextColor(unpack(ink.inset and ink.head or ink.text))
    frame.tag:SetTextColor(unpack(ink.tag))
    frame.aside:SetTextColor(unpack(ink.muted))
    frame.readTag:SetTextColor(unpack(ink.tag))
    frame.title:SetTextColor(unpack(ink.paperText or ink.text))
    -- the book's dark board: its colour, our leather grain over it, and its edges
    local inset = ink.inset
    if inset then
        frame.inset:SetColorTexture(unpack(inset.back))
        Tile(frame.grain, W.ART.grain)
        frame.grain:SetVertexColor(unpack(inset.grain))
        for i, t in ipairs(frame.insetEdges) do t:SetColorTexture(unpack(i <= 4 and inset.edge or inset.inner)) end
    end
    for _, t in ipairs({ frame.inset, frame.grain, unpack(frame.insetEdges) }) do
        if inset then t:Show() else t:Hide() end
    end
    -- the two wells, the light on the chosen row, the tabs' mark, the line round the entry's icon
    frame.listPanel:Ink(ink.panel)
    frame.entryPanel:Ink(ink.panel)
    frame.cursor.glow:SetVertexColor(unpack(ink.glow))
    frame.tabMark:SetColorTexture(unpack(ink.gilt))
    frame.iconEdge:SetColorTexture(ink.gilt[1], ink.gilt[2], ink.gilt[3], 0.55)
    for _, fs in ipairs({ frame.title, frame.name, frame.facts, frame.where, frame.summary, frame.count, frame.lore,
                          frame.empty, frame.hint, frame.whereHead, frame.letters, frame.measure, frame.readTitle,
                          frame.read, frame.readFoot, frame.snippet, frame.tag, frame.readTag, frame.gear.word,
                          frame.aside }) do
        W.Plain(fs)
    end
    frame.gear.Lit(false)
    -- the wash behind the title (on the book only), the band under the letters and the plate under the chosen one
    if ink.wash then
        local a = ink.wash
        frame.wash:SetColorTexture(1, 1, 1, 1)
        local done = CreateColor and pcall(frame.wash.SetGradient, frame.wash, "HORIZONTAL",
            CreateColor(a[1], a[2], a[3], 0.55), CreateColor(a[1], a[2], a[3], 0))
        if not done and frame.wash.SetGradientAlpha then
            done = pcall(frame.wash.SetGradientAlpha, frame.wash, "HORIZONTAL", a[1], a[2], a[3], 0.55, a[1], a[2], a[3], 0)
        end
        if not done then frame.wash:SetColorTexture(a[1], a[2], a[3], 0.22) end
        frame.wash:Show()
    else
        frame.wash:Hide()
    end
    frame.letterBand:SetColorTexture(ink.hl[1], ink.hl[2], ink.hl[3], (ink.parchment and not ink.inset) and 0.1 or 0.05)
    frame.letterMark:SetColorTexture(unpack(ink.mark or { 1, 1, 1, 0.14 }))
    for _, tab in pairs(W.tabs) do
        W.Plain(tab.name)
        tab.sel:Tint(unpack(ink.plate))
    end
    for _, r in ipairs(W.rows) do
        r.hl:SetColorTexture(unpack(ink.hl))
        r.bar:SetColorTexture(unpack(ink.gilt))
        r.pip:SetVertexColor(unpack(ink.gilt))
        r.ring:SetVertexColor(unpack(ink.gilt))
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
        parts[1] = "dark page, the HUD's vellum"
    elseif W.art and W.art ~= "drawn" then
        parts[1] = ("art %s: %s, top %d%% left off"):format(W.art, Loaded(frame.art, W.art),
            math.floor((W.artCut or 0) * 100 + 0.5))
    else
        parts[1] = "no parchment art on this client, the HUD's own paper"
    end
    parts[2] = W.ruleArt and ("rule %s: %s"):format(W.ruleArt, Loaded(frame.rule, W.ruleArt)) or "rule: the HUD's own"
    return table.concat(parts, "; ")
end

-- The frame's size and the page's: a window over most of the screen, or the whole screen with everything on
-- the page drawn larger, at the size set. The tabs across the top, then the list (as many rows as the page is tall
-- for) in its panel, and the chosen one's entry in the panel beside it.
-- How tall a text is drawn (at least its size at the text size set, where the game cannot say)
local function Tall(fs, least)
    local ok, v = pcall(fs.GetStringHeight, fs)
    v = ok and ns.Plain(v)
    return math.max(type(v) == "number" and v or 0, least)
end

-- The tabs, in a row across the top: each as wide as its icon and its name. Where they do not all fit (a narrow
-- page, a large text, a language of long words) only the chosen page keeps its name and the others are their icons.
local function Wide(fs, text)
    local ok, v = pcall(fs.GetStringWidth, fs)
    v = ok and ns.Plain(v)
    if type(v) == "number" and v > 0 then return v end
    return #tostring(text or "") * 6                               -- (where the game cannot say)
end
function W:PlaceTabs()
    if not (frame and self.tabsTop) then return end
    local room = (self.wide or WIDTH) - 2 * W.TABS_X
    local bare = W.TAB_ICON + 2 * W.TAB_PAD
    local wide, total = {}, 0
    for _, p in ipairs(W.PAGES) do
        if W.GAP_BEFORE[p] then total = total + W.TAB_GAP end
        wide[p] = bare + 6 + math.ceil(Wide(W.tabs[p].name, W.TITLES[p]))
        total = total + wide[p]
    end
    self.tabIcons = total > room
    local pad = W.TAB_PAD
    if self.tabIcons then                                          -- (still too wide, at the largest text: the
        local gaps = 0                                             -- icons close up, as near as they need to)
        for _, p in ipairs(W.PAGES) do if W.GAP_BEFORE[p] then gaps = gaps + W.TAB_GAP end end
        local each = math.floor((room - gaps - (wide[self.page] or bare)) / math.max(1, #W.PAGES - 1))
        if each < bare then
            bare = math.max(W.TAB_ICON + 2, each)
            pad = (bare - W.TAB_ICON) / 2
        end
    end
    local x = W.TABS_X
    for _, p in ipairs(W.PAGES) do
        if W.GAP_BEFORE[p] then x = x + W.TAB_GAP end
        local t = W.tabs[p]
        local named = not self.tabIcons or p == self.page
        local w = named and wide[p] or bare
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", frame.page, "TOPLEFT", x, -self.tabsTop)
        t:SetSize(w, W.TAB_TALL)
        t.at, t.wide = x, w
        t.icon:ClearAllPoints()
        t.icon:SetPoint("LEFT", t, "LEFT", named and W.TAB_PAD or pad, 0)
        if named then t.name:Show() else t.name:Hide() end
        x = x + w
    end
    self.tabsEnd = x
end

-- The chosen tab's mark, along the tab's foot: it glides there from the tab it was under (glide), or is there
function W:MarkTab(glide)
    local t = W.tabs[self.page]
    if not (frame and t and t.at and self.tabsTop) then return end
    local m = frame.tabMark
    local toX, toW = t.at, t.wide
    local fromX, fromW = self.markX or toX, self.markW or toW
    self:Move("tab", glide and W.T.tab or 0, function(k)
        local x, w = fromX + (toX - fromX) * k, fromW + (toW - fromW) * k
        self.markX, self.markW = x, w
        m:ClearAllPoints()
        m:SetPoint("TOPLEFT", frame.page, "TOPLEFT", x, -(self.tabsTop + W.TAB_TALL - 3))
        m:SetWidth(math.max(1, w))
    end)
end

---------------------------------------------------------------------------
-- Motion and sound
---------------------------------------------------------------------------
-- Something of the window's on its way somewhere (ns.Glide: one at a time under each name; with Reduce
-- animations on it is there at once)
function W:Move(key, time, fn, done)
    return ns.Glide(W, key, time or 0, fn, done, ns.Ease.Out3)
end

-- Everything at rest now (the tests, the preview's pictures)
function W:Settle()
    ns.GlideSettle(W)
    for _, r in ipairs(self.rows) do
        if ns.FX then ns.FX.Stop(r.pip); ns.FX.Stop(r.ring) end
        r.ring:SetAlpha(0)
    end
end

-- The game's own sounds (W.SOUNDS), where the option is on
function W.Sound(moment)
    if not (ns.db and ns.db.guideSound ~= false) or type(PlaySound) ~= "function" then return nil end
    for _, kit in ipairs(W.SOUNDS[moment] or {}) do
        local id = kit
        if type(kit) == "string" then id = type(SOUNDKIT) == "table" and SOUNDKIT[kit] or nil end
        if type(id) == "number" then
            local ok, willPlay = pcall(PlaySound, id, "SFX")
            if ok and willPlay ~= false then return id end             -- (a client without that kit says false)
        end
    end
    return nil
end

-- A page turned: the body comes in from the side it was turned to (dir 1: from the right, -1: from the left) and
-- fades up; dir 0 (the window opening, the list shown another way): it rises a little. With Reduce animations on
-- it stays where it is and only fades.
function W:TurnBody(dir)
    local body, page = frame.body, frame.page
    local calm = ns.Calm()
    local function Put(dx, dy)
        body:ClearAllPoints()
        body:SetPoint("TOPLEFT", page, "TOPLEFT", dx, dy)
        body:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", dx, dy)
    end
    ns.GlideSettle(W, "entry")
    ns.Glide(W, "body", W.T.page, function(k)
        body:SetAlpha(k)
        if calm then Put(0, 0) else Put(dir * W.SLIDE * (1 - k), dir == 0 and -W.RISE * (1 - k) or 0) end
    end, nil, ns.Ease.Out3, true)
end

-- Another entry chosen: it fades up, rising a little (with Reduce animations on: only the fade)
function W:TurnEntry()
    local entry, body = frame.entry, frame.body
    local calm = ns.Calm()
    ns.Glide(W, "entry", W.T.entry, function(k)
        entry:SetAlpha(0.25 + 0.75 * k)
        local dy = calm and 0 or -W.RISE * (1 - k)
        entry:ClearAllPoints()
        entry:SetPoint("TOPLEFT", body, "TOPLEFT", 0, dy)
        entry:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, dy)
    end, nil, ns.Ease.Out2, true)
end

-- The light on the chosen row: at that row, gliding there from the row it was on (glide)
function W:PlaceCursor(glide)
    local c = frame.cursor
    local at = self.index - self.top + 1
    if not self.list[self.index] or at < 1 or at > self.shown or self.reading then
        ns.GlideSettle(W, "cursor")
        c:Hide()
        self.cursorY = nil
        return
    end
    local to = self.listTop + (at - 1) * self.rowTall
    local from = glide and self.cursorY or to
    c:Show()
    self:Move("cursor", from ~= to and W.T.cursor or 0, function(k)
        local y = from + (to - from) * k
        self.cursorY = y
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", frame.body, "TOPLEFT", self.left, -y)
    end)
end

-- A row's icon: larger on the chosen row (it comes forward), growing and shrinking over a moment
function W:GrowIcon(i, r, on)
    local to = on and W.ROW_ICON_ON or W.ROW_ICON
    if r.iconGoal == to then return end
    local from = r.iconSize or W.ROW_ICON
    r.iconGoal = to
    self:Move("icon" .. i, W.T.icon, function(k)
        local s = from + (to - from) * k
        r.iconSize = s
        r.icon:SetSize(s, s)
    end)
end

-- Is this row something learned since the Field Guide was last closed?
function W:Fresh(item)
    local at = type(item) == "table" and type(item.news) == "table" and tonumber(item.news.at) or nil
    return (at and self.seenAt and at > self.seenAt) and true or false
end

-- Something new, seen for the first time since the window opened: its star lands, and a ring of light opens out
-- from it, one row after the other; the first of them with a chime. With Reduce animations on the star is simply
-- there and the ring only fades (ns.FX).
function W:Arrive(i, r, item)
    local id = item.entry or item.key
    self.arrived = self.arrived or {}
    if id == nil or self.arrived[id] then return end
    self.arrived[id] = true
    self.arriving = (self.arriving or 0) + 1
    if self.arriving == 1 then W.Sound("fresh") end
    local FX = ns.FX
    if not FX then return end
    ns.Glide(W, "pip" .. i, W.T.pip * (self.arriving - 1), function() end, function()
        if not (r:IsShown() and r.pip:IsShown()) then return end
        FX.Pop(r.pip, 2.6, 0.3)
        FX.Ring(r.ring, 0.5, 1.9, 0.5, 0.9)
    end, nil, true)
end

-- The Field Guide closed: what it has learned up to now has been seen
function W:Seen()
    if not self.opened then return end
    self.opened = nil
    local J = ns.GuideJournal
    if ns.db then ns.db.guideSeenAt = J and J.Now and J.Now() or (time and time()) or 0 end
    ns.GlideSettle(W)
end

-- The two wells: the list's and the entry's side by side ("split"), or one the page's whole width ("one": a story
-- being read, a page with nothing on it yet)
function W:Panels(mode)
    if not (frame and self.panelTop) then return end
    local SP, page = W.SP, frame.page
    local list, entry = frame.listPanel, frame.entryPanel
    self.panels = mode
    entry:ClearAllPoints()
    if mode == "one" then
        list:Hide()
        entry:SetPoint("TOPLEFT", page, "TOPLEFT", SP.edge, -self.panelTop)
        entry:SetSize(self.wide - 2 * SP.edge, self.panelTall)
    else
        list:ClearAllPoints()
        list:SetPoint("TOPLEFT", page, "TOPLEFT", SP.edge, -self.panelTop)
        list:SetSize(self.listWide + 8, self.panelTall)
        list:Show()
        entry:SetPoint("TOPLEFT", page, "TOPLEFT", self.entryLeft, -self.panelTop)
        entry:SetSize(self.wide - SP.edge - self.entryLeft, self.panelTall)
    end
    entry:Show()
end

-- The rows, down the list's panel: under the letters on a page whose names have letters along the top, from the
-- panel's top on one that has none (the Recent page, a list by price), which then has room for a row more
function W:PlaceRows(lettered)
    lettered = lettered and true or false
    if not (frame and self.panelTop) or self.lettered == lettered then return end
    self.lettered = lettered
    local top, body = self.panelTop, frame.body
    local listTop = top + 4 + (lettered and self.lettersTall + 4 or 2)
    self.listTop, self.topY = listTop, listTop
    self.shown = math.max(3, math.floor((top + self.panelTall - self.countTall - 4 - listTop) / self.rowTall))
    for i = 1, self.shown do
        local r = W.Row(i)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", body, "TOPLEFT", self.left, -listTop - (i - 1) * self.rowTall)
        r:SetSize(self.listWide, self.rowTall - 2)
        r.name:SetWidth(self.listWide - 76)                        -- (one line each, cut short: never into the entry,
        r.sub:SetWidth(self.listWide - 76)                         -- nor under the mark of something new)
    end
    for i = self.shown + 1, #self.rows do self.rows[i]:Hide() end
    self.cursorY = nil                                             -- (the rows moved: the light is at its row, not on its way)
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
    -- The bands of the page, from its top: the title (the gear level with it), the rule, the tabs, a line on what
    -- this page holds, the two panels, the buttons' hints. Each is as tall as its words are drawn (a larger text
    -- size takes more room), with W.SP.band over and under it; the panels take what is left.
    local SP = W.SP
    local ts = (ns.db and tonumber(ns.db.textScale)) or 1
    local titleTall = Tall(frame.title, 17 * ts)
    local ruleY = math.max(W.RULE_Y, math.ceil(W.HEAD_TOP + titleTall + SP.band))
    local tabsTop = ruleY + W.TABS_TOP
    local tabsFoot = tabsTop + W.TAB_TALL
    local sumY = tabsFoot + SP.band
    local top = math.ceil(sumY + math.max(10 * ts, 10) * 1.1 + SP.band)        -- the panels' top
    local foot = math.ceil(SP.band + 2 + 9 * ts * 1.15 + SP.band)              -- the hints' band
    local panelTall = ph - top - foot
    self.ruleY, self.tabsTop, self.panelTop, self.panelTall, self.footTall = ruleY, tabsTop, top, panelTall, foot
    frame.wash:SetSize(math.floor(pw * 0.6), ruleY)
    frame.gear:ClearAllPoints()
    frame.gear:SetPoint("RIGHT", page, "TOPRIGHT", -W.MARGIN, -(W.HEAD_TOP + titleTall / 2))
    frame.rule:ClearAllPoints()
    frame.rule:SetPoint("LEFT", page, "TOPLEFT", SP.edge, -ruleY)
    frame.rule:SetPoint("RIGHT", page, "TOPRIGHT", -SP.edge, -ruleY)
    frame.rule:SetHeight(self.ruleArt and 2 or 8)
    -- the book's dark board: from just under the rule to near the foot, a little in from each side; a gilt line
    -- round it and a faint one a pixel inside, as the game edges its own panels
    local inX = W.INSET_IN
    frame.inset:ClearAllPoints()
    frame.inset:SetPoint("TOPLEFT", page, "TOPLEFT", inX, -ruleY - 5)
    frame.inset:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -inX, inX - 4)
    local e = frame.insetEdges
    for i = 0, 1 do                                                -- (0: the gilt edge, 1: the faint one inside)
        local top, bottom, left, right = e[1 + 4 * i], e[2 + 4 * i], e[3 + 4 * i], e[4 + 4 * i]
        for _, t in ipairs({ top, bottom, left, right }) do t:ClearAllPoints() end
        top:SetPoint("TOPLEFT", frame.inset, "TOPLEFT", i, -i)
        top:SetPoint("TOPRIGHT", frame.inset, "TOPRIGHT", -i, -i)
        top:SetHeight(1)
        bottom:SetPoint("BOTTOMLEFT", frame.inset, "BOTTOMLEFT", i, i)
        bottom:SetPoint("BOTTOMRIGHT", frame.inset, "BOTTOMRIGHT", -i, i)
        bottom:SetHeight(1)
        left:SetPoint("TOPLEFT", frame.inset, "TOPLEFT", i, -i)
        left:SetPoint("BOTTOMLEFT", frame.inset, "BOTTOMLEFT", i, i)
        left:SetWidth(1)
        right:SetPoint("TOPRIGHT", frame.inset, "TOPRIGHT", -i, -i)
        right:SetPoint("BOTTOMRIGHT", frame.inset, "BOTTOMRIGHT", -i, i)
        right:SetWidth(1)
    end
    -- the tabs, across the top, standing on a line from side to side; under them what this page holds
    self:PlaceTabs()
    self:MarkTab(false)
    frame.edge:ClearAllPoints()
    frame.edge:SetPoint("TOPLEFT", page, "TOPLEFT", SP.edge, -tabsFoot)
    frame.edge:SetPoint("TOPRIGHT", page, "TOPRIGHT", -SP.edge, -tabsFoot)
    frame.summary:ClearAllPoints()
    frame.summary:SetPoint("TOPLEFT", page, "TOPLEFT", W.MARGIN, -sumY)
    frame.summary:SetWidth(pw - 2 * W.MARGIN)
    -- the list's panel: the letters along its top, then as many rows as it is tall for (a row as tall as its two
    -- lines are drawn), and how far down the list you are at its foot
    local body = frame.body
    local left = SP.edge + 4                                       -- where the rows begin
    local list = ns.Clamp(math.floor((pw - 2 * SP.edge - SP.gap) * 0.42), 260, 400)
    local rowTall = math.max(ROW, math.ceil(19 * ts + 11))
    local lettersTall = math.ceil(math.max(10 * ts, Tall(frame.letters, 10 * ts))) + 8
    local countTall = math.ceil(9 * ts * 1.15) + 6
    self.left, self.listWide, self.rowTall, self.lettersTall, self.countTall = left, list, rowTall, lettersTall, countTall
    self.lettered = nil
    self:PlaceRows(true)
    frame.cursor:SetSize(list, rowTall - 2)
    frame.letters:ClearAllPoints()
    frame.letters:SetPoint("TOPLEFT", body, "TOPLEFT", left + 8, -top - 4 - 4)
    frame.letterBand:ClearAllPoints()
    frame.letterBand:SetPoint("TOPLEFT", body, "TOPLEFT", left, -top - 4)
    frame.letterBand:SetSize(list, lettersTall)
    frame.count:ClearAllPoints()
    frame.count:SetPoint("BOTTOMRIGHT", body, "TOPLEFT", left + list - 6, -(top + panelTall - 6))
    -- the entry's panel: its icon and name, then its words as wide as the panel less its padding
    local entryLeft = SP.edge + list + 8 + SP.gap
    local x = entryLeft + SP.pad + 2
    local wide = pw - SP.edge - SP.pad - 2 - x
    self.entryLeft, self.x, self.detailWide = entryLeft, x, wide
    -- (what an entry's words may take: the panel less its padding, the icon, and the gaps between its parts)
    self.entryRoom = panelTall - SP.pad - W.ICON - 12 - 12 - 4 - 12 - SP.pad
    frame.bigIcon:ClearAllPoints()
    frame.bigIcon:SetPoint("TOPLEFT", frame.entry, "TOPLEFT", x, -top - SP.pad)
    frame.name:SetWidth(wide - W.ICON - 10)
    frame.tag:SetWidth(wide - W.ICON - 10)
    frame.aside:SetWidth(wide - W.ICON - 10)
    -- a likeness beside a story being read: a column at the right of the one panel
    self.modelSize = ns.Clamp(math.floor((pw - 2 * SP.edge) * 0.24), 110, 260)
    -- a portrait: the entry panel's whole width under the name, as tall as leaves room for its first lines under it
    local snippetTall = math.ceil(W.SNIPPET_LINES * (10 * ts + 3)) + 8
    self.portraitTop = top + SP.pad + W.ICON + 10
    self.portraitTall = ns.Clamp(math.floor(panelTall - SP.pad - W.ICON - 10 - snippetTall - SP.pad), 90, 460)
    frame.snippet:SetWidth(wide)
    frame.empty:ClearAllPoints()
    frame.empty:SetPoint("CENTER", body, "TOPLEFT", pw / 2, -(top + panelTall / 2))
    frame.empty:SetWidth(pw - 2 * SP.edge - 80)
    frame.readTitle:ClearAllPoints()
    frame.readTitle:SetPoint("TOPLEFT", body, "TOPLEFT", SP.edge + SP.pad + 2, -top - SP.pad)
    local readWide = math.max(200, pw - 2 * (SP.edge + SP.pad + 2) - (self.modelSize + 16))
    for _, fs in ipairs({ frame.readTitle, frame.readTag, frame.read, frame.readFoot }) do fs:SetWidth(readWide) end
    frame.hint:SetWidth(ns.IsGamepadUI() and (pw - 2 * W.MARGIN) or 0)   -- (a long line of hints wraps; with the
    self:Refresh()                                                       -- mouse they are words to click, in a row)
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
-- A creature's story on its entry: as many of its parts as there is room for under the facts and places, from the
-- first, each whole (never cut off mid-way); the reading view (A) goes on from the first part left out
local Sized
function W:FitStory(d)
    local S = ns.GuidePages                    -- (the journal's pages: StoryText puts an entry's words together)
    local story = type(d) == "table" and d.story
    if not (frame and S and S.StoryText and type(story) == "table" and #story > 0) then return end
    -- (where not even its first part fits, the entry is drawn a little smaller, by W.FIT's steps: at a large text
    -- size a part is a tall paragraph, and an entry that tells nothing of the story is the poorer one)
    local body = { frame.facts, frame.whereHead, frame.where, frame.lore }
    local shown = 0
    for _, k in ipairs(W.FIT) do
        for _, fs in ipairs(body) do Sized(fs, k) end
        self.fit = k
        local room = (self.entryRoom or 0) - Tall(frame.facts, 0) - Tall(frame.whereHead, 0) - Tall(frame.where, 0)
        shown = #story
        while shown > 0 do
            frame.lore:SetText(S.StoryText(story, shown, d.habits) or "")
            if Tall(frame.lore, 0) <= room then break end
            shown = shown - 1
        end
        if shown > 0 then break end
    end
    if shown == 0 then
        for _, fs in ipairs(body) do Sized(fs, 1) end
        self.fit = 1
        frame.lore:SetText(S.StoryText(story, 0, d.habits) or "")
    end
    self.storyShown = shown
end
-- An entry longer than its room on the page: its words are drawn a little smaller (W.FIT: the steps tried), and
-- if it is still too long its last lines are left off, whole lines only, under a mark that there was more. An
-- entry with a story is cut by W:FitStory instead, part by part, and read on with A.
W.FIT = { 1, 0.92, 0.85 }
function Sized(fs, k)
    local ok, file, size, flags = pcall(fs.GetFont, fs)
    if not (ok and type(file) == "string") then return end
    local want = (fs.baseSize or 10) * ((ns.db and tonumber(ns.db.textScale)) or 1) * k
    if math.abs((tonumber(size) or 0) - want) > 0.01 then fs:SetFont(file, want, flags) end
end
-- A line that has to stay one line (what this page holds): drawn a little smaller where it is too long for its
-- width, by the same steps
local function FitLine(fs, wide)
    for _, k in ipairs(W.FIT) do
        Sized(fs, k)
        local ok, w = pcall(fs.GetUnboundedStringWidth or fs.GetStringWidth, fs)
        w = ok and ns.Plain(w)
        if not (type(w) == "number" and w > wide) then return k end
    end
    return W.FIT[#W.FIT]
end

function W:FitEntry(lore, story)
    local body = { frame.facts, frame.whereHead, frame.where, frame.lore }
    self.fit, self.cut = 1, false
    for _, fs in ipairs(body) do Sized(fs, 1) end
    if story then return end
    local room = self.entryRoom or 0                               -- (W:Layout: the panel less its head and gaps)
    local function Height()
        local h = 0
        for _, fs in ipairs(body) do h = h + Tall(fs, 0) end
        return h
    end
    for _, k in ipairs(W.FIT) do
        if k ~= 1 then
            for _, fs in ipairs(body) do Sized(fs, k) end
        end
        self.fit = k
        if Height() <= room then return end
    end
    local lines = {}
    for line in (tostring(lore or "") .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = line end
    while #lines > 0 do
        table.remove(lines)
        self.cut = true
        frame.lore:SetText(table.concat(lines, "\n") .. (#lines > 0 and "\n" or "") .. W.ink.dim .. "...|r")
        if Height() <= room then return end
    end
end

-- The chosen row beside the list: icon, name, its facts, where it is found, and a few lines about it
local function Detail(item)
    local S = Source()
    if S then
        local d = S.Detail(item)
        if not d then return nil end
        return d.facts or "", d.where, d.lore, d.head, d.icon, d.name, d.npc, d.cycle, d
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
    -- a fish: all the fish journal has learned of it, and how the rest is learned (FishLore.lua); a dish: how
    -- Azeroth cooks it (CookLore.lua)
    local lore
    if ns.FishLore and ns.FishLore.Story then
        local log = ns.FishLog and ns.FishLog.Log()
        lore = ns.FishLore.Story(item.id, log and log.fish[item.id], W.ink.gold, G.Grey())
    elseif ns.FishLore then
        lore = ns.FishLore.fish[item.id]
    end
    lore = lore or (ns.CookLore and ns.CookLore.For(item.id)) or nil
    if hearsay then
        local said = L["By repute means what gatherers say of the old world. What you gather yourself replaces it."]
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

-- A likeness just drawn: turned a little aside, standing as the game has its kind stand (its idle), and the slow
-- turn begun again from there (W:Sway)
function W.Pose(m)
    if m.SetFacing then pcall(m.SetFacing, m, W.FACING) end
    if m.SetAnimation then pcall(m.SetAnimation, m, 0) end
    m.turned = 0
    W.swayAt = 0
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
        W.Pose(m)
        m.shownFor = npc
    end
    m:Show()
    return true
end

-- Where the likeness is drawn: the entry's portrait, as wide as the entry, or beside a story being read
local function PlaceModel(kind)
    local m = frame.model
    if not m then return end
    local SP = W.SP
    m:ClearAllPoints()
    if kind == "portrait" then                                     -- (the entry panel's whole width, inside its edge)
        m:SetPoint("TOPLEFT", frame.entry, "TOPLEFT", W.entryLeft + 2, -W.portraitTop)
        m:SetSize(W.wide - SP.edge - W.entryLeft - 4, W.portraitTall)
        frame.snippet:ClearAllPoints()
        frame.snippet:SetPoint("TOPLEFT", frame.entry, "TOPLEFT", W.x, -W.portraitTop - W.portraitTall - 8)
    else                                                           -- (a column at the right of the one panel)
        m:SetPoint("TOPRIGHT", frame.entry, "TOPRIGHT", -(SP.edge + SP.pad), -W.panelTop - SP.pad)
        m:SetSize(W.modelSize, math.min(W.panelTall - 2 * SP.pad, math.floor(W.modelSize * 1.3)))
    end
    frame.plinth:ClearAllPoints()
    frame.plinth:SetAllPoints(m)
end

-- The plinth is there while a likeness is
local function Plinth()
    local m = frame.model
    if m and m:IsShown() then frame.plinth:Show() else frame.plinth:Hide() end
end

-- The first lines of an entry, under its portrait
local function Snippet(facts)
    local out = {}
    for line in (facts or ""):gmatch("[^\n]+") do
        out[#out + 1] = line
        if #out >= W.SNIPPET_LINES then break end
    end
    return table.concat(out, "\n")
end

-- The next of a kin's likenesses, every few seconds: fading out, the next one drawn, fading in. Never in a fight
-- (the game has better things to draw then), and only while the book is open
-- A page that changes on its own (the Games page: players heard) is drawn again every so often while it shows
function W:Live(elapsed)
    local S = Source()
    if not (S and S.live and frame and frame:IsShown()) or self.reading then self.liveWait = 0 return end
    self.liveWait = (self.liveWait or 0) + (tonumber(elapsed) or 0)
    if self.liveWait < S.live then return end
    self.liveWait = 0
    self:Refresh()
end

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
            W.Pose(m)
            m.shownFor = c.list[c.at]
        end
    end
end

-- A likeness is alive: it turns slowly a little to each side of where it rests, there and back (W.SWAY,
-- W.SWAY_EVERY), while it stands as the game has it stand. Held still in a fight, and with Reduce animations on.
function W:Sway(elapsed)
    local m = frame and frame.model
    if not (m and m.SetFacing and frame:IsShown() and m:IsShown()) then return end
    local turn = 0
    local fight = (InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and ns.Yes(UnitAffectingCombat("player")))
    if not (fight or ns.Calm()) then
        self.swayAt = (self.swayAt or 0) + (tonumber(elapsed) or 0)
        turn = W.SWAY * math.sin(self.swayAt * 2 * math.pi / W.SWAY_EVERY)
    end
    if turn ~= m.turned then
        m.turned = turn
        pcall(m.SetFacing, m, W.FACING + turn)
    end
end

-- Reading a story: its title, its pages (a part each), a word under the last, its likenesses, and how many parts it
-- has in all (those not learned yet too)
function W:Read(title, pages, foot, npcs, total, from, tag)
    if not (frame and type(pages) == "table" and #pages > 0) then return end
    -- (the newest part first, or the first one the entry had no room for)
    local at = (tonumber(from) and from >= 1 and from <= #pages) and math.floor(from) or #pages
    self.reading = { title = title, pages = pages, foot = foot, npcs = npcs, at = at, total = total or #pages,
                     tag = tag }
    self.turned = 1
    W.Sound("page")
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
    self.turned = by < 0 and -1 or 1                               -- (the page comes in from the side it was turned to)
    W.Sound("page")
    self:Refresh()
end

local function Reading(show)
    for _, x in ipairs({ frame.readTitle, frame.readTag, frame.read, frame.readFoot, frame.readClick }) do
        if show then x:Show() else x:Hide() end
    end
end

-- A story's page inside the one panel: its words and the foot under them (the next part, smudged, and what is
-- still to do for it) drawn a little smaller where they are too tall, by W.FIT's steps; then the smudge is cut to
-- as many of its marks as there is room for (it shows that there is more, not how much)
W.SMUDGE_LEAST = 8
function W:FitReading(foot)
    local texts = { frame.read, frame.readFoot }
    local room = (self.panelTall or 0) - 2 * W.SP.pad - Tall(frame.readTitle, 0) - 2 - Tall(frame.readTag, 0) - 10
    local function Height()
        local f = Tall(frame.readFoot, 0)
        return Tall(frame.read, 0) + (f > 0 and f + 14 or 0)
    end
    self.readFit, self.readCut = 1, false
    for _, k in ipairs(W.FIT) do
        for _, fs in ipairs(texts) do Sized(fs, k) end
        self.readFit = k
        if Height() <= room then return end
    end
    foot = tostring(foot or "")
    local first, rest = foot:match("^([^\n]*)(.*)$")
    local marks = {}
    for mark in first:gmatch("%S+") do marks[#marks + 1] = mark end
    if rest == "" or #marks <= W.SMUDGE_LEAST then return end       -- (one paragraph, or a short one: nothing to cut)
    local low, high = W.SMUDGE_LEAST, #marks                       -- (the most marks that fit, by halves)
    while low < high do
        local mid = math.ceil((low + high) / 2)
        frame.readFoot:SetText(table.concat(marks, " ", 1, mid) .. rest)
        if Height() <= room then low = mid else high = mid - 1 end
    end
    frame.readFoot:SetText(table.concat(marks, " ", 1, low) .. rest)
    self.readCut = true
end

function W:DrawReading()
    local r = self.reading
    for _, row in ipairs(self.rows) do row:Hide() end
    frame.bigIcon:Hide()
    frame.iconEdge:Hide()
    for _, fs in ipairs({ frame.name, frame.tag, frame.aside, frame.facts, frame.whereHead, frame.where, frame.lore, frame.letters,
                          frame.count, frame.snippet }) do
        fs:SetText("")
    end
    frame.empty:Hide()
    frame.letterBand:Hide()
    frame.letterMark:Hide()
    self:Panels("one")
    self:PlaceCursor(false)
    self.entryKey = nil
    PlaceModel("side")
    Likeness(r.npcs and r.npcs[1], r.npcs)
    Plinth()
    frame.readTitle:SetText(r.title or "")
    frame.readTag:SetText(r.tag or "")                             -- (its kin, under its name; else an empty line)
    frame.read:SetText(W.ink.dim .. L["Part %d of %d of their story"]:format(r.at, r.total) .. "|r\n\n" .. r.pages[r.at])
    local foot = r.at == #r.pages and r.foot or ""
    frame.readFoot:SetText(foot)
    self:FitReading(foot)
    Reading(true)
    ns.Hints(frame.hint, { { "PADDUP", L["Page"], mouse = false },
        { nil, L["Click the page to turn it, right-click to go back"], pad = false }, { "PAD2", L["Back"] } }, W.Press)
    local turned = self.turned
    self.turned = nil
    if turned then self:TurnBody(turned) end
end

-- Does this page's list go by name (the letters along the top mean something)?
local function ByName(page)
    local S = Source(page)
    if S then return S.orders ~= nil and not W.byPrice and not (S.Ordered and not S.Ordered(W.filter)) end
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
    FitLine(frame.summary, (self.wide or WIDTH) - 2 * W.MARGIN)
    self:PlaceRows(ByName(self.page) and #self.list > 0)
    local ROWS = self.shown
    local n = #self.list
    self.index = ns.Clamp(self.index, 1, math.max(1, n))
    if self.index < self.top then self.top = self.index end
    if self.index > self.top + ROWS - 1 then self.top = self.index - ROWS + 1 end
    self.top = ns.Clamp(self.top, 1, math.max(1, n - ROWS + 1))
    if self.tabIcons then self:PlaceTabs() end                     -- (only the chosen page's tab has its name)
    for _, page in ipairs(W.PAGES) do
        local t = W.tabs[page]
        local on = page == self.page
        t.name:SetTextColor(unpack(on and W.ink.tabOn or W.ink.tab))
        if on then t.sel:Show() else t.sel:Hide() end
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
            local depth = tonumber(item.depth) or 0                 -- (a row under another: set in, as in a tree)
            if r.depth ~= depth then
                r.depth = depth
                r.icon:ClearAllPoints()
                r.icon:SetPoint("LEFT", r, "LEFT", 8 + W.INDENT * depth, 0)
            end
            local on = at == self.index
            r.name:SetText(item.name)
            r.name:SetTextColor(unpack(item.out and W.ink.muted or (on and W.ink.head or W.ink.text)))
            local words = RowWords(item)
            r.sub:SetText(words)
            local alone = words == nil or words == ""               -- (no line under it: the name on the middle)
            if alone ~= r.alone then
                r.alone = alone
                r.name:ClearAllPoints()
                if alone then r.name:SetPoint("LEFT", r.icon, "RIGHT", 10, 0)
                else r.name:SetPoint("BOTTOMLEFT", r.icon, "RIGHT", 10, 1) end
            end
            -- the chosen row: a quiet plate and a gilt mark along its edge, its name in gold, its icon larger
            -- (and over it the light that glides from row to row: W:PlaceCursor)
            if on then r.hl:Show(); r.bar:Show() else r.hl:Hide(); r.bar:Hide() end
            self:GrowIcon(i, r, on)
            r:Show()
            if self:Fresh(item) then
                r.pip:Show()
                self:Arrive(i, r, item)
            else
                r.pip:Hide()
            end
        else
            r.at = nil
            r:Hide()
        end
    end
    frame.count:SetText(n > ROWS and ("%d - %d / %d"):format(self.top, math.min(n, self.top + ROWS - 1), n) or "")
    local chosen = self.list[self.index]
    local facts, where, lore, head, icon, name, npc, cycle, detail
    if chosen then facts, where, lore, head, icon, name, npc, cycle, detail = Detail(chosen) end
    self.storyShown = nil
    self:Panels(facts and "split" or "one")
    -- a creature's entry: its portrait with the first lines under it, or the whole entry in words (RT turns it);
    -- anything else: the whole entry
    local body = { frame.facts, frame.whereHead, frame.where, frame.lore }
    self.hasLikeness = false
    if facts then
        frame.bigIcon:SetTexture(icon)
        frame.bigIcon:Show()
        frame.iconEdge:Show()
        frame.name:SetText(name or chosen.name)
        local tag = type(detail) == "table" and detail.tag or nil
        if tag == "<" .. tostring(name or chosen.name) .. ">" then tag = nil end   -- (a kin's own entry)
        frame.tag:SetText(tag or "")
        if tag then frame.tag:Show() else frame.tag:Hide() end
        local aside = type(detail) == "table" and detail.aside or nil
        frame.aside:ClearAllPoints()
        frame.aside:SetPoint("TOPLEFT", tag and frame.tag or frame.name, "BOTTOMLEFT", 0, tag and -1 or -3)
        frame.aside:SetText(aside or "")
        if aside then frame.aside:Show() else frame.aside:Hide() end
        self.hasLikeness = frame.model and (npc ~= nil or (type(cycle) == "table" and #cycle > 0)) or false
        local portrait = false
        if self.hasLikeness and not ns.db.guideDetails then
            PlaceModel("portrait")
            portrait = Likeness(npc, cycle)
        else
            Likeness(nil)
        end
        for _, fs in ipairs({ frame.facts, frame.where, frame.lore }) do fs:SetWidth(math.max(120, self.detailWide)) end
        frame.facts:SetText(facts)
        frame.whereHead:SetText(head or "")
        frame.where:SetText(where or "")
        frame.lore:SetText(lore or "")
        local story = type(detail) == "table" and type(detail.story) == "table" and #detail.story > 0
        self:FitEntry(lore, story or portrait)
        if not portrait then self:FitStory(detail) end
        for _, fs in ipairs(body) do if portrait then fs:Hide() else fs:Show() end end
        frame.snippet:SetText(portrait and Snippet(facts) or "")
        if portrait then frame.snippet:Show() else frame.snippet:Hide() end
        frame.empty:Hide()
    else
        frame.bigIcon:Hide()
        frame.iconEdge:Hide()
        Likeness(nil)
        frame.snippet:SetText("")
        frame.snippet:Hide()
        for _, fs in ipairs({ frame.name, frame.tag, frame.aside, frame.facts, frame.whereHead, frame.where, frame.lore }) do fs:SetText("") end
        local empty = L["Nothing to show here yet."]
        if self.page == "money" then empty = G.MoneyWords(unpriced)
        elseif S and S.Empty then empty = S.Empty(self.filter) or empty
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
    self:LetterButtons(strip)
    if strip ~= "" then frame.letterBand:Show() else frame.letterBand:Hide() end
    Plinth()
    -- what moved: a page turned comes in as one; else the light glides to the chosen row and, where another
    -- entry was chosen, it fades up
    local turned = self.turned
    self.turned = nil
    local key = chosen and (self.page .. ":" .. tostring(self.filter) .. ":" .. tostring(chosen.key or chosen.id or chosen.name)) or nil
    local other = key ~= self.entryKey
    self.entryKey = key
    self:MarkLetter(strip ~= "" and chosen and (chosen.name or ""):sub(1, 1):upper() or nil, not turned)
    self:MarkTab(turned ~= nil)
    self:PlaceCursor(not turned)
    if turned then self:TurnBody(turned)
    elseif other and key then self:TurnEntry() end
    ns.Hints(frame.hint, self:Hint(), W.Press)
end

-- A plate under the chosen letter along the top: placed by how wide the letters up to it are drawn
function W:MarkLetter(at, glide)
    local mark = frame.letterMark
    local b = at and at:byte()
    if not (b and b >= 65 and b <= 90) then
        ns.GlideSettle(W, "letter")
        mark:Hide()
        self.letterX = nil
        return
    end
    local upto = {}
    for c = 65, b do upto[#upto + 1] = string.char(c) end
    local function Wide(text)
        frame.measure:SetText(text)
        local ok, v = pcall(frame.measure.GetStringWidth, frame.measure)
        v = ok and ns.Plain(v)
        return type(v) == "number" and v or nil
    end
    local through, one = Wide(table.concat(upto, " ")), Wide(at)
    if not (through and one and through > 0) then mark:Hide(); self.letterX = nil; return end
    local to = through - one / 2
    local from = glide and self.letterX or to
    mark:SetSize(one + 8, Tall(frame.letters, 12) + 4)
    mark:Show()
    self:Move("letter", from ~= to and W.T.letter or 0, function(k)       -- (it glides along to the letter)
        local x = from + (to - from) * k
        self.letterX = x
        mark:ClearAllPoints()
        mark:SetPoint("CENTER", frame.letters, "LEFT", x, 0)
    end)
end

-- With a mouse the letters along the top are buttons: one laid over each letter that has an entry, placed as the
-- letters are drawn, with a controller as much as with a mouse.
function W:LetterButtons(strip)
    frame.letterClicks = frame.letterClicks or {}
    for _, b in ipairs(frame.letterClicks) do b:Hide() end
    if strip == "" then return end
    local function Wide(text)
        frame.measure:SetText(text)
        local ok, v = pcall(frame.measure.GetStringWidth, frame.measure)
        v = ok and ns.Plain(v)
        return (type(v) == "number" and v > 0) and v or 7 * #text
    end
    local first = {}
    for i = #(self.list or {}), 1, -1 do first[(self.list[i].name or ""):sub(1, 1):upper()] = i end
    local upto, n = {}, 0
    for c = 65, 90 do
        local letter = string.char(c)
        upto[#upto + 1] = letter
        if first[letter] then
            n = n + 1
            local b = frame.letterClicks[n]
            if not b then
                b = CreateFrame("Button", nil, frame.letters:GetParent())
                b.over = b:CreateTexture(nil, "BACKGROUND")
                b.over:SetAllPoints(b)
                b.over:SetColorTexture(1, 0.82, 0.3, 0.2)
                b.over:Hide()
                b:SetScript("OnEnter", ns.Protect(function(btn) btn.over:Show() end))
                b:SetScript("OnLeave", ns.Protect(function(btn) btn.over:Hide() end))
                b:SetScript("OnClick", ns.Protect(function(btn) W:Choose(btn.at) end))
                frame.letterClicks[n] = b
            end
            local one = Wide(letter)
            b.letter, b.at = letter, first[letter]
            b:ClearAllPoints()
            b:SetPoint("CENTER", frame.letters, "LEFT", Wide(table.concat(upto, " ")) - one / 2, 0)
            b:SetSize(one + 6, 18)
            b:Show()
        end
    end
end

-- A hint clicked with the mouse: what its button does (ns.Hints, PadIcons.lua)
function W.Press(key) W:Pad(key) end

-- The buttons and what they do here, along the foot. With the mouse a row and a page's tab are clicked, and
-- the rest are words to click (ns.Hints)
function W:Hint()
    local S = Source()
    local hint = { { "PADDUP", L["Choose"], mouse = false }, { "PADRSHOULDER", L["Page"], mouse = false } }
    local function Add(key, words) hint[#hint + 1] = { key, words } end
    -- (with the mouse the letters themselves are clicked: no "Letter" button)
    local function AddNext()
        Add("PADDRIGHT", self.byPrice and L["Further"] or L["Letter"])
        if not self.byPrice then hint[#hint].mouse = false end
    end
    if S then
        if S.orders and not (S.Ordered and not S.Ordered(self.filter)) then
            AddNext()
            Add("PAD4", self.byPrice and S.orders[1] or S.orders[2])
        end
        if S.filters then Add("PAD3", L["Show: %s"]:format(S.filters[W.NextFilter(self.page, self.filter)])) end
        local chosen = self.list[self.index]
        local verb = S.verb
        if type(verb) == "function" then verb = chosen and verb(chosen) end
        -- (a page whose rows differ says what A does with this one, or nothing where it has no use)
        if S.Verb and chosen then verb = S.Verb(chosen, self) end
        if S.Activate and chosen and verb then Add("PAD1", verb) end
        if S.Extra then Add("PAD4", S.Extra.words) end            -- (Y on a page that orders nothing: its own)
        if self:Turns() then Add("PADRTRIGGER", ns.db.guideDetails and L["Portrait"] or L["Details"]) end
        Add("PAD2", L["Close"])
        return hint
    end
    if self.page ~= "money" then
        AddNext()
        Add("PAD4", self.byPrice and L["By name"] or L["By price"])
        Add("PAD3", L["Show: %s"]:format(W.FILTERS[W.NextFilter(self.page, self.filter)]))
    end
    Add("PAD1", L["Farm list"])
    Add("PAD2", L["Close"])
    return hint
end

function W:Choose(at)
    self.index = at
    self:Refresh()
end

-- A row clicked: chosen; and on a page whose rows are things to do (Games), done at once
function W:Click(at)
    self:Choose(at)
    local S = Source()
    if S and S.click then self:Pad("PAD1") end
end

-- The mouse's wheel: the list moves three rows a notch (the chosen row stays on screen); in a story, its pages turn
function W:Wheel(delta)
    if self.reading then return self:TurnStory(delta > 0 and -1 or 1) end
    local n, rows = #(self.list or {}), self.shown or 1
    if n <= rows then return end
    self.top = ns.Clamp((self.top or 1) - delta * 3, 1, n - rows + 1)
    self.index = ns.Clamp(self.index or 1, self.top, self.top + rows - 1)
    self:Refresh()
end

-- To a page (and a place on it). Each page opens in its own order, showing everything.
-- (dir: the side the page comes in from, 1 the right, -1 the left; where none is given, the side its tab is on)
function W:Page(page, index, dir)
    if self.reading then                                           -- (a tab chosen while reading: the reading ends)
        self.reading = nil
        self.turned = -1
        if page == self.page and not index then return self:Refresh() end
    end
    if page == self.page and not index then return end
    if page ~= self.page then
        self.filter, self.byPrice = 1, false
        local from, to = 0, 0
        for i, p in ipairs(W.PAGES) do
            if p == self.page then from = i end
            if p == page then to = i end
        end
        self.turned = dir or (to < from and -1 or 1)
        if frame and frame:IsShown() then W.Sound("tab") end
    end
    self.page, self.index, self.top = page, index or 1, 1
    self:Refresh()
end

-- To a page at the entry with this key, or an item's number (the Recent page's A, and /cchud guide <a name>)
function W:Show(page, key, filter)
    self:Open()
    self.filter, self.byPrice = 1, false
    self:Page(page, 1)
    if filter and filter ~= self.filter then                       -- (a part of the page: the Fish page's views)
        self.filter = filter
        self:Refresh()
    end
    for i, row in ipairs(self.list) do
        if row.key == key or (row.key == nil and row.id == key) then self:Choose(i); return true end
    end
    return false
end

-- Does RT turn this entry between its portrait and its words? On the creature pages only: the Recent page, the one
-- the Field Guide opens on, leaves RT alone
function W:Turns()
    return self.hasLikeness and self.page ~= "journal" or false
end

-- The page before or after this one, round and round
function W:Turn(by)
    for i, page in ipairs(W.PAGES) do
        if page == self.page then
            self:Page(W.PAGES[(i - 1 + by) % #W.PAGES + 1], nil, by < 0 and -1 or 1)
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
            self.turned = -1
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
            if S.Activate and chosen and S.Activate(chosen, self) and frame:IsShown() then self:Refresh() end
        else
            self:Farm()
        end
    elseif button == "PAD3" then
        if (S and S.filters) or (not S and self.page ~= "money") then
            local to = W.NextFilter(self.page, self.filter)
            self.filter, self.index, self.top = to, (S and S.Start and S.Start(to)) or 1, 1
            if S and S.Ordered and not S.Ordered(to) then self.byPrice = false end
            self.turned = 0                                        -- (the list shown another way: it rises in)
            self:Refresh()
        end
    elseif button == "PAD4" then
        if (S and S.orders and not (S.Ordered and not S.Ordered(self.filter))) or (not S and self.page ~= "money") then
            self.byPrice, self.index, self.top = not self.byPrice, 1, 1
            self.turned = 0
            self:Refresh()
        elseif S and S.Extra then
            S.Extra.Run(self)
        end
    elseif button == "PADRTRIGGER" then                            -- a creature's portrait, or its whole entry
        if self:Turns() then
            ns.db.guideDetails = not ns.db.guideDetails
            self:Refresh()
        end
    elseif button == "PAD2" or button == "ESCAPE" then self:Close()
    else return false end
    return true
end

-- The gear: the HUD's options (GuideBasics.lua opens them, closing the Field Guide first)
function W.Options()
    if ns.GuideBasics then return ns.GuideBasics.OpenOptions(W) end
    return false
end

function W:Close()
    self.reading, self.cycle = nil, nil
    if frame and frame:IsShown() then W.Sound("close") end
    if frame then frame:Hide() end
    if self.keys then self.keys:Set(false) end
    self:Seen()
    Fishing()
end

function W:Open()
    if not frame then Build() end
    if frame:IsShown() then return end
    -- it always opens on the Recent page, at the newest (W:Show then turns to an entry it was asked for)
    self.page, self.index, self.top, self.filter, self.byPrice, self.reading = "journal", 1, 1, 1, false, nil
    -- what the journal learned since the Field Guide was last closed is new (the first time: nothing is)
    local J = ns.GuideJournal
    self.seenAt = tonumber(ns.db.guideSeenAt) or (J and J.Now and J.Now()) or nil
    self.arrived, self.arriving, self.opened = {}, 0, true
    self.entryKey, self.cursorY, self.letterX, self.markX, self.markW = nil, nil, nil, nil, nil
    frame:Show()
    self.keys:Set(true)
    ns.db.guideTold = true
    Fishing()
    self.turned = 0                                                -- (it opens with its page rising in)
    W.Sound("open")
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
BINDING_NAME_CCHUD_FIELDGUIDE = L["Field Guide"]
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
        ns.Say(L["The Field Guide has nothing by that name."])
        return
    end
    W:Toggle()
end, "/cchud guide", "open or close the Field Guide: the creatures you met, the places you walked, every fish, herb, ore and hide, where each is found and what it pays, and what is worth your time; with a piece of a name, it opens at that item, creature or place")

---------------------------------------------------------------------------
-- The way in: a Field Guide button in the game's menu, under its own buttons and the Reload one (World.lua's
-- W.Hang: a child of the menu, so the Gamepad UI's cursor reaches it). The guide can't be steered with the pad while
-- the menu holds the cursor, so the button closes the menu first the way the menu's own Return to Game button
-- does: it presses that button, through the game's secure button (type "click"), so the menu is closed by the
-- game's own code and none of ours runs in it. Then the guide opens (PostClick). The button is the game's to
-- protect, so it is moved and shown only out of a fight, and at the start of one it leaves the menu (the menu
-- never has a protected part of ours in a fight). If the Return to Game button isn't found, the guide opens over
-- the menu, as it did before.
---------------------------------------------------------------------------
W.MENU_GAP = 64               -- below the menu, as the Reload button is; under that button when it is there
local menuButton

-- The menu's own Return to Game button (read, never written): the one of its buttons that says so
function W.ReturnButton()
    local menu, words = _G.GameMenuFrame, rawget(_G, "RETURN_TO_GAME")
    if type(menu) ~= "table" or type(words) ~= "string" or not menu.GetChildren then return nil end
    local function Look(f, depth)
        for _, c in ipairs({ f:GetChildren() }) do
            if c ~= menuButton and c ~= rawget(_G, "ControllerCamHUD_ReloadButton") then
                local ok, text = pcall(function() return c.GetText and c:GetText() end)
                if ok and text == words and c.Click then return c end
                if depth < 2 then
                    local found = Look(c, depth + 1)
                    if found then return found end
                end
            end
        end
    end
    return Look(menu, 1)
end

local function MenuButton()
    if menuButton then return menuButton end
    local b = CreateFrame("Button", "ControllerCamHUD_GuideButton", UIParent,
        "SecureActionButtonTemplate, UIPanelButtonTemplate")
    b:SetSize(160, 26)
    b:SetText(L["Field Guide"])
    b:RegisterForClicks("AnyUp")
    b:SetScript("PostClick", ns.Protect(function()
        local menu = _G.GameMenuFrame
        W.menuClosed = not (menu and ns.ShownPlain(menu))
        ns.Note("Field Guide from the game's menu: the menu %s", W.menuClosed and "closed first" or "still up")
        if not InCombatLockdown() then W:Open() end
    end))
    b:Hide()
    menuButton, W.menuButton = b, b
    return b
end

function W:MenuButton()
    local menu = _G.GameMenuFrame
    if InCombatLockdown() then return end                    -- (the game's button: not touched in a fight)
    local want = ns.Guide and ns.Guide.active and menu and ns.ShownPlain(menu) and not (frame and frame:IsShown())
    local World = ns.World
    if want and World and World.Hang then
        local b = MenuButton()
        local reload = _G.ControllerCamHUD_ReloadButton
        local under = reload and reload:IsShown() and reload or nil
        local back = W.ReturnButton()
        if b:GetAttribute("clickbutton") ~= back then
            b:SetAttribute("type", back and "click" or nil)
            b:SetAttribute("clickbutton", back)
        end
        if not b:IsShown() or b.under ~= under or b:GetParent() ~= World.MenuParent() then
            World.Hang(b, true)
            b:ClearAllPoints()
            if under then b:SetPoint("TOP", under, "BOTTOM", 0, -6)
            else b:SetPoint("TOP", menu, "BOTTOM", 0, -W.MENU_GAP) end
            b.under = under
            b:Show()
            if b:GetParent() == menu then World.LookForGrowth(menu) end
        end
    elseif menuButton and menuButton:IsShown() then
        menuButton:Hide()
    end
end

-- A fight starting: the button leaves the menu while that is still allowed (PLAYER_REGEN_DISABLED comes just
-- before the lockdown), so the menu has nothing protected of ours in it during the fight
local fight = CreateFrame("Frame")
fight:RegisterEvent("PLAYER_REGEN_DISABLED")
fight:SetScript("OnEvent", ns.Protect(function()
    if menuButton then
        menuButton:Hide()
        menuButton:SetParent(UIParent)
    end
end))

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
    ns.Say(L["The Field Guide is in the game's menu. It lists fish, herbs, ore and hides, where each is found and what pays. You can also bind a key to it in the game's key bindings."])
end

ns.RegisterCheck(function(row, run, db)
    if not (run and db.fieldGuide) then row("the Field Guide is closed while it is off", not (frame and frame:IsShown())) end
end)

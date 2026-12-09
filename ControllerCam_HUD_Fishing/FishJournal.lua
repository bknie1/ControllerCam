-- ControllerCam HUD: the fish journal (the window).
-- /cchud journal, its key binding, or, with a fishing pole in your hands and no line out, the fishing game's
-- button (Y: FishGame.lua). Four pages:
--   * Fish: every kind you have landed: how many, your heaviest, where and when first, its best stars (Size,
--     Fight, Condition, Markings: FishLog.lua) and what you have learned of it. A fish's first lines come with
--     the first catch; two stars in a quality open that quality's lines (where it lives, how it is caught, how it
--     is cooked, what people say), and a line still closed says how it is opened.
--   * Waters: every place you have fished: how many, which kinds, and a few lines about the place.
--   * Tackle: the lures of the fishing game: what each changes, how it is earned, and A puts one to use. Under
--     them, how a catch earns its stars.
--   * Guild: your guild's fishing board (FishShare.lua): this week's, then each water's. On unless you leave
--     it; left, A on this page joins again, and the page says what joining sends.
-- With the controller: the d-pad chooses, the shoulder buttons (or left and right) turn the page, B closes. With
-- the mouse: point at a row, click a page's name. Those buttons are bound to the window while it is open
-- (ns.PadKeys), and A only on the Tackle page and on the Guild page before you join, where it has a use; every other button stays the game's, and so
-- does a fight.
-- The book itself is kept by FishLog.lua; the lines about fish and waters are in FishLore.lua.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local W = { page = "fish", index = 1, top = 1, rows = {}, list = {} }
ns.FishJournal = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD2", "ESCAPE" }
W.PAGES = { "fish", "waters", "tackle", "guild" }
W.TITLES = { fish = L["Fish"], waters = L["Waters"], tackle = L["Tackle"], guild = L["Guild"] }
local ROWS, ROW, TOP = 8, 36, 74
local WIDTH, HEIGHT, LIST = 760, 480, 300
local GOLD, GREY = "|cffffd24d", "|cff9aa3b5"

local frame

-- A hint clicked with the mouse: what its button does (ns.Hints, PadIcons.lua; a row is clicked itself)
function W.Press(key) W:Pad(key) end

local function Icon(id, icon)
    if icon then return icon end
    if id and C_Item and C_Item.GetItemIconByID then
        local ok, found = pcall(C_Item.GetItemIconByID, id)
        if ok and (type(found) == "number" or type(found) == "string") then return found end
    end
    return ns.media.bobber
end

---------------------------------------------------------------------------
-- What the pages list
---------------------------------------------------------------------------
-- Every kind landed: fish first, then the rest, each by name
function W.Fish()
    local out = {}
    for id, e in pairs(ns.FishLog.Log().fish) do out[#out + 1] = { id = id, e = e, name = e.name or ("item:" .. id) } end
    table.sort(out, function(a, b)
        if a.e.fish ~= b.e.fish then return a.e.fish end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return out
end

-- Every water fished, by name
function W.Waters()
    local out = {}
    for name, z in pairs(ns.FishLog.Log().zones) do
        local kinds = 0
        for _ in pairs(z.fish) do kinds = kinds + 1 end
        out[#out + 1] = { name = name, z = z, kinds = kinds }
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

-- The lures of the fishing game, in their order (none without the game's file)
function W.Tackle()
    local out, G = {}, ns.FishGame
    if not (G and G.LURES) then return out end
    local using = G.Lure()
    for _, key in ipairs(G.LURES) do
        local lure = G.LURE[key]
        out[#out + 1] = { key = key, lure = lure, name = lure.name, yours = G.Unlocked(key), using = key == using }
    end
    return out
end

-- A kind's best stars, all four in a line; and how many it has of the twelve
local function StarLine(e)
    local J, out = ns.FishLog, {}
    for _, k in ipairs(J.QUALITIES) do out[#out + 1] = J.QualityName(k) .. " " .. J.Stars(e.q and e.q[k] or 0) end
    return table.concat(out, "    ")
end
local function StarCount(e)
    local n = 0
    for _, k in ipairs(ns.FishLog.QUALITIES) do n = n + (e.q and e.q[k] or 0) end
    return n
end

-- The whole book in a line: how many landed, how many kinds, how many got away, and the heaviest
function W.Summary()
    local log = ns.FishLog.Log()
    local kinds, heavy, heaviest = 0, nil, nil
    for id, e in pairs(log.fish) do
        kinds = kinds + 1
        if e.best and (not heavy or e.best > heavy) then heavy, heaviest = e.best, e.name or ("item:" .. id) end
    end
    local text = L["%d landed, %d kinds, %d got away"]:format(log.total, kinds, log.away)
    if heavy then text = text .. "     " .. L["Heaviest: %s, %s"]:format(heaviest, ns.FishLog.Pounds(heavy)) end
    return text
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Build()
    frame = CreateFrame("Frame", "ControllerCamHUD_FishJournalWindow", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(0.03, 0.06, 0.1, 0.96)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" } }) do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], frame, side[1])
        t:SetPoint(side[2], frame, side[2])
        t:SetHeight(1)
        t:SetColorTexture(0.6, 0.84, 1, 0.6)
    end
    frame.float = frame:CreateTexture(nil, "ARTWORK")
    frame.float:SetTexture(ns.media.bobber)
    frame.float:SetSize(30, 30)
    frame.float:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -8)
    frame.title = ns.FontString(frame, 15, "LEFT")
    frame.title:SetPoint("LEFT", frame.float, "RIGHT", 6, 4)
    frame.title:SetText(L["Fish journal"])
    frame.summary = ns.FontString(frame, 9, "LEFT")
    frame.summary:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -3)
    frame.summary:SetTextColor(unpack(C.muted))
    -- the pages' names, top right; clicked with the mouse
    frame.tabs = {}
    local function Tab(page, text, anchor)
        local b = CreateFrame("Button", nil, frame)
        b.text = ns.FontString(b, 11, "RIGHT")
        b.text:SetPoint("RIGHT", b, "RIGHT", 0, 0)
        b.text:SetText(text)
        b:SetSize(80, 18)
        if anchor then b:SetPoint("RIGHT", anchor, "LEFT", -12, 0)
        else b:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -10) end
        b:SetScript("OnClick", ns.Protect(function() W:Page(page) end))
        frame.tabs[page] = b
        return b
    end
    frame.tabGuild = Tab("guild", W.TITLES.guild)
    frame.tabTackle = Tab("tackle", W.TITLES.tackle, frame.tabGuild)
    frame.tabWaters = Tab("waters", W.TITLES.waters, frame.tabTackle)
    frame.tabFish = Tab("fish", W.TITLES.fish, frame.tabWaters)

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

    -- the chosen one, beside the list
    local x = LIST + 28
    frame.bigIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.bigIcon:SetSize(48, 48)
    frame.bigIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -TOP)
    frame.bigIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.name = ns.FontString(frame, 13, "LEFT")
    frame.name:SetPoint("TOPLEFT", frame.bigIcon, "TOPRIGHT", 10, -4)
    frame.name:SetWidth(WIDTH - x - 80)
    frame.facts = ns.FontString(frame, 10, "LEFT")
    frame.facts:SetPoint("TOPLEFT", frame.bigIcon, "BOTTOMLEFT", 0, -12)
    frame.facts:SetWidth(WIDTH - x - 18)
    if frame.facts.SetSpacing then frame.facts:SetSpacing(4) end
    frame.stars = ns.FontString(frame, 10, "LEFT")              -- a fish's best stars, between facts and lines
    frame.stars:SetPoint("TOPLEFT", frame.facts, "BOTTOMLEFT", 0, -8)
    frame.stars:SetWidth(WIDTH - x - 18)
    frame.stars:SetTextColor(unpack(C.muted))
    frame.lore = ns.FontString(frame, 10, "LEFT")
    frame.lore:SetWidth(WIDTH - x - 18)
    frame.lore:SetTextColor(0.78, 0.88, 1)
    if frame.lore.SetSpacing then frame.lore:SetSpacing(4) end
    for _, fs in ipairs({ frame.name, frame.facts, frame.stars, frame.lore }) do
        if fs.SetWordWrap then fs:SetWordWrap(true) end
        if fs.SetJustifyV then fs:SetJustifyV("TOP") end
    end
    frame.empty = ns.FontString(frame, 11, "CENTER")
    frame.empty:SetPoint("CENTER", frame, "CENTER", 0, 0)
    frame.empty:SetTextColor(unpack(C.muted))
    frame.empty:SetText(L["Nothing landed yet. Take a pole to the water."])
    frame.hint = ns.FontString(frame, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 8)
    frame.hint:SetTextColor(unpack(C.muted))

    W.keys = ns.PadKeys("Journal", W.KEYS, function(key) W:Pad(key) end, function() frame:Hide() end)
    -- (A is taken only where it has a use: on the Tackle page, to put a lure to use)
    W.pick = ns.PadKeys("JournalPick", { "PAD1" }, function(key) W:Pad(key) end)
    frame:SetScript("OnHide", ns.Protect(function()
        W.keys:Set(false)
        W.pick:Set(false)
        if ns.Fishing and ns.Fishing.active then ns.Fishing:Bind() end      -- (its buttons are fishing's again)
    end))
    -- (Escape is one of its keys while it is open. It is not put on the game's list of windows that Escape
    -- closes: the game goes through that list with its own code, and an entry of ours spoils the run.)
    frame:Hide()
    W.frame = frame
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
-- How a catch earns its stars, under the lures: each in a line, with what helps
function W.Rules()
    return GOLD .. L["How a catch earns its stars"] .. "|r\n"
        .. L["Size is the weight against the usual for its kind. A curious fish weighs more, so keep the meter full."] .. "\n"
        .. L["Fight is how much of the line's time your lure stayed beside the fish."] .. "\n"
        .. L["Condition is your catches in a row with none getting away. Three in a row earn two stars, six earn three."] .. "\n"
        .. L["Markings are luck. A curious fish betters the odds."] .. "\n"
        .. GREY .. L["Fight and Condition are earned in the fishing game. Without it a catch has one star in each."] .. "|r"
end

local function Detail(item)
    local J = ns.FishLog
    if W.page == "guild" then return ns.FishShare.Detail(item) end
    if W.page == "tackle" then
        local G, lure = ns.FishGame, item.lure
        local state
        if item.using then state = GOLD .. L["In use"] .. "|r"
        elseif item.yours then state = L["Yours. %s puts it to use."]:format(ns.KeyText and ns.KeyText("PAD1") or "A")
        else state = GREY .. (G.Earned(item.key) or "") .. "|r" end
        if not ns.db.fishGame then
            state = state .. "\n" .. GREY .. L["The lures are for the fishing game, which is off (/cchud fishgame on)."] .. "|r"
        end
        return Icon(lure.icon), lure.name, lure.does .. "\n" .. state, W.Rules()
    end
    if W.page == "fish" then
        local e = item.e
        local facts = { L["Landed: %d"]:format(e.n) }
        if e.best then facts[#facts + 1] = L["Heaviest: %s, at %s"]:format(J.Pounds(e.best), e.bestAt or "?") end
        if e.firstAt then
            facts[#facts + 1] = L["First landed: %s"]:format(e.firstAt) .. (e.first and ("  (" .. e.first .. ")") or "")
        end
        if J.Mastered(e) then facts[#facts + 1] = GOLD .. L["You know this fish fully, with three stars in all four."] .. "|r" end
        return Icon(item.id, e.icon), item.name, table.concat(facts, "\n"), (ns.FishLore.Story(item.id, e, GOLD, GREY)),
            e.fish and StarLine(e) or nil
    end
    local z = item.z
    local facts = { L["Landed here: %d"]:format(z.n), L["Kinds found here: %d"]:format(item.kinds) }
    local names, log = {}, J.Log()
    for id in pairs(z.fish) do names[#names + 1] = (log.fish[id] and log.fish[id].name) or ("item:" .. id) end
    table.sort(names)
    while #names > 8 do table.remove(names) end
    if #names > 0 then facts[#facts + 1] = table.concat(names, ", ") end
    return ns.media.bobber, item.name, table.concat(facts, "\n"), z.map and ns.FishLore.waters[z.map]
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local J = ns.FishLog
    self.list = (self.page == "fish" and W.Fish()) or (self.page == "tackle" and W.Tackle())
        or (self.page == "guild" and ns.FishShare.Rows()) or W.Waters()
    local n = #self.list
    self.index = ns.Clamp(self.index, 1, math.max(1, n))
    if self.index < self.top then self.top = self.index end
    if self.index > self.top + ROWS - 1 then self.top = self.index - ROWS + 1 end
    self.top = ns.Clamp(self.top, 1, math.max(1, n - ROWS + 1))
    frame.summary:SetText(W.Summary())
    for page, tab in pairs(frame.tabs) do
        tab.text:SetTextColor(unpack(self.page == page and C.text or C.muted))
    end
    local joining = self.page == "guild" and ns.FishShare.CanJoin()
    W.pick:Set(self.page == "tackle" or joining)           -- (A: only where it puts a lure to use, or joins)
    for i, r in ipairs(self.rows) do
        local at = self.top + i - 1
        local item = self.list[at]
        if item then
            r.at = at
            r.name:SetText(item.name)
            if self.page == "fish" then
                r.icon:SetTexture(Icon(item.id, item.e.icon))
                local sub = item.e.best and ("x%d     %s"):format(item.e.n, J.Pounds(item.e.best)) or ("x%d"):format(item.e.n)
                if item.e.fish then                          -- (its stars so far, of the twelve)
                    sub = sub .. ("     |T%s:0|t %d / %d"):format(J.STAR, StarCount(item.e), #J.QUALITIES * J.FULL)
                end
                r.sub:SetText(sub)
            elseif self.page == "guild" then
                r.icon:SetTexture(ns.media.bobber)
                r.sub:SetText(item.sub or "")
            elseif self.page == "tackle" then
                r.icon:SetTexture(Icon(item.lure.icon))
                r.sub:SetText((item.using and L["In use"]) or (item.yours and L["Yours"]) or L["Not yours yet"])
            else
                r.icon:SetTexture(ns.media.bobber)
                r.sub:SetText(("x%d"):format(item.z.n))
            end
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
        local icon, name, facts, lore, stars = Detail(chosen)
        frame.bigIcon:SetTexture(icon)
        frame.bigIcon:Show()
        frame.name:SetText(name)
        frame.facts:SetText(facts)
        frame.stars:SetText(stars or "")
        frame.lore:ClearAllPoints()                          -- (under the stars where there are some)
        frame.lore:SetPoint("TOPLEFT", stars and frame.stars or frame.facts, "BOTTOMLEFT", 0, -12)
        frame.lore:SetText(lore or "")
        frame.empty:Hide()
    else
        frame.bigIcon:Hide()
        frame.name:SetText("")
        frame.facts:SetText("")
        frame.stars:SetText("")
        frame.lore:SetText("")
        frame.empty:Show()
    end
    local hints = { { "PADDUP", L["Choose"], mouse = false } }
    if self.page == "tackle" and chosen and chosen.yours and not chosen.using then
        hints[#hints + 1] = { "PAD1", L["Use this lure"] }
    elseif joining then
        hints[#hints + 1] = { "PAD1", L["Join your guild's board"] }
    end
    hints[#hints + 1] = { "PADRSHOULDER", W.TITLES[W.Next(self.page, 1)] }
    hints[#hints + 1] = { "PAD2", L["Close"] }
    ns.Hints(frame.hint, hints, W.Press)
    if ns.Narrative then ns.Narrative.Journal() end               -- (you, leafing through it)
end

function W:Choose(at)
    self.index = at
    self:Refresh()
end

-- The page after this one (by: 1) or before it (-1), round and round
function W.Next(page, by)
    local at = 1
    for i, p in ipairs(W.PAGES) do if p == page then at = i end end
    return W.PAGES[(at - 1 + by) % #W.PAGES + 1]
end

function W:Page(page)
    if page == self.page then return end
    self.page, self.index, self.top = page, 1, 1
    if page == "guild" then ns.FishShare.Opened() end       -- (what does the guild know? now and then)
    if page == "tackle" then                                -- (it opens at the lure in use)
        for i, item in ipairs(W.Tackle()) do
            if item.using then self.index = i end
        end
    end
    self:Refresh()
end

-- A on the Tackle page: the chosen lure, if it is yours, is the one in use from now on. On the Guild page, before
-- you have joined: join your guild's fishing board.
function W:Use()
    if self.page == "guild" then
        if not ns.FishShare.CanJoin() then return false end
        ns.FishShare.Join(true)
        ns.Note("fish journal: joined the guild's fishing board")
        return true
    end
    local item = self.page == "tackle" and self.list[self.index]
    if not (item and ns.FishGame and ns.FishGame.Choose(item.key)) then return false end
    ns.Note("fish journal: the lure in use is %s", item.key)
    self:Refresh()
    return true
end

function W:Pad(button)
    if not (frame and frame:IsShown()) then return false end
    if button == "PADDUP" then self:Choose(self.index - 1)
    elseif button == "PADDDOWN" then self:Choose(self.index + 1)
    elseif button == "PADDLEFT" or button == "PADLSHOULDER" then self:Page(W.Next(self.page, -1))
    elseif button == "PADDRIGHT" or button == "PADRSHOULDER" then self:Page(W.Next(self.page, 1))
    elseif button == "PAD1" then return self:Use()
    elseif button == "PAD2" or button == "ESCAPE" then self:Close()
    else return false end
    return true
end

function W:Close()
    if frame then frame:Hide() end
    if self.keys then self.keys:Set(false) end
    if self.pick then self.pick:Set(false) end
    if ns.Fishing and ns.Fishing.active then ns.Fishing:Bind() end   -- (X and B are fishing's again at once)
end

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    frame:Show()
    self.keys:Set(true)
    if ns.Fishing and ns.Fishing.active then ns.Fishing:Bind() end   -- (X and B are the window's while it is open)
    self:Refresh()
    return true
end

function ControllerCamHUD_FishJournal() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_FISHJOURNAL = L["Fish journal"]
ns.RegisterCommand("journal", function() W:Toggle() end, "/cchud journal",
    "open or close your fish journal: every kind you have landed, your heaviest of each and its best stars, what you have learned of it, the waters you have fished, and the lures of the fishing game")

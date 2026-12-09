-- ControllerCam HUD: the card duel (the window). /cchud duel, or its key binding.
-- Across the top, the other player: their Stronghold, block, how many cards they hold, their draw pile and
-- discards, and their banners in play. In the middle, the card just played and what it did, whose turn it is and
-- the seconds left. Below, your own side, and your hand along the bottom. With the controller: left and right on
-- the d-pad pick a card, A plays it, X ends your turn, Y leaves the table (during a match, that gives it up), B
-- closes the window (the match goes on: a turn you do not take ends by itself). With the mouse: click a card to
-- pick it, click it again to play it, or click the words at the bottom. Left, right and B are bound to the window
-- while it is open, A, X and Y only while they have a use (ns.PadKeys); a fight closes it and gives every button
-- back.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors
local K, T, D = ns.Cards, ns.Table, ns.Duel

local W = { hand = {} }
ns.DuelWindow = W

W.KEYS = { "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
local WIDTH, HEIGHT = 760, 480
local CARD_W, CARD_H = 100, 136
local GOLD = "|cffffd24d"
local BAR_W = 220

local frame

local function Now() return GetTime and GetTime() or 0 end

function W.Press(key) W:Pad(key) end

local function ClassColour(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return c and { c.r, c.g, c.b } or nil
end

local function ClassName(class)
    local names = LOCALIZED_CLASS_NAMES_MALE
    return names and class and names[class] or (class and (class:sub(1, 1) .. class:sub(2):lower())) or ""
end

-- A card of a deck, as the face draws it
function W.Info(key, class)
    local c = D.CARDS[key]
    if not c then return nil end
    return { name = D.Name(key), cost = c.cost, text = D.Text(key), icon = D.Icon(key),
             colour = (key ~= "strike" and key ~= "guard") and ClassColour(class) or nil }
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Side(top)
    local s = {}
    s.name = ns.FontString(frame, 12, "LEFT")
    s.name:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, top)
    s.barBack = frame:CreateTexture(nil, "BORDER")
    s.barBack:SetSize(BAR_W, 8)
    s.barBack:SetPoint("TOPLEFT", s.name, "BOTTOMLEFT", 0, -5)
    s.barBack:SetColorTexture(0.2, 0.06, 0.05, 1)
    s.bar = frame:CreateTexture(nil, "ARTWORK")
    s.bar:SetHeight(8)
    s.bar:SetPoint("TOPLEFT", s.barBack, "TOPLEFT")
    s.bar:SetColorTexture(0.25, 0.75, 0.3, 1)
    s.line = ns.FontString(frame, 11, "LEFT")
    s.line:SetPoint("TOPLEFT", s.barBack, "BOTTOMLEFT", 0, -5)
    s.piles = ns.FontString(frame, 9, "LEFT")
    s.piles:SetPoint("TOPLEFT", s.line, "BOTTOMLEFT", 0, -3)
    s.piles:SetTextColor(unpack(C.muted))
    s.banners = ns.FontString(frame, 10, "RIGHT")
    s.banners:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, top - 2)
    s.banners:SetWidth(360)
    return s
end

local function Build()
    frame = CreateFrame("Frame", "ControllerCamHUD_DuelWindow", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(0.04, 0.06, 0.08, 0.96)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" } }) do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], frame, side[1])
        t:SetPoint(side[2], frame, side[2])
        t:SetHeight(1)
        t:SetColorTexture(0.95, 0.8, 0.4, 0.6)
    end
    frame.title = ns.FontString(frame, 15, "LEFT")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -10)
    frame.title:SetText(L["Card duel"])
    frame.sub = ns.FontString(frame, 9, "LEFT")
    frame.sub:SetPoint("LEFT", frame.title, "RIGHT", 10, -1)
    frame.sub:SetTextColor(unpack(C.muted))

    W.them = Side(-38)

    -- the middle: the card just played, what it did, whose turn
    frame.field = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.field:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -112)
    frame.field:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -112)
    frame.field:SetHeight(128)
    frame.field:SetColorTexture(0.12, 0.09, 0.06, 0.95)
    W.played = K.NewPlayCard(frame, 82, 112)
    W.played:SetPoint("TOPLEFT", frame, "TOPLEFT", 30, -120)
    frame.last = ns.FontString(frame, 12, "LEFT")
    frame.last:SetPoint("TOPLEFT", frame, "TOPLEFT", 130, -128)
    frame.last:SetWidth(WIDTH - 160)
    frame.status = ns.FontString(frame, 11, "LEFT")
    frame.status:SetPoint("TOPLEFT", frame.last, "BOTTOMLEFT", 0, -10)
    frame.status:SetWidth(WIDTH - 160)
    if frame.status.SetWordWrap then frame.status:SetWordWrap(true) end
    frame.turn = ns.FontString(frame, 11, "LEFT")
    frame.turn:SetPoint("TOPLEFT", frame.status, "BOTTOMLEFT", 0, -10)
    frame.fair = ns.FontString(frame, 8, "RIGHT")
    frame.fair:SetPoint("BOTTOMRIGHT", frame.field, "BOTTOMRIGHT", -8, 6)
    frame.fair:SetTextColor(unpack(C.muted))

    W.mine = Side(-248)
    frame.why = ns.FontString(frame, 9, "RIGHT")
    frame.why:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -282)
    frame.why:SetWidth(360)
    frame.why:SetTextColor(1, 0.55, 0.4)

    -- your hand
    local across = (D.HAND + 1) * (CARD_W + 8) - 8
    for i = 1, D.HAND + 1 do
        local c = K.NewPlayCard(frame, CARD_W, CARD_H)
        c.x = (WIDTH - across) / 2 + (i - 1) * (CARD_W + 8)
        c:SetPoint("TOPLEFT", frame, "TOPLEFT", c.x, -310)
        c.slot = i
        c:EnableMouse(true)
        c:SetScript("OnMouseUp", ns.Protect(function() W:Click(i) end))
        c.lit = c:CreateTexture(nil, "OVERLAY")
        c.lit:SetPoint("TOPLEFT", c, "BOTTOMLEFT", 0, -2)
        c.lit:SetPoint("TOPRIGHT", c, "BOTTOMRIGHT", 0, -2)
        c.lit:SetHeight(3)
        c.lit:SetColorTexture(1, 0.82, 0.3, 1)
        c.lit:Hide()
        W.hand[i] = c
    end
    frame.hint = ns.FontString(frame, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 10)
    frame.hint:SetTextColor(unpack(C.muted))

    W.keys = ns.PadKeys("Duel", W.KEYS, function(key) W:Pad(key) end, function() frame:Hide() end)
    W.act = {}                                            -- (each of A, X and Y bound only while it has a use)
    for which, key in pairs(W.ACT) do
        W.act[which] = ns.PadKeys("Duel" .. which:upper(), { key }, function(k) W:Pad(k) end)
    end
    frame:SetScript("OnHide", ns.Protect(function()
        W.keys:Set(false)
        for _, k in pairs(W.act) do k:Set(false) end
    end))
    local wait = 0
    frame:SetScript("OnUpdate", ns.Protect(function(_, dt)        -- (the turn's seconds count down)
        wait = wait - (dt or 0)
        if wait > 0 then return end
        wait = 0.5
        W:Clock()
    end))
    frame:Hide()
    W.frame = frame
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
function W.Left(v)
    if not (v and v.phase == "play") then return nil end
    return math.max(0, math.floor(v.left - (Now() - v.at) + 0.5))
end

function W:Clock()
    if not (frame and frame:IsShown()) then return end
    local v = D.view
    local left = W.Left(v)
    if not (left and v.f) then frame.turn:SetText(""); return end
    local t = T.Seen(D.GAME)
    if D.MyTurn() then
        frame.turn:SetText(GOLD .. L["Your turn: %d energy, %d s"]:format(v.f.sides[D.MySeat()].energy, left) .. "|r")
    else
        frame.turn:SetText(L["%s's turn, %d s"]:format(t and t.seats[v.f.toAct] or "?", left))
    end
end

local WHY = {
    energy = L["Not enough energy for this card."],
    first = L["The defender plays no attacks on the first turn."],
    opener = L["Only as the first card of your turn."],
    health = L["Your Stronghold is too low for this card."],
}

local function ShowSide(s, side, name, class, mine)
    s.name:SetText(name or "")
    local colour = ClassColour(class)
    if colour then s.name:SetTextColor(colour[1], colour[2], colour[3]) else s.name:SetTextColor(1, 1, 1) end
    if not side then
        s.barBack:Hide(); s.bar:Hide()
        s.line:SetText(name and ClassName(class) or "")
        s.piles:SetText("")
        s.banners:SetText("")
        return
    end
    s.barBack:Show()
    local share = math.max(0, math.min(1, side.health / D.HEALTH))
    if share > 0 then s.bar:SetWidth(BAR_W * share); s.bar:Show() else s.bar:Hide() end
    local parts = { L["Stronghold %d"]:format(math.max(0, side.health)) }
    if side.block > 0 then parts[#parts + 1] = L["Block %d"]:format(side.block) end
    if mine then parts[#parts + 1] = L["Energy %d of %d"]:format(side.energy, D.ENERGY) end
    s.line:SetText(table.concat(parts, "    "))
    s.piles:SetText(L["Hand %d, draw pile %d, discards %d"]:format(#side.hand, #side.draw, #side.discard))
    local names = {}
    for _, place in ipairs(side.banners) do names[#names + 1] = D.Name(side.deck[place]) end
    s.banners:SetText(#names > 0 and L["In play: %s"]:format(table.concat(names, ", ")) or "")
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local t, v = T.Seen(D.GAME), D.view
    local names = t and t.seats or {}
    if v and t and v.host ~= t.host then v = nil end
    local f = v and v.f
    local me = D.MySeat()
    local mine, theirs = me or 2, me and (3 - me) or 1
    local status = ""
    if not (ns.Comm and ns.Comm.GroupChannel()) then
        status = L["The card duel is played with your party. Join a party, then open a table here."]
    elseif not t then
        status = L["No duel table is open in your party. A opens one: your party is told, and the first to sit down plays you."]
    elseif T.at ~= t then
        status = L["%s's table: %s. A sits you down."]:format(t.host, table.concat(names, ", "))
    elseif not v or v.phase == "wait" then
        if D.Hosting() then
            status = #names >= 2 and L["A starts the match."] or L["Waiting for your party to sit down."]
        else
            status = L["Waiting for %s to start the match."]:format(t.host)
        end
    elseif v.phase == "seal" then
        status = L["Sealing both decks."]
    elseif v.phase == "play" and f then
        if D.MyTurn() and f.turn == 1 then status = L["You defend first: no attacks on this turn."]
        elseif f.turn == 1 then status = L["%s defends first: no attacks on this turn."]:format(names[f.toAct] or "?") end
    elseif v.phase == "over" then
        local how, who = v.ended:match("^(%a)(%d?)$")
        who = tonumber(who)
        if how == "t" then status = L["The match ends even."]
        elseif how == "f" and who then
            status = L["%s wins: %s gave up."]:format(names[who] or "?", names[3 - who] or "?")
        elseif who then status = L["%s wins the match."]:format(names[who] or "?") end
    end
    frame.status:SetText(status)
    local sub = t and L["%s's table"]:format(t.host) or ""
    if t and v and v.match > 0 and f then sub = sub .. ", " .. L["match %d, turn %d"]:format(v.match, f.turn) end
    frame.sub:SetText(sub)

    -- the two sides (a spectator sees the host's side as its own)
    ShowSide(W.them, f and f.sides[theirs], names[theirs], v and v.classes[theirs], false)
    ShowSide(W.mine, f and f.sides[mine], names[mine], v and v.classes[mine], me ~= nil)

    -- the card just played
    local last = f and f.last
    if last then
        K.PaintPlay(W.played, W.Info(last.key, v.classes[last.who]))
        local did = {}
        if last.attack > 0 then did[#did + 1] = L["%d attack"]:format(last.attack) end
        if last.block > 0 then did[#did + 1] = L["%d block"]:format(last.block) end
        local text = L["%s plays %s"]:format(names[last.who] or "?", D.Name(last.key))
        frame.last:SetText(#did > 0 and (text .. ": " .. table.concat(did, ", ")) or text)
    else
        K.PaintPlay(W.played, nil)
        frame.last:SetText("")
    end
    local fair = D.fair
    frame.fair:SetText(fair and v and fair.match == v.match and (fair.ok
        and L["Match %d: every play matched the sealed decks"]:format(fair.match)
        or ("|cffff5555" .. L["Match %d: the plays did not match the sealed decks"]:format(fair.match) .. "|r")) or "")

    -- your hand
    local hand = D.Hand()
    local picked = D.Picked()
    local side = f and me and f.sides[me]
    local why = ""
    for i, c in ipairs(W.hand) do
        local place = hand[i]
        if place and side then
            K.PaintPlay(c, W.Info(side.deck[place], v.classes[me]))
            local ok, reason = D.CanPlay(f, me, place)
            local up = D.MyTurn() and place == picked
            c:SetAlpha((ok or not D.MyTurn()) and 1 or 0.5)
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", frame, "TOPLEFT", c.x, up and -300 or -310)
            if up then
                c.lit:Show()
                if not ok and WHY[reason] then why = WHY[reason] end
            else
                c.lit:Hide()
            end
        else
            K.PaintPlay(c, nil)
            c.lit:Hide()
        end
    end
    frame.why:SetText(why)
    frame.turn:SetText("")
    W:Clock()

    -- what the buttons do
    local choices = D.Choices()
    local hints = {}
    if D.MyTurn() and #hand > 1 then hints[#hints + 1] = { "PADDLEFT", L["Pick a card"], mouse = false } end
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then hints[#hints + 1] = { "PAD3", choices.x[1] } end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    hints[#hints + 1] = { "PAD2", L["Close"] }
    ns.Hints(frame.hint, hints, W.Press)
    for which, k in pairs(W.act) do k:Set(choices[which] ~= nil) end
end

---------------------------------------------------------------------------
-- The buttons
---------------------------------------------------------------------------
function W:Pad(key)
    if not (frame and frame:IsShown()) then return false end
    local choices = D.Choices()
    local pick = (key == "PAD1" and choices.a) or (key == "PAD3" and choices.x) or (key == "PAD4" and choices.y)
    if pick then
        pick[2]()
    elseif key == "PADDLEFT" then D.Move(-1)
    elseif key == "PADDRIGHT" then D.Move(1)
    elseif key == "PAD2" or key == "ESCAPE" then
        self:Close()
        return true
    else
        return false
    end
    self:Refresh()
    return true
end

-- A card clicked: picked, or played if it was picked already
function W:Click(slot)
    if not D.MyTurn() or not D.Hand()[slot] then return end
    if D.pick == slot then
        local choices = D.Choices()
        if choices.a then choices.a[2]() end
    else
        D.pick = slot
    end
    self:Refresh()
end

function W:Close()
    if frame then frame:Hide() end
    if self.keys then self.keys:Set(false) end
    for _, k in pairs(self.act or {}) do k:Set(false) end
end

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    frame:Show()
    self.keys:Set(true)
    T.Ask()                                               -- (a table opened before you came)
    self:Refresh()
    return true
end

D.Refresh = function() W:Refresh() end
D.Shown = function() return frame ~= nil and frame:IsShown() end
local before = T.onChange                                 -- (the poker window listens too)
T.onChange = function()
    if before then before() end
    W:Refresh()
end

function ControllerCamHUD_Duel() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_DUEL = L["Card duel"]
ns.RegisterCommand("duel", function() W:Toggle() end, "/cchud duel",
    "open or close the card duel: two players of your party, each with a deck of ten cards, take turns to bring down the other's Stronghold. Open a table and your party is told; the first to sit down plays you")

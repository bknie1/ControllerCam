-- ControllerCam HUD: the card duel (the window). /cchud duel, or its key binding.
-- Across the top, the other player: their Stronghold, block, how many cards they hold, their draw pile and
-- discards, and their banners in play. In the middle, the card just played and what it did (the dice it rolled,
-- the card a Pickpocket took), whose turn it is and the seconds left. Below, your own side, and along the bottom a
-- row of cards: your hand while you play, the pool while you draft, and your collection between matches (the cards
-- you earned, and the ones still to earn, with how).
-- With the controller: left and right on the d-pad pick a card; A plays it, takes it in the draft, or starts what
-- the line at the bottom says (practice against the training dummy, open a table, sit down, start the match);
-- X ends your turn, or brings the picked card to the draft (or leaves it at home); Y leaves (during a match, that
-- gives it up), or starts a practice; B closes the window (a match at a table goes on: a turn you do not take ends
-- by itself). With the mouse: click a card to pick it, click it again to play or take it, or click the words at
-- the bottom. Left, right and B are bound to the window while it is open, A, X and Y only while they have a use
-- (ns.PadKeys); a fight closes it and gives every button back.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors
local K, T, D = ns.Cards, ns.Table, ns.Duel

local W = { row = {} }
ns.DuelWindow = W

W.KEYS = { "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
W.SHOWN = 6             -- cards in the row at once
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

-- Creature cards in their set's colour; class cards in the class's; starter cards grey
local SET_COLOURS = {
    pack = { 0.55, 0.38, 0.2 }, dragon = { 0.75, 0.2, 0.15 }, demon = { 0.5, 0.2, 0.6 }, elemental = { 0.2, 0.55, 0.8 },
    giant = { 0.45, 0.42, 0.38 }, scourge = { 0.25, 0.45, 0.9 }, bandit = { 0.6, 0.15, 0.15 },
    murloc = { 0.15, 0.6, 0.5 }, goblin = { 0.85, 0.25, 0.15 },
}

-- A card, as the face draws it
function W.Info(key, class)
    local c = D.CARDS[key]
    if not c then return nil end
    local set = D.SET_OF[key]
    local colour = set and SET_COLOURS[set.key] or ((key ~= "strike" and key ~= "guard") and ClassColour(class) or nil)
    return { name = D.Name(key), cost = c.cost, text = D.Text(key), icon = D.Icon(key), colour = colour }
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
    frame.why:SetWidth(420)
    frame.why:SetTextColor(1, 0.55, 0.4)

    -- the row of cards
    local across = W.SHOWN * (CARD_W + 8) - 8
    for i = 1, W.SHOWN do
        local c = K.NewPlayCard(frame, CARD_W, CARD_H)
        c.x = (WIDTH - across) / 2 + (i - 1) * (CARD_W + 8)
        c:SetPoint("TOPLEFT", frame, "TOPLEFT", c.x, -310)
        c:EnableMouse(true)
        c:SetScript("OnMouseUp", ns.Protect(function() W:Click(i) end))
        c.lit = c:CreateTexture(nil, "OVERLAY")
        c.lit:SetPoint("TOPLEFT", c, "BOTTOMLEFT", 0, -2)
        c.lit:SetPoint("TOPRIGHT", c, "BOTTOMRIGHT", 0, -2)
        c.lit:SetHeight(3)
        c.lit:SetColorTexture(1, 0.82, 0.3, 1)
        c.lit:Hide()
        c.tag = ns.FontString(c, 8, "CENTER")              -- (whose it is, in the draft; brought, at home)
        c.tag:SetPoint("BOTTOM", c, "BOTTOM", 0, 5)
        c.tag:SetWidth(CARD_W - 8)
        W.row[i] = c
    end
    frame.more = ns.FontString(frame, 9, "CENTER")
    frame.more:SetPoint("TOP", frame, "TOP", 0, -452)
    frame.more:SetTextColor(unpack(C.muted))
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
    if not (v and (v.phase == "play" or v.phase == "draft")) then return nil end
    return math.max(0, math.floor(v.left - (Now() - v.at) + 0.5))
end

function W:Clock()
    if not (frame and frame:IsShown()) then return end
    local v = D.view
    local left = W.Left(v)
    if not (left and v.f) or D.practice then frame.turn:SetText(""); return end
    local t = D.Table()
    local names = t and t.seats or {}
    if v.phase == "draft" then
        frame.turn:SetText(D.MyPick() and (GOLD .. L["Your pick, %d s"]:format(left) .. "|r")
            or L["%s picks, %d s"]:format(names[v.f.draft.next] or "?", left))
    elseif D.MyTurn() then
        frame.turn:SetText(GOLD .. L["Your turn: %d energy, %d s"]:format(v.f.sides[D.MySeat()].energy, left) .. "|r")
    else
        frame.turn:SetText(L["%s's turn, %d s"]:format(names[v.f.toAct] or "?", left))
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
        s.line:SetText(name and class and ClassName(class) or "")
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
    if side.venomTurns > 0 then parts[#parts + 1] = L["Poisoned: %d for %d turns"]:format(side.venom, side.venomTurns) end
    s.line:SetText(table.concat(parts, "    "))
    s.piles:SetText(L["Hand %d, draw pile %d, discards %d"]:format(#side.hand, #side.draw, #side.discard))
    local names = {}
    for _, key in ipairs(side.bannerKeys) do names[#names + 1] = D.Name(key) end
    s.banners:SetText(#names > 0 and L["In play: %s"]:format(table.concat(names, ", ")) or "")
end

-- What the card just played did, in words
local function Did(last, names)
    local did = {}
    if last.rolls then
        local faces = {}
        for i, r in ipairs(last.rolls) do faces[i] = tostring(r) end
        did[#did + 1] = L["rolled %s"]:format(table.concat(faces, " + "))
    end
    if last.attack > 0 then did[#did + 1] = L["%d attack"]:format(last.attack) end
    if last.block > 0 then did[#did + 1] = L["%d block"]:format(last.block) end
    local text = L["%s plays %s"]:format(names[last.who] or "?", D.Name(last.key))
    if #did > 0 then text = text .. ": " .. table.concat(did, ", ") end
    if last.stole then
        text = text .. "\n" .. L["It took %s from their deck"]:format(D.Name(last.stole.key))
    end
    return text
end

local function Status(t, v, f, names)
    local grouped = ns.Comm and ns.Comm.GroupChannel()
    local kind = D.Row()
    if not t then
        if kind == "cards" and not grouped then
            return L["Practise against the training dummy, or join a party to play against a friend."]
        end
        return L["No duel table is open in your party. A opens one: your party is told, and the first to sit down plays you."]
    elseif not D.AtTable(t) then
        return L["%s's table: %s. A sits you down."]:format(t.host, table.concat(names, ", "))
    elseif not v or v.phase == "wait" then
        if D.Hosting() then
            return #names >= 2 and L["A starts the match."] or L["Waiting for your party to sit down."]
        end
        return L["Waiting for %s to start the match."]:format(t.host)
    elseif v.phase == "seal" then
        return L["Sealing both decks."]
    elseif v.phase == "draft" then
        return L["The draft: take turns picking from the cards both of you brought. They go home with their owners after the match."]
    elseif v.phase == "play" and f then
        if D.MyTurn() and f.turn == 1 then return L["You defend first: no attacks on this turn."] end
        if f.turn == 1 then return L["%s defends first: no attacks on this turn."]:format(names[f.toAct] or "?") end
        return ""
    elseif v.phase == "over" then
        local how, who = v.ended:match("^(%a)(%d?)$")
        who = tonumber(who)
        if how == "t" then return L["The match ends even."] end
        if how == "f" and who then return L["%s wins: %s gave up."]:format(names[who] or "?", names[3 - who] or "?") end
        if who then return L["%s wins the match."]:format(names[who] or "?") end
    end
    return ""
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local t, v = D.Table(), D.view
    local names = t and t.seats or {}
    if v and t and v.host ~= t.host then v = nil end
    local f = v and v.f
    local me = D.MySeat()
    local mine, theirs = me or 2, me and (3 - me) or 1
    local kind, row = D.Row()

    local status = Status(t, v, f, names)
    if kind == "cards" then
        local owned = 0
        for _, item in ipairs(row) do if item.owned then owned = owned + 1 end end
        status = status .. "\n" .. L["Cards earned: %d of %d. Bringing %d of %d to the draft."]:format(owned, #row,
            #D.Bringing(), D.BRING)
        if ns.db and ns.db.fieldGuide == false then
            status = status .. "\n" .. L["Your Field Guide counts the creatures you defeat: switch it on to earn cards."]
        end
    end
    frame.status:SetText(status)
    local sub = ""
    if D.practice then sub = L["Practice"]
    elseif t then sub = L["%s's table"]:format(t.host) end
    if t and v and v.match > 0 and f and v.phase ~= "draft" then sub = sub .. ", " .. L["match %d, turn %d"]:format(v.match, f.turn) end
    frame.sub:SetText(sub)

    -- the two sides (a spectator sees the host's side as its own)
    local playing = f and (v.phase == "play" or v.phase == "over")
    ShowSide(W.them, playing and f.sides[theirs] or nil, names[theirs], v and v.classes[theirs], false)
    ShowSide(W.mine, playing and f.sides[mine] or nil, names[mine], v and v.classes[mine], me ~= nil)

    -- the card just played
    local last = playing and f.last
    if last then
        K.PaintPlay(W.played, W.Info(last.key, v.classes[last.who]))
        frame.last:SetText(Did(last, names))
    else
        K.PaintPlay(W.played, nil)
        frame.last:SetText("")
    end
    local fair = D.fair
    frame.fair:SetText(fair and v and fair.match == v.match and (fair.ok
        and L["Match %d: every play matched the sealed decks"]:format(fair.match)
        or ("|cffff5555" .. L["Match %d: the plays did not match the sealed decks"]:format(fair.match) .. "|r")) or "")

    -- the row of cards: from where the pick is
    D.Picked()                                            -- (the pick kept inside the row)
    local from = math.max(0, math.min((D.pick or 1) - math.ceil(W.SHOWN / 2), #row - W.SHOWN))
    W.from = from
    local why = ""
    for i, c in ipairs(W.row) do
        local item = row[from + i]
        c.tag:SetText("")
        if item then
            K.PaintPlay(c, W.Info(item.key, v and v.classes[mine]))
            local up = from + i == D.pick
            local dim = false
            if kind == "hand" then
                local ok, reason = D.CanPlay(f, me, item.place)
                dim = D.MyTurn() and not ok
                if up and not ok and D.MyTurn() then why = WHY[reason] or "" end
            elseif kind == "draft" then
                dim = item.taken ~= nil
                if item.taken then c.tag:SetText(L["Taken by %s"]:format(names[item.taken] or "?"))
                else c.tag:SetText(L["Brought by %s"]:format(names[item.from] or "?")) end
            else
                dim = not item.owned
                if D.IsBrought(item.key) then c.tag:SetText(GOLD .. L["Brought to the draft"] .. "|r") end
                if up then why = item.owned and "" or D.HowToEarn(item.key) end
            end
            c:SetAlpha(dim and 0.45 or 1)
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", frame, "TOPLEFT", c.x, up and -300 or -310)
            if up then c.lit:Show() else c.lit:Hide() end
        else
            K.PaintPlay(c, nil)
            c.lit:Hide()
        end
    end
    frame.why:SetText(why)
    frame.more:SetText(#row > W.SHOWN and ("%d / %d"):format(D.pick or 1, #row) or "")
    frame.turn:SetText("")
    W:Clock()

    -- what the buttons do
    local choices = D.Choices()
    local hints = {}
    if #row > 1 then hints[#hints + 1] = { "PADDLEFT", L["Pick a card"], mouse = false } end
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

-- A card clicked: picked, or played (taken) if it was picked already
function W:Click(slot)
    local i = (W.from or 0) + slot
    local _, row = D.Row()
    if not row[i] then return end
    if D.pick == i then
        local choices = D.Choices()
        if (D.MyTurn() or D.MyPick()) and choices.a then choices.a[2]() end
    else
        D.pick = i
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
    D.Collect()                                           -- (cards earned since the last look)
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
    "open or close the card duel: two players, each with a deck of ten cards and the cards they took in a draft, take turns to bring down the other's Stronghold. Practise against the training dummy, or open a table for your party; the first to sit down plays you. You earn creature cards by defeating creatures, as your Field Guide counts them")

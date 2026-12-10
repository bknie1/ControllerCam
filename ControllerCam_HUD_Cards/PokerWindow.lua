-- ControllerCam HUD: the poker table (the window). /cchud poker, or its key binding.
-- Across the top, the seats: each player's name, chips, what they did this round, the dealer, and at a showdown
-- their cards. In the middle, the cards on the table, the pot and what just happened; under it, your two cards
-- and the hand they make. With the controller: A, X and Y do what the line at the bottom says (check or call,
-- raise, fold; open a table, sit down, deal), the d-pad sets how much a raise is (up and down by the big blind,
-- left and right by five), B closes the window (the game goes on: a turn you do not take is taken for you). Alone,
-- or as you like in a party: A (Y in a party) sits you down against NPC players, and before that left and right
-- choose how many (1 to 4); that game waits for you while the window is closed. With the mouse: click the words
-- at the bottom. The d-pad and B are bound to the window while it is open, and A, X
-- and Y only while they have a use (ns.PadKeys); a fight closes it and gives every button back.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors
local K, T, P = ns.Cards, ns.Table, ns.Poker

local W = { seats = {}, board = {}, hand = {} }
ns.PokerWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
local WIDTH, HEIGHT = 760, 470
local SEAT_W, SEAT_H = 118, 92
local GOLD = "|cffffd24d"

local frame

local function Now() return GetTime and GetTime() or 0 end

function W.Press(key) W:Pad(key) end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local NewCard, Paint = K.NewFace, K.Paint          -- (the card face every card game draws: Cards.lua)

local function Build()
    frame = CreateFrame("Frame", "ControllerCamHUD_PokerWindow", UIParent)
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
    frame.title:SetText(L["Poker"])
    frame.sub = ns.FontString(frame, 9, "LEFT")
    frame.sub:SetPoint("LEFT", frame.title, "RIGHT", 10, -1)
    frame.sub:SetTextColor(unpack(C.muted))

    -- the seats
    for i = 1, P.SEATS do
        local s = CreateFrame("Frame", nil, frame)
        s:SetSize(SEAT_W, SEAT_H)
        s:SetPoint("TOPLEFT", frame, "TOPLEFT", 14 + (i - 1) * (SEAT_W + 6), -38)
        s.bg = s:CreateTexture(nil, "BACKGROUND")
        s.bg:SetAllPoints(s)
        s.bg:SetColorTexture(0.08, 0.12, 0.1, 0.95)
        s.turn = s:CreateTexture(nil, "BORDER")
        s.turn:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT")
        s.turn:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT")
        s.turn:SetHeight(3)
        s.turn:SetColorTexture(1, 0.82, 0.3, 1)
        s.name = ns.FontString(s, 11, "LEFT")
        s.name:SetPoint("TOPLEFT", s, "TOPLEFT", 6, -5)
        s.name:SetWidth(SEAT_W - 12)
        s.chips = ns.FontString(s, 9, "LEFT")
        s.chips:SetPoint("TOPLEFT", s.name, "BOTTOMLEFT", 0, -2)
        s.chips:SetTextColor(unpack(C.muted))
        s.state = ns.FontString(s, 9, "LEFT")
        s.state:SetPoint("TOPLEFT", s.chips, "BOTTOMLEFT", 0, -2)
        s.dealer = ns.FontString(s, 8, "RIGHT")
        s.dealer:SetPoint("TOPRIGHT", s, "TOPRIGHT", -5, -6)
        s.dealer:SetTextColor(1, 0.82, 0.3)
        s.cards = { NewCard(s, 26, 36, 9), NewCard(s, 26, 36, 9) }
        s.cards[1]:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT", 6, 6)
        s.cards[2]:SetPoint("LEFT", s.cards[1], "RIGHT", 3, 0)
        W.seats[i] = s
    end

    -- the felt, the cards on the table, the pot
    frame.felt = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.felt:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -140)
    frame.felt:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -140)
    frame.felt:SetHeight(170)
    frame.felt:SetColorTexture(0.05, 0.2, 0.12, 0.95)
    for i = 1, 5 do
        local c = NewCard(frame, 52, 74, 15)
        c:SetPoint("TOP", frame, "TOP", (i - 3) * 58, -156)
        W.board[i] = c
    end
    frame.pot = ns.FontString(frame, 12, "CENTER")
    frame.pot:SetPoint("TOP", frame, "TOP", 0, -238)
    frame.last = ns.FontString(frame, 10, "CENTER")
    frame.last:SetPoint("TOP", frame.pot, "BOTTOM", 0, -6)
    frame.last:SetWidth(WIDTH - 60)
    frame.status = ns.FontString(frame, 11, "CENTER")
    frame.status:SetPoint("CENTER", frame.felt, "CENTER", 0, 0)
    frame.status:SetWidth(WIDTH - 120)
    if frame.status.SetWordWrap then frame.status:SetWordWrap(true) end
    frame.fair = ns.FontString(frame, 8, "RIGHT")
    frame.fair:SetPoint("BOTTOMRIGHT", frame.felt, "BOTTOMRIGHT", -8, 6)
    frame.fair:SetTextColor(unpack(C.muted))

    -- your hand
    for i = 1, 2 do
        local c = NewCard(frame, 60, 86, 17)
        c:SetPoint("TOPLEFT", frame, "TOPLEFT", 18 + (i - 1) * 66, -322)
        W.hand[i] = c
    end
    frame.handName = ns.FontString(frame, 12, "LEFT")
    frame.handName:SetPoint("TOPLEFT", frame, "TOPLEFT", 160, -330)
    frame.handName:SetWidth(300)
    frame.turn = ns.FontString(frame, 11, "RIGHT")
    frame.turn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -330)
    frame.turn:SetWidth(280)
    frame.amount = ns.FontString(frame, 9, "RIGHT")
    frame.amount:SetPoint("TOPRIGHT", frame.turn, "BOTTOMRIGHT", 0, -6)
    frame.amount:SetWidth(280)
    frame.amount:SetTextColor(unpack(C.muted))
    frame.hint = ns.FontString(frame, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 10)
    frame.hint:SetTextColor(unpack(C.muted))

    W.keys = ns.PadKeys("Poker", W.KEYS, function(key) W:Pad(key) end, function() frame:Hide() end)
    W.act = {}                                            -- (each of A, X and Y bound only while it has a use)
    for which, key in pairs(W.ACT) do
        W.act[which] = ns.PadKeys("Poker" .. which:upper(), { key }, function(k) W:Pad(k) end)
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
local function Did(last, names)
    if not last then return "" end
    local who = names[last.seat] or "?"
    if last.kind == "f" then return L["%s folds"]:format(who)
    elseif last.kind == "k" then return L["%s checks"]:format(who)
    elseif last.kind == "c" then return L["%s calls %d"]:format(who, last.amount)
    elseif last.kind == "b" then return L["%s bets %d"]:format(who, last.amount)
    elseif last.kind == "r" then return L["%s raises to %d"]:format(who, last.amount)
    elseif last.kind == "A" then return L["%s is all in: %d"]:format(who, last.amount) end
    return ""
end

local function State(s, v)
    if s.flag == "f" then return L["Folded"]
    elseif s.flag == "A" then return L["All in"]
    elseif s.flag == "o" then return L["Out of chips"]
    elseif s.flag == "g" then return L["Left the table"]
    elseif s.flag == "w" then return v.phase == "wait" and "" or L["Plays the next hand"]
    elseif s.bet > 0 then return L["Bet %d"]:format(s.bet) end
    return ""
end

-- The seconds left of the turn now
function W.Left(v)
    if not (v and v.phase == "bet") then return nil end
    return math.max(0, math.floor(v.left - (Now() - v.at) + 0.5))
end

function W:Clock()
    if not (frame and frame:IsShown()) then return end
    local v = P.view
    if P.practice then                                    -- (alone: no clock)
        if not (v and v.phase == "bet") then return end
        local who = v.seats[v.toAct]
        if P.MyTurn() then
            local call = P.ToCall()
            frame.turn:SetText(call > 0 and L["Your turn: %d to call"]:format(call) or L["Your turn"])
        elseif who then
            frame.turn:SetText(L["%s to act"]:format(who.name))
        end
        return
    end
    local left = W.Left(v)
    if not left then return end
    local who = v.seats[v.toAct]
    if P.MyTurn() then
        local call = P.ToCall()
        frame.turn:SetText((call > 0 and L["Your turn: %d to call, %d s"]:format(call, left)
            or L["Your turn: %d s"]:format(left)))
    elseif who then
        frame.turn:SetText(L["%s to act, %d s"]:format(who.name, left))
    end
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local t, v = P.Table(), P.view
    local names = t and t.seats or {}
    if v and t and v.host ~= t.host then v = nil end
    local status = ""
    if not t and not (ns.Comm and ns.Comm.GroupChannel()) then
        status = L["Play Texas Hold'em against NPC players, for chips. Left and right choose how many sit with you. Join a party to play with your friends."]
    elseif not t then
        status = L["No table is open in your party. A opens one: your party is told, and each player sits down with a press."]
    elseif not P.AtTable(t) then
        status = L["%s's table: %s. A sits you down."]:format(t.host, table.concat(names, ", "))
    elseif not v or v.phase == "wait" then
        if P.Hosting() then
            status = #names >= 2 and L["Everyone sitting down plays. A deals the first hand."]
                or L["Waiting for your party to sit down."]
        else
            status = L["Waiting for %s to deal."]:format(t.host)
        end
    elseif v.phase == "seal" then
        status = L["Shuffling with every seat's sealed number."]
    elseif v.phase == "over" then
        status = names[v.winner] and L["%s has every chip."]:format(names[v.winner])
            or L["You are out of chips. A starts a new game, with %d chips each."]:format(P.STACK)
    end
    frame.status:SetText(status)
    local hand = v and v.hand > 0 and (", " .. L["hand %d"]:format(v.hand)) or ""
    if P.practice then
        frame.sub:SetText(L["Against NPC players, blinds %d and %d%s"]:format(P.SMALL, P.BIG, hand))
    else
        frame.sub:SetText(t and L["%s's table, blinds %d and %d%s"]:format(t.host, P.SMALL, P.BIG, hand) or "")
    end

    -- the seats
    local me = P.MySeat()
    for i, s in ipairs(W.seats) do
        local name = names[i]
        local seat = v and v.seats[i]
        if name then
            s.name:SetText((i == me and GOLD or "") .. name .. (i == me and "|r" or ""))
            s.chips:SetText(seat and L["%d chips"]:format(seat.chips) or "")
            s.state:SetText(seat and State(seat, v) or "")
            s.dealer:SetText(v and v.button == i and v.phase ~= "wait" and L["Dealer"] or "")
            if v and v.phase == "bet" and v.toAct == i then s.turn:Show() else s.turn:Hide() end
            local inHand = seat and (seat.flag == "a" or seat.flag == "A") and (v.phase == "seal" or v.phase == "bet")
            for k = 1, 2 do
                local card = seat and seat.cards[k]
                if i == me and P.mine and v and P.mine.hand == v.hand and v.phase ~= "show" then card = nil end
                Paint(s.cards[k], card, not card and inHand)
            end
            if seat and v.phase == "show" and v.results[i] then
                s.state:SetText(GOLD .. L["Wins %d"]:format(v.results[i]) .. "|r")
            end
            s:Show()
        else
            s:Hide()
        end
    end

    -- the table
    local board = v and v.board or {}
    for i, c in ipairs(W.board) do Paint(c, board[i], false) end
    local playing = v and (v.phase == "bet" or v.phase == "show" or v.phase == "seal")
    frame.pot:SetText(playing and v.pot > 0 and L["Pot %d"]:format(v.pot) or "")
    local line = v and Did(v.last, names) or ""
    if v and v.phase == "show" then
        local won = {}
        for _, seat in ipairs(v.ring) do
            local amount = v.results[seat]
            local s = v.seats[seat]
            if amount and s then
                if #s.cards == 2 and #v.board >= 3 then
                    local all = { s.cards[1], s.cards[2] }
                    for _, c in ipairs(v.board) do all[#all + 1] = c end
                    won[#won + 1] = L["%s wins %d with %s"]:format(s.name, amount, K.Name(K.Best(all)))
                else
                    won[#won + 1] = L["%s wins %d"]:format(s.name, amount)
                end
            end
        end
        line = table.concat(won, "   ")
    end
    frame.last:SetText(line)
    local fair = P.fair
    frame.fair:SetText(fair and (fair.ok and L["Hand %d: the deal matched the sealed numbers"]:format(fair.hand)
        or ("|cffff5555" .. L["Hand %d: the deal did not match the sealed numbers"]:format(fair.hand) .. "|r")) or "")

    -- your hand
    local mine = P.mine and v and P.mine.hand == v.hand and P.mine.cards or nil
    for i, c in ipairs(W.hand) do Paint(c, mine and mine[i], false) end
    if mine and #mine == 2 then
        local all = { mine[1], mine[2] }
        for _, c in ipairs(board) do all[#all + 1] = c end
        frame.handName:SetText(K.Name(K.Best(all)))
    else
        frame.handName:SetText("")
    end
    frame.turn:SetText("")
    frame.amount:SetText("")
    W:Clock()

    -- what the buttons do
    local choices = P.Choices()
    local hints = {}
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then
        hints[#hints + 1] = { "PAD3", choices.x[1] }
        hints[#hints + 1] = { "PADDUP", L["Amount"], mouse = false }
        frame.amount:SetText(L["Up and down: %d more or less; left and right: %d"]:format(P.BIG, 5 * P.BIG))
    end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    if P.ChoosingBots() then hints[#hints + 1] = { "PADDLEFT", L["How many NPC players"], mouse = false } end
    hints[#hints + 1] = { "PAD2", L["Close"] }
    ns.Hints(frame.hint, hints, W.Press)
    for which, k in pairs(W.act) do k:Set(choices[which] ~= nil) end
end

---------------------------------------------------------------------------
-- The buttons
---------------------------------------------------------------------------
function W:Pad(key)
    if not (frame and frame:IsShown()) then return false end
    local choices = P.Choices()
    local pick = (key == "PAD1" and choices.a) or (key == "PAD3" and choices.x) or (key == "PAD4" and choices.y)
    if pick then
        pick[2]()
    elseif P.ChoosingBots() and (key == "PADDLEFT" or key == "PADDRIGHT") then
        P.SetBots(P.Bots() + (key == "PADDRIGHT" and 1 or -1))
    elseif key == "PADDUP" then P.SetRaise(P.raise + P.BIG)
    elseif key == "PADDDOWN" then P.SetRaise(P.raise - P.BIG)
    elseif key == "PADDRIGHT" then P.SetRaise(P.raise + 5 * P.BIG)
    elseif key == "PADDLEFT" then P.SetRaise(P.raise - 5 * P.BIG)
    elseif key == "PAD2" or key == "ESCAPE" then
        self:Close()
        return true
    else
        return false
    end
    self:Refresh()
    return true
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

P.Refresh = function() W:Refresh() end
P.Shown = function() return frame ~= nil and frame:IsShown() end
T.onChange = function() W:Refresh() end

function ControllerCamHUD_Poker() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_POKER = L["Poker"]
ns.RegisterCommand("poker", function() W:Toggle() end, "/cchud poker",
    "open or close the poker table: Texas Hold'em for chips (never gold), against 1 to 4 NPC players or with your party. Open a table and your party is told; each player sits down with a press")

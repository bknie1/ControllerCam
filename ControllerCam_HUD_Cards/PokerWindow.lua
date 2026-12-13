-- ControllerCam HUD: the Five Card Squabble table (the window). /cchud squabble (poker, as it was called), or its key binding.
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
local K, T, P, U = ns.Cards, ns.Table, ns.Poker, ns.TableUI   -- (the look every table game shares: TableUI.lua)

local W = { seats = {}, board = {}, hand = {} }
ns.PokerWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
local SEAT_W, SEAT_H = 140, 92
local GOLD = U.GOLD

local frame, stage         -- (stage: where its things are laid out, scaled to the window: U.Stage)

local function Now() return GetTime and GetTime() or 0 end

function W.Press(key) W:Pad(key) end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Build()
    frame = U.Window("ControllerCamHUD_PokerWindow", L["Five Card Squabble"], W, function() W:Clock() end)
    stage = U.Stage(frame, 36, 418)
    U.Felt(frame, 40, 318)

    -- the seats, on the felt
    for i = 1, P.SEATS do
        local s = U.Panel(stage, SEAT_W, SEAT_H)
        s.name = U.Text(s, "body")
        s.name:SetPoint("TOPLEFT", s, "TOPLEFT", 6, -5)
        s.name:SetWidth(SEAT_W - 12)
        if s.name.SetWordWrap then s.name:SetWordWrap(false) end      -- (two names: one line)
        s.chips = U.Text(s, "note")
        s.chips:SetPoint("TOPLEFT", s.name, "BOTTOMLEFT", 0, -2)
        s.state = U.Text(s, "note")
        s.state:SetTextColor(1, 1, 1)
        s.state:SetPoint("TOPLEFT", s.chips, "BOTTOMLEFT", 0, -2)
        s.dealer = U.Text(s, "small", "RIGHT")
        s.dealer:SetPoint("TOPRIGHT", s, "TOPRIGHT", -5, -6)
        s.dealer:SetTextColor(unpack(U.COLOURS.gold))
        s.cards = { U.Card(s, "small"), U.Card(s, "small") }
        U.Place(s.cards[1], "BOTTOMLEFT", s, "BOTTOMLEFT", 6, 6)
        U.Place(s.cards[2], "BOTTOMLEFT", s, "BOTTOMLEFT", 6 + U.CARD.small[1] + 3, 6)
        W.seats[i] = s
    end

    -- the cards on the table, the pot, what just happened
    local bw = U.CARD.board[1]
    for i = 1, 5 do
        local c = U.Card(stage, "board")
        U.Place(c, "TOP", stage, "TOP", (i - 3) * (bw + 6), -152)
        W.board[i] = c
    end
    frame.pot = U.Text(stage, "head", "CENTER")
    frame.pot:SetPoint("TOP", stage, "TOP", 0, -236)
    frame.last = U.Text(stage, "body", "CENTER")
    frame.last:SetPoint("TOP", frame.pot, "BOTTOM", 0, -6)
    frame.last:SetWidth(U.WIDTH - 60)
    frame.status = U.Text(stage, "body", "CENTER")
    frame.status:SetPoint("CENTER", frame.felt, "CENTER", 0, -30)
    frame.status:SetWidth(U.WIDTH - 120)
    if frame.status.SetWordWrap then frame.status:SetWordWrap(true) end
    frame.fair = U.Text(stage, "small", "RIGHT")
    frame.fair:SetPoint("BOTTOMRIGHT", frame.felt, "BOTTOMRIGHT", -8, 6)

    -- your hand, and the band: your chips, whose turn, how much a raise is
    local hw = U.CARD.large[1]
    for i = 1, 2 do
        local c = U.Card(stage, "large")
        U.Place(c, "TOPLEFT", stage, "TOPLEFT", 20 + (i - 1) * (hw + 6), -326)
        W.hand[i] = c
    end
    frame.handName = U.Text(stage, "head")
    frame.handName:SetPoint("TOPLEFT", stage, "TOPLEFT", 20 + 2 * (hw + 6) + 10, -334)
    frame.handName:SetWidth(300)
    frame.chips, frame.turn, frame.amount = frame.score.left, frame.score.right, frame.score.note
    frame.chips:ClearAllPoints()
    frame.chips:SetPoint("TOPLEFT", frame.handName, "BOTTOMLEFT", 0, -8)

    U.Keys(W, "Poker", W.KEYS, frame)
    frame:Hide()
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
local function Did(last, names)
    if not last then return "" end
    local who = names[last.seat] or "?"
    if last.kind == "f" then return L["%s drops out"]:format(who)
    elseif last.kind == "k" then return L["%s passes"]:format(who)
    elseif last.kind == "c" then return L["%s matches %d"]:format(who, last.amount)
    elseif last.kind == "b" then return L["%s tosses in %d"]:format(who, last.amount)
    elseif last.kind == "r" then return L["%s tops it to %d"]:format(who, last.amount)
    elseif last.kind == "A" then return L["%s puts in everything: %d"]:format(who, last.amount) end
    return ""
end

local function State(s, v)
    if s.flag == "f" then return L["Dropped out"]
    elseif s.flag == "A" then return L["Everything in"]
    elseif s.flag == "o" then return L["Out of tokens"]
    elseif s.flag == "g" then return L["Left the table"]
    elseif s.flag == "w" then return v.phase == "wait" and "" or L["Plays the next hand"]
    elseif s.bet > 0 then return L["Toss in %d"]:format(s.bet) end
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
            frame.turn:SetText(call > 0 and L["Your turn: %d to match"]:format(call) or L["Your turn"])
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
        frame.turn:SetText((call > 0 and L["Your turn: %d to match, %d s"]:format(call, left)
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
    if not t and not ns.Table.Reach() then
        status = ns.ByInput(L["Squabble over five shared cards against NPC players, for tokens. Press left and right to choose how many sit with you. Join a party or a guild to play with your friends."],
            L["Squabble over five shared cards against NPC players, for tokens. Choose below how many sit with you. Join a party or a guild to play with your friends."])
    elseif not t then
        status = ns.ByInput(L["No table is open. Press A to open one for your party, or for your guild when you are in no party. Each player sits down with a press."],
            L["No table is open. Open one below for your party, or for your guild when you are in no party. Each player sits down with a click."])
    elseif not P.AtTable(t) then
        status = ns.ByInput(L["%s's table: %s. Press A to sit down."],
            L["%s's table: %s. Click below to sit down."]):format(t.host, table.concat(names, ", "))
    elseif not v or v.phase == "wait" then
        if P.Hosting() then
            status = #names >= 2 and ns.ByInput(L["Everyone sitting down plays. Press A to deal the first hand."],
            L["Everyone sitting down plays. Deal the first hand when you are ready."])
                or L["Waiting for players to sit down."]
        else
            status = L["Waiting for %s to deal."]:format(t.host)
        end
    elseif v.phase == "seal" then
        status = L["Shuffling with every seat's sealed number."]
    elseif v.phase == "over" then
        status = names[v.winner] and L["%s has every token."]:format(names[v.winner])
            or ns.ByInput(L["You are out of tokens. Press A to start a new game, with %d tokens each."],
            L["You are out of tokens. Start a new game below, with %d tokens each."]):format(P.STACK)
    end
    frame.status:SetText(status)
    local hand = v and v.hand > 0 and (", " .. L["hand %d"]:format(v.hand)) or ""
    if P.practice then
        frame.sub:SetText(L["Against NPC players, opening tosses %d and %d%s"]:format(P.SMALL, P.BIG, hand))
    else
        frame.sub:SetText(t and L["%s's table, opening tosses %d and %d%s"]:format(t.host, P.SMALL, P.BIG, hand) or "")
    end

    -- the seats
    local me = P.MySeat()
    local taken = 0                                       -- (the seats in play sit in one row, centred)
    for i = 1, #W.seats do if names[i] then taken = taken + 1 end end
    local across = math.max(1, taken) * (SEAT_W + 6) - 6
    if frame.stageWide ~= across then
        frame.stageWide = across
        U.PlaceStage(frame)                               -- (a full table is drawn a little smaller, to fit)
    end
    local at = 0
    for i, s in ipairs(W.seats) do
        local name = names[i]
        if name then
            s:ClearAllPoints()
            s:SetPoint("TOPLEFT", stage, "TOPLEFT", (U.WIDTH - across) / 2 + at * (SEAT_W + 6), -46)
            at = at + 1
        end
        local seat = v and v.seats[i]
        if name then
            s.name:SetText((i == me and GOLD or "") .. name .. (i == me and "|r" or ""))
            s.chips:SetText(seat and L["%d tokens"]:format(seat.chips) or "")
            s.state:SetText(seat and State(seat, v) or "")
            s.dealer:SetText(v and v.button == i and v.phase ~= "wait" and L["Dealer"] or "")
            if v and v.phase == "bet" and v.toAct == i then s.turn:Show() else s.turn:Hide() end
            local inHand = seat and (seat.flag == "a" or seat.flag == "A") and (v.phase == "seal" or v.phase == "bet")
            for k = 1, 2 do
                local card = seat and seat.cards[k]
                if i == me and P.mine and v and P.mine.hand == v.hand and v.phase ~= "show" then card = nil end
                U.Paint(frame, s.cards[k], card, not card and inHand, (i - 1) * U.DEAL_STEP)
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
    local dealt = 0                                       -- (the cards new on the table come down one by one)
    for i, c in ipairs(W.board) do
        if board[i] and not c.was then dealt = dealt + 1 end
        U.Paint(frame, c, board[i], false, dealt * U.DEAL_STEP)
    end
    local playing = v and (v.phase == "bet" or v.phase == "show" or v.phase == "seal")
    frame.pot:SetText(playing and v.pot > 0 and L["Stash %d"]:format(v.pot) or "")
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
    for i, c in ipairs(W.hand) do U.Paint(frame, c, mine and mine[i], false, (i - 1) * U.DEAL_STEP) end
    if mine and #mine == 2 then
        local all = { mine[1], mine[2] }
        for _, c in ipairs(board) do all[#all + 1] = c end
        frame.handName:SetText(K.Name(K.Best(all)))
    else
        frame.handName:SetText("")
    end
    local seat = me and v and v.seats[me]
    frame.chips:SetText(seat and L["%d tokens"]:format(seat.chips) or "")
    frame.turn:SetText("")
    frame.amount:SetText("")
    W:Clock()

    -- chips in the pot; your turn (at a party's table); the end of a hand, and of the game, across the felt
    local last = v and v.last
    if U.Changed(W, "act", last and (last.kind == "c" or last.kind == "b" or last.kind == "r" or last.kind == "A")
        and (v.hand .. ":" .. last.seat .. ":" .. last.kind .. ":" .. (last.amount or 0))) then U.Sound("chips") end
    if U.Changed(W, "turn", not P.practice and P.MyTurn() and (v.hand .. ":" .. #board .. ":" .. v.pot)) then
        U.Sound("turn")
    end
    if U.Changed(W, "show", v and v.phase == "show" and v.hand) then
        local mineWon = me and v.results[me]
        local played = seat and (seat.flag == "a" or seat.flag == "A")
        U.Banner(frame, mineWon and L["You win %d"]:format(mineWon) or (line ~= "" and line or ""),
            mineWon and true or (played and false or nil), 290)
    end
    if U.Changed(W, "over", v and v.phase == "over" and (v.winner or 0)) then
        U.Banner(frame, status, v.winner == me, 290)
    end

    -- what the buttons do
    local choices = P.Choices()
    local hints = {}
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then
        hints[#hints + 1] = { "PAD3", choices.x[1] }
        hints[#hints + 1] = { "PADDUP", L["Amount"], mouse = false }
        hints[#hints + 1] = { "PADDUP", L["More"], pad = false }
        hints[#hints + 1] = { "PADDDOWN", L["Fewer"], pad = false }
        frame.amount:SetText(ns.IsGamepadUI()
            and L["Up and down: %d more or less; left and right: %d"]:format(P.BIG, 5 * P.BIG) or "")
    end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    if P.ChoosingBots() then
        hints[#hints + 1] = { "PADDLEFT", L["How many NPC players"], mouse = false }
        hints[#hints + 1] = { "PADDRIGHT", L["More NPC players"], pad = false }
        hints[#hints + 1] = { "PADDLEFT", L["Fewer NPC players"], pad = false }
    end
    U.Hints(W, hints, choices)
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

function W:Close() U.Close(self) end

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    U.Open(self)
    T.Ask()                                               -- (a table opened before you came)
    self:Refresh()
    return true
end

P.Refresh = function() W:Refresh() end
P.Shown = function() return frame ~= nil and frame:IsShown() end
T.onChange = function() W:Refresh() end

function ControllerCamHUD_Poker() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_POKER = L["Five Card Squabble"]
ns.RegisterCommand("poker", function() W:Toggle() end)   -- (its old name, understood too; not in the help)
ns.RegisterCommand("squabble", function() W:Toggle() end, "/cchud squabble",
    "open or close the Five Card Squabble table: a squabble over five shared cards for tokens (never gold), against 1 to 4 NPC players or with your party or guild. Open a table and they are told; each player sits down with a press")

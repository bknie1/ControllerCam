-- ControllerCam HUD: Blackjack against the house (ns.Blackjack), for chips, never gold. A goblin of the
-- Steamwheedle Cartel deals, and the house is always the dealer. On your HUD alone: no party, no table to open.
-- The deck is the poker deck (Cards.lua: four factions), shuffled fresh for every hand.
-- The rules: you bet (B.MIN to B.MOST chips, in steps of B.STEP), then you and the house get two cards each, one of
-- the house's face down. Cards count their number, faces 10, an Ace 11 or 1 (whichever keeps the hand at 21 or
-- under). Two cards that make 21 are a blackjack: it pays 3 to 2, unless the house has one too (then your bet
-- comes back). The house looks at its hidden card first: with a blackjack it shows it at once and the hand is
-- over. Otherwise you hit (one more card) or stand, as often as you like; over 21 you bust and lose the bet. On
-- your first two cards you may double: twice the bet, one card more, and you stand. Then the house shows its
-- hidden card and draws, one card about every second (B.WAIT) so you can follow, until it has 17 or more; it
-- stands on every 17. Over 21 it busts and you win; else the higher hand wins (even money), and equal hands are a
-- push (your bet comes back).
-- Rules simplified for now: no splitting a pair, no insurance, no surrender.
-- Your chips are kept between sessions (ns.db.blackjack), with how many hands you played and won and the most
-- chips you ever held. Out of chips, the house gives you a new stack of B.STACK.
-- Your moves go through B.Send to B.OnMove, as a guest's would at a table, so the house plays them by the same
-- rules whatever sent them.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, T = ns.Cards, ns.Table

local B = { token = 0 }
ns.Blackjack = B

B.STACK = 1000          -- chips you start with, and a new stack when you run out
B.MIN, B.MOST, B.STEP = 10, 500, 10
B.BET = 50              -- the first bet offered
B.WAIT = 1.0            -- seconds between the house's cards

---------------------------------------------------------------------------
-- The count
---------------------------------------------------------------------------
function B.Value(card)
    local r = K.Rank(card)
    if r == 14 then return 11 end
    return math.min(r, 10)
end

-- A hand's total, and whether an Ace in it still counts 11 (a soft hand)
function B.Total(cards)
    local total, aces = 0, 0
    for _, c in ipairs(cards) do
        total = total + B.Value(c)
        if K.Rank(c) == 14 then aces = aces + 1 end
    end
    while total > 21 and aces > 0 do total, aces = total - 10, aces - 1 end
    return total, aces > 0
end

function B.Blackjack(cards) return #cards == 2 and B.Total(cards) == 21 end

---------------------------------------------------------------------------
-- Your chips (kept)
---------------------------------------------------------------------------
function B.Mine()
    local db = ns.db
    if type(db.blackjack) ~= "table" then db.blackjack = {} end
    local m = db.blackjack
    m.chips = tonumber(m.chips) or B.STACK
    m.hands, m.won, m.most = tonumber(m.hands) or 0, tonumber(m.won) or 0, tonumber(m.most) or m.chips
    return m
end

function B.Chips() return B.Mine().chips end

-- The bet: kept within what you hold and the table's limits
function B.Bet()
    local most = math.min(B.MOST, B.Chips())
    local bet = math.floor((B.bet or B.BET) / B.STEP) * B.STEP
    return math.max(B.MIN, math.min(most, bet))
end

function B.SetBet(bet)
    B.bet = math.max(B.MIN, math.min(B.MOST, math.floor((bet or B.BET) / B.STEP) * B.STEP))
    return B.Bet()
end

---------------------------------------------------------------------------
-- A hand. B.hand = { phase, bet, you = { cards }, house = { cards }, deck, at, doubled, result, paid }
-- phase: "play" (your turn), "house" (the house draws), "done"
---------------------------------------------------------------------------
B.hand = nil

local function Draw(h)
    h.at = h.at + 1
    return h.deck[h.at]
end

local function Changed()
    if B.Refresh then B.Refresh() end
end

-- The hand is over: what it pays. result: "blackjack", "win", "push", "lose", "bust", "houseBust", "houseBlackjack"
local function Settle(h, result)
    local m = B.Mine()
    local back = 0
    if result == "blackjack" then back = h.bet + h.bet * 3 / 2
    elseif result == "win" or result == "houseBust" then back = 2 * h.bet
    elseif result == "push" then back = h.bet end
    back = math.floor(back)
    m.chips = m.chips + back
    m.hands = m.hands + 1
    if back > h.bet then m.won = m.won + 1 end
    m.most = math.max(m.most, m.chips)
    h.phase, h.result, h.paid, h.shown = "done", result, back, true
    B.token = B.token + 1
    Changed()
end

-- The house plays: shows its hidden card, then draws to 17, one card at a time
local function HouseStep(h, token)
    if B.hand ~= h or B.token ~= token or h.phase ~= "house" then return end
    local total = B.Total(h.house)
    if total < 17 then
        h.house[#h.house + 1] = Draw(h)
        Changed()
        C_Timer.After(B.WAIT, function() HouseStep(h, token) end)
        return
    end
    local you = B.Total(h.you)
    if total > 21 then return Settle(h, "houseBust") end
    if you > total then return Settle(h, "win") end
    if you == total then return Settle(h, "push") end
    Settle(h, "lose")
end

local function HouseTurn(h)
    h.phase, h.shown = "house", true
    B.token = B.token + 1
    local token = B.token
    Changed()
    C_Timer.After(B.WAIT, function() HouseStep(h, token) end)
end

-- Deal a hand: your bet goes in, two cards each
function B.Deal()
    local h = B.hand
    if h and h.phase ~= "done" then return false end
    local m = B.Mine()
    if m.chips < B.MIN then return false end
    local bet = B.Bet()
    m.chips = m.chips - bet
    B.token = B.token + 1
    h = { phase = "play", bet = bet, you = {}, house = {}, deck = K.Deck(T.NewSeed() .. "," .. T.NewSeed()), at = 0 }
    B.hand = h
    h.you[1], h.house[1], h.you[2], h.house[2] = Draw(h), Draw(h), Draw(h), Draw(h)
    local yours, theirs = B.Blackjack(h.you), B.Blackjack(h.house)
    if theirs then Settle(h, yours and "push" or "houseBlackjack")       -- (the house looks: its blackjack shows at once)
    elseif yours then Settle(h, "blackjack")
    else Changed() end
    return true
end

-- A new stack, when you are out of chips
function B.NewStack()
    local m = B.Mine()
    if m.chips >= B.MIN or (B.hand and B.hand.phase ~= "done") then return false end
    m.chips = B.STACK
    m.most = math.max(m.most, m.chips)
    Changed()
    return true
end

function B.CanDouble()
    local h = B.hand
    return h ~= nil and h.phase == "play" and #h.you == 2 and B.Chips() >= h.bet
end

-- A move: "h" hit, "s" stand, "d" double. true if the house took it
function B.OnMove(payload)
    local h = B.hand
    if not (h and h.phase == "play") then return false end
    if payload == "h" then
        h.you[#h.you + 1] = Draw(h)
        local total = B.Total(h.you)
        if total > 21 then Settle(h, "bust")
        elseif total == 21 then HouseTurn(h)                              -- (21: nothing better to ask for)
        else Changed() end
    elseif payload == "s" then
        HouseTurn(h)
    elseif payload == "d" and B.CanDouble() then
        local m = B.Mine()
        m.chips = m.chips - h.bet
        h.bet, h.doubled = 2 * h.bet, true
        h.you[#h.you + 1] = Draw(h)
        if B.Total(h.you) > 21 then Settle(h, "bust") else HouseTurn(h) end
    else
        return false
    end
    return true
end

-- A move of yours, to the house
function B.Send(payload) return B.OnMove(payload) end

---------------------------------------------------------------------------
-- What A, X and Y do now: { a = { text, fn }, x = ..., y = ... }; and whether the d-pad sets the bet
---------------------------------------------------------------------------
function B.Betting()
    local h = B.hand
    return (not h or h.phase == "done") and B.Chips() >= B.MIN
end

function B.Choices()
    local out = {}
    local h = B.hand
    if h and h.phase == "play" then
        out.a = { L["Hit"], function() return B.Send("h") end }
        out.x = { L["Stand"], function() return B.Send("s") end }
        if B.CanDouble() then
            out.y = { L["Double: %d more"]:format(h.bet), function() return B.Send("d") end }
        end
    elseif h and h.phase == "house" then
        return out
    elseif B.Chips() < B.MIN then
        out.a = { L["A new stack of %d chips"]:format(B.STACK), function() return B.NewStack() end }
    else
        out.a = { L["Deal: bet %d"]:format(B.Bet()), function() return B.Deal() end }
    end
    return out
end

-- The hand's end, in words
function B.Said(h)
    local r = h and h.result
    if not r then return "" end
    local net = (h.paid or 0) - h.bet
    if r == "blackjack" then return L["Blackjack! You win %d."]:format(net)
    elseif r == "win" then return L["You win %d."]:format(net)
    elseif r == "houseBust" then return L["The house busts. You win %d."]:format(net)
    elseif r == "push" then return L["A push: your bet comes back."]
    elseif r == "bust" then return L["Over 21: you lose %d."]:format(h.bet)
    elseif r == "houseBlackjack" then return L["The house has blackjack. You lose %d."]:format(h.bet) end
    return L["The house wins. You lose %d."]:format(h.bet)
end

function B.Describe()
    local m = type(ns.db and ns.db.blackjack) == "table" and B.Mine() or { chips = B.STACK, most = B.STACK, hands = 0, won = 0 }
    local h = B.hand
    return ("blackjack: %d chips (most %d), hands %d, won %d; %s"):format(m.chips, m.most, m.hands, m.won,
        h and ("hand %s, bet %d, you %d, house %d%s"):format(h.phase, h.bet, B.Total(h.you), B.Total(h.house),
            h.result and (", " .. h.result) or "") or "no hand")
end

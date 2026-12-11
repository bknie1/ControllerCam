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
--
-- A split: two first cards of one rank (two Kings; a King and a Queen are not a pair) may be split into two
-- hands, for a second bet as large as the first. Each gets a second card at once, and you play them one after the
-- other, the left one first, each for its own bet against the same house hand. The small rules:
--   one split a hand: a hand that was split is not split again
--   split Aces get one card each and stand: no hit, no double
--   a 21 on a split hand is 21, not a blackjack: it pays even money and earns no coin
--   a double is allowed on a split hand's two cards (not on split Aces)
--
-- The house rules of this table (the fun ones; there is no insurance and no surrender, which only cost chips):
--   Kodo's Charge: a hand of five cards (B.CHARGE) that is not over 21 wins at once, even money, whatever the
--     house holds. The same goes for the house: its fifth card without a bust beats every hand still standing,
--     your 21 too. It stops drawing there.
--   The Lucky Coin: a blackjack of one faction (the Ace and the ten-card bear the same mark) earns it, on top of
--     the 3 to 2. You hold one at most, kept between sessions; while you hold it such a blackjack pays 2 to 1
--     instead. The coin is never bought and you never choose when: the first card that takes you over 21 goes
--     back, the coin is spent, and you get another card in its place (which may bust you all the same).
--
-- What they are worth (tests/blackjack_edge.py: millions of hands by a player who makes the best move for each
-- total; the player's edge in percent of the first bet, give or take 0.05):
--   without a split (the game before)        -0.3
--   a split, a double after it               +0.1
--   Kodo's Charge, yours alone               +1.2 more (too much: so the house has it too)
--   Kodo's Charge, yours and the house's     -0.1 more (as good as nothing)
--   the Lucky Coin (one every 90 hands)      +0.6 more
--   this table                               +0.7: near even, a shade to the player who plays every hand well
-- Left out on purpose: a blackjack of one faction paying 2 to 1 every time (+0.6 on its own), three sevens, a
-- side bet on a pair (a bet with the house's edge in it, and one more thing to set before every hand).
--
-- Your chips are kept between sessions (ns.db.blackjack), with how many hands you played and won (a split counts
-- as one, won when more comes back than went in), the most chips you ever held and the Lucky Coin. Out of chips,
-- the house gives you a new stack of B.STACK.
--
-- Your debt to the house is your record, in place of hands won and lost (a player that good is not in debt). The
-- first stack and every new one are the house's chips (m.lent); what you owe is those less the chips you hold and
-- have on the table, never under nothing. Win it back and the debt is gone; ahead of the house you owe nothing.
-- The table shows it beside your chips, the Field Guide's Games page on Blackjack's line, and your MyPlace
-- profile tells it to the players who see that (MyPlace.lua: P.HouseDebt works it out, so it is right while this
-- module is not loaded).
-- The way out without winning: your faction pays it off while you stay away from the table. For each whole day
-- since the last hand a thirtieth of the debt, so a month away (P.DEBT_DAYS) clears it; a player who plays
-- every day gets nothing paid. B.Relief writes down what was paid when you come back (the window says it once).
-- (The other way thought of, not built: the faction clears all of it once a week, a season. It would be a change
-- to P.HouseDebt alone: nothing else knows how the debt goes down.)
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
B.CHARGE = 5            -- Kodo's Charge: this many cards and not over 21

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

-- A blackjack of one faction: both cards bear the same mark (it earns the Lucky Coin)
function B.OneFaction(cards) return B.Blackjack(cards) and K.Suit(cards[1]) == K.Suit(cards[2]) end

---------------------------------------------------------------------------
-- Your chips (kept)
---------------------------------------------------------------------------
function B.Mine()
    local db = ns.db
    if type(db.blackjack) ~= "table" then db.blackjack = {} end
    local m = db.blackjack
    m.chips = tonumber(m.chips) or B.STACK
    m.hands, m.won, m.most = tonumber(m.hands) or 0, tonumber(m.won) or 0, tonumber(m.most) or m.chips
    m.coin = m.coin == true or nil
    m.lent = tonumber(m.lent) or ns.MyPlace.HOUSE_STACK      -- (the house's chips: the first stack, every new one)
    m.playedAt = tonumber(m.playedAt)
    if not (B.hand and B.hand.phase ~= "done") then m.staked = nil end   -- (chips on the table, while a round is on)
    return m
end

local function Now() return time and time() or 0 end

-- What you owe the house now (MyPlace.lua: P.HouseDebt)
function B.Debt() return ns.MyPlace.HouseDebt(B.Mine(), Now()) end

-- Back at the table: what your faction paid off while you stayed away is written down. B.relief: how much, to
-- be said once (the window does, until the next deal)
function B.Relief()
    local m = B.Mine()
    if B.hand and B.hand.phase ~= "done" then return 0 end
    local before = ns.MyPlace.HouseDebt(m, m.playedAt)
    local paid = before - ns.MyPlace.HouseDebt(m, Now())
    if paid > 0 then
        m.lent = m.lent - paid
        m.playedAt = Now()
        B.relief = paid
    end
    return paid
end

-- Who paid: "Horde", "Alliance", or nil (neither)
function B.Faction()
    local f = UnitFactionGroup and ns.Plain((UnitFactionGroup("player")))
    return (f == "Horde" or f == "Alliance") and f or nil
end

function B.ReliefSaid()
    if not B.relief then return nil end
    local f = B.Faction()
    return (f == "Horde" and L["The Horde paid %d of your debt to the house."]
        or f == "Alliance" and L["The Alliance paid %d of your debt to the house."]
        or L["Your friends paid %d of your debt to the house."]):format(B.relief)
end

function B.Chips() return B.Mine().chips end

-- The Lucky Coin: whether you hold it
function B.Coin() return B.Mine().coin == true end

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
-- A round. B.hand = { phase, bet, hands, turn, you, house, deck, at, split, doubled, coin, charge, result, paid }
--   phase: "play" (your turn), "house" (the house draws), "done"
--   hands: yours, one or (split) two: { cards, bet, doubled, split, aces, stood, result, paid }; turn: the one
--     you are playing; you: its cards (the first hand's once your turn is over)
--   bet: all you staked; paid: all that came back; result: the hand's, or "split" for two
--   coin: the card the Lucky Coin took back this round (coinAt: from which hand, which place); charge: the house
--     won by Kodo's Charge
-- A hand's result: "blackjack", "oneFaction" (2 to 1), "oneFactionCoin" (3 to 2 and the coin), "charge", "win",
-- "houseBust", "push", "lose", "bust", "houseCharge", "houseBlackjack"
---------------------------------------------------------------------------
B.hand = nil

local PAYS = { blackjack = 2.5, oneFaction = 3, oneFactionCoin = 2.5, charge = 2, win = 2, houseBust = 2, push = 1 }

local function Draw(h)
    h.at = h.at + 1
    return h.deck[h.at]
end

local function Changed()
    if B.Refresh then B.Refresh() end
end

-- One hand is over: what comes back for it
local function Settle(hand, result)
    hand.result = result
    hand.paid = math.floor(hand.bet * (PAYS[result] or 0))
end

-- Every hand is over: the chips come back
local function Finish(h)
    local m = B.Mine()
    local back, bet = 0, 0
    for _, hand in ipairs(h.hands) do back, bet = back + hand.paid, bet + hand.bet end
    m.chips = m.chips + back
    m.hands = m.hands + 1
    if back > bet then m.won = m.won + 1 end
    m.most = math.max(m.most, m.chips)
    m.staked, m.playedAt = nil, Now()
    h.phase, h.bet, h.paid, h.shown = "done", bet, back, true
    h.result = #h.hands == 1 and h.hands[1].result or "split"
    h.turn, h.you = nil, h.hands[1].cards
    B.token = B.token + 1
    Changed()
end

-- The house plays: shows its hidden card, then draws to 17 or to its fifth card, one card at a time
local function HouseStep(h, token)
    if B.hand ~= h or B.token ~= token or h.phase ~= "house" then return end
    local total = B.Total(h.house)
    if total < 17 and #h.house < B.CHARGE then
        h.house[#h.house + 1] = Draw(h)
        Changed()
        C_Timer.After(B.WAIT, function() HouseStep(h, token) end)
        return
    end
    h.charge = total <= 21 and #h.house >= B.CHARGE
    for _, hand in ipairs(h.hands) do
        if not hand.result then
            local you = B.Total(hand.cards)
            if total > 21 then Settle(hand, "houseBust")
            elseif h.charge then Settle(hand, "houseCharge")
            elseif you > total then Settle(hand, "win")
            elseif you == total then Settle(hand, "push")
            else Settle(hand, "lose") end
        end
    end
    Finish(h)
end

local function HouseTurn(h)
    h.phase, h.shown = "house", true
    h.turn, h.you = nil, h.hands[1].cards
    B.token = B.token + 1
    local token = B.token
    Changed()
    C_Timer.After(B.WAIT, function() HouseStep(h, token) end)
end

-- On to the next hand of yours that is still to play; none left: the house plays, if a hand waits for it
local function Next(h)
    while h.hands[h.turn] and (h.hands[h.turn].result or h.hands[h.turn].stood) do h.turn = h.turn + 1 end
    local hand = h.hands[h.turn]
    if hand then
        h.you = hand.cards
        return Changed()
    end
    for _, waits in ipairs(h.hands) do
        if not waits.result then return HouseTurn(h) end
    end
    Finish(h)
end

-- A card came to a hand of yours: over 21 (the Lucky Coin takes that card back, once), Kodo's Charge, or 21
local function Drawn(h, hand)
    local m = B.Mine()
    if B.Total(hand.cards) > 21 and m.coin then
        m.coin = nil
        h.coin, h.coinAt = hand.cards[#hand.cards], { h.turn, #hand.cards }
        hand.cards[#hand.cards] = Draw(h)
    end
    local total = B.Total(hand.cards)
    if total > 21 then Settle(hand, "bust")
    elseif #hand.cards >= B.CHARGE then Settle(hand, "charge")
    elseif total == 21 or hand.doubled then hand.stood = true end   -- (21: nothing better to ask for)
end

-- Deal a round: your bet goes in, two cards each
function B.Deal()
    local h = B.hand
    if h and h.phase ~= "done" then return false end
    local m = B.Mine()
    if m.chips < B.MIN then return false end
    B.Relief()
    B.relief = nil
    local bet = B.Bet()
    m.chips, m.staked = m.chips - bet, bet
    B.token = B.token + 1
    local hand = { cards = {}, bet = bet }
    h = { phase = "play", bet = bet, hands = { hand }, turn = 1, you = hand.cards, house = {},
          deck = K.Deck(T.NewSeed() .. "," .. T.NewSeed()), at = 0 }
    B.hand = h
    h.you[1], h.house[1], h.you[2], h.house[2] = Draw(h), Draw(h), Draw(h), Draw(h)
    local yours, theirs = B.Blackjack(h.you), B.Blackjack(h.house)
    if theirs then                                       -- (the house looks: its blackjack shows at once)
        Settle(hand, yours and "push" or "houseBlackjack")
        Finish(h)
    elseif yours then
        if not B.OneFaction(h.you) then Settle(hand, "blackjack")
        elseif m.coin then Settle(hand, "oneFaction")
        else
            m.coin = true
            Settle(hand, "oneFactionCoin")
        end
        Finish(h)
    else
        Changed()
    end
    return true
end

-- A new stack, when you are out of chips
function B.NewStack()
    local m = B.Mine()
    if m.chips >= B.MIN or (B.hand and B.hand.phase ~= "done") then return false end
    B.Relief()
    m.lent = m.lent + B.STACK - m.chips                     -- (the house's chips: owed)
    m.chips, m.playedAt = B.STACK, Now()
    m.most = math.max(m.most, m.chips)
    Changed()
    return true
end

-- The hand you are playing
local function Playing()
    local h = B.hand
    return h and h.phase == "play" and h.hands[h.turn] or nil
end

function B.CanDouble()
    local hand = Playing()
    return hand ~= nil and #hand.cards == 2 and not hand.aces and B.Chips() >= hand.bet
end

function B.CanSplit()
    local hand = Playing()
    return hand ~= nil and not hand.split and #hand.cards == 2 and K.Rank(hand.cards[1]) == K.Rank(hand.cards[2])
        and B.Chips() >= hand.bet
end

-- A move: "h" hit, "s" stand, "d" double, "p" split. true if the house took it
function B.OnMove(payload)
    local h, hand = B.hand, Playing()
    if not hand then return false end
    if payload == "h" then
        hand.cards[#hand.cards + 1] = Draw(h)
        Drawn(h, hand)
    elseif payload == "s" then
        hand.stood = true
    elseif payload == "d" and B.CanDouble() then
        local m = B.Mine()
        m.chips, m.staked = m.chips - hand.bet, h.bet + hand.bet
        h.bet = h.bet + hand.bet
        hand.bet, hand.doubled, h.doubled = 2 * hand.bet, true, true
        hand.cards[#hand.cards + 1] = Draw(h)
        Drawn(h, hand)
    elseif payload == "p" and B.CanSplit() then
        local m = B.Mine()
        m.chips, m.staked = m.chips - hand.bet, h.bet + hand.bet
        local aces = K.Rank(hand.cards[1]) == 14
        local second = { cards = { hand.cards[2] }, bet = hand.bet, split = true, aces = aces }
        hand.split, hand.aces = true, aces
        hand.cards[2] = Draw(h)
        second.cards[2] = Draw(h)
        h.hands[2], h.split, h.bet = second, true, h.bet + second.bet
        for _, one in ipairs(h.hands) do                    -- (Aces: one card each; a 21: nothing better to ask for)
            if aces or B.Total(one.cards) == 21 then one.stood = true end
        end
    else
        return false
    end
    Next(h)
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
    local hand = Playing()
    if hand then
        out.a = { L["Hit"], function() return B.Send("h") end }
        out.x = { L["Stand"], function() return B.Send("s") end }
        if B.CanDouble() then
            out.y = { L["Double: %d more"]:format(hand.bet), function() return B.Send("d") end }
        end
        if B.CanSplit() then
            out.r = { L["Split: %d more"]:format(hand.bet), function() return B.Send("p") end }
        end
    elseif h and h.phase ~= "done" then
        return out
    elseif B.Chips() < B.MIN then
        out.a = { L["A new stack of %d chips"]:format(B.STACK), function() return B.NewStack() end }
    else
        out.a = { L["Deal: bet %d"]:format(B.Bet()), function() return B.Deal() end }
    end
    return out
end

-- The round's end, in words
function B.Said(h)
    local r = h and h.result
    if not r then return "" end
    local net = (h.paid or 0) - h.bet
    local coin = h.coin and (L["The Lucky Coin took a card back."] .. " ") or ""
    if r == "split" then
        if h.charge and net < 0 then return coin .. L["The house's Kodo charges: five cards. You lose %d."]:format(-net) end
        if net > 0 then
            return coin .. (B.Total(h.house) > 21 and L["The house busts. You win %d."] or L["You win %d."]):format(net)
        end
        if net < 0 then return coin .. L["You lose %d."]:format(-net) end
        return coin .. L["Even: your bets come back."]
    end
    if r == "blackjack" then return L["Blackjack! You win %d."]:format(net)
    elseif r == "oneFactionCoin" then return L["Blackjack of one faction! You win %d and the Lucky Coin."]:format(net)
    elseif r == "oneFaction" then return L["Blackjack of one faction pays 2 to 1! You win %d."]:format(net)
    elseif r == "charge" then return coin .. L["Kodo's Charge! Five cards: you win %d."]:format(net)
    elseif r == "win" then return coin .. L["You win %d."]:format(net)
    elseif r == "houseBust" then return coin .. L["The house busts. You win %d."]:format(net)
    elseif r == "push" then return coin .. L["A push: your bet comes back."]
    elseif r == "bust" then return coin .. L["Over 21: you lose %d."]:format(h.bet)
    elseif r == "houseCharge" then return coin .. L["The house's Kodo charges: five cards. You lose %d."]:format(h.bet)
    elseif r == "houseBlackjack" then return L["The house has blackjack. You lose %d."]:format(h.bet) end
    return coin .. L["The house wins. You lose %d."]:format(h.bet)
end

-- The line over one hand of yours: its total; of two, which it is, its bet, and how it ended
function B.Head(h, i)
    local hand = h.hands[i]
    local total = B.Total(hand.cards)
    if #h.hands == 1 then return L["You: %d"]:format(total) end
    if not hand.result then return L["Hand %d: %d, bet %d"]:format(i, total, hand.bet) end
    local net = hand.paid - hand.bet
    if hand.result == "charge" then return L["Hand %d: Kodo's Charge, wins %d"]:format(i, net) end
    if net > 0 then return L["Hand %d: %d, wins %d"]:format(i, total, net) end
    if net < 0 then return L["Hand %d: %d, loses %d"]:format(i, total, -net) end
    return L["Hand %d: %d, a push"]:format(i, total)
end

function B.Describe()
    local m = type(ns.db and ns.db.blackjack) == "table" and B.Mine() or { chips = B.STACK, most = B.STACK, hands = 0, won = 0 }
    local h = B.hand
    local yours = {}
    for i, hand in ipairs(h and h.hands or {}) do
        yours[i] = ("%d%s"):format(B.Total(hand.cards), hand.result and ("=" .. hand.result) or "")
    end
    return ("blackjack: %d chips (most %d), hands %d, won %d%s%s; %s"):format(m.chips, m.most, m.hands, m.won,
        m.coin and ", the Lucky Coin" or "", m.lent and (", debt %d of %d lent"):format(ns.MyPlace.HouseDebt(m), m.lent) or "",
        h and ("hand %s, bet %d, you %s, house %d%s"):format(h.phase, h.bet, table.concat(yours, " and "),
            B.Total(h.house), h.result and (", " .. h.result) or "") or "no hand")
end

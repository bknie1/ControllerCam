-- ControllerCam HUD: Blackjack at your party's table (ns.BlackjackParty), for chips, never gold. The same house and
-- the same rules as Blackjack alone (Blackjack.lua), on a table of Table.lua: the player who opens it hosts, and
-- the host's HUD keeps the rules, the house and the shoe; the others' HUDs send their moves to it and show what it
-- sends back. Up to BP.SEATS players (the window has a place at each edge of the felt for the other two).
-- The user, 2026-12-11: "If playing Blackjack multiplayer, you'd have to bust both the house and the other
-- players." A match: everyone starts with B.STACK chips and the house with B.BANK for each player (one who sits
-- down later brings the house another B.BANK). When the house cannot pay, the richest at the table wins the match;
-- if every player runs out of chips first, the house wins it. A player out of chips watches the rest.
-- Each hand: every player sets a bet (A puts it down); the host's HUD deals once everyone has, or BP.BET_WAIT
-- seconds after the first bet, with those who did (the rest sit that hand out). Then each player in seat order
-- hits, stands or doubles (BP.TURN seconds, then they stand), and the house draws until it beats the best hand
-- standing, as it does alone. Losing bets go into the bank; winners are paid from it in seat order.
-- The shoe is fair (T.Seal): when a fresh shoe is needed, every seat adds a sealed number and the shoe is
-- shuffled from all of them (BP.Shoe). The host's HUD knows the shoe as a dealer does; when the shoe is used up and
-- the next one sealed, the old one's numbers are shown (T.Reveal), and every HUD checks each card it saw dealt from
-- it against the shoe they make. Every card is dealt face up but the house's second, so each HUD keeps its own
-- count from what it saw (a table gives no advice: the coach speaks only in a lesson, alone).
-- Each HUD shows the table from its own seat: the view of the host's state becomes the shapes Blackjack.lua's
-- window reads (B.hand, B.Mine()), with your cards in your row and the other players at the edges; your hand
-- alone, as it was, comes back when you leave. Chips at a party's table are the table's, not kept, and earn no
-- achievements.
-- On the wire (T.State, ";" between fields): j;hand;phase;turn seat;seconds left;bank;shoe;from;drawn;house;shown;
-- winner seat;over;seats;left. drawn: every card of this hand in the order dealt, "??" for the house's hidden card;
-- seats: "/" between table seats, each chips,bet,flag,cards,result,paid. Moves: b<bet>, h, s, d.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, T, B = ns.Cards, ns.Table, ns.Blackjack

local BP = { seen = {}, hands = {}, said = {}, checked = 0, caught = 0 }
ns.BlackjackParty = BP
B.party = BP

BP.GAME, BP.VERSION = "blackjack", 1
BP.SEATS = 3
BP.TURN = 30            -- seconds to play your hand
BP.BET_WAIT = 20        -- seconds after the first bet, before the deal goes ahead without those who have not bet
BP.NEXT = 6             -- seconds a hand's end stays up before the bets
BP.KEEP = 4             -- shoes whose seen cards are kept, to be checked

local function Now() return GetTime and GetTime() or 0 end
local function Me()
    return ns.Comm and ns.Comm.Me() or (UnitName and UnitName("player"))
end

local function Split(text, sep)
    local out, from = {}, 1
    text = text or ""
    while true do
        local a, b = text:find(sep, from, true)
        if not a then out[#out + 1] = text:sub(from); return out end
        out[#out + 1] = text:sub(from, a - 1)
        from = b + 1
    end
end

-- Cards two letters each, "??" a card not shown (kept as false, so places stay)
local function Cards(text)
    local out = {}
    for card in (text or ""):gmatch("..") do out[#out + 1] = card ~= "??" and card or false end
    return out
end

local HIDDEN = "??"
local PHASE = { bet = "b", seal = "s", play = "p", house = "h", done = "d", over = "o" }
local PHASE_OF = { b = "bet", s = "seal", p = "play", h = "house", d = "done", o = "over" }
local RESULT = { blackjack = "B", win = "W", houseBust = "H", push = "P", lose = "L", bust = "X", houseBlackjack = "K" }
local RESULT_OF = {}
for word, letter in pairs(RESULT) do RESULT_OF[letter] = word end

-- A shoe from a sealed key: B.DECKS decks, shuffled together by the key (the same shoe on every HUD)
function BP.Shoe(key)
    local cards = {}
    for d = 1, B.DECKS do
        for _, c in ipairs(K.Deck(key .. "," .. d)) do cards[#cards + 1] = c end
    end
    local shoe = {}
    for i, j in ipairs(T.Order(#cards, key)) do shoe[i] = cards[j] end
    return shoe
end

---------------------------------------------------------------------------
-- The host's game (only on the host's HUD). H = { hand, phase, players = { [name] = { chips, bet, cards, flag,
--   result, paid, short, gone } }, ring = { names in this hand, seat order }, turn, turnId, deadline, bank, shoeN,
--   shoe, at, from, drawn, hole, house, shown, over, winner }
-- flag: w (to bet), b (bet down), p (in the hand, playing), d (in the hand, done), x (sat this hand out),
-- o (out of chips)
---------------------------------------------------------------------------
local H

function BP.Host() return H end

local function NewPlayer() return { chips = B.STACK, bet = 0, cards = {}, flag = "w" } end

local function Publish()
    if H and T.at and T.at.mine then T.State(BP.Encode(), true) end
end
BP.Publish = Publish

function BP.Encode()
    local t = T.at
    local seats = {}
    for i, name in ipairs(t.seats) do
        local p = H.players[name]
        if p then
            local cards = {}
            for k, c in ipairs(p.cards) do cards[k] = c end
            seats[i] = ("%d,%d,%s,%s,%s,%d"):format(p.chips, p.bet, p.gone and "g" or p.flag, table.concat(cards),
                p.result and RESULT[p.result] or "", p.paid or 0)
        else
            seats[i] = "0,0,w,,,0"
        end
    end
    local drawn, house = {}, {}
    for k, c in ipairs(H.drawn or {}) do drawn[k] = (k == H.hole and not H.shown) and HIDDEN or c end
    for k, c in ipairs(H.house or {}) do house[k] = (k == 2 and not H.shown) and HIDDEN or c end
    local left = H.deadline and math.max(0, math.floor(H.deadline - Now() + 0.5)) or 0
    local turn = H.turn and H.ring[H.turn] and T.Seated(t, H.ring[H.turn]) or 0
    return table.concat({ "j", H.hand, PHASE[H.phase], turn, left, H.bank, H.shoeN, H.from or 0, table.concat(drawn),
        table.concat(house), H.shown and 1 or 0, H.winner and (T.Seated(t, H.winner) or 0) or 0, H.over and 1 or 0,
        table.concat(seats, "/"), H.shoe and (#H.shoe - H.at) or B.DECKS * 52 }, ";")
end

local function Draw()
    H.at = H.at + 1
    local c = H.shoe[H.at]
    H.drawn[#H.drawn + 1] = c
    return c
end

-- The players who may bet now: seated, not gone, with chips
local function Eligible()
    local out = {}
    for _, name in ipairs(T.at.seats) do
        local p = H.players[name]
        if p and not p.gone and p.chips >= B.MIN then out[#out + 1] = name end
    end
    return out
end

local Settle, NextTurn, HouseTurn

local function DealCards()
    H.hand = H.hand + 1
    H.phase, H.from, H.drawn, H.house, H.shown, H.deadline = "play", H.at, {}, {}, false, nil
    H.ring = {}
    for _, name in ipairs(T.at.seats) do
        local p = H.players[name]
        if p then
            p.cards, p.result, p.paid, p.short = {}, nil, nil, nil
            if p.flag == "b" then H.ring[#H.ring + 1] = name; p.flag = "p"
            elseif p.flag == "w" then p.flag = "x" end
        end
    end
    for round = 1, 2 do
        for _, name in ipairs(H.ring) do
            local p = H.players[name]
            p.cards[round] = Draw()
        end
        H.house[round] = Draw()
    end
    H.hole = #H.drawn
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        if B.Blackjack(p.cards) then p.flag = "d" end
    end
    if B.Blackjack(H.house) then return Settle() end
    NextTurn(1)
end

-- Deal (the host's HUD): a fresh sealed shoe first when it is used up
function BP.Deal()
    if not (H and H.phase == "bet") then return false end
    local any = false
    for _, p in pairs(H.players) do if p.flag == "b" then any = true end end
    if not any then return false end
    H.deadline, H.betId = nil, (H.betId or 0) + 1
    if H.shoe and #H.shoe - H.at >= B.CUT then
        DealCards()
        return true
    end
    if H.shoe then T.Reveal("s" .. H.shoeN) end                       -- (the shoe used up: its numbers shown)
    H.shoeN = H.shoeN + 1
    H.phase = "seal"
    Publish()
    local n = H.shoeN
    T.Seal("s" .. n, function(key)
        if not (H and H.shoeN == n and H.phase == "seal") then return end
        H.shoe, H.at = BP.Shoe(key), 0
        DealCards()
    end)
    return true
end

-- The next player in this hand still to play, from ring place i; or the house
NextTurn = function(i)
    for k = i, #H.ring do
        local p = H.players[H.ring[k]]
        if p.flag == "p" then
            H.turn, H.turnId = k, (H.turnId or 0) + 1
            local id, name = H.turnId, H.ring[k]
            if p.gone then return BP.OnMove(T.at, name, "s") end
            H.deadline = Now() + BP.TURN
            Publish()
            C_Timer.After(BP.TURN, function()
                if H and H.turnId == id and H.phase == "play" then BP.OnMove(T.at, name, "s") end
            end)
            return
        end
    end
    H.turn = nil
    HouseTurn()
end

local function ToBeat()
    local best
    for _, name in ipairs(H.ring) do
        local cards = H.players[name].cards
        if not B.Blackjack(cards) then
            local total = B.Total(cards)
            if total <= 21 and (not best or total > best) then best = total end
        end
    end
    return best
end

local function HouseStep(hand)
    if not (H and H.hand == hand and H.phase == "house") then return end
    local total = B.Total(H.house)
    local best = ToBeat()
    if total <= 21 and best and (total < 17 or total < best) then
        H.house[#H.house + 1] = Draw()
        Publish()
        C_Timer.After(B.WAIT, function() HouseStep(hand) end)
        return
    end
    Settle()
end

HouseTurn = function()
    H.shown, H.deadline = true, nil
    if not ToBeat() then return Settle() end
    H.phase = "house"
    Publish()
    local hand = H.hand
    C_Timer.After(B.WAIT, function() HouseStep(hand) end)
end

-- The hand is over: as alone (Blackjack.lua), the losing bets into the bank, then the winners paid in seat order
Settle = function()
    H.shown, H.turn, H.deadline = true, nil, nil
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        p.result = B.Result(p.cards, H.house)
        p.paid = B.Back(p.result, p.bet)
        if p.paid == 0 then H.bank = H.bank + p.bet end
    end
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        if p.paid > 0 then
            local owed = p.paid - p.bet
            local paid = math.min(owed, H.bank)
            H.bank = H.bank - paid
            p.paid, p.short = p.bet + paid, paid < owed
        end
        p.chips = p.chips + p.paid
        p.flag = "d"
    end
    local alive = 0
    for _, p in pairs(H.players) do
        if p.chips < B.MIN then p.flag = "o" elseif not p.gone then alive = alive + 1 end
    end
    if H.bank < B.MIN then
        local best
        for _, name in ipairs(T.at.seats) do
            local p = H.players[name]
            if p and (not best or p.chips > H.players[best].chips) then best = name end
        end
        H.over, H.winner = true, best
    elseif alive == 0 then
        H.over, H.winner = true, nil
    end
    H.phase = H.over and "over" or "done"
    Publish()
    local hand = H.hand
    if not H.over then
        C_Timer.After(BP.NEXT, function()
            if H and H.hand == hand and H.phase == "done" then BP.Bets() end
        end)
    end
end

-- Bets for the next hand: whoever has chips puts one down; the players who left are gone now
function BP.Bets()
    for name, p in pairs(H.players) do
        if p.gone then
            H.players[name] = nil
            T.Unseat(name)
        end
    end
    for _, p in pairs(H.players) do
        p.bet = 0
        p.flag = p.chips >= B.MIN and "w" or "o"
    end
    H.phase, H.ring, H.turn, H.deadline = "bet", {}, nil, nil
    Publish()
end

-- A new match at the same table (the host): fresh stacks, and the house's bank again
function BP.NewMatch()
    if not (H and H.phase == "over") then return false end
    local n = 0
    for _, p in pairs(H.players) do p.chips = B.STACK; n = n + 1 end
    H.bank, H.over, H.winner = B.BANK * n, false, nil
    BP.Bets()
    return true
end

-- A move, from a seat (the host's own too)
function BP.OnMove(t, sender, payload)
    if not (H and t and t.mine) then return end
    local p = H.players[sender]
    if not p then return end
    local bet = payload:match("^b(%d+)$")
    if bet then
        if H.phase ~= "bet" or p.flag ~= "w" or p.chips < B.MIN then return end
        bet = math.max(B.MIN, math.min(B.MOST, p.chips, math.floor(tonumber(bet) / B.STEP) * B.STEP))
        p.chips, p.bet, p.flag = p.chips - bet, bet, "b"
        local waiting = false
        for _, name in ipairs(Eligible()) do
            if H.players[name].flag == "w" then waiting = true end
        end
        if not waiting then return BP.Deal() end
        if not H.deadline then                                          -- (the first bet: the others have a while)
            H.deadline, H.betId = Now() + BP.BET_WAIT, (H.betId or 0) + 1
            local id = H.betId
            C_Timer.After(BP.BET_WAIT, function()
                if H and H.betId == id and H.phase == "bet" then BP.Deal() end
            end)
        end
        return Publish()
    end
    if H.phase ~= "play" or H.ring[H.turn] ~= sender or p.flag ~= "p" then return end
    if payload == "h" then
        p.cards[#p.cards + 1] = Draw()
        if B.Total(p.cards) >= 21 then p.flag = "d"; return NextTurn(H.turn + 1) end
        H.turnId = H.turnId + 1                                         -- (a fresh clock for the next card)
        local id = H.turnId
        H.deadline = Now() + BP.TURN
        C_Timer.After(BP.TURN, function()
            if H and H.turnId == id and H.phase == "play" then BP.OnMove(T.at, sender, "s") end
        end)
        return Publish()
    elseif payload == "s" then
        p.flag = "d"
        return NextTurn(H.turn + 1)
    elseif payload == "d" and #p.cards == 2 and p.chips >= p.bet then
        p.chips, p.bet = p.chips - p.bet, 2 * p.bet
        p.cards[#p.cards + 1] = Draw()
        p.flag = "d"
        return NextTurn(H.turn + 1)
    end
end

---------------------------------------------------------------------------
-- The table's handlers (Table.lua)
---------------------------------------------------------------------------
function BP.OnOpened(t)
    H = { hand = 0, phase = "bet", players = { [t.host] = NewPlayer() }, ring = {}, bank = B.BANK, shoeN = 0, at = 0,
          drawn = {}, house = {} }
    BP.Enter()
    Publish()
end

function BP.OnSeated(t, name)
    if not H then return end
    if not H.players[name] then
        local p = NewPlayer()
        if H.phase ~= "bet" then p.flag = "x" end                       -- (bets from the next hand)
        H.players[name] = p
        H.bank = H.bank + B.BANK                                        -- (the house sits down with more)
    end
    Publish()
end

-- A seat leaving: during a hand it stands and goes when the hand is over; between hands it goes now
function BP.OnLeave(t, name)
    if not H then return T.Unseat(name) end
    local p = H.players[name]
    if not p then return T.Unseat(name) end
    local inHand = false
    for _, n in ipairs(H.ring) do if n == name then inHand = true end end
    if inHand and (H.phase == "play" or H.phase == "house" or H.phase == "seal") then
        p.gone = true
        if H.phase == "play" and H.ring[H.turn] == name then return BP.OnMove(t, name, "s") end
        return Publish()
    end
    H.players[name] = nil
    T.Unseat(name)
    if H.phase == "bet" then
        local waiting, any = false, false
        for _, n in ipairs(Eligible()) do
            if H.players[n].flag == "w" then waiting = true end
            if H.players[n].flag == "b" then any = true end
        end
        if any and not waiting then return BP.Deal() end
    end
    Publish()
end

function BP.OnClosed()
    H = nil
    BP.Leave()
end

function BP.OnLeft() BP.Leave() end
function BP.OnSat(t)
    BP.Enter()
    if t and t.state then BP.OnState(t, t.state) end                 -- (the state heard before the seat was ours)
    if B.Refresh then B.Refresh() end
end
function BP.CanSeat() return true end
function BP.Invite(host)
    return L["%s opened a Goblin's Twenty-Two table. Open Goblin's Twenty-Two (/cchud twentytwo) to sit down."]:format(host)
end

---------------------------------------------------------------------------
-- Every HUD: the table seen from your seat
---------------------------------------------------------------------------
BP.view = nil           -- the last state heard, decoded
BP.m = nil              -- the match, from your seat (Blackjack.lua's B.Mine() while you sit here)

function BP.Active() return BP.saved ~= nil end

-- Sitting down: your hand alone is put aside
function BP.Enter()
    if BP.saved then return end
    if B.EndLesson then B.EndLesson() end                       -- (a lesson gives way: it is the real hand that is put aside)
    BP.saved = { hand = B.hand }
    B.hand, BP.view, BP.hands = nil, nil, {}
    BP.m = { chips = B.STACK, bank = 0, seats = {}, most = B.STACK, hands = 0, won = 0, matches = 0, matchesWon = 0 }
end

-- Leaving: your hand alone comes back as it was
function BP.Leave()
    if BP.saved then B.hand = BP.saved.hand end
    BP.saved, BP.view, BP.m, BP.hands = nil, nil, nil, {}
    if B.Refresh then B.Refresh() end
end

function BP.Decode(payload, names)
    local f = Split(payload, ";")
    if f[1] ~= "j" or #f < 15 then return nil end
    local v = { hand = tonumber(f[2]) or 0, phase = PHASE_OF[f[3]] or "bet", turn = tonumber(f[4]) or 0,
                left = tonumber(f[5]) or 0, bank = tonumber(f[6]) or 0, shoeN = tonumber(f[7]) or 0,
                from = tonumber(f[8]) or 0, drawn = Cards(f[9]), house = Cards(f[10]), shown = f[11] == "1",
                winner = tonumber(f[12]) or 0, over = f[13] == "1", seats = {}, cardsLeft = tonumber(f[15]) or 0,
                at = Now() }
    for n, s in ipairs(Split(f[14], "/")) do
        local chips, bet, flag, cards, result, paid = s:match("^(%d+),(%d+),(%a),(%w*),(%a?),(%d+)$")
        if chips then
            v.seats[n] = { name = names and names[n] or "?", chips = tonumber(chips), bet = tonumber(bet), flag = flag,
                           cards = K.Split(cards), result = RESULT_OF[result], paid = tonumber(paid) }
        end
    end
    return v
end

function BP.MySeat()
    local t = T.at
    return t and t.game == BP.GAME and T.Seated(t, Me()) or nil
end

-- What this HUD saw dealt from each shoe, by place in it (to check when its numbers are shown), and the count
local function See(v)
    local seen = BP.seen[v.shoeN]
    if not seen then
        seen = {}
        BP.seen[v.shoeN] = seen
        BP.seen[v.shoeN - BP.KEEP] = nil
    end
    for i, c in ipairs(v.drawn) do
        if c then seen[v.from + i] = c end
    end
end

function BP.Count()
    local v = BP.view
    local n = 0
    for _, c in pairs(v and BP.seen[v.shoeN] or {}) do n = n + B.HiLo(c) end
    return n
end

function BP.Left() return BP.view and BP.view.cardsLeft or B.DECKS * 52 end

-- The view, as Blackjack.lua's window reads it: B.hand (this hand, the same table from deal to end) and BP.m
local function Shape(v)
    local me = BP.MySeat()
    local mine = me and v.seats[me]
    local m = BP.m
    m.chips, m.bank = mine and mine.chips or 0, v.bank
    m.most = math.max(m.most or 0, m.chips)
    m.seats = {}
    for i, s in ipairs(v.seats) do
        if i ~= me and s.flag ~= "g" then m.seats[#m.seats + 1] = { name = s.name, chips = s.chips } end
    end
    m.over, m.winner = nil, nil
    if v.over then
        local winner = v.seats[v.winner]
        if v.winner == me then m.over = "won"
        elseif winner then m.over, m.winner = "richer", winner.name
        else m.over = "lost" end
    end
    if v.phase == "bet" or v.phase == "seal" then return end            -- (the last hand stays on the felt)
    if v.hand == 0 then return end
    local h = BP.hands[v.hand]
    if not h then
        h = { you = {}, house = {}, seats = {} }
        BP.hands = { [v.hand] = h }
        B.hand = h
    end
    local playing = mine and (mine.flag == "p" or mine.flag == "d" or mine.flag == "g" or #mine.cards > 0)
    h.watching = not playing
    h.bet = mine and mine.bet or 0
    h.you = mine and mine.cards or {}
    h.house = {}
    for k, c in ipairs(v.house) do h.house[k] = c or (v.house[1] or "2h") end   -- (a place kept for the hidden card)
    h.shown = v.shown
    h.seats = {}
    for i, s in ipairs(v.seats) do
        if i ~= me and (#s.cards > 0) then
            h.seats[#h.seats + 1] = { name = s.name, bet = s.bet, cards = s.cards, result = s.result, paid = s.paid,
                                      done = s.flag ~= "p" or v.turn ~= i }
        end
    end
    if v.phase == "play" then h.phase = (v.turn == me) and "play" or "seats"
    elseif v.phase == "house" then h.phase = "house"
    else h.phase = "done" end
    if h.phase == "done" then
        h.result, h.paid = mine and mine.result, mine and mine.paid or 0
        h.short = h.result and h.paid > 0 and h.paid < B.Back(h.result, h.bet) or nil
        h.over = m.over
    end
end

function BP.OnState(t, payload)
    if T.at ~= t then return end                                       -- (a table you do not sit at)
    if not BP.saved then BP.Enter() end
    local v = BP.Decode(payload, t.seats)
    if not v then return end
    BP.view = v
    See(v)
    B.shuffled = v.from == 0 and v.phase ~= "bet" and v.phase ~= "seal"   -- (the first hand of a fresh shoe)
    Shape(v)
    local me = BP.MySeat()
    if v.phase == "play" and v.turn == me and me then
        local key = v.hand .. "." .. #(v.seats[me].cards)
        if not BP.said[key] then
            BP.said[key] = true
            if not (B.Shown and B.Shown()) then ns.Say(L["Your turn at the Goblin's Twenty-Two table."]) end
        end
    end
    if B.Refresh then B.Refresh() end
end

function BP.OnPrivate() end

-- A shoe's numbers shown: the shoe they make, checked against every card this HUD saw dealt from it
function BP.OnReveal(t, round, key, ok, names)
    local n = tonumber(tostring(round):match("^s(%d+)$"))
    if not n then return end
    local good = ok
    local seen = BP.seen[n]
    if good and seen then
        local shoe = BP.Shoe(key)
        for i, c in pairs(seen) do
            if shoe[i] ~= c then good = false end
        end
    end
    BP.checked = BP.checked + 1
    BP.fair = { shoe = n, ok = good and true or false }
    if not good then
        BP.caught = BP.caught + 1
        ns.Say(L["The cards of sack %d do not match the table's sealed numbers. The dealer's HUD changed them."]:format(n))
    end
    if B.Refresh then B.Refresh() end
end

---------------------------------------------------------------------------
-- You, at the table: what A, X and Y do, and what is said
---------------------------------------------------------------------------
local function Mine()
    local v, me = BP.view, BP.MySeat()
    return v and me and v.seats[me]
end

function BP.Hosting() return T.at ~= nil and T.at.mine == true end

function BP.Betting()
    local v, s = BP.view, Mine()
    return v ~= nil and v.phase == "bet" and s ~= nil and s.flag == "w" and s.chips >= B.MIN
end

function BP.CanDouble()
    local h, s = B.hand, Mine()
    return h ~= nil and h.phase == "play" and #h.you == 2 and s ~= nil and s.chips >= h.bet
end

function BP.Choices()
    local out = {}
    local v, h = BP.view, B.hand
    if h and h.phase == "play" then
        out.a = { L["Hit"], function() return T.Move("h") end }
        out.x = { L["Stand"], function() return T.Move("s") end }
        if BP.CanDouble() then
            out.y = { L["Double: %d more"]:format(h.bet), function() return T.Move("d") end }
        end
        return out
    end
    if v and v.phase == "over" and BP.Hosting() then
        out.a = { L["A new match"], function() return BP.NewMatch() end }
    elseif BP.Betting() then
        out.a = { L["Toss in %d"]:format(B.Bet()), function() return T.Move("b" .. B.Bet()) end }
    end
    local busy = h and h.phase ~= "done" and not h.watching
    if not busy then
        out.x = { L["Leave the table"], function() return T.Leave() end }
    end
    return out
end

-- What is said between the house's cards and yours, where the table says more than a hand alone; nil: as alone
function BP.Said()
    local v, s, h = BP.view, Mine(), B.hand
    if not v then return L["Sitting down…"] end
    if v.phase == "seal" then return L["Shuffling with every seat's sealed number."] end
    if v.phase == "play" and h and h.phase == "seats" then
        local who = v.seats[v.turn]
        return who and L["%s plays their hand."]:format(who.name) or nil
    end
    if v.phase == "bet" then
        if s and s.flag == "o" then return L["You are out of tokens: you watch the rest of this match."] end
        if s and s.flag == "b" then return L["Your toss-in is down. Waiting for the others."] end
        if s and s.flag == "w" then return ns.ByInput(L["Set your toss-in with the d-pad, then press A to put it down."],
            L["Set your toss-in with %s and %s, then put it down."]:format(L["More"], L["Fewer"])) end
    end
    if h and h.watching and (v.phase == "done" or v.phase == "over" or v.phase == "play" or v.phase == "house") then
        if h.phase == "done" then return L["You sat this hand out."] end
    end
    return nil
end

-- Not at a table: what the Blackjack window offers for a party (X), between your own hands
function BP.Offer()
    if T.at then return nil end
    local h = B.hand
    if h and h.phase ~= "done" then return nil end
    local t = T.Seen(BP.GAME)
    if t then
        if #t.seats < (t.max or BP.SEATS) then return { L["Sit down"], function() return T.Sit(t.host) end } end
        return nil
    end
    if T.Reach() then
        return { L["Open a table"], function() return T.Open(BP.GAME) end }
    end
end

T.Register(BP.GAME, BP)

function BP.Describe()
    local v = BP.view
    return ("blackjack table: %s; shoes checked %d, caught %d"):format(
        v and ("hand %d, %s, %d seats, bank %d, shoe %d"):format(v.hand, v.phase, #v.seats, v.bank, v.shoeN) or "none",
        BP.checked, BP.caught)
end

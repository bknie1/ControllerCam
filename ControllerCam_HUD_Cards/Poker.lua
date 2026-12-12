-- ControllerCam HUD: poker at your party's table (Texas Hold'em, no limit), played for chips, never gold.
-- On a table of Table.lua: the player who opens it hosts, and the host's HUD keeps the rules; the others' HUDs send
-- their moves to it and show what it sends back. Up to six seats, everyone starts with P.STACK chips, blinds
-- P.SMALL and P.BIG, and the game goes on hand after hand until one player has every chip (the host can then
-- start a new game). A player who sits down during a hand plays from the next one.
-- Each hand: the blinds, a fair deal (Table.lua: T.Seal, every seat's sealed number in the shuffle), two cards
-- to each player (by whisper, for them alone), then the betting before the flop, after the flop (three cards on
-- the table), the turn and the river (one each). In each round a player checks or calls, bets or raises (at least
-- the last raise, or the big blind), goes all in, or folds; a turn not taken in P.TURN seconds is a check where
-- that is free, a fold where it is not. The best five of each player's seven cards win (Cards.lua), the pot split
-- into side pots where someone went all in for less, odd chips to the first winner after the dealer.
-- At the hand's end the host's HUD shows every sealed number, and each HUD checks the cards it saw against the
-- deck they make (P.fair): a dealer's HUD that changed a card is caught there.
-- Rules simplified for now: an all-in raise smaller than a full raise does not stop the others raising again.
-- Alone (or in a party, as you like): a table on your HUD alone, you against 1 to 4 NPC players (PokerBot.lua),
-- as the card duel's practice is (Duel.lua). The same rules run it: the NPC players' moves come to the same
-- P.OnMove a guest's would, each one's cards reach that player alone (they do not see yours), and they move about a
-- second apart so you can follow them. Nothing waits on you there: your turn has no clock.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, T = ns.Cards, ns.Table

local P = { raise = 0, views = {}, said = {}, checked = 0, caught = 0 }
ns.Poker = P

P.GAME, P.VERSION = "poker", 1
P.SEATS = 6
P.STACK = 1000          -- chips each player starts a game with
P.SMALL, P.BIG = 10, 20 -- the blinds
P.TURN = 30             -- seconds to take a turn
P.NEXT = 6              -- seconds between hands (after a hand won by folds)
P.SHOWN = 10            -- after a showdown: the cards stay up this long

local function Now() return GetTime and GetTime() or 0 end
local function Me()
    return ns.Comm and ns.Comm.Short(UnitName and UnitName("player")) or (UnitName and UnitName("player"))
end

local PHASE = { wait = "w", seal = "s", bet = "b", show = "d", over = "o" }
local PHASE_OF = { w = "wait", s = "seal", b = "bet", d = "show", o = "over" }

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

---------------------------------------------------------------------------
-- Where the game is played: at a party's table, or alone against NPC players (on this HUD alone)
---------------------------------------------------------------------------
P.practice = nil        -- { t = the table you play at alone }
P.BOTS_MOST = 4         -- NPC players at most (and 1 at least)

function P.Table()
    if P.practice then return P.practice.t end
    return T.Seen(P.GAME)
end

function P.AtTable(t)
    if P.practice then return t == P.practice.t end
    return t ~= nil and T.at == t
end

-- The table the host's game runs on (yours: the one you host, or the one you play at alone)
local function Here() return P.practice and P.practice.t or T.at end

-- A move of yours: to the host's HUD (yours, alone)
function P.Send(payload)
    if P.practice then
        P.OnMove(P.practice.t, P.practice.t.host, payload)
        return true
    end
    return T.Move(payload)
end

-- For one player alone: their cards (alone, the NPC players' go to them, yours to you)
local function Private(name, payload)
    local t = P.practice and P.practice.t
    if not t then return T.Private(name, payload) end
    if name == t.host then return P.OnPrivate(t, payload) end
    if P.Bot then P.Bot.OnPrivate(name, payload) end
end

---------------------------------------------------------------------------
-- The host's game (only on the host's HUD)
---------------------------------------------------------------------------
local H

local function NewPlayer() return { chips = P.STACK, bet = 0, total = 0, waiting = true } end

local function InRing(name)
    for i, n in ipairs(H and H.ring or {}) do if n == name then return i end end
end

local function Post(name, amount)
    local p = H.players[name]
    local a = math.max(0, math.min(amount, p.chips))
    p.chips, p.bet, p.total = p.chips - a, p.bet + a, p.total + a
    if p.chips == 0 then p.allin = true end
    return a
end

local function Needs(name)
    local p = H.players[name]
    return p and not p.folded and not p.allin and (not p.acted or p.bet < H.current)
end

local function NextNeeding(from)
    local n = #H.ring
    for step = 0, n - 1 do
        local i = (from - 1 + step) % n + 1
        if Needs(H.ring[i]) then return i end
    end
end

-- The pots of a hand: the main pot and the side pots, each with who can win it (the players who did not fold and
-- put in at least as much). Chips only folded players put in at a level join the pot above.
function P.Pots(players, ring)
    local levels, sorted = {}, {}
    for _, name in ipairs(ring) do
        local t = players[name].total or 0
        if t > 0 and not levels[t] then levels[t] = true; sorted[#sorted + 1] = t end
    end
    table.sort(sorted)
    local pots, prev, carry = {}, 0, 0
    for _, level in ipairs(sorted) do
        local amount, can = 0, {}
        for _, name in ipairs(ring) do
            local p = players[name]
            amount = amount + math.max(0, math.min(p.total or 0, level) - prev)
            if not p.folded and (p.total or 0) >= level then can[#can + 1] = name end
        end
        local last = pots[#pots]
        if #can == 0 then carry = carry + amount
        elseif last and #last.can == #can then           -- (the same players as the pot below: one pot)
            last.amount = last.amount + amount + carry
            carry = 0
        else
            pots[#pots + 1] = { amount = amount + carry, can = can }
            carry = 0
        end
        prev = level
    end
    if carry > 0 and #pots > 0 then pots[#pots].amount = pots[#pots].amount + carry end
    return pots
end

-- A pot split between its winners (in order from the dealer's left): the odd chips to the first
function P.Share(amount, winners, won)
    local each = math.floor(amount / #winners)
    local rest = amount - each * #winners
    for i, name in ipairs(winners) do
        won[name] = (won[name] or 0) + each + (i <= rest and 1 or 0)
    end
    return won
end

local function Pot()
    local pot = 0
    for _, name in ipairs(H.ring or {}) do pot = pot + (H.players[name].total or 0) end
    return pot
end

function P.Encode()
    local t = Here()
    local seats, ring, results = {}, {}, {}
    for i, name in ipairs(t.seats) do
        local p, cards, flag = H.players[name], "", "w"
        if p then
            if InRing(name) then
                flag = p.folded and "f" or (p.allin and "A" or "a")
                if H.phase == "show" and p.shown and p.cards then cards = p.cards[1] .. p.cards[2] end
            elseif H.started and p.chips <= 0 then flag = "o" end
            if p.gone then flag = "g" end
            seats[i] = ("%d,%d,%s,%s"):format(p.chips, InRing(name) and p.bet or 0, flag, cards)
        else
            seats[i] = "0,0,w,"
        end
    end
    for i, name in ipairs(H.ring or {}) do
        ring[i] = T.Seated(t, name) or 0
        if H.results and H.results[name] then results[#results + 1] = ring[i] .. "," .. H.results[name] end
    end
    local last = ""
    if H.last then last = ("%d,%s,%d"):format(T.Seated(t, H.last[1]) or 0, H.last[2], H.last[3] or 0) end
    local left = (H.phase == "bet" and H.deadline) and math.max(0, math.floor(H.deadline - Now() + 0.5)) or 0
    return table.concat({ "s", H.hand, PHASE[H.phase], H.street or 0,
        H.toAct and (T.Seated(t, H.ring[H.toAct]) or 0) or 0, left, H.current or 0, H.minRaise or P.BIG,
        table.concat(H.board or {}), last, table.concat(seats, "/"), table.concat(ring, ","),
        table.concat(results, "/"), H.winner and (T.Seated(t, H.winner) or 0) or 0, Pot() }, ";")
end

function P.Publish()
    if not H then return end
    if P.practice then return P.OnState(P.practice.t, P.Encode()) end
    if T.at and T.at.mine then T.State(P.Encode(), true) end
end

local function Drop(name)
    if H then H.players[name] = nil end
    if not P.practice then T.Unseat(name) end
end

function P.Turn(i)
    H.toAct = i
    H.turnId = (H.turnId or 0) + 1
    local id, name = H.turnId, H.ring[i]
    if P.practice then                                    -- (alone: no clock; the NPC players take their time)
        H.deadline = nil
        return P.Publish()
    end
    H.deadline = Now() + P.TURN
    P.Publish()
    C_Timer.After(P.TURN, function()
        if H and H.turnId == id and H.phase == "bet" then           -- (time: a free check, else a fold)
            local p = H.players[name]
            if p then P.OnMove(T.at, name, p.bet >= H.current and "c" or "f") end
        end
    end)
end

-- Deal a hand (the host): the blinds, then the sealed deal
function P.Deal()
    local t = Here()
    if not (t and t.mine and H) or H.phase == "seal" or H.phase == "bet" then return false end
    for name, p in pairs(H.players) do
        if p.gone then Drop(name) end
    end
    local live = {}
    for _, name in ipairs(t.seats) do
        local p = H.players[name]
        if p then
            p.waiting = false
            if p.chips > 0 then live[#live + 1] = name end
        end
    end
    local broke = P.practice and H.players[t.host] and H.players[t.host].chips <= 0
    if #live < 2 or broke then                           -- (alone, out of chips: the game is over for you)
        if broke then H.phase, H.winner = "over", nil
        elseif H.started and #live == 1 then H.phase, H.winner = "over", live[1] else H.phase = "wait" end
        H.ring, H.results, H.toAct = live, nil, nil
        P.Publish()
        return false
    end
    H.started, H.winner = true, nil
    H.hand = H.hand + 1
    -- the dealer's button: the next player in after the last hand's dealer (by seat)
    local seats, from = t.seats, H.buttonSeat or 0
    local button
    for step = 1, #seats do
        local name = seats[(from - 1 + step) % #seats + 1]
        local p = H.players[name]
        if p and p.chips > 0 then button = name; break end
    end
    H.buttonSeat = T.Seated(t, button)
    -- the ring: every player in, starting at the dealer's left, the dealer last
    local at = 1
    for i, name in ipairs(live) do if name == button then at = i end end
    H.ring = {}
    for step = 1, #live do H.ring[step] = live[(at - 1 + step) % #live + 1] end
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        p.bet, p.total, p.folded, p.allin, p.acted, p.cards, p.shown, p.best = 0, 0, false, false, false, nil, false, nil
    end
    H.board, H.street, H.minRaise, H.last, H.results, H.toAct, H.deck = {}, 0, P.BIG, nil, nil, nil, nil
    local n = #H.ring
    if n == 2 then                                       -- (two players: the dealer posts the small blind)
        Post(H.ring[2], P.SMALL); Post(H.ring[1], P.BIG)
    else
        Post(H.ring[1], P.SMALL); Post(H.ring[2], P.BIG)
    end
    H.current = 0
    for _, name in ipairs(H.ring) do H.current = math.max(H.current, H.players[name].bet) end
    H.phase = "seal"
    P.Publish()
    local hand = H.hand
    if P.practice then                                    -- (alone: nobody to seal a number against)
        P.Dealt(hand, T.NewSeed() .. "," .. T.NewSeed())
    else
        T.Seal(hand, function(key) P.Dealt(hand, key) end)
    end
    return true
end

-- The sealed numbers are in: the deck, two cards each, and the first turn
function P.Dealt(hand, key)
    if not (H and H.hand == hand and H.phase == "seal") then return end
    H.deck = K.Deck(key)
    local n = #H.ring
    for i, name in ipairs(H.ring) do
        local p = H.players[name]
        p.cards = { H.deck[i], H.deck[n + i] }
        Private(name, "c" .. hand .. ";" .. p.cards[1] .. p.cards[2])
    end
    H.phase = "bet"
    local first = NextNeeding(n == 2 and 2 or (2 % n + 1))   -- (before the flop: after the big blind)
    if first then P.Turn(first) else P.EndStreet() end
end

-- A move (the host's HUD): "f" fold, "c" check or call, "r<to>" bet or raise to that much in this round
function P.OnMove(t, sender, payload)
    if not (H and H.phase == "bet" and H.toAct) then return end
    local name = H.ring[H.toAct]
    if sender ~= name or type(payload) ~= "string" then return end
    local p = H.players[name]
    local kind, amount = payload:sub(1, 1), tonumber(payload:sub(2))
    if kind == "r" and amount then
        local most = p.bet + p.chips
        local to = math.max(math.min(math.floor(amount), most), math.min(H.current + H.minRaise, most))
        if to <= H.current then kind = "c"
        else
            local size, before = to - H.current, H.current
            Post(name, to - p.bet)
            if size >= H.minRaise then
                H.minRaise = size
                for _, other in ipairs(H.ring) do
                    if other ~= name then H.players[other].acted = false end
                end
            end
            H.current = to
            H.last = { name, p.allin and "A" or (before == 0 and "b" or "r"), to }
        end
    end
    if kind == "c" then
        local paid = Post(name, H.current - p.bet)
        H.last = { name, p.allin and paid > 0 and "A" or (paid > 0 and "c" or "k"), p.bet }
    elseif kind == "f" then
        p.folded = true
        H.last = { name, "f", 0 }
    elseif kind ~= "r" then
        return
    end
    p.acted = true
    P.Advance()
end

function P.Advance()
    local alive
    for _, name in ipairs(H.ring) do
        if not H.players[name].folded then
            if alive then alive = false; break end
            alive = name
        end
    end
    if alive then return P.Finish({ [alive] = Pot() }, true) end        -- (everyone else folded)
    local nxt = NextNeeding(H.toAct % #H.ring + 1)
    if nxt then return P.Turn(nxt) end
    P.EndStreet()
end

-- A round of betting is over: the next card(s), or the showdown
function P.EndStreet()
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        p.bet, p.acted = 0, false
    end
    H.current, H.minRaise, H.toAct = 0, P.BIG, nil
    if H.street >= 3 then return P.Showdown() end
    H.street = H.street + 1
    local from = 2 * #H.ring + #H.board + 1
    for i = 0, (H.street == 1 and 3 or 1) - 1 do H.board[#H.board + 1] = H.deck[from + i] end
    local able = 0
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        if not p.folded and not p.allin then able = able + 1 end
    end
    local nxt = able >= 2 and NextNeeding(1)
    if nxt then return P.Turn(nxt) end
    return P.EndStreet()                                  -- (all in: the rest of the cards come out)
end

function P.Showdown()
    local scores = {}
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        if not p.folded then
            local all = { p.cards[1], p.cards[2] }
            for _, c in ipairs(H.board) do all[#all + 1] = c end
            p.best, p.shown = K.Best(all), true
            scores[name] = K.Score(p.best)
        end
    end
    local won = {}
    for _, pot in ipairs(P.Pots(H.players, H.ring)) do
        local top, winners = -1, {}
        for _, name in ipairs(pot.can) do
            local s = scores[name] or -1
            if s > top then top, winners = s, { name }
            elseif s == top then winners[#winners + 1] = name end
        end
        P.Share(pot.amount, winners, won)
    end
    P.Finish(won, false)
end

function P.Finish(won, folded)
    for name, amount in pairs(won) do
        local p = H.players[name]
        if p then p.chips = p.chips + amount end
    end
    H.results, H.phase, H.toAct = won, "show", nil
    local hand = H.hand
    P.Publish()
    if not P.practice then T.Reveal(hand) end
    C_Timer.After(folded and P.NEXT or P.SHOWN, function()
        if H and H.hand == hand and H.phase == "show" then P.Deal() end
    end)
end

-- A new game at the same table (the host): everyone's chips back to the start
function P.NewGame()
    local t = Here()
    if not (H and t and t.mine) or H.phase == "seal" or H.phase == "bet" then return false end
    for _, p in pairs(H.players) do p.chips = P.STACK end
    H.started, H.winner, H.buttonSeat = false, nil, nil
    return P.Deal()
end

---------------------------------------------------------------------------
-- Every HUD: what the host's HUD sends
---------------------------------------------------------------------------
function P.Decode(payload, names)
    local f = Split(payload, ";")
    if f[1] ~= "s" or #f < 15 then return nil end
    local v = { hand = tonumber(f[2]) or 0, phase = PHASE_OF[f[3]] or "wait", street = tonumber(f[4]) or 0,
                toAct = tonumber(f[5]) or 0, left = tonumber(f[6]) or 0, at = Now(), current = tonumber(f[7]) or 0,
                minRaise = tonumber(f[8]) or P.BIG, board = K.Split(f[9]), seats = {}, ring = {}, results = {},
                winner = tonumber(f[14]) or 0, pot = tonumber(f[15]) or 0 }
    local i, kind, amount = (f[10] or ""):match("^(%d+),(%a),(%d+)$")
    if i then v.last = { seat = tonumber(i), kind = kind, amount = tonumber(amount) } end
    for n, s in ipairs(Split(f[11], "/")) do
        local chips, bet, flag, cards = s:match("^(%d+),(%d+),(%a),(%w*)$")
        if chips then
            v.seats[n] = { name = names and names[n] or "?", chips = tonumber(chips), bet = tonumber(bet), flag = flag,
                           cards = K.Split(cards) }
        end
    end
    for s in (f[12] or ""):gmatch("%d+") do v.ring[#v.ring + 1] = tonumber(s) end
    v.button = v.ring[#v.ring]
    for s, amount in (f[13] or ""):gmatch("(%d+),(%d+)") do v.results[tonumber(s)] = tonumber(amount) end
    return v
end

function P.OnState(t, payload)
    local v = P.Decode(payload, t.seats)
    if not v then return end
    v.host = t.host
    local was = P.view
    P.view = v
    P.views[v.hand] = v
    P.views[v.hand - 3] = nil
    local me = P.MySeat()
    if me and v.phase == "bet" and v.toAct == me then
        local key = v.hand .. "." .. v.street .. "." .. (v.last and (v.last.seat .. v.last.kind .. v.last.amount) or "")
        if not P.said[key] then
            P.said[key] = true
            P.raise = P.MinRaiseTo()
            if not (P.Shown and P.Shown()) and not P.practice then ns.Say(L["Your turn at the Five Card Squabble table."]) end
        end
    end
    if was and was.hand ~= v.hand then P.mine = P.mine and P.mine.hand == v.hand and P.mine or nil end
    if P.practice and P.Bot then P.Bot.Think(v) end
    if P.Refresh then P.Refresh() end
end

function P.OnPrivate(t, payload)
    local hand, cards = payload:match("^c(%d+);(%w+)$")
    if hand then P.mine = { hand = tonumber(hand), cards = K.Split(cards) } end
    if P.Refresh then P.Refresh() end
end

-- The numbers shown: the deck they make, checked against every card this HUD saw in that hand
function P.OnReveal(t, round, key, ok, names)
    local hand = tonumber(round)
    local v = P.views[hand]
    local good = ok
    if good and v then
        local deck, n = K.Deck(key), #v.ring
        for i, card in ipairs(v.board) do
            if deck[2 * n + i] ~= card then good = false end
        end
        for pos, seat in ipairs(v.ring) do
            local s = v.seats[seat]
            local want = { deck[pos], deck[n + pos] }
            if s and #s.cards == 2 and not (s.cards[1] == want[1] and s.cards[2] == want[2]) then good = false end
            if seat == P.MySeat() and P.mine and P.mine.hand == hand
                and not (P.mine.cards[1] == want[1] and P.mine.cards[2] == want[2]) then good = false end
        end
    end
    P.checked = P.checked + 1
    P.fair = { hand = hand, ok = good and true or false }
    if not good then
        P.caught = P.caught + 1
        ns.Say(L["The cards of hand %d do not match the table's sealed numbers: the dealer's HUD changed them."]:format(hand))
    end
    if P.Refresh then P.Refresh() end
end

function P.OnOpened(t)
    H = { hand = 0, players = { [t.host] = NewPlayer() }, phase = "wait", board = {}, ring = {} }
    P.view, P.mine, P.fair = nil, nil, nil
    P.Publish()
end

function P.OnSeated(t, name)
    if not H then return end
    if not H.players[name] then H.players[name] = NewPlayer() end
    P.Publish()
end

-- A seat leaving: folded at once, and gone when the hand is over
function P.OnLeave(t, name)
    if not H then return T.Unseat(name) end
    local p = H.players[name]
    if not p then return T.Unseat(name) end
    if InRing(name) and (H.phase == "seal" or H.phase == "bet") then
        p.gone = true
        if not p.folded then
            p.folded = true
            if H.phase == "bet" and H.ring[H.toAct] == name then return P.Advance() end
            local alive = 0
            for _, n in ipairs(H.ring) do if not H.players[n].folded then alive = alive + 1 end end
            if alive <= 1 and H.phase == "bet" then return P.Advance() end
        end
        P.Publish()
    else
        Drop(name)
        P.Publish()
    end
end

function P.OnClosed()
    H = nil
    P.view, P.mine = nil, nil
    if P.Refresh then P.Refresh() end
end

function P.OnLeft()
    P.mine = nil
    if P.Refresh then P.Refresh() end
end

function P.OnSat() if P.Refresh then P.Refresh() end end
function P.CanSeat() return not P.practice end
function P.Invite(host)
    return L["%s opened a Five Card Squabble table for your party. Open Five Card Squabble (/cchud squabble) to sit down."]:format(host)
end

---------------------------------------------------------------------------
-- You, at the table
---------------------------------------------------------------------------
function P.MySeat()
    if P.practice then return 1 end
    local t = T.at
    return t and T.Seated(t, Me()) or nil
end

function P.Hosting()
    if P.practice then return true end
    return T.at ~= nil and T.at.mine == true
end

---------------------------------------------------------------------------
-- Alone, against NPC players
---------------------------------------------------------------------------
-- How many NPC players sit with you (kept between sessions)
function P.Bots()
    local n = tonumber(ns.db and ns.db.pokerBots) or 3
    return math.max(1, math.min(P.BOTS_MOST, math.floor(n)))
end

function P.SetBots(n)
    if P.practice then return P.Bots() end               -- (at the table: leave it to choose again)
    n = math.max(1, math.min(P.BOTS_MOST, math.floor(n or 3)))
    if ns.db then ns.db.pokerBots = n end
    return n
end

function P.Practice()
    if T.at or P.practice or not P.Bot then return false end
    local me = Me() or "?"
    local seats = { me }
    for _, name in ipairs(P.Bot.New(P.Bots(), me)) do seats[#seats + 1] = name end
    P.practice = { t = { id = "practice", game = P.GAME, host = me, seats = seats, max = #seats, mine = true } }
    P.OnOpened(P.practice.t)
    for i = 2, #seats do H.players[seats[i]] = NewPlayer() end
    P.Deal()
    return true
end

function P.EndPractice()
    if not P.practice then return false end
    P.practice, H, P.view, P.mine, P.fair = nil, nil, nil, nil, nil
    if P.Bot then P.Bot.New(0) end
    if P.Refresh then P.Refresh() end
    return true
end

-- An NPC player's move, as a guest's would come
function P.BotMove(name, payload)
    if P.practice then P.OnMove(P.practice.t, name, payload) end
end

-- Leave: the table, or the game alone
function P.Leave()
    if P.practice then return P.EndPractice() end
    return T.Leave()
end

-- Your turn now?
function P.MyTurn()
    local v, me = P.view, P.MySeat()
    return v ~= nil and me ~= nil and v.phase == "bet" and v.toAct == me
end

function P.ToCall()
    local v, me = P.view, P.MySeat()
    local s = v and me and v.seats[me]
    if not s then return 0 end
    return math.max(0, math.min(v.current - s.bet, s.chips))
end

-- The most you can bet to in this round, and the least a raise goes to
function P.MostTo()
    local v, me = P.view, P.MySeat()
    local s = v and me and v.seats[me]
    return s and (s.bet + s.chips) or 0
end

function P.MinRaiseTo()
    local v = P.view
    if not v then return 0 end
    return math.min(math.max(v.current + v.minRaise, P.BIG), P.MostTo())
end

function P.SetRaise(to)
    P.raise = math.max(P.MinRaiseTo(), math.min(P.MostTo(), math.floor(to or 0)))
    return P.raise
end

-- Can you still raise? (more chips than calling takes)
function P.CanRaise()
    local v = P.view
    return v ~= nil and P.MostTo() > v.current
end

-- In the hand now (dealt, not folded)?
function P.InHand()
    local v, me = P.view, P.MySeat()
    local s = v and me and v.seats[me]
    return s ~= nil and (v.phase == "seal" or v.phase == "bet") and (s.flag == "a" or s.flag == "A")
end

-- What A, X and Y do now: { a = { text, fn }, x = ..., y = ... }
function P.Choices()
    local out = {}
    local grouped = ns.Comm and ns.Comm.GroupChannel()
    local t = P.Table()
    local v = P.view
    local n = P.Bots()
    local alone = { n == 1 and L["Play against one NPC player"] or L["Play against %d NPC players"]:format(n),
                    function() return P.Practice() end }
    if not t then
        if grouped then
            out.a = { L["Open a table"], function() return T.Open(P.GAME) end }
            out.y = alone
        else
            out.a = alone
        end
        return out
    end
    if not P.AtTable(t) then
        if #t.seats < (t.max or P.SEATS) then out.a = { L["Sit down"], function() return T.Sit(t.host) end } end
        out.y = alone
        return out
    end
    if P.MyTurn() then
        local call = P.ToCall()
        out.a = { call > 0 and L["Match %d"]:format(call) or L["Pass"], function() return P.Send("c") end }
        if P.CanRaise() then
            local to = P.raise > 0 and P.raise or P.MinRaiseTo()
            local word = to >= P.MostTo() and L["Everything in: %d"] or (v.current > 0 and L["Top it to %d"] or L["Toss in %d"])
            out.x = { word:format(to), function() return P.Send("r" .. to) end }
        end
        out.y = { L["Drop out"], function() return P.Send("f") end }
        return out
    end
    if P.Hosting() and v and (v.phase == "wait" or v.phase == "over") then
        local ready = 0
        for _, s in ipairs(v.seats) do if s.chips > 0 or v.phase == "over" then ready = ready + 1 end end
        if #t.seats >= 2 then
            if v.phase == "over" then out.a = { L["New game"], function() return P.NewGame() end }
            elseif ready >= 2 then out.a = { L["Deal"], function() return P.Deal() end } end
        end
    end
    if not P.InHand() then out.y = { L["Leave the table"], function() return P.Leave() end } end
    return out
end

-- Can you choose how many NPC players sit with you now? (before you sit down with them)
function P.ChoosingBots()
    local t = P.Table()
    return not P.practice and not (t and P.AtTable(t))
end

T.Register(P.GAME, P)

function P.Describe()
    local v = P.view
    return ("poker: %s; your cards %s; deals checked %d, caught %d"):format(
        v and ("hand %d, %s, %d seats%s"):format(v.hand, v.phase, #v.seats, P.practice and ", against NPC players" or "")
            or "no table seen",
        P.mine and table.concat(P.mine.cards, "") or "none", P.checked, P.caught)
end

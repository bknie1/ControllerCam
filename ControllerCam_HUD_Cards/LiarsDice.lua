-- ControllerCam HUD: Liar's Dice at your party's table, or against goblins (ns.LiarsDice), for chips, never gold.
-- The rules: every player starts a game with D.DICE dice under a cup. Each round everyone rolls, and sees only
-- their own dice. The players then bid in turn on all the dice on the table together: "three fives" says that
-- at least three dice under all the cups show a five. ONES ARE WILD: a one counts as whatever face is bid, so
-- bids name the faces two to six only. Each bid must be higher than the last: more dice of any face, or as many
-- of a higher face; never more dice than there are on the table. In place of a bid a player may call:
--   "Liar!"    every cup lifts. If there are fewer dice of that face than the bid said, the bidder loses a die;
--              if the bid holds, the caller does.
--   "Spot on"  every cup lifts. If there are exactly as many as the bid said, everyone else loses a die; if
--              not, the caller does.
-- Whoever lost a die opens the next round (after a spot-on call that was right, the caller does). A player with
-- no dice left is out; the last player with dice wins the game and its pot: everyone puts D.ANTE chips in as a
-- game begins. Your chips are kept between sessions (ns.db.liarsDice), with the games you played and won and the
-- most chips you ever held; out of chips, the table gives you a new stack of D.STACK.
-- On a table of Table.lua, as poker is: the player who opens it hosts, and the host's HUD keeps the rules; the
-- others' HUDs send their moves to it and show what it sends back. Up to D.SEATS seats. A player who sits down
-- during a game plays from the next one. A turn not taken in D.TURN seconds opens with the lowest bid, or calls
-- the bid a lie.
-- A fair roll (Table.lua: T.Seal): every seat adds a sealed number to each round, and the dice are made from all
-- of them together (D.Roll), so no one HUD chooses a roll and none can change after the bidding began. Each
-- player's dice reach that player alone, by whisper. When the cups lift the host's HUD shows every sealed number,
-- and each HUD checks the dice it saw against the ones the numbers make (D.fair): a host's HUD that changed a die
-- is caught there.
-- Alone (or in a party, as you like): a table on your HUD alone, you against 1 to D.BOTS_MOST goblins
-- (LiarsDiceBot.lua). The same rules run it: the goblins' moves come to the same D.OnMove a guest's would, each
-- one's dice reach that goblin alone (they do not see yours), and they move about a second apart so you can
-- follow them. Nothing waits on you there: your turn has no clock.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, T = ns.Cards, ns.Table

local D = { views = {}, said = {}, checked = 0, caught = 0, pick = { 1, 2 } }
ns.LiarsDice = D

D.GAME, D.VERSION = "dice", 1
D.SEATS = 6
D.DICE = 5              -- dice each player starts a game with
D.WILD = 1              -- the face that counts as every face
D.LOW, D.HIGH = 2, 6    -- the faces a bid may name
D.ANTE = 50             -- chips each player puts in the pot as a game begins
D.STACK = 1000          -- chips you start with, and a new stack when you run out
D.TURN = 30             -- seconds to take a turn
D.SHOWN = 9             -- after a call: the dice stay up this long
D.LEAVE_ASK = 5         -- in a game, a second press within this many seconds leaves it

local function Now() return GetTime and GetTime() or 0 end
local function Me()
    return ns.Comm and ns.Comm.Short(UnitName and UnitName("player")) or (UnitName and UnitName("player"))
end

local PHASE = { wait = "w", seal = "s", bid = "b", show = "d", over = "o" }
local PHASE_OF = { w = "wait", s = "seal", b = "bid", d = "show", o = "over" }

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
-- The dice
---------------------------------------------------------------------------
-- The dice of the player at this place in the round's order, from the round's key (every seat's sealed number):
-- the same key, the same dice, on every HUD. Lowest first. (The hash's second half: its first half changes too
-- evenly from one die to the next, which gave five different faces nearly every roll.)
function D.Roll(key, pos, n)
    local roll = {}
    for i = 1, n do
        roll[i] = tonumber(T.Hash(key .. "/" .. pos .. "/" .. i):sub(9, 16), 16) % 6 + 1
    end
    table.sort(roll)
    return roll
end

-- How many of these dice count for a face: the face itself, and every one
function D.Count(roll, face)
    local n = 0
    for _, die in ipairs(roll or {}) do
        if die == face or die == D.WILD then n = n + 1 end
    end
    return n
end

-- Is "q dice of face f" a bid, and higher than the standing one ({ q, f }, or nil for none)?
function D.Higher(q, f, bid)
    if not (type(q) == "number" and type(f) == "number") then return false end
    if q < 1 or q ~= math.floor(q) or f ~= math.floor(f) or f < D.LOW or f > D.HIGH then return false end
    if not bid then return true end
    return q > bid[1] or (q == bid[1] and f > bid[2])
end

-- The fewest dice of face f that make a bid over the standing one, with `total` dice on the table; nil if none
function D.Least(bid, f, total)
    local q = 1
    if bid then q = f > bid[2] and bid[1] or bid[1] + 1 end
    if q > (total or q) then return nil end
    return q
end

-- A die's face as a picture in a line of text, and a bid as it is written: "3 x" and the face
function D.Face(f)
    local art = K.ART["die" .. tostring(f)]
    return art and ("|T" .. art .. ":0|t") or tostring(f)
end

function D.Say(q, f) return ("%d x %s"):format(q, D.Face(f)) end

---------------------------------------------------------------------------
-- Where the game is played: at a party's table, or alone against goblins (on this HUD alone)
---------------------------------------------------------------------------
D.practice = nil        -- { t = the table you play at alone }
D.BOTS_MOST = 4         -- goblins at most (and 1 at least)

function D.Table()
    if D.practice then return D.practice.t end
    return T.Seen(D.GAME)
end

function D.AtTable(t)
    if D.practice then return t == D.practice.t end
    return t ~= nil and T.at == t
end

-- The table the host's game runs on (yours: the one you host, or the one you play at alone)
local function Here()
    if D.practice then return D.practice.t end
    return T.at and T.at.game == D.GAME and T.at or nil
end

-- A move of yours: to the host's HUD (yours, alone)
function D.Send(payload)
    if D.practice then
        D.OnMove(D.practice.t, D.practice.t.host, payload)
        return true
    end
    return T.Move(payload)
end

-- For one player alone: their dice (alone, the goblins' go to them, yours to you)
local function Private(name, payload)
    local t = D.practice and D.practice.t
    if not t then return T.Private(name, payload) end
    if name == t.host then return D.OnPrivate(t, payload) end
    if D.Bot then D.Bot.OnPrivate(name, payload) end
end

---------------------------------------------------------------------------
-- The host's game (only on the host's HUD)
-- H = { game, round, deal (every roll of the table its own number), phase, players = { [name] = { dice, roll,
--       said = { q, f }, waiting, gone } }, ring (who rolled this round, in seat order), toAct (place in the
--       ring), bid = { q, f, by }, call = { kind, by, count, losers }, opens (who bids first next), pot, winner }
---------------------------------------------------------------------------
local H

local function NewPlayer() return { dice = 0, waiting = true } end

local function InRing(name)
    for i, n in ipairs(H and H.ring or {}) do if n == name then return i end end
end

-- The dice on the table this round
local function OnTable()
    local n = 0
    for _, name in ipairs(H.ring) do
        local p = H.players[name]
        n = n + (p.roll and #p.roll or p.dice)
    end
    return n
end

-- The next player of the ring still at the table, from this place on
local function NextActor(from)
    local n = #H.ring
    for step = 0, n - 1 do
        local i = (from - 1 + step) % n + 1
        if not H.players[H.ring[i]].gone then return i end
    end
end

function D.Encode()
    local t = Here()
    local seats, ring = {}, {}
    for i, name in ipairs(t.seats) do
        local p = H.players[name]
        if p then
            local flag = p.gone and "g" or (p.waiting and "w" or (InRing(name) and "a" or "o"))
            local shown = H.phase == "show" and p.roll and table.concat(p.roll) or ""
            seats[i] = ("%d,%s,%s,%d,%d"):format(p.dice, flag, shown, p.said and p.said[1] or 0, p.said and p.said[2] or 0)
        else
            seats[i] = "0,w,,0,0"
        end
    end
    for i, name in ipairs(H.ring) do ring[i] = T.Seated(t, name) or 0 end
    local bid, call = "", ""
    if H.bid then bid = ("%d,%d,%d"):format(H.bid[1], H.bid[2], T.Seated(t, H.bid.by) or 0) end
    if H.call then
        local losers = {}
        for i, name in ipairs(H.call.losers) do losers[i] = T.Seated(t, name) or 0 end
        call = ("%s,%d,%d,%s"):format(H.call.kind, T.Seated(t, H.call.by) or 0, H.call.count, table.concat(losers, "."))
    end
    local left = (H.phase == "bid" and H.deadline) and math.max(0, math.floor(H.deadline - Now() + 0.5)) or 0
    return table.concat({ "s", H.game, H.deal, H.round, PHASE[H.phase],
        H.toAct and (T.Seated(t, H.ring[H.toAct]) or 0) or 0, left, bid, table.concat(seats, "/"),
        table.concat(ring, ","), call, H.winner and (T.Seated(t, H.winner) or 0) or 0, H.pot or 0 }, ";")
end

function D.Publish()
    if not H then return end
    if D.practice then return D.OnState(D.practice.t, D.Encode()) end
    local t = Here()
    if t and t.mine then T.State(D.Encode(), true) end
end

local function Drop(name)
    if H then H.players[name] = nil end
    if not D.practice then T.Unseat(name) end
end

function D.Turn(i)
    H.toAct = i
    H.turnId = (H.turnId or 0) + 1
    local id, name = H.turnId, H.ring[i]
    if D.practice then                                    -- (alone: no clock; the goblins take their time)
        H.deadline = nil
        return D.Publish()
    end
    H.deadline = Now() + D.TURN
    D.Publish()
    C_Timer.After(D.TURN, function()
        if H and H.turnId == id and H.phase == "bid" then           -- (time: the lowest bid, or "Fibber!")
            D.OnMove(Here(), name, H.bid and "l" or ("b1." .. D.LOW))
        end
    end)
end

-- A new game (the host): everyone sitting down puts the ante in and takes D.DICE dice
function D.Start()
    local t = Here()
    if not (t and t.mine and H) or (H.phase ~= "wait" and H.phase ~= "over") then return false end
    local playing = {}
    for _, name in ipairs(t.seats) do
        local p = H.players[name]
        if p and not p.gone then playing[#playing + 1] = name end
    end
    if #playing < 2 then return false end
    for _, name in ipairs(playing) do
        local p = H.players[name]
        p.dice, p.waiting = D.DICE, false
    end
    H.game, H.round, H.winner = H.game + 1, 0, nil
    H.pot = D.ANTE * #playing
    H.ring = playing
    H.opens = playing[(H.game - 1) % #playing + 1]        -- (each game, the next seat opens the first round)
    H.phase = "show"                                      -- (between rounds, for D.NextRound)
    H.call = nil
    return D.NextRound()
end

-- The next round (the host): everyone with dice rolls, sealed; or the game is over
function D.NextRound()
    local t = Here()
    if not (t and t.mine and H) or H.phase == "seal" or H.phase == "bid" then return false end
    local before = H.ring or {}
    for name, p in pairs(H.players) do
        if p.gone then Drop(name) end
    end
    local live, isLive = {}, {}
    for _, name in ipairs(t.seats) do
        local p = H.players[name]
        if p then
            p.said, p.roll = nil, nil
            if not p.waiting and p.dice > 0 then live[#live + 1] = name; isLive[name] = true end
        end
    end
    H.bid, H.call, H.toAct = nil, nil, nil
    if #live < 2 then
        H.ring = live
        if H.game > 0 then H.phase, H.winner = "over", live[1] else H.phase = "wait" end
        D.Publish()
        return false
    end
    -- who bids first: whoever lost a die; if that put them out, the next player after them
    local first = 1
    local at = 1
    for i, name in ipairs(before) do if name == H.opens then at = i end end
    for step = 0, #before - 1 do
        local name = before[(at - 1 + step) % #before + 1]
        if isLive[name] then
            for i, n in ipairs(live) do if n == name then first = i end end
            break
        end
    end
    H.ring, H.first = live, first
    H.round, H.deal = H.round + 1, H.deal + 1
    H.phase = "seal"
    D.Publish()
    local deal = H.deal
    if D.practice then                                    -- (alone: nobody to seal a number against)
        D.Rolled(deal, T.NewSeed() .. "," .. T.NewSeed())
    else
        T.Seal(deal, function(key) D.Rolled(deal, key) end)
    end
    return true
end

-- The sealed numbers are in: everyone's dice, and the first turn
function D.Rolled(deal, key)
    if not (H and H.deal == deal and H.phase == "seal") then return end
    for i, name in ipairs(H.ring) do
        local p = H.players[name]
        p.roll = D.Roll(key, i, p.dice)
        Private(name, "r" .. deal .. ";" .. table.concat(p.roll))
    end
    H.phase = "bid"
    D.Turn(NextActor(H.first or 1) or 1)
end

-- A move (the host's HUD): "b<q>.<f>" a bid of q dice of face f, "l" Liar!, "e" spot on
function D.OnMove(t, sender, payload)
    if not (H and H.phase == "bid" and H.toAct) then return end
    local name = H.ring[H.toAct]
    if sender ~= name or type(payload) ~= "string" then return end
    local q, f = payload:match("^b(%d+)%.(%d)$")
    if q then
        q, f = tonumber(q), tonumber(f)
        if not D.Higher(q, f, H.bid) or q > OnTable() then return end
        H.bid = { q, f, by = name }
        H.players[name].said = { q, f }
        return D.Turn(NextActor(H.toAct % #H.ring + 1))
    end
    if (payload == "l" or payload == "e") and H.bid then return D.Call(payload, name) end
end

-- A call (the host's HUD): the cups lift, the dice are counted, someone loses a die
function D.Call(kind, caller)
    local bid, count, losers = H.bid, 0, {}
    for _, name in ipairs(H.ring) do count = count + D.Count(H.players[name].roll, bid[2]) end
    if kind == "l" then
        losers[1] = count >= bid[1] and caller or bid.by
    elseif count == bid[1] then
        for _, name in ipairs(H.ring) do
            if name ~= caller then losers[#losers + 1] = name end
        end
    else
        losers[1] = caller
    end
    for _, name in ipairs(losers) do
        local p = H.players[name]
        p.dice = math.max(0, p.dice - 1)
    end
    H.call = { kind = kind, by = caller, count = count, losers = losers }
    H.opens = #losers > 1 and caller or losers[1]
    H.phase, H.toAct = "show", nil
    local deal = H.deal
    D.Publish()
    if not D.practice then T.Reveal(deal) end
    C_Timer.After(D.SHOWN, function()
        if H and H.deal == deal and H.phase == "show" then D.NextRound() end
    end)
end

---------------------------------------------------------------------------
-- Every HUD: what the host's HUD sends
---------------------------------------------------------------------------
local function Digits(text)
    local out = {}
    for d in (text or ""):gmatch("%d") do out[#out + 1] = tonumber(d) end
    return out
end

function D.Decode(payload, names)
    local f = Split(payload, ";")
    if f[1] ~= "s" or #f < 13 then return nil end
    local v = { game = tonumber(f[2]) or 0, deal = tonumber(f[3]) or 0, round = tonumber(f[4]) or 0,
                phase = PHASE_OF[f[5]] or "wait", toAct = tonumber(f[6]) or 0, left = tonumber(f[7]) or 0, at = Now(),
                seats = {}, ring = {}, inRing = {}, winner = tonumber(f[12]) or 0, pot = tonumber(f[13]) or 0, total = 0 }
    local q, face, seat = (f[8] or ""):match("^(%d+),(%d+),(%d+)$")
    if q then v.bid = { tonumber(q), tonumber(face), seat = tonumber(seat) } end
    for n, s in ipairs(Split(f[9], "/")) do
        local count, flag, shown, sq, sf = s:match("^(%d+),(%a),(%d*),(%d+),(%d+)$")
        if count then
            v.seats[n] = { name = names and names[n] or "?", count = tonumber(count), flag = flag, dice = Digits(shown) }
            if tonumber(sq) > 0 then v.seats[n].said = { tonumber(sq), tonumber(sf) } end
        end
    end
    for s in (f[10] or ""):gmatch("%d+") do
        local n = tonumber(s)
        v.ring[#v.ring + 1] = n
        v.inRing[n] = #v.ring
    end
    local kind, by, count, losers = (f[11] or ""):match("^(%a),(%d+),(%d+),([%d%.]*)$")
    if kind then
        v.call = { kind = kind, by = tonumber(by), count = tonumber(count), losers = {}, lost = {} }
        for s in losers:gmatch("%d+") do
            v.call.losers[#v.call.losers + 1] = tonumber(s)
            v.call.lost[tonumber(s)] = true
        end
    end
    -- the dice on the table this round (after a call, a seat's count is already one less for the die it lost)
    for _, n in ipairs(v.ring) do
        local s = v.seats[n]
        if s then v.total = v.total + (#s.dice > 0 and #s.dice or (s.count + (v.call and v.call.lost[n] and 1 or 0))) end
    end
    return v
end

function D.OnState(t, payload)
    local v = D.Decode(payload, t.seats)
    if not v then return end
    v.host, v.table = t.host, t.id
    local was = D.view
    D.view = v
    D.views[v.deal] = v
    D.views[v.deal - 3] = nil
    if was and was.deal ~= v.deal then D.mine = D.mine and D.mine.deal == v.deal and D.mine or nil end
    D.Chips(t, v)
    local me = D.MySeat()
    if me and v.phase == "bid" and v.toAct == me then
        local key = v.deal .. "." .. (v.bid and (v.bid[1] .. "." .. v.bid[2]) or "")
        if not D.said[key] then
            D.said[key] = true
            D.leaveAsk = nil
            D.FirstPick()
            if not (D.Shown and D.Shown()) and not D.practice then ns.Say(L["Your turn at the Fibber's Bones table."]) end
        end
    end
    if D.practice and D.Bot then D.Bot.Think(v) end
    if D.Refresh then D.Refresh() end
end

function D.OnPrivate(t, payload)
    local deal, dice = payload:match("^r(%d+);(%d+)$")
    if deal then D.mine = { deal = tonumber(deal), dice = Digits(dice) } end
    if D.Refresh then D.Refresh() end
end

local function Same(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do if a[i] ~= b[i] then return false end end
    return true
end

-- The numbers shown: the dice they make, checked against every die this HUD saw in that round
function D.OnReveal(t, round, key, ok, names)
    local deal = tonumber(round)
    local v = D.views[deal]
    local good = ok
    if good and v then
        for pos, seat in ipairs(v.ring) do
            local s = v.seats[seat]
            if s and #s.dice > 0 and not Same(s.dice, D.Roll(key, pos, #s.dice)) then good = false end
            if seat == D.MySeat() and D.mine and D.mine.deal == deal
                and not Same(D.mine.dice, D.Roll(key, pos, #D.mine.dice)) then good = false end
        end
    end
    D.checked = D.checked + 1
    D.fair = { deal = deal, round = v and v.round or deal, ok = good and true or false }
    if not good then
        D.caught = D.caught + 1
        ns.Say(L["The bones of round %d do not match the table's sealed numbers: the host's HUD changed them."]:format(D.fair.round))
    end
    if D.Refresh then D.Refresh() end
end

function D.OnOpened(t)
    H = { game = 0, round = 0, deal = 0, players = { [t.host] = NewPlayer() }, phase = "wait", ring = {} }
    D.view, D.mine, D.fair = nil, nil, nil
    D.Publish()
end

function D.OnSeated(t, name)
    if not H then return end
    if not H.players[name] then H.players[name] = NewPlayer() end
    D.Publish()
end

-- A seat leaving: its dice stay under its cup for the round, it takes no more turns, and it is gone after it
function D.OnLeave(t, name)
    if not H then return T.Unseat(name) end
    local p = H.players[name]
    if not p then return T.Unseat(name) end
    if not InRing(name) or H.phase == "wait" or H.phase == "over" then
        Drop(name)
        return D.Publish()
    end
    p.gone = true
    if H.phase == "show" then return D.Publish() end
    local left = 0
    for _, n in ipairs(H.ring) do
        if not H.players[n].gone then left = left + 1 end
    end
    if left <= 1 then                                     -- (nobody left to bid against: the game is theirs)
        H.phase = "show"
        return D.NextRound()
    end
    if H.phase == "bid" and H.ring[H.toAct] == name then return D.Turn(NextActor(H.toAct % #H.ring + 1)) end
    D.Publish()
end

function D.OnClosed()
    H = nil
    D.Refund()
    D.view, D.mine = nil, nil
    if D.Refresh then D.Refresh() end
end

function D.OnLeft()
    D.Refund()
    D.mine = nil
    if D.Refresh then D.Refresh() end
end

function D.OnSat() if D.Refresh then D.Refresh() end end
function D.CanSeat() return not D.practice end
function D.Invite(host)
    return L["%s opened a Fibber's Bones table for your party. Open Fibber's Bones (/cchud bones) to sit down."]:format(host)
end

---------------------------------------------------------------------------
-- Your chips (kept): the ante as a game you play in begins, the pot when you win it
---------------------------------------------------------------------------
function D.Mine()
    local db = ns.db
    if type(db.liarsDice) ~= "table" then db.liarsDice = {} end
    local m = db.liarsDice
    m.chips = tonumber(m.chips) or D.STACK
    m.games, m.won, m.most = tonumber(m.games) or 0, tonumber(m.won) or 0, tonumber(m.most) or m.chips
    return m
end

D.stake = nil           -- the game you have an ante in: its key (table and game)

function D.Chips(t, v)
    if not ns.db then return end
    local me = D.MySeat()
    local key = tostring(t.id) .. ":" .. v.game
    if me and v.game > 0 and v.inRing[me] and v.phase ~= "over" and D.stake ~= key and D.staked ~= key then
        local m = D.Mine()
        if m.chips < D.ANTE then
            m.chips = D.STACK
            ns.Say(L["Out of tokens: the table gives you a new stack of %d."]:format(D.STACK))
        end
        m.chips = m.chips - D.ANTE
        D.stake, D.staked = key, key
    end
    if v.phase == "over" and D.stake == key then
        local m = D.Mine()
        m.games = m.games + 1
        if v.winner == me then
            m.chips, m.won = m.chips + v.pot, m.won + 1
        end
        m.most = math.max(m.most, m.chips)
        D.stake = nil
    end
end

-- The table closed under you in the middle of a game: your ante comes back
function D.Refund()
    if not (D.stake and ns.db) then return end
    local m = D.Mine()
    m.chips = m.chips + D.ANTE
    D.stake, D.staked = nil, nil
end

-- You left in the middle of a game: the ante is lost, and the game counts as played
local function Forfeit()
    if not (D.stake and ns.db) then return end
    local m = D.Mine()
    m.games = m.games + 1
    D.stake = nil
end

---------------------------------------------------------------------------
-- You, at the table
---------------------------------------------------------------------------
function D.MySeat()
    if D.practice then return 1 end
    local t = T.at
    return t and t.game == D.GAME and T.Seated(t, Me()) or nil
end

function D.Hosting()
    if D.practice then return true end
    return T.at ~= nil and T.at.game == D.GAME and T.at.mine == true
end

-- Your turn now?
function D.MyTurn()
    local v, me = D.view, D.MySeat()
    return v ~= nil and me ~= nil and v.phase == "bid" and v.toAct == me
end

-- In the game now (dice under your cup, or just lost the last of them)?
function D.InGame()
    local v, me = D.view, D.MySeat()
    return v ~= nil and me ~= nil and v.inRing[me] ~= nil and v.phase ~= "over" and v.phase ~= "wait"
end

-- Your dice this round, or nil
function D.MyDice()
    local v = D.view
    return D.mine and v and D.mine.deal == v.deal and D.mine.dice or nil
end

-- The bid you are setting: { q, f }. Kept to what the rules allow: over the standing bid, no more dice than
-- there are on the table. D.SetPick(q) sets how many, D.SetPick(nil, f) the face (how many then follows: as many
-- as you asked for, or the fewest that still make a bid). D.CanBid(): whether there is a bid for the face picked
function D.SetPick(q, f)
    local v = D.view
    f = math.max(D.LOW, math.min(D.HIGH, math.floor(f or D.pick[2])))
    local total = v and v.total or D.DICE
    local least = D.Least(v and v.bid, f, total) or total
    if q then D.want = math.max(1, math.min(total, math.floor(q))) end   -- (how many you asked for: kept as the face changes)
    q = math.max(least, math.min(total, D.want or 1))
    D.pick = { q, f }
    return q, f
end

function D.CanBid()
    local v = D.view
    return v ~= nil and D.Higher(D.pick[1], D.pick[2], v.bid) and D.pick[1] <= v.total
end

-- As your turn begins: the lowest bid over the standing one, on the face you hold most of
function D.FirstPick()
    local v, mine = D.view, D.MyDice()
    local best, most = D.LOW, -1
    for f = D.LOW, D.HIGH do
        local n = D.Count(mine, f)
        if D.Least(v and v.bid, f, v and v.total) and n >= most then best, most = f, n end
    end
    D.SetPick(1, best)
end

-- Alone, against goblins: how many sit with you (kept between sessions)
function D.Bots()
    local n = tonumber(ns.db and ns.db.diceBots) or 2
    return math.max(1, math.min(D.BOTS_MOST, math.floor(n)))
end

function D.SetBots(n)
    if D.practice then return D.Bots() end               -- (at the table: leave it to choose again)
    n = math.max(1, math.min(D.BOTS_MOST, math.floor(n or 2)))
    if ns.db then ns.db.diceBots = n end
    return n
end

function D.Practice()
    if T.at or D.practice or not D.Bot then return false end
    local me = Me() or "?"
    local seats = { me }
    for _, name in ipairs(D.Bot.New(D.Bots(), me)) do seats[#seats + 1] = name end
    D.practice = { t = { id = "practice", game = D.GAME, host = me, seats = seats, max = #seats, mine = true } }
    D.staked = nil
    D.OnOpened(D.practice.t)
    for i = 2, #seats do H.players[seats[i]] = NewPlayer() end
    D.Start()
    return true
end

function D.EndPractice()
    if not D.practice then return false end
    D.practice, H, D.view, D.mine, D.fair = nil, nil, nil, nil, nil
    if D.Bot then D.Bot.New(0) end
    if D.Refresh then D.Refresh() end
    return true
end

-- A goblin's move, as a guest's would come
function D.BotMove(name, payload)
    if D.practice then D.OnMove(D.practice.t, name, payload) end
end

-- Leave: the table, or the game alone. In the middle of a game it costs you the ante
function D.Leave()
    D.leaveAsk = nil
    if D.InGame() then Forfeit() end
    if D.practice then return D.EndPractice() end
    return T.Leave()
end

-- Can you choose how many goblins sit with you now? (before you sit down with them)
function D.ChoosingBots()
    local t = D.Table()
    return not D.practice and not (t and D.AtTable(t))
end

-- What A, X and Y do now: { a = { text, fn }, x = ..., y = ... }
function D.Choices()
    local out = {}
    local grouped = ns.Comm and ns.Comm.GroupChannel()
    local t = D.Table()
    local v = D.view
    local n = D.Bots()
    local alone = { n == 1 and L["Play against one goblin"] or L["Play against %d goblins"]:format(n),
                    function() return D.Practice() end }
    local leave                                           -- (in a game: asked first, since it costs the ante)
    if not D.InGame() then
        leave = { L["Leave the table"], function() return D.Leave() end }
    elseif D.leaveAsk and Now() - D.leaveAsk < D.LEAVE_ASK then
        leave = { L["Leave: press again"], function() return D.Leave() end }
    else
        leave = { L["Leave the table"], function() D.leaveAsk = Now() return true end }
    end
    if not t then
        if grouped then
            out.a = { L["Open a table"], function() return T.Open(D.GAME) end }
            out.y = alone
        else
            out.a = alone
        end
        return out
    end
    if not D.AtTable(t) then
        if #t.seats < (t.max or D.SEATS) then out.a = { L["Sit down"], function() return T.Sit(t.host) end } end
        out.y = alone
        return out
    end
    if D.MyTurn() then
        if D.CanBid() then
            local q, f = D.pick[1], D.pick[2]
            out.a = { L["Bid %s"]:format(D.Say(q, f)), function() return D.Send("b" .. q .. "." .. f) end }
        end
        if v.bid then
            out.x = { L["Fibber!"], function() return D.Send("l") end }
            out.y = { L["Spot on"], function() return D.Send("e") end }
        else
            out.y = leave                                 -- (opening the bidding: Y is free to leave with)
        end
        return out
    end
    if D.Hosting() and v then
        if v.phase == "over" then
            if #t.seats >= 2 then out.a = { L["New game"], function() return D.Start() end } end
        elseif v.phase == "wait" then
            if #t.seats >= 2 then out.a = { L["Roll"], function() return D.Start() end } end
        elseif v.phase == "show" then
            out.a = { L["Next round"], function() return D.NextRound() end }
        end
    end
    out.y = leave
    return out
end

T.Register(D.GAME, D)

function D.Describe()
    local v = D.view
    local m = type(ns.db and ns.db.liarsDice) == "table" and D.Mine() or { chips = D.STACK, games = 0, won = 0 }
    return ("liar's dice: %s; your dice %s; %d chips, games %d, won %d; rolls checked %d, caught %d"):format(
        v and ("game %d, round %d, %s, %d seats%s"):format(v.game, v.round, v.phase, #v.seats,
            D.practice and ", against goblins" or "") or "no table seen",
        D.MyDice() and table.concat(D.MyDice()) or "none", m.chips, m.games, m.won, D.checked, D.caught)
end

-- ControllerCam HUD: a table for games played by a party (ns.Table). Poker is the first (ControllerCam_HUD_Cards);
-- any game of turns and hidden hands plugs in here: T.Register(game, handlers).
-- How a table works, by the HUD's quiet messages (Comm.lua, topic "tb"), within your group only:
--   * One player opens a table (T.Open) and is its host: the host's HUD keeps the game's rules and its state.
--     Your group hears of it (a line in chat), and anyone in it sits down with a press (T.Sit); the host's HUD
--     gives the seats (up to T.SEATS) and tells the group who sits where. A player who leaves the group, or the
--     table, loses the seat; the host leaving closes the table.
--   * The host's HUD sends the table's state to the group after every change (T.State; anyone in the group can
--     watch), a seat sends its moves (T.Move: only the host's HUD acts on them), and what is for one player alone
--     (the cards in their hand) goes to that player by whisper (T.Private).
--   * A fair deal (T.Seal): every seat adds a random number of its own to each deal, sealed. Each HUD makes its
--     number, tells the group its seal (a hash of it, T.Hash) and whispers the number to the host's; the deck is
--     shuffled from all of them together, so no one HUD chooses the cards. At the hand's end the host's HUD shows
--     every number (T.Reveal), and every HUD checks each against its seal and the cards dealt against the deck
--     the numbers make. The host's HUD knows the cards while the hand is played, as a dealer does; a HUD that was
--     changed to cheat could still peek, and what it changed in the deal shows at the hand's end. The hash keeps
--     honest HUDs honest, nothing stronger: these games are played for chips, never gold.
--   * Nothing of it is sent in a fight, or inside an instance (Comm.Held): it waits, and a turn not taken in time
--     is taken for you by the game (Poker: check, or fold).
-- On the wire (kind letter, then fields; "~" between them):
--   o id~game~version~seats~names   the host: its table, and who sits at it (names in seat order, "," between)
--   x id                            the host: closed       s id   sit down, please   l id   I leave   ? tables?
--   g id~seq~state                  the host: the game's state     a id~move   a seat's move (to the host's HUD)
--   p id~private                    the host, by whisper: for you alone
--   k id~round~seal                 the host: a sealed deal begins, and the host's own seal
--   h id~round~seal                 a seat's seal (to the group)   e id~round~number   its number (to the host)
--   v id~round~name:number,...      the host, at the hand's end: every number

local ADDON, ns = ...
local L = ns.L

local T = { known = {}, games = {}, seals = {}, notified = {}, sent = 0, heard = 0, asked = 0, checked = 0,
            mismatched = 0 }
ns.Table = T

T.TOPIC = "tb"
T.SEATS = 6             -- a table's seats at most
T.SEAL_WAIT = 8         -- seconds the host's HUD waits for every seat's number before dealing with the ones it has
T.ASK_EVERY = 10        -- "what tables are open?" at most this often
T.STALE = 900             -- a guild table not heard of this long (s) is not offered any more
T.KEEP_SEALS = 4        -- the last few deals' numbers are kept, to be checked when they are shown

local function Now() return GetTime and GetTime() or 0 end
local function Me() return ns.Comm and ns.Comm.Me() end
T.random = nil          -- (tests: a stand-in for math.random)

---------------------------------------------------------------------------
-- The seal: a hash of a text (two rounds of 32-bit FNV-1a, in plain arithmetic: Lua here has no bit operations
-- everywhere), and a deterministic shuffle from a key
---------------------------------------------------------------------------
local TWO32 = 4294967296
local function Xor8(a, b)
    local r, place = 0, 1
    for _ = 1, 8 do
        local x, y = a % 2, b % 2
        if x ~= y then r = r + place end
        a, b, place = (a - x) / 2, (b - y) / 2, place * 2
    end
    return r
end

local function Fnv(text, h)
    for i = 1, #text do
        local low = h % 256
        h = h - low + Xor8(low, text:byte(i))
        h = ((h % 256) * 16777216 + h * 403) % TWO32          -- (h * 16777619, kept within 32 bits)
    end
    return h
end

local function Hex(n) return ("%04x%04x"):format(math.floor(n / 65536), n % 65536) end

function T.Hash(text)
    text = tostring(text)
    local a = Fnv(text, 2166136261)
    local b = Fnv(Hex(a) .. text:reverse(), 2166136261)
    return Hex(a) .. Hex(b)
end

-- The numbers 1..n in an order the key decides (the same key, the same order, on every HUD). From the hash's
-- second half: its first half changes too evenly from one place to the next, which put some cards on top of
-- the deck far more often than others.
function T.Order(n, key)
    local order = {}
    for i = 1, n do order[i] = i end
    for i = n, 2, -1 do
        local r = tonumber(T.Hash(key .. "/" .. i):sub(9, 16), 16) % i + 1
        order[i], order[r] = order[r], order[i]
    end
    return order
end

-- A die of `sides` from a text (the same text, the same face, on every HUD): the hash's second half, scaled.
-- (The first half changes too evenly from one roll to the next: odd and even took turns. The second half by
-- remainder still leaned toward the same face twice running; scaled, it measures even.)
function T.Die(text, sides)
    sides = math.max(1, math.floor(tonumber(sides) or 1))
    return math.floor(tonumber(T.Hash(text):sub(9, 16), 16) * sides / 4294967296) + 1
end

function T.NewSeed()
    local R = T.random or math.random
    return ("%d%d"):format(R(10000000, 99999999), R(10000000, 99999999))
end

---------------------------------------------------------------------------
-- Tables
---------------------------------------------------------------------------
-- A table: { id, game, host, seats = { names }, max, seq, mine (you host it), state (the last heard) }
T.at = nil              -- the table you sit at (or host)

-- A game played at the table: its handlers, and its name said in the HUD's hello (so other HUDs know who plays it)
function T.Register(game, handlers)
    T.games[game] = handlers
    if ns.Comm and ns.Comm.Offer then ns.Comm.Offer(game, tonumber(handlers.VERSION) or 1) end
end

local function Seated(t, name)
    if not (t and name) then return nil end
    for i, n in ipairs(t.seats) do if n == name then return i end end
end
T.Seated = Seated

-- Who a table opened now would be for: your party while you are in one, else your guild (nil: no one)
function T.Reach()
    if not ns.Comm then return nil end
    if ns.Comm.GroupChannel() then return "GROUP" end
    if ns.Comm.InGuild() then return "GUILD" end
end

-- A table's messages go where the table was opened (t.reach). The guild's channel is spoken to rarely
-- (Comm.GUILD_EVERY), so at a guild table only its opening, its closing, a question for tables and a seat asked for
-- go there; the play is whispered between the seats (a move and a leaving to the host alone).
local WIDE = { o = true, x = true, s = true, ["?"] = true }
local ASKS = { s = true, ["?"] = true }             -- (said to the guild only: no seat to whisper yet)
local HOST_ONLY = { a = true, l = true }

local function Seats(t, kind)
    local me, out = Me(), {}
    if not t then return out end
    for _, name in ipairs(t.seats) do
        if name ~= me and (not HOST_ONLY[kind] or name == t.host) then out[#out + 1] = name end
    end
    return out
end

local function Send(kind, body, channel, target, opts)
    if not ns.Comm then return false end
    local text, ok, why = kind .. (body or ""), false, nil
    channel = channel or (T.at and T.at.reach) or "GROUP"
    if channel ~= "GUILD" then
        ok, why = ns.Comm.Send(T.TOPIC, text, channel, target, opts)
    else
        if WIDE[kind] then ok, why = ns.Comm.Send(T.TOPIC, text, "GUILD", nil, opts) end
        if not ASKS[kind] then
            for _, name in ipairs(Seats(T.at, kind)) do
                local sent = ns.Comm.Send(T.TOPIC, text, "WHISPER", name,
                    { seated = true, replace = opts and opts.replace and (opts.replace .. name) })
                ok = sent or ok
            end
        end
    end
    if ok then T.sent = T.sent + 1 end
    return ok, why
end

local function Game(t) return t and T.games[t.game] or nil end

local function Tell(t, what, ...)
    local g = Game(t)
    if g and g[what] then
        local ok, err = pcall(g[what], t, ...)
        if not ok then ns.Error(err) end
    end
end

function T.Changed()
    if T.onChange then
        local ok, err = pcall(T.onChange)
        if not ok then ns.Error(err) end
    end
end

function T.Announce()
    local t = T.at
    if not (t and t.mine) then return end
    local g = Game(t)
    Send("o", ns.Comm.Pack(t.id, t.game, g and g.VERSION or 1, t.max, table.concat(t.seats, ",")), t.reach, nil,
        { replace = "tbo" })
end

-- Open a table for your party, or for your guild when you are in no party (you host it). true, or false and why
function T.Open(game)
    if T.at then return false, "seated" end
    local reach = T.Reach()
    if not reach then return false, "no group" end
    if ns.db and ns.db.comm == false then return false, "off" end
    local g = T.games[game]
    if not g then return false, "game" end
    local me = Me()
    if not me then return false, "no name" end
    local R = T.random or math.random
    T.at = { id = tostring(R(10000, 99999)), game = game, host = me, seats = { me }, max = math.min(g.SEATS or T.SEATS, T.SEATS),
             seq = 0, mine = true, reach = reach }
    T.known[me] = T.at
    T.Announce()
    Tell(T.at, "OnOpened")
    T.Changed()
    ns.Note("table: opened %s (%s)", game, T.at.id)
    return true
end

-- Sit at the table this host opened
function T.Sit(host)
    local t = T.known[host]
    if not t or T.at then return false end
    T.pending = host
    Send("s", ns.Comm.Pack(t.id), t.reach)
    return true
end

-- Leave your table (the host closes it)
function T.Leave()
    local t = T.at
    if not t then return false end
    Send(t.mine and "x" or "l", ns.Comm.Pack(t.id))
    T.at, T.pending = nil, nil
    if t.mine then
        T.known[t.host] = nil
        Tell(t, "OnClosed")
    else
        Tell(t, "OnLeft")
    end
    T.Changed()
    return true
end

-- The host: take a seat away (a player who left)
function T.Unseat(name)
    local t = T.at
    if not (t and t.mine) then return end
    local i = Seated(t, name)
    if i and name ~= t.host then
        table.remove(t.seats, i)
        T.Announce()
        T.Changed()
    end
end

-- What tables are open in your party and your guild? (hosts answer)
function T.Ask()
    if T.lastAsk and Now() - T.lastAsk < T.ASK_EVERY then return false end
    if not T.Reach() then return false end
    T.lastAsk = Now()
    T.asked = T.asked + 1
    local sent = false
    if ns.Comm.GroupChannel() then sent = Send("?", "", "GROUP") end
    if ns.Comm.InGuild() then sent = Send("?", "", "GUILD") or sent end
    return sent
end

-- A table you could sit at, or watch: the one you are at, else one opened in your party, else one a guildmate has
-- opened (heard of within T.STALE seconds: a host who logs out sends no word)
function T.Seen(game)
    if T.at and (not game or T.at.game == game) then return T.at end
    local best, bestNear
    for host, t in pairs(T.known) do
        local near = ns.Comm.InGroup(host)
        if (not game or t.game == game) and (near or (t.reach == "GUILD" and Now() - (t.at or 0) <= T.STALE))
            and (not best or (near and not bestNear) or (near == bestNear and (t.at or 0) > (best.at or 0))) then
            best, bestNear = t, near
        end
    end
    return best
end

---------------------------------------------------------------------------
-- The game's messages
---------------------------------------------------------------------------
-- The host: the game's state, to the group, and to your own game at once. opts.snapshot: a newer state replaces
-- one still waiting to go
function T.State(payload, snapshot)
    local t = T.at
    if not (t and t.mine) then return end
    t.seq = (t.seq or 0) + 1
    t.state = payload
    Send("g", t.id .. "~" .. t.seq .. "~" .. payload, nil, nil, snapshot and { replace = "tbg" } or nil)
    Tell(t, "OnState", payload)
    T.Changed()
end

-- A seat: your move (the host's HUD acts on it; the host's own goes straight to its game)
function T.Move(payload)
    local t = T.at
    if not t then return false end
    if t.mine then
        Tell(t, "OnMove", Me(), payload)
        return true
    end
    return Send("a", t.id .. "~" .. payload)
end

-- The host: for one player alone
function T.Private(name, payload)
    local t = T.at
    if not (t and t.mine) then return false end
    if name == Me() then
        Tell(t, "OnPrivate", payload)
        return true
    end
    return Send("p", t.id .. "~" .. payload, "WHISPER", name)
end

---------------------------------------------------------------------------
-- A fair deal
---------------------------------------------------------------------------
local function SealOf(t, round)
    local key = t.id .. "#" .. round
    local s = T.seals[key]
    if not s then
        s = { round = round, commits = {}, seeds = {}, at = Now(), key = key }
        T.seals[key] = s
        local all = {}
        for _, v in pairs(T.seals) do all[#all + 1] = v end
        table.sort(all, function(a, b) return a.at > b.at end)
        for i = T.KEEP_SEALS + 1, #all do T.seals[all[i].key] = nil end
    end
    return s
end

local function Good(s, name)
    return s.seeds[name] and s.commits[name] and T.Hash(s.seeds[name]) == s.commits[name]
end

-- The host: begin a sealed deal for this round (a hand). done(key, names) once every seat's number is in (or
-- after T.SEAL_WAIT seconds, with the numbers that came): key makes the deck (T.Order)
function T.Seal(round, done)
    local t = T.at
    if not (t and t.mine) then return false end
    local s = SealOf(t, round)
    local me = Me()
    s.who, s.done, s.finished = {}, done, false
    for i, n in ipairs(t.seats) do s.who[i] = n end
    s.seeds[me] = T.NewSeed()
    s.commits[me] = T.Hash(s.seeds[me])
    Send("k", ns.Comm.Pack(t.id, round, s.commits[me]))
    C_Timer.After(T.SEAL_WAIT, function() T.SealCheck(t, round, true) end)
    T.SealCheck(t, round)
    return true
end

function T.SealCheck(t, round, late)
    local s = T.seals[t.id .. "#" .. round]
    if not s or s.finished or not s.who then return end
    for _, name in ipairs(s.who) do
        if not Good(s, name) and not late then return end
    end
    s.finished = true
    local names, seeds = {}, {}
    for _, name in ipairs(s.who) do
        if Good(s, name) then names[#names + 1], seeds[#seeds + 1] = name, s.seeds[name] end
    end
    s.names, s.deck = names, table.concat(seeds, ",")
    if #names < #s.who then ns.Note("table: dealt round %s with %d of %d numbers", tostring(round), #names, #s.who) end
    local ok, err = pcall(s.done, s.deck, names)
    if not ok then ns.Error(err) end
end

-- The host, at the hand's end: every number, for every HUD to check
function T.Reveal(round)
    local t = T.at
    local s = t and t.mine and T.seals[t.id .. "#" .. round]
    if not (s and s.names) then return false end
    local list = {}
    for i, name in ipairs(s.names) do list[i] = name .. ":" .. s.seeds[name] end
    return Send("v", ns.Comm.Pack(t.id, round, table.concat(list, ",")))
end

---------------------------------------------------------------------------
-- Hearing the group
---------------------------------------------------------------------------
local function FromHost(sender, id)
    local t = T.known[sender]
    if t and t.id == id then return t end
end

local HEAR = {}

HEAR.o = function(f, sender, channel)
    local id, game, version, max, names = f[1], f[2], tonumber(f[3]) or 1, tonumber(f[4]) or T.SEATS, f[5] or ""
    if not T.games[game] then return end
    local seats = {}
    for n in names:gmatch("[^,]+") do seats[#seats + 1] = n end
    if seats[1] ~= sender then return end
    local me = Me()
    local t = T.known[sender]
    local fresh = not t or t.id ~= id
    if fresh then
        if t and T.at == t then T.at = nil; Tell(t, "OnClosed") end
        t = { id = id, game = game, host = sender, version = version }
        T.known[sender] = t
    end
    t.seats, t.max, t.at = seats, math.min(max, T.SEATS), Now()
    if channel == "GUILD" then t.reach = "GUILD" elseif channel ~= "WHISPER" then t.reach = "GROUP" end
    if T.at == t and not Seated(t, me) then              -- (no longer at it: the host took the seat away)
        T.at = nil
        Tell(t, "OnLeft")
    elseif not T.at and T.pending == sender and Seated(t, me) then
        T.at, T.pending = t, nil
        Tell(t, "OnSat")
    end
    if fresh and not T.notified[sender .. id] and not Seated(t, me) then
        T.notified[sender .. id] = true
        local g = T.games[game]
        if g and g.Invite then ns.Say(g.Invite(sender)) end
    end
    T.Changed()
end

HEAR.x = function(f, sender)
    local t = FromHost(sender, f[1])
    if not t then return end
    T.known[sender] = nil
    if T.at == t then T.at = nil; Tell(t, "OnClosed") end
    T.Changed()
end

HEAR["?"] = function() T.Announce() end

HEAR.s = function(f, sender, channel)
    local t = T.at
    if not (t and t.mine and t.id == f[1]) then return end
    local welcome = ns.Comm.InGroup(sender) or (t.reach == "GUILD" and channel == "GUILD")
    if not Seated(t, sender) and #t.seats < t.max and welcome then
        local g = Game(t)
        if not (g and g.CanSeat) or g.CanSeat(t, sender) then
            t.seats[#t.seats + 1] = sender
            Tell(t, "OnSeated", sender)
        end
    end
    T.Announce()                                          -- (seated or not: the asker learns where it stands)
    T.Changed()
end

HEAR.l = function(f, sender)
    local t = T.at
    if not (t and t.mine and t.id == f[1] and Seated(t, sender)) then return end
    Tell(t, "OnLeave", sender)                            -- (the game says when the seat goes: after the hand)
end

local function Rest(body)
    local id, rest = body:match("^([^~]*)~(.*)$")
    return id, rest
end

local RAW = {}

RAW.g = function(body, sender)
    local id, seq, payload = body:match("^([^~]*)~(%d+)~(.*)$")
    local t = id and FromHost(sender, id)
    seq = tonumber(seq)
    if not (t and seq) or seq <= (t.seq or 0) then return end
    t.seq, t.state = seq, payload
    Tell(t, "OnState", payload)
    T.Changed()
end

RAW.a = function(body, sender)
    local id, payload = Rest(body)
    local t = T.at
    if not (t and t.mine and t.id == id and Seated(t, sender)) then return end
    Tell(t, "OnMove", sender, payload)
end

RAW.p = function(body, sender, channel)
    local id, payload = Rest(body)
    local t = T.at
    if channel ~= "WHISPER" or not (t and t.host == sender and t.id == id) then return end
    Tell(t, "OnPrivate", payload)
    T.Changed()
end

HEAR.k = function(f, sender)                              -- a sealed deal begins: our number, sealed
    local t = FromHost(sender, f[1])
    if not t then return end
    local s = SealOf(t, f[2])
    s.commits[sender] = f[3]
    local me = Me()
    if T.at == t and Seated(t, me) and not s.seeds[me] then
        s.seeds[me] = T.NewSeed()
        s.commits[me] = T.Hash(s.seeds[me])
        Send("h", ns.Comm.Pack(t.id, f[2], s.commits[me]))
        Send("e", ns.Comm.Pack(t.id, f[2], s.seeds[me]), "WHISPER", sender)
    end
end

HEAR.h = function(f, sender)                              -- a seat's seal, heard by everyone
    local t
    for _, k in pairs(T.known) do if k.id == f[1] then t = k end end
    if not t then return end
    local s = SealOf(t, f[2])
    if not s.commits[sender] then s.commits[sender] = f[3] end
    if t.mine then T.SealCheck(t, f[2]) end
end

HEAR.e = function(f, sender, channel)                     -- a seat's number, for the host's HUD
    local t = T.at
    if channel ~= "WHISPER" or not (t and t.mine and t.id == f[1] and Seated(t, sender)) then return end
    local s = T.seals[t.id .. "#" .. f[2]]
    if not s or s.finished then return end
    s.seeds[sender] = f[3]
    T.SealCheck(t, f[2])
end

HEAR.v = function(f, sender)                              -- every number shown: checked against its seal
    local t = FromHost(sender, f[1])
    if not t then return end
    local s = T.seals[t.id .. "#" .. f[2]]
    local ok, names, seeds = s ~= nil, {}, {}
    for name, seed in (f[3] or ""):gmatch("([^:,]+):([^,]+)") do
        names[#names + 1], seeds[#seeds + 1] = name, seed
        if not (s and s.commits[name] and T.Hash(seed) == s.commits[name]) then ok = false end
    end
    if #names == 0 then ok = false end
    T.checked = T.checked + 1
    if not ok then T.mismatched = T.mismatched + 1 end
    Tell(t, "OnReveal", f[2], table.concat(seeds, ","), ok, names)
    T.Changed()
end

-- Whose word a table takes: your party's; your guild's on the guild's channel (the server sends that to members
-- alone); and a whisper from your party, from the host of a guild table, or from a seat at yours
local function Welcome(sender, channel)
    if channel == "PARTY" or channel == "RAID" then return ns.Comm.InGroup(sender) end
    if channel == "GUILD" then return true end
    if channel ~= "WHISPER" then return false end
    if ns.Comm.InGroup(sender) then return true end
    local k, t = T.known[sender], T.at
    if k and k.reach == "GUILD" then return true end
    return t ~= nil and t.reach == "GUILD" and Seated(t, sender) ~= nil
end

if ns.Comm then
    ns.Comm.Listen(T.TOPIC, function(body, sender, channel)
        if not Welcome(sender, channel) or ns.Comm.Ignored(sender) then return end
        T.heard = T.heard + 1
        local kind, rest = body:sub(1, 1), body:sub(2)
        if RAW[kind] then return RAW[kind](rest, sender, channel) end
        local hear = HEAR[kind]
        if hear then hear(ns.Comm.Unpack(rest), sender, channel) end
    end)
end

-- The group changed: seats of players who left it go; a table whose host left it is gone
local function Roster()
    local t = T.at
    if t and t.mine and t.reach ~= "GUILD" then               -- (a guild table does not turn on your party)
        if not ns.Comm.GroupChannel() then
            T.at, T.known[t.host] = nil, nil
            Tell(t, "OnClosed")
        else
            for i = #t.seats, 2, -1 do
                if not ns.Comm.InGroup(t.seats[i]) then Tell(t, "OnLeave", t.seats[i]) end
            end
            T.Announce()                                  -- (someone new may have joined the group)
        end
    end
    for host, k in pairs(T.known) do
        if not k.mine and k.reach ~= "GUILD" and not ns.Comm.InGroup(host) then
            T.known[host] = nil
            if T.at == k then T.at = nil; Tell(k, "OnClosed") end
        end
    end
    T.Changed()
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event)
    if event == "PLAYER_LOGOUT" then T.Leave() else Roster() end     -- (a guild table hears nothing else of it)
end))
pcall(events.RegisterEvent, events, "GROUP_ROSTER_UPDATE")
pcall(events.RegisterEvent, events, "PLAYER_LOGOUT")

function T.Describe()
    local tables = {}
    for host, t in pairs(T.known) do
        tables[#tables + 1] = ("%s's %s (%d seats%s)"):format(host, t.game, #t.seats, T.at == t and ", yours" or "")
    end
    table.sort(tables)
    return ("tables: %s; sent %d, heard %d, asked %d; deals checked %d, not matching %d"):format(
        #tables > 0 and table.concat(tables, ", ") or "none", T.sent, T.heard, T.asked, T.checked, T.mismatched)
end

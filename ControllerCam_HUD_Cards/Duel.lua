-- ControllerCam HUD: the card duel (ns.Duel), two players at a table of Table.lua, or you against the training
-- dummy (practice, DuelBot.lua). The trading card game of docs/card-game.md; its cards are in DuelCards.lua.
-- The rules: each player has a Stronghold of D.HEALTH; the first to bring the other's to 0 wins. A deck is ten
-- cards (four Strikes, four Guards and two of the player's class) and the cards they took in the draft. Each starts
-- with five cards in hand. Players take turns; each turn gives D.ENERGY energy to spend on cards. At the start of
-- your turn your block from last turn falls away, your banners act, and you draw until you hold five (the
-- attacker, who goes second, draws to six on their first turn). An attack takes away block first, then health. The
-- first player is the defender: they set up against the raid their watcher saw coming, and play no attacks on the
-- first turn. When the draw pile runs out, the discards are shuffled into a new one. A banner stays in play; a card
-- marked "once a match" is gone once played. After D.LAST_TURN turns the higher Stronghold wins.
-- The draft: each player brings up to D.BRING of the creature cards they earned; the pool is all of them, and the
-- two take turns picking (snake order: A, B, B, A, A, ...), the attacker first. Every card goes home with its owner
-- after the match.
--
-- Hidden hands, and why the host's HUD does not deal here (as it does at poker): each HUD keeps its own deck.
--   * A match begins with a sealed exchange: the host's HUD seals a number for its deck and a second one, its
--     salt; the guest's HUD answers with the seal of its deck's number, its salt in the open and the cards it
--     brings; then the host's salt is shown. A deck's order comes from its owner's number with the other player's
--     salt (T.Order), so neither player chooses their own order and neither knows the other's. The two salts
--     together decide who defends first, and every die the cards roll.
--   * The match is a public log of picks and plays (D.Fold reads it): every HUD runs the same rules on it, so the
--     Strongholds, block and energy are the same everywhere and nobody's HUD can change the numbers. A HUD knows
--     its own hand (it can work out its own draws); of the other's it knows only how many cards there are.
--   * When the match is over both numbers are shown, and every HUD plays the log again with both decks known: a
--     card played that was not in that player's hand then is caught (D.fair).
-- Every match you play is kept in a short record (ns.db.cardDuelLog, the debug report shows it): what you played,
-- how long it took and who won, so what is fun and what is not can be told from it.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local T = ns.Table
local D = ns.Duel

D.GAME, D.VERSION = "duel", 2
D.SEATS = 2
D.HEALTH = 40           -- each Stronghold
D.ENERGY = 3            -- each turn
D.HAND = 5              -- cards in hand at the start, and drawn up to each turn
D.TURN = 45             -- seconds to take a turn
D.PICK = 20             -- seconds to take a draft pick
D.LAST_TURN = 40        -- the match ends after this many turns: the higher Stronghold wins
D.MISSED = 2            -- turns in a row let run out: the match is given up
D.SEAL_WAIT = 12        -- seconds the host's HUD waits for the guest's seal
D.LOG_MOST = 30         -- matches kept in the record

local function Now() return GetTime and GetTime() or 0 end
local function Me() return ns.Comm and ns.Comm.Short(UnitName and UnitName("player")) or (UnitName and UnitName("player")) end
local C = D.CARDS

---------------------------------------------------------------------------
-- The log: the draft's picks and the match's plays, each by a place ("." ends a turn)
---------------------------------------------------------------------------
D.PLACES = "123456789abcdefghijk"           -- places 1..20 (in a deck, or in the draft's pool)

function D.Place(i) return D.PLACES:sub(i, i) end
function D.Index(ch) return D.PLACES:find(ch, 1, true) end

local function Split(text, sep)
    local out, from = {}, 1
    text = text or ""
    while true do
        local a = text:find(sep, from, true)
        if not a then out[#out + 1] = text:sub(from); return out end
        out[#out + 1] = text:sub(from, a - 1)
        from = a + 1
    end
end
D.Split = Split

local function Find(list, x)
    for i, y in ipairs(list) do if y == x then return i end end
end

-- A deck's order: its owner's number, the other player's salt, the match
function D.Key(seed, salt, match)
    if not (seed and salt and seed ~= "" and salt ~= "") then return nil end
    return seed .. "/" .. salt .. "/" .. tostring(match)
end

-- Who defends first (1 the host, 2 the guest): from both salts. The other picks first in the draft
function D.First(salt1, salt2)
    return tonumber(T.Hash(salt1 .. "/" .. salt2):sub(1, 6), 16) % 2 + 1
end

---------------------------------------------------------------------------
-- The draft
---------------------------------------------------------------------------
-- Who takes the nth pick: snake order, A, B, B, A, A, B, B, ...
function D.Picker(n, first)
    return math.floor(n / 2) % 2 == 0 and first or 3 - first
end

-- The draft as it stands: { pool = { keys }, from = { seat that brought each }, taken = { [i] = seat },
-- cards = { [1] = { keys }, [2] = { keys } }, next = seat to pick or nil, done }
function D.Draft(v)
    local d = { pool = {}, from = {}, taken = {}, cards = { {}, {} } }
    if v.pool and v.pool ~= "" then
        for i, key in ipairs(Split(v.pool, ",")) do
            if C[key] then
                d.pool[#d.pool + 1] = key
                d.from[#d.pool] = #d.pool <= (v.brought or 0) and 1 or 2
            end
            if i >= 2 * D.BRING then break end
        end
    end
    local first = 3 - (v.first or 1)
    local n = 0
    for ch in (v.picks or ""):gmatch(".") do
        local i = D.Index(ch)
        if i and d.pool[i] and not d.taken[i] then
            n = n + 1
            local who = D.Picker(n, first)
            d.taken[i] = who
            table.insert(d.cards[who], d.pool[i])
        end
    end
    d.n = n
    d.done = n >= #d.pool
    if not d.done then d.next = D.Picker(n + 1, first) end
    return d
end

---------------------------------------------------------------------------
-- The match: its rules
---------------------------------------------------------------------------
-- One player's side. With its key the draw pile holds the cards themselves; without it (the other player's
-- side) only how many there are (0s)
local function NewSide(deck, key)
    local s = { health = D.HEALTH, block = 0, energy = 0, chilled = 0, played = 0, bear = false, deck = deck,
                draw = {}, hand = {}, discard = {}, gone = {}, banners = {}, bannerKeys = {}, shuffles = 0, key = key,
                venom = 0, venomTurns = 0, dazed = 0, surge = 0, hold = false, attacks = 0, tribes = {}, used = {} }
    if key then
        for i, place in ipairs(T.Order(#deck, key)) do s.draw[i] = place end
    else
        for i = 1, #deck do s.draw[i] = 0 end
    end
    return s
end

local function Draw(s, upto)
    while #s.hand < upto do
        if #s.draw == 0 then
            if #s.discard == 0 then return end
            s.shuffles = s.shuffles + 1                      -- (the discards, shuffled into a new draw pile)
            table.sort(s.discard)
            if s.key then
                for i, o in ipairs(T.Order(#s.discard, s.key .. "#" .. s.shuffles)) do s.draw[i] = s.discard[o] end
            else
                for i = 1, #s.discard do s.draw[i] = 0 end
            end
            s.discard = {}
        end
        s.hand[#s.hand + 1] = table.remove(s.draw, 1)
    end
end

local function Hit(o, amount, pierce)
    local shield = math.max(0, o.block - (pierce or 0))
    local soak = math.min(shield, amount)
    o.block = o.block - soak
    o.health = o.health - (amount - soak)
    return amount - soak
end

local function Count(s, field, tribe)
    local n = 0
    for _, key in ipairs(s.bannerKeys) do
        local c = C[key]
        if not tribe or c.tribe == tribe then n = n + (c[field] or 0) end
    end
    return n
end

-- A die of `sides`: from both salts, the turn and how many were rolled before (the same on every HUD)
local function Roll(f, sides)
    f.rolls = (f.rolls or 0) + 1
    return tonumber(T.Hash((f.dice or "") .. "/" .. f.turn .. "/" .. f.rolls):sub(1, 8), 16) % math.max(1, sides) + 1
end

-- The start of a turn: block falls away (unless it holds), poison works, banners act, energy, the draw
local function Begin(f, who, turn)
    local s, o = f.sides[who], f.sides[3 - who]
    local keep = false
    for _, key in ipairs(s.bannerKeys) do keep = keep or C[key].keep == true end
    if not (s.hold or keep) then s.block = 0 end
    s.hold = false
    s.energy = math.max(0, D.ENERGY + s.surge - s.dazed)
    s.surge, s.dazed, s.played, s.bear, s.attacks, s.tribes = 0, 0, 0, false, 0, {}
    if s.venomTurns > 0 then
        s.health = s.health - s.venom
        s.venomTurns = s.venomTurns - 1
        if s.health <= 0 then f.winner = 3 - who; return end
    end
    for _, key in ipairs(s.bannerKeys) do
        local c = C[key]
        if c.heal then s.health = math.min(D.HEALTH, s.health + c.heal) end
        if c.ward then s.block = s.block + c.ward end
        if c.each and turn > 1 then Hit(o, c.each) end
    end
    if o.health <= 0 then f.winner = who; return end
    Draw(s, turn == 2 and D.HAND + 1 or D.HAND)
end

-- Does it attack? (on the defender's first turn, no card that does may be played)
local function Attacks(c) return (c.attack or 0) > 0 or c.roll ~= nil end

-- Can this card be played now? true, or false and why ("hand", "energy", "first", "opener", "health", "over")
function D.CanPlay(f, who, place)
    if f.winner or f.over then return false, "over" end
    local s = f.sides[who]
    local key = s and s.deck[place]
    local c = key and C[key]
    if not c then return false, "hand" end
    if s.key then
        if not Find(s.hand, place) then return false, "hand" end
    elseif #s.hand == 0 or Find(s.discard, place) or Find(s.gone, place) or Find(s.banners, place) then
        return false, "hand"
    end
    if c.cost > s.energy then return false, "energy" end
    if f.turn == 1 and Attacks(c) then return false, "first" end
    if c.opener and s.played > 0 then return false, "opener" end
    if c.hurt and s.health <= c.hurt then return false, "health" end
    return true
end

-- What a card does, played by `who` (its cost paid, the card itself moved by Play): attack, block, dealt, rolls
local function Apply(f, who, key)
    local s, o = f.sides[who], f.sides[3 - who]
    local c = C[key]
    local attack, block = c.attack or 0, c.block or 0
    local rolls
    if c.roll then
        rolls = {}
        for i = 1, c.roll do rolls[i] = Roll(f, 6); attack = attack + rolls[i] end
    end
    if c.finish and o.health <= c.finish then attack = c.finish end
    if c.pack and s.attacks > 0 then attack = attack + c.pack end
    if c.kin and c.tribe then attack = attack + c.kin * (s.tribes[c.tribe] or 0) end
    if s.bear and not c.both then attack, block, s.bear = attack + block, block + attack, false end
    if f.turn == 1 then attack = 0 end
    if attack > 0 then
        attack = attack + Count(s, "sharpen") + (c.tribe and Count(s, "kinSharpen", c.tribe) or 0)
        if s.chilled > 0 then attack, s.chilled = math.max(0, attack - s.chilled), 0 end
    end
    if block > 0 then block = block + Count(s, "harden") end
    s.block = s.block + block
    if c.shatter then o.block = 0 end
    local dealt = attack > 0 and Hit(o, attack, c.burn and 9999 or c.pierce) or 0
    if c.leech then s.health = math.min(D.HEALTH, s.health + dealt) end
    if c.venom then o.venom, o.venomTurns = c.venom, c.turns or 1 end
    if c.chill then o.chilled = c.chill end
    if c.daze then o.dazed = o.dazed + c.daze end
    if c.surge then s.surge = s.surge + c.surge end
    if c.hold then s.hold = true end
    if c.hurt then s.health = s.health - c.hurt end
    if c.energy then s.energy = s.energy + c.energy end
    if c.both then s.bear = true end
    if c.draw then
        local more = (c.kinDraw and (s.tribes[c.tribe] or 0) > 0) and c.kinDraw or 0
        Draw(s, #s.hand + c.draw + more)
    end
    if c.raise and #s.discard > 0 then
        local back = table.remove(s.discard)
        s.hand[#s.hand + 1] = s.key and back or 0
    end
    if c.banner then s.bannerKeys[#s.bannerKeys + 1] = key end
    if Attacks(c) then s.attacks = s.attacks + 1 end
    if c.tribe then s.tribes[c.tribe] = (s.tribes[c.tribe] or 0) + 1 end
    if c.steal then                                          -- (a random card of their deck, for you, free)
        local options = {}
        for _, k in ipairs(o.deck) do if not C[k].steal then options[#options + 1] = k end end
        if #options > 0 then
            local k = options[Roll(f, #options)]
            local a2, b2, d2 = Apply(f, who, k)
            f.stole = { key = k, attack = a2, block = b2, dealt = d2 }
        end
    end
    if o.health <= 0 then f.winner = who end
    if s.health <= 0 and not f.winner then f.winner = 3 - who end
    return attack, block, dealt, rolls
end

local function Play(f, who, place)
    if not D.CanPlay(f, who, place) then return false end
    local s = f.sides[who]
    local key = s.deck[place]
    local c = C[key]
    table.remove(s.hand, s.key and Find(s.hand, place) or 1)
    s.energy = s.energy - c.cost
    s.played = s.played + 1
    s.used[key] = (s.used[key] or 0) + 1
    f.stole = nil
    local attack, block, dealt, rolls = Apply(f, who, key)
    if c.banner then s.banners[#s.banners + 1] = place
    elseif c.exhaust then s.gone[#s.gone + 1] = place
    else s.discard[#s.discard + 1] = place end
    f.last = { who = who, key = key, attack = attack, dealt = dealt, block = block, rolls = rolls, stole = f.stole }
    return true
end
D.Play, D.Begin, D.Apply, D.NewSide = Play, Begin, Apply, NewSide   -- (a card played, a turn begun, on a match laid out by hand: tests)

-- The match, played from its log: { sides = { [1], [2] }, draft, turn, toAct, winner, over, ok, last }. keys[i]:
-- the key of a deck this HUD knows (its own; both once the numbers are shown)
function D.Fold(v, keys)
    local f = { sides = {}, ok = true, turn = 0, dice = (v.salt1 or "") .. "/" .. (v.s2 or "") }
    f.draft = D.Draft(v)
    for i = 1, 2 do
        f.sides[i] = NewSide(D.Deck(v.classes[i], f.draft.cards[i]), keys and keys[i])
        Draw(f.sides[i], D.HAND)
    end
    local turns = Split(v.log, ".")
    for n, plays in ipairs(turns) do
        if n > D.LAST_TURN then f.over = true; break end
        local who = n % 2 == 1 and v.first or 3 - v.first
        f.turn, f.toAct = n, who
        f.last = nil
        Begin(f, who, n)
        if f.winner then break end
        for i = 1, #plays do
            local place = D.Index(plays:sub(i, i))
            if not (place and Play(f, who, place)) then
                f.ok, f.bad = false, { turn = n, place = place }
                return f
            end
            if f.winner then break end
        end
        if f.winner then break end
    end
    if f.over and not f.winner then
        local a, b = f.sides[1].health, f.sides[2].health
        f.winner = a > b and 1 or (b > a and 2 or 0)
    end
    return f
end

---------------------------------------------------------------------------
-- Where the match is played: at a party's table, or in practice against the training dummy (on this HUD alone)
---------------------------------------------------------------------------
D.practice = nil        -- { t = the practice table }

function D.Table()
    if D.practice then return D.practice.t end
    return T.Seen(D.GAME)
end

function D.AtTable(t)
    if D.practice then return t == D.practice.t end
    return t ~= nil and T.at == t
end

function D.MySeat()
    if D.practice then return 1 end
    local t = T.at
    return t and t.game == D.GAME and T.Seated(t, Me()) or nil
end

function D.Hosting()
    if D.practice then return true end
    return T.at ~= nil and T.at.mine == true and T.at.game == D.GAME
end

-- A move of yours: to the host's HUD (yours, at practice)
function D.Send(payload)
    if D.practice then
        D.OnMove(D.practice.t, Me(), payload)
        return true
    end
    return T.Move(payload)
end

---------------------------------------------------------------------------
-- The host's match (only on the host's HUD). The host is seat 1, the guest seat 2.
---------------------------------------------------------------------------
local H
D.secret = nil          -- this HUD's own numbers for the match it plays: { match, seed, salt }

local PHASE = { wait = "w", seal = "s", draft = "r", play = "p", over = "o" }
local PHASE_OF = { w = "wait", s = "seal", r = "draft", p = "play", o = "over" }

function D.MyClass()
    local ok, _, class = pcall(UnitClass, "player")
    return ok and type(class) == "string" and class or "WARRIOR"
end

-- The cards you bring, still yours (as the draft's pool writes them: keys, "," between)
local function Brought(list)
    local out, seen = {}, {}
    for _, key in ipairs(list or {}) do
        if D.SET_OF[key] and not seen[key] and #out < D.BRING then out[#out + 1] = key; seen[key] = true end
    end
    return out
end
D.Brought = Brought

function D.Encode()
    local left = 0
    if (H.phase == "play" or H.phase == "draft") and H.deadline then
        left = math.max(0, math.floor(H.deadline - Now() + 0.5))
    end
    return table.concat({ "d", H.match, PHASE[H.phase], H.first or 0, H.log or "", left, H.classes[1] or "",
        H.classes[2] or "", H.c1 or "", H.k1 or "", H.c2 or "", H.s2 or "", H.salt1 or "", H.seed1 or "",
        H.seed2 or "", H.ended or "", table.concat(H.pool or {}, ","), H.brought or 0, H.picks or "" }, ";")
end

function D.Publish()
    if not H then return end
    if D.practice then return D.OnState(D.practice.t, D.Encode()) end
    if T.at and T.at.mine and T.at.game == D.GAME then T.State(D.Encode(), true) end
end

local function HostView(log, picks)
    return { classes = H.classes, first = H.first, log = log or H.log, pool = table.concat(H.pool or {}, ","),
             brought = H.brought, picks = picks or H.picks, salt1 = H.salt1, s2 = H.s2 }
end

local function Fold(log)
    return D.Fold(HostView(log), { D.Key(D.secret and D.secret.match == H.match and D.secret.seed, H.s2, H.match) })
end

local function Over(ended)
    H.phase, H.ended, H.deadline, H.toAct = "over", ended, nil, nil
    H.seed1 = D.secret and D.secret.match == H.match and D.secret.seed or nil
    D.Publish()
end

local function Turn()
    local f = Fold(H.log)
    if f.winner then return Over(f.winner == 0 and "t" or ("w" .. f.winner)) end
    H.toAct = f.toAct
    H.deadline = Now() + D.TURN
    H.turnId = (H.turnId or 0) + 1
    local id, who = H.turnId, f.toAct
    D.Publish()
    C_Timer.After(D.TURN, function()
        if not (H and H.turnId == id and H.phase == "play") then return end
        H.missed[who] = (H.missed[who] or 0) + 1                -- (time: the turn ends; twice running, given up)
        if H.missed[who] >= D.MISSED then return Over("f" .. (3 - who)) end
        H.log = H.log .. "."
        Turn()
    end)
end

-- The next pick of the draft, or the match when it is done
local function Pick()
    local d = D.Draft(HostView())
    if d.done then
        H.phase, H.log = "play", ""
        return Turn()
    end
    H.phase = "draft"
    H.deadline = Now() + D.PICK
    H.turnId = (H.turnId or 0) + 1
    local id, n = H.turnId, d.n
    D.Publish()
    C_Timer.After(D.PICK, function()                          -- (time: the first card left is taken for them)
        if not (H and H.turnId == id and H.phase == "draft") then return end
        local now = D.Draft(HostView())
        if now.n ~= n then return end
        for i = 1, #now.pool do
            if not now.taken[i] then H.picks = H.picks .. D.Place(i); break end
        end
        Pick()
    end)
end

-- A match (the host): the sealed exchange first
function D.Start()
    local t = D.Table()
    if not (t and D.AtTable(t) and D.Hosting() and H) or #t.seats < 2 then return false end
    if H.phase == "seal" or H.phase == "play" or H.phase == "draft" then return false end
    H.match = H.match + 1
    H.phase, H.log, H.ended, H.first, H.toAct, H.picks = "seal", "", "", nil, nil, ""
    H.classes = { D.MyClass() }
    H.pool = Brought(D.Bringing())
    H.brought = #H.pool
    H.c2, H.s2, H.salt1, H.seed1, H.seed2, H.missed = nil, nil, nil, nil, nil, {}
    D.secret = { match = H.match, seed = T.NewSeed(), salt = T.NewSeed() }
    H.c1, H.k1 = T.Hash(D.secret.seed), T.Hash(D.secret.salt)
    D.Publish()
    local match = H.match
    C_Timer.After(D.SEAL_WAIT, function()                     -- (no answer: back to waiting)
        if H and H.match == match and H.phase == "seal" then H.phase = "wait"; D.Publish() end
    end)
    return true
end

-- A move (the host's HUD): "h<seal>,<salt>,<class>,<cards>" the guest's seal (its cards "." between); "k<place>" a
-- draft pick; "p<place>" a card; "e" the turn's end; "v<number>" the guest's number, shown at the end
function D.OnMove(t, sender, payload)
    if not (H and type(payload) == "string") then return end
    local seat = T.Seated(t, sender)
    local kind, rest = payload:sub(1, 1), payload:sub(2)
    if kind == "h" and seat == 2 and H.phase == "seal" then
        local seal, salt, class, cards = rest:match("^(%x+),(%d+),(%u*),?([%w%.]*)$")
        if not seal then return end
        H.c2, H.s2, H.classes[2] = seal, salt, D.CLASS[class] and class or "WARRIOR"
        local theirs = Brought(Split(cards, "."))
        for _, key in ipairs(theirs) do
            if cards ~= "" then H.pool[#H.pool + 1] = key end
        end
        H.salt1 = D.secret.salt
        H.first = D.First(H.salt1, H.s2)
        return Pick()
    elseif kind == "v" and seat == 2 and H.phase == "over" and not H.seed2 then
        if rest:match("^%d+$") then H.seed2 = rest; D.Publish() end
        return
    elseif kind == "k" and H.phase == "draft" then
        local d = D.Draft(HostView())
        local i = D.Index(rest)
        if #rest ~= 1 or not i or not d.pool[i] or d.taken[i] or d.next ~= seat then return end
        H.picks = H.picks .. rest
        return Pick()
    end
    if H.phase ~= "play" or seat ~= H.toAct then return end
    H.missed[seat] = 0
    if kind == "e" then
        H.log = H.log .. "."
        return Turn()
    elseif kind == "p" then
        local place = D.Index(rest)
        if not place or #rest ~= 1 then return end
        local log = H.log .. rest
        local f = Fold(log)
        if not f.ok then return end                           -- (a card that cannot be played now)
        H.log = log
        if f.winner then return Over(f.winner == 0 and "t" or ("w" .. f.winner)) end
        D.Publish()
    end
end

-- The host: give up (leaving during a match)
local function GiveUp(name, t)
    local seat = t and T.Seated(t, name)
    if H and seat and (H.phase == "play" or H.phase == "seal" or H.phase == "draft") then
        if H.phase == "seal" then H.phase = "wait"; D.Publish() else Over("f" .. (3 - seat)) end
    end
end

---------------------------------------------------------------------------
-- Every HUD: what the host's HUD sends
---------------------------------------------------------------------------
function D.Decode(payload)
    local f = Split(payload, ";")
    if f[1] ~= "d" or #f < 19 then return nil end
    local blank = function(x) return x ~= "" and x or nil end
    return { match = tonumber(f[2]) or 0, phase = PHASE_OF[f[3]] or "wait", first = tonumber(f[4]) or 1, log = f[5],
             left = tonumber(f[6]) or 0, at = Now(), classes = { blank(f[7]), blank(f[8]) }, c1 = blank(f[9]),
             k1 = blank(f[10]), c2 = blank(f[11]), s2 = blank(f[12]), salt1 = blank(f[13]), seed1 = blank(f[14]),
             seed2 = blank(f[15]), ended = f[16] or "", pool = f[17] or "", brought = tonumber(f[18]) or 0,
             picks = f[19] or "" }
end

-- The keys this HUD knows for the match in view
local function Keys(v)
    local keys, me = {}, D.MySeat()
    local s = D.secret and D.secret.match == v.match and D.secret or nil
    if me == 1 and s then keys[1] = D.Key(s.seed, v.s2, v.match) end
    if me == 2 and s then keys[2] = D.Key(s.seed, v.salt1, v.match) end
    return keys
end

-- Both numbers shown: every play checked against the hand it came from
local function Check(v)
    local ok = v.seed1 and v.seed2 and v.salt1 and T.Hash(v.seed1) == v.c1 and T.Hash(v.salt1) == v.k1
        and T.Hash(v.seed2) == v.c2
    if ok then
        local f = D.Fold(v, { D.Key(v.seed1, v.s2, v.match), D.Key(v.seed2, v.salt1, v.match) })
        local w = v.ended:match("^w(%d)$")
        ok = f.ok and (not w or tonumber(w) == f.winner)
    end
    D.checked = D.checked + 1
    D.fair = { match = v.match, ok = ok and true or false }
    if not ok then
        D.caught = D.caught + 1
        ns.Say(L["The plays of card duel %d do not match the sealed decks: a HUD played a card it did not hold."]:format(v.match))
    end
end

-- The match kept in the record, once it is over (you played it)
local function Record(v, t)
    local me = D.MySeat()
    local f = v.f
    if not (me and f) then return end
    local id = (D.practice and "practice" or t.id) .. "#" .. v.match
    if D.recorded == id then return end
    D.recorded = id
    local db = ns.db
    if type(db.cardDuelLog) ~= "table" then db.cardDuelLog = {} end
    local how, w = v.ended:match("^(%a)(%d?)$")
    w = tonumber(w)
    local them = 3 - me
    local used = {}
    for key, n in pairs(f.sides[me].used) do used[key] = n end
    table.insert(db.cardDuelLog, 1, {
        at = time and time() or 0, bot = D.practice ~= nil, against = t.seats[them] or "?", class = v.classes[me],
        theirs = v.classes[them], result = how == "t" and "even" or (w == me and "won" or "lost"),
        gaveUp = how == "f" or nil, turns = f.turn, health = f.sides[me].health, theirHealth = f.sides[them].health,
        used = used, drafted = f.draft.cards[me],
    })
    while #db.cardDuelLog > D.LOG_MOST do table.remove(db.cardDuelLog) end
end

function D.OnState(t, payload)
    local v = D.Decode(payload)
    if not v then return end
    v.host = t.host
    local me = D.MySeat()
    if me == 2 and v.phase == "seal" and not (D.secret and D.secret.match == v.match) then
        D.secret = { match = v.match, seed = T.NewSeed(), salt = T.NewSeed() }
        D.Send("h" .. T.Hash(D.secret.seed) .. "," .. D.secret.salt .. "," .. D.MyClass() .. ","
            .. table.concat(Brought(D.Bringing()), "."))
    end
    if (v.phase == "play" or v.phase == "over" or v.phase == "draft") and v.classes[1] and v.classes[2] then
        v.f = D.Fold(v, Keys(v))
        if not v.f.ok and not (D.fair and D.fair.match == v.match) then      -- (a play the rules do not allow)
            D.fair = { match = v.match, ok = false }
            D.caught = D.caught + 1
            ns.Say(L["The plays of card duel %d break its rules: the host's HUD let a card through it should not."]:format(v.match))
        end
    end
    if me == 2 and v.phase == "over" and not v.seed2 and D.secret and D.secret.match == v.match and not D.secret.shown then
        D.secret.shown = true
        D.Send("v" .. D.secret.seed)
    end
    if v.phase == "over" and v.seed1 and v.seed2 and not (D.fair and D.fair.match == v.match and D.fair.host == v.host) then
        Check(v)
        D.fair.host = v.host
    end
    if v.phase == "over" and v.f then Record(v, t) end
    local was = D.view
    D.view = v
    if not (was and was.match == v.match and was.phase == v.phase) then D.pick = 1 end
    local mine = me and ((v.phase == "play" and v.f and v.f.toAct == me)
        or (v.phase == "draft" and v.f and v.f.draft.next == me))
    if mine then
        local key = v.host .. "." .. v.match .. "." .. v.phase .. "." .. (v.phase == "play" and v.f.turn or v.f.draft.n)
        if not D.said[key] then
            D.said[key] = true
            D.pick = 1
            if not (D.Shown and D.Shown()) and not D.practice then ns.Say(L["Your turn in the card duel."]) end
        end
    end
    if D.practice and D.Bot then D.Bot.Think(v) end
    if D.Refresh then D.Refresh() end
end

function D.OnOpened(t)
    H = { match = 0, phase = "wait", classes = {}, missed = {} }
    D.view, D.fair, D.secret = nil, nil, nil
    D.Publish()
end

function D.OnSeated() D.Publish() end

function D.OnLeave(t, name)
    GiveUp(name, t)
    T.Unseat(name)
    if H and H.phase ~= "play" and H.phase ~= "seal" and H.phase ~= "draft" then D.Publish() end
end

function D.OnClosed()
    H = nil
    D.view = nil
    if D.Refresh then D.Refresh() end
end

function D.OnLeft()
    if D.Refresh then D.Refresh() end
end

function D.OnSat() if D.Refresh then D.Refresh() end end
function D.CanSeat() return not D.practice end
function D.Invite(host)
    return L["%s opened a card duel table for your party. Open the card duel (/cchud duel) to sit down."]:format(host)
end

---------------------------------------------------------------------------
-- Practice against the training dummy
---------------------------------------------------------------------------
function D.BotName() return L["Training dummy"] end

function D.Practice()
    if T.at or D.practice then return false end
    local me = Me() or "?"
    D.practice = { t = { id = "practice", game = D.GAME, host = me, seats = { me, D.BotName() }, max = 2, mine = true } }
    if D.Bot then D.Bot.New() end
    D.OnOpened(D.practice.t)
    D.Start()
    return true
end

function D.EndPractice()
    if not D.practice then return false end
    D.practice, H, D.view, D.secret = nil, nil, nil, nil
    if D.Bot then D.Bot.New() end
    if D.Refresh then D.Refresh() end
    return true
end

-- The bot's move, as a guest's would come
function D.BotMove(payload)
    if D.practice then D.OnMove(D.practice.t, D.BotName(), payload) end
end

-- Leave: the table, or practice
function D.Leave()
    if D.practice then return D.EndPractice() end
    return T.Leave()
end

---------------------------------------------------------------------------
-- You, at the table
---------------------------------------------------------------------------
function D.MyTurn()
    local v, me = D.view, D.MySeat()
    return v ~= nil and v.f ~= nil and me ~= nil and v.phase == "play" and v.f.toAct == me
end

function D.MyPick()
    local v, me = D.view, D.MySeat()
    return v ~= nil and v.f ~= nil and me ~= nil and v.phase == "draft" and v.f.draft.next == me
end

-- Your hand: the deck places of the cards you hold
function D.Hand()
    local v, me = D.view, D.MySeat()
    local s = v and v.f and me and v.f.sides[me]
    return s and s.key and s.hand or {}
end

-- What the row of cards shows now: your hand (playing), the draft's pool (drafting), or your collection
function D.Row()
    local v = D.view
    local t = D.Table()
    local here = t and D.AtTable(t) and v and v.host == t.host
    if here and v.phase == "play" and v.f then
        local out = {}
        for _, place in ipairs(D.Hand()) do out[#out + 1] = { key = v.f.sides[D.MySeat()].deck[place], place = place } end
        return "hand", out
    elseif here and v.phase == "draft" and v.f then
        local out = {}
        for i, key in ipairs(v.f.draft.pool) do
            out[#out + 1] = { key = key, place = i, from = v.f.draft.from[i], taken = v.f.draft.taken[i] }
        end
        return "draft", out
    end
    local out = {}
    for _, key in ipairs(D.CREATURE) do out[#out + 1] = { key = key, owned = D.Owns(key) } end
    return "cards", out
end

function D.Picked()
    local _, row = D.Row()
    if #row == 0 then return nil end
    D.pick = math.max(1, math.min(D.pick or 1, #row))
    return row[D.pick]
end

function D.Move(step)
    local _, row = D.Row()
    local n = #row
    if n == 0 then return end
    D.pick = ((D.pick or 1) - 1 + step) % n + 1
end

local function Bringing(key)
    for _, k in ipairs(D.Bringing()) do if k == key then return true end end
    return false
end
D.IsBrought = Bringing

-- What A, X and Y do now: { a = { text, fn }, x = ..., y = ... }
function D.Choices()
    local out = {}
    local grouped = ns.Comm and ns.Comm.GroupChannel()
    local t = D.Table()
    local v = D.view
    local kind = D.Row()
    local item = D.Picked()
    local practise = { L["Practise against the training dummy"], function() return D.Practice() end }
    if kind == "cards" and item and item.owned then
        out.x = { Bringing(item.key) and L["Leave it at home"] or L["Bring it to the draft"],
                  function() return D.Bring(item.key) end }
    end
    if not t then
        if grouped then
            out.a = { L["Open a table"], function() return T.Open(D.GAME) end }
            out.y = practise
        else
            out.a = practise
        end
        return out
    end
    if not D.AtTable(t) then
        if #t.seats < D.SEATS then out.a = { L["Sit down"], function() return T.Sit(t.host) end } end
        out.y = practise
        return out
    end
    local me = D.MySeat()
    if D.MyTurn() then
        if item and item.place and D.CanPlay(v.f, me, item.place) then
            out.a = { L["Play %s"]:format(D.Name(item.key)), function() return D.Send("p" .. D.Place(item.place)) end }
        end
        out.x = { L["End your turn"], function() return D.Send("e") end }
    elseif D.MyPick() then
        if item and item.place and not item.taken then
            out.a = { L["Take %s"]:format(D.Name(item.key)), function() return D.Send("k" .. D.Place(item.place)) end }
        end
    elseif D.Hosting() and #t.seats >= 2 and (not v or v.phase == "wait" or v.phase == "over") then
        out.a = { v and v.phase == "over" and L["Play again"] or L["Start the match"], function() return D.Start() end }
    end
    local playing = v and (v.phase == "play" or v.phase == "seal" or v.phase == "draft")
    if D.practice then
        out.y = { playing and L["Give up the practice"] or L["Leave the practice"], function() return D.Leave() end }
    else
        out.y = { playing and L["Give up and leave"] or L["Leave the table"], function() return D.Leave() end }
    end
    return out
end

T.Register(D.GAME, D)

-- The record of matches, in a few lines (the debug report)
function D.Record()
    local out = {}
    for i, m in ipairs(type(ns.db and ns.db.cardDuelLog) == "table" and ns.db.cardDuelLog or {}) do
        if i > 8 then break end
        local used = {}
        for key, n in pairs(type(m.used) == "table" and m.used or {}) do used[#used + 1] = key .. " " .. n end
        table.sort(used)
        out[#out + 1] = ("%s %s %s (%s vs %s), %d turns, %d to %d%s; played %s; drafted %s"):format(
            tostring(m.result), m.bot and "the dummy" or "a player", m.gaveUp and "(given up)" or "",
            tostring(m.class), tostring(m.theirs), tonumber(m.turns) or 0, tonumber(m.health) or 0,
            tonumber(m.theirHealth) or 0, "", table.concat(used, ", "),
            type(m.drafted) == "table" and table.concat(m.drafted, ", ") or "")
    end
    return out
end

function D.Describe()
    local v = D.view
    local owned = 0
    for _, key in ipairs(D.CREATURE) do if D.Owns(key) then owned = owned + 1 end end
    return ("card duel: %s; your hand %d; cards earned %d of %d, bringing %d; matches checked %d, caught %d"):format(
        v and ("match %d, %s, turn %d%s"):format(v.match, v.phase, v.f and v.f.turn or 0, D.practice and ", practice" or "")
            or "no table seen", #D.Hand(), owned, #D.CREATURE, #D.Bringing(), D.checked, D.caught)
end

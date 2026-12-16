-- ControllerCam HUD: Tinderbox, the card game (ns.Duel; it began as "the card duel"), two players at a table of Table.lua, or you against the training
-- dummy (practice, DuelBot.lua). The trading card game of docs/card-game.md; its cards are in DuelCards.lua.
-- The rules (docs/tinderbox/rules.md): each player has a Stronghold of D.HEALTH; the first to bring the other's to
-- 0 wins. A deck is a core of ten to twenty (D.CORE_MIN, D.CORE_MAX: Strikes, Guards and the player's class cards; four, four and two to
-- start) and the cards they took in the draft. Each starts with five cards in hand. Players take turns; each turn
-- gives D.ENERGY energy to spend on cards. At the start of your turn your block from last turn falls away, your
-- Lasting cards act, and you draw until you hold five (the second player draws to six on their first turn). When your
-- turn ends the cards still in your hand are discarded, all but the Kept ones. An
-- attack card sends a swing: it waits in the open, and lands at the end of the other player's turn, after they have
-- had that turn to meet it (dodges and counters first, then block, then the Stronghold). Defence cards played back
-- to back give a little more. When the draw pile runs out, the discards are shuffled into a new one. A Lasting card
-- stays in play (three at most, a Seal and an Aura besides); a card marked "once a match" is gone once played. After
-- D.LAST_TURN turns the higher Stronghold wins.
-- The draft: each player brings up to D.BRING of the creature cards they earned; the pool is all of them, and the
-- two take turns picking (snake order: A, B, B, A, A, ...), the attacker first. Every card goes home with its owner
-- after the match.
--
-- Hidden hands, and why the host's HUD does not deal here (as it does at poker): each HUD keeps its own deck.
--   * A match begins with a sealed exchange: the host's HUD seals a number for its deck and a second one, its
--     salt; the guest's HUD answers with the seal of its deck's number, its salt in the open and the cards it
--     brings; then the host's salt is shown. A deck's order comes from its owner's number with the other player's
--     salt (T.Order), so neither player chooses their own order and neither knows the other's. The two salts
--     together decide who goes first, and every die the cards roll.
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

D.GAME, D.VERSION = "duel", 6        -- (3: each player's own deck travels with the match; 4: coin; 5: bands; 6: borrowed skills)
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
D.LASTING = 3           -- Lasting cards in play at most, besides a Seal, an Aura (or Aspect) and a pet
D.TRAPS = 1             -- traps set at most
D.POINTS = 5            -- a Rogue's combo points at most
D.FIRST_LESS = 1        -- energy less on the first player's first turn (going first: 49% of wins, was 56%)
D.FIRST_DRAW = 1        -- cards more in the first player's first hand (with hands discarded each turn going first
                        -- won 45%; with this card 48%. A full first turn instead made it 57%)
D.SECOND_MORE = 1       -- energy more on the second player's first turn
D.SECOND_DRAW = 1       -- cards more in the second player's first hand
D.ELEMENTS = { "earth", "fire", "water", "air" }   -- a Shaman's totems: one of each in play
D.HARMONY = 1           -- energy more each turn with a totem of every element in play
-- Stores: counts a side keeps from turn to turn for the match (docs/tinderbox/mercenaries.md), each with its top.
-- Every match starts them at 0; none is carried out of it. A card gains some (c.gain = { coin = 2 }) or pays some
-- (c.pay = { coin = 3 }: it can't be played without them). In the order the window lists them
D.STORES = { coin = 20, finds = 5 }
D.STORE_ORDER = { "coin", "finds" }
-- Coin: income (c.income on a Lasting card) is paid at your turn's start, times the Market's rate while a Market
-- card is out (f.market: both players'). Coin never pays for energy or attack: it hires, buys, bribes and takes
D.MARKET_TURNS = 4      -- turns a Market card lasts (both players' turns: two of each)

local function Now() return GetTime and GetTime() or 0 end
local function Me() return ns.Comm and ns.Comm.Me() or (UnitName and UnitName("player")) end
local C = D.CARDS

---------------------------------------------------------------------------
-- The log: the draft's picks and the match's plays, each by a place ("." ends a turn)
---------------------------------------------------------------------------
-- A card is named in the log by its place, one character (in a deck, or in the draft's pool). A deck is up to 20 cards
-- and the drafted ones on top, and more as the Market sells them: never "." (a turn's end) or "+" (a card Kept)
D.PLACES = "123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
D.RULES = 3                                  -- (the rules both HUDs play by: a match needs the same ones)
-- (and at a turn's end, before the ".": a "+" for each card Kept, or "?" where time ran out and it is not known)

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

-- Who goes first (1 the host, 2 the guest): from both salts. The other picks first in the draft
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
-- cards = { [1] = { keys }, [2] = { keys } }, room = { what each deck can still take }, n (turns so far), next = seat
-- to pick or nil, done }. A pick is a pool place, or "." for a pass. A player whose deck has no room left passes by
-- themselves (no move is sent: both HUDs count it the same). It ends when the pool is empty, both have passed one
-- after the other, or neither has room; what nobody took goes home with whoever brought it.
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
    for seat = 1, 2 do
        local deck = D.Deck(v.classes and v.classes[seat], nil, v.decks and v.decks[seat])
        d.room = d.room or {}
        d.room[seat] = D.DraftRoom(deck)
    end
    local n, passes, left = 0, 0, #d.pool
    local function Over() return left == 0 or passes >= 2 or (d.room[1] <= 0 and d.room[2] <= 0) end
    local function Skip()                                  -- (a full deck passes by itself)
        while not Over() and d.room[D.Picker(n + 1, first)] <= 0 do n, passes = n + 1, passes + 1 end
    end
    Skip()
    for ch in (v.picks or ""):gmatch(".") do
        if Over() then break end
        local who = D.Picker(n + 1, first)
        local i = ch ~= "." and D.Index(ch)
        if ch == "." then
            n, passes = n + 1, passes + 1
        elseif i and d.pool[i] and not d.taken[i] then
            n, passes, left = n + 1, 0, left - 1
            d.taken[i] = who
            table.insert(d.cards[who], d.pool[i])
            d.room[who] = d.room[who] - 1
        end
        Skip()
    end
    d.n = n
    d.done = Over()
    if not d.done then d.next = D.Picker(n + 1, first) end
    return d
end

---------------------------------------------------------------------------
-- The match: its rules
---------------------------------------------------------------------------
-- One player's side. With its key the draw pile holds the cards themselves; without it (the other player's
-- side) only how many there are (0s).
-- swings: this side's attacks on their way to the other side, landing at the end of the other's turn.
-- seal, aura: the key of the one in play. evade / dodge / counter: the next swings (any / melee / spell) that
-- miss; immune: every swing misses this turn; spikes: what an attacker loses per hit this turn; soak: damage
-- ignored this turn; saved: Divine Intervention waiting; recent: swings that hit this side last time; crusade,
-- fury: more attack for this turn / for the next attack card; lastDef: the kind of the defence card just played;
-- pet: the Hunter's pet in play (petUp: more on its swing); traps: the Hunter's traps set (keys, face down);
-- rapid: attack cards still free this turn; sure: this side's swings cannot miss (Flare); focus: cards (any) still
-- free; dullTurn: attacks on this side do that much less this turn; pierceTurn: this turn's swings go through that
-- much block; lastSchool: the Mage's school of the card just played. A Druid's form and a Priest's Shadowform sit
-- in the Aura's place (aura). stealth: in Stealth (Prowl, Stealth, Vanish), which an Ambush, Ravage or Pounce needs;
-- it lasts across turns until this side plays an attack card or takes a hit. left: a Lasting card with a duration
-- (lasts: Renew, Rejuvenation) and the turns it still works for. points: the Rogue's combo points (cp on a card adds
-- them, up to D.POINTS; a finisher spends them all, and they stay across turns till then)
local function NewSide(deck, key)
    local s = { health = D.HEALTH, block = 0, energy = 0, chilled = 0, played = 0, bear = false, deck = deck,
                draw = {}, hand = {}, discard = {}, gone = {}, banners = {}, bannerKeys = {}, shuffles = 0, key = key,
                venom = 0, venomTurns = 0, dazed = 0, surge = 0, hold = false, attacks = 0, tribes = {}, used = {},
                swings = {}, evade = 0, dodge = 0, counter = 0, immune = false, spikes = 0, soak = 0, saved = false,
                recent = 0, crusade = 0, fury = 0, traps = {}, petUp = 0, rapid = 0, sure = false, focus = 0,
                dullTurn = 0, pierceTurn = 0, stealth = false, left = {}, points = 0, totems = {}, shocked = false,
                most = 0, bonus = 0, stores = {}, income = 0, kinMatch = {} }
    for name in pairs(D.STORES) do s.stores[name] = 0 end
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
D.Count = Count

-- A store's count, and a change to it (kept between 0 and its top): what it changed by
local function Store(s, name) return s.stores[name] or 0 end
local function Put(s, name, n)
    local before = Store(s, name)
    s.stores[name] = math.max(0, math.min(D.STORES[name] or 0, before + (n or 0)))
    return s.stores[name] - before
end
D.Store, D.Put = Store, Put

-- Can this side pay what the card asks of its stores? (false, and the store it is short of)
local function CanPay(s, c)
    for _, name in ipairs(D.STORE_ORDER) do
        if c.pay and c.pay[name] and Store(s, name) < c.pay[name] then return false, name end
    end
    return true
end

-- The Market's rate: income is paid that many times over while a Market card is out (1 without one)
local function Rate(f) return f.market and f.market.level or 1 end
D.Rate = Rate

-- Lasting cards in play, besides the Seal and the Aura (a pet, the totems)
local function Lasting(s)
    local n = 0
    for _, key in ipairs(s.bannerKeys) do
        local c = C[key]
        if not (c.seal or c.aura or c.pet or c.totem) then n = n + 1 end
    end
    return n
end
D.Lasting = Lasting

-- A Shaman's totems in play
local function Totems(s)
    local n = 0
    for _, el in ipairs(D.ELEMENTS) do if s.totems[el] then n = n + 1 end end
    return n
end
D.Totems = Totems

-- What a card costs now (Rapid Fire: attack cards free)
local function Cost(s, c)
    if s.focus > 0 then return 0 end
    if (s.tax or 0) > 0 then                                 -- (a curse: their next card costs more)
        local t = s.tax
        s.tax = 0
        local n = Cost(s, c) + t
        s.tax = t
        return n
    end
    if s.rapid > 0 and ((c.attack or 0) > 0 or c.roll or c.multi or c.command) then return 0 end
    if c.holy then return c.cost + Count(s, "holyTax") end
    if c.totem then return math.max(0, c.cost - Count(s, "totemCheap")) end
    return c.cost
end
D.Cost = Cost

-- The pet's swing: its card's, and what fed it
local function PetSwing(s)
    local c = s.pet and C[s.pet]
    if not c then return 0 end
    return (c.each or 0) + s.petUp + Count(s, "petSharpen")
end
D.PetSwing = PetSwing

-- A card leaving play (a Seal or an Aura replaced): its key, and its place to the discards
local function Unbanner(s, key)
    if s.seal == key then s.seal = nil end
    if s.aura == key then s.aura = nil end
    if s.pet == key then s.pet = nil end
    local el = C[key] and C[key].totem
    if el and s.totems[el] == key then s.totems[el] = nil end
    s.left[key] = nil
    for i = #s.bannerKeys, 1, -1 do
        if s.bannerKeys[i] == key then table.remove(s.bannerKeys, i); break end
    end
    for i = #s.banners, 1, -1 do
        if s.deck[s.banners[i]] == key then s.discard[#s.discard + 1] = table.remove(s.banners, i); break end
    end
end

-- The Stronghold mends (never past D.HEALTH): how much it did
local function Mend(s, n)
    local before = s.health
    s.health = math.min(D.HEALTH, s.health + (n or 0))
    return s.health - before
end

-- Has this side's Stronghold fallen? Divine Intervention keeps it at 1, once
local function Down(f, s)
    if s.health > 0 then return false end
    if s.saved then
        s.saved, s.health = false, 1
        f.savedNow = s
        return false
    end
    return true
end

-- A die of `sides`: from both salts, the turn and how many were rolled before (the same on every HUD)
local function Roll(f, sides)
    f.rolls = (f.rolls or 0) + 1
    return T.Die((f.dice or "") .. "/" .. f.turn .. "/" .. f.rolls, sides)
end

-- Does a swing miss? (and what made it: "immune", "counter", "dodge", "evade")
local function Misses(s, w)
    if s.immune then return "immune" end
    if w.sure then return nil end
    if w.magic and s.counter > 0 then s.counter = s.counter - 1; return "counter" end
    if not w.magic and s.dodge > 0 then s.dodge = s.dodge - 1; return "dodge" end
    if s.evade > 0 then s.evade = s.evade - 1; return "evade" end
end

-- The end of `who`'s turn: the other side's swings land on them, after everything they did to meet them.
-- f.landed (and this turn's plays.landed): { who, hits = { { key, amount, missed, soaked, blocked, dealt,
-- thorns } }, dealt, blocked, missed, thorns, mended }
local function Land(f, who)
    local s, o = f.sides[who], f.sides[3 - who]
    local landed = { who = who, hits = {}, dealt = 0, blocked = 0, missed = 0, thorns = 0, mended = 0 }
    f.landed = landed
    if f.plays then f.plays.landed = landed end
    local hits = 0
    for _, w in ipairs(o.swings) do
        local amount = w.amount
        if w.finish and s.health <= w.finish then amount = math.max(amount, w.finish) end
        amount = math.max(0, amount - Count(s, "dull") - s.dullTurn)
        local r = { key = w.key, amount = amount, dealt = 0, blocked = 0 }
        r.missed = Misses(s, w)
        if r.missed then
            landed.missed = landed.missed + 1
        elseif amount > 0 then
            if w.shatter then s.block = 0 end
            local soak = math.min(s.soak, amount)
            s.soak = s.soak - soak
            r.soaked = soak > 0 and soak or nil
            r.dealt = Hit(s, amount - soak, w.burn and 9999 or w.pierce)
            r.blocked = amount - soak - r.dealt
            hits = hits + 1
            local thorns = Count(s, "thorns") + s.spikes
            if thorns > 0 then
                o.health = o.health - thorns
                r.thorns = thorns
                landed.thorns = landed.thorns + thorns
            end
            if w.venom then s.venom, s.venomTurns = w.venom, w.turns or 1 end
            if r.dealt > 0 then
                s.stealth = false                                -- (a hit taken breaks Stealth)
                if w.leech then landed.mended = landed.mended + Mend(o, r.dealt) end
                if Count(o, "lightMend") > 0 then landed.mended = landed.mended + Mend(o, Count(o, "lightMend")) end
            end
        end
        landed.dealt, landed.blocked = landed.dealt + r.dealt, landed.blocked + r.blocked + (r.soaked or 0)
        landed.hits[#landed.hits + 1] = r
    end
    o.swings = {}
    s.recent, s.soak = hits, 0
    if Down(f, s) then f.winner = 3 - who
    elseif Down(f, o) then f.winner = who end
    landed.saved = f.savedNow and (f.savedNow == s and who or 3 - who) or nil
    f.savedNow = nil
end
D.Land = Land

-- The start of a turn: block falls away (unless it holds), poison works, Lasting cards act, energy, the draw. What
-- it did is kept for the window (f.begun: who, faded block, poison, heal, ward, swing)
-- Energy a card gives in the middle of a turn: for this turn only
local function Gain(s, n)
    s.energy = s.energy + n
    s.most = (s.most or s.energy) + n
    s.bonus = (s.bonus or 0) + n
end

local function Begin(f, who, turn)
    local s, o = f.sides[who], f.sides[3 - who]
    local begun = { who = who, faded = 0, poison = 0, heal = 0, ward = 0, swing = 0 }
    f.begun = begun
    local keep = false
    for _, key in ipairs(s.bannerKeys) do keep = keep or C[key].keep == true end
    if not (s.hold or keep) then begun.faded = s.block; s.block = 0 end
    s.hold = false
    local lasting = Count(s, "mana")                          -- (energy that comes every turn, from cards in play)
    s.energy = math.max(0, D.ENERGY + s.surge - s.dazed + lasting)
    s.surge, s.dazed, s.played, s.bear, s.attacks, s.tribes = 0, 0, 0, false, 0, {}
    s.immune, s.spikes, s.crusade, s.lastDef, s.rapid, s.sure = false, 0, 0, nil, 0, false
    s.dullTurn, s.pierceTurn, s.lastSchool, s.shocked = 0, 0, nil, false
    s.evade = s.evade + Count(s, "evadeEach")
    s.counter = s.counter + Count(s, "counterEach")
    if Totems(s) == #D.ELEMENTS then                         -- (a totem of every element: more energy)
        s.energy = s.energy + D.HARMONY
        lasting = lasting + D.HARMONY
        begun.harmony = true
    end
    if Count(s, "findsEach") > 0 then begun.finds = Put(s, "finds", Count(s, "findsEach")) end   -- (kobolds dig)
    local income = Count(s, "income")                        -- (coin: the income in play, at the Market's rate)
    if income > 0 then begun.coin = Put(s, "coin", income * Rate(f)) end
    if f.market then                                         -- (the Market: a turn fewer; at 0, gone)
        f.market.left = f.market.left - 1
        if f.market.left <= 0 then f.market = nil end
    end
    if s.venomTurns > 0 then
        s.health = s.health - s.venom
        begun.poison = s.venom
        s.venomTurns = s.venomTurns - 1
        if Down(f, s) then f.winner = 3 - who; return end
    end
    local up = Count(s, "totemUp")                           -- (Totemic Mastery: every totem does more)
    for _, key in ipairs(s.bannerKeys) do
        local c = C[key]
        local more = c.totem and up or 0
        if c.heal then begun.heal = begun.heal + Mend(s, c.heal + more) end
        if c.ward then s.block = s.block + c.ward + more; begun.ward = begun.ward + c.ward + more end
        if c.each then                                       -- (a pet: its swing, as an attack card's)
            local amount = c.pet and PetSwing(s) or (c.each + more)
            s.swings[#s.swings + 1] = { key = key, amount = amount, venom = c.bleed, turns = c.bleed and 2 or nil,
                                        magic = c.magic or nil }
            begun.swing = begun.swing + amount
        end
    end
    local gone = {}                                          -- (a card with a duration: one turn fewer; at 0, gone)
    for _, key in ipairs(s.bannerKeys) do
        if s.left[key] then
            s.left[key] = s.left[key] - 1
            if s.left[key] <= 0 then gone[#gone + 1] = key end
        end
    end
    for _, key in ipairs(gone) do Unbanner(s, key) end
    begun.gone = gone[1]
    if turn == 1 then s.energy = math.max(0, s.energy - D.FIRST_LESS) end
    if turn == 2 then s.energy = s.energy + D.SECOND_MORE end   -- (the second player's first turn: energy more,
    -- what the window shows of it: all this turn's energy (s.most), and how much of that is for this turn only
    -- (s.bonus: a surge, the second player's first turn; under 0 when dazed). Energy a card gives later in the
    -- turn is added to both (Gain)
    s.most = s.energy
    s.bonus = s.energy - (D.ENERGY + lasting)
    Draw(s, D.HAND + (turn == 1 and D.FIRST_DRAW or turn == 2 and D.SECOND_DRAW or 0))   -- (and cards more)
end

-- Does it attack?
local function Attacks(c)
    return (c.attack or 0) > 0 or c.roll ~= nil or c.reckon ~= nil or c.command ~= nil or c.multi ~= nil
end
D.Attacks = Attacks

-- A defence card, and its kind: "block", "dodge" (a miss: evade, dodge, Divine Shield) or "counter"
local function Defence(c)
    if c.counter then return "counter" end
    if c.evade or c.dodge or c.immune then return "dodge" end
    if (c.block or 0) > 0 or c.spikes then return "block" end
end
D.Defence = Defence

-- Can this card be played now? true, or false and why ("hand", "energy", "opener", "health", "lasting", "pet", "shock",
-- "traps", "over")
function D.CanPlay(f, who, place)
    if f.winner or f.over then return false, "over" end
    local s = f.sides[who]
    local key = s and s.deck[place]
    local c = key and C[key]
    if not c then return false, "hand" end
    if s.key then
        if not Find(s.hand, place) then return false, "hand" end
    -- (a hand this HUD cannot see: a card known to lie in their discards cannot be played again. After a turn that
    -- ran out of time, how many they Kept is not known and the piles are a guess; the end of the match checks every
    -- play against the hand it came from)
    elseif #s.hand == 0 or (not s.blur and Find(s.discard, place)) or Find(s.gone, place) or Find(s.banners, place) then
        return false, "hand"
    end
    if Cost(s, c) > s.energy then return false, "energy" end
    if c.command and not s.pet then return false, "pet" end
    if c.trap and #s.traps >= D.TRAPS then return false, "traps" end
    if c.opener and s.played > 0 then return false, "opener" end
    if c.needsStealth and not s.stealth then return false, "stealth" end
    if c.finisher and s.points == 0 then return false, "points" end
    if c.shock and s.shocked then return false, "shock" end
    if c.hurt and s.health <= c.hurt then return false, "health" end
    local paid, short = CanPay(s, c)
    if not paid then return false, short end
    if c.banner and not (c.seal or c.aura or c.pet or c.totem) and Lasting(s) >= D.LASTING then return false, "lasting" end
    return true
end

-- A swing on its way: what an attack card sends
local function Swing(s, key, amount, c)
    local w = { key = key, amount = amount, pierce = c.pierce, burn = c.burn, shatter = c.shatter, finish = c.finish,
                leech = c.leech, magic = c.magic or c.holy or c.shadow or nil, sure = s.sure or nil, venom = c.sting,
                turns = c.sting and (c.stingTurns or 3) or nil }
    local coat = Count(s, "coat")                            -- (a Rogue's poison on the blade: its hits poison)
    if coat > 0 and not w.magic and not w.venom and C[key] and (C[key].attack or 0) > 0 then
        w.venom, w.turns = coat + Count(s, "poisonUp"), 2
    end
    if s.pierceTurn > (w.pierce or 0) then w.pierce = s.pierceTurn end
    s.swings[#s.swings + 1] = w
    return w
end

-- A Judgement: the Seal in play acts at full strength and stays (as in Forever). With no Seal, a plain swing
local function Judge(f, s, o, c, out)
    local seal = s.seal and C[s.seal]
    local j = seal and seal.judged or { attack = c.bare or 3 }
    out.judged = s.seal or false
    local attack = j.attack or 0
    if attack > 0 then
        attack = attack + Count(s, "holyUp") + s.crusade
        Swing(s, s.seal or "judgement", attack, { magic = true, pierce = j.pierce })
    end
    if j.mend then out.mended = (out.mended or 0) + Mend(s, j.mend) end
    if j.energy then Gain(s, j.energy) end
    if j.draw then Draw(s, #s.hand + j.draw) end
    if j.daze and Count(o, "steady") == 0 then o.dazed = math.max(o.dazed, j.daze) end
    if j.crusade then s.crusade = s.crusade + j.crusade end
    return attack
end

-- What a card does, played by `who` (its cost paid, the card itself moved by Play): attack (sent on its way as a
-- swing), block, rolls
local function Apply(f, who, key)
    local s, o = f.sides[who], f.sides[3 - who]
    local c = C[key]
    local out = f.out or {}
    f.out = out
    if c.rollTable then                                      -- (a die picks what it does: that face's effect)
        out.face = Roll(f, 6)
        local face = setmetatable({}, { __index = c })
        for k, v in pairs(c.rollTable[out.face] or {}) do face[k] = v end
        c = face
    end
    local attack, block = c.attack or 0, c.block or 0
    if c.reckon then attack = c.reckon * math.max(1, s.recent) end
    if c.command then attack = s.pet and (PetSwing(s) * (c.commandX or 1) + c.command) or 0 end
    if c.combo and attack > 0 then attack = attack + c.combo * s.attacks end
    local points                                             -- (a finisher: it spends the combo points)
    if c.finisher then
        points = s.points
        attack = attack + (c.perPoint or 0) * points
        if attack > 0 then attack = attack + Count(s, "finUp") end
        s.points = math.min(points, Count(s, "finKeep"))
        out.spent = points
        if points > 0 and Count(s, "finEnergy") > 0 then Gain(s, Count(s, "finEnergy")) end
    end
    if c.needsStealth and attack > 0 then attack = attack + Count(s, "stealthUp") end
    if c.perTotem and attack > 0 then attack = attack + c.perTotem * Totems(s) end   -- (the Shaman: the totems out)
    if c.element and s.totems[c.element] and attack > 0 then attack = attack + (c.elementUp or 0); out.element = true end
    if c.shock then s.shocked = true end
    local up = c.formUp and s.aura == c.formUp.form and c.formUp or nil   -- (the Druid: stronger in its form)
    if up then attack, block = attack + (up.attack or 0), block + (up.block or 0) end
    if Attacks(c) then s.stealth = false end                 -- (an attack breaks Stealth; Sap, Premeditation keep it)
    if c.stealth then s.stealth = true end
    local school = c.school and s.lastSchool == c.school and c.school or nil   -- (the Mage: the same school again)
    s.lastSchool = c.school
    local rolls
    if c.roll then
        rolls = {}
        local best = c.findRoll and Store(s, "finds") > 0    -- (a kobold's find: each die twice, the best kept)
        if best then Put(s, "finds", -1); out.bestOf = true end
        for i = 1, c.roll do
            rolls[i] = Roll(f, 6)
            if best then rolls[i] = math.max(rolls[i], Roll(f, 6)) end
            attack = attack + rolls[i]
        end
    end
    local function Got(name, n)                              -- (what a store changed by, for the window)
        out.gained = out.gained or {}
        out.gained[name] = (out.gained[name] or 0) + n
    end
    if c.coinDie then                                        -- (Mrglcoin: a die of 3; a 1 costs you one)
        local r = Roll(f, c.coinDie)
        rolls = { r }
        Got("coin", Put(s, "coin", r == 1 and -1 or r))
    end
    if c.plunder then                                        -- (their coin, yours)
        local took = -Put(o, "coin", -c.plunder)
        Got("coin", Put(s, "coin", took))
        out.plundered = took
    end
    if c.ruin then out.ruined = -Put(o, "coin", -c.ruin) end
    if c.tax then o.tax = (o.tax or 0) + c.tax end
    if c.pack and s.attacks > 0 then attack = attack + c.pack end
    if c.kin and c.tribe then attack = attack + c.kin * (s.tribes[c.tribe] or 0) end
    if c.kinMatch and c.tribe then attack = attack + c.kinMatch * (s.kinMatch[c.tribe] or 0) end   -- (this match)
    if c.hurl then attack = attack + s.block; out.hurled = s.block; s.block = 0 end      -- (Throw Rock: block thrown)
    if c.orders and c.tribe then s.crusade = s.crusade + c.orders * (s.tribes[c.tribe] or 0) end   -- (a gnoll Order)
    if c.kinBlock and c.tribe then block = block + c.kinBlock * (s.tribes[c.tribe] or 0) end
    if c.kinMatchBlock and c.tribe then block = block + c.kinMatchBlock * (s.kinMatch[c.tribe] or 0) end
    if block > 0 and c.tribe then block = block + Count(s, "kinHarden", c.tribe) end
    if s.bear and not c.both then attack, block, s.bear = attack + block, block + attack, false end
    local steady = Count(o, "steady") > 0                    -- (they cannot be dazed or chilled)
    if attack > 0 then
        attack = attack + Count(s, "sharpen") + (c.tribe and Count(s, "kinSharpen", c.tribe) or 0)
        if c.cost <= 1 then attack = attack + Count(s, "cheap") end
        if c.holy then attack = attack + Count(s, "holyUp") end
        if c.magic or c.holy or c.shadow then attack = attack + Count(s, "magicUp") end
        if c.shadow then attack = attack + Count(s, "shadowUp") end
        if school == "fire" then attack = attack + 1 end
        if c.bane and o.class == c.bane then attack = attack + (c.baneUp or 0) end
        attack = attack + s.crusade + s.fury
        s.fury = 0
        if s.chilled > 0 then attack, s.chilled = math.max(0, attack - s.chilled), 0 end
    end
    -- defence in a row: the same kind again, 1 more block; another kind, 1 damage ignored this turn
    local kind = Defence(c)
    if kind then
        if s.lastDef == kind then block = block + 1; out.chain = "same"
        elseif s.lastDef then s.soak = s.soak + 1; out.chain = "mixed" end
        s.lastDef = kind
    else
        s.lastDef = nil
    end
    if block > 0 then block = block + Count(s, "harden") end
    if Attacks(c) then block = block + Count(s, "attackBlock") end   -- (Bear Form: attacks guard too)
    s.block = s.block + block
    -- (their trap springs on this attack; not on the card the Target Dummy is weighing, f.blind: a trap is face down
    -- to it as to a player)
    if Attacks(c) and #o.traps > 0 and not f.blind then
        local trap = table.remove(o.traps, 1)
        local t = C[trap].trap
        out.sprung = trap
        if t == "freeze" then attack = 0
        elseif t == "explode" then s.health = s.health - 4
        elseif t == "immolate" then s.venom, s.venomTurns = 3, 2
        elseif t == "frost" then s.dazed = s.dazed + 1; attack = math.max(0, attack - 2)
        elseif t == "snare" then s.dazed = s.dazed + 2
        elseif t == "root" then s.dazed = math.max(s.dazed, 1); attack = math.max(0, attack - 3) end
    end
    if attack > 0 then
        for _ = 1, c.multi or 1 do Swing(s, key, attack, c) end
        if Count(s, "flurry") > 0 then                       -- (Blade Flurry: every attack card swings again)
            Swing(s, key, Count(s, "flurry"), c)
        end
        if c.cost >= 2 and Count(s, "echo") > 0 then          -- (Seal of Command: it swings again)
            Swing(s, s.seal or key, Count(s, "echo"), { magic = true })
            out.echo = Count(s, "echo")
        end
        if not steady and Count(s, "chillOn") > 0 then o.chilled = o.chilled + Count(s, "chillOn") end
        if s.attacks == 0 and Count(s, "firstDraw") > 0 then Draw(s, #s.hand + Count(s, "firstDraw")) end
    end
    if c.judge then attack = attack + Judge(f, s, o, c, out) end
    if c.seal then                                           -- (one Seal at a time: the old one goes)
        if s.seal then Unbanner(s, s.seal) end
        s.seal = key
    end
    if c.aura then
        if s.aura then Unbanner(s, s.aura) end
        s.aura = key
    end
    if c.pet then
        if s.pet then Unbanner(s, s.pet) end
        s.pet = key
    end
    if c.totem then                                          -- (one totem of each element: the old one goes)
        if s.totems[c.totem] then Unbanner(s, s.totems[c.totem]) end
        s.totems[c.totem] = key
    end
    if c.recall then                                         -- (Totemic Recall: every totem back, for mending and energy)
        local n = 0
        for _, el in ipairs(D.ELEMENTS) do
            if s.totems[el] then Unbanner(s, s.totems[el]); n = n + 1 end
        end
        out.recalled = n
        out.mended = (out.mended or 0) + Mend(s, (c.recallMend or 0) * n)
        Gain(s, (c.recallEnergy or 0) * n)
    end
    if c.trap then s.traps[#s.traps + 1] = key end
    if c.petUp then s.petUp = s.petUp + c.petUp end
    if c.mark then s.crusade = s.crusade + c.mark end
    if c.rapid then s.rapid = s.rapid + c.rapid end
    if c.sure then
        s.sure = true
        for _, w in ipairs(s.swings) do w.sure = true end
    end
    if c.strip and #o.bannerKeys > 0 then                    -- (their newest card in play, gone)
        out.stripped = o.bannerKeys[#o.bannerKeys]
        Unbanner(o, out.stripped)
    end
    if c.mend or (up and up.mend) or c.perTotemMend then
        out.mended = (out.mended or 0) + Mend(s, (c.mend or 0) + (up and up.mend or 0) + (c.perTotemMend or 0) * Totems(s))
    end
    if school == "arcane" then Draw(s, #s.hand + 1) end
    if school then out.school = school end
    if up then out.inForm = c.formUp.form end
    if c.focus then s.focus = s.focus + c.focus end
    if c.dullTurn then s.dullTurn = s.dullTurn + c.dullTurn end
    if c.pierceTurn then
        s.pierceTurn = math.max(s.pierceTurn, c.pierceTurn)
        for _, w in ipairs(s.swings) do w.pierce = math.max(w.pierce or 0, c.pierceTurn) end
    end
    if c.immune then s.immune = true end
    if c.evade then s.evade = s.evade + c.evade end
    if c.dodge then s.dodge = s.dodge + c.dodge end
    if c.counter then s.counter = s.counter + c.counter end
    if c.saves then s.saved = true end
    if c.spikes then s.spikes = s.spikes + c.spikes end
    if c.fury then s.fury = s.fury + c.fury end
    if c.free then s.chilled = 0 end
    if c.cleanse then s.venom, s.venomTurns = 0, 0 end
    if c.redeem and #s.gone > 0 then                         -- (the last card spent for the match, back in hand)
        local back = table.remove(s.gone)
        s.hand[#s.hand + 1] = s.key and back or 0
    end
    if c.venom or (points and c.pointVenom) then
        o.venom = (c.venom or 0) + (points and (c.pointVenom or 0) * points or 0)
        o.venomTurns = c.turns or 1
    end
    if points and c.pointChill and not steady then o.chilled = math.max(o.chilled, c.pointChill * points) end
    if points and c.pointPierce then
        local p = c.pointPierce * points
        s.pierceTurn = math.max(s.pierceTurn, p)
        for _, w in ipairs(s.swings) do w.pierce = math.max(w.pierce or 0, p) end
    end
    if c.pay or c.gain then                                  -- (stores: what it pays first, then what it gains)
        for name, n in pairs(c.pay or {}) do Put(s, name, -n) end
        for name, n in pairs(c.gain or {}) do Got(name, Put(s, name, n)) end
    end
    if c.kinFind and c.tribe then Got("finds", Put(s, "finds", c.kinFind * (s.tribes[c.tribe] or 0))) end
    if c.market then                                         -- (one Market at a time, for both players)
        f.market = { level = c.market, left = c.marketTurns or D.MARKET_TURNS, key = key }
        out.market = c.market
    end
    local buys = c.buy and 1 or 0
    if c.hireAll then                                        -- (Pay Day: your coin, so many at a time, for hands)
        local n = math.floor(Store(s, "coin") / c.hireAll)
        Got("coin", Put(s, "coin", -n * c.hireAll))
        buys, out.hired = buys + n, n
    end
    for _ = 1, buys do                                       -- (a card off the market: into your deck and your hand)
        local options = {}
        for _, k in ipairs(D.MARKET_CARDS) do
            if not (C[k].buy or C[k].hireAll or C[k].steal) then options[#options + 1] = k end
        end
        if #options > 0 and #s.deck < #D.PLACES then
            local k = options[Roll(f, #options)]
            s.deck[#s.deck + 1] = k
            s.hand[#s.hand + 1] = s.key and #s.deck or 0
            out.bought = k
        end
    end
    if c.cp then                                             -- (combo points: Seal Fate adds to each)
        s.points = math.min(D.POINTS, s.points + c.cp + ((c.attack or 0) > 0 and Count(s, "cpUp") or 0))
    end
    if c.chill and not steady then o.chilled = math.max(o.chilled, c.chill) end   -- (the most, not the sum)
    if school == "frost" and not steady then o.chilled = o.chilled + 2 end
    if c.daze and not steady then o.dazed = math.max(o.dazed, c.daze) end   -- (daze does not add up: the most)
    if c.surge then s.surge = s.surge + c.surge end
    if c.hold then s.hold = true end
    if c.hurt then s.health = s.health - c.hurt end
    if c.energy then Gain(s, c.energy) end
    if c.both then s.bear = true end
    if c.draw then
        local more = (c.kinDraw and (s.tribes[c.tribe] or 0) > 0) and c.kinDraw or 0
        Draw(s, #s.hand + c.draw + more)
    end
    if c.raise and (#s.discard > 0 or s.blur) then
        local back = table.remove(s.discard)
        s.hand[#s.hand + 1] = s.key and back or 0
    end
    if c.banner then s.bannerKeys[#s.bannerKeys + 1] = key end
    if c.lasts then s.left[key] = c.lasts end
    if c.pointLasts then s.left[key] = (c.lasts or 0) + c.pointLasts * math.max(1, points or 0) end
    if Attacks(c) then s.attacks = s.attacks + 1 end
    if c.tribe then
        s.tribes[c.tribe] = (s.tribes[c.tribe] or 0) + 1
        s.kinMatch[c.tribe] = (s.kinMatch[c.tribe] or 0) + 1
    end
    if c.steal then                                          -- (a random card of their deck, for you, free)
        local options = {}
        for _, k in ipairs(o.deck) do if not C[k].steal then options[#options + 1] = k end end
        if #options > 0 then
            local k = options[Roll(f, #options)]
            local a2, b2 = Apply(f, who, k)
            f.stole = { key = k, attack = a2, block = b2 }
        end
    end
    if Down(f, s) then f.winner = 3 - who end
    return attack, block, rolls
end

local function Play(f, who, place)
    if not D.CanPlay(f, who, place) then return false end
    local s = f.sides[who]
    local key = s.deck[place]
    local c = C[key]
    table.remove(s.hand, s.key and Find(s.hand, place) or 1)
    local cost = Cost(s, c)
    if cost < c.cost then                                    -- (a free card used: Inner Focus first, then Rapid Fire)
        if s.focus > 0 then s.focus = s.focus - 1 else s.rapid = s.rapid - 1 end
    end
    s.tax = 0                                                -- (a curse on its next card: paid now)
    s.energy = s.energy - cost
    s.played = s.played + 1
    s.used[key] = (s.used[key] or 0) + 1
    f.stole, f.out, f.savedNow = nil, {}, nil
    local attack, block, rolls = Apply(f, who, key)
    if c.banner then s.banners[#s.banners + 1] = place
    elseif c.exhaust then s.gone[#s.gone + 1] = place
    else s.discard[#s.discard + 1] = place end
    local out = f.out
    f.last = { who = who, key = key, attack = attack, block = block, rolls = rolls, stole = f.stole,
               mended = out.mended, judged = out.judged, chain = out.chain, echo = out.echo, sprung = out.sprung,
               stripped = out.stripped, multi = c.multi, school = out.school, inForm = out.inForm, spent = out.spent,
               element = out.element, recalled = out.recalled, gained = out.gained, hired = out.hired,
               plundered = out.plundered, ruined = out.ruined, market = out.market,
               bought = out.bought, bestOf = out.bestOf, hurled = out.hurled, face = out.face }
    if f.plays then f.plays[#f.plays + 1] = f.last end      -- (this turn's plays, for the window to show)
    return true
end
D.Play, D.Begin, D.Apply, D.NewSide = Play, Begin, Apply, NewSide   -- (a card played, a turn begun, on a match laid out by hand: tests)

-- The turn's end: the hand goes to the discards, all but the Kept cards. A hand this HUD cannot see goes as cards
-- it does not know, `kept` of them staying (their HUD's word), so the piles keep their counts
local function Discard(s, kept)
    local held = {}
    for _, place in ipairs(s.hand) do
        local stays
        if s.key then stays = D.Kept(s.deck[place])
        else stays = #held < (kept or 0) end
        if stays then held[#held + 1] = place
        else s.discard[#s.discard + 1] = place end
    end
    s.hand = held
end
D.Discard = Discard

-- The match, played from its log: { sides = { [1], [2] }, draft, turn, toAct, winner, over, ok, last, plays, prev,
-- landed }: plays, the cards played this turn (each as last is), and prev, the turn before's (with what landed at
-- its end: landed). keys[i]: the key of a deck this HUD knows (its own; both once the numbers are shown)
function D.Fold(v, keys)
    local f = { sides = {}, ok = true, turn = 0, dice = (v.salt1 or "") .. "/" .. (v.s2 or "") }
    f.draft = D.Draft(v)
    for i = 1, 2 do
        f.sides[i] = NewSide(D.Deck(v.classes[i], f.draft.cards[i], v.decks and v.decks[i]), keys and keys[i])
        f.sides[i].class = v.classes[i]
        Draw(f.sides[i], D.HAND)
    end
    local turns = Split(v.log, ".")
    for n, plays in ipairs(turns) do
        if n > D.LAST_TURN then f.over = true; break end
        local who = n % 2 == 1 and v.first or 3 - v.first
        f.turn, f.toAct = n, who
        f.last = nil
        if f.plays then f.prev = f.plays end                -- (the turn before stays in view: what they just did)
        f.plays = { who = who, turn = n }
        Begin(f, who, n)
        if f.winner then break end
        local kept, unsure
        plays, kept = plays:gsub("%+", "")                  -- (a "+" for each card they Kept, at the turn's end)
        plays, unsure = plays:gsub("%?", "")
        if unsure > 0 and not f.sides[who].key then f.sides[who].blur = true end
        for i = 1, #plays do
            local place = D.Index(plays:sub(i, i))
            f.blind = D.blind == who and n == #turns - 1 and i == #plays   -- (DuelBot.lua: the card it weighs)
            if not (place and Play(f, who, place)) then
                f.ok, f.bad = false, { turn = n, place = place }
                return f
            end
            if f.winner then break end
        end
        if f.winner then break end
        if n < #turns then                                   -- (the turn is over: their swings land on it)
            Discard(f.sides[who], kept)
            Land(f, who)
            if f.winner then break end
        end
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
D.practiceClock = nil   -- (true: a practice keeps a table's clock; only the tests' layout checks want it)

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
    if #out < D.BRING then                  -- (short of D.BRING: random creature cards fill it, for this game only)
        local coin = false                  -- (one of them a coin card, so a new character plays coin from the start)
        for _, key in ipairs(out) do if D.SET_OF[key].key == "trade" then coin = true end end
        if not coin then
            local trade = {}
            for _, key in ipairs(D.CREATURE) do
                if D.SET_OF[key].key == "trade" and D.CARDS[key].rank == 1 then trade[#trade + 1] = key end
            end
            if #trade > 0 then
                local key = trade[math.random(#trade)]
                out[#out + 1], seen[key] = key, true
            end
        end
        local rest = {}
        for _, key in ipairs(D.CREATURE) do if not seen[key] then rest[#rest + 1] = key end end
        while #out < D.BRING and #rest > 0 do
            out[#out + 1] = table.remove(rest, math.random(#rest))
        end
    end
    return out
end
D.Brought = Brought

function D.Encode()
    local left = 0
    if (H.phase == "play" or H.phase == "draft") and H.deadline then
        left = math.max(0, math.floor(H.deadline - Now() + 0.5))
    elseif H.untimed and not D.practice then
        left = -1                                            -- (no clock at this table; an older HUD shows 0 s)
    end
    return table.concat({ "d", H.match, PHASE[H.phase], H.first or 0, H.log or "", left, H.classes[1] or "",
        H.classes[2] or "", H.c1 or "", H.k1 or "", H.c2 or "", H.s2 or "", H.salt1 or "", H.seed1 or "",
        H.seed2 or "", H.ended or "", table.concat(H.pool or {}, ","), H.brought or 0, H.picks or "",
        H.decks and H.decks[1] or "", H.decks and H.decks[2] or "", D.RULES }, ";")
end

function D.Publish()
    if not H then return end
    if D.practice then
        D.KeepPractice()
        return D.OnState(D.practice.t, D.Encode())
    end
    if T.at and T.at.mine and T.at.game == D.GAME then T.State(D.Encode(), true) end
end

local function HostView(log, picks)
    return { classes = H.classes, first = H.first, log = log or H.log, pool = table.concat(H.pool or {}, ","),
             brought = H.brought, picks = picks or H.picks, salt1 = H.salt1, s2 = H.s2, decks = H.decks }
end

local function Fold(log)
    return D.Fold(HostView(log), { D.Key(D.secret and D.secret.match == H.match and D.secret.seed, H.s2, H.match) })
end

local function Over(ended)
    H.phase, H.ended, H.deadline, H.toAct = "over", ended, nil, nil
    if D.practice then D.Forget() end
    H.seed1 = D.secret and D.secret.match == H.match and D.secret.seed or nil
    D.Publish()
end

local function Turn()
    local f = Fold(H.log)
    if f.winner then return Over(f.winner == 0 and "t" or ("w" .. f.winner)) end
    H.toAct = f.toAct
    H.turnId = (H.turnId or 0) + 1
    if not D.Clocked() then                               -- (the dummy, or the host chose no clock: take your time)
        H.deadline = nil
        return D.Publish()
    end
    H.deadline = Now() + D.TURN
    local id, who = H.turnId, f.toAct
    D.Publish()
    C_Timer.After(D.TURN, function()
        if not (H and H.turnId == id and H.phase == "play") then return end
        H.missed[who] = (H.missed[who] or 0) + 1                -- (time: the turn ends; twice running, given up)
        if H.missed[who] >= D.MISSED then return Over("f" .. (3 - who)) end
        local mark = "?"                                      -- (what they Kept: the host knows its own hand only)
        if who == 1 then
            local f, n = Fold(H.log), 0
            for _, place in ipairs(f.sides[1].hand) do
                if f.sides[1].key and D.Kept(f.sides[1].deck[place]) then n = n + 1 end
            end
            mark = string.rep("+", n)
        end
        H.log = H.log .. mark .. "."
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
    H.turnId = (H.turnId or 0) + 1
    if not D.Clocked() then                               -- (no clock here either)
        H.deadline = nil
        return D.Publish()
    end
    H.deadline = Now() + D.PICK
    local id, n = H.turnId, d.n
    D.Publish()
    C_Timer.After(D.PICK, function()                          -- (time: a pass)
        if not (H and H.turnId == id and H.phase == "draft") then return end
        local now = D.Draft(HostView())
        if now.n ~= n then return end
        H.picks = H.picks .. "."
        Pick()
    end)
end

-- A match (the host): the sealed exchange first
-- The turn timer at your table: on unless you, the host, switch it off in the lobby. Without it no turn runs out,
-- so a match can wait while a player closes the window (a fight, a flight) and picks it up again; it ends only
-- when someone gives up or leaves the table. Never a clock against the dummy.
function D.Timed() return not (ns.db and ns.db.tinderboxTimer == false) end
function D.SetTimed(on) if ns.db then ns.db.tinderboxTimer = on and true or false end end
function D.Clocked()
    if D.practice then return D.practiceClock and true or false end
    return not (H and H.untimed)
end

function D.Start()
    local t = D.Table()
    if not (t and D.AtTable(t) and D.Hosting() and H) or #t.seats < 2 then return false end
    if H.phase == "seal" or H.phase == "play" or H.phase == "draft" then return false end
    H.match = H.match + 1
    H.phase, H.log, H.ended, H.first, H.toAct, H.picks = "seal", "", "", nil, nil, ""
    H.classes = { D.MyClass() }
    H.decks = { D.CoreCode(H.classes[1], D.MyCore(H.classes[1])) }
    H.pool = Brought(D.Bringing())
    H.brought = #H.pool
    H.c2, H.s2, H.salt1, H.seed1, H.seed2, H.missed = nil, nil, nil, nil, nil, {}
    H.untimed = not D.Timed()                                -- (the host's choice, kept for the whole match)
    D.secret = { match = H.match, seed = T.NewSeed(), salt = T.NewSeed() }
    H.c1, H.k1 = T.Hash(D.secret.seed), T.Hash(D.secret.salt)
    D.Publish()
    local match = H.match
    C_Timer.After(D.SEAL_WAIT, function()                     -- (no answer: back to waiting)
        if H and H.match == match and H.phase == "seal" then H.phase = "wait"; D.Publish() end
    end)
    return true
end

-- A move (the host's HUD): "h<seal>,<salt>,<class>,<cards>,<core>,<rules>" the guest's seal (the cards it brings
-- "." between; its core, a character a card: D.CoreCode); "k<place>" a draft pick ("k." a pass); "p<place>:<at>" a card, chosen
-- when the log was `at` long; "e<kept>" the turn's end (how many cards stay in hand); "v<number>" the guest's number,
-- shown at the end
local function OtherRules()
    ns.Say(L["Tinderbox: you have different versions of ControllerCam. Both of you need the newest one to play."])
end

function D.OnMove(t, sender, payload)
    if not (H and type(payload) == "string") then return end
    local seat = T.Seated(t, sender)
    local kind, rest = payload:sub(1, 1), payload:sub(2)
    if kind == "h" and seat == 2 and H.phase == "seal" then
        local seal, salt, class, cards, core, rules = rest:match("^(%x+),(%d+),(%u*),?([%w%.]*),?(%w*),?(%d*)$")
        if not seal then return end
        if tonumber(rules) ~= D.RULES then                    -- (an older ControllerCam: no match by two rules)
            OtherRules()
            H.phase = "wait"
            return D.Publish()
        end
        H.c2, H.s2, H.classes[2] = seal, salt, D.CLASS[class] and class or "WARRIOR"
        H.decks[2] = core ~= "" and core or nil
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
        if #rest ~= 1 or d.next ~= seat then return end
        local i = rest ~= "." and D.Index(rest)
        if rest ~= "." and not (i and d.pool[i] and not d.taken[i]) then return end
        H.picks = H.picks .. rest
        return Pick()
    end
    if H.phase ~= "play" or seat ~= H.toAct then return end
    H.missed[seat] = 0
    if kind == "e" then
        H.log = H.log .. string.rep("+", math.min(tonumber(rest) or 0, #D.PLACES)) .. "."
        return Turn()
    elseif kind == "p" then
        local ch, at = rest:match("^(.):?(%d*)$")
        local place = ch and D.Index(ch)
        if not place then return end
        -- (a second press sent before the first had come back: the log has moved on since it was chosen)
        if at ~= "" and tonumber(at) ~= #H.log then return end
        local log = H.log .. ch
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
             picks = f[19] or "", decks = { blank(f[20] or ""), blank(f[21] or "") }, rules = tonumber(f[22]) or 1 }
end

-- The keys this HUD knows for the match in view
local function Keys(v)
    local keys, me = {}, D.MySeat()
    local s = D.secret and D.secret.match == v.match and D.secret or nil
    if me == 1 and s then keys[1] = D.Key(s.seed, v.s2, v.match) end
    if me == 2 and s then keys[2] = D.Key(s.seed, v.salt1, v.match) end
    return keys
end
D.Keys = Keys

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
        ns.Say(L["Tinderbox match %d: a card was played that its player did not hold."]:format(v.match))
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
    -- (against a player, Wild when either HUD is older than the newest known, Update.lua: kept in the record, but
    -- no embers and no card for it; the user, 2026-12-14, "No rewards when Wild")
    local wild = not D.practice and ns.Update and (ns.Update.WildFrom("you") or ns.Update.WildFrom(t.seats[them])) or nil
    table.insert(db.cardDuelLog, 1, {
        at = time and time() or 0, bot = D.practice ~= nil, against = t.seats[them] or "?", class = v.classes[me],
        theirs = v.classes[them], result = how == "t" and "even" or (w == me and "won" or "lost"),
        gaveUp = how == "f" or nil, turns = f.turn, health = f.sides[me].health, theirHealth = f.sides[them].health,
        used = used, drafted = f.draft.cards[me],
        wild = wild,
    })
    while #db.cardDuelLog > D.LOG_MOST do table.remove(db.cardDuelLog) end
    if wild then
        D.earned = { match = id, embers = 0, cards = {}, wild = true }
        return
    end
    local gain, new = D.Award(v.classes[me], how ~= "t" and w == me, D.practice ~= nil, how == "f" and w ~= me)
    D.earned = { match = id, embers = gain, cards = new }
end

function D.OnState(t, payload)
    local v = D.Decode(payload)
    if not v then return end
    v.host = t.host
    local me = D.MySeat()
    if me == 2 and v.phase == "seal" and not (D.secret and D.secret.match == v.match) then
        D.secret = { match = v.match, seed = T.NewSeed(), salt = T.NewSeed() }
        if v.rules ~= D.RULES then OtherRules()
        else
            D.Send("h" .. T.Hash(D.secret.seed) .. "," .. D.secret.salt .. "," .. D.MyClass() .. ","
                .. table.concat(Brought(D.Bringing()), ".") .. "," .. D.CoreCode(D.MyClass(), D.MyCore(D.MyClass()))
                .. "," .. D.RULES)
        end
    end
    if (v.phase == "play" or v.phase == "over" or v.phase == "draft") and v.classes[1] and v.classes[2] then
        v.f = D.Fold(v, Keys(v))
        if not v.f.ok and not (D.fair and D.fair.match == v.match) then      -- (a play the rules do not allow)
            D.fair = { match = v.match, ok = false }
            D.caught = D.caught + 1
            ns.Say(L["Tinderbox match %d: the host's HUD allowed a card that breaks the rules."]:format(v.match))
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
            if not (D.Shown and D.Shown()) and not D.practice then ns.Say(L["Your turn at Tinderbox."]) end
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
    return L["%s opened a Tinderbox table. Type /cchud tinderbox to sit down."]:format(host)
end

---------------------------------------------------------------------------
-- Practice against the training dummy
---------------------------------------------------------------------------
function D.BotName() return L["Target Dummy"] end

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
    D.Forget()
    D.practice, H, D.view, D.secret = nil, nil, nil, nil
    if D.Bot then D.Bot.New() end
    if D.Refresh then D.Refresh() end
    return true
end

-- A practice match is kept for you, each character its own, until it ends or you give it up: closed, or after a
-- /reload or a night away, it is there as you left it when Tinderbox opens again (the user, 2026-12-13: "I should
-- be able to just pick it back up later until I quit"). Kept: the host's state and the dummy's (its seed, class
-- and cards), all plain values. A match kept by another version of the rules is let go.
local function Plain(v, depth)
    if type(v) ~= "table" then
        return (type(v) == "string" or type(v) == "number" or type(v) == "boolean") and v or nil
    end
    if (depth or 0) > 3 then return nil end
    local out = {}
    for k, x in pairs(v) do
        if type(k) == "string" or type(k) == "number" then out[k] = Plain(x, (depth or 0) + 1) end
    end
    return out
end
ns.RegisterSaved("duelPractice", function(old)
    local out = {}
    for who, kept in pairs(type(old) == "table" and old or {}) do
        if type(who) == "string" and type(kept) == "table" and type(kept.h) == "table" then out[who] = Plain(kept) end
    end
    return out
end)

function D.KeepPractice()
    local me, store = Me(), ns.db and ns.db.duelPractice
    if not (me and store and D.practice and H) then return end
    if H.phase ~= "play" and H.phase ~= "draft" then store[me] = nil; return end
    local Bot = D.Bot or {}
    store[me] = Plain({ rules = D.RULES, h = H, secret = D.secret,
        bot = { secret = Bot.secret, class = Bot.class, core = Bot.core, bring = Bot.bring } })
end

function D.Forget()
    local me, store = Me(), ns.db and ns.db.duelPractice
    if me and store then store[me] = nil end
end

-- The kept practice, back on the table (when nothing else is going). true when it is
function D.Resume()
    local me, store = Me(), ns.db and ns.db.duelPractice
    local kept = me and store and store[me]
    if not kept or T.at or D.practice then return false end
    if kept.rules ~= D.RULES or type(kept.h) ~= "table" or (kept.h.phase ~= "play" and kept.h.phase ~= "draft") then
        store[me] = nil
        return false
    end
    D.practice = { t = { id = "practice", game = D.GAME, host = me, seats = { me, D.BotName() }, max = 2, mine = true } }
    local Bot = D.Bot
    if Bot then
        Bot.New()
        local b = type(kept.bot) == "table" and kept.bot or {}
        Bot.secret, Bot.class, Bot.core, Bot.bring = b.secret, b.class or Bot.class, b.core, b.bring or {}
    end
    H = kept.h
    H.missed, H.deadline = type(H.missed) == "table" and H.missed or {}, nil
    D.secret, D.view, D.fair = kept.secret, nil, nil
    ns.Note("Tinderbox: the practice match kept for %s is back (match %s, %s)", me, tostring(H.match), tostring(H.phase))
    D.Publish()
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
    local class = D.MyClass()
    local core = D.MyCore(class)
    local tab = D.tab
    local out = {}
    for _, item in ipairs(D.Collection(class, core)) do
        if D.InTab(item, tab) then out[#out + 1] = item end
    end
    if D.sort == "name" then
        table.sort(out, function(a, b) return a.name < b.name end)
    elseif D.sort == "cost" then
        table.sort(out, function(a, b)
            if a.cost ~= b.cost then return a.cost < b.cost end
            return a.name < b.name
        end)
    end
    return (D.sort == "kind" and tab == "draft") and "cards" or "deck", out, core
end

-- Every card of the lobby, in the order of its kinds: your class's (Strike, Guard, your road), the common cards,
-- the draft's. { key, group, owned, inDeck (yours), name, cost }
function D.Collection(class, core)
    local count, out = {}, {}
    for _, key in ipairs(core or {}) do count[key] = (count[key] or 0) + 1 end
    local function Add(key, owned)
        local c = D.CARDS[key]
        out[#out + 1] = { key = key, group = D.Group(key), owned = owned, inDeck = count[key] or 0,
                          name = owned and D.Name(key) or "", cost = c and c.cost or 0 }
    end
    for _, key in ipairs(D.Codes(class)) do Add(key, D.OwnsClassCard(class, key)) end
    for _, key in ipairs(D.CREATURE) do Add(key, D.Owns(key)) end
    return out
end

-- The lobby's sorts, and the tabs each gives along the top: the kinds; the letters your cards' names start with;
-- their costs (4 and up together). Sorted by name or cost only the cards you have are shown: a card not earned yet
-- has no name to read
D.SORTS = { "kind", "name", "cost" }
D.sort, D.tab = "kind", "draft"           -- (it opens on the draft: where a match begins)
local function Initial(name)
    local first = name:match("^[%z\1-\127\194-\244][\128-\191]*") or ""
    return first:upper()
end
function D.CostTab(cost) return tostring(math.min(4, cost or 0)) end

function D.InTab(item, tab)
    if D.sort == "kind" then return item.group == tab end
    if not item.owned then return false end
    if D.sort == "name" then return Initial(item.name) == tab end
    return D.CostTab(item.cost) == tab
end

-- The tabs as they are now: { { id, label } }
function D.Tabs()
    if D.sort == "kind" then
        return { { "class", L["Class"] }, { "common", L["Common"] }, { "draft", L["Draft"] } }
    end
    local seen, out = {}, {}
    for _, item in ipairs(D.Collection(D.MyClass())) do
        local id = item.owned and (D.sort == "name" and Initial(item.name) or D.CostTab(item.cost))
        if id and id ~= "" and not seen[id] then seen[id] = true; out[#out + 1] = { id, id == "4" and "4+" or id } end
    end
    table.sort(out, function(a, b) return a[1] < b[1] end)
    return out
end

local function Busy()
    return D.Table() and D.view and D.AtTable(D.Table()) and D.view.phase ~= "wait" and D.view.phase ~= "over"
end

-- The next tab (step 1) or the one before (-1), or a tab by its id
function D.Tab(step, id)
    if Busy() then return false end
    local tabs = D.Tabs()
    if #tabs == 0 then return false end
    local at = 1
    for i, t in ipairs(tabs) do if t[1] == D.tab then at = i end end
    if id then
        for i, t in ipairs(tabs) do if t[1] == id then at = i end end
    else
        at = (at - 1 + (step or 1)) % #tabs + 1
    end
    D.tab, D.pick = tabs[at][1], 1
    return true
end

-- The next sort: its tabs replace the ones along the top, the card you were on kept where it can be
function D.Sort(step)
    if Busy() then return false end
    local held = D.Picked()
    local at = 1
    for i, s in ipairs(D.SORTS) do if s == D.sort then at = i end end
    D.sort = D.SORTS[(at - 1 + (step or 1)) % #D.SORTS + 1]
    local tabs = D.Tabs()
    D.tab = tabs[1] and tabs[1][1] or "class"
    if held and held.key then
        for _, item in ipairs(D.Collection(D.MyClass())) do
            if item.key == held.key then
                local id = D.sort == "kind" and item.group or (item.owned and (D.sort == "name" and Initial(item.name)
                    or D.CostTab(item.cost)))
                if id then D.tab = id end
            end
        end
    end
    D.pick = 1
    if held and held.key then
        local _, row = D.Row()
        for i, item in ipairs(row) do if item.key == held.key then D.pick = i end end
    end
    return true
end

-- Your deck, changed a card at a time: it holds D.CORE_MIN to D.CORE_MAX. A card in joins it while there is room;
-- at D.CORE_MAX it takes the place of a Strike or a Guard (of whichever there are more). A card out leaves it while
-- the deck is over D.CORE_MIN; at D.CORE_MIN it leaves a Strike or a Guard in its place (a Strike for a Guard and
-- the other way round, else of whichever there are fewer)
local function Spare(core, more)
    local n = { strike = 0, guard = 0 }
    for _, key in ipairs(core) do if n[key] then n[key] = n[key] + 1 end end
    if more then return n.strike >= n.guard and "strike" or "guard" end
    return n.strike <= n.guard and "strike" or "guard"
end

function D.CanAdd(key)
    local class = D.MyClass()
    local core = D.MyCore(class)
    if not D.OwnsClassCard(class, key) then return false end
    if key == "strike" or key == "guard" then
        local n = 0
        for _, k in ipairs(core) do if k == key then n = n + 1 end end
        if #core < D.CORE_MAX and n < D.MostCopies(key) then return true end
        local other = key == "strike" and "guard" or "strike"
        for _, k in ipairs(core) do if k == other then return true end end
        return false
    end
    local c, n = D.CARDS[key], 0
    for _, k in ipairs(core) do if k == key then n = n + 1 end end
    if n >= D.MostCopies(key) then return false, "copies" end
    if D.Group(key) == "common" then                       -- (common cards: half your deck at most)
        local n = D.Shares(core)
        local size = #core < D.CORE_MAX and #core + 1 or #core
        if n.common + 1 > math.floor(size / 2) then return false, "commonFull" end
    end
    if #core < D.CORE_MAX then return true end
    for _, k in ipairs(core) do if k == "strike" or k == "guard" then return true end end
    return false, "full"
end

function D.AddToDeck(key)
    if not D.CanAdd(key) then return false end
    local core = D.MyCore(D.MyClass())
    if #core < D.CORE_MAX then
        local n = 0
        for _, k in ipairs(core) do if k == key then n = n + 1 end end
        if n < D.MostCopies(key) then
            core[#core + 1] = key
            D.SetCore(core)
            return true
        end
    end
    local out = key == "strike" and "guard" or (key == "guard" and "strike" or Spare(core, true))
    for i = #core, 1, -1 do
        if core[i] == out then core[i] = key; break end
    end
    D.SetCore(core)
    return true
end

function D.RemoveFromDeck(key)
    local core = D.MyCore(D.MyClass())
    for i = #core, 1, -1 do
        if core[i] == key then
            if #core > D.CORE_MIN then
                table.remove(core, i)
                D.SetCore(core)
                return true
            end
            core[i] = key == "strike" and "guard" or (key == "guard" and "strike" or Spare(core, false))
            D.SetCore(core)
            return true
        end
    end
    return false
end

-- Your turn, ended now: what would land on you (D.Land's record), or nil
function D.Forecast()
    local v, me = D.view, D.MySeat()
    if not (D.MyTurn() and v.f) then return nil end
    local cache = D.forecasts                      -- (kept until the log changes: the window asks twice a refresh)
    if cache and cache.log == v.log and cache.match == v.match then return cache.value or nil end
    local v2 = {}
    for k, x in pairs(v) do v2[k] = x end
    v2.log = v.log .. "."
    local f = D.Fold(v2, D.Keys(v))
    local value = f.ok and f.landed and f.landed.who == me and f.landed or false
    D.forecasts = { log = v.log, match = v.match, value = value }
    return value or nil
end

-- What a card in your hand would do if you played it now: { attack, block } as the table has them (with your cards
-- in play, a combo, a chill on you), or nil: not your turn, it cannot be played, or it rolls dice (the roll is not
-- to be seen before it is made). The match is played once more with that card added, as D.Forecast does with the
-- end of the turn; kept until the log changes.
function D.Preview(place)
    local v, me = D.view, D.MySeat()
    if not (D.MyTurn() and v.f) then return nil end
    local key = v.f.sides[me].deck[place]
    local c = C[key]
    if not c or c.roll or c.multi or not D.CanPlay(v.f, me, place) then return nil end
    local cache = D.previews
    if not cache or cache.log ~= v.log or cache.match ~= v.match then
        cache = { log = v.log, match = v.match }
        D.previews = cache
    end
    if cache[place] == nil then
        local v2 = {}
        for k, x in pairs(v) do v2[k] = x end
        v2.log = v.log .. D.Place(place)
        local f = D.Fold(v2, D.Keys(v))
        local last = f.ok and f.last
        cache[place] = last and last.who == me and last.key == key and { attack = last.attack, block = last.block }
            or false
    end
    return cache[place] or nil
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
-- A press that would be hard to take back (giving a match up, ending a turn with a card still playable) asks first:
-- its button says "press again", and a second press within D.CONFIRM seconds does it
D.CONFIRM = 4
local function Clock() return GetTime and GetTime() or 0 end

function D.Asking(what)
    local c = D.confirm
    return c ~= nil and c.what == what and Clock() - c.at < D.CONFIRM
end

local function Confirmed(what, label, again, act)
    if D.Asking(what) then
        return { again, function() D.confirm = nil; return act() end }
    end
    return { label, function() D.confirm = { what = what, at = Clock() }; return true end }
end

-- A card in your hand you could still play this turn?
local function Playable(f, me)
    for _, place in ipairs(f.sides[me].hand) do
        if D.CanPlay(f, me, place) then return true end
    end
    return false
end

function D.Choices()
    local out = {}
    local grouped = T.Reach()
    local t = D.Table()
    local v = D.view
    local kind = D.Row()
    local item = D.Picked()
    local practise = { L["Play the Target Dummy"], function() return D.Practice() end }
    if (kind == "cards" or kind == "deck") and item and item.owned and item.group == "draft" then
        out.x = { Bringing(item.key) and L["Remove from draft"] or L["Add to draft"],
                  function() return D.Bring(item.key) end }
    end
    if kind == "deck" and item and item.group == "draft" then kind = "cards" end
    if kind == "deck" then                                -- (your deck: A in, X out, Y the dummy)
        if item and item.owned and D.CanAdd(item.key) then
            out.a = { L["Put in deck"], function() return D.AddToDeck(item.key) end }
        end
        if item and (item.inDeck or 0) > 0 then
            out.x = { L["Take out of deck"], function() return D.RemoveFromDeck(item.key) end }
        end
        if not (t and D.AtTable(t)) then out.y = practise end
        return out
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
            out.a = { L["Play %s"]:format(D.Name(item.key)), function() return D.Send("p" .. D.Place(item.place) .. ":" .. #v.log) end }
        end
        local function End()
            local kept = 0                                    -- (the Kept cards stay; their HUD is told how many)
            for _, place in ipairs(D.Hand()) do
                if D.Kept(v.f.sides[me].deck[place]) then kept = kept + 1 end
            end
            return D.Send(kept > 0 and ("e" .. kept) or "e")
        end
        out.x = Playable(v.f, me) and Confirmed("e", L["End your turn"], L["Cards left to play: press again"], End)
            or { L["End your turn"], End }
    elseif D.MyPick() then
        if item and item.place and not item.taken then
            out.a = { L["Take %s"]:format(D.Name(item.key)), function() return D.Send("k" .. D.Place(item.place)) end }
        end
        out.x = { L["Pass"], function() return D.Send("k.") end }
    elseif D.Hosting() and #t.seats >= 2 and (not v or v.phase == "wait" or v.phase == "over") then
        out.a = { v and v.phase == "over" and L["Play again"] or L["Start the match"], function() return D.Start() end }
    end
    if D.Hosting() and not D.practice and (not v or v.phase == "wait" or v.phase == "over") then
        out.x = out.x or { D.Timed() and L["Turn timer: on"] or L["Turn timer: off"],
                           function() D.SetTimed(not D.Timed()); if D.Refresh then D.Refresh() end return true end }
    end
    local playing = v and (v.phase == "play" or v.phase == "seal" or v.phase == "draft")
    local function Leave() return D.Leave() end
    if playing then
        out.y = Confirmed("y", D.practice and L["Give up the practice"] or L["Give up and leave"],
            L["Press again to give up"], Leave)
    else
        out.y = { D.practice and L["Leave the practice"] or L["Leave the table"], Leave }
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
        .. (ns.DuelFighters and ("; " .. ns.DuelFighters.Says()) or "")   -- (who stands at the table, and as what)
end

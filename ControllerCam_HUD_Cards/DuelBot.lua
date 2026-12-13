-- ControllerCam HUD: the training dummy, the card duel's practice opponent (ns.Duel.Bot). Plain on purpose: it is
-- there to learn the game against, not to beat you.
-- It plays as a guest would, through the same moves (D.BotMove): a seal, its own deck that you cannot see, picks in
-- the draft, cards, the end of its turn, and its number shown at the end, so a practice match is checked as any
-- other. A class each match, chosen at random, and D.BRING creature cards at random for the draft.
-- How it plays: it tries each card it could play now and ends its turn after it (the rules played forward, D.Fold:
-- your swings land on it then), and takes the one that leaves it best off for its energy: your swings met, its own
-- swings sent, its Stronghold mended, Lasting cards, a Seal and an Aura early; never a card that does it more harm
-- than good. A card that wins the match comes first. A Paladin dummy brings its Seal and Judgement.
-- Nothing that it is sure of is worth less than a turn's end. It waits Bot.WAIT seconds between its moves, so you
-- can follow them.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local T, D = ns.Table, ns.Duel
local C = D.CARDS

local Bot = { busy = false }
D.Bot = Bot

Bot.WAIT = 2            -- seconds between its moves (time to see what each card did)
Bot.CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

local function R(a, b) return (T.random or math.random)(a, b) end

-- A new opponent: its class and the cards it brings
function Bot.New()
    Bot.secret, Bot.busy, Bot.token = nil, false, (Bot.token or 0) + 1
    Bot.class = Bot.CLASSES[R(1, #Bot.CLASSES)]
    Bot.core = nil
    local road = D.ROAD[Bot.class]
    if road then                                            -- (its core: 3 Strikes, 3 Guards, Seal, Judgement, 2 more)
        local list = { "strike", "strike", "strike", "guard", "guard", "guard", road[1], road[2] }
        local more = {}
        for i = 3, math.min(#road, 20) do more[#more + 1] = road[i] end
        for _ = 1, 2 do list[#list + 1] = table.remove(more, R(1, #more)) end
        Bot.core = list
    end
    local all = {}
    for i, key in ipairs(D.CREATURE) do all[i] = key end
    Bot.bring = {}
    for _ = 1, D.BRING do
        if #all == 0 then break end
        Bot.bring[#Bot.bring + 1] = table.remove(all, R(1, #all))
    end
end

-- How it stands once its turn is over: its Stronghold against yours, and its swings on their way
local function Standing(f, me)
    local a, b = f.sides[3 - me], f.sides[me]
    local sent = 0
    for _, w in ipairs(b.swings) do sent = sent + w.amount end
    return (b.health - a.health) + 0.7 * sent
end

local function Folded(v, log, keys, me)
    local v2 = {}
    for k, x in pairs(v) do v2[k] = x end
    v2.log = log
    D.blind = me                                     -- (the other side's trap is face down to it: not weighed)
    local ok, f = pcall(D.Fold, v2, keys)
    D.blind = nil
    if not ok then error(f, 0) end
    return f
end

-- What a card is worth to the side in seat `me`, played now and its turn ended after it (the rules played forward)
local function Worth(v, f, place, base, me, keys)
    local you = 3 - me
    local mine = f.sides[me]
    local after = Folded(v, v.log .. D.Place(place) .. ".", keys, me)
    if not after.ok then return -1 end
    if after.winner == me then return 1000 end
    if after.winner == you then return -1000 end
    local c = C[mine.deck[place]]
    local value = Standing(after, me) - base
    if c.seal then value = value + (mine.seal and -2 or 6)
    elseif c.aura then value = value + (mine.aura and -2 or 4)
    elseif c.banner then value = value + 5 end
    if c.judge and not mine.seal then value = value - 2 end          -- (a Seal first, when it can)
    if c.trap then value = value + 4 end
    if c.pet and mine.pet then value = value - 4 end                 -- (a pet already out)
    if c.totem then                                                  -- (a totem: its turns to come; a new element more)
        local out = D.Totems(mine)
        value = value + (mine.totems[c.totem] and -2 or (out == 3 and 7 or 4))
    end
    if c.recall then                                                 -- (only worth it with most totems out, and cards)
        value = value + ((D.Totems(mine) >= 3 and #mine.hand > 1) and 2 or -12)
    end
    if c.totemCheap or c.totemUp then value = value + 1.5 * D.Totems(mine) - 3 end
    if c.counterEach then value = value + 2 end
    if c.stealth then value = value + (mine.stealth and -4 or 2) end
    if c.cp then value = value + 1.5 * math.min(c.cp, D.POINTS - mine.points) end   -- (points to spend later)
    if c.finisher then value = value + (mine.points >= 3 and 1 or -3) - 1.2 * mine.points end   -- (spent: lost)
    if c.focus then value = value - 1 end                            -- (best before a dear card, not alone)
    if c.rapid or c.mark or c.sure then value = value + 1 end
    if c.saves then value = value + (mine.health <= 15 and 8 or -1) end
    if c.venom then value = value + c.venom * (c.turns or 1) * 0.8 end
    if c.daze or c.surge then value = value + 2.5 end
    if c.draw or c.raise or c.redeem then value = value + 2 end
    if c.both or c.fury then value = value + 2 end
    if c.energy then value = value + (#mine.hand > 1 and 2 or -2) end
    local function Coin(s) return s.stores and s.stores.coin or 0 end      -- (coin: 3 of it hire about a card)
    value = value + 0.9 * (Coin(after.sides[me]) - Coin(mine)) + 0.5 * (Coin(f.sides[you]) - Coin(after.sides[you]))
    if c.income then value = value + 3 * c.income end
    if c.market then                                                 -- (a boom for whoever earns more; a crash not)
        local lead = D.Count(mine, "income") - D.Count(f.sides[you], "income")
        value = value + lead * (c.market - 1) * 2
    end
    if c.buy then value = value + 3 end
    if c.hireAll then value = value + 4 * math.floor(Coin(mine) / c.hireAll) end   -- (Pay Day: a card each)
    if c.tribe or c.orders then                                      -- (a band builds: what it sets up in hand)
        local kin, attacks = 0, 0
        for _, p in ipairs(mine.hand) do
            local k = C[mine.deck[p] or ""]
            if k and p ~= place then
                if c.tribe and k.tribe == c.tribe and (k.kin or k.kinBlock or k.kinFind or k.orders) then kin = kin + 1 end
                if (k.attack or 0) > 0 then attacks = attacks + 1 end
            end
        end
        value = value + 2 * kin * (c.kin or c.kinBlock or c.kinFind or 1)
        if c.orders then value = value + c.orders * math.min(attacks, 3) end
    end
    return value / math.max(0.6, c.cost)
end

function Bot.Key(v)
    return Bot.secret and Bot.secret.match == v.match and D.Key(Bot.secret.seed, v.salt1, v.match) or nil
end

-- The move it would make now, or nil
function Bot.Choose(v)
    if v.phase == "seal" and not (Bot.secret and Bot.secret.match == v.match) then
        Bot.secret = { match = v.match, seed = T.NewSeed(), salt = T.NewSeed() }
        return "h" .. T.Hash(Bot.secret.seed) .. "," .. Bot.secret.salt .. "," .. Bot.class .. ","
            .. table.concat(Bot.bring or {}, ".") .. "," .. (Bot.core and D.CoreCode(Bot.class, Bot.core) or "")
            .. "," .. D.RULES
    end
    if v.phase == "over" and not v.seed2 and Bot.secret and Bot.secret.match == v.match and not Bot.secret.shown then
        Bot.secret.shown = true
        return "v" .. Bot.secret.seed
    end
    if v.phase == "draft" then
        local d = D.Draft(v)
        if d.next ~= 2 then return nil end
        local best, bestValue
        for i, key in ipairs(d.pool) do
            if not d.taken[i] then
                local c = C[key]
                local value = (c.rank or 1) * 3 + (c.attack or 0) + (c.block or 0) * 0.6 + (c.banner and 4 or 0)
                if not best or value > bestValue then best, bestValue = i, value end
            end
        end
        return best and ("k" .. D.Place(best)) or "k."
    end
    if v.phase == "play" then
        local keys = { nil, Bot.Key(v) }
        local f = D.Fold(v, keys)
        if f.toAct ~= 2 or f.winner then return nil end
        local best = Bot.Best(v, f, 2, keys)
        if best then return "p" .. D.Place(best) end
        local kept = 0                                        -- (what stays in its hand: D.Kept)
        for _, place in ipairs(f.sides[2].hand) do
            if D.Kept(f.sides[2].deck[place]) then kept = kept + 1 end
        end
        return kept > 0 and ("e" .. kept) or "e"
    end
end

-- The card the side in seat `me` would play now (its deck's key in keys[me]), or nil to end the turn. The match
-- grid (tools/tinderbox_grid.py) plays both seats with it
function Bot.Best(v, f, me, keys)
    local best, bestValue = nil, nil
    local base = Standing(Folded(v, v.log .. ".", keys), me)
    for _, place in ipairs(f.sides[me].hand) do
        if D.CanPlay(f, me, place) then
            local value = Worth(v, f, place, base, me, keys)
            -- (a Kept card waits for a good turn; any other is lost at the turn's end, so a little good is enough)
            local least = D.Kept(f.sides[me].deck[place]) and 0.5 or 0
            if value > least and (not bestValue or value > bestValue) then best, bestValue = place, value end
        end
    end
    return best
end

-- A match between two decks, both played as the dummy plays: { winner (1, 2, 0 even), turns, health = { a, b },
-- used = { [seat] = { key = times } } }. decks: { class, core (a list of keys) } each; seed: the match's numbers
function Bot.Simulate(a, b, seed)
    seed = tostring(seed or 1)
    local v = { classes = { a.class, b.class }, decks = { D.CoreCode(a.class, a.core), D.CoreCode(b.class, b.core) },
                log = "", pool = "", picks = "", brought = 0, salt1 = "s" .. seed, s2 = "t" .. seed, match = 1 }
    v.first = D.First(v.salt1, v.s2)
    local keys = { D.Key("a" .. seed, v.s2, 1), D.Key("b" .. seed, v.salt1, 1) }
    local f
    for _ = 1, 600 do
        f = D.Fold(v, keys)
        if not f.ok or f.winner or f.over then break end
        local place = Bot.Best(v, f, f.toAct, keys)
        v.log = v.log .. (place and D.Place(place) or ".")
    end
    f = D.Fold(v, keys)
    return { winner = f.winner or 0, turns = f.turn, health = { f.sides[1].health, f.sides[2].health },
             used = { f.sides[1].used, f.sides[2].used }, first = v.first, ok = f.ok }
end

-- Is a move its to make? (nothing changed by asking)
function Bot.Due(v)
    local mine = Bot.secret and Bot.secret.match == v.match
    if v.phase == "seal" then return not mine end
    if v.phase == "over" then return not v.seed2 and mine and not Bot.secret.shown end
    if v.phase == "draft" then return v.f ~= nil and v.f.draft.next == 2 end
    if v.phase == "play" then return v.f ~= nil and v.f.toAct == 2 and not v.f.winner end
    return false
end

-- A state came: its next move, after a moment
function Bot.Think(v)
    if Bot.busy or not D.practice or not Bot.Due(v) then return end
    Bot.busy = true
    local token = Bot.token
    C_Timer.After(Bot.WAIT, function()
        Bot.busy = false
        if Bot.token ~= token or not D.practice or not D.view then return end
        local move = Bot.Choose(D.view)
        if move then D.BotMove(move) end
    end)
end

Bot.New()

-- ControllerCam HUD: the training dummy, the card duel's practice opponent (ns.Duel.Bot). Plain on purpose: it is
-- there to learn the game against, not to beat you.
-- It plays as a guest would, through the same moves (D.BotMove): a seal, its own deck that you cannot see, picks in
-- the draft, cards, the end of its turn, and its number shown at the end, so a practice match is checked as any
-- other. A class each match, chosen at random, and D.BRING creature cards at random for the draft.
-- How it plays: it tries each card it could play now (the rules played forward, D.Fold) and takes the one that
-- does the most for its energy: damage to your Stronghold, block (worth more when its own Stronghold is low),
-- banners early, mending; never a card that does it more harm than good. A card that wins the match comes first.
-- Nothing that it is sure of is worth less than a turn's end. It waits Bot.WAIT seconds between its moves, so you
-- can follow them.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local T, D = ns.Table, ns.Duel
local C = D.CARDS

local Bot = { busy = false }
D.Bot = Bot

Bot.WAIT = 1.2          -- seconds between its moves
Bot.CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

local function R(a, b) return (T.random or math.random)(a, b) end

-- A new opponent: its class and the cards it brings
function Bot.New()
    Bot.secret, Bot.busy, Bot.token = nil, false, (Bot.token or 0) + 1
    Bot.class = Bot.CLASSES[R(1, #Bot.CLASSES)]
    local all = {}
    for i, key in ipairs(D.CREATURE) do all[i] = key end
    Bot.bring = {}
    for _ = 1, D.BRING do
        if #all == 0 then break end
        Bot.bring[#Bot.bring + 1] = table.remove(all, R(1, #all))
    end
end

-- What a card is worth to it, played now (the rules played forward)
local function Worth(v, f, place)
    local me, you = 2, 1
    local before, mine = f.sides[you], f.sides[me]
    local v2 = {}
    for k, x in pairs(v) do v2[k] = x end
    v2.log = v.log .. D.Place(place)
    local after = D.Fold(v2, { nil, Bot.Key(v) })
    if not after.ok then return -1 end
    if after.winner == me then return 1000 end
    if after.winner == you then return -1000 end
    local a, b = after.sides[you], after.sides[me]
    local c = C[mine.deck[place]]
    local value = (before.health - a.health) + 0.5 * (before.block - a.block)
    value = value + (b.block - mine.block) * (mine.health <= 20 and 0.9 or 0.5)
    value = value + 0.8 * (b.health - mine.health)                 -- (mended; or lost, Life Tap and the like)
    if c.banner then value = value + 6 end
    if c.venom then value = value + c.venom * (c.turns or 1) * 0.8 end
    if c.daze or c.surge then value = value + 2.5 end
    if c.draw or c.raise then value = value + 2 end
    if c.both then value = value + 3 end
    if c.energy then value = value + (#mine.hand > 1 and 2 or -2) end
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
            .. table.concat(Bot.bring or {}, ".")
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
        return best and ("k" .. D.Place(best)) or nil
    end
    if v.phase == "play" then
        local f = D.Fold(v, { nil, Bot.Key(v) })
        if f.toAct ~= 2 or f.winner then return nil end
        local best, bestValue = nil, 0.5
        for _, place in ipairs(f.sides[2].hand) do
            if D.CanPlay(f, 2, place) then
                local value = Worth(v, f, place)
                if value > bestValue then best, bestValue = place, value end
            end
        end
        return best and ("p" .. D.Place(best)) or "e"
    end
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

-- ControllerCam HUD: the card duel (ns.Duel), two players of a party at a table of Table.lua. The first version of
-- the trading card game (docs/card-game.md): starter decks only, cards earned in the world come later.
-- The rules: each player has a Stronghold of D.HEALTH; the first to bring the other's to 0 wins. A deck is ten
-- cards: four Strikes (1 energy, 5 attack), four Guards (1 energy, 4 block) and two cards of the player's class.
-- Each starts with five cards in hand. Players take turns; each turn gives D.ENERGY energy to spend on cards. At
-- the start of your turn your block from last turn falls away, your banners act, and you draw until you hold five
-- (the attacker, who goes second, draws to six on their first turn). An attack takes away block first, then
-- health. The first player is the defender: they set up against the raid their watcher saw coming, and play no
-- attacks on the first turn. When the draw pile runs out, the discards are shuffled into a new one. A banner stays
-- in play; a card marked "once a match" is gone once played. After D.LAST_TURN turns the higher Stronghold wins.
--
-- Hidden hands, and why the host's HUD does not deal here (as it does at poker): each HUD keeps its own deck.
--   * A match begins with a sealed exchange: the host's HUD seals a number for its deck and a second one, its
--     salt; the guest's HUD answers with the seal of its deck's number and its salt in the open; then the host's
--     salt is shown. A deck's order comes from its owner's number with the other player's salt (T.Order), so
--     neither player chooses their own order and neither knows the other's. The two salts together decide who
--     defends first.
--   * The match is a public log of plays (D.Fold reads it): every HUD runs the same rules on it, so the
--     Strongholds, block and energy are the same everywhere and nobody's HUD can change the numbers. A HUD knows
--     its own hand (it can work out its own draws); of the other's it knows only how many cards there are.
--   * When the match is over both numbers are shown, and every HUD plays the log again with both decks known: a
--     card played that was not in that player's hand then is caught (D.fair).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local T = ns.Table

local D = { checked = 0, caught = 0, said = {}, pick = 1 }
ns.Duel = D

D.GAME, D.VERSION = "duel", 1
D.SEATS = 2
D.HEALTH = 40           -- each Stronghold
D.ENERGY = 3            -- each turn
D.HAND = 5              -- cards in hand at the start, and drawn up to each turn
D.TURN = 45             -- seconds to take a turn
D.LAST_TURN = 40        -- the match ends after this many turns: the higher Stronghold wins
D.MISSED = 2            -- turns in a row let run out: the match is given up
D.SEAL_WAIT = 12        -- seconds the host's HUD waits for the guest's seal

local function Now() return GetTime and GetTime() or 0 end
local function Me() return ns.Comm and ns.Comm.Short(UnitName and UnitName("player")) end

local ICONS = [[Interface\Icons\]]
-- The cards. cost; attack, block; banner (stays in play) with sharpen (+attack on each attack card), harden (+block
-- on each block card), heal (mends your Stronghold at the start of your turns) or each (attacks then); exhaust (once
-- a match); finish (Execute: this much instead, against a Stronghold at that much or less); pierce (goes through
-- that much block); opener (only as your turn's first card); chill (their next attack card does that much less);
-- hurt and energy (Life Tap); both (the next card gives its attack as block and its block as attack too).
-- Class cards take the game's own spell name and icon (spell); the name after it is for a client without it.
D.CARDS = {
    strike       = { cost = 1, attack = 5, icon = ICONS .. "INV_Sword_04" },
    guard        = { cost = 1, block = 4, icon = ICONS .. "INV_Shield_06" },
    shieldwall   = { cost = 2, block = 11, spell = 871, name = "Shield Wall", icon = ICONS .. "Ability_Warrior_ShieldWall" },
    execute      = { cost = 1, attack = 4, finish = 12, spell = 5308, name = "Execute", icon = ICONS .. "INV_Sword_48" },
    seal         = { cost = 1, banner = true, sharpen = 1, spell = 21084, name = "Seal of Righteousness",
                     icon = ICONS .. "Ability_ThunderBolt" },
    divineshield = { cost = 2, block = 14, exhaust = true, spell = 642, name = "Divine Shield",
                     icon = ICONS .. "Spell_Holy_DivineIntervention" },
    aimedshot    = { cost = 2, attack = 9, pierce = 3, spell = 19434, name = "Aimed Shot", icon = ICONS .. "INV_Spear_07" },
    pet          = { cost = 2, banner = true, each = 2, spell = 883, name = "Call Pet",
                     icon = ICONS .. "Ability_Hunter_BeastCall" },
    backstab     = { cost = 0, attack = 4, opener = true, spell = 53, name = "Backstab", icon = ICONS .. "Ability_BackStab" },
    evasion      = { cost = 1, block = 6, spell = 5277, name = "Evasion", icon = ICONS .. "Spell_Shadow_ShadowWard" },
    shield       = { cost = 1, block = 7, exhaust = true, spell = 17, name = "Power Word: Shield",
                     icon = ICONS .. "Spell_Holy_PowerWordShield" },
    renew        = { cost = 1, banner = true, heal = 2, spell = 139, name = "Renew", icon = ICONS .. "Spell_Holy_Renew" },
    bolt         = { cost = 1, attack = 6, spell = 403, name = "Lightning Bolt", icon = ICONS .. "Spell_Nature_Lightning" },
    stoneskin    = { cost = 1, banner = true, harden = 2, spell = 8071, name = "Stoneskin Totem",
                     icon = ICONS .. "Spell_Nature_StoneSkinTotem" },
    fireball     = { cost = 2, attack = 10, spell = 133, name = "Fireball", icon = ICONS .. "Spell_Fire_FlameBolt" },
    frostnova    = { cost = 1, block = 4, chill = 3, spell = 122, name = "Frost Nova", icon = ICONS .. "Spell_Frost_FrostNova" },
    lifetap      = { cost = 0, hurt = 3, energy = 1, spell = 1454, name = "Life Tap",
                     icon = ICONS .. "Spell_Shadow_BurningSpirit" },
    shadowbolt   = { cost = 2, attack = 10, spell = 686, name = "Shadow Bolt", icon = ICONS .. "Spell_Shadow_ShadowBolt" },
    bearform     = { cost = 1, both = true, spell = 5487, name = "Bear Form", icon = ICONS .. "Ability_Racial_BearForm" },
    rejuv        = { cost = 2, banner = true, heal = 3, spell = 774, name = "Rejuvenation",
                     icon = ICONS .. "Spell_Nature_Rejuvenation" },
}
D.CLASS = {
    WARRIOR = { "shieldwall", "execute" }, PALADIN = { "seal", "divineshield" }, HUNTER = { "aimedshot", "pet" },
    ROGUE = { "backstab", "evasion" }, PRIEST = { "shield", "renew" }, SHAMAN = { "bolt", "stoneskin" },
    MAGE = { "fireball", "frostnova" }, WARLOCK = { "lifetap", "shadowbolt" }, DRUID = { "bearform", "rejuv" },
}
D.STARTER = { "strike", "strike", "strike", "strike", "guard", "guard", "guard", "guard" }

-- A player's deck: the starter cards, then the two of their class (a class without its own: a Strike and a Guard)
function D.Deck(class)
    local deck = {}
    for i, key in ipairs(D.STARTER) do deck[i] = key end
    for _, key in ipairs(D.CLASS[class or ""] or { "strike", "guard" }) do deck[#deck + 1] = key end
    return deck
end

-- A card's name: the game's own for a class card
function D.Name(key)
    local c = D.CARDS[key]
    if not c then return "?" end
    if c.spell then
        local name
        if C_Spell and C_Spell.GetSpellName then
            local ok, n = pcall(C_Spell.GetSpellName, c.spell)
            if ok and type(n) == "string" then name = n end
        end
        if not name and GetSpellInfo then
            local ok, n = pcall(GetSpellInfo, c.spell)
            if ok and type(n) == "string" then name = n end
        end
        return name or c.name
    end
    return key == "strike" and L["Strike"] or L["Guard"]
end

function D.Icon(key)
    local c = D.CARDS[key]
    if not c then return nil end
    if c.spell and GetSpellTexture then
        local ok, icon = pcall(GetSpellTexture, c.spell)
        if ok and icon then return icon end
    end
    return c.icon
end

-- What a card does, in words
function D.Text(key)
    local c = D.CARDS[key]
    if not c then return "" end
    local text
    if c.finish then text = L["%d attack, or %d against a Stronghold at %d or less"]:format(c.attack, c.finish, c.finish)
    elseif c.pierce then text = L["%d attack, through %d of their block"]:format(c.attack, c.pierce)
    elseif c.opener then text = L["%d attack; only as the first card of your turn"]:format(c.attack)
    elseif c.chill then text = L["%d block, and their next attack does %d less"]:format(c.block, c.chill)
    elseif c.sharpen then text = L["Stays in play: each attack card you play does %d more"]:format(c.sharpen)
    elseif c.harden then text = L["Stays in play: each block card you play gives %d more"]:format(c.harden)
    elseif c.heal then text = L["Stays in play: your Stronghold mends %d at the start of each of your turns"]:format(c.heal)
    elseif c.each then text = L["Stays in play: %d attack at the start of each of your turns"]:format(c.each)
    elseif c.hurt then text = L["Your Stronghold loses %d; you gain %d energy"]:format(c.hurt, c.energy)
    elseif c.both then text = L["The next card you play this turn gives its attack as block and its block as attack too"]
    elseif c.attack then text = L["%d attack"]:format(c.attack)
    elseif c.block then text = L["%d block"]:format(c.block)
    else text = "" end
    if c.exhaust then text = text .. "\n" .. L["Once a match"] end
    return text
end

---------------------------------------------------------------------------
-- The log: the match's plays, turn by turn ("." ends a turn), each card by its place in its owner's deck
---------------------------------------------------------------------------
D.PLACES = "123456789abcdefghijk"           -- deck places 1..20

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

local function Find(list, x)
    for i, y in ipairs(list) do if y == x then return i end end
end

-- A deck's order: its owner's number, the other player's salt, the match
function D.Key(seed, salt, match)
    if not (seed and salt and seed ~= "" and salt ~= "") then return nil end
    return seed .. "/" .. salt .. "/" .. tostring(match)
end

-- Who defends first (1 the host, 2 the guest): from both salts
function D.First(salt1, salt2)
    return tonumber(T.Hash(salt1 .. "/" .. salt2):sub(1, 6), 16) % 2 + 1
end

-- One player's side. With its key the draw pile holds the cards themselves; without it (the other player's
-- side) only how many there are (0s)
local function NewSide(deck, key)
    local s = { health = D.HEALTH, block = 0, energy = 0, chilled = 0, played = 0, bear = false, deck = deck,
                draw = {}, hand = {}, discard = {}, gone = {}, banners = {}, shuffles = 0, key = key }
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

local function Count(s, field)
    local n = 0
    for _, place in ipairs(s.banners) do n = n + (D.CARDS[s.deck[place]][field] or 0) end
    return n
end

-- The start of a turn: block falls away, banners act, the draw
local function Begin(f, who, turn)
    local s, o = f.sides[who], f.sides[3 - who]
    s.block, s.energy, s.played, s.bear = 0, D.ENERGY, 0, false
    for _, place in ipairs(s.banners) do
        local c = D.CARDS[s.deck[place]]
        if c.heal then s.health = math.min(D.HEALTH, s.health + c.heal) end
        if c.each and turn > 1 then Hit(o, c.each) end
    end
    if o.health <= 0 then f.winner = who end
    Draw(s, turn == 2 and D.HAND + 1 or D.HAND)
end

-- Can this card be played now? true, or false and why ("hand", "energy", "first", "opener", "health", "over")
function D.CanPlay(f, who, place)
    if f.winner or f.over then return false, "over" end
    local s = f.sides[who]
    local key = s and s.deck[place]
    local c = key and D.CARDS[key]
    if not c then return false, "hand" end
    if s.key then
        if not Find(s.hand, place) then return false, "hand" end
    elseif #s.hand == 0 or Find(s.discard, place) or Find(s.gone, place) or Find(s.banners, place) then
        return false, "hand"
    end
    if c.cost > s.energy then return false, "energy" end
    if f.turn == 1 and (c.attack or 0) > 0 then return false, "first" end
    if c.opener and s.played > 0 then return false, "opener" end
    if c.hurt and s.health <= c.hurt then return false, "health" end
    return true
end

local function Play(f, who, place)
    if not D.CanPlay(f, who, place) then return false end
    local s, o = f.sides[who], f.sides[3 - who]
    local key = s.deck[place]
    local c = D.CARDS[key]
    table.remove(s.hand, s.key and Find(s.hand, place) or 1)
    s.energy = s.energy - c.cost
    s.played = s.played + 1
    local attack, block = c.attack or 0, c.block or 0
    if c.finish and o.health <= c.finish then attack = c.finish end
    if s.bear and not c.both then attack, block, s.bear = attack + block, block + attack, false end
    if f.turn == 1 then attack = 0 end
    if attack > 0 then
        attack = attack + Count(s, "sharpen")
        if s.chilled > 0 then attack, s.chilled = math.max(0, attack - s.chilled), 0 end
    end
    if block > 0 then block = block + Count(s, "harden") end
    s.block = s.block + block
    local dealt = attack > 0 and Hit(o, attack, c.pierce) or 0
    if c.chill then o.chilled = c.chill end
    if c.hurt then s.health = s.health - c.hurt end
    if c.energy then s.energy = s.energy + c.energy end
    if c.both then s.bear = true end
    if c.banner then s.banners[#s.banners + 1] = place
    elseif c.exhaust then s.gone[#s.gone + 1] = place
    else s.discard[#s.discard + 1] = place end
    f.last = { who = who, key = key, attack = attack, dealt = dealt, block = block }
    if o.health <= 0 then f.winner = who end
    return true
end
D.Play, D.Begin = Play, Begin           -- (a card played, a turn begun, on a match laid out by hand: tests)

-- The match, played from its log: { sides = { [1], [2] }, turn, toAct, winner, over, ok, last }. keys[i]: the
-- key of a deck this HUD knows (its own; both once the numbers are shown)
function D.Fold(v, keys)
    local f = { sides = {}, ok = true, turn = 0 }
    for i = 1, 2 do
        f.sides[i] = NewSide(D.Deck(v.classes[i]), keys and keys[i])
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
-- The host's match (only on the host's HUD). The host is seat 1, the guest seat 2.
---------------------------------------------------------------------------
local H
D.secret = nil          -- this HUD's own numbers for the match it plays: { match, seed, salt }

local PHASE = { wait = "w", seal = "s", play = "p", over = "o" }
local PHASE_OF = { w = "wait", s = "seal", p = "play", o = "over" }

local function MyClass()
    local ok, _, class = pcall(UnitClass, "player")
    return ok and type(class) == "string" and class or "WARRIOR"
end

function D.Encode()
    local left = (H.phase == "play" and H.deadline) and math.max(0, math.floor(H.deadline - Now() + 0.5)) or 0
    return table.concat({ "d", H.match, PHASE[H.phase], H.first or 0, H.log or "", left, H.classes[1] or "",
        H.classes[2] or "", H.c1 or "", H.k1 or "", H.c2 or "", H.s2 or "", H.salt1 or "", H.seed1 or "",
        H.seed2 or "", H.ended or "" }, ";")
end

function D.Publish()
    if H and T.at and T.at.mine then T.State(D.Encode(), true) end
end

local function Fold(log)
    local v = { classes = H.classes, first = H.first, log = log }
    return D.Fold(v, { D.Key(D.secret and D.secret.match == H.match and D.secret.seed, H.s2, H.match) })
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

-- A match (the host): the sealed exchange first
function D.Start()
    local t = T.at
    if not (t and t.mine and H) or #t.seats < 2 or H.phase == "seal" or H.phase == "play" then return false end
    H.match = H.match + 1
    H.phase, H.log, H.ended, H.first, H.toAct = "seal", "", "", nil, nil
    H.classes = { MyClass() }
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

-- A move (the host's HUD): "h<seal>,<salt>,<class>" the guest's seal; "p<place>" a card; "e" the turn's end;
-- "v<number>" the guest's number, shown at the end
function D.OnMove(t, sender, payload)
    if not (H and type(payload) == "string") then return end
    local seat = T.Seated(t, sender)
    local kind, rest = payload:sub(1, 1), payload:sub(2)
    if kind == "h" and seat == 2 and H.phase == "seal" then
        local seal, salt, class = rest:match("^(%x+),(%d+),(%u*)$")
        if not seal then return end
        H.c2, H.s2, H.classes[2] = seal, salt, D.CLASS[class] and class or "WARRIOR"
        H.salt1 = D.secret.salt
        H.first = D.First(H.salt1, H.s2)
        H.phase, H.log = "play", ""
        return Turn()
    elseif kind == "v" and seat == 2 and H.phase == "over" and not H.seed2 then
        if rest:match("^%d+$") then H.seed2 = rest; D.Publish() end
        return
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
        if f.winner then return Over("w" .. f.winner) end
        D.Publish()
    end
end

-- The host: give up (leaving during a match)
local function GiveUp(name)
    local seat = T.at and T.Seated(T.at, name)
    if H and seat and (H.phase == "play" or H.phase == "seal") then
        if H.phase == "seal" then H.phase = "wait"; D.Publish() else Over("f" .. (3 - seat)) end
    end
end

---------------------------------------------------------------------------
-- Every HUD: what the host's HUD sends
---------------------------------------------------------------------------
function D.Decode(payload)
    local f = Split(payload, ";")
    if f[1] ~= "d" or #f < 16 then return nil end
    local blank = function(x) return x ~= "" and x or nil end
    return { match = tonumber(f[2]) or 0, phase = PHASE_OF[f[3]] or "wait", first = tonumber(f[4]) or 1, log = f[5],
             left = tonumber(f[6]) or 0, at = Now(), classes = { blank(f[7]), blank(f[8]) }, c1 = blank(f[9]),
             k1 = blank(f[10]), c2 = blank(f[11]), s2 = blank(f[12]), salt1 = blank(f[13]), seed1 = blank(f[14]),
             seed2 = blank(f[15]), ended = f[16] or "" }
end

function D.MySeat()
    local t = T.at
    return t and T.Seated(t, Me()) or nil
end

function D.Hosting() return T.at ~= nil and T.at.mine == true end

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

function D.OnState(t, payload)
    local v = D.Decode(payload)
    if not v then return end
    v.host = t.host
    local me = D.MySeat()
    if me == 2 and v.phase == "seal" and not (D.secret and D.secret.match == v.match) then
        D.secret = { match = v.match, seed = T.NewSeed(), salt = T.NewSeed() }
        T.Move("h" .. T.Hash(D.secret.seed) .. "," .. D.secret.salt .. "," .. MyClass())
    end
    if v.phase ~= "wait" and v.phase ~= "seal" and v.classes[1] and v.classes[2] then
        v.f = D.Fold(v, Keys(v))
        if not v.f.ok and not (D.fair and D.fair.match == v.match) then      -- (a play the rules do not allow)
            D.fair = { match = v.match, ok = false }
            D.caught = D.caught + 1
            ns.Say(L["The plays of card duel %d break its rules: the host's HUD let a card through it should not."]:format(v.match))
        end
    end
    if me == 2 and v.phase == "over" and not v.seed2 and D.secret and D.secret.match == v.match and not D.secret.shown then
        D.secret.shown = true
        T.Move("v" .. D.secret.seed)
    end
    if v.phase == "over" and v.seed1 and v.seed2 and not (D.fair and D.fair.match == v.match) then Check(v) end
    local was = D.view
    D.view = v
    if not (was and was.match == v.match) then D.pick = 1 end
    if v.f and me and v.f.toAct == me and v.phase == "play" then
        local key = v.match .. "." .. v.f.turn
        if not D.said[key] then
            D.said[key] = true
            D.pick = 1
            if not (D.Shown and D.Shown()) then ns.Say(L["Your turn in the card duel."]) end
        end
    end
    if D.Refresh then D.Refresh() end
end

function D.OnOpened(t)
    H = { match = 0, phase = "wait", classes = {}, missed = {} }
    D.view, D.fair, D.secret = nil, nil, nil
    D.Publish()
end

function D.OnSeated() D.Publish() end

function D.OnLeave(t, name)
    GiveUp(name)
    T.Unseat(name)
    if H and H.phase ~= "play" and H.phase ~= "seal" then D.Publish() end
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
function D.CanSeat() return true end
function D.Invite(host)
    return L["%s opened a card duel table for your party. Open the card duel (/cchud duel) to sit down."]:format(host)
end

---------------------------------------------------------------------------
-- You, at the table
---------------------------------------------------------------------------
function D.MyTurn()
    local v, me = D.view, D.MySeat()
    return v ~= nil and v.f ~= nil and me ~= nil and v.phase == "play" and v.f.toAct == me
end

-- Your hand: the deck places of the cards you hold
function D.Hand()
    local v, me = D.view, D.MySeat()
    local s = v and v.f and me and v.f.sides[me]
    return s and s.key and s.hand or {}
end

function D.Picked()
    local hand = D.Hand()
    if #hand == 0 then return nil end
    D.pick = math.max(1, math.min(D.pick or 1, #hand))
    return hand[D.pick]
end

function D.Move(step)
    local n = #D.Hand()
    if n == 0 then return end
    D.pick = ((D.pick or 1) - 1 + step) % n + 1
end

-- What A, X and Y do now: { a = { text, fn }, x = ..., y = ... }
function D.Choices()
    local out = {}
    if not (ns.Comm and ns.Comm.GroupChannel()) then return out end
    local t = T.Seen(D.GAME)
    local v = D.view
    if not t then
        out.a = { L["Open a table"], function() return T.Open(D.GAME) end }
        return out
    end
    if T.at ~= t then
        if #t.seats < D.SEATS then out.a = { L["Sit down"], function() return T.Sit(t.host) end } end
        return out
    end
    local me = D.MySeat()
    if D.MyTurn() then
        local place = D.Picked()
        if place and D.CanPlay(v.f, me, place) then
            out.a = { L["Play %s"]:format(D.Name(v.f.sides[me].deck[place])),
                      function() return T.Move("p" .. D.Place(place)) end }
        end
        out.x = { L["End your turn"], function() return T.Move("e") end }
    elseif D.Hosting() and #t.seats >= 2 and (not v or v.phase == "wait" or v.phase == "over") then
        out.a = { v and v.phase == "over" and L["Play again"] or L["Start the match"], function() return D.Start() end }
    end
    local playing = v and (v.phase == "play" or v.phase == "seal")
    out.y = { playing and L["Give up and leave"] or L["Leave the table"], function() return T.Leave() end }
    return out
end

T.Register(D.GAME, D)

function D.Describe()
    local v = D.view
    return ("card duel: %s; your hand %d; matches checked %d, caught %d"):format(
        v and ("match %d, %s, turn %d"):format(v.match, v.phase, v.f and v.f.turn or 0) or "no table seen",
        #D.Hand(), D.checked, D.caught)
end

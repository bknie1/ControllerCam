-- ControllerCam HUD: the card duel's cards (ns.Duel: D.CARDS), and the cards you earn in the world (your collection).
-- Three kinds of card:
--   * the starter cards every deck holds (Strike, Guard) and two of your class's: never lost, never traded;
--   * creature cards, in nine themed sets of three, earned by defeating those creatures: beasts (the pack),
--     dragonkin, demons, elementals, giants, the undead (the Scourge), humanoids (bandits), murlocs, and mechanical
--     foes (goblin works). Each set's first card at D.COMMON defeats, its second at D.UNCOMMON, its third (the rare)
--     for an elite, a rare or a boss of the set, or D.RARE defeats. An elite counts for more than one (as the Field
--     Guide counts it). The defeats are the ones the Field Guide's bestiary counted for this character (its
--     journal): with the Field Guide switched off nothing new is counted, and no card is earned.
--   * cards you earned stay yours, whatever the journal forgets later (ns.db.cardCollection, per character). You
--     bring up to D.BRING of them to each match's draft; they go home with you after it.
-- Some cards are silly on purpose: dice that decide the damage, a pickpocket that plays a random card of the other
-- player's deck for you. Tribes play off each other: a Murloc does more for each other Murloc played before it in
-- the same turn, and the Murloc Warleader makes every Murloc hit harder.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local D = { checked = 0, caught = 0, said = {}, pick = 1 }
ns.Duel = D

D.BRING = 5             -- cards each player brings to the draft at most
D.COMMON, D.UNCOMMON, D.RARE = 5, 25, 100   -- defeats (by what each counts for) that earn a set's cards

local ICONS = [[Interface\Icons\]]
-- The cards. cost; attack, block; tribe. banner (stays in play) with sharpen (+attack on each attack card), harden
-- (+block on each block card), heal (mends your Stronghold at the start of your turns), each (attacks then), ward
-- (block then), keep (your block no longer falls away) or kinSharpen (+attack on each card of its tribe). exhaust
-- (once a match). finish (Execute). pierce (through that much block); burn (through all of it); shatter (their
-- block gone first). opener (only as your turn's first card). chill (their next attack does that much less). hurt
-- and energy (Life Tap). both (the next card gives its attack as block and its block as attack too). pack (more
-- after another attack card this turn); kin (more for each card of its tribe played before it this turn). venom
-- (their Stronghold loses that much at the start of each of their next `turns` turns). daze (they start their next
-- turn with that much less energy); surge (you start yours with that much more). hold (your block stays through
-- your next turn's start). draw (cards drawn), kinDraw (more after a card of its tribe this turn). raise (the last
-- card of your discards back into your hand). leech (your Stronghold mends what it dealt). roll (that many dice of
-- six, added to its attack). steal (a random card of the other player's deck, played for you, free).
-- Class cards take the game's own spell name and icon (spell); the name after it is for a client without it.
D.CARDS = {
    strike       = { cost = 1, attack = 5, icon = ICONS .. "INV_Sword_04" },
    guard        = { cost = 1, block = 4, icon = ICONS .. "INV_Shield_06" },
    -- the classes'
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
    -- the pack (beasts)
    wolfpack     = { cost = 1, attack = 4, pack = 3, icon = ICONS .. "Ability_Hunter_Pet_Wolf" },
    spider       = { cost = 1, attack = 2, venom = 2, turns = 3, icon = ICONS .. "Ability_Hunter_Pet_Spider" },
    raptor       = { cost = 2, attack = 7, draw = 1, icon = ICONS .. "Ability_Hunter_Pet_Raptor" },
    -- dragonkin
    whelps       = { cost = 1, attack = 3, burn = true, icon = ICONS .. "INV_Misc_Head_Dragon_01" },
    scales       = { cost = 2, block = 8, hold = true, icon = ICONS .. "INV_Shield_05" },
    drake        = { cost = 3, attack = 12, burn = true, icon = ICONS .. "INV_Misc_Head_Dragon_Black" },
    -- demons
    imp          = { cost = 0, attack = 3, hurt = 1, icon = ICONS .. "Spell_Shadow_SummonImp" },
    voidwalker   = { cost = 2, banner = true, ward = 3, icon = ICONS .. "Spell_Shadow_SummonVoidWalker" },
    infernal     = { cost = 3, attack = 9, daze = 1, icon = ICONS .. "Spell_Shadow_SummonInfernal" },
    -- elementals
    spark        = { cost = 1, roll = 1, attack = 1, icon = ICONS .. "Spell_Fire_SealOfFire" },
    waterspirit  = { cost = 2, block = 5, daze = 1, icon = ICONS .. "Spell_Frost_SummonWaterElemental" },
    storm        = { cost = 1, surge = 2, draw = 1, icon = ICONS .. "Spell_Nature_Cyclone" },
    -- giants
    stomp        = { cost = 2, attack = 6, shatter = true, icon = ICONS .. "Ability_ThunderClap" },
    bulk         = { cost = 3, block = 15, icon = ICONS .. "Spell_Nature_Earthquake" },
    colossus     = { cost = 3, banner = true, keep = true, icon = ICONS .. "INV_Stone_15" },
    -- the Scourge (undead)
    ghoul        = { cost = 1, attack = 3, raise = true, tribe = "scourge", icon = ICONS .. "Spell_Shadow_RaiseDead" },
    plague       = { cost = 1, venom = 3, turns = 2, tribe = "scourge", icon = ICONS .. "Spell_Shadow_PlagueCloud" },
    souldrain    = { cost = 2, attack = 7, leech = true, tribe = "scourge", icon = ICONS .. "Spell_Shadow_LifeDrain02" },
    -- bandits (humanoids)
    blade        = { cost = 1, attack = 4, pierce = 4, icon = ICONS .. "INV_Misc_Bandana_03" },
    pickpocket   = { cost = 2, steal = true, icon = ICONS .. "INV_Misc_Bag_11" },
    warbanner    = { cost = 3, banner = true, sharpen = 2, icon = ICONS .. "INV_Misc_Head_Orc_01" },
    -- murlocs
    tidehunter   = { cost = 0, attack = 2, kin = 1, tribe = "murloc", icon = ICONS .. "INV_Misc_Head_Murloc_01" },
    oracle       = { cost = 1, draw = 1, kinDraw = 1, block = 2, tribe = "murloc", icon = ICONS .. "INV_Misc_Fish_02" },
    warleader    = { cost = 2, banner = true, kinSharpen = 2, tribe = "murloc",
                     icon = ICONS .. "INV_Misc_MonsterScales_07" },
    -- goblin works (mechanical)
    rocket       = { cost = 2, roll = 2, icon = ICONS .. "INV_Misc_Bomb_05" },
    shredder     = { cost = 2, attack = 5, block = 5, icon = ICONS .. "INV_Misc_Gear_01" },
    sapper       = { cost = 2, attack = 15, hurt = 5, icon = ICONS .. "Spell_Fire_SelfDestruct" },
}
D.CLASS = {
    WARRIOR = { "shieldwall", "execute" }, PALADIN = { "seal", "divineshield" }, HUNTER = { "aimedshot", "pet" },
    ROGUE = { "backstab", "evasion" }, PRIEST = { "shield", "renew" }, SHAMAN = { "bolt", "stoneskin" },
    MAGE = { "fireball", "frostnova" }, WARLOCK = { "lifetap", "shadowbolt" }, DRUID = { "bearform", "rejuv" },
}
D.STARTER = { "strike", "strike", "strike", "strike", "guard", "guard", "guard", "guard" }

-- The creature sets: the creatures that earn them (tid: the game's creature type; murlocs by their name), and their
-- three cards, common to rare
D.SETS = {
    { key = "pack", tid = 1, cards = { "wolfpack", "spider", "raptor" } },
    { key = "dragon", tid = 2, cards = { "whelps", "scales", "drake" } },
    { key = "demon", tid = 3, cards = { "imp", "voidwalker", "infernal" } },
    { key = "elemental", tid = 4, cards = { "spark", "waterspirit", "storm" } },
    { key = "giant", tid = 5, cards = { "stomp", "bulk", "colossus" } },
    { key = "scourge", tid = 6, cards = { "ghoul", "plague", "souldrain" } },
    { key = "bandit", tid = 7, cards = { "blade", "pickpocket", "warbanner" } },
    { key = "murloc", tid = 7, murloc = true, cards = { "tidehunter", "oracle", "warleader" } },
    { key = "goblin", tid = 9, cards = { "rocket", "shredder", "sapper" } },
}
D.SET_OF = {}
D.CREATURE = {}            -- every creature card, in set order
for _, set in ipairs(D.SETS) do
    for rank, key in ipairs(set.cards) do
        D.SET_OF[key] = set
        D.CARDS[key].rank = rank
        D.CREATURE[#D.CREATURE + 1] = key
    end
end
-- What a murloc is called, in the game's languages (a murloc is a humanoid: its name tells it from the rest)
D.MURLOC_WORDS = { "murloc", "múrloc", "мурлок", "멀록", "鱼人", "魚人" }

-- A player's deck: the starter cards, the two of their class (a class without its own: a Strike and a Guard), and
-- the cards they took in the draft
function D.Deck(class, drafted)
    local deck = {}
    for i, key in ipairs(D.STARTER) do deck[i] = key end
    for _, key in ipairs(D.CLASS[class or ""] or { "strike", "guard" }) do deck[#deck + 1] = key end
    for _, key in ipairs(drafted or {}) do
        if D.CARDS[key] then deck[#deck + 1] = key end
    end
    return deck
end

---------------------------------------------------------------------------
-- Names and words
---------------------------------------------------------------------------
local NAMES = {
    strike = "Strike", guard = "Guard",
    wolfpack = "Wolf Pack", spider = "Venom Spider", raptor = "Raptor Rush", whelps = "Whelp Swarm",
    scales = "Dragon Scales", drake = "Black Drake", imp = "Imp", voidwalker = "Voidwalker", infernal = "Infernal",
    spark = "Wild Spark", waterspirit = "Water Spirit", storm = "Living Storm", stomp = "Giant's Stomp",
    bulk = "Mountain's Bulk", colossus = "Stone Colossus", ghoul = "Risen Ghoul", plague = "Plague Cloud",
    souldrain = "Soul Drain", blade = "Bandit's Blade", pickpocket = "Pickpocket", warbanner = "Warlord's Banner",
    tidehunter = "Murloc Tidehunter", oracle = "Murloc Oracle", warleader = "Murloc Warleader",
    rocket = "Goblin Rocket", shredder = "Shredder", sapper = "Sapper Charge",
}
D.NAMES = NAMES
-- (the names through L, so each is translated: the list in one place)
local SAID = {
    L["Strike"], L["Guard"], L["Wolf Pack"], L["Venom Spider"], L["Raptor Rush"], L["Whelp Swarm"], L["Dragon Scales"],
    L["Black Drake"], L["Imp"], L["Voidwalker"], L["Infernal"], L["Wild Spark"], L["Water Spirit"], L["Living Storm"],
    L["Giant's Stomp"], L["Mountain's Bulk"], L["Stone Colossus"], L["Risen Ghoul"], L["Plague Cloud"], L["Soul Drain"],
    L["Bandit's Blade"], L["Pickpocket"], L["Warlord's Banner"], L["Murloc Tidehunter"], L["Murloc Oracle"],
    L["Murloc Warleader"], L["Goblin Rocket"], L["Shredder"], L["Sapper Charge"],
}
local SAID_OF = {}
do
    local order = { "strike", "guard", "wolfpack", "spider", "raptor", "whelps", "scales", "drake", "imp", "voidwalker",
        "infernal", "spark", "waterspirit", "storm", "stomp", "bulk", "colossus", "ghoul", "plague", "souldrain", "blade",
        "pickpocket", "warbanner", "tidehunter", "oracle", "warleader", "rocket", "shredder", "sapper" }
    for i, key in ipairs(order) do SAID_OF[key] = SAID[i] end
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
    return SAID_OF[key] or NAMES[key] or key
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
    local parts = {}
    local function Add(s) parts[#parts + 1] = s end
    if c.finish then Add(L["%d attack, or %d against a Stronghold at %d or less"]:format(c.attack, c.finish, c.finish))
    elseif c.roll then
        Add(c.roll == 1 and L["Roll a die: %d attack and what it shows"]:format(c.attack or 0)
            or L["Roll %d dice: their total in attack"]:format(c.roll))
    elseif c.pierce then Add(L["%d attack, through %d of their block"]:format(c.attack, c.pierce))
    elseif c.burn then Add(L["%d attack that goes through all block"]:format(c.attack))
    elseif c.opener then Add(L["%d attack; only as the first card of your turn"]:format(c.attack))
    elseif c.pack then Add(L["%d attack, %d more after another attack card this turn"]:format(c.attack, c.pack))
    elseif c.kin then Add(L["%d attack, %d more for each other Murloc played before it this turn"]:format(c.attack, c.kin))
    elseif c.attack and c.attack > 0 then Add(L["%d attack"]:format(c.attack)) end
    if c.chill then Add(L["%d block, and their next attack does %d less"]:format(c.block, c.chill))
    elseif c.block then Add(L["%d block"]:format(c.block)) end
    if c.sharpen then Add(L["Stays in play: each attack card you play does %d more"]:format(c.sharpen)) end
    if c.harden then Add(L["Stays in play: each block card you play gives %d more"]:format(c.harden)) end
    if c.heal then Add(L["Stays in play: your Stronghold mends %d at the start of each of your turns"]:format(c.heal)) end
    if c.each then Add(L["Stays in play: %d attack at the start of each of your turns"]:format(c.each)) end
    if c.ward then Add(L["Stays in play: %d block at the start of each of your turns"]:format(c.ward)) end
    if c.keep then Add(L["Stays in play: your block no longer falls away"]) end
    if c.kinSharpen then Add(L["Stays in play: each Murloc you play does %d more"]:format(c.kinSharpen)) end
    if c.hurt and c.energy then Add(L["Your Stronghold loses %d; you gain %d energy"]:format(c.hurt, c.energy))
    elseif c.hurt then Add(L["Your Stronghold loses %d"]:format(c.hurt)) end
    if c.both then Add(L["The next card you play this turn gives its attack as block and its block as attack too"]) end
    if c.shatter then Add(L["Smashes all their block first"]) end
    if c.venom then Add(L["Their Stronghold loses %d at the start of each of their next %d turns"]:format(c.venom, c.turns)) end
    if c.daze then Add(L["They start their next turn with %d energy less"]:format(c.daze)) end
    if c.surge then Add(L["You start your next turn with %d energy more"]:format(c.surge)) end
    if c.hold then Add(L["This block stays through the start of your next turn"]) end
    if c.kinDraw then Add(L["Draw %d card, %d more after another Murloc this turn"]:format(c.draw, c.kinDraw))
    elseif c.draw then Add(L["Draw %d card"]:format(c.draw)) end
    if c.raise then Add(L["Your last discarded card comes back to your hand"]) end
    if c.leech then Add(L["Your Stronghold mends what it deals"]) end
    if c.steal then Add(L["Plays a random card of their deck for you, free"]) end
    if c.exhaust then Add(L["Once a match"]) end
    return table.concat(parts, "\n")
end

---------------------------------------------------------------------------
-- Your collection: the creature cards you earned
---------------------------------------------------------------------------
local WORTH = { elite = 3, rare = 5, rareelite = 5, worldboss = 10, boss = 10 }   -- (as the Field Guide counts)
local function Worth(e)
    if e.boss then return WORTH.boss end
    return WORTH[e.class or ""] or 1
end
local function Ranked(e)
    return e.boss or (e.class and e.class ~= "normal" and e.class ~= "trivial" and e.class ~= "minus")
end

local function Murloc(name)
    if type(name) ~= "string" then return false end
    local low = name:lower()
    for _, w in ipairs(D.MURLOC_WORDS) do
        if low:find(w, 1, true) then return true end
    end
    return false
end
D.IsMurloc = Murloc

function D.Who()
    return (ns.Inventory and ns.Inventory.Me and ns.Inventory.Me()) or "?"
end

local function CleanCollection(old)
    local out = {}
    for who, c in pairs(type(old) == "table" and old or {}) do
        if type(who) == "string" and type(c) == "table" then
            local owned, bring = {}, {}
            for key, at in pairs(type(c.owned) == "table" and c.owned or {}) do
                if D.SET_OF[key] and tonumber(at) then owned[key] = tonumber(at) end
            end
            for _, key in ipairs(type(c.bring) == "table" and c.bring or {}) do
                if owned[key] and #bring < D.BRING then bring[#bring + 1] = key end
            end
            out[who] = { owned = owned, bring = bring }
        end
    end
    return out
end
ns.RegisterSaved("cardCollection", CleanCollection)

function D.Mine()
    local db = ns.db
    if type(db.cardCollection) ~= "table" then db.cardCollection = {} end
    local me = D.Who()
    local c = db.cardCollection[me]
    if not c then c = { owned = {}, bring = {} }; db.cardCollection[me] = c end
    return c
end

-- What this character did to a set's creatures: the defeats (by what each counts for), and whether an elite, a
-- rare or a boss was among them
function D.Progress(set)
    local journal = ns.db and ns.db.journal
    local beasts = type(journal) == "table" and type(journal.beasts) == "table" and journal.beasts or {}
    local char = type(journal) == "table" and type(journal.chars) == "table" and journal.chars[D.Who()]
    local kills = type(char) == "table" and type(char.kills) == "table" and char.kills or {}
    local worth, ranked = 0, false
    for key, n in pairs(kills) do
        local e = beasts[key]
        n = tonumber(n) or 0
        if type(e) == "table" and n > 0 and e.tid == set.tid
            and (set.tid ~= 7 or Murloc(e.name) == (set.murloc == true)) then
            worth = worth + n * Worth(e)
            if Ranked(e) then ranked = true end
        end
    end
    return worth, ranked
end

-- Has this card been earned by now? (true, or false and how far: defeats so far, defeats it takes)
function D.Earns(key)
    local set, c = D.SET_OF[key], D.CARDS[key]
    if not set then return false end
    local worth, ranked = D.Progress(set)
    local need = c.rank == 1 and D.COMMON or (c.rank == 2 and D.UNCOMMON or D.RARE)
    if worth >= need or (c.rank == 3 and ranked) then return true end
    return false, worth, need
end

-- Cards earned since the last look: kept, and told in chat. The new ones
function D.Collect(quiet)
    local mine = D.Mine()
    local new = {}
    for _, key in ipairs(D.CREATURE) do
        if not mine.owned[key] and D.Earns(key) then
            mine.owned[key] = time and time() or 0
            new[#new + 1] = key
        end
    end
    if not quiet then
        for _, key in ipairs(new) do
            ns.Say(L["New card for the card duel: %s. Open the card duel (/cchud duel) to see it."]:format(D.Name(key)))
        end
    end
    return new
end

function D.Owns(key) return D.Mine().owned[key] ~= nil end

function D.Bringing() return D.Mine().bring end

-- Bring a card to the draft, or leave it at home. true when it is brought now
function D.Bring(key)
    local mine = D.Mine()
    for i, k in ipairs(mine.bring) do
        if k == key then table.remove(mine.bring, i); return false end
    end
    if not mine.owned[key] or #mine.bring >= D.BRING then return false end
    mine.bring[#mine.bring + 1] = key
    return true
end

-- What earns a card, in words
local SET_WORDS = {
    pack = L["beasts"], dragon = L["dragonkin"], demon = L["demons"], elemental = L["elementals"], giant = L["giants"],
    scourge = L["undead"], bandit = L["humanoids"], murloc = L["murlocs"], goblin = L["mechanical foes"],
}
D.SET_WORDS = SET_WORDS

function D.HowToEarn(key)
    local set, c = D.SET_OF[key], D.CARDS[key]
    if not set then return "" end
    local worth = D.Progress(set)
    local words = SET_WORDS[set.key] or set.key
    if c.rank == 3 then
        return L["Earned by defeating an elite, a rare or a boss among the %s, or %d of them (%d so far)"]:format(
            words, D.RARE, worth)
    end
    return L["Earned by defeating %d %s (%d so far)"]:format(c.rank == 1 and D.COMMON or D.UNCOMMON, words, worth)
end

-- (the defeats come in as the Field Guide counts them: look again after each fight)
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function()
    C_Timer.After(2, function()
        if ns.db then D.Collect() end
    end)
end))
pcall(events.RegisterEvent, events, "PLAYER_REGEN_ENABLED")

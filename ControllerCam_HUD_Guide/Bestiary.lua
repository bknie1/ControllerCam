-- ControllerCam HUD: the field guide's bestiary (what you learned of the creatures you fight).
-- Every creature you could fight that you came across has an entry, and the more of its kind you defeat, the more
-- the entry tells, at milestones (B.MILESTONES: the 1st, 5th, 10th, 25th, 50th and 100th defeat): first what it
-- is and where it lives; then its habits (what it cast at you, what it did and said); then what it carried; then
-- the rest of its story, to the end. Each milestone opens a part of its lore (BestiaryLore.lua), from the
-- people it belongs to (ogres, furbolgs) to its own tribe or clan. An elite, a rare or a boss counts for more
-- than one (B.WORTH). Its kin count as its own: every Defias you defeat teaches you of the Defias, and the chat
-- line names the kin ("New entry for Defias Brotherhood!"), not each kind of them.
-- Where it comes from: the game says nothing to addons of a fight here (its combat log stays closed: the debug
-- report says "combat log read: false"), so a defeat is seen on the creature itself. Your target, your focus,
-- what you point at, the nameplates and your party's targets are looked at as their health changes; one that
-- dies while you or your group are on it, and that is yours to loot, is your kill. The experience line
-- ("Defias Thug dies, you gain 120 experience") counts the ones no unit showed. What a creature is (its type,
-- family, rank and level) is the game's own word for it; its kin are the creatures that share a word of its
-- name, its beast family, or the reputation its defeat changed. Where the game keeps a creature's name or GUID
-- secret (in a dungeon, for one) nothing is counted, and the debug report says how many were left out.
-- The record is the journal's (Journal.lua): what a creature is, shared by your characters; your kills, yours.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local J = ns.GuideJournal

local B = { active = false, watch = {}, watched = 0, credited = {}, looted = {}, heard = {} }
ns.Bestiary = B

B.MOST = 2500                -- creatures remembered (the ones only seen make room first)
B.LOOT_MOST, B.MAPS_MOST, B.CASTS_MOST, B.WORDS_MOST, B.REP_MOST = 12, 8, 6, 3, 3
B.LOOT_RANKED = 40           -- kinds of loot kept for an elite, a rare or a boss (a boss drops many, a few at a time)
B.ENCOUNTER_WAIT = 120       -- loot this soon after a boss is beaten is noted as after it (the dungeon probe)
B.MILESTONES = { 1, 5, 10, 25, 50, 100 }   -- defeats of a kind (its kin's and its own) at which more is learned:
                                           -- steps 1 to 6, each told in chat, nothing in between
B.FULL = #B.MILESTONES                     -- the step at which it is known fully
B.WORTH = { elite = 3, rare = 5, rareelite = 5, worldboss = 10, boss = 10 }   -- what one defeat counts for: an
                             -- elite is worth three of the ordinary, a rare five (seldom met), a boss ten; else one
B.WATCH_MOST = 200           -- creatures followed at once
B.XP_WAIT = 1                -- seconds the experience line waits for the creature's own death to be seen
B.SAME_DEATH = 4             -- seconds within which the two are one death
B.REP_WAIT = 3               -- seconds after a defeat within which a reputation change is its doing

-- The game's creature types (CreatureType): their numbers, and their names in every language the game speaks,
-- for a client that does not give the number
B.TYPES = {
    [1] = { "Beast", "Wildtier", "Bête", "Bestia", "Fera", "Животное", "야수", "野兽", "野獸" },
    [2] = { "Dragonkin", "Drachkin", "Draconien", "Dragon", "Dragonante", "Dracônico", "Dragoide", "Дракон", "용족", "龙类", "龍類" },
    [3] = { "Demon", "Dämon", "Démon", "Demonio", "Demônio", "Demone", "Демон", "악마", "恶魔", "惡魔" },
    [4] = { "Elemental", "Elementar", "Élémentaire", "Elementale", "Элементаль", "정령", "元素生物" },
    [5] = { "Giant", "Riese", "Géant", "Gigante", "Великан", "거인", "巨人" },
    [6] = { "Undead", "Untoter", "Mort-vivant", "No-muerto", "Morto-vivo", "Non Morto", "Нежить", "언데드", "亡灵", "不死族" },
    [7] = { "Humanoid", "Humanoïde", "Humanoide", "Umanoide", "Гуманоид", "인간형", "人型生物" },
    [8] = { "Critter", "Kleintier", "Bestiole", "Alimaña", "Bicho", "Animale", "Существо", "동물", "小动物", "小動物" },
    [9] = { "Mechanical", "Mechanisch", "Machine", "Mecánico", "Mecânico", "Meccanico", "Механизм", "기계", "机械", "機械" },
    [11] = { "Totem", "Tótem", "Тотем", "토템", "图腾", "圖騰" },
    [12] = { "Non-combat Pet", "Haustier", "Familier pacifique", "Mascota mansa", "Mascote não-combatente",
             "Animale non combattente", "Спутник", "애완동물", "非战斗宠物", "非戰鬥寵物" },
}
B.FAUNA = { [1] = true, [8] = true }        -- beasts and critters: the Fauna page's; the rest the Bestiary's
B.ICONS = { [1] = "Interface\\Icons\\Ability_Hunter_Pet_Wolf", [2] = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
            [3] = "Interface\\Icons\\Spell_Shadow_SummonFelHunter", [4] = "Interface\\Icons\\Spell_Frost_SummonWaterElemental",
            [5] = "Interface\\Icons\\Spell_Nature_Earthquake", [6] = "Interface\\Icons\\Spell_Shadow_RaiseDead",
            [7] = "Interface\\Icons\\INV_Misc_Head_Human_01", [8] = "Interface\\Icons\\Spell_Nature_Polymorph",
            [9] = "Interface\\Icons\\INV_Misc_Gear_01" }
B.UNKNOWN = "Interface\\Icons\\INV_Misc_QuestionMark"
-- words of a name that say what one is like, not whose kin it is (the kin of "Young Wolf" is not "Young")
B.PLAIN_WORDS = {}
for word in ("the of and young elder old greater lesser great dire large small big tiny mature adult juvenile "
    .. "rabid diseased mangy starving enraged angry wild feral vicious savage frenzied corrupted ancient elite "
    .. "black red blue green gray grey white brown dark pale giant lord lady chief captain"):gmatch("%S+") do
    B.PLAIN_WORDS[word] = true
end

-- The peoples the classic world's creatures belong to, by the word their names share: what a kin is called
-- ("New entry for Kolkar Tribe!"). The names the game gives them, checked against the Warcraft Wiki. English names, used on
-- an English client (elsewhere the names' words differ, and a kin goes by its word).
B.KIN_NAMES = {
    -- Eastern Kingdoms
    defias = "Defias Brotherhood", riverpaw = "Riverpaw Gnolls", kobold = "Kobolds", tunnel = "Tunnel Rat Kobolds",
    murloc = "Murlocs", mosshide = "Mosshide Gnolls", redridge = "Redridge Gnolls", shadowhide = "Shadowhide Gnolls",
    blackrock = "Blackrock Clan", dragonmaw = "Dragonmaw Clan", rockjaw = "Rockjaw Troggs",
    stonesplinter = "Stonesplinter Troggs", frostmane = "Frostmane Trolls", leper = "Leper Gnomes",
    scarlet = "Scarlet Crusade", syndicate = "The Syndicate", crushridge = "Crushridge Ogres",
    mudsnout = "Mudsnout Gnolls", moonrage = "Moonrage Worgen", daggerspine = "Daggerspine Naga",
    witherbark = "Witherbark Trolls", boulderfist = "Boulderfist Ogres", vilebranch = "Vilebranch Trolls",
    bloodscalp = "Bloodscalp Tribe", skullsplitter = "Skullsplitter Tribe", venture = "Venture Company",
    bloodsail = "Bloodsail Buccaneers", dustbelcher = "Dustbelcher Ogres", firegut = "Firegut Ogres",
    dreadmaul = "Dreadmaul Ogres", smolderthorn = "Smolderthorn Trolls", iron = "Dark Iron Dwarves",
    shadowforge = "Dark Iron Dwarves", twilight = "Twilight's Hammer",
    -- the Riverglades (WoW: Forever's own land)
    ["krol'dok"] = "Krol'dok Ogres", sunnyglade = "Sunnyglade", riverglades = "Riverglades",
    -- Kalimdor
    kolkar = "Kolkar Tribe", galak = "Galak Tribe", maraudine = "Maraudine Tribe", magram = "Magram Clan",
    gelkis = "Gelkis Clan", razormane = "Razormane Tribe", bristleback = "Bristleback Tribe",
    burning = "Burning Blade", grimtotem = "Grimtotem Clan", palemane = "Palemane Gnolls",
    bloodfeather = "Bloodfeather Harpies", windfury = "Windfury Harpies", witchwing = "Witchwing Harpies",
    southsea = "Southsea Freebooters", thistlefur = "Thistlefur Furbolgs", foulweald = "Foulweald Furbolgs",
    gnarlpine = "Gnarlpine Furbolgs", blackwood = "Blackwood Furbolgs", deadwood = "Deadwood Furbolgs",
    hatecrest = "Hatecrest Naga", slitherblade = "Slitherblade Naga", spitelash = "Spitelash Naga",
    dunemaul = "Dunemaul Ogres", gordunni = "Gordunni Ogres", woodpaw = "Woodpaw Gnolls",
    wastewander = "Wastewander Bandits", sandfury = "Sandfury Trolls", bael = "Bael'dun Dwarves",
    jadefire = "Jadefire Satyrs", fallenroot = "Fallenroot Satyrs", silithid = "Silithid",
    bloodfury = "Bloodfury Harpies",
}
B.FAMILY_NAMES = { Wolf = "Wolves", Wolves = "Wolves" }   -- a beast family's name for many, where not just an "s"

-- What a kin is called: its people's name (B.KIN_NAMES), a beast family's name for many ("Wolves"), or the
-- reputation that is theirs, as the game names it; else the word their names share
function B.KinName(kin)
    if type(kin) ~= "table" then return nil end
    if kin.how == "faction" then return kin.word end
    local loc = GetLocale and GetLocale() or "enUS"
    if loc ~= "enUS" and loc ~= "enGB" then return kin.word end
    if kin.how == "family" then
        local w = kin.word
        return B.FAMILY_NAMES[w] or (w:sub(-1) == "s" and w or w .. "s")
    end
    return B.KIN_NAMES[kin.word:lower()] or kin.word
end

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok then return nil end
    return a, b, c
end

---------------------------------------------------------------------------
-- Lore: what the guide tells of a people, a part at each milestone (written in BestiaryLore.lua, in English)
---------------------------------------------------------------------------
-- B.Lore("race", "ogre", { "the first part", "the next", ..., ask = { [2] = "a question after the second?" } })
-- B.Lore("kin", "crushridge", { race = "ogre", parent = nil, "its own first part", ... }): a tribe, clan or band
-- of a people (parent: a larger kin it is part of, whose parts come before its own)
B.LORE = { race = {}, kin = {} }
function B.Lore(kind, key, t)
    if B.LORE[kind] and type(key) == "string" and type(t) == "table" then B.LORE[kind][key:lower()] = t end
end

local function English()
    local loc = GetLocale and GetLocale() or "enUS"
    return type(loc) == "string" and loc:sub(1, 2) == "en"
end

-- A creature's lore: by its kin's word (or the reputation that is theirs), else a word of its own name; a tribe's
-- before a people's. Its key and kind ("kin" or "race"), or nil
function B.LoreKey(key)
    local e = J.Data().beasts[key]                           -- (Beasts() comes later in the file)
    if not (e and English()) then return nil end
    local words = {}
    local kin = B.KinOf(key)
    if kin then
        words[#words + 1] = kin.word:lower()
        for w in kin.word:gmatch("[^%s%-,']+") do words[#words + 1] = w:lower() end
    end
    for w in e.name:gmatch("[^%s%-,']+") do words[#words + 1] = w:lower() end
    -- and its people, by the name a tribe goes by ("Deadwood Furbolgs": furbolg)
    for i = 1, #words do
        local people = B.KIN_NAMES[words[i]]
        if type(people) == "string" then
            for w in people:gmatch("[^%s%-,']+") do
                words[#words + 1] = w:lower():gsub("ies$", "y"):gsub("ves$", "f"):gsub("([^s])s$", "%1")
            end
        end
    end
    for _, kind in ipairs({ "kin", "race" }) do
        for _, w in ipairs(words) do
            if B.LORE[kind][w] then return w, kind end
        end
    end
    return nil
end

-- Its parts, the people's first and its own last, at most B.FULL: { { text = , ask = }, ... }. Each kin
-- keeps all of its own; its people's fill what room is left (a tribe with little of its own says more of
-- its people)
function B.LoreParts(lkey, kind)
    local chain, layer = {}, kind == "kin" and B.LORE.kin[lkey] or nil
    while layer and #chain < 4 do
        chain[#chain + 1] = layer
        layer = type(layer.parent) == "string" and B.LORE.kin[layer.parent:lower()] or nil
    end
    local raceKey = kind == "race" and lkey or (chain[#chain] and chain[#chain].race)
    local race = type(raceKey) == "string" and B.LORE.race[raceKey:lower()] or nil
    local layers, room = {}, B.FULL
    for _, l in ipairs(chain) do
        local n = math.min(#l, room)
        table.insert(layers, 1, { l = l, n = n })
        room = room - n
    end
    if race then table.insert(layers, 1, { l = race, n = math.min(#race, room) }) end
    local out = {}
    for _, part in ipairs(layers) do
        for i = 1, part.n do
            out[#out + 1] = { text = part.l[i], ask = type(part.l.ask) == "table" and part.l.ask[i] or nil }
        end
    end
    return out
end

-- A creature's lore as far as you know it: its parts, the step you are at, and the name to give it
function B.LoreOf(key)
    local lkey, kind = B.LoreKey(key)
    if not lkey then return nil end
    local parts = B.LoreParts(lkey, kind)
    if #parts == 0 then return nil end
    return parts, (B.Step(key))
end
local function Str(v) v = ns.Plain(v); return (type(v) == "string" and v ~= "") and v or nil end
local function Num(v) v = ns.Plain(v); return type(v) == "number" and v or nil end
local function Heard(what) B.heard[what] = (B.heard[what] or 0) + 1 end
local function Beasts() return J.Data().beasts end
local function Count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

-- The npc's number in a creature's GUID ("Creature-0-3769-0-19-1234-0000ABCDEF": 1234), or nil
function B.NpcID(guid)
    if type(guid) ~= "string" then return nil end
    local kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
    return nil
end

-- A creature type's number from its name (and a beast family says it is a beast)
local typeOf
function B.TypeID(name, family)
    if not typeOf then
        typeOf = {}
        for id, names in pairs(B.TYPES) do
            for _, n in ipairs(names) do typeOf[n] = typeOf[n] or id end
        end
        local C = C_CreatureInfo
        local ids = C and Try(C.GetCreatureTypeIDs)
        for _, id in ipairs(type(ids) == "table" and ids or {}) do
            local info = Try(C.GetCreatureTypeInfo, id)
            local n = type(info) == "table" and Str(info.name) or Str(info)
            if n and type(id) == "number" then typeOf[n] = id end
        end
    end
    if name and typeOf[name] then return typeOf[name] end
    if family then return 1 end
    return nil
end

-- What a unit is, read plainly: nil for anything that is not a creature you could fight
function B.Read(unit)
    if not ns.Yes(Try(UnitExists, unit)) then return nil end
    if ns.Yes(Try(UnitIsPlayer, unit)) or ns.Yes(Try(UnitPlayerControlled, unit)) then return nil end
    if not ns.Yes(Try(UnitCanAttack, "player", unit)) then return nil end
    local name, guid = Str(Try(UnitName, unit)), ns.GUID(unit)
    if not (name and guid) then Heard("secret"); return nil end
    local npc = B.NpcID(guid)
    if not npc then return nil end                                    -- (a pet, a player, a thing)
    local ctype, family = Str(Try(UnitCreatureType, unit)), Str(Try(UnitCreatureFamily, unit))
    local tid = B.TypeID(ctype, family)
    if tid == 11 or tid == 12 then return nil end                     -- (totems and pets are no creatures to know)
    return { key = "n:" .. npc, npc = npc, name = name, guid = guid, type = ctype, tid = tid,
             family = family, class = Str(Try(UnitClassification, unit)), level = Num(Try(UnitLevel, unit)) }
end

---------------------------------------------------------------------------
-- The entries
---------------------------------------------------------------------------
local count, byName
local function Index()
    if byName then return end
    byName, count = {}, 0
    for key, e in pairs(Beasts()) do
        count = count + 1
        if not byName[e.name] or e.npc then byName[e.name] = key end
    end
end
function B.Forget() byName, count, B.kinIndex = nil, nil, nil end    -- (the record was replaced: read it again)

function B.Get(key) return key and Beasts()[key] end

-- A creature's key by its name, when one of that name is known
function B.KeyByName(name)
    Index()
    return name and byName[name]
end

-- Room for one more: the one only seen, and seen longest ago, goes
local function Room()
    Index()
    if count < B.MOST then return true end
    local beasts, worst = Beasts(), nil
    for key, e in pairs(beasts) do
        if e.kills == 0 and (not worst or (e.last or 0) < (beasts[worst].last or 0)) then worst = key end
    end
    if not worst then return false end
    if byName[beasts[worst].name] == worst then byName[beasts[worst].name] = nil end
    beasts[worst] = nil
    count = count - 1
    return true
end

local function Fresh(name)
    return { name = name, seen = 0, kills = 0, looted = 0, deaths = 0, first = J.Now(), maps = {}, loot = {}, body = {},
             casts = {}, rep = {}, said = {}, acts = {} }
end

-- A creature's entry from what a unit showed (made when new, with create); its facts kept up to date
function B.Entry(info, create)
    Index()
    local beasts = Beasts()
    local key = info.key
    local e = beasts[key]
    if not e and info.npc and beasts[info.name] then               -- known by name before its number: one entry
        e = beasts[info.name]
        beasts[info.name] = nil
        beasts[key] = e
        byName[info.name] = key
        for _, c in pairs(J.Data().chars) do                       -- (and what was said and done of it goes along)
            for _, part in ipairs({ c.kills, c.died }) do
                if part[info.name] then part[key], part[info.name] = (part[key] or 0) + part[info.name], nil end
            end
        end
        for _, n in ipairs(J.Data().news) do
            if n.key == info.name and n.page ~= "places" then n.key = key end
        end
    end
    if not e then
        if not create or not Room() then return nil end
        e = Fresh(info.name)
        beasts[key] = e
        count = count + 1
        if not byName[info.name] or info.npc then byName[info.name] = key end
        B.kinIndex = nil
    end
    e.name, e.npc = info.name, info.npc or e.npc
    e.type, e.tid = info.type or e.type, info.tid or e.tid
    e.family = info.family or e.family
    e.class = info.class or e.class
    local level = info.level
    if level and level > 0 then
        e.lo = math.min(e.lo or level, level)
        e.hi = math.max(e.hi or level, level)
    elseif level and level < 0 then
        e.boss = true
    end
    e.last = J.Now()
    return e, key
end

local function Add(t, k, n, most)
    if t[k] or Count(t) < most then t[k] = (t[k] or 0) + (n or 1) end
end

local function Here()
    local G = ns.Guide
    local key = G and G.Here and G.Here()
    return type(key) == "number" and key or nil
end

---------------------------------------------------------------------------
-- What you know of one: its step, and its kin
---------------------------------------------------------------------------
-- Its kin: { word, keys, n, kills, worth, how, name } (the creatures that share a word of its name and are of its type, or its beast
-- family, or a faction whose standing its defeat changed), or nil
function B.KinOf(key)
    local beasts = Beasts()
    local e = beasts[key]
    if not e then return nil end
    if not B.kinIndex then
        local index = { words = {}, families = {}, factions = {} }
        for k, x in pairs(beasts) do
            for word in x.name:gmatch("[^%s%-,']+") do
                local low = word:lower()
                if #low >= 3 and not B.PLAIN_WORDS[low] and low ~= (x.type or ""):lower() then
                    local slot = low .. "|" .. tostring(x.tid or "?")
                    index.words[slot] = index.words[slot] or { word = word, keys = {} }
                    index.words[slot].keys[k] = true
                end
            end
            if x.family then
                index.families[x.family] = index.families[x.family] or { word = x.family, keys = {} }
                index.families[x.family].keys[k] = true
            end
            for faction, change in pairs(x.rep) do
                if change < 0 then
                    index.factions[faction] = index.factions[faction] or { word = faction, keys = {} }
                    index.factions[faction].keys[k] = true
                end
            end
        end
        B.kinIndex = index
    end
    local index = B.kinIndex
    local best
    local function Consider(group, how)
        if not (group and group.keys[key]) then return end
        local n = Count(group.keys)
        if n >= 2 and (not best or n > best.n) then best = { word = group.word, keys = group.keys, n = n, how = how } end
    end
    for faction, change in pairs(e.rep) do                   -- (their own: the standing their defeat lowers)
        if change < 0 then Consider(index.factions[faction], "faction") end
    end
    if not best and e.family then Consider(index.families[e.family], "family") end
    if not best then
        for word in e.name:gmatch("[^%s%-,']+") do Consider(index.words[word:lower() .. "|" .. tostring(e.tid or "?")], "word") end
    end
    if not best then return nil end
    local kills, worth = 0, 0                                -- (its kin's defeats, and what they count for)
    for k in pairs(best.keys) do
        if k ~= key and beasts[k] then
            kills = kills + beasts[k].kills
            worth = worth + beasts[k].kills * B.Worth(beasts[k])
        end
    end
    best.kills, best.worth = kills, worth
    best.name = B.KinName(best)
    return best
end

-- An elite, a rare or a boss
local function Ranked(e)
    return e.boss or (e.class and e.class ~= "normal" and e.class ~= "trivial" and e.class ~= "minus")
end
B.Ranked = Ranked

-- What one defeat of it counts for (B.WORTH)
function B.Worth(e)
    if type(e) ~= "table" then return 1 end
    if e.boss then return B.WORTH.boss end
    return B.WORTH[e.class or ""] or 1
end

-- The step a count of defeats reaches
function B.StepAt(steps, known)
    local step = 0
    for i, need in ipairs(steps) do
        if known >= need then step = i end
    end
    return step
end

-- What you know of it: 0 (only seen) to B.FULL (all), with what counts towards it (its own defeats and its
-- kin's, by what each counts for) and how many more the next milestone takes
function B.Step(key)
    local e = Beasts()[key]
    if not e then return 0, 0, nil end
    local kin = B.KinOf(key)
    local known = e.kills * B.Worth(e) + (kin and kin.worth or 0)
    if e.kills == 0 then known = 0 end                       -- (its kin tell you nothing of one never fought)
    local step = B.StepAt(B.MILESTONES, known)
    local need = B.MILESTONES[step + 1]
    return step, known, need and (need - known) or nil
end

---------------------------------------------------------------------------
-- Seeing, fighting, defeating
---------------------------------------------------------------------------
-- Are you (or your pet, or your party) fighting it?
function B.Fought(unit)
    for _, who in ipairs({ "player", "pet", "party1", "party2", "party3", "party4" }) do
        if Num(Try(UnitThreatSituation, who, unit)) then return true end
    end
    if ns.Yes(Try(UnitAffectingCombat, unit)) and ns.Yes(Try(UnitAffectingCombat, "player")) then
        local on = ns.Yes(Try(UnitIsUnit, unit, "target")) or ns.Yes(Try(UnitIsUnit, unit .. "target", "player"))
            or ns.Yes(Try(UnitIsUnit, unit .. "target", "pet"))
        if on then return true end
    end
    return false
end

-- Taken from the world: one you saw
local function Follow(guid, key)
    if B.watched >= B.WATCH_MOST then                        -- (the oldest go)
        local oldest, at
        for g, w in pairs(B.watch) do
            if not at or w.at < at then oldest, at = g, w.at end
        end
        if oldest then B.watch[oldest] = nil; B.watched = B.watched - 1 end
    end
    local w = { key = key, at = GetTime() }
    B.watch[guid] = w
    B.watched = B.watched + 1
    return w
end

-- A unit looked at: seen (once for each creature), its fight followed, its defeat counted
function B.Look(unit)
    if not B.active or type(unit) ~= "string" then return end
    local guid = ns.GUID(unit)
    if not guid then                                         -- (kept secret, in a dungeon: nothing to go by)
        if ns.Yes(Try(UnitExists, unit)) then Heard("secret") end
        return
    end
    local w = B.watch[guid]
    local dead = ns.Yes(Try(UnitIsDead, unit))
    if not w then                                            -- (one followed is not read again: a body may say less)
        if dead then return end                              -- (a body found: not yours)
        local info = B.Read(unit)
        if not info then return end
        local e, key = B.Entry(info, true)
        if not e then return end
        e.seen = e.seen + 1
        local map = Here()
        if map then Add(e.maps, map, 1, B.MAPS_MOST) end
        w = Follow(info.guid, key)
        Heard("seen")
        if e.seen == 1 and ns.GuideWindow then ns.GuideWindow:Refresh() end   -- (a new one, while the book is open)
    end
    w.at = GetTime()
    if not w.fought and not dead and B.Fought(unit) then w.fought = true end
    if dead and not w.dead then
        w.dead = true
        if w.fought and not ns.Yes(Try(UnitIsTapDenied, unit)) then B.Kill(w.key, "unit") end
    end
end

-- One more defeated: counted for the account and for you, and what that taught you told
function B.Kill(key, how)
    local e = Beasts()[key]
    if not e then return end
    local was = B.Step(key)
    e.kills = e.kills + 1
    e.lastKill = J.Now()
    local mine = J.Mine().kills
    mine[key] = (mine[key] or 0) + 1
    B.kinIndex = nil
    Heard(how or "unit")
    B.last = { key = key, at = GetTime() }
    if how ~= "xp" then
        local c = B.credited[e.name]
        if c and GetTime() - c.at < B.SAME_DEATH then c.n = c.n + 1 else B.credited[e.name] = { n = 1, at = GetTime() } end
    end
    -- what that taught you, on the journal's page and in chat, with how many have been defeated: for its kin as a
    -- whole, or for it, alone of its kind
    local page = B.FAUNA[e.tid or 0] and "fauna" or "bestiary"
    local now = B.Step(key)
    local kin = B.KinOf(key)
    if not kin then                                          -- (one with kin: its kin's news is its own)
        for step = was + 1, now do J.News(page, key, step, false, nil, e.kills) end
    else
        local total = kin.kills + e.kills                    -- (in chat: how many were defeated)
        local told = J.Data().kin                            -- (each milestone of a kin told once)
        for step = (told[kin.word] or 0) + 1, B.StepAt(B.MILESTONES, kin.worth + e.kills * B.Worth(e)) do
            J.News(page, key, step, false, "kin:" .. kin.name, total)
            told[kin.word] = step
        end
    end
    if ns.GuideWindow then ns.GuideWindow:Refresh() end
end

-- "Defias Thug dies, you gain 120 experience": the game's own words, made into a pattern
local function Pattern(fmt)
    if type(fmt) ~= "string" then return nil end
    local cut = fmt:find("%d", 1, true)
    if not cut then return nil end
    local head = fmt:sub(1, cut - 1)
    head = head:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")
    head = head:gsub("%%s", "(.-)"):gsub("%%%d%$s", "(.-)")
    return "^" .. head .. "%d"
end

function B.Experience(text)
    text = Str(text)
    local pattern = Pattern(rawget(_G, "COMBATLOG_XPGAIN_FIRSTPERSON"))
    local name = text and pattern and text:match(pattern)
    name = Str(name)
    if not name then return end
    local function Count1()
        local c = B.credited[name]
        if c and GetTime() - c.at < B.SAME_DEATH + B.XP_WAIT and c.n > 0 then
            c.n = c.n - 1                                    -- (its death was seen: counted once)
            return
        end
        local key = B.KeyByName(name)
        if not key then
            local e
            e, key = B.Entry({ key = name, name = name }, true)
            if not e then return end
        end
        B.Kill(key, "xp")
    end
    if C_Timer and C_Timer.After then C_Timer.After(B.XP_WAIT, ns.Protect(Count1)) else Count1() end
end

-- What it did and said, as you saw and heard it (only of creatures in the bestiary: friends are not)
local function Words(list, text)
    for _, had in ipairs(list) do if had == text then return end end
    if #list < B.WORDS_MOST then list[#list + 1] = text end
end

function B.Heard(event, text, sender)
    text, sender = Str(text), Str(sender)
    local key = sender and B.KeyByName(sender)
    local e = key and Beasts()[key]
    if not (e and text) then return end
    if event == "CHAT_MSG_MONSTER_EMOTE" then
        Words(e.acts, text)
    else
        local me = Str(Try(UnitName, "player"))
        if me then text = text:gsub(me:gsub("(%p)", "%%%1"), "%%n") end   -- (said to whoever hears it)
        Words(e.said, text)
    end
end

function B.Cast(unit)
    if not B.active then return end
    local guid = ns.GUID(unit)
    local w = guid and B.watch[guid]
    local e = w and Beasts()[w.key]
    if not e then return end
    local name = Str(Try(UnitCastingInfo, unit)) or Str(Try(UnitChannelInfo, unit))
    if name then Add(e.casts, name, 1, B.CASTS_MOST) end
end

-- "Your reputation with the Bloodsail Buccaneers has increased by 5": right after a defeat, its doing
function B.Reputation(text)
    text = Str(text)
    local last = B.last
    if not (text and last and GetTime() - last.at <= B.REP_WAIT) then return end
    local e = Beasts()[last.key]
    if not e then return end
    for _, fmt in ipairs({ "FACTION_STANDING_INCREASED", "FACTION_STANDING_DECREASED" }) do
        local f = rawget(_G, fmt)
        if type(f) == "string" then
            local pattern = "^" .. f:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%s", "(.-)"):gsub("%%d", "(%%d+)") .. "$"
            local faction, n = text:match(pattern)
            if faction and tonumber(n) then
                n = tonumber(n) * (fmt == "FACTION_STANDING_DECREASED" and -1 or 1)
                if e.rep[faction] or Count(e.rep) < B.REP_MOST then e.rep[faction] = (e.rep[faction] or 0) + n end
                B.kinIndex = nil
                Heard("rep")
                return
            end
        end
    end
end

-- Something looted off a creature's body (Guide.lua reads the loot): what it carried, or what you skinned off it
function B.Loot(slot, id, count, kind)
    if not (B.active and GetLootSourceInfo) then return end
    local ok, raw = pcall(GetLootSourceInfo, slot)
    local guid = ok and Str(raw)
    local npc = B.NpcID(guid)
    local key = npc and ("n:" .. npc)
    local e = key and Beasts()[key]
    B.Probe(ok and raw, e ~= nil)
    if not e then return end
    local G = ns.Guide
    local skinned = G and G.Gathered(kind) and kind ~= "fishing"
    if skinned then
        Add(e.body, id, count or 1, B.LOOT_MOST)
    else
        if not B.looted[guid] then                           -- (a body looted twice is one body)
            B.lootedCount = (B.lootedCount or 0) + 1
            if B.lootedCount > 500 then B.looted, B.lootedCount = {}, 1 end
            B.looted[guid] = true
            e.looted = e.looted + 1
        end
        Add(e.loot, id, count or 1, Ranked(e) and B.LOOT_RANKED or B.LOOT_MOST)
    end
    Heard("loot")
end

-- What another module may read of a creature's loot (the dungeon maps' boss lists): by its name or its key, the
-- kinds it was seen to carry, most often first, as { { id = item, count = how many seen }, ... }, and how many of
-- its bodies were looted. Nil for one not known.
function B.LootOf(nameOrKey)
    local key = (type(nameOrKey) == "string" and Beasts()[nameOrKey]) and nameOrKey or B.KeyByName(nameOrKey)
    local e = key and Beasts()[key]
    if not e then return nil end
    local out = {}
    for id, n in pairs(e.loot) do out[#out + 1] = { id = id, count = n } end
    table.sort(out, function(x, y) if x.count ~= y.count then return x.count > y.count end return x.id < y.id end)
    return out, e.looted
end

-- The dungeon probe (the debug report's field guide line): inside a dungeon the game keeps creatures' names and
-- GUIDs secret, so nothing is noted there. Whether a boss beaten (ENCOUNTER_END) gives its name plainly, and
-- whether the loot window says plainly whose body it is, decides how a boss's loot could be noted there.
B.probe = { enc = 0, encPlain = 0, encSecret = 0, slots = 0, plain = 0, known = 0, secret = 0, none = 0, after = 0 }
function B.Encounter(id, name, success)
    local p = B.probe
    p.enc = p.enc + 1
    if ns.IsSecret(name) then p.encSecret = p.encSecret + 1 elseif Str(name) then p.encPlain = p.encPlain + 1 end
    p.last = { id = Num(id), name = Str(name), won = ns.Plain(success) == 1 or ns.Plain(success) == true, at = GetTime() }
end

function B.Probe(guid, known)
    local inside = ns.Yes(Try(IsInInstance))
    if not inside then return end
    local p = B.probe
    p.slots = p.slots + 1
    if ns.IsSecret(guid) then p.secret = p.secret + 1
    elseif Str(guid) then
        p.plain = p.plain + 1
        if known then p.known = p.known + 1 end
    else p.none = p.none + 1 end
    if p.last and GetTime() - p.last.at <= B.ENCOUNTER_WAIT then p.after = p.after + 1 end
end

function B.ProbeWords()
    local p = B.probe
    local last = p.last and ("; last %s (%s)%s"):format(p.last.name and ('"' .. p.last.name .. '"') or "no name",
        tostring(p.last.id or "?"), p.last.won and ", won" or "") or ""
    return ("dungeon probe: bosses ended %d (name plain %d, hidden %d%s); loot slots in an instance %d: source plain %d "
        .. "(%d of a known creature), hidden %d, none %d; %d within %ds of a boss"):format(p.enc, p.encPlain,
        p.encSecret, last, p.slots, p.plain, p.known, p.secret, p.none, p.after, B.ENCOUNTER_WAIT)
end

-- You died: the creature you were fighting did it
function B.Died()
    local info = B.Read("target")
    if not info or ns.Yes(Try(UnitIsDead, "target")) then return end
    local e, key = B.Entry(info)
    if not e then return end
    e.deaths = e.deaths + 1
    local died = J.Mine().died
    died[key] = (died[key] or 0) + 1
end

---------------------------------------------------------------------------
-- Listening
---------------------------------------------------------------------------
local function Watched(unit)
    return unit == "target" or unit == "focus" or unit == "mouseover" or unit == "softenemy"
        or unit:find("^nameplate%d") ~= nil or unit:find("^party%dtarget$") ~= nil
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event, a, b, c, ...)
    if event == "UNIT_HEALTH" or event == "UNIT_FLAGS" or event == "NAME_PLATE_UNIT_ADDED"
        or event == "NAME_PLATE_UNIT_REMOVED" then
        if type(a) == "string" and Watched(a) then B.Look(a) end
    elseif event == "PLAYER_TARGET_CHANGED" then B.Look("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then B.Look("mouseover")
    elseif event == "PLAYER_FOCUS_CHANGED" then B.Look("focus")
    elseif event == "UNIT_TARGET" then
        if type(a) == "string" and a:find("^party%d$") then B.Look(a .. "target") end
    elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        if type(a) == "string" and Watched(a) then B.Cast(a) end
    elseif event == "CHAT_MSG_COMBAT_XP_GAIN" then B.Experience(a)
    elseif event == "CHAT_MSG_COMBAT_FACTION_CHANGE" then B.Reputation(a)
    elseif event == "CHAT_MSG_MONSTER_SAY" or event == "CHAT_MSG_MONSTER_YELL" or event == "CHAT_MSG_MONSTER_EMOTE" then
        B.Heard(event, a, b)
    elseif event == "PLAYER_DEAD" then B.Died()
    elseif event == "ENCOUNTER_END" then B.Encounter(a, b, select(2, ...))   -- (id, name, ..., success)
    end
end))

B.EVENTS = { "UNIT_HEALTH", "UNIT_FLAGS", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_TARGET_CHANGED",
             "UPDATE_MOUSEOVER_UNIT", "PLAYER_FOCUS_CHANGED", "UNIT_TARGET", "UNIT_SPELLCAST_START",
             "UNIT_SPELLCAST_CHANNEL_START", "CHAT_MSG_COMBAT_XP_GAIN", "CHAT_MSG_COMBAT_FACTION_CHANGE",
             "CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_EMOTE", "PLAYER_DEAD",
             "ENCOUNTER_END" }

function B.Listen(on)
    B.active = on and true or false
    events:UnregisterAllEvents()
    if on then
        for _, e in ipairs(B.EVENTS) do pcall(events.RegisterEvent, events, e) end
    else
        B.watch, B.watched, B.credited = {}, 0, {}
    end
    B.Forget()
end

function B.Describe()
    local beasts = J.Data().beasts
    local known, fought, full = 0, 0, 0
    for key, e in pairs(beasts) do
        known = known + 1
        if e.kills > 0 then fought = fought + 1 end
        if B.Step(key) >= B.FULL then full = full + 1 end
    end
    local heard = {}
    for _, k in ipairs({ "seen", "unit", "xp", "loot", "rep", "secret" }) do heard[#heard + 1] = k .. " " .. (B.heard[k] or 0) end
    local peoples, kins = 0, 0
    for _ in pairs(B.LORE.race) do peoples = peoples + 1 end
    for _ in pairs(B.LORE.kin) do kins = kins + 1 end
    return ("bestiary: %d known, %d fought, %d known fully; followed now %d; since reload: %s; lore of %d peoples, %d kins%s; %s")
        :format(known, fought, full, B.watched, table.concat(heard, ", "), peoples, kins,
            English() and "" or " (English game only)", B.ProbeWords())
end

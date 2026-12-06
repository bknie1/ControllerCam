-- ControllerCam HUD: the item library. Facts about World of Warcraft: Forever's own crafting materials, the items no
-- classic guide knows: which professions use each, where it comes from, and whether the game calls it scarce.
-- With them the advice knows a lump of Bauxite is wanted by crafters, not "nothing says you need it".
--
-- Gathered by hand on 2026-12-05 from the Warcraft Wiki (warcraft.wiki.gg, text under CC BY-SA 4.0), one page at a
-- time: the wiki's Forever items crossed with its crafting reagents by profession, then each material's own page
-- (its item number, "Reagent for", how it is gathered or made, "Scarce"). Facts only; no text is copied. Classic
-- materials are left out on purpose: their wiki pages describe the retail game (stacks of 1000, Jewelcrafting).
-- What the game and your own characters say wins: a recipe of yours that wants it keeps it (Professions.lua), and
-- the auction house's own prices decide what it is worth (Market.lua).

local ADDON, ns = ...
local L = ns.L

local IL = {}
ns.ItemLibrary = IL

-- uses: the professions that use it (Professions.lua's keys); from: where it comes from (IL.FROM);
-- scarce: the game calls it Scarce (a rare find while gathering); endgame: made for level-60 crafting
IL.ITEMS = {
    [249425] = { uses = { "enchanting", "engineering" }, from = "mine", scarce = true },                     -- Bauxite
    [249391] = { uses = { "alchemy", "enchanting", "engineering", "tailoring" }, from = "mine", scarce = true }, -- Pyrite
    [249426] = { uses = { "mining", "enchanting", "engineering" }, from = "mine", scarce = true },          -- Pitchblende
    [248815] = { uses = { "mining" }, from = "mine_hyjal", endgame = true },                          -- Heavy Thorium Ore
    [248819] = { uses = { "alchemy", "enchanting" }, from = "mine_hyjal", endgame = true },           -- Fel Crystal
    [249726] = { uses = { "blacksmithing", "enchanting", "engineering" }, from = "smelt" },             -- Azerothium Bar
    [251291] = { uses = { "alchemy", "blacksmithing", "engineering" }, from = "smelt", endgame = true }, -- Heavy Thorium Bar
    [251290] = { uses = { "blacksmithing", "engineering" }, from = "transmute", endgame = true },     -- Legionite Bar
    [248822] = { uses = { "alchemy", "blacksmithing", "enchanting", "engineering" }, from = "herb_hyjal",
                 endgame = true },                                                                     -- Death Lotus
    [248821] = { uses = { "alchemy" }, from = "herb_hyjal", endgame = true },                          -- Demonsage
    [248823] = { uses = { "alchemy", "engineering" }, from = "herb_hyjal", endgame = true },           -- Marefoil
    [249399] = { uses = { "alchemy", "enchanting" }, from = "herb", scarce = true },                  -- Frilled Lichen
    [249424] = { uses = { "alchemy", "enchanting" }, from = "herb", scarce = true },                  -- Rosecap
    [249274] = { uses = { "alchemy", "enchanting" }, from = "herb", scarce = true },                  -- Stranglevine
    [249427] = { uses = { "blacksmithing", "leatherworking", "tailoring" }, from = "skin", scarce = true }, -- Pristine Leather
    [249428] = { uses = { "engineering", "leatherworking", "tailoring" }, from = "skin", scarce = true },  -- Pristine Hide
    [248824] = { uses = { "leatherworking" }, from = "skin", endgame = true },                        -- Fel Hide
    [248825] = { uses = { "leatherworking" }, from = "skin", endgame = true },                        -- Fel Leather
    [273128] = { uses = { "enchanting" }, from = "boss" },                                             -- Maker's Spark
    [260784] = { uses = { "engineering" }, from = "engineer" },                                       -- SAF-T Tabs
    [268415] = { uses = {}, from = "seeds" },                                                         -- Commonplace Herb Seeds
}

IL.FROM = {
    mine = L["mined"], mine_hyjal = L["mined in Mount Hyjal"], herb = L["gathered by herbalists"],
    herb_hyjal = L["gathered by herbalists in Mount Hyjal"], skin = L["skinned from beasts"],
    smelt = L["smelted by miners"], transmute = L["an alchemist's transmute"], engineer = L["made by engineers"],
    boss = L["dropped by a dungeon boss"], seeds = L["found while gathering herbs; grown while camping"],
}

function IL.Get(id)
    if type(id) ~= "number" then return nil end
    return IL.ITEMS[id]
end

-- A profession's name in your language (the game's spell for it), else in English
local function ProfName(kind)
    local P = ns.Professions
    for _, p in ipairs(P and P.LIST or {}) do
        if p[1] == kind then
            local get = (C_Spell and C_Spell.GetSpellName) or GetSpellInfo
            local ok, n = false, nil
            if get then ok, n = pcall(get, p[2]) end
            if ok and type(n) == "string" and n ~= "" and not ns.IsSecret(n) then return n end
            return p[3]
        end
    end
    return kind
end
IL.ProfName = ProfName

-- The professions that use it, by name: "Alchemy, Enchanting", or nil
local function Names(e)
    if not e or #e.uses == 0 then return nil end
    local names = {}
    for _, kind in ipairs(e.uses) do names[#names + 1] = ProfName(kind) end
    return table.concat(names, ", ")
end

-- "used in Alchemy, Enchanting" (and "  ·  scarce"), or nil when it is in no recipe
function IL.UsesText(id, withScarce)
    local e = IL.Get(id)
    local names = Names(e)
    if not names then return nil end
    local text = L["used in %s"]:format(names)
    if withScarce and e.scarce then text = text .. "  ·  " .. L["scarce"] end
    return text
end

-- Where it comes from, in words
function IL.FromText(id)
    local e = IL.Get(id)
    return e and IL.FROM[e.from] or nil
end

-- One of your characters (on this realm, as Professions.lua noted them) has a profession that uses it:
-- "Sol (Enchanting)", or nil
function IL.YoursUse(id)
    local e = IL.Get(id)
    local P = ns.Professions
    if not (e and P and P.Characters) then return nil end
    for c in P.Characters() do
        for _, kind in ipairs(e.uses) do
            if c.rec.prof[kind] then return ("%s (%s)"):format(P.Short(c.who), ProfName(kind)) end
        end
    end
    return nil
end

-- The Item details window's lines: { { label, text } }
function IL.Lines(id)
    local out = {}
    local e = IL.Get(id)
    if not e then return out end
    local names = Names(e)
    if names then out[#out + 1] = { L["Used in"], names } end
    local from = IL.FromText(id)
    if from then out[#out + 1] = { L["Comes from"], from .. (e.scarce and ("  ·  " .. L["scarce"]) or "") } end
    return out
end

function IL.Describe()
    local n = 0
    for _ in pairs(IL.ITEMS) do n = n + 1 end
    return { ("%d Forever materials"):format(n) }
end

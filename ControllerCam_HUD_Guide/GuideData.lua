-- ControllerCam HUD: what the field guide has heard.
-- Where each fish, herb and ore is said to be found (by the game's map numbers, the likeliest first), what skill
-- it takes, and a word or two on how it is found. Written down from what is commonly said of the old world
-- (2026-11): hearsay, and not checked against this game. The guide marks it so ("by repute"), and what you take
-- yourself is counted place by place and comes before it (Guide.lua). A hide has no place: beasts are everywhere.
-- An item that is not here is still in the guide, with its prices and what you hold; it only has no places.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

-- Kalimdor
local DUROTAR, MULGORE, BARRENS, TELDRASSIL, DARKSHORE, ASHENVALE = 1411, 1412, 1413, 1438, 1439, 1440
local NEEDLES, STONETALON, DESOLACE, FERALAS, DUSTWALLOW, TANARIS = 1441, 1442, 1443, 1444, 1445, 1446
local AZSHARA, FELWOOD, UNGORO, MOONGLADE, SILITHUS, WINTERSPRING = 1447, 1448, 1449, 1450, 1451, 1452
-- Eastern Kingdoms
local ALTERAC, ARATHI, BADLANDS, BLASTED, TIRISFAL, SILVERPINE = 1416, 1417, 1418, 1419, 1420, 1421
local WPL, EPL, HILLSBRAD, HINTERLANDS, DUNMOROGH, GORGE = 1422, 1423, 1424, 1425, 1426, 1427
local STEPPES, ELWYNN, DEADWIND, DUSKWOOD, LOCH, REDRIDGE = 1428, 1429, 1430, 1431, 1432, 1433
local STRANGLETHORN, SWAMP, WESTFALL, WETLANDS = 1434, 1435, 1436, 1437

local D = {}
ns.GuideData = D

-- Cloth: no skill gathers it, anyone can loot it. { the cloth, the levels of the humanoids said to carry it }
D.CLOTH = { { 2589, 5, 20 }, { 2592, 15, 30 }, { 4306, 25, 45 }, { 4338, 40, 52 }, { 14047, 50, 60 }, { 14256 },
            { 14342 } }

-- The zones' names in English, for when the game gives no name for a map number
D.ZONES = {
    [DUROTAR] = "Durotar", [MULGORE] = "Mulgore", [BARRENS] = "The Barrens", [TELDRASSIL] = "Teldrassil",
    [DARKSHORE] = "Darkshore", [ASHENVALE] = "Ashenvale", [NEEDLES] = "Thousand Needles",
    [STONETALON] = "Stonetalon Mountains", [DESOLACE] = "Desolace", [FERALAS] = "Feralas",
    [DUSTWALLOW] = "Dustwallow Marsh", [TANARIS] = "Tanaris", [AZSHARA] = "Azshara", [FELWOOD] = "Felwood",
    [UNGORO] = "Un'Goro Crater", [MOONGLADE] = "Moonglade", [SILITHUS] = "Silithus", [WINTERSPRING] = "Winterspring",
    [ALTERAC] = "Alterac Mountains", [ARATHI] = "Arathi Highlands", [BADLANDS] = "Badlands",
    [BLASTED] = "Blasted Lands", [TIRISFAL] = "Tirisfal Glades", [SILVERPINE] = "Silverpine Forest",
    [WPL] = "Western Plaguelands", [EPL] = "Eastern Plaguelands", [HILLSBRAD] = "Hillsbrad Foothills",
    [HINTERLANDS] = "The Hinterlands", [DUNMOROGH] = "Dun Morogh", [GORGE] = "Searing Gorge",
    [STEPPES] = "Burning Steppes", [ELWYNN] = "Elwynn Forest", [DEADWIND] = "Deadwind Pass",
    [DUSKWOOD] = "Duskwood", [LOCH] = "Loch Modan", [REDRIDGE] = "Redridge Mountains",
    [STRANGLETHORN] = "Stranglethorn Vale", [SWAMP] = "Swamp of Sorrows", [WESTFALL] = "Westfall",
    [WETLANDS] = "Wetlands",
}

-- Fishing by water: { the skill to get a line out at all, the skill at which none get away }
local function Waters(low, sure, ...)
    for _, map in ipairs({ ... }) do D.FISHING[map] = { low, sure } end
end
D.FISHING = {}
Waters(1, 25, DUROTAR, MULGORE, TELDRASSIL, TIRISFAL, DUNMOROGH, ELWYNN)
Waters(1, 75, BARRENS, DARKSHORE, SILVERPINE, LOCH, WESTFALL)
Waters(55, 150, ASHENVALE, STONETALON, HILLSBRAD, DUSKWOOD, REDRIDGE, WETLANDS)
Waters(130, 225, NEEDLES, DESOLACE, DUSTWALLOW, ALTERAC, ARATHI, STRANGLETHORN, SWAMP)
Waters(205, 300, FERALAS, TANARIS, AZSHARA, FELWOOD, UNGORO, MOONGLADE, WPL, HINTERLANDS)
Waters(330, 425, SILITHUS, WINTERSPRING, EPL, STEPPES, DEADWIND)

-- A word on how it is found
D.HOW = {
    coast = L["the open sea, along the shore"],
    inland = L["lakes and rivers"],
    schools = L["a school of them in the water gives nothing else"],
    pools = L["only from the schools that gather in lakes and rivers"],
    night = L["bites after dark"],
    day = L["bites by day"],
    cold = L["in the cold months only"],
    warm = L["in the warm months only"],
    rare = L["a rare vein among the common ones"],
    inside = L["found now and then inside other herbs"],
    stone = L["comes out of the vein with the ore"],
    caves = L["grows in caves"],
    graves = L["grows among graves"],
    shore = L["grows under water, along the shore"],
    only = L["found nowhere else"],
}

-- [item] = { at = { maps, the likeliest first }, how = { words from D.HOW }, skill = what it takes (herbs and
-- ore), with = another item whose places are its own }
local STARTS = { ELWYNN, MULGORE, TELDRASSIL, TIRISFAL, DUROTAR, DUNMOROGH }
local SOUTH_SEA = { TANARIS, FERALAS, AZSHARA, STRANGLETHORN }
local WILD_WATER = { FERALAS, HINTERLANDS, UNGORO, FELWOOD, AZSHARA }

D.items = {
    -- fish
    [6291]  = { at = STARTS, how = { "inland" } },                                       -- Raw Brilliant Smallfish
    [6303]  = { at = { DUROTAR, DARKSHORE, WESTFALL, TELDRASSIL }, how = { "coast" } },  -- Raw Slitherskin Mackerel
    [6289]  = { at = { LOCH, BARRENS, SILVERPINE, DARKSHORE, WESTFALL }, how = { "inland" } },   -- Raw Longjaw Mud Snapper
    [6317]  = { at = { LOCH }, how = { "inland", "only" } },                             -- Raw Loch Frenzy
    [6361]  = { at = { DARKSHORE, WESTFALL, BARRENS, SILVERPINE }, how = { "coast" } },  -- Raw Rainbow Fin Albacore
    [6308]  = { at = { REDRIDGE, DUSKWOOD, WETLANDS, HILLSBRAD, ASHENVALE }, how = { "inland" } },   -- Raw Bristle Whisker Catfish
    [6358]  = { at = { WETLANDS, HILLSBRAD, ASHENVALE, STRANGLETHORN, DUSTWALLOW }, how = { "coast", "schools" } },   -- Oily Blackmouth
    [6359]  = { at = { STRANGLETHORN, DESOLACE, DUSTWALLOW, ARATHI, SWAMP }, how = { "coast", "schools" } },   -- Firefin Snapper
    [6362]  = { at = { STRANGLETHORN, DESOLACE, DUSTWALLOW, ARATHI, SWAMP }, how = { "coast" } },    -- Raw Rockscale Cod
    [8365]  = { at = { ARATHI, ALTERAC, DUSTWALLOW, NEEDLES, SWAMP }, how = { "inland" } },          -- Raw Mithril Head Trout
    [4603]  = { at = { STRANGLETHORN, TANARIS, FERALAS, AZSHARA }, how = { "coast" } },  -- Raw Spotted Yellowtail
    [13754] = { at = SOUTH_SEA, how = { "coast" } },                                     -- Raw Glossy Mightfish
    [13755] = { at = SOUTH_SEA, how = { "coast", "cold" } },                             -- Winter Squid
    [13756] = { at = SOUTH_SEA, how = { "coast", "warm" } },                             -- Raw Summer Bass
    [13758] = { at = WILD_WATER, how = { "inland" } },                                   -- Raw Redgill
    [13759] = { at = WILD_WATER, how = { "inland", "night" } },                          -- Raw Nightfin Snapper
    [13760] = { at = WILD_WATER, how = { "inland", "day" } },                            -- Raw Sunscale Salmon
    [13888] = { at = { AZSHARA, BLASTED }, how = { "coast" } },                          -- Darkclaw Lobster
    [13889] = { at = { WINTERSPRING, EPL }, how = { "inland" } },                        -- Raw Whitescale Salmon
    [13893] = { at = { AZSHARA, FERALAS, TANARIS }, how = { "coast" } },                 -- Large Raw Mightfish
    [13422] = { at = { AZSHARA, FERALAS, TANARIS, STRANGLETHORN }, how = { "coast", "night" } },     -- Stonescale Eel
    [6522]  = { at = { BARRENS }, how = { "inland", "only" } },                          -- Deviate Fish
    [21071] = { at = { LOCH, SILVERPINE, BARRENS, HILLSBRAD }, how = { "pools" } },      -- Raw Sagefish
    [21153] = { at = { ALTERAC, ARATHI, STRANGLETHORN, DUSTWALLOW }, how = { "pools" } },    -- Raw Greater Sagefish

    -- herbs
    [2447]  = { skill = 1, at = STARTS },                                                -- Peacebloom
    [765]   = { skill = 1, at = { ELWYNN, MULGORE, TELDRASSIL, TIRISFAL } },             -- Silverleaf
    [2449]  = { skill = 15, at = { MULGORE, DUROTAR, ELWYNN, DUNMOROGH } },              -- Earthroot
    [785]   = { skill = 50, at = { BARRENS, WESTFALL, LOCH, DARKSHORE, SILVERPINE } },   -- Mageroyal
    [2450]  = { skill = 70, at = { BARRENS, SILVERPINE, DARKSHORE, LOCH, REDRIDGE } },   -- Briarthorn
    [2452]  = { with = 2450, how = { "inside" } },                                       -- Swiftthistle
    [3820]  = { skill = 85, at = { STRANGLETHORN, WETLANDS, HILLSBRAD, DESOLACE }, how = { "shore" } },   -- Stranglekelp
    [2453]  = { skill = 100, at = { ASHENVALE, HILLSBRAD, STONETALON, WETLANDS, DUSKWOOD } },    -- Bruiseweed
    [3355]  = { skill = 115, at = { STONETALON, ARATHI, STRANGLETHORN, BADLANDS } },     -- Wild Steelbloom
    [3369]  = { skill = 120, at = { DUSKWOOD, DESOLACE, WETLANDS }, how = { "graves" } },    -- Grave Moss
    [3356]  = { skill = 125, at = { WETLANDS, ASHENVALE, STRANGLETHORN, HILLSBRAD } },   -- Kingsblood
    [3357]  = { skill = 150, at = { WETLANDS, STRANGLETHORN, DUSTWALLOW, HILLSBRAD } },  -- Liferoot
    [3818]  = { skill = 160, at = { SWAMP, STRANGLETHORN, ARATHI, DUSTWALLOW } },        -- Fadeleaf
    [3821]  = { skill = 170, at = { ARATHI, STRANGLETHORN, BADLANDS, SWAMP } },          -- Goldthorn
    [3358]  = { skill = 185, at = { HINTERLANDS, ARATHI, STRANGLETHORN, FERALAS } },     -- Khadgar's Whisker
    [3819]  = { skill = 195, at = { ALTERAC }, how = { "only" } },                       -- Wintersbite
    [4625]  = { skill = 205, at = { TANARIS, GORGE, BADLANDS, BLASTED } },               -- Firebloom
    [8831]  = { skill = 210, at = { FERALAS, HINTERLANDS, TANARIS, AZSHARA } },          -- Purple Lotus
    [8153]  = { with = 8831, how = { "inside" } },                                       -- Wildvine
    [8836]  = { skill = 220, at = { WPL, EPL, FELWOOD } },                               -- Arthas' Tears
    [8838]  = { skill = 230, at = { FERALAS, HINTERLANDS, AZSHARA, EPL } },              -- Sungrass
    [8839]  = { skill = 235, at = { SWAMP, UNGORO } },                                   -- Blindweed
    [8845]  = { skill = 245, at = { HINTERLANDS, DESOLACE }, how = { "caves" } },        -- Ghost Mushroom
    [8846]  = { skill = 250, at = { FELWOOD, BLASTED, DESOLACE } },                      -- Gromsblood
    [13464] = { skill = 260, at = { UNGORO, AZSHARA, FERALAS, EPL } },                   -- Golden Sansam
    [13463] = { skill = 270, at = { UNGORO, AZSHARA, WPL, FELWOOD } },                   -- Dreamfoil
    [13465] = { skill = 280, at = { WINTERSPRING, UNGORO, AZSHARA } },                   -- Mountain Silversage
    [13466] = { skill = 285, at = { EPL, WPL, FELWOOD } },                               -- Plaguebloom
    [13467] = { skill = 290, at = { WINTERSPRING }, how = { "only" } },                  -- Icecap
    [13468] = { skill = 300, at = { WINTERSPRING, EPL, STEPPES, SILITHUS } },            -- Black Lotus

    -- ore, and the stone that comes with it
    [2770]  = { skill = 1, at = { BARRENS, DUROTAR, DUNMOROGH, ELWYNN, MULGORE } },      -- Copper Ore
    [2771]  = { skill = 65, at = { HILLSBRAD, REDRIDGE, STONETALON, WETLANDS, NEEDLES } },   -- Tin Ore
    [2775]  = { skill = 75, with = 2771, how = { "rare" } },                             -- Silver Ore
    [2772]  = { skill = 125, at = { ARATHI, DESOLACE, NEEDLES, ALTERAC, STRANGLETHORN } },   -- Iron Ore
    [2776]  = { skill = 155, with = 2772, how = { "rare" } },                            -- Gold Ore
    [3858]  = { skill = 175, at = { BADLANDS, TANARIS, HINTERLANDS, GORGE, FELWOOD } },  -- Mithril Ore
    [7911]  = { skill = 230, with = 3858, how = { "rare" } },                            -- Truesilver Ore
    [11370] = { skill = 230, at = { GORGE, STEPPES } },                                  -- Dark Iron Ore
    [10620] = { skill = 245, at = { UNGORO, WINTERSPRING, EPL, STEPPES, SILITHUS } },    -- Thorium Ore
    [2835]  = { skill = 1, with = 2770, how = { "stone" } },                             -- Rough Stone
    [2836]  = { skill = 65, with = 2771, how = { "stone" } },                            -- Coarse Stone
    [2838]  = { skill = 125, with = 2772, how = { "stone" } },                           -- Heavy Stone
    [7912]  = { skill = 175, with = 3858, how = { "stone" } },                           -- Solid Stone
    [12365] = { skill = 245, with = 10620, how = { "stone" } },                          -- Dense Stone
}

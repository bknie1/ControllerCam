-- ControllerCam HUD, dungeon maps: which dungeons have a map, and what it is made of.
--
-- Two kinds of map, both 3:2:
--   * Santiago Reyes's maps of the dungeons new in WoW: Forever (artist = true). Drawn and kept by him
--     (https://sreyesmaps.com, "Proyecto Atlas de Azeroth: Forever"); used with his permission, which asks that he is
--     credited, that his watermark and credits stay on the maps, and that nobody sells them. Each floor is two
--     textures in Media/Maps (docs/make_dungeon_maps.py makes them from his pictures): <art>a, the left two thirds,
--     and <art>b, the right third. They are not under the HUD's licence (see LICENSE).
--   * The game's own classic dungeon maps: twelve tiles of 256 (four across, three down) that still ship with the
--     client, by file number. Only the top-left 1002 x 668 of them is the map.
-- instance: the dungeon's number, the eighth thing GetInstanceInfo() says inside it. Dire Maul's wings share one, so
-- its floors are its wings. wing: the part of a place a floor belongs to (Scarlet Monastery's four wings, Dire Maul's
-- three): the d-pad's left and right go from wing to wing, up and down from floor to floor. name: shown only where the game does not name the dungeon itself (GetRealZoneText).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local D = { CREDIT = "Santiago Reyes", SITE = "sreyesmaps.com" }
ns.DungeonMapData = D

D.list = {
    -- New in WoW: Forever, drawn by Santiago Reyes
    { key = "hot", instance = 3065, name = L["Hall of Thanes"], artist = true, floors = {
            { name = L["Hall of Thanes"], art = "hot1" },
    } },
    { key = "rol", instance = 2999, name = L["Ruins of Lordaeron"], artist = true, floors = {
            { name = L["Ruins of Lordaeron"], art = "rol1" },
    } },
    { key = "exc", instance = 2998, name = L["Excavation Site: Wetlands"], artist = true, floors = {
            { name = L["Excavation Site: Wetlands"], art = "exc1" },
    } },
    { key = "kroldok", instance = 3039, name = L["Krol'dok Stronghold"], artist = true, floors = {
            { name = L["Krol'dok Stronghold"], art = "kroldok1" },
    } },
    { key = "dal", instance = 2959, name = L["City of Dalaran"], artist = true, floors = {
            { name = L["City of Dalaran"], art = "dal1" },
            { name = L["Dalaran Sewers"], art = "dal2" },
    } },
    { key = "drowned", instance = 2970, name = L["The Drowned City"], artist = true, floors = {
            { name = L["The Drowned City"], art = "drowned1" },
            { name = L["Atal'Byzal"], art = "drowned2" },
    } },
    { key = "alcaz", instance = 2994, name = L["Alcaz Prison"], artist = true, floors = {
            { name = L["Main Unit"], art = "alcaz1" },
            { name = L["Maximum Security Unit"], art = "alcaz2" },
    } },
    { key = "blackmaw", instance = 2974, name = L["Blackmaw Hold"], artist = true, floors = {
            { name = L["Blackmaw Grove"], art = "blackmaw1" },
            { name = L["Festering Grotto"], art = "blackmaw2" },
            { name = L["Depths of the Fallen Grove"], art = "blackmaw3" },
            { name = L["Depths of the Elders"], art = "blackmaw4" },
            { name = L["Depths of the Burrow"], art = "blackmaw5" },
            { name = L["Depths of Forbidden Magic"], art = "blackmaw6" },
    } },
    { key = "shaper", instance = 3001, name = L["Shaper's Terrace"], artist = true, floors = {
            { name = L["Shaper's Terrace"], art = "shaper1" },
            { name = L["Prismatic Scree"], art = "shaper2" },
    } },
    -- The game's own classic maps
    { key = "rfc", instance = 389, name = L["Ragefire Chasm"], floors = {
            { tiles = { 449736, 449740, 449741, 449742, 449743, 449744, 449745, 449746, 449747, 449737, 449738, 449739 } },
    } },
    { key = "dm", instance = 36, name = L["The Deadmines"], floors = {
            { tiles = { 449591, 449595, 449596, 449597, 449598, 449599, 449600, 449601, 449602, 449592, 449593, 449594 } },
            { tiles = { 449603, 449607, 449608, 449609, 449610, 449611, 449612, 449613, 449614, 449604, 449605, 449606 } },
    } },
    { key = "wc", instance = 43, name = L["Wailing Caverns"], floors = {
            { tiles = { 448454, 448458, 448459, 448460, 448461, 448462, 448463, 448464, 448465, 448455, 448456, 448457 } },
    } },
    { key = "sfk", instance = 33, name = L["Shadowfang Keep"], floors = {
            { tiles = { 448226, 448230, 448231, 448232, 448233, 448234, 448235, 448236, 448237, 448227, 448228, 448229 } },
            { tiles = { 448238, 448242, 448243, 448244, 448245, 448246, 448247, 448248, 448249, 448239, 448240, 448241 } },
            { tiles = { 448250, 448254, 448255, 448256, 448257, 448258, 448259, 448260, 448261, 448251, 448252, 448253 } },
            { tiles = { 448262, 448266, 448267, 448268, 448269, 448270, 448271, 448272, 448273, 448263, 448264, 448265 } },
            { tiles = { 448274, 448278, 448279, 448280, 448281, 448282, 448283, 448284, 448285, 448275, 448276, 448277 } },
            { tiles = { 448286, 448290, 448291, 448292, 448293, 448294, 448295, 448296, 448297, 448287, 448288, 448289 } },
            { tiles = { 448298, 448302, 448303, 448304, 448305, 448306, 448307, 448308, 448309, 448299, 448300, 448301 } },
    } },
    { key = "stocks", instance = 34, name = L["The Stockade"], floors = {
            { tiles = { 455959, 455963, 455964, 455965, 455966, 455967, 455968, 455969, 455970, 455960, 455961, 455962 } },
    } },
    { key = "bfd", instance = 48, name = L["Blackfathom Deeps"], floors = {
            { tiles = { 447578, 447582, 447583, 447584, 447585, 447586, 447587, 447588, 447589, 447579, 447580, 447581 } },
            { tiles = { 447590, 447594, 447595, 447596, 447597, 447598, 447599, 447600, 447601, 447591, 447592, 447593 } },
            { tiles = { 447602, 447606, 447607, 447608, 447609, 447610, 447611, 447612, 447613, 447603, 447604, 447605 } },
    } },
    { key = "gnomer", instance = 90, name = L["Gnomeregan"], floors = {
            { tiles = { 449580, 449584, 449585, 449586, 449587, 449588, 449589, 449590, 449627, 449581, 449582, 449583 } },
            { tiles = { 449628, 449632, 449633, 449634, 449635, 449636, 449637, 449638, 449639, 449629, 449630, 449631 } },
            { tiles = { 449640, 449644, 449645, 449646, 449647, 449648, 449649, 449650, 449651, 449641, 449642, 449643 } },
            { tiles = { 449652, 449656, 449657, 449658, 449659, 449660, 449661, 449662, 449663, 449653, 449654, 449655 } },
    } },
    { key = "rfk", instance = 47, name = L["Razorfen Kraul"], floors = {
            { tiles = { 448106, 448110, 448111, 448112, 448113, 448114, 448115, 448116, 448117, 448107, 448108, 448109 } },
    } },
    { key = "sm", instance = 189, name = L["Scarlet Monastery"], floors = {
            { name = L["Graveyard"], wing = L["Graveyard"], tiles = { 449760, 449764, 449765, 449766, 449767, 449768, 449769, 449770, 449771, 449761, 449762, 449763 } },
            { name = L["Library"], wing = L["Library"], tiles = { 449772, 449776, 449777, 449778, 449779, 449780, 449781, 449782, 449783, 449773, 449774, 449775 } },
            { name = L["Armory"], wing = L["Armory"], tiles = { 449784, 449788, 449789, 449790, 449791, 449792, 449793, 449794, 449795, 449785, 449786, 449787 } },
            { name = L["Cathedral"], wing = L["Cathedral"], tiles = { 449796, 449800, 449801, 449802, 449803, 449804, 449805, 449806, 449807, 449797, 449798, 449799 } },
    } },
    { key = "rfd", instance = 129, name = L["Razorfen Downs"], floors = {
            { tiles = { 448094, 448098, 448099, 448100, 448101, 448102, 448103, 448104, 448105, 448095, 448096, 448097 } },
    } },
    { key = "ulda", instance = 70, name = L["Uldaman"], floors = {
            { tiles = { 448430, 448434, 448435, 448436, 448437, 448438, 448439, 448440, 448441, 448431, 448432, 448433 } },
            { tiles = { 448442, 448446, 448447, 448448, 448449, 448450, 448451, 448452, 448453, 448443, 448444, 448445 } },
    } },
    { key = "zf", instance = 209, name = L["Zul'Farrak"], floors = {
            { tiles = { 449820, 449824, 449825, 449826, 449827, 449828, 449829, 449830, 449831, 449821, 449822, 449823 } },
    } },
    { key = "mara", instance = 349, name = L["Maraudon"], floors = {
            { tiles = { 449676, 449680, 449681, 449682, 449683, 449684, 449685, 449686, 449687, 449677, 449678, 449679 } },
            { tiles = { 449688, 449692, 449693, 449694, 449695, 449696, 449697, 449698, 449699, 449689, 449690, 449691 } },
    } },
    { key = "st", instance = 109, name = L["The Temple of Atal'Hakkar"], floors = {
            { tiles = { 452514, 452518, 452519, 452520, 452521, 452522, 452523, 452524, 452525, 452515, 452516, 452517 } },
    } },
    { key = "brd", instance = 230, name = L["Blackrock Depths"], floors = {
            { tiles = { 447638, 447642, 447643, 447644, 447645, 447646, 447647, 447648, 447649, 447639, 447640, 447641 } },
            { tiles = { 447650, 447654, 447655, 447656, 447657, 447658, 447659, 447660, 447661, 447651, 447652, 447653 } },
    } },
    { key = "brs", instance = 229, name = L["Blackrock Spire"], floors = {
            { tiles = { 447662, 447666, 447667, 447668, 447669, 447670, 447671, 447672, 447673, 447663, 447664, 447665 } },
            { tiles = { 447674, 447678, 447679, 447680, 447681, 447682, 447683, 447684, 447685, 447675, 447676, 447677 } },
            { tiles = { 447686, 447690, 447691, 447692, 447693, 447694, 447695, 447696, 447697, 447687, 447688, 447689 } },
            { tiles = { 447698, 447702, 447703, 447704, 447705, 447706, 447707, 447708, 447709, 447699, 447700, 447701 } },
            { tiles = { 447710, 447714, 447715, 447716, 447717, 447718, 447719, 447720, 447721, 447711, 447712, 447713 } },
            { tiles = { 447722, 447726, 447727, 447728, 447729, 447730, 447731, 447732, 447733, 447723, 447724, 447725 } },
            { tiles = { 447734, 447738, 447739, 447740, 447741, 447742, 447743, 447744, 447745, 447735, 447736, 447737 } },
    } },
    { key = "diremaul", instance = 429, name = L["Dire Maul"], floors = {
            { name = L["East"] .. " 1", wing = L["East"], tiles = { 449556, 449560, 449561, 449562, 449563, 449564, 449565, 449566, 449567, 449557, 449558, 449559 } },
            { name = L["East"] .. " 2", wing = L["East"], tiles = { 449568, 449572, 449573, 449574, 449575, 449576, 449577, 449578, 449579, 449569, 449570, 449571 } },
            { name = L["North"], wing = L["North"], tiles = { 449508, 449512, 449513, 449514, 449515, 449516, 449517, 449518, 449519, 449509, 449510, 449511 } },
            { name = L["West"] .. " 1", wing = L["West"], tiles = { 449520, 449524, 449525, 449526, 449527, 449528, 449529, 449530, 449531, 449521, 449522, 449523 } },
            { name = L["West"] .. " 2", wing = L["West"], tiles = { 449532, 449536, 449537, 449538, 449539, 449540, 449541, 449542, 449543, 449533, 449534, 449535 } },
            { name = L["West"] .. " 3", wing = L["West"], tiles = { 449544, 449548, 449549, 449550, 449551, 449552, 449553, 449554, 449555, 449545, 449546, 449547 } },
    } },
    { key = "scholo", instance = 289, name = L["Scholomance"], floors = {
            { tiles = { 5332424, 5332428, 5332429, 5332430, 5332431, 5332432, 5332433, 5332434, 5332435, 5332425, 5332426, 5332427 } },
            { tiles = { 5332436, 5332440, 5332441, 5332442, 5332443, 5332444, 5332445, 5332446, 5332447, 5332437, 5332438, 5332439 } },
            { tiles = { 5332448, 5332452, 5332453, 5332454, 5332455, 5332456, 5332457, 5332458, 5332459, 5332449, 5332450, 5332451 } },
            { tiles = { 5332460, 5332464, 5332465, 5332466, 5332467, 5332468, 5332469, 5332470, 5332471, 5332461, 5332462, 5332463 } },
    } },
    { key = "strat", instance = 329, name = L["Stratholme"], floors = {
            { tiles = { 448322, 448326, 448327, 448328, 448329, 448330, 448331, 448332, 448333, 448323, 448324, 448325 } },
            { tiles = { 448334, 448338, 448339, 448340, 448341, 448342, 448343, 448344, 448345, 448335, 448336, 448337 } },
    } },
    { key = "ony", instance = 249, name = L["Onyxia's Lair"], floors = {
            { tiles = { 448070, 448074, 448075, 448076, 448077, 448078, 448079, 448080, 448081, 448071, 448072, 448073 } },
    } },
}

-- The zone (the game's map number) each dungeon's way in lies in: what the Dungeons list on the world map goes by.
-- Names and continents come from the game itself (C_Map.GetMapInfo), in its language. The new dungeons' zones are
-- as Santiago Reyes's map pages place them; Riverglades is the game's own map 2548. Blackrock Mountain lies between
-- two zones, and is listed under both.
D.ZONES = {
    hot = { 1426 }, rol = { 1420, 1458 }, exc = { 1437 }, kroldok = { 2548 }, dal = { 1416 }, drowned = { 1434 },
    alcaz = { 1445 }, blackmaw = { 1447 }, shaper = { 1449 },
    rfc = { 1454 }, dm = { 1436 }, wc = { 1413 }, sfk = { 1421 }, stocks = { 1453 }, bfd = { 1440 },
    gnomer = { 1426 }, rfk = { 1413 }, sm = { 1420 }, rfd = { 1413 }, ulda = { 1418 }, zf = { 1446 },
    mara = { 1443 }, st = { 1435 }, brd = { 1427, 1428 }, brs = { 1427, 1428 }, diremaul = { 1444 },
    scholo = { 1422 }, strat = { 1423 }, ony = { 1445 },
}

-- The levels each dungeon is for, as the party finder's brackets have them (brought by the user, 2026-12-09): what
-- the Dungeons list shows to begin with. A dungeon of several wings takes its lowest and highest. Onyxia's Lair, a
-- raid, has none.
D.LEVELS = {
    rfc = { 13, 18 }, hot = { 13, 20 }, rol = { 15, 22 }, wc = { 15, 24 }, dm = { 17, 26 }, sfk = { 20, 30 },
    bfd = { 24, 32 }, stocks = { 24, 32 }, exc = { 26, 33 }, dal = { 28, 35 }, gnomer = { 29, 38 }, rfk = { 29, 38 },
    sm = { 30, 46 }, drowned = { 35, 40 }, rfd = { 37, 46 }, kroldok = { 40, 45 }, ulda = { 41, 51 },
    zf = { 44, 54 }, mara = { 46, 55 }, alcaz = { 48, 53 }, st = { 50, 60 }, brd = { 52, 60 },
    blackmaw = { 55, 60 }, diremaul = { 55, 60 }, brs = { 55, 60 }, scholo = { 58, 60 }, strat = { 58, 60 },
    shaper = { 58, 60 },
}

-- Bosses and quests are not listed here: the bosses you defeat are remembered (DungeonMaps.lua), with what the field
-- guide saw them drop; the quests come from the game's quest log and quest lines, and the offers you saw in play
-- (DungeonQuests.lua). The Ruins of Lordaeron lie under the Undercity (1458) as much as in Tirisfal Glades.

D.byKey, D.byInstance, D.byZone = {}, {}, {}
for _, d in ipairs(D.list) do
    D.byKey[d.key] = d
    D.byInstance[d.instance] = d
    d.zones = D.ZONES[d.key] or {}
    d.levels = D.LEVELS[d.key]
    for _, zone in ipairs(d.zones) do
        D.byZone[zone] = D.byZone[zone] or {}
        table.insert(D.byZone[zone], d)
    end
end

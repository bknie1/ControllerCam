-- ControllerCam HUD: what the fish journal has to say.
-- A few lines about each water (by the game's map number) and about some of the fish in it (by item number).
-- A water's lines are shown once you have landed something there, a fish's once you have landed one. They are
-- written for this journal and are for fun, and translated like every other text of the HUD. A fish's lines do
-- not name it: the journal shows its name above them, in the game's own words. A water or a fish without
-- lines simply has none.
-- More is told of a fish as you land better ones (the stars: FishLog.lua). Two stars in a quality open its lines:
-- Size, where the fish lives; Fight, how anglers take it; Condition, how Azeroth cooks it (or what else it is
-- for); Markings, what people say of it. Those lines are the table `more` at the end of this file: in English, as
-- the Field Guide's lore of the peoples is, and shown on an English game only. Their facts were checked page by
-- page against the Warcraft Wiki and retold in our own words (CREDITS.md); what people say of a fish is ours.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

ns.FishLore = {
    waters = {
        -- Kalimdor
        [1411] = L["Durotar's coast is red rock and warm shallows. Trolls of the Echo Isles say the mackerel run thickest when the tide carries the smell of the islands' cooking fires."],
        [1412] = L["The lakes of Mulgore are small, clear and patient. The tauren fish them the way they do everything else: slowly, and with thanks."],
        [1413] = L["Every oasis in the Barrens is a meeting place. Whatever drinks there by day, something swims under it by night."],
        [1438] = L["The pools of Teldrassil lie in the shade of one tree. Night elf anglers swear the fish there have never seen the sun and do not miss it."],
        [1439] = L["Darkshore's water is grey, cold and full of wrecks. Half of what bites off Auberdine has made a home in somebody's lost cargo."],
        [1440] = L["The rivers of Ashenvale run under leaves older than most kingdoms. The fish are quick, and the sentinels are quicker to ask what you are doing there."],
        [1441] = L["Down among the Thousand Needles the water is scarce and jealously kept. A fish from here has earned its place."],
        [1442] = L["Stonetalon's lakes sit high and cold between the peaks. The goblins would have drained them by now if the fishing were not so good."],
        [1443] = L["The coast of Desolace is bones and grey surf. Something down there has a taste for both."],
        [1444] = L["Feralas is green all the way down to the waterline. Its rivers are deep, warm and very much alive."],
        [1445] = L["Nobody is sure where Dustwallow's land stops and its water begins. Fish from the shore, and count your toes afterwards."],
        [1446] = L["Steamwheedle Port has the only water worth the name in Tanaris. The goblins will sell you the right to fish it, twice if you let them."],
        [1447] = L["Under Azshara's bright bay lies a drowned city. Old anglers say the big ones live in what used to be its gardens."],
        [1448] = L["The pools of Felwood glow, and not in a good way. What still swims in them is stubborn beyond reason."],
        [1449] = L["The hot springs and tar-rimmed lakes of Un'Goro have kept things the rest of the world forgot. Some of them bite."],
        [1450] = L["Lake Elune'ara in Moonglade is as calm as a held breath. The druids ask only that you take no more than you will eat."],
        [1451] = L["Silithus is sand, wind and the sound of wings. If you have found water to fish here, tell no one."],
        [1452] = L["The lakes of Winterspring freeze at the edges and steam in the middle. The fish there are fat for the cold and worth the walk."],
        [1454] = L["The pools of Orgrimmar are fished by peons with nothing better to do and by old grunts who say the same. Both tell you the big one got away."],
        [1456] = L["A fish from the ponds of Thunder Bluff has lived its whole life a long way above the plains. It seems calm about it."],
        [1457] = L["Darnassus keeps its waters as carefully as its temples. The fish have grown used to being admired."],
        -- Eastern Kingdoms
        [1416] = L["The lakes of the Alterac Mountains are snowmelt, and the ogres and the Syndicate fish them when no one is looking."],
        [1417] = L["Arathi's shores have seen more armies than anglers. The fish have long since stopped caring whose banner flies above the water."],
        [1418] = L["The Badlands are dust from one end to the other. A bite here is a small miracle; treat it as one."],
        [1419] = L["The coast of the Blasted Lands is red, scoured and quiet. Whatever lives in that surf has learned to live with a great deal."],
        [1420] = L["The lakes of Tirisfal lie still under a sickly sky. The Forsaken fish them out of habit; the dead do not eat much, but they remember liking it."],
        [1421] = L["Silverpine's long coast is all mist and pine shadow. The fishing is good, which is the one cheerful thing anyone says about the place."],
        [1422] = L["The rivers of the Western Plaguelands still run, though not clean. What you pull from them, look at twice."],
        [1423] = L["Few people fish the Eastern Plaguelands, and fewer say so. The water keeps what the plague left of it."],
        [1424] = L["Hillsbrad's river and its long southern shore have fed both sides of every quarrel fought over them."],
        [1425] = L["The Hinterlands keep their lakes high among the trees, where the Wildhammer dwarves fish from gryphon-back when they think no one can see."],
        [1426] = L["The lakes of Dun Morogh are ringed with ice most of the year. A dwarf will cut a hole, sit down with a pint and call it a good day whatever bites."],
        [1427] = L["The Searing Gorge has lava where other lands have rivers. Bring something to drink instead."],
        [1428] = L["The Burning Steppes are ash and embers. If the water here gives you anything at all, it will be hot."],
        [1429] = L["Every child in Elwynn learns to fish at Crystal Lake or Stone Cairn. The smallfish there have been outwitting them for generations."],
        [1430] = L["Deadwind Pass has little water and less welcome. What is in the pools below Karazhan is best left there."],
        [1431] = L["The river along Duskwood's edge is black at any hour. The fish do not seem to mind the dark; the anglers do."],
        [1432] = L["The Loch is the pride of Loch Modan, held back by the great Stonewrought Dam. Dwarves measure a fishing story against it, and the Loch usually wins."],
        [1433] = L["Lake Everstill in Redridge is as pretty as a painting and fished from every dock in Lakeshire. The townsfolk know each good spot and will not tell you one."],
        [1434] = L["From its jungle rivers to the wild southern cape, Stranglethorn has the richest water on the continent. Booty Bay's anglers hold a tournament over it, and nearly all of them cheat."],
        [1435] = L["The Swamp of Sorrows is green water under green trees. The fish taste of mud, and the locals like them that way."],
        [1436] = L["Westfall's fields failed, but its coast did not. The folk who stayed live off the long grey shore."],
        [1437] = L["The Wetlands are well named. Menethil Harbor's docks are the driest place to fish them, and the crocolisks know it."],
        [1453] = L["The canals of Stormwind are fished by children, pensioners and at least one member of the nobility in disguise. Nobody asks what else is in the canals."],
        [1455] = L["The Forlorn Cavern holds Ironforge's one quiet pool. Old dwarves fish it for hours and never say a word."],
        [1458] = L["The canals of the Undercity run a green that has nothing to do with algae. The Forsaken who fish them are not doing it for supper."],
    },
    fish = {
        [6291]  = L["The first fish most anglers ever land, and bright enough that they remember it."],
        [6303]  = L["Slick, quick and common along every warm coast. It is better grilled than its name suggests."],
        [6289]  = L["All mouth, and happiest in water you would not drink."],
        [6317]  = L["Small, toothy and fearless. A shoal of them is said to have chased a bear out of the Loch."],
        [6361]  = L["A flash of colour under the surf. Sailors count one on the line as luck for the voyage."],
        [6308]  = L["A patient bottom-feeder with whiskers like a dwarven elder."],
        [6358]  = L["No one eats it twice. Alchemists buy every one they can get."],
        [6359]  = L["Its fins glow like banked coals, and the oil pressed from it burns nearly as well."],
        [6362]  = L["Armoured like a small shield. The meat inside is worth the trouble."],
        [6522]  = L["Something in the water near the Wailing Caverns changed it. Eating one may change you as well, for a while."],
        [21071] = L["River folk say a meal of it clears the mind. It is the swimming upstream that makes it wise."],
        [21153] = L["Older, larger and wiser than its cousin, which did not keep it off your hook."],
        [4603]  = L["A hard fighter from warm southern seas, and a favourite on every tavern board from Booty Bay to Gadgetzan."],
        [8365]  = L["Its brow shines like true mithril. More than one miner has tried to smelt one."],
        [13422] = L["Its scales boil down into an oil that makes the skin as hard as rock. It prefers the night."],
        [13754] = L["Polished like a parade breastplate, and nearly as heavy."],
        [13755] = L["It comes inshore only in the cold months, and the cooks who know it wait all year."],
        [13756] = L["It runs when the days are long. Coastal folk mark the season by it."],
        [13757] = L["Hold it by the middle, and only once."],
        [13758] = L["A river fish from wild country, as red at the gills as a troll's warpaint."],
        [13759] = L["It feeds after dark. A soup of it steadies a spellcaster's nerves."],
        [13760] = L["It feeds by day, the nightfin's opposite in nearly everything, and shares its water all the same."],
        [13888] = L["Not strictly a fish. It disagrees with being caught and will make that known."],
        [13889] = L["Pale as river ice, from the cold clear lakes of the north."],
        [13893] = L["You will want both hands, and perhaps a friend."],
    },
}

local F = ns.FishLore

-- The quality that opens each of a fish's further lines, in the order they are told
F.ORDER = { "size", "fight", "cond", "marks" }
F.KEYS = { size = "where", fight = "caught", cond = "cooked", marks = "said" }
-- Fish that are not for the pot: three rendered for their oil, and the lightning eel, which no cook has a recipe for
F.USED = { [6358] = true, [6359] = true, [13422] = true, [13757] = true }

local function English()
    local loc = GetLocale and GetLocale() or "enUS"
    return type(loc) == "string" and loc:sub(1, 2) == "en"
end

-- A fish's further lines (nil where it has none, or the game is not in English)
function F.More(id)
    if not English() then return nil end
    return F.more[id]
end

-- The line a quality opens for a fish
function F.Line(id, quality)
    local more = F.More(id)
    return more and more[F.KEYS[quality]] or nil
end

-- What a quality tells of a fish: over its line in the journal, and said in chat when it is learned
function F.Head(id, quality)
    if quality == "size" then return L["Where it lives"] end
    if quality == "fight" then return L["How it is caught"] end
    if quality == "cond" then return F.USED[id] and L["What it is for"] or L["How it is cooked"] end
    return L["What people say"]
end
function F.About(quality, id)
    if quality == "size" then return L["where it lives"] end
    if quality == "fight" then return L["how it is caught"] end
    if quality == "cond" then return F.USED[id] and L["what it is for"] or L["how it is cooked"] end
    return L["what people say of it"]
end

-- How a line still closed is opened, and why that opens it
function F.Hint(id, quality)
    if quality == "size" then
        return L["Land one of two-star Size to learn where it lives. A full-grown fish shows what water it keeps to."]
    elseif quality == "fight" then
        return L["Land one with a two-star Fight to learn how it is caught. You learn a fish's ways by staying beside it."]
    elseif quality == "cond" then
        if F.USED[id] then
            return L["Land one in two-star Condition to learn what it is for. Buyers talk over a fish that comes in clean."]
        end
        return L["Land one in two-star Condition to learn how it is cooked. Cooks talk over a fish that comes in clean."]
    end
    return L["Land one with two-star Markings to learn what people say of it. A handsome fish gets people talking."]
end

-- All that is told of a fish so far, for the journal (and the Field Guide's Fish page): its first lines, then
-- each further line you have opened under its heading, then how the closed ones are opened. e: the journal's
-- record of it (nil: not landed yet). head and quiet: the colours of the headings and of the hints. Also how many
-- of its further lines are open, and how many it has.
function F.Story(id, e, head, quiet)
    head, quiet = head or "|cffffd24d", quiet or "|cff9aa3b5"
    local out, closed = {}, {}
    if F.fish[id] then out[#out + 1] = F.fish[id] end
    local more = F.More(id)
    local open, all = 0, 0
    if more then
        local stars = e and e.q or {}
        local learn = ns.FishLog and ns.FishLog.LEARN or 2
        for _, quality in ipairs(F.ORDER) do
            local line = more[F.KEYS[quality]]
            if line then
                all = all + 1
                if (stars[quality] or 0) >= learn then
                    open = open + 1
                    out[#out + 1] = head .. F.Head(id, quality) .. "|r  " .. line
                else
                    closed[#closed + 1] = quiet .. F.Hint(id, quality) .. "|r"
                end
            end
        end
    end
    for _, line in ipairs(closed) do out[#out + 1] = line end
    return #out > 0 and table.concat(out, "\n") or nil, open, all
end

-- The further lines, by the fish's item number (English; see the top of this file)
F.more = {
    [6291] = {  -- Raw Brilliant Smallfish
        where = "It lives in still fresh water close to home, in Elwynn's lakes, the tarns of Dun Morogh, Mulgore's ponds and the canals and pools of the great cities.",
        caught = "It bites at any hour with no lure on the hook. Lee Brown, who teaches fishing on the dock at Crystal Lake, starts his pupils on it.",
        cooked = "Cooks fry it whole in a pan, and the recipe is the first one most of them buy from a village trade seller. It fills the belly and does nothing more.",
        said = "Fishwives on the Stormwind canals tell children to throw back the first one they catch, so that the canal will owe them a bigger fish later.",
    },
    [6303] = {  -- Raw Slitherskin Mackerel
        where = "It keeps to shallow salt water off the home coasts, along the red shore of Durotar, the strand below Auberdine and the long beach of Westfall.",
        caught = "Any angler can take it from the first day with a bare hook, casting from the beach into the surf. It runs in shoals close in to the sand.",
        cooked = "Cooks split it and grill it over driftwood. It is plain shore food that mends a tired traveller, and fishing-tackle sellers on the coasts sell the recipe.",
        said = "The trolls of Sen'jin Village dry it on racks in the sun, and peons carry it up the road to Razor Hill by the basket for the grunts' rations.",
    },
    [6289] = {  -- Raw Longjaw Mud Snapper
        where = "It lies in the mud at the bottom of ponds and slow rivers from Elwynn and Loch Modan to Mulgore, the oases of the Barrens and Lake Everstill in Redridge.",
        caught = "Anglers let the hook sink to the bottom and wait, because it feeds in the murk and seldom rises. It bites at any hour and comes up coated in silt.",
        cooked = "Cooks bake it in its skin to draw out the taste of mud. The dish is plain and filling, heartier than the fish of the first ponds, and nothing more.",
        said = "Lakeshire children dare each other to put a finger in its jaw. The masons mending the town bridge say it has never once been the first to let go.",
    },
    [6317] = {  -- Raw Loch Frenzy
        where = "It lives only in the Loch, the great lake of Loch Modan behind the Stonewrought Dam, and anglers have found it in no other water.",
        caught = "Anglers take it from the banks of the Loch at any hour. The grown ones hunt the same water in shoals and bite swimmers, and dwarves kill those for the meat.",
        cooked = "Dwarven cooks fry it with mild spices into Loch Frenzy Delight. Only Alliance cooks have the recipe, which is sold on the shore of the Loch itself.",
        said = "Thelsamar anglers eat a plate of it before a day on the water. They hold that the Loch gives more to those who have its own fish in their belly.",
    },
    [6361] = {  -- Raw Rainbow Fin Albacore
        where = "It runs in coastal salt water on both continents, off Darkshore, Westfall, Silverpine and the Wetlands, and off the Barrens shore at Ratchet.",
        caught = "It fights hard and leaps clear of the water when hooked, and its sides shimmer in the sun as it turns. Anglers take it from the surf by day or night.",
        cooked = "Cooks sear it fast over a hot fire, since the meat dries out. The dish is plain coast food that fills the belly, and harbour traders sell the recipe.",
        said = "Menethil Harbor dockhands nail a tail fin over the door of the Deepwater Tavern each spring, and the old fin goes back into the sea.",
    },
    [6308] = {  -- Raw Bristle Whisker Catfish
        where = "It lies on the bottom of inland water in the middle country, in the rivers of Ashenvale and Hillsbrad, Lake Everstill and the marsh pools of the Wetlands.",
        caught = "It takes the bait slowly and anglers give it time. Hunters in the same country sometimes cut one whole from the belly of a beast that swallowed it.",
        cooked = "Cooks skin it, since the hide is tough, and fry or stew the white meat. The dish is filling road food with no other virtue, sold in most river towns.",
        said = "Lakeshire innkeepers say the oldest one in Lake Everstill lives under the bridge and has stolen bait from three generations of one family.",
    },
    [6358] = {  -- Oily Blackmouth
        where = "It swims in salt water off most coasts, thickest around the docks of Ratchet, Menethil Harbor, Southshore and Booty Bay and along Darkshore and Westfall.",
        caught = "It gathers in schools that stir the surface, and a line cast into one rarely comes back empty. Away from the schools it bites singly from any dock.",
        cooked = "Alchemists press two of them into Blackmouth Oil, the base of potions for breathing underwater, swimming fast and slipping free of anything that binds.",
        said = "Gnome tinkers in Ironforge oil their gears with what is pressed from it and keep the can well away from the forge, because the oil catches fire easily.",
    },
    [6359] = {  -- Firefin Snapper
        where = "It lives in warmer salt water off Stranglethorn, Tanaris, Desolace, Dustwallow Marsh and the Arathi coast, and in the mountain lakes of Stonetalon.",
        caught = "Anglers take it singly from open water or by the basket from schools close inshore, some of them gathered around slicks of oil on the surface.",
        cooked = "Alchemists render two of them into Fire Oil for elixirs of firepower and potions against flame. Tailors use the oil on crimson silk and enchanters on cloaks.",
        said = "Booty Bay deckhands tell each new hand that a fresh one will dry the wet plank it is laid on, and send him to fetch one from the dock bare-handed.",
    },
    [6362] = {  -- Raw Rockscale Cod
        where = "It lives in deeper salt water off the wilder coasts, chiefly the long shores of Stranglethorn and the western coast of Feralas.",
        caught = "Anglers take it from open sea once they can fish the wilder coasts. Murlocs and sea turtles on those shores eat it, and hunters find it whole in both.",
        cooked = "Kelsey Yance, the cook at the Old Port Authority in Booty Bay, sells the recipe. Baked, it is a heavy meal that restores a traveller after a long fight.",
        said = "Sailors on the Maiden's Fancy keep a barrel of it salted for the crossing from Booty Bay to Ratchet, and eat little else by the third day out.",
    },
    [6522] = {  -- Deviate Fish
        where = "It lives only in the Barrens, in the Forgotten Pools, Lushwater Oasis and the Stagnant Oasis, and in the water inside and before the Wailing Caverns.",
        caught = "It schools in the three oases, and a line cast into a school brings up little else. Anglers there watch for the Kolkar centaur camped at the water.",
        cooked = "Cooks make it into Savory Deviate Delight, which turns the eater into a pirate or a ninja for an hour. Alchemists brew it into the Elixir of Giant Growth.",
        said = "Crossroads grunts say a raw one may put a warrior to sleep, shrink him or set him dancing, and that no one can tell which by looking at the fish.",
    },
    [21071] = {  -- Raw Sagefish
        where = "Its waters are fresh and inland, the Loch, the lakes of Stonetalon and Silverpine, and the rivers of Ashenvale and Hillsbrad.",
        caught = "Anglers look for its schools on lakes and slow rivers and cast into them, since it is seldom taken from open water. A school gives a few fish and scatters.",
        cooked = "Eaten raw it already restores a little mana. Smoked Sagefish restores more and keeps mana returning for a while, and young mages and priests live on it.",
        said = "Southshore mothers feed it to children who are slow at their letters. The fishermen who sell it say it has never yet improved a child of their own.",
    },
    [21153] = {  -- Raw Greater Sagefish
        where = "It lives in fresh water in wilder country, along the southern shore of Lordamere Lake below Alterac and in the jungle rivers of Stranglethorn.",
        caught = "It schools as its smaller cousin does, and anglers cast into the stir on the water. On Lordamere they fish it within sight of the dome over Dalaran.",
        cooked = "Sagefish Delight restores mana at once and keeps it returning afterwards, and priests carry it into long fights. The cook at Booty Bay sells the recipe.",
        said = "Hillsbrad anglers say the ones in Lordamere Lake grew so large on whatever the wizards of Dalaran poured into the water over the years.",
    },
    [4603] = {  -- Raw Spotted Yellowtail
        where = "It swims in warm salt water, most thickly off the coast of Tanaris at Steamwheedle Port, and also off Feralas and the southern cape of Stranglethorn.",
        caught = "Anglers take it from open sea, and it is the usual catch off the Steamwheedle shore. The Southsea pirates down that coast carry it as rations.",
        cooked = "Gikkix, the goblin fisherman at Steamwheedle Port, sells the recipe. Grilled, it is a large plain meal that restores a hard-used body and adds nothing else.",
        said = "Gadgetzan innkeepers buy it by the cartload from Steamwheedle Port. Caravan guards say it reaches the town drier than the sand it crossed.",
    },
    [8365] = {  -- Raw Mithril Head Trout
        where = "It lives in fresh inland water in the middle country, in the jungle rivers of Stranglethorn, the pools of Desolace and the lakes of Arathi and Alterac.",
        caught = "Anglers take it from rivers and lakes in the same lands where the rockscale cod is taken from the sea. It bites at any hour, and its bright head shows first.",
        cooked = "Cooks pan-fry it whole, and the dish is a solid meal for rough country with no other effect. The recipe is sold at the Old Port Authority in Booty Bay.",
        said = "Dwarven prospectors in the Arathi Highlands tap one on the head with a hammer before they will eat it, to hear whether it rings.",
    },
    [13422] = {  -- Stonescale Eel
        where = "It lives in deep salt water, above all off Azshara around the Bay of Storms, and along the coasts of Tanaris, the Blasted Lands and the Swamp of Sorrows.",
        caught = "It bites best between midnight and dawn. Off Azshara the schools that hold firefin and blackmouth by day fill with it after dark.",
        cooked = "Alchemists squeeze it into Stonescale Oil, which goes into the Greater Stoneshield Potion, the Elixir of Superior Defense and the Flask of the Titans.",
        said = "Night anglers off Azshara claim a live one laid on an anvil will take a hammer blow and swim away, and that a Ratchet smith once lost a wager on it.",
    },
    [13754] = {  -- Raw Glossy Mightfish
        where = "It swims in open salt water off the far coasts, off Feralas, Tanaris, Azshara, the Hinterlands shore and the southern cape of Stranglethorn.",
        caught = "It is a heavy sea fish for practised anglers, taken from open water well off the beach. It dives when hooked, and anglers haul it up hand over hand.",
        cooked = "The cooked fish toughens whoever eats it for a while, and warriors eat it before a hard fight. Cooks buy the recipe from Kelsey Yance in Booty Bay.",
        said = "Trolls of Revantusk Village on the Hinterlands shore say a warrior can see his face in a fresh one, and that an ugly warrior should eat it quickly.",
    },
    [13755] = {  -- Winter Squid
        where = "It keeps to cold deep sea and comes inshore from autumn to spring, off Tanaris, the Blasted Lands and the Swamp of Sorrows. In summer anglers find none.",
        caught = "It takes the summer bass's place on the line when the cold comes, in the same water and on the same casts. Anglers find it bites best in the afternoon.",
        cooked = "Grilled Squid, made with soothing spices, makes the eater more agile for a while. Hunters and rogues prize it, and Gikkix sells the recipe at Steamwheedle Port.",
        said = "Steamwheedle Port goblins lay wagers each autumn on the day the first one will be landed, and the angler who lands it drinks free that night.",
    },
    [13756] = {  -- Raw Summer Bass
        where = "It runs along the same far coasts as the winter squid, off Tanaris, the Blasted Lands and the Swamp of Sorrows, from spring until the autumn cold.",
        caught = "It spawns in spring and is full grown by summer, and anglers take it from the sea only in the warm half of the year. In winter the same casts bring up squid.",
        cooked = "Cured with hot spices it becomes Hot Smoked Bass, which lifts the eater's spirit for a while. Healers favour it, and the recipe is sold in Booty Bay.",
        said = "Booty Bay cooks hold that one smoked after midsummer keeps until the squid come in, and they fill their smokehouses in the last warm weeks.",
    },
    [13757] = {  -- Lightning Eel
        where = "It lives in fresh inland water in hard country, in the Frostfire Hot Springs of Winterspring, Bloodvenom Falls in Felwood and the river between the Plaguelands.",
        caught = "Anglers take it from Lake Elune'ara in Moonglade, the Verdantis River in Feralas and the pools below Karazhan. All of its waters want a practised hand.",
        cooked = "No cook has a recipe for it. The Argent Dawn takes it in bundles against a craftsman's writ at Light's Hope Chapel and pays in its own tokens.",
        said = "Druids at Nighthaven ask anglers on Lake Elune'ara to carry it home in a clay pot. They tell of a visiting dwarf who dropped one in his iron kettle.",
    },
    [13758] = {  -- Raw Redgill
        where = "Its waters are the rivers and pools of far wild country, in Un'Goro Crater, Felwood, Moonglade, the Western Plaguelands and inland Azshara.",
        caught = "It still swims in the tainted pools of Felwood and the fouled rivers of the Plaguelands, and practised anglers take it there by day or by night.",
        cooked = "Filet of Redgill is one of the heartier plain fish dishes and restores a great deal after a fight. Kelsey Yance sells the recipe in Booty Bay.",
        said = "Explorers at Marshal's Refuge in Un'Goro say the gills turn pale within the hour, and they judge how fresh a cook's fish is by the colour.",
    },
    [13759] = {  -- Raw Nightfin Snapper
        where = "Anglers find it in the inland water of far country, in Winterspring, Felwood, Feralas, the Hinterlands, Moonglade, Deadwind Pass and both Plaguelands.",
        caught = "It bites only between dusk and dawn, and best after midnight. By day anglers take it only inside the sunken Temple of Atal'Hakkar, where no sun reaches.",
        cooked = "Nightfin Soup, made with spring water, returns mana steadily for some minutes after the meal. Cooks buy the recipe from Gikkix at Steamwheedle Port.",
        said = "Night elves call it Elune's catch, and a Moonglade angler puts back the first one of each night as her share.",
    },
    [13760] = {  -- Raw Sunscale Salmon
        where = "It lives in clear inland water, best of all the Verdantis River in Feralas and Lake Elune'ara in Moonglade, and also in Winterspring and the Plaguelands.",
        caught = "It bites from dawn to dusk and stops when the light goes. Anglers also take it from the water around the sunken temple in the Swamp of Sorrows.",
        cooked = "Poached Sunscale Salmon goes on mending the eater's wounds for some minutes after the meal. The goblin Gikkix sells the recipe at Steamwheedle Port.",
        said = "Tauren at Camp Mojache lay the first one of the year on the bank of the Verdantis for the Earth Mother, and say she sends a bear to collect it.",
    },
    [13888] = {  -- Darkclaw Lobster
        where = "It lives on the sea bed in two places, the Bay of Storms in Azshara and the coast of the Blasted Lands, and anglers have found it nowhere else.",
        caught = "It comes up from deep salt water clinging to the hook, and only seasoned anglers work its grounds. There it is common, more than one cast in three.",
        cooked = "Boiled with spring water it becomes Lobster Stew, a hearty plain meal. Vivianna sells the recipe at Feathermoon Stronghold, and Sheendra Tallgrass to the Horde.",
        said = "Soldiers off watch at Nethergarde Keep walk down to the red shore to catch it. Their cook calls it the one good thing the Blasted Lands has given the garrison.",
    },
    [13889] = {  -- Raw Whitescale Salmon
        where = "Anglers find it in far inland water, in the lakes of Winterspring, the rivers of Feralas and the Eastern Plaguelands, and the pools of Deadwind Pass.",
        caught = "It bites by day and by night alike, which sets it apart from the nightfin and the sunscale that share its lakes. Only seasoned anglers reach its water.",
        cooked = "Cooks bake it with soothing spices into Baked Salmon, a plain meal as hearty as any. Vivianna sells the recipe at Feathermoon Stronghold in Feralas.",
        said = "Stormpike dwarves and Frostwolf orcs both fished it from the lakes of Alterac Valley, and each clan says the other poached its water.",
    },
    [13893] = {  -- Large Raw Mightfish
        where = "Its only waters are the open sea off two shores, the Swamp of Sorrows and the Blasted Lands, in the far south-east of the Eastern Kingdoms.",
        caught = "It is the hardest of the common sea fish to land, and most slip the hook even for good anglers. Masters cast for it from the beaches east of Stonard.",
        cooked = "Mightfish Steak, cooked with hot and soothing spices, toughens the eater for a while against hard blows. Kelsey Yance in Booty Bay sells the recipe.",
        said = "Grunts at Stonard cut a notch in the watchtower rail for each one landed off the Misty Reed Strand. No angler has yet filled the rail in one season.",
    },
}

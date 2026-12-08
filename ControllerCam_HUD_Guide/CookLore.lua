-- ControllerCam HUD: the Field Guide's lines about what is cooked in Azeroth.
-- A line or two for each Cooking recipe the HUD knows (RecipeData.lua): how the dish is made, who eats it and why.
-- They show where you meet a dish: under the tooltip of the dish and of its recipe (on the HUD's own panel there,
-- Tooltip.lua: nothing is added to the game's tooltip, and nothing to its profession window), and on the dish's
-- page in the Field Guide. The fish journal tells the same of a fish once you have landed a clean one
-- (FishLore.lua).
-- In English, as the Field Guide's lore of the peoples is, and shown on an English game only. The facts come
-- from single page reads of the Warcraft Wiki and from the HUD's own recipe table, retold in our own words
-- (CREDITS.md); the small liberties are what a cook or an innkeeper might tell you, and are ours. The lines
-- say what a dish does only in general ("for a while"): Forever has rebalanced its food, dish by dish.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)

local K = {}
ns.CookLore = K

K.TONE = "|cffe6d9b8"         -- the lines' colour under a tooltip: a warm cream, apart from the advice above them

local function English()
    local loc = GetLocale and GetLocale() or "enUS"
    return type(loc) == "string" and loc:sub(1, 2) == "en"
end

-- The dish an item is, or is the recipe for (a recipe's item: Recipe: Westfall Stew)
local books
local function Dish(id)
    if K.lore[id] then return id end
    if not books then
        books = {}
        for _, rec in ipairs(ns.RecipeData and ns.RecipeData.cooking or {}) do
            if rec.book and rec.p then books[rec.book] = rec.p end
        end
    end
    return books[id]
end

-- The lines for an item (a dish or its recipe), and the dish they are about; nil for anything else
function K.For(id)
    if type(id) ~= "number" or not English() then return nil end
    local dish = Dish(id)
    if not dish then return nil end
    return K.lore[dish], dish
end

-- For the panel under an item's tooltip (Inventory.lua): a line of its own, which wraps there
function K.TipLines(id)
    if not (ns.Guide and ns.Guide.active) then return {} end
    local text = K.For(id)
    if not text then return {} end
    return { { K.TONE .. text .. "|r" } }
end

function K.Describe()
    local n = 0
    for _ in pairs(K.lore) do n = n + 1 end
    return ("lines for %d dishes%s"):format(n, English() and "" or " (English game only)")
end

-- By the dish's item number
K.lore = {
    [2679] = "Cooking teachers start every beginner on this cut, stringy wolf meat held over a campfire until the outside blackens. Hunters in Elwynn and Dun Morogh eat it the evening they skin the wolf.",   -- Charred Wolf Meat
    [2681] = "New cooks spit a chunk of boar meat over the fire with nothing added. Teachers in Stormwind and Orgrimmar show it on the first day, since boars are the commonest game in Elwynn and Durotar.",   -- Roasted Boar Meat
    [6888] = "Cooks bake a small egg in its shell with a pinch of mild spices. On Teldrassil the eggs come from strigid owls, and a baked one keeps a walker hardy and steady for a while.",   -- Herb Baked Egg
    [6290] = "Anglers catch brilliant smallfish in the ponds of Elwynn, Dun Morogh and Mulgore and roast them whole on a twig. Tharynn Bouden sells the recipe in Goldshire, a short walk from Crystal Lake.",   -- Brilliant Smallfish
    [787] = "Shore anglers pull slitherskin mackerel from the surf off Durotar, Darkshore and Westfall and grill it over driftwood. Zansoa keeps the recipe for the trolls and orcs of the Durotar coast.",   -- Slitherskin Mackerel
    [17197] = "Bakers mix a small egg with holiday spices, which traders sell only during the Feast of Winter Veil. Families bring the cookies with a glass of ice cold milk to Greatfather Winter, who is fond of them.",   -- Gingerbread Cookie
    [12224] = "The Forsaken of Tirisfal fry a meaty bat wing in mild spices until the skin crackles. Abigail Shiel sells the recipe in Brill, where duskbats are the easiest fresh meat to come by.",   -- Crispy Bat Wing
    [2680] = "Camp cooks rub stringy wolf meat with mild spices before roasting to cover the gamy taste of an old wolf. Cooking teachers show it soon after the plain charred cut.",   -- Spiced Wolf Meat
    [5472] = "Zarrin, the cook at Dolanaar, skewers the small legs of Teldrassil's forest spiders and roasts them. He teaches the dish along with the kaldorei rule of taking from the forest only what is needed.",   -- Kaldorei Spider Kabob
    [5473] = "Orc cooks in Durotar roast a scorpid's stinger over the fire until it is crisp through. Grimtak, the butcher at Razor Hill, has the recipe and tells buyers the heat cooks the venom out.",   -- Scorpid Surprise
    [2888] = "Ragnar Thunderbrew of Kharanos bastes crag boar ribs with Rhapsody Malt from the Thunderbrew Distillery. It is his family's recipe, and he hints that the malt is the part that matters.",   -- Beer Basted Boar Ribs
    [17198] = "Hosts whisk a small egg into ice cold milk with holiday spirits and holiday spices. Traders sell the spirits and spices only at the Feast of Winter Veil, so the drink is poured for a few weeks a year.",   -- Egg Nog
    [5474] = "Tauren hunters of Mulgore roast kodo meat with mild spices over a slow fire. Wunna Darkmane sells the recipe at Bloodhoof Village to hunters coming in from the plains.",   -- Roasted Kodo Meat
    [6890] = "Dwarves of Loch Modan hang bear meat in smoke until it will keep for a week on the road. Drac Roughcut sells the recipe in Thelsamar, and Andrew Hilbert sells it to the Forsaken at the Sepulcher.",   -- Smoked Bear Meat
    [5525] = "Beachcombers on the Westfall and Darkshore coasts take clams from murloc camps and boil the meat in spring water. Any cooking teacher knows the dish, and it takes no spice at all.",   -- Boiled Clams
    [2684] = "Westfall farmers shoot the coyotes that worry their stock and fry the meat as steak. Cooking teachers show the cut plain, without spice, and farmhands around Sentinel Hill eat it when the pork runs out.",   -- Coyote Steak
    [5476] = "Fishers on the Darkshore coast cut the soft flesh from reef frenzies and fry it in mild spices. Laird, the fish seller at Auberdine, keeps the recipe for sale beside his catch.",   -- Fillet of Frenzy
    [724] = "Salma Saldean bakes goretusk livers with mild spices under a crust at Saldean's Farm in Westfall. She asks travellers to bring the livers, since goretusks roam the fields the farmers left.",   -- Goretusk Liver Pie
    [6316] = "Anglers take the frenzy from the Loch itself and pan-fry it with mild spices. Khara Deepwater, who sells fishing supplies on the shore of Loch Modan, keeps the recipe.",   -- Loch Frenzy Delight
    [4592] = "Anglers hook longjaw mud snapper in still inland water such as Lake Everstill and the Barrens oases and bake it in its skin. Fishing stalls from Goldshire to Thunder Bluff sell the recipe.",   -- Longjaw Mud Snapper
    [5095] = "Sea anglers catch rainbow fin albacore off Westfall, Darkshore and the Barrens coast and sear it quickly on both sides. Kilxx, the fisherman at Ratchet, trades the recipe to Horde and Alliance alike.",   -- Rainbow Fin Albacore
    [5477] = "Alanndarian Nightsong of Auberdine stews strider meat with a shiny red apple and calls the recipe his secret. He shares it with anyone who proves they can bring down Darkshore's striders.",   -- Strider Stew
    [3220] = "Vidra Hearthstove of Thelsamar packs bear meat and spider ichor into boar gut to make the town's sausages. She cooks them for the diggers who come back hungry from the Loch Modan excavation.",   -- Blood Sausage
    [7676] = "Rogues steep swiftthistle in spring water and drink the tea to get their energy back in the middle of a job. Smudge Thunderwood sells the recipe at Ravenholdt Manor, and he sells it to rogues only.",   -- Thistle Tea
    [733] = "Salma Saldean makes it at Saldean's Farm from stringy vulture meat, a goretusk snout, murloc eyes and okra. Travellers bring her the makings, and she keeps a bowl ready for anyone who needs one.",   -- Westfall Stew
    [2683] = "Cooks pick the meat from a shore crawler, bind it with mild spices and fry it as a flat cake. Most kitchens get their crawler meat from the Westfall and Durotar beaches, and any teacher knows the dish.",   -- Crab Cake
    [3662] = "Marek Ironheart of the Farstrider Lodge teaches hunters to fry steaks from the crocolisks on the Loch's islands with mild spices. He says the skins sell far better than the meat does.",   -- Crocolisk Steak
    [2687] = "Dwarves in Loch Modan rub a rack of boar ribs with mild spices and roast it dry, with no basting. They take the ribs from the mountain boars in the hills around Thelsamar.",   -- Dry Pork Ribs
    [21072] = "Casters eat smoked sagefish because it brings their mana back faster for a while. Anglers net the fish from schools in the rivers of Hillsbrad and Ashenvale and smoke it with mild spices.",   -- Smoked Sagefish
    [2682] = "Cooks boil a crawler's claw in its shell with mild spices and crack it open at the table. Kendor Kabonka sells the recipe upstairs at the Pig and Whistle in Stormwind's Old Town.",   -- Cooked Crab Claw
    [6657] = "Cooks fry deviate fish from the Barrens oases and the Wailing Caverns in mild spices. Whoever eats it turns into a pirate or a ninja for a while, and nobody gets to choose which.",   -- Savory Deviate Delight
    [5526] = "Coast cooks simmer clam meat in ice cold milk with mild spices until it thickens. Kriggon Talsone has the recipe on the Westfall shore, and Heldan Galesong has it in Darkshore.",   -- Clam Chowder
    [5478] = "Grub cooks east of the Crossroads and stews the dig rats that orcs bring him from the dwarven dig at Bael Modan. He would rather let the rats rot for a few weeks first, for the flavour.",   -- Dig Rat Stew
    [3663] = "Redridge cooks boil two murloc fins with hot spices into a thin, peppery soup. The fins come from the murloc camps on Lake Everstill, and Kendor Kabonka sells the recipe in Stormwind.",   -- Murloc Fin Soup
    [4593] = "Anglers take bristle whisker catfish from the rivers of Hillsbrad and the Wetlands and fry it whole. Lindea Rabonne sells the recipe at Southshore, and Derak Nightfall sells it at Tarren Mill.",   -- Bristle Whisker Catfish
    [5479] = "Hunters in the Barrens cut the tail from a thunder lizard and fry it in hot spices until it snaps. Tari'qa, a trader at the Crossroads, has the recipe.",   -- Crispy Lizard Tail
    [1017] = "Chef Grual of Darkshire calls these his house favourite, made from lean wolf flank and Stormwind seasoning herbs. He likes a dire wolf's skirt steak best and teaches the flank version because flank is easier to find.",   -- Seasoned Wolf Kabob
    [1082] = "Chef Breanna of Lakeshire stews tough condor meat with crisp spider meat from the Redridge hills. She sends travellers out for the meat, and her own pot gets a great goretusk snout as well.",   -- Redridge Goulash
    [3726] = "Hunters cut this steak from the largest bears of Ashenvale and Hillsbrad, and cooks sear it in hot spices. Ulthaan sells the recipe at Silverwind Refuge in Ashenvale.",   -- Big Bear Steak
    [3666] = "Duskwood cooks mash two gooey spider legs with hot spices and bake them into a cake. The crab cakes served in Darkshire have the same legs in them, and Kendor Kabonka sells the recipe in Stormwind.",   -- Gooey Spider Cake
    [5480] = "Hunters take stag meat in Ashenvale and the Stonetalon Mountains, and cooks use four measures of mild spices on one cut. Ulthaan, a trader at Silverwind Refuge, has the recipe.",   -- Lean Venison
    [2685] = "Cooks baste two racks of boar ribs in hot spices so the meat stays wet, where the dry ribs take one rack and mild spice. Kendor Kabonka keeps the recipe at the Pig and Whistle in Stormwind.",   -- Succulent Pork Ribs
    [3664] = "James Halloran of Menethil Harbor gives this recipe to anyone who brings him giant crocolisk skins from the Wetlands marsh. The gumbo is tender crocolisk meat cooked down with hot spices.",   -- Crocolisk Gumbo
    [5527] = "Port cooks chop tangy clam meat, mix it with hot spices and bake it back in the shell. Any cooking teacher knows the dish, and the cooks of Booty Bay say the port's goblins ate it first.",   -- Goblin Deviled Clams
    [3727] = "Zargh, the butcher at the Crossroads, sells the recipe for chops cut from the savannah lions of the Barrens and fried in hot spices. Orc grunts there eat them before a long patrol.",   -- Hot Lion Chops
    [12209] = "Road cooks grill a single lean wolf flank with mild spices, the same cut Darkshire puts on kabobs. Super-Seller 680, the goblin-built vending machine on the Desolace road, sells the recipe.",   -- Lean Wolf Steak
    [3665] = "Cooks beat a raptor egg with hot spices and fold it in the pan. Nerrist sells the recipe at Grom'gol and Keena at Hammerfall, and the recipe itself warns the cook against asking what goes in.",   -- Curiously Tasty Omelet
    [3728] = "Darren Malvew of Southshore gives this recipe to hunters who thin the mountain lions that come down from Alterac after his horses. The steak takes two cuts of lion meat and soothing spices.",   -- Tasty Lion Steak
    [20074] = "Ogg'marr, the butcher at Brackenwall Village, sells this recipe to hunters working Dustwallow Marsh. They stew two cuts of tender crocolisk meat with soothing spices until the pot is thick.",   -- Heavy Crocolisk Stew
    [4457] = "Hunters in the Badlands take the wings from the buzzards that circle the dry gulches and barbecue them in hot spices. Narj Deepslice, the butcher at Refuge Pointe in Arathi, sells the recipe.",   -- Barbecued Buzzard Wing
    [12213] = "Horde camp cooks fry mystery meat in hot spices and do not say which scavenger it came from. Ogg'marr at Brackenwall Village, Kireena at Ghost Walker Post and Banalash at Stonard sell the recipe.",   -- Carrion Surprise
    [6038] = "Divers bring giant clam meat up from the reefs off Stranglethorn, and cooks char it in hot spices. Kelsey Yance sells the recipe at his cook shop in Booty Bay.",   -- Giant Clam Scorcho
    [10841] = "Henry Stern brews goldthorn in spring water and teaches the recipe to anyone who finds him inside Razorfen Downs. Casters drink the tea sitting down to bring their mana back.",   -- Goldthorn Tea
    [13851] = "The wolves of Feralas have dark red meat, and cooks roast their ribs in hot spices. Vivianna sells the recipe at Feathermoon Stronghold, and Sheendra Tallgrass sells it at Camp Mojache.",   -- Hot Wolf Ribs
    [12212] = "Cooks in Stranglethorn Vale stew tiger meat in spring water with two shiny red apples. Corporal Bluth sells the recipe at the Rebel Camp and Nerrist at Grom'gol, so both armies in the jungle eat it.",   -- Jungle Stew
    [8364] = "Anglers pull this trout from the rivers of Stranglethorn, the pools of Desolace and the lakes of Alterac and bake it plain. They named it for the grey metal sheen on its head.",   -- Mithril Headed Trout
    [12214] = "Alliance cooks simmer mystery meat in a skin of dwarven stout until the ale takes over the taste. Helenia Olden sells the recipe on Theramore Isle, and Janet Hommers sells it at Nijel's Point.",   -- Mystery Stew
    [12210] = "Hunters in Stranglethorn and the Arathi Highlands roast raptor flesh in hot spices. Hammon Karwn has the recipe at Refuge Pointe and Keena at Hammerfall, and the jungle camps of both sides sell it too.",   -- Roast Raptor
    [21217] = "Cooks fry greater sagefish in hot spices, and casters eat it to bring their mana back faster than the smoked kind does. Kelsey Yance sells the recipe in Booty Bay, near the Stranglethorn rivers where the schools run.",   -- Sagefish Delight
    [3729] = "Chef Jessen of Southshore makes his bisque from the snapjaw turtles of Lake Lordamere, near Dalaran, simmered with soothing spices. Christoph Jeffcoat cooks the same dish for the Forsaken at Tarren Mill.",   -- Soothing Turtle Bisque
    [4594] = "Sea anglers catch rockscale cod in deep water off Stranglethorn and Feralas and bake it plain. Wulan sells the recipe at Shadowprey Village, and Stuart Fleming sells it at Menethil Harbor.",   -- Rockscale Cod
    [12217] = "Cooks in Dustwallow Marsh stew mystery meat with hot spices and a small flame sac. Whoever eats the chili breathes fire over enemies now and then in a fight, for a while.",   -- Dragonbreath Chili
    [12215] = "Cooks in Desolace stew two cuts of heavy kodo meat with soothing spices and spring water. Kireena keeps the recipe at Ghost Walker Post, and Janet Hommers keeps it at Nijel's Point.",   -- Heavy Kodo Stew
    [17222] = "Practised cooks mince two portions of white spider meat and stuff it into a casing with no spice at all. Dwarves who have tried both rank it well below the blood sausage of Thelsamar.",   -- Spider Sausage
    [13927] = "Sea anglers land glossy mightfish off Tanaris and Feralas, and cooks pan-fry it with soothing spices. Kelsey Yance sells the recipe at his shop in Booty Bay.",   -- Cooked Glossy Mightfish
    [13930] = "Anglers catch redgill in the rivers and pools of Felwood and Un'Goro Crater, and cooks fillet it and grill it plain. Kelsey Yance of Booty Bay sells the recipe, far from the water the fish lives in.",   -- Filet of Redgill
    [12218] = "Hunters take giant eggs from the rocs of Tanaris and the owls of Winterspring, and one egg with two measures of soothing spices makes the whole omelet. Himmik sells the recipe at Everlook.",   -- Monster Omelet
    [12216] = "Cooks boil tender crab meat in a double measure of hot spices. Banalash sells the recipe at Stonard, near the Swamp of Sorrows shore where the big crawlers are caught, and Uthok sells it at Grom'gol.",   -- Spiced Chili Crab
    [6887] = "Anglers catch spotted yellowtail in the warm sea off Tanaris and Stranglethorn and grill it plain. Gikkix, the fisherman at Steamwheedle Port, sells the recipe.",   -- Spotted Yellowtail
    [18045] = "Hinterlands hunters cut tender wolf meat from silvermane wolves, and cooks sear it with soothing spices. Dirge Quikcleave sells the recipe in Gadgetzan, and Truk Wildbeard sells it at Aerie Peak.",   -- Tender Wolf Steak
    [16766] = "Goblin cooks at Steamwheedle Port make this chowder from two helpings of zesty clam meat, hot spices and ice cold milk. Jabbey sells the recipe there, and the name comes from the goblin city of Undermine.",   -- Undermine Clam Chowder
    [13928] = "Anglers catch winter squid off Tanaris and the Blasted Lands only in the cold months, and cooks grill it with soothing spices. Gikkix sells the recipe at Steamwheedle Port, and it makes the eater nimbler for a while.",   -- Grilled Squid
    [13929] = "Anglers find summer bass along the coasts of Tanaris and the Blasted Lands only in the warm months. Cooks smoke the fish over a double measure of hot spices, and Kelsey Yance sells the recipe in Booty Bay.",   -- Hot Smoked Bass
    [13931] = "Anglers catch nightfin snapper only after dark, in the lakes and rivers of Feralas and the Hinterlands. Cooks simmer it in spring water, and casters drink the soup to bring their mana back faster.",   -- Nightfin Soup
    [13932] = "Anglers catch sunscale salmon by daylight in the same inland waters that give nightfin after dark. Cooks poach it plain, Gikkix sells the recipe at Steamwheedle Port, and the eater's wounds close faster for a while.",   -- Poached Sunscale Salmon
    [13935] = "Anglers take whitescale salmon from the lakes of Winterspring and the rivers of the Eastern Plaguelands, and cooks bake it with soothing spices. Vivianna sells the recipe at Feathermoon Stronghold in Feralas.",   -- Baked Salmon
    [13933] = "Anglers pull darkclaw lobster from the Bay of Storms in Azshara, and cooks stew it in nothing more than spring water. Sheendra Tallgrass sells the recipe at Camp Mojache in Feralas.",   -- Lobster Stew
    [13934] = "Cooks cut thick steaks from a large mightfish caught off the Blasted Lands and use both hot and soothing spices on them. Vivianna and Sheendra Tallgrass, the trade suppliers of Feralas, sell the recipe.",   -- Mightfish Steak
    [18254] = "Cooks roast a runn tum tuber from the overgrown halls of Dire Maul with soothing spices. The imp Pusillin carries the recipe there, and scholars eat the dish to sharpen their wits for a while.",   -- Runn Tum Tuber Surprise
    [20452] = "Calandrath, the innkeeper at Cenarion Hold, smokes the meat of Silithus sandworms with soothing spices inside a dumpling. Fighters of the Cenarion Circle eat them to stay strong for a while.",   -- Smoked Desert Dumplings
    [21023] = "Dirge Quikcleave of Gadgetzan cooks chimaerok tenderloin from the Isle of Dread with hot spices, deeprock salt and goblin rocket fuel. He invented the recipe, and no other dish keeps a fighter so hardy.",   -- Dirge's Kickin' Chimaerok Chops
}

-- ControllerCam HUD: what the field guide tells of the peoples you fight (Bestiary.lua's lore).
-- Each milestone of a kin (the 1st, 5th, 10th, 25th, 50th and 100th defeat) opens the next part, from the people
-- it belongs to ("race": centaur, quilboar) to its own tribe or clan ("kin": the Kolkar), so a kin's six parts are
-- its people's first and its own last. A kin with less of its own says more of its people. ask: a question
-- that a part leaves open, shown under it (now and then, not every part).
-- Written from memory of the old world for this guide, in English (as the tales are), and checked by
-- docs/narrative/check_voice.py. Nothing here is taken from a wiki or the game's own texts. The facts marked
-- "(lore check)" in docs/narrative/bestiary-lore-check.md want a second look.
-- Keys are the word a kin's names share (KIN_NAMES in Bestiary.lua), in lower case.

local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local B = ns.Bestiary

---------------------------------------------------------------------------
-- Centaur: the Kolkar, the Galak
---------------------------------------------------------------------------
B.Lore("race", "centaur", {
    "Centaur are the plainsfolk nobody on the plains wants to meet. Above the waist they are like great broad men, below it horses, and they move in bands that live by raiding. Caravan drivers in the Barrens keep the kodos close to the wagons after dark, because a band would sooner take a herd than fight for one.",
    "The tauren carry a long memory of them. For generations the centaur harried the tauren tribes across the open plains, burning camps and running off herds, until the tauren had little left but wandering. Cairne Bloodhoof drove the bands out of Mulgore for good only once the orcs came to fight beside him.",
    "Desolace is where the centaur began. Their parents, the story goes, were Zaetar, a son of Cenarius, and Theradras, a princess of the earth, and the centaur killed their own father in the caves of Maraudon. Every tribe tells that story so that it comes out the better.",
    ask = { [2] = "Had Cairne never met the orcs, would the tauren still be wandering?" },
})

B.Lore("kin", "kolkar", { race = "centaur",
    "The Kolkar are the centaur of the Barrens. Their camps stand by the oases and the dry riverbeds the caravans must cross, and they pick their ground for the view. A Kolkar band can watch a supply wagon leave the Crossroads half a day before it reaches them, and the drivers know it.",
    "They wrangle beasts with ropes and bolas, and their stormers throw lightning out of a clear sky. Grunts at the Crossroads swear a Kolkar never fights from the front when the back is open, and that the band counts a fallen rider as part of the spoils.",
    "The Kolkar also keep camps in Desolace, close to where all the centaur began, and the bands there are no gentler. On the Barrens road a warleader called Barak Kodobane leads the raids, and he earned the name. Ask a kodo driver how many beasts the Kolkar have run off, and the answer comes slowly, beast by beast.",
    ask = { [3] = "What does a centaur band do with a whole herd of kodo?" },
})

B.Lore("kin", "galak", { race = "centaur",
    "The Galak hold the mesas and canyon floors of Thousand Needles, where a band can slip behind one pillar of rock and come out round another. Their scouts watch the road from high ledges, and travellers out of Freewind Post learn to look up as often as ahead.",
    "The Galak want the canyons for themselves, and every camp built there, tauren or goblin or herder, is an insult to them. Their own camps are smoky and crowded, hung with hides and trophies, and they defend them to the last rider.",
    "Freewind's tauren keep a careful peace with the heights and a running war with the Galak below. An old brave at the post talks about the centaur drums at night, and how far the sound travels between the pillars, further than anywhere else he has camped.",
    ask = { [3] = "What are the drums saying?" },
})

---------------------------------------------------------------------------
-- Quilboar: the Razormane, the Bristleback
---------------------------------------------------------------------------
B.Lore("race", "quilboar", {
    "Quilboar are a people of pig-faced warriors, thick with bristles and quills, who make their homes in thorn. They keep boars as hunting beasts and as something close to family, and they wear what they kill. Every camp is a ring of bramble around a fire, and every one smells of smoke and wet hide.",
    "They call themselves the children of Agamaggan, the great boar who fought the demons in the War of the Ancients and fell there. The brambles that grew from his body became the Razorfen, a maze of thorns in the southern Barrens, and the quilboar keep it as holy ground. Outsiders who walk in do not always walk out.",
    "Their mystics are geomancers, who work with earth and thorn and can raise barbed vines out of bare ground. The quilboar trust no one outside their own tribe and few within it. Tauren hunters honour Agamaggan and still have no patience for his children.",
})

B.Lore("kin", "razormane", { race = "quilboar",
    "The Razormane are the largest of the quilboar tribes, spread from the cliffs of Durotar to the edge of the Razorfen. They were raiding the Barrens long before the orcs came, and they took the orcs' arrival as a fresh set of neighbours to rob.",
    "Their hunters string snares across the trails, and their thornweavers grow walls overnight. Soldiers from Razor Hill burned out one Razormane camp more than once, and each time the tribe came back to the same patch of ground and started again.",
    "Deep in the Razorfen the tribe keeps its strongest places, the Kraul and the Downs. Travellers bring back stories of a quilboar matriarch who speaks to the thorns, and of something cold that has moved into the Downs and settled in among the bones.",
    ask = { [3] = "Who let the cold thing into the Downs?" },
})

B.Lore("kin", "bristleback", { race = "quilboar",
    "The Bristleback roam the south of Mulgore and its border with the Barrens, close enough to Thunder Bluff to be a constant worry. They are fewer than the Razormane and rougher for it, and young tauren hunters often meet them before they meet anything else.",
    "Tauren elders say the Bristleback crept into Mulgore while the tribes were busy driving out the centaur, and have taken grain, kodo and anything left unwatched ever since. Their camps sit in the hills behind palisades of sharpened stakes.",
    "Bristleback battleboars are bred for the charge and carry more scars than their riders. A tauren who brings home a Bristleback tusk hangs it by the door, and the family asks to hear about the boar first.",
})

---------------------------------------------------------------------------
-- Harpies: the Witchwing, the Windfury
---------------------------------------------------------------------------
B.Lore("race", "harpy", {
    "Harpies are winged women with clawed feet and a scream that carries for miles. They nest in flocks on high crags and raid anything that walks beneath, caravans and lone travellers alike. The shrieking starts before the attack, and old caravan hands reckon the noise is half the weapon.",
    "No harpy has ever told an outsider where her people came from. Night elves have answers of their own and keep them to themselves. Harpies were in the hills of Kalimdor long before the orcs arrived, and they hate every newcomer the same.",
    "A roost is a mess of feathers, bones and stolen shiny things. Harpies prize trinkets, and a caravan that loses only a crate of buttons to them got off lightly. The flock follows its matriarch, and when she falls the rest scatter, squabble and come back under someone worse.",
    ask = { [3] = "What does a harpy want with a crate of buttons?" },
})

B.Lore("kin", "witchwing", { race = "harpy",
    "The Witchwing roost in the rocky hills of the Barrens, above the roads between the Crossroads and the coast. Most Horde travellers meet them early, and from below.",
    "Grunts sent to thin out the flock come back with long scratches and short tempers. The Witchwing like to fight from the air in threes, one shrieking while two dive, and they always seem to know which traveller carries the most.",
    "Their slayers and roguefeathers are the ones to watch. A Witchwing matriarch holds the flock together with her talons, and soldiers at the Crossroads count on a quiet week on the road only after she falls.",
})

B.Lore("kin", "windfury", { race = "harpy",
    "The Windfury nest along the ridges of Mulgore and down into the canyons of Thousand Needles. They raid tauren herds and camps, and tauren children learn to listen for wings before they learn to track.",
    "Windfury matriarchs call up gales against their enemies, strong enough to knock an archer off her feet. In the Needles the flock fights from the pillars, so a traveller on the canyon floor has rock on both sides and claws above.",
    "The tauren of Thunder Bluff keep the Windfury away from the mesas, and the harpies have never stopped trying for them. Ask three elders why the flock wants the high places so badly and you will hear three answers.",
    ask = { [3] = "What do the Windfury want with the mesas?" },
})

---------------------------------------------------------------------------
-- Goblins: the Venture Company
---------------------------------------------------------------------------
B.Lore("race", "goblin", {
    "Goblins are small, green, sharp-eared and quicker with numbers than anyone else in the world. They came from an island far across the sea, and they sell to everyone. Ratchet, Booty Bay, Gadgetzan and Everlook belong to the Steamwheedle traders, who keep the peace in their ports because a war there is bad for business.",
    "A goblin is loyal to a contract, and a contract can be bought. Most goblins a traveller meets are honest, as goblins count honesty. The ones in hard hats with saws and blasting powder are another matter.",
})

B.Lore("kin", "venture", { race = "goblin",
    "The Venture Company is a goblin business that cuts down forests and empties hills, and it answers to its own bosses and nobody else. Its crews are goblins for the most part, with hired muscle from anywhere, and they work in noise and smoke and a great hurry.",
    "In Stonetalon they hold Windshear Crag, where the trees come down faster than anyone can count. Their shredders walk on steel legs and saw through trunks older than any city. The druids and the night elves would gladly see the whole company in the sea.",
    "In the Barrens they dug into the Boulder Lode Mine and built works in the Sludge Fen, and the water around both has turned strange. Traders in Ratchet will tell you the Venture Company is no part of the Steamwheedle Cartel, and they get the words out quickly.",
    "A Venture Company overseer keeps a ledger of everything the crew does, down to the hours lost fighting travellers. Somewhere in the company's books there is a column for trouble, and anyone who has cleared a camp or two is in it.",
    ask = { [4] = "How much is one of those old trees worth to them?" },
})

---------------------------------------------------------------------------
-- Orcs: the Burning Blade
---------------------------------------------------------------------------
B.Lore("race", "orc", {
    "The orcs came to this world through a dark portal, a warrior people driven by demon magic whose price they did not understand. After the wars and the long years in the internment camps, Thrall led them free and brought them across the sea to Kalimdor, where they built Orgrimmar in the red hills of Durotar.",
    "Most orcs want to be done with the demons and hold to the shaman's way, the spirits and honour. Not all of them. Some still crave the fire that was in their blood during the wars, and they keep to caves and ruins, where the Warchief's grunts go looking for them.",
})

B.Lore("kin", "burning", { race = "orc",
    "The Burning Blade was a clan of the old Horde, wild in battle and drunk on demon fire. It broke apart after the wars, and what is left is a cult that still serves the demons and hides among the very people who turned away from them.",
    "In Durotar they hide in caves close to Orgrimmar, near enough to the city to recruit the bitter and the young. Their acolytes and fanatics carry curved blades, and they call up imps and voidwalkers to fight beside them.",
    "Further west, in the wastes of Desolace, the Burning Blade hold a ruined fortress and fight the centaur for the land around it. Travellers there report fel fire at night and chanting in a tongue no orc ever learned at home.",
    "The cult is patient. It means to keep a door open, so that when the demons return there will be orcs waiting to greet them. The Warchief's people believe the cult has friends inside Orgrimmar itself, and they look at everyone sideways for it.",
    ask = { [4] = "Who in Orgrimmar would want the demons back?" },
})

---------------------------------------------------------------------------
-- Tauren: the Grimtotem
---------------------------------------------------------------------------
B.Lore("race", "tauren", {
    "The tauren are a people of the plains, huge and horned, who follow the Earth Mother and keep their ancestors close. For long years they wandered, chased by the centaur, until Cairne Bloodhoof gathered the tribes with the orcs' help and settled them in Mulgore, around the mesas of Thunder Bluff.",
    "Most tauren are patient, generous with strangers and slow to anger. When they do fight, they fight with the whole of their weight. A tauren who turns against their own people is rare, which makes it worse when a whole clan does.",
})

B.Lore("kin", "grimtotem", { race = "tauren",
    "The Grimtotem are a tauren clan that never wanted the orcs as friends. They hold that the tauren should rule Kalimdor alone and that Cairne gave too much away when he took Thrall's hand. Their camps stand apart from the other tribes, in Stonetalon, in Thousand Needles and further south.",
    "Their warriors are as big as any tauren and far less forgiving, and their shaman call on the earth in anger. In Stonetalon they have dug in on the heights and treat every Horde traveller as a trespasser, orc and tauren alike.",
    "In Thousand Needles the clan has taken a mesa called Darkcloud Pinnacle, and the tauren of Freewind watch it as warily as they watch the centaur. A Grimtotem brave will not trade, will not talk and takes no prisoners unless the clan has a use for one.",
    "The strangest part of the story sits in Thunder Bluff. The clan's old matriarch, Magatha, keeps a home on Elder Rise, a short walk from Cairne himself, and speaks among the elders as if her people were not fighting his. Everyone in the city knows it, and she stays.",
    ask = { [4] = "Why does Cairne let her stay?" },
})

---------------------------------------------------------------------------
-- The Twilight's Hammer (of many peoples: its own story from the first part)
---------------------------------------------------------------------------
B.Lore("kin", "twilight", {
    "The Twilight's Hammer began as a clan of the old Horde, led by Cho'gall, an ogre mage with two heads and one terrible faith. Ogres and orcs marched under its banner in the wars, and its warlocks frightened even the warlocks of the other clans.",
    "Cho'gall's people believed the world was meant to end, and they fought to hurry it along. When the Horde fell apart after the wars, the clan went on believing it, and carried that belief into hiding.",
    "Today the Twilight's Hammer is more cult than clan, and it takes anyone. Ogres, orcs and humans wear its robes side by side. Its members are easy to spot by the calm in their eyes, and hard to reason with for the same reason.",
    "On the coast of Ashenvale the cult has gone down into Blackfathom Deeps, a drowned night elf temple, and serves something huge that lives in the dark water there. The sentinels do not go in, and the fishermen along Zoram Strand pull in their nets early.",
    "In the deserts of Silithus the cult keeps camps around standing stones and calls on great lords of fire, wind, earth and water by name. Druids of the Cenarion Circle watch from a hold nearby and report that the summonings grow stronger every season.",
    "No one outside the cult can say what the Twilight's Hammer expects to find at the end of the world, or who will be waiting for it there. Cho'gall has not been seen in a long time, and the cult carries on as though he is coming back.",
    ask = { [2] = "What does an ogre gain from the end of the world?", [6] = "What are they waiting for?" },
})

---------------------------------------------------------------------------
-- Furbolgs: the Thistlefur, the Foulweald
---------------------------------------------------------------------------
B.Lore("race", "furbolg", {
    "Furbolgs are bear-folk, big and shaggy, who live in villages of hide and timber in the northern forests of Kalimdor. For a long time they were known as a gentle people, wise in herbs and spirit lore, and the night elves traded with them and trusted them.",
    "That changed after the demons came. The Legion poisoned the forests of Ashenvale and Felwood where it walked, and most of the furbolg tribes went mad with it. Now they set on anyone who comes near, night elf or orc, and their shaman work a darker magic than they used to.",
    "Not every tribe was lost. The Timbermaw, in the passes between Felwood and Winterspring, kept their minds and their manners, and they grieve for their cousins. A Timbermaw elder will remind a visitor that a maddened furbolg is still a furbolg.",
    ask = { [3] = "Could a tribe that went mad ever come back from it?" },
})

B.Lore("kin", "thistlefur", { race = "furbolg",
    "The Thistlefur hold the north of Ashenvale, with a village of huts by the river and a warren of tunnels in the hills behind it. The corruption took them as hard as any tribe, and they defend their ground with a fury that has nothing left of the old furbolg calm.",
    "Thistlefur pathfinders know every root and gully of those hills, and their shaman fight beside them. Sentinels from Astranaar have lost scouts in the Thistlefur tunnels, and the Horde's woodcutters vanish at the edge of their trees. The tribe does not care whose side anyone is on.",
    "Night elves who knew the Thistlefur before still speak of them with something close to sorrow. One sentinel tells of a Thistlefur healer who set her broken arm years ago, and whom she later had to face across a riverbank with her bow drawn.",
})

B.Lore("kin", "foulweald", { race = "furbolg",
    "The Foulweald live in eastern Ashenvale, near the orcs' lumber camps, and the two have been at each other since the first tree came down. Their villages are ringed with carved and painted totems hung with charms.",
    "The tribe's mystics gather at a great totem mound and guard it closely. Orcs sent to break it come back saying the clearing felt watched, and that the carvings seemed to turn when nobody was looking at them.",
    "At Splintertree Post some say the Foulweald were driven to fight by the logging, and others that they were mad long before the first axe. The orcs keep cutting either way, and the furbolgs keep coming.",
    ask = { [3] = "Which came first, the axes or the madness?" },
})

---------------------------------------------------------------------------
-- Batch 2: the centaur of Desolace
---------------------------------------------------------------------------
B.Lore("kin", "magram", { race = "centaur",
    "The Magram roam the east of Desolace, a grey land of bone and dust where little grows and less lives easily. Their camps sit in the open with a wide view of the plain, and their outriders turn up wherever another tribe has gone soft.",
    "The Magram and the Gelkis have hated each other for as long as either has had a name. Each tribe claims to honour the centaur's beginnings better than the other, and each sends its young to prove it on the other's riders.",
    "Traders who cross Desolace sometimes find it pays to know which tribe is winning that season. A caravan that has done one tribe a favour is safe from it for a while, and fair game for the other.",
    ask = { [3] = "What does a centaur count as a favour?" },
})

B.Lore("kin", "gelkis", { race = "centaur",
    "The Gelkis hold the south of Desolace, closer to the mountains and the caves of Maraudon. They speak of the earth as their mother's people, and their shaman lay hands on the stone before a raid as if asking leave.",
    "Gelkis riders paint themselves in the colours of the ground they fight on, and they are hard to see against the cliffs until they move. They hate the Magram more than any outsider, which has kept more than one traveller alive.",
    "A Gelkis earthcaller is a dangerous thing to stand near. The ground buckles, stones lift, and the tribe treats the shaking as a blessing. Those who have seen it describe a calm on the caller's face that is worse than any war cry.",
})

B.Lore("kin", "maraudine", { race = "centaur",
    "The Maraudine keep the way into Maraudon, the cave where the centaur began and where Zaetar lies buried. They are the fiercest of the tribes about it, and no one goes past their guards into the dark without a fight.",
    "Inside, the caves are said to run green with poisoned water and bright with crystal, and to hold things far older than any centaur. The Maraudine guard it all as a shrine, though what they worship down there they keep to themselves.",
    "Druids of the Cenarion Circle would very much like to know what has become of Zaetar's resting place. The Maraudine would very much like them to keep away, and so far the centaur have had their way.",
    ask = { [2] = "What do the Maraudine pray to in the dark?" },
})

---------------------------------------------------------------------------
-- Batch 2: the Bloodfury harpies
---------------------------------------------------------------------------
B.Lore("kin", "bloodfury", { race = "harpy",
    "The Bloodfury nest in the burned and broken parts of Stonetalon, among dead trees and blackened rock. They are among the cruellest of the flocks, and they take a smaller traveller off the trail as easily as a rabbit.",
    "Bloodfury ambushers wait on the high branches and drop without a sound, which is unusual for harpies. The shrieking starts only once someone is already on the ground.",
    "Stonetalon's other folk, the goblins included, give the Bloodfury roosts a wide berth. Druids who have tried to clear the burned valleys of them have mostly come back to say the harpies are the least of what lives there.",
})

---------------------------------------------------------------------------
-- Batch 2: pirates of the southern seas (the Southsea, the Bloodsail)
---------------------------------------------------------------------------
B.Lore("race", "pirate", {
    "Pirates are sailors who stopped asking whose ship they were on, and the pirate crews of the south are a people of their own making. Humans, mostly, with a few goblins and stranger crew, they work the warm seas between Kalimdor and the southern Eastern Kingdoms, where the patrols are few and the coves are many.",
    "Every crew has its own rules, and most of them come down to shares. Officers take more, the captain takes most, and a sailor who complains about the sums is left on a sandbar to think it over.",
    "The goblin ports put up with pirates when they spend money and hang them when they do not. A pirate drinking in Ratchet or Booty Bay is a customer until someone with a better offer says otherwise.",
    ask = { [2] = "How long does a sandbar take to change someone's mind?" },
})

B.Lore("kin", "southsea", { race = "pirate",
    "The Southsea Pirates work the coast of Kalimdor, from the Merchant Coast north of Ratchet down to the shores of Tanaris. They come ashore to raid goblin cargo, bury what they take and drink what they cannot carry.",
    "A Southsea camp on the beach is easy to find by the noise. Cannoneers, swashbucklers and freebooters argue over shares around the fire, and the lookout is usually the one who drank least, which is not saying much.",
    "In Tanaris the Southsea keep a cove of their own and trouble the goblins of Gadgetzan without end. The goblins pay well for every pirate who stops being trouble, and they keep careful count.",
})

B.Lore("kin", "bloodsail", { race = "pirate",
    "The Bloodsail Buccaneers sail out of hidden coves along the coast of Stranglethorn, and their real enemy is Booty Bay. They mean to take the goblin port for their own, and the goblins mean to see every Bloodsail hanged.",
    "Their ships carry deckhands, warlocks and mages as well as cutthroats, which tells how seriously they take the fight. A Bloodsail officer keeps a book of the port's comings and goings, and sometimes the book is better kept than the port's own.",
    "Anyone who sides with Booty Bay becomes a Bloodsail enemy, and anyone who sides with the Bloodsail can forget about a bed in Booty Bay. There is little middle ground on that coast, and both sides keep a list.",
    ask = { [3] = "Whose list would you rather be on?" },
})

---------------------------------------------------------------------------
-- Batch 2: dwarves (the Bael'dun)
---------------------------------------------------------------------------
B.Lore("race", "dwarf", {
    "Dwarves are short, broad and stubborn, and most of them come from Ironforge, the mountain city of King Magni Bronzebeard. They mine, smith and brew better than almost anyone, and they will tell you so.",
    "The Explorers' League sends dwarves all over the world to dig up the past, convinced that the old stones hold the story of where their people came from. They dig where they please and argue about permission afterwards.",
    "Not every dwarf answers to Ironforge. The Dark Iron clan, bitter enemies of the Bronzebeards since an old war, keep to the Searing Gorge and Blackrock Mountain, and the Wildhammers live apart in the Hinterlands with their gryphons.",
})

B.Lore("kin", "bael", { race = "dwarf",
    "The Bael'dun dwarves dig in the south of the Barrens and on the edges of Mulgore, far from Ironforge. They came looking for something under the plains and built a fortified dig site to look for it in comfort.",
    "The tauren see the digging as robbery of the dead and the earth both, and say so with spears. The dwarves see the tauren as an interruption, and keep rifles and engineers on hand for the arguments.",
    "Nobody outside the Bael'dun can say for certain what they are after. Some say old relics, some say metal, and a few say the dwarves themselves are no longer sure and keep digging because they have come too far to stop.",
    ask = { [3] = "What are they digging for?" },
})

---------------------------------------------------------------------------
-- Batch 2: humans (the Syndicate, the Scarlet Crusade)
---------------------------------------------------------------------------
B.Lore("race", "human", {
    "Humans are the most numerous people of the Eastern Kingdoms, and the busiest. Stormwind in the south has a boy king and a regent, and in the north Lordaeron lies in ruins after the plague and the Scourge. Wherever a road goes, humans have usually built an inn on it.",
    "Since Lordaeron fell, the humans of the north are a scattered people. Some fled south, some stayed to fight, and some decided that the old kingdoms owed them a living and set out to collect it.",
})

B.Lore("kin", "syndicate", { race = "human",
    "The Syndicate began with the nobles of Alterac, the kingdom whose king sold out his neighbours to the Horde in the Second War. When the other kingdoms took Alterac apart for it, the nobles lost their land and kept their grudge.",
    "Today the Syndicate is a gang of thieves, smugglers and hired blades working the hills of Alterac, Hillsbrad and Arathi. Its members are polite to their betters right up to the moment they cut a purse or a throat.",
    "Their camps hide in old farmhouses and ruined keeps, and their ledgers record every road toll they collect from the honest folk around them. The rogues of Ravenholdt, in the mountains above, hunt them as a matter of professional pride.",
    "The Syndicate still talks as though Alterac could rise again under the right family. It is easier to believe in a lost crown than to admit that robbing farmers is the whole of the plan.",
    ask = { [4] = "Who would wear the crown of Alterac now?" },
})

B.Lore("kin", "scarlet", { race = "human",
    "The Scarlet Crusade is what is left of Lordaeron's faith with all the mercy burned out of it. Its knights, priests and soldiers swear to cleanse the land of the plague by putting every undead thing to the sword, and they count the Forsaken among them.",
    "They hold the Scarlet Monastery in Tirisfal, and towns and keeps further east in the Plaguelands. Travellers who are plainly alive are still questioned, and anyone who answers wrongly is taken for a plague-bearer.",
    "The Crusade trusts no one outside its ranks and fewer within. Its inquisitors look for the taint in the faithful as hard as in the enemy, and a crusader who questions an order is soon answering questions instead.",
    "Many of its people lost everything to the Scourge, and the Crusade gave them something to do with the grief. Hate has kept them on their feet when nothing else would, and it shows no sign of letting them go.",
    ask = { [4] = "What happens to a crusader when the Scourge is gone?" },
})

---------------------------------------------------------------------------
-- Batch 2: gnolls (a people of many packs: four parts of the people, two of each pack)
---------------------------------------------------------------------------
B.Lore("race", "gnoll", {
    "Gnolls are hyena-headed folk who bark, squabble and travel in packs. Standing straight they are as tall as a man, which they seldom bother to do, and they will eat almost anything they can catch and a good deal of what they find.",
    "A pack follows whoever is biggest and loudest, and the leaders change often. Packs fight one another nearly as much as they fight anyone else, which is the main reason the farmers in gnoll country still have farms.",
    "Gnolls are quick to serve anyone stronger. Orcs, renegades and stranger masters have all found gnolls willing to fight for them in return for food and first pick of whatever is left standing.",
    "Their mystics carry bones and burn foul herbs, and their brutes fight with whatever they could pull off a fence. Hunters along the frontier can find a gnoll camp downwind by the meat drying on its racks.",
    ask = { [2] = "Who decides when a pack has a new leader?" },
})

B.Lore("kin", "riverpaw", { race = "gnoll",
    "The Riverpaw roam the south of Elwynn and the abandoned farms of Westfall. Their best known is Hogger, a huge gnoll whose name scares children in Goldshire, and every season the guards say they have dealt with him and somebody sees him again.",
    "Westfall's farmers have left many of their fields, and the Riverpaw moved into the empty barns. Between the gnolls and the Defias, the People's Militia has more trouble than it has hands.",
})

B.Lore("kin", "mosshide", { race = "gnoll",
    "The Mosshide live in the marshes of the Wetlands, splashing through the shallows beside the roads between Menethil Harbor and the dwarven passes. They raid the road and vanish into the reeds.",
    "Their mystics favour murky water and the things that live in it. Dwarves on the marsh road keep their powder dry and their eyes on the reeds, and walk in groups when they can.",
})

B.Lore("kin", "redridge", { race = "gnoll",
    "The Redridge gnolls overrun the hills around Lakeshire, poaching, burning and raiding the farms by the lake. The town's guards can never spare enough soldiers to push them back for long.",
    "Most of the Redridge packs answer to the Blackrock orcs in the mountains above, who feed and arm them. The gnolls are the Blackrock's fodder, and seem content with the bargain as long as the food keeps coming.",
    ask = { [2] = "What do the Blackrock feed them?" },
})

B.Lore("kin", "shadowhide", { race = "gnoll",
    "The Shadowhide keep to the darker valleys of Redridge, away from the lake and its farms. They are fewer than the Redridge packs and more careful, and they are better at not being seen.",
    "Lakeshire's hunters believe the Shadowhide carry the Blackrock's messages through the hills. A Shadowhide caught alive is worth more to the guards than a dead one, for whatever it might know.",
})

B.Lore("kin", "mudsnout", { race = "gnoll",
    "The Mudsnout dig in among the hills of Hillsbrad and the foothills of Alterac, in camps that are mostly mud. They raid farms on both sides of the fighting there, and the humans of Southshore and the Forsaken of Tarren Mill agree on very little except that the gnolls are a nuisance.",
    "Their shaman know a little of curses and a great deal about rotten meat. Travellers who have been through a Mudsnout camp tend to burn their clothes afterwards.",
})

B.Lore("kin", "moonrage", { race = "gnoll",
    "The Moonrage roam Silverpine Forest, between the Forsaken watch posts and the coast. They raid anyone on the road, and they have grown bolder since Arugal's beasts filled the forest and every other danger moved closer.",
    "Moonrage whitescalps lead the hunts and the glowpelts work their charms behind them. The Forsaken at the Sepulcher keep a patrol on the road for them, and still lose a scout now and then among the pines.",
})

B.Lore("kin", "palemane", { race = "gnoll",
    "The Palemane hold a corner of Mulgore around a cave in the hills, the only gnolls to settle among the tauren. They are poachers and thieves more than warriors, and young tauren learn on them what an enemy looks like.",
    "Palemane skinners and tanners work the hides of everything they hunt, and their camp has a reek that carries a long way across the grass. Tauren elders call them a nuisance, which from a tauren is a strong word.",
})

B.Lore("kin", "woodpaw", { race = "gnoll",
    "The Woodpaw roam the forests of Feralas, far from the other gnoll lands, under trees so tall the light comes down green. They hunt the same game as the ogres and the tauren of Camp Mojache, and fight both for it.",
    "Woodpaw trappers set snares on the paths between the great trunks, and their mystics hang charms from the branches. Their alphas fight each other for the lead whenever a hunt goes badly, which in Feralas is often.",
})

---------------------------------------------------------------------------
-- Batch 2: ogres (four parts of the people, two of each clan)
---------------------------------------------------------------------------
B.Lore("race", "ogre", {
    "Ogres are huge, slow-witted and strong enough to fold a cart in half. Some have two heads, which seldom agree, and those are usually the clever ones. Many came through the Dark Portal with the Horde, and some clans were in this world long before that.",
    "An ogre clan is ruled by its strongest, and the rule changes hands with a club. The ogre magi, mostly two-headed, work fire and shadow, and even other ogres keep a respectful distance from them.",
    "Ogres trade after a fashion, and some take wages from anyone who pays in food or gold. More often they take what they want from whoever lives nearest. Their camps are heaps of bones, broken furniture and things nobody else would keep.",
    "The orcs remember ogres as allies from the wars and keep a wary friendship with a few clans. Most ogres today belong to nobody but themselves, and a traveller in ogre country does best to be elsewhere by nightfall.",
    ask = { [2] = "How does a two-headed ogre settle an argument with itself?" },
})

B.Lore("kin", "crushridge", { race = "ogre",
    "The Crushridge hold the Alterac Mountains, in the ruins of a kingdom that betrayed its neighbours and was taken apart for it. They have moved into the old towns and keeps and made them their own, and the Syndicate takes that as a personal insult.",
    "Crushridge raiders come down into Hillsbrad whenever the mountain food runs short. Their warmongers and mages are big even for ogres, and they seem to like the snow.",
})

B.Lore("kin", "boulderfist", { race = "ogre",
    "The Boulderfist hold the hills of Arathi around a great cave they have made into a hall. They raid the farms and forts of the highlands without much caring whose banner flies over them.",
    "The highlands have been fought over by humans, orcs and trolls, and the Boulderfist have outlasted many of those armies simply by staying put and eating whatever was left behind.",
})

B.Lore("kin", "dustbelcher", { race = "ogre",
    "The Dustbelcher live in the Badlands, a country so dry that even the ogres complain about it. They camp among red rocks and empty canyons and guard what little water there is with their lives.",
    "Dustbelcher brutes are hardy and short-tempered in the heat, and their mystics know something of the earth. Prospectors in the Badlands fill their skins elsewhere, even when it means a longer walk.",
})

B.Lore("kin", "gordunni", { race = "ogre",
    "The Gordunni live in Feralas, among the woods and the ruins of an old elven city. They may be one of the clans that were in this world before the Horde came, and they certainly behave as if they own the place.",
    "Gordunni magi are more cunning than most ogres, and the clan keeps watch on anything worth stealing in the forest. Their brutes guard the old ruins of Dire Maul, where more than ogres are said to live.",
    ask = { [2] = "What else lives in Dire Maul?" },
})

B.Lore("kin", "dunemaul", { race = "ogre",
    "The Dunemaul camp among the dunes of Tanaris, near the old ruins half buried in the sand. They raid the goblin caravans out of Gadgetzan, and the goblins hire guards by the dozen and still lose wagons.",
    "The Dunemaul bake in the sun all day and seem not to mind it. Goblin teamsters swear the ogres can smell water a mile off, and plan their routes to keep the ogre camps downwind.",
})

B.Lore("kin", "firegut", { race = "ogre",
    "The Firegut live in the Burning Steppes, on ground still black from the dragon fire of the wars. They work for the Blackrock orcs when it suits them, and fight them when it does not.",
    "Firegut magi throw fire as easily as other ogres throw rocks, and the clan takes the heat and the ash as its birthright. Very little grows near a Firegut camp, and the ogres do not seem to notice.",
})

B.Lore("kin", "dreadmaul", { race = "ogre",
    "The Dreadmaul hold the Blasted Lands, where the Dark Portal stands and the ground is red and dead. They are one of the clans that came through the Portal, and they never went far from it.",
    "The soldiers of Nethergarde Keep watch the Dreadmaul as carefully as they watch the Portal. The ogres raid the keep's supply lines and roam the dead country around it, where the bones of old armies still turn up in the dust.",
    ask = { [1] = "Why did the Dreadmaul stay by the Portal?" },
})

---------------------------------------------------------------------------
-- Batch 2: naga (four parts of the people, two of each band)
---------------------------------------------------------------------------
B.Lore("race", "naga", {
    "Naga are serpent-tailed folk of the sea, scaled and cold-eyed, who come ashore to take what they want. Their warriors are huge and armoured, and their sirens work magic and give the orders.",
    "Night elves trace the naga back to the Highborne of old, the elves of Queen Azshara's court, drowned when the Well of Eternity tore apart and changed by something in the deep. They believe Azshara went down with them and rules them still.",
    "Naga raid the coasts of both continents and build camps on islands and beaches out of coral, stone and wreckage. They are patient and they plan, which makes them worse than most raiders.",
    "Murlocs and other creatures of the sea often turn up working for the naga, willing or not. Sailors watch the murloc villages along a coast, because where the murlocs grow bold, naga are often close behind.",
})

B.Lore("kin", "daggerspine", { race = "naga",
    "The Daggerspine raid the northern coasts of the Eastern Kingdoms, along the shores of Hillsbrad and Arathi, coming up out of the surf to strike fishing camps and lookouts.",
    "Daggerspine sirens call from the rocks at night, and fishermen on that coast stop their ears with wax. Those who forgot the wax are not around to describe the song.",
})

B.Lore("kin", "hatecrest", { race = "naga",
    "The Hatecrest hold the islands off the coast of Feralas and the ruins half sunk in the shallows there. They come ashore to raid, and guard their islands with sirens and myrmidons.",
    "Old elven ruins stand on those islands, and the Hatecrest dig among them as if looking for something lost. Some who study the naga think they remember those buildings from before the sea took them.",
    ask = { [2] = "What are they looking for in the ruins?" },
})

B.Lore("kin", "slitherblade", { race = "naga",
    "The Slitherblade hold the shore of Desolace and the island off it, where they have raised a temple of their own. They raid the coast and anyone foolish enough to camp on it.",
    "Between the naga on the shore and the centaur inland, Desolace leaves a traveller very few safe places to sleep. Slitherblade tidehunters come up most often at night, when the water is high.",
})

B.Lore("kin", "spitelash", { race = "naga",
    "The Spitelash hold the coast of Azshara, the land that bears the name of the queen the night elves believe they serve. They raid the shore and guard the broken elven cities there.",
    "Spitelash sirens and screamers fight hard for those ruins, and their warriors come ashore in numbers. Night elves who know the old stories watch the Spitelash with a dread they keep for very few enemies.",
    ask = { [2] = "What do they want with Azshara's old cities?" },
})

---------------------------------------------------------------------------
-- Batch 2: satyrs (four parts of the people, two of each band)
---------------------------------------------------------------------------
B.Lore("race", "satyr", {
    "Satyrs are horned, goat-legged creatures with the faces of elves gone wrong. They haunt the woods of northern Kalimdor, laughing among the trees, and they serve the demons with all their hearts.",
    "The night elves know where they came from. In the War of the Ancients, the Highborne who served Queen Azshara gave themselves to the Burning Legion, and her counsellor Xavius was the first of them made into a satyr.",
    "Satyrs foul whatever they touch. Groves sicken around their camps, water turns bad, and the beasts of the forest grow mad. Druids hunt them wherever they are found, and there are always more.",
    "Satyr tricksters and shadowstalkers work by stealth and lies, and their felsworn call up demons to fight beside them. The night elves hate them above any other enemy, because satyrs were once their own people.",
})

B.Lore("kin", "jadefire", { race = "satyr",
    "The Jadefire hold the glowing glens of Felwood, the forest the Legion poisoned worst. Their camps sit among the corrupted pools, where the light is sickly and the water burns.",
    "Jadefire shadowstalkers prowl the roads between Felwood's few safe camps, and their felsworn keep company with imps and worse. The druids of the forest count the Jadefire among the reasons it will not heal.",
})

B.Lore("kin", "fallenroot", { race = "satyr",
    "The Fallenroot haunt the woods and shores of western Ashenvale, close to Blackfathom Deeps, and travellers there suspect they keep company with the cult in the drowned temple.",
    "Fallenroot rogues strike from the shadows and are gone before the sentinels can loose an arrow. Ashenvale's sentinels have hunted them a very long time and have run out of neither arrows nor satyrs.",
})

---------------------------------------------------------------------------
-- Batch 2: murlocs and kobolds (peoples with no tribe of note: their own six parts)
---------------------------------------------------------------------------
B.Lore("race", "murloc", {
    "Murlocs are fish-folk, wet, scaly and loud, found on nearly every shore and riverbank in the world. They walk on two legs and carry spears and nets, and their gurgling cry carries across the water well before the first of them comes out of it.",
    "A murloc village is a ring of huts built of reeds and driftwood at the water's edge, smelling of old fish. Murlocs hunt, fish and raid, and treat everything on the beach as theirs by right.",
    "Murlocs rarely come alone. Where one is seen, a dozen more are usually waiting under the surface, and a traveller who stops to fight the first will soon be fighting the rest.",
    "They have their own ranks. Tidehunters and coastrunners do the fighting, oracles work a little water magic, and the biggest of them sit in the middle of the village and are fed.",
    "No scholar has yet made sense of murloc speech. Learned folk in Stormwind and Undercity alike have tried to write it down and given up. Fishermen only know that a louder gurgle means more are coming.",
    "Murlocs breed fast and never forget a beach they were driven from. A shore cleared of them in spring is usually theirs again by autumn, with new huts and the same old spears.",
    ask = { [6] = "Where do the new ones come from?" },
})

B.Lore("race", "kobold", {
    "Kobolds are small, rat-faced diggers who live in mines and tunnels, and every one of them wears a candle on its head. Alone they are cowards and in numbers a nuisance, and they will fight anyone for their tunnels.",
    "Kobolds are greedy for candles and for anything shiny that comes out of the ground. They have moved into more than one human mine in Elwynn, and the miners would very much like their mines back.",
    "A kobold geomancer can call up fire and stone, and a kobold tunneler can dig through a hillside faster than a dwarf. Together they make a warren grow alarmingly fast.",
    "The candle on a kobold's head is its most treasured thing. The surest way to start a fight with a kobold is to reach for it, and the second surest is to blow it out.",
    "Kobolds turn up wherever there is something to dig, from the hills of Elwynn to the mountains of Redridge and beyond. Miners in Elwynn grumble that the kobolds were deep in those hills long before any human, and saw no reason to leave.",
    "A kobold left alone is mostly harmless and wholly irritating. A kobold with a master becomes a digger, a lookout and a thief all at once, and some of the worst kobold trouble began with somebody else's orders.",
    ask = { [4] = "Who taught the first kobold to wear a candle?" },
})

B.Lore("kin", "tunnel", { race = "kobold",
    "The Tunnel Rat kobolds dig in the hills of Loch Modan, close to the dwarven mines and the great dam at the head of the loch. They are better organised than most kobolds, and the dwarves of Thelsamar take them seriously.",
    "Tunnel Rat scouts and surveyors map the dwarves' tunnels as well as their own. The mountaineers of Loch Modan suspect the kobolds know the hills better than they do, and do not enjoy the thought.",
})

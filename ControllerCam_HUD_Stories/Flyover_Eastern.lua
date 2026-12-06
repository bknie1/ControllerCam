-- Flyover_Eastern.lua
-- Thoughts about the zone below on a flight, over the Eastern Kingdoms (Flyover.lua: S.Flyover), by map number.
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
-- Each zone: seen (from the air), heard (rising from below), news (what people say goes on there), memory (your own
-- time there). A line is its text, or { text, ... } with any of:
--   side = "Alliance" | "Horde"   only for that side;
--   before = "Quest Title"        only while that quest is not handed in (as the commentary remembers titles);
--   after = "Quest Title"         only once it is;
--   quest = "Quest Title"         a memory of that quest: only once it is handed in;
--   jobs = n                      a memory: only with n or more jobs done in the zone;
--   been = true                   a memory: only once you have walked there.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Eastern") then return end

S.Flyover("Eastern", {
    -- 1416 Alterac Mountains
    [1416] = {
        seen = {
            "A violet dome sits over Dalaran on the shore of Lordamere Lake, with the mages' ruined city inside it. From this high it looks like a soap bubble.",
            "Strahnbrad still has its roofs and chimneys, and men in masks walk its street as if they paid rent there.",
            "Ogre camps dot the high slopes, each a ring of hide tents round a fire. Nobody else up here keeps a fire that big.",
        },
        heard = {
            "A yeti's roar comes up out of a cave mouth, long and hoarse, and goes on longer than any animal's breath ought to.",
            "Ogres are shouting at each other down in the snow. From this height it sounds like an argument over dinner.",
        },
        news = {
            "The mages of Dalaran shut their city under that dome to rebuild it in peace. Carters on the lake road say the work has gone on a long while with little to show.",
            "Trappers coming down from the valley at the north end of these mountains say the Frostwolf orcs and the Stormpike dwarves are still at it.",
            { "Southshore has a price on Baron Vardus, who leads Syndicate men in these mountains. Magistrate Maleb would like to see his head.", before = "Baron's Demise", side = "Alliance" },
            { "Baron Vardus is dead. Some other lord in a mask will have his men by now, I expect.", after = "Baron's Demise", side = "Alliance" },
        },
        memory = {
            { "I once carried seven signet rings, taken off Syndicate nobles in Strahnbrad, down to Southshore. Every ring had a crest on it, and none of the crests meant a thing to me.", quest = "Noble Deaths", side = "Alliance" },
            { "The cold on those passes comes back to me just looking at them. I did enough work up there to know it well.", jobs = 4 },
            { "Those passes look short from up here. On foot they went on and on.", been = true },
        },
    },

    -- 1417 Arathi Highlands
    [1417] = {
        seen = {
            "Thoradin's Wall runs down the western edge of the highlands, a grey seam stitched over hill after hill.",
            "Stromgarde's towers stand in the south-west corner of the highlands, with smoke going up from more than one part of the city.",
            "The Thandol Span crosses its gorge at the southern end of the highlands, the dwarves' bridge down to the Wetlands.",
        },
        heard = {
            "Ogres are bellowing somewhere among the rocks below. Boulderfist, I would guess, from the size of the noise.",
            "Raptors call to each other across the grass, short and sharp, like hunters keeping in touch.",
        },
        news = {
            { "Refuge Pointe has notices up against the Syndicate men in Northfold Manor, the old house in the north-west of the highlands.", side = "Alliance" },
            { "Hammerfall's orcs fight the Witherbark trolls in the south-east of the highlands and the Boulderfist ogres in the hills, and take any hand that comes through the gate.", side = "Horde" },
            { "Kobolds dig in Drywhisker Gorge, and travellers who go near the shards there hear a voice that calls itself a princess and asks to be let out.", before = "Summoning the Princess" },
            { "Since Myzrael was called up out of the shards at Drywhisker Gorge and beaten, the kobolds there have the place to themselves again.", after = "Summoning the Princess" },
        },
        memory = {
            { "I went round the stone rings down there for three keys, on the word of a voice in a crystal.", quest = "Stones of Binding" },
            { "My feet still remember how far apart everything is on those highlands. I ran enough errands across them.", jobs = 5 },
            { "When I crossed those highlands on foot, the wind came at me from every side at once.", been = true },
        },
    },

    -- 1420 Tirisfal Glades
    [1420] = {
        seen = {
            "The ruined capital of Lordaeron shows above the trees, all broken spires and an empty courtyard. The real city is underneath, out of sight.",
            "Far out in the north-east of the glades, the Scarlet Monastery stands on its height with its banners still bright red.",
            "A zeppelin rides at its tower near Brill, fat and slow, waiting for passengers to Orgrimmar or Grom'gol.",
        },
        heard = {
            "Bats are squeaking over the treetops in their hundreds, and somewhere below a darkhound answers them.",
            "A horn sounds from one of the Scarlet watch towers, thin and far off, and the crows in the dead trees lift and settle again.",
        },
        news = {
            "Scarlet crusaders in the glades burn anything that walks dead and ask no questions first. Anyone with a pale face does well to keep clear of their watch towers.",
            { "The apothecaries in Brill are working on what they call a new plague. They want murloc scales and spider venom for it, and they do not explain.", side = "Horde" },
            { "Coleman Farthing in Brill wants the Agamands put to rest. The family rose with the Scourge, and Devlin Agamand still walks the mills north of Brill.", before = "The Haunted Mills", side = "Horde" },
            { "Devlin Agamand is put to rest, and Coleman Farthing in Brill has one name fewer on his list.", after = "The Haunted Mills", side = "Horde" },
        },
        memory = {
            { "I stole pumpkins from a field in these glades for the apothecaries in Brill. Of all the jobs the dead gave me, it felt the most like an ordinary autumn.", quest = "Fields of Grief", side = "Horde" },
            { "After all the jobs I did in those glades, I stopped noticing the colour of the sky. From up here it looks wrong again.", jobs = 5 },
            { "Down on those roads the light at noon was the same as the light at dusk.", been = true },
        },
    },

    -- 1421 Silverpine Forest
    [1421] = {
        seen = {
            "Shadowfang Keep stands on its crag in the south of the forest, grey and shut, its towers higher than the pines.",
            "The Greymane Wall runs across the far south of the forest, as tall as the hills it crosses. Nothing moves along the top of it.",
            "Fenris Keep sits on its island in Lordamere Lake, with gnoll camps strung along the shore below its walls.",
        },
        heard = {
            "A howl comes up out of the pines that no wolf ever made. Another answers it, much closer to the road.",
            "Surf breaks on the western shore of the forest, and the gulls over it are the only cheerful things in sight.",
        },
        news = {
            "A pedlar who sold in Pyrewood Village swore he would never stay there past dark. He would not tell me what happens to the villagers when the moon comes up.",
            { "A deathstalker at the Sepulcher blames the worgen on Arugal, a mage of Dalaran who has shut himself up in Shadowfang Keep.", side = "Horde" },
            { "The rot hide gnolls on Fenris Isle answer to Thule Ravenclaw, and High Executor Hadrec at the Sepulcher has asked for his head.", before = "Assault on Fenris Isle", side = "Horde" },
            { "Thule Ravenclaw is gone from Fenris Isle. His gnolls still guard the island, master or none.", after = "Assault on Fenris Isle", side = "Horde" },
        },
        memory = {
            { "Somewhere down there is the path I walked with Erland, through the wolves to Rane Yorick's door.", quest = "Escorting Erland", side = "Horde" },
            { "I know which clearings in those woods to cross quickly. I learned it the slow way, one errand at a time.", jobs = 5 },
            { "It is darker under those pines than it looks from up here. I remember that much.", been = true },
        },
    },

    -- 1422 Western Plaguelands
    [1422] = {
        seen = {
            "The Bulwark stands across the road at the Tirisfal border, a fortified gate with Forsaken banners along its wall.",
            "Caer Darrow's keep stands on its island in Darrowmere Lake, its walls whole and its windows dark.",
            "Andorhal lies in ruins among the farms, its grain silos still standing over streets full of the dead.",
        },
        heard = {
            "Down below, the dead are moaning in the fields, a low sound that rises and falls and never quite stops.",
            "Hammering comes up faintly from Chillwind Camp. Somebody there is still mending things.",
        },
        news = {
            "The Barov brothers each want the family lands at Caer Darrow back. One sits at the Bulwark and the other at Chillwind Camp, and each would like the other dead.",
            "Scarlet riders come down out of Hearthglen to burn whatever they decide is unclean, and they decide quickly.",
            { "Chillwind Camp and the Bulwark both want the Scourge cauldrons on the old farms put out, and both will hire anyone who goes.", before = "Mission Accomplished!" },
            { "The cauldron keepers on all four farms are dead. The Scourge will send new ones, and the camps will send someone after them again.", after = "Mission Accomplished!" },
        },
        memory = {
            { "I went into Felstone Field once to kill its Cauldron Lord. From up here the haze over that farm looks the same as ever.", quest = "Target: Felstone Field" },
            { "I worked in those fields long enough to stop noticing the smell. It came back the moment I left.", jobs = 5 },
            { "Farm after farm down there, and I passed every one without seeing a living soul at a window.", been = true },
        },
    },

    -- 1423 Eastern Plaguelands
    [1423] = {
        seen = {
            "Light's Hope Chapel stands alone on its rise in the east, white walls in a brown country.",
            "Stratholme sits behind its walls in the north, and smoke still climbs out of it into the haze.",
            "Giant mushrooms push up through the brown air in places, big enough to roof a barn.",
        },
        heard = {
            "Plaguebats shriek in the haze below, a thin sound that sets the teeth on edge.",
            "Somewhere under the haze, chains are dragging over stone. I would rather not see what is wearing them.",
        },
        news = {
            "The Argent Dawn holds Light's Hope Chapel and takes in anybody who will fight the Scourge. A trader there said they ask about nerve before anything else.",
            { "Nathanos Blightcaller keeps a farmstead in the Eastern Plaguelands for the Dark Lady, and he hires only those he thinks worth his time.", side = "Horde" },
            { "An old hermit in a hut in the Eastern Plaguelands sets visitors to killing plague beasts before he will tell them his story.", before = "Redemption" },
            { "The old hermit in the hut is Tirion Fordring. He was a lord of Lordaeron once, and lost his lands for taking an orc's side against his own people.", after = "Redemption" },
        },
        memory = {
            { "I found Pamela's doll for her in the ruins of Darrowshire. She was a ghost, and she still wanted her doll.", quest = "Pamela's Doll" },
            { "I could find my way to Light's Hope from anywhere down there with my eyes shut, after all the work I did in that country.", jobs = 4 },
            { "That brown air got into my clothes when I went through, and the smell stayed for days.", been = true },
        },
    },

    -- 1424 Hillsbrad Foothills
    [1424] = {
        seen = {
            "Southshore's roofs crowd down to the beach, with fishing boats pulled up on the sand.",
            "Durnholde's broken walls sit on the hills east of Southshore, with masked men camped among them.",
            "Neat hedged fields spread across the lowland, with scarecrows in them and farmhands bent over the rows.",
        },
        heard = {
            "Gulls are quarrelling over the fishing boats at Southshore. The sound carries a long way over the water.",
            "A smith's hammer rings somewhere among the farms below, steady as a clock.",
        },
        news = {
            "Naga have come ashore on the Hillsbrad beaches. Fishermen on that coast go out in pairs now, when they go out at all.",
            { "Dockhands in Southshore are sure the Forsaken at Tarren Mill are brewing a new plague. They talk of a courier caught in Arathi with letters about it.", side = "Alliance" },
            { "High Executor Darthalia at Tarren Mill is gathering hands to march on the Hillsbrad farms. She means to break them field by field.", before = "Battle of Hillsbrad", side = "Horde" },
            { "Tarren Mill has made the Hillsbrad farms pay. The farmers who are left still plough, with one eye on the road to the north.", after = "Battle of Hillsbrad", side = "Horde" },
        },
        memory = {
            { "Down there is Dun Garok, where I went to fetch Deathguard Humbert's sword back for him. A dwarf hold is a hard place to search for one blade.", quest = "Humbert's Sword", side = "Horde" },
            { "So many errands between those towns. I still know which stretch of road to hurry along.", jobs = 5 },
            { "Every time I walked those lanes, somebody seemed to be watching from a doorway.", been = true },
        },
    },

    -- 1425 The Hinterlands
    [1425] = {
        seen = {
            "Aerie Peak stands up out of the forest in the west of the Hinterlands, its cliffs crowded with gryphon nests.",
            "The Vilebranch city of Jintha'Alor rises out of the trees in the south-east, step on step of grey stone.",
            "Revantusk Village sits by the sea on the eastern shore, a cluster of troll huts with smoke drifting off them.",
        },
        heard = {
            "Gryphons scream to each other round the cliffs of Aerie Peak, and the beast under me lifts its head to listen.",
            "Drums are going in the trees below, slow and heavy. The trolls are busy with something.",
        },
        news = {
            "Wildhammer riders fly over the Vilebranch towns, and the Vilebranch catch what gryphons they can. Neither side lets up.",
            { "The Revantusk trolls hold a village on the east coast against the Vilebranch, and they welcome any of the Horde who will fight beside them.", side = "Horde" },
            { "Gryphon Master Talonaxe at Aerie Peak wants Sharpbeak back. The Vilebranch keep that gryphon caged on top of Jintha'Alor.", before = "Saving Sharpbeak", side = "Alliance" },
            { "Sharpbeak is out of the cage on top of Jintha'Alor and free in the sky again. The Vilebranch are short one priestess as well.", after = "Saving Sharpbeak", side = "Alliance" },
        },
        memory = {
            { "I worked out of Revantusk Village for a while. From up here its huts are hard to tell from the rocks on that shore.", jobs = 3, side = "Horde" },
            { "Long enough in those woods and a person stops jumping at every drum. I still listen for them.", jobs = 4 },
            { "The moss under those trees is thick enough to sleep on. I remember thinking so, and thinking better of it.", been = true },
        },
    },

    -- 1437 Wetlands
    [1437] = {
        seen = {
            "Menethil Harbor's keep stands at the water's edge on the western side of the Wetlands, with ships at the quay and gulls over the masts.",
            "Grim Batol's mountain stands in the east of the Wetlands, dark and shut, with the Dragonmaw gates at its foot.",
            "Reeds, black pools and mud stretch away from the road, with crocolisks lying in the shallows like logs.",
        },
        heard = {
            "Murlocs gurgle along the shore north of Menethil, a sound like a drain that has learned to shout.",
            "A ship's bell rings at Menethil Harbor, and a long horn answers it from out at sea.",
        },
        news = {
            "Dark Iron dwarves hold Dun Modr at the north end of the Wetlands, and Ironforge keeps watch on the Thandol Span day and night because of them.",
            "The diggers at Whelgar's Excavation Site have raptors running through their trenches, and they will hire anyone with a blade to clear them out.",
            { "Captain Stoutfist's dwarves want Nek'rosh dead. He is the Dragonmaw chieftain, and his orcs in the eastern hills still fight the war their clan lost.", before = "Defeat Nek'rosh", side = "Alliance" },
            { "With Nek'rosh dead, the Dragonmaw in the eastern hills will be choosing a new chieftain. The dwarves hope they take their time over it.", after = "Defeat Nek'rosh", side = "Alliance" },
        },
        memory = {
            { "I fought the cursed crew of the wrecks off the north-east coast and brought back the first mate's snuffbox to prove it.", quest = "The Cursed Crew", side = "Alliance" },
            { "I gave up on dry boots after my first few jobs in those marshes, and on clean ones soon after.", jobs = 4 },
            { "My boots remember that road better than I do. Mud to the ankle, all the way.", been = true },
        },
    },

    -- 1432 Loch Modan
    [1432] = {
        seen = {
            "The Stonewrought Dam closes the north end of the valley, and from up here the loch behind it looks like a bowl filled to the brim.",
            "Thelsamar's roofs sit against the hillside west of the loch, with smoke from every chimney.",
            "The Farstrider Lodge stands among the pines on the eastern shore of the loch, a hunters' lodge with a long view of the water.",
        },
        heard = {
            "Picks are ringing at Ironband's dig in the south-east of the valley. The diggers there never seem to stop for meals.",
            "A trogg's screech comes up out of the southern hills, and a dwarf's whistle answers it.",
        },
        news = {
            "Chief Engineer Hinderweir is worried for the Stonewrought Dam, and in Thelsamar the talk is of Dark Iron dwarves and kegs of powder.",
            "The mountaineers in the southern guard tower fight the Stonesplinter troggs every week, and still find new burrows in the hills.",
            { "There is a wanted poster up in Thelsamar for Chok'sul, an ogre of the Mo'grosh Stronghold in the north-east of the valley.", before = "WANTED: Chok'sul", side = "Alliance" },
            { "Thelsamar has taken down its poster for Chok'sul. The rest of the Mo'grosh ogres are still up in their stronghold.", after = "WANTED: Chok'sul", side = "Alliance" },
        },
        memory = {
            { "I walked beside Miran and his shipment all the way to Ironband's dig, watching the hills the whole time.", quest = "Protecting the Shipment", side = "Alliance" },
            { "I know every bend of the shore road round that loch now. A good road, as dwarf roads go.", jobs = 4 },
            { "The water in that loch is as cold as it is clear. I found that out from the shore.", been = true },
        },
    },

    -- 1426 Dun Morogh
    [1426] = {
        seen = {
            "The road climbs out of the snowy valley to the gates of Ironforge, cut deep into the face of the mountain.",
            "Kharanos sits in its valley with smoke going up from every chimney, and the brewery roof bigger than all the rest.",
            "Ice covers the lakes of Dun Morogh, and the pines stand so thick with snow they look like tents.",
        },
        heard = {
            "A rifle cracks somewhere in the pines below, and the echo goes round the valley twice.",
            "Rams are bleating at Amberstill Ranch, and somebody is shouting at them in the broadest voice a dwarf owns.",
        },
        news = {
            "Troggs came up through the quarry at Gol'Bolar and made off with the dwarves' blasting powder. The quarrymaster wants it back before they work out what it does.",
            "Gnomes who lived through the poison still wander outside Gnomeregan, sick and out of their wits. Kharanos sends people to bring back the parts they carry.",
            { "Senir Whitebeard in Kharanos wants someone to go into Frostmane Hold and see what the trolls are planning.", before = "Frostmane Hold", side = "Alliance" },
            { "Someone went into Frostmane Hold for Senir Whitebeard and came out again. The trolls are still there, and Kharanos knows a little more about them now.", after = "Frostmane Hold", side = "Alliance" },
        },
        memory = {
            { "Down there is the Thunderbrew cellar where I swapped a barrel for the Barleybrews. I hope the Thunderbrews never found out who did it.", quest = "Bitter Rivals", side = "Alliance" },
            { "After all the work I did in this snow, I can tell dry cold from wet cold with the first breath. The wet kind is worse.", jobs = 4 },
            { "That snow came up over my boots at every step, the last time I was down there.", been = true },
        },
    },
    -- 1418 Badlands
    [1418] = {
        seen = {
            "Red rock and dry gullies as far as I can see, and not one green field among them. Kargath clings to a cliff face, a Horde fort cut into the stone.",
            "The dig by Uldaman looks like an anthill at this height, all tents and spoil heaps at the foot of the cliffs.",
            "The bones of some huge dragon lie bleached in the dust, ribs as tall as a house. The buzzards finished with it long ago.",
        },
        heard = {
            "A coyote yips somewhere in the gullies, and another answers it. Sound carries a long way over bare rock.",
            "An ogre camp is beating drums, slow and heavy, and I catch myself counting the beats.",
        },
        news = {
            "Diggers from Ironforge are at work again at Uldaman, after vaults they swear the makers built. The troggs they let out give them no peace.",
            { "The grunts at Kargath watch the pass to the Searing Gorge day and night, and won't tell a stranger what they've seen come through it.", side = "Horde" },
            { "Prospector Ironband's people are still asking after Agmond, one of their diggers who went out into the Badlands and never came back.", side = "Alliance", before = "Agmond's Fate" },
            { "Ironband's people know now what became of Agmond. Nobody at the dig talks about it much.", side = "Alliance", after = "Agmond's Fate" },
        },
        memory = {
            { "I shot buzzards over these gullies for a goblin who wanted their wings for his grill. The live ones keep well clear of me today.", quest = "Barbecued Buzzard Wings" },
            { "I put in long days down in that dust, and I keep finding red grit in the seams of my pack.", jobs = 5 },
            { "I've walked those gullies with an empty waterskin. Seen from the air, the whole country looks like one long thirst.", been = true },
        },
    },

    -- 1419 Blasted Lands
    [1419] = {
        seen = {
            "The Dark Portal stands out in the red waste, two great pillars with nothing but dust between them. It ought to look bigger than it does.",
            "Nethergarde Keep sits on the rim of the waste with every tower manned, and all of them facing the same way.",
            "Down on the red flats a boar the size of a cart is rooting in ground where nothing grows. What is it finding to eat?",
        },
        heard = {
            "Hyenas are laughing somewhere among the red rocks, and my mount climbs a little higher without being asked.",
            "A horn sounds once from the walls of Nethergarde. Out in the waste nothing answers it.",
        },
        news = {
            "A drover bound for Nethergarde swore to me the mages there have doubled their watch on the Portal this season, and won't say why.",
            { "Soldiers home from Nethergarde talk of a demon lord camped in the Tainted Scar with a host round him, and of nobody being sent to move him.", side = "Alliance" },
            { "Two elven bloodmages at the edge of the waste are paying for parts of the big boars out there. What they brew from them is their own business.", before = "A Boar's Vitality" },
            { "Hunters back from the waste swear by the bloodmages' boar draught, and pay for it in more boar.", after = "A Boar's Vitality" },
        },
        memory = {
            { "I cut jowls off snickerfang hyenas down there for the bloodmages' brews. I never asked what went in the pot with them.", quest = "Snickerfang Jowls" },
            { "I spent enough days in that red dust to stop noticing the smell. It came back the first time I washed.", jobs = 4 },
            { "That ground gave off heat all night, long after the sun was down. I can almost feel it on my face again.", been = true },
        },
    },

    -- 1427 Searing Gorge
    [1427] = {
        seen = {
            "The Cauldron lies open in the middle of the gorge, a great pit with smoke rising out of it and small dark shapes moving at the bottom.",
            "Blackrock Mountain fills the sky beyond the gorge, and the black ground under it shows orange through every crack.",
            "Thorium Point clings to the rim, a few roofs and a forge fire. It's the only light in the gorge that anyone lit on purpose.",
        },
        heard = {
            "A smith is beating iron down in the pit, slow and dull, and has been since we crossed the rim.",
            "A deep grinding comes up out of the ash, stone on stone. The golems at Grimesilt must still be walking.",
        },
        news = {
            "Smiths of the Thorium Brotherhood will take on an outsider at Thorium Point, I hear, as long as the outsider brings ore and keeps quiet.",
            { "The board at Thorium Point is still offering coin to whoever will thin out the Dark Iron crews working the gorge.", before = "JOB OPPORTUNITY: Culling the Competition" },
            { "Somebody has collected on the notice at Thorium Point. The smiths there talked of little else when the last ore cart came in.", after = "JOB OPPORTUNITY: Culling the Competition" },
            { "Dwarves in Ironforge call the Searing Gorge Dark Iron country now, and the gate in the pass from Loch Modan stays locked.", side = "Alliance" },
        },
        memory = {
            { "Hansel Heavyhands had me out in this ash doing a job his own fingers were too thick for. I wonder if he ever found an apprentice.", quest = "Curse These Fat Fingers" },
            { "I worked that gorge long enough to tell the hiss of a lava crack from a snake. My boot soles never recovered.", jobs = 3 },
            { "Ash got into my teeth in that gorge, and every drink I had tasted of it.", been = true },
        },
    },

    -- 1428 Burning Steppes
    [1428] = {
        seen = {
            "Blackrock Spire stands out from the mountain's flank, black on black. A dragon circles it as easily as a pigeon round a church tower.",
            "Stones of an old dwarf city poke out of the ash below, all that is left of Thaurissan. From this high it looks like a broken dish.",
            "Blackrock orcs have camps across the slopes, walled with sharpened logs. Where did they find the timber in country like this?",
        },
        heard = {
            "A drummer in one of the orc camps beats out the same slow stroke, over and over.",
            "Something shrieks above the ash, too big for a bird. I find myself watching the sky more than the ground.",
        },
        news = {
            "A scout I shared a fire with swore the forges in Blackrock Spire never go cold. He wouldn't guess what they're making.",
            { "Horde scouts sent into the Steppes spit when the Blackrock come up in talk. Thrall's orcs and these have no love left for each other.", side = "Horde" },
            { "Helendis Riverhorn at Morgan's Vigil is still asking for help against the black dragonkin. The Vigil's people think the dragons are behind more than raids.", side = "Alliance", before = "Dragonkin Menace" },
            { "Morgan's Vigil has sent word about the dragonkin down to the magistrate in Lakeshire. Nobody at the Vigil will say what the word was.", side = "Alliance", after = "Dragonkin Menace" },
        },
        memory = {
            { "I went among the black whelps for Tinkee Steamboil at Flame Crest. From the air they look like sparks blown off a fire.", quest = "Broodling Essence" },
            { "I've done enough jobs in that ash to know which cracks glow and which only look as if they do.", jobs = 4 },
            { "I've walked under that mountain, looking up at the spire the whole way as if it might come down on me.", been = true },
        },
    },

    -- 1429 Elwynn Forest
    [1429] = {
        seen = {
            "Crystal Lake lies round and bright among the oaks. The whole forest looks too tidy ever to have burned.",
            "The Tower of Azora stands up out of the trees east of Goldshire. Whoever lives in it has nearly as good a view as I do.",
            "Stormwind's white walls stand at the forest's edge, and the road to the gate is busy with carts.",
        },
        heard = {
            "A cowbell from one of the farms, and a dog telling a carter off. Elwynn sounds like any farm country on a quiet afternoon.",
            "The bell of Northshire Abbey comes up on the wind, very faint.",
        },
        news = {
            "Riverpaw gnolls have been raiding farms along the river near the Westfall border, and the farmers there sleep with a pitchfork by the door.",
            { "The poster for Hogger hangs at Westbrook Garrison, curling at the corners. The guards talk about that gnoll the way farmers talk about a bad winter.", side = "Alliance" },
            { "Marshal Dughan in Goldshire still wants someone to go and see how many kobolds are down the Jasperlode Mine.", side = "Alliance", before = "The Jasperlode Mine" },
            { "Marshal Dughan has his count of the Jasperlode now. The miners who used to work it drink at the Lion's Pride and talk about going back.", side = "Alliance", after = "The Jasperlode Mine" },
        },
        memory = {
            { "Milly Osworth at Northshire sent me for her grapes, in a vineyard full of thieves in red masks. The abbey looks very small from here.", quest = "Milly's Harvest" },
            { "I ran a good many errands down there, between Goldshire and the farms. I could walk those lanes in the dark.", jobs = 6 },
            { "I've sat in the Lion's Pride in Goldshire with my boots off by the fire. I can almost pick out its chimney.", side = "Alliance", been = true },
        },
    },

    -- 1430 Deadwind Pass
    [1430] = {
        seen = {
            "Karazhan stands alone in the pass, tall and dark, without smoke from a single chimney. I watch its windows anyway.",
            "The trees below have no leaves at all, and the road winds between them like a dropped thread.",
            "Scarecrow things hang from the trees at the crossroads. From this height they look like people waiting to be let in.",
        },
        heard = {
            "I hear nothing from the pass at all, only my mount's wings. Even the wind drops at the edge of it.",
            "Ogres are shouting at each other somewhere in the rocks. I can't make out the words, only the temper.",
        },
        news = {
            "A carter in Darkshire told me he won't take the pass road any more, not since riders in black were seen at the Duskwood end of it.",
            "An old traders' camp stands empty in the pass. Darkshire folk tell how the people who kept it went poking about the tower and were never the same.",
            { "The orcs at Stonard won't scout past the mouth of the pass. Medivh brought the Horde into this world, and none of them want to meet what's left of him.", side = "Horde" },
            { "A watchman in Darkshire told me the Night Watch keeps one lookout on the Deadwind road, with orders to run home and ring the bell if anything comes down.", side = "Alliance" },
        },
        memory = {
            { "The quiet on that road is what I remember best, more than anything I saw there.", been = true },
            { "After that pass, the first green leaves on either side of it looked like old friends.", been = true },
            { "Vultures followed me most of the way along that road, patient as undertakers.", been = true },
        },
    },

    -- 1431 Duskwood
    [1431] = {
        seen = {
            "The treetops below are near black even at midday, and Darkshire's lamps make a little ring of yellow among them.",
            "Some of the graves at Raven Hill are standing open, dark squares in the grass. I don't see anyone with a spade.",
            "Webs as wide as barn roofs sag between the trees in the deep wood. Something big has been busy in there.",
        },
        heard = {
            "A howl comes up out of the trees, longer and lower than a wolf's. Down in Darkshire somebody starts ringing a handbell.",
            "Something rattles among the gravestones in one of the old cemeteries, dry as sticks. There isn't wind enough to be doing it.",
        },
        news = {
            "The Night Watch walks Duskwood's roads in pairs now, and a pedlar told me they've started asking strangers to walk with them.",
            { "Calor of the Night Watch is still asking for blades to thin out the worgen in the woods round Darkshire.", side = "Alliance", before = "Worgen in the Woods" },
            { "The worgen have pulled back from the roads near Darkshire for now. Calor of the Night Watch won't call it a victory yet.", side = "Alliance", after = "Worgen in the Woods" },
            { "A girl at the inn in Darkshire told me Madame Eva has been reading the cards about Manor Mistmantle again. Nobody goes near the house after dark.", side = "Alliance" },
        },
        memory = {
            { "Chef Grual at the Scarlet Raven turned the wolf meat I brought him into kabobs. There are probably some on his fire right now.", quest = "Seasoned Wolf Kabobs" },
            { "I worked a good many errands under those trees, and learned to tell the hour by the lamps in Darkshire, since the sky was no help.", jobs = 5 },
            { "Walking out of that wood into plain sunlight, I squinted like a mole.", been = true },
        },
    },

    -- 1433 Redridge Mountains
    [1433] = {
        seen = {
            "Lake Everstill lies long and blue between the red hills, with Lakeshire's roofs crowded at one end of it.",
            "Stonewatch Keep sits on its crag above the lake, and the banners on it aren't Stormwind's.",
            "The hills below are all red rock and pine, with a farm here and there whose roof has fallen in.",
        },
        heard = {
            "Someone is hammering on the Lakeshire bridge, the same few strokes I'd swear I heard the last time I came over.",
            "Gnolls are barking in the hills, and a horn answers from somewhere up by the keep.",
        },
        news = {
            { "Marshal Marris in Lakeshire is still begging travellers to go up against the Blackrock orcs in the hills.", side = "Alliance", before = "Blackrock Menace" },
            { "The Blackrock have been pushed back from the roads above Lakeshire for now. Marshal Marris isn't counting on it lasting.", side = "Alliance", after = "Blackrock Menace" },
            "A ferryman on Lake Everstill told me more Blackrock come down out of the Burning Steppes every season, and fewer go back.",
            "Gnolls have driven the farmers off most of the outlying land, a carter from Lakeshire told me, and the town eats fish more days than not.",
        },
        memory = {
            { "I brought Chef Breanna in Lakeshire the meat for her goulash. Somewhere down there are the hills I hunted it in.", quest = "Redridge Goulash" },
            { "I did a long stretch of work for Lakeshire. I'd know the way to its inn door from any road in these hills.", jobs = 5 },
            { "I've walked the long bridge into Lakeshire, with the lake slapping at the stones underneath.", been = true },
        },
    },

    -- 1434 Stranglethorn Vale
    [1434] = {
        seen = {
            "The Gurubashi Arena sits open to the sky among the trees, a ring of old troll stone. It looks like a cup left out in the rain.",
            "Troll ruins break through the canopy wherever I look, stone faces staring up with moss in their eyes.",
            "A Venture Company camp has cut a raw brown patch out of the green, all stumps and smoke.",
        },
        heard = {
            "Monkeys are screaming at each other somewhere under the leaves, and further off something big is roaring at them all.",
            "A goblin is shouting over the saws and hammers of a Venture Company camp.",
        },
        news = {
            { "The Blackwater Raiders in Booty Bay are still looking for hands to take on the Bloodsail pirates along the coast.", before = "The Bloodsail Buccaneers" },
            { "The Bloodsail have been taking a beating on the coast, and the Blackwater Raiders in Booty Bay are drinking to it.", after = "The Bloodsail Buccaneers" },
            { "The grunts at Grom'gol sleep with their axes. The Bloodscalp trolls hold the ruins close by and have never liked neighbours.", side = "Horde" },
            { "The men who walked away from Colonel Kurzen keep their camp at the north end of the vale and wait on Stormwind for help that hasn't come.", side = "Alliance" },
        },
        memory = {
            { "Nesingwary's people set me a tally of tigers before they'd take me seriously. Every striped shape in the grass below catches my eye now.", quest = "Tiger Mastery" },
            { "I worked in that jungle long enough to tell a parrot from a raptor by the sound alone.", jobs = 6 },
            { "The heat under those trees never let up, and my shirt never once dried.", been = true },
        },
    },

    -- 1435 Swamp of Sorrows
    [1435] = {
        seen = {
            "Stonard sits low in the mud, its smoke hanging over the reeds and going nowhere.",
            "The Pool of Tears lies flat and dark in the middle of the swamp, ringed with broken troll stonework.",
            "Logs lie along the muddy banks, and every so often one of them opens its jaws.",
        },
        heard = {
            "Thousands of frogs are croaking below, and under them I can hear the mud shift and suck.",
            "A war drum sounds from Stonard, slow and dull in the wet air.",
        },
        news = {
            { "A man named Galen Goodward is stuck in a cage at the Fallow Sanctuary, a bargeman told me, waiting for somebody to walk him out.", before = "Galen's Escape" },
            { "Galen Goodward got out of the Fallow Sanctuary in one piece. The swamp folk can't work out how he got himself in.", after = "Galen's Escape" },
            { "Fel'zerul at Stonard keeps on at anyone who'll listen about the Atal'ai priests under the Pool of Tears.", side = "Horde" },
            "Soldiers bound for Nethergarde march through here in the rain, and the orcs at Stonard watch them pass from the walls without a word.",
        },
        memory = {
            { "Fel'zerul sent me out to the Pool of Tears after Atal'ai relics. I can see the water from here, and it hasn't moved since.", quest = "Pool of Tears" },
            { "I worked that swamp long enough to give up slapping at the flies. They never gave up biting.", jobs = 4 },
            { "I've walked those channels. The water was warmer than it had any right to be.", been = true },
        },
    },

    -- 1436 Westfall
    [1436] = {
        seen = {
            "The Westfall Lighthouse stands white at the edge of the sea, and the fields run up to it with nobody working them.",
            "Sentinel Hill's tower stands alone on its rise, with tents crowded round its foot.",
            "Dust blows off the Dust Plains where nothing grows, and coyotes trot across them as if they owned the place.",
        },
        heard = {
            "Windmill sails creak over the empty farms, going round and round with nobody left to grind.",
            "Something clanks and whirrs in the fields, regular as a clock. One of the old harvest machines is working a crop nobody will reap.",
        },
        news = {
            { "Gryan Stoutmantle at Sentinel Hill is still asking every traveller to stand with the People's Militia against the Defias.", side = "Alliance", before = "The People's Militia" },
            { "The militia at Sentinel Hill have the Defias on the back foot in the hills, or so Gryan Stoutmantle tells anyone who'll listen.", side = "Alliance", after = "The People's Militia" },
            "Fishermen at Longshore swear they've seen Defias boats putting in along the coast by night.",
            "Gnolls have moved into the hills, and the farmers who stayed now bar their doors against two kinds of thief.",
        },
        memory = {
            { "I hunted across these fields for the makings of a farm stew. Somewhere down there a pot is probably on the fire.", quest = "Westfall Stew" },
            { "I did a good deal of work in those fields. I can pick out every farm I walked into, and most of them are empty now.", jobs = 6 },
            { "I've walked that coast road with the sea on one side and the empty farms on the other.", been = true },
        },
    },
})

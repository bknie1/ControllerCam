-- Flyover_Kalimdor.lua
-- Thoughts about the zone below on a flight, over Kalimdor (Flyover.lua: S.Flyover), by map number.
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
if not S.Wants("Kalimdor") then return end

S.Flyover("Kalimdor", {
    -- 1438 Teldrassil
    [1438] = {
        seen = {
            "The trunk drops away into the sea further than I can follow it, and the whole forest sits on top like moss on a stump.",
            "Lake Al'Ameth shines in the middle of the canopy, a real lake held up in the branches of one tree.",
            "Rut'theran is a few roofs among the roots, and the Auberdine boat tied up below looks no bigger than a leaf.",
        },
        heard = {
            "Owls in the boughs, and far underneath them the sea working at the roots.",
            "A nightsaber calling somewhere down in the glades, low and rough, and another one answering it.",
        },
        news = {
            "Druids from Dolanaar have been taking water from one moonwell after another across Teldrassil, and they don't say what they are testing it for.",
            "Grell in the woods around Shadowglen carry a sickly green moss about with them, a sentinel told me, and the druids want every scrap of it.",
            { "At Dolanaar the talk is of Ursal the Mauler, a Gnarlpine brute the druids want gone before the rest of his tribe sours any further.", before = "Ursal the Mauler" },
            { "Ursal the Mauler is dead, the sentinels at Dolanaar tell anyone passing. Nobody there pretends the Gnarlpine are cured.", after = "Ursal the Mauler" },
        },
        memory = {
            { "I culled young nightsabers and thistle boars in Shadowglen once, at a conservator's asking. The brush was thick with them.", quest = "The Balance of Nature", side = "Alliance" },
            { "I ran a good many errands up and down that canopy for the people of Dolanaar. I can pick out the roads I wore down from here.", jobs = 5, side = "Alliance" },
            { "I have walked those glades. They look tidier from the air than they did with my own feet in the moss.", been = true, side = "Alliance" },
        },
    },

    -- 1439 Darkshore
    [1439] = {
        seen = {
            "The coast runs on and on below, grey water on one side and black pines on the other, with broken elven stone along the edge.",
            "Auberdine's long pier pokes out into the fog, and a boat for Teldrassil or Menethil is nearly always tied at the end of it.",
            "A huge blade stands point down in the hills at the Master's Glaive, taller than the trees around it.",
        },
        heard = {
            "Gulls over the shingle, and the tide coming in slow under the fog.",
            "A bear roaring in the pines with more rage in it than any bear needs, then a second one taking it up.",
        },
        news = {
            "Dwarves from Ironforge are digging in the Darkshore hills for old elven things, and the elves watch every spadeful go.",
            { "There's a poster up in Auberdine with a murloc's name on it, Murkdeep, and more coin on offer than any murloc should be worth.", side = "Alliance" },
            { "Thundris Windweaver at Auberdine wants to know what has turned the Blackwood furbolg, and the furbolg are in no mood to tell him.", side = "Alliance", before = "The Blackwood Corrupted" },
            { "Auberdine has it that a demon was fouling the Blackwood food stores, and somebody finally drew it out into the open. The furbolg are no gentler yet.", side = "Alliance", after = "The Blackwood Corrupted" },
        },
        memory = {
            { "I hauled sea-creature bones off a Darkshore beach once for a scholar in Auberdine. The smell stayed in my gloves for days.", quest = "Washed Ashore", side = "Alliance" },
            { "I worked a long stretch of that coast on foot, up and down from Auberdine, and I had fog for company the whole way.", jobs = 6 },
            { "I've walked Darkshore. It is gloomier from the ground, where the pines close over the road and the sea goes out of sight.", been = true },
        },
    },

    -- 1440 Ashenvale
    [1440] = {
        seen = {
            "Violet shade under the canopy, so thick that I lose the road for long stretches and find it again at a bridge.",
            "Smoke over the Warsong camp, and a raw brown gap in the green where the trees have come down.",
            "Trees bigger than towers, the crowns of the oldest standing clear of the rest like islands.",
        },
        heard = {
            "Axes, faint and steady, and now and then the long crack of a trunk going over.",
            "A horn from one of the camps, and a second one further off, answering it.",
        },
        news = {
            "The druids at Raynewood Retreat have gone strange, travellers on the forest road tell me, and nobody stops there any more.",
            { "Sentinels at Astranaar count the stumps around the Warsong camp every month, and the number only goes one way.", side = "Alliance" },
            { "Grunts at Splintertree say Torek is gathering a band to hit the elves at Silverwing Outpost.", side = "Horde", before = "Torek's Assault" },
            { "A runner at Splintertree swore Torek's raid on Silverwing Outpost went through. The sentinels have not stopped shooting at the loggers for it.", side = "Horde", after = "Torek's Assault" },
        },
        memory = {
            { "I went down to the Zoram Strand once to deal with the naga for the sentinels. The sand got into everything for a week.", quest = "The Zoram Strand", side = "Alliance" },
            { "I worked those woods long enough to learn which glades the sentinels watch and which ones the satyrs keep.", jobs = 7 },
            { "I've walked under those trees. Down there it feels like being indoors, and it smells of bark and lake water.", been = true },
        },
    },

    -- 1442 Stonetalon Mountains
    [1442] = {
        seen = {
            "Windshear Crag is stumps from the ridge down, and the company's saw-machines pick their way among them like herons in a pond.",
            "The Charred Vale is black from end to end, every trunk in it burnt down to a pole.",
            "Stonetalon Peak stands over all of it with green trees on its shoulders, the only slopes the saws haven't reached.",
        },
        heard = {
            "A saw biting into wood somewhere below, then a goblin shouting over it.",
            "Wind over bare rock, and harpies shrieking from the cliffs above the burned valley.",
        },
        news = {
            "The Venture Company pays its loggers by the cartload, a drover told me, so nobody up there stops work for the dark.",
            { "Keeper Albagorm on Stonetalon Peak wants the Charred Vale won back from the harpies, the sentinels there say.", side = "Alliance" },
            { "Seereth Stonebreak wants the company's loggers driven back off the Stonetalon slopes, and asks anyone with an axe of their own.", side = "Horde", before = "Goblin Invaders" },
            { "A good few of the company's loggers went down to Horde blades this season, I'm told. The saws in Stonetalon run on regardless.", side = "Horde", after = "Goblin Invaders" },
        },
        memory = {
            { "I took the plans for the Super Reaper 6000 off the company's operators once, for a goblin who wanted them more than they did.", quest = "Super Reaper 6000" },
            { "I did enough work in these mountains to know the paths between the camps by their switchbacks.", jobs = 4 },
            { "I've climbed those paths. The air thins on the way up, and there are stumps nearly all the way to the top.", been = true },
        },
    },

    -- 1447 Azshara
    [1447] = {
        seen = {
            "Red and gold woods over the whole coast, and white columns standing in the bays with the surf breaking round their feet.",
            "In the clear water off the headlands I can make out the lines of streets running away under the sea.",
            "The Bay of Storms lies slate grey under the cliffs, with broken towers standing up out of it.",
        },
        heard = {
            "Surf on rock all along the cliffs, and under it something like singing that stops when I try to listen.",
            "A wind through red leaves that sounds like rain, though the sky is clear.",
        },
        news = {
            "Naga come up out of the Bay of Storms in bigger numbers every season, a fisher from Ratchet told me.",
            "An old demon hunter called Loramus lives on his own somewhere in Azshara, by a trader's account, and won't say what he is waiting for.",
            { "The Horde keeps a small camp at Valormok, and the grunts posted there talk about it as a punishment.", side = "Horde" },
            { "The sentinels at Talrendis Point are a long way from anyone, and the satyrs in the woods around them know it.", side = "Alliance" },
        },
        memory = {
            { "I did a job for a goblin called Kim'jael out here once. He talked about his equipment the way other people talk about their children.", quest = "Kim'jael Indeed!" },
            { "I did enough work on this coast to stop admiring the leaves and start watching what moves under them.", jobs = 3 },
            { "I've walked these woods. Close up every leaf is red or gold, and the quiet is strange after anywhere else.", been = true },
        },
    },

    -- 1448 Felwood
    [1448] = {
        seen = {
            "Green pools steaming in the clearings, and trees with their bark gone grey and wet.",
            "The craters in Shatter Scar Vale glow from inside, and great shapes of burning rock stand about in them.",
            "Jaedenar's dark stones among the trees, with robed figures moving between them.",
        },
        heard = {
            "Something bubbling below, a great deal of it, like a kitchen left to burn.",
            "Howling from the Deadwood camps, and nothing else in the wood answering it.",
        },
        news = {
            "The druids at the Emerald Sanctuary take in sick plants from all over Felwood and try to cleanse them, a songflower at a time.",
            { "Bloodvenom Post sits right below the green falls it was named for, and nobody posted there drinks from them.", side = "Horde" },
            { "Greta Mosshoof at the Emerald Sanctuary wants the cult in Jaedenar broken before it spreads any further.", before = "A Final Blow" },
            { "The cult in Jaedenar has had a hard season, by the talk at the Emerald Sanctuary. Nobody there thinks it is finished.", after = "A Final Blow" },
        },
        memory = {
            { "A Timbermaw furbolg had me cut down Deadwood once, to prove I meant his own tribe no harm.", quest = "Timbermaw Ally" },
            { "I worked Felwood long enough to stop flinching at the green water, if not to like it.", jobs = 5 },
            { "I've gone through there with a cloth over my mouth. From the air at least I can't smell it.", been = true },
        },
    },

    -- 1450 Moonglade
    [1450] = {
        seen = {
            "Nighthaven's roofs run round the edge of a still lake, tauren lodges and elven arbours side by side.",
            "Old trees close round the Shrine of Remulos, and nothing near it seems to be in any hurry.",
            "Mountains stand round the glade on every side, and the snow on them stops well short of the lake.",
        },
        heard = {
            "Not much. A pole knocking against a boat, and somebody below talking low, as if in a library.",
            "An owl, then a long gap, then the same owl again.",
        },
        news = {
            "The Cenarion Circle has people out in Silithus now, a druid at Nighthaven said, and wants more who can hold a blade.",
            "Keeper Remulos talks of a sickness spreading in the Dream, the druids at Nighthaven tell me, and asks after the green dragons.",
            "The Timbermaw hold the tunnel between Felwood and the glade, and the druids at Nighthaven are content to let the furbolg decide who comes through.",
            { "Tauren back from Nighthaven talk of it in Thunder Bluff as the quietest place they ever slept.", side = "Horde" },
        },
        memory = {
            { "The first time I came here it was on my trainer's word, to learn something I could not have learned at home.", quest = "Moonglade" },
            { "I ran a few errands round that lake once. Even the errands there are quiet.", jobs = 3 },
            { "I've stood by that lake at night and heard nothing at all, which I had not thought possible.", been = true },
        },
    },

    -- 1452 Winterspring
    [1452] = {
        seen = {
            "Snow on everything, and white steam rising off the hot springs between the pines.",
            "Everlook's fences and roofs sit where the snow roads meet, with smoke going straight up from every chimney.",
            "Pine slopes and white valleys, and here and there the dark mouth of a yeti cave in a hillside.",
        },
        heard = {
            "A yeti roaring somewhere in the hills, and the echo coming back twice.",
            "Snow sliding off a branch, and a long way off, a furbolg howl.",
        },
        news = {
            "There's a goblin in Everlook paying good coin for yeti fur, the trappers tell me, and nobody can get out of them what it's for.",
            "Trappers keep clear of the ice caves at Mazthoril. Blue dragons lair there with their servants, a guide in Everlook told me.",
            { "Donova Snowden at the hot springs says somebody is feeding the Winterfall furbolg a brew that turns them savage, and their high chief is in on it.", before = "High Chief Winterfall" },
            { "High Chief Winterfall is dead, Donova Snowden tells travellers at the springs. The brew is another matter.", after = "High Chief Winterfall" },
        },
        memory = {
            { "I once tramped these hills after yeti fur for a goblin in Everlook. My fingers took a day to thaw.", quest = "Are We There, Yeti?" },
            { "I worked up there long enough to know that a seat by Everlook's fire is worth whatever the goblins charge for it.", jobs = 5 },
            { "I've walked through that snow. The cold came up through my boots long before it got through my coat.", been = true },
        },
    },

    -- 1443 Desolace
    [1443] = {
        seen = {
            "The Kodo Graveyard lies below, ribs standing up out of the grey dust like fences of white bone.",
            "Centaur camps show as rings of hide tents on the grey ground, with smoke going up from every one.",
            "Nijel's Point clings to the hills at the north end of Desolace, a wall and a few roofs above all that grey.",
        },
        heard = {
            "Hooves, a great many of them, and a war cry the wind breaks up before it reaches me.",
            "A kodo bellowing somewhere below, long and low, with nothing answering.",
        },
        news = {
            { "Burning Blade orcs hold Thunder Axe Fortress, the runners at Shadowprey tell me, and they keep company with demons there.", side = "Horde" },
            { "A dwarf outfit called Reclaimers Inc. is digging about in Desolace for anything worth carting home.", side = "Alliance" },
            { "Both sides post a bounty on Desolace's centaur, a caravan guard told me, and pay for it by the ear.", before = "Centaur Bounty" },
            { "The centaur bounty in Desolace has been paid out more than once lately, and the clans have noticed who is collecting.", after = "Centaur Bounty" },
        },
        memory = {
            { "I once walked old kodo out of the graveyard for a goblin called Smeed, one slow beast at a time.", quest = "Kodo Roundup" },
            { "I spent long enough in Desolace that the grey stopped looking grey. It all turns to shades of brown after a while.", jobs = 6 },
            { "I've crossed Desolace on foot, and the dust stayed in my food for days afterwards.", been = true },
        },
    },

    -- 1412 Mulgore
    [1412] = {
        seen = {
            "Thunder Bluff's mesas stand up out of the grass, rope bridges strung between them and lodges along the tops.",
            "Bloodhoof Village spreads round its fires in the middle of the plain, with kodo grazing right up to the tents.",
            "Kodo cross the Golden Plains in long lines, unhurried, the calves walking in the middle.",
        },
        heard = {
            "Drums from Bloodhoof Village, slow enough to walk to, and kodo lowing somewhere under them.",
            "Ore carts rattling at the goblin mine, the sound carrying a long way over the grass.",
        },
        news = {
            "Gnolls of the Palemane tribe hold the rock named after them, and herders in Mulgore keep their kodo well away from it.",
            { "Baine Bloodhoof wants to know what the dwarves at the Bael'dun dig are after. So does most of Mulgore.", side = "Horde" },
            { "Morin Cloudstalker at Bloodhoof Village wants the foreman at the goblin mine dealt with. Fizsprocket, the braves call him.", side = "Horde", before = "Supervisor Fizsprocket" },
            { "The braves at Bloodhoof Village say Fizsprocket is dead. Some other goblin will have his job by now, I would bet.", side = "Horde", after = "Supervisor Fizsprocket" },
        },
        memory = {
            { "I went after the Bristleback quillboar for the Rite of Strength once, near Camp Narache. I remember the thorns better than the fight.", quest = "Rite of Strength", side = "Horde" },
            { "I worked my way across most of Mulgore once, from the wells to the mine. The whole of it fits under one wing from here.", jobs = 6, side = "Horde" },
            { "I've walked that grass. It comes up to the knee in places and smells sweet after rain.", been = true, side = "Horde" },
        },
    },
    -- 1411 Durotar
    [1411] = {
        seen = {
            "Orgrimmar is a city sunk in a canyon, and a zeppelin tower stands outside its walls.",
            "Razor Hill bristles with spikes even from this height, and its watchtowers throw long shadows across the road.",
            "The Southfury River marks the edge of Durotar. On the far bank the red rock gives way to the yellow grass of the Barrens.",
        },
        heard = {
            "A boar squeals somewhere in the thorn scrub, then goes quiet. Someone down there has their supper.",
            "A grunt's voice comes up from the road below, telling somebody to march faster.",
        },
        news = {
            "A sailor in Ratchet swore the Kul Tiras marines in Tiragarde Keep still drill on their beach every morning, for an admiral who is dead.",
            { "Grunts at Razor Hill grumble that the Burning Blade still hold Skull Rock, a short walk from Orgrimmar's own gate.", side = "Horde" },
            { "Talk in Sen'jin Village is that Zalazane still holds the Echo Isles, and every troll he hexes out there forgets their own name.", side = "Horde", before = "Zalazane" },
            { "Zalazane is dead, and Sen'jin Village drank to it. The Darkspear still haven't taken back the Echo Isles.", side = "Horde", after = "Zalazane" },
        },
        memory = {
            { "Down in the Valley of Trials is the cave where I took a medallion off a Burning Blade cultist. It was darker in there than I liked.", quest = "Burning Blade Medallion", side = "Horde" },
            { "I did a good few jobs down there once. From up here the whole of Durotar looks smaller than it felt on foot.", jobs = 4, side = "Horde" },
            { "I've walked those red roads. Up here I can't feel the heat coming off the rock, and I don't miss it.", been = true, side = "Horde" },
        },
    },

    -- 1413 The Barrens
    [1413] = {
        seen = {
            "The Crossroads sits where the four roads meet, and the caravans on them look no bigger than beetles.",
            "Here and there a patch of deep green breaks up the yellow grass. Those are the oases, each with a pool that flashes in the sun.",
            "Kodo herds move across the plain in long slow lines, with a haze of dust hanging behind them.",
        },
        heard = {
            "A zhevra barks somewhere in the grass. It sounds like a dog with a bad cold.",
            "Wagon wheels creak on the road below, and a driver curses his kodo for stopping to graze.",
        },
        news = {
            "Caravan drivers in Ratchet complain that the Kolkar centaur will raid anything on the Barrens roads that moves slower than a horse.",
            "A herder watering kodo at the Lushwater Oasis said the druids in the Wailing Caverns have gone strange, and call themselves the Druids of the Fang now.",
            { "Mankrik still asks every traveller through the Crossroads about his wife, who went missing in a fight and never came back to camp.", side = "Horde", before = "Lost in Battle" },
            { "Mankrik has stopped asking after his wife. The Crossroads folk leave him to himself now.", side = "Horde", after = "Lost in Battle" },
        },
        memory = {
            { "Out on that grass I broke up Kolkar raids for the Crossroads once. The Kolkar seemed a lot bigger when they were charging at me.", quest = "Disrupt the Attacks", side = "Horde" },
            { "I did enough jobs in the Barrens to wear a pair of boots thin. It still looks like a long walk.", jobs = 5 },
            { "I've walked the Barrens. I can still taste the dust, and now I can see how much of it there is.", been = true },
        },
    },

    -- 1441 Thousand Needles
    [1441] = {
        seen = {
            "The rope bridges at Freewind Post look like threads strung between the pillar tops.",
            "Galak centaur camps sit at the feet of the pillars, their tents the colour of the canyon dust.",
            "At the low end of the canyon the Shimmering Flats glare white, with a racetrack scratched into the salt.",
        },
        heard = {
            "Wind whistles between the pillars, and the rope bridges creak along with it.",
            "A racing engine screams across the salt flats, then coughs and goes quiet.",
        },
        news = {
            "A mechanic in Ratchet said the gnome and goblin racing teams on the Shimmering Flats are both short of parts, and each blames the other.",
            { "Hunters at Freewind Post claim the Grimtotem keep prisoners up on Darkcloud Pinnacle.", side = "Horde" },
            { "Freewind Post wants the Galak centaur pushed back from the foot of its pillars. Nobody up top sleeps well while they ride below.", side = "Horde", before = "Pacify the Centaur" },
            { "The Galak have kept clear of Freewind Post since they were last driven back. The lift keepers there sound almost bored.", side = "Horde", after = "Pacify the Centaur" },
        },
        memory = {
            { "I picked bits of wrecked rocket car off those flats for the racers once. The salt was in my boots for weeks.", quest = "Rocket Car Parts" },
            { "I worked a few jobs between those pillars, and I never once got used to the drops.", jobs = 4 },
            { "I've stood on the canyon floor down there with the pillars towering over me, craning my neck to see the bridges.", been = true },
        },
    },

    -- 1444 Feralas
    [1444] = {
        seen = {
            "The Twin Colossals stick up out of the canopy like two fists of rock, with whole woods growing on their tops.",
            "Feathermoon Stronghold sits on its island off the coast, white stone ringed by surf.",
            "The pale walls of Dire Maul show between the trees, far too grand for the ogres living in them now.",
        },
        heard = {
            "Rain drums on the leaves below, loud enough to hear over the wind.",
            "A yeti roars somewhere under the canopy, and every bird in that stretch of forest goes up at once.",
        },
        news = {
            "Traders on the Feralas roads travel in groups now. The Gordunni ogres out of Dire Maul pick off anyone alone.",
            { "Sentinels at Feathermoon say naga keep coming up out of the drowned ruins near their island.", side = "Alliance" },
            { "The Gordunni camps near Camp Mojache keep growing, and the tauren there want them cut down before the ogres try the camp itself.", side = "Horde", before = "The Ogres of Feralas" },
            { "Fewer Gordunni come round Camp Mojache since the last push against them. The tauren still double the watch at night.", side = "Horde", after = "The Ogres of Feralas" },
        },
        memory = {
            { "I hunted Woodpaw gnolls somewhere under those trees once. They yapped to each other the whole time, which helped me find them.", quest = "War on the Woodpaw", side = "Horde" },
            { "I did a few jobs in that forest, and I don't think my pack was dry once the whole time.", jobs = 4 },
            { "I've walked under those trees, where the light comes down green. Up here it's plain sunlight.", been = true },
        },
    },

    -- 1445 Dustwallow Marsh
    [1445] = {
        seen = {
            "Theramore's white towers stand on their rock off the coast, with ships riding at anchor in the harbour.",
            "Mist lies over the marsh in grey sheets, with dead trees poking up through it.",
            "Brackenwall Village squats in the north of the marsh, a cluster of ogre huts in the mud.",
        },
        heard = {
            "The frogs in the reeds below never stop. Even at this height there's no getting away from them.",
            "A crocolisk slides into the water below with a splash loud enough to carry this high.",
        },
        news = {
            "Marsh guides won't go near the caves at the south end of Dustwallow. The mother of the black brood lairs in there, and her name is Onyxia.",
            { "Soldiers in Theramore say Lady Proudmoore still sends letters to Orgrimmar to keep the peace, and some of the garrison grumble about it.", side = "Alliance" },
            { "The ogres at Brackenwall want someone to smash the black dragon eggs in the Wyrmbog before they hatch.", side = "Horde", before = "The Brood of Onyxia" },
            { "Brackenwall's ogres still laugh about the eggs smashed in the Wyrmbog. The dragons have been in a foul temper since.", side = "Horde", after = "The Brood of Onyxia" },
        },
        memory = {
            { "Somewhere in that bog I kept Stinky Ignatz alive while he gathered his bogbean. I've smelled worse marshes, but not many.", quest = "Stinky's Escape" },
            { "I did my share of jobs in that marsh. Most of what I remember is mud and the hum of the flies.", jobs = 4 },
            { "I've waded through that marsh. The smell doesn't reach this high, and I'm glad of it.", been = true },
        },
    },

    -- 1446 Tanaris
    [1446] = {
        seen = {
            "Gadgetzan sits alone in the dunes, a walled town with the only straight lines for miles.",
            "Zul'Farrak's walls rise out of the sand in the north of Tanaris, with nothing living near them that I can see.",
            "The sea along the Tanaris coast is a hard blue after all that sand, and Steamwheedle Port has ships tied up at its jetty.",
        },
        heard = {
            "A goblin down in Gadgetzan is haggling at the top of his lungs, and I can hear most of it.",
            "Nothing comes up from the dunes but the hiss of wind over sand.",
        },
        news = {
            "The water company in Gadgetzan pays by the pouch for any water taken back off the Wastewander bandits.",
            "A sailor at Steamwheedle Port swore the Southsea pirates at Lost Rigger Cove have been taking goblin ships off the coast again.",
            { "Gadgetzan offers good coin to anyone who will take on the Wastewander bandits. The goblins want their wells back.", before = "Wastewander Justice" },
            { "The Wastewander have been driven back from Gadgetzan's doorstep, and the town's water sellers are close to cheerful.", after = "Wastewander Justice" },
        },
        memory = {
            { "Down at Lost Rigger Cove I collected pirate hats once, and none of the pirates gave theirs up quietly.", quest = "Pirate Hats Ahoy!" },
            { "I did enough jobs in Tanaris to learn what a full waterskin is worth there.", jobs = 4 },
            { "I've crossed those dunes on foot. Just looking at them makes my throat go dry.", been = true },
        },
    },

    -- 1449 Un'Goro Crater
    [1449] = {
        seen = {
            "The crater opens below like a green bowl, with steam drifting off the jungle.",
            "Fire Plume Ridge smokes in the middle of the crater, ringed with lava.",
            "One of the crystal pylons catches the light down there, standing out of the jungle like a spike of glass. Who set it there?",
        },
        heard = {
            "A devilsaur roars down in the ferns, and the birds on the crater wall go quiet.",
            "Trees snap somewhere under the canopy as something very large pushes its way through.",
        },
        news = {
            "Explorers at Marshal's Refuge reckon the insects in the Slithering Scar, in the south of the crater, are breeding faster than anyone can count.",
            "A gnome at Marshal's Refuge swore the ground shakes a little more each season, and the plume in the middle smokes thicker.",
            { "Someone at Marshal's Refuge pays for the coloured crystals that lie about the crater floor, to see what the pylons make of them.", before = "Crystals of Power" },
            { "Marshal's Refuge has crystals enough now, and the explorers there spend their evenings arguing about the pylons.", after = "Crystals of Power" },
        },
        memory = {
            { "I hunted pterrordax in that crater once. Sitting up here in their sky, I keep an eye out.", quest = "Beware of Pterrordax" },
            { "I did a few jobs down in the crater. I still listen for heavy footsteps whenever a wood goes quiet.", jobs = 4 },
            { "I've been down in that crater. Up here I can breathe without the steam filling my mouth.", been = true },
        },
    },

    -- 1451 Silithus
    [1451] = {
        seen = {
            "Cenarion Hold is a ring of walls in the sand, and around it the hives stand up like hills.",
            "From above, the hives are pocked with holes, and insects crawl in and out like ants round a dropped crust.",
            "A great wall runs across the south of Silithus, with a gate in it bigger than any city's. Who builds a door that size and then seals it?",
        },
        heard = {
            "The drone of the hives reaches even up here, low and steady under the wind.",
            "Something big moves under the sand below, with a sound like grinding teeth.",
        },
        news = {
            "Travellers at Cenarion Hold count more Twilight's Hammer cultists come into Silithus every month, and none of them seem to leave.",
            "A goblin carter in Gadgetzan said he won't take a wagon into Silithus now unless the Hold sends riders to meet him.",
            { "Cenarion Hold can barely get its supplies through. The druids pay anyone willing to clear the beasts off the road.", before = "Securing the Supply Lines" },
            { "Supplies are getting through to Cenarion Hold again, for now, and the druids there have stopped counting every waterskin.", after = "Securing the Supply Lines" },
        },
        memory = {
            { "I looked into the Twilight's Hammer for Cenarion Hold once. I still can't make out what they want with this desert.", quest = "The Twilight Mystery" },
            { "I did a few jobs out of Cenarion Hold, and learned to sleep with one ear to the ground.", jobs = 4 },
            { "I've stood on that sand and felt it shift under my feet, with the hives humming somewhere close.", been = true },
        },
    },
})

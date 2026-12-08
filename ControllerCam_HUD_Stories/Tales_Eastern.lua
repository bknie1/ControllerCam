-- Tales_Eastern.lua
-- What a traveller is told in each zone of the Eastern Kingdoms. Each tale is told only in or over the zone it is about.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Eastern") then return end

S.Shelf("Eastern", {
    -- 1416 Alterac Mountains
    { id = "alterac_crown", title = "A Kingdom Nobody Wanted Back", at = 1416,
      "Mule drivers on the Alterac passes point out the ruined city as they go by, and each gives the same short history. There was a kingdom up here. In the Second War its king sold the passes to the Horde, and was found out.",
      "The Alliance marched in and put an end to the crown. Then, by the drivers' telling, the victors quarrelled over who should have the land, and settled it by nobody taking it. The soldiers went home. The snow stayed.",
      "Ogres sit in the capital now, with their fires in what were great halls. On a clear day, the drivers say, you can still make out the street plan from the pass above, if you would rather look at it than walk it.",
      ask = "Which ogre sleeps in the old king's hall now?" },

    { id = "alterac_valley", title = "Two Owners and Room for One", at = 1416,
      "Trappers describe a valley, high in these mountains, that has two owners and room for one. The Frostwolf orcs came first. They parted from the old Horde early on, as the trappers have it, and kept to the snow and to themselves.",
      "Then dwarves of the Stormpike clan arrived from the south, to dig for ore and for old relics of their people. Each side says the other struck first. The trappers, who sell furs to both, say only that each tells it well.",
      "Neither has given a yard since, and both hire outsiders by the season. One trapper keeps two prices for the same pelt and will not say which side pays more. He does say the wolves up there have got used to the noise.",
      ask = "Which side pays the trapper more for a pelt?" },

    { id = "alterac_toll", title = "The Politest Robbery", at = 1416,
      "This happened to a tinker on the road below Strahnbrad, or so she tells it. Four masked men stopped her cart, and the one who spoke had the voice of somebody raised with servants. He called it a toll and apologised for the hour.",
      "They took her coin and left her the pots, since no gentleman has a use for pots. Those are the Syndicate, Alterac's old nobility, robbing the roads of a kingdom they still count as theirs. She was given a receipt.",
      ask = "What was written on the receipt?" },

    -- 1417 Arathi Highlands
    { id = "arathi_strom", title = "The City with Three Landlords", at = 1417,
      "Start with the wall, a drover advised me, because everything in Arathi starts with a wall. The long one to the west is named for Thoradin, who was king here when this was the first kingdom humans ever had, and Strom its capital.",
      "The other kingdoms were born from this one and outgrew it. Strom became Stromgarde, a hard little realm of soldiers, proud of being the oldest. In the Second War its men were counted among the Alliance's best.",
      "Then it left the Alliance over some quarrel of kings, and stood alone when the bad years came. Today the city is split three ways, he says. The Syndicate holds one part and ogres another, and Stromgarde's last soldiers keep what is left.",
      "The drover's cattle graze within sight of the walls. He can tell whose day it has been by the smoke, he says. Cook fires mean the soldiers, bonfires the ogres, and none at all means the Syndicate has had the best of it.",
      ask = "How many cook fires were burning over Stromgarde last night?" },

    { id = "arathi_camps", title = "Hammerfall and the Hollow", at = 1417,
      "Two camps in the Arathi hills buy salt from the same trader, and she never calls at both on the same day. On one side is Hammerfall, which began as a prison camp for orcs taken in the Second War, and belongs to the Horde now.",
      "It is named for the old Warchief Doomhammer, who fell there, orcs say, when the camps were being broken open. Orcs keep the place the way other peoples keep a grave, she says, except that this grave has a garrison.",
      "On the other, in a fold of the hills, is Refuge Pointe, where the Alliance camps a day's ride from Stromgarde's contested city. Each camp asks her how the other is provisioned. She gives both the same answer: salted for a long stay.",
      ask = "Which of the two camps will need its salt the longer?" },

    { id = "arathi_circles", title = "Not Inside the Stones", at = 1417,
      "Arathi has rings of standing stones, four of them, and shepherds here will graze a flock right up to the edge of one and no further. Ask who raised them and you are told giants, or elves, or nobody, since they were always there.",
      "The rule is that you do not shelter inside a ring, whatever the weather. One shepherd tried it in a hailstorm and came out saying the ground had hummed under him all night, like a kettle before it boils. His dog had refused to follow him in.",
      ask = "What was humming under the ground all night?" },

    -- 1418 Badlands
    { id = "badlands_troggs", title = "What Came Up with the Spoil", at = 1418,
      "Prospectors say the Badlands were the dullest country in the world until the dwarves began digging at Uldaman. They were after the vaults of the makers. What they broke into first was a tunnel full of troggs.",
      "A trogg is a squat, heavy-browed thing, strong as a dwarf and nowhere near as bright. Not even the dwarves will guess how long they had been sealed below. They came out angry, and have turned up in dwarf tunnels across the hill country since.",
      "The diggers lost half the site and kept going, since a dwarf does not leave a hole unfinished. One old hand calls the troggs the price of knowing. He asks every traveller whether they met any on the road, and writes down the answer.",
      ask = "What does the old hand mean to do with all those answers?" },

    { id = "badlands_tenants", title = "Nobody's Country", at = 1418,
      "A water seller summed up the Badlands for me. Nobody wants the place, and everybody is camped in it. Ogres hold the gullies. Dark Iron dwarves pick over the diggings. Orcs keep a fort at Kargath, and prospectors wander between them all.",
      "And in the east, at a dry ravine called Lethlor, black dragons raise their young among the rocks. No census has been attempted. The water seller plans her route by where the buzzards are thickest, and then goes some other way.",
      ask = "Why would so many come to camp in a land with nothing in it?" },

    { id = "badlands_mule", title = "The Mule That Stopped", at = 1418,
      "They tell of a prospector whose mule stopped dead at the mouth of a gully and would not be led, pushed or bribed into it. He called it every name he knew. Then he sat down in its shade, because there was no other.",
      "Towards evening an ogre came out of that gully, scratched itself, looked at the sky and went back in. The prospector led the mule round by the long way. He is said to consult it on everything now, including the price of copper.",
      ask = "What did the mule smell at the mouth of that gully?" },

    -- 1419 Blasted Lands
    { id = "blasted_expedition", title = "Those Who Went Through", at = 1419,
      "The door in this desert has been opened twice, and it is the second time that old soldiers dwell on. At the end of the Second War the Alliance drove the Horde back here, and a wizard shut the gateway it had come by.",
      "It did not stay shut. Orcs from the far side forced the way again, came through hunting certain treasures of power, and carried them home.",
      "So an army went after them. Knights, mages, elven rangers and dwarves on gryphons all went through the door into the orcs' own world, meaning to close it from the far side. It closed. None of them came home.",
      "Stormwind is said to have raised statues to their leaders beside its gate, which is what a city does when it has no graves to tend. Whether that other world still exists is more than anyone on this side can say.",
      ask = "Is anyone on the far side still trying to find a way home?" },

    { id = "blasted_watch", title = "The Watch at Nethergarde", at = 1419,
      "Nethergarde Keep stands on the northern rim of the red desert, and its whole purpose is to look south. Mages and soldiers of Stormwind hold it. They were posted to watch the Dark Portal, and the order to stop has never come.",
      "A carter who hauls water there says the door itself gives the least trouble. Ogres hold a great rock in the middle of the waste. Further on lies a scarred valley where demons walk about in daylight, left over from one war or early for the next.",
      "The beasts are wrong too, he says, boars and scorpions grown huge on whatever is in the ground. The mages buy pieces of them and keep the reason to themselves. He unloads the barrels, waters his team and is over the rim again by dark.",
      ask = "What do the mages want with pieces of those beasts?" },

    { id = "blasted_dust", title = "Red Dust", at = 1419,
      "At the edge of the swamp, carters leaving the Blasted Lands stop and beat the red dust out of everything: boots, blankets, harness, the dog. It is the custom, and old hands will not ride beside a wagon that has skipped it.",
      "The reason given is that the door poisoned that ground, and what the ground has, the dust has. No carter can be named who actually sickened. They all beat their blankets anyway.",
      ask = "How much of a place do you carry away on your boots?" },

    -- 1420 Tirisfal Glades
    { id = "tirisfal_elves", title = "The Ones Who Would Not Stay", at = 1420,
      "Long before any king of Lordaeron, the high elves' own histories say, their exiled forebears crossed the sea and made landfall here, in the glades of Tirisfal. They built homes and meant to stay. They did not stay long.",
      "Something in the place was wrong for them. Some went mad, the account runs, and their wise ones concluded that the place did not want them. They packed up and went north to found their kingdom elsewhere.",
      "Humans farmed these glades for ages afterwards and noticed nothing, unless you count how it ended. People round here have told the elves' story more often since the plague, usually while looking at the sky.",
      ask = "What was in these glades that the elves could not live beside?" },

    { id = "tirisfal_brill", title = "The Neighbours in Brill", at = 1420,
      "Brill looks like any village of old Lordaeron from the road, with an inn, a smithy, a graveyard and a town hall. Come closer and you see that the people going about their business in it died some time ago.",
      "They call themselves Forsaken. The plague killed them and the Scourge raised them, and then, as they tell it, they woke with their minds their own again. They answer to their Dark Lady in the ruined capital and to no master in the north.",
      "Their troubles are on every side. The mindless dead still wander the farms. Crusaders in red hold towers on the eastern road and burn whatever is dead, whether it talks or not. And what the living make of Brill, anyone can guess.",
      ask = "What would you say first to a neighbour who had died and come back knowing your name?" },

    { id = "tirisfal_needles", title = "What Sells in a Dead Village", at = 1420,
      "A pedlar who works the road out of Silverpine keeps a list of what sells in the villages of the dead. Food does not, or not much. Nor do blankets. On his first trip he carried cheese, and came home with nearly all of it.",
      "Needles go, and waxed thread by the spool, and leather for patching. Glue. Lamp oil, since the days there are as dim as evening. He has learned to bring combs, and never to remark on who is buying one.",
      "His customers haggle like farmers, because that is what most of them were. One old woman beats him down a copper every visit and then asks after his family by name. He cannot decide which half of that unsettles him more.",
      ask = "Who in Brill is buying the combs?" },

    -- 1421 Silverpine Forest
    { id = "silverpine_road", title = "Where the Road Stops", at = 1421,
      "The milestones on Silverpine's south road still give the distance to Gilneas. No carter has tested the figure in a long time. The road ends at a wall as high as a hill, with a gate in it that does not open.",
      "Old people say this forest was a thoroughfare once, with timber going north to Lordaeron and traders coming up from the south. After the Second War the king of Gilneas wanted no more of other realms' troubles, and built the wall to say so.",
      "Then the north died of the plague, and Silverpine found itself a road between a dead kingdom and a shut door. Carters who go as far as the gate say there is no sound from the other side. Not a hammer, not a dog.",
      ask = "What are they doing behind that wall, with not even a dog barking?" },

    { id = "silverpine_tenants", title = "Who Has the Forest Now", at = 1421,
      "Three powers share Silverpine, a charcoal burner reckons, and he sells to none of them if he can help it. The Forsaken have the middle, around an old burial vault they call the Sepulcher and use as a town.",
      "Mages of Dalaran hold the village of Ambermill to the east and guard it with spells, like people who mean to stay. On the island in the lake, gnolls with the rot in them garrison an old keep, and are said to take orders from a necromancer.",
      "The fourth he will not count as a power. Wolf-shaped things hunt the woods at night, and the blame for them is laid on a mage who shut himself in the keep on the southern crag. The charcoal burner banks his fires early.",
      ask = "What is the mage on the southern crag doing, shut up in his keep?" },

    { id = "silverpine_oars", title = "Muffled Oars", at = 1421,
      "The few who still fish Lordamere, the big lake east of Silverpine, wrap their oars in rag where the water narrows past Fenris Isle. They row that stretch without a word, and they do not look at the keep.",
      "A netmaker gave me the reason. The gnolls on the island keep no proper watch, but something there listens anyway. Her uncle once sneezed going past. Nothing happened, she says, and he spent the rest of his life wondering why not.",
      ask = "Why did nothing happen to her uncle?" },

    -- 1422 Western Plaguelands
    { id = "westplague_tomb", title = "The One Clean Tomb", at = 1422,
      "South of Andorhal, among hills where nothing else has been spared, a tomb stands clean. It belongs to Uther, called the Lightbringer, first of Lordaeron's paladins and once teacher to its prince.",
      "He was killed not far from here by that same prince, who had come home from the north a servant of the Scourge. Uther stood in the prince's way, and would not give ground.",
      "Armies of the dead have crossed this country back and forth since, and none has laid a hand on the tomb. People of every sort stop there. A tinker who passes twice a year has never found the steps unswept, nor met whoever sweeps them.",
      ask = "What keeps one grave safe in a land where nothing else has been left alone?" },

    { id = "westplague_cauldrons", title = "The Cauldrons", at = 1422,
      "You smell a Scourge cauldron before you see it, say the few who cross the old farm country. There is one on each of the big farms of the grain lands, an iron pot the size of a hay cart, kept simmering day and night.",
      "What boils in it is the plague itself, sent up as a brown haze that drifts over the fields. That is how the land is kept sick. Left alone it might begin to mend, people think, so the dead tend their pots as carefully as farmers once tended wheat.",
      "Three camps watch them. The living have one on the southern border, the Forsaken one in the west, and the red crusaders are shut up in Hearthglen to the north. None trusts the other two. The pots are still boiling.",
      ask = "What would come up in those fields if the cauldrons went cold?" },

    { id = "westplague_table", title = "The Table Laid for Supper", at = 1422,
      "Caught by rain on the Andorhal road, a knife grinder took shelter in a farmhouse that still had its roof. The table inside was laid for supper. Five bowls, five spoons, a loaf gone to grey dust on its board, and one chair pushed back.",
      "He sat on the floor all night sooner than take a seat at it. In the morning he noticed the spoons were good pewter, worth a week's takings. He left them where they lay, and has never managed to explain that to anyone in his trade.",
      ask = "Who pushed back that one chair, and where did they go?" },

    -- 1423 Eastern Plaguelands
    { id = "eastplague_stratholme", title = "The City That Is Still Burning", at = 1423,
      "From the right hill on a clear night, a hermit of these parts will point out a red glow in the north. That is Stratholme. It was one of Lordaeron's great cities, rich and walled, and the first paladins, it is said, took their vows in a chapel there.",
      "Its people ate the plagued grain. The kingdom's own prince put the city to the sword rather than see its people rise as the dead, and they rose regardless, enough of them. The fires that began that day have not gone out.",
      "Two masters share what is left, the hermit says. The Scourge keeps most of the streets. Behind barricades at one end the Scarlet Crusade holds a few blocks and fights for the rest, one burning house at a time.",
      "He has watched that glow for longer than he likes to reckon, and one thing puzzles him. A city is only so much timber. He asks every traveller what they think is still feeding the fire, and has not yet liked an answer.",
      ask = "What is still feeding the fire in Stratholme?" },

    { id = "eastplague_crop", title = "What the Land Grows Now", at = 1423,
      "Past the river into the eastern Plaguelands, the saying goes, the only crop is mushrooms. They stand as tall as oaks where Lordaeron's forests were, and the air between them is brown. Bats the size of calves hunt through it.",
      "The living hold one chapel in the east, and the crusaders one walled town, Tyr's Hand. Everything between belongs to the Scourge. Wagoners on the chapel road count ruined towers to judge their progress, and stop at none.",
      ask = "Who would be the first to move back, if the brown air ever cleared?" },

    { id = "eastplague_muster", title = "Drums at Darrowshire", at = 1423,
      "There was a village called Darrowshire south of the road, and the tale told at camp fires is that its people chose to stand and fight when the Scourge came down on them. Only the foundations are left.",
      "A travelling tooth-puller who slept near the place swears he woke in the night to a drum beating muster and voices calling a roll. He lay still and heard it through to the end. What he could not tell was whether every name had been answered.",
      ask = "Whose name went unanswered?" },

    -- 1424 Hillsbrad Foothills
    { id = "hillsbrad_keep", title = "The Keep That Ran the Camps", at = 1424,
      "For the price of a drink, farmhands in Hillsbrad tell the story of the broken keep on the eastern hill. Durnholde was the fortress that ran the prison camps where the beaten orcs were held after the Second War.",
      "Its commander is remembered as a drunkard with ambitions. He kept one orc apart from the rest, raised from infancy inside the walls, taught letters and war, and shown in the fighting ring. The talk is that he wanted a general he could own.",
      "The orc had other ideas. He escaped, found his own people, and learned from them what the keep had left out. Then he came back at the head of the orcs he had freed, camp by camp, and Durnholde was the last door he knocked on.",
      "That orc leads the Horde across the sea today. The keep was never rebuilt. Men of the Syndicate camp in the shell of it now, which makes two sets of tenants, the farmhands point out, who thought the place would make them great.",
      ask = "What does a pupil owe the teacher who meant to use him?" },

    { id = "hillsbrad_towns", title = "Two Towns and the Fields Between", at = 1424,
      "Hillsbrad's two towns lie a morning's walk apart, and the carrier who used to serve both now delivers to neither. Southshore, on the coast, is a fishing port of the living, loyal to the Alliance and known for its turtle soup.",
      "Tarren Mill, upriver, was a mill village of Lordaeron. Its people died in the plague, and the Forsaken filled it again. The same family names are on the headstones in both places, the carrier says, and in one of them the families are still about.",
      "Between the two lie farms that have changed hands more often than anyone has counted. Each town is certain the other means to finish it. He gave up the route in the season both sides searched his cart on the same day.",
      ask = "How many of the same names are carved in both graveyards?" },

    { id = "hillsbrad_banks", title = "Opposite Banks", at = 1424,
      "The river that runs down past Tarren Mill to the sea has good fishing on both banks, and by quiet custom each bank belongs to one town. Anglers from either side sit in plain sight of each other from first light.",
      "Nobody waves. Nobody shoots either, not at the river. An old angler put it down to manners. A person with a line out is not at war until it is reeled in. He admitted the custom is hard on anyone who hooks a fish too big to land alone.",
      ask = "What happens when someone hooks a fish too big to land alone?" },

    -- 1425 The Hinterlands
    { id = "hinterlands_wildhammer", title = "The Dwarves Who Left the Mountain", at = 1425,
      "Most dwarves live under stone and distrust the sky. The Wildhammer clan of Aerie Peak are the other kind, and a horse dealer who trades with them says it began with a lost war and a ruined home.",
      "Long ago the dwarves fought each other, three clans for one throne. The Wildhammers lost their claim and went north to a hold called Grim Batol, and lost that too, later, to an orc clan. Nobody calls it fit to live in now.",
      "So they came up here to the high forest and never went back underground. They built in the open, took to storms, herbs and tattoos, and made friends of the gryphons that nest on these crags. No Wildhammer will say that a gryphon is owned.",
      "In the Second War they flew those gryphons against the Horde's dragons, hammer against fire. The dealer finds them hard allies for anyone, since they forget nothing and are impressed by less. He has yet to sell them one horse.",
      ask = "Why would a Wildhammer buy a horse, with a gryphon to call on?" },

    { id = "hinterlands_trolls", title = "Three Tribes in the Trees", at = 1425,
      "Getting the forest trolls of the Hinterlands wrong is costly, so a coaster who puts in on that shore sorts them for newcomers. On the beach are the Revantusk, who trade, keep their word, and are on good terms with the Horde.",
      "Inland are the Witherbark and the Vilebranch, who do neither. The Vilebranch are the worse. Their city, Jintha'Alor, climbs a mountainside in great stone terraces, and what goes on at the top is spoken of in terms of altars.",
      "All of them were here before the dwarves on the peak, back when this forest was a corner of a troll empire. The coaster's view is that the trolls have not forgotten whose trees these were, and the dwarves have not forgotten being told.",
      ask = "What goes on at the top of Jintha'Alor?" },

    { id = "hinterlands_stairs", title = "When the Path Turns to Steps", at = 1425,
      "Herb gatherers in the Hinterlands pass on one rule before any other. A path of dirt and roots is a path. When it turns to dressed stone under your feet, and then to steps going up, you have come far enough.",
      "The steps belong to the troll city, and they are swept. That is the detail the gatherers lean on, no leaves and no moss on a stair in the middle of a forest. One found the best picking of her life at its foot, and walked backwards all the way out.",
      ask = "Who keeps a stair in the middle of a forest clear of leaves?" },

    -- 1426 Dun Morogh
    { id = "dunmorogh_gnomeregan", title = "The City the Gnomes Gave Up", at = 1426,
      "Under the western hills of Dun Morogh lies Gnomeregan, which was the gnomes' whole city and the cleverest place in the world, by their own account and most others'. Trams, lifts, a machine for every chore. It is sealed now, and it leaks.",
      "Troggs broke in from below while the rest of the world was busy with the Third War. The gnomes asked no help of anyone and held the tunnels alone. Then somebody proposed poison.",
      "They loosed it through their own halls to kill the invaders. It killed gnomes instead, by the hallful, and the troggs took it rather better. The survivors walked out through the snow to Ironforge with what they could carry.",
      "Gnomes in the inns here tell it briskly, as a test that failed. The adviser who urged the poison is said to rule the ruin now, among whatever the fumes left alive. Ask when they are going back and they start listing what must be built first.",
      ask = "What is at the top of the gnomes' list of things to build first?" },

    { id = "dunmorogh_frostmane", title = "The Trolls in the Snow", at = 1426,
      "The dwarves of Dun Morogh share their valley with the Frostmane, ice trolls who say they were here first and have been pushed a hill at a time into the caves and far corners. Carters on the Kharanos road keep an eye on the ridgelines.",
      "It is a small war, mostly stolen rams and burnt camps, and older than anyone's grandfather could say. With troggs coming up out of the ground as well, the mountaineers are stretched thin. The trolls, people notice, seem to know it.",
      ask = "Which hill did the Frostmane lose first?" },

    { id = "dunmorogh_ram", title = "Let the Ram Choose", at = 1426,
      "A carter set out from Kharanos for the gates of Ironforge in snow so thick, the story has it, that he could not see his own ram's horns. He did what the old hands say to do. He dropped the reins and kept his opinions to himself.",
      "The ram walked for an hour and stopped. When the snow thinned he was back outside the Kharanos brewery, at the door he had started from. The village holds that the animal was never lost. It simply knew where he ought to be.",
      ask = "Why did the ram take him back to the brewery door?" },

    -- 1427 Searing Gorge
    { id = "searing_green", title = "When the Gorge Was Green", at = 1427,
      "It takes some believing with cinders in your eyes, but the Searing Gorge is said to have been green. Smiths at the camp tell newcomers it was hill country once, with timber and streams, part of the same range as Redridge.",
      "Then the sorcerer who ruled the Dark Iron dwarves called a lord of fire up out of the deep, and Blackrock burst through. What lay north of it was scorched to this at a stroke. The streams still run, the smiths say, as molten rock.",
      "Diggers in the ash sometimes turn up a tree stump burned to charcoal right through, standing where it grew. The smiths buy them. They make a hot, clean fire, and the smiths like the notion of the old forest getting some work done.",
      ask = "Who remembers a country, once nobody is left who saw it green?" },

    { id = "searing_brotherhood", title = "Slag Pits and Smiths", at = 1427,
      "Not every Dark Iron dwarf in the Searing Gorge serves the mountain, and a tool merchant who supplies the other kind explained the difference. The first kind own the great pit they call the Cauldron, and work it with slaves who do not last.",
      "The second kind walked out. They call themselves the Thorium Brotherhood, smiths and miners who would sooner serve their craft than the fire lord under the mountain. They keep a camp on the rim and sell to anybody who can pay.",
      "Their old masters want them dead, which keeps the Brotherhood's prices high and its sentries awake. A Brotherhood smith, the merchant says, shows you a secret of the forge only after a great deal of ore, and never the same secret twice.",
      ask = "What secret of the forge is worth that much ore?" },

    { id = "searing_ruts", title = "Follow the Ruts", at = 1427,
      "Nobody crosses the Searing Gorge by the straight line. There is a crust over parts of it, black and solid to look at, with fire a hand's depth under. The advice from those who haul ore is to keep your wheels in the old ruts.",
      "Where one cart has gone, another can. The hauliers add the second half more quietly. Now and then a pair of ruts runs out onto the black and simply stops. You do not go and look. You back the team up and thank whoever went first.",
      ask = "Whose cart made the ruts that stop?" },

    -- 1428 Burning Steppes
    { id = "steppes_city", title = "The City under the Ash", at = 1428,
      "There are dressed stones in the Burning Steppes, half sunk in cinders, and a scrap dealer who crosses that way calls them the dearest ruins in the world. They were Thaurissan, capital of the Dark Iron dwarves, named for the king who built it.",
      "It stood in green mountains then. Its king had lost a war against the other dwarf clans, and called up a lord of fire to win him the next. The fire lord came up, raised Blackrock and burned the country round it. Thaurissan burned first.",
      "So the Dark Irons paid for their revenge with their own capital, and went to live under the volcano. The scrap dealer has poked about for dwarf gold and found slag. Everything worth having, she complains, melted into everything that was not.",
      ask = "What did she hope to find under all that slag?" },

    { id = "steppes_orcs", title = "The Other Warchief", at = 1428,
      "Orcs hold the Burning Steppes, but not the Warchief's orcs. These are the Blackrock clan, the core of the old Horde, who never crossed the sea. Their chief sits in the spire on the mountain and calls himself the true Warchief.",
      "A scout for hire who has crept round their camps says black dragons fly with them, and he never worked out which of the two gives the orders. Small camps of the Horde and of the Alliance watch from opposite edges, and for once want the same thing.",
      ask = "Which of the two gives the orders up there, the clan or the dragons?" },

    { id = "steppes_fires", title = "Two Kinds of Glow", at = 1428,
      "Caravan guards take the Burning Steppes by day, and the reason they give is the fires. After dark the whole plain is dotted with red lights. Some are cracks in the ground with lava showing. The rest are camp fires.",
      "A crack will kill your mule and a camp fire belongs to somebody who will kill you, so neither is worth walking towards. A guard with a burn scar up one arm can tell them apart. The camp fires, she says, are the ones that go out as you get close.",
      ask = "Which of the two kinds of fire gave her that scar?" },

    -- 1429 Elwynn Forest
    { id = "elwynn_grew", title = "The Forest That Grew Back", at = 1429,
      "Elwynn looks as if nothing ever happened in it, which a woodcutter here calls the forest's best trick. In the First War the orcs came up out of the swamps in the south-east and burned their way through these trees to Stormwind.",
      "Goldshire burned, he says. The abbey at Northshire was sacked and its brothers killed or scattered. When the city fell, everyone who could walk went north by sea, and for a time this whole wood was left to the Horde.",
      "People came back after the Second War and rebuilt on the old cellars. The trees were quicker. Oaks have closed over the burnt ground, and the woodcutter still finds an arrowhead now and then, grown deep into a trunk he is splitting.",
      "So the inn at Goldshire is newer than it looks, and the abbey has vines on it again. Children there learn the war as a list of names. He thinks that is as it should be, and still walks his boundary every evening before he sleeps.",
      ask = "What is he listening for when he walks his boundary?" },

    { id = "elwynn_thin", title = "Thin on the Ground", at = 1429,
      "Farmers round Goldshire will tell anyone that the wood is safe, and then which parts. Kobolds have the mines. Gnolls camp along the river. Thieves in red masks, the Defias, took the vineyards near the abbey and a farm or two besides.",
      "The trouble they name never changes. Stormwind's soldiers are away at other wars, and too few are left to walk every road. So the farmers count their pumpkins, and a notice on the inn door offers coin to anyone who will go and look in the mine.",
      ask = "Who will finally go and look in the mine?" },

    { id = "elwynn_chandler", title = "The Chandler's Toll", at = 1429,
      "A candle maker near Goldshire kept losing stock, whole boxes gone overnight and the coin drawer never touched. She sat up with a cudgel and watched the thieves squeeze in by the cellar grate. Kobolds, each with a stub burning on its head.",
      "She did not use the cudgel. Now a basket of ends and seconds goes out by the mine road at each new moon, and the good candles stay on the shelf. Neighbours call it paying tribute to vermin. She calls it the cheapest lock she ever fitted.",
      ask = "How far down the mine do her candle ends end up?" },

    { id = "elwynn_stream", title = "Across the Stream", at = 1429,
      "An egg seller in Goldshire told me how the Stonefield boy and the Maclure girl began. They were small, sent down with tin buckets to the stream between the farms, one from each side, and told never once to speak across it.",
      "So they did not speak. They skipped flat stones over the brown water instead, turn and turn about, and cut the count into the fence posts with a kitchen knife, his on one bank and hers on the other. Both families thought the marks were for buckets.",
      "They grew up and kept meeting there, in reeds that smell of mint and cow. Her father caught them and set her to the far rows, where he could watch her from the porch. Gramma Stonefield, who had watched them for years, wrote to Goldshire.",
      "The alchemist wanted kelp from the Westfall coast for what she asked, and a stranger fetched it. One evening Maybell drank the flask among the vines, the grapes heavy and warm around her, and the Maclures looked up from supper at an empty chair.",
      "The egg seller passed the next dusk. Maybell's mother was walking the rows with a lamp, calling her name into the dark. Down by the stream sat Tommy Joe Stonefield, alone to look at, holding tightly to a hand that nobody could see.",
      ask = "Did Maybell answer her mother, in the end?" },
    -- 1430 Deadwind Pass
    { id = "deadwind_night", title = "The Night the Pass Died", at = 1430,
      "How Deadwind Pass got its name depends on which of two stories you buy, and a lamp seller in Darkshire gives both for one coin. In the first, the land died in a single night, the night the wizard of Karazhan was killed in his tower.",
      "Whatever went out of him went through the ground, that story says. Trees, grass, birds, the village at the tower's foot and everyone in it who had cooked and swept for him. By morning there was grey rock, and a wind that moves nothing.",
      "In the second story the pass was always dead, which is why a wizard who wanted no neighbours chose it. The lamp seller prefers the first. It is worse, she says, but in the second nothing is anybody's fault, and she does not trust that.",
      ask = "Why might people prefer the story in which somebody is to blame?" },

    { id = "deadwind_tenants", title = "A Short List", at = 1430,
      "Ask who lives in Deadwind Pass and the honest answer is a short list. Ogres keep the caves on the south side. Vultures do well. Bodies hang from the dead trees along the road, and no traveller has been able to say who puts them there.",
      "Then there is the talk of riders. Farmers in Duskwood speak of horsemen in black who come down out of the pass after dark, asking after certain old things and who holds them. It is only talk, of the kind farmers lower their voices for.",
      ask = "What would riders from an empty land be looking for among farms?" },

    { id = "deadwind_bells", title = "Harness Bells", at = 1430,
      "Bells on a mule's harness, the ordinary kind, let a village know that ribbons and thread are coming. A cloth seller who took the short way through Deadwind Pass noticed, halfway up, that he could no longer hear his.",
      "The bells were swinging. He held one to his ear and shook it, and heard nothing. He walked on, and at the first green tree on the Duskwood side the whole harness rang at once. He sold the bells in Darkshire, cheap, and felt he had the better of it.",
      ask = "Where did the ringing go, all the way through the pass?" },

    -- 1431 Duskwood
    { id = "duskwood_bright", title = "When It Was Brightwood", at = 1431,
      "Old maps call this forest Brightwood, and the oldest people in Darkshire say the name was earned. It was a sunny wood with good hunting, and the market town went by another name then. Then the dark came down and did not lift.",
      "It was not weather. The sun still rises over Elwynn next door. In here the light at noon is the grey of late evening, and things that keep to the night elsewhere have the whole day to themselves.",
      "Why it happened is anybody's guess, and Darkshire has plenty. Some blame the dead wizard's tower in the pass to the east. Some the dead at Raven Hill, and some a neighbour. All they agree on is the name they had to change.",
      ask = "What was Darkshire called before the dark came down?" },

    { id = "duskwood_watch", title = "The Night Watch", at = 1431,
      "Darkshire guards itself. Anyone who has stopped at the inn there has heard so within a minute of sitting down, and why within two. The town begged Stormwind for soldiers when the dark came, and Stormwind had none to spare.",
      "So the townsfolk formed the Night Watch. Clerks, smiths and farmers' daughters with torches and borrowed swords, walking the roads in pairs. They have a commander and a roster, and no pay worth the name.",
      "No roster could cover what they watch for. The dead climb out of the graveyard at Raven Hill. Spiders the size of ponies web the road. Ogres hold the southern hills. And in the deep wood, people speak of something like a wolf that walks upright.",
      "The innkeeper has stood her turn, as everyone has. What stays with her is the town seen from the dark of the road, every window lit, and knowing in that moment why so few in Darkshire ever talk of leaving.",
      ask = "What is the thing in the deep wood that walks like a wolf on two legs?" },

    { id = "duskwood_noon", title = "The Colour of Noon", at = 1431,
      "In Darkshire they light the lamps at midday to mark it, since the sky will not. A miller who delivers flour there says the children born since the dark have never seen their own shadows properly, and play at guessing what colour noon is elsewhere.",
      "He took one family's boy as far as the Elwynn bridge once, as a favour, to show him. The child looked at the sunlight on the far bank for a long while. Then he asked who had left such a big lamp burning, and whether it was allowed.",
      ask = "What did the boy tell the other children when he got home?" },

    -- 1432 Loch Modan
    { id = "loch_dam", title = "The Wall That Holds the Loch", at = 1432,
      "The dwarves built a wall across the north end of Loch Modan's valley, and everything else about the place follows from that. The Stonewrought Dam holds the whole loch back from the marshes far below.",
      "It is thick enough to drive wagons along, and has the faces of great dwarves carved into the downstream side, staring out over the Wetlands. Thelsamar people say the builders wanted whatever came up that valley to know whose water it was.",
      "Something did come. In the Second War the Horde swept through this hill country, and only the gates of Ironforge held. The dam still stood. Ask in Thelsamar which they would save first, dam or town, and the answer comes slowly.",
      ask = "How far would the water reach if the dam ever gave way?" },

    { id = "loch_hills", title = "Trouble Out of the Hills", at = 1432,
      "Thelsamar is a quiet town of dwarves on the loch shore, built half into the hillside, and its complaint is that the hills will not stay quiet. Troggs have been coming out of them, more each season, and they go for the diggings first.",
      "The diggings are the Explorers' League's, opening old ground beside the loch in search of their people's beginnings. A stew seller at the site says scholars and troggs want the same holes for different reasons, and only one side takes notes.",
      "Add kobolds in the tunnels, ogres camped in the north-east, and a rumour of Dark Iron dwarves taking too close an interest in the dam. The mountaineers walk a great many miles. The stew seller has moved her pot twice and expects a third.",
      ask = "What are the troggs after, down in the diggings?" },

    { id = "loch_kettle", title = "The Kettle off the Dam", at = 1432,
      "Everyone who crosses the top of the Stonewrought Dam stops once to look over the northern edge. A tinsmith did, and her pack shifted, and a good copper kettle went over. She counted, she says, waiting for the clang.",
      "She stopped at forty and never heard it. A dwarf on the wall told her kindly that the kettle was in the Wetlands now, and some crocolisk would be wearing it by spring. She ties her kettles on with two cords these days.",
      ask = "What have you lost that you still half expect to hear land?" },

    -- 1433 Redridge Mountains
    { id = "redridge_keep", title = "The Keep That Faces the Wrong Way", at = 1433,
      "Stonewatch Keep was built on its crag to watch the mountain roads, as a mason in Lakeshire tells it, and it did so for as long as it had a garrison. He helped repair its west wall as a young man.",
      "Orcs of the Blackrock clan came down through the mountains all the same, he says. They are a remnant of the old Horde, still holding Blackrock Mountain to the north, and they took Stonewatch with its walls whole. Now it looks down on Lakeshire.",
      "The mason does not blame the stonework. A wall does what the people on it do, he says. He can see his own repair from the town bridge on a clear morning, with somebody else's banner over it, and he still calls it the best work he ever did.",
      ask = "Is the wall still the mason's work, with another banner flying over it?" },

    { id = "redridge_letters", title = "Letters from Lakeshire", at = 1433,
      "Lakeshire sits pretty on its lake, with a long stone bridge and a town hall that writes a great many letters. They all ask Stormwind for soldiers. The orcs in the hills are no rumour. Their fires can be seen from the inn's upper windows.",
      "The answer is always that the army is needed elsewhere. So the bridge is mended under guard, gnolls take the outlying farms, and the town pays any stranger with a sword to go up the hill road. The fish, a ferryman says, are left in peace.",
      ask = "Who in Stormwind reads all of Lakeshire's letters?" },

    { id = "redridge_stone", title = "The Last Stone", at = 1433,
      "The bridge at Lakeshire has been under repair for longer than anyone in the town will put a figure on, and there is a belief about that. The day the last stone is set, the saying goes, the orcs will walk across it.",
      "The town denies holding with this. Still, one stone is always left for tomorrow. Wrong size, wrong colour, mortar too wet. A wool buyer who called it laziness to the foreman's face was invited to set it herself. She remembered an errand.",
      ask = "What is wrong with the last stone this time?" },

    -- 1434 Stranglethorn Vale
    { id = "stranglethorn_tribes", title = "Whose Ruins", at = 1434,
      "Every mile or so along the Stranglethorn road a stone face looks out of the vines, and river traders use them as milestones. The Gurubashi trolls carved them, when one empire ruled this jungle from the hills to the cape.",
      "When the empire broke, it broke into tribes, and the tribes still fight over the pieces. Bloodscalp against Skullsplitter, both against anyone else. One smaller tribe, the Darkspear, lost so badly that it was driven off the land and out to sea.",
      "The traders find it odd and say so. The cities are too big for any tribe that squabbles in them now, so each holds a few courtyards and calls it a kingdom. Part of one city is said to lie under the sea. Nobody claims that part.",
      ask = "What is still down there, in the part of the city under the sea?" },

    { id = "stranglethorn_hunters", title = "What Have You Shot", at = 1434,
      "A hunter named Nesingwary keeps a hunters' camp by the river at the north end of Stranglethorn, and it is the one fire in the vale where nobody asks which side you are on. They ask what you have shot.",
      "The game is the reason anyone comes. There are tigers, panthers, raptors that hunt in packs, and one or two old beasts with names of their own. The hunters set each newcomer a tally, small game first, and are not impressed until it is filled.",
      "They are the gentlest of the jungle's guests. South of them a goblin company fells trees and digs the hills, and does not mind who is standing underneath. Troll tribes hold the ruins. Pirates work the coast, and Booty Bay takes its share from all.",
      "A skinner who sells to the camp says everybody in Stranglethorn has come to carry something off, and the only argument is over what. The jungle has outlasted an empire already. She doubts it has noticed the rest of them yet.",
      ask = "Which of the old beasts with names has nobody brought down yet?" },

    { id = "stranglethorn_gift", title = "Fruit and a Skull", at = 1434,
      "Against all advice, a trader on the jungle road once slept in the corner of a troll ruin, with her back to the wall. She woke at first light untouched. Beside her pack lay a heap of ripe fruit and, on top of it, a small skull.",
      "She has asked up and down the coast what it meant. A goblin called it a gift, a sailor a warning, and an old troll on the docks laughed until he coughed. She ate the fruit. The skull rides in her pack still, for want of a polite place to leave it.",
      ask = "Whose skull was it, and what was the old troll laughing at?" },

    -- 1435 Swamp of Sorrows
    { id = "swamp_temple", title = "The Temple under the Water", at = 1435,
      "In the middle of this swamp is a wide pool, and under the pool a temple, and the bargemen who pole these channels have the story from trolls who would rather not have told it. It begins in the jungle city of Zul'Gurub.",
      "The Gurubashi had cast out the priests of their blood god, a sect called the Atal'ai. The priests fled into this marsh and built in secret, meaning to call their god into the world again in a place where nobody would think to look.",
      "Somebody looked. The green dragons, the story says, found the temple and struck it down into the swamp, walls and stairs and all. That is why the pool is so deep, and so still.",
      "Dragons of that flight have been seen about the pool since, set there as wardens, and the bargemen add that not every priest drowned. They pole round the edge and test neither claim.",
      ask = "What are the priests who did not drown doing down there?" },

    { id = "swamp_stonard", title = "Stonard and the Lost Ones", at = 1435,
      "The oldest orc town in this world is Stonard, here in the swamp, raised by the first Horde within a march of the door it came through. The Warchief's orcs garrison it still, up to their ankles in the same mud.",
      "They are not the only folk out here. A hunched, ragged people live in the marsh, and travellers call them the lost ones. Nobody can say for certain where they came from, only that they were never anybody's soldiers.",
      "Something has gone wrong with them since. Most attack on sight. A fish trader who works the channels says a few can still be spoken with, and that those few ask after home in words she does not have. She leaves them salt fish and poles on.",
      ask = "Where is the home the lost ones ask after?" },

    { id = "swamp_pool", title = "Round the Pool", at = 1435,
      "Half a day is what it costs to pole a punt round the edge of the big pool rather than across, and marsh folk pay it every time. The water over the drowned temple is too still. A thrown stone makes one ring there and thinks better of it.",
      "A boy who crossed the middle on a dare came back with nothing to report except that he had seen all the way down, and that there were steps. He was asked how many. He said he had not counted, and then that he had, and would rather not say.",
      ask = "How many steps did the boy count?" },

    -- 1436 Westfall
    { id = "westfall_bill", title = "The Unpaid Bill", at = 1436,
      "Westfall's troubles began in Stormwind, any farmer here will say, and they began with a bill. When the city was rebuilt after the wars, the work went to the Stonemasons' Guild, the best builders the kingdom had.",
      "They raised the walls, the towers and the cathedral from rubble. Then they presented the account, and the nobles found reasons not to pay it. Too high. Not as agreed. Next season, perhaps.",
      "The masons took to the streets, and it became a riot. People died in it, and who and how depends on who is telling. After that there was no more talk of payment. The guild was driven from the city as outlaws.",
      "Their master builder led them into the west, the tale goes, and swore the city would pay in another coin. They put on red masks and named themselves the Defias Brotherhood. The first things they took were these roads.",
      "Farmers tell it with no love for either side. The masons were robbed, they grant, and now the masons rob them, who never owed anybody a copper. Somewhere a ledger still has that debt in it, and no clerk from the city has come out here to settle it.",
      ask = "Who ends up paying a debt that the debtor will not settle and the creditor cannot collect?" },

    { id = "westfall_fields", title = "Who Brings in the Wheat", at = 1436,
      "Half the farms in Westfall stand empty. The fields go on being worked regardless, by the machines the farmers left behind. They are scarecrow things of iron and straw, built to bring in the wheat, and now they run at whoever comes near.",
      "Gnolls have the scrub, the Defias have the towns, and vultures sit on the gateposts. Stormwind's army is not coming. So those who stayed made their own, the People's Militia, with pitchforks at first and a tower on Sentinel Hill.",
      "A harness maker who calls there says the militia takes anyone who turns up, and feeds them. They keep the red masks of beaten thieves in a heap by the tower door. The heap is bigger each time he passes, and so is the count of empty farms.",
      ask = "At what point does a farmer with a pitchfork become a soldier?" },

    { id = "westfall_smoke", title = "Smoke from One Chimney", at = 1436,
      "Most chimneys in Westfall have no smoke, so travellers crossing it learn to look for the one that does. It belongs to a farm on the northern road, and the couple who own it have turned down every offer of an escort out.",
      "The woman cooks for whoever comes through the gate, a stew of whatever the plains will give, which these days means things few people would put in a pot. Militia, pedlars, lost children. Nobody is asked to pay, and everyone finds something to chop.",
      "The husband mends harness on the step and says the land has had bad years before. A pedlar asked what he would do if the thieves came up the lane. He thought about it and supposed his wife would feed them too, and then he would have words with her.",
      ask = "What goes into the stew pot these days?" },

    { id = "westfall_blanchy", title = "Old Blanchy and the Girl", at = 1436,
      "Verna Furlbrow will tell anyone who stops at her cart that Old Blanchy raised her daughter, and she means it. The mare was a gangly yearling when the baby came, and from the first she would not keep out of the yard where the cradle stood.",
      "The girl learned to stand with a fist in that white mane, all hay and warm horse. When she toddled towards the well, Blanchy stepped across her path and stood there like a wall until somebody came. Old Furlbrow says the horse taught her no.",
      "On hot afternoons the child slept in the shade of the haycocks, and the mare grazed in a slow circle round her, tail swishing the flies off them both. Verna never once worried, those summers. She has worried about everything since." },

    { id = "westfall_gate", title = "What Old Blanchy Saw at the Gate", at = 1436,
      "The Furlbrows like to say Old Blanchy has seen more of Westfall than any militiaman, and there is one night they wish she had not. Their daughter grew up strong and restless, and the farm in the bad years was all dust and debts.",
      "The masons had come out of the city by then with a real grievance, and talked in the Moonbrook inn of nobles who never paid. She went to listen and came home lit up like a lamp. She said she would rather fight for something than wait for rain.",
      "She packed a bag before light, and only Old Blanchy was awake. The mare walked her down the moonlit lane, stopped at the gatepost where she always stopped, and would not go a step further. The girl stood a long while with her face in that neck.",
      "Then she went on alone, and Verna found the mare still at the gate at milking time, wet with dew. The Brotherhood took the Furlbrows' farm the next year. Nobody has asked Verna whether her daughter rode with the ones who took it.",
      ask = "Did the girl know whose farm it was, the night they took it?" },

    { id = "westfall_oats", title = "Old Blanchy and the Oats", at = 1436,
      "Anyone who stops at the Furlbrows' cart is asked to bring oats from the empty fields for Old Blanchy, who has too few teeth now for what Westfall grows. Why there are no oats in the cart is a story the old man tells only once.",
      "Red masks stopped the cart on the road one evening, as they stop everyone. The Furlbrows had nothing left worth taking but a sack of feed. One of the thieves was slight and kept to the back, and the mare lifted her head at the sound of that step.",
      "Blanchy walked straight to that one, pushed her whiskered nose into the thief's chest the way she used to at the gate, and blew. The thief stood very still. The others heaved the oats over a saddle, and the slight one went with them without a word.",
      "The Brotherhood says it robs the nobles who robbed Westfall. There were no nobles on that road, only two old farmers and a horse. Old Furlbrow leaves the tailboard down at night now, in case. So far only travellers have brought any oats." },
    -- 1437 Wetlands
    { id = "wetlands_queen", title = "The Chained Queen", at = 1437,
      "East of these marshes the ground climbs to a dwarf-built fortress called Grim Batol, and no eel catcher here will go near it. The dwarves held it once. In the Second War an orc clan, the Dragonmaw, took it and found another use for it.",
      "By some sorcery that no teller can explain, they had taken the queen of the red dragons captive. They held her chained under that mountain and raised her young to carry orc riders into battle. That is where the Horde's dragons came from.",
      "The red flight are said to be the guardians of living things, which makes it bitter hearing. The dragons that burned the Alliance's ships and towns were flying for the sake of a mother in irons.",
      "She got free after the war was lost, and what she did to her keepers was thorough. A remnant of the Dragonmaw still camps in these hills. Red dragons are said to circle Grim Batol. Guarding or grieving, the eel catchers cannot tell.",
      ask = "Are the red dragons over Grim Batol keeping guard, or grieving?" },

    { id = "wetlands_harbor", title = "A Port at the End of a Bad Road", at = 1437,
      "Menethil Harbor is a walled town on the western edge of the Wetlands, and its sailors like to say it has the sea on one side and everything else on the other. Ships leave its quay for ports across the Great Sea.",
      "Everything else begins at the gate. Murlocs own the shore north of the walls. Crocolisks lie in the road ditches. Gnolls rob the wagons, raptors hunt round the old dig site, and the Dragonmaw remnant holds the eastern hills.",
      "The worst news is from the north. Dark Iron dwarves hold the ruined town of Dun Modr and are said to have tried to blow up the great bridge beyond it, the Thandol Span, the only road north. People cross quickly.",
      ask = "Why would the Dark Irons want the Thandol Span down?" },

    { id = "wetlands_caps", title = "Caps Off in the Reeds", at = 1437,
      "When a great shadow crosses the reeds of the eastern Wetlands, and it is a red dragon going over, the fowlers stop what they are doing and take off their caps until it has passed. Visitors never know what to make of it.",
      "It is not fear, or not only. An old fowler says his father began it when he heard how those dragons had been used in the war. You bare your head to a funeral, he reasons, and that flight has cause to mourn. The dragons have never looked down.",
      ask = "What would the fowlers do if a dragon ever did look down?" },

    -- 1453 Stormwind City
    { id = "stormwind_twice", title = "The City Built Twice", at = 1453,
      "Nothing in Stormwind is as old as it looks, a stallholder in the Trade District likes to tell visitors. The white walls, the cathedral and the keep all went up after the Second War. The city that stood here before was burned flat.",
      "That was the end of the First War. The orcs had worn the kingdom down, and then the king was killed in his own keep by an assassin he had trusted. The city fell soon after, and its people fled north over the sea.",
      "When the Horde was beaten at last they came back, with help and money from the other kingdoms, and built on the ashes. Bigger than before, and straighter. It may have been the last thing all the allies agreed on.",
      "The stallholder's family has sold from the same spot in both cities, she says, give or take a few yards. She cannot show you the old one. She can show you a blackened hearthstone set into her new cellar wall, which her grandmother insisted on.",
      ask = "Why did her grandmother want the old hearthstone in the wall?" },

    { id = "stormwind_boy", title = "A Boy on the Throne", at = 1453,
      "Stormwind has a king, and he is a child. Every tavern by the canals gives the same account in a lowered voice. His father set out on a journey of state, and was never heard of again. No word, no sign, no body.",
      "So the boy was crowned to keep the throne filled, and a regent governs in his name. He is a soldier, well thought of, who by all reports did not ask for the work. The nobles advise. People have views on the nobles, and share them once they know you.",
      "Meanwhile the army is stretched across half the world, prisoners hold the city gaol, and every outlying town writes for help. The taverns maintain that the missing king would have put it right. It is easy to say of a man who is not here to try.",
      ask = "Where did the king's journey end?" },

    { id = "stormwind_canals", title = "A Copper to Find the Way", at = 1453,
      "The canals of Stormwind cut the city into districts, and every bridge over them looks like the last. A seed merchant new to the place spent a morning trying to get from the Trade District to the cathedral, and kept arriving at the same cheese shop.",
      "A boy fishing off the canal wall offered to guide her for a copper. He led her over four bridges and through an arch, and there was the cathedral. It had been two bridges away, she learned later, and the boys of the city fish there for exactly this.",
      "She does not grudge the copper. On the way round he showed her the dwarves' quarter by its smoke and the mages' by its tower, and told her which inn waters the ale. By her reckoning she has had worse value from a map.",
      ask = "How many coppers does a canal boy make in a good week?" },

    -- 1455 Ironforge
    { id = "ironforge_hammers", title = "Three Hammers", at = 1455,
      "The dwarves had one kingdom once, all under this mountain, and three clans in it, the Bronzebeards, the Wildhammers and the Dark Irons. A lamp trimmer in the Great Forge gives the tale to anyone who will hold his ladder.",
      "A high king kept the peace among them. When he died, each clan wanted the throne and none would yield it. The fighting went on in these very halls, tunnel by tunnel, and is remembered as the War of the Three Hammers.",
      "The Bronzebeards won and kept the city. The Wildhammers went north to make their own home. The Dark Irons went south, nursed the grudge, and came back for a second try that ended worse for them than the first.",
      "Their defeat is why there is a volcano in the south, which is a longer story. The clans never joined again. Yet when the Wildhammers lost their northern hold, Ironforge offered them room under the mountain. They thanked their cousins and declined.",
      "The lamp trimmer ends at the statue inside the gates, where the old high king stands in metal over the road. All three clans claim him. That is the nearest thing to agreement the dwarves have managed, he says, and it took a dead king to get it.",
      ask = "What still ties a family together after it has split three ways and stayed split?" },

    { id = "ironforge_guests", title = "Guests under the Mountain", at = 1455,
      "One quarter of Ironforge hums, ticks and now and then bangs, and the dwarves call it Tinker Town. It is where the gnomes have lived since they lost their own city in the hills to the west. They came as guests for a season. The seasons have added up.",
      "King Magni gave them the space without being asked twice, by every account. The gnomes repay it in their own coin. There is a tram now, running under the mountains all the way to Stormwind, and the dwarves have stopped pretending they do not ride it.",
      "A cook who feeds both peoples says the dwarves grumble about the noise and would fight anyone else who did. What weighs on the halls is other news, of troggs in the hills, Dark Irons in the south, and too many empty places at the king's own table.",
      ask = "When does a guest who cannot go home stop being a guest?" },

    { id = "ironforge_bread", title = "No Morning under the Mountain", at = 1455,
      "The first night in Ironforge is the hard one, a ribbon seller warns anyone setting out for it. The forge at the heart of the city never goes out, so the light is the same red at every hour, and the hammering does not stop for supper.",
      "She lay awake until she lost count of the time, then went down to ask the innkeeper whether it was morning. In Ironforge, she was told, morning is whenever the bread comes out. She has slept by her nose there ever since.",
      ask = "How does the baker know when to light the oven?" },

    -- 1458 Undercity
    { id = "undercity_below", title = "Why the Dead Live Downstairs", at = 1458,
      "Above ground the capital of Lordaeron is a ruin, a courtyard, a silent bell and an empty throne room. Visitors expecting a city are shown to a lift instead. The city is underneath, in what used to be the crypts, sewers and dungeons.",
      "It was the prince who began the digging, after he had killed his father and taken the kingdom for the Scourge. He wanted a stronghold under the palace and set the dead to hollowing one out. He left for the north before it was done.",
      "The dead who broke free of the Scourge finished it for themselves. They had won the ruin back from demons, and they had reasons to prefer a roof of rock. A hole in the ground is hard to besiege, and down there the ruined streets are out of sight.",
      "So the palace stays empty and the cellars are crowded. A goblin who sells there says the Forsaken could clear the rubble upstairs in a season if they wished. He has never seen one of them stop in the throne room longer than it takes to cross it.",
      ask = "Why might a people leave the grandest room they own standing empty?" },

    { id = "undercity_court", title = "The Dark Lady's Court", at = 1458,
      "Traders who take the lift down all describe the same court. The Forsaken answer to Sylvanas, their Dark Lady, once a general of the elves, killed by the Scourge, raised to serve it, and free of it now. A demon stands at her shoulder as her servant.",
      "Enemies ring the city, the Scourge they escaped and the crusaders who burn anything dead. Their allies in the Horde are mostly far across the sea. The traders add that the Forsaken speak of those allies politely and count only on themselves.",
      ask = "What does the demon at her shoulder get out of serving her?" },

    { id = "undercity_roach", title = "The Roach Seller", at = 1458,
      "Under one of the bridges in the Undercity, beside a canal of something green that is not water, a man sells cockroaches. Live ones, as pets, each in its own little box. A visiting rope seller took it for a joke until she saw the queue.",
      "She asked him who buys. Everyone, he said, because they are quiet, they eat anything, and nothing has managed to kill one yet. The people of that city set some store by outlasting things. She bought one for the road and reports that it is thriving.",
      ask = "What does she feed hers on the road?" },
})

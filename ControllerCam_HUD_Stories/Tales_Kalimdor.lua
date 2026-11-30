-- Tales_Kalimdor.lua
-- What a traveller is told in each zone of Kalimdor. Each tale is told only in or over the zone it is about.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Kalimdor") then return end

-- (How these are written: docs/narrative/WRITING.md, "Tales of a place". Checked by docs/narrative/check_voice.py.)
-- Three tales a zone: its past, who lives there now and what troubles them, and one small local story.
-- An id never changes once written: it is how the game remembers that a tale was told.
S.Shelf("Kalimdor", {
    -- 1411 Durotar
    { id = "durotar_name", title = "A Land Named for a Father", at = 1411,
      "Ask an orc why anyone would settle on red rock and thorn, and the answer is a name. Durotar is called after Durotan, father of the Warchief Thrall: a chieftain murdered while his son was still at the breast.",
      "The orcs crossed the sea out of the prison camps of the east, and the Darkspear trolls joined them on the way. When the war against the demons was done they wanted one thing, a land of their own, and this was land no kingdom had a use for.",
      "Carters out of Ratchet say hard ground suits them. A people that takes poor land cannot be told it stole good land, and stone makes sound walls. The quillboar in the gullies, who were here first, might put it another way, if anyone asked.",
      "So the country carries a dead father's name, and its chief town, Razor Hill, is all spikes and watchtowers. I have hauled water up that road in every season, and been paid for it more promptly than anywhere softer.",
      ask = "Would hard ground bind a people closer, or only wear them out?" },

    { id = "durotar_tiragarde", title = "The Keep That Never Got the Order", at = 1411,
      "A keep on the Durotar coast flies a foreign flag. A human admiral crossed the sea to finish the orcs for good and died in the attempt. Some of his marines, so the story goes, were left ashore, and nobody came back for them.",
      "They hold Tiragarde still: a few walls, a beach, and a war their own side has given up. The orcs raid them and they raid back. Skippers on the Ratchet run say the lamps in the keep are lit every night at the same hour.",
      "Inland the trouble is quieter. Orcs calling themselves the Burning Blade have gone back to demon-worship in the hill caves, in the one country founded to be rid of it. Their neighbours speak of them as one speaks of rot in a roof beam.",
      ask = "How long would you hold a post after the war that put you there was over?" },

    { id = "durotar_isles", title = "Drums from the Echo Isles", at = 1411,
      "Shore fishers in Durotar will sell you a day's catch but not a passage to the Echo Isles, though they lie close enough to swim to. The Darkspear trolls made their home out there when they first came, and left it in a hurry for the mainland.",
      "The word is that a witch doctor of their own turned on the tribe and has the minds of those who stayed. One old netter works those waters every day with his back to the isles. He counts it bad manners when anyone remarks on the drums.",
      ask = "If someone you knew were out there and not in their right mind, would you rather see them or not?" },

    -- 1412 Mulgore
    { id = "mulgore_promise", title = "The Grass at the End of the Road", at = 1412,
      "The tauren were wanderers for as long as their songs go back, following the herds across the middle of Kalimdor with their lodges rolled on the backs of kodo. It was not by choice. Nobody would let them stop.",
      "The centaur saw to that. Horse-bodied raiders in numbers, they drove the tribes from one water hole to the next and burned what was left behind. A tauren elder can list the camps lost that way as other folk list relatives.",
      "Then orcs landed on the coast, strangers to the continent and short of friends. They fought beside the old chief Cairne Bloodhoof and helped him bring his people through to a green valley ringed by mountains, with few ways in.",
      "That valley is Mulgore. The tauren speak of it as land that was promised to them, and no two will give a stranger the same account of who promised it. They have lodges that stay put now. The young are said to find this ordinary.",
      ask = "Does a wandering people stay the same people once it has somewhere to stay?" },

    { id = "mulgore_venture", title = "The Hole in the Hillside", at = 1412,
      "Mulgore looks untroubled from the road: grass, grazing kodo, smoke from a few lodges. Then you come to a hillside in the east with the turf torn off and a mine driven into it, pumps and ore carts going day and night.",
      "It is the Venture Company's, a goblin concern that asks leave of no one. To the tauren the land is a mother, thanked for whatever she gives; a mine is not a way of asking. They have said so to the company more than once. The carts still run.",
      ask = "Who should have the say over what lies under a hill: those who live on it, or those who can dig?" },

    { id = "mulgore_redrocks", title = "Quiet past the Red Rocks", at = 1412,
      "East of Thunder Bluff the track bends past the Red Rocks, where, they say, the tauren lay their honoured dead. No rule is posted. Carters drop their voices along that stretch all the same, and lead the team instead of driving it.",
      "A pedlar new to the valley asked a herder what would happen if he sang there. The herder gave it some thought. “You would be someone who sang there,” he said, and went back to his herd. The pedlar walked his cart past in silence, and cannot say why.",
      ask = "What makes people go quiet in a place where nobody has asked them to?" },

    -- 1413 The Barrens
    { id = "barrens_oases", title = "Green Where It Should Not Be", at = 1413,
      "This dry grassland was forest once, if the night elves are to be believed, and the breaking of the world scorched it down to what you cross now. It is hard to credit, until you come over a rise and find one of the oases.",
      "There is a handful of them, green as gardens, with deep cold pools. The account given at the Ratchet wells is that druids went down under a cave in the hills to sleep, meaning to dream the whole land back to life.",
      "The oases were the first of it, people say, and for a while it looked like working. But the sleepers have not come up again. The cave moans when the wind is right, and so it is called the Wailing Caverns.",
      "Lately the beasts that drink at the pools are growing wrong: too big, too fierce, in shapes their kind never had. Druids come and carry the water away in bottles. Nobody will swear the dream down there is still the one that was meant.",
      ask = "If a land could be dreamed green again, whose dreaming would you trust with it?" },

    { id = "barrens_crossroads", title = "Where the Roads Cross", at = 1413,
      "Four roads meet in the middle of the Barrens, and the orcs have walled the spot and named it, sensibly, the Crossroads. Every caravan between the coast and the mountains passes its gate. So does every kind of trouble.",
      "Quillboar push up out of the thorn country to the south, bristling and certain the land is theirs. Centaur ride in off the plains holding the same opinion. Harpies take what falls off the wagons. The town's guards are said to sleep in their boots.",
      "A caravan guard told me she had been set upon along that road by something different on each trip and had stopped asking what. Her rule is to count the vultures. Two is weather. Past six, wait for another wagon.",
      ask = "Is a town at a crossroads lucky in where it stands, or only easy to find?" },

    { id = "barrens_scales", title = "The Honest Stone", at = 1413,
      "They tell in Ratchet of a hide drover who was sure the scales were lying to him, a little, on every trip. Ratchet is the goblin port on the Barrens coast, where anything can be bought and everything gets weighed.",
      "So he brought a weight of his own: a river stone he had balanced at home against a neighbour's sack of meal. The goblin behind the counter admired it, agreed it was a very fine stone, and weighed it. It came out light as well.",
      "The drover is said to have paid a small fee for the weighing. He still sells in Ratchet, the next port being a long walk, and he still carries the stone, though nobody has been able to tell me what he checks it against now.",
      ask = "How would you prove a scale dishonest with nothing to test it against but your own guess?" },

    -- 1438 Teldrassil
    { id = "teldrassil_tree", title = "The Tree That Was Planted", at = 1438,
      "Nobody walks to Teldrassil. The whole country is the crown of a single tree, rooted in the sea off Kalimdor's northern coast, with forests, lakes and a city up among its boughs. A boat sets you down at the foot.",
      "It is young, as such trees go. The night elves had an older one on Mount Hyjal, and while it stood they did not age. They spent its strength to end the last war against the demons, the tale runs, and came down the mountain as mortal as anybody.",
      "So their druids grew another, out in the sea where nothing could march on it. It came up faster than a tree has any right to. Sailors on the Auberdine ferry remember that horizon without it, and they are not old.",
      "The first tree, it is said, had the blessing of the great dragons. Whether anyone asked the dragons about the second is a matter ferry crews argue over and the elves decline to discuss. It stands regardless, and there are towns in it.",
      ask = "Would you make your home on something that had grown faster than anyone could explain?" },

    { id = "teldrassil_unease", title = "Something in the Sap", at = 1438,
      "For a land grown on purpose, Teldrassil has a good deal wrong with it. The Gnarlpine furbolg, bear-folk who were quiet neighbours, attack on sight. Spiteful imps have got into the glades, and things of bark and root come up out of the soil angry.",
      "The druids take samples, look grave and say it is in hand. A deckhand on the ferry gave me his view for nothing: a tree that size drinks from deep down, and nobody looked to see what was there. The elves, I notice, do not laugh at him.",
      ask = "What separates a young thing's growing pains from something wrong at the root?" },

    { id = "teldrassil_wisp", title = "Following the Light", at = 1438,
      "The small lights that drift among Teldrassil's trunks are wisps. The night elves hold them to be spirits of the forest, and some say of their own dead. To chase one is thought rude, not dangerous. Children there are told so early.",
      "A ship's carpenter on shore leave followed one all night for a wager. By his account it led him round one pool more times than he could count, up a hill, down it, and at first light to the inn door he had left by. Then it went in ahead of him.",
      ask = "If a light in the woods let you follow it, where would you hope it was going?" },

    -- 1439 Darkshore
    { id = "darkshore_ruins", title = "Half a Tower in the Pines", at = 1439,
      "Darkshore's coast is new, as night elves reckon such things. Before the sea came in there was more land to the west, with elven towns on it. The water took most. What it spared stands among the pines as broken arches and half a tower.",
      "A few of the ruins have kept their names, Bashal'Aran and Ameth'Aran among them. Travellers on the coast road tell of pale figures moving among certain stones at any hour. The old nobles, say the elves of Auberdine: still about, and not at rest.",
      "Worse things have moved into other ruins, horned and hoofed, as they seem to wherever old magic was used carelessly. A fish carrier out of Auberdine says she quickens her step past all of them and has never yet been late along that stretch.",
      ask = "What would keep someone walking the same broken streets long after the town was gone?" },

    { id = "darkshore_furbolg", title = "Dusk at Auberdine", at = 1439,
      "It always seems to be dusk at Auberdine. The town is the one real harbour on Darkshore: grey timber, a long pier, boats for the elves' island and for the lands over the sea. Its fishers say the catch is not what it was.",
      "The woods are worse than the water. Blackwood furbolg were easy neighbours once, bear-folk who kept to their dens. Something has got into them, as it has into their kind all down this coast, and they come out of the trees raging.",
      "And great sea beasts, the fishers say, keep washing up dead on the strand, creatures from far too deep to have any business on a beach. The elves measure each one and write it down. The gulls are the only folk on that shore who seem content.",
      ask = "When forest and sea go wrong in the same season, where would you begin looking for the cause?" },

    { id = "darkshore_lamp", title = "The Lamp Seller", at = 1439,
      "A lamp seller is supposed to have come to Auberdine with a loaded cart, having heard of a town where the sun never properly gets up. He expected to be rich inside a week. Nobody had mentioned that night elves see well in the dark and are fond of it.",
      "He sold nothing in town for a month. The story is kind to him, though. He moved his cart to the end of the pier, where strangers come off the boats and stand blinking at their own feet, and has done nicely there ever since.",
      ask = "Whose need do you see first in a strange town: the people who live there, or those passing through?" },

    -- 1440 Ashenvale
    { id = "ashenvale_cenarius", title = "What the Axes Woke", at = 1440,
      "Both sides tell this one, each in its own way, so here is only what the two tellings share. When the orcs first landed on Kalimdor they needed timber, and a clan of them, the Warsong, went into Ashenvale with axes.",
      "The forest had a keeper. Cenarius was his name: stag below, giant above, antlers like a bare oak. The night elves honoured him as a god of the wild. He came down on the lumber camps with the trees themselves at his back.",
      "The orcs were losing. Then their chieftain led them to a spring that a demon lord had fouled with his own blood and left as bait. The Warsong drank, and grew strong beyond anything natural, and with that strength they killed him.",
      "It had been a trap from the start. The drink put the clan back under the demons' hand, as their people had been once before. The chieftain broke free in the end and killed the demon who had laid the bait, and died of it.",
      "In an orc camp the tale ends there, with the debt paid. Among the elves it stops earlier, at a dead god and a clearing full of stumps. The stumps are still there. A fur trapper showed me, and did not say which telling she favoured.",
      ask = "When two peoples tell one death so differently, what would it take for either to hear the other out?" },

    { id = "ashenvale_axes", title = "Neither Side Calls It a War", at = 1440,
      "The orcs never left Ashenvale. In the east of the forest the Warsong still fell timber for their city, and the night elves' sentinels still shoot at whoever holds the axe. Neither calls it a war. It has gone on too long for the word.",
      "Meanwhile satyrs, horned things that were elves before they gave themselves to demons, squat in the old shrines and foul the streams. Both sides hate them. A pedlar who walks the forest road says it has never once made the two friends.",
      ask = "What would have to happen in that forest before axes and arrows pointed the same way?" },

    { id = "ashenvale_wrapped", title = "Wrap the Axe", at = 1440,
      "Wagoners on the Ashenvale road wrap their axe heads in sacking before the first of the big trees, the kindling hatchet included. Ask why and they call it manners. The forest has seen enough axes, they say, and it keeps count.",
      "A cooper who thought this nonsense left his bare, the story goes, and came out past Raynewood with every wheel-pin worked loose and a bough through his canvas. He blames the ruts. The sacking on his axe these days, he says, is to keep the rust off.",
      ask = "What do you carry that some place might have good reason to dislike the sight of?" },

    -- 1441 Thousand Needles
    { id = "needles_sea", title = "What Cut the Needles", at = 1441,
      "Stand at the bottom of the Thousand Needles and one question asks itself: what cut all this? Pillars of stone as tall as towers, flat on top, and between them a canyon floor that stays dry from one season to the next.",
      "Water, most will say. The low end of the canyon opens onto a white salt pan, the Shimmering Flats, and prospectors swear to shells in the crust there. A sea stood on it once and went away. No tale I know says where it went, or why.",
      "The tauren have put the pillars to use: lodges on the tops, rope bridges strung between, a lift down to the road. Centaur cannot climb, which is the point. It is strange all the same to see a people of the plains nesting like eagles.",
      ask = "If a sea can leave a place, what might bring it back?" },

    { id = "needles_grimtotem", title = "The Tauren Who Do Not Wave", at = 1441,
      "Not every tauren in the Needles will share a fire. Some of the spires belong to the Grimtotem, a clan that goes its own way and has turned its axes on travellers, on outsiders of every kind, and on other tauren when it suited.",
      "Why they hold apart, their kin do not explain to strangers. Below them the Galak centaur keep the canyon floor. A caravan guard called it the only country she knew where trouble comes from above, ahead and behind at once.",
      ask = "Which divides a people more deeply: a quarrel with strangers, or one among themselves?" },

    { id = "needles_bridge", title = "Never Look at the Rope", at = 1441,
      "The rope bridges of the Needles sway, and the drop beneath them leaves time to think on the way down. Porters who work them give every newcomer the same rule: eyes on the far post, never on the rope, never on your feet.",
      "They tell of a potter who crossed with a crate of bowls on his back and did it all right until a bird settled on the hand-line. He looked at the bird. He did not fall. He stayed, crate and all, until someone came and led him in by the sleeve.",
      ask = "What is the one thing you know you must not look at, and look at anyway?" },

    -- 1442 Stonetalon Mountains
    { id = "stonetalon_peak", title = "Enemies in One Cave", at = 1442,
      "Orcs and humans crossed the sea as enemies, each sure the other had followed them out of spite. Both came by separate roads to the high peak of Stonetalon, because both had been told that an oracle lived inside the mountain.",
      "The tale has the orc Warchief and the humans' young sorceress meeting in the caves with weapons already drawn, and a hooded prophet stepping between them. Demons were coming for all alike, he told them, and neither would outlive the other by long.",
      "They went down the mountain as allies of a sort, and it held until the war on Hyjal was won. Not much longer than that. Each side will tell you, if you let it, exactly who let go first.",
      "Still, drovers on the pass road point up at the peak as they go by, whichever side they sell to, and tell it nearly word for word the same. There are not many stories on Kalimdor of which that can be said.",
      ask = "Who would you need to hear it from, before you stood beside someone you had crossed an ocean hating?" },

    { id = "stonetalon_logging", title = "Stumps as Far as the Ridge", at = 1442,
      "From the Barrens side, the road into Stonetalon climbs through what used to be woods. It is stumps now, a whole valley of them, and goblin saw-machines stalk about on iron legs among the last standing trunks.",
      "That is the Venture Company's doing. It cuts for whoever pays and plants nothing back. The tauren at Sun Rock and the night elves up by the peak agree on very little, yet either will tell you, unasked, what they think of the company.",
      "Deeper in lies the Charred Vale, where the forest never got as far as the saws. It burned instead, and harpies nest among the black trunks. I have been given three causes for that fire and would not stake a copper on any of them.",
      ask = "How much of a forest can be taken before what is left stops being one?" },

    { id = "stonetalon_paint", title = "The Marks on the Trees", at = 1442,
      "The company's loggers in Stonetalon mark each tree for felling with a daub of white paint, and every morning, they complain, some of the daubs are gone. Scraped off in the night, down to clean bark, on the best trees first.",
      "The foreman blames the tauren. The tauren reply that they would have been less polite about it. In the camp kitchen the talk is that it began the night a new hand was put on watch, and that nobody on the crew is in a hurry to catch him at it.",
      ask = "If you were paid to guard something you thought should not be done, how well would you guard it?" },

    -- 1443 Desolace
    { id = "desolace_centaur", title = "Children of the Grey Land", at = 1443,
      "Nothing in Desolace is green, and few will tell you it ever was: grey ground, grey sky, old bones. What the land does have is centaur, more than anywhere else, and their own tale of where they came from.",
      "It runs like this. The forest lord Cenarius had a son, and the son left the green places for a princess of stone and deep earth. The children of that match were the first centaur: horse below, something like a man above, and born angry.",
      "They looked on their father, the tale says, and killed him. Tellers differ on why. Shame at what they were, in one version; in another, simply that he was the nearest thing to hand.",
      "Their father's tomb is supposed to lie in the great caverns of Maraudon, and the clans hold the place sacred above any other. A trader who deals with them at spear's length said it plainly: they keep the grave of the one they murdered.",
      ask = "What is owed to a father by the children said to have killed him?" },

    { id = "desolace_clans", title = "Friend to One, Foe to the Other", at = 1443,
      "The centaur of Desolace hate everybody, and each other first. Two of the clans, the Magram and the Gelkis, have been at war for longer than either can account for. They are also the only two who will so much as talk to an outsider.",
      "Each will take you for a friend on one condition, which is that you go and kill the other. Accept either offer and the second clan knows your face for good. Caravan masters settle it by befriending neither and paying the difference in arrows.",
      "On top of that there are demons camped in the hills, left from the last war or newly called, and snake-folk coming ashore along the western strand. Desolace has little worth having and a surprising number of takers.",
      ask = "What does an empty land hold, that so many would fight to keep it?" },

    { id = "desolace_kodo", title = "Where the Kodo Go", at = 1443,
      "Drovers hold that an old kodo knows when its time has come and walks to one place to meet it, from however far. The place is a valley in the middle of Desolace, floored with bones, the ribs standing up like the frames of unfinished boats.",
      "One told me of a beast that stopped on the Barrens road, turned west and would not be turned back. She undid the harness and did not follow. Where a kodo goes at the end is its own affair, she said, and somebody still had the pots to deliver.",
      ask = "How would an animal know the way to a place it has never been?" },

    -- 1444 Feralas
    { id = "feralas_diremaul", title = "The City the Ogres Sleep In", at = 1444,
      "Deep in the forest of Feralas the road runs under walls that no forest people built: pale stone, columns thick as old oaks, a gate an army could march through. It was a city of the night elves' first empire, raised when the world was still one land.",
      "What it was for, the elves do not say plainly. A seat of learning, by one account; a pleasure ground for the court, by another. Its builders are long gone or long silent, and the jungle has had the courtyards to itself ever since.",
      "Now it has ogres. A whole clan moved in under the arches and renamed it Dire Maul, the measure of their interest in its past. They hold fights in the old arena. There are wings the ogres keep out of, and they give no reason.",
      ask = "Which tells you more about a ruin: who built it, or who is living in it now?" },

    { id = "feralas_camps", title = "Two Camps in One Forest", at = 1444,
      "Two peoples keep a foothold in Feralas without much liking the sight of each other. It is the greenest country on Kalimdor, wet, tall and loud with birds. Night elves hold Feathermoon, an island fort off the coast; tauren have Camp Mojache, inland.",
      "Each has a war of its own. Naga come up through drowned ruins beside the elves' island, and ogres from their stolen city take what the tauren leave unguarded. Neither camp has hands to spare for the other. Each still posts a lookout facing that way.",
      ask = "With so much forest between them, what keeps two camps watching each other?" },

    { id = "feralas_colossals", title = "Between the Twins", at = 1444,
      "Carters in Feralas say nothing of their business on one stretch of road: the gap between the Twin Colossals. These are two pillars of rock, each like a hill stood on end, with whole woods growing on their heads and hippogryphs wheeling round them.",
      "One twin tells the other, they say, and by the forest's edge your price is known. A cloth trader was underbid in three towns after talking terms in that gap. She has since learned her partner talks in taverns, and blames the rocks a little less.",
      ask = "Where do you stop talking, without quite knowing who you think is listening?" },

    -- 1445 Dustwallow Marsh
    { id = "dustwallow_theramore", title = "The Admiral's Daughter", at = 1445,
      "White towers over brown water: that is Theramore, on its rock off the Dustwallow coast. Its people fled the plague in the old northern kingdom, followed a young sorceress across the sea, and fought the demons at Hyjal before they laid one foundation.",
      "The sorceress, Jaina Proudmoore, had made peace with the orcs in that war and meant to keep it. Then her father arrived with a fleet. He was a great admiral who had fought orcs all his life, and saw no cause to honour a truce he had never signed.",
      "It came to battle, the tale goes, and she did not stand with him. The orcs came to the island, the admiral fell there, and they left the town unsacked, as they had given their word. She rules it to this day.",
      "Theramore folk will discuss the weather, marsh fever and the price of rope. Raise that day, and you learn how fast a harbour tavern can empty. I had the outline from a Ratchet skipper with no kin on either side, which may be the only way to get it.",
      ask = "Having kept a peace at that price, what would you want from your neighbours afterwards?" },

    { id = "dustwallow_brood", title = "What Hatches in the South", at = 1445,
      "The south end of Dustwallow steams. Black dragons have made a nursery of it, and their young are all through the place: whelps in the reeds, larger ones in the caves. Somewhere at the back of it, by every account, lies the mother of the brood.",
      "The ogres felt it first, they say. The Stonemaul clan had its mound down there and was burned out; what remains of it is said to sit at Brackenwall, in the north of the marsh, under the Horde's protection, thinking of little but going home.",
      "Theramore watches from its rock and sends patrols. Between town and ogres lie crocolisks, spiders the size of ponies, and soldiers who left the garrison and did not get far. A marsh guide's fee is quoted by the mile and rises as you go south.",
      ask = "What does a dragon want with so many young, in a marsh so close to a town?" },

    { id = "dustwallow_inn", title = "The Chimney on the Marsh Road", at = 1445,
      "An inn used to stand on the marsh road towards Theramore, the only dry bed for a day in either direction. It is a chimney and some black beams now. It burned one night with people inside, and nobody has ever been named for it.",
      "Everyone has a culprit: ogres, raiders, deserters, a lamp knocked over. Those who looked closest came away less sure. Wagon teams still slow there. The beasts remember the trough, drivers say; it has nothing to do with wanting a look.",
      ask = "Which is harder to pass on a road: a place where you know what happened, or one where nobody does?" },

    -- 1446 Tanaris
    { id = "tanaris_zulfarrak", title = "The City under the Dunes", at = 1446,
      "Before the goblins, the Tanaris desert had other owners, and in the north, where no caravan goes, it still does. A troll city stands there half buried in sand: Zul'Farrak. The Sandfury tribe who hold it do not receive visitors.",
      "Sand trolls, people call them: lean, dust-coloured, hard as their country. The story traded in Gadgetzan is that their kind once ruled far more than a desert, and that the sand came afterwards and shut them in with their old gods and older grudges.",
      "They have had a long time alone with both. Prospectors who have seen the walls from a safe distance speak of drums, and of something kept in a sacred pool that the tribe feeds more than it worships. None of them went closer to make sure.",
      ask = "Shut in for that long with nothing but its own past, what would any tribe turn into?" },

    { id = "tanaris_water", title = "Two Hands at the Well", at = 1446,
      "Tanaris comes down to water. The goblins of Gadgetzan held the wells and sold from them at a price they called fair. Then, so Gadgetzan says, the Wastewanderers took some wells: desert bandits who know the dunes better than any map does.",
      "So the water company pays a bounty on bandits, the bandits take a toll on water, and the traveller pays both. Along the coast it is pirates instead. Either way a full skin in Tanaris costs its price, plus a share for whoever is standing nearest.",
      ask = "With a company and a bandit at the same well, which would you rather pay?" },

    { id = "tanaris_caverns", title = "Eleven Days", at = 1446,
      "Sensible prospectors leave one cave alone, east of Gadgetzan where the dunes run up against the mountains. The Caverns of Time, it is called, and most who use the name could not tell you where it came from.",
      "The tale is of a well-digger who went looking for it on a wager and walked back into town the same evening, sunburnt, thirsty and pleased with himself. He had found nothing, he said. By everyone's count but his own he had been gone eleven days.",
      "His beard is on his side: it had not grown. Others talk of great shapes circling those hills at dawn. All he reports is an old doorway choked with sand, and a line of his own footprints leading out of it that he had not yet made.",
      ask = "If eleven days went by without you, would you want them back or want to know where they went?" },

    -- 1447 Azshara
    { id = "azshara_queen", title = "The Coast That Kept Her Name", at = 1447,
      "This whole coast is named for a queen. Azshara ruled the night elves when they had an empire and the world was a single piece, and elves today do not thank you for bringing her up. The name has stayed on the map regardless.",
      "Her court reached too deep into magic and let the demons in, the common telling goes, and her city went under when the land tore. What is left here is the ragged edge of that realm: cliffs where the ground parted, and bays full of drowned temples.",
      "It is handsome country, red and gold the year round like one long autumn. Colonnades stand out of the shallows with the tide running between them. On a calm day you can look down from the cliff road onto paving.",
      "Hardly a soul lives in it. A chartmaker who has sounded these bays told me he would not build here for any money. Too many windows, he said, looking up at you from under the sea.",
      ask = "Why would a people keep a name on the map that they would rather not say aloud?" },

    { id = "azshara_naga", title = "Tenants of the Drowned Halls", at = 1447,
      "Azshara has no town. Two small camps cling to its fringes, one for each side of the old quarrel, and neither sends its patrols far. The rest belongs to whatever was here first or has come up since out of the surf.",
      "Naga hold the drowned ruins and guard them like owners come home. Ghosts of the queen's nobles are said to drift in the standing halls. Satyrs keep the woods, and the cliffs and reefs have tenants of their own that nobody has cared to count.",
      "Then there is the dragon. A blue one, long as a ship, is said to walk the southern headlands by day, searching the wreckage of old sorcery. Those who watched from a distance say he never turned his head. Nobody has described being noticed.",
      ask = "What would a dragon that keeps count of magic be searching a ruined coast for?" },

    { id = "azshara_comb", title = "The Silver Comb", at = 1447,
      "A silver comb came up in a net in one of Azshara's bays, the story goes, and the netter knew the rule as well as anyone. Whatever a hand has shaped goes back over the side: a cup, a tile, a ring, however fine.",
      "She kept it, because it was pretty and no one was looking. Every morning afterwards she found her nets undone. Not cut: untied, knot by knot, and laid out flat above the tide line.",
      "On the fourth day she rowed out and gave the comb back, and the nets were left alone from then on. What she tells people who ask is that the knots had been unpicked more neatly than she ever tied them.",
      ask = "What would you have done with the comb on the first morning?" },

    -- 1448 Felwood
    { id = "felwood_taint", title = "The Wood the Demons Walked Through", at = 1448,
      "Carriers say you smell Felwood before you see it, like a cellar where the fruit has turned. It was part of the great northern forest once, no different from Ashenvale below it. Then the demons' army came through on its way to Mount Hyjal.",
      "It did more than pass. Some thing of black sorcery was set to work in the heart of the wood, so the story goes, and the land sickened round it. Sap ran to slime. Pools went green and smoked. The beasts turned raw and savage.",
      "The demons were beaten at Hyjal soon after, and everyone supposed the forest would mend. Whoever laid the sorcery down, the story says, never undid it, and those who knew how are not here to ask.",
      "It has not. Whatever soaked into that soil has outlasted the hands that poured it, and most of those who fought them. The trees still stand, which is the worst of it: they weep green, and go on growing.",
      ask = "Why would a land stay sick long after the thing that poisoned it was gone?" },

    { id = "felwood_timbermaw", title = "The Bears Who Kept Their Wits", at = 1448,
      "Most furbolg a traveller meets in the north have gone mad. The Deadwood tribe of Felwood drank the same water as the trees, and it took them the same way. So it surprises people to hear that one tribe in that forest is perfectly sane.",
      "The Timbermaw keep a tunnel under the mountain at the wood's northern end, the one way on foot to the snow country. They have seen what outsiders do to bear-folk on sight. Now they strike first and explain to no one.",
      "They can be won round, it is said, by anyone patient enough to prove good faith. Meanwhile druids of the Cenarion Circle work on the forest itself, pool by pool. A herb trader gave me her odds: the bears will forgive sooner than the soil.",
      ask = "How would you show a wary people that you were not what they had every reason to expect?" },

    { id = "felwood_water", title = "Carry Your Own Water", at = 1448,
      "The road through Felwood is short, and seasoned carriers make it shorter. Their advice would fit on a thumbnail: fill every skin before the first green pool, muzzle the beast, and never stop to eat where the trees are weeping.",
      "A tinker's mule slipped its muzzle there and cropped a few mouthfuls. It took no harm anyone could see. But it would not enter that forest again, not led, not pushed, not for oats, and the tinker goes the long way round now on the mule's say-so.",
      ask = "Whose judgement of a place would you trust above your own?" },

    -- 1449 Un'Goro Crater
    { id = "ungoro_makers", title = "A Bowl Somebody Made", at = 1449,
      "Dwarves get a certain look when Un'Goro Crater comes up. Too round, they will tell you; too deep, and far too green for the middle of a desert. Their word for it is “made”, and they mean by the same hands that are supposed to have made them.",
      "For proof they point to the pylons: crystal pillars at the crater's north, east and west, set there on purpose. Smaller crystals in four colours lie about the floor like dropped beads. Bring the right ones to a pylon, they claim, and it wakes.",
      "Wakes to do what, nobody has managed to tell me. The dwarves' guess is that the makers were trying something out down here: plants, perhaps, or beasts, to see what a young world might be stocked with.",
      "If so, they went away without clearing up, and the trial has gone on growing by itself ever since. A porter who has carried for three expeditions puts it more shortly. Somebody left the lid off, she says, and never came back for the pot.",
      ask = "If the crater was somebody's trial, what do you suppose they hoped to learn from it?" },

    { id = "ungoro_refuge", title = "The Camp on the Ledge", at = 1449,
      "One camp is all Un'Goro has: Marshal's Refuge, on a ledge under the north rim. Some tents, a cave to bolt into, and explorers of every people who came down to study the crater and now mostly study the way out.",
      "Their chief trouble walks on two legs. Devilsaurs are the tyrants of the crater floor, tall as a watchtower and oddly quiet for the size until the last few strides. Old hands teach newcomers to watch the fern tops and distrust their ears.",
      "Then come the lesser worries: tar that swallows a boot, flowers that spit, apes in the caves, a smoking ridge in the middle that sometimes shakes. And in the south, they say, a great hole has opened in the ground, and insects are coming through.",
      ask = "How long would curiosity hold you in that crater once you knew what walked in it?" },

    { id = "ungoro_hat", title = "The Hat on the Tar", at = 1449,
      "“Never pick a hat up off the tar” is the first thing a new porter hears in Un'Goro. The pits there look like wet black ground, hold like glue, and go deeper than anyone has troubled to measure.",
      "It began with a cook's boy who saw a good felt hat lying on a pit and went out along a fallen trunk to fetch it. The hat rose to meet him. Under it stood one of the tar-things that live down there, man-high and dripping, in no mood to hand it over.",
      "The boy lived, having been quick. The hat is still reported now and then, going about the pits at dusk, a little higher off the ground than a hat has any business to be.",
      ask = "Who do you suppose the hat belonged to first?" },

    -- 1450 Moonglade
    { id = "moonglade_sleep", title = "The Dens under the Hill", at = 1450,
      "It is told that the druids of the night elves slept through most of the long ages. Not idle: their spirits walked a dream of the world, green and whole, while their bodies lay in dens under the hills. The Moonglade has such dens, some still in use.",
      "They were roused for the last war, when the demons returned and every claw was wanted. A good many found the waking world louder and shorter-lived than the one they had left. Some, the lake folk say, went back down as soon as it was decent.",
      "What is new in the glade is the tauren. The elves kept the druid's craft to themselves for an age; now tauren study at Nighthaven beside them. A boatman's theory is that the place was picked for being too far north for either to feel at home.",
      ask = "Having slept through an age, what would you look for first on waking?" },

    { id = "moonglade_nighthaven", title = "A Quiet That Is Kept", at = 1450,
      "By the standards of Kalimdor nothing happens in Nighthaven. It is a village on a lake under a sky crowded with stars, and the quiet is the work: the druids of the Cenarion Circle keep it as other towns keep a wall.",
      "Their troubles all come by messenger: the poisoned wood to the south, insects in the far desert, beasts sickening in one country after another. A reed cutter says you can read the news by counting the lamps that burn late in the big lodge.",
      ask = "Can a place stay peaceful while it takes in every other place's troubles?" },

    { id = "moonglade_boatman", title = "The Boatman's Fare", at = 1450,
      "An old boatman poles a skiff about the lake at Nighthaven and will take no coin, which upsets traders badly. His fare is one true thing about the place you have just come from. He does not write them down.",
      "Gossip gets you put ashore where you started. What he wants is small: how the bread is baked, what the rain smells of, which bird is up first. A salt merchant paid with the sound her own gate makes, and calls it the dearest crossing of her life.",
      ask = "Which small true thing would you offer about the last place you stayed for long?" },

    -- 1451 Silithus
    { id = "silithus_war", title = "The War Nobody Calls a Victory", at = 1451,
      "Long ago, say the few night elves who will speak of it, their people fought a war in the sands of Silithus, against something that came up out of the south in numbers past counting. They do not call it a victory.",
      "As it reaches a stranger's ears, dragons came to help, and even so the best anyone managed was to shut the enemy in. A wall went up across the south of the desert, sealed by some art, and everyone outside it agreed to think about other things.",
      "That held for longer than most kingdoms have stood. Sand covered the old camps and the roads to them. The name dropped out of ordinary talk, and mapmakers left that corner of Kalimdor pleasantly blank.",
      "Yet not all the elves who fought there are dead, their kind being what it is. A trader at the druids' outpost says you can pick them out among the newcomers without asking. They are the ones who never sit with their backs to the south.",
      ask = "How long can a whole people agree to stop thinking about something?" },

    { id = "silithus_hold", title = "Three Hives and a Cult", at = 1451,
      "The druids at Cenarion Hold will take on anyone with steady nerves, whatever banner they arrived under. The Hold is a ring of stone and tents in the middle of Silithus, with three great hives to watch and not nearly enough eyes.",
      "The hives belong to the silithid: mounds as big as hills, riddled with tunnels, giving off a drone like a kettle that never comes to the boil. Each season the insects range further out. The sand between the hives is theirs already.",
      "And a cult has pitched camp in the dunes. The Twilight's Hammer preaches the end of everything, and gladly. Its people did not raise the hives, but have come a long way to be near them, and the druids would like to know what they expect to see.",
      ask = "What sort of person travels to the edge of a disaster in order to cheer it on?" },

    { id = "silithus_hum", title = "The Pot That Hummed", at = 1451,
      "A caravan cook in Silithus once lit her fire in a pleasant dip out of the wind, and the pot began to hum before the water was warm. A practical woman, she left pot, fire and supper where they stood and was on the cart before anyone had asked why.",
      "They went back at noon. The dip was a pit with smooth sides, and the pot was not at the bottom. Carriers on that run sleep on bare rock now, or do not sleep: soft sand in Silithus is apt to be hollow, and whatever hollowed it is seldom far below.",
      ask = "When your reasons say stay and your feet say go, which has more often been right?" },

    -- 1452 Winterspring
    { id = "winterspring_kel", title = "Pillars in the Ice", at = 1452,
      "Trappers in Winterspring go the long way round one frozen lake and will tell you the fishing there is poor. Elven pillars stand out of its ice. The valley is high and white, yet people are said to have lived on that shore once.",
      "They were high-born night elves of the old empire, so it is told, and had carried some relic of power up there for safe keeping. Their town died around it. Their ghosts are still out on the ice, walking streets that only they can see.",
      ask = "What would be worth carrying to the top of the world to hide?" },

    { id = "winterspring_everlook", title = "Everlook's Neighbours", at = 1452,
      "Planks and stubbornness: Everlook, the goblin town where the snow roads meet, is built of little else. It sells furs going out and firewood coming in, to anyone with coin. Beyond its walls the valley has tenants of its own.",
      "Blue dragons keep a warren of ice caves in the south and want only distance. The Winterfall furbolg have taken to a brew that turns them savage. White sabre cats hunt the drifts; night elves prize them as mounts and nobody else gets near.",
      "Strangest are the owlbeasts: tall, feathered and bear-shaped, with a round moon-eyed stare. The elves hold them sacred to their goddess and say they guard places that matter. Trappers notice them standing about in spots with nothing to guard at all.",
      ask = "If something stood guard over an empty patch of snow, what would you guess lay under it?" },

    { id = "winterspring_wager", title = "The Day of the Thaw", at = 1452,
      "Everlook has a standing wager on the day of the thaw. You name a date and pay your stake to the bookmaker by the gate. Should the snow in the square melt on that day, the whole pot is yours.",
      "The snow in the square has never melted. Old trappers will tell you so, then go and put their coin down again. The pot is said to be enormous. Nobody has seen it. The bookmaker has the only stone house in town.",
      ask = "What keeps people paying into a wager they all know cannot be won?" },

    -- 1454 Orgrimmar
    { id = "orgrimmar_name", title = "Named for the One Who Lost", at = 1454,
      "Orgrimmar is cut into a red canyon at the northern end of Durotar: gates of timber and iron, spikes on everything, the smoke of a great many forges. It went up fast, built by people who had not been allowed to build anything for a long time.",
      "The name honours Orgrim Doomhammer, Warchief of the old Horde in its second war, which he lost. He lived on in hiding, orcs say, and came out in his age to help a young orc break open the prison camps. He was killed in that fighting.",
      "He left the young one his black armour, his hammer and the rest of the task. That was Thrall, who holds court at the far end of the canyon now and by all reports still carries the hammer.",
      "So the city is called for a chief who lost his war, and the land round it for a father who was murdered. Carters who deliver to the gates have remarked on it. The orcs they asked did not see what was strange.",
      ask = "Why name a city for a chief who lost his war, when a winner's name was to hand?" },

    { id = "orgrimmar_cleft", title = "The Cleft the Guards Walk Past", at = 1454,
      "Half the peoples of the Horde live crowded into Orgrimmar's canyons: orcs in every valley, trolls in stilt huts round the pools, tauren wherever the roof is high enough. It is loud the night through and smells of leather and hot iron.",
      "The Warchief's word is that the orcs are done with demons, and any orc will tell you so. Yet in the middle of the city is a dark cleft where warlocks keep shop, and the guards pass its mouth with their eyes to the front.",
      "Under the streets, by report, is a hot cavern where the rot runs deeper: cultists said to be kin to the Burning Blade of the hills, right below a sleeping city. It is the one matter, a charcoal seller told me, on which orcs lower their voices.",
      ask = "What is the safest place to keep a danger that has been sworn off but never quite put down?" },

    { id = "orgrimmar_stew", title = "The Kettle That Is Never Emptied", at = 1454,
      "Somewhere in Orgrimmar, the drovers who supply it insist, simmers a stew that has never been finished. It was started in a kettle over a camp fire the week the first wall went up, and that fire has not been let out since.",
      "Whoever takes a bowl puts something back: a bone, a root, whatever the road provided. A salt hauler who ate from it says it tasted of boar, smoke and an old argument. She asked what would happen if the kettle were emptied. The cook only stared.",
      ask = "What would you add to a pot that everyone before you had added to?" },

    -- 1456 Thunder Bluff
    { id = "bluff_mesas", title = "A City Reached by Rope", at = 1456,
      "There are no stairs to Thunder Bluff. The city sits on a cluster of flat-topped mesas in the middle of Mulgore, as high above the grass as a hawk hunts. You step onto a wooden platform, a rope takes the strain, and the valley drops away.",
      "The tauren chose it for the reason anyone would who had been hunted across a continent: nothing on four hooves can charge up a cliff. Cairne Bloodhoof raised his totems there once the valley was won, and tribes long scattered came in to join him.",
      "Each rise has its use. Hunters keep one, the elders another, and a third is given to the spirits, with pools in a cave beneath it. Rope bridges tie them to the high bluff in the middle, where the market stands and the wind gets into everything.",
      ask = "What is given up, and what is gained, by a home that can only be reached by rope?" },

    { id = "bluff_elders", title = "Every Voice at the Fire", at = 1456,
      "Old Cairne, chief of the tauren, is said to hear every voice out before he gives his own. His people are slow to anger and long in council. That takes time, and Thunder Bluff holds more voices now than it was raised for.",
      "There are druids relearning an old craft. There are walking dead from over the sea, who keep to the caves under the spirit rise. And there is the bond with the orcs, which most honour and a few only put up with.",
      "One clan sits at the fire and keeps its own counsel: the Grimtotem, who keep a lodge on the elders' rise and are said to have views of their own. A pedlar who sells pipe leaf up there calls the councils very polite, and leaves before the end.",
      ask = "When a council hears every voice, whose does it hear last?" },

    { id = "bluff_shadow", title = "Telling Time by the Bluff", at = 1456,
      "Below Thunder Bluff the herders keep no clock. The mesas throw a shadow over the grass that swings round with the day, and meetings are fixed by it: when the shade touches the lake, when it lies on the red stones, when it is gone.",
      "A rope merchant raised on town bells missed three appointments running there, unable to read the shadow. On the fourth day a herder's child was sent to stand by her and point. She had never been told the hour by someone too young to count.",
      ask = "With no clocks and no bells, what would you agree to meet by?" },

    -- 1457 Darnassus
    { id = "darnassus_city", title = "The Newest Old City", at = 1457,
      "Darnassus looks as old as the hills, a fine trick for a city younger than some of the ships that call below it. The night elves raised it on the crown of their new tree after the last war, in white stone and living wood, round a quiet lake.",
      "For an age before that they had kept apart in the northern forests and let the world take them for a story. The war ended that. They have allies over the sea now, a harbour with foreign sails in it, and visitors who are stared at only slightly.",
      "At its heart is the Temple of the Moon, where the priestesses of Elune serve under Tyrande Whisperwind. She has led her people since before the oldest tale I can tell. The druids keep their own enclave among the trees, a short walk away, and apart.",
      ask = "What does a people build first when it decides to stop hiding?" },

    { id = "darnassus_mortal", title = "New at Growing Old", at = 1457,
      "A grey hair is a thing people notice in Darnassus, do not mention, and think about on the way home. The night elves have a trouble no other city shares: they are new at growing old. Until the war on Hyjal not one of them aged.",
      "It shows in small ways, a ferryman reckons. Sentinels drill as though time were short. Priestesses who used to plan by the age ask what can be done this season. Nobody hurries, exactly. They have only stopped assuming there will be a later.",
      "And the first and greatest of their druids is said to lie asleep in the dream his kind walk, and has not woken, so another speaks for the druids in his place. Nobody in the city will say this worries them. They are a courteous people, and proud.",
      ask = "On learning that your time had an end after all, what would you put first?" },

    { id = "darnassus_coin", title = "The Copper That Came Back", at = 1457,
      "Sailors on shore leave will throw a coin for luck into any water that holds still, and the great pool in Darnassus, in the Temple of the Moon, holds very still. The priestesses do not forbid it. They have another way of making the point.",
      "A deckhand who tossed in a copper was met at the harbour next morning by a novice, who had come the whole way down to hand it back, dried and polished, with thanks for the loan. He has never been so politely told off. He will not spend that copper.",
      ask = "Could you spend a coin that a temple had handed back to you?" },
})

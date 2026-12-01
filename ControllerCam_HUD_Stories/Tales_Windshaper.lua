-- Tales_Windshaper.lua
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Windshaper") then return end

S.Shelf("Windshaper", {
    -- Told since coming to Azeroth, by Horde folk

    { id = "silent_spirits", title = "When the Spirits Went Quiet",
      "An old orc at a fire in Orgrimmar told me this, looking into the coals the whole time. Long ago, on another world, his people had shamans who spoke with the spirits of earth, air, fire and water, and were answered.",
      "Then their leaders were offered a quicker strength by demons, he said. Warlocks took the shamans' place. The price was the orcs' own will, and they paid it without reading the bargain.",
      "The elements stopped answering. He did not say they were angry. He said it was like calling into a house after the family has moved away.",
      "What came next is the part everyone knows: the Horde that marched through a portal, the wars, the defeat, the camps. He told that part quickly. The silence was where he lingered.",
      ask = "When a spirit stops answering, is that a punishment, or only what a forgotten debt sounds like?" },

    { id = "thrall_listens", title = "The Warchief's First Lesson",
      "Every orc child seems to know this one. The Warchief was raised among humans as a slave and a fighter for show, and knew nothing of his own people until he broke out and went looking for them.",
      "He found his father's clan in the snow, the story goes, and an old blind shaman who agreed to teach him. Not to command the elements. To ask them, and to hear no when the answer was no.",
      "And they answered him. After all that silence, earth and air and fire and water answered an orc again. People here say it plainly, the way one might say that the rains came back.",
      ask = "What did the spirits hear in one young orc that made them willing to begin again with his whole people?" },

    { id = "durotar_named", title = "A Land Named for the Dead", at = 1411,
      "A guard at the gate explained the names to me, slowly, as if to a child. The land is Durotar, for the Warchief's father. The city is Orgrimmar, for the old warchief who died freeing their people from the camps.",
      "They crossed a sea to get here, and took red rock and thorn when they arrived. So every orc who says where he lives is naming two of the dead he owes. Nobody here finds that strange.",
      ask = "If a home carries the names of those it is owed to, does the debt grow lighter with the saying, or heavier?" },

    { id = "grom_debt", title = "Hellscream's Account", at = 1440,
      "In Ashenvale an orc pointed out a canyon and told me about Grom Hellscream. He brought his clan to this forest to cut timber, and the forest's guardian, a demigod of the wild, came against them.",
      "To win, Grom and his warriors drank from a spring fouled with a demon's blood. It gave them the strength to kill the guardian. It also handed them straight back to the demon whose blood it was.",
      "The Warchief went and fetched him out of it, they say, by force and by friendship both. Then the two of them walked into that canyon to face the demon, and Grom put his axe through it.",
      "The demon's dying killed him too. The orcs call that a debt paid, his and all of theirs, and say the blood's hold broke that day. Nobody mentions the forest's guardian when they tell it.",
      ask = "Grom's people call his debt settled. Would the forest that lost its guardian say the same?" },

    { id = "cairne_centaur", title = "The Long Walk to Mulgore", at = 1412,
      "A tauren herder told me how his people came to Mulgore, and took his time over it. For generations they wandered, he said, because the centaur gave them no place to stand still.",
      "Then the orcs landed, strangers to everyone, and their Warchief met old Cairne Bloodhoof on the plains. Orcs and tauren fought the centaur side by side, and the orcs guarded the caravans on the road to the green country.",
      "Cairne did not forget it. The tauren have stood with the Horde ever since, and built their city high on the bluffs, out of any centaur's reach. The herder called it a simple matter. Is simple the word?",
      ask = "The tauren repay the orcs with loyalty. When a debt is paid in friendship, does anyone ever stop counting?" },

    { id = "earthmother_eyes", title = "The Earth Mother's Eyes", at = 1456,
      "On Thunder Bluff an elder was telling the children a story and let me sit at the back. The world began with a breath, she said: the Earth Mother breathed out over the first dawn, and wherever that breath came to rest the grasslands sprang up.",
      "Her right eye is the sun and her left the moon, the elder said, each taking its turn to watch over her children. The tauren count themselves those children. They say it without boasting, as a plain fact of the household.",
      "A world begun with a breath. Nobody on that bluff knows a thing about my people, yet anyone raised to listen to the wind would have sat up at that, as I did.",
      ask = "If a people believe the world was breathed into being for them, what do they owe each time they breathe?" },

    { id = "darkspear_isles", title = "What the Witch Doctor Saw",
      "A Darkspear fisherman told me this while mending a net. His tribe was a small one, pushed out of the jungle by bigger tribes and onto islands far out to sea, with enemies ashore and worse in the water.",
      "Their witch doctor, Sen'jin, had a vision of a young orc who would lead them out. Then the orcs' ships came, driven in by a storm, and there he was. Sen'jin died on those islands, but the tribe sailed on with the orcs.",
      "His son Vol'jin leads them now, and their village on the Durotar coast carries the old man's name. The fisherman said the loa showed Sen'jin the way. He also said the loa show nothing for free.",
      ask = "Sen'jin saw his people's rescue and did not live to share it. Was that the price of the vision, or only bad luck?" },

    { id = "loa_bargain", title = "The Loa Keep Books",
      "I asked a troll what the loa are, and got a long look before any answer. Spirits, old and strong, each with a temper of its own. They can be asked for nearly anything. The asking is the easy part.",
      "Every gift has a price, and it is the loa who name it. Sometimes a small thing, sometimes not. The troll shrugged at my face and said at least their spirits tell them the cost, and asked whether mine did.",
      ask = "Is a spirit that names its price harder to live with than one that never says what it is owed?" },

    { id = "soulflayer", title = "The God Who Wanted More", at = 1434,
      "The trolls of the coast do not enjoy telling this one. Long ago the jungle trolls had an empire, and its priests called on a god of blood to make it greater. The god came, and for a while it did.",
      "But the Soulflayer, as they call him, asked for blood, then more blood, then for the people themselves. In the end the trolls rose against his priests and cast the god out, and the empire tore itself apart in the doing.",
      "Some of those priests fled to a swamp across the sea in the eastern kingdoms and built a temple to call him back, I was told, and it was sunk under the water to stop them. The troll who told me spat after saying the name.",
      ask = "The trolls gave their god all he asked and it was never enough. How is a spirit worth honouring told from one that only feeds?" },

    { id = "forsaken_free", title = "The Dead Who Said No", at = 1458,
      "A Forsaken innkeeper told me this as flatly as reading out a bill. The plague killed them, a dark king in the north raised them, and for a time they did whatever he willed, with their own hands.",
      "Then his grip slipped. Some of them came back to their own minds, and a banshee who had once been an elven ranger gathered them up: Sylvanas, their queen. They took the ruins under the old capital and named themselves Forsaken.",
      "I asked what they owed the one who raised them. The innkeeper laughed, which I had not known they could do, and said they fully intended to pay him back.",
      ask = "If a power makes you and then misuses you, do you owe it anything at all, even for existing?" },

    { id = "firelord", title = "The Fire Nobody Sent Home", at = 1428,
      "Everyone tells this one a little differently, but the bones are the same. There were three clans of dwarves, and they went to war with one another. The clan called the Dark Iron lost.",
      "Their leader, a sorcerer, would not accept it. He reached down for something strong enough to win the war for him, and what answered was Ragnaros, a lord of fire far older than the mountains above him.",
      "Its coming broke the land. Mountains burst, and a volcano stood where they had been: Blackrock, which smokes to this day. The sorcerer died in the first moment. His people have served the fire ever since.",
      "What stays with me is that nobody sent it back. An elemental lord was called up to settle a quarrel between cousins, and it is still down there, though the war it was called for ended long ago.",
      ask = "The Dark Irons called a power they could neither pay nor dismiss. Whose task is it now to send it home?" },

    { id = "four_lords", title = "Four Lords, by Hearsay",
      "I pieced this together from three shamans who did not quite agree, so take it as it comes. They say each element has a lord: one of fire, one of earth, one of water and one of the wind.",
      "Long before any people walked here, the story goes, those lords served darker masters and made war on the world itself. The makers of the world defeated them and shut all four away in a realm of their own.",
      "So the spirits a shaman bargains with are not the lords, I gather, and may not love them. I asked about the lord of the wind. The oldest of the three said only that it was no name to call on lightly, and spoke of something else.",
      ask = "The shamans bargain with the spirits and will not call on the lords. What do they know that makes the difference so plain to them?" },

    { id = "hyjal", title = "The Mountain and the Tree",
      "I have heard the battle of Mount Hyjal from an orc, a tauren and a troll, and each put their own people in the middle of it. Fair enough. Here is what all three agreed on.",
      "An army of demons was marching on a great tree at the mountain's top, the heart of the night elves' land and the root of their long lives. Had its lord, Archimonde, reached the tree and drunk its power, that would have been the end.",
      "So orcs and humans, who had fought two wars against each other, stood in one line with night elves who trusted neither. They did not win. They gave ground one camp after another, and what they bought with it was time.",
      "The time was for a druid's trap. When the demon lord laid hands on the tree, a host of small spirits of the forest rose all at once and burned him away. The tree was scorched, and the night elves' long lives went with it.",
      "Every teller ends on the victory. I keep turning over the price: the thing they were all defending was spent to win. The night elves gave it, and I have not heard that anyone thanked them.",
      ask = "When the only way to save a sacred thing is to spend it, who is owed for the loss, and who should pay?" },

    { id = "druids_sleep", title = "The Druids Across the Border", at = 1450,
      "A tauren druid told me about the night elves' druids, and was fairer to them than I expected. They learned their craft from a demigod of the forest, she said, in an age before the seas had their present shape.",
      "Afterwards most of them slept, for longer than kingdoms last, walking a dream of the world as it would be untouched. They woke when the land had need of them. Their kin kept watch and waited.",
      "Now tauren and night elf druids keep one circle in Moonglade, borders or no borders. She said the land does not care whose banner a healer carries. Then she asked what my people give the wind, and I fear I answered at length.",
      ask = "The druids gave up waking years beyond counting to tend the land. Is there such a thing as paying too much?" },

    { id = "goblin_engines", title = "Wind for Sale",
      "A goblin in Ratchet told me, unasked, that his people can build an engine for anything: to fell a forest, to cross the sea through the air, to dig out a hill before lunch. He was proud, and he had cause.",
      "I asked what the engines give back to the forest and the hill. He thought I meant a refund. When I explained, he laughed until he coughed, and offered to sell me a breeze in a bottle, guaranteed fresh.",
      ask = "If everything can be bought with coin, has the debt been paid, or only moved to someone who cannot send a bill?" },

    { id = "well_broken", title = "The Well That Broke the World",
      "This is a night elf story, and I had it from a tauren who had it from a druid, so the edges are worn. Once, they say, there was one great land, and at its heart a well of pure magic.",
      "The night elves grew up beside it, and their queen and her nobles came to love what it could do. They drew on it and drew on it, and never asked what else might notice so bright a light.",
      "Demons noticed. A terrible war followed, and at the end of it the well fell in on itself and took the middle of the world with it. The sea rushed in where the land had been.",
      "They say a great storm still turns out on the ocean over the place. The night elves swore off that magic afterwards and have held to it. A hard lesson, but they do seem to have learned it.",
      ask = "The queen's court used a power and never asked what it would cost. Who ended up paying, and are they paying still?" },

    { id = "admiral", title = "The Admiral's Grudge", at = 1445,
      "The orcs of the coast tell this one with their jaws tight. After the demons were beaten, when Durotar was new, a human fleet came over the sea under an old admiral who had fought orcs all his life.",
      "He could not believe they had changed, and would not hear it, though his own daughter told him. She ruled the human city across the marsh, and had stood beside the Warchief on the mountain.",
      "In the end she stood aside and let the Horde stop him, asking only that her people be spared, and they were. The orcs say she paid for the peace with her father. They say it with respect.",
      ask = "What is owed to someone who gave up their own kin to keep a peace with you?" },

    { id = "plague_grain", title = "The Grain", at = 1422,
      "A Forsaken who used to be a farmer told me how the plague came. Not by sword or storm. It came in sacks of grain, sent out from a market town to every village that trusted its bread.",
      "People baked it, ate it, sickened and rose again as something else. He said the worst of it was that the fields themselves did nothing wrong. Men did it, a cult of them, on purpose, for a master.",
      ask = "After a harvest has been used to kill, how does a people learn to trust a field again?" },

    { id = "hunt_thanks", title = "Thanks for the Kill", at = 1412,
      "In Mulgore a young tauren showed me how they end a hunt, since I had plainly never been taught. The hunter does not simply walk away from the kill. There are thanks to give first, to the animal's spirit, for what it gave up.",
      "Nothing is wasted after: meat, hide, bone and sinew, all used. He said the Earth Mother gives the hunt as a gift and notices how it is received. Then he looked at my boots and asked what they had been.",
      ask = "If thanks are owed for every life taken to feed or clothe us, how far behind is an ordinary person by now?" },

    { id = "twilight_stones", title = "The Stones in the Sand", at = 1451,
      "A scout at the druids' hold in Silithus warned me off the cult camps. The Twilight's Hammer, they are called. They gather at old stones out in the desert and call elementals through them, great ones, by name.",
      "They do not ask, she said, and they do not thank. They dress for it, speak the words, and something of wind or fire or stone is dragged into the open. What they want with it, she would not guess.",
      ask = "If a spirit can be dragged out by anyone with the right words, what protects the spirit?" },

    -- Small tales of home

    { id = "stormapples", title = "Stormapple Season",
      "Back home they say Windfield Orchard can be smelled before it can be seen. Stormapples, when they are ready, smell sharp and sweet, and a little like the air just before thunder.",
      "They also say the pickers leave the last apple on every tree. Ask why, and one says it is for the wind, the next says for the flutterflies, and a third that it was too high to reach. All three leave it.",
      ask = "Does a gift count if the giver cannot say who it is for?" },

    { id = "humming_stone", title = "The Windstone That Hums",
      "Children at home tell each other about a windstone that hums. Only the one, the story insists, and only when somebody standing near it is about to break a promise.",
      "Which stone it is changes with the teller, and whoever heard it is always somebody's cousin. But children go quiet walking past any windstone at all, just in case, and promises are kept a little better for it.",
      ask = "If a story makes people keep their word, does it matter whether the stone ever hummed?" },

    { id = "what_is_owed", title = "The Argument in the Street", at = "Valanaar",
      "They tell of a Windshaper and a scholar of the High Order who fell to arguing in a street in Valanaar. It is not much of a story. Everyone at home has watched it happen, with different faces.",
      "The scholar said, “A debt that can never be paid off is no debt. It is a leash. We thank the wind for our home and stay children.” The Windshaper said, “Then stop breathing it, and see how grown you feel.”",
      "The scholar said that was not an argument. The Windshaper said neither was a leash. They were still at it when the lamps were lit, and the wind, so they say, blew both their hats down the same street.",
      ask = "Can a debt be honoured without the one who owes it staying small?" },

    { id = "figure_on_ridge", title = "The Figure on the Ridge",
      "Back home there is a kind of story everyone has now. A field hand is walking back at dusk and sees someone on a ridge, alone, facing into the wind, quite still.",
      "The Al'Aketh, people say afterwards, though the field hand never got close enough to know. From far away it might have been any of us, stopped to listen. That is the part the tellers lower their voices for.",
      ask = "Seen from far off, what tells a neighbour who has stopped to listen from a stranger to be afraid of?" },

    { id = "falaath", title = "Past Falaath",
      "At home the ruins of Falaath Village are a thing people walk past, not a thing they explain. Ask, and the talk turns to the weather, which among my people can take up the whole afternoon.",
      "So all there is to tell is what anyone can see from the path: walls without roofs, doorways the wind goes through as it likes, grass where the floors were. The wind seems as much at home there as anywhere.",
      ask = "When a place empties, do its debts leave with the people, or stay with the stones?" },

    { id = "hollow_child", title = "The Child in the Wind Hollow", at = "Shen'dar Highlands",
      "In Shen'dar Village they tell of a child who followed the galestriders up onto the Highlands one spring, only to see where they went, and was still up there when the gale rose.",
      "The whole village went up after dark with lamps. The wind on the Highlands that night was loud enough to lean on, and every voice calling the child's name was torn off the ridge before it had gone ten paces.",
      "They found the child at first light, curled asleep in a wind hollow, out of the gale. Warm, dry, and cross to be woken. The hollow had been singing all night, the child said, and had let nothing else in.",
      "Every telling ends with the family going back up a few days later to leave something at the mouth of the hollow. What they left changes with the teller. That they went back never does.",
      ask = "What do you leave for a place that kept someone safe all night and asked for nothing?" },

    { id = "still_night", title = "The Still Night",
      "Children at home frighten each other with the tale of the still night. Nobody claims it ever happened. It is told the way other peoples tell of things under the bed: in a whisper, with the lamp turned low.",
      "In the tale, one evening the wind simply stops. The flags hang. The cirrusflies come down out of the air and sit in the grass. The wind hollows, which have never once been silent, have nothing to say.",
      "Everyone goes outside and waits. Nobody speaks, because nobody wants to be the one who is heard. And then, the teller whispers, somewhere on the isle a single voice asks the wind for something, and does not say thank you.",
      "The tale stops there, every time. The child always asks what happened next, and the teller always says, “Well, the wind came back, didn't it? Listen.” And outside it is blowing, as it always is.",
      ask = "Why would a people frighten their children with a world that simply goes quiet?" },

    { id = "prideclaw_rule", title = "Prideclaw Manners", at = "Shadowgale Forest",
      "Every child raised near Shadowgale learns the prideclaw rule before being let under the trees: never turn your back on one, and never look it in the eye. Children point out that this leaves very little to do.",
      "The old answer is to watch its paws, walk backwards slowly, and thank it for its patience. Whether the thanks helps, nobody has ever properly tested. Nobody has ever been willing to leave it out, either.",
      ask = "Is a thanks given out of fear any less a thanks?" },

    { id = "shrieking", title = "The Shrieking Contest",
      "Back home the young hold a shrieking contest when the shrieklings are calling: whoever best copies their cry is the winner, and the shrieklings themselves, so everyone agrees, are the judges.",
      "If they answer, it was a good call. If they fly off, it was better. One year a child's call sent every shriekling out of Shadowgale at once, and the elders closed the contest for the season. The child is still proud of it.",
      ask = "Is a perfect imitation a compliment to the creature, or an insult?" },

    { id = "ragefire", title = "Fire Under the City", at = 1454,
      "An orc shaman in the Valley of Wisdom told me something about Orgrimmar I had not expected. Under the city, under the rock itself, there is a chasm full of fire, and it was there long before any orc arrived.",
      "Fire spirits live down there, he said, and worse things than spirits. A cult has crept in among them: orcs who still follow the demons the rest of the Horde turned away from. They meet in the heat, where the guards do not go.",
      "I asked why anyone would build a city on top of such a thing. He laughed and said the Warchief knew exactly what was down there. You keep a fire where you can watch it, he said, not where it can watch you.",
      "Shamans go down now and then, he told me, not to fight but to speak with the fire that has no part in the cult's business. Not friendship, he said. Only being a decent neighbour to something that could burn the house down.",
      ask = "Is living above a fire you have agreed not to quarrel with a kind of peace, or a kind of debt?" },

    { id = "two_banners", title = "Two Banners, Explained", at = 1412,
      "In the first days in Mulgore, an old tauren at Bloodhoof Village took it on himself to explain the world to a few of us newly come. He did it with pebbles on a flat stone, the way one sets out a game for children.",
      "Here were the orcs, he said, from another world entirely. Here the trolls of the coast, and here his own people. Here the dead who walk and talk, far to the north across the sea. These stood together, and that was the Horde.",
      "Then he set out the others: humans, dwarves, gnomes, the night elves of the forests. That was the Alliance. The two heaps sat a hand's width apart. The space between them, he said, was where most of the trouble lived.",
      "Then a gust came off the plain and rolled both heaps into the grass together. The old tauren watched them go, said that was about right, and went to find his pipe. Nobody went after the pebbles.",
      ask = "Does a wind that blows over both sides owe anything to either?" },

    { id = "thunder_lizards", title = "The Lizards That Carry Storms", at = 1413,
      "A tauren scout in the Barrens told me the thunder lizards there carry storms in their hides, and pointed one out far off, grazing, with sparks crawling along its back like fleas.",
      "I asked whether the storm belonged to the lizard or the lizard to the storm. He said nobody had ever asked him that, that he would be thinking about it all week now, and that he did not thank me for it.",
      ask = "When a creature carries weather on its back, which of them does the weather answer to?" },

    { id = "flutterfly_year", title = "The Year of Flutterflies", at = "Gustberry Lowlands",
      "The old ones in the Lowlands talk about a summer when the flutterflies came in such numbers that the fields looked as if they were moving. Nobody could walk a row without wearing a few of them home.",
      "Some said it meant a good harvest, and it was one. Some said it meant the wind was pleased, and nobody could prove otherwise. One farmer said it meant the flutterflies had found something good to eat, and was asked to keep that to himself.",
      "The children of that summer are grown now, and every one of them, they say, still stops to let a flutterfly settle before brushing it off. It is not a custom. Nobody taught it. They simply all do it.",
      ask = "Can a single summer leave its mark on a whole crop of children without anyone meaning it to?" },
})

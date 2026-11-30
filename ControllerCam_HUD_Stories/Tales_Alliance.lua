local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Alliance") then return end

-- Tales as they are told among the Alliance's peoples. "We" may mean the Alliance; the teller is of no
-- particular people. Plain narration, no accent (docs/narrative/WRITING.md).
S.Shelf("Alliance", {
    { id = "llane", title = "The Fall of Stormwind",
      "Old soldiers of Stormwind start it the same way: nobody believed the first reports. Green-skinned raiders out of the swamp, the farmers said. King Llane sent patrols, then companies, then everything he had.",
      "His commander was Anduin Lothar, last of an old line of kings and the best sword in the realm, the tellers say. For a while the walls held. The orcs kept coming, clan after clan, out of a door nobody knew how to shut.",
      "The king did not die on the wall. He was killed in his own keep by someone he had come to trust, who had come to him from the other side. With him gone the city could not be saved, and it burned.",
      "The Stormwind that stands today was raised on those ashes. Llane's name is still said with care there. People who were children then remember smoke more than anything, and remember being carried.",
      ask = "What would you carry out of a city if there were only time for what fits in two arms?" },

    { id = "sheaf", title = "The Last Sheaf",
      "Nobody wants to cut the last sheaf, they say in the old farming villages. The reapers work towards the middle of the field more and more slowly, and in the end somebody's youngest is handed a sickle and pushed forward.",
      "The sheaf is tied with ribbon and kept over a door till spring. Some say the luck of the field hides in it. Some say it is the field's own share, left so the land does not feel robbed. One village priest blesses it either way and does not ask which.",
      ask = "What would you leave uncut, and what for?" },

    { id = "voyage", title = "The Ships North",
      "What the tellers of Stormwind's fall sometimes leave out is the sea. With the city burning, as survivors told it, Lothar gathered whoever could be gathered, soldiers and bakers and children alike, and put them on anything that floated.",
      "They sailed north for days along a coast they dared not land on, to Lordaeron, where King Terenas took them in. It is said the northerners on the docks went quiet at who came down the gangplanks: not an army, only the tired and the frightened.",
      "Lothar did not rest. He went straight to the king with one message: what burned Stormwind is coming here next. Tellers call it the least likely part of the tale that the northern lords believed a ragged stranger from a lost kingdom. They did.",
      ask = "What would you say first, arriving at a strange king's door with nothing?" },

    { id = "tram", title = "The Tram",
      "Between Ironforge and Stormwind there is a tunnel, and in the tunnel runs a carriage with no beast to pull it. The gnomes built it, as they will tell you. They call it the Deeprun Tram and explain how it works whether or not you asked.",
      "Some say a stretch of it passes under the sea behind walls of glass. Dwarves who have ridden it say the fish look in. Humans say they looked at their boots. By gnomish report it has never once failed, and the gnomes sound a little disappointed.",
      ask = "Would you rather know how the thing carrying you works, or not think about it?" },

    { id = "alliance", title = "Seven Crowns at One Table",
      "Before the orcs, it seems, the human kingdoms mostly got along by ignoring each other. Lordaeron, Stromgarde, Kul Tiras, Gilneas, Alterac, the mages of Dalaran and what was left of Stormwind: getting them to one table took a Horde on the doorstep.",
      "They called it the Alliance of Lordaeron. Ironforge's dwarves, the gnomes and the Wildhammers on their gryphons joined, and the high elves sent what they chose. Lothar commanded the lot. No king would serve another, but all would serve him.",
      "It won the war, and then, being made of kings, it began to argue about the bill. Some of those kingdoms have since walked out and some are gone altogether. The name stayed, and passed to whoever was still standing together.",
      ask = "What holds an alliance together once the enemy that made it is no longer at the gate?" },

    { id = "lakeshire", title = "Lakeshire Waits", at = 1433,
      "The people of Lakeshire will tell you about their bridge first, because it is easier than the rest. It is a pretty town on a lake, and the bridge is long and stone. Blackrock orcs hold the hills to the north and east. Gnolls have the roads.",
      "The town has written to Stormwind for soldiers more than once. A woman at the inn told me the replies are very well written. Meanwhile the townsfolk mend the bridge, keep a watch of their own, and look up whenever a rider comes in from the west.",
      ask = "What does a town owe a capital that does not answer its letters?" },

    { id = "lothar", title = "Lothar at Blackrock", at = 1428,
      "The Second War ended, more or less, at the foot of Blackrock Spire, and every child in Stormwind can tell you how. Lothar had driven the Horde all the way back south to its own fortress.",
      "There the orc Warchief, Doomhammer, came out against him. In the telling I know, the two fought in front of both armies. Lothar was no longer young and had been at war since the first day of the first one. The hammer fell, and Lothar did not get up.",
      "It ought to have broken the army too. Instead a young paladin, Turalyon, took up what was left of the sword and went forward, and everyone behind him went with him. The Horde was beaten there, on the day it killed the man who had built the Alliance.",
      "They say soldiers posted near the mountain leave small things where he fell, a coin or a bootlace. A sergeant told me nobody orders it and nobody is ever seen doing it.",
      ask = "What makes people go forward at the very moment they have most reason to stop?" },

    { id = "toast", title = "Never with Water",
      "A dwarf will share a table with nearly anyone, but raise a cup of water in a toast at it and the whole bench goes quiet. A trader who made the mistake was given three reasons in one evening, by three dwarves, each certain.",
      "One: a toast in water wishes the other a watery grave. Two: it tells the mountain you have no ale, and the mountain remembers. Three: it is rude to the brewer. They argued past midnight and agreed only that he should never try it in Ironforge.",
      ask = "Which rules of the table do you follow without ever having been told the reason?" },

    { id = "expedition", title = "The Ones Who Went Through", at = 1453,
      "Walk into Stormwind by the main gate and you pass between statues, and visitors always ask who they are. Any guard will tell you: the leaders of the expedition that went through the Dark Portal after the Second War, to stop the Horde at its source.",
      "A paladin, an elven ranger, a wizard, a Wildhammer on his gryphon and a soldier of Stromgarde, with an army behind them. They crossed into the orcs' own world. Then that world tore itself apart, and the way back was shut.",
      "Nobody came home. No bodies, no word. Stormwind raised the statues because there was nothing to bury. There are old folk in the city who still say “missing”, and correct you sharply if you say anything else.",
      ask = "How long would you go on saying missing before you said something else?" },

    { id = "gilneas", title = "The Wall",
      "Out past Silverpine Forest the land of Gilneas sits behind a wall. It marched with the Alliance in the Second War and thought little of the bargain, by all reports. Its king, Greymane, saw no reason his people should pay for other kingdoms' troubles.",
      "So he walled off the neck of his peninsula, gate and all, and shut it. Nothing has come out since: no trader, no letter, no smoke anyone could swear to. Whether it kept the Scourge out, nobody on this side can say.",
      ask = "What do you imagine a kingdom looks like after that long behind its own wall?" },

    { id = "uther", title = "The Lightbringer", at = 1422,
      "Country people who could not name three kings can tell you about Uther. He was among the first of the paladins, the Knights of the Silver Hand, an order raised in the Second War so that the Light would have warriors as well as healers.",
      "They named him Lightbringer after that war, and he wore the name without seeming to notice it. When Lordaeron's prince was of an age to be trained, it was Uther who trained him. That is where the story turns.",
      "At Stratholme the prince gave an order Uther would not carry out, and dismissed him and the whole order for it. Later, when that prince came home leading the dead, Uther stood in his way. His own pupil cut him down.",
      "His tomb lies in what are now the Plaguelands, of all places, and is kept clean. The order was scattered, yet there are paladins in every Alliance town. Ask one where they learned, and the answer tends to lead back to somebody who learned from him.",
      ask = "How much of a teacher is left in a pupil who turns against everything he was taught?" },

    { id = "light", title = "What the Light Is, in the Village",
      "Ask in the villages what the Light is and nobody can tell you, exactly. They can tell you what it does. The priest comes when the child has a fever. The paladin rides through and the wolves are fewer that winter.",
      "The Church is said to teach three virtues, and the old folk can still name them: respect, tenacity, compassion. The young mostly remember the second, because it is the one they were told about whenever they would not finish their chores.",
      "A farmer put it to me this way. He did not know whether the Light heard him. But he had seen a priest sit up three nights with a stranger's fever, and whatever makes a person do that, he was content to call by the name the priest used.",
      ask = "Is it the Light people trust, or the ones who carry it?" },

    { id = "goldshire", title = "A Quiet Night in Goldshire", at = 1429,
      "Goldshire calls itself the quietest village in Elwynn, and the Lion's Pride Inn is where you hear why it is not. Kobolds in the mines. Red masks in the woods. And by the river the gnoll Hogger, killed some dozens of times by the regulars' count.",
      "Each new adventurer through the door is sent to deal with him, and each comes back saying it is done. The innkeeper pours them a drink. Next week there is the gnoll again, by the river, larger in every telling. Nobody there wants the sums checked.",
      ask = "What would a village talk about if its one great nuisance were truly gone?" },

    { id = "stonemasons", title = "The Unpaid Bill", at = 1453,
      "Stormwind is a handsome city and it was built twice, as any mason there will tell you before you ask. The second time, after the orcs burned it, the work went to a guild of stonemasons, the best in the kingdom, and they gave it years of their lives.",
      "Everybody tells the next part alike. When the last tower was topped, the masons presented their bill, and the nobles of the city said the treasury could not meet it. They offered a fraction. Some tell it that they offered nothing at all.",
      "The masons rioted. Stones were thrown, and some of those hit had nothing to do with the bill. After that there was no chance of anyone being reasonable. The guild was driven out of the city it had built.",
      "They went into the hills and the farm country and turned outlaw, under the man who had led the guild. That is the root of the Defias Brotherhood. The red masks on the Westfall roads are, or were, the hands that laid the cathedral steps.",
      "In Stormwind you can still start a fight by saying who was in the right. The masons were cheated. The city stands. Farmers who never saw the city are robbed on their own roads for a debt they did not owe.",
      ask = "Who should have paid, once it was clear the treasury would not?" },

    { id = "tinker", title = "The Tinker's Three Steps",
      "On their first day in the workshop, I am told, gnome engineers learn one rule: before you pull the lever, take three steps back. Not two. Somebody long ago worked out the number, and nobody now living wishes to be the one who checks it.",
      "The gnome who told me this had no eyebrows and was in excellent spirits. She said the rule has a second half that outsiders never hear: after the bang, take three steps forward again, because that is where the interesting part is.",
      ask = "How close would you stand to something that might teach you a thing or take your eyebrows?" },

    { id = "missing_king", title = "The Empty Throne", at = 1453,
      "The word given out in Stormwind is that King Varian set off on a matter of state and never came back. That was a good while ago now. Nobody has seen him since.",
      "So his son sits the throne, a boy, with a regent to hold the reins: Highlord Bolvar Fordragon, a soldier whom soldiers speak well of. Proclamations go out in the boy's name. The city goes on. Bread is baked.",
      "But ask in the outlying towns why no troops come when they are sent for, and you get the same shrug and the same glance towards the keep. People do not say the kingdom is drifting. They say the king is away, and leave it there.",
      ask = "What changes in a kingdom when everyone is waiting for one person to come home?" },

    { id = "explorers", title = "The Explorers' League", at = 1455,
      "They say you can tell a member of the Explorers' League by the dirt, which is from somewhere you have never heard of. The League is the dwarves' great project: to dig up the past of their own people, wherever it lies buried.",
      "It began with signs that dwarves were made, not born, by someone far older. Now Ironforge sends diggers to any ruin that will hold a tent. One prospector told me the digging is the easy part. The answers keep turning out older than the questions.",
      ask = "If you could dig up one true thing about where your people began, would you want it?" },

    { id = "three_hammers", title = "Three Hammers", at = 1455,
      "Get a dwarf going on this and you had best be sitting down. Once, as they tell it, all dwarves lived under one high king in Ironforge. When he died, three clans each decided the mountain should be theirs: Bronzebeard, Wildhammer and Dark Iron.",
      "The war that followed is the War of the Three Hammers. The Bronzebeards won it and kept Ironforge. The Wildhammers went north and made a hold of their own. The Dark Irons went south, bitter, under a sorcerer king, and waited.",
      "In time they struck at both their cousins at once, with magic the others had no answer for. It nearly worked. But the Wildhammers killed the sorcerer's queen, the Bronzebeards broke his army, and the two marched south together to finish it.",
      "They never got the chance. What the Dark Irons did in their last corner is its own tale, and the mountain it left is called Blackrock. The two armies saw the southern sky catch fire and turned for home.",
      "The clans made a peace of sorts, not under one roof. The Wildhammers' hold had been fouled by the dead queen's magic, so they moved on, to the high peaks. In Ironforge, they say, a statue of the old high king still stands, from before it all.",
      ask = "What keeps cousins apart after the quarrel that split them has been settled?" },

    { id = "lamp", title = "A Lamp in the Window",
      "There is a custom in farm country so old that nobody argues with it. When someone of the house is away on the road, a lamp is set in the window that faces the lane, and it is lit every dusk until they are back.",
      "It is told of one farm that the lamp burned through a whole war. The oil was dear. Neighbours brought a little, one after another, with nobody organising it, and a child of the house was taught to trim the wick before she was taught her letters.",
      "The tale stops there, which is its trick. Ask whether the traveller came home and the teller says, “Which house are we talking about?” Every village has one, it seems, and they did not all end alike.",
      ask = "What would you want to see first, coming up the lane after a long time away?" },

    { id = "gnomeregan", title = "The Day the Gnomes Shut the Doors", at = 1426,
      "Gnomes will tell you about Gnomeregan with a cheerfulness that makes it worse. It was their city, a wonder of gears and lifts inside the mountains of Dun Morogh, and they lost it while everyone else was looking the other way, at the Third War.",
      "Troggs broke in from below, more than could be counted. The gnomes did not send for help: their allies had a war on. Instead they took the advice of one of their own chief engineers and opened the vents, to flood the lower city with poison.",
      "It killed troggs. It killed a great many gnomes as well, and the troggs kept coming. The survivors live in a corner of Ironforge now and call it Tinker Town. The engineer who gave the advice, by report, stayed in the ruin and calls himself its king.",
      ask = "Why might a people decide not to ask their friends for help?" },

    { id = "kultiras", title = "The Admiral's Island",
      "An island kingdom thinks like a ship, they say of Kul Tiras. In the Second War its fleet was the Alliance's fleet, under Lord Admiral Daelin Proudmoore, and the Horde took his eldest son from him.",
      "He never forgave it. Long after, hearing his daughter had settled across the sea with orcs for neighbours, he took a fleet west to set that right, and did not come home. Kul Tiras sailors tell the end several ways. None is kind to everyone in it.",
      ask = "How long can a grief steer a person before it is the one holding the wheel?" },

    { id = "jaina", title = "The Lady of Theramore", at = 1445,
      "When the plague came to Lordaeron, the story runs, a young sorceress of Kul Tiras was told by a stranger to take whoever would follow and sail west. The king had heard the same warning and sent the stranger away. Jaina Proudmoore listened.",
      "She filled ships with soldiers and families and left before the worst. That is why northerners live on the far side of the sea today. In Kalimdor she fought the demons beside night elves and beside orcs, which not all her own people have forgiven.",
      "Afterwards she built Theramore, on a rock in the marshes of the eastern coast: a walled town round a mage's tower. She rules it still and keeps a peace with the orcs to the north. In Stormwind she is spoken of warmly and uneasily in one breath.",
      ask = "Whose warning would you act on, if acting meant leaving everything behind?" },

    { id = "owl", title = "An Owl by Day", at = 1439,
      "Along the Darkshore coast the night elves take note of owls, and the humans who trade there have picked up the habit without quite knowing what they are noting. An owl at night is company, they will tell you. An owl abroad at noon is a message.",
      "What message, the elves do not hurry to say. A Sentinel answered one trader's question with another: who did he suppose had woken it? He has watched the daytime branches ever since, he told me, unsure whether she was warning him or enjoying herself.",
      ask = "When something is out at the wrong hour, do you look at it, or at what disturbed it?" },

    { id = "long_watch", title = "The Long Watch",
      "The night elves do not tell their history so much as let it slip, and outsiders piece it together. After the Sundering, it seems, they kept to the forests of northern Kalimdor and swore off the magic that had broken the world.",
      "Their druids went to sleep. Truly: they lay down in barrows and walked in a dream of the world, tending it from within, for longer than any human kingdom has existed. The women stayed awake and stood guard. They are called Sentinels.",
      "All that time one priestess led them, and the same faces walked the same paths under the same trees. Then orcs landed with axes, and demons after them, and the watch was over. An elf will speak of that as if it were last week.",
      ask = "What would you still care about after standing guard for longer than kingdoms last?" },

    { id = "wildhammer", title = "Gryphon Riders", at = 1425,
      "Not all dwarves live under stone. The Wildhammer clan, I learned from one of their Ironforge cousins, keep to the high country of the Hinterlands, at Aerie Peak, tattooed and open to the sky. The cousin said they have gone feral, and said it fondly.",
      "What they have is gryphons. Not owned: a Wildhammer insists the gryphon is a partner, and will go on about it. In the Second War their riders fought the Horde's dragons with storm hammers. Flight masters claim their beasts are of that stock.",
      ask = "What is the difference between owning an animal and having an understanding with it?" },

    { id = "immortality", title = "What the Tree Cost",
      "This was explained to me by a human who had it from an elf, so allow for the gaps. The night elves used to live for ever. Not long lives: no end at all, barring a blade.",
      "It came from a tree. After the Sundering the great dragons blessed a World Tree on Mount Hyjal, grown over what remained of the old Well, and while it stood in its strength the elves did not age or sicken.",
      "At the end of the Third War a lord of demons climbed Hyjal to take that power. The elves had one way to stop him, and it was to spend the Tree: to loose everything in it at once, on him. They did. He died. The Tree was left burned and bare.",
      "So now they age, as everyone else always has. I am told the first grey hairs caused more talk in their towns than the war had. People who have outlived the oldest human stories are only now learning to count their seasons.",
      ask = "What is worth more than never growing old?" },

    { id = "watchers", title = "The Scarecrows of Westfall", at = 1436,
      "A militiaman at Sentinel Hill told me the worst of Westfall is not the bandits. It is the scarecrows. The farms there used to be worked by harvest machines, great clanking things with scythes for arms, built to bring in the wheat.",
      "When the farmers left, nobody told the machines. They are still out in the fields, walking the furrows, and they do not tell a trespasser from a thief or either from a crow. Most just carry on with a harvest that nobody is coming for.",
      "He said recruits laugh at this until their first night watch, when something tall and thin stops at the edge of the lantern light, and stands, and turns its head. Then it goes back to work. That, he said, is the part that stays with them.",
      ask = "What would you keep doing, if nobody ever came to tell you the work was over?" },

    { id = "teldrassil", title = "The New Tree", at = 1438,
      "Off the Kalimdor coast a tree rises straight out of the sea, so large it has its own weather, and the night elves' capital stands in its branches. Teldrassil, they call it, and by all accounts it is younger than most of the people living in it.",
      "The druids grew it after Hyjal, hoping, people say, to win back what the old Tree gave. Talk is that the dragons did not bless this one, and that the druids' great teacher was not there to agree. Elves change the subject. The tree keeps growing.",
      ask = "Can something that was given once be grown a second time?" },

    { id = "darkshire", title = "When Brightwood Went Dark", at = 1431,
      "The old people of Darkshire remember when the town had another name and the forest round it was called Brightwood. They cannot give you a day when the light went. It was more, they say, that the mornings stopped arriving properly.",
      "Now it is Duskwood. The dead do not keep to the graveyard at Raven Hill, there are worse things than wolves among the trees, and the town is guarded by its own people, the Night Watch, because Stormwind's soldiers went home.",
      "Ask why it happened and three neighbours give you three causes: the dead tower to the east, something dug up that should have stayed buried, a curse on one family. They agree only that lamps are lit before dusk and nobody walks to Raven Hill.",
      ask = "If the light left a place slowly, at what point would you notice?" },

    { id = "arathor", title = "The First Kingdom", at = 1417,
      "Human kings like to trace their line to Arathor, and scribes are paid to help them. It was the first kingdom of men, the tale goes, founded in the Arathi Highlands when the scattered tribes agreed on one king and built the city of Strom.",
      "Its great hour was a war against the trolls, fought beside the high elves, who in return taught humans magic for the first time. Every later kingdom, Stormwind and Lordaeron included, was settled by people walking out from Strom.",
      "What is left is Stromgarde, a fortress city on the same hills, half fallen and fought over by bandits and ogres, with its own people holding a corner. Travellers remark on the walls, the thickest they have seen, and on the holes in them.",
      ask = "What does a people owe the place it started from, once everyone has moved on?" },
})

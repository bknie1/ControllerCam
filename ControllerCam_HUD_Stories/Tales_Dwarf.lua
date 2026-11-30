-- Tales_Dwarf.lua
-- What an ordinary dwarf of Ironforge grew up hearing over ale: the clans, the kings, the digs, and the small
-- tales of miners, brewers and diggers.
-- (How these are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
-- An id never changes once written: it is how the game remembers that a tale was told.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Dwarf") then return end

S.Shelf("Dwarf", {
    { id = "anvilmar", title = "The Last High King", at = 1455,
      "Every dwarf child hears it before they can lift a hammer: there was a time when all the clans lived in Ironforge under one high king, Modimus Anvilmar, and the mountain was big enough for everybody.",
      "Three clans were strongest under him. They say the Bronzebeards kept the mountain's defences, the Wildhammers held the foothills and crags, and the Dark Irons lived in the deepest shade, which suited their sorcerers.",
      "They say he ruled fairly and kept the three from each other's throats. Then he died of old age, before his son could be crowned, and it turned out the peace had been his and not the mountain's.",
      ask = "How much of any peace is one person holding the door shut?" },

    { id = "knockers", title = "The Knockers",
      "Miners at home will tell you, perfectly seriously, that there is knocking in a deep working that no pick is making: slow and patient, from the far side of the rock. They call whoever does it the knockers.",
      "One knock means good ore ahead. Three mean get out. So the old hands leave the last crust of their bread on a ledge at the end of a shift, by way of thanks. The crust is always gone by morning. There are also rats.",
      ask = "If a custom costs a crust and might save a life, does it matter whether it is true?" },

    { id = "hammers", title = "The War of the Three Hammers", at = 1455,
      "Get the old ones started on the war of the clans and you will not see your bed. With the high king dead, Bronzebeard, Wildhammer and Dark Iron each decided Ironforge was theirs, and the fighting began inside the city itself.",
      "It went on a long while, hall by hall, the tellers say: kin against kin, in tunnels all of them had played in as children. In the end the Bronzebeards, who had the biggest army, drove both the others out of the mountain.",
      "The Wildhammers under their thane, Khardros, went north and dug a hold of their own at Grim Batol, and did well there. Whatever they felt about losing, they got on with things. That is a Wildhammer for you.",
      "The Dark Irons under their sorcerer-thane, Thaurissan, went south and built a city that he named after himself. They did well too. But they did not get on with things. They sat in the south and counted what they were owed.",
      "So one people became three, and the Bronzebeards kept the mountain. Tellers at home finish with a toast to Ironforge. The better ones leave a pause first, for the cousins who are not at the table.",
      ask = "Who won, if the prize was a home with two thirds of the family gone from it?" },

    { id = "brewers", title = "The Brewers' Feud",
      "They tell of two brewing families in one valley of Dun Morogh who have not spoken for longer than either can explain. One says it began over a spring. The other says a recipe. Both agree the other side started it.",
      "Each brews to spite the other, and so each brews better every season. People walk from three valleys off for the ale of whichever family won at the last fair. The loser's is nearly as good, and cheaper for a while.",
      "A stranger once offered to make peace between them, the story goes. Both families and the whole valley told him, politely, to mind his own business. Nobody there wants to find out how the ale would taste without the grudge.",
      ask = "What good things would stop being made if everyone made friends?" },

    { id = "twoarmies", title = "Two Armies at Once",
      "The story goes that the Dark Irons nursed their grudge in the south until it was ripe. Then their sorcerer-thane did a bold thing: he struck at both his cousins at once, so that neither could go to the other's help.",
      "He marched on Ironforge himself. His wife, Modgud, as much a sorcerer as he was, led a second army north against the Wildhammers at Grim Batol. She brought shadows that fought, the tellers say, and the gates did not hold.",
      "At Ironforge the Bronzebeards under their thane, Madoran, threw the Dark Irons back from the heights. At Grim Batol the Wildhammer thane cut his way through to Modgud and killed her himself, and her army broke.",
      "The Dark Irons fled south, and for once the two victors moved as one. Ironforge's army and Grim Batol's set out together for the Dark Iron city, to end the matter for good. What they found there is another story.",
      ask = "Why does it so often take a common enemy to make cousins march in step?" },

    { id = "whistle", title = "Never Whistle Underground",
      "No dwarf whistles down a mine, and a visitor who does is walked back to the daylight by the ear. The reason given depends on whom you ask. Whistling wakes the rock, some say. Others say it covers the sounds that matter.",
      "Timbers creak before they give. Water ticks where it should not. An old miner listens to a working the way a mother listens to a sleeping house. The rock is always talking, the saying goes, and whistling is interrupting.",
      ask = "What would you hear around you now, if you stopped making any noise of your own?" },

    { id = "firelord", title = "The Fire He Called", at = 1428,
      "This is the tale dwarves tell quietly. The sorcerer-thane of the Dark Irons had lost his war and his wife, and two armies were marching on his city. So he reached for something stronger than armies.",
      "He meant to call up a power from under the earth to serve him. What answered was Ragnaros, the Firelord, master of all fire, shut away below since the world was young. He had not come to serve anybody.",
      "His coming broke the land. The mountains split, the Dark Iron city burned with its thane in it, and a volcano stood where there had been hills. The cousins' armies saw the sky go red and turned for home.",
      "That mountain is Blackrock. The lands on either side of it have smoked ever since. And the Dark Irons who lived have served the Firelord from that day, down in the depths, with nobody having asked them.",
      ask = "At what point in a losing war does a ruler start to think that any help is good help?" },

    { id = "firstcask", title = "The Mountain's Share",
      "When the first cask of the season is tapped, brewers at home pour the first mug onto the stone floor. Not a splash: the whole mug. It is the mountain's share, they say, and nobody has waited longer for a drink.",
      "The tale is of a brewer too tight-fisted to waste good ale, who poured water instead. That season every cask in his cellar turned sour but one, and that one leaked. Brewers tell it without a smile.",
      ask = "What do you give up first, to something that cannot say thank you?" },

    { id = "grimbatol", title = "Grim Batol", at = 1437,
      "Up in the hills above the Wetlands stands Grim Batol, and mountaineers will show you which way to look so that you can avoid going. The Wildhammers built it after the war of the clans, and were proud of it.",
      "When the Dark Iron sorceress attacked it and the Wildhammer thane killed her inside the walls, the tale goes, her magic did not die with her. It soaked into the stone. The halls went bad, the way a mine goes bad.",
      "The Wildhammers would not live in it. They walked away from their own hold, the whole clan, and went north until they found the high country they have now. They do not like the name spoken at their tables.",
      "In the Second War the orcs of the Dragonmaw clan made Grim Batol their own. It is said they held the queen of the red dragons captive there and sent her children into battle. Nothing good has ever been lodged in it.",
      ask = "Can a place be cleaned of what was done in it, or only left alone?" },

    { id = "statues", title = "Two Stone Kings", at = 1432,
      "Travellers through the south of Loch Modan pass between two stone dwarves the height of a hillside. Back home they say these are the thanes who won the war of the clans, Bronzebeard and Wildhammer, raised by their sons.",
      "They were set to watch the way to the burnt lands, the story goes, as a warning to anyone coming north and a reminder of what the Dark Irons' fire cost. Whether a Dark Iron has ever felt warned, nobody has asked one.",
      ask = "Who is a monument really for: the ones it honours, the ones it warns, or the ones who built it?" },

    { id = "sealed", title = "The Door He Should Have Left",
      "Diggers tell this to new diggers, at night, on purpose. A prospector working alone broke through into a small chamber, they say, and in the far wall was a door of dressed stone with no handle, hinge or keyhole.",
      "There was writing on it that he could not read. He copied it down like a good League dwarf, and then, like a bad one, he fetched a pry bar instead of a scholar. It took him two days. The door opened inwards, and all at once.",
      "Here the tale splits. In one telling there was nothing behind it but another door, with the same writing. In the other he was found sitting outside the chamber, quite unharmed, and would never dig again or say why.",
      ask = "Which ending would you rather were the true one?" },

    { id = "span", title = "The Thandol Span", at = 1417,
      "Mountaineers tell this one at the bridge itself. After the war of the clans the Bronzebeards and the Wildhammers wanted a road between them that no quarrel could close, so together they built the Thandol Span.",
      "It is two great arches thrown across the gorge between Khaz Modan and the human lands, with water far below. Masons at home still use it as a measure. “Not bad” means good. “It would do for the Span” means perfect.",
      "One arch is broken now. Dark Irons came north with powder and brought it down, they say, and took the hold of Dun Modr at the southern end besides. The dwarves driven out are camped in the marsh, looking at their own walls.",
      ask = "What do you mend first: the bridge, or whatever it is in the family that keeps breaking it?" },

    { id = "magni", title = "Three Brothers",
      "Ask anyone in Ironforge about the king and you get three names. Magni Bronzebeard, who rules; Muradin, his brother, who went to the wars; and Brann, the youngest, who goes everywhere else.",
      "The talk in the taverns is that the three were as close as brothers get: one to hold the mountain, one to fight for it, and one to find out what it stands on. A tidy arrangement, the old ones say, while it lasted.",
      "Muradin was lost in the far north. Brann is away for seasons at a time and writes when he remembers. So the king sits the High Seat with two empty places near it, and a third, his daughter's, that people mention least of all.",
      ask = "What does a crown weigh when the family round it keeps getting smaller?" },

    { id = "seam", title = "The Seam Under the Tavern",
      "A tale from the mining villages: a prospector followed a thread of silver through the hillside for a whole winter, tunnelling by himself, thin with it, sure the thread would thicken to a seam round the next bend.",
      "It did thicken. It also rose. He broke through one evening into the cellar of the village tavern, between two casks, where the silver ran on under the floor and the bar. The landlady found him measuring.",
      "The village argued a long time over whether to have the silver or the tavern. Depending on the teller they chose one or the other, and regretted it. In the telling dwarves like best, they dug round the bar and propped it.",
      ask = "What would you refuse to dig up, whatever was underneath it?" },

    { id = "muradin", title = "The Brother in the North",
      "What Ironforge knows about Muradin Bronzebeard's end it knows from soldiers who came back, and few did. He had gone to the frozen north, to Northrend, hunting an old blade that the stories called Frostmourne.",
      "The prince of Lordaeron was there too, with an army, chasing the plague to its source. Muradin had known him from a boy, they say, and had taught him to hold a sword. The two went after the blade together.",
      "Only the prince came out with it, and everyone knows what the prince became. The word that reached the king was that his brother died where the sword was found. Ironforge mourned him as a dwarf should be mourned: loudly, and with the good ale.",
      ask = "What does a teacher owe a pupil, and how far north should he follow him?" },

    { id = "ram", title = "The Ram That Would Not Cross",
      "The ram breeders tell of a carter on a high pass whose lead ram stopped dead in the road one clear morning and would not take another step. He pulled, pushed, swore and offered it his own breakfast. The ram sat down.",
      "While he was still calling it names, the slope ahead let go and buried the road a spear's length deep in snow. The carter never drove that ram again. He kept it by his hearth, the story goes, and asked its opinion on most things.",
      ask = "How do you tell stubbornness from good sense before the snow comes down?" },

    { id = "brann", title = "The Brother Who Is Never Home",
      "They say in the Hall of Explorers that Brann Bronzebeard has worn out more boots than any dwarf living. The king's youngest brother could have had a seat by the forge. He chose a pack and a notebook.",
      "His accounts of far places are copied and passed round the League, and argued over line by line. As for where he is this season, ask three explorers and you will hear three deserts. He tends to turn up. So far.",
      ask = "Is it the finding that keeps an explorer going, or the not being at home?" },

    { id = "moira", title = "The King's Daughter", at = 1455,
      "Nobody in Ironforge tells this one above a murmur. King Magni has one child, a daughter, Princess Moira, and she is gone. The king believes the Dark Irons have her, down in their city under Blackrock.",
      "The word from the High Seat is that the Dark Irons took the princess, and the king has asked after her at every gate since. That is as much as anyone is told.",
      "That is what is given out, and no dwarf with sense argues it in a tavern. What the king wants is plain enough: his daughter home, and the one who took her dead. He is said to pay well for news of either.",
      "Travellers back from the south get asked the same thing at the gates: any word of her? So far the answer has been a shake of the head. The mountain has waited out worse, people say, and do not sound sure.",
      ask = "What would she want said about her at home, if anyone could ask her?" },

    { id = "ice", title = "The Hole in the Ice", at = 1426,
      "On the frozen lochs of Dun Morogh, they say, there is one fishing hole that nobody cut. It is perfectly round and it never skins over, even in cold so hard that a mug of ale freezes between the pouring and the drinking.",
      "Anglers set their stools a respectful way off and fish their own holes. Now and then some bold soul drops a line down the round one. The story is that the line always comes back up with the hook neatly straightened.",
      ask = "What would you tie to a line, if you wanted to send a message down instead?" },

    { id = "league", title = "How the League Began", at = 1455,
      "Dwarves have always dug, but for most of our history we dug for ore and threw the rest on the spoil heap. The old ones say the Explorers' League began the day somebody stopped to read what was on a broken slab.",
      "Now it has a hall in Ironforge with a library, a museum and more maps than walls to hang them on. It sends prospectors to every land that will have them and several that would rather not, and pays in travel and blisters.",
      "Miners grumble that the League has turned good diggers into people who brush dust off pots. Yet let a miner break into an old chamber, and watch whom he sends for, and how fast he runs.",
      ask = "When does a hole in the ground stop being a mine and start being a question?" },

    { id = "uldaman", title = "The Great Dig", at = 1418,
      "Every prospector in the League will tell you about Uldaman, and each tells it as if they had held the first shovel. It lies in the Badlands: a place under the rock that no dwarf built, older than any dwarf kingdom.",
      "The makers of it were the titans, the League says, the shapers of the world. The diggers found halls, sealed doors and figures of stone. Scholars came running, sure the answer to where dwarves began was a wall or two away.",
      "Then the digging opened something that had been shut on purpose. Troggs came up out of the depths in numbers nobody could count, and the diggers who could run, ran. A good many did not get the chance.",
      "Dark Irons moved into the halls after that, hunting the same secrets for their own masters. So the League's greatest find is one it can scarcely set foot in. Prospectors drink to it either way.",
      ask = "If a door was sealed by people wiser than you, how do you decide whether to open it?" },

    { id = "recruits", title = "The Left-Handed Pick",
      "New diggers in the League are sent on errands, by long custom. Fetch the left-handed pick. Ask the quartermaster for a bucket of seam-stretcher. Go and find the key to the Great Forge. They go, every one of them.",
      "The tale told afterwards is of the recruit who came back with all three. Nobody had the nerve to ask where they came from. The pick hangs in a back room of the Hall yet, it is said, and no right-handed dwarf can lift it.",
      ask = "Who is the joke on, when the fool's errand turns out to have an end?" },

    { id = "stonefolk", title = "People of Stone",
      "The League has a notion that makes old dwarves put down their mugs. It holds that our first ancestors were not born at all. The titans made them, out of living stone, to help with the shaping of the world's deep places.",
      "Earthen, the scholars call them. Somewhere along the ages, the notion goes, the stone turned to flesh, the makers left, and the people forgot. All that stayed was a love of rock and a dislike of being hurried.",
      "It is a rumour with some carvings behind it, no more. But the land itself is called Khaz Modan, and some say after Khaz'goroth, the titan smith, in the oldest tongue anyone has. Somebody remembered something, once.",
      ask = "Would it change anything to know for certain that your people were made for a purpose?" },

    { id = "troggs", title = "What the Digging Let Out", at = 1432,
      "Ask a mountaineer in Loch Modan where troggs come from and he will point at the ground, and then at the nearest League prospector. Before the great dig in the Badlands, he will tell you, there were none. Now there is hardly a hillside without.",
      "They are squat, strong, stupid and fearless, and they dig. That is the part that stings. They came up into the League's site by the loch and into the quarries of Dun Morogh, and they broke into the gnomes' city from beneath.",
      "Some scholars say, carefully, that the troggs were shut away in the same vaults where the makers kept their stone folk. Nobody at home wants the rest of that thought said out loud. They look too much like a bad drawing of us.",
      ask = "What do you owe your neighbours when it was your shovel that opened the door?" },

    { id = "round", title = "The Longest Round",
      "A tale they like in Ironforge's taverns: two old soldiers who stood the siege together in the Second War. One of them bought the last round before the gates were shut. They have argued ever since over whose turn that makes it.",
      "Each insists on paying, so neither will let the other, so every evening both buy and four mugs arrive. The landlord has stopped trying to follow it. Regulars say that if the sum ever comes out even, one of them will have to go home.",
      ask = "Which debts between friends are better left unsettled?" },

    { id = "siege", title = "When the Gates Were Shut", at = 1455,
      "In our fathers' day, as every dwarf is told, the Horde came north out of Blackrock and rolled over Khaz Modan. The holds fell one after another, the mines were taken, and the orcs worked them for their own war.",
      "Ironforge did not fall. The dwarves shut the great gates and held the mountain from inside, with the gnomes for good neighbours, while the Horde sat in the snow and learned what it is to besiege people who live in a rock.",
      "The tellers make much of what the city ate in those days: mushrooms, cave fish and whatever the brewers could spare. The forges never stopped, they say, and the ale was rationed, which is remembered as the real hardship.",
      "When the human armies pushed the Horde back south, the gates opened and the dwarves came out fighting beside them. Ask an old soldier which was better, the fighting or the fresh air, and he will take his time answering.",
      ask = "What keeps a city's spirits up when the only way out is through the enemy?" },

    { id = "debt", title = "Why We Stand with the Humans",
      "Old soldiers at home put it simply. When the Horde had us shut in our own mountain, it was the armies of the human kingdoms that marched south and broke the siege. A dwarf does not forget who came when the door was held shut.",
      "So Ironforge swore itself to the Alliance in that war and has stayed sworn, through troubles that were none of its making. Dwarven riflemen and mortar crews went north when Lordaeron called. Few of those kingdoms are left. The oath is.",
      ask = "Is an oath to an ally still owed when the ally's kingdom is gone?" },

    { id = "echo", title = "The Slow Echo",
      "There is said to be a cavern, deep in the old workings under the mountain, where the echo is late. Shout, and nothing comes back. Give up, turn to go, and then your own voice arrives, in no hurry at all.",
      "Children are told the mountain is thinking it over. Old miners say only that it is a long cavern. But the tale has a tail: now and then, people swear, the echo brings back a word or two more than was sent.",
      ask = "What would you shout into a cavern that might take its time and answer?" },

    { id = "gryphons", title = "The Riders of Aerie Peak", at = 1425,
      "Our Wildhammer cousins tell this better, and louder. In the Second War the Horde had dragons, red ones, flown by orcs. Nothing on the ground could answer them. The Wildhammers answered from the air.",
      "They rode gryphons out of the high country with storm hammers in their fists: hammers that come back to the hand, they swear, with thunder on them. A gryphon is a fraction of a dragon's size. The riders went up regardless.",
      "Ironforge dwarves like to say the Wildhammers are half wild and wholly mad. Nobody says it about that war. In that war, people say, there were dragons over the Alliance's armies and then, after the Wildhammers, fewer.",
      ask = "What sends a rider up against something ten times the size, in its own sky?" },

    { id = "kurdran", title = "The Wildhammer at the Gate", at = 1453,
      "Among the stone figures at Stormwind's gate there is one dwarf, on a gryphon. A Wildhammer will take his cap off to say the name: Kurdran, their great rider, who flew a gryphon of his own.",
      "After the Second War he went through the Dark Portal with the human expedition, to carry the fight to the orcs' own world. None of them came back. The Wildhammers do not say he is dead. They say he has not landed yet.",
      ask = "How long do you keep a perch ready for someone who flew out and has not returned?" },

    { id = "mark", title = "The Mason's Mark",
      "Every dwarven mason cuts a mark of their own somewhere in the work, small, where only another mason would look. It is not vanity, they will tell you. It is so that whoever repairs the wall knows whom to curse.",
      "The story goes that when part of an old hall in Ironforge was opened for mending, the masons found a mark nobody knew. It was in none of the guild's books. The stone it was cut in was better dressed than anything round it.",
      "They closed the wall up again and left the mark as it was. The custom now, they say, is that an apprentice is shown the place on the last day of training, and told to work as though whoever cut it will be round to check.",
      ask = "Whose good opinion do you work for, when nobody who matters will ever see the join?" },

    { id = "gnomeregan", title = "The Neighbours' House", at = 1426,
      "Dwarves tell the fall of Gnomeregan with their eyes on the table. The gnomes' city stood in the western hills of Dun Morogh, no great way from our gates, and we did not know it was dying until it was dead.",
      "It was the time of the war in the north, the tellers say, with Ironforge's soldiers away. Troggs broke up into the gnomes' lower halls. The gnomes, proud and practical, chose not to trouble their neighbours and to manage by themselves.",
      "What they tried was a poison let loose through the city, to kill the troggs where they stood. It killed gnomes as well, more than anyone likes to count, and left the place unfit to live in. The troggs are in it still.",
      "Those who got out came to Ironforge through the snow. Nobody at the gates asked them anything, the story goes. They were let in, fed, and given a corner of the city, and it has been theirs since. It is called Tinker Town.",
      ask = "How do you forgive a friend for not asking you for help?" },

    { id = "tinkertown", title = "Cousins Under One Roof", at = 1455,
      "They say in Ironforge that you can tell how long the gnomes have been with us by the plumbing. First the lifts got faster. Then the lamps stopped smoking. Then things began to hum that had never hummed before.",
      "Dwarves complain about it the way one complains about family. The gnomes mean to take their own city back one day, and say so cheerfully and often. Listen to the same dwarves then: none of them sounds eager for the quiet.",
      ask = "When does a guest become one of the household, and who gets to say so?" },

    { id = "cairn", title = "A Stone on the Cairn",
      "At the top of a pass in the mountains at home there is usually a cairn, and a traveller adds a stone on the way over. Mountaineers say it is to thank the pass. Children say it is so the hill gets taller and keeps the weather out.",
      "There is a tale of one who crossed in a hurry and added nothing, and found the same cairn waiting at the top of the next pass, and the next. On the third he gave it the best stone he could find, and after that the road went downhill.",
      ask = "What small thing do you do on every journey without quite knowing why?" },

    { id = "tram", title = "Who Dug the Tram?", at = 1455,
      "The Deeprun Tram runs from Ironforge to Stormwind under more rock than most people care to think about. The gnomes designed it, built the engines and never stop saying so. That much nobody at home disputes.",
      "But ask in a miners' tavern who cut the tunnel, and every dwarf present had an uncle on the job. Ask in Tinker Town and you will hear it was done by machine. The two tales have run side by side for as long as the tram has.",
      ask = "Who has the better claim on a thing: the one who thought of it, or the one who moved the rock?" },

    { id = "dam", title = "The Stonewrought Dam", at = 1432,
      "Any dwarf from Loch Modan will tell you about the dam, whether or not you ask. It closes the north end of the loch from wall to wall, and the faces of dwarves are carved on it, tall as cliffs, looking out over the marshes below.",
      "Everything downstream is there because the dam allows it. The Wetlands get the water it lets through and no more. Masons bring apprentices to look at it once, the story goes, and say nothing, and take them home again.",
      "Lately Dark Iron saboteurs have been caught on it with powder kegs. The mountaineers walk the top of it day and night. People in Thelsamar sleep well enough, they say, but everyone knows which way is uphill.",
      ask = "How do you live easily beside something that must never fail, not once?" },

    { id = "wager", title = "The Goblin's Drill",
      "A tavern tale, and the engineers swear it is true. A goblin came to a mining village selling a steam drill that would, he said, cut more rock in a morning than six dwarves in a week. The village had six dwarves and a week.",
      "So there was a wager. The drill went at one face and the miners at another. By noon the goblin's machine was well ahead, and louder than a rockfall. By the middle of the afternoon it was further ahead, and glowing in places.",
      "It is agreed that the drill won, shortly before it stopped being a drill. The goblin collected his winnings from a safe distance and left the pieces. The miners finished their own tunnel that week, and use his as a cold store.",
      ask = "Would you rather have the tool that is fastest, or the one that is still there tomorrow?" },

    { id = "thorium", title = "The Thorium Brotherhood", at = 1427,
      "Miners speak of the Thorium Brotherhood with a look over the shoulder. They are Dark Irons, or were: smiths and craftsmen who walked out from under the Firelord's heel and set up for themselves in the Searing Gorge.",
      "They keep a camp on the northern ridge and will trade with anybody, under any banner, who brings what they want. What they know about metal, people say, is beyond anything taught at the Great Forge. That is hard to hear.",
      "The old ones do not trust them, since they are Dark Irons. The young ones point out that they left. Both are right, as far as it goes. A dwarf who wants their secrets has to earn their good opinion, and they take their time.",
      ask = "How long after someone walks away from a bad master do they stop being judged by him?" },

    { id = "stormpike", title = "The Stormpike in the Valley", at = 1416,
      "The Stormpike recruiters tell this one way in Ironforge's taverns, and soldiers home on leave tell it another. The clan sent an expedition north into the Alterac Mountains, to a high valley, after ore and after relics.",
      "The valley was not empty. A clan of orcs, the Frostwolves, had lived there a long while, keeping to themselves. They did not take to dwarves sinking shafts in their home, and said so with axes.",
      "So now there are two fortresses in one valley, each sure it is only defending itself. The Stormpike call for volunteers every season. The Frostwolves, people say, get help from the rest of the Horde in the same way.",
      "Ask the recruiter what the fight is about and he says honour and the Alliance. Ask a soldier and she says a mine, a hill and the next hill. The relics that started it have rather dropped out of the conversation.",
      ask = "When a fight has outgrown its reason, who is the first to say so?" },

    { id = "relic", title = "The Relic",
      "The museum keepers tell this against themselves. A prospector dug up a thing of fired clay, round, with a rim and one stout handle, and was sure it was of the makers. He wrote about it at length. The League gave it a shelf and a label.",
      "It stood there a good while, much admired, until a farmer's wife up from the valleys saw it and laughed so hard she had to sit. Her grandmother had kept one just like it under the bed. The label was changed. The shelf was not.",
      ask = "How much of what sits in a museum is only something ordinary that got old?" },

    { id = "mountaineers", title = "The Mountaineers", at = 1426,
      "There is a mountaineer on every pass in Dun Morogh and Loch Modan, in all weathers, with a rifle and a pipe. The old ones say the mountain has two kinds of wall: the stone kind, and the kind that stamps its feet to keep warm.",
      "They take whoever can shoot straight and stand the cold. The joke at home is that a mountaineer will not leave the post for a trogg, a troll or a blizzard, but will come down at a run for a rumour of a fresh keg in Kharanos.",
      ask = "What makes somebody choose the coldest post there is, and keep choosing it?" },

    { id = "rams", title = "Why Dwarves Ride Rams",
      "Humans ask why dwarves ride rams when there are horses to be had. The answer given at home is that a horse must be taught not to fall off a mountain, and a ram has never once considered it.",
      "The ram breeders of Dun Morogh say a ram chooses its footing and its rider, in that order. A rider who argues about the first loses the second. A good ram knows the way home in a white-out, they swear. Nobody rushes to test it.",
      ask = "How much of trust is simply letting the other one pick the path?" },

    { id = "forge", title = "The Great Forge", at = 1455,
      "Strangers look for the middle of Ironforge at the throne. Any dwarf will tell them it is the Great Forge. It stands at the heart of the mountain, over molten rock, and the city is built in rings around its heat.",
      "The old ones claim it has burned since before the three clans fell out. Smiths work at its edge in shifts, day and night, and their apprentices learn to shout before they learn to strike.",
      "There is a saying at home for anything certain: “as sure as the Forge is lit.” Nobody has a saying for the other case. The smiths do not like the question asked, even in jest, and will find you a broom.",
      ask = "What is there in your own life that you have never once imagined going out?" },

    { id = "frostmane", title = "The Frostmane", at = 1426,
      "Children in Dun Morogh are warned off the far valleys with one word: Frostmane. They are trolls of the ice, blue-skinned and lean, and they were hunting these snows before the first dwarven road was cut.",
      "Our histories say we drove them back. Theirs, if they keep any, will say we took the mountain. They hold the cold corners now, and they raid when the winter is hard. The mountaineers never quite clear them out.",
      "The old ones say a Frostmane can stand in falling snow so still that the snow covers him, and wait there a day. It is told to frighten children. Mountaineers tell it too, and they are not smiling when they do.",
      ask = "What do the Frostmane call these mountains, and what do they tell their children about us?" },

    { id = "cask", title = "The Cask Laid Down",
      "It is a custom at home to lay down a cask of strong ale when a child is born, and to open it on the day that child finishes an apprenticeship. The longer the trade takes to learn, the better the drink at the end of it.",
      "They tell of one who went from smithing to brewing to the League and never quite finished any of them. The family's cask is said to be the finest ale in Khaz Modan by now. Nobody can be sure, and the apprentice is in no hurry.",
      ask = "Is a thing worth more for being waited for, or only older?" },

    { id = "bael", title = "The Dig at Bael Modan", at = 1413,
      "A prospector back from Kalimdor told this in the Hall of Explorers, and did not enjoy telling it. The League found signs of the makers in the south of the Barrens, at a place it named Bael Modan, and began to dig.",
      "The land belongs to the tauren, or the tauren belong to it; they put it the second way. To them the earth is a mother, and here were strangers cutting into her with picks and powder. They wanted it stopped. It did not stop.",
      "There has been blood since, on both sides. The League built a keep to guard the dig. The prospector said the finds are remarkable. He also said he had stopped being able to look at the tauren on the road.",
      ask = "Is the past worth digging for if it lies under somebody else's sacred ground?" },

    { id = "nesingwary", title = "The Hunter in the Green Hills", at = 1434,
      "There is not a dwarf with a rifle who does not know the name Hemet Nesingwary. He keeps a camp in the north of Stranglethorn, they say, with a few companions and a great many trophies, and he hunts the biggest beasts the jungle has.",
      "He wrote a book about it, and pages of it turn up all over the vale, blown out of somebody's pack. Hunters at home say the stories in it grow a little with each copy. Then they go and oil their rifles and look south.",
      ask = "Is it the beast a hunter is after, or the story to tell afterwards?" },

    { id = "darkirons", title = "A Sore Subject",
      "There is a rule in the taverns at home: nobody brings up the Dark Irons before the second round. They are dwarves. The same high king ruled their forefathers and ours. That is where the trouble with them starts.",
      "They blow up our bridges, take our holds and put powder under our dam, on the orders of a master made of fire. It would be simpler if they were monsters. An orc is an enemy. A Dark Iron is an enemy with your grandmother's nose.",
      "Some say every one of them is rotten. Others say a people enslaved cannot be judged like a people free. The argument usually ends with someone thumping the table, and it has never once been settled.",
      ask = "Is kin who became an enemy harder to fight, or only harder to forgive?" },

    { id = "uldum", title = "The Gates in the Sand", at = 1446,
      "The talk in the League lately is all of Tanaris. Somewhere in the far south of that desert, prospectors say, a valley holds a great sealed door with stone watchers before it, the makers' work beyond doubt.",
      "What lies behind it, nobody knows. Some think it kin to Uldaman, another vault. Old diggers remember what came out of the last one and suggest knocking first. The young ones are already packing water.",
      ask = "After one sealed door went badly, what would make you try a second?" },

    { id = "bones", title = "Bones in the Hill", at = 1437,
      "The League once had a dig in the hills of the Wetlands, the story goes, after the bones of great beasts turned to stone in the rock: creatures bigger than anything walking now, laid down long before there were dwarves.",
      "Then raptors came down on the camp, whole packs, and the diggers were driven off with half the bones still in the ground. Prospectors like to say the beasts were only collecting their relatives. Nobody has gone back to ask.",
      ask = "Does anything have a claim on its own ancestors' bones?" },
})

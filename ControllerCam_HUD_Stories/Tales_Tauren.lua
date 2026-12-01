-- Tales_Tauren.lua
-- What a tauren hears from the elders, or has been told since. Plain narration, honest about hearsay
-- (docs/narrative/WRITING.md). An id never changes once written.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Tauren") then return end

S.Shelf("Tauren", {
    -- The oldest stories -----------------------------------------------------------------------------------
    { id = "mists", title = "The First Morning",
      "Back home the old ones begin every telling here: before there was a plain to walk on, the Earth Mother breathed out into the first morning, and where the golden haze settled it lay down as grassland and grain.",
      "Then she passed her hands over the plains, the tale goes, and in the shade of them a people stood up out of the soil. The Shu'halo, in the old tongue. The tauren.",
      "The first thing those people did, having only just been made, was to give thanks. The elders tell that part slowly. They want the young to notice the order of things.",
      ask = "What would it be like to be shaped out of the very ground you stand on, and to know it?" },

    { id = "eyes", title = "The Earth Mother's Eyes",
      "Every calf is told that the sun and the moon are the Earth Mother's two eyes: An'she the right, bright and warm, and Mu'sha the left, pale and restful.",
      "In the first days, they say, she would close one and then the other, and that was how day and night began. A whole world watched over by someone who always kept one eye open.",
      ask = "Does a sky feel different once you have been told it is looking back?" },

    { id = "sorrow", title = "The Whispers and the Grief",
      "The elders lower their voices for this one. The first people had not walked the young world long, the tale goes, before whispers came up from far below it, and what they taught was lying and war.",
      "Some of the Shu'halo listened, and raised their hands against their own kin. It broke the Earth Mother's heart. Rather than go on seeing it, she plucked out both her eyes and flung them into the sky, where they wheel to this day.",
      "So An'she and Mu'sha follow each other round the heavens and never meet. The Earth Mother, blind now, listens instead: every wind brings her word of her children. Some say that is why thanks are spoken aloud.",
      ask = "What could the whispers have offered that seemed worth turning on kin for?" },

    { id = "stag", title = "Apa'ro Among the Stars",
      "They tell this one on clear nights. The Earth Mother made her children hunters at heart, and in the first days they tracked and tamed every wild thing there was, save one.",
      "Apa'ro, the great white stag, could not be caught. He stood so tall, they say, that his antlers combed the clouds. The hunters trailed him across the whole young world and at last had him ringed.",
      "With nowhere left to run, he jumped for the sky. His antlers caught among the stars, and there he hung, legs working, with no ground beneath him.",
      "Mu'sha, the moon, came by on her long chase after the sun and found him hanging there. She would cut him loose, she said, if he stayed to keep her company in that lonely sky. He agreed. Their child was Cenarius.",
      ask = "Was it a fair bargain, struck with someone who was caught and could not walk away?" },

    { id = "forestlord", title = "The First Druids",
      "The old ones say Cenarius, child of the moon and the white stag, grew up as much at home among the stars as under the trees, and went singing through the lonely corners of the world.",
      "In time he made friends of the Shu'halo. He taught them the speech of trees and growing things, and those who learned it were the first druids our people ever had.",
      "For many lifetimes, the tale goes, tauren ran with him on the hunt and tended the land beside him. The night elves have their own story of who learned from him first. Their tellers and ours have never sat down to compare.",
      ask = "If two peoples each remember being a teacher's first pupils, does it matter which is right?" },

    { id = "hatred", title = "The Curse from the West",
      "I was told that when the dawn age had passed, Cenarius wandered off about his own affairs, and little by little the Shu'halo forgot what he had taught. The trees stopped answering.",
      "The whispers from under the earth came back then. The people would not listen, the elders insist. All the same, a curse came upon them out of the dark country west of their plains: the centaur.",
      "They went through the tribes like fire through dry grass. The hunters fought well and it made no difference: there was always another warband. In the end the people left their old grounds to wander the plains with no home at all.",
      ask = "Why would a curse fall on the very people who refused to listen to the whispers?" },

    { id = "zaetar", title = "What Others Say of the Centaur", at = 1443,
      "A druid on the Elder Rise told me the night elves have their own account of where the centaur came from, and it is not the one we tell at home.",
      "In theirs, Cenarius had a son, Zaetar, who took up with Theradras, a princess among the spirits of stone. The centaur were their children: born of forest and earth, and as gentle as neither.",
      "The tale says those first centaur killed their own father. Theradras, grieving, is said to keep what remains of him deep in Maraudon, and that is why the clans hold the place sacred.",
      ask = "If the centaur descend from the Forestlord's own son, what are they to the peoples he taught?" },

    -- The wandering, and the home ---------------------------------------------------------------------------
    { id = "wandering", title = "The Wandering Years", at = 1413,
      "The old ones still speak of the wandering as if it ended last season. For generations the tribes had no home: only the Barrens, the herds, and wherever the centaur were not.",
      "A camp was hides and poles, and could be on a kodo's back before the cook-fire was cold. Calves learned to pack, they say, before they learned to hunt.",
      "The tribes did not travel as one, either. Each kept its own totems and its own counsel, met the others at the water, traded, quarrelled, and moved on.",
      "Through it all a hope was handed down: that one day the tribes would be gathered into a land of their own again, and the Earth Mother would hold them there. Most who repeated it never saw it happen.",
      ask = "How does a hope stay alive through generations who never see it kept?" },

    { id = "khans", title = "The Clans and Their Khans", at = 1443,
      "Hunters who have scouted Desolace say the centaur are not one people but several clans, each under its own khan: Kolkar, Magram, Gelkis, Maraudine, and the Galak away in the Needles.",
      "The Kolkar are the ones the Barrens knows, squatting on the oases. In Desolace itself the Magram and the Gelkis are at each other's throats, and have been for as long as anyone can say.",
      "The elders take a grim comfort in it. Had the clans ever agreed among themselves for a single season, they say, there might be no tribes left to tell of them.",
      ask = "What keeps a people fighting itself when it has enemies enough already?" },

    { id = "cairne", title = "The Old Chieftain", at = 1456,
      "Everyone on the Bluff has a Cairne story. The plainest is this: he was chieftain of the Bloodhoof through the worst of the centaur years, and the Bloodhoof were still there at the end of them.",
      "He is old now, and was not young then. Those who have met him say he speaks slowly and laughs easily, and still swings a war totem most warriors would struggle to lift.",
      "What the elders praise is not his strength, though. When the tribes finally had a home, he opened it to every tauren of every tribe, and did not ask who had quarrelled with whom.",
      ask = "How does one chieftain come to be trusted by tribes that never answered to anyone?" },

    { id = "strangers", title = "The Strangers from the Sea", at = 1413,
      "The elders tell it this way: in the last days of the wandering, when the centaur were pressing the Bloodhoof hard, green-skinned strangers came up from the eastern shore.",
      "They were orcs, newly landed from across the sea, led by a young warchief named Thrall. They knew nothing of Kalimdor. They found tauren fighting centaur, and they took the tauren side.",
      "Cairne Bloodhoof saw in them something he knew: a people without a home, who still honoured the spirits. He told Thrall of an oracle in the Stonetalon Mountains who might show them their path.",
      "So the first friends the tribes made in all those hunted years were strangers from another world. The old ones still shake their heads at that part.",
      ask = "Why would newcomers with troubles of their own stop to fight someone else's enemy?" },

    { id = "march", title = "The March to Mulgore", at = 1412,
      "They say the last journey of the wandering was the hardest. Cairne meant to bring the Bloodhoof to the green country of Mulgore, and the centaur meant that none of them should arrive.",
      "The caravan was kodo, great and slow, loaded with everything the tribe owned. It could not run and it could not hide. It could only keep walking.",
      "The orcs walked with it. Those who were there tell of centaur coming down on the column again and again across the Barrens, and of orc and tauren standing together around the beasts.",
      "The kodo came through. At the edge of Mulgore the two peoples parted, the orcs going north to seek their oracle. Nobody who watched them go doubted they would meet again.",
      ask = "What is owed to those who guard a road that is not their own?" },

    { id = "bluff", title = "The Raising of Thunder Bluff", at = 1456,
      "On the Bluff they tell that once the centaur were driven from Mulgore, Cairne looked for ground that could never again be taken by a charge. He chose the high mesas in the north of the plain.",
      "Lodges went up on the windswept tops, bridges were strung between the rises, and lifts were hung down the cliffs. A people who had always folded their homes at dawn built one meant to stay.",
      "Then word went out to every tribe still scattered on the plains: come, there is room. Totems that had never stood in one camp were raised side by side. The elders call that the true founding.",
      ask = "After generations on the move, how long before a place that stays put feels like home?" },

    { id = "baine", title = "The Chieftain's Son", at = 1412,
      "A story still told in Bloodhoof Village: some time after the tribes had settled, centaur carried off Baine, Cairne's son, and the heart went out of the old chieftain.",
      "A wanderer named Rexxar came to the bluffs then, part orc and part ogre they say, with a great bear at his heels. He had come to ask Cairne's help for the orcs, and found a father who would not leave his fire.",
      "So Rexxar went after the centaur himself and brought Baine back alive. Cairne rose, and marched to war beside the orcs as he had been asked. Baine keeps Bloodhoof Village now.",
      ask = "What becomes of a people in the days when their leader cannot rise?" },

    { id = "hyjal", title = "The Mountain and the Tree",
      "Those who went north with the Horde do not tell it often, and never the same way twice. What they agree on is this: demons had come into the world, and they were climbing a mountain called Hyjal.",
      "At the top stood the night elves' World Tree, and the demons' lord meant to have it. The elves could not hold the slopes alone. Nobody could have.",
      "So for once everyone stood on the same side. Humans from over the sea held the lowest camp, orcs and tauren the next above it, and the night elves the last, under the tree itself.",
      "Each line held as long as it could and then fell back. They were never meant to win, the old warriors say, only to buy time while the elves made something ready at the summit.",
      "What it was, none of ours can properly explain. Small lights rose out of the forest, they say, more than could be counted, and the demon lord was unmade at the roots of the tree. The Bluff's warriors came home quiet.",
      ask = "If old enemies stood together once on that mountain, what stops them doing it again?" },

    { id = "admiral", title = "The Admiral's Ships", at = 1445,
      "The orcs tell this one better, but it is ours as well. Not long after Durotar was founded, a fleet of human warships came out of the east under an admiral named Proudmoore.",
      "He was the father of Jaina Proudmoore, who had stood beside the Horde on Hyjal. He had not been on that mountain. To him an orc was an orc, and he fell on the coast.",
      "Thrall called on his friends. Cairne brought the tauren down from the bluffs, the Darkspear came, and even ogres. Together they drove the admiral back to Theramore, his daughter's city in the marsh.",
      "They say the daughter stood aside at the end, and that Thrall, once the admiral was dead, took his warriors home and left her city standing. Humans live there still.",
      ask = "What does it cost someone to stand aside while friends march against her own father?" },

    -- The people ---------------------------------------------------------------------------------------------
    { id = "tribes", title = "The Tribes and Their Totems", at = 1456,
      "A calf learns the tribes as a calf learns the stars: by having them pointed out. The Bloodhoof are Cairne's own, and since the Bluff was raised the others have looked to them to lead.",
      "The Runetotem have a name for learning, and it was from among them that druids came back to us. The Skychaser are known for those who speak with the spirits, and many a shaman carries that name.",
      "The Ragetotem are warriors and traders in arms. Nobody tells a Ragetotem that a blade is good enough. The Wildmane lean to the druid's path and, if the jokes are true, to wearing their hair as the wind leaves it.",
      "There are more: Thunderhorn hunters, Winterhoof herb-gatherers, and names a visitor never hears. Three of Mulgore's wells are called for tribes. Ask whose water is sweetest and settle in for a long evening.",
      ask = "What does a tribe's name promise about a stranger before they have said a word?" },

    { id = "hamuul", title = "The Druids Return", at = 1456,
      "For longer than the tribes wandered, the elders say, no tauren could do what the first druids did. The art was a thing in stories, like the white stag.",
      "Then came Hamuul Runetotem. His tribe has a name for learning, and he has Cairne's ear, they say. He learned the art among the night elves, it is said, though who taught him depends on the teller.",
      "Now Hamuul sits as Archdruid on the Elder Rise, and tauren stand in the Cenarion Circle beside the elves. Young ones of several tribes are learning what was lost.",
      "Not every night elf was glad to share it, by all accounts, and not every tauren was glad to have it from elvish hands. Hamuul seems to trouble himself with neither complaint.",
      ask = "Is a tradition relearned from strangers still the same tradition?" },

    { id = "magatha", title = "The Elder Crone", at = 1456,
      "Ask three tauren about Magatha Grimtotem and hear three opinions. She is elder crone of her tribe and keeps a lodge on the Elder Rise, a short walk from the druids.",
      "Her Grimtotem have never bound themselves to the Horde. They say she thinks Cairne too gentle with other peoples. Yet it was she, they also say, who was warmest to the Forsaken envoys. Nobody can make that fit.",
      "She is courteous to all, sharp as a thorn, and listened to more than she is liked. Cairne lets her stay and lets her speak. Whether that is wisdom or only patience, the Bluff has not decided.",
      ask = "Is a rival better kept close by the fire, or far off where she cannot be watched?" },

    { id = "grimtotem", title = "Kin Who Went Their Own Way", at = 1441,
      "Travellers on the southern roads learn it quickly: not every tauren is a friend. The Grimtotem keep their own camps, on Darkcloud Pinnacle in the Needles, in Stonetalon, in the far forests, and they guard them.",
      "They raise their own totem and attack Horde and Alliance alike. Ask them why and no answer comes. Ask on the Elder Rise and the answer is a smile.",
      "The elders say every tribe was offered a place on the Bluff, and the Grimtotem took the place without taking the friendship. Kin they remain. That is the difficulty.",
      ask = "When kin choose a different road, at what point do they stop being kin?" },

    { id = "redrocks", title = "The Red Rocks", at = 1412,
      "Every tauren knows the Red Rocks, east of Thunder Bluff. The honoured dead are brought there and laid to rest under the open sky, where, the old ones say, An'she and Mu'sha can both look in on them.",
      "The elders send the young there to stand a while and listen. The ancestors are said to speak at the Red Rocks, though seldom in words, and never when asked outright.",
      ask = "What is worth asking of those who walked before, if they might answer?" },

    { id = "rites", title = "The Rites of the Earth Mother", at = 1412,
      "It is the custom in Mulgore that the young are tested before they go up to Thunder Bluff. The elders call the tests the rites of the Earth Mother: strength, then vision, then wisdom.",
      "Strength is the plainest: go out and deal with what threatens the camp. For vision, they say, a seer brews a draught, and whoever drinks it follows a spirit across the plain to learn where it leads.",
      "Wisdom comes last, and it is the quietest. The young one walks to the Red Rocks and stands among the ancestors. What is said there is not repeated.",
      ask = "Why might a people test wisdom last, after strength and vision?" },

    { id = "spiritwalkers", title = "The Spirit Walkers",
      "The old ones speak of spirit walkers with care. They are tauren who stand nearer the ancestors than the rest of us: near enough, it is said, to step half out of the world and walk as a ghost does.",
      "Some tell that a spirit walker carries the memories of the long dead, and can call a fallen warrior's spirit back to its body. I have only heard this from people who heard it from someone else.",
      ask = "Whose memories would be worth carrying, if they could be handed down whole?" },

    { id = "kodo", title = "Travelling with Kodo",
      "No telling of the wandering leaves out the kodo. The great beasts carried the lodges, the old, the young and the war drums, and asked for nothing but grass.",
      "A kodo is not owned, we are taught, only travelled with. One that refuses its load has its reasons, and a wise rider goes and finds out what they are.",
      ask = "What does a beast of burden make of the miles it carries others across?" },

    { id = "kodograve", title = "Where the Kodo Go", at = 1443,
      "Hunters back from Desolace speak of a valley there heaped with kodo bones. When a kodo feels its end coming, they say, it leaves the herd and walks to that place, however far.",
      "Nobody leads them, and nobody has seen one turn back. Goblins pick the bones over for sale, it is said. No tauren I ever heard tell of it thought that was right.",
      ask = "How does a kodo that has never been there know the way?" },

    -- Neighbours, friends and others ------------------------------------------------------------------------
    { id = "warchief", title = "The Warchief Who Listens", at = 1454,
      "Ask an elder why the tribes trusted the orcs, and the answer is not their axes. It is that their young warchief, Thrall, is a shaman, and speaks to wind and earth as our own spirit-talkers do.",
      "The orcs had lost that road once, the story goes, paid dearly for it, and found it again. The tribes, who had forgotten things of their own, understood that better than most.",
      ask = "Why is a stranger easier to trust for listening to the same spirits?" },

    { id = "cenarius", title = "The Death of the Forestlord", at = 1440,
      "This is not told at the orcs' fires, though they do not deny it either. When the Horde first came to Kalimdor, a band of orcs was felling trees in Ashenvale, and Cenarius himself came against them.",
      "They were the Warsong, under Grom Hellscream. Hard pressed, the tale goes, they drank from a well that a demon had fouled with its own blood. It made them terrible, and they brought the Forestlord down.",
      "The same Cenarius who taught the first druids, in our telling. The blood had made the Warsong the demon's creatures, and it took Thrall himself to pull Hellscream back out of it.",
      "Hellscream died killing that demon, and the orcs say their people's curse died with it. The elders accept this. Then they look at the stumps in Ashenvale and say nothing for a while.",
      ask = "Can a wrong done under a curse be weighed against the deed that ended the curse?" },

    { id = "windriders", title = "How the Wyverns Were Won", at = 1442,
      "The wind rider masters tell that the wyverns of Stonetalon were not always friends of the Horde. When Thrall's orcs first climbed those mountains, harpies were keeping wyverns caged.",
      "The orcs broke the cages, and the wyverns, who are no dumb beasts, chose to carry them. That is the tale, at least. It would explain why a wyvern is asked for a flight and never ordered.",
      ask = "What makes a free creature decide to carry someone on its back?" },

    { id = "forsaken", title = "Speaking for the Dead", at = 1458,
      "The way it is told on the Bluff, when the Forsaken first sent envoys to the Horde the orcs wanted little to do with them. Walking dead, out of a plague land, led by a queen nobody knew.",
      "It was tauren who argued for them. The dead had been made what they were against their will, the elders said, and had broken free; perhaps what was done could yet be mended. Hamuul Runetotem is named as one who said so.",
      "So they were let in, and given a corner by the Pools of Vision. Whether anything has been mended since, nobody on the Bluff will say. Some elders now wonder aloud what it was they vouched for.",
      ask = "How long does one go on answering for a stranger one has spoken up for?" },

    { id = "baelmodan", title = "The Diggers at Bael Modan", at = 1413,
      "At Camp Taurajo they talk a good deal about the dwarves. Far in the south of the Barrens the bearded folk have torn open a great pit they call Bael Modan, and raised a stone keep to guard it.",
      "They are looking for the works of some ancient makers, it is said, hoping to learn where dwarves came from. Tauren who roamed that country say they were driven off it without so much as a word.",
      "Not everyone has let it rest. Travellers on the southern road tell of a lone tauren who keeps watch near the keep and asks whoever passes to help him pay the dwarves back. Few at Taurajo call him wrong.",
      ask = "Can a people find where they came from by digging in someone else's home?" },

    { id = "thorns", title = "The Thorns of the Boar God", at = 1413,
      "The quillboar have a story too, as a shaman once explained it. In an age before our tribes' memory a great boar spirit, Agamaggan, fell in battle, and where his blood soaked the ground, giant thorns grew.",
      "The quillboar call themselves his children. They dig their warrens under those brambles and guard them to the death. We call them raiders. They would call themselves keepers of a grave.",
      ask = "How different is guarding a boar god's thorns from guarding the Red Rocks?" },

    { id = "oldcity", title = "The City Under the Leaves", at = 1444,
      "In Camp Mojache they say the forest of Feralas is younger than what lies in it. Long before any tauren hunted there, elves raised a great city among the trees, a place of scholars and sorcery.",
      "Something ended that age. The night elves speak of a breaking of the world and do not care to say more to outsiders. The city stood on, all but empty, and the roots went to work on it.",
      "Ogres found it in the end. The Gordunni and their kin moved into halls they could never have built, and it goes by an ogre's sort of name now: Dire Maul.",
      "The hunters tell that the ogres there choose a king in the simplest way there is: whoever kills the old one is the new one. And all the while, they say, old elvish magic hums on somewhere under their feet.",
      ask = "What does a ruin keep of its builders once someone else is living in it?" },

    { id = "dreamdoor", title = "The Green Dragons' Door", at = 1444,
      "Past the Twin Colossals, the Mojache hunters say, stands a great tree with an archway at its foot, and green dragons that let nobody near.",
      "The druids call what lies beyond it the Dream: the world, as they explain it, the way it would be had nobody ever taken an axe or a plough to it. They speak of walking there. They do not offer to take anyone along.",
      ask = "If there were a door to the world as it was before anyone changed it, who should go through?" },

    { id = "echeyakee", title = "The White Lion", at = 1413,
      "Hunters in the Barrens speak of a white lion that leads the savannah prides. They call him Echeyakee, which in our tongue is something like Whitemist, for the way he comes and goes.",
      "He is on a herd before it has smelled him and gone before the dust settles, they say. Some hunters claim he can be called with a horn. Having called him, they add, one had better have meant it.",
      ask = "What sets one animal so far apart that hunters give it a name?" },

    -- Small tales: the hunt, the weather, the elders --------------------------------------------------------
    { id = "twohides", title = "The Hunter Who Took Two",
      "An elder told this at a hunting camp. There was once a young hunter, quick and sure, who came on two plainstriders drinking and brought both down, though one would have fed the fire.",
      "No one scolded. The old hunters only asked which of the two the thanks had been meant for. The hunter could not say. It is hard to mean a thing twice in one breath.",
      "The second bird was eaten, of course; nothing was wasted. But the way the elder told it, that hunter carried one arrow fewer ever after, and would never explain why.",
      ask = "How does a hunter tell where need ends and wanting begins?" },

    { id = "grass", title = "Reading the Grass",
      "Back home they say a tauren who cannot smell rain coming has been indoors too long. The plains give plenty of warning: the swoops fly low, the kodo turn their tails to the wind, the grass shows its pale side.",
      "The oldest sign is the quiet. Just before a real storm the prairie dogs stop calling and even the wind seems to wait. An elder will be tying down the lodge by then, without having looked up once.",
      ask = "What signs does this land give before its weather turns, and who here can read them?" },

    { id = "lift", title = "The Calf and the Lift", at = 1456,
      "They tell on the Bluff of a calf, newly come up from the plains, who would not step onto the lift. Not for sweet bread, not for scolding. The calf had seen how far down the ground was, and had drawn conclusions.",
      "An old lift-keeper finally sat down beside the calf and admitted that the lift frightened everyone, and that the trick was to complain loudly the whole way. The calf has ridden it complaining ever since.",
      ask = "Is a fear lighter to carry once someone older admits to it too?" },

    { id = "wolfshare", title = "The Wolves' Share",
      "I heard this from hunters at a fire: in some camps it is the custom, after a kill on the open plain, to leave a portion where the prairie wolves can find it.",
      "Ask why and there are three answers. The wolves were hunting here first. A fed wolf does not follow anyone home. And the Earth Mother has more children than the ones who build fires. Each hunter picks a favourite.",
      ask = "Which of the three reasons would be enough on its own?" },

    { id = "pipe", title = "The Evening Pipe",
      "There is a saying about peacebloom: it is smoked at dusk because that is when the day needs settling. The flower grows everywhere, asks for nothing, and takes the edge off a quarrel better than any speech.",
      "Another saying has it that the smoke carries a little of what was said round the fire up to the ancestors. Which is why, an elder once remarked, it is wise to say at least one sensible thing before the pipe goes out.",
      ask = "If only one thing said today were carried up to be heard, which should it be?" },

    { id = "oldkodo", title = "The Old Kodo Who Knew the Way", at = 1413,
      "They tell of a dry season in the wandering years when a small camp lost the trail to water. The scouts came back with nothing. The skins were empty and the calves had stopped asking.",
      "There was an old kodo in that herd, slow, half blind, kept on out of affection. On the third morning she simply got up and began to walk, away from where anyone thought water could be.",
      "They followed, having no better plan. By nightfall she had brought them to a seep under a rock shelf that no living tauren had known about. But she had been there before, with someone, once.",
      ask = "How much does an old animal remember that nobody thinks to ask about?" },

    { id = "drythunder", title = "Thunder Without Rain", at = 1413,
      "The Barrens have a kind of storm the elders feared more than any centaur: all thunder and no rain. Lightning walks across dry grass, and where it steps, the plain burns.",
      "In the wandering years, they say, a camp watched the thunder lizards. Those beasts feel a storm in their hides. When the lizards began to drift all one way, the wise packed up and went the same way.",
      "After such a fire the ground is black for a season, and then greener than anywhere. The herds come back to it first. The old ones never called the fire cruel. They called it the plain turning over in its sleep.",
      ask = "Is a fire that leaves greener grass behind a harm, or a slow kind of help?" },

    { id = "stew", title = "The Stranger's Stew",
      "A tale from the first seasons of the friendship: an orc, a guest at a tauren fire, was asked to add something to the pot, as a guest is. The orc was honoured, and emptied in a whole pouch of some red spice from home.",
      "Good manners do not allow refusing food a guest has seasoned. The elders ate. Tears ran into their manes. One is said to have praised the dish in a voice like wind through a cracked reed.",
      "The orc, moved to have pleased such stern old warriors, sent a larger pouch as a gift the next season. It is still handed down in that camp, unopened, with great ceremony.",
      ask = "How much discomfort is a guest's good opinion worth?" },

    { id = "hoofprint", title = "The Centaur's Hoofprint",
      "In the wandering years every calf was taught to read a hoofprint before anything else, the old ones say. A zhevra's track and a centaur's look much alike in dust. The difference could be a whole camp.",
      "The teaching went: a herd wanders and stops to graze, so its trail is ragged. Centaur go where they mean to go, in a line, and somewhere beside the hooves there is the drag-mark of a spear butt.",
      "Elders still point out tracks to the young in Mulgore, where there are no centaur left to find. Ask why and they say a thing learned at such cost should not be put down just because it has grown light.",
      ask = "Which lessons should be kept once the danger that taught them is gone?" },

    { id = "carver", title = "The Unfinished Face",
      "There is a story of a totem carver, a long time ago, whose poles were the pride of every camp that had one. Each face on them was a spirit or an ancestor, and each was perfect, save one.",
      "Near the foot of every pole the carver left one face rough: blocked out, eyes not yet opened. People assumed the old one had run short of time. It happened on every pole for a lifetime.",
      "Asked at last, the carver said only that a totem ought to have room for whoever has not happened yet. Some carvers on the Bluff still do it. Others think it an excuse for stopping early.",
      ask = "Who would the unfinished face be for, on a totem raised today?" },

    { id = "drums", title = "Drums Across the Plain",
      "Before the Bluff, the story goes, camps spoke to each other by drum. A kodo-hide drum carries far over flat ground, and each tribe had its beats for water, for danger, for come and for stay away.",
      "They also tell of the young drummer who mixed up two of them and summoned three camps at a run to what turned out to be a wedding. The feast was stretched thin. It is said nobody minded for long.",
      ask = "What would be worth saying if anyone for miles around could hear it?" },

    { id = "plainstrider", title = "Catching a Plainstrider", at = 1412,
      "Back in Mulgore it is common knowledge: every calf tries, sooner or later, to catch a plainstrider on foot. It is not a rite and nobody asks it of them. The bird simply looks so catchable, right up until it is a dot on the horizon.",
      "The elders watch from the shade and say nothing. They all tried it too. One calf did manage it, the story goes, by sitting perfectly still until a bird walked up to look. Nobody remembers the calf's name. Only the method.",
      ask = "Why do the old ones let the young chase what cannot be caught that way?" },

    { id = "swoop", title = "The Swoop's Supper", at = 1412,
      "A fisher at Stonebull Lake told me of the best catch of a lifetime: a fish as long as an arm, landed after half a morning, and laid on the bank while a pipe was lit to honour it.",
      "A swoop took it between one puff and the next. The fisher watched it go, small against the bluffs, and finished the pipe anyway. “The thanks were already given,” was the reasoning. “Someone else collected, that is all.”",
      ask = "Does a catch still count once the thanks are given and the fish is gone?" },

    { id = "snow", title = "The First Snow",
      "A traveller back from the far north told the Bluff about snow. Not the white on distant peaks that everyone has seen, but snow falling: the sky coming down in cold feathers, without a sound.",
      "The traveller had stood in it a long while, unsure whether to give thanks or take cover. The elders asked how the grass fared under it. “Asleep,” the traveller said, “and it wakes.” They liked that best of all.",
      ask = "What is it like for a land to spend part of every year asleep?" },

    { id = "doorflap", title = "Which Way the Door Faces",
      "In some camps the lodge door is set to face the sunrise, so that An'she is the first guest of the day. The old ones say a morning greeted properly goes better. They cannot prove it, and have never needed to.",
      "There is a tale of a stubborn lodge-builder who faced the door west, to watch the sunsets instead. Nothing bad happened. That is the whole tale. Elders tell it when the young ask what becomes of those who break small customs.",
      ask = "How many customs are kept because they matter, and how many because nobody tried otherwise?" },

    { id = "wellpath", title = "The Well and the Path",
      "An old joke, told as a tale: two elders in one camp argued for most of their lives over a single question. Which came first, the water hole or the trail that led to it?",
      "One said nobody walks to water that is not there. The other said nobody finds water without walking. Each outlived several listeners. The camp laid them to rest side by side, the story goes, facing the water, along the trail.",
      ask = "Which did come first, and is there any way left to find out?" },

    -- More from the elders and the road ---------------------------------------------------------------------
    { id = "oracle_peak", title = "The Seer in the Peaks", at = 1442,
      "The elders who walked with the caravan tell it this way: once the orcs had seen the Bloodhoof safely to Mulgore, Cairne told their young warchief of a seer high in the Stonetalon peaks who might show him where his people were meant to go.",
      "So the orcs climbed, through passes full of harpies, with their own warbands scattered behind them. The tribes did not go up with them, as the elders tell it. There was a home to be made, and it was not our road.",
      "The word that came back down was strange. The seer was no spirit and no shaman. He was a human, or had been once, and he could take the shape of a black bird when it suited him.",
      "Stranger still, he had called the human sorceress to the same cave by another road, and told orcs and humans together that only side by side could they stand against what was coming. That road ran on to Hyjal.",
      ask = "If a seer sends two old enemies to the same cave, whose side is he on?" },

    { id = "naralex", title = "The Dreamer Under the Barrens", at = 1413,
      "At Camp Taurajo they tell of a night elf druid named Naralex, who came to the Barrens not long ago with a few followers and looked at the yellow grass the way a healer looks at a fever.",
      "He meant to make it green, the story goes. In the north of the Barrens there are caves where hot breath comes up out of the ground, and he went down into them to dream the land well again.",
      "Druids walk in dreams, the Elder Rise teaches, and the dream he walked went bad. Something in it turned on him. He sleeps down there still, they say, and cannot wake, and the caves have gone strange around him.",
      "His followers changed as well. They call themselves the Druids of the Fang now, serpents come when they call, and the beasts in the caves are swollen and wrong. A few of his own people still try to wake him.",
      "The old ones at Taurajo are not unkind about him, but they shake their heads. The Barrens is not a sick forest, they say. It is grassland, and it was well. Nobody thought to ask the grass what it wanted to be.",
      ask = "How does a healer tell a land that is sick from a land that is only not the one they would have chosen?" },

    { id = "nighthaven", title = "Low Doors in Nighthaven", at = 1450,
      "A druid on the Elder Rise once told me about her first journey to Moonglade: a high green valley in the north, ringed by mountains, where nobody of any banner is supposed to raise a hand to anyone.",
      "The village there, Nighthaven, is shared. Night elf druids and tauren druids keep house side by side and answer to the Cenarion Circle before any chieftain or priestess. The elves built most of it, which was her first difficulty.",
      "Every door had been made for somebody slender. She spent her first season stooping and her second learning which beams she had already met. The elves, she said, were far too polite to laugh until she did.",
      "What stayed with her was the evenings: elves and tauren along the lake shore, neither people saying much, both listening to the same water. She said she had never heard two peoples be so quiet together.",
      ask = "What do two peoples share when they sit by the same water and say nothing?" },

    { id = "lent_calf", title = "The Lent Calf",
      "The old ones say that in the wandering years, when two tribes had quarrelled hard enough to remember it, they would sometimes settle it at the water by lending each other a calf for a season.",
      "Each calf lived in the other tribe's camp: ate at its fires, learned its songs and its totems, carried its water. Nobody raids a camp that is raising one of their own young. That was the reasoning.",
      "They tell of one lent calf who was never given back. Both tribes moved on from the water before the season was out, as tribes did, and in different directions. He grew up among strangers' totems and was never sure, later, which were his.",
      "He became, the tale says, the one both tribes sent for whenever they had to talk. Neither trusted him. He was simply the one person each was certain the other would not harm.",
      ask = "Is someone raised between two peoples a bridge, or only somebody left standing in the middle of one?" },

    { id = "ghostwalker", title = "How Ghost Walker Post Got Its Name", at = 1443,
      "Nobody agrees on why the tauren camp in Desolace is called Ghost Walker Post. The scouts there are weary of the question, and they give it to the newest of them to answer.",
      "One answer: the first to camp there woke every night to tauren walking past the fires in a long line, with hides and totems and kodo, making no sound at all. In the morning the dust had no tracks in it.",
      "Those who tell it that way say it was the wandering tribes, still on the move in that grey country, because nobody ever went back to tell them they could stop. The elders on the Bluff call it a camp story and talk of something else.",
      "The other answer is that the name is for the scouts themselves, who go about the waste so quietly among so many centaur that they might as well be ghosts. The scouts prefer that one. Few of them believe it.",
      ask = "If the wandering tribes did still walk out there, how would anyone tell them they were home?" },

    { id = "harpysong", title = "The Song on Windfury Ridge", at = 1412,
      "Calves in Mulgore are warned away from Windfury Ridge, where the harpies roost in the north-west of the plain. Not for the claws, the elders say. For the singing.",
      "Harpies sing at dusk, and it is said to sound like someone calling a name from far off. A young hunter followed it once, the tale goes, certain it was a sister's voice. The sister was at home, making supper.",
      ask = "What would a song have to sound like to make someone forget where their own family was?" },

    { id = "envoyroof", title = "Sleeping Above the City", at = 1458,
      "Thunder Bluff has a story about one of its envoys to the Undercity. The Forsaken gave her a room below, dry, quiet and well kept, and she lay awake in it until she could hear her own heart counting.",
      "On the second night she carried her bedroll up into the ruins and slept among the broken stones, under the grey sky. The Deathguards thought it very odd. One of them, they say, brought her a blanket all the same.",
      ask = "Why would one of the dead keep a blanket, and why give it to the living?" },

    { id = "venture_kodo", title = "The Kodo and the Machine", at = 1412,
      "Goblins of the Venture Company dug a mine into the hills of Mulgore without asking anyone, and brought their machines with them: walking things of iron that cut and haul and never tire.",
      "A herder tells of a kodo bull that met one of those machines on a narrow track. Neither would give way. The goblin inside shouted and pulled at his levers. The kodo looked at it a while, leaned, and walked on.",
      "The machine was found at the foot of the slope, the goblin unhurt and very angry. The bull grazed near the mine for the rest of that season, they say, and nobody from the company would go out that way.",
      ask = "Does a land ever choose a beast to speak for it?" },

    { id = "seasonhide", title = "The Hide of Seasons",
      "Some camps in the wandering years kept a painted hide: one small picture for every season, added at the turning. A hard winter, a good hunt, a wedding, a raid, the year the river moved.",
      "It was rolled with the lodge and painted by whoever had the steadiest hand. An elder could read a whole lifetime back from it, and settle any argument about which year a thing had happened.",
      "They say one camp's hide ran out of room in the very season the tribes came to Mulgore. It was laid with the honoured dead at the Red Rocks, and a new one begun. The first picture on it is a bluff.",
      ask = "What would the one small picture for this season be?" },

    { id = "eartoground", title = "An Ear to the Ground",
      "Every calf is shown how to lay an ear to the earth and listen. A herd on the move can be heard through the ground long before it is seen, and the old ones could tell kodo from zhevra by the beat alone.",
      "There was an elder, they say, who listened one morning and heard something else: a slow, steady knocking, far off and far down. Picks. That was how her camp first learned the dwarves had come to dig.",
      ask = "What else might be heard through the ground, by someone who knew how to listen?" },
})

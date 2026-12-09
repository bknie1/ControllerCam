-- Tales_Tauren.lua
-- What a tauren hears from the elders, or has been told since. Plain narration, honest about hearsay
-- (docs/narrative/WRITING.md). An id never changes once written.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Tauren") then return end

S.Shelf("Tauren", {
    -- The oldest stories -----------------------------------------------------------------------------------
    { id = "mists", title = "The First Morning",
      "Back home the old ones begin every telling in the same place. Before there was a plain to walk on, the Earth Mother breathed out into the first morning, and where the golden haze settled, it lay down as grass and grain.",
      "Then she passed her hands over the plains, and in their shade a people stood up out of the soil. The Shu'halo, in the old tongue. The tauren.",
      "The first thing those people did, having only just been made, was to give thanks. The elders tell that part slowly, so the young will notice what came first.",
      ask = "What did those first people say, giving thanks with nobody to teach them how?" },

    { id = "eyes", title = "The Earth Mother's Eyes",
      "Every calf is told that the sun and the moon are the Earth Mother's two eyes. An'she is the right, bright and warm, and Mu'sha the left, pale and restful.",
      "In the first days she would close one and then the other, and that was how day and night began. A whole world, watched over by someone who always kept one eye open.",
      ask = "Which eye did she close first, the bright one or the pale one?" },

    { id = "sorrow", title = "The Whispers and the Grief",
      "The elders lower their voices for this one. The first people had not walked the young world long before whispers came up from far below it, and what they taught was lying and war.",
      "Some of the Shu'halo listened, raised their hands against their own kin, and broke the Earth Mother's heart. Rather than go on seeing it, she plucked out both her eyes and flung them into the sky, where they wheel to this day.",
      "So An'she and Mu'sha follow each other round the heavens and never meet. The Earth Mother, blind now, listens instead, and every wind brings her word of her children. Some say that is why thanks are spoken aloud.",
      ask = "What could the whispers have offered that seemed worth turning on kin for?" },

    { id = "stag", title = "Apa'ro Among the Stars",
      "They tell this one on clear nights. The Earth Mother made her children hunters at heart, and in the first days they tracked and tamed every wild thing there was, save one.",
      "Apa'ro, the great white stag, could not be caught. He stood so tall that his antlers combed the clouds. The hunters trailed him across the whole young world and at last had him ringed.",
      "With nowhere left to run, he jumped for the sky. His antlers caught among the stars, and there he hung, legs working, with no ground beneath him.",
      "Mu'sha, the moon, came by on her long chase after the sun and found him hanging there. She would cut him loose, she said, if he stayed to keep her company in that lonely sky. He agreed. Their child was Cenarius.",
      ask = "Did Apa'ro ever miss the ground, up there in the moon's company?" },

    { id = "forestlord", title = "The First Druids",
      "In the old tellings, Cenarius, child of the moon and the white stag, grew up as much at home among the stars as under the trees, and went singing through the lonely corners of the world.",
      "In time he made friends of the Shu'halo. He taught them the speech of trees and growing things, and those who learned it were the first druids our people ever had.",
      "For many lifetimes tauren ran with him on the hunt and tended the land beside him. The night elves have their own story of who learned from him first. Their tellers and ours have never sat down to compare.",
      ask = "What would the two sets of tellers find, if they ever did sit down to compare?" },

    { id = "hatred", title = "The Curse from the West",
      "I was told that when the dawn age had passed, Cenarius wandered off about his own affairs, and little by little the Shu'halo forgot what he had taught. The trees stopped answering.",
      "The whispers from under the earth came back then. The people would not listen, the elders insist. All the same, the centaur came on them like a curse, out of the dark country west of their plains.",
      "They went through the tribes like fire through dry grass. The hunters fought well, and there was always another warband. In the end the people left their old grounds to wander the plains with no home at all.",
      ask = "Why would a curse fall on the very people who refused to listen to the whispers?" },

    { id = "zaetar", title = "What Others Say of the Centaur", at = 1443,
      "A druid on the Elder Rise told me the night elves have their own account of where the centaur came from, and it is not the one we tell at home.",
      "In theirs, Cenarius had a son, Zaetar, who took up with Theradras, a princess among the spirits of stone. The centaur were their children, born of forest and earth, and as gentle as neither.",
      "In that telling, those first centaur killed their own father. Theradras, grieving, is said to keep what remains of him deep in Maraudon, and that is why the clans hold the place sacred.",
      ask = "Do the centaur clans tell it that way themselves?" },

    -- The wandering, and the home ---------------------------------------------------------------------------
    { id = "wandering", title = "The Wandering Years", at = 1413,
      "The old ones still speak of the wandering as if it ended last season. For generations the tribes had no home, only the Barrens, the herds, and wherever the centaur were not.",
      "A camp was hides and poles, and could be on a kodo's back before the cook-fire was cold. Calves learned to pack before they learned to hunt.",
      "The tribes did not travel as one, either. Each kept its own totems and its own counsel, met the others at the water, traded, quarrelled, and moved on.",
      "Through it all a hope was handed down, that one day the tribes would be gathered into a land of their own again, and the Earth Mother would hold them there. Most who repeated it never saw it happen.",
      ask = "Who was the last of them to say that hope aloud, the season before Mulgore?" },

    { id = "khans", title = "The Clans and Their Khans", at = 1443,
      "Hunters who have scouted Desolace say the centaur are several clans, each under its own khan. There are the Kolkar, the Magram, the Gelkis, the Maraudine, and the Galak away in the Needles.",
      "The Kolkar are the ones the Barrens knows, squatting on the oases. In Desolace itself the Magram and the Gelkis are at each other's throats, and nobody at Ghost Walker Post remembers a time they were not.",
      "The elders take a grim comfort in it. Had the clans ever agreed among themselves for a single season, there might be no tribes left to tell of them.",
      ask = "What are the Magram and the Gelkis fighting over, out there in all that grey?" },

    { id = "cairne", title = "The Old Chieftain", at = 1456,
      "Everyone on the Bluff has a Cairne story. The plainest goes like this. He was chieftain of the Bloodhoof through the worst of the centaur years, and the Bloodhoof were still there at the end of them.",
      "He is old now, and was not young then. Those who have met him say he speaks slowly and laughs easily, and still swings a war totem most warriors would struggle to lift.",
      "The elders praise something else, though. When the tribes finally had a home, he opened it to every tauren of every tribe, and did not ask who had quarrelled with whom.",
      ask = "What did the other tribes' elders say, the day Cairne opened the Bluff to them?" },

    { id = "strangers", title = "The Strangers from the Sea", at = 1413,
      "The elders tell it this way. In the last days of the wandering, when the centaur were pressing the Bloodhoof hard, green-skinned strangers came up from the eastern shore.",
      "They were orcs, newly landed from across the sea, led by a young warchief named Thrall. They knew nothing of Kalimdor. They found tauren fighting centaur, and they took the tauren side.",
      "Cairne Bloodhoof knew a people without a home when he saw one, and these still honoured the spirits. He told Thrall of an oracle in the Stonetalon Mountains who might show them their path.",
      "So the first friends the tribes made in all those hunted years were strangers from another world. The old ones still shake their heads at that part.",
      ask = "Why would newcomers with troubles of their own stop to fight someone else's enemy?" },

    { id = "march", title = "The March to Mulgore", at = 1412,
      "They say the last journey of the wandering was the hardest. Cairne meant to bring the Bloodhoof to the green country of Mulgore, and the centaur meant that none of them should arrive.",
      "The caravan was kodo, great and slow, loaded with everything the tribe owned. It could not run and it could not hide. It could only keep walking.",
      "The orcs walked with it. Those who were there tell of centaur coming down on the column again and again across the Barrens, and of orc and tauren standing together around the beasts.",
      "The kodo came through. At the edge of Mulgore the two peoples parted, the orcs going north to seek their oracle. Nobody who watched them go doubted they would meet again.",
      ask = "Did any of those orcs ever come back to see Mulgore green?" },

    { id = "bluff", title = "The Raising of Thunder Bluff", at = 1456,
      "On the Bluff they tell that once the centaur were driven from Mulgore, Cairne looked for ground that could never again be taken by a charge. He chose the high mesas in the north of the plain.",
      "Lodges went up on the windswept tops, bridges were strung between the rises, and lifts were hung down the cliffs. A people who had always folded their homes at dawn built one meant to stay.",
      "Then Cairne sent to every tribe still scattered on the plains. “Come, there is room.” Totems that had never stood in one camp were raised side by side. The elders call that the true founding.",
      ask = "After generations on the move, how long before a place that stays put feels like home?" },

    { id = "baine", title = "The Chieftain's Son", at = 1412,
      "They still tell it in Bloodhoof Village. Some time after the tribes had settled, centaur carried off Baine, Cairne's son, and the heart went out of the old chieftain.",
      "A wanderer named Rexxar came to the bluffs then, part orc and part ogre, they say, with a great bear at his heels. He had come to ask Cairne's help for the orcs, and found a father who would not leave his fire.",
      "So Rexxar went after the centaur himself and brought Baine back alive. Cairne rose, and marched to war beside the orcs as he had been asked. Baine keeps Bloodhoof Village now.",
      ask = "What did Baine tell his father about the bear?" },

    { id = "hyjal", title = "The Mountain and the Tree",
      "Those who went north with the Horde do not tell it often, and never the same way twice. What they agree on is that demons had come into the world and were climbing a mountain called Hyjal.",
      "At the top stood the night elves' World Tree, and the demons' lord meant to have it. The elves could not hold the slopes alone. Nobody could have.",
      "So for once everyone stood on the same side. Humans from over the sea held the lowest camp, orcs and tauren the next above it, and the night elves the last, under the tree itself.",
      "Each line held as long as it could and then fell back. They were never meant to win, the old warriors say, only to buy time while the elves made something ready at the summit.",
      "What it was, none of ours can properly explain. Small lights rose out of the forest, more than could be counted, and the demon lord was unmade at the roots of the tree. The Bluff's warriors came home quiet.",
      ask = "What did the Bluff's warriors see up there, to come home so quiet?" },

    { id = "admiral", title = "The Admiral's Ships", at = 1445,
      "The orcs tell this one better, but it is ours as well. Not long after Durotar was founded, a fleet of human warships came out of the east under an admiral named Proudmoore.",
      "He was the father of Jaina Proudmoore, who had stood beside the Horde on Hyjal. He had not been on that mountain. To him an orc was an orc, and he fell on the coast.",
      "Thrall called on his friends. Cairne brought the tauren down from the bluffs, the Darkspear came, and even ogres. Together they drove the admiral back to Theramore, his daughter's city in the marsh.",
      "They say the daughter stood aside at the end, and that Thrall, once the admiral was dead, took his warriors home and left her city standing. Humans live there still.",
      ask = "What does it cost someone to stand aside while friends march against her own father?" },

    -- The people ---------------------------------------------------------------------------------------------
    { id = "tribes", title = "The Tribes and Their Totems", at = 1456,
      "A calf learns the tribes the way it learns the stars, by having them pointed out. The Bloodhoof are Cairne's own, and since the Bluff was raised the others have looked to them to lead.",
      "The Runetotem have a name for learning, and it was from among them that druids came back to us. The Skychaser are known for those who speak with the spirits, and many a shaman carries that name.",
      "The Ragetotem are warriors and traders in arms. Nobody tells a Ragetotem that a blade is good enough. The Wildmane lean to the druid's path and, if the jokes are true, to wearing their hair as the wind leaves it.",
      "There are more, the Thunderhorn hunters and the Winterhoof herb-gatherers among them, and names a visitor never hears. Three of Mulgore's wells are named for tribes. Ask whose water is sweetest and settle in for a long evening.",
      ask = "Which of the three wells does have the sweetest water?" },

    { id = "hamuul", title = "The Druids Return", at = 1456,
      "For longer than the tribes wandered, the elders say, no tauren could do what the first druids did. The art was a thing in stories, like the white stag.",
      "Then came Hamuul Runetotem, who has Cairne's ear. He learned the art among the night elves, though who taught him depends on the teller.",
      "Now Hamuul sits as Archdruid on the Elder Rise, and tauren stand in the Cenarion Circle beside the elves. Young ones of several tribes are learning what was lost.",
      "Not every night elf was glad to share it, by all accounts, and not every tauren was glad to have it from elvish hands. Hamuul seems to trouble himself with neither complaint.",
      ask = "Who did teach Hamuul, and what did the elves ask in return?" },

    { id = "magatha", title = "The Elder Crone", at = 1456,
      "Ask three tauren about Magatha Grimtotem and hear three opinions. She is elder crone of her tribe and keeps a lodge on the Elder Rise, a short walk from the druids.",
      "Her Grimtotem have never bound themselves to the Horde, and she is said to think Cairne too gentle with other peoples. Yet she was the warmest of anyone to the Forsaken envoys. Nobody on the Bluff can make that fit.",
      "She is courteous to all, sharp as a thorn, and listened to more than she is liked. Cairne lets her stay and lets her speak. Whether that is wisdom or only patience, the Bluff has not decided.",
      ask = "What did Magatha see in the Forsaken that she never saw in the orcs?" },

    { id = "grimtotem", title = "Kin Who Went Their Own Way", at = 1441,
      "Travellers on the southern roads soon learn that not every tauren is a friend. The Grimtotem keep their own camps, on Darkcloud Pinnacle in the Needles, in Stonetalon, in the far forests, and they guard them.",
      "They raise their own totem and attack Horde and Alliance alike. Ask them why and no answer comes. Ask on the Elder Rise and the answer is a smile.",
      "The elders say every tribe was offered a place on the Bluff, and the Grimtotem took the place without taking the friendship. They are still kin, and that is the difficulty.",
      ask = "When kin choose a different road, at what point do they stop being kin?" },

    { id = "redrocks", title = "The Red Rocks", at = 1412,
      "Every tauren knows the Red Rocks, east of Thunder Bluff. The honoured dead are brought there and laid to rest under the open sky, where An'she and Mu'sha can both look in on them.",
      "The elders send the young there to stand a while and listen. The ancestors are said to speak at the Red Rocks, though seldom in words, and never when asked outright.",
      ask = "What does it sound like, when the ancestors answer without words?" },

    { id = "rites", title = "The Rites of the Earth Mother", at = 1412,
      "It is the custom in Mulgore that the young are tested before they go up to Thunder Bluff. The elders call them the rites of the Earth Mother. Strength comes first, then vision, then wisdom.",
      "Strength is the plainest. The young one goes out and deals with whatever threatens the camp. For vision, a seer brews a draught, and whoever drinks it follows a spirit across the plain to learn where it leads.",
      "Wisdom comes last, and it is the quietest. The young one walks to the Red Rocks and stands among the ancestors. What is said there is not repeated.",
      ask = "Why might a people test wisdom last, after strength and vision?" },

    { id = "spiritwalkers", title = "The Spirit Walkers",
      "The old ones speak of spirit walkers with care. They are tauren who stand nearer the ancestors than the rest of us, near enough to step half out of the world and walk as a ghost does.",
      "Some tell that a spirit walker carries the memories of the long dead, and can call a fallen warrior's spirit back to its body. I have only heard this from people who heard it from someone else.",
      ask = "Whose memories would be worth carrying, if they could be handed down whole?" },

    { id = "kodo", title = "Travelling with Kodo",
      "Nobody tells of the wandering without the kodo. The great beasts carried the lodges, the old, the young and the war drums, and asked for nothing but grass.",
      "A kodo is not owned, we are taught, only travelled with. One that refuses its load has its reasons, and a wise rider goes and finds out what they are.",
      ask = "What would a kodo's reasons be, for refusing a load?" },

    { id = "kodograve", title = "Where the Kodo Go", at = 1443,
      "Hunters back from Desolace speak of a valley there heaped with kodo bones. When a kodo feels its end coming, it leaves the herd and walks to that place, however far.",
      "Nobody leads them, and nobody has seen one turn back. Goblins pick over the bones to sell. No tauren I ever heard tell of it thought that was right.",
      ask = "How does a kodo that has never been there know the way?" },

    -- Neighbours, friends and others ------------------------------------------------------------------------
    { id = "warchief", title = "The Warchief Who Listens", at = 1454,
      "Ask an elder why the tribes trusted the orcs and nobody mentions their axes. They talk about the young warchief, Thrall, who is a shaman and speaks to wind and earth as our own spirit-talkers do.",
      "The orcs had lost that road once, paid dearly for it, and found it again. The tribes, who had forgotten things of their own, understood that better than most.",
      ask = "Why is a stranger easier to trust for listening to the same spirits?" },

    { id = "cenarius", title = "The Death of the Forestlord", at = 1440,
      "This is not told at the orcs' fires, though they do not deny it either. When the Horde first came to Kalimdor, a band of orcs was felling trees in Ashenvale, and Cenarius himself came against them.",
      "They were the Warsong, under Grom Hellscream. Hard pressed, they drank from a well that a demon had fouled with its own blood. It made them terrible, and they brought the Forestlord down.",
      "The same Cenarius who taught the first druids, in our telling. The blood had made the Warsong the demon's creatures, and it took Thrall himself to pull Hellscream back out of it.",
      "Hellscream died killing that demon, and the orcs say their people's curse died with it. The elders accept this. Then they look at the stumps in Ashenvale and say nothing for a while.",
      ask = "Can a wrong done under a curse be weighed against the deed that ended the curse?" },

    { id = "windriders", title = "How the Wyverns Were Won", at = 1442,
      "The wind rider masters tell that the wyverns of Stonetalon were not always friends of the Horde. When Thrall's orcs first climbed those mountains, harpies were keeping wyverns caged.",
      "The orcs broke the cages, and the wyverns, who are no dumb beasts, chose to carry them. That is the tale, at least. It would explain why a wyvern is asked for a flight and never ordered.",
      ask = "How does a wyvern say no?" },

    { id = "forsaken", title = "Speaking for the Dead", at = 1458,
      "The way it is told on the Bluff, when the Forsaken first sent envoys to the Horde the orcs wanted little to do with them. Walking dead, out of a plague land, led by a queen nobody knew.",
      "It was tauren who argued for them. The dead had been made what they were against their will, the elders said, and had broken free; perhaps what was done could yet be mended. Hamuul Runetotem is named as one who said so.",
      "So they were let in, and given a corner by the Pools of Vision. Whether anything has been mended since, nobody on the Bluff will say. Some elders now wonder aloud what it was they vouched for.",
      ask = "Has anyone from the Bluff gone down to the Pools of Vision to ask?" },

    { id = "baelmodan", title = "The Diggers at Bael Modan", at = 1413,
      "At Camp Taurajo they talk a good deal about the dwarves. Far in the south of the Barrens the bearded folk have torn open a great pit they call Bael Modan, and raised a stone keep to guard it.",
      "They are looking for the works of some ancient makers, it is said, hoping to learn where dwarves came from. Tauren who roamed that country say they were driven off it without so much as a word.",
      "Not everyone has let it rest. Travellers on the southern road tell of a lone tauren who keeps watch near the keep and asks whoever passes to help him pay the dwarves back. Few at Taurajo call him wrong.",
      ask = "What have the dwarves pulled out of that pit so far?" },

    { id = "thorns", title = "The Thorns of the Boar God", at = 1413,
      "The quillboar have a story too, as a shaman once explained it. In an age before our tribes' memory a great boar spirit, Agamaggan, fell in battle, and where his blood soaked the ground, giant thorns grew.",
      "The quillboar call themselves his children. They dig their warrens under those brambles and guard them to the death. We call them raiders. They would call themselves keepers of a grave.",
      ask = "How different is guarding a boar god's thorns from guarding the Red Rocks?" },

    { id = "oldcity", title = "The City Under the Leaves", at = 1444,
      "The hunters at Camp Mojache hold that the forest of Feralas is younger than what lies in it. Long before any tauren hunted there, elves raised a great city among the trees, a place of scholars and sorcery.",
      "That age came to an end. The night elves speak of a breaking of the world and do not care to say more to outsiders. The city stood on, all but empty, and the roots went to work on it.",
      "Ogres found it in the end. The Gordunni and their kin moved into halls they could never have built, and it goes by an ogre's sort of name now: Dire Maul.",
      "Inside, whoever kills the ogre king becomes the next one, and that is all the ceremony there is. And all the while, they say, old elvish magic hums on somewhere under their feet.",
      ask = "Does anything of the elves still answer, down there under the ogres' feet?" },

    { id = "dreamdoor", title = "The Green Dragons' Door", at = 1444,
      "Past the Twin Colossals, the Mojache hunters say, stands a great tree with an archway at its foot, and green dragons that let nobody near.",
      "The druids call what lies beyond it the Dream. As they explain it, it is the world the way it would be had nobody ever taken an axe or a plough to it. They speak of walking there. They do not offer to take anyone along.",
      ask = "What would Mulgore look like, on the other side of that door?" },

    { id = "echeyakee", title = "The White Lion", at = 1413,
      "Hunters in the Barrens speak of a white lion that leads the savannah prides. They call him Echeyakee, which in our tongue is something like Whitemist, for the way he comes and goes.",
      "He is on a herd before it has smelled him and gone before the dust settles. Some hunters claim he can be called with a horn. Having called him, they add, one had better have meant it.",
      ask = "What did the first hunter to blow that horn actually want from him?" },

    -- Small tales: the hunt, the weather, the elders --------------------------------------------------------
    { id = "twohides", title = "The Hunter Who Took Two",
      "An elder told this at a hunting camp. There was once a young hunter, quick and sure, who came on two plainstriders drinking and brought both down, though one would have fed the fire.",
      "No one scolded. The old hunters only asked which of the two the thanks had been meant for, and the hunter could not say.",
      "The second bird was eaten, of course; nothing was wasted. But the way the elder told it, that hunter carried one arrow fewer ever after, and would never explain why.",
      ask = "Which bird had the thanks been meant for?" },

    { id = "grass", title = "Reading the Grass",
      "Back home, a tauren who cannot smell rain coming is said to have been indoors too long. The plains give plenty of warning. Swoops fly low, the kodo turn their tails to the wind, and the grass shows its pale side.",
      "The oldest sign is the quiet. Just before a real storm the prairie dogs stop calling and even the wind seems to wait. An elder will be tying down the lodge by then, without having looked up once.",
      ask = "What signs does this land give before its weather turns, and who here can read them?" },

    { id = "lift", title = "The Calf and the Lift", at = 1456,
      "They tell on the Bluff of a calf, newly come up from the plains, who would not step onto the lift. Not for sweet bread, not for scolding. The calf had seen how far down the ground was, and had drawn conclusions.",
      "An old lift-keeper finally sat down beside the calf and admitted that the lift frightened everyone, and that the trick was to complain loudly the whole way. The calf has ridden it complaining ever since.",
      ask = "What does that calf complain about these days, on the way down?" },

    { id = "wolfshare", title = "The Wolves' Share",
      "I heard this from hunters at a fire. In some camps it is the custom, after a kill on the open plain, to leave a portion where the prairie wolves can find it.",
      "Ask why and there are three answers. The wolves were hunting here first. A fed wolf does not follow anyone home. And the Earth Mother has more children than the ones who build fires. Each hunter picks a favourite.",
      ask = "Which of the three reasons would be enough on its own?" },

    { id = "pipe", title = "The Evening Pipe",
      "Peacebloom is smoked at dusk, the saying goes, because that is when the day needs settling. The flower grows everywhere, asks for nothing, and takes the edge off a quarrel better than any speech.",
      "Another saying has it that the smoke carries a little of what was said round the fire up to the ancestors. Which is why, an elder once remarked, it is wise to say at least one sensible thing before the pipe goes out.",
      ask = "If only one thing said today were carried up to be heard, which should it be?" },

    { id = "oldkodo", title = "The Old Kodo Who Knew the Way", at = 1413,
      "They tell of a dry season in the wandering years when a small camp lost the trail to water. The scouts came back with nothing. The skins were empty and the calves had stopped asking.",
      "There was an old kodo in that herd, slow, half blind, kept on out of affection. On the third morning she simply got up and began to walk, away from where anyone thought water could be.",
      "They followed, having no better plan. By nightfall she had brought them to a seep under a rock shelf that no living tauren had known about. But she had been there before, with someone, once.",
      ask = "Who had walked her there, all those years before?" },

    { id = "drythunder", title = "Thunder Without Rain", at = 1413,
      "The Barrens have a kind of storm the elders feared more than any centaur: all thunder and no rain. Lightning walks across dry grass, and where it steps, the plain burns.",
      "In the wandering years a camp kept watch on the thunder lizards. Those beasts feel a storm in their hides. When the lizards began to drift all one way, the wise packed up and went the same way.",
      "After such a fire the ground is black for a season, and then greener than anywhere. The herds come back to it first. The old ones never called the fire cruel. They called it the plain turning over in its sleep.",
      ask = "Which way do the thunder lizards drift, when a dry storm is coming?" },

    { id = "stew", title = "The Stranger's Stew",
      "This one comes from the first seasons of the friendship. An orc, a guest at a tauren fire, was asked to add something to the pot, as a guest is. The orc was honoured, and tipped in a whole pouch of some red spice from home.",
      "Good manners do not allow refusing food a guest has seasoned. The elders ate. Tears ran into their manes. One is said to have praised the dish in a voice like wind through a cracked reed.",
      "The orc, moved to have pleased such stern old warriors, sent a larger pouch as a gift the next season. It is still handed down in that camp, unopened, with great ceremony.",
      ask = "What was that spice called, and did the orc ever find out?" },

    { id = "hoofprint", title = "The Centaur's Hoofprint",
      "In the wandering years every calf was taught to read a hoofprint before anything else. A zhevra's track and a centaur's look much alike in dust. The difference could be a whole camp.",
      "The teaching went like this. A herd wanders and stops to graze, so its trail is ragged. Centaur go where they mean to go, in a line, and somewhere beside the hooves there is the drag-mark of a spear butt.",
      "Elders still point out tracks to the young in Mulgore, where there are no centaur left to find. Ask why and the answer is that a thing learned at such cost should not be put down just because it has grown light.",
      ask = "What would a calf raised in Mulgore make of a real centaur track?" },

    { id = "carver", title = "The Unfinished Face",
      "There is a story of a totem carver, a long time ago, whose poles were the pride of every camp that had one. Each face on them was a spirit or an ancestor, and each was perfect, save one.",
      "Near the foot of every pole the carver left one face rough, blocked out, its eyes not yet opened. People assumed the old one had run short of time. It happened on every pole for a lifetime.",
      "Asked at last, the carver said only that a totem ought to have room for whoever has not happened yet. Some carvers on the Bluff still do it. Others think it an excuse for stopping early.",
      ask = "Who would the unfinished face be for, on a totem raised today?" },

    { id = "drums", title = "Drums Across the Plain",
      "Before the Bluff, camps spoke to each other by drum. A kodo-hide drum carries far over flat ground, and each tribe had its beats for water, for danger, for come and for stay away.",
      "They also tell of the young drummer who mixed up two of them and summoned three camps at a run to what turned out to be a wedding. The feast was stretched thin. It is said nobody minded for long.",
      ask = "Which two beats did that drummer mix up?" },

    { id = "plainstrider", title = "Catching a Plainstrider", at = 1412,
      "Back in Mulgore every calf tries, sooner or later, to catch a plainstrider on foot. It is not a rite and nobody asks it of them. The bird simply looks so catchable, right up until it is a dot on the horizon.",
      "The elders watch from the shade and say nothing. They all tried it too. One calf did manage it, the story goes, by sitting perfectly still until a bird walked up to look. Nobody remembers the calf's name. Only the method.",
      ask = "How long would a calf have to sit still before a plainstrider came to look?" },

    { id = "swoop", title = "The Swoop's Supper", at = 1412,
      "A fisher at Stonebull Lake told me about the best catch of a lifetime, a fish as long as an arm, landed after half a morning and laid on the bank while a pipe was lit to honour it.",
      "A swoop took it between one puff and the next. The fisher watched it go, small against the bluffs, and finished the pipe anyway. “The thanks were already given,” was the reasoning. “Someone else collected, that is all.”",
      ask = "Did the swoop give thanks too?" },

    { id = "snow", title = "The First Snow",
      "A traveller back from the far north told the Bluff about snow. Everyone has seen the white on distant peaks. This was snow falling, the sky coming down in cold feathers without a sound.",
      "The traveller had stood in it a long while, unsure whether to give thanks or take cover. The elders asked how the grass fared under it. “Asleep,” the traveller said, “and it wakes.” They liked that best of all.",
      ask = "What does grass look like, waking up from under the snow?" },

    { id = "doorflap", title = "Which Way the Door Faces",
      "In some camps the lodge door is set to face the sunrise, so that An'she is the first guest of the day. The elders hold that a morning greeted properly goes better. They cannot prove it, and have never needed to.",
      "One camp remembers a stubborn lodge-builder who faced the door west, to watch the sunsets instead. Nothing bad happened. That is the whole tale. Elders tell it when the young ask what becomes of those who break small customs.",
      ask = "How many customs are kept because they matter, and how many because nobody tried otherwise?" },

    { id = "wellpath", title = "The Well and the Path",
      "This is an old joke, told as a tale. Two elders in one camp argued for most of their lives over a single question. Which came first, the water hole or the trail that led to it?",
      "One said nobody walks to water that is not there. The other said nobody finds water without walking. Each outlived several listeners. The camp laid them to rest side by side, facing the water, along the trail.",
      ask = "Which did come first, and is there any way left to find out?" },

    -- More from the elders and the road ---------------------------------------------------------------------
    { id = "oracle_peak", title = "The Seer in the Peaks", at = 1442,
      "The elders who walked with the caravan tell it like this. Once the orcs had seen the Bloodhoof safely to Mulgore, Cairne told their young warchief of a seer high in the Stonetalon peaks who might show him where his people were meant to go.",
      "So the orcs climbed, through passes full of harpies, with their own warbands scattered behind them. The tribes did not go up with them, as the elders tell it. There was a home to be made, and it was not our road.",
      "What the elders heard afterwards was strange. The seer was no spirit and no shaman. He was a human, or had been once, and he could take the shape of a black bird when it suited him.",
      "Stranger still, he had called the human sorceress to the same cave by another road, and told orcs and humans together that only side by side could they stand against what was coming. That road ran on to Hyjal.",
      ask = "If a seer sends two old enemies to the same cave, whose side is he on?" },

    { id = "naralex", title = "The Dreamer Under the Barrens", at = 1413,
      "At Camp Taurajo they tell of a night elf druid named Naralex, who came to the Barrens not long ago with a few followers and looked at the yellow grass the way a healer looks at a fever.",
      "He meant to make it green. In the north of the Barrens there are caves where hot breath comes up out of the ground, and he went down into them to dream the land well again.",
      "Druids walk in dreams, the Elder Rise teaches, and the dream he walked went bad. Something in it turned on him. He sleeps down there still, they say, and cannot wake, and the caves have gone strange around him.",
      "His followers changed as well. They call themselves the Druids of the Fang now, serpents come when they call, and the beasts in the caves are swollen and wrong. A few of his own people still try to wake him.",
      "The old ones at Taurajo are not unkind about him, but they shake their heads. The Barrens was always grassland, they point out, and it was well. Nobody thought to ask the grass.",
      ask = "What is Naralex dreaming down there, all this time?" },

    { id = "nighthaven", title = "Low Doors in Nighthaven", at = 1450,
      "A druid on the Elder Rise once told me about her first journey to Moonglade, a high green valley in the north of Kalimdor, ringed by mountains, where nobody of any banner is supposed to raise a hand to anyone.",
      "The village there, Nighthaven, is shared. Night elf druids and tauren druids keep house side by side and answer to the Cenarion Circle before any chieftain or priestess. The elves built most of it, which was her first difficulty.",
      "Every door had been made for somebody slender. She spent her first season stooping and her second learning which beams she had already met. The elves, she said, were far too polite to laugh until she did.",
      "What stayed with her were the evenings. Elves and tauren sat along the lake shore, neither saying much, both listening to the same water. She said she had never heard two peoples be so quiet together.",
      ask = "Which beam in Nighthaven did she meet most often?" },

    { id = "lent_calf", title = "The Lent Calf",
      "In the wandering years, the elders tell, when two tribes had quarrelled hard enough to remember it, they would sometimes settle it at the water by lending each other a calf for a season.",
      "Each calf lived in the other tribe's camp. It ate at their fires, learned their songs and totems, and carried their water. Nobody raids a camp that is raising one of their own young. That was the reasoning.",
      "They tell of one lent calf who was never given back. Both tribes moved on from the water before the season was out, as tribes did, and in different directions. He grew up among strangers' totems and was never sure, later, which were his.",
      "He became, the tale says, the one both tribes sent for whenever they had to talk. Neither trusted him. He was simply the one person each was certain the other would not harm.",
      ask = "Under which tribe's totems did he ask to be laid to rest?" },

    { id = "ghostwalker", title = "How Ghost Walker Post Got Its Name", at = 1443,
      "Ask why the tauren camp in Desolace is called Ghost Walker Post and there are two answers. The scouts there are weary of the question, and leave it to the newest of them.",
      "In the first, the earliest scouts to camp there woke every night to tauren walking past the fires in a long line, with hides and totems and kodo, making no sound at all. In the morning the dust had no tracks in it.",
      "Those who tell it that way say it was the wandering tribes, still on the move in that grey country, because nobody ever went back to tell them they could stop. The elders on the Bluff call it a camp story and talk of something else.",
      "The other answer is that the name is for the scouts themselves, who go about the waste so quietly among so many centaur that they might as well be ghosts. The scouts prefer that one. Few of them believe it.",
      ask = "If the wandering tribes did still walk out there, how would anyone tell them they were home?" },

    { id = "harpysong", title = "The Song on Windfury Ridge", at = 1412,
      "Calves in Mulgore are warned away from Windfury Ridge, where the harpies roost in the north-west of the plain. The elders worry less about the claws than about the singing.",
      "Harpies sing at dusk, and it is said to sound like someone calling a name from far off. A young hunter followed it once, certain it was a sister's voice. The sister was at home, making supper.",
      ask = "Did that hunter ever come home to the supper?" },

    { id = "envoyroof", title = "Sleeping Above the City", at = 1458,
      "Thunder Bluff has a story about one of its envoys to the Undercity. The Forsaken gave her a room below, dry, quiet and well kept, and she lay awake in it until she could hear her own heart counting.",
      "On the second night she carried her bedroll up into the ruins and slept among the broken stones, under the grey sky. The Deathguards thought it very odd. One of them, they say, brought her a blanket all the same.",
      ask = "Why would one of the dead keep a blanket, and why give it to the living?" },

    { id = "venture_kodo", title = "The Kodo and the Machine", at = 1412,
      "Goblins of the Venture Company dug a mine into the hills of Mulgore without asking anyone, and brought their machines with them: walking things of iron that cut and haul and never tire.",
      "A herder tells of a kodo bull that met one of those machines on a narrow track. Neither would give way. The goblin inside shouted and pulled at his levers. The kodo looked at it a while, leaned, and walked on.",
      "The machine was found at the foot of the slope, the goblin unhurt and very angry. The bull grazed near the mine for the rest of that season, and nobody from the company would go out that way.",
      ask = "What did the goblin put in his report?" },

    { id = "seasonhide", title = "The Hide of Seasons",
      "Some camps in the wandering years kept a painted hide: one small picture for every season, added at the turning. A hard winter, a good hunt, a wedding, a raid, the year the river moved.",
      "It was rolled with the lodge and painted by whoever had the steadiest hand. An elder could read a whole lifetime back from it, and settle any argument about which year a thing had happened.",
      "They say one camp's hide ran out of room in the very season the tribes came to Mulgore. It was laid with the honoured dead at the Red Rocks, and a new one begun. The first picture on it is a bluff.",
      ask = "What would the one small picture for this season be?" },

    { id = "eartoground", title = "An Ear to the Ground",
      "Every calf is shown how to lay an ear to the earth and listen. A herd on the move can be heard through the ground long before it is seen, and the old ones could tell kodo from zhevra by the beat alone.",
      "An elder listened one morning and heard something else. It was a slow, steady knocking, far off and far down. Picks. That was how her camp first learned the dwarves had come to dig.",
      ask = "What else might be heard through the ground, by someone who knew how to listen?" },

    { id = "freewind", title = "The Bridges at Freewind", at = 1441,
      "The tauren of Freewind Post live on top of a mesa in Thousand Needles, with nothing round them but air and other mesas. Rope bridges run from one top to the next, and a lift goes down to the canyon floor.",
      "Calves up from Mulgore are frightened of the bridges for about a day. After that they run across them, and their elders do the worrying. Wind in the Needles comes in hard gusts, with no grass to give warning of it.",
      "The bridge keepers walk every rope each morning, hand over hand, feeling for a frayed strand, and any they find is cut out and spliced the same day. Nobody at Freewind sets a hoof on a bridge that has not been walked.",
      "Below the mesas the Galak centaur keep their camps, and from Darkcloud Pinnacle the Grimtotem watch Freewind as closely as Freewind watches them. So a guard sits at each bridgehead all night, with a lamp and a blanket, listening for knives on rope." },

    { id = "dung_fire", title = "What Burns on the Plains",
      "Trees are few on the open plains, and in the wandering years the tribes cooked over dried kodo dung. Calves went out with baskets to gather it, and learned early to tell a cake that would burn from one that would only smoke.",
      "There is wood enough on the Bluff now, but some of the elders still send for a basket of the old fuel when the nights turn cold. It burns low and slow and smells of the road, and they sit closer to it than to any wood fire." },

    { id = "lost_totem", title = "The Totem the Centaur Took", at = 1443,
      "In the wandering years the Kolkar came down on a camp at a water hole and carried off its totem, a pole carved with the camp's ancestors, while the hunters were still out with the herds.",
      "The camp mourned it like a death. They carved another, as they had to, but the old faces went with the first. The elders could describe them, more or less, and argued over the details for the rest of their lives.",
      "Only lately, a scout from Ghost Walker Post found that pole in a Magram camp in Desolace, far from where it was taken. It had changed hands since, and it was hung with centaur trophies.",
      "The scouts brought it home in pieces, by night. The people of that old camp, scattered among the tribes by now, came to the Elder Rise to see it, and the oldest of them, who had been a calf on the day of the raid, walked along it touching each face.",
      "He named every one. Faces the elders had argued over until they died, he named without being asked. Then he sat down beside the pole and would not be moved until the sun came up.",
      ask = "What did the centaur think those carved faces were?" },

    { id = "little_druid", title = "The Calf Who Wanted Claws", at = 1456,
      "A calf on the Bluff once watched a druid of the Elder Rise turn into a bear halfway through a sentence, finish the sentence as a bear, and turn back again. The calf talked of nothing else for a season.",
      "It went about on all fours and growled at the lift-keepers. It would eat nothing but fish and honey, slept curled up across the lodge door and answered only to grunts. Its mother bore all this with great patience.",
      "In the end the druid came to the lodge and took the calf to the edge of the mesa, to sit and listen to the plain below. They sat there until dark. The calf walked home on two legs and ate every scrap of supper it was given." },

    { id = "palemane", title = "The Gnolls at Palemane Rock", at = 1412,
      "The gnolls came into Mulgore from somewhere else and settled at Palemane Rock, in the south-west of the plain. Nobody on the Bluff invited them, and the elders cannot settle between them what season they turned up.",
      "They poach. They snare plainstriders and leave the carcasses half used, and they stretch whatever they skin on frames in the open, where the wind carries the smell all the way to Bloodhoof Village.",
      "The hunters of Bloodhoof Village go out against them most seasons. The elders send them, and the elders also make them give thanks over every gnoll they bring down, which the young hunters find hard to swallow.",
      "One young hunter argued that a poacher deserved no thanks at all. The elder heard him out. Then she sent him back to the rock to dig up every snare the gnolls had set, and he was not to come home to eat until he had." },

    { id = "first_sea", title = "Water with No Far Bank", at = 1413,
      "A herder from Mulgore took a load of hides down to Ratchet for the goblins and saw the sea for the first time. She had heard of it, of course. She had pictured something like Stonebull Lake, only wider.",
      "She stood on the dock until the goblin buying her hides gave up shouting at her. There was no far bank. The water went on until it met the sky, and it never stopped moving, as if something under it were breathing.",
      "She could not make anyone at her fire understand it when she got home. In the end she went back and brought them a jar of it. They tasted it and spat, and asked why anyone would want that much water when none of it was fit to drink.",
      ask = "What did she think was breathing under all that water?" },

    { id = "lodge_blew", title = "The Lodge That Went Over", at = 1456,
      "In the first windy season after Thunder Bluff was raised, one family pitched their lodge on the mesa the way they always had on the plains, with stakes that would have held against any wind down there.",
      "The wind up on the mesa was another matter. In the night the lodge lifted, went over the edge and came down in pieces far below. The family woke on their sleeping hides under the open sky, and walked down in the morning for the poles." },

    { id = "telling_back", title = "Telling It Back", at = 1412,
      "An elder in a camp near Bloodhoof Village told the old stories every winter of her life, the eyes, the white stag, the long walk, and in her last years she began to lose them.",
      "It went slowly. She would stop in the middle of the stag and look into the fire. Then she told the eyes twice in one night. Then she could not find the start of the long walk at all, and sat with her mouth open on the first word.",
      "The young of the camp had heard her so often that one of them picked up the stag where she had stopped. The next night another took the walk. She listened and nodded, and now and then told them that was not how it went.",
      "By the end of that winter they were telling her every story she had ever told them, and she was correcting them less. On her last night she stopped a calf in the middle of the stag to say the antlers were white, and then let the calf go on.",
      ask = "Who told her the stories, when she was the calf?" },

    { id = "song_kodo", title = "The Herd's Song", at = 1412,
      "Kodo herders in Mulgore sing to their herds at dusk, so low the song is felt as much as heard. A kodo will not settle for a tune it does not know, so every herd has its own, handed down with the animals.",
      "Walk slow, old mother, the grass will keep. / The Earth Mother holds the plain while you sleep. / The stars come out on the bluffs one by one, / and the long walk waits for the morning sun.",
      "When a herder dies, the herd is shared out, and the song goes with it. Buyers ask for the tune before they ask the price. A herd that has lost its song walks all night, looking for the voice that knew it." },

    { id = "hide_words", title = "Words Painted on Hide", at = 1412,
      "Taur-ahe is spoken, but much of it is also drawn. A word can be painted on a hide or carved on a totem as a shape, so the totem itself says it to anyone who walks past. A tauren reads a camp's totems the way a human reads the signs over shops.",
      "Every tribe draws and speaks a little differently, as people do who lived far apart on the plains for a long time. A Bloodhoof can usually read a Hawkwind totem. Whether it meant what the Bloodhoof read is another matter.",
      "When the tribes came together at Thunder Bluff, the elders had the oldest totems carried up the lifts and stood together, so the young could learn every tribe's hand. Calves get lessons there in the evenings, and are allowed to touch." },

    { id = "narache", title = "The Circle at Narache", at = 1412,
      "Camp Narache belongs to the Hawkwind tribe, and its teachers stand in a ring around the middle of the camp, facing in. Strangers think it is for the warmth of the fire. It is for Greatmother Hawkwind, who led the tribe until she fell.",
      "The young who come to Narache to begin are taught with their backs to the plains and their faces to the place where she is remembered. Every lesson in the camp is given in her sight, the Hawkwinds say, and every lesson is a little gentler for it.",
      ask = "What was the first thing Greatmother Hawkwind taught, when she was a teacher in that ring?" },
})

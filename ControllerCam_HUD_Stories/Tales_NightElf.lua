-- Tales_NightElf.lua
-- What an ordinary night elf of the villages grows up hearing: the Well, the queen, the Sundering, the long
-- watch and the last war, and the small tales told beside a moonwell.
-- (How these are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
-- An id never changes once written: it is how the game remembers that a tale was told.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("NightElf") then return end

S.Shelf("NightElf", {
    { id = "well", title = "The Well of Eternity",
      "Every telling at home begins with water. Before the kingdoms, before the forests had names, there was a lake at the heart of the one great land, and at night it shone with a light of its own.",
      "Our first people settled on its shores, the old ones say, and living beside it changed them. They grew tall and long-lived, took to the night, and called themselves kaldorei, the children of the stars.",
      "They named the lake the Well of Eternity. Every art of magic they would ever learn came out of that water, and for a long age they learned it slowly and with care, the way one tastes a strange fruit.",
      "Children always ask what the Well looked like. Nobody who tells the story now will say. It is gone, and the wish to look into it a little longer is where the rest of the tale begins.",
      ask = "If all of a people's gifts came from one water, what would they owe it, and what would they dare ask of it?" },

    { id = "grey", title = "The First Grey Hair",
      "They tell this in more than one village, each claiming it for its own. Some while after Hyjal a woman combing her hair beside the moonwell found a single strand gone the colour of ash. She did not know what it was.",
      "Nobody did. She showed a neighbour, then a priestess, then a druid, who studied it a long time and suggested frost. In the end a human sailor off a trading ship glanced at it and said, “Oh, that. That's nothing. You're getting on.”",
      "The tale says she kept it. Some have her pluck it and press it in a book. In the version most often told she left it where it grew, and half the village found a reason to call on her that month.",
      ask = "What would it be like to meet the first sign of age with nobody of your own people able to say what it meant?" },

    { id = "azshara", title = "The Light of Lights", at = 1447,
      "They taught us about the queen the way one is taught about deep water: early, and without detail. Azshara ruled when our people were an empire, and she was loved beyond anything a ruler ought to be.",
      "The most beautiful of us, the tellers say, and the most gifted in magic. The people called her the Light of Lights. She kept a court of favoured sorcerers, the Highborne, and none but they might draw freely on the Well.",
      "A grandmother's version ends like this: they adored her, and so nobody watched her. Her palace, her city and her court all went under the sea. Only her name has come back up since, on the map of a coast.",
      ask = "How does a whole people come to love someone so much that they stop looking at what she does?" },

    { id = "demons", title = "What Answered",
      "Back home the old ones tell it this way: the Highborne grew careless with the Well. They worked greater and greater spells in the queen's palace, and something far outside the world noticed the light.",
      "It spoke to them. It gave itself out as a god, the story goes, and promised the queen a world made perfect. She and her counsellors believed it, or wished to, and set about opening a way for it through the Well itself.",
      "What came through was the Burning Legion: demons in numbers nobody had imagined, with fire, hounds and winged lords. They had not come to perfect anything. They killed whoever was nearest the palace, and then they spread.",
      "The villages learned of it from the smoke. That is the part the tellers dwell on. The hunters and woodsfolk had never been told what their queen was doing. They found out when it reached their doors.",
      ask = "What ought a people to know of what is done at court in their name, and who would tell them?" },

    { id = "bough", title = "The Sentinel on the Bough", at = 1440,
      "A story sentinels tell recruits. One of their number was posted to watch a forest path and told she would be relieved. Through some muddle no relief was sent. She did not come down to ask why.",
      "When at last someone remembered her, the path had grown over and a young tree stood in the middle of it. She gave her report in full: nothing had passed. Then she asked, quite mildly, whether the tree ought to be noted.",
      ask = "At what point does keeping to your post stop being duty and become something else?" },

    { id = "sundering", title = "The Sundering",
      "I have heard the Sundering told a dozen ways, and none of them gentle. The war against the demons came down at last to the Well itself, where the way had been opened, and to our people's struggle to shut it.",
      "They had help. The forest itself took the field, the story says: Cenarius and the old spirits of the wild, and even the great dragons. Still the demons came, for as long as the door in the Well stood open.",
      "So the door was broken, and the Well with it. The tellers do not agree on whose hand did what. They agree on what followed: the Well of Eternity fell in upon itself and dragged the heart of the land down after it.",
      "The sea came in where the middle of the world had been. The one great land was torn into pieces. The capital and the queen went under, and far out, where the Well once stood, the water has never been still since.",
      "Those who lived climbed to high ground with what they could carry. Our western coasts are the torn edges of that day. It is said the old ones would not build within hearing of the surf for a long time afterwards.",
      ask = "After a ruin like that, what would you decide your people must never do again?" },

    { id = "cup", title = "The Cup Left Full",
      "In the villages there is a custom nobody remembers beginning. Whoever draws the first water from the moonwell after the new moon fills a second cup and leaves it on the rim. By morning it is always empty.",
      "Owls, say the sensible. Wisps, say the old. One tale has a girl sit up all night to see, and she would never tell what came. From then on, though, she filled the second cup before her own.",
      ask = "Would you rather know who drinks from the cup, or go on leaving it?" },

    { id = "brothers", title = "Two Brothers",
      "They say there were twin brothers in the days of the queen, alike in face and in little else. Our people know both names, Malfurion and Illidan Stormrage, and say one of them more easily than the other.",
      "Malfurion had the patience for the forest's teaching. Illidan had none, and a gift for the Well's magic in its place. Both loved the same young priestess, the story goes. She made her choice, and it was not Illidan.",
      "When the demons came, both brothers fought them. Malfurion wanted the Well destroyed, so that it could never again be made a door. Illidan could not bear the thought of a world with no magic left in it.",
      "Children ask which brother was the wicked one. A careful teller will not answer. One became the first of the druids. The other was shut beneath the earth by his own people. Each, they say, believed he was saving us.",
      ask = "How do two people raised at one hearth come to want such different things for the same world?" },

    { id = "vials", title = "The Lake on the Mountain",
      "A hard story, and the tellers do not soften it. Before the Well was lost, Illidan filled some vials with its water and hid them. After the Sundering, when the survivors reached Mount Hyjal, he climbed to a quiet lake near the summit.",
      "He poured the vials in. The lake took light, and there was a Well again, a small one. He thought he had saved something beyond price. The demons might come back, he argued, and magic would be wanted to meet them.",
      "His people had just watched magic drown the world. They would not hear him. He was bound and taken down under the earth, to be held there without end, and it was his own brother, they say, who gave the judgement.",
      ask = "Was it foresight or madness to keep back a little of the very thing that had ruined everything?" },

    { id = "rings", title = "Counting the Rings",
      "The story is told of an elder who took the village children to a great fallen tree and bade them count its rings. They lost their place, began again, quarrelled, and gave up before they were a quarter of the way in.",
      "“Good,” she said. “Now you know how large a thing it is to have stood.” Since Hyjal, they say, the tale is told with one line more. A child asks whether people have rings as well, and the elder does not answer.",
      ask = "What would you want counted, if your years could be read the way a tree's can?" },

    { id = "tyrande", title = "The High Priestess", at = 1457,
      "Everyone at home can tell you who leads us, and nobody can tell you who led us before. Tyrande Whisperwind was a young priestess of Elune when the demons first came. She has been High Priestess ever since.",
      "The old tales have her in the thick of that war, and the new ones in the thick of the last. She is not a ruler who sends others. Sentinels speak of her as soldiers do of a captain who has stood the same cold watches.",
      "It is said that she and the first druid have loved one another through all of it, and spent most of that time apart, she awake and he dreaming. People lower their voices to say so. It is not gossip. It is nearer to respect.",
      ask = "What would it take to lead one people through every age of their story and still be trusted?" },

    { id = "sentinels", title = "Those Who Stayed Awake", at = 1444,
      "My people say the forest was kept by its women, and that is simply true. When the druids went to their long sleep, someone had to stand guard over the land and over the sleepers. Tyrande gathered those who would.",
      "They were called the Sentinels: archers, huntresses on great cats, scouts with owls. They held Ashenvale and the slopes of Hyjal through an age in which, the old ones say, hardly a stranger crossed the border unseen.",
      "Their general keeps the stronghold at Feathermoon now, far to the south, and the watch goes on. Ask a sentinel when it ends and she will look at you as though you had asked when the forest ends.",
      ask = "What does standing guard for an age do to the way a person looks at a stranger on the road?" },

    { id = "daylight", title = "The Child Who Stayed Up",
      "Our people rise at dusk and sleep through the glare, and every village has a tale of a child who would not. This one hid in a hollow log at dawn, set on seeing what the sun did all day that was so secret.",
      "She came home at dusk burnt pink and very disappointed. Nothing happened, she said. It was only bright, and all the interesting animals were asleep. Her mother is supposed to have replied that this was the secret.",
      ask = "What do you suppose each people misses by keeping to its own hours?" },

    { id = "cenarius", title = "The Lord of the Forest",
      "Any child of the villages can describe Cenarius, though to see him was never a common thing: the body of a great stag, the chest and arms of a giant, antlers like a winter oak, and leaves growing in his beard.",
      "He was a demigod of the wild. The tellers at home make him the moon's own son, born to Elune and a great white stag. Whether or not that is so, he loved our people when they were young, and walked our forests as their keeper.",
      "The dryads and the keepers of the groves are his children. The druids' whole craft is his teaching. When a wood of ours was thriving, people used to say he had lately passed through it. They do not say it now.",
      ask = "What does a forest lose when the one who loved it best no longer walks in it?" },

    { id = "firstdruid", title = "The First Lesson",
      "The druids tell this to those who come to learn, and it has leaked out to everyone else. When Malfurion was young he went into the woods looking for a teacher, and Cenarius allowed himself to be found.",
      "The first lesson, they say, was no spell. It was to sit still until the forest stopped noticing him. Nobody agrees how long that took. Then came the rest: the speech of growing things, the shapes of beasts, and a way into the Dream.",
      "He was the first of our people to learn it, and for a very long time every druid was his pupil or his pupil's pupil. Now tauren learn it too. The lesson has not changed, they say, and the tauren are rather good at sitting still.",
      ask = "Why would the first thing to learn be how to go unnoticed by what you mean to protect?" },

    { id = "woke", title = "The Druid Who Came Home",
      "They tell of a druid who woke with the rest for the last war and afterwards walked home to his village, the first time he had seen it with waking eyes in an age. He knew the moonwell. He knew very little else.",
      "Trees he had planted were giants. The house was the same house, grown along other lines. His wife had been a huntress when he lay down. Now she commanded the watch, and half the village came to her for orders.",
      "He asked her, the story goes, what he had missed. She thought about it and said, “Everything. Sit down. We will begin with the neighbours.” Tellers say they were still at it a month later, and had got as far as the neighbours' cats.",
      ask = "Where would you begin, telling someone an age of ordinary days?" },

    { id = "worldtree", title = "The Dragons' Blessing",
      "We were taught that the great dragons came to Hyjal after the Sundering and found the new Well there. They were angry. They knew that while it shone it would one day draw the demons' eyes back to the world.",
      "They dared not destroy it, for fear of breaking the land a second time. So a seed was planted in the water, and it grew into a tree whose crown brushed the sky. We named it Nordrassil.",
      "Three dragons each gave a gift. The red gave the tree strength and healing. The bronze, who keeps time, bound our lives to it, so that while it stood we would not age or sicken. The green bound it to the Dream.",
      "The roots covered the Well and hid its light. In return our people swore to guard the tree. It was a blessing and a duty at once, and for an age nobody at home could have said where the one ended and the other began.",
      ask = "Would you take a gift that came with a watch you could never set down?" },

    { id = "sleep", title = "The Long Sleep",
      "It was part of the bargain with the green dragon, the old ones say: the druids would give themselves to the Emerald Dream. They lay down in barrow dens under the hills, and their spirits walked the Dream while their bodies slept.",
      "Not for a night. For ages at a stretch. A wife might see her husband awake a handful of times between one age and the next. The women of the villages put it plainly: the druids kept the Dream, and they kept everything else.",
      "Nobody at home calls it unfair in so many words. They say the druids' work was needed, and so it was. They also say it in a certain tone, and a visitor who listens will hear the rest.",
      ask = "What is owed to those who stayed awake by those whose duty it was to sleep?" },

    { id = "age", title = "How Old Are You?", at = 1439,
      "A favourite on the Auberdine pier: a human trader, meaning to be friendly, asked a sentinel her age. She began to answer and stopped. Nobody had asked her before, and she found she had never worked it out.",
      "She tried to reckon it for him in trees: that pine was a cone when this happened, that oak was not yet thought of. He lost the thread and told her she looked very well on it. She is reported to have been pleased for a week.",
      ask = "How would you measure your own life, with no numbers to do it in?" },

    { id = "exile", title = "Those Who Would Not Give It Up",
      "There is a story we tell with care, because it is about family. After the Sundering our people swore off the magic of the Well. Most kept to that gladly. Some of the Highborne who had lived could not.",
      "They said that without their magic they were wasting away, and that the druids' ways were no substitute. They were warned, and the tellers say they went on regardless, to prove a point or to force one.",
      "Nobody had the heart to punish so many of our own kin harshly. So the stubborn ones were sent away over the sea. They built ships, sailed east, and passed out of our stories.",
      "They are the high elves of the east now, a people of their own. We call them cousins when we are being polite. Ask at home whether anyone misses them and you will be shown, at some length, a particularly fine tree.",
      ask = "When kin are sent away for good reason, who should be the one to make the first visit afterwards?" },

    { id = "fallen", title = "Fallen Wood",
      "Why do we burn only fallen wood? At home the answer is a story. A boy in a hurry for his fire cut a green branch from a living tree. His grandmother saw the sap on his knife and said nothing that evening.",
      "Next dusk she sent him to that tree to say he was sorry, and the next, and every dusk for a season. By the end, the tale says, he could tell how the tree was faring before he reached it. That was the lesson, not the apology.",
      ask = "What have you been made to do as a penance that turned out to be an education?" },

    { id = "satyrs", title = "The First Satyr", at = 1448,
      "A warning told to the young: the queen had a counsellor, Xavius by most tellings, the cleverest of her Highborne. It was he who first heard the voice from outside the world, and he who urged that the way be opened.",
      "He failed his new master once, the story goes, and was remade for it: hooves, horns, a tail, and a hunger to pass the same gift on. Those of our people who took it from him became the first satyrs.",
      "They are with us still. They squat in ruined shrines and poison what they touch, in Ashenvale, in Felwood, wherever old magic lingers. Each of them, or the first of his line, was once a night elf who thought himself wise.",
      ask = "What is the cleverest person in any court most likely to get wrong?" },

    { id = "naga", title = "What Sank with the Queen", at = 1440,
      "The villages always held that the queen and her court drowned in the Sundering, and that this was the end of them. It was a comfortable thing to believe. Then the naga began coming up out of the sea.",
      "They have serpents' bodies, scales and fins, and the women among them still work magic. The lore-keepers say they are the Highborne who went down with the palace: not drowned after all but changed, and by what, nobody will guess aloud.",
      "They come ashore among our old ruins as though collecting what is theirs. Whether the queen is among them, nobody at home claims to know. People take care not to wonder about it near the water.",
      ask = "If those who ruined the world had lived on beneath the sea all this time, what would they think they were owed?" },

    { id = "depth", title = "The Dwarf and the Moonwell", at = 1457,
      "It is told in Darnassus that a dwarf, new come with the first envoys, stood a long while at a moonwell and then asked a priestess how deep it was. She did not know. She asked her sisters. None of them knew.",
      "In all the ages of tending it, nobody had thought to wonder. The dwarf offered a weighted line. He was thanked and refused. But several priestesses, the tale says, have been seen since, looking into the water with a new expression.",
      ask = "What have you looked at all your life without once asking the plainest question about it?" },

    { id = "axes", title = "The Strangers with Axes", at = 1440,
      "A sentinel of Ashenvale will tell this if asked, and not kindly. The druids were asleep and the borders quiet when green-skinned strangers came up from the south and began felling the forest for timber.",
      "They were orcs, newly landed, though nobody knew the word then. The Sentinels fought them tree by tree. Cenarius himself came to drive them out, and for a time it seemed the forest would simply close over them.",
      "Then the orcs drank from a pool that a demon had fouled with its blood, and came back burning with stolen strength. They killed Cenarius. The Sentinels will tell you the forest went silent, and that they heard it do so.",
      "Those same orcs, freed of the blood, stood with us at Hyjal not long after. Their chieftain died killing the demon who had tricked him. People at home know this. It has not made the stumps of Ashenvale easier to walk past.",
      ask = "Can an ally's later courage ever settle an earlier wrong, or do the two simply stand side by side?" },

    { id = "waking", title = "The Horn", at = 1450,
      "The way it is told at home, the demons had returned and the forest's keeper was dead, and Tyrande judged that the Sentinels could not hold alone. She went to wake the druids, which had not been done in an age.",
      "She carried the Horn of Cenarius to the barrow where Malfurion slept, and sounded it. He woke. Then the two of them went on from den to den rousing the others, the druids of the talon and of the claw.",
      "Some had slept so long in the shape of bears that they had half forgotten any other, the story goes, and had to be reminded who they were. They came up into a world at war. Nobody had time to tell them what else had changed.",
      ask = "Who has the harder part: the one who must wake a sleeper to bad news, or the one who wakes to it?" },

    { id = "ferry", title = "The First to Sail East", at = 1437,
      "When our people first joined the Alliance, a few went over the sea to look at the allies' lands, and the tales they brought home were not believed. The villages still tell them, with less laughter than at first.",
      "They said the humans slept at night, all at once, and left their towns unwatched but for a man with a lamp. That dwarves lived underground on purpose. That there was a city of stone with more people in it than all Ashenvale.",
      "The claim most doubted was that these peoples had whole lives no longer than an oak's youth, and were cheerful anyhow. An old huntress is said to have asked how. The traveller had put the same question over there, and been bought a drink.",
      ask = "Which would be harder to believe, coming home: how different the strangers were, or how alike?" },

    { id = "freed", title = "The Prisoner", at = 1448,
      "This part of the last war is told in lowered voices. Tyrande, wanting every weapon against the demons, went down into the prison beneath the earth and freed Illidan, against the first druid's wishes.",
      "The guards would not open the door. They were our own people, doing as they had been charged, and they died at their posts. Nobody at home tells that part without stopping for a moment afterwards.",
      "Illidan did fight the demons. In the woods we now call Felwood, they say, he seized a thing of demonic power to destroy one of their lords, and it worked. But it changed him: horns, wings, and little left that a brother could bear to look at.",
      "Malfurion sent him from our forests for good. So he was free at last, the tellers say, and more alone than he had been in the dark. Where he went afterwards is rumour, and the rumours are not happy ones.",
      ask = "Is someone who becomes monstrous in order to win still owed thanks for the winning?" },

    { id = "hyjal", title = "The Battle at Hyjal",
      "Even the youngest at home can tell how the last war ended, since it was not long ago. The demons' great lord was climbing Mount Hyjal to reach the World Tree and drink the power of the Well beneath it.",
      "Our people could not stop him alone. So, for the first time in all our history, we stood beside outsiders: humans who had fled a dying kingdom, and orcs, the very ones who had brought axes to Ashenvale.",
      "A human sorceress led the one camp and a young orc warchief the other. They held the lower slopes, each camp falling back upon the next, buying time while the druids made ready at the summit.",
      "The tellers linger on the strangeness of it more than on the fighting. Sentinels who had been shooting at orcs a season before now held a line beside them. Humans who had thought elves a nursery tale trusted one with their lives.",
      "All three peoples lost a great many that day, and all three held long enough. What the druids did at the summit is a tale of its own. But at home it is admitted, in so many words, that we did not save the world by ourselves.",
      ask = "What changes in a proud people the first time they need help and are given it?" },

    { id = "wisps", title = "The Lights among the Trees", at = 1438,
      "Children at home are told not to chase the wisps, and then told why. The small lights that drift through our woods are spirits. Of the forest, some say. Of our own dead, say others: those who chose to stay among the trees.",
      "At Hyjal, when the demon lord reached the World Tree, the first druid sounded a call and the wisps came. Not a few. They came from every forest, the story goes, more of them than anyone had known there were.",
      "They gathered about the demon like a tide of stars and burned together, and he was unmade. So when a wisp drifts across a village path now, people step aside for it. Nobody can say that one was not there.",
      ask = "If the dead of your people could do one more thing for the living, what would they choose?" },

    { id = "price", title = "The Morning After",
      "What we won at Hyjal, everyone knows. What it cost is told more quietly. The power that destroyed the demon lord was the Tree's own, spent all at once, and the dragons' blessing went with it.",
      "Nordrassil was left standing, but burned. And our people, who had not aged a day in all the time the Tree was whole, woke to find themselves mortal. Nothing felt any different, they say. That was the unsettling part.",
      "The druids hold that the Tree is healing, slowly, as trees do. Nobody promises that the old gift will come back with its leaves. In the villages they have begun, cautiously, to speak of years as things that run out.",
      ask = "Would knowing the price beforehand have changed anyone's mind on that mountain?" },

    { id = "nameday", title = "The Day You Were Born",
      "A small tale from the harbour villages. A human child off a trading ship asked an elf child when her birthday was. The elf child did not know the word. She asked at home, and her mother had to ask what it meant as well.",
      "It was explained: the day one was born, kept each year, with a gift. The village found this very odd. Why mark a day, when there had always been as many as one cared for? Then somebody pointed out, gently, that this was no longer so.",
      "They say that village keeps birthdays now, awkwardly, having had to guess at most of the dates. The gifts are seedlings. Nobody decided that. It simply seemed the right thing to give someone who has begun counting.",
      ask = "What would you choose to mark each year, if you had only just learned that years run out?" },

    { id = "teldrassil", title = "A Tree of Our Own Making", at = 1438,
      "This one is still being argued over, so I can only give it as the villages do. After Hyjal some of the druids proposed growing a new World Tree, in the hope that it would give back what the old one had.",
      "The first druid was against it, they say: such a thing would be vanity, and nature would not bless it. But he went into the Dream and did not return, and the Archdruid Fandral Staghelm, who favoured the plan, had his way.",
      "They planted it off the northern coast, and it reached its full height faster than any tree has a right to. We named it Teldrassil and built our city in its crown. The dragons were not asked for their blessing, or did not give it.",
      "We have not stopped ageing. And something is amiss in the tree: beasts gone savage, growths that should not be. The druids say it is being seen to. Most of us live there all the same. It is very beautiful.",
      ask = "When a people cannot agree whether a thing should have been made, how should they live in it?" },

    { id = "staghelm", title = "The Archdruid", at = 1457,
      "In Darnassus they will tell you, if you ask twice, that the Archdruid Fandral Staghelm leads the druids while their first teacher sleeps. He is able, tireless and sure of himself, and nobody at home disputes it.",
      "Temple and enclave lie a short walk apart, and the High Priestess and the Archdruid answer to different duties. Both, it is said, want our people strong again, and nobody claims the road to it is plain.",
      ask = "When two leaders want the same good and cannot agree on the road to it, whom should the people follow?" },

    { id = "fisher", title = "The First Catch Goes Back", at = 1439,
      "On the Darkshore coast, I am told, the old fishers put the first catch of every night back in the water alive. Ask why and the answer is, “For the towns.” There were towns once where those fish swim.",
      "A young fisher called it waste and kept hers. Nothing befell her: no storm, no torn net. Only, the old fishers stopped naming the drowned streets to her as they rowed over them, and she found that she minded.",
      ask = "What is lost when someone stops telling you the names of things?" },

    { id = "watchers", title = "The Watchers",
      "I know this only as hearsay, as most do. When Illidan was locked away, a company was set to guard him: the Watchers, drawn from our own people, with a warden over them. Maiev Shadowsong is the name that is given.",
      "They kept that door through all the long ages, unseen and unthanked. When he was freed and the guards slain, the tale says, the warden waited for nobody's leave. She went after him over the sea, and has not come back.",
      ask = "What becomes of a guard whose whole life was one door, once the door stands open?" },

    { id = "ancients", title = "The Ones Who Walk", at = 1439,
      "Visitors to our lands are warned, a little late as a rule, that some of the trees are people. The ancients are older than the forests they stand in: great trunks with faces, hands like boughs, and long, slow thoughts.",
      "They were our allies before we had any others. Some keep lore, and will share it with anyone prepared to listen for most of a night. Some are for war, and train the sentinels. The lesser treants go where the druids ask.",
      "An ancient may stand in one grove so long that a village forgets it can move. Then one evening it is a few paces to the left. The custom is to say nothing about it, and to go round.",
      ask = "How would you speak to someone for whom your whole life was a single afternoon?" },

    { id = "cloak", title = "The Unfinished Cloak",
      "A weaver, the story runs, had one cloak on her loom for longer than her village had stood where it stands. There was no hurry. Each season she added a hand's width, unpicked half of it, and was content.",
      "After Hyjal she finished it in a single winter. Those who saw it say it was good, not perfect, and that she wore it everywhere. Asked if she regretted the haste, she said she had not known until then that it was a cloak.",
      ask = "What are you still improving that might be better simply finished?" },

    { id = "furbolg", title = "The Bear-Folk", at = 1452,
      "Children at home hear of the furbolg as the good neighbours of every tale: bear-folk of the deep woods, shamans and honey-hunters, slow to anger and fair in a trade. Their people and ours shared the forest for an age.",
      "That is not what a traveller meets now. Since the last war, tribe after tribe has turned savage: the Gnarlpine on Teldrassil, the Blackwood on Darkshore, the Deadwood in Felwood, the Winterfall in the snows. The demons' taint, most say.",
      "The Timbermaw alone have kept their minds, and they trust no one. Some at home say that we were too quick with the bow, and that so old a friendship deserved more patience. They do not say it loudly.",
      ask = "How long should an old friendship be honoured after the friend no longer knows you?" },

    { id = "desert", title = "What the Elders Leave Out", at = 1451,
      "There is a war our elders mention and then leave. It was fought in the southern desert, long before the strangers with axes, against something that came up out of the sand. That is very nearly all they will say.",
      "A child who presses is told that a wall was raised and the matter closed. The elder then finds a task that wants doing elsewhere. Our people forget nothing. This, it seems, they have agreed to remember in silence.",
      ask = "What sort of memory does a people keep by never speaking of it?" },

    { id = "verse", title = "The Song That Grew",
      "There is a song, the tale goes, that one village has sung at every full moon for as long as it has had a moonwell. A verse is added only when something happens that the whole village agrees is worth one.",
      "For an age the song did not grow by a line. Nothing happened, and people were proud of that. In the season of the last war it gained three verses, and the singers say the old tune can hardly carry them.",
      ask = "Is a long quiet with nothing to sing about a blessing, or only a long quiet?" },

    { id = "trolls", title = "The Oldest Enemy", at = 1434,
      "Before the queen, before the empire, there were the trolls. Our oldest tales have them already there when our people first looked up from the Well: great kingdoms of them, in the jungles and the forests.",
      "The tellers say the two peoples fought, and that the trolls had no answer to our magic. They gave ground, kept to what lands they had left, and nursed the grudge. Our empire spread across the rest. Nobody then asked how that felt.",
      "The empire is gone and the trolls are not. They are in every jungle and half the ruins of the world, and they remember us as we remember them. Some fight under the Horde's banner now, beside the orcs.",
      ask = "Which lasts longer between two peoples: the memory of being wronged, or of having done the wrong?" },

    { id = "dream", title = "The Dreamer's Watch", at = 1425,
      "The druids speak of a place called the Emerald Dream: the world as it would be had no hand ever cut or built in it. It lies alongside the waking world, they say, and a sleeping druid may walk there.",
      "It belongs to the green dragons and their queen, who is called the Dreamer and is said never to open her eyes. In a few places the two worlds touch. A great tree marks each one, and green dragons keep watch beneath it.",
      "There is such a tree in Ashenvale and another in Feralas, and travellers speak of two more over the sea, in a dark wood and in the eastern highlands. Our people do not go near uninvited. One does not ask a dragon what it guards.",
      ask = "If you could see the world as it was before anyone touched it, would you want to come back?" },

    { id = "question", title = "The Tauren's Answer", at = 1450,
      "A story the druids tell against themselves. When the first tauren came to Moonglade to learn, an elder druid set one of them to sit beneath a tree until she could say what it wanted. He expected this to take a season.",
      "She came back before moonset. “Water,” she said, “and for you to stop watching it.” The elder went and looked, and moved his seat. They say he has since been heard to call the tauren promising, which from him is a great deal.",
      ask = "What might a newcomer see at once that long study has taught you to overlook?" },

    { id = "sleeper", title = "The One Who Does Not Wake", at = 1450,
      "They say in Moonglade that the first of the druids lies in a barrow there, as he has lain many times before. His spirit went into the Dream after the last war. It was expected back. It has not come.",
      "The druids who tend him answer questions kindly and tell you nothing. He has slept longer than this, they point out. That is true. But in those days nobody was growing older while they waited.",
      ask = "How long would you wait for someone to wake before you began deciding things without them?" },

    { id = "children", title = "The Children of the Forest Lord", at = 1443,
      "Cenarius had children, the story goes, and they took after him in differing measure. The dryads, half doe and wholly mischief, are his daughters. The keepers of the groves are his sons, antlered and grave.",
      "And there is a tale, told at home as a caution, that one son went astray, and that the centaur of the western wastes are sprung from him. They are said to have killed him for it. Nobody tells that one to dryads.",
      ask = "What does a great parent owe the world for what their children become?" },

    { id = "moonwells", title = "Moonwells",
      "At the heart of every village of ours is a moonwell, and visitors always ask what it is for. Still water in a ring of stone, blessed by the priestesses, holding the moon's light even on a dark night.",
      "Its water heals and restores, and nobody owns it. The old ones add, when pressed, that the first moonwells were filled from the hidden Well on Hyjal. So a little of what ruined us was kept after all, and made gentle.",
      ask = "Can a dangerous thing be made safe by using only a little of it, kindly?" },

    { id = "hippogryphs", title = "Antlers and Feathers", at = 1444,
      "Hippogryphs were a gift, or so every fledgling rider is told. Cenarius shaped them for our people, the story goes: a stag's antlers, a raven's head and wings, and a pride that is entirely their own.",
      "They are not tamed. A hippogryph agrees to carry a rider, and may stop agreeing. Archers who fly with them say the bond takes longer to win than the bow takes to learn, and that the hippogryph does most of the judging.",
      ask = "What would a proud creature need to see in you before it let you climb on its back?" },

    { id = "firstwatch", title = "First Watch",
      "Every sentinel has a version of this. A girl on her first night's watch came down at dawn and reported everything: each owl, each falling leaf, a beetle, a change in the wind, a smell she could not place.",
      "It took until the sun was well up. The old sentinel heard all of it without a word, and at the end asked only about the smell. The tale does not say what the smell was. It says the girl was posted to that bough again.",
      ask = "How do you tell, among a hundred small things noticed, which is the one that matters?" },

    { id = "nightsabers", title = "The Great Cats", at = 1452,
      "Other peoples ride horses, rams, wolves. Ours have always ridden the great sabre cats, and the reason usually given is silence: a huntress on a nightsaber can cross dry leaves without a sound.",
      "A cat and its rider grow up together, it is said in the villages, and neither is quite trusted until the other vouches for it. In the far north the white frostsabers keep a pride that accepts almost nobody. People try regardless.",
      ask = "What does it say of a people that they chose a hunter, not a beast of burden, to carry them?" },
})

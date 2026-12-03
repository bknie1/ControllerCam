-- Tales_HighOrder.lua
-- The Skyborne of the High Order: what they have been told since coming to Azeroth, and a few small things of home.
-- (docs/narrative/WRITING.md is the guide; python docs/narrative/check_voice.py checks this file.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("HighOrder") then return end

S.Shelf("HighOrder", {
    ---------------------------------------------------------------------------
    -- Told to them in Azeroth
    ---------------------------------------------------------------------------
    { id = "guardian", title = "The Guardian of Tirisfal",
      "A mage in Stormwind gave me this as rumour, and asked me not to say where I had it. Long ago, he said, a secret council of mages met to deal with demons, and chose one of their number to carry the power of them all.",
      "That one was called the Guardian, a single mage made strong enough to stand alone against what the rest could not face. When a Guardian grew old, the power was handed on to the next.",
      "He did not know how it ended, or said he did not. Only that the last Guardian was the mage Medivh, and that whatever the council built to keep the world safe did not keep Medivh safe.",
      ask = "Who sat on that council, and does any of it still meet?" },

    { id = "karazhan", title = "The Tower in the Pass", at = 1430,
      "Everyone in Darkshire has a story about Karazhan, and no two agree. The tower stands at the end of Deadwind Pass. Medivh lived there, the greatest mage of his age, with a library that mages still speak of longingly.",
      "Then, they say, something dark took hold of him, and his own friends climbed the stairs and killed him. The tower has stood shut since, and the land around it has died. Nobody who told me this had been nearer than the hills.",
      ask = "What is still on the shelves of that library?" },

    { id = "dalaran", title = "The City under the Dome", at = 1416,
      "A bookseller in Stormwind speaks of Dalaran the way other people speak of a lost love. A city of mages, by his account, ruled by its own council, the Kirin Tor, and answering to no king.",
      "Every human with a gift for magic wanted to study there. It kept libraries, vaults, and dangerous things under lock. The kingdoms did not always like the mages, he said, but they came to Dalaran when they needed something understood.",
      "In the last war a demon lord brought the city's towers down with a single working. The bookseller had that from a man who watched it happen, and who never managed to finish telling it.",
      "The mages who lived went back. They raised a dome over the ruins that nothing passes through, and whatever they are doing inside, they are doing it alone. Nobody I have asked has seen past it.",
      ask = "What are the mages doing under the dome?" },

    { id = "portal", title = "The Door in the Morass", at = 1419,
      "This is how an old soldier of Stormwind told me the fall of his city, the first time it fell. He was a boy then. He told it flatly, as people tell things they have had to tell too often.",
      "Far in the south of the eastern kingdoms, in a marsh, a gateway was opened between this world and another. The orcs came through it, a whole people under arms, with nothing behind them that they wanted to go back to.",
      "Who opened it from this side? Here he lowered his voice. It was the mage Medivh, he said, the one man the kingdom trusted most with such matters. He would not swear to it. He plainly believed it.",
      "The war went on for years. The king of Stormwind was murdered in his own hall, the city burned, and those who could reach the ships sailed north to warn the kingdom of Lordaeron and ask its shelter.",
      "They came back in the end and built the city again from the ground. The soldier pointed at the white walls as he said it. “None of that is as old as I am,” he said, and seemed unsure whether to be proud of it.",
      ask = "Which of those white walls went up first?" },

    { id = "alliance", title = "The Alliance of Lordaeron",
      "I asked a dwarf in Ironforge what the old Alliance had been, and he began moving cups about the table to stand for kingdoms. I gather this is how dwarves teach history.",
      "When Stormwind fell, its survivors went north and warned the other human kingdoms. Those kingdoms had quarrelled for generations. Faced with the orcs they bound themselves together, and the dwarves and gnomes came to stand with them.",
      "It held long enough to win. One mountain kingdom dealt with the enemy in secret and was broken for it, and he turned that cup upside down. After the war, he said, the rest drifted apart again, quarrelling over what it had cost.",
      ask = "Which cups did he leave standing at the end?" },

    { id = "earthen", title = "What the Dwarves Dig For", at = 1455,
      "In the explorers' hall at Ironforge they will tell anyone who stands still why dwarves dig. Not for gold, said the one who caught me, or not only. They are looking for where they came from.",
      "They have found vaults far older than any kingdom, with doors no dwarf made. From what is carved there, the diggers believe their first ancestors were shaped out of living stone by the titans, the makers who set the world in order.",
      "He was not troubled at having makers. He was delighted. Each new tablet is a letter from them, he said, and the only trouble is that there are not yet enough to read the whole message.",
      ask = "If you learned that someone had made your people for a purpose, would you want to know what it was?" },

    { id = "gnomeregan", title = "The City the Gnomes Lost", at = 1426,
      "The gnomes of Ironforge tell this about Gnomeregan without once putting down their tools. The one who told me was repairing something I could not identify. I think the work helped.",
      "Their city was a marvel of engines, dug under the hills of Dun Morogh. Then troggs broke in from below, brutes out of the deep earth, in numbers nobody had planned for. The gnomes fought for their home alone, she said, and told few how bad it was.",
      "At the last they flooded their own halls with poison to kill the invaders. It killed a great many gnomes instead, and the troggs are there still. The survivors live in a corner of Ironforge and draw up plans for going back.",
      ask = "What do the plans for going back do about the troggs?" },

    { id = "well", title = "The Well of Eternity",
      "I record this as a priestess in Darnassus gave it to me. She spoke slowly, as one explains fire to a child who has asked to hold it.",
      "Long ago her people lived around a great lake of magic, the Well of Eternity. Their queen and her favoured nobles studied it without rest and drew on it without limit. No people had ever been so learned, or so sure of itself.",
      "Their workings were noticed. A host of demons answered and came through into the world to burn it. The war that followed is the worst her people remember, and they were not the only ones who fought in it.",
      "It ended when the Well itself was destroyed. The land broke apart around it, and one great continent became several, with the sea rushing in between. They call that the Sundering. She told all of it without once raising her voice.",
      ask = "What were the queen and her nobles trying to learn from the Well?" },

    { id = "vigil", title = "The Long Vigil", at = 1440,
      "The sentinels of Ashenvale speak of the long vigil as if it ended last week. After the Sundering, by their account, the night elves forswore the old magic. Their druids went into a long sleep to tend a dreaming world, and the women kept watch.",
      "They watched over the forests beneath a great tree that kept them from ageing. Nothing changed, and that was the purpose. Ask a sentinel how long it lasted and she will only say it was long enough to forget there was anything else.",
      ask = "What did the sentinels think about, all that time on watch?" },

    { id = "highborne", title = "Those Who Would Not Give It Up",
      "This comes from a night elf who keeps old records, and who made it plain that it was no tale for a newcomer. After the Sundering her people set the old magic aside. Not all of them agreed to.",
      "Some of the nobles who had served the old queen could not stop, or would not. Magic was their learning, their craft and their pride. To give it up, as she tells it, seemed to them the same as agreeing to be less.",
      "It came to a breach. They used the forbidden arts openly, and for that they were sent away across the sea, not to return. She told it as a matter settled long ago. I am not sure a thing like that ever settles.",
      ask = "Where across the sea did they go, and are their children there still?" },

    { id = "scourge", title = "The Plague in the Grain", at = 1422,
      "A refugee from the north told me how Lordaeron ended. She had grown up on a farm there. She began with the bread, because that is where it began.",
      "A sickness came in the grain. Those who ate it died, and then stood up again as the walking dead, serving a power in the frozen north. Villages went in a night. Nobody knew whom to trust, or what was safe to eat.",
      "The king's own son, Prince Arthas, went to war against it. He was a paladin, and the people loved him. He chased the one behind it north across the sea, and whatever he found there changed him. She would not guess at how.",
      "He came home to bells and cheering, walked into the throne room, and killed his father. The kingdom fell to the dead soon after. The worst of it, she said, was that everyone had been so glad to see him.",
      ask = "Where was she standing when the bells rang for the prince?" },

    { id = "scarlet", title = "The Scarlet Crusade", at = 1423,
      "I was warned about the Scarlet Crusade before I had thought to ask. They were Lordaeron's own, a soldier said, knights and priests who lived through the plague and swore to burn every trace of it from the land.",
      "They are fighting the dead still, and bravely. But somewhere they began to see the plague in every stranger, and now they will kill a living traveller as readily as a corpse. He called them certain, in a way that leaves room for nothing else.",
      ask = "How would a traveller prove to a Crusader that he was still alive?" },

    { id = "uther", title = "The Lightbringer", at = 1422,
      "Humans lower their voices for Uther as we do in an archive. He was the first of the paladins, I am told, the knights who carry the Light into battle along with a hammer. He trained the prince who later destroyed the kingdom.",
      "When that prince came back as a servant of the dead, Uther stood in his way and was cut down. His tomb is in the Plaguelands now, and soldiers still go out of their way to stand at it. The Light has not left the place, they told me.",
      ask = "What do the soldiers who stand at the tomb ask of him?" },

    { id = "hyjal", title = "The Tree on Mount Hyjal",
      "Three accounts of Mount Hyjal have reached me: from a human veteran, from a dwarf who had it from his cousin, and from a night elf who was there. They agree more than such accounts usually do.",
      "The demons that broke Lordaeron crossed the sea, making for the World Tree at the mountain's summit. Its power was what they wanted. Had they taken it, all three tellers say, there would be no world left to argue over.",
      "So the night elves did something they had not done in all their long watch, and stood beside strangers. Humans from over the sea and the orcs of the new Horde held the slopes with them, camp by camp, buying time.",
      "At the summit the druids called on the spirits of the forest itself, and the demon lord was destroyed. The Tree burned in the doing, and with it went the night elves' freedom from age. They paid that, the night elf said, and did not haggle.",
      ask = "Did the night elves know the price before they paid it?" },

    { id = "masons", title = "The Unpaid Stonemasons", at = 1436,
      "In Westfall they know who the bandits in the red masks used to be. The farmer who explained it to me did not defend them. He did not quite condemn them either.",
      "When Stormwind was rebuilt after the orcs burned it, the work was done by a guild of stonemasons, the finest in the kingdom. They raised the walls and the towers. When they asked for their pay, the nobles found reasons not to give it.",
      "There was a riot, and the masons were driven out. Their leader took them into hiding and swore to bring down what they had built. Those are the Defias. The city is very fine, the farmer said, and he thinks of them whenever he sees it.",
      ask = "Did any of the masons ever see a coin of their pay?" },

    { id = "darkiron", title = "The Fire under the Mountain", at = 1427,
      "Ask a Bronzebeard about the Dark Irons and you get this, told with grim satisfaction. The dwarves were once three clans who fell out and went to war with one another, and the Dark Irons were losing.",
      "Their sorcerer-thane reached for help beyond his understanding, the smith said, and called up a lord of fire from under the earth. It came, the mountains around it shattered, and a burning peak rose where he stood.",
      "The Dark Irons were not saved by it. They have served that fire ever since, deep inside the mountain. The smith spat when he had finished. I gathered it was meant for the fire lord and not for me.",
      ask = "When you call on something greater than yourself to win, how do you know it will let you go afterwards?" },

    { id = "forsaken", title = "The Dead Who Slipped the Leash", at = 1420,
      "This one does the rounds in Southshore, among people who can nearly see the Forsaken's country from their own fields and wish they could not. I pass it on with their bias attached.",
      "The dead of Lordaeron were raised to serve a single will, the power that sent the plague. Then that will weakened, and some woke to find their minds their own. Their queen, one of the dead herself, gathered them in the ruined capital.",
      "The Southshore people see only monsters, and perhaps they are right. But one part stayed with me. A whole people belonged to something else, and one morning did not. Nobody could tell me what the Forsaken did with that first day.",
      ask = "What did the first of them to wake say, and to whom?" },

    { id = "orcs", title = "The Blood the Orcs Drank",
      "The orcs were not always as they were when they burned Stormwind. A veteran of the orc wars said so, and he had fought them, which is why I was inclined to believe him.",
      "The story is that their chieftains drank a demon's blood for the strength to conquer. It gave them the strength. It also bound them. A whole people was driven by a rage that was not its own, and left hollow when the wars were lost.",
      "Their young Warchief, Thrall, led them out of the camps where they were held and back to the old ways of their shamans. The veteran liked orcs no better for it. But he called it the hardest thing he had seen a people do.",
      ask = "What did the shamans have to teach the orcs over again, after all that?" },

    { id = "theramore", title = "The Mage Who Crossed the Sea", at = 1445,
      "Sailors on the Menethil run tell this about Jaina Proudmoore. She was a young mage of Dalaran when the plague came to Lordaeron, and she believed a warning that others had waved away, that the land was lost and the living must go west.",
      "She took everyone who would follow her in ships across the sea, to a continent none of them had seen. They are there still, in a city on a rock off a marsh. The sailors call it mad and brave, usually in the same breath.",
      ask = "Who gave her the warning that the others waved away?" },

    { id = "teldrassil", title = "The New Tree", at = 1438,
      "A boatman at the foot of Teldrassil will tell you, if no sentinel is near, that the tree is new as night elves count. Their druids grew it after the old World Tree burned. They wanted back what the first tree had given them.",
      "He said, quietly, that it was grown without the blessing the first one had, and that not every druid thinks it was wise. Then a sentinel walked by, and he began to talk about the tides.",
      ask = "When the thing a people relied on is lost, should it grow another, or learn to do without?" },

    ---------------------------------------------------------------------------
    -- Small things of home
    ---------------------------------------------------------------------------
    { id = "stormapples", title = "Stormapples",
      "Ask anyone from Zephras Isle about Windfield Orchard and they will not describe it. They will breathe in. The smell of stormapples is sharp and sweet at once, with an edge like coming rain, and it gets into clothes, hair and paper.",
      "There is an apple seller in Stormwind at whose stall I have stood far too long. Good fruit, honestly grown. She asked what I was looking for. I could not tell her I was trying to make her apples smell like something else.",
      ask = "What would the apple seller make of a stormapple?" },

    { id = "windstone", title = "A Windstone, Two Explanations",
      "At home everyone has heard of a windstone that hums, and everyone puts it somewhere different. Put a hand on the right stone and you feel it before you hear it, one low note, steady, as if the stone were thinking.",
      "A Windshaper will tell you a spirit speaks through it. One of our order will say it is air moving over rock, and offer to show the working. I heard both said over the same stone one afternoon. I put my hand on it. I am still not sure what I felt.",
      ask = "Was it a spirit under my hand, or only air moving over rock?" },

    { id = "owed", title = "What Is Owed to the Wind",
      "Back home there is an argument everyone knows by heart. I heard it best one evening, between a scholar of our order and a Windshaper, across a table that neither of them would leave first.",
      "The Windshaper's case was that the wind spirits built our home. Everything we have stands on their gift, and a gift that large is a debt. To study the wind without honouring it is to rob the house you live in.",
      "The scholar answered that a builder is owed thanks, not obedience for ever, and that a people that cannot stand without leaning has been given a lodging, not a home. Neither convinced the other. They did, I noticed, keep filling each other's cup.",
      ask = "Can you honour a debt and still mean to outgrow the one you owe it to?" },

    { id = "cultist", title = "A Figure on the Ridge",
      "People at home talk about the Al'Aketh in lowered voices, and most of them have a story of seeing one. The one I remember best was a field hand's. One evening, a long way off, a figure stood on a ridge with its face to the wind, quite still.",
      "She watched until the light went, she said, and it never moved. She could not say what it wanted, and that was what frightened her. Both orders stood against the cult. Neither has explained to my satisfaction what draws anyone to it.",
      ask = "What was the figure on the ridge listening for?" },

    { id = "describing", title = "Describing Home to a Dwarf",
      "An innkeeper in Loch Modan asked me what my home was like, and I found I had only names to give him. Windstones. Wind hollows. Galestriders, cirrusflies, the Rohashi Spires. He nodded politely at each one.",
      "Then he asked what a galestrider was like, and I heard myself tell him he would have to see one. It is the answer I most dislike being given. I have catalogued half his country by now, and could not get mine across a table.",
      ask = "What would the innkeeper make of a galestrider, if he ever saw one?" },

    { id = "falaath", title = "Four Reasons for Falaath",
      "Every child at home knows the ruins of Falaath Village, and no two of them were given the same reason for the ruin. That, more than the broken walls, is what people remember of being walked past it when young.",
      "A grandmother's version blamed a storm that came down out of a clear sky. A Windshaper's blamed people who forgot what they owed. A field hand swore the Al'Aketh had a hand in it. A scholar of our order said only that the records were incomplete.",
      "The old world, I have found, tells its ruins the same way. Lordaeron, Gnomeregan and Dalaran change with whoever is talking. I used to think a people at least agreed about its ruins. I have heard Gnomeregan told three ways in one afternoon.",
      "The walls of Falaath stand as they always have. Only the stories change, and they grow with every teller. I set the four down here side by side, and leave the choosing to somebody who knows more than I do.",
      ask = "What reason would the people who lived in Falaath have given?" },

    { id = "galestriders", title = "When the Galestriders Ran",
      "Field hands in the Gustberry Lowlands tell of the day the galestriders ran. A herd grazing at the edge of the fields lifted their heads all at once, one still afternoon, and set off towards the Shen'dar Highlands at a pace nobody had seen.",
      "There was not a cloud. The farmers stood and watched them go. A Windshaper among them said the spirits had warned the beasts. A scholar of our order said they had felt some change in the air that we could not. They argued, and nobody went in.",
      "The storm came down an hour later, flat and hard. Two barns lost their roofs, and the farmers lost most of a season's work. The galestriders came back next morning, quite calm, and went on grazing as though nothing whatever had happened.",
      "Since then, when the galestriders lift their heads together, the Lowland farmers bring the tools in first and argue about the reason afterwards. Both orders count that as a point to themselves. The farmers count it as common sense.",
      ask = "What did the galestriders feel coming, that still afternoon?" },

    { id = "shrieklings", title = "What the Shrieklings Shriek At",
      "Children at home are warned that the shrieklings of Shadowgale Forest shriek at liars, and that the forest is so loud at night because of all the lies people tell on the road there.",
      "Every child tests this, and every child learns that shrieklings shriek at everything, honest folk and liars, falling leaves and one another. The warning is passed on regardless. A forest that loud, it is said, keeps children truthful just in case.",
      ask = "Who first told a child that shrieklings shriek at liars?" },

    { id = "thendal", title = "The Empty Notebook",
      "The young who start out in Thendal Grove are each handed an empty notebook, as the custom is told at home, and told to fill it before they are allowed to argue with their elders.",
      "Most fill it within a season, with flutterflies, cirrusflies, the shapes of clouds and every rule they believe the elders have got wrong. Nobody ever reads the notebooks. The elders seem quite content with that.",
      "Some carry theirs a very long way. Out here, I am told, the old pages turn out more useful than many a book of the old world. A list of what one was certain of, in one's own hand, is a fine thing to check oneself against.",
      ask = "What would you find, reading what you were sure of when you first set out?" },

    { id = "light", title = "The Light Asks Nothing", at = 1453,
      "I asked a priest in the cathedral of Stormwind what the Light was, and whom it belonged to. He took the question seriously, which I had not expected. It belongs to nobody, he said. That was the first surprise.",
      "It is not a spirit, as he tells it, nor a god with a name and a temper. It is a power that answers faith and right conduct. A paladin calls on it, a priest heals with it, and neither owes it anything in return.",
      "I pressed him. Surely there was a price, I said. Offerings, a debt, a reckoning later on. He said no. One gives what one can because it is right, not because the Light keeps an account. I said that sounded like a debt with no ledger. He laughed.",
      "I have thought about it on many roads since. At home the whole argument is what we owe the wind spirits, and whether we may stand on our own. Here is a people that leans on something entirely, and calls itself free.",
      "A Windshaper would say the humans have simply not been sent the bill yet. A scholar of our order would say the Light must be a force like any other, waiting to be understood. The priest would say we were both missing it. I have not decided.",
      ask = "What would the priest do if the Light ever did send a bill?" },

    { id = "tram", title = "The Carriage with No Beast", at = 1455,
      "A gnome mechanic at the Ironforge end of the tram explained it to me, at a length which suggested nobody had asked him properly in years. The carriages run through a tunnel under the mountains, all the way to Stormwind.",
      "No beast draws them and no spirit moves them. There is an engine, a track and a great deal of careful work. I asked whom they thanked when it ran to time. He looked at me as if I had asked whom one thanks for a sum coming out right.",
      "I have turned that over since. A small people, the same who have since lost their own city, drove a road under a mountain range with dwarven picks, their own sums and no help from anything above them. It is exactly what our order says can be done.",
      "And yet he walks the tunnel himself, he told me, tapping every rail, because a thing that owes nothing to anyone is a thing nobody but you will look after. That half of the lesson I had never heard argued at home.",
      ask = "How many rails does he tap on one walk through the tunnel?" },

    { id = "gryphons", title = "Raised to Each Other", at = 1425,
      "A dwarf in Ironforge told me of his cousins in the northern hills, the Wildhammer, who live in the open air and ride gryphons. Not hired ones, he said. A Wildhammer and his gryphon are raised to each other, and neither owns the other.",
      "I asked what the gryphon was owed for carrying him. Meat, the dwarf said, and loyalty, and to be mourned like kin if it fell. He thought it a strange question. I thought it the only question, and we looked at one another for a while.",
      "The gryphons for hire at the flight posts are another matter, he said, and a Wildhammer would not care for the arrangement. Nobody, so far as I can find, has asked the gryphons.",
      ask = "What would a gryphon say it was owed, if anyone asked?" },

    { id = "goblin", title = "Everything Has a Price", at = 1434,
      "A goblin in Booty Bay, learning that I came from a home the wind spirits had built, asked at once what they charged for it. Nothing, I said; it was a gift. He looked honestly sorry for me, and said there was no such thing.",
      "Then he offered to work out what we owed, with interest, for a small fee. I declined. But the sum has stayed with me, and I notice the Windshapers have been doing it for years without his help.",
      ask = "What would the goblin's sum have come to?" },

    ---------------------------------------------------------------------------
    -- More told to them in Azeroth, and one more of home
    ---------------------------------------------------------------------------
    { id = "sailors", title = "The Mate and the Wind", at = 1437,
      "On the boat out of Menethil Harbor I asked the mate how his people had come to terms with the wind. He did not follow the question. I put it another way, and he said they set the sails to it and cursed it when it dropped, as sailors always had.",
      "I watched him through the whole crossing. He read the sky by the colour of the cloud and the sea by the set of the swell, and changed the trim a dozen times without once looking pleased with himself. He knew the wind as well as any Windshaper.",
      "He owes it nothing, he told me, and it owes him nothing. Some days it fills his sails and some days it drowns his friends. He leaves a coin on the rail as the boat comes into harbour, only because his mother did, and he would feel a fool not to.",
      "When we came in at Auberdine he set the coin on the rail and did not watch to see what became of it. I did. It was still there when the passengers went ashore, and gone when I looked back from the end of the pier.",
      ask = "Who took the mate's coin from the rail?" },

    { id = "night_watch", title = "The Watch in Darkshire", at = 1431,
      "The Night Watch of Darkshire is the town's own people, a blacksmith, a farmer's sons, the woman who keeps the inn's accounts, who stand at the edge of the wood with lanterns because the dead come walking out of Raven Hill after dark.",
      "I asked one of them why Stormwind sent no soldiers. She said the town had written, more than once, and the king's men were needed elsewhere, and in any case the dead did not wait for letters. So they had stopped writing and taken up drilling instead.",
      "Our order argues at home that a people should stand without leaning on anything above it. I had pictured that argument settled in libraries. In Darkshire a blacksmith with a lantern settles it every night, and I doubt she thinks it worth discussing." },

    { id = "forest_lord", title = "The Forest Lord Who Fell", at = 1440,
      "A sentinel in Astranaar told me of Cenarius, the great spirit of her people's forests, half stag and half giant, who taught their first druids. I asked what they had given him for it. She said they had loved him, and seemed to think that answered it.",
      "Then orcs came into Ashenvale with axes, and Cenarius came out to drive them off, and the orcs killed him. She told that part plainly. A people that had leaned on him for an age found itself with nobody to lean on, in the middle of a war.",
      "They held. The sentinels kept the borders, the druids woke from their long sleep, and within a season they stood beside strangers on Mount Hyjal and won. She told it the way one tells of a hard winter, without pride, as the work that came next.",
      "I have thought since of the Windshapers, who dread the day the spirits who built our home might turn away, and of our own order, who at times talk as if we would welcome it. Neither of us had pictured it happening to people who still loved him.",
      ask = "What did the sentinels do on the first night after Cenarius fell?" },

    { id = "shamans", title = "Spirits of the Air",
      "A trader from Theramore, who deals with the orcs under the Lady Proudmoore's peace, told me their shamans speak with the spirits of earth, fire, water and air. The air, he said, as if it were nothing much. I asked him to say that part again.",
      "As he understood it, a shaman asks the spirits for help and they answer if they choose, a bargain struck with respect on both sides. Their Warchief is a shaman himself, and the trader thinks that is half the reason the orcs keep their word.",
      "So this world has spirits of the wind as well, and a whole people who treat with them. I had thought of the wind spirits as ours, the ones who built our home. It had never crossed my mind that the air here might have spirits of its own.",
      "I wrote the trader's words down that night and read them over more than once. If the orcs treat with the air here, somebody in this world has dealt with wind spirits all along, without our help or our argument, and I would like to hear how it goes." },

    { id = "merit", title = "How the Gnomes Choose", at = 1455,
      "A gnome in Tinker Town was pleased, when I asked, to explain how her people choose the one who leads them. The High Tinker is picked for his work, she said, by people who understand the work, and nobody is born to the post.",
      "I asked whether it had served them well. She said the same way of choosing had given them the adviser whose plan cost them their city and the High Tinker who has held them together since, and that she would not trade it for any other.",
      "Then she asked how my own people choose. I talked for some time about the two orders and their argument, and she listened politely, and it was only on the walk back to the inn that I noticed I had not answered her." },

    { id = "mug", title = "A Mug on the Floor", at = 1455,
      "In Ironforge, when a new cask is tapped, the brewer pours the first mug onto the stone floor, every drop. I saw it done and asked about it. The mountain's share, the brewer said, and drew the second mug as if that settled it.",
      "I had taken these for the best example of what our order hopes for, a people with no spirits to thank, who dug their own halls and lit their own forge. And here they were, pouring good ale on the floor for a mountain that had never asked for any.",
      "I asked whether the mountain had ever done anything for him. He laughed and stamped on the floor twice, the way one knocks at a door. It holds up the roof, he said, and drank the second mug himself.",
      ask = "If the mountain never asked for the ale, what is the brewer paying for?" },

    { id = "library", title = "The Shelf of Labels", at = 1453,
      "The Royal Library in Stormwind Keep is smaller than I had hoped, and its librarian knew it before I spoke. Most of the old library burned with the first city, she told me, and the kingdom's scholars have been filling the shelves again ever since.",
      "She was proudest of a long shelf of labels with no books behind them. Each label carries the title of a lost book, written from somebody's memory, with the name of whoever remembered it and what they could recall of what was inside.",
      "Some labels have a line or two. One has a page pinned to it, in a shaky hand, by an old man who read the book as a boy. She would settle, she said, for people remembering more, and she gave me a blank label in case I ever came across one.",
      "I keep the label pressed in my notebook, and find I look at it more often than at my own pages, wondering which of the things I set down out here will end up as somebody's label one day." },

    { id = "spires", title = "Counting the Spires",
      "Scholars of our order have counted the Rohashi Spires more than once and never agreed on the number. From the Shen'dar Highlands you get one count, from the Gustberry Lowlands another, and close up some that looked like one turn out to stand apart.",
      "At home they tell of a child from Shen'dar Village who walked to the foot of every spire with a pebble for each in her pocket, and came home with a number nobody believed. The scholars still use her number, quietly, when nobody is checking." },
})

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
      "That one was called the Guardian: a single mage made strong enough to stand alone against what the rest could not face. When a Guardian grew old, the power was handed on to the next. So the story goes.",
      "He did not know how it ended, or said he did not. Only that the last Guardian was the mage Medivh, and that whatever the council built to keep the world safe did not keep Medivh safe.",
      ask = "Is a great power safer shared among many careful hands, or held by one who answers to nobody?" },

    { id = "karazhan", title = "The Tower in the Pass", at = 1430,
      "Everyone in Darkshire has a story about Karazhan, and no two agree. The tower stands at the end of Deadwind Pass. Medivh lived there, the greatest mage of his age, with a library that mages still speak of longingly.",
      "Then, they say, something dark took hold of him, and his own friends climbed the stairs and killed him. The tower has stood shut since, and the land around it has died. Nobody who told me this had been nearer than the hills.",
      ask = "If the knowledge in that tower is what ruined him, should anyone go looking for it?" },

    { id = "dalaran", title = "The City under the Dome", at = 1416,
      "A bookseller in Stormwind speaks of Dalaran the way other people speak of a lost love. A city of mages, by his account, ruled by its own council, the Kirin Tor, and answering to no king.",
      "Every human with a gift for magic wanted to study there. It kept libraries, vaults, and dangerous things under lock. The kingdoms did not always like the mages, he said, but they came to Dalaran when they needed something understood.",
      "In the last war a demon lord brought the city's towers down with a single working. The bookseller had that from a man who watched it happen, and who never managed to finish telling it.",
      "The mages who lived went back. They raised a dome over the ruins that nothing passes through, and whatever they are doing inside, they are doing it alone. Nobody I have asked has seen past it.",
      ask = "When a people shuts itself away to rebuild, how will it know the day to open the door?" },

    { id = "portal", title = "The Door in the Morass", at = 1419,
      "This is how an old soldier of Stormwind told me the fall of his city, the first time it fell. He was a boy then. He told it flatly, as people tell things they have had to tell too often.",
      "Far in the south of the eastern kingdoms, in a marsh, a gateway was opened between this world and another. The orcs came through it: a whole people under arms, with nothing behind them that they wanted to go back to.",
      "Who opened it from this side? Here he lowered his voice. The mage Medivh, people say: the one man the kingdom trusted most with such matters. He would not swear to it. He plainly believed it.",
      "The war went on for years. The king of Stormwind was murdered in his own hall, the city burned, and those who could reach the ships sailed north to warn the kingdom of Lordaeron and ask its shelter.",
      "They came back in the end and built the city again from the ground. The soldier pointed at the white walls as he said it. “None of that is as old as I am,” he said, and seemed unsure whether to be proud of it.",
      ask = "How does a kingdom decide whom to trust with dangerous knowledge, and what can it do once the trust is given?" },

    { id = "alliance", title = "The Alliance of Lordaeron",
      "I asked a dwarf in Ironforge what the old Alliance had been, and he began moving cups about the table to stand for kingdoms. I gather this is how dwarves teach history.",
      "When Stormwind fell, its survivors went north and warned the other human kingdoms. Those kingdoms had quarrelled for generations. Faced with the orcs they bound themselves together, and the dwarves and gnomes came to stand with them.",
      "It held long enough to win. One mountain kingdom dealt with the enemy in secret and was broken for it: he turned that cup upside down. After the war, he said, the rest drifted apart again, quarrelling over what it had cost.",
      ask = "Does binding yourself to others in danger make a people less its own, or is it how a people stays its own?" },

    { id = "earthen", title = "What the Dwarves Dig For", at = 1455,
      "In the explorers' hall at Ironforge they will tell anyone who stands still why dwarves dig. Not for gold, said the one who caught me, or not only. They are looking for where they came from.",
      "They have found vaults far older than any kingdom, with doors no dwarf made. From what is carved there, the diggers believe their first ancestors were shaped out of living stone by the titans, the makers who set the world in order.",
      "He was not troubled at having makers. He was delighted. Each new tablet is a letter from them, he said, and the only trouble is that there are not yet enough to read the whole message.",
      ask = "If you learned that someone had made your people for a purpose, would you want to know what it was?" },

    { id = "gnomeregan", title = "The City the Gnomes Lost", at = 1426,
      "The gnomes of Ironforge tell this about Gnomeregan without once putting down their tools. The one who told me was repairing something I could not identify. I think the work helped.",
      "Their city was a marvel of engines, dug under the hills of Dun Morogh. Then troggs broke in from below: brutes out of the deep earth, in numbers nobody had planned for. The gnomes fought for their home alone, she said, and told few how bad it was.",
      "At the last they flooded their own halls with poison to kill the invaders. It killed a great many gnomes instead, and the troggs are there still. The survivors live in a corner of Ironforge and draw up plans for going back.",
      ask = "When is asking for help the proud thing to do, and when is refusing it?" },

    { id = "well", title = "The Well of Eternity",
      "I record this as a priestess in Darnassus gave it to me: slowly, as one explains fire to a child who has asked to hold it.",
      "Long ago her people lived around a great lake of magic, the Well of Eternity. Their queen and her favoured nobles studied it without rest and drew on it without limit. No people had ever been so learned, or so sure of itself.",
      "Their workings were noticed. A host of demons answered and came through into the world to burn it. The war that followed is the worst her people remember, and they were not the only ones who fought in it.",
      "It ended when the Well itself was destroyed. The land broke apart around it: one great continent became several, with the sea rushing in between. They call that the Sundering. She told all of it without once raising her voice.",
      ask = "Was the fault in the knowledge itself, or in never asking what it might draw?" },

    { id = "vigil", title = "The Long Vigil", at = 1440,
      "The sentinels of Ashenvale speak of the long vigil as if it ended last week. After the Sundering, by their account, the night elves forswore the old magic. Their druids went into a long sleep to tend a dreaming world, and the women kept watch.",
      "They watched over the forests beneath a great tree that kept them from ageing. Nothing changed, and that was the purpose. Ask a sentinel how long it lasted and she will only say: long enough to forget there was anything else.",
      ask = "Is a people that changes nothing for an age keeping faith, or only keeping still?" },

    { id = "highborne", title = "Those Who Would Not Give It Up",
      "This comes from a night elf who keeps old records, and who made it plain that it was no tale for a newcomer. After the Sundering her people set the old magic aside. Not all of them agreed to.",
      "Some of the nobles who had served the old queen could not stop, or would not. Magic was their learning, their craft and their pride. To give it up, as she tells it, seemed to them the same as agreeing to be less.",
      "It came to a breach. They used the forbidden arts openly, and for that they were sent away across the sea, not to return. She told it as a matter settled long ago. I am not sure a thing like that ever settles.",
      ask = "If a people's whole craft is judged too dangerous to keep, who has the right to make them put it down?" },

    { id = "scourge", title = "The Plague in the Grain", at = 1422,
      "A refugee from the north told me how Lordaeron ended. She had grown up on a farm there. She began with the bread, because that is where it began.",
      "A sickness came in the grain. Those who ate it died, and then stood up again as the walking dead, serving a power in the frozen north. Villages went in a night. Nobody knew whom to trust, or what was safe to eat.",
      "The king's own son, Prince Arthas, went to war against it. He was a paladin, and the people loved him. He chased the one behind it north across the sea, and whatever he found there changed him. She would not guess at how.",
      "He came home to bells and cheering, walked into the throne room, and killed his father. The kingdom fell to the dead soon after. The worst of it, she said, was that everyone had been so glad to see him.",
      ask = "How much weight can one gifted person carry for a kingdom before the kingdom forgets how to stand?" },

    { id = "scarlet", title = "The Scarlet Crusade", at = 1423,
      "I was warned about the Scarlet Crusade before I had thought to ask. They were Lordaeron's own, a soldier said: knights and priests who lived through the plague and swore to burn every trace of it from the land.",
      "They are fighting the dead still, and bravely. But somewhere they began to see the plague in every stranger, and now they will kill a living traveller as readily as a corpse. He called them certain, in a way that leaves room for nothing else.",
      ask = "How would you know the day your own certainty stopped serving you?" },

    { id = "uther", title = "The Lightbringer", at = 1422,
      "Humans lower their voices for Uther as we do in an archive. He was the first of the paladins, I am told: knights who carry the Light into battle along with a hammer. He trained the prince who later destroyed the kingdom.",
      "When that prince came back as a servant of the dead, Uther stood in his way and was cut down. His tomb is in the plaguelands now, and soldiers still go out of their way to stand at it. They say the Light has not left the place.",
      ask = "When the pupil goes wrong, how much of it belongs to the teacher?" },

    { id = "hyjal", title = "The Tree on Mount Hyjal",
      "Three accounts of Mount Hyjal have reached me: from a human veteran, from a dwarf who had it from his cousin, and from a night elf who was there. They agree more than such accounts usually do.",
      "The demons that broke Lordaeron crossed the sea, making for the World Tree at the mountain's summit. Its power was what they wanted. Had they taken it, all three tellers say, there would be no world left to argue over.",
      "So the night elves did what they had not done in all their long watch: they stood beside strangers. Humans from over the sea and the orcs of the new Horde held the slopes with them, camp by camp, buying time.",
      "At the summit the druids called on the spirits of the forest itself, and the demon lord was destroyed. The Tree burned in the doing, and with it went the night elves' freedom from age. They paid that, the night elf said, and did not haggle.",
      ask = "What would you give up for good to keep everything else, and who should get to decide?" },

    { id = "masons", title = "The Unpaid Stonemasons", at = 1436,
      "In Westfall they know who the bandits in the red masks used to be. The farmer who explained it to me did not defend them. He did not quite condemn them either.",
      "When Stormwind was rebuilt after the orcs burned it, the work was done by a guild of stonemasons, the finest in the kingdom. They raised the walls and the towers. When they asked for their pay, the nobles found reasons not to give it.",
      "There was a riot, and the masons were driven out. Their leader took them into hiding and swore to bring down what they had built. Those are the Defias. The city is very fine, the farmer said, and he thinks of them whenever he sees it.",
      ask = "What does a city owe the hands that built it, and what becomes of the debt if it is never paid?" },

    { id = "darkiron", title = "The Fire under the Mountain", at = 1427,
      "Ask a Bronzebeard about the Dark Irons and you get this, told with grim satisfaction. The dwarves were once three clans who fell out and went to war with one another, and the Dark Irons were losing.",
      "Their sorcerer-thane reached for help beyond his understanding, the smith said, and called up a lord of fire from under the earth. It came. The summoning shattered the mountains around it and raised a burning peak where he stood.",
      "The Dark Irons were not saved by it. They have served that fire ever since, deep inside the mountain. The smith spat when he had finished. I gathered it was meant for the fire lord and not for me.",
      ask = "When you call on something greater than yourself to win, how do you know it will let you go afterwards?" },

    { id = "forsaken", title = "The Dead Who Slipped the Leash", at = 1420,
      "The story goes round Southshore, among people who can nearly see the Forsaken's country from their own fields and wish they could not. I pass it on with their bias attached.",
      "The dead of Lordaeron were raised to serve a single will: the power that sent the plague. Then, they say, that will weakened, and some woke to find their minds their own. Their queen, one of the dead herself, gathered them in the ruined capital.",
      "The Southshore people see only monsters, and perhaps they are right. But one part stayed with me: a whole people belonged to something else, and one morning did not. Nobody could tell me what the Forsaken did with that first day.",
      ask = "Free of the thing that made you: what decides what you become next?" },

    { id = "orcs", title = "The Blood the Orcs Drank",
      "The orcs were not always as they were when they burned Stormwind. A veteran of the orc wars said so, and he had fought them, which is why I was inclined to believe him.",
      "The story is that their chieftains drank a demon's blood for the strength to conquer. It gave them the strength. It also bound them: a whole people driven by a rage that was not their own, and left hollow when the wars were lost.",
      "Their young Warchief, Thrall, led them out of the camps where they were held and back to the old ways of their shamans. The veteran liked orcs no better for it. But he called it the hardest thing he had seen a people do.",
      ask = "Can a people take strength from a greater power and still call its victories its own?" },

    { id = "theramore", title = "The Mage Who Crossed the Sea", at = 1445,
      "Sailors on the Menethil run tell this about Jaina Proudmoore. She was a young mage of Dalaran when the plague came to Lordaeron, and she believed a warning that others had waved away: the land was lost, and the living must go west.",
      "She took everyone who would follow her in ships across the sea, to a continent none of them had seen. They are there still, in a city on a rock off a marsh. The sailors call it mad and brave, usually in the same breath.",
      ask = "How do you tell the one warning worth leaving home for from all the ones that are only noise?" },

    { id = "teldrassil", title = "The New Tree", at = 1438,
      "A boatman at the foot of Teldrassil will tell you, if no sentinel is near, that the tree is new as night elves count: grown by their druids after the old World Tree burned. They wanted back what the first tree had given them.",
      "He said, quietly, that it was grown without the blessing the first one had, and that not every druid thinks it was wise. Then a sentinel walked by, and he began to talk about the tides.",
      ask = "When the thing a people relied on is lost, should it grow another, or learn to do without?" },

    ---------------------------------------------------------------------------
    -- Small things of home
    ---------------------------------------------------------------------------
    { id = "stormapples", title = "Stormapples",
      "Ask anyone from Zephras Isle about Windfield Orchard and they will not describe it. They will breathe in. The smell of stormapples is sharp and sweet at once, with an edge like coming rain, and it gets into clothes, hair and paper.",
      "There is an apple seller in Stormwind at whose stall I have stood far too long. Good fruit, honestly grown. She asked what I was looking for. I could not tell her I was trying to make her apples smell like something else.",
      ask = "How much of home is a place, and how much is a smell that nothing else will ever match?" },

    { id = "windstone", title = "A Windstone, Two Explanations",
      "At home everyone has heard of a windstone that hums, and nobody agrees which one it is. Put a hand on the right stone, people say, and you feel it before you hear it: one low note, steady, as if the stone were thinking.",
      "A Windshaper will tell you a spirit speaks through it. One of our order will say it is air moving over rock, and offer to show the working. I heard both said over the same stone one afternoon. I put my hand on it. I am still not sure what I felt.",
      ask = "If two explanations fit the same sound, what would it take to choose between them?" },

    { id = "owed", title = "What Is Owed to the Wind",
      "Back home there is an argument everyone knows by heart. I heard it best one evening, between a scholar of our order and a Windshaper, across a table that neither of them would leave first.",
      "The Windshaper said: the wind spirits built our home. Everything we have stands on their gift, and a gift that large is a debt. To study the wind without honouring it is to rob the house you live in.",
      "The scholar said: a builder is owed thanks, not obedience for ever. A people that cannot stand without leaning has been given a lodging, not a home. Neither convinced the other. They did, I noticed, keep filling each other's cup.",
      ask = "Can you honour a debt and still mean to outgrow the one you owe it to?" },

    { id = "cultist", title = "A Figure on the Ridge",
      "People at home talk about the Al'Aketh in lowered voices, and most of them have a story of seeing one. The one I remember best was a field hand's. One evening, a long way off, a figure stood on a ridge with its face to the wind, quite still.",
      "She watched until the light went, she said, and it never moved. She could not say what it wanted, and that was what frightened her. Both orders stood against the cult. Neither has explained to my satisfaction what draws anyone to it.",
      ask = "What does a cult offer that an argument between scholars does not?" },

    { id = "describing", title = "Describing Home to a Dwarf",
      "An innkeeper in Loch Modan asked me what my home was like, and I found I had only names to give him. Windstones. Wind hollows. Galestriders, cirrusflies, the Rohashi Spires. He nodded politely at each one.",
      "Then he asked what a galestrider was like, and I heard myself say: you would have to see one. It is the answer I most dislike being given. I have catalogued half his country by now, and could not get mine across a table.",
      ask = "What is lost when a place is turned into words, and can the loss be helped?" },

    { id = "falaath", title = "Four Reasons for Falaath",
      "Every child at home knows the ruins of Falaath Village, and no two of them were given the same reason for the ruin. That, more than the broken walls, is what people remember of being walked past it when young.",
      "A grandmother's version blamed a storm that came down out of a clear sky. A Windshaper's blamed people who forgot what they owed. A field hand swore the Al'Aketh had a hand in it. A scholar of our order said only that the records were incomplete.",
      "The old world, I have found, tells its ruins the same way. Lordaeron, Gnomeregan, Dalaran: each is told differently by whoever talks. I used to think a people's ruins were the one thing it agreed about. It seems they are what it argues over most.",
      "The walls of Falaath stand as they always have. Only the stories change, and they grow with every teller. I set the four down here side by side, and leave the choosing to somebody who knows more than I do.",
      ask = "When nobody agrees why a place fell, which story ends up being the one remembered?" },

    { id = "galestriders", title = "When the Galestriders Ran",
      "Field hands in the Gustberry Lowlands tell of the day the galestriders ran. A herd grazing at the edge of the fields lifted their heads all at once, one still afternoon, and set off towards the Shen'dar Highlands at a pace nobody had seen.",
      "There was not a cloud. The farmers stood and watched them go. A Windshaper among them said the spirits had warned the beasts. A scholar of our order said they had felt some change in the air that we could not. They argued, and nobody went in.",
      "The storm came down an hour later, flat and hard, and took the roofs off two barns and most of a season's work. The galestriders came back next morning, quite calm, and went on grazing as though nothing whatever had happened.",
      "Since then, they say, when the galestriders lift their heads together, the Lowland farmers bring the tools in first and argue about the reason afterwards. Both orders count that as a point to themselves. The farmers count it as common sense.",
      ask = "Does it matter why a warning works, if heeding it keeps the roof on?" },

    { id = "shrieklings", title = "What the Shrieklings Shriek At",
      "Children at home are warned that the shrieklings of Shadowgale Forest shriek at liars, and that the forest is so loud at night because of all the lies people tell on the road there.",
      "Every child tests this, and every child learns that shrieklings shriek at everything: honest folk, liars, falling leaves and one another. The warning is passed on regardless. A forest that loud, it is said, keeps children truthful just in case.",
      ask = "Why do people go on passing down a warning that every one of them has found to be untrue?" },

    { id = "thendal", title = "The Empty Notebook",
      "The young who start out in Thendal Grove are each handed an empty notebook, as the custom is told at home, and told to fill it before they are allowed to argue with their elders.",
      "Most fill it within a season: flutterflies, cirrusflies, the shapes of clouds, and every rule they believe the elders have got wrong. Nobody ever reads the notebooks. That, the elders say, is the point of them.",
      "Some carry theirs a very long way. Out here, I am told, the old pages turn out more useful than many a book of the old world. A list of what one was certain of, in one's own hand, is a fine thing to check oneself against.",
      ask = "What would you find, reading what you were sure of when you first set out?" },

    { id = "light", title = "The Light Asks Nothing", at = 1453,
      "I asked a priest in the cathedral of Stormwind what the Light was, and whom it belonged to. He took the question seriously, which I had not expected. It belongs to nobody, he said. That was the first surprise.",
      "It is not a spirit, as he tells it, nor a god with a name and a temper. It is a power that answers faith and right conduct. A paladin calls on it, a priest heals with it, and neither owes it anything in return.",
      "I pressed him. Surely there was a price: offerings, a debt, a reckoning later on. He said no. One gives what one can because it is right, not because the Light keeps an account. I said that sounded like a debt with no ledger. He laughed.",
      "I have thought about it on many roads since. At home the whole argument is what we owe the wind spirits, and whether we may stand on our own. Here is a people that leans on something entirely, and calls itself free.",
      "A Windshaper would say the humans have simply not been sent the bill yet. A scholar of our order would say the Light must be a force like any other, waiting to be understood. The priest would say we were both missing it. I have not decided.",
      ask = "If a power asks nothing back, does leaning on it make a people weaker, or is that the wrong question?" },

    { id = "tram", title = "The Carriage with No Beast", at = 1455,
      "A gnome mechanic at the Ironforge end of the tram explained it to me, at a length which suggested nobody had asked him properly in years. The carriages run through a tunnel under the mountains, all the way to Stormwind.",
      "No beast draws them and no spirit moves them. There is an engine, a track and a great deal of careful work. I asked whom they thanked when it ran to time. He looked at me as if I had asked whom one thanks for a sum coming out right.",
      "I have turned that over since. A small people, the same who have since lost their own city, drove a road under a mountain range with dwarven picks, their own sums and no help from anything above them. It is exactly what our order says can be done.",
      "And yet he walks the tunnel himself, he told me, tapping every rail, because a thing that owes nothing to anyone is a thing nobody but you will look after. That half of the lesson I had never heard argued at home.",
      ask = "When nothing greater keeps a work standing, is the debt only moved onto the people who keep it?" },

    { id = "gryphons", title = "Raised to Each Other", at = 1425,
      "A dwarf in Ironforge told me of his cousins in the northern hills, the Wildhammer, who live in the open air and ride gryphons. Not hired ones, he said. A Wildhammer and his gryphon are raised to each other, and neither owns the other.",
      "I asked what the gryphon was owed for carrying him. Meat, the dwarf said, and loyalty, and to be mourned like kin if it fell. He thought it a strange question. I thought it the only question, and we looked at one another for a while.",
      "The gryphons for hire at the flight posts are another matter, he said, and a Wildhammer would not care for the arrangement. Nobody, so far as I can find, has asked the gryphons.",
      ask = "Is a bond with no debt in it closer to freedom, or to family?" },

    { id = "goblin", title = "Everything Has a Price", at = 1434,
      "A goblin in Booty Bay, learning that I came from a home the wind spirits had built, asked at once what they charged for it. Nothing, I said; it was a gift. He looked honestly sorry for me, and said there was no such thing.",
      "Then he offered to work out what we owed, with interest, for a small fee. I declined. But the sum has stayed with me, and I notice the Windshapers have been doing it for years without his help.",
      ask = "Is a gift that everyone argues about repaying still a gift?" },
})

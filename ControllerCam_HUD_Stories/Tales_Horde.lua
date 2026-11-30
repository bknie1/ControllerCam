local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Horde") then return end

-- Tales as they are told among the Horde's peoples. "We" may mean the Horde; the teller is of no particular
-- people. Plain narration, no accent (docs/narrative/WRITING.md).
S.Shelf("Horde", {
    { id = "durnholde", title = "The Slave Named Slave", at = 1424,
      "Everyone in the Horde knows where the Warchief comes from, and it is not a throne. As it is told, a human lord, the master of the prison camps, found him as a baby beside his dead parents and took him home to Durnholde Keep like a wolf cub.",
      "The lord named him Thrall, which in the human tongue means slave, and raised him to fight in a pit for wagers. He also had him taught to read and to think like a general, hoping one day for an orc army of his own. That was the mistake.",
      "Thrall grew strong, learned everything he was shown, and one night he was gone. Some tell it that a human girl of the keep opened the way for him. The tellers who say so do not make much of it, and do not leave it out either.",
      "He went looking for his own kind and found them behind fences. What he did about that is another tale. Durnholde is a ruin in the Hillsbrad hills now. Outlaws squat in it, I hear, and nobody has troubled to rebuild it.",
      ask = "What does a name do to someone, when the one who gave it meant it as a chain?" },

    { id = "boots", title = "Shake Out Your Boots", at = 1411,
      "The first thing anyone is taught in Durotar, old hands claim, before the names of the spirits or the way to the well, is to turn their boots over in the morning and knock them together. Scorpids like a warm dark place as much as anyone.",
      "Everybody knows somebody who forgot once. The stories vary in how far the foot swelled and what it was compared to. An old hand at Razor Hill said the land is not cruel, only crowded, and everything in it is looking for somewhere to sleep.",
      ask = "What is the first thing a newcomer ought to be told about a hard country?" },

    { id = "guldan", title = "The Cup",
      "The old ones do not tell this to be pitied. Before the Dark Portal, they say, on the world the orcs came from, the clans lived apart: they hunted, feuded, and heeded their shamans, who heeded the spirits.",
      "Then the spirits went quiet, and a new kind of power was on offer. A warlock named Gul'dan stood behind the chieftains and whispered. He had masters of his own, demons, though few knew it then.",
      "He brought the chieftains a cup. In it was the blood of a demon lord, and whoever drank would have strength past anything a warrior had known. Nearly all of them drank. The green of an orc's skin, some say, dates from those seasons.",
      "The strength was real. So was the thirst that came with it, a rage that had to be fed. The clans became one Horde, the Horde used up its own world, and when nothing was left to fight there Gul'dan found it a door to another.",
      "So the orcs came to Azeroth as someone else's weapon. Gul'dan died grasping after more power, as his kind do. The curse outlived him. Ask an orc about warlocks today and watch how carefully the answer is put together.",
      ask = "If strength were offered tonight with the price left unsaid, who around you would ask what it cost?" },

    { id = "lethargy", title = "The Quiet in the Camps",
      "After the Second War was lost, the humans did not kill the orcs they caught. They fenced them in. Those who were there say the camps stood all over the north, and for a long time nobody so much as tried the fences.",
      "That is the part old orcs find hard to explain to the young. It was not the guards. With the warlocks dead and the Portal shut, the borrowed rage drained out of those who had drunk it, and nothing filled the hole. They sat. They watched mud dry.",
      "Humans called it a sickness. Shamans call it what is left when a borrowed fire goes out. Either way a whole people waited behind walls a child could have climbed, until someone came from outside who had never been handed the cup.",
      ask = "What gets a people on their feet again once they have stopped expecting anything?" },

    { id = "two_eyes", title = "The Earth Mother's Eyes",
      "By a tauren fire you may hear that the sun and the moon are the two eyes of the Earth Mother. She set them turning in the sky, one after the other, so that some part of her would always be watching over what she had made.",
      "The way it was passed on to me, an orc at such a fire asked what she does on a night with no moon, when both eyes are shut. The tauren went on packing his pipe for a while. Then he said: “She listens.”",
      ask = "What would you want watched over while you slept, if someone offered to keep one eye open?" },

    { id = "doomhammer", title = "Hammerfall", at = 1417,
      "Orgrim Doomhammer led the Horde in the Second War and lost it, and afterwards, the story goes, he lived hidden, a warchief with no army. He is the one young Thrall went looking for, and found, and fought, and impressed.",
      "With Hellscream of the Warsong they went from camp to camp, breaking walls and waking the people inside. It worked, one camp after another. At one of them, in the Arathi hills, Doomhammer was struck down and did not get up.",
      "He gave Thrall his black armour and his hammer before he died, and with them the Horde. The place is an outpost of ours now. Its name is Hammerfall, and nobody posted there has to have it explained.",
      ask = "What would you hand on if you knew it was the last thing you would do, and to whom?" },

    { id = "peon", title = "The Peon Who Slept",
      "Every orc camp has peons: the ones who haul, dig, chop and build while the warriors are away being sung about. And every camp, it seems, tells of the peon who could sleep anywhere. Standing. Carrying a log. Halfway up a ladder.",
      "The overseer in the tale tries shouting, then the flat of an axe, then gives up and has the watchtower built round him. Laugh if you like. A mason from Orgrimmar pointed out to me that in these stories the tower always gets finished.",
      ask = "Who built the walls you slept behind last night, and would you know them if you met them?" },

    { id = "grom", title = "Hellscream's Debt", at = 1440,
      "Orcs say the name Grom Hellscream with two faces at once. He was chieftain of the Warsong and the fiercest of them all, and by every telling he was the first of the chieftains to drink from Gul'dan's cup.",
      "Long after, in the forests of Ashenvale, with the Horde free and new to Kalimdor, he drank again. The same demon lord, Mannoroth, had fouled a well and waited. The Warsong took the old strength, and Hellscream belonged to the demon once more.",
      "Thrall would not give him up. He caught him and had the curse driven out of him, and then the two went alone into a canyon where Mannoroth stood. Thrall was struck down. Hellscream ran in under the demon's blade with his axe.",
      "The demon died, and its dying fire took Hellscream with it. With Mannoroth dead the blood-curse lifted from every orc living. So the first to take the chain was the one who broke it. The canyon is still there, and orcs go to see it.",
      ask = "Does the last thing a person does settle the account for the first?" },

    { id = "one_boar", title = "Three Ways to Cook a Boar",
      "This is told about the first season in Durotar, and may have happened at a hundred fires or at none. An orc, a troll and a tauren, strangers yet, had one boar between them and one fire.",
      "The orc wanted it on a spit, quick, and black on the outside. The troll wanted it wrapped in leaves and buried in the coals till morning, with a word said over it. The tauren wanted to thank the boar first, at length, while it got cold.",
      "The ending depends on the teller. In the orc's version they ate it burnt. In the troll's it was perfect and nobody got any till dawn. In the tauren's they talked so long that something stole it in the dark, and the three hunted the next together.",
      ask = "Which of the three would you have sided with, on an empty stomach?" },

    { id = "crossing", title = "West, on a Stranger's Word",
      "Here is something odd about how the Horde came to Kalimdor, as I heard it: nobody planned it. Thrall had the clans free and nowhere to put them. Every valley in the east had a human kingdom's name on it.",
      "Then a stranger came to him, a man in a hooded cloak who came and went like a raven. He said a fire was coming that would burn orc and human alike, and that the Horde's only future lay across the sea, in a land none of them had seen.",
      "Thrall believed him. Why, the tellers still argue. The Horde took human ships out of the harbours, loaded everyone aboard, and sailed west off the edge of every map it owned.",
      "Storms scattered the fleet. Some ships fetched up on islands they had not been steering for, which is where the Darkspear trolls come into it. But the stranger had told the truth about the fire. The plague broke out in the north soon after.",
      ask = "How much would a stranger have to know before you followed his advice across a sea?" },

    { id = "darkspear", title = "Sen'jin's People", at = 1411,
      "The trolls tell this themselves, and better. The Darkspear were a small tribe, pushed out of the Stranglethorn jungles by bigger ones long ago, living on a few islands far out to sea when Thrall's ships came apart on their reefs.",
      "Their leader was an old witch doctor, Sen'jin, who took the orcs in. The islands had other tenants: murlocs, and a sea witch they served, who wanted the tribe gone. In the fighting Sen'jin fell, and the Darkspear had nowhere left to stand.",
      "Thrall got the tribe onto his ships. They have been Horde ever since, under Sen'jin's son Vol'jin, and the village on the Durotar coast carries the old troll's name. A Darkspear will tell you he saw all of it coming in a vision, orcs included.",
      ask = "If you had seen your rescuers coming in a dream, would you trust them sooner or later for it?" },

    { id = "names", title = "What the Names Mean", at = 1411,
      "The red land the orcs settled is called Durotar, and any orc child can tell you it is a father's name. Durotan was chieftain of the Frostwolves and Thrall's father, murdered when Thrall was too small to remember him.",
      "The city is Orgrimmar, for Orgrim Doomhammer, who was Durotan's friend and gave Thrall the Horde. So a child born there grows up inside two names of the dead, and says them every day without a thought, asking the way to market.",
      ask = "Whose name would you give to a place, knowing people would say it daily without thinking?" },

    { id = "first_fish", title = "The First Fish",
      "The Darkspear have a story about a fisherman who made an arrangement with a loa of the sea. Each day the first fish he caught would go back in the water for the loa. Each day after that, his nets would be full.",
      "It went well for many seasons. Then one morning the first fish up was the biggest he had seen in his life, the kind you tell about. He looked at it a long time. He decided the loa would not mind the second fish, just the once.",
      "The trolls end it in different ways and none of them is short. The one I was told has no storm in it and no drowning. His nets were simply full, every day, as promised, of that same fish, until he could not give them away.",
      ask = "What would you have done with the big one, with nobody watching but the sea?" },

    { id = "cairne", title = "The Long Walk to Mulgore", at = 1412,
      "Before the orcs came, the tauren say, they had no city. They moved with the seasons across the middle of Kalimdor, and the centaur moved after them: horse-bodied, many, and without mercy. The tauren were losing that war a camp at a time.",
      "Cairne Bloodhoof, their chief, met Thrall on the plains of the Barrens, each a stranger to the other's kind. The orcs needed a guide in a land they did not know. The tauren needed spears. It was settled quickly, as these things go.",
      "Orc warriors walked with the tauren caravans all the way to the green country of Mulgore and held the centaur off the whole road. There the tauren stopped moving at last and built Thunder Bluff. They have not forgotten who walked with them.",
      ask = "What makes two peoples who have only just met decide to guard each other's backs?" },

    { id = "makgora", title = "The Circle",
      "Orcs have a way of ending an argument that the rest of the Horde has learned to step back from. One challenges, the other accepts, and a circle is cleared. Mak'gora, I have heard it called: fought in the open, before witnesses, and final.",
      "A grunt gave me the point of it: two people bleed so that two clans need not. He was less sure about the times the wrong one won. The circle settles who is stronger, he said, and everyone agrees beforehand to treat that as who is right.",
      ask = "Is a quarrel truly over because everyone has agreed to say it is?" },

    { id = "hyjal", title = "The Mountain, with Old Enemies",
      "The battle of Mount Hyjal gets told in every Horde camp, and the part listeners still stop at is who stood next to whom. Orcs. Humans from across the sea, led by a sorceress. And night elves, who had been killing orcs in Ashenvale not long before.",
      "A lord of the Burning Legion was climbing the mountain to reach the World Tree at the top and drink its power. Nobody could stop him. The plan was only to slow him, camp by camp, while the night elves made something ready at the summit.",
      "So the humans held the lowest camp until it fell, and the Horde the next until it fell, and the elves the last. Each bought a little time and fell back uphill. Some tellers have the old enemies carrying each other's wounded on the way.",
      "When the demon lord laid hands on the Tree, the spirits of the forest came down on him in a cloud, and that was his end and nearly the Tree's. The three armies went home separately. They have not stood together like that since.",
      ask = "What would it take to put those three armies on one hillside again?" },

    { id = "wolves", title = "How a Wolf Chooses",
      "Ask an orc rider who picked the wolf and you get a snort. The way they explain it, pups are raised among the young of the clan, and sooner or later a pup settles on one of them, and that is that. Nobody has ever talked a wolf out of it.",
      "The riders I have heard on this are not sentimental. A wolf eats a great deal, steals blankets and knows when you are afraid. But they say a thrown rider gets one look from the wolf, and most would take the fall twice sooner than the look once.",
      ask = "What do you think a wolf is looking for when it chooses?" },

    { id = "proudmoore", title = "The Admiral's Ships", at = 1411,
      "Not long after Hyjal, with Durotar barely built, a fleet came in from the east under a human admiral named Proudmoore. The way the Horde tells it, he had fought the old Horde and lost a son to it. To him an orc was an orc.",
      "His marines landed on the Durotar coast and struck the troll islands. It made no difference to him that these orcs had fought beside humans against the demons, or that his own daughter ruled the human town down the coast and wanted peace.",
      "The Horde gathered what friends it had and went to the Admiral's stronghold at Theramore. His daughter stood aside. She asked only that her people be spared where they could be. The Admiral fought to the end and fell there.",
      "Thrall took the Horde home at once and left the town to her. That is all of it, and still there are humans who call it murder and orcs who call it mercy. The Admiral's leftover marines hold a keep on our coast even now.",
      ask = "When a father and a daughter want opposite things for their people, which of them is keeping faith?" },

    { id = "rexxar", title = "The One with the Bear",
      "There is a wanderer the old grunts speak of, half orc and half ogre by the look of him, who came out of the wilds when Durotar was new with a great bear at his side. Rexxar, they call him. He found Thrall's people and stayed to help.",
      "Some tellers give him a part in the trouble with the Admiral's fleet. Then, with it won and honour to hand out, he went back to the wilds. Travellers in the far west speak of passing a big figure and a bear on the road, and being nodded at.",
      ask = "Why would someone do that much for a people and then not stay to live among them?" },

    { id = "bread", title = "What the Deathguard Missed",
      "The story is told in Orgrimmar of a Forsaken guard in a Tirisfal tavern, asked by a young orc, who meant no harm, what it is like. Being dead. The room went still. The guard seemed to find that funny.",
      "He said the cold is nothing, you stop noticing. Sleep, you do not miss. The smell is other people's problem. What he missed, he said, was bread. Not eating it. Wanting it. Coming in from a field and wanting bread.",
      "Then he asked the orc what being alive was like, and the orc could not think of an answer either. The guard bought him a drink and told him to taste it for both of them. In Brill, I gather, they tell it shorter.",
      ask = "What ordinary want would you notice most if it were gone?" },

    { id = "forsaken", title = "Who Spoke for the Dead",
      "The Forsaken were not always a people, as they tell it themselves. They were Lordaeron's dead, raised by the Scourge, until the will that held them slipped and some woke as themselves. One was Sylvanas, an elven general before the Scourge killed her.",
      "She gathered the woken dead, took the ruined capital for them, and named them Forsaken. The living kingdoms would not treat with them. So their envoys came to the Horde, and by most accounts Orgrimmar was not eager either.",
      "It was the tauren who spoke up. Their elders said a people fighting a curse others had laid on them was something the Horde ought to recognise. Thrall listened. Whether the tauren saw truly, or only kindly, is argued at more fires than this one.",
      ask = "How do you weigh an ally whose reasons you may never fully know?" },

    { id = "kodo", title = "Where the Kodo Go", at = 1443,
      "A kodo knows when its time is near, or so the tauren will tell you. An old beast leaves the herd without fuss and walks, for days if need be, to a valley in Desolace that is white with the bones of those that went before.",
      "Nobody leads them there and nobody has seen one turn back. Kodo drivers on the Barrens road speak of it flatly, as a thing their own animals will do one day. One said he hopes his beast will let him walk part of the way.",
      ask = "How would an animal come to know of a place it has never been?" },

    { id = "warsong", title = "Axes in Ashenvale", at = 1440,
      "When the Horde first landed it needed timber, and the Warsong clan was sent north into the great forest to cut it. Nobody had told them the forest had owners. So the loggers' version goes, at any rate.",
      "The night elves struck from the trees, and with them came their forest lord, Cenarius, half stag and old as the woods. The Warsong could not stand against him as they were. So they drank from the fouled well, and with that strength they killed him.",
      "The orcs paid for that well, as the tale of Hellscream tells. But the elves count Cenarius, not the price. The Warsong cut in Ashenvale to this day, the elves still shoot, and each side will tell you plainly who began it.",
      ask = "When both sides can name the day the other started it, where would a peace begin?" },

    { id = "rain", title = "Asking for Rain",
      "A young shaman in a dry season, so the story goes, went up a hill and ordered the spirits of the air to bring rain. He had the words right. He had the gestures right. He stood there until dark and went home dry.",
      "His teacher sent him back up next day to ask instead. It rained, the story says, though not much, and not on his own field. When he complained of that, the teacher said rain was rain, and went in out of the wet.",
      ask = "If the wind could refuse you, how would you put the request?" },

    { id = "frostwolves", title = "The Clan That Was Sent Away", at = 1416,
      "Thrall's own clan is the Frostwolves, though he was grown before he met them. In the days of the cup, it is told, their chieftain Durotan spoke against Gul'dan, and for that the whole clan was cast out.",
      "They went up into the Alterac Mountains and lived as they always had, beside their white wolves, apart from the wars and untouched by the curse. Their old shaman, Drek'Thar, kept the ways of the spirits when the rest of the orcs had dropped them.",
      "It was Drek'Thar who taught Thrall to speak with the elements, and through Thrall the shamans came back to the Horde. The clan is in its valley still. Lately dwarves have come digging there, and the Frostwolves have not been patient about it.",
      ask = "What might a people keep safe only by being sent away?" },

    { id = "crossroads", title = "Everybody Comes to the Crossroads", at = 1413,
      "A kodo driver told me you can learn the whole Barrens from the gate of the Crossroads. Sooner or later it all comes past: hides, water, somebody's cousin who has lost a caravan, and news from four directions that does not agree.",
      "Her advice for the roads out of it was short. Give quillboar thorn-walls a wide berth. Do not stop for a raptor that seems to be alone. And if the lookouts on the wall all turn the same way at once, finish your drink quickly.",
      ask = "What can you tell about a land from the place where all its roads meet?" },

    { id = "dragonmaw", title = "The Chained Queen", at = 1437,
      "In the Second War the Horde had dragons, and old soldiers will not always say how. The telling I got: one clan, the Dragonmaw, had hold of a thing of power that could bend a dragon's will, and they used it on the queen of the red flight herself.",
      "They kept her chained in a mountain fortress above the Wetlands and made her young carry orc riders to war. Human ships burned, whole fleets of them, it is said. For a while nothing in the sky could answer but the dwarves on their gryphons.",
      "After the war was lost she got free, and the tellers do not linger over what she did to her keepers. There are Dragonmaw in those hills yet. The red dragons have long memories, and the Horde does not raise the subject with them.",
      ask = "What is owed to someone your side once kept in chains, when those who did it are gone?" },

    { id = "rend", title = "The Other Warchief", at = 1428,
      "Not every orc follows Thrall. In the upper halls of Blackrock Mountain, as the scouts report it, sits Rend Blackhand, son of the old Horde's first Warchief, and he uses the title as if it had never left his family.",
      "His orcs call themselves the true Horde and ours a soft imitation. Grunts sent to the Burning Steppes say the strange part is the faces: the same tusks and the same war cries, on the other side of the shield wall.",
      ask = "What makes one banner the true one, when both sides were born under the same name?" },

    { id = "zeppelins", title = "Goblin Airships",
      "Goblins crew the Horde's airships, as any dockhand will tell you. Their towers stand outside Orgrimmar, above the fields of Tirisfal and over a camp in Stranglethorn, and run them to a timetable only goblins can read.",
      "The ship is a wooden hull slung under a bag of gas, with an engine that shakes your teeth. The crew spend the crossing hitting things with spanners. A zeppelin master told me this is normal, and that the time to worry is when the hitting stops.",
      "It is still the fastest way over the sea by a long way. You step on in red dust and step off in grey fog. Old soldiers who crossed that water in stolen ships, in storms, watch it go by underneath and say very little.",
      ask = "Would you rather cross the sea slowly on something you understand, or quickly on something you do not?" },

    { id = "first_blade", title = "The First Blade",
      "In the forges of Orgrimmar an apprentice's first blade is never sold, or so one of the smiths there had it. It goes back into the fire in front of the whole forge, and the apprentice works the bellows while it melts.",
      "The reason given is that a first blade is always bad and a life would hang on it. The smith thought there was another underneath. You learn something watching your work go, she said, that you do not learn watching it sell. She did not say what.",
      ask = "What might someone learn from watching their own work melt?" },
})

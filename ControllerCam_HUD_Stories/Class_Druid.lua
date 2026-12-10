-- Class_Druid.lua
-- What a druid says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- The general lines fit any druid, a Windshaper's too: no Elune, no Earth Mother, no Dream outside the race blocks.
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("DRUID") then return end

S.ClassVoice("DRUID", {
    said = {
        trainer = {
            "Slowly. The old ways don't like to be rushed.",
            "Another root to put down. Show me where.",
            "Teach me, and I'll practise on the nearest bush.",
            "Teach me the thorns as well as the healing.",
            "Earth under my nails again. A good sign.",
            "I've been listening all season. Now show me what I heard.",
        },
        learned = {
            "There. The green answered. Faintly, but it answered.",
            "Something growing in the palms. That'll be the new one.",
            "Learned it. The forest will want it used kindly.",
            "Mm. That one smells of rain and moss.",
            "It fits, like boots that were worn in already.",
        },
        boss = {
            "It's down. Let the land take it back quietly.",
            "Done. Mind the roots on the way out.",
            "Over. Something will grow from that, in time.",
            "Down at last. Even the birds had stopped singing.",
        },
        hard = {
            "Still breathing. Let me find my own feet again.",
            "That took too long. Everything aches, roots and branches.",
            "Close. Very close. Give me a moment with the grass.",
            "Breathe in. Breathe out. The world's still green.",
            "Nearly lost that one. Let's not tell the elders.",
        },
        form = {
            "Easy. Easy. New body, same heart.",
            "Oh. So this is how the world smells.",
            "There. I can feel the whole shape at once.",
            "Steady. Let the shape settle before I trust it.",
            "Look at that. I'm still in here.",
        },
    },
    thought = {
        trainer = {
            "The teachers of the old ways speak softly, as if the plants in the corner might be listening. They might.",
            "Druids learn from beasts as much as from each other. Today it was a teacher. Tomorrow it may be a bear.",
            "Every lesson in this craft comes with a warning about taking more than the land can spare.",
            "Any druid of any banner may walk into Moonglade. Is there anywhere else in the world that can say so?",
            "This craft is taught with the hands. Press here, wait, feel the sap move. The words come afterwards, if at all.",
            "Fresh leaves on the teacher's table, gathered this morning. Everything in this craft starts with a walk outside.",
            "Each new thing taught comes with a story about the beast or root it came from. Perhaps the stories are the real lesson.",
            "Dried herbs hang from the rafters, labelled in a hand nobody else can read. Will the next teacher manage it?",
        },
        learned = {
            "The new working feels like the first warm day after a long winter, the land stretching under the hand.",
            "Healing and thorns from the same root. The craft never pretends they grow far apart.",
            "Every bit of it is borrowed from the wild, and the wild will want it used well.",
            "Something learned about a beast today without ever meeting the beast. That feels a little like cheating.",
            "The land answers a little quicker. Does it know who is asking now?",
            "First the land, then the beasts, then the balance. The road teaches whatever the teachers left out.",
            "Sap, rain and starlight. Something of all three runs through this one.",
            "A new working, and already the hands itch to try it on the nearest wilting thing.",
        },
        level = {
            "Shifting from one shape to the next used to take a breath and a prayer. Now only the breath.",
            "The beasts on the road have started to look twice before running. What do they see?",
            "Roots answer faster, wounds close cleaner. The craft is starting to feel less like borrowing.",
            "There is more of the wild under the skin than there was. Some days that is the part that keeps going.",
            "Stronger. The forest does not care in the least, and somehow that is a comfort.",
        },
        rest = {
            "Fallen wood for the fire and nothing living. A druid's camp is easy to spot by its tidy edges.",
            "Night sounds once the fire is lit. An owl, a fox, something small in the grass. The craft makes them easier to tell apart.",
            "A day in other shapes leaves the bones unsure which one they belong to. Sitting helps.",
            "The grass under the bedroll will spring back by morning. The ashes go in a hole, and the hole gets covered.",
            "Healing herbs steeping in the pot. They taste dreadful, and they work.",
        },
        ride = {
            "Riding a beast, when one could be a beast. The mount seems to prefer this arrangement.",
            "Hedges, ditches, verges. Every road has its own small wild along the edges, and most riders never look.",
            "The mount's ears turn towards every bird. Is that what it is like to listen properly all the time?",
            "A druid on a road still counts the trees. Old habit, or the craft?",
            "Fields on one side, woods on the other. The fields were woods once, and the woods remember.",
            "Travel form would be quicker over open ground. Riding is slower, and it lets the mount feel useful.",
            "Rabbits sit up and crows lean down to look. Animals know a druid before a word is said. The mount, oddly, does not care.",
            "Sitting on an animal is strange for someone who has been one. An apology now and then seems only fair.",
            "The Dream is said to hold a road like this one, greener and quieter. It would be good to ride both side by side one day.",
            "Grass crushed flat along the verge, and a little further on, springing back. Everything beside a road heals, given a week without wheels.",
        },
        hard = {
            "Too close. The body wanted to run and the craft wanted to stay. The craft won, this time.",
            "Every scratch will close by morning with a little help. The tiredness will take longer.",
            "A long fight leaves the wild very near the surface. Sit down before the body decides on a shape for itself.",
            "That went on so long the grass underfoot was trodden flat in a ring. It will stand up again by evening.",
            "Close enough to hear the heartbeat in the ears. Count it down. Slower. Slower.",
            "The healing came late and thin. Next time, sooner.",
            "Whatever that was, it had no place in any balance. It was alive once, though. Somebody should say so.",
            "Breathe in green and breathe out the fight. The teachers made it sound easy.",
        },
        form = {
            "The world rearranges itself. New smells, new sounds, and the ground at a new distance.",
            "The shape fits better than it has any right to. Was it waiting?",
            "Everything the teachers said was true, and none of it was enough. There is no telling anyone what this is like.",
            "For a moment there were two minds in here, the beast's and the other one. Now they seem to be sharing.",
            "This shape belongs to the wild, lent for as long as it is needed. It deserves to be worn carefully.",
            "Every sense is louder in this shape. Plain hearing will seem like a muffled room afterwards.",
            "The old shape is still in here somewhere, folded small. Is it safe to forget it, even for an hour?",
            "Paws, or fins, or whatever this is today. The first few steps are always the clumsiest, and thankfully nobody is watching.",
        },
    },
    races = {
        NightElf = {
            said = {
                trainer = { "Ishnu-alah, teacher. The forest sent me back to listen." },
                learned = { "Taught over ages, learned in an afternoon. How very mortal of me." },
                form = { "Elune, look. The old shapes still answer us." },
                hard = { "Patience won that. Patience, and a great deal of luck." },
            },
            thought = {
                trainer = { "Our druids walked the Emerald Dream for ages while the sentinels kept watch. Now they teach in a hurry the elders dislike." },
                learned = { "Cenarius taught the first of our druids, and every lesson since has passed from hand to hand. How much was dropped along the way?" },
                form = { "The shapes were learned from the wild long ago, when the short-lived had no word for druid. Wearing one still feels like being let into a secret." },
                level = { "We had the long years once and gave them up at Hyjal. Strength coming this quickly may be the one thing mortality gives back." },
                rest = { "Some druids mutter that Teldrassil was grown without the dragons' blessing. Under open sky, far from it, the muttering is easier to hear." },
                hard = { "Mortal now, all of us. A fight like that one brings the word very near." },
            },
        },
        Tauren = {
            said = {
                trainer = { "I have come to listen, teacher. My hooves are patient." },
                learned = { "A new gift from the Earth Mother. I will not waste it." },
                form = { "Earth Mother, thank you for the loan of this shape." },
                hard = { "Ho. That was long. Let the earth hold me up a while." },
            },
            thought = {
                trainer = { "The first tauren druids learned beside the night elves, the teachers on Elder Rise say. Our people gave the lessons the Earth Mother's name." },
                learned = { "The elders say every root and beast is the Earth Mother speaking in a different voice. Each new working is one more voice understood." },
                form = { "Our hunters thank the beast they take. A druid thanks the beast whose shape is borrowed. The same prayer, said from the other side." },
                rest = { "A pipe of peacebloom, and healing herbs drying by the fire. The two smell more alike than anyone would guess." },
                hard = { "The centaur hounded our people across the plains for generations, and the elders still sang at night. That seems the harder kind of strength." },
            },
        },
        Windshaper = {
            said = {
                trainer = { "Teach me, and tell me who it's borrowed from." },
                learned = { "One more thing I can do. One more debt to keep." },
                form = { "Thank you for the shape. I'll give it back as I found it." },
                hard = { "Still here. Somebody lent me that last breath. Thank you." },
            },
            thought = {
                trainer = { "The teachers at home taught with one ear on the wind. The druids here keep one ear to the ground. Is it the same listening, turned another way?" },
                learned = { "Every working the teachers at home passed on came with the name of whatever it was borrowed from. Out here nobody says the names. Who gets repaid?" },
                form = { "At home a shape is counted a loan from the beast that wears it. Does a beast of this land know it has lent anything to a stranger from the Skywall?" },
                level = { "The craft came from home, and it still answers here, under a sky the wind spirits never built. Who is it answering to now?" },
                rest = { "Tauren druids keep the Earth Mother close the way we keep the wind. Neither was surprised by the other. Strange, being understood this far from home." },
                hard = { "In the worst of it the wind came in at my back without being asked. No time to ask. That one will take some repaying." },
            },
        },
    },
})

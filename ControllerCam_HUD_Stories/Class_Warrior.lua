-- Class_Warrior.lua
-- What a warrior says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("WARRIOR") then return end

S.ClassVoice("WARRIOR", {
    said = {
        trainer = {
            "Back again. The shoulders healed, so show me what's next.",
            "Something new today? Good. I've worn the last one smooth.",
            "I keep dropping my guard on the left. Go on, say it.",
            "Go easy on the shield arm today. It's still purple.",
            "Right. Feet first, then the blade. I remember.",
            "Bring out the heavy one. I'm ready to look foolish again.",
        },
        learned = {
            "That's a new one. My arm will hate it by morning.",
            "Got it. Twice more and it'll stop feeling odd.",
            "Ha. So that's how it's done. Simpler than it looked.",
            "Now to remember it with something swinging at me.",
            "Right, that goes in the hands now. The head can rest.",
        },
        boss = {
            "Down. Somebody find me a shield without a dent in it.",
            "That's done. My arms feel like wet rope.",
            "Big, and it still fell. Now I can breathe.",
            "It went down swinging. Fair enough. So did I, nearly.",
        },
        form = {
            "There. That's the stance they drilled into me. It holds.",
            "Feet wide, shield up. It finally feels like mine.",
            "So this is the fierce stance. Warm in the chest, that.",
            "Back on my heels, shield first. I could stand like this all day.",
            "That's the footing. Let's see what the road makes of it.",
        },
        hard = {
            "Still standing. Give me a moment before anyone asks how.",
            "That went on far too long. My arms won't stop shaking.",
            "Too close. Far too close. I'm sitting down.",
            "Breathe. Just breathe. It's over.",
            "I felt that one in my teeth. Where's the water?",
        },
    },

    thought = {
        trainer = {
            "The yard smells of oiled leather and old sweat. Does every training ground in the world smell like this?",
            "The teacher shows a move once at speed and once slowly. The slow one is the one that hurts to copy.",
            "Wooden swords on a rack by the wall, all chipped in the same place. How many beginners did that take?",
            "Somebody across the yard is holding a shield upside down for the first time. Was everyone like that?",
            "The old teacher has more scars than words. Every correction comes with a finger pointed at one of them.",
            "Practice dummies burst at the seams and sewn up again with twine. Somebody does that sewing every night.",
            "The teacher watches my feet the whole time and never once looks at the sword.",
            "Coin for a lesson. Is it the lesson being paid for, or the years the teacher spent getting it wrong first?",
        },
        learned = {
            "The new move sits awkwardly in the arm, like a borrowed boot. It will wear in.",
            "Twenty swings at the post before it stopped feeling clumsy. Will it come that easily with something swinging back?",
            "A new way to turn a blow aside. The bruise on the forearm shows how long it took to learn.",
            "The trick is in the hips, apparently. Nobody mentioned hips at the start.",
            "There is a right way to bellow, from low in the chest. Who first sat down and worked that out?",
            "The hands remember a thing long before the head can explain it. That is how it went last time too.",
            "One more thing to practise at every camp. The list grows faster than the evenings.",
            "Shield, blade, feet and breath. Something new for each of them, and all four have to happen together.",
        },
        level = {
            "The pack straps no longer dig in. Has the pack got lighter, or the shoulders broader?",
            "Armour that felt like a cage a while ago now feels like clothes.",
            "Blows that would have knocked me flat a month back only push now. When did the legs learn that?",
            "The grip on the sword has changed without my noticing. Tighter at the bottom, looser at the top.",
            "Getting up after a fall takes half the time it used to. The knees still complain about it.",
        },
        rest = {
            "Whetstone, then oil, then a rag. Supper waits until the edge is done.",
            "Every buckle loosened at once. The relief is almost worth the day.",
            "The bandages want washing, and the stream is cold. Tomorrow, then.",
            "Somebody has to sit up with a sword across the knees. It may as well be me, for the first half of the night.",
            "The dents in the shield tell the whole day in order, for anyone who cares to count them.",
        },
        ride = {
            "Riding in mail is like sitting inside a bell. Every bump rings.",
            "The shield knocks against the mount's flank with each stride. Neither of us likes it.",
            "A long ride leaves time to go over the last fight blow by blow. Was that parry early, or lucky?",
            "The sword hilt digs into the hip at a trot. There must be a better way to wear it, and somebody must know it.",
            "Saddle-sore and armour-sore at once. At least they hurt in different places.",
            "Riding in mail is like carrying a sleeping child for hours. Light at first, then very heavy.",
            "The shield bangs the mount's flank at the trot. We have come to an understanding, the mount and I, and it is mostly the mount's.",
            "Every hilltop looks like a place for an ambush. A trained eye is hard to switch off, even on a quiet road.",
            { "Old wounds know the weather before it comes. The left knee says rain by dusk.", lands = "Rainy", sky = "dry" },
            "A sword arm has nothing to do on a long ride. The hand keeps drifting to the hilt anyway, every time the road narrows.",
        },
        form = {
            "The stance settles like a coat that finally fits. When did it stop feeling borrowed?",
            "Defending feels slower and safer. Attacking feels quicker and louder. Which suits this road?",
            "The first time the weight dropped right, the teacher only nodded. Nothing more, and it was enough.",
            "Shoulders down, chin tucked, eyes on the trees. A new way to stand, and the body already likes it.",
            "Changing footing out here with nobody watching feels a little like practising in front of a mirror.",
            "Weight on the back foot. If anything comes out of those bushes, it meets the shield first.",
            "The fierce stance warms the blood even with nothing to fight. How long can a person stay like that?",
            "Each teacher has their own way to stand. Which of them was right about the toes?",
        },
        hard = {
            "The shield arm will not stop trembling. It held when it had to, and now it wants paying.",
            "Every breath scrapes. A little longer and that would have ended differently.",
            "Counting cuts. Most are shallow. One is not, and it wants a bandage now.",
            "How long did that last? Long enough for the shadows to move.",
            "Back there the ground came up to meet me. Getting up again was most of the fight.",
            "The sword hand has cramped round the hilt. The fingers have to be opened one at a time.",
            "A taste of copper in the mouth. A bitten tongue, most likely. Water first, then the rest.",
            "Sitting on a rock with the helmet off. Cool air on a wet head has never felt this good.",
        },
    },

    races = {
        Human = {
            said = {
                trainer = { "Light give me patience. Right, show me again, slow." },
                learned = { "Well, that's one the town watch never bothered with." },
                boss = { "By the Light, my arms. Somebody fetch a cart and a cup." },
                form = { "Feet set, shield up. Like the guards on the Stormwind gate." },
                hard = { "Light's mercy. I thought that was the end of me." },
            },
            thought = {
                trainer = { "Stormwind lost its army once, and the city with it. Everything taught in this yard was learned again by people who remembered that." },
                learned = { "The Westfall farmers took up pitchforks against the bandits and lost. Something like this might have helped them." },
                rest = { "Village militias drill on the green after the harvest. Is anyone drilling there now, with so many gone to the road?" },
                form = { "The guard on the Goldshire road stands just like this all day. Do the legs ever stop aching?" },
                ride = { "Stormwind's knights ride in full plate with lances. How do they ever get back on after a fall?" },
            },
        },
        Dwarf = {
            said = {
                trainer = { "Right, show us the swing again. I've the shoulders for it now." },
                learned = { "Och, that's a fine trick. Hits like a dropped anvil." },
                boss = { "Down it goes! My axe wants a whetstone and I want a sit." },
                form = { "Shield up, beard tucked. Come on, then." },
                hard = { "Och, that was a near thing. Give us a minute, eh." },
            },
            thought = {
                trainer = { "The Military Ward rings all day with hammers on shields. Somewhere under the noise the teachers are still shouting." },
                learned = { "Ironforge never fell in the Second War. Somebody stood at those gates and held, and likely knew this very block." },
                rest = { "A dwarf's axe gets oiled before the dwarf gets fed. The teachers were firm about it." },
                form = { "Dwarves are built low and wide, and a stance like this suits it. Taller folk have to learn what we start with." },
                level = { "The mountaineers' armour in Dun Morogh looked impossible to carry. It looks a good deal lighter now." },
            },
        },
        Gnome = {
            said = {
                trainer = { "Ready for the next lesson! I've adjusted every strap I own." },
                learned = { "Oh, that's clever. Leverage! It's all leverage." },
                boss = { "It fell over! I was underneath it, briefly. Still all here." },
                form = { "Stance engaged. Low centre of gravity, very hard to tip." },
                hard = { "All limbs present. I checked twice. Let's not do that again." },
            },
            thought = {
                trainer = { "The lessons in Ironforge are made for dwarves. A gnome has to work out the angles alone, mostly from below." },
                learned = { "Gnomeregan was lost with its machines still in it. A plain sword never jams, and lately that counts for a great deal." },
                form = { "A shield nearly as tall as its bearer. There is nothing to do but crouch behind it and wait." },
                level = { "Armour made for dwarves fits a gnome like a tent. Lately the tent feels lighter." },
                rest = { "A sword wants oil, a whetstone and patience, much like a gearbox, without the pleasing click at the end." },
            },
        },
        NightElf = {
            said = {
                trainer = { "Teach me, then. I have time, though less than I once did." },
                learned = { "A sound technique. The Sentinels would find no fault in it." },
                boss = { "It was strong. Elune grant it rest, and grant me a moment's." },
                form = { "Rooted, like an old tree. Let the storm come to me." },
            },
            thought = {
                trainer = { "The teachers on the Warrior's Terrace move with an ease that took centuries. Will a mortal life be long enough to catch up?" },
                learned = { "The Sentinels have kept our borders for ages with blade and glaive. Each new skill is one more thing they would have known." },
                form = { "Moonlight on the blade, weight on the back foot. Is it vain to think this looks well?" },
                rest = { "Sleep came easily when our people had all the time in the world. Now the body asks for it, and gets it." },
                ride = { "A nightsaber moves without a sound until its rider wears mail. Then the whole forest knows." },
                hard = { "Once there would have been centuries to recover from a fight like that. Now there is tonight, and some sleep." },
            },
        },
        Orc = {
            said = {
                trainer = { "Teach me. Do not go gentle. An orc learns from the bruise." },
                learned = { "Hm. Good. That one will make a grunt think twice." },
                boss = { "Victory. Now somebody look at this arm. It will not lift." },
                form = { "Stance taken. Whatever is in those trees, let it come honestly." },
            },
            thought = {
                trainer = { "The Valley of Honor is full of orcs who grew up in the camps and learned to fight late. Nobody here mocks a late start." },
                learned = { "Grom Hellscream died in Ashenvale freeing us of the blood curse. Whatever fury a warrior has now, it ought to be their own." },
                form = { "The old Horde fought in a frenzy the demons gave them. Picking a stance calmly, before any fight, feels like taking something back." },
                hard = { "The blood still pounds, and every bit of it is my own. The old Horde could not have said that after a fight." },
                rest = { "Thrall fought as a gladiator before he was Warchief. Did he sit like this after a bout, counting what hurt?" },
                level = { "Orc children play at war with sticks. The stick has grown into steel, and the old games turn out to have taught something." },
            },
        },
        Troll = {
            said = {
                trainer = { "Teach me somethin' mean, mon. Da jungle don't fight fair." },
                learned = { "Ooh, dat one got bite. I be keepin' it." },
                boss = { "Dat be one big beast laid low. Somebody find me arm, I lost it in dere." },
                form = { "Berserker blood, mon. Trolls had dat long before any teacher named it." },
                hard = { "Whoo. Da spirits nearly had me dat time, mon. Not today." },
            },
            thought = {
                trainer = { "The Echo Isles sit just off the Durotar coast, held by a mad witch doctor. A Darkspear learning the sword thinks about those islands often." },
                learned = { "The loa like a strong fighter, and the loa always want paying. Is a new skill one more thing they will come asking about?" },
                form = { "Trolls mend fast, and a stance like this leans on it. Is that wisdom, or borrowing against the body?" },
                rest = { "Today's cuts are closing already by the fire. The other peoples stare when they see it." },
            },
        },
        Tauren = {
            said = {
                trainer = { "I am ready. Teach me the strong arm, and teach it slowly." },
                learned = { "Hm. A good lesson. The ancestors would have liked this one." },
                boss = { "It is down. Earth Mother, steady my hands. They still shake." },
                form = { "Hooves set. Let the ground carry the blow." },
            },
            thought = {
                trainer = { "On Hunter Rise the wind comes straight across the mesa. A strike that holds true in that wind will hold true anywhere." },
                learned = { "The tauren fought the centaur across the plains for generations. How much of what is taught now was first learned on the run?" },
                form = { "A tauren stands firm already. A warrior's stance only asks for a little more of what the Earth Mother gave." },
                hard = { "Sitting in the grass, hands flat on the earth, until they stop shaking. The Earth Mother holds still for as long as it takes." },
                ride = { "A kodo does not care how heavy the armour is. It walks the same pace either way, and the road takes as long as it takes." },
                level = { "The braves at Bloodhoof Village swing weapons as tall as a calf. They look a little less impossible now." },
            },
        },
        Scourge = {
            said = {
                trainer = { "Teach away. I don't bruise, and I don't get tired. Much." },
                learned = { "Hm. New trick. The body's dead, but it still takes instruction." },
                boss = { "Down. I'd say my arms ache, but frankly they haven't in a while." },
                form = { "Shield up. It hardly matters what they hit, but habit's habit." },
                hard = { "That was close. Close for the living, anyway. Still annoying." },
            },
            thought = {
                trainer = { "The War Quarter teaches soldiers who have already died once. Most of the lessons are about not doing it again so soon." },
                learned = { "Lordaeron's guards learned this in the barracks yards, with an apple for whoever got it right. Who hands out the apples now?" },
                form = { "Pain used to teach a stance. Without it, the teacher has to shout louder." },
                rest = { "Something loose in the elbow, a rivet or a bone, hard to tell which. Either way it wants seeing to before morning." },
                ride = { "Mail on a skeletal horse clanks like a cart full of pans. Nobody in the Undercity seems to mind the noise." },
            },
        },
    },
})

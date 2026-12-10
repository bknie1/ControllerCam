-- Class_Warlock.lua
-- What a warlock says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("WARLOCK") then return end

S.ClassVoice("WARLOCK", {
    said = {
        trainer = {
            "Lock the door behind me. Habit.",
            "New pages, old ink, same warnings. Go on.",
            "Show me the circle. I'll draw it twice to be sure.",
            "Quietly, then. These lessons don't care to be overheard.",
            "I've brought chalk, candles and a strong stomach.",
            "Teach me their word for no. Then teach it me again.",
        },
        learned = {
            "It came when I called. That's the frightening part.",
            "Another lock opened. Now to keep my hand on the key.",
            "Felt that in my teeth. It'll pass. It usually does.",
            "Learned. And something on the other side noticed.",
            "There. Steady hands now, and no showing off.",
        },
        boss = {
            "Burned, cursed and finished. Let's not linger.",
            "It's down. Whatever I drew on, put it back.",
            "Done. Nobody touch the smouldering bits.",
            "Over. My hands smell of sulphur again.",
        },
        hard = {
            "Too close. Much too close. Somebody hold the leash.",
            "Still here. Still myself. I'll check again in a moment.",
            "That went on and on. My head's full of whispering.",
            "Nearly paid for that with more than blood.",
            "Breathe. In, out. Nothing's coming through tonight.",
        },
        pet = {
            "There you are. Mind your manners, and I'll mind mine.",
            "Come through. Slowly. Let me look at you.",
            "You answered. Don't make me sorry I asked.",
            "Bound and here. We're going to have rules, you and I.",
            "Hello again. No, you may not eat that.",
        },
    },
    thought = {
        trainer = {
            "The teachers of this craft never hold anyone's eye for long. Is it shame, or only caution?",
            "Every lesson starts with the warnings. This one went on so long the lamp burned down.",
            "Somewhere upstairs people are buying bread and trading gossip, with no idea what is taught under their feet.",
            "The old books here have pages cut out. Who decided which knowledge was too much, and did they read it first?",
            "The other students keep their hoods up and leave by different doors. Nobody asks names. Nobody would answer.",
            "The teacher's knuckles are scarred. None of the scars are explained.",
            "Ink, candle wax, and under them a smell like a struck match that never goes out.",
            "Every new working is a door. The lessons spend far longer on closing it than on opening it.",
        },
        learned = {
            "The new working sits in the mind like a stone in a shoe, and it has no intention of being forgotten.",
            "Each thing learned is another rope let down into the dark. The trick is to stay the one holding it.",
            "A little more power at hand now, and a little more that would like to get at it.",
            "The words for it belong to no tongue of this world. They feel heavier in the mouth than they should.",
            "A shadow at the edge of the eye just after learning it. Gone now. Was it ever there?",
            "This is the part the teachers never warn about. It feels good.",
            "Somebody ought to keep a ledger of what each working costs. It might as well be me.",
            "Nobody in the street could tell the difference. That is a comfort, and a worry.",
        },
        level = {
            "The demons push less against the binding now. Is that growing strength, or are they waiting for a better moment?",
            "The craft comes easier. So does ignoring the warnings. Watch that.",
            "Stronger, and still in charge of it. The second part is the one to keep checking.",
            "Curses take hold and stay now. A month ago they ran off like rain off oilcloth.",
            "Whatever waits on the other side has begun to know the voice that calls it. That ought to be reassuring.",
        },
        rest = {
            "A camp fire is plain fire with no voice in it. After a day of the other kind, it is restful.",
            "Nothing called, nothing bound, nothing whispering. An hour of that is worth the whole day.",
            "Wash the chalk off the hands before eating. The teachers were strict about that, and for once nobody needed telling why.",
            "Travellers share a fire with anyone until they notice the robes. Then they remember somewhere else to be.",
            "The dreams are the hard part of this craft. Something always tries the door at night. Sleep lightly.",
        },
        ride = {
            "Animals shy at the smell of the craft. This one has decided the oats outweigh it.",
            "A long road and an idle mind. That is when the whispers try hardest. Count fence posts instead.",
            "Every village along this road would bar its doors if it knew. Wave, and ride on.",
            "The teachers can call a steed out of the dark and ride it anywhere. Would it be wise to own one? Probably not. Still.",
            "Sun on the road, dust, a lark somewhere overhead. It is easy to forget, for a mile or two.",
            "The imp complains about the pace whether it is fast or slow. It has opinions about the saddlebags too.",
            "The road is quiet, and in the quiet the thing at the edge of every thought is easier to hear. Riding helps, a little.",
            "Travellers give a warlock a wide berth, which leaves more road. There are worse bargains.",
            "The shards rattle in the bag like dice. Every one of them was somebody, or something. Better not to dwell on it at the trot.",
            "The mount was skittish for a week, then decided that whatever follows us is none of its business. A sensible animal.",
        },
        hard = {
            "In the worst of it something offered to help. Turning it down took longer than the fight did.",
            "Blood spent to keep the craft going. Sleep and food will bring it back. Most of it.",
            "Too close. The binding slipped for a heartbeat in the middle of it. Never let it get that tired again.",
            "Soot to the wrists, black as a chimney sweep. When did that happen?",
            "A long fight leaves the dark very near. Light a lamp. Say something ordinary out loud.",
            "Still alive, and still one person in this skin. Count both.",
            "Every warlock pays in some coin. Today it was nearly the whole purse.",
            "The hardest pull came from behind the eyes, wanting out, while the enemy was still in front.",
        },
        pet = {
            "It came through the circle and looked straight back. There is a mind in there, and it is no kind one.",
            "Bound by a name and a word. How strong is a word, really, against something that old?",
            "It obeys. It also watches, every moment, for the day it no longer has to.",
            "The first warlocks bound their demons with these same words. How many of them are still alive?",
            "It speaks now and then, and every word is a hook. Better to answer it with orders and nothing else.",
            "Called out of somewhere worse and set to work here. Is it grateful? It does not seem the type.",
            "The smell of it fills the clearing. Brimstone, and something sweet underneath.",
            "A pull on the binding even now, like a dog at the end of a lead. It will be there all day.",
        },
    },
    races = {
        Human = {
            said = {
                learned = { "If the village could see me now, they'd fetch the pitchforks." },
                pet = { "Not a word of this to the priests. Not one." },
                hard = { "Light... no. Best not call on that just now." },
            },
            thought = {
                trainer = { "Stormwind's warlocks meet in the cellar of the Slaughtered Lamb. The city guard walks past those stairs every night and never looks down them." },
                learned = { "Every human child hears how orc warlocks opened the way for the Horde. Now a human is learning the same words. What would the old soldiers say?" },
                pet = { "The cathedral bells carry all over Stormwind. Does a demon hear them, and what does it make of them?" },
                rest = { "Country folk nail a horseshoe over the door against the likes of this. Does it work? Nobody here is going to test it." },
                level = { "The Light gets thanked for every good harvest back home. Who gets thanked for this?" },
            },
        },
        Gnome = {
            said = {
                trainer = { "Excellent. Containment first, questions after." },
                learned = { "Ooh, sulphurous. Write that down. No, I'll write it down." },
                pet = { "Hello! Hold still, I'm taking notes. No biting the notebook." },
                hard = { "Containment held. Mostly. Let's call that a pass." },
            },
            thought = {
                trainer = { "Nobody in Ironforge asks what the gnome with the chalk and candles is studying. The dwarves have decided not to know, which is a sort of courtesy." },
                pet = { "A creature from outside the world, with a temper, appetites and opinions. As a specimen it is priceless. As company, less so." },
                learned = { "Gnomeregan ran on engines that could flatten a city if anyone sneezed. Next to that, a demon kept in a circle is almost a sensible hobby." },
                level = { "The binding sums balance better now. Fewer stray sparks, less scorched floor. The dwarves upstairs will be pleased, if they ever notice." },
                rest = { "A demon is the one specimen that studies its keeper right back. Worth remembering before nodding off." },
            },
        },
        Orc = {
            said = {
                trainer = { "Teach me. And may the ancestors forgive what I learn." },
                learned = { "More power. The shamans would spit. Let them." },
                pet = { "Come. Work. Do not mistake me for the old Horde." },
                hard = { "Not again. The Horde drank from that cup once. I will not." },
            },
            thought = {
                trainer = { "The Warchief lets the warlocks keep to the Cleft of Shadow and keeps his distance from it. Everyone in Orgrimmar understands why." },
                learned = { "Grom Hellscream drank demon blood and the whole Horde paid for it. Every orc who studies this craft carries that story. How close is too close?" },
                pet = { "A demon on a leash, and an orc holding it. The old warlocks of the Horde thought they held the leash too." },
                rest = { "The shamans share the fire and say nothing. It is the saying nothing that is loud." },
                hard = { "In the worst of it the fel felt very near and very easy. That is how it took the clans. Sit. Let it pass." },
            },
        },
        Scourge = {
            said = {
                trainer = { "Demons and the dead. We've worked together before, sadly." },
                learned = { "A new curse. How nice to be the one handing them out." },
                pet = { "Behave. I've met dreadlords. You don't impress me." },
                hard = { "Close one. I'd have died of fright, if that were still on offer." },
            },
            thought = {
                trainer = { "A dreadlord stands beside the Dark Lady and the warlocks study a few halls away. Who is keeping an eye on whom?" },
                pet = { "Demons once pulled the Scourge's strings, and some of those strings were tied to Lordaeron's dead. Now one of Lordaeron's dead holds the lead." },
                learned = { "The Scourge turned the dead into tools. This craft turns demons into tools. Has only the direction changed?" },
                rest = { "No warmth from the fire to speak of, and none from the demon either. At least the fire is honest about it." },
                level = { "The curses bite deeper now. Lordaeron's magistrates would have burned a warlock in the square for less. They are in no state to object these days." },
            },
        },
    },
})

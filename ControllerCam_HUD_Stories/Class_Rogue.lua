-- Class_Rogue.lua
-- What a rogue says and thinks because of their trade, in their people's voice (Stories.lua: S.ClassVoice).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("ROGUE") then return end

S.ClassVoice("ROGUE", {
    said = {
        trainer = {
            "Back again. I came in by the front door this time, you'll notice.",
            "Same dark corner, same teacher pretending not to see me come in.",
            "Show me slowly. Then show me the way you really do it.",
            "Paid in full. Count it if you like. Everyone else in here does.",
            "Quiet in here. Either the lesson's started or nobody's home.",
            "There's the coin. Mind, I know exactly how many there were.",
        },
        learned = {
            "That's a new one. Pity there's nobody I can show.",
            "Neat. Quicker than the old way, and quieter too.",
            "Another trick. The trade hands them out a few at a time.",
            "Right. A scarecrow first, then something that fights back.",
            "Hm. My fingers will want a day or two to believe that.",
        },
        boss = {
            "Big ones never watch their backs. Never.",
            "Down. And it never once saw where I was standing.",
            "Done. Has anyone seen where my good knife went?",
            "All that armour, and a gap at the neck the width of a thumb.",
        },
        hard = {
            "Too close. Far too close. Give me a moment.",
            "Still standing. Somehow. Whose blood is all this?",
            "That went on longer than any fight has a right to.",
            "Breathe. Count the fingers. All there. Good.",
            "Next time I pick the fight. That one picked me.",
        },
        form = {
            "Right. Quiet feet, slow breath, eyes open.",
            "Shh. Even the boots know when to hush.",
            "Into the dark, then. It never asks questions.",
            "Low and slow. Nobody ever looks at the ground.",
            "Gone. Well, not gone. Just harder to bother.",
        },
    },

    thought = {
        trainer = {
            "Every teacher in this trade keeps one trick back. Which one is being kept back this time?",
            "The lessons come with no word of where the teacher learned them. Asking would be bad manners, here more than anywhere.",
            "Coin goes on the table before the lesson starts. Nobody in this trade gives credit, and nobody expects it.",
            "The teacher saw me before I saw the teacher. That is the first thing to work on.",
            "Somebody in this room has been listening all along without saying a word. It is that kind of room.",
            "None of the other students gives a real name, and nobody minds. A name is one more thing to carry about.",
            "The lessons are shown twice, quickly, and never written down. A student with a notebook would be laughed out of the door.",
            "Locks, knives, poisons and how to walk across a floor. Odd, how much of the trade turns out to be walking.",
        },
        learned = {
            "The new move sits on the hands like a borrowed coat. How many tries before it fits?",
            "One more way to end a fight before the other side knows there is one.",
            "The teacher made it look easy. The fingers disagree, and will for a while yet.",
            "Every new trick makes the old ones look slow. Did the teacher feel the same, once?",
            "Practised on a fence post until the light went. The post took it well.",
            "A blade that leaves no mark, a step that makes no sound. Somebody worked these out by getting caught first.",
            "Knowing when to leave a new trick in the sleeve takes longer than learning the trick. Who teaches that part?",
            "The trick is simple once it is shown. How long did someone go without it, getting hurt, before they thought of it?",
        },
        level = {
            "Boards that used to creak underfoot stay quiet now, without any thought. When did that start?",
            "The knife leaves its sheath quicker than it did a season ago. The hands have been learning on their own.",
            "Guards look straight past me more often than they used to. Is that skill, or are guards simply tired?",
            "A lock that once took half an hour gave way in a minute today. Where did the other twenty-nine go?",
            "Steadier in the dark. The dark has not changed, so it must be something else.",
        },
        rest = {
            "Back to a wall, face to the road. Even beside a fire some habits refuse to sit down.",
            "Every knife oiled and counted twice before sleep. Does anyone in the trade ever skip the second count?",
            "A small fire, banked low, where nobody passing on the road will see the glow.",
            "The vials go in a cloth at the far end of the pack, well away from the bread. One mix-up is all anyone gets.",
            "Somewhere in an inn tonight somebody is telling stories about thieves. Do they ever get any of it right?",
        },
        ride = {
            "A rider can be seen a mile off. On foot I could be nowhere at all. The saddle has its price.",
            "Every inn on this road has a back door. It is worth knowing which way each one faces.",
            "Hooves announce us at every bend. Somewhere a lookout is counting them.",
            "Purses ride on belts in plain sight along these roads. Noticing them is a hard habit to lose.",
            "Travellers nod as they pass and never look twice. A plain cloak does more work than any trick.",
            "Riding in the open feels like standing in a lit doorway. Every instinct says get off the road.",
            "The purse jingles at the trot. It is easy to forget how many people on a road can hear a purse.",
            "Counting the ways out of every inn on this road has become a habit. Most have two. The good ones have a third nobody mentions.",
            "A good thief opens locked saddlebags in a moment. A tired thief walks on to easier bags, and most thieves are tired.",
            "Somebody at the last town looked too long at the mount. It is a fine mount. It is also very easy to recognise.",
        },
        hard = {
            "The hands are shaking now that it is over. They had the sense to wait until then.",
            "A rogue's fight is meant to be short. That one forgot halfway through and kept going.",
            "Every trick used, and the last one only just enough. What would have happened with one fewer?",
            "Sit, before the legs settle the matter on their own.",
            "The cut on the arm hurts only now. During, there was no room for it.",
            "That one saw through the hiding, the feints, all of it. How?",
            "Too long in the open, trading blows like a soldier. The trade was never made for standing still.",
            "The heart is going like a drum. Let it settle, and watch the road while it does.",
        },
        form = {
            "Breath slow, weight on the outside of the foot. The first teacher drilled that until it ached.",
            "The shadows here fall the wrong way for hiding. Keep to the hedge side and hope nothing has a good nose.",
            "Every small sound gets loud once the hiding starts. Was the gravel always this noisy?",
            "Out of sight, the world goes on as if nobody were there. The birds come back. Something rustles in the grass.",
            "Animals notice first. A dog will find what a guard walks straight past.",
            "Each step set down on the heel and rolled. A slow way to cross a field, and the field has no idea.",
            "The first step into hiding feels like stepping off a ledge. The ground is still there. Trusting it takes a moment.",
            "The pack straps creak. Tie them down before the hiding next time, not during.",
        },
    },

    races = {
        Human = {
            said = {
                trainer = { "Old Town again. Hand on the purse, even in here." },
                form = { "Light forgive me. I'm only hiding. For now." },
                boss = { "There. One less thing for the Watch to lose sleep over." },
            },
            thought = {
                trainer = { "The teachers in Old Town swear they have nothing to do with SI:7. They swear it a little too quickly." },
                learned = { "The Defias were stonemasons before they turned to knives. Did any of them learn this same move in some back room in Westfall?" },
                form = { "A cutpurse in the Trade District hides like this, and so does an agent of the crown. Only the purse at the end tells them apart." },
                level = { "In the villages a quick-fingered youngster ends up in the stocks or in the king's service. Which road is this one on?" },
                rest = { "Farmers in Elwynn bar their doors at night now, for fear of the Defias. Every rogue on the road pays for that in hard looks." },
                ride = { { "Carters along here swear every bandit wears a red mask. Most of the ones they meet wear a scarf.", lands = "Stormwind" } },
                hard = { "Light, that was close. The Watch would have found a body in a ditch and not asked a single question." },
            },
        },
        Dwarf = {
            said = {
                trainer = { "Aye, again, and slower. These fingers were made for a pick." },
                form = { "Quiet as a dwarf can manage. Which isnae very." },
                learned = { "Och, that's handier than a hammer to the hinges." },
                boss = { "Short legs, sharp knife. It never looked down far enough." },
                hard = { "Och, that was a near thing. My beard's still shakin'." },
            },
            thought = {
                trainer = { "The Explorers' League always wants somebody who can open a sealed tomb without waking what guards it. Is that why the teachers here are so patient?" },
                learned = { "A lock is metal talked into keeping a secret. Listening for the tumblers is a lot like listening for a fault in the rock." },
                form = { "Mail jingles, boots clump, and a dwarf breathes like a bellows after any climb. Hiding has to be learned the long way." },
                rest = { "The taverns of Ironforge would roar at the thought of a sneaking dwarf. Would they laugh as hard watching it done well?" },
                ride = { "A ram will climb anything and bleat about all of it. Whoever picked the ram for quiet work never rode one." },
            },
        },
        Gnome = {
            said = {
                trainer = { "Lesson time! I brought a notebook. Is that allowed here?" },
                learned = { "Elegant! Fewer moving parts than I'd have used." },
                form = { "Small, quiet and under everyone's nose. Half done already." },
                boss = { "It never saw me. Height has its uses, now and then." },
                hard = { "Well! Every tolerance exceeded, and nothing snapped. Mostly." },
            },
            thought = {
                trainer = { "The teachers in Ironforge look down at a gnome student, look away, and then spend a moment working out where the gnome went." },
                learned = { "Gnomeregan's lockmakers would have hated this trick and admired it in the same breath." },
                form = { "The troggs in Gnomeregan never thought to look down. Being easy to overlook can be turned into a craft, given practice." },
                level = { "Pressure plates, tripwires, springs under lids. The traps get easier to read every week. The people who set them, less so." },
                rest = { "Picks, files, three gauges of wire and one very small hammer, laid out in order on a cloth. It could almost be a workshop bench." },
            },
        },
        NightElf = {
            said = {
                trainer = { "Show me, then, and quietly. The branches have ears here." },
                form = { "Elune may look elsewhere for a moment. I shall manage." },
                learned = { "A clever trick. The younger races take years over such things." },
                boss = { "It never heard me. Few things do, after dark." },
            },
            thought = {
                trainer = { "The priestesses keep their distance from the knife teachers. Do the knife teachers mind, or prefer it that way?" },
                learned = { "Our people moved silently through the forests before the other races had cities. Even so, there is more to learn about not being seen." },
                form = { "Sentinels pass through the woods at home like this every night. Done in a city of stone, the same silence would feel almost like a crime." },
                rest = { "No moon tonight. Good for the trade, poor for prayers. Would the temple see it the same way?" },
                ride = { "A nightsaber makes no sound on a road. Whoever first chose the great cats for our people knew something about quiet." },
                hard = { "Long, and closer than it should have been. A people who measure time in ages, and a few moments nearly ran out." },
            },
        },
        Orc = {
            said = {
                trainer = { "Into the Cleft again. The air down here never moves." },
                form = { "Out of sight. The ancestors may look away if they like." },
                learned = { "A trick from the shadows. It still wants a strong arm." },
                boss = { "From behind. Yes. It is just as dead from behind." },
            },
            thought = {
                trainer = { "Rogues and warlocks share the Cleft of Shadow. Every orc here knows what warlocks did to the old Horde. Why put the two side by side?" },
                learned = { "Grunts call a blade in the back a coward's blow. Grunts also fight in the open and bury a great many friends." },
                form = { "An orc creeping feels as wrong as a wolf on tiptoe. The Warchief's scouts manage it somehow. What do they think about while they wait?" },
                rest = { "Thrall's Horde needs eyes in Alliance country as much as it needs axes. Is there honour in being the eyes? The elders go quiet when asked." },
                ride = { "A wolf is a loud mount for quiet work. It also smells trouble on the wind long before any orc would." },
                hard = { "A long fight from the shadows. Any grunt would have stood up and roared by now. Would that have ended it sooner, or only louder?" },
            },
        },
        Troll = {
            said = {
                trainer = { "Teach me quick, mon. Darkspear already know da quiet part." },
                form = { "Shh. Da jungle taught us dis before any teacher did." },
                learned = { "Dat be a nasty trick. Me like it, mon." },
                boss = { "Never saw me comin', mon. Never gonna see nothin' now." },
                hard = { "Hoo. Dat one nearly sent me to meet da loa, mon." },
            },
            thought = {
                trainer = { "The orc teachers in the Cleft talk about honour while they show a stab in the back. Trolls never needed to dress it up." },
                learned = { "Darkspear hunters tipped their darts with frog sweat. The city sells poison in neat little vials. Do the vials work any better than the frogs?" },
                form = { "Hunters on the islands lay in the brush all day for one good throw. This is the same waiting with a shorter blade." },
                rest = { "A pinch of something for whatever spirit watches over thieves. Surely the quiet trade has a loa of its own?" },
                ride = { "Whatever watches the road from the trees sees the rider long before the rider sees it. Darkspear children hear that before they can walk." },
            },
        },
        Scourge = {
            said = {
                trainer = { "The Rogues' Quarter. Nobody's ever glad to see anybody here." },
                form = { "No heartbeat to hush. I start ahead of the class." },
                learned = { "Another trick. The apothecaries will want it tried on someone living." },
                boss = { "It never heard me. Not breathing helps, I find." },
                hard = { "Nearly dead. Again. I'd hate to make a habit of it." },
            },
            thought = {
                trainer = { "The Dark Lady's deathstalkers learned their work somewhere. The teachers in the Rogues' Quarter never say where, and nobody asks twice." },
                form = { "No breath to hold and no heart to thump. The living practise for years to be this quiet." },
                learned = { "Lordaeron hanged its pickpockets at the crossroads. Now the same tricks are taught openly under its ruins. What would the old magistrates say?" },
                level = { "The hands are steadier than any living hand. Is that skill, or only that nothing in them shakes any more?" },
                ride = { "A cloaked rider on a skeletal horse fools nobody. For hiding, the boots will have to do." },
            },
        },
    },
})

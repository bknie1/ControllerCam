-- Class_Priest.lua
-- What a priest says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- The general lines name no faith: a priest may follow the Light, Elune or the loa. The race blocks do.
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("PRIEST") then return end

S.ClassVoice("PRIEST", {
    said = {
        trainer = {
            "Peace on this house. I've come to learn a little more.",
            "Another lesson, if you'll have me. The road's been hard on prayers.",
            "Same quiet room, same patient teacher. Good.",
            "I've brought questions this time, as well as coin.",
            "Teach me what you can. I'll try to carry it well.",
            "Back to the books. My knees remember this floor.",
        },
        learned = {
            "A new prayer. I'll say it slowly until it's mine.",
            "There. The words sit easier than I feared.",
            "Something new to give. I hope it's rarely needed.",
            "Well. That's more than I knew this morning.",
            "Mending, and faster. Somebody out there will be glad of it.",
        },
        boss = {
            "Down at last. Now, the cuts and the bruises.",
            "That's done. Whose blood is this, and is any of it mine?",
            "Peace to it, whatever it was. And to us, for a while.",
            "Over. Breathe first. Give thanks second. Then bandages.",
        },
        hard = {
            "Still breathing. All of me, it seems. Good.",
            "Too close. I'd nearly nothing left to give.",
            "Long. So long. My hands are still warm from it.",
            "Oh, that was close. Let me sit a moment.",
            "I'll say the thanks once my voice comes back.",
        },
    },

    thought = {
        trainer = {
            "The teacher asks about the road before anything else. Who was hurt, who was helped. The new prayer comes last.",
            "Every teacher in this house has knelt on the same floor. The stone by the door is worn into two hollows.",
            "Healers pay the same coin as anyone for a lesson here. Where does it go? Candles, perhaps, or the poor.",
            "The older priests mention the shadow as quietly as people mention a sickness in the family.",
            "A lesson in mending, then a lesson in harm, from the same patient voice. Does it ever trouble the teacher?",
            "Novices sweep the floor and refill the lamps. Somebody has always done it, in every house of prayer there ever was.",
            "Some questions get a smile here and no answer at all. Which ones, and why those?",
            "The house smells of candle wax, old paper and somebody's soup. It is easy to forget there is fighting anywhere.",
        },
        learned = {
            "A new prayer settles in like a stone dropped into a riverbed. It takes a few days to stop shifting.",
            "Each new prayer is one more thing that can be asked for. Does whoever answers keep count?",
            "The words are old. Somebody wrote them in a worse time than this one. What were they hoping for?",
            "The hands warm when the new words are said, then go still. Is that how it is meant to feel?",
            "The prayer that hurts and the prayer that mends come out of the same quiet place. Which ought to be harder to say?",
            "One more way to keep someone on their feet. Most days that is the whole of the work.",
            "Learning a prayer by heart is easy. Saying it with an axe coming down will take practice.",
            "The new words are clumsy in the mouth. By the next town they should sound less like somebody else's.",
        },
        hard = {
            "Every prayer said, and the last one barely finished in time. Who decided it would be enough?",
            "The hands still glow faintly, long after the words stopped. They will need a while to cool.",
            "That went on so long the prayers began to run together. Did any of them get lost on the way?",
            "Close enough that the last prayer was for myself. Is a healer allowed that?",
            "Nothing left to pour out. Water, a quiet spot, and patience while it all comes back.",
            "The fear arrives now, when it is safe. It waited very politely the whole time.",
            "A long fight wears a healer down from the inside. The cuts on the outside are the easy part.",
            "Somewhere in that fight the words stopped being words and turned into breathing. How much of it was even me?",
        },
        level = {
            "The words come without reaching for them now. Is that faith growing, or only memory?",
            "A wound that took three prayers last season closed with one today.",
            "Steadier in a fight. The fear is still there. It waits its turn now.",
            "Enough strength now to keep two people standing, where once there was barely enough for one.",
            "The teachers spoke of a calm that comes with practice. This might be the start of it.",
        },
        rest = {
            "A prayer for the day gone and another for the night ahead. The fire crackles through both.",
            "Bandages to wash and hang before sleep. Somebody else's blood comes out best in cold water.",
            "Everyone who was hurt today is still walking. That is worth sitting with for a while.",
            "Who else is praying tonight, by other fires? Does it all go to the same place?",
            "The candle stub in the pack is for reading. Tonight the fire will do instead.",
        },
        ride = {
            "A hurt traveller at the roadside would stop me at any hour. So far the road has been kind.",
            "Wayside shrines on every road, to every sort of power. Does anybody stop at all of them?",
            "Long hours in the saddle suit the old prayers, said slowly, in time with the hooves.",
            "A healer travels light. Bandages, a waterskin, and a book that is mostly thumbmarks.",
            "Farmers flag down a passing priest for a sick cow as often as a sick child. Do they ask everyone, or only the ones who look kind?",
            "People on the road ask the robes for blessings, not the person in them. It is humbling, once I get over the slight.",
            "The long prayers suit a long ride. Nobody interrupts at a canter.",
            "Most of a priest's work is done kneeling or standing still. A day in the saddle feels almost like a holiday, and almost like a guilty one.",
            "Saddle sores are one thing the Light will mend without a sermon attached.",
            "The road has its dead, under small cairns along the verge. Each one gets a short prayer in passing. Somebody ought to say it.",
        },
    },

    races = {
        Human = {
            said = {
                trainer = { "Light be with you. The Cathedral never changes, does it?" },
                learned = { "By the Light, I'll put that to good use." },
                hard = { "Light be praised. I'd not have bet a copper on that." },
                boss = { "The Light held. Thank it, then see to the hurt." },
            },
            thought = {
                trainer = { "The Cathedral bells ring the hours over all of Stormwind. Inside, the teachers keep their voices low, as if the stone might mind." },
                learned = { "The Archbishop teaches that the Light is in everyone. Even the ones swinging axes at me?" },
                hard = { "The brothers of Northshire make the Light sound so calm. Did any of them ever pray with a gnoll's breath on their neck?" },
                rest = { "Candles are cheap in Stormwind and dear on the road. One stub has to last for prayers and reading both." },
                ride = { "Uther's tomb lies far to the north, in the plaguelands. Priests in Stormwind talk of going to see it. Very few do." },
            },
        },
        Dwarf = {
            said = {
                trainer = { "Back to the Hall o' Mysteries. I still cannae find the door first go." },
                learned = { "Och, now there's a prayer wi' some weight to it." },
                hard = { "By the stone, that was a long one. My knees are done." },
                boss = { "Down, by the Light! And not a bone broke on our side." },
            },
            thought = {
                trainer = { "The Light came to Ironforge from human priests. Nobody in the Mystic Ward seems to think of it as borrowed any more." },
                learned = { "The League's diggers say the makers shaped the first dwarves out of stone. Where does the Light fit, then? Was it in the stone too?" },
                hard = { "Running dry in the middle of that. A smith would bank the forge and wait on the coals. The same idea, with fewer coals." },
                rest = { "A dwarf on a road far from any mountain, saying prayers learned under one. The words sound smaller under an open sky." },
            },
        },
        NightElf = {
            said = {
                trainer = { "Elune's peace on this temple. I have come to listen." },
                learned = { "A new prayer to the Mother Moon. I shall say it well." },
                hard = { "Elune held me by a thread just then. A fine thread." },
                boss = { "Elune guided the hand. I only kept it steady." },
            },
            thought = {
                trainer = { "The Temple of the Moon is never loud. Even the fountain seems to keep its voice down." },
                learned = { "Tyrande leads the whole people and still leads the temple's prayers. How does anyone carry both?" },
                hard = { "The moon goes dark for a few nights each month and comes back whole. That was a long fight. The same patience, then." },
                rest = { "Moonlight in the fire's smoke. At home this would be the hour for prayer. Out here it is the hour for sleep." },
                ride = { "Every village of our people keeps a moonwell. There is not one on these roads. Where does Elune's light gather, out here?" },
            },
        },
        Troll = {
            said = {
                trainer = { "Back for more learnin'. Da loa be watchin' who teach me." },
                learned = { "New prayer, mon. Now which loa gonna want payin' for it?" },
                hard = { "Empty, mon. Da spirits need a rest, an' dis troll too." },
                boss = { "Da loa saw dat one. Somebody owe dem a drink tonight." },
            },
            thought = {
                trainer = { "The priests in the Valley of Spirits keep the loa close and the Light at arm's length. Neither seems to mind." },
                learned = { "Every gift from the loa comes with a price named later. What will this one cost, and when?" },
                hard = { "The loa pulled that one out of the fire. Now they will want something back, and soon." },
                rest = { "A splash of rum for the fire, a word for the loa, and then the night can start." },
                ride = { "On the islands the witch doctors read the loa in bones and smoke. On a road there is only dust. Do the loa read dust?" },
            },
        },
        Scourge = {
            said = {
                trainer = { "Here again. The Light and I are still on speaking terms. Just." },
                learned = { "A new prayer. Somebody up there's still listening, apparently." },
                hard = { "Nearly back in the grave. It's lost none of its charm." },
                boss = { "Down. I'd say a prayer for it, but it never said one for us." },
            },
            thought = {
                trainer = { "Some priests down here still pray to the Light that let Lordaeron fall. Others pray to the shadow and do not pretend otherwise." },
                learned = { "The Light still answers. It warms the hands and leaves the rest of me cold. Is that a welcome, or a reminder?" },
                hard = { "The living fill up again with food and sleep. What fills one of us after a fight like that? Spite, mostly, and a little water." },
                rest = { "Lordaeron's priests prayed right up to the end, and it came anyway. Still, the old words are hard to give up." },
                ride = { { "Scarlet riders on these roads would call my prayers blasphemy. They pray to the same Light. One of us has it wrong.", lands = "Lordaeron" } },
            },
        },
    },
})

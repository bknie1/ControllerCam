-- Class_Shaman.lua
-- What a shaman says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("SHAMAN") then return end

S.ClassVoice("SHAMAN", {
    said = {
        trainer = {
            "The spirits sent me back here. Or my feet did.",
            "Teach me, elder. The road's been loud with questions.",
            "I listened, as you said. Now tell me what I heard.",
            "Back again. The earth has been patient with my mistakes.",
            "Smoke, drums and an old voice. It must be a lesson.",
            "I've brought coin and a sore back. Which do you want first?",
        },
        learned = {
            "The spirits agreed to something new. I'll not waste it.",
            "Hm. They answer a new way now. I must learn to ask well.",
            "A new calling. The elements will tell me if I get it wrong.",
            "There. It came when I asked. That never grows old.",
            "Thank you, spirits. I'll ask kindly, and not too often.",
        },
        boss = {
            "Back to the earth with you, and quietly.",
            "The storm's passed. Thank the spirits, then breathe.",
            "Down. The elements had little love for that one.",
            "It fought the land itself. The land fought back.",
        },
        hard = {
            "The spirits stayed to the end. So did I. Barely.",
            "Long fight. The earth's still ringing under my feet.",
            "That was close. Thank you, all of you. Every one.",
            "Breathe. The storm's gone out of it now.",
            "I nearly asked the spirits for more than they had.",
        },
        totem = {
            "Stand here, and keep watch with me.",
            "Earth, hold this for me. I'll not forget the favour.",
            "There. Planted straight, the way I was shown.",
            "A small house for the spirits. May they find it fit.",
            "Set down. Now we see who comes to it.",
        },
    },

    thought = {
        trainer = {
            "The elders teach the asking first and the calling after. Students who try it the other way round tend to get burned.",
            "An old shaman never gives a straight answer to a straight question. Did the spirits teach them that?",
            "The teacher smells of smoke and wet earth and something sharp, like the air before lightning.",
            "Some students sit in the corner with their eyes shut, doing nothing anyone can see. Listening, or asleep?",
            "No teacher can hand over the spirits' trust, only how to ask for it. The rest is the road's business.",
            "Every lesson here ends with thanks to the elements before anyone may leave. Even the impatient ones say it.",
            "The elder's totems are worn smooth at the top where hands have rested on them. How many hands, over how long?",
            "The fire in the middle of the lodge never quite goes out. Who tends it at night?",
        },
        learned = {
            "A new word with the spirits, and they have agreed to it for now. What would make them change their minds?",
            "Fire answered quicker than expected today. Fire usually does. It is the earth that takes its time.",
            "The elements are no one's servants. Each new calling is a favour granted, and both sides remember favours.",
            "A tingle in the fingers and a taste like copper. The air seems pleased about something.",
            "A new calling is like being introduced to someone at a gathering. Polite now, friends later, if it goes well.",
            "The water has never answered this way before. How long did it watch before it made up its mind?",
            "One more thing the spirits will do when asked, and one more thing to thank them for each evening.",
            "The elders warn against asking the spirits for too much at once. The new calling is tempting all the same.",
        },
        hard = {
            "The air still crackles where the lightning went. It will settle before the hands stop shaking.",
            "Every element was called on before that was over, and every one answered. That deserves proper thanks tonight.",
            "A long fight drains the one asking long before it drains the spirits. Sit, drink, and let them rest too.",
            "Too close. The ground felt very near for a moment, and not as something to stand on.",
            "The totems stood through all of it. Now they lean a little, the way a person does at the end of a long day.",
            "So much was asked of fire just then. It will want time to cool before it answers again.",
            "Even the wind has gone still, as if it were catching its breath. Strange company to share that with.",
            "A shaman who keeps asking when the spirits are tired ends up talking to nobody. That came close to the edge.",
        },
        totem = {
            "The totem goes in where the ground is firm and the spirits seem easy. Here will do.",
            "A carved thing set in the earth is an invitation. The spirits may come or not. So far they have come.",
            "The totem hums under the palm. Is that the spirit, or only the wind finding the carving?",
            "This one has a crooked notch near the top that nobody else would notice. It feels like a signature.",
            "Planted, and the air round it changes. A beetle walks wide of it. Beetles know.",
            "The elders promised the first answer from a totem would be impossible to forget. Was that it, that low hum?",
            "Dust on the carving from the last road it stood beside. It should be cleaned tonight, with thanks.",
            "Anyone passing will see a carved stick in the dirt and think nothing of it. It was never set there for them.",
        },
        level = {
            "The spirits answer before the asking is finished now. Is that trust, or only familiarity?",
            "The earth used to need asking three times. Today it moved at the first.",
            "The wind is easier to hear than it was. Has it been talking all along?",
            "Steadier with the spirits than last season. They have stopped testing every word, or they test differently now.",
            "More strength in the calling than before. The elders' warnings, which seemed fussy at the time, make more sense now.",
        },
        rest = {
            "A word to the fire before cooking on it. It has never yet refused.",
            "Earth under, sky over, fire between and water in the skin. All four within reach. A good camp.",
            "The wind drops at dusk. What do the spirits of the air do with their evenings?",
            "The totems are packed away, wrapped against the damp. They have done enough for one day.",
            "The ancestors come close to a fire at night, the elders teach. Who would come close to this one?",
        },
        ride = {
            "The wind changes three times on this road, and each time it sounds like a different voice.",
            "Every river along the way runs down to the same sea, and the water in them seems to know it.",
            "Somewhere under the hooves the earth is moving slowly, always. A shaman learns to feel it through boots, then saddle.",
            "Storm clouds over the hills. They are worth a greeting, at least, before they arrive.",
            "Some stretches of this road feel wrong, the spirits pulled thin. Something happened here, and the land remembers it.",
            "The earth under the road has been tramped flat and quiet. The spirits are still down there, asleep under the ruts.",
            "Wind on the left, sun overhead, water close by from the smell. The elements keep company on a long road for anyone who listens.",
            "The totems clack together in the pack at every step. They were not made to travel like spoons in a drawer, and they sound it.",
            "A storm builds over the hills and something in the chest answers it. The teachers said it would. They were vague about what to do next.",
            "Calming the mount with a word was among the first things the teachers promised. Nobody told the mount.",
        },
    },

    races = {
        Orc = {
            said = {
                trainer = { "Lok'tar, elder. I have come to learn, and to listen." },
                learned = { "The elements answer the Horde again. Today they answered me." },
                totem = { "Stand, totem. Guard this ground the way an orc would." },
                hard = { "Hard fought. The ancestors will have watched that one." },
            },
            thought = {
                trainer = { "Orgrimmar's shaman teachers keep to the Valley of Wisdom, near the Warchief's hold. Thrall is a shaman first, the grunts say. Does it show?" },
                learned = { "The old Horde's warlocks drove the elements away from the orcs. Every orc who calls on them now is asking them to forget that. Will they?" },
                totem = { "Drek'Thar taught the Warchief among the Frostwolves, old and blind. Every orc shaman since owes that elder something." },
                hard = { "Fel power never runs dry, as the old Horde's warlocks found. Look what it cost them. Tired is better." },
                rest = { "In the camps there were no shamans and nobody to thank the fire. Thrall brought that back. A small thing, and a large one." },
            },
        },
        Troll = {
            said = {
                trainer = { "Back for learnin', mon. Da spirits sent me wit' questions." },
                learned = { "Hoo! Da elements be talkin' to dis troll now." },
                totem = { "Dere ya go. Stand tall an' scare off da bad juju." },
                hard = { "Hoo! Da spirits pulled me through dat one, mon." },
            },
            thought = {
                trainer = { "Sen'jin Village has a shaman teacher right among the huts. Closer to home than any city, and closer to the sea spirits too." },
                learned = { "Trolls honour the loa and the elements both. Do the two ever argue over who gets the credit?" },
                totem = { "To an outsider a totem and a fetish look much the same. The witch doctors would be offended by the comparison. So would the elements." },
                hard = { "Zalazane took more from the spirits than they offered, and look what became of him on the Echo Isles. Better to stop here, empty." },
                ride = { "The sea wind follows the coast and gives up at the hills. The spirits of the island waters do not seem to travel well." },
            },
        },
        Tauren = {
            said = {
                trainer = { "Elder, the winds have taught me questions. I bring them to you." },
                learned = { "The elements have spoken to me anew. I am grateful." },
                totem = { "The Earth Mother holds this. I only set it down." },
                hard = { "Earth Mother, thank you. That was very nearly too long." },
            },
            thought = {
                trainer = { "Thunder Bluff's shamans keep their lodges high up, where the wind arrives first. It is easy to see why." },
                learned = { "Tauren had shamans long before the orcs came, as the elders remind anyone who asks. Usually with a smile." },
                totem = { "At home a totem stands outside every lodge, carved by people who knew the family. This one only has to stand here a while." },
                hard = { "The Earth Mother gives without end. The one carrying her gifts does not. Sit, then, and let the hooves stop trembling." },
                rest = { "Peacebloom in the pipe and the wind in the grass. The spirits seem in no hurry tonight, and neither is anyone else." },
            },
        },
    },
})

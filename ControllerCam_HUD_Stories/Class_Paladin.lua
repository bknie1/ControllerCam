-- Class_Paladin.lua
-- What a paladin says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
-- In this game a Judgement does not use up a Seal: no line says or suggests that it does.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("PALADIN") then return end

S.ClassVoice("PALADIN", {
    said = {
        trainer = {
            "Light keep you. I've come for the next lesson, if you'll have me.",
            "Back again, and I've kept up the prayers since last time.",
            "Show me the words and I'll learn the weight of them.",
            "Something new? Good. The old prayers are wearing grooves in me.",
            "Ready, if the Light is. I hope it's in a patient mood.",
            "Another lesson. My knees are still bruised from the last one.",
        },
        learned = {
            "There. I felt that one land, all the way down.",
            "A new prayer, and the hammer feels lighter for it.",
            "Light be thanked. That will help somebody, someday soon.",
            "So that's how it goes. Warm in the hands, like new bread.",
            "Got it. I'll say it right a hundred times before I trust it.",
        },
        boss = {
            "Light take it, if the Light wants it. Now, who's hurt?",
            "Down, and the hammer's still in one piece. Praise be.",
            "Finished. Let's bandage what wants bandaging.",
            "It fell. The Light held steady, and so did I, mostly.",
        },
        seal = {
            "Seal on the blade. Light, walk with me a while.",
            "There. The first seal that's held true for me. Light be thanked.",
            "The seal's set. Whatever comes next meets the Light first.",
            "A seal for the road. Steady hands, steady heart.",
            "Light upon the steel. Let's go and be useful.",
        },
        hard = {
            "Light preserve me. That was nearly the end of it.",
            "Still here. The Light held, and only just.",
            "That went on too long. My hammer arm's gone numb.",
            "Let me sit. Let me pray. In that order.",
            "Close. I could hear my own heart over all of it.",
        },
    },

    thought = {
        trainer = {
            "The teachers here pray before every lesson and after it. Is the praying a part of the training, or the whole of it?",
            "Candle smoke and polished plate. Somebody spends all day keeping the armour on these walls bright.",
            "The libram on the stand is worn soft at the corners. How many hands have turned those pages?",
            "The teacher listens to the prayer, nods, and says to try again, slower. No other comment.",
            "Every paladin learns the same first words. Were they hard for the teachers once, too?",
            "The coin for the lesson goes into the same box as the alms. Does the Light keep separate accounts?",
            "A suit of plate rests on a stand in the corner, dented and mended many times. Someone wore it a long way.",
            "The clergy taught the first paladins, when the order was new. Who decided a hammer and a prayer belonged together?",
        },
        learned = {
            "The new prayer sits warm behind the ribs for a while afterwards. Does that ever wear off?",
            "Words have to be meant, the teachers insist. Saying them perfectly is only half the work.",
            "Healing someone and striking something down come from the same place. That still takes getting used to.",
            "The hammer swings heavier when a prayer goes with it. Or is it the arm that steadies?",
            "Practising a blessing on nobody in particular feels foolish. It works all the same.",
            "Every new gift of the Light is one more thing to answer for. Is that how the old knights saw it?",
            "Another prayer learned by heart. The old ones come easier now, as if they had made room.",
            "Faith grows with use, apparently, like a sword arm. Which of the two needs the rest tonight?",
        },
        level = {
            "The plate used to pull at the shoulders all day. Now it barely shows itself until evening.",
            "The Light answers quicker than it did. Has the Light changed, or the one asking?",
            "The hammer seems to know more about where it is going than it used to.",
            "The prayers come without stumbling now. Even the long one.",
            "Steadier in a fight, steadier at prayer. Odd that the two grow together.",
        },
        rest = {
            "A prayer before supper. It feels right to thank the Light before the bread, even out here.",
            "Plate off, one piece at a time. The straps leave marks that last till morning.",
            "Tending a blister with the Light seems wasteful. Tending it with cold water seems slow.",
            "Polishing the hammer by firelight. Old blood comes off easier than old rust.",
            "The fire pops and the night sounds settle. A good hour for the evening prayers, said slowly for once.",
        },
        ride = {
            "Plate and saddle make a poor pair. Every mile finds a new place where they meet.",
            "A paladin's charger is meant to be a proud thing. This one mostly wants to eat hedges.",
            "Riding gives time to pray properly. The rhythm of the hooves keeps the count.",
            "The tabard flaps in the wind and the mount keeps glancing back at it. How long before it stops worrying?",
            "A wayside shrine, a few stones and a candle stub. Somebody keeps that candle lit.",
            "Plate in full sun gets hot enough to fry an egg on. The Light asks a great deal, though surely not that.",
            "A traveller asked for a blessing at the last crossroads. It took a minute. It was the best minute of the day.",
            "The hammer knocks the saddle at every step. The mount stopped flinching at it a week ago. Faith takes many forms.",
            "A long ride gives time to go back over the old sermons. Most of them were about patience. The road agrees with them.",
            "Folk on the road step aside for the armour, then smile at the rider inside it. That seems the right order of things.",
        },
        seal = {
            "The blade hums faintly with the seal on it. Would anyone else hear it, standing close?",
            "A seal set before the fight starts. The teachers called it putting the Light in front of you.",
            "With the seal on, each swing feels like a word said aloud.",
            "Which seal for this road? The teachers have opinions, all of them different.",
            "Warmth in the palm, then down the arm and into the steel. It never gets less strange.",
            "The first seal set alone, with no teacher watching. The steel took it as if it had been waiting.",
            "Is it presumptuous to ask the Light along before there is anything to fight?",
            "A seal on the hammer and a prayer on the lips. The road ahead looks the same, and the hands feel surer.",
        },
        hard = {
            "The prayers were coming out in pieces by the end. The Light heard them anyway. It must have.",
            "The plate is dented over the ribs, and the ribs are complaining underneath. A healing word for oneself, for once.",
            "Kneeling in the dirt afterwards feels like the right thing to do, though nobody taught it.",
            "That went on so long the hammer grew heavy as an anvil. Now the arm hangs like wet rope.",
            "There was a moment back there when the Light felt very far off. It came back. What if it had not?",
            "Shaking hands, wet hair, the taste of iron. And the Light still quietly there, as if nothing had happened.",
            "Sitting back against a tree, counting breaths until they slow. Thirty, forty. Better.",
            "Out here there was nobody to pray over but me. It was enough, just.",
        },
    },

    races = {
        Human = {
            said = {
                trainer = { "The Cathedral's cool after the road. Light bless whoever built it." },
                learned = { "Uther started with less than this, I reckon. Back to work." },
                seal = { "By the Light, and for Stormwind. Seal's set." },
                hard = { "Light's mercy, I'm wrung out. Where's a well?" },
            },
            thought = {
                trainer = { "Light through the Cathedral's coloured glass falls in patches across the floor. The novices step round the red one without thinking." },
                learned = { "The first paladins of the Silver Hand learned to heal as they fought. Would the order know itself in what is taught now, after everything?" },
                seal = { "Prince Arthas was taught by Uther and carried this same Light once. Did it feel like this to him, at the start?" },
                rest = { "The monks at Northshire keep vineyards. A cup of their wine would sit well by this fire." },
                hard = { "The Cathedral bells will be ringing for evening prayers about now. Out here, a thank-you whispered into the grass will have to do." },
                ride = { "Lordaeron's paladins rode out under the Silver Hand banner once. Who still carries it, now that Lordaeron is gone?" },
            },
        },
        Dwarf = {
            said = {
                trainer = { "Aye, here again. The Light and I have a wee arrangement." },
                learned = { "Och, that one's got heft. Like a prayer wi' a hammer on the end." },
                seal = { "Seal's on. Stone and Light together, as the Hall teaches." },
                hard = { "Dry as a dead seam. Water, and a sit, and I'll be grand." },
                boss = { "Down, by the Light! And by the hammer, which did most o' the work." },
            },
            thought = {
                trainer = { "The Hall of Mysteries keeps priests and paladins under one roof, with the Great Forge roaring a short walk away. Prayers there need a strong voice." },
                learned = { "Dwarves came to the Light through the humans, the Hall's priests tell it. Did the first ones pray in the human tongue or our own?" },
                seal = { "A seal on the hammer feels a lot like a rune cut in stone. Do the old carvings under Ironforge hold any Light of their own?" },
                rest = { "Ale or water to fill the well back up? The teachers said water. The teachers were not out here all day." },
                ride = { "A ram cares nothing for the Light. It cares about grass, and about how heavy a rider in plate can be." },
            },
        },
        -- A Forsaken paladin: the Light hurts on its way through, the Deathguard watch, and the grief stays.
        -- Why one of the dead still prays is the player's to know: lines may ask it, never answer it.
        Scourge = {
            said = {
                trainer = { "Lordaeron raised us on these prayers. Odd, which of us ended up saying them." },
                hard = { "Aid others, they said. Nobody mentioned it would burn." },
                boss = { "Down. I'll mend everyone now. Nobody need thank me. Nobody will." },
                rest = { "Prayers for the dead. I've a long list, and I'm on it." },
            },
            thought = {
                learned = {
                    "Every time the Light mends someone else, it scalds on the way through me. I still do it. Why do I still do it?",
                    "Some days the Light feels like the last thing kept from before. Other days, like the first thing found after.",
                    "Everyone in Lordaeron learned the short prayer at the bedside first. I can still hear whose voice taught it to me. Only the voice.",
                },
                hard = {
                    "The Light goes through me to reach them, and it burns the whole way. It hurts so much. It never gets easier.",
                    "I stand in front so the others don't have to, then patch them up for the next lot. Nobody counts the patching.",
                    "On one knee afterwards, the Light still stinging under the skin, I nearly asked it what the point of me is. I did not wait for an answer.",
                },
                seal = {
                    "The Light comes when I call it, every time. Where was it when Lordaeron called? I set the seal anyway, and I am still angry.",
                },
                level = {
                    "Mending a stranger's cut today, the Light stung less than usual. Or I minded it less. I could not tell which, and did not want to ask.",
                },
                rest = {
                    "Every village in Lordaeron had its chapel. Most of us stopped praying when the plague came and the Light did not stop it. So why am I praying now?",
                    "The evening prayer still has room in it for the family, one name after another. I say the names. Who hears them now?",
                },
                ride = {
                    { "The Deathguard watch my hands when I pass, the way they would watch a Scarlet's. Holy against shadow. Can I blame them?", lands = "Lordaeron" },
                    { "The chapels along these roads stand empty, the pews still in their rows. The living filled them every week. I still know every word.", lands = "Lordaeron" },
                    { "The shrines at the old crossroads are cold. I stop at each one and say the names of the people from that road, the ones I can still remember.", lands = "Lordaeron" },
                    { "Some Lordaeron folk escaped to Theramore. They look at us like monsters. Maybe we are, if we want to make a world where we are welcome.", lands = 1445 },
                },
            },
        },
    },
})

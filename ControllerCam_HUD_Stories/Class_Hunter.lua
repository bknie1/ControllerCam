-- Class_Hunter.lua
-- What a hunter says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
-- The companion may be any beast: no general line says what kind.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("HUNTER") then return end

S.ClassVoice("HUNTER", {
    said = {
        trainer = {
            "Back from the wilds, with a few questions about wind.",
            "Teach me something quiet. The loud ones scare off supper.",
            "My aim drifts left at a distance. Go on, help me fix it.",
            "Something new? Good. The beast's waiting outside and getting bored.",
            "Here again, smelling of the woods. Sorry about that.",
            "Show me. I'll practise on fence posts till it sticks.",
        },
        learned = {
            "Ha. That'll change how I set up a shot.",
            "Got it. The beast and I will try it on something tonight.",
            "Neat. Like a new knot. It'll take a few goes.",
            "That's a good one. Quiet, quick, and over before it's noticed.",
            "Learned. Now the hard part, doing it with cold fingers.",
        },
        boss = {
            "Clean shot, at last. Good work, friend. You held it there.",
            "Down. Count the arrows, then count the cuts.",
            "There. Whatever it was, it won't be eating travellers.",
            "Big quarry. Easy, friend, let it lie.",
        },
        pet = {
            "There you are. Come on, we've a long way yet.",
            "Up you get. I'm sorry about that one, truly.",
            "Come here, then. Let me look you over.",
            "Good to have you back. It was far too quiet without you.",
            "Here, friend. Stay close. It's you and me out here.",
        },
        hard = {
            "Too close. Easy, friend, it's done. It's done.",
            "That went on and on. The arrows can wait.",
            "Still breathing. Both of us? Both of us. Good.",
            "My hands are shaking. Let me sit before I drop the bow.",
            "Near thing. I'll not let one get that close again.",
        },
    },

    thought = {
        trainer = {
            "The hunters' hall smells of tanned hide, feathers and wet animal. A comfortable smell, after the road.",
            "Mounted heads on the walls, each with a story the teachers will tell to anyone who sits still long enough.",
            "A teacher's beast lies by the door and watches everyone with the same calm. Was it taught that patience, or born with it?",
            "Fletching on the bench, half done. Somebody here makes their own arrows and does it beautifully.",
            "The teachers talk about wind and distance the way farmers talk about rain. Every answer starts with it depends.",
            "Every new lesson comes with a reminder to feed the beast. It must be the most repeated advice in the hall.",
            "A map on the wall stuck with pins and burrs, marking where the big beasts were last seen.",
            "Coming in from the wilds, a town feels loud. How do the teachers stand living here?",
        },
        learned = {
            "A new shot that takes the strain out of the arm and puts it in the eye. It will take a hundred tries to trust.",
            "The beast watched the whole lesson as if it was taking notes. Perhaps it was.",
            "Every trick in this craft is old. Somebody worked each one out alone, in the cold, with supper at stake.",
            "The new trap wants setting with bare fingers and a very still breath. The gloves will have to come off.",
            "Reading the land a little better, a track at a time. The ground was always talking. Now some of it makes sense.",
            "Each new skill is one more thing to hold in the head while the bowstring is drawn.",
            "Is it strange to learn a thing for the sake of a companion with four legs, or wings? It feels like learning for two.",
            "The best shots happen between two breaths. Now there is one more way to use that gap.",
        },
        level = {
            "Arrows that used to wobble now fly flat as a thrown stone.",
            "Tracks that were a jumble a while ago read like handwriting now.",
            "The beast and I move as one more often lately. Neither of us had to say anything about it.",
            "Hitting a hare at a good distance no longer feels like luck.",
            "Out in the open the senses stay sharp for longer. Is that practice, or the wild getting into the blood?",
        },
        rest = {
            "The beast curls up nearest the fire and leaves the cold side for me. Fair, I suppose.",
            "Arrows to straighten, a string to wax, a companion to feed. Then sleep.",
            "Skinning knife, whetstone, a few strokes each side. The fire is good light to work by.",
            "Something moves out past the firelight. The beast lifts its head, listens, and lies back down. Good enough.",
            "Supper is whatever came down today, cooked on a stick. The beast gets the best of it, as usual.",
        },
        ride = {
            "The companion keeps pace alongside and never seems to tire. Should it be the one riding?",
            "From the saddle the land opens up. Tracks crossing the road, a hawk above, smoke from somewhere far off.",
            "A long road is good for scouting. The eyes never stop counting what moves.",
            "The quiver rattles at a canter. Every hunter must hate that noise.",
            "Riding past good hunting ground without stopping is harder than it sounds.",
            "The pet trots alongside and stops at every smell. The mount is patient about it. I am less so.",
            "Tracks cross the road here, a deer and something following it. The something was in no hurry.",
            "The bow rides across my back, unstrung for the road. Stringing it takes a breath. Out here that breath is worth keeping in hand.",
            "The birds go quiet ahead. A hawk, or people. Either way my eyes go to the trees.",
            "A good hunter can live off the land. A tired hunter buys bread at the next inn and is glad of it.",
        },
        pet = {
            "The beast comes back as if no time has passed and sniffs every pocket for food.",
            "Every beast tamed was wild once and chose to stay. Does it remember choosing?",
            "It took a hard knock back there. Seeing it up again eases something in the chest.",
            "The first time it came at a call, the whole day changed. It still feels like that, a little.",
            "Two sets of tracks on the road now. Travelling alone is over for a while.",
            "How much of what it does is training and how much is trust? Hard to separate them now.",
            "Its head comes up at a sound too faint to hear. Whatever it was, the beast has decided it is nothing.",
            "Food for the beast comes before food for the hunter. Nobody had to explain that rule twice.",
        },
        hard = {
            "The quiver is nearly empty and the string has cut a line into the fingers. That one took everything.",
            "The beast lies panting, its sides heaving. Neither of us is moving for a while.",
            "It got inside the reach of the bow. Every hunter dreads that moment, and it passed.",
            "How long did that chase go on? The sun has moved a hand's width across the sky.",
            "Arrows to collect, cuts to look at, a companion to check over. First, just breathing.",
            "Back there the ground kept slipping underfoot and the thing kept coming. Hard to stop seeing it.",
            "The hands still hold the shape of the draw. They will loosen in a minute.",
            "Sitting in the grass with the beast leaning in close, waiting for both hearts to slow.",
        },
    },

    races = {
        Dwarf = {
            said = {
                trainer = { "Aye, here again. Mind if I clean the rifle while ye talk?" },
                learned = { "Och, that's a canny trick. Good for bears an' worse." },
                pet = { "There ye are, beastie. Did ye miss me? Course ye did." },
                boss = { "Clean through! That's what a good dwarven barrel's for." },
            },
            thought = {
                trainer = { "Hunters in Ironforge talk powder and shot the way miners talk stone. A rifle here gets oiled more often than its owner eats." },
                learned = { "The bears of Dun Morogh taught generations of dwarves to shoot straight. A trick like this would have saved a few of them some bites." },
                hard = { "Powder smoke still in the nose, ears ringing, hands not yet steady. A cold ale would put all three right." },
                pet = { "A wild beast following a dwarf about like a pet ram. The miners at home would never believe it." },
                ride = { "On a ram the rifle bounces against the back with every step. A dwarf hunter learns the strap trick or gets bruised." },
            },
        },
        NightElf = {
            said = {
                trainer = { "Good evening. Teach me what the Sentinels have not." },
                learned = { "A quiet technique. The forest will not hear it coming." },
                pet = { "Come, friend. The moon is up, and so are we." },
                hard = { "Breathe. Elune saw that, and saw us through it." },
            },
            thought = {
                trainer = { "Night elves hunted these forests long before any human strung a bow. Still, every teacher in Darnassus insists there is more to learn." },
                learned = { "Our archers have drawn bows under the moon for ages. A new technique among so much old practice feels oddly young." },
                pet = { "The Sentinels ride great cats and treat them as kin. Any beast at a night elf's heel is owed the same respect." },
                ride = { "Riding at night with the bow across the knees. In Ashenvale the orcs' axes carry a long way in the dark." },
                rest = { "Elune's light is enough to aim by. The fire is only for the beast, who likes it." },
            },
        },
        Orc = {
            said = {
                trainer = { "Teach me. A hunter who stops learning ends up as supper." },
                learned = { "Good. A cleaner kill. The beasts deserve that much." },
                pet = { "Up, friend. We hunt together, we heal together." },
                boss = { "Down. A worthy hunt. Tonight we eat, and tell it right." },
            },
            thought = {
                trainer = { "Orc hunters train in Orgrimmar's Valley of Honor, by the warriors. The two halls trade insults about who feeds whom." },
                learned = { "The old orcs remember Draenor's beasts as big as hills. Something learned here might have kept a few of its hunters alive." },
                pet = { "Orcs rode wolves on Draenor, long before this world. A beast that follows by choice is something the old clans understood." },
                hard = { "A long, ugly hunt and a long way from the Valley of Honor. The beast is already sniffing about for the next one." },
                ride = { { "Durotar's red rock and thorn go by fast from a wolf's back. The bow bumps along behind, ready.", lands = 1411 } },
            },
        },
        Troll = {
            said = {
                trainer = { "Here again, mon. Da beast an' me be ready for more." },
                learned = { "Heh. Dat be good mojo for a hunter. Quiet mojo." },
                pet = { "Up, little one. Da spirits ain't havin' ya yet." },
                hard = { "Me spirit near jumped out me mouth, mon. Sit a while." },
            },
            thought = {
                trainer = { "The Darkspear came from jungle islands full of things with teeth. Durotar's scorpids must seem almost polite to the old hunters." },
                learned = { "A loa of the hunt is watching somewhere, and every loa wants its share. Is a cut of each kill enough to keep it content?" },
                pet = { "Bats, raptors, great cats. The Darkspear have taken beasts as companions for a long time, and spoken to their spirits first." },
                rest = { "A little of the day's meat goes into the fire before anyone eats. The beast watches it burn with real sorrow." },
            },
        },
        Tauren = {
            said = {
                trainer = { "Hunter Rise feels like home. Teach me, and I will listen well." },
                learned = { "Good. A swift end is a respectful end." },
                pet = { "There you are, old friend. The plains are wide. Walk with me." },
                boss = { "The great beast is down. We give thanks, and take only what we need." },
            },
            thought = {
                trainer = { "The hunters of Hunter Rise teach that every kill is a gift of the Earth Mother. The lesson starts with thanks before it gets to aim." },
                learned = { "Tauren hunted kodo and plainstrider across Mulgore long before there was a Thunder Bluff. A new skill joins a very long line." },
                pet = { "A beast that walks beside a tauren is treated as family. It eats when the family eats." },
                hard = { "The hands are shaking and the strength has gone out of them. A while on the grass, and the Earth Mother gives some back." },
                ride = { { "A kodo's slow pace suits a hunter. There is time to read every track that crosses the road.", lands = "Kalimdor" } },
            },
        },
    },
})

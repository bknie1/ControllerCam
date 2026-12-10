-- Class_Mage.lua
-- What a mage says and thinks because of their calling, in their people's voice (Stories.lua: S.ClassVoice).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.WantsClass("MAGE") then return end

S.ClassVoice("MAGE", {
    said = {
        trainer = {
            "Another page of the craft. Let me read it twice.",
            "Slowly, please. I'd like to keep my eyebrows.",
            "Show me once more, and then let me fail at it alone.",
            "The words are easy. It's the cold behind them I'm learning.",
            "Right. Hands still, mind clear, and nobody stand near the curtains.",
            "I'll practise on a candle first. A small one.",
        },
        learned = {
            "There. It answered. I'd half expected it to sulk.",
            "New words, and they fit the mouth already.",
            "Careful. It's always strongest the first time you mean it.",
            "That one hums in the fingers. I like it.",
            "Learned. Now to find out what it costs.",
        },
        boss = {
            "Burned, frozen and finished. I'd like a sit down.",
            "All that bulk, and no thought behind it.",
            "Down. Somebody check I've still got my sleeves.",
            "Done. My hands are still humming. Give them a moment.",
        },
        hard = {
            "Still here. Not by much. Let me sit.",
            "That went on far too long. My head's ringing.",
            "Nearly. Far too nearly. Water, then quiet.",
            "Nothing left in me. Lucky there was nothing left in it either.",
            "My hands won't stop shaking. Give them a minute.",
        },
    },
    thought = {
        trainer = {
            "Every teacher of the craft starts with the danger and leaves the trick for last. Did any of them learn it in that order?",
            "Books, chalk dust and a smell of scorched paper. Every school of magic seems to smell the same.",
            "The teacher made it look like breathing. Some days it still feels like lifting a cart.",
            "There are apprentices in the corner already better at this. How early did they start?",
            "A new working, written out in a hand that slants hard to the left. Whose notes were these first?",
            "The old teacher watches the hands and never the face. Is it the hands that give a mistake away?",
            "Each visit the lessons get shorter and the warnings get longer.",
            "Somebody here once got this wrong badly enough for it to become a rule. Nobody mentions who.",
        },
        learned = {
            "The new working sits in the head like a tune half learned. It will need saying a hundred times before it belongs here.",
            "Magic is supposed to be study and nothing else. So why does it feel as if the craft is getting to know me back?",
            "A little more of the world will bend when asked now. That ought to feel better than it does.",
            "Fire, frost, or the raw stuff in between. Which was this one made from? It is hard to tell from the inside.",
            "New words to keep in mind, and to keep from saying in my sleep.",
            "It will be clumsy for a week, then easy, then dull. Every working goes that way.",
            "Learning it took an afternoon. Learning when to leave it alone will take longer.",
            "The teachers keep careful books of who learned what. Who reads them?",
        },
        level = {
            "The workings come quicker now, and they leave less of a headache behind.",
            "A fireball used to need the whole breath. Now it needs half. Where did the other half go?",
            "Fewer singed sleeves this month than last. Nobody hands out ribbons for that, but it counts.",
            "The pull of the craft is stronger than it was. So is the grip on it. Which grew first?",
            "Once a working went wrong all at once. Now there is time to feel it slipping and catch it.",
        },
        rest = {
            "A fire lit with a word and kept going with sticks. The sticks feel more honest.",
            "Conjured bread again. It fills the belly and tastes of the idea of bread.",
            "The head goes on working after the hands stop. Tonight it keeps turning over one word of one working.",
            "Wood smoke and quiet. Nothing here needs to be frozen, burned or turned into anything.",
            "Sooner or later every mage lights the camp fire the quick way. The quick way never smells as good.",
        },
        ride = {
            "The teachers can fold a road shut and step across it. This road, for now, gets ridden the long way.",
            "A long ride is a good place to go over a working in the head without setting anything alight.",
            "Farmers in the fields stop and stare at the robes. What do they think is in the saddlebags?",
            "The mount does not trust anyone who smells of frost. Fair enough.",
            "Hours of road and nothing to study but the clouds. The mind seems to like it.",
            "Teleporting home is quick. Going anywhere else still takes a mount and an afternoon. The masters never mention that part.",
            "Conjured water tastes of nothing at all. After a day on the road, nothing is exactly right.",
            "Reading in the saddle works at a walk and is foolish at a canter. Two spoiled pages taught me that.",
            "The wind keeps trying to throw the robes over the mount's head. Whoever cut these robes never sat on anything that moved.",
            "A spell to warm the hands would be easy. Using it for that feels like cheating, so the hands stay cold.",
        },
        hard = {
            "The hands are still cold from the last working. They will warm up. They always do, in the end.",
            "For a moment the words would not come. Only air, and the thing still coming. Remember that feeling.",
            "Too close. Somewhere in the middle the thinking stopped and only the drill was left. Good thing it was drilled.",
            "That went on so long the head is as empty as a scraped pot. Sit. Breathe. Count to something.",
            "Every teacher warns about pulling more than the body can carry. Now it is clear what they meant.",
            "A smell of scorched cloth, and some of it is mine. Where?",
            "Still standing. Somewhere a teacher would be listing the mistakes. They can wait until morning.",
            "A long fight wrings the craft out of a person like washing. It comes back slowly.",
        },
    },
    races = {
        Human = {
            said = {
                trainer = { "Light keep my fingers. That's all I ask of a lesson." },
                boss = { "Back home they think a wizard's all beard and starlight. Ought to see this." },
                hard = { "By the Light, that was too close for any wizard's liking." },
                ride = { "The hem's a disgrace. No laundress in the kingdom could save it." },
            },
            thought = {
                trainer = { "The towers of the Mage Quarter are violet and a little smug. The rest of Stormwind looks at them the way a village looks at the miller." },
                learned = { "The village thinks wizards are born strange. Nobody told them it is mostly reading by candlelight until the eyes ache." },
                level = { "Dalaran trained the kingdoms' mages for generations, and now it sits ruined under a violet dome. Where will the next ones learn?" },
                rest = { "Turning a brute into a sheep is the first trick the village asks about, and the last thing they would want done near their own flock." },
                hard = { "At the cathedral they would say the Light saw that through. A mage is taught to thank the drill. Is there room for both tonight?" },
            },
        },
        Gnome = {
            said = {
                trainer = { "Excellent, new formulae. Has anyone measured the blast radius?" },
                learned = { "Works! First try! Well, third. Nobody saw the first two." },
                boss = { "Frozen solid, then cracked. Textbook, more or less." },
                hard = { "Note for later. Don't do that again. Underline it." },
            },
            thought = {
                trainer = { "Since Gnomeregan, gnome teachers hold their lessons in a dwarven city. Somebody ought to send the dwarves a thank-you note. Several." },
                learned = { "Arcane work is engineering with the spanners taken away. The principles hold. The results are harder to sweep up." },
                level = { "The heat of a fireball climbs in neat steps as the caster improves. Somebody should chart it. Possibly me." },
                rest = { "Conjured water has nothing dissolved in it at all. Utterly pure, utterly tasteless, and very interesting under a lens." },
                hard = { "Plenty of gnomes left Gnomeregan with the walls coming down behind them. Panic did not help anyone then either." },
            },
        },
        Troll = {
            said = {
                trainer = { "Teach me slow, mon. Dis magic bite harder dan any hex." },
                learned = { "Hoo! Cold in me fingers now. Da islands never had dis." },
                boss = { "Froze it, burned it, an' still it took its time fallin'." },
                hard = { "Too close, mon. Me tusks still be rattlin'." },
            },
            thought = {
                trainer = { "The witch doctors in Sen'jin raise an eyebrow at a troll who learns from books. The loa never needed a book. Do they mind one?" },
                learned = { "A loa wants something back for every favour. The arcane never asks for anything. Is that a mercy, or the most dangerous thing about it?" },
                level = { "The old troll empires had magic of their own long before the elves came. Does any of it still sleep in the blood, under the new learning?" },
                rest = { "At home the fire gets a pinch of food first. Does a fire lit with a word want the same, or is it only light with no hunger in it?" },
                hard = { "Troll bones knit quickly. The nerves are slower. Sit here until the hands stop dancing." },
            },
        },
        Scourge = {
            said = {
                trainer = { "Another lesson. The dead do have their evenings free." },
                learned = { "A new working. I'd say I felt a thrill, but let's be honest." },
                boss = { "Frozen stiff. I'd sympathise, but I've no warmth to lend." },
                hard = { "That nearly ended me. Again. I do hate repeating myself." },
            },
            thought = {
                trainer = { "Kel'Thuzad studied in Dalaran's finest halls before he founded the cult that spread the plague. Nobody in the Magic Quarter brings him up at lessons." },
                learned = { "The living fret that magic will burn them out. One worry fewer, then. What does the craft take from someone with nothing left to burn?" },
                level = { "The craft keeps improving with practice, even in dead hands. The apothecaries would love to know why. They are not going to be told." },
                rest = { "Conjured bread, eaten by someone who can barely taste it. Neither side of the arrangement is complaining." },
                hard = { "Close. Whatever keeps these bones upright held on. What happens the day it does not can wait for a less tiring evening." },
            },
        },
    },
})

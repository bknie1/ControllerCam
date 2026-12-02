-- Chatter_Horde.lua
-- What other passengers say on a zeppelin, a boat or the tram, overheard (Stories.lua: S.Chatter).
-- (How these lines are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Horde") then return end

S.Chatter("Horde", {
    -- ANY OF THE HORDE ----------------------------------------------------------------------------------
    { id = "creaking", who = { "A young orc, gripping the rail", "An old troll" },
      "Is it meant to creak like that? Every board on this thing is creaking.",
      "Dat one by ya hand been creakin' since my first ride. I'd miss it now.",
      "How many rides is that?",
      "Enough dat I sleep through 'em. Let go o' da rail, ya makin' da rest of us nervous." },

    { id = "salt_price", who = { "A tauren with a sack of hides", "A Forsaken trader" },
      "Salt costs twice what it did in the spring. Twice. I asked three sellers in the Drag.",
      "Quillboar took two caravans on the Barrens road this month. The ones that got through hired more guards.",
      "Then my mother will have to eat her meat less salty. She will tell me about it all winter." },

    { id = "charms", who = { "An orc on leave", "A troll on leave" },
      "Three seasons at Hammerfall, and my mother still writes as if I live at the end of her street.",
      "Mine send a charm wit' every letter. Feathers, teeth, a little bag o' somethin'. I rattle when I walk now.",
      "Do any of them work?",
      "Well, I'm sittin' here on my way home. You tell me." },

    { id = "far_below", who = { "A troll fisherwoman", "A tauren, very still" }, at = "boat",
      "Ya gone a funny colour under all dat fur, big one.",
      "The Earth Mother is a long way under this boat, and she will not hold still.",
      "Watch da coast, not da water. An' if dat fail, use da side da wind be blowin' away from." },

    { id = "no_lips", who = { "An orc child", "Her mother", "A Forsaken by the rail" },
      "Mama, that one has no lips.",
      "Then he can't tell you off for staring. I can, and I'm about to.",
      "Let her look. It's the most attention I've had all week." },

    { id = "old_pikes", who = { "A grey-tusked orc", "A Forsaken veteran" },
      "You have a soldier's way of standing. Whose army?",
      "Lordaeron's. Third rank of pikes in the Second War, when we were all still breathing.",
      "Then I think we have met, you and I, somewhere in the Hillsbrad hills.",
      "Very likely. You've aged better than I have, though I'll admit I had a disadvantage." },

    { id = "splintertree", who = { "A grunt with a new axe", "A tauren healer" },
      "Splintertree Post. Six weeks cutting timber in Ashenvale, with the elves shooting at us from every tree.",
      "I am bound for the same post. Someone has to pull the arrows out.",
      "Then I'll try to bring you the easy ones." },

    { id = "fog_and_sun", who = { "A Forsaken in a wide hat", "An orc trader" }, at = "zeppelin",
      "Durotar again. I'll be cracked like an old saddle before I reach the gate of Orgrimmar.",
      "And I'll be wet through the moment we come down in your fog. Every time.",
      "Then we'll pass on the way back, and you can tell me how dry you stayed." },

    { id = "kingsblood", who = { "A Forsaken runner", "A troll herb-seller" },
      "Any kingsblood in that bag, by chance? The apothecaries are asking for it by the cartload.",
      "Got some. Price went up da moment ya said apothecaries, mon.",
      "Fair. I'd have done the same, back when I had a stall of my own." },

    { id = "bloodsail", who = { "An orc with a sea chest", "A Forsaken fisherman" }, at = "boat",
      "Do the Bloodsail pirates ever come after this boat?",
      "This one? The goblins pay somebody, I expect. It's the little fishing boats off Booty Bay they go after.",
      "Then I'm glad I sold my rod in Ratchet to pay for the inn." },

    { id = "hens", who = { "An orc with a crate of hens", "A Forsaken beside him" },
      "Sorry about the noise. They don't like the height.",
      "Where are you taking a crate of hens, if I may ask?",
      "A farmer outside Brill bought them. One of yours. He says nothing lays up there any more.",
      "Nothing much does. Keep a cloth over them in the fog and they'll think it's night and hush." },

    { id = "loa_ask", who = { "A Windshaper", "A troll" },
      "Do you have spirits of the wind here? Who looks after them?",
      "Got all kinds o' spirits, mon, an' da loa besides. Dey look after demselves, mostly.",
      "And when they help you, what do you give back?",
      "Whatever dey ask. An' it never be da thing ya were plannin' to give." },

    { id = "red_cord", who = { "A flustered orc", "A tauren carter" }, at = "zeppelin",
      "Has anyone seen a brown bag with a red cord? It was by this post when we left the tower.",
      "Brown, with a red cord. There are four of those on the deck. One is mine.",
      "Mine has a boar's tusk tied to the cord.",
      "Then it is under the troll asleep by the rail. I would wait for him to wake on his own." },

    { id = "tarren_mill", who = { "A Forsaken deathguard", "A young troll recruit" },
      "Tarren Mill. You'll like it. The apothecaries feed you, and Southshore is close enough to shout at.",
      "Shout at? I thought we were gonna be fightin' dem.",
      "Mostly we shout. Now and then somebody's cart gets burned. Bring a coat, it rains every afternoon." },

    { id = "named_after", who = { "A troll mother", "An orc mother" },
      "What ya name ya boy, den?",
      "Durkan, for his grandfather. My father did not live to see him.",
      "Mine named for da shaman who birthed her. Now da shaman expect a gift every year.",
      "Then I chose well. My father never asked anyone for anything." },

    { id = "fell_once", who = { "A tauren first-timer", "A troll" }, at = "zeppelin",
      "A carter at the Crossroads told me one of these fell into the sea once.",
      "Dat carter also tell ya he wrestled a kodo? Me, I been ridin' dese since dey put up da towers.",
      "And none of them has ever fallen?",
      "None I been on, mon. Dat's da only kind I can speak for." },

    { id = "pepper", who = { "A Forsaken", "A troll with a cookpot" },
      "Is that stew? Tell me what's in it. I can't smell much any more.",
      "Boar, yams, a little pepper from home. Ya want some?",
      "No. I only wanted to know. Go on, describe the pepper.",
      "Hot. Like it bite ya, den say sorry. Dat do?" },

    { id = "my_cloak", who = { "An orc", "A tauren taking up two places" },
      "You are sitting on my cloak.",
      "I am sorry. I am sitting on most things on this deck.",
      "Keep it, then. It's warmer under you than it ever was on me." },

    { id = "scarlet_road", who = { "An orc sergeant", "A Forsaken from Brill" },
      "Is it true the Scarlet Crusade burns anyone it catches on the road to their monastery?",
      "Anyone dead, certainly. They're less strict with the living. Those they only hang.",
      "And you live next door to them?",
      "We were there first. Most of us were born there." },

    { id = "the_gull", who = { "An orc looking over the side", "A Forsaken" }, at = "zeppelin",
      "There's a gull that's followed us since the coast. It hasn't flapped once.",
      "It's riding the air off the bag. Clever bird. Or a dead one, and very patient.",
      "Don't say that. Not up here.",
      "Sorry. A clever bird, then. We'll call it clever." },

    -- ORCS ----------------------------------------------------------------------------------------------
    { id = "camps", who = { "A young orc", "An older orc" }, race = "Orc",
      "My father never speaks of the camps. You were in one, weren't you?",
      "One below Durnholde, then another in the hills. I don't speak of them either.",
      "Then what do you speak of?",
      "Rain, mostly. In the camps we hated it. Now I like the sound of it on a roof I chose." },

    { id = "cleft", who = { "A grey orc", "An orc in a new robe" }, race = "Orc",
      "That robe has the cut they wear in the Cleft of Shadow.",
      "I study there. Somebody has to understand the fel, so it never takes us again.",
      "My clan understood it very well once. Look where it put us.",
      "That's why I'm going." },

    { id = "gromgol_son", who = { "An orc father", "An orc mother" }, race = "Orc", at = "zeppelin",
      "He wrote that Grom'gol is hot, wet and full of things that bite. That is all he wrote.",
      "Then he is alive and still bad at letters. I'll take that.",
      "We could have waited for him to come home.",
      "I've waited at enough gates. This time I'll go and look." },

    { id = "air_spirits", who = { "An orc shaman", "A peon with a sack" }, race = "Orc",
      "The air spirits are restless up here. They don't care for the noise.",
      "Neither do I. Nobody asked me either.",
      "Then keep your grumbling down. They hear it, and they're in a mood already.",
      "They've had an earful from me since Durotar, then. I'll say sorry when we land." },

    -- TROLLS --------------------------------------------------------------------------------------------
    { id = "echo_isles", who = { "A troll grandmother", "Her grandson" }, race = "Troll",
      "When we get to Sen'jin, ya don't go down to da shore after dark. Ya hear me?",
      "Because of Zalazane out on da isles?",
      "Because of Zalazane, an' because I say so. Da second one be more dangerous." },

    { id = "jungle_home", who = { "A young Darkspear", "An old Darkspear" }, race = "Troll", at = "zeppelin",
      "Grom'gol. My grandmother's grandmother came from dose jungles.",
      "An' da bigger tribes chased her out. Don't go lookin' for her village, mon. Somebody else live in it now.",
      "I just want to see da trees she talked about.",
      "Dat ya can do. Dey still standin'. Watch for tigers under 'em." },

    { id = "no_whistling", who = { "A cross troll", "A troll who was whistling" }, race = "Troll", at = "boat",
      "Stop dat whistlin', mon. Ya want da sea loa thinkin' we callin' it?",
      "Maybe I do. We could use some wind. Dis boat be crawlin'.",
      "Last fella I saw call da wind on a boat got all of it at once. Hum if ya got to make noise." },

    { id = "raptor_teeth", who = { "A young troll with a pouch", "A troll witch doctor" }, race = "Troll",
      "I got forty raptor teeth from da Barrens. How many charms dat make?",
      "Depend. Ya pull 'em yaself, or buy 'em off some orc?",
      "Bought 'em. Dat bad?",
      "Den ya got forty teeth, mon. A charm want some of ya sweat in it." },

    -- TAUREN --------------------------------------------------------------------------------------------
    { id = "pipe", who = { "An old tauren", "A tauren woman beside him" }, race = "Tauren", at = "zeppelin",
      "A little peacebloom settles the stomach. Pass me a coal from somewhere.",
      "Under the bag, grandfather? The goblin by the engine is already watching your hands.",
      "Then I will hold the pipe and think about it. That settles the stomach almost as well." },

    { id = "the_walk", who = { "A tauren calf", "Her mother" }, race = "Tauren",
      "Mother, is this faster than the walk to Mulgore?",
      "Much faster. On the walk the centaur followed us for days, and I carried you.",
      "I don't remember it.",
      "Good. Remember the orc who carried our water, then. He never told us his name." },

    { id = "grimtotem", who = { "A tauren hunter", "A tauren trader" }, race = "Tauren",
      "The Grimtotem turned a caravan back at the Thousand Needles lifts again. It was bound for Freewind.",
      "My aunt's husband is Grimtotem. We set a place for him at every feast. He has never come.",
      "And still you set it?",
      "Every feast. My aunt eats his share, so nothing goes to waste." },

    { id = "undercity_herbs", who = { "A young tauren herbalist", "An old tauren" }, race = "Tauren",
      "I have never been under the ground. Do they truly live beneath their old city?",
      "They do. Speak softly, keep your horns low, and do not stare at the canals.",
      "And if they stare at me?",
      "They will. You are very large and very alive. Smile, and sell them your herbs." },

    -- FORSAKEN ------------------------------------------------------------------------------------------
    { id = "former_lives", who = { "A Forsaken with a ledger", "A Forsaken with one glove" }, race = "Scourge",
      "I collected the king's taxes in Tirisfal, before. You?",
      "Farmed in Tirisfal, before. Paid you, I expect.",
      "Then you'll be glad to hear nobody's collecting now.",
      "I'd be glad of a great many things, if I still had the knack." },

    { id = "salt_stitches", who = { "A Forsaken with stitched arms", "A tauren next to him" }, race = "Scourge", at = "boat",
      "Salt spray. It gets in the stitches, and I'll be itching all the way to Booty Bay.",
      "I have a salve I use on hides. I do not know if it is right for you.",
      "It's been tried on worse than me. Go on, then. Mind the left elbow, it comes off." },

    { id = "heat_ahead", who = { "A Forsaken bound for Grom'gol", "A Forsaken going home" }, race = "Scourge", at = "zeppelin",
      "Six weeks of jungle heat. I've packed salt, lime and a great deal of clean cloth.",
      "Take more lime. A friend of mine went down last summer and came back noticeably lighter.",
      "Lighter how, exactly?",
      "In every way you're imagining, and one you aren't." },

    { id = "on_leave", who = { "An orc grunt", "A Forsaken deathguard" }, race = "Scourge",
      "Leave at last? Where are you going?",
      "I've been wondering. My village is ash, and everyone I knew is dead or worse.",
      "Come to Orgrimmar, then. My sister cooks for twelve.",
      "I don't eat much. I'll come and watch her do it, if she won't mind." },

    -- WINDSHAPERS ---------------------------------------------------------------------------------------
    { id = "who_to_thank", who = { "A Windshaper", "Another Windshaper" }, race = "Windshaper", at = "zeppelin",
      "Something holds this whole ship up in the air. Who do we thank for it?",
      "The goblins, I suppose. I asked one.",
      "And what did the goblin want back?",
      "Coin, and for me to stop asking. I gave him both." },

    { id = "mulgore_first", who = { "A Windshaper", "A tauren" }, race = "Windshaper",
      "Your people were the first we met in this land, in Mulgore. I have not thanked you properly.",
      "You thanked me at the lift in Thunder Bluff, and at the well, and twice at breakfast.",
      "Then I am still a few short." },

    { id = "stormapples", who = { "A homesick Windshaper", "A Windshaper eating" }, race = "Windshaper",
      "Nothing here tastes like a stormapple from Windfield Orchard. Nothing.",
      "Try this. The orcs pick it off a cactus in Durotar. Mind the spines.",
      "It tastes like sand that wanted to be a pear.",
      "You've eaten half of it. Give the rest back if you didn't like it." },

    { id = "the_sea", who = { "A Windshaper at the rail", "A troll fisherman" }, race = "Windshaper", at = "boat",
      "At home the wind came from every side. Here it comes off all this water and tastes of salt.",
      "Ya get used to it. Or ya get sick. Usually one, den da other.",
      "Does the sea have spirits who answer when you call?",
      "Plenty. Dey answer when dey want, an' dey keep whatever ya drop." },
})

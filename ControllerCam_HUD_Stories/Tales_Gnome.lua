-- Tales_Gnome.lua
-- What an ordinary gnome of Tinker Town grew up hearing: the city that was lost, and the workshop stories.
-- (How these are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
-- An id never changes once written: it is how the game remembers that a tale was told.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Gnome") then return end

S.Shelf("Gnome", {
    { id = "troggs", title = "What Came Up from Below", at = 1426,
      "Every gnome child in Tinker Town is told this before they are told much else. Our city went deep into the mountain, floor under floor, and nobody had ever asked what lay beneath the lowest one.",
      "Troggs lay beneath it. Squat, strong, thick-skinned things with no interest in talking. They broke through into the bottom halls, and where there had been one tunnel full of them there were soon twenty.",
      "Gnomes had built for convenience, not for war: wide corridors, good lighting, a lift to every floor. The elders say it flatly. We had made the city very easy to get around in.",
      ask = "What should a people who build downwards know about the ground before they start?" },

    { id = "broom", title = "The Broom That Would Not Stop",
      "There is a tale told to apprentices about a tinker who was sick of sweeping up, and built a broom to do it for her. It was to clear the floor of anything loose and push it out of the door.",
      "It worked perfectly. By morning it had cleared the swarf, the offcuts, the tools, a stool, two benches and the apprentice's lunch, and was pushing at the anvil. She had not told it what a floor was for.",
      ask = "How do you tell a machine where the job stops?" },

    { id = "alone", title = "We Told No One",
      "The dwarves tell this part better than we do, because they are still a little hurt by it. When the troggs came, Gnomeregan sent no word to Ironforge. Not a messenger, not a note.",
      "There was a reason, they say. The whole world was at war just then, with the dead marching in the north and demons behind them. Our allies had sent their soldiers. It seemed wrong to add to their list.",
      "And gnomes are used to mending their own faults. A problem inside your own machine is yours. So the city fought in its tunnels, hall by hall, and assumed it would have something better to report soon.",
      "By the time anyone outside heard how bad it was, the survivors were already on the road. The dwarves opened their gates and asked only one question, which was why nobody had said.",
      ask = "At what point does handling a thing yourself turn into hiding it?" },

    { id = "firstbang", title = "The First One",
      "Back home they say you are not truly an apprentice until something you built has gone off in your face. Nobody arranges it. It simply happens, to everyone, usually within the first season.",
      "The custom is that the whole workshop stops, somebody checks the apprentice for missing parts, and the scorched patch of bench is left unrepaired with the date scratched beside it. Some benches are mostly dates.",
      ask = "Why would a people mark the day something went wrong?" },

    { id = "vents", title = "The Vents", at = 1426,
      "Nobody in Tinker Town tells this for pleasure, but everybody can. The troggs had the lower city and were climbing. Every plan had been tried, and each had cost another floor.",
      "Deep in Gnomeregan were sealed tanks, where the waste of the great machines was kept. It gave off something that cannot be seen or smelled, and that kills. Engineers handled it with long tools and great respect.",
      "The proposal was simple. Pull back, open the vents, and let that poison fill the halls the troggs held. It would do in an hour what the defenders could not do in weeks. The sums were checked. They looked sound.",
      "As it is told, the High Tinker gave the order and the vents were opened. Troggs died. So did gnomes, more of them than troggs, in halls that were meant to be empty and were not, or were empty and did not stay sealed.",
      "The troggs that were left kept coming, and the poison did not drain away. So the city was given up, to an enemy from below and a remedy from within. Gnomes are exact about which of the two cost more.",
      ask = "How do you check a calculation when the thing being counted is your own people?" },

    { id = "variable", title = "One Variable Too Many",
      "Every gnomish workshop has its version of this. A tinker had an engine that would not run smoothly. One evening, tired, she changed the fuel mix and the nozzle together, and it ran like silk.",
      "She never found out which change had done it. Undoing either one made it rough again. Making both changes to a second engine did nothing at all, which ought not to have been possible.",
      "She sold the first as it stood, and they say it ran for the rest of her life. The moral told to apprentices is to change one thing at a time. The moral they take away is that it worked.",
      ask = "Is a result you cannot explain worth less than one you can?" },

    { id = "adviser", title = "The Adviser",
      "This is rumour, and gnomes mark it as rumour, which is more than they do for most things. The plan to open the vents came from one of the High Tinker's own advisers. Thermaplugg is the name that gets said.",
      "He was a senior engineer, the sort whose sums nobody checks twice. Some say he made a terrible mistake. Others say he knew what the vents would do and wanted the city emptied, and even that he had let the troggs in.",
      "What few dispute is where he is said to be now: down in Gnomeregan still, among the machines and the gnomes who never left, calling the place his own. A ruin is a strange thing to want to rule.",
      ask = "Which would be worse to learn: that it was a mistake, or that it was a plan?" },

    { id = "quiet", title = "The Quiet Hour", at = 1455,
      "The dwarves of Ironforge, the story goes, asked their guests for one thing only: an hour of quiet in the evening. The gnomes agreed at once and formed a committee to see it was done properly.",
      "The committee built a machine to measure noise and sound a warning whenever the limit was passed. It had a very good siren. The dwarves withdrew the request, and say they have slept better since.",
      ask = "When does solving a problem become a larger problem than the one you began with?" },

    { id = "hightinker", title = "The High Tinker", at = 1455,
      "Humans ask who the High Tinker's father was, and gnomes have to explain that it does not matter. Gelbin Mekkatorque was not born to the post. He was picked for it, as the best engineer anyone could point to.",
      "They say half the machines a visitor notices first are his designs or grew out of them, the mechanostrider among them. I cannot vouch for the list. Every gnome adds something to it in the telling.",
      "He was High Tinker when the troggs came, and it was his order, the old ones say, that opened the vents. He has never pretended otherwise. He did not hide behind the adviser, or the sums, or the war.",
      "He keeps a plain office in Tinker Town now and works as late as anyone. Nobody has asked him to step down. Gnomes choose a leader for ability, and ability, they seem to think, includes knowing exactly what you did.",
      ask = "Why would a people keep the leader whose order cost them their city?" },

    { id = "pet", title = "The Clockwork Squirrel",
      "A story for children, though the grown ones listen: a tinker with no time for a pet built herself one, a squirrel of brass and springs that ran about the bench and sat up when it was spoken to.",
      "She made it too well. It began hiding things, as squirrels do. Not nuts: bolts, washers, the small screws that hold spectacles together. They turned up behind skirting and under floorboards for years.",
      "It had to be wound every morning, and the story says she never once forgot. Asked why she did not fit a longer spring, she said that the winding was the part that made it a pet.",
      ask = "What is the difference between looking after a machine and caring for it?" },

    { id = "lepers", title = "The Ones at the Gate", at = 1426,
      "Dwarven patrols warn travellers about the leper gnomes west of Kharanos, and any gnome listening goes quiet. Those are not monsters that came from somewhere else. They are the ones who did not get out.",
      "The poison did not kill everyone it reached. Some it left alive and changed: sick, green-skinned, raving, sure that every visitor is an invader or a thief. They guard the doors of a city that is killing them.",
      "At least one tinker near Kharanos is said to be testing a cure, and to have been at it some time. Meanwhile the lepers go for anyone who comes close, gnomes included. They do not seem to know the difference.",
      ask = "If a cure were found, what would they remember of the time before it?" },

    { id = "patent", title = "The Two Corkscrews",
      "Gnomes keep careful records of who invented what, and that is where the quarrels start. The best known, as I heard it, was between two tinkers who each filed a self-turning corkscrew in the same week.",
      "Each swore the other had looked over a shoulder. The drawings were laid side by side before a panel, which argued about them for a season. Friends chose sides. A wedding was nearly called off.",
      "Then somebody noticed that the two designs turned in opposite directions. One opened a bottle. The other could only close it. Both claims were allowed, and the pair have not spoken since, out of habit.",
      ask = "When two people have the same idea at once, whom does it belong to?" },

    { id = "walk", title = "The Walk to Ironforge", at = 1426,
      "The old hands tell it without raising their voices. When the order came to leave, nothing in the city could be relied on to run and there was no time to fetch much. People took what was within reach and went up.",
      "Outside was Dun Morogh in the snow. Gnomes had lived inside a mountain, in steady warmth, in workshop clothes. The road to Ironforge is not long for a dwarf. It was long that day.",
      "They say nobody talked much, and that those with tools in their pockets kept touching them to be sure. Somebody had brought a lamp. Somebody had brought a half-built clock. A good many had brought nothing at all.",
      "The dwarves saw them from the gate, a line of small figures in the snow. By the time the first arrived there were blankets, hot stew, and a great many dwarves asking what in the world had happened.",
      ask = "What does a person reach for when there is time to take only one thing?" },

    { id = "ale", title = "Improving the Ale", at = 1426,
      "Told in Kharanos, usually by dwarves: a gnome once studied the brewing there for a month and came back with a list of improvements. Shorter boiling, sealed vats, a gauge on everything.",
      "The brewers heard her out and handed her a mug of the old recipe. She drank it, looked at her list for some time and folded it away. Asked later, she said only that some processes are already within tolerance.",
      ask = "How can you tell when a thing has been improved as far as it will go?" },

    { id = "roll", title = "Calling the Roll",
      "The story goes that on the first night in Ironforge somebody found paper and began writing down who had arrived, workshop by workshop, because gnomes cannot face a thing until it has been listed.",
      "Some workshops answered in full. Some answered with one voice, or none, and the clerk left a space and moved on. They say the list was kept, and that nobody has wanted to hear it read aloud.",
      ask = "What is a list for, when everyone already knows what it will say?" },

    { id = "tinkertown", title = "Tinker Town", at = 1455,
      "Ask a dwarf and Tinker Town was a quiet corner of Ironforge that nobody was using much. Ask a gnome and it was a cave with poor ventilation. Both agree on what came next, which was pipes.",
      "Within a season there were workshops, steam, lamps and a steady ticking that carries two halls away. It was put together from what the dwarves could spare and whatever could be made on the spot.",
      "Nobody has ever called it a new city. Gnomes say Tinker Town, the way one names a camp. It has everything a home needs but the intention to stay, and it has been without that longer than anyone planned.",
      ask = "How long can a place be temporary before it has to be called something else?" },

    { id = "enlarger", title = "The World Enlarger",
      "They tell of a gnome who was tired of looking up, and set out to build a ray that would make him taller. He tried it on himself, as gnomes will, before reading his own figures a second time.",
      "He came out of it the height of a teacup. Being a gnome, he did not call that a failure. He wrote it up as a device for making the rest of the world larger, and the name has stuck to it ever since.",
      ask = "How much of success is deciding afterwards what you were trying to do?" },

    { id = "hosts", title = "What the Dwarves Never Said", at = 1455,
      "By every account the dwarves gave the gnomes room in Ironforge without being asked twice. No rent was named and no term was set. Dwarves are careful with stone and with coin, so gnomes noticed.",
      "Nor have they ever said how long is too long. Gnomes have tested this as they test everything, by small steady increases in noise. The dwarves' patience has not found its limit yet, or is too polite to show it.",
      ask = "What does a guest owe a host who refuses to keep count?" },

    { id = "tram", title = "The Deeprun Tram", at = 1455,
      "Tram mechanics tell this to anyone who sits still. Ironforge and Stormwind are allies with a range of mountains between them. On the surface that is days of road and a pass. Gnomes considered it a design fault.",
      "So a tunnel was driven straight through, to gnomish plans and with a great deal of dwarven digging, and track laid in it. The carriages run by themselves, with no beast and no driver in sight, and are very seldom late.",
      "One stretch is said to pass under water, behind glass. Passengers see fish, weed and now and then something large that looks back. Mechanics say the glass is what people ask about most. What they watch is the seals.",
      "It is the one great gnomish work that anybody can still ride. That is not lost on the gnomes who keep it running. They oil it more often than it needs.",
      ask = "What does it mean to a people to have one thing left that works exactly as designed?" },

    { id = "lever", title = "The Unmarked Lever",
      "In any workshop old enough, gnomes say, there is one lever with no label. Whoever fitted it has moved on, the drawings are lost, and it is connected to something behind the wall.",
      "The rule is that nobody pulls it and nobody takes it out. New apprentices are shown it on the first day. The clever ones ask what it does. The ones who go far ask who makes sure it stays off.",
      ask = "What would you do with a lever that nobody alive can explain?" },

    { id = "flyers", title = "The Flying Machines",
      "Old engineers will tell you, at length, that gnomes went to the Second War before most humans knew there were gnomes. The dwarves joined the Alliance against the Horde, and the gnomes came with them and brought their notebooks.",
      "What they built was the flying machine: a seat, an engine, a turning blade overhead and very little else. It carried no weapon worth the name. It went up, looked, and came back to say where the enemy was.",
      "The pilots were volunteers, the story goes, and cheerful about it. The machines shook, leaked and sometimes simply stopped. A gnome could see half a kingdom from up there, provided nothing important fell off.",
      "Generals do not put scouts in their histories, so humans mostly remember the knights and the mages. Gnomes remember that somebody had to find the enemy first, and that it was done from a chair bolted to an engine.",
      ask = "Who is remembered after a war: those who struck the blow, or those who showed where to aim?" },

    { id = "goggles", title = "Why the Goggles Stay On",
      "Outsiders ask why a gnome engineer wears goggles at supper, at weddings and half the night. The answer usually given is that you never know. The honest answer is that every gnome knows somebody who took them off.",
      "There is a tale of one who lifted hers for a moment to rub her eyes, in a perfectly quiet workshop, with nothing running. That is always how the tale goes. The quiet is the part that should have warned her.",
      ask = "Which habits are only habits, and which are a lesson somebody else already paid for?" },

    { id = "submarines", title = "Under the Water",
      "Fewer people know that gnomes also went to sea in the Second War, and went under it. The story is that they designed boats which could sink on purpose and rise again, to hunt the Horde's ships from below.",
      "The crews sat in the dark inside an iron shell, listening for hulls overhead. Nobody tells it as an adventure. They tell it as a problem in air, pressure and nerve, solved well enough to be sent out again.",
      ask = "What sort of person volunteers to be sealed inside a machine of their own people's design?" },

    { id = "sold", title = "Bought Back",
      "A cautionary tale, and gnomes tell it against themselves. A tinker showed a new pocket lamp at a fair in a goblin port, very pleased with it, and answered every question a friendly goblin asked.",
      "A season later she saw the same lamp on a goblin's stall, at half the price she had meant to charge. Thinner casing, cheaper wick, her own idea. She bought one to see what had been changed.",
      "It leaked and it singed her sleeve. It was also, she had to admit, lighter, and it had a clip she had not thought of. The story says she kept the clip and has never forgiven the rest.",
      ask = "Is an idea still yours after somebody else has made it worse and sold it better?" },

    { id = "goblins", title = "The Other Engineers",
      "No gnome can tell this fairly, so take it as one side. There are two peoples in the world who build machines for the love of it. One of them tests, measures and writes it all down. The other is goblins.",
      "A goblin builds a thing to sell by tomorrow. If it works twice, that is once more than the customer paid for. Their devices are fast, cheap and loud, and carry more explosive than the job could possibly need.",
      "In the Second War, the old engineers say, the Horde had goblin airships and goblin sappers while gnomes built for the Alliance. So the rivalry has been shot at. That gives it a certain depth.",
      "And yet a gnome will cross a room to look inside a goblin engine, and by every report the reverse is true. Each side says the other got lucky. Each side has, privately, copied a valve or two.",
      ask = "Is a rival who keeps you honest worth more than a friend who agrees with you?" },

    { id = "spares", title = "The Jar of Spare Parts",
      "Every repair leaves one part over. Gnomes hold this as a law of nature and keep a jar for the leftovers. The tale is of a tinker whose jar filled up, so she built a machine out of nothing else.",
      "It ran. It ticked, turned a small wheel and now and then rang a bell. Nobody, its maker least of all, could say what it was for. She kept it on a shelf, and visitors liked it better than her proper work.",
      ask = "Does a machine need a purpose to be worth building?" },

    { id = "strider", title = "Mechanostriders",
      "Dwarves ride rams and humans ride horses, and gnomes looked at both and saw a great deal of animal for very little rider. The story they tell is that somebody drew two legs, a seat and an engine, and stopped there.",
      "A mechanostrider walks like a tall bird. It does not eat, bolt or bite, and it will stand in the snow all night without complaint. It does want oil, spare pins and a rider who listens to it.",
      "Other peoples find them funny until they see one keep pace with a horse. Gnomes do not mind the laughing. A mount that can be mended with a spanner is, to them, simply the more sensible animal.",
      ask = "Is a mount that cannot be afraid better, or only different?" },

    { id = "left", title = "What Was on the Bench",
      "They say that when the alarm went in Gnomeregan it was an ordinary working day, and that this is the hardest part to explain to anyone who is not a gnome.",
      "On benches all over the city there was work half done. A casing with three screws in and the fourth lying beside it. A drawing weighted down with a mug. A spring under tension, clamped, waiting for a hand.",
      "Everyone meant to be back within the hour. That is what an alarm means: stop, go out, come back, carry on. So nothing was put away. Tools were set down the way one sets them down to pick up again.",
      "The old ones in Tinker Town can still say exactly what they were in the middle of. Not the grand projects. The small job, the one with the fourth screw. It is odd, what stays unfinished in the mind.",
      ask = "Which unfinished thing would stay with you longest, the great one or the small one?" },

    { id = "flats", title = "The Racers of the Flats", at = 1441,
      "Any gnome who cares about engines has heard of the Shimmering Flats: a dry salt bed at the bottom of the Thousand Needles, flat in every direction, where a machine can be opened right up with nothing to hit.",
      "Gnomes keep a racing crew out there and so do goblins, camped either side of one track. They build cars around rockets and run them against each other, and each crew says the other one cheats.",
      "The gnomish car, as it is told at home, is tuned a hair at a time and logged after every run. The goblin car gets a bigger rocket. Travellers report that both go extremely fast, and that bits of each lie scattered across the salt.",
      "Nothing rides on it but pride and a few wagers. That may be why they care so much. It is the one argument between gnome and goblin that gets settled in plain view, several times a day.",
      ask = "What is a race for, when both sides will only go home and build something faster?" },

    { id = "rats", title = "The Rats in the Tunnel",
      "Mechanics on the Deeprun Tram will tell you the track never gave them trouble. The rats did. A warm, dry tunnel with crumbs at both ends: no engineer had thought to design against that.",
      "Traps were tried, and clever ones. What worked in the end, they say, was a gnome with a flute, who plays while the rats follow. Nobody can explain it, and several papers have been written trying.",
      ask = "Why does the simple answer so often embarrass the clever one?" },

    { id = "merit", title = "How Gnomes Choose",
      "Something gnomes explain to dwarves and humans over and over: nobody among us inherits a title. A gnome leads a workshop, or the whole people, because others looked at their work and judged it the best.",
      "It is not a gentle system. Work is examined, argued over and sometimes taken to pieces in front of its maker. But nobody can say a leader got there by an accident of birth, and nobody has to wait for anyone to die.",
      "Humans point out that it gave the gnomes the adviser who cost them a city. Gnomes answer that it also gave them the High Tinker who has held them together since. Neither has ever persuaded the other.",
      ask = "Is being the best at the work the same as being fit to lead those who do it?" },

    { id = "pulls", title = "What Pulls It", at = 1453,
      "At the Stormwind end of the tram, I am told, every new passenger asks the same thing: what pulls it? Humans look for the horse. Failing a horse, they suspect a wizard.",
      "The gnomes on the platform used to explain it properly, with diagrams. These days, the story goes, they keep three answers ready, all different and all false, and enjoy seeing which one a passenger prefers.",
      ask = "Does it matter how a thing works, to those who only need it to arrive?" },

    { id = "uldaman", title = "Where Troggs Come From", at = 1418,
      "A dwarf of the Explorers' League told it to a table of gnomes, and nobody touched their drink. Out in the Badlands the League has been digging into an old buried vault, the work of the titans, as dwarves call them.",
      "They found troggs in it. Shut in, by his account, a very long time ago, as if whoever built the place had wanted them kept there. The digging let some out. He said it quickly and looked at his boots.",
      "Whether those are kin to what came up under Gnomeregan, nobody can say. The dwarves do not think the tunnels join. But gnomes have begun asking, wherever anyone digs, what exactly is being let out.",
      ask = "If something was sealed away on purpose, who is supposed to remember why?" },

    { id = "transporter", title = "Nearly There", at = 1446,
      "In Gadgetzan they talk about a gnomish device that will carry a person across half the world in a blink. You step on at one end and step off in the desert, and pass through nowhere in between.",
      "By the gnomes' own report it works nearly every time. It is the other times that get talked about: travellers arriving very high up, or on fire, or, the goblins swear, as somebody slightly different.",
      "The inventors call these edge cases and say they are in hand. Goblins have a rival device of their own, bound for a different town, and call it safer. Nobody who has tried both will say which is worse.",
      ask = "How often does a thing have to work before you would step onto it?" },

    { id = "cards", title = "The Cards",
      "Gnomes did not keep all their knowledge in books. The mechanics say much of it was punched into cards, row on row of small holes, and fed to machines that could read a stack while a clerk was finding his spectacles.",
      "The cards held plans, measurements, test results, who had tried what and how it had failed. Hardly any were carried out. Cards are heavy in bulk, and at the time there were people to carry instead.",
      "So a great part of gnomish engineering is still down there, in the machines, in the poison. Tinkers in Ironforge are glad of any card brought out. Each one is a page from a library nobody can visit.",
      ask = "How much of what a people knows is written nowhere but in the place they had to leave?" },

    { id = "committee", title = "The Colour of the Warning",
      "Gnomes do most things by committee, and the old joke is about the one that met to choose a colour for the sign on a dangerous boiler. Red was proposed. Somebody pointed out that red was already used for hot.",
      "Yellow meant caution, which was not strong enough. Orange was said to be merely red and yellow failing to agree. The minutes ran to a great many pages. The boiler, meanwhile, went on being dangerous.",
      "It blew up during the ninth meeting. Nobody was hurt, since the whole workshop was at the committee. This is told either as a warning about committees or as proof that they save lives.",
      ask = "How long should a thing be discussed before somebody simply does it?" },

    { id = "running", title = "Still Running", at = 1426,
      "People who have been near the doors say the worst of it is the noise. Gnomeregan is not silent. Somewhere inside, gears still turn and lamps still burn, and the alarm machines still go their rounds.",
      "Nobody told them to stop. They were built to keep a city in order, and they are keeping it, for troggs and lepers and whoever sits at the top of it now. A well-made machine does not ask whom it is working for.",
      ask = "Whose fault is it when a machine goes on doing exactly what it was built to do?" },

    { id = "piece", title = "The Proving Piece",
      "As gnomes tell it, an apprentice becomes a tinker by building one thing alone and showing it to the workshop. It need not be large. It must do exactly one job, and do it without fault.",
      "People talk for years about the good ones. A lock with no keyhole. A music box that never played the same tune twice. A device, they say, that did nothing but boil one egg, perfectly, at any height above the sea.",
      "The makers of grand pieces are mostly forgotten. The egg is remembered. Old tinkers say that is the whole lesson: anyone can make a thing complicated, and it takes real skill to stop.",
      ask = "Why is it harder to make a thing do one job well than to make it do ten badly?" },

    { id = "plans", title = "A Plan Each",
      "It is said that every gnome in Tinker Town has a plan for taking the city back, and that no two of the plans agree. Some begin with the troggs, some with the poison, and at least one with a very large fan.",
      "They are argued over at supper, redrawn and put away again. Nobody mocks them. A plan is how a gnome keeps hold of a thing. The day they stop being drawn would worry people a good deal more.",
      ask = "Is a plan that is never used still doing some kind of work?" },

    { id = "clock", title = "The Stopped Watch",
      "They tell of a clockmaker who walked out of Gnomeregan with one pocket watch, and found in Ironforge that it had stopped at the minute the alarm sounded. A knock, most likely. An easy repair.",
      "She mended every other clock in Tinker Town and would not open that one. People say a gnome who leaves a thing broken on purpose is either very ill or keeping a record. Nobody thought she was ill.",
      ask = "Is there anything you would rather keep broken than mend?" },

    { id = "cousins", title = "Neighbours under the Mountain",
      "Dwarves and gnomes have shared these mountains for longer than either keeps count, the dwarves digging and the gnomes improving whatever the dwarves dug with. Neither remembers a quarrel worth the name.",
      "Dwarves call gnomes their little cousins. Nobody has proved any kinship, and the gnomes have stopped objecting. A cousin, as dwarves use the word, is somebody you grumble about and would go to war for.",
      ask = "What makes two peoples family, if it is not blood?" },

    { id = "plough", title = "The Snow Plough", at = 1426,
      "Dwarves in Dun Morogh still laugh about the gnome who built a steam plough to keep the Ironforge road clear. It threw the snow aside in a great arc and went along at a fair trot, all by itself.",
      "It cleared the road as far as Kharanos, then the inn's front step, a market stall and a very surprised ram, and was last seen making for the hills. Its maker noted that steering would feature in the second model.",
      ask = "Which should come first when building something: making it go, or making it stop?" },

    { id = "glow", title = "What Cannot Be Seen",
      "Apprentices are taught this early now. The great engines of Gnomeregan left a waste behind them, and the waste gave off a kind of unseen heat that went through cloth, skin and thin metal alike.",
      "It was kept in sealed tanks, checked on a schedule and counted as one more thing that was under control. The lesson the teachers draw is short: under control is a measurement, and it has to be taken again every day.",
      ask = "What else is sitting in a sealed tank somewhere, being called safe?" },

    { id = "model", title = "The Model on the Table", at = 1455,
      "I heard of a tinker in Ironforge who began building a model of Gnomeregan from memory. Only the floor she had lived on, to begin with: card, wire and a little brass, on a table by her door.",
      "Neighbours stopped to look, and then to correct. That corridor bent the other way. There were four lifts there, not three. One by one they brought pieces of their own, and the table had to be made longer.",
      "They argue over it as gnomes argue over any drawing. Two households have not agreed about a staircase since it began. But the model is said to grow more exact each season, as memories are checked against each other.",
      "Nobody says what it is for. A model is a plan, and a plan is for building or for finding the way. It might be either. Somebody dusts it each morning. Nobody has been seen doing it.",
      ask = "When many people remember one place differently, which version is the true one?" },

    { id = "notebook", title = "Borrowed Pages",
      "A gnome's notebook is private, but paper ran short that first winter in Ironforge. The story goes that tinkers who had saved their books began lending the blank pages at the back to those who had saved nothing.",
      "So there are notebooks in Tinker Town with a dozen hands in them: one gnome's gear ratios, then a stranger's sums, then a child's drawing of a lift. Their owners say the borrowed pages are the ones they would save first now.",
      ask = "What becomes more valuable for having been shared out?" },

    { id = "city", title = "A City That Moved", at = 1426,
      "The young ones who do not remember it have it described to them at bedtime. Gnomeregan was inside a mountain, and all of it moved: lifts between the floors, great gears turning in the walls, a machine for nearly every chore.",
      "There was a Hall of Gears and a Tinkers' Court, and dormitories where, the tellers say, the lamps were never quite put out. It was never dark and never cold. They always mention that it smelled of warm oil.",
      "The children ask whether it was better than Ironforge, and the old ones are careful. Ironforge is a fine city, they say. It is only that every doorway in Gnomeregan was the right height.",
      ask = "What is it about a home that cannot be built again somewhere else?" },

    { id = "stool", title = "The Tall World",
      "Gnomes abroad carry a folding stool, or wish they had. Counters, door latches and bank windows are all set by people who never had to think about it. The tale is of one who grew tired of asking for help.",
      "She built boots that rose on springs. They worked, and she saw over her first shop counter with great satisfaction. Then she walked into a beam she had passed safely under all her life. She sells the stools now.",
      ask = "Is it better to change yourself to fit the world, or to carry what you need to meet it as you are?" },

    { id = "nightshift", title = "Walking the Line",
      "When the tram is quiet at night, they say, the mechanics walk the tunnel with lamps. End to end, tapping the rail, looking at every joint. It takes hours, and there is nothing to hear but water and their own boots.",
      "The young ones tell stories on the way to keep their spirits up: lights where no lamp is, a carriage heard on a track that is switched off. The old hands let them. It keeps them looking carefully.",
      "Nothing has ever been found that a spanner could not put right. The mechanics say the walk is not about faults in any case. A thing that many people trust ought to be looked at, slowly, by somebody who knows it.",
      ask = "Who walks the line for the things you rely on without thinking?" },

    { id = "fault", title = "Dividing the Fault",
      "Sit long enough in a Tinker Town workshop and the argument comes round, quietly. Who lost the city? The troggs, says one. The adviser, says another. Everyone who thought it could never happen, says a third.",
      "The High Tinker settled it for himself long ago, they say: the order was his, so the fault is his, and he will not hear it shared out. Gnomes respect that. Most of them keep a share of it anyway.",
      ask = "Can one person carry the blame for something a whole people built?" },

    { id = "wager", title = "A Cold Start", at = 1452,
      "A trader swore he saw this in Everlook. A gnome and a goblin, each with an engine on a sledge, had a wager on whose would start first on a morning cold enough to split iron.",
      "The gnome had lagged hers in felt and warmed the oil overnight. The goblin poured something from a tin into his, stood well back and threw a match. His started first. Hers started second, and was still there afterwards.",
      "They argued until noon about what had been wagered, starting or running. The trader left before it was settled. He said the two of them were by then sharing a pot of tea, and still shouting.",
      ask = "Who wins: the one who is first, or the one who is still going?" },
})

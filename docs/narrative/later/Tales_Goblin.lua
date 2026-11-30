-- Tales_Goblin.lua
-- Trade gossip and tall stories, as goblins pass them over a counter: the cartels and the ports of the old world
-- in broad outline, and small tales of unnamed goblins. Nothing here says where this game's goblins stand in the
-- world or where the teller came from.
-- (How these are written: docs/narrative/WRITING.md. Checked by docs/narrative/check_voice.py.)
-- An id never changes once written: it is how the game remembers that a tale was told.
local ns = ControllerCamHUD.ns
local S = ns.Stories
if not S.Wants("Goblin") then return end

S.Shelf("Goblin", {
    { id = "open_ports", title = "Anyone with Coin",
      "Every goblin can recite the four ports like a price list: Ratchet on the Barrens coast, Booty Bay at the foot of the jungle, Gadgetzan in the desert, Everlook up in the snow. Steamwheedle towns, all of them.",
      "The rule in each is the one rule. Anyone with coin may walk in, buy, sell, drink and sleep, whatever banner they marched under on the road. The quarrel waits outside the gate with the mounts.",
      "Outsiders take it for a principle, and it is nothing so costly. Traders explain it as plain sums: a port that picks a side has just sent half of its customers down the coast to somebody else.",
      "So an elf and an orc can be found haggling over the same crate, each certain the goblin behind it is secretly on their side. The goblin, I am told, is on the side of the crate.",
      ask = "If a town welcomes everyone for the sake of their coin, is the welcome worth any less?" },

    { id = "clause", title = "One Clause Too Many",
      "There is a story every apprentice trader gets told, about a goblin who wrote the perfect contract. Forty clauses, and each one tilted a little his way. The other party signed without reading. He was very pleased.",
      "He had added one clause too many. Somewhere near the end, to be thorough, he had written that if any single term proved unfair, the whole agreement was to be read in the other party's favour.",
      "A clerk found it within the week. The tale says he spent the rest of his working life honouring that contract to the letter, and was never again seen to write anything longer than a receipt.",
      ask = "When is a deal finished: when the other side signs it, or when you stop adding to it?" },

    { id = "sappers", title = "Paid in Advance",
      "The sappers of the old wars are a story goblins tell with a certain pride and from a certain distance. A sapper carried a keg of powder up to a wall, under fire, and set it off. The wall came down. So, as a rule, did he.",
      "Traders say the sappers were always paid before the job, for reasons anyone can work out, and that the pay was very good. What nobody can tell me is who they meant to spend it on, or why there was never a shortage of them.",
      ask = "What would somebody have to be offered, or be trying to prove, to pick up that keg?" },

    { id = "warranty", title = "The Lifetime Warranty",
      "A tinker in one of the ports, the story goes, sold a pump with a lifetime warranty stamped on the casing. It broke within the month, as pumps do, and the buyer brought it back with the casing held up like a writ.",
      "The tinker read the stamp aloud, slowly. Good for the lifetime of the pump. The pump had plainly died, so the warranty was over, and he was sorry for the buyer's loss. He is said to have sold him a second pump on the same terms.",
      ask = "Whose lifetime did the buyer think it meant, and why did he never ask?" },

    { id = "princes", title = "The Trade Princes",
      "Ask any goblin trader who is in charge and you get the same answer with a shrug: the trade princes. Each runs a cartel, the story goes, with its own ships, its own fighters and its own way of counting.",
      "How many princes there are depends on who is telling it and what they are selling. Most traders have never laid eyes on one. They know a prince the way a sailor knows a deep current: by which way everything is pulled.",
      "The name heard in every port is Steamwheedle, the cartel whose towns stand open to all comers. Port gossip says no one becomes a trade prince by being liked. Beyond that, the tellers start contradicting each other.",
      ask = "How much would you need to know about whoever is at the top, so long as the ports stay open?" },

    { id = "rocket", title = "The Rocket That Worked Once",
      "Tinkers pass this one around. A goblin built a rocket in a shed: nothing special, by her own account, a tube and a fuse and whatever powder was on the shelf. She lit it for a few neighbours one evening.",
      "It went straight up, perfectly, and out of sight. No wobble, no bang. It simply left. Nobody there had seen a rocket do that before. Several, it is said, took their hats off.",
      "She never managed it again. She built the same rocket a hundred ways, and each one spun, burst or fell over. She had not written down the mixture. Why would she? It was only whatever was on the shelf.",
      "The tale ends with her selling tickets to hear about the first one, and living well on it. Nobody has ever reported that rocket coming down.",
      ask = "Which is worth more: the thing that worked once, or knowing why it did?" },

    { id = "ledger", title = "The Mother's Ledger",
      "Goblins tell of a mother who kept a ledger from the day her son was born. Every meal, every pair of boots outgrown, every broken window, entered with the date and the cost. He found it when he came of age, with his name on the cover.",
      "He was hurt, the tale says, until he turned to the last page. She had added it all up, written the total, and under it: “Paid in full. He made me laugh.” Some tellers make the total enormous. All of them say he kept the book.",
      ask = "What would be written on the last page, if somebody had kept a ledger on you?" },

    { id = "venture", title = "The Outfit with the Bad Name",
      "No port goblin tells a Venture Company story without first making it clear he has never worked for them. They are the outfit that mines, logs and drills wherever there is something to take, and asks nobody.",
      "Their saws are in the Stonetalon hills, their diggings in the Stranglethorn jungle, and they sank a mine in the tauren's own valley. Wherever they go, the people who live there end up hating goblins in general.",
      "That is the real complaint in the ports. A cheat, traders say, at least leaves the customer alive to be cheated again. The Company uses a place up and moves on, and every other goblin inherits the welcome.",
      ask = "Is taking everything at once bad business, or only business with no next year in it?" },

    { id = "debt", title = "Collected at the Wedding",
      "Collectors call this the finest piece of timing in their trade. A goblin owed money all along one coast and had not been found at home in a year. Then word got round that he was to be married.",
      "The collector arrived as a guest, with a gift. He waited through the vows and the first toast. At the second he rose, praised the groom's generosity before both families, and named the exact sum he was sure the groom was about to repay.",
      "It was paid before the cake, in full, out of the wedding gifts. The tale adds that the collector stayed for the dancing, and that the bride later hired him. She is said to have admired the way he waited for the second toast.",
      ask = "Is there a wrong moment to ask for what you are honestly owed?" },

    { id = "bruisers", title = "What a Bruiser Costs",
      "Every Steamwheedle port keeps bruisers, as any visitor learns: big-armed goblins posted at each corner, with nets at their belts. They have one job. Whoever strikes first inside the town is flattened, and nobody asks what flag he carried.",
      "A bruiser cannot be bribed, traders will tell you, and then they explain why. It is not virtue. The port pays him more to be fair than any one visitor could pay him to look away, and the port checks.",
      ask = "If fairness has to be paid for, who should be paying, and how much is enough?" },

    { id = "honest", title = "The Honest Deal",
      "They tell of a goblin who decided, for one sale only, to deal straight. No reason is given. He had a sound wagon, he asked what it was worth, and he told the buyer about the one loose board.",
      "The buyer grew suspicious at once. A goblin naming a fair price? He had the axles checked, then the wheels, then the paint in case it was hiding something. Everything was as described. This alarmed him more.",
      "Word spread that there was a wagon with a catch so clever nobody could find it. People came to look for it. They crawled underneath. One offered good money just to be told what the trick was.",
      "He could not sell that wagon at any price, the story goes. In the end he doubled what he was asking, swore it had belonged to a prince, and it went the same day. The buyer was delighted to have seen through him.",
      ask = "What does it say about a market when the truth is the one thing nobody will buy?" },

    { id = "airships", title = "Airships for Hire",
      "Goblins put the first airships over a battlefield, or so every goblin will tell you, and they were never anyone's navy. In the old wars a zeppelin could be hired like a cart: so much for the trip, more if shot at.",
      "It is a wooden hull hung under a bag of gas with an engine to push it. No armour to speak of. What it sold was the view: a commander who can see over the hill will pay nearly anything.",
      "The old soldiers' stories have them drifting above the fighting, spotting and ferrying, with the crew leaning over the rail to shout the terms. Whether the crews were brave or only well paid is not recorded.",
      "The work is tamer now. Goblin crews run airships on fixed routes for the orcs, between a tower outside Orgrimmar, another in Tirisfal and a camp in the Stranglethorn jungle. A timetable, a fare, and hardly anyone shooting.",
      ask = "What would you pay to see over the next hill, and what would you do with what you saw?" },

    { id = "queue", title = "The Queue",
      "The story goes that a goblin with nothing to sell stood outside a shut door one morning and waited. Somebody asked what the queue was for. He said he could not tell them, but he was not giving up his place.",
      "By noon the line went round the corner. He sold his place at the front for a fat purse and walked off. Tellers disagree about what happened when the door opened. In one version it was a cupboard, and the brooms sold out.",
      ask = "What have you waited for only because other people were waiting?" },

    { id = "tall", title = "The Tall Goblin",
      "Somewhere, the tale never says where, there was a goblin who was tall. Not tall for a goblin. Tall enough to look a dwarf in the hat. Other goblins travelled to see him and came away thoughtful.",
      "He could have had any post he wanted. Cartels offered to put him at the front of every negotiation, simply to stand there. The idea was that the other side would wonder what else goblins had been keeping back.",
      "The story says he turned them down and kept a small shop with ordinary shelves, and that he stooped. Asked why, he said he had spent his whole life watching people talk to his height, and wanted to meet one who talked to him.",
      ask = "If you could be made the size everyone respects, what would you lose by it?" },

    { id = "water", title = "The Price of Water", at = 1446,
      "Gadgetzan's water company is the envy of every goblin who ever sold anything. It found the one thing in a desert that nobody can refuse, sank wells for it, and put a counter in front.",
      "The company's own people say the price is fair, and point at the dunes: go and dig your own. Few do. Lately the talk is that desert bandits have seized wells out in the sand, and that the company will pay anyone who takes them back.",
      "A trader from there gave me the part that interests goblins. The bandits cannot drink all that water. They hold it for the same reason the company does. The quarrel is over who gets to stand behind the counter.",
      ask = "Is there a fair price for something nobody can go without?" },

    { id = "dud", title = "The Dud in the Square",
      "There is supposed to be a goblin town with a bomb in the middle of its square. A big one, half sunk in the cobbles, nose down. It fell off a cart, or out of the sky, depending on the teller, and did not go off.",
      "Nobody would move it. Every tinker who looked agreed that it ought to have exploded and could give no reason why it had not, which is not the same as saying it will not. So the town went on around it.",
      "Rents on the square fell to nearly nothing, and the bold moved in. Now the best shops in town face the bomb, the story goes, and their owners polish it on feast days. Property further off, where it is safe, has never been worth much.",
      ask = "How long does a danger have to sit quietly before people start calling it a landmark?" },

    { id = "advance", title = "The Customer Who Paid First",
      "Behind the counters they talk about a stranger who walked into a goblin's shop, ordered a clock, and paid the whole price before a single gear was cut. No haggling. He said he would be back when it was ready and left no name.",
      "The goblin had never been trusted like that and did not know what to do with it. He built the best clock of his life, the tale goes, and has it in the window still, wound every morning. Nobody has come for it, and he will not sell it twice.",
      ask = "Why would being trusted completely be harder to cheat than being watched?" },

    { id = "neutral", title = "The Losing Side Doesn't Pay",
      "The way old traders tell it, goblins were not always so careful to stand in the middle. In the old wars cartels took contracts with armies: airships, sappers, powder, whatever was wanted. Good money, while it lasted.",
      "Then a customer lost its war. A beaten army does not settle its account, and the winners remember who sold to the other side. The story goes that a great many invoices went unpaid that year.",
      "So neutrality, they say, was never a change of heart. It was a correction to the books. Sell to both, favour neither, and whoever wins still owes you money and has no grudge to go with it.",
      ask = "Is someone who sells to both sides of a war keeping out of it, or deeper in than anyone?" },

    { id = "mine_twice", title = "The Mine Sold Twice",
      "Two goblins went partners in a copper mine, as the story is told at card tables. One had the nerve and the other had the handwriting. The mine was poor. The deeds, by all accounts, were beautiful.",
      "The one with the handwriting sold the whole mine to a buyer from the coast, in secret, for a good price. Then, because the first sale had gone so smoothly, he sold it again to a buyer from inland.",
      "Both buyers arrived on the same morning with the same deed. The partner with the nerve met them at the shaft, looked at the two papers, and understood several things at once. He is supposed to have asked them to wait.",
      "What he did next is why the story is told. He sold each of them half, at the full price, as “a rare joint venture”, and took a manager's wage besides. His partner was found two ports away and made to pay for the paperwork.",
      ask = "Which partner was the cheat: the one who sold it twice, or the one who made that sound like a favour?" },

    { id = "shredders", title = "A Saw with a Seat", at = 1442,
      "A goblin in the lumber trade once explained shredders to me as if I were buying one. A walking iron frame, taller than an ogre, with a great saw where a hand should be and a seat inside for one small driver.",
      "In the last of the old wars they were hired out to anyone with timber to cut, he said, and armies need a great deal of timber. The selling point never changed: one goblin in a shredder fells what a whole crew of big folk can.",
      ask = "Does the driver of a machine like that feel bigger, or only better hidden?" },

    { id = "partner", title = "The Silent Partner",
      "A trader who works alone, they say in the ports, should invent a partner. The tale is of one who did: a senior partner, never seen, very strict, away on business at all times.",
      "It worked wonderfully. He could never lower a price, because his partner would not hear of it. He could not give credit: partner's rule. When a deal went sour, he was as upset as the customer about that stubborn old skinflint.",
      "The trouble came when he grew rich. People wanted to meet the brains of the firm. Offers arrived addressed to the partner, better ones than he was getting. The story leaves him writing polite refusals in a second handwriting.",
      ask = "What would you get away with, if you had somebody else to blame it on?" },

    { id = "feud", title = "The Feud off the Cape", at = 1434,
      "Booty Bay tells this one against itself. The town was never fussy about where a cargo came from, and it keeps a pirate fleet on friendly terms to this day: the Blackwater Raiders, who dock there and pay their way.",
      "The Bloodsail Buccaneers are the other firm. Red sails, the same waters, and a fixed idea that the bay ought to be theirs. They have been after it for as long as anyone on the docks can remember.",
      "Dockside opinion is that hatred has little to do with it. Two crews want one harbour, and a harbour cannot be split. Each calls the other pirates. Only one of them, traders point out, is paying mooring fees.",
      ask = "When two crews do the same trade in the same water, what is it that makes one of them the outlaws?" },

    { id = "volunteer", title = "The Volunteer",
      "When a goblin inventor is ready to show a new machine, the custom is to gather a crowd and ask for a volunteer. The custom among the crowd is to take one step backwards, all together, as if it had been rehearsed.",
      "The story is of an apprentice who was looking at his boots at the wrong moment. The crowd stepped back and there he stood, alone, a pace ahead of everyone. The inventor thanked him warmly and strapped him in.",
      "What the machine was changes with the teller: a flying harness, a spring-loaded ladder, a device for crossing rivers at speed. In every version it worked, and he climbed out famous. He spent years explaining that he had not meant it.",
      ask = "How much of anyone's daring is only not having stepped back in time?" },

    { id = "safe", title = "The Unbreakable Safe",
      "A locksmith's story. A goblin built a safe that could not be cracked, blown or carried off, and to prove it he set it in the square and invited every thief on the coast to try. For a week they tried. Picks broke. Powder only blackened the door.",
      "He sold a great many safes on the strength of it. It was some time before anyone asked what was inside the one in the square. The only key, they say, which he had locked in for safekeeping on the first morning. It is in there yet.",
      ask = "What use is a thing that keeps everyone out, its owner included?" },

    { id = "racers", title = "Sponsors on the Salt", at = 1441,
      "Everyone has heard that goblins and gnomes race rocket cars on the salt flats below the Thousand Needles. What traders talk about is the bill. A racer burns through fuel, parts and drivers, and wins nothing but the right to say so.",
      "So the goblin crew goes round the ports looking for sponsors, the story goes: somebody rich who will pay for the next engine to have a name painted on the winner. The gnomes, I hear, fund theirs out of sheer curiosity.",
      "Each side accuses the other of copying its plans. Pit talk has it that drawings do go missing on the flats, usually just after some loud distraction, and that nobody leaves a set unguarded twice.",
      ask = "If a stolen design wins the race, whose victory is it?" },

    { id = "price_war", title = "Two Shops",
      "In a port I will not name, because the tellers never do, two shops faced each other across a narrow street and sold the same goods. One cut its prices. The next morning the other had cut lower.",
      "It went on for a season. Signs got bigger, prices got smaller, the owners shouted insults over the heads of the shoppers. The whole town came to buy, each customer sure of getting the better of two fools at each other's throats.",
      "Then somebody noticed that both shops shut at the same hour, and that only one goblin was ever seen walking home. Both had been his from the start. The prices, it turned out, had begun high enough to fall for a year.",
      ask = "Would the bargain have been any worse for the customers if they had known?" },

    { id = "undermine", title = "A Name They Drop",
      "Sit in a port tavern long enough and some trader will let the word fall: Undermine. As in, “my contact in Undermine”, or “that is not how they do it in Undermine”. Then a pause, to see who is impressed.",
      "I have never heard one of them go on to say anything about the place. Where it lies, what it looks like, whether they have set foot there: nothing. It is a name used like a seal on a letter, and I notice that it works.",
      ask = "How much of a reputation is the place itself, and how much is the pause after the name?" },

    { id = "tonic", title = "The Tonic That Worked",
      "Pedlars tell this one quietly. A goblin sold a cure-all from the back of a cart: river water, a little pepper, something to turn it brown. He knew exactly what it cured, which was his shortage of coin.",
      "In one village a sick woman drank a bottle and got up the next day. Nobody knows why. The village bought every bottle he had and sent riders after him for more, with real money and real hope.",
      "The tale has him do what no pedlar does: he went back. He stayed a season, mixing the same brown water and keeping a tally of who it helped. The tally showed nothing he could bottle. He stopped calling it a cure-all, and it sold worse under an honest name.",
      ask = "If a cheat's medicine truly heals one person, what does he owe the next one who asks for it?" },

    { id = "boots", title = "Thick Soles",
      "The cobblers' version of getting rich goes like this. A goblin invented the thick-soled boot: a finger's width of extra height, hidden in the heel, and nobody the wiser. He sold the first pairs dear, to goblins with rivals to face.",
      "They worked so well that every goblin in the port bought a pair. Then everyone was a finger taller and nobody had gained anything. He brought out a thicker sole. The story does not say where it stopped, only that the doorways in that port were later raised.",
      ask = "What is an advantage worth once everyone around you has paid for the same one?" },

    { id = "engineering", title = "Goblin Make, Gnomish Make",
      "There are two schools of engineering in the world, and any tinker in any port will tell you which one is wrong. Gnomes and goblins build from the same brass and the same powder and agree on nothing else.",
      "A gnome builds a device, tests it, improves it, tests the improvement, and writes a manual. By the time it reaches a customer it does exactly one clever thing, most of the time, with a small label about the rest of the time.",
      "A goblin builds it bigger, puts a fuse in it and sells it that afternoon. Bombs, mines, mortars, rockets strapped to boots: if it leaves a crater, the goblin school has a version. Testing is what the first buyer is for.",
      "The gnomes call that reckless. The goblins call the gnomes cowards with notebooks, who test a thing a hundred times because they cannot bear to be seen getting it wrong once.",
      "The part neither side enjoys: gnomish gadgets misfire too, and goblin ones often work first time. Engineers who have tried both makes say the real difference is only in what each will admit to beforehand.",
      ask = "Would you sooner buy from the maker who tested everything, or the one who has to stand next to it when it is lit?" },

    { id = "handshake", title = "The Handshake",
      "Count your fingers after shaking a goblin's hand, the saying goes, and goblins say it too. Which makes this story an odd one: two traders who did business for a lifetime on a handshake and never wrote down a word.",
      "Neither ever cheated the other. Nobody understood it. Asked, each gave the same answer separately: he was sure the other was planning something enormous and wanted to be standing close when it came. Both died solvent, still waiting.",
      ask = "Can two people keep faith for the wrong reasons, and does the reason matter if they keep it?" },

    { id = "ogre_wages", title = "The Ogre's Wages",
      "Ogres are the cheapest muscle going, any foreman will tell you: they lift anything, fear nothing and cannot count their wages. This tale is about a foreman who thought he had found the cheapest ogre of all.",
      "This one asked for no coin. It wanted feeding, and it would work all day for that. The foreman signed at once. He had not asked how much an ogre eats, or noticed that this ogre had two heads and that the second was doing the bargaining.",
      "By the end of the month the ogre had eaten the mules, the stores and most of the profit, all strictly within the terms. The foreman tried to dismiss it. The second head pointed out the notice period.",
      ask = "Who had really been underestimating whom?" },

    { id = "contest", title = "What a Contest Is For", at = 1434,
      "By dockside account, the fishing contest on the Stranglethorn coast is run out of Booty Bay, and people come from everywhere to stand in the surf after one particular fish. Most of them think the point is the prize.",
      "A dockside trader put it another way. Count the anglers, he said. Each one buys bait, line, a bed, supper and several drinks, win or lose. There is one prize. The town has never yet lost money on a contest it judges itself.",
      ask = "Who comes out ahead: the one angler who wins, or whoever sold hooks to all the rest?" },

    { id = "refund", title = "The Only Refund",
      "They say there is a shop in one of the ports with a single coin nailed to the wall behind the counter. Not the first coin the owner earned. The only one she ever gave back.",
      "The customer had been right, the goods had been wrong, and for one weak moment she admitted it. She nailed the coin up afterwards, the story goes, as a warning to herself. Her apprentices say they have caught her straightening it.",
      ask = "What would it take for you to nail one of your own mistakes where you had to look at it?" },

    { id = "auction", title = "The Auction Room",
      "Traders like to say the most peaceful rooms in the world are the auction houses of the goblin ports. Peaceful is not the word anyone would choose who has heard the bidding, but nobody bleeds.",
      "The trick is that goods have no flag. An orc's spare axe goes on the block and a dwarf buys it. Elven cloth ends up on a troll. Neither ever meets the other. The goblin in the middle meets both and takes a cut of each sale.",
      "It is said that things cross in those rooms that could cross nowhere else, between peoples who have sworn to sell each other nothing. Nobody has broken an oath. They only sold to a goblin, who happened to sell it on.",
      ask = "If two enemies trade through a go-between and never know it, have they dealt with each other?" },

    { id = "labels", title = "The Name on the Crate",
      "Dockhands tell of a dealer in machine parts who kept two stencils in his warehouse. One said GOBLIN MADE. The other said GNOMISH MADE. The crates all came from the same workshop, and he would not say whose.",
      "Buyers who wanted power took the goblin crates and boasted of the kick. Buyers who wanted safety took the gnomish ones and praised the workmanship. Complaints were rare, and when one came he would sigh and blame the other school.",
      "The story goes that a gnome and a goblin engineer each bought a crate, compared the parts on a tavern table, and worked it out. They did not expose him. They bought the stencils, and neither has been seen at a workbench since.",
      ask = "How much of what you trust in a thing is the thing, and how much is the name painted on it?" },

    { id = "masons", title = "The Unpaid Masons", at = 1453,
      "Goblins tell this story about humans, and they tell it as a warning. Stormwind was wrecked in the first of the old wars, and when the fighting was done the city hired its stonemasons to raise it again, finer than before.",
      "The masons did the work. Anyone can see that: the walls are standing. Then, the story goes, the nobles looked at the bill and decided not to pay it. There were angry words, then a riot, and the masons were driven from the city they had built.",
      "They did not go quietly into another trade. Port talk says they are the bandits in red masks who now plague the farmland to the west, and that their leader was the master mason himself.",
      "A goblin hears that and nods. Of all the ways to save money, not paying the builder is the dearest. Some add, more quietly, that there are goblin hands on those bandits' payroll today, because the bandits, at least, pay.",
      ask = "Who did more harm to Stormwind: the masons who turned outlaw, or the nobles who would not settle a bill?" },

    { id = "counter", title = "The High Counter",
      "Notice the counters in a goblin shop, travellers say: they are built high, chest-high to a human, and the shopkeeper looks over the top at every customer who comes in. It is the first thing a new shop pays for.",
      "The second thing is the crate behind the counter that the shopkeeper stands on. Every goblin knows it is there and no customer has ever been shown it. An old saying has it that a deal is half done once the other party has had to look up.",
      ask = "Would the prices in that shop change if the customers could see the crate?" },

    { id = "checklist", title = "The Gnome's Checklist",
      "Engineers of both schools tell this, each as a joke on the other. A goblin got hold of a gnome's plans for a flying machine. How he got them is skipped over. He built it in a week, exactly as drawn.",
      "With the plans came a second bundle of paper: a list of tests, a hundred or more, each with a little box beside it. He looked at the first page, saw “check all bolts twice”, and used the bundle to light the forge.",
      "The machine flew. It flew beautifully, out over the water, in front of buyers. Then it did the thing that was written beside the box for test sixty-one, which nobody present could have told you about, the pilot least of all.",
      "He swam back. The gnomes tell it to show that the tests matter. The goblins tell it to show that it flew, first try, a whole season before the gnome's own would have left the bench. Neither side has ever agreed to change the ending.",
      ask = "Which of them was right about the machine, when both tellings are true?" },

    { id = "ratchet_run", title = "The Ratchet Run", at = 1413,
      "A ship plies between Ratchet and Booty Bay, one goblin port to the other, across the whole width of the sea. Sailors on it say the crossing is the only place they have seen every sort of traveller share one rail.",
      "The custom on board, by their account, is that nobody asks where anyone is going or why. One deckhand claims to have carried sworn enemies, both seasick, both holding the same rope. They got off without a word and went opposite ways.",
      ask = "Is a truce that lasts only as long as the crossing worth anything once the ship docks?" },

    { id = "toll", title = "The Toll Bridge",
      "A carter's tale. A goblin came upon a stone bridge in empty country, with no keeper and nobody for miles. He painted a sign, set a chair at one end, and began charging two coppers to cross.",
      "Travellers grumbled and paid. A bridge with a toll looked more official than a bridge without one. He did well, and spent a little on the look of the thing: a striped pole, a hut, a hat with a badge.",
      "Then came a traveller who asked, mildly, whose bridge it was. The goblin said it was his. The traveller said that was interesting, since his own grandfather had built it, and that he had come to see why it had stopped falling down.",
      "For the goblin had been mending it. A loose stone here, a washed-out bank there: a bridge in the river takes no tolls. The tale ends with the heir keeping the bridge and the goblin keeping the chair, on a wage. Carters call it the best-kept bridge on that road.",
      ask = "Who has the better claim to a thing: the one who built it, or the one who kept it standing?" },

    { id = "everlook", title = "A Town in the Snow", at = 1452,
      "Nobody builds a town in Winterspring for the climate. The account goblins give of Everlook is that someone noticed every path through that frozen valley met at one spot, and that anyone arriving there would be cold, lost or both.",
      "So they put up walls, an inn and a row of counters, and waited. Trappers came, then hunters, then people chasing rumours about the lake and the caves. The founders are said to have asked only one thing about the place: is anybody else selling here?",
      ask = "What makes a spot worth building on: what is there, or who has to pass through it?" },

    { id = "coins", title = "The Good Counterfeits",
      "A forger, in the money-changers' favourite story, was too proud of his work. He struck false silver so fine that no scale or tooth could tell it from the real thing. It passed in every port for years.",
      "When at last he was caught, an assayer melted one of his coins down before the judges. It held more silver than an honest one. He had never trusted cheap metal to take a clean stamp, and so had lost a little on every coin he made.",
      "The port could not decide what he was guilty of. The story says they fined him for the forgery, then hired him for the mint, and that he complained to the end of his days about the quality of the official silver.",
      ask = "Is it still a fraud, when the fake is worth more than the real thing?" },

    { id = "parachute", title = "The Morning Jump",
      "Airship crews like the one about a goblin who sold cloaks that open out and let a person float down from a height. A hard thing to sell: nobody believes it, and those who want proof want somebody else to supply it.",
      "So every morning, the story goes, he climbed the tallest thing in town and jumped off wearing his own stock. Crowds came. Sales were excellent. The only cloak that frightened him, he said, was the one still on the shelf, since he would be wearing it tomorrow.",
      ask = "Is it courage when you jump every morning, or only a salesman who believes his own goods?" },

    { id = "elixir", title = "No Two Swallows", at = 1446,
      "They sell an elixir in Gadgetzan that every trader has an opinion on, and it goes by its maker's name: Noggenfogger. Drink it, they say, and you might shrink, or float like a feather, or look down and see a skeleton's hands.",
      "Nobody can say which it will be, the maker included, by all accounts. It sells out regardless. A gnome would have recalled the lot. The joke in Gadgetzan is that the price went up, since the customer is getting three elixirs in one.",
      ask = "Why would people pay more for a drink when nobody can tell them what it will do?" },

    { id = "shares", title = "Nine Halves of a Ship",
      "This is told on the docks as a lesson in arithmetic. A goblin captain needed money to fit out a trading ship, so he sold shares in the voyage: a half to one backer, a half to another, and then, since people kept asking, a half to seven more.",
      "It was a sound plan as long as the ship sank, which, given its condition, he had every reason to expect. Nine backers would shrug off a wreck. He had failed to plan for good weather and an honest crew.",
      "The ship came home loaded to the rails. Nine backers stood on the quay, each expecting half. The tale has the captain at the stern, studying the profit and the harbour mouth in turn, and it is told both ways from there.",
      ask = "What would you do on that deck: face the nine, or put back out to sea?" },

    { id = "first_coin", title = "The First Coin",
      "Many goblins keep the first coin they ever earned and never spend it: luck, they say, though none can tell you what it is supposed to do. The tale is of one who paid for a pie with his, by mistake, on a busy morning.",
      "He spent years trying to get it back. He took in every coin that passed through that port, turned each one over, and paid it out again. He never found it. He did become the richest money-changer on the coast, and still calls himself unlucky.",
      ask = "How would you know your own luck if you saw it, among all the coins that look the same?" },

    { id = "reader", title = "The Reader of Small Print",
      "In the ports there are goblins who make a living reading other people's contracts. For a fee they go through every line and tell you where the hooks are. Sailors, farmers and soldiers queue for them before signing anything.",
      "The story is about the best of these, who never missed a trick clause in his life. Customers trusted him completely. They signed his own little form of engagement without a glance, since reading was what they were paying him for.",
      "Nobody has ever said what was in that form. Only that he retired early to a house with a sea view, and that above his door he hung the one piece of advice he gave away free: read the reader.",
      ask = "Who checks the person you pay to do your checking?" },

    { id = "insurance", title = "The Powder Store",
      "A tale from the fire-insurers, who are a nervous breed in goblin towns. A merchant had a shed full of blasting powder that would not sell: damp, most of it. He insured the shed for three times its worth and waited for the inevitable.",
      "In a goblin town a powder store is expected to go up sooner or later. This one did not. Seasons passed. Workshops on either side burned to the ground, twice. Sparks fell on his roof and went out. The premiums were ruining him.",
      "He took to leaving the door open. He stored his lamps there. He let apprentices smoke inside. The story has it that he was finally caught at midnight with a torch, by the insurer, who had been sitting in the dark behind the kegs to see how bad the damp really was.",
      "They looked at each other for some time. Then, the tale says, they went into partnership. The firm sells the only powder in that port guaranteed not to explode, to buyers who want to look dangerous and sleep soundly.",
      ask = "Why did neither of them say out loud what the other was doing there?" },
})

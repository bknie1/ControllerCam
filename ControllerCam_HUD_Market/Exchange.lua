-- ControllerCam HUD: the Exchange, a trading game on the Market (switch: ahExchange).
-- The clock is the bell: the board moves at most once in two hours, at the first bell after you read the
-- auction house, by everything its goods did since the bell before (the prices the Market keeps, Market.lua).
-- A house follows the level of its goods: where the middle one of them stands against the first price counted
-- for it, at this bell against the bell before. (Until 1.6.18 it followed the middle of their moves from bell to
-- bell. Auction prices creep down by undercuts and jump back up seldom, so the middle move was nearly always a
-- small fall: on the first real board the whole market lost three tenths in two weeks, with nothing the matter.
-- A level cannot sink that way: when the goods are back where they were, so is the house.)
-- So coming back after a week moves it once, by the whole week, and checking every few minutes moves it no more
-- often than a visit every two hours. What runs with time (growth, payments, the borrowing fee) is counted in
-- days, so it pays the same however often you look; puts run for a number of bells, so they never run out while
-- you are away. Trading waits for a bell of the two hours you are in: what you buy is priced by what you read.
-- Three markets, each with a short game and a long one:
--   * the Horde's four houses borrow to grow: they move half again as far as their goods (the short game) and
--     keep what they earn, so their price grows a little each day (the long game);
--   * the Alliance's four play safe: they move a little over half as far, pay a little for each day you hold
--     them (the long game: put it back in), and after a hard fall at one bell buy back half of it at the next
--     (the short game: buy the fall);
--   * the Goblin back room's four shells each hold a Horde house and an Alliance house in neighbouring trades,
--     priced under what they hold by a gap that wanders back to its usual size. A raid now and then sends a
--     shell far under (the short game: buy the fear); now and then someone buys a shell out at its full worth,
--     paying its holders (the long game: buy a deep gap and wait). Shells trade only at Booty Bay, Gadgetzan and
--     Everlook, for a bigger cut.
-- The Skyborne newcomers hold a little of everything: the whole market, the score to beat. Mrglcoin, a murloc's
-- coin, is the one price with nothing behind it: it moves by a fixed roll for each bell (the same bell always
-- rolls the same, so reloading changes nothing), swings hard, and now and then its promoter leaves with the money.
-- You trade with chits, play money that buys nothing outside this board: never gold, never an auction. Each
-- trade costs one chit in a hundred, as a broker's cut does (three in the back room). Once the Steamwheedle Cartel
-- counts you Friendly, the Broker also lends shares to sell short and sells puts: the right to sell a house at a set
-- price for six bells. The goblin Broker teaches a lesson as things happen, each named as the wider world names
-- it, some with real history (the crash of 1987, Tokyo's bubble). What you carry of a house's goods that sells
-- above its usual price is said as a hint to sell; buying goods to sell again is never suggested.
-- The game around the prices: once a day word comes from the road about one house (a rumour: true more often
-- than not, settled at the next bell); the Steamwheedle Cartel, whose exchange this is, counts your standing as
-- the game counts any reputation (it grows with lessons, with days you come to the board holding something, and
-- with weeks closed ahead of the Skyborne fund; Friendly opens short selling and puts, and each rank takes a
-- twentieth off the Broker's cut, as a merchant's prices fall); every seven days the week closes, you against
-- the fund; and a trader down to almost nothing is staked again, the score starting over.
-- Every lesson is also a level you can play (the last part of this file): a practice board of a few houses whose
-- prices are written out bell by bell, traded by the same rules, where you ring each bell yourself. Nothing on
-- it touches your account; a level passed earns a little standing, once.
-- This file only reckons; the Market's Exchange page (AuctionPanel.lua) shows it.

local ns = ControllerCamHUD.ns
local L = ns.L

local X = {}
ns.Exchange = X

X.START = 1000                -- the chits you start with
X.FEE = 0.01                  -- each trade's cut
X.GOBLIN_FEE = 0.03           -- and the back room's
X.BELL = 7200                 -- the board moves at most once in this many seconds (two hours)
X.PER_DAY = 86400 / X.BELL    -- bells in a day (12); a day kept before the bell is the bell at its midnight
X.DIVIDEND = 0.0025           -- an Alliance house pays this share of what you hold of it, for each day you hold it
X.GROW = { Horde = 0.0035, Skyborne = 0.003 }   -- a house's price grows this much a day
X.BUYBACK = 0.05              -- an Alliance house that fell this much at a bell wins back half of it at the next
X.BASE = 100                  -- where every house starts
X.MIN_PRICE = 20              -- goods under 20 copper are left out (a few coppers' change is a big share of nothing)
X.MAX_MOVE = 4                -- and a good that moved more than four times its price (a lone silly auction)
X.THIN = 4                    -- a move on fewer goods than this is a thin market
-- A house standing on few goods moves by less of what their middle did: by goods / (goods + STEADY) of it. The
-- middle of thirty auction prices jumps about by itself (on the first real board about 7% a day, most of it back
-- the next day), which made buying whatever fell and selling it a bell later the one way to play; the middle of
-- four hundred is steady. With this, one bell's noise is about as large for a small house as for the fund.
X.STEADY = 60
X.CHASE = 0.10                -- a rise of a tenth or more at a bell is a big one
X.TEMPER = { Horde = 1.5, Alliance = 0.6, Skyborne = 1 }
X.KEEP = 400                  -- prices each house keeps
X.PAST = 30                   -- prices a house's chart shows from the first: what it is short of them are the
                              -- house's own books from before you came (X.Books)
X.BORROW = 0.001              -- a short pays this share of the shares' worth for each day it is open
X.MARGIN = 0.5                -- and puts this much of their worth aside from your chits, with what the sale brought
X.CALL = 0.2                  -- what is set aside, less the shares' worth, under this share of it: the Broker buys back
X.PUT_BELLS = 6               -- a put runs for this many bells
X.BUST = 50                   -- worth under this: the Broker stakes you again, and the score starts over
X.HOLD = 5                    -- seconds a thing said once along the top stays there
-- Your standing with the Steamwheedle Cartel, as the game counts a reputation: the points each rank starts at and
-- the game's own name for it (FACTION_STANDING_LABEL4 to 8). Friendly opens short selling and puts; each rank
-- over Neutral takes a twentieth off the cut. What earns it: a lesson, a day you rang a bell holding something,
-- a week closed ahead of the Skyborne fund, a shell of yours bought out.
X.STANDINGS = { { at = 0, id = 4, name = "Neutral", colour = "|cffffd25a" },
                { at = 1000, id = 5, name = "Friendly", colour = "|cff6fe06a" },
                { at = 3000, id = 6, name = "Honored", colour = "|cff6fe06a" },
                { at = 6000, id = 7, name = "Revered", colour = "|cff6fe06a" },
                { at = 12000, id = 8, name = "Exalted", colour = "|cff66d9d9" } }
X.REP = { lesson = 250, day = 75, week = 500, buyout = 200, level = 100 }
X.DISCOUNT = 0.05
X.WEEK = 7                    -- days in the week that closes, you against the Skyborne fund
-- Word from the road: on most days (odds) the first bell brings word about one house, good or bad; at the next
-- bell it has come true (comes: the house moves by `move`) or come to nothing (it moves back by `miss`)
X.RUMOUR = { odds = 0.7, comes = 0.62, move = 0.07, miss = 0.03 }
X.LOT = 10                    -- the amounts go one at a time to ten, then by round lots of ten
-- The back room's gap: a shell's price against what it holds (-0.08: 8% under). All of it runs by the day, so
-- that a trader who rings every bell meets no more raids and buyouts than one who comes by once: over a day it
-- keeps `keep` of how far it is from the usual and swings by about `swing`; a raid (odds a day) sends it to
-- `raid`; a buyout (odds a day) pays holders at `buyout` (a little over its worth), and the shell goes on from
-- there.
X.SHELL = { usual = -0.08, keep = 0.65, swing = 0.03, raid = -0.17, buyout = 0.03, low = -0.3, high = 0.15,
            raids = 0.02, buyouts = 0.015 }

-- The houses. kinds: the goods' item class and subclass (Trade Goods: 5 cloth, 6 leather, 7 metal and stone,
-- 8 meat, 9 herbs, 10 elemental, 12 enchanting, 1 to 3 parts, explosives and devices; Consumables: 1 potions,
-- 2 elixirs, 3 flasks, 5 food, 7 bandages). icon: an item of its goods, for its picture. Each trader says one of
-- three lines about the good that moved most (%s): when it rose, fell or stood still.
X.HOUSES = {
    { key = "sky", tick = "SKYB", side = "Skyborne", icon = 2589, all = true,
      name = L["Skyborne Newcomers' Fund"], trader = L["a Skyborne newcomer"], race = L["Skyborne"],
      goods = L["a little of everything"],
      up = L["%s rose. We hold a little of everything, so we rose a little too."],
      down = L["%s fell. We hold a little of everything, so we fell a little too."],
      still = L["Not much moved. We are new here and still watching."] },
    { key = "durotar", tick = "DRTR", side = "Horde", icon = 2840, kinds = { { 7, 7 } },
      name = L["Durotar Iron & Arms"], trader = L["Grukka Ironjaw"], race = L["orc"], goods = L["ore, bars and stone"],
      up = L["%s is dear, and every warband wants more. We dig faster and borrow for the next mine."],
      down = L["%s is cheap this week. Good. We buy while it is low and build anyway."],
      still = L["%s holds steady. Steady does not build an empire."] },
    { key = "mulgore", tick = "MLGR", side = "Horde", icon = 2318, kinds = { { 7, 6 } },
      name = L["Mulgore Hide & Hoof"], trader = L["Hoka Tallgrass"], race = L["tauren"], goods = L["leather and hides"],
      up = L["%s fetches more. The hunters will be glad, but we take only what the plains can spare."],
      down = L["%s fetches less. The herds come back each spring, and so do prices."],
      still = L["%s is calm, like the grass before rain."] },
    { key = "echo", tick = "ECHO", side = "Horde", icon = 2672, kinds = { { 7, 8 }, { 0, 5 } },
      name = L["Echo Isles Catch"], trader = L["Zan'jiri"], race = L["troll"], goods = L["fish, meat and food"],
      up = L["Everybody be wanting %s now. The nets come in full and the price still climbs."],
      down = L["%s be cheap today. The sea gives, the sea takes."],
      still = L["%s sits quiet. Good fishing weather."] },
    { key = "brill", tick = "BRLL", side = "Horde", icon = 118, kinds = { { 7, 9 }, { 0, 1 }, { 0, 2 }, { 0, 3 } },
      name = L["Brill Reagent House"], trader = L["Merrow Vane"], race = L["Forsaken"], goods = L["herbs and potions"],
      up = L["%s has grown dear. The living do love their remedies."],
      down = L["%s lost value. It will keep. Most things do, down here."],
      still = L["%s neither rises nor falls. Rather like me."] },
    { key = "stormwind", tick = "STRM", side = "Alliance", icon = 2589, kinds = { { 7, 5 }, { 0, 7 } },
      name = L["Stormwind Rebuilding Fund"], trader = L["Aldous Penhallow"], race = L["human"],
      goods = L["cloth and bandages"],
      up = L["%s is up. The masons are paid, the roofs go on, and we keep a little back for winter."],
      down = L["%s slipped. We planned for it, and the fund holds."],
      still = L["%s is steady. Slow work, but the city stands."] },
    { key = "deeprock", tick = "DPRK", side = "Alliance", icon = 2770, kinds = { { 7, 7 } },
      name = L["Deeprock Mining Guild"], trader = L["Brenna Coalbrow"], race = L["dwarf"], goods = L["ore, bars and stone"],
      up = L["%s is up! We will not borrow a copper on it, mind. Pay as you dig."],
      down = L["%s dropped. Ironforge has seen worse, and the guild still pays its due."],
      still = L["%s has not moved. Like a good mountain."] },
    { key = "gnomeregan", tick = "GNMR", side = "Alliance", icon = 4359, kinds = { { 7, 1 }, { 7, 2 }, { 7, 3 } },
      name = L["Gnomeregan Reclamation Works"], trader = L["Fizzle Gearloft"], race = L["gnome"],
      goods = L["parts, explosives and devices"],
      up = L["%s is up, so every gadget costs more. We measure twice and buy once."],
      down = L["%s is down! Cheaper parts, more gadgets. Splendid."],
      still = L["%s is unchanged, give or take a gear."] },
    { key = "moonwell", tick = "MOON", side = "Alliance", icon = 765, kinds = { { 7, 9 }, { 7, 10 }, { 7, 12 } },
      name = L["Moonwell Remedies"], trader = L["Ilyara Dawnleaf"], race = L["night elf"],
      goods = L["herbs, essences and dust"],
      up = L["%s is sought after. The forest gives, but we gather no more than it can spare."],
      down = L["%s has fallen. Patience: the seasons turn."],
      still = L["%s rests, as the forest rests."] },
    -- The Goblin back room: shells, each holding a Horde house and an Alliance house (inside). No goods of their
    -- own; their traders speak of the gap (the lines are the back room's, below).
    { key = "slag", tick = "SLAG", side = "Goblin", icon = 2771, inside = { "durotar", "deeprock" },
      name = L["Slagheap Holdings"], trader = L["Vix Quickfuse"], race = L["goblin"], goods = L["both sides' ore"] },
    { key = "bolt", tick = "BOLT", side = "Goblin", icon = 2996, inside = { "mulgore", "stormwind" },
      name = L["Bolt & Hide Trust"], trader = L["Mogs Ledgerly"], race = L["goblin"],
      goods = L["both sides' hides and cloth"] },
    { key = "tide", tick = "TIDE", side = "Goblin", icon = 4361, inside = { "echo", "gnomeregan" },
      name = L["Tidewheel Partners"], trader = L["Nix Bilgeworth"], race = L["goblin"],
      goods = L["both sides' catch and parts"] },
    { key = "vial", tick = "VIAL", side = "Goblin", icon = 2455, inside = { "brill", "moonwell" },
      name = L["Greenvial Holdings No. 7"], trader = L["Sprocka Fizzwhistle"], race = L["goblin"],
      goods = L["both sides' herbs"] },
}
-- What the back room's traders say: by the bell's event, else by how deep the gap is
X.BACK_ROOM = {
    raid = L["The guards came through last night. The price fell; what's inside did not. Draw your own conclusions."],
    buyout = L["Somebody bought the lot at full worth. No questions asked, none answered."],
    deep = L["Cheap today: you pay well under what's inside. Don't ask me why."],
    usual = L["The usual discount. Back room prices for back room goods."],
    close = L["Priced close to what's inside. Fair, for once. Don't get used to it."],
}
X.BOUGHT_BACK = L["We bought back our own shares after the fall. We look after what is ours."]
-- Mrglcoin: no goods, no side, no house. Its promoter speaks for it by what the day's roll did.
X.COIN = { key = "mrgl", tick = "MRGL", side = "Coin", icon = 1468, coin = true,
           name = L["Mrglcoin"], trader = L["Gurgle the Promoter"], race = L["murloc"], goods = L["nothing at all"],
           up = L["Mrglcoin only goes up, friend. Up like a bubble from the deep!"],
           down = L["A small dip! Hold on. Real murlocs never sell."],
           still = L["Mrglcoin rests. The next big wave is coming, mrgl."],
           pump = L["Everyone in the lake wants Mrglcoin! Mrglglgl!"],
           rug = L["Gurgle has left the pond, and the chits went with him."],
           relaunch = L["New coin, same lake! Mrglcoin starts again at ten, and this time it only goes up."] }
X.COIN_START = 10
-- Word from the road, for each house: what is said when the word is good (up) and when it is bad (down)
X.WORD = {
    durotar = { up = L["A warband is mustering at Razor Hill, and every axe in Durotar is spoken for."],
                down = L["Kolkar raiders hit the ore wagons on the road through the Barrens."] },
    mulgore = { up = L["Thunder Bluff's tanners have a large order from Orgrimmar for saddle leather."],
                down = L["The Venture Company is digging through the kodo grounds in Mulgore, and the herds have scattered."] },
    echo = { up = L["The boats off Sen'jin came home low in the water, holds full."],
             down = L["Murlocs cut the nets off the Echo Isles again."] },
    brill = { up = L["The Royal Apothecary Society has placed a large order, and nobody is asking what for."],
              down = L["Scarlet Crusaders burned a herb cart on the road to Brill."] },
    stormwind = { up = L["Stormwind's nobles have voted coin for new walls, and the Fund holds the contract."],
                  down = L["The Defias waylaid a cloth caravan in Westfall."] },
    deeprock = { up = L["Diggers out of Ironforge struck a fresh vein under Loch Modan."],
                 down = L["Troggs broke into the lower diggings, and the miners are out until they are cleared."] },
    gnomeregan = { up = L["A tinker in Tinker Town built an engine that runs a whole day without catching fire."],
                   down = L["A workshop in Tinker Town blew out its own wall. Nobody is hurt, but the parts are gone."] },
    moonwell = { up = L["The Sentinels have asked Moonwell for remedies enough for every outpost in Ashenvale."],
                 down = L["Warsong axes are felling the groves in Ashenvale where Moonwell gathers."] },
}
X.WORD_KEYS = { "durotar", "mulgore", "echo", "brill", "stormwind", "deeprock", "gnomeregan", "moonwell" }
X.BY = {}
for _, h in ipairs(X.HOUSES) do X.BY[h.key] = h end
X.BY.mrgl = X.COIN
X.SIDES = { Horde = L["Horde"], Alliance = L["Alliance"], Skyborne = L["Skyborne"], Coin = L["a coin"],
            Goblin = L["the back room"] }

-- The Broker's lessons, in the order the book lists them: what it is called, what he says (with why), and what
-- the wider world calls it. The first eight are the basics.
X.LESSONS = {
    { key = "index", title = L["The board"], world = L["a market index"],
      text = L["Each house's price follows its goods: the middle of how their prices moved since the last bell. One price can lie; the middle of many seldom does."] },
    { key = "risk", title = L["Same ore, two houses"], world = L["risk and reward"],
      text = L["Durotar and Deeprock trade the same ore. The Horde house borrows to grow, so it swings half again as far as its goods; the Alliance house plays safe, swings less and pays a little for each day you hold it. More swing means more to win and more to lose."] },
    { key = "spread", title = L["Spreading out"], world = L["diversification"],
      text = L["More than half your worth sits in one house. One house can lose a fifth in a day, but nine seldom fall together, so spreading out makes a bad day cost you less."] },
    { key = "fees", title = L["The cut adds up"], world = L["trading costs"],
      text = L["Five trades today, and each paid me one chit in a hundred. That is small once and large over a season, so a trader who sits still often keeps more."] },
    { key = "chase", title = L["Chasing a rise"], world = L["buying high"],
      text = L["You bought just after a big rise. A price that has jumped may already hold all the good news, and rises often fall back some."] },
    { key = "thin", title = L["A thin market"], world = L["liquidity"],
      text = L["This house moved on very few goods. With few auctions, one seller can swing a price, so a big move on thin trade tells you less than a small one on busy trade."] },
    { key = "compound", title = L["Payments that grow"], world = L["compounding"],
      text = L["An Alliance house just paid you. Put the chits back into its shares and the next payment is a little bigger: growth on growth, slow at first and large over time."] },
    { key = "market", title = L["Beating the board"], world = L["index investing"],
      text = L["Thirty days in. Holding a little of everything, as the Skyborne fund does, is the score to beat; many traders who pick and choose end up behind it once their costs are paid."] },
    { key = "nothing", title = L["Nothing behind it"], world = L["speculation"],
      text = L["A house's price follows goods people use. Mrglcoin follows nothing: it is worth what the next buyer pays, and no more. When the buyers stop coming, so does the price."] },
    { key = "rug", title = L["The promoter left"], world = L["a rug pull"],
      text = L["The one who sold everyone the coin sold his own and left. With nothing behind a price, nothing stops it falling. Only put in what you can lose."] },
    { key = "short", title = L["Losses with no ceiling"], world = L["short selling"],
      text = L["You sold shares you borrowed, to buy them back cheaper. If the price falls, you keep the difference. If it rises, you lose, and a price can rise without end, so a short can lose more than it ever could win."] },
    { key = "margin", title = L["The margin call"], world = L["a margin call"],
      text = L["Your short lost so much that what you set aside barely covered it, so I bought the shares back for you at today's price. A lender always protects the loan first."] },
    { key = "squeeze", title = L["A short squeeze"], world = L["a short squeeze"],
      text = L["A house you are short of jumped. Every short seller must buy back sooner or later, and their buying pushes the price higher still. Rises hurt most when many are short."] },
    { key = "insurance", title = L["Insurance"], world = L["hedging"],
      text = L["You bought a put on a house you hold. If it falls, the put pays what the shares lose under its price. You paid a little to cap a bad day, as a farmer insures a harvest."] },
    { key = "decay", title = L["Time runs out"], world = L["time decay"],
      text = L["Your put ran out with the price above it, so it paid nothing. A put is worth less with each bell that passes, because there is less time for the price to fall."] },
    { key = "crash", title = L["Black Monday"], world = L["the crash of 1987"],
      text = L["The whole board fell a tenth at one bell. On 19 October 1987 the New York market fell by more than a fifth in one day. Exchanges then added pauses that stop trading when prices fall too fast."] },
    { key = "bubble", title = L["A bubble"], world = L["the Tokyo bubble"],
      text = L["A price has more than doubled in five bells. Tokyo's market roughly tripled in the late 1980s, peaked at the end of 1989, and took 34 years to climb back to that peak. Prices that climb this fast often fall as fast."] },
    -- (from here on: the pace and the three markets)
    { key = "pace", title = L["The bell"], world = L["trading sessions"],
      text = L["The board moves at most once every two hours, at the first bell after you read the auction house. Away for a week? It moves once when you come back, by all its goods did meanwhile, and payments count every day you held. Watching all day earns no more than a visit every few hours. Tokyo's exchange still trades in a morning and an afternoon session."] },
    { key = "growth", title = L["Growth or a payment"], world = L["growth and income"],
      text = L["A Horde house pays you nothing: it keeps what it earns and grows, so its price climbs a little with time. An Alliance house pays out instead. A payment and a rise can be the same chits: one lands in your purse, the other in the price."] },
    { key = "buyback", title = L["Buying back"], world = L["a share buyback"],
      text = L["An Alliance house fell hard at one bell and bought back its own shares at the next, winning back half the fall. Steady houses often defend their price. That makes a hard fall a chance to buy, not a promise."] },
    { key = "discount", title = L["Less than what's inside"], world = L["a discount to net asset value"],
      text = L["A shell holds shares of a Horde house and an Alliance house, yet sells for less than they are worth together. Buy at a deep discount and you can gain twice: when what is inside rises, and when the gap closes. Some gaps stay open a long time."] },
    { key = "panic", title = L["A raid on the back room"], world = L["a panic sale"],
      text = L["Word of a raid sent a shell far under what it holds, though nothing inside changed. Prices set by fear often come back as the fear fades. The risk is the day something inside really is gone."] },
    { key = "takeover", title = L["Bought out"], world = L["a takeover"],
      text = L["Someone bought a shell's holdings at their full worth, and the gap closed in one bell. Its holders were paid at that price, and those who bought at a discount gained the whole gap at once."] },
    -- (the game around the prices: word from the road, the cartel, going broke)
    { key = "rumour", title = L["Word from the road"], world = L["buy the rumour, sell the news"],
      text = L["Word about a house reached the pit a bell before the news did. Such word is right more often than wrong, and the price moves when it comes true. When it fails, the price slips back, and my cut is the same either way. Traders say: buy the rumour, sell the news."] },
    { key = "credit", title = L["A name in the pit"], world = L["a track record"],
      text = L["The Steamwheedle Cartel counts you a friend now, so I lend you shares, sell you puts and take a smaller cut. Your standing grows with each lesson, each day you come to the board holding something, and each week you close ahead of the Skyborne fund. Lenders everywhere give better terms to a trader with a record."] },
    { key = "ruin", title = L["Wiped out"], world = L["the risk of ruin"],
      text = L["You were down to almost nothing, so I staked you a thousand chits again, and your score starts over. A trader who loses half must double what is left just to get back. The ones who last never put everything on one price."] },
}
X.LESSON = {}
for _, l in ipairs(X.LESSONS) do X.LESSON[l.key] = l end

-- What is kept: chits = free play money; held = { [house or "mrgl"] = { n = shares, paid = chits paid } };
-- shorts = { [house] = { n = shares owed, at = what they sold for, set = chits set aside } }; puts = { { key,
-- strike, n, left = bells left, paid } }; closes = { [house or "mrgl"] = { { d = bell, v = price, n = goods it
-- moved on, e = what happened at that bell: the coin's "rug" or "pump", a shell's "raid" or "buyout", an Alliance
-- house's "buyback"; g = a shell's gap }, ... } }; worth = { { d = bell, v } }; final = the last day reckoned from
-- the Market's days, before the bell started (nil: none yet); start = { d = day, market = the Skyborne fund's
-- price then }; lessons = { [lesson] = day learned }; trades = { d = day, n = trades that day }; read = { [day] =
-- "Horde", "Alliance" or "Neutral": whose auction house you read that day (for trading with others later) }.
-- The bell: clock = 2 (bells, not days, since 1.6.16); bell = the last bell rung (nil: none yet); from = reads
-- after this time count for it; at = when it was last reckoned; marks = { [good] = its price at the bell before };
-- now = { [good] = its price counted at this bell }; rung = bells rung; ref = { [good] = the first price counted
-- for it: a house's level is its goods against these }; knock = when you last stood at a back room's house.
-- The game around it: rep = your standing's points; repDay = the last day that earned some; rumour = { key, up,
-- comes, bell = the bell it was told at }; settled = { bell, key, up, came, move }: the rumour that ended at that
-- bell; wordDay = the last day word was asked for; week = { d = the day it began, worth, market, won, n = weeks
-- closed }; stakes = times the Broker staked you again; news = { bell, lines = what happened at it, in words };
-- passed = { [lesson] = the day its level was first passed }.
-- While a lesson's level is played, X.practice is its board: a table of the same shape, kept nowhere, that every
-- rule below reads and writes in place of your account (DB). Real is always your account.
local function Num(v) return tonumber(v) end
local EVENTS = { rug = true, pump = true, raid = true, buyout = true, buyback = true, relaunch = true }
-- A list of prices, clean; `scale` turns days into bells (12 to a day) and drops what came after `final`, the
-- last day kept for good (the day you were in is reckoned again, by bells)
local function Series(list, scale, final)
    local clean = {}
    for _, e in ipairs(type(list) == "table" and list or {}) do
        if type(e) == "table" and Num(e.d) and Num(e.v) and Num(e.v) > 0 and (scale == 1 or (final and Num(e.d) <= final)) then
            clean[#clean + 1] = { d = Num(e.d) * scale, v = Num(e.v), n = Num(e.n) or 0,
                                  e = EVENTS[e.e] and e.e or nil, g = Num(e.g) }
        end
    end
    while #clean > X.KEEP do table.remove(clean, 1) end
    return clean
end
local function Prices(old)
    local out, n = {}, 0
    for id, v in pairs(type(old) == "table" and old or {}) do
        if type(id) == "number" and Num(v) and Num(v) > 0 and n < 6000 then out[id] = Num(v); n = n + 1 end
    end
    return out
end
ns.RegisterSaved("exchange", function(old)
    if type(old) ~= "table" then return nil end
    local out = { chits = Num(old.chits) or X.START, held = {}, shorts = {}, puts = {}, closes = {},
                  final = Num(old.final), lessons = {}, read = {} }
    for key, h in pairs(type(old.held) == "table" and old.held or {}) do
        if X.BY[key] and type(h) == "table" and (Num(h.n) or 0) > 0 then
            out.held[key] = { n = math.floor(Num(h.n)), paid = Num(h.paid) or 0 }
        end
    end
    for key, s in pairs(type(old.shorts) == "table" and old.shorts or {}) do
        if X.BY[key] and not X.BY[key].coin and type(s) == "table" and (Num(s.n) or 0) > 0 and Num(s.set) then
            out.shorts[key] = { n = math.floor(Num(s.n)), at = Num(s.at) or 0, set = Num(s.set) }
        end
    end
    for _, p in ipairs(type(old.puts) == "table" and old.puts or {}) do
        if type(p) == "table" and X.BY[p.key] and Num(p.strike) and (Num(p.n) or 0) > 0 and #out.puts < 50 then
            out.puts[#out.puts + 1] = { key = p.key, strike = Num(p.strike), n = math.floor(Num(p.n)),
                                        left = Num(p.left) or 0, paid = Num(p.paid) or 0 }
        end
    end
    local bells = old.clock == 2                       -- (before 1.6.16 a price a day: made bells, the open day dropped)
    local scale = bells and 1 or X.PER_DAY
    for key, list in pairs(type(old.closes) == "table" and old.closes or {}) do
        if X.BY[key] then out.closes[key] = Series(list, scale, out.final) end
    end
    out.worth = Series(old.worth, scale, out.final)
    out.clock = 2
    if bells and Num(old.from) then
        out.bell, out.from, out.at, out.rung = Num(old.bell), Num(old.from), Num(old.at), Num(old.rung) or 0
        out.marks, out.now, out.ref = Prices(old.marks), Prices(old.now), Prices(old.ref)
        out.knock = Num(old.knock)
    end
    out.rep, out.repDay, out.wordDay, out.stakes = Num(old.rep), Num(old.repDay), Num(old.wordDay), Num(old.stakes)
    local r = old.rumour
    if type(r) == "table" and X.WORD[r.key] and Num(r.bell) then
        out.rumour = { key = r.key, up = r.up == true, comes = r.comes == true, bell = Num(r.bell) }
    end
    r = old.settled
    if type(r) == "table" and X.WORD[r.key] and Num(r.bell) and Num(r.move) then
        out.settled = { key = r.key, up = r.up == true, came = r.came == true, bell = Num(r.bell), move = Num(r.move) }
    end
    local w = old.week
    if type(w) == "table" and Num(w.d) and Num(w.worth) and Num(w.market) then
        out.week = { d = Num(w.d), worth = Num(w.worth), market = Num(w.market), won = Num(w.won) or 0, n = Num(w.n) or 0 }
    end
    if type(old.news) == "table" and Num(old.news.bell) and type(old.news.lines) == "table" then
        out.news = { bell = Num(old.news.bell), lines = {} }
        for _, line in ipairs(old.news.lines) do
            if type(line) == "string" and #out.news.lines < 12 then out.news.lines[#out.news.lines + 1] = line end
        end
    end
    if type(old.start) == "table" and Num(old.start.d) then
        out.start = { d = Num(old.start.d), market = Num(old.start.market) }
    end
    for key, d in pairs(type(old.lessons) == "table" and old.lessons or {}) do
        if X.LESSON[key] and Num(d) then out.lessons[key] = Num(d) end
    end
    out.passed = {}
    for key, d in pairs(type(old.passed) == "table" and old.passed or {}) do
        if X.LESSON[key] and Num(d) then out.passed[key] = Num(d) end
    end
    if type(old.trades) == "table" and Num(old.trades.d) then
        out.trades = { d = Num(old.trades.d), n = Num(old.trades.n) or 0 }
    end
    local n = 0
    for d, side in pairs(type(old.read) == "table" and old.read or {}) do
        if n < 60 and Num(d) and (side == "Horde" or side == "Alliance" or side == "Neutral") then
            out.read[Num(d)] = side; n = n + 1
        end
    end
    return out
end)

local function Today() return ns.Market.Today() end
local GREY, GREEN, RED, GOLD = "|cff9aa3b5", "|cff6fe06a", "|cffff6060", "|cffffd25a"

local function Real()
    local db = ns.db.exchange
    if type(db) ~= "table" then
        db = { chits = X.START, held = {}, closes = {}, lessons = {}, read = {}, clock = 2 }
        ns.db.exchange = db
    end
    db.shorts, db.puts, db.worth = db.shorts or {}, db.puts or {}, db.worth or {}
    db.marks, db.now, db.ref = db.marks or {}, db.now or {}, db.ref or {}
    if not db.rep then                                       -- (kept before 1.6.18: what its lessons would have earned)
        local n = 0
        for _ in pairs(db.lessons) do n = n + 1 end
        db.rep = n * X.REP.lesson
    end
    db.passed = db.passed or {}
    return db
end
local function DB() return X.practice or Real() end
X.DB, X.Real = DB, Real

---------------------------------------------------------------------------
-- Which goods a house holds
---------------------------------------------------------------------------
X.kinds = {}
-- The houses an item belongs to: { [house] = true }, or false (none), or nil (not known yet)
function X.Houses(id)
    local known = X.kinds[id]
    if known ~= nil then return known end
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not get then return nil end
    local ok, _, _, _, _, _, class, sub = pcall(get, id)
    class, sub = ok and ns.Plain(class), ok and ns.Plain(sub)
    if type(class) ~= "number" then return nil end
    local out = false
    for _, h in ipairs(X.HOUSES) do
        for _, k in ipairs(h.kinds or {}) do
            if k[1] == class and k[2] == sub then out = out or {}; out[h.key] = true end
        end
    end
    if out then out.sky = true end                     -- (the Skyborne hold all the others' goods)
    X.kinds[id] = out
    return out
end

-- The middle of a list of numbers (the mean of the two middle ones for an even count), and how many
function X.Middle(list)
    if not list or #list == 0 then return 0, 0 end
    local s = {}
    for i, v in ipairs(list) do s[i] = v end
    table.sort(s)
    local n = #s
    if n % 2 == 1 then return s[(n + 1) / 2], n end
    return (s[n / 2] + s[n / 2 + 1]) / 2, n
end

-- How each house's goods stand against the bell before. marks = { [good] = its price then }, refs = { [good] =
-- the first price counted for it }, reads = { [good] = its price now, where it was read since }. A house's level
-- is the middle of its goods' prices against their first; a good not read since stands where it stood, so a
-- bell rung on two prices barely moves a house of thirty. A lone silly auction sits at the far end of the row and
-- moves the middle no further than any other good would. A house of few goods moves by less of it (X.STEADY).
-- -> { [house] = { move = the level's change as a share,
-- n = goods read } }, and the good that moved most for each: { [house] = { id, share } }
local function LevelMoves(marks, refs, reads)
    local before, after, count, most = {}, {}, {}, {}
    for id, was in pairs(marks) do
        local houses = X.Houses(id)
        local ref = refs[id]
        if houses and ref and ref >= X.MIN_PRICE and was >= X.MIN_PRICE then
            local now = reads[id]
            local share = now and (now - was) / was
            for key in pairs(houses) do
                local b = before[key]
                if not b then b = {}; before[key], after[key], count[key] = b, {}, 0 end
                b[#b + 1] = was / ref
                local a = after[key]
                a[#a + 1] = (now or was) / ref
                if now then
                    count[key] = count[key] + 1
                    local m = most[key]
                    if math.abs(share) <= X.MAX_MOVE and (not m or math.abs(share) > math.abs(m.share)
                        or (math.abs(share) == math.abs(m.share) and id < m.id)) then
                        most[key] = { id = id, share = share }
                    end
                end
            end
        end
    end
    local moves = {}
    for key, b in pairs(before) do
        local was, now = X.Middle(b), X.Middle(after[key])
        moves[key] = { move = was > 0 and (now / was) ^ (#b / (#b + X.STEADY)) - 1 or 0, n = count[key] }
    end
    return moves, most
end

-- The prices read on each day: { [day] = { [good] = its last price that day } }, for the goods of a house
local function DayPrices()
    local days = {}
    for id, h in pairs(ns.db.auctionHistory or {}) do
        if X.Houses(id) then
            for _, e in ipairs(h) do
                local p = e.c or e.p
                if p and p > 0 then
                    days[e.d] = days[e.d] or {}
                    days[e.d][id] = p
                end
            end
        end
    end
    return days
end

-- Every day you read the house on, oldest first
local function ReadDays()
    local seen, days = {}, {}
    for _, h in pairs(ns.db.auctionHistory or {}) do
        for _, e in ipairs(h) do
            if not seen[e.d] then seen[e.d] = true; days[#days + 1] = e.d end
        end
    end
    table.sort(days)
    return days
end

-- A fixed number from 0 to 1 for a day (or a bell) and a draw: the same day always gives the same numbers.
-- The day and the draw make one number; its two halves are then stirred into each other six times, a way of
-- shuffling that gives every number once, so each draw is as likely to land anywhere. (Until 1.6.18 it only
-- multiplied, and two draws of one bell were the same number a fixed step apart: a pump's size followed from
-- the roll that made it a pump, and the four shells' raids came in a set order.)
function X.Roll(day, k)
    local x = (math.floor(day) * 7919 + k * 104729 + 1) % 1073741824
    local hi, lo = math.floor(x / 32768), x % 32768
    for round = 1, 6 do
        local v = lo + round * 977 + 1
        local stir = (((v * v + v * 12345) % 65521) * 40503) % 32768
        hi, lo = lo, (hi + stir) % 32768
    end
    return (hi * 32768 + lo) / 1073741824
end

-- Mrglcoin's move at a bell: mostly a wide swing either way; now and then a pump, and as often its promoter
-- leaving. A gamble that loses on the whole: a bell's rolls come to a little under nothing (2 in 100 lose 85%, 2
-- in 100 gain 70% or so), so a coin held long wears away, and no way of holding a little of it always comes out
-- ahead. (Until 1.6.18 the pumps outweighed the rugs: a small stake topped up at every bell grew of itself.)
-- Under a tenth of where it starts, its promoter starts it again (X.COIN_START): what you held is counted over
-- into the new coin at the same worth.
X.RUG, X.PUMP = 0.02, 0.98
function X.CoinMove(bell)
    local r = X.Roll(bell, 4)
    if r < X.RUG then return -0.85, "rug" end
    if r > X.PUMP then return 0.4 + X.Roll(bell, 5) * 0.6, "pump" end
    return (X.Roll(bell, 1) + X.Roll(bell, 2) + X.Roll(bell, 3) - 1.5) * 0.25, nil
end

-- A shell's gap at a bell (the i-th house), from its gap at the bell before (nil: its first bell) and the days
-- since then (a bell's two hours where none are given): the gap, and what happened ("raid", "buyout" or nil).
-- The same bell always gives the same.
function X.GapAt(bell, i, before, days)
    local S = X.SHELL
    if not before then return S.usual, nil end
    days = math.max(1 / X.PER_DAY, math.min(X.WEEK, days or 0))
    local r = X.Roll(bell, 30 + i)
    if r < 1 - (1 - S.raids) ^ days then return S.raid, "raid" end
    if r > (1 - S.buyouts) ^ days then return S.buyout, "buyout" end
    local swing = (X.Roll(bell, 40 + i) + X.Roll(bell, 50 + i) + X.Roll(bell, 60 + i) - 1.5) * 2 * S.swing
        * math.sqrt(math.min(1, days))
    return math.max(S.low, math.min(S.high, S.usual + (before - S.usual) * S.keep ^ days + swing)), nil
end

-- The day's word from the road: nil on a quiet day, else the house, whether it is good, and whether it will
-- come true. The same day always gives the same.
function X.WordOf(day)
    local R = X.RUMOUR
    if X.Roll(day, 70) >= R.odds then return nil end
    local key = X.WORD_KEYS[math.min(#X.WORD_KEYS, math.floor(X.Roll(day, 71) * #X.WORD_KEYS) + 1)]
    return key, X.Roll(day, 72) < 0.5, X.Roll(day, 73) < R.comes
end

---------------------------------------------------------------------------
-- Reckoning the board: at each bell (again as more prices come in before the next)
---------------------------------------------------------------------------
local function Now() return time and time() or 0 end
-- The bell of a time (now): its number, 12 to a day
function X.Bell(t) return math.floor((t or Now()) / X.BELL) end

-- The two prices on a list before bell d (the bell's own, if it is on the list, is not one of them)
local function Before(list, d)
    local last = list[#list]
    if last and last.d == d then return list[#list - 1], list[#list - 2] end
    return last, list[#list - 1]
end

-- Put a bell's price on a list: the bell's again in its place, a new bell after the last. The price: v, or the
-- price before x (1 + move). extra: n goods, e what happened, g a shell's gap, m and s the good that moved most
-- and its move (kept on the newest only). True when it is a new bell.
local function Put(list, d, move, extra, v)
    local last, e, new = list[#list], nil, false
    if last and last.d == d then e = last
    elseif not last or last.d < d then e, new = { d = d }, true
    else return false end
    local prev = Before(list, d)
    e.v = math.max(0.05, v or ((prev and prev.v or extra.base or X.BASE) * (1 + move)))
    e.n, e.e, e.g, e.m, e.s = extra.n, extra.e, extra.g, extra.m, extra.s
    if new then
        if last then last.m, last.s = nil, nil end
        list[#list + 1] = e
        while #list > X.KEEP do table.remove(list, 1) end
    end
    return new
end

-- An Alliance house at bell d: what it wins back of a hard fall at the bell before (a share), or nil
local function Buyback(list, d)
    local prev, prev2 = Before(list, d)
    if not (prev and prev2 and prev2.v > 0) then return nil end
    local fall = prev.v / prev2.v - 1
    if fall > -X.BUYBACK then return nil end
    return (-fall / 2) / (1 + fall)
end

-- What happened at the last bell, in words, for your account's pane (kept until the next bell rings). Nothing is
-- noted of the days before the first bell.
local function News(db, line)
    local news = db.news
    if not (news and news.bell == db.bell and line) then return end
    if #news.lines < 12 then news.lines[#news.lines + 1] = line end
end
function X.News()
    local db = DB()
    return db.news and db.news.bell == db.bell and db.news.lines or {}
end

-- A thing said once along the top (X.Says): it stays for X.HOLD seconds from when it was first shown
local function Tell(slot, v)
    X[slot] = v
    if X.shown then X.shown[slot] = nil end
end

-- Every house's price at bell d: moves = { [house] = { move, n } } (LevelMoves), raised to the house's temper, so
-- the Horde's go half again as far and the Alliance's a little over half, and a rise and the fall back after it
-- end where they began; most = { [house] = { id, share } }; days since the bell before, for growth. A rumour
-- that ended at this bell moves its house. Then the shells, from what they hold and their gap, and the coin.
-- True when it is a new bell.
local function Reckon(db, d, moves, most, days)
    local new = false
    local word = db.settled and db.settled.bell == d and db.settled or nil
    for _, h in ipairs(X.HOUSES) do
        if not h.inside then
            local list = db.closes[h.key] or {}
            db.closes[h.key] = list
            local mv = moves[h.key]
            local mid, n = mv and mv.move or 0, mv and mv.n or 0
            local move, event = math.max(-0.6, math.min(1.5, (1 + mid) ^ X.TEMPER[h.side] - 1)), nil
            if word and word.key == h.key then move = (1 + move) * (1 + word.move) - 1 end
            if h.side == "Alliance" then
                local back = Buyback(list, d)
                if back then move, event = (1 + move) * (1 + back) - 1, "buyback" end
            end
            local grow = Before(list, d) and ((1 + (X.GROW[h.side] or 0)) ^ days - 1) or 0
            local m = most[h.key]
            new = Put(list, d, (1 + move) * (1 + grow) - 1, { n = n, e = event, m = m and m.id, s = m and m.share }) or new
        end
    end
    for i, h in ipairs(X.HOUSES) do
        if h.inside then
            local list = db.closes[h.key] or {}
            db.closes[h.key] = list
            local prev = Before(list, d)
            local gap, event = X.GapAt(d, i, prev and (prev.g or X.SHELL.usual), days)
            local inside = ((X.Price(h.inside[1]) or X.BASE) + (X.Price(h.inside[2]) or X.BASE)) / 2
            Put(list, d, 0, { g = gap, e = event }, inside * (1 + gap))
        end
    end
    db.closes.mrgl = db.closes.mrgl or {}
    local coin = db.closes.mrgl                          -- (its first bell starts it, unmoved)
    local before = Before(coin, d)
    local move, event = X.CoinMove(d)
    if before and before.v < X.COIN_START / 10 then      -- worn to a tenth: its promoter starts it again
        Put(coin, d, 0, { e = "relaunch" }, X.COIN_START)
    else
        Put(coin, d, before and move or 0, { e = before and event or nil, base = X.COIN_START })
    end
    return new
end

-- What the time since the bell before does to what you hold (`days` of it): the Alliance pays, a Horde house
-- has grown (its lesson), shorts pay their borrowing.
local function Ring(db, days)
    local paid = 0
    for key, held in pairs(db.held) do
        local h = X.BY[key]
        if held.n > 0 and days > 0 and h.side == "Alliance" then
            paid = paid + held.n * X.Price(key) * X.DIVIDEND * days
            X.Learn("compound")
        elseif held.n > 0 and days > 0 and h.side == "Horde" then X.Learn("growth") end
    end
    db.chits = db.chits + paid
    if paid >= 0.5 then
        News(db, L["Alliance houses paid you %s."]:format(X.Chits(paid)))
        Tell("coins", true)
    end
    for key, s in pairs(db.shorts) do
        local fee = s.n * X.Price(key) * X.BORROW * days
        if db.chits >= fee then db.chits = db.chits - fee else s.set = s.set - fee end
    end
end

-- At each bell puts run down, at the bell's own prices: one that runs out is used if it pays, else it lapses.
-- (Until 1.6.18 a put ran out at the prices of the bell before: its last bell never counted.)
local function Lapse(db)
    for i = #db.puts, 1, -1 do
        local p = db.puts[i]
        p.left = p.left - 1
        if p.left <= 0 then
            local pays = math.max(0, p.strike - X.Price(p.key)) * p.n
            db.chits = db.chits + pays
            if pays > 0 then
                News(db, L["Your put on %s ran out and paid %s."]:format(X.BY[p.key].name, X.Chits(pays)))
                Tell("coins", true)
            else
                News(db, L["Your put on %s ran out unused."]:format(X.BY[p.key].name))
                X.Learn("decay")
            end
            table.remove(db.puts, i)
        end
    end
end

-- What happened at bell d, once, as it rang: the coin's promoter left, or started it again (what you held is
-- counted over at the same worth); a shell raided, or bought out (its holders paid at that price, its shorts
-- bought back at it); an Alliance house bought back its shares
local function Happened(db, d)
    for key, list in pairs(db.closes) do
        local e, h = list[#list], X.BY[key]
        if h and e and e.d == d and e.e then
            if e.e == "rug" then
                if db.held[key] then X.Learn("rug"); News(db, RED .. h.rug .. "|r") end
            elseif e.e == "relaunch" then
                local held, was = db.held[key], list[#list - 1]
                if held and was then
                    local n = math.floor(held.n * was.v / e.v)
                    News(db, L["Gurgle started Mrglcoin again at %s: your %d coins were counted over into %d."]:format(X.Fmt(e.v), held.n, n))
                    if n > 0 then held.n = n else db.held[key] = nil end
                end
            elseif e.e == "raid" then
                X.Learn("panic")
                News(db, h.name .. ": " .. X.BACK_ROOM.raid)
            elseif e.e == "buyback" then
                X.Learn("buyback")
                if db.held[key] then News(db, h.name .. ": " .. X.BOUGHT_BACK) end
            elseif e.e == "buyout" then
                X.Learn("takeover")
                local held, s = db.held[key], db.shorts[key]
                if held then db.chits = db.chits + held.n * e.v; db.held[key] = nil end
                if s then db.chits = db.chits + s.set - s.n * e.v; db.shorts[key] = nil end
                if held or s then
                    Tell("boughtOut", key)
                    News(db, GOLD .. L["Bought out: what you had in %s was settled at its full worth."]:format(h.name) .. "|r")
                    if held then X.Rep(X.REP.buyout); Tell("coins", true) end
                end
            end
        end
    end
end

-- A good's price as last read, if it was read after `from` (a time): the Market notes when (its auction record);
-- a day of its history counts from that day's start
local function ReadAfter(id, h, from)
    local last = h[#h]
    if not last then return nil end
    local a = ns.db.auction and ns.db.auction[id]
    local t = type(a) == "table" and not a.own and tonumber(a.t) or 0
    if t > from or last.d * 86400 > from then return last.c or last.p end
    return nil
end

-- The prices read after `from`, for the goods of a house: { [good] = price }
local function Reads(from)
    local seen = {}
    for id, h in pairs(ns.db.auctionHistory or {}) do
        local now = X.Houses(id) and ReadAfter(id, h, from)
        if now then seen[id] = now end
    end
    return seen
end

-- A short that lost nearly all that was set aside for it is bought back by the Broker at the bell's price
local function Calls(db)
    for key, s in pairs(db.shorts) do
        local owed = s.n * X.Price(key)
        if s.set - owed < owed * X.CALL then
            db.chits = db.chits + s.set - owed * (1 + X.Fee(key))
            db.shorts[key] = nil
            X.Learn("margin")
            Tell("called", key)
            News(db, RED .. L["Margin call: your short of %s was bought back."]:format(X.BY[key].name) .. "|r")
        end
    end
end

-- Down to almost nothing: the Broker stakes you again, and the score starts over (its lesson)
local function Bust(db, today)
    if not db.bell or X.Worth() >= X.BUST then return end
    db.chits, db.held, db.shorts, db.puts = X.START, {}, {}, {}
    db.stakes = (db.stakes or 0) + 1
    local sky = X.Price("sky")
    db.start = { d = today, market = sky }
    if db.week then db.week.d, db.week.worth, db.week.market = today, X.START, sky or db.week.market end
    Tell("staked", true)
    News(db, GOLD .. L["The Broker staked you again: %s, and your score starts over."]:format(X.Chits(X.START)) .. "|r")
    X.Learn("ruin")
end

-- What a new day brings, at its first bell (N): standing for coming to the board with something held; the
-- week's close, you against the Skyborne fund, every seven days; and word from the road, told now and settled at
-- the next bell
local function Daily(db, today, N)
    if db.repDay ~= today then
        db.repDay = today
        if next(db.held) or next(db.shorts) or #db.puts > 0 then X.Rep(X.REP.day) end
    end
    local sky, worth = X.Price("sky"), X.Worth()
    local w = db.week
    if not w then
        if sky then db.week = { d = today, worth = worth, market = sky, won = 0, n = 0 } end
    elseif sky and today - w.d >= X.WEEK then
        local you = w.worth > 0 and worth / w.worth - 1 or 0
        local market = w.market > 0 and sky / w.market - 1 or 0
        w.n = w.n + 1
        News(db, L["The week closed: you %s, the Skyborne fund %s."]:format(X.ShareText(you), X.ShareText(market)))
        if you > market then w.won = w.won + 1; X.Rep(X.REP.week) end
        w.d, w.worth, w.market = today, worth, sky
    end
    if db.wordDay ~= today then
        db.wordDay = today
        local key, up, comes = X.WordOf(today)
        if key and not db.rumour then
            db.rumour = { key = key, up = up, comes = comes, bell = N }
            News(db, X.WordText(db.rumour))
            Tell("word", key)
        end
    end
end

-- A rumour in words: "Word from the road: ..." (gold), and how one ended
function X.WordText(r)
    return GOLD .. L["Word from the road"] .. ":|r " .. X.WORD[r.key][r.up and "up" or "down"]
end
function X.SettledText(r)
    return (r.came and L["The word about %s was true."] or L["The word about %s came to nothing."]):format(X.BY[r.key].name)
end
-- The rumour told about a house and not yet settled, and the one that ended at the last bell
function X.Word(key)
    local db = DB()
    local live = db.rumour and db.rumour.key == key and db.rumour or nil
    local done = db.settled and db.settled.bell == db.bell and db.settled.key == key and db.settled or nil
    return live, done
end

-- The board waits for a bell of the two hours you are in (none yet, or an older one): trading waits with it
function X.Stale()
    if X.practice then return false end                      -- (a level: you ring its bells yourself)
    local db = DB()
    return not db.bell or X.Bell() > db.bell
end

---------------------------------------------------------------------------
-- A house's books from before you came
---------------------------------------------------------------------------
-- A chart with one price on it gives nothing to judge a house by. So each house has books from before your first
-- price of it: `n` prices, oldest first, each { v, e = what happened then }, worked backwards from `first` so that
-- they lead up to it. Each side in its own manner: the Skyborne fund creeps up; a Horde house swings wide, grows,
-- and jumps now and then on word from the road; an Alliance house keeps still, falls hard once in a while and
-- wins half of it back; a shell follows its gap, with a raid in it some months; the coin rolls as it always does
-- (X.CoinMove), with at most one pump, and one rug pull among its oldest third (nearer than that, the fall would
-- flatten your own bells on the chart for most of a month). The rolls are the house's own, so a house always has the
-- same books (salt: another set, for a lesson's board), and a first price twice as high has the same books twice
-- as high. They are drawn and nothing else: not kept, no price you were there for, and no lesson, payment,
-- buyback or change on the board comes of them.
X.SEED = { mrgl = #X.HOUSES + 1 }
for i, h in ipairs(X.HOUSES) do X.SEED[h.key] = i end
function X.Before(key, first, n, salt)
    local h = X.BY[key]
    local out = {}
    if not (h and first and first > 0 and n and n > 0) then return out end
    local seed = ((salt or 0) * 37 + X.SEED[key]) * 1000
    local function R(j, k) return X.Roll(seed + j, k) end
    local function Sway(j, size) return (R(j, 1) + R(j, 2) + R(j, 3) - 1.5) * size end
    local moves, events = {}, {}                             -- (move j leads from price j to the one after it)
    local S = X.SHELL
    local back, gap, rugs, pumps = nil, S.usual, 0, 0
    for j = 1, n do
        local m, e = 0, nil
        local quiet = j >= n - 1                             -- (the last steps lead up to your first price plainly)
        if h.coin then
            m, e = X.CoinMove(seed + j)
            if e == "rug" then rugs = rugs + 1 elseif e == "pump" then pumps = pumps + 1 end
            if e and (quiet or (e == "rug" and (rugs > 1 or j > n / 3)) or (e == "pump" and pumps > 1)) then
                m, e = Sway(j, 0.25), nil
            end
        elseif h.inside then
            local was = gap
            if not quiet and was > S.raid + 0.03 and R(j, 7) < 0.04 then gap, e = S.raid, "raid"
            else gap = math.max(S.low, math.min(S.high, S.usual + (gap - S.usual) * S.keep + Sway(j, 2 * S.swing))) end
            m = (1 + Sway(j + 500, 0.02)) * (1 + gap) / (1 + was) - 1
        elseif h.side == "Alliance" then
            m = Sway(j, 0.016)
            if back then m, e, back = (1 + m) * (1 + back) - 1, "buyback", nil
            elseif not quiet and R(j, 7) < 0.07 then
                m = -(X.BUYBACK + 0.01 + R(j, 8) * 0.03)
                back = (-m / 2) / (1 + m)
            end
        elseif h.side == "Horde" then
            m = Sway(j, 0.04) + X.GROW.Horde
            if not quiet and R(j, 7) < 0.08 then m = (1 + m) * (1 + (R(j, 8) < 0.5 and -1 or 1) * X.RUMOUR.move) - 1 end
        else
            m = Sway(j, 0.012) + X.GROW.Skyborne
        end
        moves[j], events[j + 1] = m, e
    end
    local v = first
    for j = n, 1, -1 do
        v = math.max(0.05, v / (1 + moves[j]))
        out[j] = { v = v, e = events[j] }
    end
    return out
end

-- The books the board you are on shows for a house: as many as its own prices are short of X.PAST, oldest first
-- (none once it has that many). A house with no price yet shows them up to where it starts. A lesson's board has
-- books of its own for each house.
function X.Books(key)
    local h = X.BY[key]
    if not h then return {} end
    local list = DB().closes[key] or {}
    local short = X.PAST - #list
    if short <= 0 then return {} end
    local first = list[1] and list[1].v
        or (h.coin and X.COIN_START) or (h.inside and X.BASE * (1 + X.SHELL.usual)) or X.BASE
    local salt = 0
    if X.practice then
        for i = 1, #X.practice.practice do salt = salt + X.practice.practice:byte(i) * i end
    end
    local all, out = X.Before(key, first, X.PAST, salt), {}
    for i = X.PAST - short + 1, X.PAST do out[#out + 1] = all[i] end
    return out
end

-- Seconds until the next bell can ring (nil before the first)
function X.NextBell()
    local db = DB()
    return db.bell and math.max(0, (db.bell + 1) * X.BELL - Now()) or nil
end

function X.Update(force)
    if X.practice then return end                            -- (a level is played: your board waits)
    local N = X.Bell()
    local db, today, now = DB(), Today(), Now()
    local key = (ns.Market.noted or 0) .. "|" .. N .. "|" .. (db.knock or 0)
    if key == X.done and not force then return end
    X.done = key
    if not db.from then
        -- Before the bell: a price for each day you read the house before today, from the Market's days (each day
        -- the bell at its midnight); each good is left marked at its last price before today, and the day you are
        -- in rings the first bell. (What happened on those days is history: no lessons, no buyouts, no word.)
        local byDay = DayPrices()
        local marks, refs = {}, db.ref
        for _, day in ipairs(ReadDays()) do
            local reads = byDay[day] or {}
            if day < today then
                if not db.final or day > db.final then
                    local d = day * X.PER_DAY
                    local moves, most = LevelMoves(marks, refs, reads)
                    local sky = db.closes.sky
                    local prev = sky and sky[#sky]
                    local days = prev and math.max(0, (d - prev.d) / X.PER_DAY) or 0
                    if prev then Ring(db, days) end
                    Reckon(db, d, moves, most, days)
                    Lapse(db)
                    db.final = day
                end
                for id, p in pairs(reads) do
                    marks[id] = p
                    refs[id] = refs[id] or p
                end
            end
        end
        db.marks = marks
        db.from, db.now, db.rung = today * 86400 - 1, {}, db.rung or 0
    end
    local since = db.at or db.from
    local fresh = Reads(since)
    local knocked = db.knock and db.knock > since             -- (at a back room's house: being there rings it)
    if (next(fresh) or knocked) and (not db.bell or N > db.bell) then   -- the bell rings
        if db.bell then                                       -- what the last one counted is marked
            for id, v in pairs(db.now) do db.marks[id] = v end
            db.from = since
            local kept = ns.db.auctionHistory or {}
            for id in pairs(db.marks) do if not kept[id] then db.marks[id], db.ref[id] = nil, nil end end
        end
        for id, v in pairs(db.marks) do db.ref[id] = db.ref[id] or v end
        local reads = Reads(db.from)
        local moves, most = LevelMoves(db.marks, db.ref, reads)
        local sky = db.closes.sky
        local prev = sky and sky[#sky]
        local days = prev and math.max(0, (N - prev.d) / X.PER_DAY) or 0
        db.since, db.bell, db.rung = days, N, (db.rung or 0) + 1
        db.news = { bell = N, lines = {} }
        Tell("bell", N)
        if db.rumour and db.rumour.bell < N then              -- the word told at the bell before: true, or nothing
            local r = db.rumour
            local move = (r.comes and X.RUMOUR.move or -X.RUMOUR.miss) * (r.up and 1 or -1)
            db.settled = { bell = N, key = r.key, up = r.up, came = r.comes, move = move }
            db.rumour = nil
            News(db, X.SettledText(db.settled))
            X.Learn("rumour")
        end
        if prev then Ring(db, days) end
        if db.rung >= 2 then X.Learn("pace") end
        Reckon(db, N, moves, most, days)
        Lapse(db)
        Happened(db, N)
        Daily(db, today, N)
        db.now, db.at = reads, now
    elseif db.bell == N then                                  -- the same bell, as more prices come in
        local reads = Reads(db.from)
        local moves, most = LevelMoves(db.marks, db.ref, reads)
        Reckon(db, N, moves, most, db.since or 0)
        db.now, db.at = reads, now
    end
    Calls(db)
    if not db.start and X.Price("sky") then
        db.start = { d = today, market = X.Price("sky") }
    end
    if db.start then
        Bust(db, today)
        if today - db.start.d >= 30 then X.Learn("market") end
        local share = X.Change("sky")
        if share and share <= -0.10 then X.Learn("crash") end
        for k in pairs(X.BY) do
            local list = X.Closes(k)
            local back = list[#list - 5]
            if back and list[#list].v >= back.v * 2 and (db.held[k] or db.shorts[k]) then X.Learn("bubble") end
        end
        for k in pairs(db.shorts) do
            local s = X.Change(k)
            if s and s >= X.CHASE then X.Learn("squeeze") end
        end
        local sky = db.closes.sky
        local d = db.bell or (sky and sky[#sky] and sky[#sky].d)
        local w = db.worth
        if d then
            Put(w, d, 0, {})
            if w[#w].d == d then w[#w].v = X.Worth() end
        end
    end
end

-- A house's prices, oldest first; its price now (nil before any reading)
function X.Closes(key) return DB().closes[key] or {} end
function X.Price(key)
    local list = X.Closes(key)
    return list[#list] and list[#list].v or nil
end

-- Where a house went on its last day: the change as a share (+0.03 = 3% up), how many goods it moved on, the day
function X.Change(key)
    local list = X.Closes(key)
    local last, prev = list[#list], list[#list - 1]
    if not (last and prev and prev.v > 0) then return nil end
    return (last.v - prev.v) / prev.v, last.n or 0, last.d
end

-- How far a house moves at a usual bell: the mean of its last ten moves, as a share (at least one in a hundred)
function X.Swing(key)
    local list, sum, n = X.Closes(key), 0, 0
    for i = math.max(2, #list - 9), #list do
        if list[i - 1].v > 0 then sum = sum + math.abs(list[i].v - list[i - 1].v) / list[i - 1].v; n = n + 1 end
    end
    return math.max(0.01, n > 0 and sum / n or 0.02)
end

-- What a put costs for one share: more when the house swings, when the price is near, the longer it runs
-- (a rough rule of thumb, not the formula banks use: about 0.4 x swing x the square root of the days)
function X.Premium(key, strike)
    local p = X.Price(key)
    if not p then return nil end
    local spread = X.Swing(key) * math.sqrt(X.PUT_BELLS)
    local near = 0.4 * spread * p
    local z = math.max(0, p - strike) / (p * spread)
    return math.max(p * 0.002, near * math.exp(-z * z / 2))
end

-- A price to read: one decimal ("104.2"), two under ten
function X.Fmt(v)
    v = v or 0
    return (math.abs(v) < 10 and "%.2f" or "%.1f"):format(v)
end

-- Chits to read: whole ones
function X.Chits(v) return L["%d chits"]:format(math.floor((v or 0) + 0.5)) end

-- A change as a share, in its colour: "+3.1%" green, "-2.0%" red, "0%" grey
function X.ShareText(share)
    if not share or math.abs(share) < 0.0005 then return GREY .. "0%|r" end
    return (share > 0 and (GREEN .. "+") or (RED .. "-")) .. ("%.1f"):format(math.abs(share) * 100) .. "%|r"
end

-- Chits gained or lost, in its colour: "+12 chits" green, "-3 chits" red
function X.GainText(v)
    if math.abs(v or 0) < 0.5 then return GREY .. X.Chits(0) .. "|r" end
    return (v > 0 and (GREEN .. "+") or (RED .. "-")) .. X.Chits(math.abs(v)) .. "|r"
end

---------------------------------------------------------------------------
-- Your chits and what you hold
---------------------------------------------------------------------------
-- Your standing with the Steamwheedle Cartel: which rank (1 Neutral to 5 Exalted), the rank, your points, and
-- the rank after it (nil at the top)
function X.Standing(rep)
    rep = rep or DB().rep or 0
    local at = 1
    for i, s in ipairs(X.STANDINGS) do if rep >= s.at then at = i end end
    return at, X.STANDINGS[at], rep, X.STANDINGS[at + 1]
end

-- A rank's name, as the game names it for any reputation (in the game's own language), in its colour
function X.StandingName(s)
    local name = _G and _G["FACTION_STANDING_LABEL" .. s.id]
    return s.colour .. ((type(name) == "string" and name ~= "") and name or s.name) .. "|r"
end

-- Standing earned: a rank reached is said along the top; Friendly brings its lesson
function X.Rep(n)
    if X.practice then return end
    local db = DB()
    local was = X.Standing(db.rep)
    db.rep = (db.rep or 0) + n
    local now, s = X.Standing(db.rep)
    if now > was then
        Tell("rose", now)
        News(db, GOLD .. L["The Steamwheedle Cartel now counts you %s: the Broker's cut is %s."]:format(X.StandingName(s) .. GOLD, X.Pct(X.Fee("sky"))) .. "|r")
        X.Learn("credit")
    end
end

-- The cut on a house: one in a hundred, three in the back room; a twentieth less for each rank of your standing
function X.Fee(key, rep)
    local h = X.BY[key]
    return (h and h.inside and X.GOBLIN_FEE or X.FEE) * (1 - X.DISCOUNT * (X.Standing(rep) - 1))
end

-- A shell: what it holds is worth (the middle of its two houses' prices), and its gap against that
function X.Inside(key)
    local h, list = X.BY[key], X.Closes(key)
    local last = list[#list]
    if not (h and h.inside and last) then return nil end
    local g = last.g or X.SHELL.usual
    return last.v / (1 + g), g
end

-- Whether you are at the back room: a neutral auction house (Booty Bay, Gadgetzan, Everlook)
X.NEUTRAL_MAPS = { [1434] = true, [1446] = true, [1452] = true }
function X.AtGoblins()
    local ok, map = pcall(C_Map and C_Map.GetBestMapForUnit or function() end, "player")
    return ok and X.NEUTRAL_MAPS[ns.Plain(map) or 0] == true
end

-- A short's worth to you now: what was set aside, less what buying the shares back costs
function X.ShortWorth(key)
    local s = DB().shorts[key]
    if not s then return 0 end
    return s.set - s.n * (X.Price(key) or 0)
end

-- A put's worth if used now: what the price is under its strike, for each share
function X.PutWorth(p) return math.max(0, p.strike - (X.Price(p.key) or p.strike)) * p.n end

-- What you are worth: your chits, your shares and coins at today's price, your shorts and your puts
function X.Worth()
    local db = DB()
    local worth = db.chits
    for key, h in pairs(db.held) do worth = worth + h.n * (X.Price(key) or 0) end
    for key in pairs(db.shorts) do worth = worth + X.ShortWorth(key) end
    for _, p in ipairs(db.puts) do worth = worth + X.PutWorth(p) end
    return worth
end

-- How your worth went since the day before: a share and the chits, or nil
function X.WorthChange()
    local w = DB().worth
    local last, prev = w[#w], w[#w - 1]
    if not (last and prev and prev.v > 0) then return nil end
    return (last.v - prev.v) / prev.v, last.v - prev.v
end

-- How you did since you started, and how the whole market (the Skyborne fund) did: two shares, or nil
function X.Score()
    local db = DB()
    if not db.start then return nil end
    local you = X.Worth() / X.START - 1
    local now, was = X.Price("sky"), db.start.market
    return you, (now and was and was > 0) and (now / was - 1) or 0
end

function X.Held(key)
    local h = DB().held[key]
    return h and h.n or 0, h and h.paid or 0
end

function X.Short(key) return DB().shorts[key] end

-- Whether the Broker lends shares and sells puts yet: once the cartel counts you Friendly
function X.Unlocked() return X.practice ~= nil or (X.Standing()) >= 2 end   -- (a level lends and sells puts)
function X.LockedText()
    return L["The Broker lends shares and sells puts once the Steamwheedle Cartel counts you %s."]:format(X.StandingName(X.STANDINGS[2]))
end

-- The most of it a trade can be for: what you hold to sell, what you owe to buy back (nil: as many as you like)
function X.Most(how, key)
    if how == "sell" then return math.max(1, (X.Held(key))) end
    local s = DB().shorts[key]
    if how == "cover" then return math.max(1, s and s.n or 1) end
    return nil
end

local function Traded()
    local db, today = DB(), Today()
    if not db.trades or db.trades.d ~= today then db.trades = { d = today, n = 0 } end
    db.trades.n = db.trades.n + 1
    if db.trades.n >= 5 then X.Learn("fees") end
end

-- The trades: buy and sell shares (or coins), short and cover, buy a put at today's price ("put") or a tenth
-- under it ("putlow"). What a trade would do, before it is done: { cost = chits it takes (less is given back),
-- cut, after = your chits after, worst = the most it could lose, why = what stops it, or nil }
X.HOWS = { "buy", "sell", "short", "cover", "put", "putlow" }
function X.Can(how, key)
    local h, db = X.BY[key], DB()
    if not (h and X.Price(key)) then return false end
    if how == "buy" then return true end
    if how == "sell" then return X.Held(key) > 0 end
    if h.coin and (how == "short" or how == "put" or how == "putlow") then return false end
    if how == "cover" then return db.shorts[key] ~= nil end
    return X.Unlocked()
end

function X.Strike(how, key)
    local p = X.Price(key)
    return p and (how == "putlow" and p * 0.9 or p) or nil
end

function X.Quote(how, key, n)
    local db, h, p = DB(), X.BY[key], X.Price(key)
    n = math.max(1, math.floor(n or 1))
    if not (h and p) then return { why = L["No prices yet: read the auction house first."] } end
    local q = { n = n, price = p }
    local fee = X.Fee(key)
    if how == "buy" then
        q.cut = n * p * fee
        q.cost = n * p + q.cut
        q.worst = q.cost
    elseif how == "sell" then
        local held, paid = X.Held(key)
        if held < n then q.why = L["You hold no shares of it."] end
        q.cut = n * p * fee
        q.cost = -(n * p - q.cut)
        q.gain = held >= n and (n * p - q.cut - paid * n / held) or nil
    elseif how == "short" then
        if h.coin then q.why = L["Nobody lends Mrglcoin. Nobody would ever get it back."] end
        q.cut = n * p * fee
        q.cost = n * p * X.MARGIN + q.cut
        q.set = n * p * (1 + X.MARGIN)
        q.worst = nil                                         -- (no ceiling: said in words)
    elseif how == "cover" then
        local s = db.shorts[key]
        if not s or s.n < n then q.why = L["You are not short of it."]; n = s and s.n or n end
        q.cut = n * p * fee
        local set = s and s.set * n / s.n or 0
        q.cost = n * p + q.cut - set
        q.gain = s and (s.at * n / s.n - n * p - q.cut) or 0
    else
        if h.coin then q.why = L["Nobody sells puts on Mrglcoin."] end
        q.strike = X.Strike(how, key)
        q.each = X.Premium(key, q.strike)
        q.cut = n * q.each * fee
        q.cost = n * q.each + q.cut
        q.worst = q.cost
    end
    if not q.why and X.practice and X.practice.done then
        q.why = L["The lesson is over: play it again, or go back to the lessons."]
    end
    if not q.why and h.inside and not (X.practice or X.AtGoblins()) then
        q.why = L["The back room trades only at Booty Bay, Gadgetzan and Everlook."]
    end
    if not q.why and X.Stale() then
        q.why = L["The board waits for the next bell: read the auction house and it rings."]
    end
    if not q.why and (how == "short" or how == "put" or how == "putlow") and not X.Unlocked() then
        q.why = X.LockedText()
    end
    if not q.why and q.cost > 0 and db.chits < q.cost then
        q.why = L["Not enough chits: it costs %s."]:format(X.Chits(q.cost))
    end
    q.after = db.chits - q.cost
    return q
end

function X.Trade(how, key, n)
    local q = X.Quote(how, key, n)
    if q.why then return false, q.why end
    local db, p, h = DB(), q.price, X.BY[key]
    n = q.n
    db.chits = db.chits - q.cost
    if db.did then db.did[how .. ":" .. key] = (db.did[how .. ":" .. key] or 0) + n end   -- (a level: what you did)
    if how == "buy" then
        local held = db.held[key] or { n = 0, paid = 0 }
        held.n, held.paid = held.n + n, held.paid + q.cost
        db.held[key] = held
        if h.coin then X.Learn("nothing")
        elseif h.inside then X.Learn("discount")
        elseif h.side ~= "Skyborne" then X.Learn("risk") end
        local share = X.Change(key)
        if share and share >= X.CHASE then X.Learn("chase") end
        if held.n * p > X.Worth() / 2 then X.Learn("spread") end
    elseif how == "sell" then
        local held = db.held[key]
        held.paid = held.paid * (held.n - n) / held.n
        held.n = held.n - n
        if held.n == 0 then db.held[key] = nil end
    elseif how == "short" then
        local s = db.shorts[key] or { n = 0, at = 0, set = 0 }
        s.n, s.at, s.set = s.n + n, s.at + n * p, s.set + q.set
        db.shorts[key] = s
        X.Learn("short")
    elseif how == "cover" then
        local s = db.shorts[key]
        s.set, s.at = s.set * (s.n - n) / s.n, s.at * (s.n - n) / s.n
        s.n = s.n - n
        if s.n == 0 then db.shorts[key] = nil end
    else
        db.puts[#db.puts + 1] = { key = key, strike = q.strike, n = n, left = X.PUT_BELLS, paid = q.cost }
        if X.Held(key) > 0 then X.Learn("insurance") end
    end
    Traded()
    local w = db.worth
    if w[#w] and w[#w].d == db.bell then w[#w].v = X.Worth() end
    return true
end

-- One share, as before
function X.Buy(key) return X.Trade("buy", key, 1) end
function X.Sell(key) return X.Trade("sell", key, 1) end

-- Use a put now, before it runs out: it pays what the price is under its strike
function X.UsePut(i)
    local db = DB()
    local p = db.puts[i]
    if not p then return false end
    if db.done then return false, L["The lesson is over: play it again, or go back to the lessons."] end
    local pays = X.PutWorth(p)
    if pays <= 0 then return false, L["The price is above the put's price: it would pay nothing now."] end
    db.chits = db.chits + pays
    table.remove(db.puts, i)
    Traded()
    return true
end

-- How much of it the d-pad asks for next: one at a time to ten, then round lots of ten
function X.Step(n, way)
    n = n or 1
    if way > 0 then return n < X.LOT and n + 1 or n + X.LOT end
    if n <= 1 then return 1 end
    return n <= X.LOT and n - 1 or n - X.LOT
end

---------------------------------------------------------------------------
-- Lessons
---------------------------------------------------------------------------
-- Learn a lesson (once): true when it is new. The newest is said along the top until you open the book.
function X.Learn(key)
    if X.practice then return false end                      -- (a level teaches by playing; the book is your board's)
    local db = DB()
    if not X.LESSON[key] or db.lessons[key] then return false end
    db.lessons[key] = Today()
    X.fresh = key
    X.Rep(X.REP.lesson)
    return true
end

-- How often a big rise on this board fell back within five days of prices: falls, rises
function X.Chased()
    local rises, falls = 0, 0
    for key in pairs(X.BY) do
        local list = X.Closes(key)
        for i = 2, #list do
            if list[i - 1].v > 0 and (list[i].v - list[i - 1].v) / list[i - 1].v >= X.CHASE then
                rises = rises + 1
                for j = i + 1, math.min(#list, i + 5) do
                    if list[j].v < list[i].v then falls = falls + 1; break end
                end
            end
        end
    end
    return falls, rises
end

-- The lessons you learned, in the book's order
function X.Learned()
    local out, db = {}, DB()
    for _, l in ipairs(X.LESSONS) do if db.lessons[l.key] then out[#out + 1] = l end end
    return out
end

-- A lesson in full: what the Broker says, and what the wider world calls it
function X.LessonText(l)
    local lines = { l.text }
    if l.key == "chase" then
        local falls, rises = X.Chased()
        if rises > 0 then lines[#lines + 1] = GREY .. L["On your board: %d of %d big rises fell back within five bells."]:format(falls, rises) .. "|r" end
    end
    lines[#lines + 1] = GOLD .. L["In the wider world: %s."]:format(l.world) .. "|r"
    return table.concat(lines, "\n")
end

-- Choosing a house: a thin day teaches the lesson about thin markets
function X.Chose(key)
    local share, n = X.Change(key)
    if share and not X.BY[key].coin and n > 0 and n < X.THIN then X.Learn("thin") end
end

---------------------------------------------------------------------------
-- What the board says
---------------------------------------------------------------------------
local function GoodName(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local ok, name = pcall(get, id)
    if ok and type(name) == "string" and name ~= "" and not ns.IsSecret(name) then return name end
    return nil
end

-- The trader's word on the last bell: about the good that moved most, or that little moved (an Alliance house that
-- bought back: that); the coin's promoter by what its bell did; a shell's by its gap
function X.Headline(key)
    local h = X.BY[key]
    local list = X.Closes(key)
    local last = list[#list]
    if h.coin then
        if not last then return nil end
        if last.e then return h[last.e] end
        local share = X.Change(key)
        if not share or math.abs(share) < 0.005 then return h.still end
        return share > 0 and h.up or h.down
    end
    if h.inside then
        if not last then return nil end
        if last.e then return X.BACK_ROOM[last.e] end
        local g = last.g or X.SHELL.usual
        return g <= -0.15 and X.BACK_ROOM.deep or g >= -0.03 and X.BACK_ROOM.close or X.BACK_ROOM.usual
    end
    local live, done = X.Word(key)
    if live then return X.WordText(live) end
    if done then return X.SettledText(done) end
    if last and last.e == "buyback" then return X.BOUGHT_BACK end
    local m = last and last.m and { id = last.m, share = last.s or 0 }
    local name = m and GoodName(m.id)
    if not name then return not h.still:find("%%s") and h.still or nil end   -- (nothing of its own read yet)
    if math.abs(m.share) < 0.005 then return h.still:find("%%s") and h.still:format(name) or h.still end
    return (m.share > 0 and h.up or h.down):format(name)
end

-- What you carry of a house's goods that sells well above its usual price: lines, the best first (selling
-- hints only: what to let go while it is dear, never what to buy)
X.HOT = 0.15
function X.Hot(key, limit)
    if X.practice then return {} end
    local found, M = {}, ns.Market
    local count = (C_Item and C_Item.GetItemCount) or GetItemCount
    for id in pairs(ns.db.auctionHistory or {}) do
        local houses = X.Houses(id)
        if houses and houses[key] and count then
            local ok, n = pcall(count, id)
            local trend = ok and type(n) == "number" and n > 0 and M.Trend(id)
            if trend and trend >= X.HOT then found[#found + 1] = { id = id, n = n, trend = trend } end
        end
    end
    table.sort(found, function(a, b) if a.trend ~= b.trend then return a.trend > b.trend end return a.id < b.id end)
    local out = {}
    for _, f in ipairs(found) do
        local name = GoodName(f.id)
        if name and #out < (limit or 3) then
            out[#out + 1] = GOLD .. L["%s x%d: %d%% above its usual price, a good time to sell some."]:format(name, f.n,
                math.floor(f.trend * 100 + 0.5)) .. "|r"
        end
    end
    return out
end

-- How a house behaves, in words
local function Pct(v) return ("%g%%"):format(math.floor(v * 10000 + 0.5) / 100) end
X.Pct = Pct
function X.Temper(h)
    if h.side == "Horde" then
        return L["Horde: borrows to grow, so it moves %s times as far as its goods and grows %s a day."]:format("1.5", Pct(X.GROW.Horde))
    end
    if h.side == "Alliance" then
        return L["Alliance: plays safe, moving %s times as far as its goods. Pays %s a day of what you hold; after a fall of %s at a bell, buys back half."]:format("0.6", Pct(X.DIVIDEND), Pct(X.BUYBACK))
    end
    if h.inside then
        local a, b = X.BY[h.inside[1]].name, X.BY[h.inside[2]].name
        local worth, gap = X.Inside(h.key)
        local where = L["Trades only at Booty Bay, Gadgetzan and Everlook, for a %s cut."]:format(Pct(X.Fee(h.key)))
        if not worth then return L["A shell holding %s and %s."]:format(a, b) .. " " .. where end
        local pct = ("%d%%"):format(math.floor(math.abs(gap) * 100 + 0.5))
        local priced = gap < 0 and L["%s under"]:format(pct) or L["%s over"]:format(pct)
        return L["A shell holding %s and %s, worth %s; priced %s that."]:format(a, b, X.Fmt(worth), priced) .. " " .. where
    end
    if h.coin then return L["Nothing behind it: at each bell it swings as the lake's mood takes it."] end
    return L["The whole market: it moves as its goods do and grows %s a day."]:format(Pct(X.GROW.Skyborne))
end

-- The page's list: your account first; then what you hold (shares, shorts, puts); then the board: the whole
-- market, your side's houses, the other side's, the back room's shells (first, when you are there), and the coin
function X.List()
    X.Update()
    if X.Price("sky") then X.Learn("index") end            -- (the first lesson: what the board is)
    local db = DB()
    local out = { { key = "account", id = "account", count = 0, account = true } }
    local order = {}
    if X.practice then                                     -- a level: its own few houses
        for _, key in ipairs(X.LEVELS[db.practice].houses) do order[#order + 1] = X.BY[key] end
    else
        local ok, mine = pcall(UnitFactionGroup or function() end, "player")
        mine = ok and ns.Plain(mine) or nil
        local goblins = X.AtGoblins()
        local function Add(side)
            for _, h in ipairs(X.HOUSES) do if h.side == side then order[#order + 1] = h end end
        end
        order[1] = X.BY.sky
        if goblins then Add("Goblin") end                  -- (at the back room: its shells first)
        local other = mine == "Horde" and "Alliance" or "Horde"
        Add(mine == "Horde" and "Horde" or "Alliance")
        Add(other)
        if not goblins then Add("Goblin") end
        order[#order + 1] = X.COIN
    end
    for _, h in ipairs(order) do
        if db.held[h.key] then out[#out + 1] = { key = "h:" .. h.key, id = "h:" .. h.key, count = 0, x = h, holding = "shares" } end
    end
    for _, h in ipairs(order) do
        if db.shorts[h.key] then out[#out + 1] = { key = "s:" .. h.key, id = "s:" .. h.key, count = 0, x = h, holding = "short" } end
    end
    for i, p in ipairs(db.puts) do
        out[#out + 1] = { key = "p:" .. i .. ":" .. p.key, id = "p:" .. i, count = 0, x = X.BY[p.key], holding = "put", put = p, at = i }
    end
    for _, h in ipairs(order) do out[#out + 1] = { key = h.key, id = h.key, count = 0, x = h } end
    return out
end

-- The lesson book's list: every lesson, in the book's order, each a level to play. learned: the Broker taught it
-- on your board; passed: you passed its level; level: its practice board (X.LEVELS).
function X.Book()
    X.fresh = nil
    local out, db = {}, Real()
    for _, l in ipairs(X.LESSONS) do
        out[#out + 1] = { key = "l:" .. l.key, id = "l:" .. l.key, count = 0, lesson = l, level = X.LEVELS[l.key],
                          learned = db.lessons[l.key] ~= nil, passed = db.passed[l.key] ~= nil }
    end
    return out
end

-- The tape on the Exchange: each house's mark, price and last move, and the coin's
function X.TapeText()
    local parts = {}
    local all = {}
    for _, h in ipairs(X.HOUSES) do all[#all + 1] = h end
    all[#all + 1] = X.COIN
    for _, h in ipairs(all) do
        local v = X.Price(h.key)
        if v then
            parts[#parts + 1] = "|cffffffff" .. h.tick .. "|r " .. GREY .. X.Fmt(v) .. "|r " .. X.ShareText(X.Change(h.key))
        end
    end
    return table.concat(parts, "      ")
end

-- A thing said once along the top: it stays X.HOLD seconds from when it was first shown, then makes room
local function Once(slot)
    local v = X[slot]
    if not v then return nil end
    local now = GetTime and GetTime() or 0
    X.shown = X.shown or {}
    if not X.shown[slot] then X.shown[slot] = now
    elseif now - X.shown[slot] >= X.HOLD then
        X[slot], X.shown[slot] = nil, nil
        return nil
    end
    return v
end

-- The Broker, along the top: a margin call first, a new stake, a buyout, a rank reached, the bell, word from the
-- road (each for a few seconds); then a new lesson until you open the book; else your worth and how you do
-- against the market
function X.Says()
    local db = DB()
    local called = Once("called")
    if called then return RED .. L["Margin call: your short of %s was bought back."]:format(X.BY[called].name) .. "|r" end
    local own = not X.practice                               -- (a level played: your own board's bell and stake wait)
    if own and Once("staked") then
        return GOLD .. L["The Broker staked you again: %s, and your score starts over."]:format(X.Chits(X.START)) .. "|r"
    end
    local bought = Once("boughtOut")
    if bought then
        return GOLD .. L["Bought out: what you had in %s was settled at its full worth."]:format(X.BY[bought].name) .. "|r"
    end
    local rose = Once("rose")
    if rose and X.STANDINGS[rose] then
        return GOLD .. L["The Steamwheedle Cartel now counts you %s: the Broker's cut is %s."]:format(X.StandingName(X.STANDINGS[rose]) .. GOLD, X.Pct(X.Fee("sky", Real().rep))) .. "|r"
    end
    if X.bell and X.bell ~= X.Bell() then X.bell = nil end
    if own and Once("bell") then return GOLD .. L["The bell: new prices on the board."] .. "|r" end
    local word = Once("word")
    if word and db.rumour and db.rumour.key == word then return X.WordText(db.rumour) end
    if X.practice then return X.LevelSays() end
    if X.fresh and X.LESSON[X.fresh] then
        return GOLD .. L["New lesson: %s, under Lessons."]:format(X.LESSON[X.fresh].title) .. "|r"
    end
    local you, market = X.Score()
    if not you then return L["No prices yet: read all prices and the board opens."] end
    if X.Stale() then return L["The board waits for the next bell: read the auction house and it rings."] end
    return L["Worth %s: you %s, the whole market %s since you started."]:format(X.Chits(X.Worth()),
        X.ShareText(you), X.ShareText(market)) .. GREY .. "  ·  " .. L["%s to spend"]:format(X.Chits(db.chits)) .. "|r"
end

---------------------------------------------------------------------------
-- Lessons you can play
---------------------------------------------------------------------------
-- Every lesson is a level: a practice board with a few houses, a thousand chits and a task. Its prices are
-- written out bell by bell (tape), so the same level always plays the same, and it is traded by the rules above:
-- the cut, payments, the borrowing fee, puts running down, margin calls, raids and buyouts. You ring each bell.
-- When the last has rung you may still trade at its prices; then you close the lesson, the task is passed or it
-- is not, and either way the Broker says what it teaches.
-- A level: houses = the ones on its board, in order; tape = { [house] = its prices, oldest first }; shown = how
-- many of them stand on the board at the start (1 unless said: the ones before the last are its history), the
-- rest are the bells to ring; days = what a bell stands for (1); n = { [house] = goods it moved on, by price }
-- (thirty unless said); e = { [house] = { [price] = what happened then } }; g = { [house] = a shell's gap, by
-- price }; holds = { [house] = shares you start with } (paid: what they cost you, else the first price shown),
-- owes = { [house] = shares you start short of }; rep = your standing there (none: the plain cut); word = word
-- from the road { key, up, comes, at = bells rung before it is told (0: at the start) }; task = what to do, and
-- why; goal(board) = whether it is passed, asked when the lesson is closed. Every level starts worth a thousand
-- chits.
-- All of shorts and puts is open on a practice board, whatever your standing: a level is where to try them.
local function Did(db, how, key) return (db.did[how .. ":" .. key] or 0) > 0 end
local function Has(db, key) return db.held[key] and db.held[key].n or 0 end
local function Insured(db, key) return Did(db, "put", key) or Did(db, "putlow", key) end
local function Name(key) return X.BY[key].name end
local function Rank(i)
    local s = X.STANDINGS[i]
    local name = _G and _G["FACTION_STANDING_LABEL" .. s.id]
    return (type(name) == "string" and name ~= "") and name or s.name
end
local flat = { 100, 100, 100, 100, 100, 100, 100 }

X.LEVELS = {
    index = { houses = { "sky", "durotar", "stormwind" },
        tape = { sky = { 100, 101, 100.5, 102 }, durotar = { 100, 103, 99, 104 }, stormwind = { 100, 100.8, 100.2, 101.2 } },
        task = L["Choose %s and buy a share of it. Then ring the bell three times and watch each house move as its goods did."]:format(Name("sky")),
        goal = function(db) return Has(db, "sky") >= 1 end },
    risk = { houses = { "durotar", "deeprock" },
        tape = { durotar = { 100, 106.1, 96.7, 104, 100.9 }, deeprock = { 100, 102.4, 98.7, 101.6, 100.4 } },
        task = L["%s and %s trade the same ore. Buy 4 shares of each, ring the bell four times, and see which of the two swings further."]:format(Name("durotar"), Name("deeprock")),
        goal = function(db) return Has(db, "durotar") >= 1 and Has(db, "deeprock") >= 1 end },
    spread = { houses = { "durotar", "mulgore", "stormwind", "moonwell" },
        tape = { durotar = { 100, 101, 80, 82 }, mulgore = { 100, 101.5, 102, 103.5 },
                 stormwind = { 100, 100.5, 101, 101.5 }, moonwell = { 100, 100.4, 101.2, 101.8 } },
        task = L["Spread your thousand chits over at least three of these houses, then ring the bell three times. One house has a very bad day: end worth at least 930 chits."],
        goal = function(db)
            local n = 0
            for _ in pairs(db.held) do n = n + 1 end
            return n >= 3 and X.Worth() >= 930
        end },
    fees = { houses = { "sky" }, tape = { sky = { 100, 100.5, 101, 101.5, 102 } },
        task = L["Buy 5 shares of %s and hold them while the bell rings four times. Every trade pays the Broker his cut, so make no more than two trades and end worth more than 1000 chits."]:format(Name("sky")),
        goal = function(db) return db.trades.n >= 1 and db.trades.n <= 2 and X.Worth() > 1000 end },
    chase = { houses = { "durotar", "stormwind" }, shown = 3,
        tape = { durotar = { 100, 101, 116, 111, 108, 109 }, stormwind = { 100, 100.5, 101, 101.5, 102, 102.5 } },
        task = L["%s just jumped 15%% at one bell. A price that has jumped often falls back some. Leave it alone, buy %s or nothing, and ring the bell three times."]:format(Name("durotar"), Name("stormwind")),
        goal = function(db) return not Did(db, "buy", "durotar") and X.Worth() >= 1000 end },
    thin = { houses = { "durotar", "mulgore" }, shown = 2,
        tape = { durotar = { 100, 112, 104, 101, 100 }, mulgore = { 100, 103, 104, 105.5, 106.5 } },
        n = { durotar = { 30, 2, 30, 30, 30 } },
        task = L["%s rose 12%% on 2 goods; %s rose 3%% on 30. A move on few goods tells you less. Buy the one you trust, ring the bell three times, and end worth more than 1000 chits."]:format(Name("durotar"), Name("mulgore")),
        goal = function() return X.Worth() > 1000 end },
    compound = { houses = { "stormwind" }, days = 14, tape = { stormwind = flat },
        task = L["Buy 9 shares of %s. Each bell here stands for two weeks, and the house pays you at every one. Buy another share whenever the payments add up to its price, and hold at least 11 after six bells."]:format(Name("stormwind")),
        goal = function(db) return Has(db, "stormwind") >= 11 end },
    market = { houses = { "sky", "durotar", "mulgore", "stormwind" },
        tape = { sky = { 100, 101, 102, 103, 104, 105, 106 }, durotar = { 100, 108, 97, 104, 95, 103, 99 },
                 mulgore = { 100, 95, 99, 104, 100, 96, 101 }, stormwind = { 100, 99, 101, 100, 102, 101, 103 } },
        task = L["Six bells. %s holds a little of everything and climbs slowly, while the houses jump about. Holding it is the score to beat: end worth at least 1030 chits."]:format(Name("sky")),
        goal = function() return X.Worth() >= 1030 end },
    nothing = { houses = { "mrgl", "stormwind" },
        tape = { mrgl = { 10, 12, 15, 11, 7, 6.5 }, stormwind = { 100, 100.3, 100.6, 100.9, 101.2, 101.5 } },
        task = L["Mrglcoin follows no goods: it is worth what the next buyer pays. Buy 9 coins and no more, ring the bell five times, and see what they are worth at the end."],
        goal = function(db) return Did(db, "buy", "mrgl") and X.Worth() >= 930 end },
    rug = { houses = { "mrgl" }, tape = { mrgl = { 10, 13, 17, 2.5, 2.6 } }, e = { mrgl = { [4] = "rug" } },
        task = L["Mrglcoin is climbing. Buy 10 coins and sell them before its promoter leaves with the money: no bell warns you. End worth at least 1000 chits."],
        goal = function(db) return Did(db, "buy", "mrgl") and X.Worth() >= 1000 end },
    short = { houses = { "durotar" }, tape = { durotar = { 100, 96, 91, 88 } },
        task = L["%s is falling. Sell 4 shares short: open the trade and change its kind to %s. Ring the bell three times, then buy them back with %s, and keep the difference."]:format(Name("durotar"), L["Sell short"], L["Buy back"]),
        goal = function(db) return Did(db, "short", "durotar") and not db.shorts.durotar and X.Worth() > 1000 end },
    margin = { houses = { "durotar" }, tape = { durotar = { 100, 108, 121, 135 } },
        task = L["Sell 4 shares of %s short (%s), then ring the bell three times. The price rises against you: buy back early, or watch what the Broker does when what you set aside runs low."]:format(Name("durotar"), L["Sell short"]),
        goal = function(db) return Did(db, "short", "durotar") and not db.shorts.durotar end },
    squeeze = { houses = { "durotar" }, tape = { durotar = { 100, 111, 123, 120 } }, owes = { durotar = 4 },
        word = { key = "durotar", up = true, comes = true },
        task = L["You are short 4 shares of %s, and word from the road says it will rise. Every short seller must buy back, and their buying lifts the price further. Buy yours back before it runs away: end worth at least 940 chits."]:format(Name("durotar")),
        goal = function(db) return not db.shorts.durotar and X.Worth() >= 940 end },
    insurance = { houses = { "durotar" }, tape = { durotar = { 100, 101, 84, 80 } }, holds = { durotar = 5 },
        word = { key = "durotar", up = false, comes = true },
        task = L["You hold 5 shares of %s, and there is word of trouble. Insure them: open the trade, change its kind to %s, and take 5. Ring the bell three times and see what the put is worth then."]:format(Name("durotar"), L["Put at today's price"]),
        goal = function(db) return Insured(db, "durotar") and X.Worth() >= 940 end },
    decay = { houses = { "stormwind" }, tape = { stormwind = { 100, 100.5, 101, 100.8, 101.5, 102, 102.4 } },
        task = L["Buy a put on 5 shares of %s before the first bell: open the trade and change its kind to %s. Ring the bell six times. The price never falls under it: count its bells running out."]:format(Name("stormwind"), L["Put at today's price"]),
        goal = function(db) return Insured(db, "stormwind") and #db.puts == 0 end },
    crash = { houses = { "sky", "durotar", "stormwind" }, holds = { sky = 3, durotar = 3, stormwind = 3 },
        tape = { sky = { 100, 101, 88, 90, 93 }, durotar = { 100, 102, 82, 85, 90 }, stormwind = { 100, 100.5, 93, 95, 96.5 } },
        task = L["You hold 3 shares each of three houses. Ring the bell four times and sell nothing, whatever the board does: a fall is only a loss once you sell into it."],
        goal = function(db)
            return not (Did(db, "sell", "sky") or Did(db, "sell", "durotar") or Did(db, "sell", "stormwind"))
        end },
    bubble = { houses = { "mulgore" }, shown = 5, holds = { mulgore = 4 }, paid = { mulgore = 400 },
        tape = { mulgore = { 100, 118, 140, 171, 205, 228, 150, 121, 110 } },
        task = L["%s has doubled in five bells, and you hold 4 shares bought at 100. Nobody rings a bell at the top. Sell them while others still buy: end worth at least 950 chits."]:format(Name("mulgore")),
        goal = function(db) return Has(db, "mulgore") == 0 and X.Worth() >= 950 end },
    pace = { houses = { "sky" }, holds = { sky = 5 }, tape = { sky = { 100, 100.4, 100.9, 101.2 } },
        task = L["You hold 5 shares of %s. Ring the bell three times and make no trade. On the real board a bell rings at most once in two hours, when you read the auction house, so one look a day earns the same as watching all day."]:format(Name("sky")),
        goal = function(db) return db.trades.n == 0 end },
    growth = { houses = { "durotar", "stormwind" }, days = 4,
        tape = { durotar = { 100, 101, 102, 103, 104 }, stormwind = flat },
        task = L["Buy 4 shares of %s and 4 of %s, then ring the bell four times; each stands for four days. One house pays you chits, the other grows in price. Add up both at the end."]:format(Name("durotar"), Name("stormwind")),
        goal = function(db) return Has(db, "durotar") >= 1 and Has(db, "stormwind") >= 1 end },
    buyback = { houses = { "stormwind" }, shown = 3, tape = { stormwind = { 100, 101, 93, 96.9, 97.5 } },
        e = { stormwind = { [4] = "buyback" } },
        task = L["%s fell 8%% at the last bell. An Alliance house often buys back its own shares after a hard fall. Buy 5 shares and ring the bell twice."]:format(Name("stormwind")),
        goal = function(db) return Did(db, "buy", "stormwind") and X.Worth() > 1000 end },
    discount = { houses = { "slag", "durotar", "deeprock" },
        tape = { slag = { 85, 87.7, 91.4, 94.1 }, durotar = { 100, 101, 102, 103 }, deeprock = { 100, 100.5, 101, 101.5 } },
        g = { slag = { -0.15, -0.13, -0.10, -0.08 } },
        task = L["%s holds shares of %s and %s, yet sells 15%% under what they are worth. Buy 5 shares and ring the bell three times: watch the gap close."]:format(Name("slag"), Name("durotar"), Name("deeprock")),
        goal = function(db) return Did(db, "buy", "slag") and X.Worth() > 1000 end },
    panic = { houses = { "bolt", "mulgore", "stormwind" }, shown = 2,
        tape = { bolt = { 92, 70, 78, 84, 88 }, mulgore = flat, stormwind = flat },
        g = { bolt = { -0.08, -0.30, -0.22, -0.16, -0.12 } }, e = { bolt = { [2] = "raid" } },
        task = L["Guards raided %s, and its price fell by a quarter though what it holds did not change. Fear fades. Buy 5 shares and ring the bell three times."]:format(Name("bolt")),
        goal = function(db) return Did(db, "buy", "bolt") and X.Worth() > 1000 end },
    takeover = { houses = { "tide", "echo", "gnomeregan" },
        tape = { tide = { 90, 91, 100.5 }, echo = { 100, 100.2, 100.6 }, gnomeregan = { 100, 99.8, 100.4 } },
        g = { tide = { -0.10, -0.09, 0 } }, e = { tide = { [3] = "buyout" } },
        task = L["%s sells a tenth under what it holds. Buy 5 shares and ring the bell twice: someone is about to buy the whole shell at its full worth."]:format(Name("tide")),
        goal = function(db) return Did(db, "buy", "tide") and X.Worth() > 1000 end },
    rumour = { houses = { "durotar" }, tape = { durotar = { 100, 107, 106 } },
        word = { key = "durotar", up = true, comes = true },
        task = L["Word from the road says %s will rise. Buy 5 shares on the rumour, ring the bell, sell them when the news is out, and ring it once more."]:format(Name("durotar")),
        goal = function(db) return Did(db, "buy", "durotar") and Has(db, "durotar") == 0 and X.Worth() > 1000 end },
    credit = { houses = { "sky" }, rep = X.STANDINGS[5].at, tape = { sky = { 100, 100.6 } },
        task = L["Here the Steamwheedle Cartel counts you %s, so the Broker's cut is a fifth smaller. Buy 9 shares of %s and read the cut on the trade sheet before you confirm: without that standing it would be 9 chits. Then ring the bell."]:format(Rank(5), Name("sky")),
        goal = function(db) return Did(db, "buy", "sky") end },
    ruin = { houses = { "mrgl", "stormwind" },
        tape = { mrgl = { 10, 13, 1.5, 1.6 }, stormwind = { 100, 100.2, 100.4, 100.6 } }, e = { mrgl = { [3] = "rug" } },
        task = L["Mrglcoin may double, or its promoter may leave tonight. Buy some, but keep at least half your chits out of it, and ring the bell three times. End worth at least 500 chits: a trader who loses half must double what is left to get back."],
        goal = function(db) return Did(db, "buy", "mrgl") and X.Worth() >= 500 end },
}

-- A level's prices at one place on its tape, put on its board
local function Mark(P, lv, at)
    for _, key in ipairs(lv.houses) do
        local h = X.BY[key]
        local list = P.closes[key] or {}
        P.closes[key] = list
        local goods = (lv.n and lv.n[key] and lv.n[key][at]) or ((not (h.inside or h.coin)) and 30 or nil)
        Put(list, at, 0, { n = goods, e = lv.e and lv.e[key] and lv.e[key][at], g = lv.g and lv.g[key] and lv.g[key][at] },
            lv.tape[key][at])
    end
end

-- Word from the road on a level: the word told a bell ago is settled (the tape holds its move), and the
-- level's own is told when its bell has come
local function LevelWord(P, lv)
    local r = P.rumour
    if r and r.bell < P.bell then
        P.settled = { bell = P.bell, key = r.key, up = r.up, came = r.comes, move = 0 }
        P.rumour = nil
        News(P, X.SettledText(P.settled))
    end
    local w = lv.word
    if w and (w.at or 0) == P.rings then
        P.rumour = { key = w.key, up = w.up, comes = w.comes, bell = P.bell }
        News(P, X.WordText(P.rumour))
        Tell("word", w.key)
    end
end

-- The level being played: its lesson's key, or nil
function X.Playing() return X.practice and X.practice.practice or nil end

-- What the page shows of it: { key, lesson, task, rings = bells rung, bells = of how many, last = every bell
-- has rung (the next press closes the lesson), done = nil or { won, worth, first = passed for the first time } }
function X.Level()
    local P = X.practice
    if not P then return nil end
    return { key = P.practice, lesson = X.LESSON[P.practice], task = X.LEVELS[P.practice].task,
             rings = P.rings, bells = P.bells, last = P.rings >= P.bells, done = P.done }
end

-- A number that changes whenever a level's board does (the page's tape is made again by it)
function X.Stamp() return X.stamp or 0 end

-- Leave the level: your own board is back as you left it
function X.Leave()
    if not X.practice then return false end
    X.practice = nil
    X.stamp = X.Stamp() + 1
    return true
end

-- Play a lesson's level, from its start
function X.Play(key)
    local lv = X.LEVELS[key]
    if not (lv and X.LESSON[key]) then return false end
    local shown = lv.shown or 1
    local P = { practice = key, chits = X.START, held = {}, shorts = {}, puts = {}, closes = {}, worth = {},
                lessons = {}, read = {}, marks = {}, now = {}, ref = {}, passed = {}, clock = 2, rep = lv.rep or 0,
                did = {}, rings = 0, shown = shown, bells = #lv.tape[lv.houses[1]] - shown,
                trades = { d = Today(), n = 0 } }
    X.practice = P
    X.called, X.boughtOut, X.word = nil, nil, nil            -- (what your own board last said of these: in its news)
    for at = 1, shown do Mark(P, lv, at) end
    P.bell = shown
    P.news = { bell = P.bell, lines = {} }
    for k, n in pairs(lv.holds or {}) do
        local p = X.Price(k)
        P.held[k] = { n = n, paid = lv.paid and lv.paid[k] or n * p }
        P.chits = P.chits - n * p
    end
    for k, n in pairs(lv.owes or {}) do
        local p = X.Price(k)
        P.shorts[k] = { n = n, at = n * p, set = n * p * (1 + X.MARGIN) }
        P.chits = P.chits - n * p * X.MARGIN
    end
    P.start = { d = Today(), market = X.Price("sky") }
    LevelWord(P, lv)
    Put(P.worth, P.bell, 0, {}, X.Worth())
    X.stamp = X.Stamp() + 1
    return true
end

-- The lesson is closed: the task is passed or not. A level passed for the first time is kept on your account
-- and earns standing there.
local function Finish(P, lv)
    P.done = { won = lv.goal(P) and true or false, worth = X.Worth() }
    if not P.done.won then return end
    X.coins = true                                           -- (the sound of it)
    X.practice = nil
    local db = Real()
    if not db.passed[P.practice] then
        db.passed[P.practice] = Today()
        P.done.first = true
        X.Rep(X.REP.level)
    end
    X.practice = P
end

-- Ring the level's next bell: the time since the last one does what it does to what you hold (payments, the
-- borrowing fee), the tape's next prices go on the board, puts run down, what happened happens, and a short
-- that lost too much is bought back. Once every bell has rung, the same press closes the lesson. False, and
-- why, when it is over.
function X.RingLevel()
    local P = X.practice
    local lv = P and X.LEVELS[P.practice]
    if not lv then return false end
    if P.done then return false, L["The lesson is over: play it again, or go back to the lessons."] end
    X.stamp = X.Stamp() + 1
    if P.rings >= P.bells then
        Finish(P, lv)
        return true
    end
    P.rings = P.rings + 1
    P.bell = P.shown + P.rings
    P.news = { bell = P.bell, lines = {} }
    Ring(P, lv.days or 1)
    Mark(P, lv, P.bell)
    LevelWord(P, lv)
    Lapse(P)
    Happened(P, P.bell)
    Calls(P)
    Put(P.worth, P.bell, 0, {}, X.Worth())
    X.toll = true
    return true
end

-- How many levels you passed, of how many
function X.Passed()
    local n, db = 0, Real()
    for _, l in ipairs(X.LESSONS) do if db.passed[l.key] then n = n + 1 end end
    return n, #X.LESSONS
end

-- Along the top, in the book: how far you are; in a level: its name and its bells, then how it ended
function X.BookSays()
    return L["Lessons: %d of %d passed. Choose one and play it."]:format(X.Passed())
end
function X.LevelSays()
    local P = X.practice
    local l = X.LESSON[P.practice]
    if P.done and P.done.won then
        return GREEN .. L["Passed: %s."]:format(l.title) .. "|r" .. (P.done.first
            and (" " .. GOLD .. L["The Steamwheedle Cartel takes note: +%d standing."]:format(X.REP.level) .. "|r") or "")
    end
    if P.done then return RED .. L["Not this time: read the task again and have another go."] .. "|r" end
    return GOLD .. l.title .. "|r" .. GREY .. "  ·  " .. (P.rings >= P.bells
        and L["Every bell has rung: make your last trades, then close the lesson."]
        or L["%d of %d bells rung"]:format(P.rings, P.bells)) .. "|r"
end

-- The sounds of the last bell, once: the bell itself (your side's, as its towns ring it) and coins paid to you.
-- The game's own sound kits; nothing is shipped.
X.SOUNDS = { Alliance = 6594, Horde = 6595, coins = 120 }
function X.Sounds()
    local out = {}
    if (X.tolled ~= X.bell and X.bell) or X.toll then       -- (toll: a level's bell, rung by you)
        X.tolled, X.toll = X.bell or X.tolled, nil
        local ok, side = pcall(UnitFactionGroup or function() end, "player")
        out[#out + 1] = X.SOUNDS[ok and ns.Plain(side) or ""] or X.SOUNDS.Alliance
    end
    if X.coins then
        X.coins = nil
        out[#out + 1] = X.SOUNDS.coins
    end
    return out
end

-- The house you read today, kept for trading with others later: the Horde's, the Alliance's, or a neutral one
-- (Booty Bay, Gadgetzan, Everlook)
function X.NoteHouse()
    if not ns.db.ahExchange then return end
    local side
    if X.AtGoblins() then side = "Neutral"
    else
        local ok, f = pcall(UnitFactionGroup or function() end, "player")
        f = ok and ns.Plain(f)
        side = (f == "Horde" or f == "Alliance") and f or nil
    end
    if not side then return end
    if side == "Neutral" then Real().knock = Now() end      -- (a back room's house may have nothing up to read)
    local read, today = Real().read, Today()
    read[today] = side
    for d in pairs(read) do if d < today - 60 then read[d] = nil end end
end

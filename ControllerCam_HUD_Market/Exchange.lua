-- ControllerCam HUD: the Exchange, a trading game on the Market (switch: ahExchange).
-- The clock is the bell: the board moves at most once in two hours, at the first bell after you read the
-- auction house, by everything its goods did since the bell before (the prices the Market keeps, Market.lua).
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
-- trade costs one chit in a hundred, as a broker's cut does (three in the back room). Once you know the basics
-- (four lessons), the Broker also lends shares to sell short and sells puts: the right to sell a house at a set
-- price for six bells. The goblin Broker teaches a lesson as things happen, each named as the wider world names
-- it, some with real history (the crash of 1987, Tokyo's bubble). What you carry of a house's goods that sells
-- above its usual price is said as a hint to sell; buying goods to sell again is never suggested.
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
X.DIVIDEND = 0.002            -- an Alliance house pays this share of what you hold of it, for each day you hold it
X.GROW = { Horde = 0.003, Skyborne = 0.0025 }   -- a house's price grows this much a day (the Skyborne: the average)
X.BUYBACK = 0.05              -- an Alliance house that fell this much at a bell wins back half of it at the next
X.BASE = 100                  -- where every house starts
X.MIN_PRICE = 20              -- goods under 20 copper are left out (a few coppers' change is a big share of nothing)
X.MAX_MOVE = 4                -- and a good that moved more than four times its price (a lone silly auction)
X.GAP = 7                     -- (the days before the bell) a good's move counts when its last price is a week old
X.THIN = 4                    -- a move on fewer goods than this is a thin market
X.CHASE = 0.10                -- a rise of a tenth or more at a bell is a big one
X.TEMPER = { Horde = 1.5, Alliance = 0.6, Skyborne = 1 }
X.KEEP = 400                  -- prices each house keeps
X.BORROW = 0.001              -- a short pays this share of the shares' worth for each day it is open
X.MARGIN = 0.5                -- and puts this much of their worth aside from your chits, with what the sale brought
X.CALL = 0.2                  -- what is set aside, less the shares' worth, under this share of it: the Broker buys back
X.PUT_BELLS = 6               -- a put runs for this many bells
X.UNLOCK = 4                  -- basic lessons learned before the Broker lends shares and sells puts
X.LOT = 10                    -- the amounts go one at a time to ten, then by round lots of ten
-- The back room's gap: a shell's price against what it holds (-0.08: 8% under). Each bell it keeps `keep` of how
-- far it is from the usual and swings by up to `swing` either way; a raid (odds per bell) sends it to `raid`; a
-- buyout pays holders at `buyout` (a little over its worth), and the shell goes on from there.
X.SHELL = { usual = -0.08, keep = 0.8, swing = 0.1, raid = -0.4, buyout = 0.03, low = -0.5, high = 0.15,
            raids = 0.015, buyouts = 0.01 }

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
           rug = L["Gurgle has left the pond, and the chits went with him."] }
X.COIN_START = 10
X.BY = {}
for _, h in ipairs(X.HOUSES) do X.BY[h.key] = h end
X.BY.mrgl = X.COIN
X.SIDES = { Horde = L["Horde"], Alliance = L["Alliance"], Skyborne = L["Skyborne"], Coin = L["a coin"],
            Goblin = L["the back room"] }

-- The Broker's lessons, in the order the book lists them: what it is called, what he says (with why), and what
-- the wider world calls it. The first eight are the basics; four of them open the advanced trades.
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
}
X.LESSON = {}
for _, l in ipairs(X.LESSONS) do X.LESSON[l.key] = l end
X.BASICS = 8                  -- the first eight lessons are the basics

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
-- now = { [good] = its price counted at this bell }; rung = bells rung
local function Num(v) return tonumber(v) end
local EVENTS = { rug = true, pump = true, raid = true, buyout = true, buyback = true }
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
        out.marks, out.now = Prices(old.marks), Prices(old.now)
    end
    if type(old.start) == "table" and Num(old.start.d) then
        out.start = { d = Num(old.start.d), market = Num(old.start.market) }
    end
    for key, d in pairs(type(old.lessons) == "table" and old.lessons or {}) do
        if X.LESSON[key] and Num(d) then out.lessons[key] = Num(d) end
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

local function DB()
    local db = ns.db.exchange
    if type(db) ~= "table" then
        db = { chits = X.START, held = {}, closes = {}, lessons = {}, read = {}, clock = 2 }
        ns.db.exchange = db
    end
    db.shorts, db.puts, db.worth = db.shorts or {}, db.puts or {}, db.worth or {}
    db.marks, db.now = db.marks or {}, db.now or {}
    return db
end
X.DB = DB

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

-- How each house's goods moved on each day: { [house] = { [day] = { share, ... } } }, and the good that moved
-- most for each house on each day: { [house] = { [day] = { id, share } } }
local function Moves()
    local moves, most = {}, {}
    for id, h in pairs(ns.db.auctionHistory or {}) do
        local houses = X.Houses(id)
        if houses then
            for i = 2, #h do
                local e, prev = h[i], h[i - 1]
                local now, was = e.c or e.p, prev.c or prev.p
                if e.d - prev.d <= X.GAP and was and was >= X.MIN_PRICE and now then
                    local share = (now - was) / was
                    if math.abs(share) <= X.MAX_MOVE then
                        for key in pairs(houses) do
                            moves[key] = moves[key] or {}
                            local day = moves[key][e.d]
                            if not day then day = {}; moves[key][e.d] = day end
                            day[#day + 1] = share
                            most[key] = most[key] or {}
                            local m = most[key][e.d]
                            if not m or math.abs(share) > math.abs(m.share)
                                or (math.abs(share) == math.abs(m.share) and id < m.id) then
                                most[key][e.d] = { id = id, share = share }
                            end
                        end
                    end
                end
            end
        end
    end
    return moves, most
end

-- The middle of a list of moves (the mean of the two middle ones for an even count), and how many
function X.Middle(list)
    if not list or #list == 0 then return 0, 0 end
    local s = {}
    for i, v in ipairs(list) do s[i] = v end
    table.sort(s)
    local n = #s
    if n % 2 == 1 then return s[(n + 1) / 2], n end
    return (s[n / 2] + s[n / 2 + 1]) / 2, n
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

-- A fixed number from 0 to 1 for a day and a draw: the same day always gives the same numbers
function X.Roll(day, k)
    local x = (math.floor(day) * 7919 + k * 104729 + 1) % 2147483647
    for _ = 1, 3 do x = (x * 48271) % 2147483647 end
    return x / 2147483647
end

-- Mrglcoin's move at a bell: mostly a wide swing either way; now and then a pump, and seldom its promoter leaving
X.RUG, X.PUMP = 0.02, 0.97
function X.CoinMove(bell)
    local r = X.Roll(bell, 4)
    if r < X.RUG then return -0.85, "rug" end
    if r > X.PUMP then return 0.6 + X.Roll(bell, 5) * 0.6, "pump" end
    return (X.Roll(bell, 1) + X.Roll(bell, 2) + X.Roll(bell, 3) - 1.5) * 0.25, nil
end

-- A shell's gap at a bell (the i-th house), from its gap at the bell before (nil: its first bell): the gap, and
-- what happened ("raid", "buyout" or nil). The same bell always gives the same.
function X.GapAt(bell, i, before)
    local S = X.SHELL
    if not before then return S.usual, nil end
    local r = X.Roll(bell, 30 + i)
    if r < S.raids then return S.raid, "raid" end
    if r > 1 - S.buyouts then return S.buyout, "buyout" end
    local swing = (X.Roll(bell, 40 + i) + X.Roll(bell, 50 + i) + X.Roll(bell, 60 + i) - 1.5) * S.swing
    return math.max(S.low, math.min(S.high, S.usual + (before - S.usual) * S.keep + swing)), nil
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

-- Every house's price at bell d: moves = { [house] = { share, ... } }, the middle of which moves it; most =
-- { [house] = { id, share } }; days since the bell before, for growth. Then the shells, from what they hold and
-- their gap, and the coin. True when it is a new bell.
local function Reckon(db, d, moves, most, days)
    local new = false
    for _, h in ipairs(X.HOUSES) do
        if not h.inside then
            local list = db.closes[h.key] or {}
            db.closes[h.key] = list
            local mid, n = X.Middle(moves[h.key])
            local move, event = math.max(-0.6, math.min(1.5, mid * X.TEMPER[h.side])), nil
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
            local gap, event = X.GapAt(d, i, prev and (prev.g or X.SHELL.usual))
            local inside = ((X.Price(h.inside[1]) or X.BASE) + (X.Price(h.inside[2]) or X.BASE)) / 2
            Put(list, d, 0, { g = gap, e = event }, inside * (1 + gap))
        end
    end
    db.closes.mrgl = db.closes.mrgl or {}
    local coin = db.closes.mrgl                          -- (its first bell starts it, unmoved)
    local first = Before(coin, d) == nil
    local move, event = X.CoinMove(d)
    Put(coin, d, first and 0 or move, { e = not first and event or nil, base = X.COIN_START })
    return new
end

-- What the time since the bell before does to what you hold (`days` of it): the Alliance pays, a Horde house
-- has grown (its lesson), shorts pay their borrowing. And at each bell puts run down.
local function Ring(db, days)
    for key, held in pairs(db.held) do
        local h = X.BY[key]
        if held.n > 0 and days > 0 and h.side == "Alliance" then
            db.chits = db.chits + held.n * X.Price(key) * X.DIVIDEND * days
            X.Learn("compound")
        elseif held.n > 0 and days > 0 and h.side == "Horde" then X.Learn("growth") end
    end
    for key, s in pairs(db.shorts) do
        local fee = s.n * X.Price(key) * X.BORROW * days
        if db.chits >= fee then db.chits = db.chits - fee else s.set = s.set - fee end
    end
    for i = #db.puts, 1, -1 do
        local p = db.puts[i]
        p.left = p.left - 1
        if p.left <= 0 then                                    -- it runs out: used if it pays, else it lapses
            local pays = math.max(0, p.strike - X.Price(p.key)) * p.n
            db.chits = db.chits + pays
            if pays == 0 then X.Learn("decay") end
            table.remove(db.puts, i)
        end
    end
end

-- What happened at bell d, once, as it rang: the coin's promoter left; a shell raided, or bought out (its
-- holders paid at that price, its shorts bought back at it); an Alliance house bought back its shares
local function Happened(db, d)
    for key, list in pairs(db.closes) do
        local e, h = list[#list], X.BY[key]
        if h and e and e.d == d and e.e then
            if e.e == "rug" then if db.held[key] then X.Learn("rug") end
            elseif e.e == "raid" then X.Learn("panic")
            elseif e.e == "buyback" then X.Learn("buyback")
            elseif e.e == "buyout" then
                X.Learn("takeover")
                local held, s = db.held[key], db.shorts[key]
                if held then db.chits = db.chits + held.n * e.v; db.held[key] = nil; X.boughtOut = key end
                if s then db.chits = db.chits + s.set - s.n * e.v; db.shorts[key] = nil; X.boughtOut = key end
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

-- How each house's goods moved from their marks (their prices at the bell before), counting the goods read after
-- `from`: { [house] = { share, ... } }, the good that moved most for each { [house] = { id, share } }, and the
-- prices read { [good] = price }
local function BellMoves(db, from)
    local moves, most, seen = {}, {}, {}
    for id, h in pairs(ns.db.auctionHistory or {}) do
        local houses = X.Houses(id)
        local now = houses and ReadAfter(id, h, from)
        if now then
            seen[id] = now
            local was = db.marks[id]
            local share = was and was >= X.MIN_PRICE and (now - was) / was
            if share and math.abs(share) <= X.MAX_MOVE then
                for key in pairs(houses) do
                    moves[key] = moves[key] or {}
                    table.insert(moves[key], share)
                    local m = most[key]
                    if not m or math.abs(share) > math.abs(m.share)
                        or (math.abs(share) == math.abs(m.share) and id < m.id) then
                        most[key] = { id = id, share = share }
                    end
                end
            end
        end
    end
    return moves, most, seen
end

-- A short that lost nearly all that was set aside for it is bought back by the Broker at the bell's price
local function Calls(db)
    for key, s in pairs(db.shorts) do
        local owed = s.n * X.Price(key)
        if s.set - owed < owed * X.CALL then
            db.chits = db.chits + s.set - owed * (1 + X.Fee(key))
            db.shorts[key] = nil
            X.Learn("margin")
            X.called = key
        end
    end
end

-- The board waits for a bell of the two hours you are in (none yet, or an older one): trading waits with it
function X.Stale()
    local db = DB()
    return not db.bell or X.Bell() > db.bell
end

-- Seconds until the next bell can ring (nil before the first)
function X.NextBell()
    local db = DB()
    return db.bell and math.max(0, (db.bell + 1) * X.BELL - Now()) or nil
end

function X.Update(force)
    local N = X.Bell()
    local key = (ns.Market.noted or 0) .. "|" .. N
    if key == X.done and not force then return end
    X.done = key
    local db, today, now = DB(), Today(), Now()
    if not db.from then
        -- Before the bell: a price for each day you read the house before today, from the Market's days (each day
        -- the bell at its midnight); then each good is marked at its last price before today, and the day you are
        -- in rings the first bell
        local moves, most = Moves()
        for _, day in ipairs(ReadDays()) do
            if day < today and (not db.final or day > db.final) then
                local d, mv, ms = day * X.PER_DAY, {}, {}
                for k, byDay in pairs(moves) do mv[k] = byDay[day] end
                for k, byDay in pairs(most) do ms[k] = byDay[day] end
                local sky = db.closes.sky
                local prev = sky and sky[#sky]
                local days = prev and math.max(0, (d - prev.d) / X.PER_DAY) or 0
                if prev then Ring(db, days) end
                Reckon(db, d, mv, ms, days)              -- (what happened on those days is history: no lessons,
                db.final = day                           -- no buyouts; those come with the bells you see)
            end
        end
        db.marks = {}
        for id, h in pairs(ns.db.auctionHistory or {}) do
            if X.Houses(id) then
                for i = #h, 1, -1 do
                    if h[i].d < today then db.marks[id] = h[i].c or h[i].p; break end
                end
            end
        end
        db.from, db.now, db.rung = today * 86400 - 1, {}, db.rung or 0
    end
    local _, _, fresh = BellMoves(db, db.at or db.from)
    if next(fresh) and (not db.bell or N > db.bell) then      -- the bell rings: what the last one counted is marked
        if db.bell then
            for id, v in pairs(db.now) do db.marks[id] = v end
            db.from = db.at or db.from
            local kept = ns.db.auctionHistory or {}
            for id in pairs(db.marks) do if not kept[id] then db.marks[id] = nil end end
        end
        local moves, most, seen = BellMoves(db, db.from)
        local sky = db.closes.sky
        local prev = sky and sky[#sky]
        local days = prev and math.max(0, (N - prev.d) / X.PER_DAY) or 0
        if prev then Ring(db, days) end
        db.since, db.bell, db.rung = days, N, (db.rung or 0) + 1
        X.bell = N
        if db.rung >= 2 then X.Learn("pace") end
        Reckon(db, N, moves, most, days)
        Happened(db, N)
        db.now, db.at = seen, now
    elseif db.bell == N then                                  -- the same bell, as more prices come in
        local moves, most, seen = BellMoves(db, db.from)
        Reckon(db, N, moves, most, db.since or 0)
        db.now, db.at = seen, now
    end
    Calls(db)
    if not db.start and X.Price("sky") then
        db.start = { d = today, market = X.Price("sky") }
    end
    if db.start then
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
local GREY, GREEN, RED, GOLD = "|cff9aa3b5", "|cff6fe06a", "|cffff6060", "|cffffd25a"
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
-- The cut on a house: one in a hundred, three in the back room
function X.Fee(key)
    local h = X.BY[key]
    return h and h.inside and X.GOBLIN_FEE or X.FEE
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

-- The basics learned, and whether the Broker lends shares and sells puts yet
function X.Basics()
    local n, db = 0, DB()
    for i = 1, X.BASICS do if db.lessons[X.LESSONS[i].key] then n = n + 1 end end
    return n
end
function X.Unlocked() return X.Basics() >= X.UNLOCK end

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
        local held = X.Held(key)
        if held < n then q.why = L["You hold no shares of it."] end
        q.cut = n * p * fee
        q.cost = -(n * p - q.cut)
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
    if not q.why and h.inside and not X.AtGoblins() then
        q.why = L["The back room trades only at Booty Bay, Gadgetzan and Everlook."]
    end
    if not q.why and X.Stale() then
        q.why = L["The board waits for the next bell: read the auction house and it rings."]
    end
    if not q.why and (how == "short" or how == "put" or how == "putlow") and not X.Unlocked() then
        q.why = L["The Broker lends shares and sells puts once you know the basics: %d of %d lessons."]:format(X.Basics(), X.UNLOCK)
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
    local db = DB()
    if not X.LESSON[key] or db.lessons[key] then return false end
    db.lessons[key] = Today()
    X.fresh = key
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
        local where = L["Trades only at Booty Bay, Gadgetzan and Everlook, for a %s cut."]:format(Pct(X.GOBLIN_FEE))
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
    local ok, mine = pcall(UnitFactionGroup or function() end, "player")
    mine = ok and ns.Plain(mine) or nil
    local order, goblins = { X.BY.sky }, X.AtGoblins()
    local function Add(side)
        for _, h in ipairs(X.HOUSES) do if h.side == side then order[#order + 1] = h end end
    end
    if goblins then Add("Goblin") end                      -- (at the back room: its shells first)
    local other = mine == "Horde" and "Alliance" or "Horde"
    Add(mine == "Horde" and "Horde" or "Alliance")
    Add(other)
    if not goblins then Add("Goblin") end
    order[#order + 1] = X.COIN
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

-- The lesson book's list
function X.Book()
    X.fresh = nil
    local out = {}
    for _, l in ipairs(X.Learned()) do out[#out + 1] = { key = "l:" .. l.key, id = "l:" .. l.key, count = 0, lesson = l } end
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

-- The Broker, along the top: a margin call first, then a new lesson, the opening bell, else your worth and how
-- you do against the market
function X.Says()
    local db = DB()
    if X.called then
        local h = X.BY[X.called]
        X.called = nil
        return RED .. L["Margin call: your short of %s was bought back."]:format(h.name) .. "|r"
    end
    if X.boughtOut then
        local h = X.BY[X.boughtOut]
        X.boughtOut = nil
        return GOLD .. L["Bought out: what you had in %s was settled at its full worth."]:format(h.name) .. "|r"
    end
    if X.fresh and X.LESSON[X.fresh] then
        return GOLD .. L["New lesson: %s, under Lessons."]:format(X.LESSON[X.fresh].title) .. "|r"
    end
    if X.bell and X.bell == X.Bell() then
        X.bell = nil
        return GOLD .. L["The bell: new prices on the board."] .. "|r"
    end
    local you, market = X.Score()
    if not you then return L["No prices yet: read all prices and the board opens."] end
    if X.Stale() then return L["The board waits for the next bell: read the auction house and it rings."] end
    return L["Worth %s: you %s, the whole market %s since you started."]:format(X.Chits(X.Worth()),
        X.ShareText(you), X.ShareText(market)) .. GREY .. "  ·  " .. L["%s to spend"]:format(X.Chits(db.chits)) .. "|r"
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
    local read, today = DB().read, Today()
    read[today] = side
    for d in pairs(read) do if d < today - 60 then read[d] = nil end end
end

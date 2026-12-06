-- ControllerCam HUD: the Exchange, a trading game on the Market (switch: ahExchange).
-- Nine trading houses, one for each people, each a basket of real goods. A house's price follows its goods:
-- on each day you read the auction house, it moves by the middle of how its goods' prices moved since they were
-- last read (the prices the Market keeps, Market.lua). The Horde's houses borrow to grow, so they move half again
-- as far as their goods; the Alliance's play safe, move a little over half as far and pay a little each day you
-- read the house. The Skyborne newcomers hold a little of everything: the whole market, the score to beat.
-- Mrglcoin, a murloc's coin, is the one price with nothing behind it: it moves by a fixed roll for each day (the
-- same day always rolls the same, so reloading changes nothing), swings hard, and now and then its promoter
-- leaves with the money.
-- You trade with chits, play money that buys nothing outside this board: never gold, never an auction. Each
-- trade costs one chit in a hundred, as a broker's cut does. Once you know the basics (four lessons), the Broker
-- also lends shares to sell short and sells puts: the right to sell a house at a set price for five days of
-- prices. The goblin Broker teaches a lesson as things happen, each named as the wider world names it, some with
-- real history (the crash of 1987, Tokyo's bubble). What you carry of a house's goods that sells above its usual
-- price is said as a hint to sell; buying goods to sell again is never suggested.
-- This file only reckons; the Market's Exchange page (AuctionPanel.lua) shows it.

local ns = ControllerCamHUD.ns
local L = ns.L

local X = {}
ns.Exchange = X

X.START = 1000                -- the chits you start with
X.FEE = 0.01                  -- each trade's cut
X.DIVIDEND = 0.002            -- an Alliance house pays this share of what you hold of it, each day you read the house
X.BASE = 100                  -- where every house starts
X.MIN_PRICE = 20              -- goods under 20 copper are left out (a few coppers' change is a big share of nothing)
X.MAX_MOVE = 4                -- and a good that moved more than four times its price (a lone silly auction)
X.GAP = 7                     -- a good's move counts when its last price is a week old at most
X.THIN = 4                    -- a day's move on fewer goods than this is a thin market
X.CHASE = 0.10                -- a rise of a tenth or more in a day is a big one
X.TEMPER = { Horde = 1.5, Alliance = 0.6, Skyborne = 1 }
X.KEEP = 400                  -- days of prices each house keeps
X.BORROW = 0.001              -- a short pays this share of the shares' worth each day you read the house
X.MARGIN = 0.5                -- and puts this much of their worth aside from your chits, with what the sale brought
X.CALL = 0.2                  -- what is set aside, less the shares' worth, under this share of it: the Broker buys back
X.PUT_DAYS = 5                -- a put runs for this many days of prices
X.UNLOCK = 4                  -- basic lessons learned before the Broker lends shares and sells puts
X.LOT = 10                    -- the amounts go one at a time to ten, then by round lots of ten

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
}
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
X.SIDES = { Horde = L["Horde"], Alliance = L["Alliance"], Skyborne = L["Skyborne"], Coin = L["a coin"] }

-- The Broker's lessons, in the order the book lists them: what it is called, what he says (with why), and what
-- the wider world calls it. The first eight are the basics; four of them open the advanced trades.
X.LESSONS = {
    { key = "index", title = L["The board"], world = L["a market index"],
      text = L["Each house's price follows its goods: the middle of how their prices moved on each day you read the auction house. One price can lie; the middle of many seldom does."] },
    { key = "risk", title = L["Same ore, two houses"], world = L["risk and reward"],
      text = L["Durotar and Deeprock trade the same ore. The Horde house borrows to grow, so it swings half again as far as its goods; the Alliance house plays safe, swings less and pays a little each day you visit. More swing means more to win and more to lose."] },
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
      text = L["Your put ran out with the price above it, so it paid nothing. A put is worth less with each day that passes, because there is less time for the price to fall."] },
    { key = "crash", title = L["Black Monday"], world = L["the crash of 1987"],
      text = L["The whole board fell a tenth in one day. On 19 October 1987 the New York market fell by more than a fifth in one day. Exchanges then added pauses that stop trading when prices fall too fast."] },
    { key = "bubble", title = L["A bubble"], world = L["the Tokyo bubble"],
      text = L["A price has more than doubled in a few days. Tokyo's market roughly tripled in the late 1980s, peaked at the end of 1989, and took 34 years to climb back to that peak. Prices that climb this fast often fall as fast."] },
}
X.LESSON = {}
for _, l in ipairs(X.LESSONS) do X.LESSON[l.key] = l end
X.BASICS = 8                  -- the first eight lessons are the basics

-- What is kept: chits = free play money; held = { [house or "mrgl"] = { n = shares, paid = chits paid } };
-- shorts = { [house] = { n = shares owed, at = what they sold for, set = chits set aside } }; puts = { { key,
-- strike, n, left = days of prices left, paid } }; closes = { [house or "mrgl"] = { { d = day, v = price, n =
-- goods it moved on, e = the coin's day: "rug" or "pump" }, ... } }; worth = { { d, v } }; final = the last day
-- reckoned for good (nil: none yet); start = { d = day, market = the Skyborne fund's price then }; lessons =
-- { [lesson] = day learned }; trades = { d = day, n = trades that day }; read = { [day] = "Horde", "Alliance" or
-- "Neutral": whose auction house you read that day (for trading with others later) }
local function Num(v) return tonumber(v) end
local function Series(list, coin)
    local clean = {}
    for _, e in ipairs(type(list) == "table" and list or {}) do
        if type(e) == "table" and Num(e.d) and Num(e.v) and Num(e.v) > 0 then
            clean[#clean + 1] = { d = Num(e.d), v = Num(e.v), n = Num(e.n) or 0,
                                  e = coin and (e.e == "rug" or e.e == "pump") and e.e or nil }
        end
    end
    while #clean > X.KEEP do table.remove(clean, 1) end
    return clean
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
    for key, list in pairs(type(old.closes) == "table" and old.closes or {}) do
        if X.BY[key] then out.closes[key] = Series(list, key == "mrgl") end
    end
    out.worth = Series(old.worth)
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
        db = { chits = X.START, held = {}, closes = {}, lessons = {}, read = {} }
        ns.db.exchange = db
    end
    db.shorts, db.puts, db.worth = db.shorts or {}, db.puts or {}, db.worth or {}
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

-- Mrglcoin's move on a day: mostly a wide swing either way; now and then a pump, and seldom its promoter leaving
X.RUG, X.PUMP = 0.04, 0.94
function X.CoinMove(day)
    local r = X.Roll(day, 4)
    if r < X.RUG then return -0.85, "rug" end
    if r > X.PUMP then return 0.6 + X.Roll(day, 5) * 0.6, "pump" end
    return (X.Roll(day, 1) + X.Roll(day, 2) + X.Roll(day, 3) - 1.5) * 0.35, nil
end

---------------------------------------------------------------------------
-- Reckoning the board: once for each day you read the house (today's again as more prices come in)
---------------------------------------------------------------------------
-- Put a day's price on a list: today's again in its place, a new day after the last. True when it is a new day.
local function Put(list, day, move, extra)
    local last = list[#list]
    if last and last.d == day then
        local prev = list[#list - 1]
        last.v = math.max(0.05, (prev and prev.v or extra.base or X.BASE) * (1 + move))
        for k, v in pairs(extra) do last[k] = v end
        last.base = nil
        return false
    elseif not last or last.d < day then
        local e = { d = day, v = math.max(0.05, (last and last.v or extra.base or X.BASE) * (1 + move)) }
        for k, v in pairs(extra) do e[k] = v end
        e.base = nil
        list[#list + 1] = e
        while #list > X.KEEP do table.remove(list, 1) end
        return true
    end
    return false
end

-- What a new day of prices does to what you hold: the Alliance pays, shorts pay their borrowing, puts run down
local function NewDay(db, day)
    for key, held in pairs(db.held) do
        local h = X.BY[key]
        if h.side == "Alliance" and held.n > 0 then
            db.chits = db.chits + held.n * X.Price(key) * X.DIVIDEND
            X.Learn("compound")
        end
    end
    for key, s in pairs(db.shorts) do
        local fee = s.n * X.Price(key) * X.BORROW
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
    local coin = db.closes.mrgl
    local last = coin and coin[#coin]
    if last and last.d == day and last.e == "rug" and db.held.mrgl then X.Learn("rug") end
    X.bell = day
end

-- A short that lost nearly all that was set aside for it is bought back by the Broker at today's price
local function Calls(db)
    for key, s in pairs(db.shorts) do
        local owed = s.n * X.Price(key)
        if s.set - owed < owed * X.CALL then
            db.chits = db.chits + s.set - owed * (1 + X.FEE)
            db.shorts[key] = nil
            X.Learn("margin")
            X.called = key
        end
    end
end

X.most = {}
function X.Update(force)
    local key = (ns.Market.noted or 0) .. "|" .. Today()
    if key == X.done and not force then return end
    X.done = key
    local db, today = DB(), Today()
    local moves, most = Moves()
    X.most = most
    for _, day in ipairs(ReadDays()) do
        if not db.final or day > db.final then
            local new = false
            for _, h in ipairs(X.HOUSES) do
                db.closes[h.key] = db.closes[h.key] or {}
                local mid, n = X.Middle(moves[h.key] and moves[h.key][day])
                local move = math.max(-0.6, math.min(1.5, mid * X.TEMPER[h.side]))
                new = Put(db.closes[h.key], day, move, { n = n }) or new
            end
            db.closes.mrgl = db.closes.mrgl or {}
            local coin = db.closes.mrgl                     -- (its first day starts it, unmoved)
            local first = #coin == 0 or (#coin == 1 and coin[1].d == day)
            local move, event = X.CoinMove(day)
            Put(db.closes.mrgl, day, first and 0 or move, { e = not first and event or nil, base = X.COIN_START })
            if new and #db.closes.sky > 1 then NewDay(db, day) end
            if day < today then db.final = day end
        end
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
        local w = db.worth
        Put(w, today, 0, {})
        w[#w].v = X.Worth()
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

-- How far a house moves on a usual day: the mean of its last ten moves, as a share (at least one in a hundred)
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
    local spread = X.Swing(key) * math.sqrt(X.PUT_DAYS)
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
    if how == "buy" then
        q.cut = n * p * X.FEE
        q.cost = n * p + q.cut
        q.worst = q.cost
    elseif how == "sell" then
        local held = X.Held(key)
        if held < n then q.why = L["You hold no shares of it."] end
        q.cut = n * p * X.FEE
        q.cost = -(n * p - q.cut)
    elseif how == "short" then
        if h.coin then q.why = L["Nobody lends Mrglcoin. Nobody would ever get it back."] end
        q.cut = n * p * X.FEE
        q.cost = n * p * X.MARGIN + q.cut
        q.set = n * p * (1 + X.MARGIN)
        q.worst = nil                                         -- (no ceiling: said in words)
    elseif how == "cover" then
        local s = db.shorts[key]
        if not s or s.n < n then q.why = L["You are not short of it."]; n = s and s.n or n end
        q.cut = n * p * X.FEE
        local set = s and s.set * n / s.n or 0
        q.cost = n * p + q.cut - set
        q.gain = s and (s.at * n / s.n - n * p - q.cut) or 0
    else
        if h.coin then q.why = L["Nobody sells puts on Mrglcoin."] end
        q.strike = X.Strike(how, key)
        q.each = X.Premium(key, q.strike)
        q.cut = n * q.each * X.FEE
        q.cost = n * q.each + q.cut
        q.worst = q.cost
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
        db.puts[#db.puts + 1] = { key = key, strike = q.strike, n = n, left = X.PUT_DAYS, paid = q.cost }
        if X.Held(key) > 0 then X.Learn("insurance") end
    end
    Traded()
    local w = db.worth
    if w[#w] and w[#w].d == Today() then w[#w].v = X.Worth() end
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
        if rises > 0 then lines[#lines + 1] = GREY .. L["On your board: %d of %d big rises fell back within five days of prices."]:format(falls, rises) .. "|r" end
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

-- The trader's word on the last day: about the good that moved most, or that little moved; the coin's promoter
-- by what its day did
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
    local m = last and X.most[key] and X.most[key][last.d]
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
function X.Temper(h)
    if h.side == "Horde" then return L["Horde: borrows to grow, so it moves %s times as far as its goods."]:format("1.5") end
    if h.side == "Alliance" then
        return L["Alliance: plays safe, so it moves %s times as far as its goods, and pays %s of your shares' worth each day you read the house."]:format("0.6", "0.2%")
    end
    if h.coin then return L["Nothing behind it: each day it swings as the lake's mood takes it."] end
    return L["The whole market: it moves as its goods do."]
end

-- The page's list: your account first; then what you hold (shares, shorts, puts); then the board: the whole
-- market, your side's houses, the other side's, and the coin
function X.List()
    X.Update()
    if X.Price("sky") then X.Learn("index") end            -- (the first lesson: what the board is)
    local db = DB()
    local out = { { key = "account", id = "account", count = 0, account = true } }
    local ok, mine = pcall(UnitFactionGroup or function() end, "player")
    mine = ok and ns.Plain(mine) or nil
    local order = { X.BY.sky }
    for _, first in ipairs({ true, false }) do
        for _, h in ipairs(X.HOUSES) do
            if h.key ~= "sky" and ((h.side == mine) == first) then order[#order + 1] = h end
        end
    end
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
    if X.fresh and X.LESSON[X.fresh] then
        return GOLD .. L["New lesson: %s, under Lessons."]:format(X.LESSON[X.fresh].title) .. "|r"
    end
    if X.bell and X.bell == Today() then
        X.bell = nil
        return GOLD .. L["The opening bell: day %d of your board."]:format(#X.Closes("sky")) .. "|r"
    end
    local you, market = X.Score()
    if not you then return L["No prices yet: read all prices and the board opens."] end
    return L["Worth %s: you %s, the whole market %s since you started."]:format(X.Chits(X.Worth()),
        X.ShareText(you), X.ShareText(market)) .. GREY .. "  ·  " .. L["%s to spend"]:format(X.Chits(db.chits)) .. "|r"
end

-- The house you read today, kept for trading with others later: the Horde's, the Alliance's, or a neutral one
-- (Booty Bay, Gadgetzan, Everlook)
X.NEUTRAL_MAPS = { [1434] = true, [1446] = true, [1452] = true }
function X.NoteHouse()
    if not ns.db.ahExchange then return end
    local okM, map = pcall(C_Map and C_Map.GetBestMapForUnit or function() end, "player")
    local side
    if okM and X.NEUTRAL_MAPS[ns.Plain(map) or 0] then side = "Neutral"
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

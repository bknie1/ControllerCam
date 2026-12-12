-- ControllerCam HUD: the goblins at a Liar's Dice table you play alone (ns.LiarsDice.Bot). They bluff by the
-- odds, not by peeking.
-- They play as guests would, through the same moves (D.BotMove: "b<q>.<f>" a bid, "l" Liar!, "e" spot on), and
-- see what a guest sees: their own dice (D.Private gives each its own), the standing bid, how many dice each cup
-- hides. Never yours, never the roll's key.
-- How one plays: every die it cannot see shows a given face, or a wild one, one time in three. From its own dice
-- and that it works out how likely a bid is to hold (Bot.Chance), and to hold exactly (Bot.Exact).
--   Opening, it bids the face it holds most of, at about what it expects to lie on the table; now and then (its
--   "sly") a face it holds none of.
--   Against a bid, it looks at the lowest raise on each face and takes the likeliest. If that is likely enough,
--   it raises. If not, it does whichever is likeliest to come off: call the bid a lie, call it spot on, or raise
--   anyway and hope (the more so the slyer it is).
-- Each goblin is a little bolder or slyer than the next (Bot.style), and a little chance keeps them from playing
-- the same dice the same way every time. Each waits Bot.WAIT seconds before its move, so you can follow them.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local T, D = ns.Table, ns.LiarsDice

local Bot = { dice = {}, style = {}, busy = false, token = 0 }
D.Bot = Bot

Bot.WAIT = 1.2          -- seconds before each move
Bot.SURE = 0.5          -- a raise at least this likely to hold is made without a second thought
Bot.EXACT = 0.3         -- it calls "spot on" only when that is at least this likely
-- Their names: goblins of the cartels' back rooms (names, so the same in every language)
Bot.NAMES = { "Rixa", "Nozbit", "Fizzwick", "Krinkle", "Zabbo", "Mizzy", "Skrat", "Tazzle", "Gribbit", "Vexa" }

local function R(a, b) return (T.random or math.random)(a, b) end

-- New goblins: n of them, named, each with its own style (n = 0: none, and any move still to come is dropped)
function Bot.New(n, me)
    Bot.token = Bot.token + 1
    Bot.dice, Bot.style, Bot.busy = {}, {}, false
    local all, names = {}, {}
    for _, name in ipairs(Bot.NAMES) do
        if name ~= me then all[#all + 1] = name end
    end
    for _ = 1, n or 0 do
        if #all == 0 then break end
        local name = table.remove(all, R(1, #all))
        names[#names + 1] = name
        Bot.style[name] = { bold = R(0, 10) / 100, sly = R(4, 20) / 100 }
    end
    return names
end

-- Its dice (as yours come to you)
function Bot.OnPrivate(name, payload)
    local deal, dice = (payload or ""):match("^r(%d+);(%d+)$")
    if not deal then return end
    local roll = {}
    for d in dice:gmatch("%d") do roll[#roll + 1] = tonumber(d) end
    Bot.dice[name] = { deal = tonumber(deal), dice = roll }
end

-- Of n dice it cannot see, the chance that exactly k count for a face (the face or a one: one in three each)
function Bot.Exactly(n, k)
    if k < 0 or k > n then return 0 end
    local ways = 1
    for i = 1, k do ways = ways * (n - k + i) / i end
    return ways * (1 / 3) ^ k * (2 / 3) ^ (n - k)
end

-- ... and that at least k do
function Bot.AtLeast(n, k)
    if k <= 0 then return 1 end
    local p = 0
    for i = k, n do p = p + Bot.Exactly(n, i) end
    return p
end

-- The chance that a bid of q dice of face f holds, for a player with these dice and `unknown` more on the table;
-- and that it is exactly right
function Bot.Chance(mine, unknown, q, f)
    return Bot.AtLeast(unknown, q - D.Count(mine, f))
end

function Bot.Exact(mine, unknown, q, f)
    return Bot.Exactly(unknown, q - D.Count(mine, f))
end

-- The move it would make now (the view of the table, as a guest's HUD sees it), or nil
function Bot.Choose(v, name)
    local t = D.practice and D.practice.t
    local seat = t and T.Seated(t, name)
    local s = seat and v.seats[seat]
    local mine = Bot.dice[name]
    if not (s and mine and mine.deal == v.deal) then return nil end
    local style = Bot.style[name] or { bold = 0, sly = 0 }
    local total = v.total
    local unknown = math.max(0, total - #mine.dice)
    local bid = v.bid
    if not bid then                                       -- (it opens)
        local face, most = D.LOW, -1
        for f = D.LOW, D.HIGH do
            local n = D.Count(mine.dice, f)
            if n > most or (n == most and R(1, 2) == 1) then face, most = f, n end
        end
        if R(1, 100) <= style.sly * 100 then              -- (a face it has nothing of: a bluff from the start)
            face = R(D.LOW, D.HIGH)
            most = D.Count(mine.dice, face)
        end
        local q = most + math.floor(unknown / 3 + style.bold * 3 + (R(0, 60) - 40) / 100)
        return "b" .. math.max(1, math.min(total, q)) .. "." .. face
    end
    -- the lowest raise on each face: the likeliest of them
    local best, bestP
    for f = D.LOW, D.HIGH do
        local q = D.Least(bid, f, total)
        if q then
            local p = Bot.Chance(mine.dice, unknown, q, f) + (R(0, 6) - 3) / 100
            if not bestP or p > bestP then best, bestP = "b" .. q .. "." .. f, p end
        end
    end
    local holds = Bot.Chance(mine.dice, unknown, bid[1], bid[2])
    local exact = Bot.Exact(mine.dice, unknown, bid[1], bid[2])
    local lie = 1 - holds + (R(0, 6) - 3) / 100
    if best and bestP >= Bot.SURE - style.bold then return best end
    local hope = best and (bestP + style.sly) or -1       -- (a raise it does not believe: someone may not call it)
    if exact >= Bot.EXACT and exact > lie and exact > hope then return "e" end
    if lie >= hope then return "l" end
    return best
end

-- Is it a goblin's turn? Which one
function Bot.Due(v)
    if not (D.practice and v and v.phase == "bid") then return nil end
    local s = v.seats[v.toAct]
    if v.toAct == 1 or not s then return nil end
    return s.name
end

-- A state came: the next goblin's move, after a moment
function Bot.Think(v)
    if Bot.busy or not Bot.Due(v) then return end
    Bot.busy = true
    local token = Bot.token
    C_Timer.After(Bot.WAIT, function()
        Bot.busy = false
        if Bot.token ~= token or not D.practice or not D.view then return end
        local name = Bot.Due(D.view)
        if not name then return end
        D.BotMove(name, Bot.Choose(D.view, name) or (D.view.bid and "l" or ("b1." .. D.LOW)))
    end)
end

-- ControllerCam HUD: the NPC players at a poker table you play alone (ns.Poker.Bot). Plain on purpose: they are
-- there so you can play a few hands without a party, not to beat you.
-- They play as guests would, through the same moves (P.BotMove: "c" check or call, "r<to>" bet or raise, "f"
-- fold), and see what a guest sees: their own two cards (P.Private gives each its own), the table's cards, the
-- bets. Never yours, never the deck.
-- How one plays: a number for how good its hand is (0 to 1). Before the flop, from its two cards: a pair, high
-- cards, the same faction, cards next to each other. After it, from the best hand it makes with the table, less
-- when that hand is the table's own and not its, more when it has four of a flush to draw to. With a strong hand
-- it raises; with a fair one it calls when the price is right (what it must put in against the pot); with a weak
-- one it checks when that is free and folds when it is not. Each player is a little looser or bolder than the next
-- (Bot.style), and a little chance keeps them from playing the same hand the same way every time. Each waits
-- Bot.WAIT seconds before its move, so you can follow them.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local K, T, P = ns.Cards, ns.Table, ns.Poker

local Bot = { cards = {}, style = {}, busy = false, token = 0 }
P.Bot = Bot

Bot.WAIT = 1.0          -- seconds before each move
-- Their names: everyday folk of the eight peoples, at an inn's table (names, so the same in every language)
Bot.NAMES = { "Brannoc", "Tilda", "Grukk", "Sefa", "Pip", "Aelyth", "Hollis", "Tumak", "Wren", "Durga", "Fenn",
              "Moira" }

local function R(a, b) return (T.random or math.random)(a, b) end

-- New NPC players: n of them, named, each with its own style (n = 0: none, and any move still to come is dropped)
function Bot.New(n, me)
    Bot.token = Bot.token + 1
    Bot.cards, Bot.style, Bot.busy = {}, {}, false
    local all, names = {}, {}
    for _, name in ipairs(Bot.NAMES) do
        if name ~= me then all[#all + 1] = name end
    end
    for _ = 1, n or 0 do
        if #all == 0 then break end
        local name = table.remove(all, R(1, #all))
        names[#names + 1] = name
        Bot.style[name] = { loose = R(0, 12) / 100, bold = R(0, 15) / 100 }
    end
    return names
end

-- Its two cards (as yours come to you)
function Bot.OnPrivate(name, payload)
    local hand, cards = (payload or ""):match("^c(%d+);(%w+)$")
    if hand then Bot.cards[name] = { hand = tonumber(hand), cards = K.Split(cards) } end
end

-- How good two cards and the table's cards are: 0 (nothing) to 1 (as good as it gets)
function Bot.Strength(cards, board)
    local a, b = K.Rank(cards[1]), K.Rank(cards[2])
    if a < b then a, b = b, a end
    if #board == 0 then
        local s
        if a == b then s = 0.55 + (a - 2) / 12 * 0.4
        else s = ((a - 2) + (b - 2)) / 24 * 0.6 end
        if K.Suit(cards[1]) == K.Suit(cards[2]) then s = s + 0.05 end
        if a ~= b and a - b <= 2 then s = s + 0.04 end
        if a == 14 then s = s + 0.05 end
        return math.max(0, math.min(1, s))
    end
    local all = { cards[1], cards[2] }
    for _, c in ipairs(board) do all[#all + 1] = c end
    local best = K.Best(all)
    local kind = best[1]
    local s = ({ 0.08, 0.38, 0.66, 0.78, 0.84, 0.88, 0.94, 0.98, 1 })[kind] or 0
    if kind == 1 and a >= 13 then s = s + 0.08 end
    if kind == 2 then s = s + (best[2] - 2) / 12 * 0.2 end           -- (a pair of Aces is worth more than of 2s)
    if kind <= 4 and K.Best(board)[1] == kind then s = 0.12 end      -- (the table's own hand: everyone has it)
    if kind < 6 and #board < 5 then                                  -- (four of one faction, one more to come)
        local count = {}
        for _, c in ipairs(all) do count[K.Suit(c)] = (count[K.Suit(c)] or 0) + 1 end
        for _, n in pairs(count) do if n == 4 then s = s + 0.14 end end
    end
    return math.max(0, math.min(1, s))
end

-- The move it would make now (the view of the table, as a guest's HUD sees it), or nil
function Bot.Choose(v, name)
    local t = P.practice and P.practice.t
    local seat = t and T.Seated(t, name)
    local s = seat and v.seats[seat]
    local mine = Bot.cards[name]
    if not (s and mine and mine.hand == v.hand and #mine.cards == 2) then return nil end
    local style = Bot.style[name] or { loose = 0, bold = 0 }
    local strength = Bot.Strength(mine.cards, v.board) + (R(0, 10) - 5) / 100
    local toCall = math.max(0, math.min(v.current - s.bet, s.chips))
    local most = s.bet + s.chips
    if strength >= 0.74 - style.bold and most > v.current then       -- (strong: a raise, bigger the stronger)
        local size = math.max(v.minRaise, math.floor(v.pot * (0.5 + style.bold) / P.BIG + 0.5) * P.BIG)
        if strength >= 0.92 then size = size * 2 end
        return "r" .. math.min(most, v.current + size)
    end
    if toCall == 0 then
        if strength >= 0.5 and most > v.current and R(1, 3) == 1 then   -- (a fair hand: now and then, a small bet)
            return "r" .. math.min(most, v.current + v.minRaise)
        end
        return "c"
    end
    local price = toCall / math.max(1, v.pot + toCall)
    if strength + style.loose >= price + 0.18 then return "c" end
    if toCall <= P.BIG and strength + style.loose >= 0.22 then return "c" end
    if R(1, 100) <= 3 then return "c" end                             -- (once in a while, it just wants to see)
    return "f"
end

-- Is it an NPC player's turn? Which one
function Bot.Due(v)
    if not (P.practice and v and v.phase == "bet") then return nil end
    local s = v.seats[v.toAct]
    if v.toAct == 1 or not s then return nil end
    return s.name
end

-- A state came: the next NPC player's move, after a moment
function Bot.Think(v)
    if Bot.busy or not Bot.Due(v) then return end
    Bot.busy = true
    local token = Bot.token
    C_Timer.After(Bot.WAIT, function()
        Bot.busy = false
        if Bot.token ~= token or not P.practice or not P.view then return end
        local name = Bot.Due(P.view)
        if not name then return end
        P.BotMove(name, Bot.Choose(P.view, name) or "f")
    end)
end

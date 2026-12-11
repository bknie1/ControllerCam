-- ControllerCam HUD: Blackjack against the house (the window). /cchud blackjack, or its key binding.
-- At the top, the house's cards (one face down until it plays) and its total; under them what just happened; then
-- your cards and your total; under those the table's house rules in a line; at the bottom your chips (and the
-- Lucky Coin while you hold it, and what you owe the house while you owe it) and your bet. A pair you split lies as two hands side by side, each under its own
-- line (which hand, its total, its bet, then how it ended): the one you are playing is gold, the one that waits
-- is dimmed. A hand ends at five cards (Kodo's Charge), so five fit in each. With the controller: between hands
-- the d-pad sets the bet (up and down by B.STEP, left and right by five times that) and A deals; in a hand A hits,
-- X stands, Y doubles (on a hand's first two cards) and RB splits a pair; B closes the window (a hand you were
-- playing waits for you). With the mouse: click the words at the bottom. The d-pad and B are bound to the window
-- while it is open, A, X, Y and RB only while they have a use (ns.PadKeys); a fight closes it and gives every
-- button back. The triggers are never taken.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, B, U = ns.Cards, ns.Blackjack, ns.TableUI   -- (the look every table game shares: TableUI.lua)

local W = { house = {}, you = {}, you2 = {} }
ns.BlackjackWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4", r = "PADRSHOULDER" }
W.CARDS = B.CHARGE      -- cards shown in a hand at most: the fifth ends it (Kodo's Charge), yours and the house's
W.BETWEEN = 40          -- between the two hands of a split
W.WAITS = 0.45          -- how faint the hand that waits its turn is
W.HOUSE_Y, W.SAID_Y, W.YOU_Y, W.RULES_Y = -82, -186, -272, -366   -- the rows, from the stage's top
W.NAME_UP = 24          -- a hand's line, above its cards
local GAP = 8

local frame, stage         -- (stage: where its things are laid out, scaled to the window: U.Stage)

function W.Press(key) W:Pad(key) end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
-- How wide a hand of W.CARDS is; where one hand starts (in the middle), and each of two (side by side)
function W.Wide() return W.CARDS * (U.CARD.large[1] + GAP) - GAP end
function W.Starts(two)
    local mid = U.WIDTH / 2
    if two then return mid - W.BETWEEN / 2 - W.Wide(), mid + W.BETWEEN / 2 end
    return mid - W.Wide() / 2
end

-- A hand's cards (into list), and the line over them
local function Row(list)
    for i = 1, W.CARDS do list[i] = U.Card(stage, "large") end
    local name = U.Text(stage, "head")
    if name.SetWordWrap then name:SetWordWrap(false) end
    return name
end

local function Lay(list, name, x, y)
    local w = U.CARD.large[1]
    for i, c in ipairs(list) do U.Place(c, "TOPLEFT", stage, "TOPLEFT", x + (i - 1) * (w + GAP), y) end
    name:ClearAllPoints()
    name:SetPoint("TOPLEFT", stage, "TOPLEFT", x, y + W.NAME_UP)
end

-- Your hands: one in the middle, or two side by side
local function LayYours(two)
    if W.two == two then return end
    W.two = two
    local first, second = W.Starts(two)
    Lay(W.you, frame.youName, first, W.YOU_Y)
    Lay(W.you2, frame.youName2, second or first, W.YOU_Y)
end

local function Build()
    frame = U.Window("ControllerCamHUD_BlackjackWindow", L["Blackjack"], W)
    stage = U.Stage(frame, 40, 408)
    U.Felt(frame, 44, 404)
    frame.sub:SetText(L["A goblin of the Steamwheedle Cartel deals. The house stands on every 17; blackjack pays 3 to 2."])

    frame.houseName = Row(W.house)
    Lay(W.house, frame.houseName, W.Starts(), W.HOUSE_Y)
    frame.said = U.Text(stage, "body", "CENTER")
    frame.said:SetPoint("TOP", stage, "TOP", 0, W.SAID_Y)
    frame.said:SetWidth(U.WIDTH - 60)
    if frame.said.SetWordWrap then frame.said:SetWordWrap(true) end
    frame.youName, frame.youName2 = Row(W.you), Row(W.you2)
    LayYours(false)
    frame.rules = U.Text(stage, "note", "CENTER")
    frame.rules:SetPoint("TOP", stage, "TOP", 0, W.RULES_Y)
    frame.rules:SetWidth(U.WIDTH - 60)
    if frame.rules.SetWordWrap then frame.rules:SetWordWrap(true) end
    frame.rules:SetText(L["Kodo's Charge: five cards without a bust win the hand, yours or the house's. The Lucky Coin: a blackjack of one faction earns it, and it takes back your next bust."])

    frame.chips, frame.bet, frame.amount = frame.score.left, frame.score.right, frame.score.note
    U.Keys(W, "Blackjack", W.KEYS, frame)
    frame:Hide()
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
local function Paint(list, cards, hidden)
    for i, c in ipairs(list) do
        local card = cards and cards[i]
        if hidden and i == 2 and card then U.Paint(frame, c, nil, true, (i - 1) * U.DEAL_STEP)
        else U.Paint(frame, c, card, false, (i - 1) * U.DEAL_STEP) end
    end
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local h = B.hand
    local hidden = h ~= nil and not h.shown
    Paint(W.house, h and h.house, hidden)
    if h and not hidden then
        frame.houseName:SetText(h.charge and L["The house: Kodo's Charge"] or L["The house: %d"]:format(B.Total(h.house)))
    elseif h then
        frame.houseName:SetText(L["The house: %d showing"]:format(B.Value(h.house[1])))
    else
        frame.houseName:SetText(L["The house"])
    end

    -- your hand, or the two of a split: the one you are playing gold, the one that waits faint
    local hands = h and h.hands or {}
    local two = #hands > 1
    LayYours(two)
    if U.Changed(W, "coin", h and h.coin) then                              -- (the Lucky Coin: that card is dealt anew)
        local list = h.coinAt and ({ W.you, W.you2 })[h.coinAt[1]]
        if list and list[h.coinAt[2]] then U.Paint(frame, list[h.coinAt[2]], nil) end
        U.Banner(frame, L["The Lucky Coin!"], true, 220)
    end
    for i, list in ipairs({ W.you, W.you2 }) do
        local hand, name = hands[i], i == 1 and frame.youName or frame.youName2
        Paint(list, hand and hand.cards, false)
        local waits = two and h.phase == "play" and h.turn ~= i
        for _, c in ipairs(list) do U.Dim(c, waits and W.WAITS or 1) end
        local gold = hand and (not two or h.turn == i or (hand.result and hand.paid > hand.bet))
        name:SetText(hand and (gold and (U.GOLD .. B.Head(h, i) .. "|r") or B.Head(h, i)) or "")
    end

    local said = ""
    if not h then
        said = B.Chips() >= B.MIN and L["Set your bet with the d-pad, then A deals."] or ""
    elseif h.phase == "play" then
        said = h.coin and L["The Lucky Coin took a card back."] or ""
    elseif h.phase == "house" then
        said = L["The house draws to 17."]
    elseif h.phase == "done" then
        said = B.Said(h)
    end
    if B.Chips() < B.MIN and not (h and h.phase ~= "done") then
        said = (said ~= "" and (said .. "\n") or "") .. L["You are out of chips. The house gives you a new stack."]
    end
    local relief = not (h and h.phase ~= "done") and B.ReliefSaid()      -- (your faction paid while you were away)
    if relief then said = (said ~= "" and (said .. "\n") or "") .. relief end
    frame.said:SetText(said)
    local debt = B.Debt()
    frame.chips:SetText((B.Coin() and L["%d chips, and the Lucky Coin"] or L["%d chips"]):format(B.Chips())
        .. (debt > 0 and ("   " .. U.WARN .. L["Debt: %d"]:format(debt) .. "|r") or ""))
    local betting = B.Betting()
    frame.bet:SetText((h and h.phase ~= "done") and L["Your bet: %d"]:format(h.bet) or (betting and L["Your bet: %d"]:format(B.Bet()) or ""))
    frame.amount:SetText(betting and L["Up and down: %d more or less; left and right: %d"]:format(B.STEP, 5 * B.STEP) or "")

    -- a bet down (a double, a split: more of it); the end of a round across the felt
    if U.Changed(W, "bet", h and h.deck) then U.Sound("chips") end           -- (each round its own deck)
    if U.Changed(W, "staked", h and h.phase ~= "done" and h.bet) then U.Sound("chips") end
    if U.Changed(W, "done", h and h.phase == "done" and h) then
        local net = (h.paid or 0) - h.bet
        U.Banner(frame, net > 0 and L["You win %d"]:format(net) or (net < 0 and L["You lose %d"]:format(-net) or L["A push"]),
            net > 0 and true or (net < 0 and false or nil), 220)
    end

    local choices = B.Choices()
    local hints = {}
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then hints[#hints + 1] = { "PAD3", choices.x[1] } end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    if choices.r then hints[#hints + 1] = { "PADRSHOULDER", choices.r[1] } end
    if betting then hints[#hints + 1] = { "PADDUP", L["Amount"], mouse = false } end
    U.Hints(W, hints, choices)
end

---------------------------------------------------------------------------
-- The buttons
---------------------------------------------------------------------------
function W:Pad(key)
    if not (frame and frame:IsShown()) then return false end
    local choices = B.Choices()
    local pick = (key == "PAD1" and choices.a) or (key == "PAD3" and choices.x) or (key == "PAD4" and choices.y)
        or (key == "PADRSHOULDER" and choices.r)
    local bet = B.bet or B.Bet()
    if pick then
        pick[2]()
    elseif key == "PADDUP" then B.SetBet(bet + B.STEP)
    elseif key == "PADDDOWN" then B.SetBet(bet - B.STEP)
    elseif key == "PADDRIGHT" then B.SetBet(bet + 5 * B.STEP)
    elseif key == "PADDLEFT" then B.SetBet(bet - 5 * B.STEP)
    elseif key == "PAD2" or key == "ESCAPE" then
        self:Close()
        return true
    else
        return false
    end
    self:Refresh()
    return true
end

function W:Close() U.Close(self) end

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    U.Open(self)
    B.Relief()
    self:Refresh()
    return true
end

B.Refresh = function() W:Refresh() end

function ControllerCamHUD_Blackjack() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_BLACKJACK = L["Blackjack"]
ns.RegisterCommand("blackjack", function() W:Toggle() end, "/cchud blackjack",
    "open or close Blackjack against the house, for chips (never gold): a goblin deals, the house stands on every 17 and blackjack pays 3 to 2. You play it alone; your chips are kept")
-- (the split and the house rules, Kodo's Charge and the Lucky Coin, are said on the table itself)

-- ControllerCam HUD: Goblin's Twenty-Two against the goblin (the window; Blackjack, as it was called). /cchud twentytwo, or its key binding.
-- At the top, the house's cards (one face down until it plays), its total and its bank; under them what just
-- happened; then your cards and your total; under your cards the coach's word (the count, the book), a line for
-- each thing it says, in a lesson only (the title and the line beside it say so; closing the window leaves the
-- lesson, and the real match is as it was); at the bottom your chips and your bet. The NPC players sitting with you this match are at
-- the two edges of the felt, beside the rows of cards: each their name, their chips, their cards and how their hand
-- went, one under the other. The end of a hand, and of a match, across the felt: while it is there what just
-- happened waits, and comes up as it goes. Every text here is drawn at the HUD's text size (1.5 times the sizes
-- of U.TEXT as it comes), so what is said and the coach are measured: neither reaches your cards or leaves the
-- felt (written smaller when there is much: W.FIT). What you owe the house stands beside your chips while you owe
-- it, and the Lucky Coin while you hold it. After a split your two hands lie side by side where your one row
-- was, each in its half between the NPC players' places, its cards over one another when they would not fit; each
-- has its total over it (and how it went, at the end), the one you are playing in gold and the other dimmed.
-- Chips won or lost count to their new number; a bust knocks
-- your total, a blackjack lands it, an achievement or the house's broken bank opens a gold ring. With Reduce
-- animations on nothing moves or counts. With the controller: between hands the d-pad sets the bet (up and down
-- by B.STEP, left and right by five times that), A deals and Y takes or leaves a lesson; in a hand A hits, X stands,
-- Y doubles (on a hand's first two cards), RB splits a pair; B closes the window (a hand you were playing waits for you). With the mouse:
-- click the words at the bottom. The d-pad and B are bound to the window while it is open, A, X and Y only while
-- they have a use (ns.PadKeys); a fight closes it and gives every button back.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, B, U = ns.Cards, ns.Blackjack, ns.TableUI   -- (the look every table game shares: TableUI.lua)

local W = { house = {}, you = {}, you2 = {}, seats = {}, nums = {} }
ns.BlackjackWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4", r = "PADRSHOULDER" }
W.CARDS = 8             -- cards shown in a hand at most (a ninth cannot be under 21)
local GAP = 8
W.SPLIT = B.CHARGE      -- cards in each of your two hands after a split, at most (five: Kodo's Charge)
W.HALF, W.BETWEEN = 256, 24     -- those two hands: how wide each is, and how far apart (the row's width in all)
W.WAITS = 0.55          -- how strongly the cards of the hand you are not playing show
W.SEATS = 2             -- NPC players' places: one at each edge of the felt (B.SEATS: how many sit down)
local SEAT_W, SEAT_H, SEAT_Y = 92, 106, -166   -- (beside the rows of cards, in the room left of and right of them)
local BANNER_Y = 212    -- the banner: between the house's cards and your total
local MIDDLE = 400      -- what is said, between the house's cards and yours
local TOP, FOOT = 50, 412       -- the felt, from the stage's top
local SAID_Y, NAME_Y, YOU_Y, COACH_Y = -176, -248, -272, -364   -- what is said; your total; your cards; the coach
W.ROOM = SAID_Y - YOU_Y - 4     -- how tall what is said may be: it ends above your cards
W.COACH_ROOM = FOOT + COACH_Y - 4      -- and the coach: it ends above the felt's foot
W.FIT = { 1, 0.9, 0.8 }         -- a text with much to say, at these shares of its size: the first that has room
W.COUNT = 0.5                   -- seconds chips won or lost take to count to their new number
W.BUST, W.NATURAL = { 7, 0.3, 0.04 }, { 1.6, 0.25 }   -- your total knocked aside (how far, how long, the way out); landed
W.CHEER = { 0.4, 2.6, 0.7, 0.8 }                      -- the gold ring: from, to (times its size), seconds, strength

local frame, stage         -- (stage: where its things are laid out, scaled to the window: U.Stage)

function W.Press(key) W:Pad(key) end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Row(list, y)
    local w = U.CARD.large[1]
    local x0 = (U.WIDTH - (W.CARDS * (w + GAP) - GAP)) / 2
    for i = 1, W.CARDS do
        local c = U.Card(stage, "large")
        U.Place(c, "TOPLEFT", stage, "TOPLEFT", x0 + (i - 1) * (w + GAP), y)
        list[i] = c
    end
    return x0
end

local function Build()
    frame = U.Window("ControllerCamHUD_BlackjackWindow", L["Goblin's Twenty-Two"], W)
    stage = U.Stage(frame, TOP - 4, FOOT + 4)
    U.Felt(frame, TOP, FOOT)

    local x0 = Row(W.house, -82)
    frame.houseName = U.Text(stage, "head")
    frame.houseName:SetPoint("TOPLEFT", stage, "TOPLEFT", x0, -58)
    frame.bank = U.Text(stage, "head", "RIGHT")
    frame.bank:SetPoint("TOPRIGHT", stage, "TOPRIGHT", -x0, -58)
    frame.said = U.Text(stage, "body", "CENTER")
    frame.said:SetPoint("TOP", stage, "TOP", 0, SAID_Y)
    frame.said:SetWidth(MIDDLE)
    if frame.said.SetWordWrap then frame.said:SetWordWrap(true) end
    -- the coach: under your cards, across the felt, so each thing it says keeps to one line
    frame.coach = U.Text(stage, "note", "CENTER")
    frame.coach:SetPoint("TOP", stage, "TOP", 0, COACH_Y)
    frame.coach:SetWidth(U.WIDTH - 2 * (U.INSET + 10))
    if frame.coach.SetWordWrap then frame.coach:SetWordWrap(true) end
    frame.coach:SetTextColor(unpack(U.COLOURS.title))
    -- A seat: its things one under the other, each hung on the one above, so no text runs under the cards
    -- whatever the text size
    for i = 1, W.SEATS do
        local p = U.Panel(stage, SEAT_W, SEAT_H)
        p:SetPoint("TOPLEFT", stage, "TOPLEFT", i == 1 and (U.INSET + 2) or (U.WIDTH - U.INSET - 2 - SEAT_W), SEAT_Y)
        p.name = U.Text(p, "body")
        p.name:SetPoint("TOPLEFT", p, "TOPLEFT", 6, -5)
        p.name:SetWidth(SEAT_W - 12)
        if p.name.SetWordWrap then p.name:SetWordWrap(false) end
        p.chips = U.Text(p, "note")
        p.chips:SetPoint("TOPLEFT", p.name, "BOTTOMLEFT", 0, -1)
        p.cards = {}
        for k = 1, W.CARDS do p.cards[k] = U.Card(p, "small") end
        p.state = U.Text(p, "note")
        p.state:SetPoint("TOPLEFT", p.cards[1], "BOTTOMLEFT", 0, -3)
        p.state:SetTextColor(1, 1, 1)
        p:Hide()
        W.seats[i] = p
    end
    Row(W.you, YOU_Y)
    frame.youName = U.Text(stage, "head")
    frame.youName:SetPoint("TOPLEFT", stage, "TOPLEFT", x0, NAME_Y)
    for i = 1, W.SPLIT do W.you2[i] = U.Card(stage, "large") end           -- (the second hand of a split)
    frame.youName2 = U.Text(stage, "head")
    frame.youName2:SetPoint("TOPLEFT", stage, "TOPLEFT", x0 + W.HALF + W.BETWEEN, NAME_Y)

    -- The banner goes over the cards. The shared window makes it on the window itself, and the game draws a
    -- window's own things under its child frames: the stage, with the felt and every card on it.
    local over = CreateFrame("Frame", nil, frame)
    over:SetAllPoints(frame)
    over:SetFrameLevel((stage:GetFrameLevel() or frame:GetFrameLevel() or 1) + 20)
    frame.bannerBack:SetParent(over)
    frame.banner:SetParent(over)
    frame.over = over
    frame.cheer = over:CreateTexture(nil, "ARTWORK", nil, 2)   -- the gold ring of an achievement, of a match won
    frame.cheer:SetTexture(ns.media.ring)
    frame.cheer:SetSize(110, 110)
    frame.cheer:SetPoint("CENTER", frame.banner, "CENTER")
    if frame.cheer.SetBlendMode then frame.cheer:SetBlendMode("ADD") end
    frame.cheer:SetVertexColor(U.COLOURS.gold[1], U.COLOURS.gold[2], U.COLOURS.gold[3], 1)
    frame.cheer:SetAlpha(0)                                    -- (after its colour: a texture has one strength)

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

local WON = { blackjack = true, lucky = true, charge = true, win = true, houseBust = true }

-- Where your cards lie: one row, or after a split two hands side by side, each in its half, its cards over one
-- another (the later ones on top) when the half is too narrow for them
local function Lay(hands)
    local two = hands[2] ~= nil
    local key = two and (#hands[1].cards .. "/" .. #hands[2].cards) or "one"
    if W.laid == key then return end
    W.laid = key
    local w = U.CARD.large[1]
    local x0 = (U.WIDTH - (W.CARDS * (w + GAP) - GAP)) / 2
    local function Step(x)
        local n = two and #x.cards or 1
        return n > 1 and math.min(w + GAP, (W.HALF - w) / (n - 1)) or (w + GAP)
    end
    for k, list in ipairs({ W.you, W.you2 }) do
        local step = Step(hands[k] or {})
        local left = x0 + (k - 1) * (W.HALF + W.BETWEEN)
        local last = two and (W.HALF - w) or (W.CARDS - 1) * (w + GAP)     -- (a place not dealt to yet keeps to its half)
        for i, c in ipairs(list) do
            U.Place(c, "TOPLEFT", stage, "TOPLEFT", left + math.min((i - 1) * step, last), YOU_Y)
            if two then U.Raise(c, i) end
        end
    end
end

-- What is said, in the room it has: at its own size, or the first smaller one that fits (W.FIT). True when it
-- fits, or when the client cannot say how tall it is.
local function Fit(fs, text, room)
    fs:SetText(text)
    for _, k in ipairs(W.FIT) do
        ns.SetFontScale(fs, k)
        local tall = fs.GetStringHeight and fs:GetStringHeight()
        if type(tall) ~= "number" or tall <= room then return true end
    end
    return false
end

-- A seat's cards in a row under its chips: side by side while they have room, over one another when there are
-- more, never past the panel
local function SeatCards(p, n)
    local wide = U.CARD.small[1]
    local step = n > 1 and math.min(wide + 2, (SEAT_W - 12 - wide) / (n - 1)) or wide + 2
    if p.step == step then return end
    p.step = step
    for k, c in ipairs(p.cards) do U.Place(c, "TOPLEFT", p.chips, "BOTTOMLEFT", (k - 1) * step, -4) end
end

-- The coach's lines: a fresh shoe's word goes on the count's line, before it, so it has two things to say at most
local function Coach(text)
    local first, rest = text:match("^(.-)\n(.*)$")
    if rest and rest:find("\n", 1, true) then return first .. "  " .. rest end
    return text
end

-- A number of chips on the table (the house's bank, yours): written at once, or, at a hand's end (count),
-- counted from what it showed to what it is now
local function Number(key, fs, text, value, count)
    local n = W.nums[key]
    if not n then n = {}; W.nums[key] = n end
    if n.value == value and n.tween then return end           -- (on its way there)
    if n.tween then n.tween:Cancel(); n.tween = nil end
    local from = n.value
    n.value = value
    if count and from and from ~= value and not ns.Calm() then
        n.tween = ns.Tween(W.COUNT, function(k)
            fs:SetText(text:format(math.floor(from + (value - from) * k + 0.5)))
        end, function() n.tween = nil end)
    else
        fs:SetText(text:format(value))
    end
end

local function Counted()                                      -- every number at rest (the window closed)
    for _, n in pairs(W.nums) do if n.tween then n.tween:Finish() end end
    W.nums = {}
end

-- While the banner is across the felt, what just happened waits under it, and comes up as the banner goes
local function Linear(k) return k end
local function Speak()
    if W.hush then W.hush:Cancel(); W.hush = nil end
    frame.said:SetAlpha(1)
end
local function Hush()
    Speak()
    local hold, out = U.BANNER_IN + U.BANNER_HOLD, U.BANNER_OUT
    W.hush = ns.Tween(hold + out, function(k)
        local t = k * (hold + out)
        frame.said:SetAlpha(t <= hold and 0 or math.min(1, (t - hold) / out))
    end, function() W.hush = nil end, Linear)
end

local function Red(text)
    local c = U.COLOURS.lost
    local function Byte(v) return math.floor(v * 255 + 0.5) end
    return ("|cff%02x%02x%02x%s|r"):format(Byte(c[1]), Byte(c[2]), Byte(c[3]), text)
end

-- The NPC players sitting with you: their chips, their cards, how their hand went
local function Seats(h)
    local seats = B.Seats()
    for i, p in ipairs(W.seats) do
        local seat = seats[i]
        local name = seat and seat.name or (h and h.seats[i] and h.seats[i].name)
        local hand
        for _, s in ipairs(h and h.seats or {}) do if s.name == name then hand = s end end
        if name and (seat or hand) then
            p.name:SetText(name)
            p.chips:SetText(seat and L["%d tokens"]:format(seat.chips) or L["Out"])
            p.state:SetText(hand and #hand.cards > 0 and B.SeatSaid(hand) or "")
            SeatCards(p, hand and #hand.cards or 0)
            for k, c in ipairs(p.cards) do
                U.Paint(frame, c, hand and hand.cards[k], false, (k - 1) * U.DEAL_STEP)
            end
            if h and h.phase == "seats" and hand and not hand.done then p.turn:Show() else p.turn:Hide() end
            p:Show()
        else
            p:Hide()
        end
    end
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local lesson = B.InLesson()
    if (W.lesson or false) ~= lesson then                                   -- (a lesson began or ended: the table is another,
        W.lesson = lesson                                                   -- and what it shows now is not news)
        Counted(); Speak()
        W.seen = nil
    end
    frame.title:SetText(lesson and L["Goblin's Twenty-Two: a lesson"] or L["Goblin's Twenty-Two"])
    frame.sub:SetText(lesson and (U.GOLD .. L["Practice only: nothing here is kept."] .. "|r")
        or L["A goblin of the Steamwheedle Cartel deals, and plays to beat you. Empty the goblin's purse to win the match; a natural pays 3 to 2."])
    local h = B.hand
    local ended = U.Changed(W, "done", h and h.phase == "done" and h)       -- (a hand just over)
    local hidden = h ~= nil and not h.shown
    local hands = B.Hands(h)                                                -- (yours: one, or two after a split)
    local two = hands[2] ~= nil
    Paint(W.house, h and h.house, hidden)
    Lay(hands)
    Paint(W.you, hands[1] and hands[1].cards, false)
    Paint(W.you2, two and hands[2].cards or nil, false)
    for k, list in ipairs({ W.you, W.you2 }) do                             -- (the hand you are not playing waits)
        local waits = two and h.phase == "play" and h.turn ~= k
        for _, c in ipairs(list) do U.Dim(c, waits and W.WAITS or 1) end
    end
    if h and not hidden then
        frame.houseName:SetText(L["The goblin: %d"]:format(B.Total(h.house)))
    elseif h then
        frame.houseName:SetText(L["The goblin: %d showing"]:format(B.Value(h.house[1])))
    else
        frame.houseName:SetText(L["The goblin"])
    end
    for k, name in ipairs({ frame.youName, frame.youName2 }) do
        local x = hands[k]
        local bust = x ~= nil and B.Total(x.cards) > 21
        local text = ""
        if x and two then                                                   -- (its total, and how it went)
            text = B.HandSaid(x)
            local bright = (h.phase == "play" and h.turn == k) or (x.paid or 0) > x.bet
            text = bust and Red(text) or (bright and (U.GOLD .. text .. "|r") or text)
        elseif x then
            text = L["You: %d"]:format(B.Total(x.cards))
            text = bust and Red(text) or (U.GOLD .. text .. "|r")
        end
        name:SetText(text)
        if U.Changed(W, k == 1 and "bust" or "bust2", bust and h) then      -- over 21: its total is knocked aside
            ns.FX.Jolt(name, W.BUST[1], 0, W.BUST[2], W.BUST[3])
        end
    end
    if U.Changed(W, "natural", h and not two and B.Blackjack(h.you) and h) then   -- a blackjack: it lands
        ns.FX.Pop(frame.youName, W.NATURAL[1], W.NATURAL[2])
    end
    Number("bank", frame.bank, L["The goblin's purse: %d"], B.Bank(), ended)
    Seats(h)
    local said = ""
    if not h then
        said = not B.Over() and (ns.ByInput(L["Set your toss-in with the d-pad, then press A to deal."],
            L["Set your toss-in with %s and %s, then deal."]:format(L["More"], L["Fewer"])) .. "\n" .. B.Rules()) or ""
    elseif h.phase == "play" and h.coin then
        said = L["The Lucky Coin took a card back."]
    elseif h.phase == "seats" then
        said = L["The others play their hands."]
    elseif h.phase == "house" then
        said = L["The goblin draws until it beats the best hand standing, or busts."]
    elseif h.phase == "done" then
        said = B.Said(h)
    end
    local P = B.party
    local word = P and P.Active() and P.Said()                              -- (at a party's table: whose turn, the bets)
    if word then said = word end
    local feats = ""
    for _, f in ipairs(h and h.phase == "done" and h.feats or {}) do
        feats = feats .. "\n" .. U.GOLD .. L["Achievement: %s"]:format(f.name) .. "|r"
    end
    local match = B.MatchSaid()
    match = match and not (h and h.phase ~= "done") and ("\n" .. match) or ""
    local relief = not (h and h.phase ~= "done") and B.ReliefSaid()         -- (your faction paid while you were away)
    match = match .. (relief and ("\n" .. relief) or "")
    local function Lines(...) return (table.concat({ ... }):gsub("^\n", "")) end
    -- (too much to say even written small: the first achievement was across the felt, and each one is kept)
    if not Fit(frame.said, Lines(said, feats, match), W.ROOM) and feats ~= "" then
        Fit(frame.said, Lines(said, match), W.ROOM)
    end
    if not (h and h.phase == "done") then Speak() end                       -- (nothing waits for a banner now)
    Fit(frame.coach, Coach(B.CoachSaid() or ""), W.COACH_ROOM)
    local debt = B.Debt()                                                   -- (what you owe the house, beside your chips)
    Number("chips", frame.chips, (B.Coin() and L["%d tokens, and the Lucky Coin"] or L["%d tokens"]) .. (debt > 0 and ("   " .. U.WARN .. L["Debt: %d"]:format(debt) .. "|r") or ""),
        B.Chips(), ended)
    local betting = B.Betting()
    frame.bet:SetText((h and h.phase ~= "done") and L["Your toss-in: %d"]:format(h.bet) or (betting and L["Your toss-in: %d"]:format(B.Bet()) or ""))
    frame.amount:SetText(betting and L["Up and down: %d more or less; left and right: %d"]:format(B.STEP, 5 * B.STEP) or "")

    -- a bet down; the end of a hand across the felt
    if U.Changed(W, "bet", h) then U.Sound("chips") end                     -- (a new hand)
    if U.Changed(W, "coin", h and h.coin) then                              -- (the coin spent: a card went back)
        U.Banner(frame, L["The Lucky Coin!"], true, BANNER_Y)
    end
    if ended and not h.watching then                                        -- (a hand you sat out: nothing across the felt)
        local net = (h.paid or 0) - h.bet
        Hush()
        if h.feats or h.over == "won" then                                   -- (the gold ring of a great moment)
            ns.FX.Ring(frame.cheer, W.CHEER[1], W.CHEER[2], W.CHEER[3], W.CHEER[4])
        end
        if h.feats then                                                      -- (an achievement, over the hand's end)
            U.Banner(frame, L["Achievement: %s"]:format(h.feats[1].name), true, BANNER_Y)
        elseif h.over then                                                   -- (the match's end, over the hand's)
            U.Banner(frame, h.over == "won" and L["You emptied the goblin's purse!"]
                or (h.over == "richer" and L["%s wins the match"]:format(B.Mine().winner or "?") or L["The goblin wins the match"]),
                h.over == "won", BANNER_Y)
        else
            U.Banner(frame, net > 0 and L["You win %d"]:format(net) or (net < 0 and L["You lose %d"]:format(-net) or L["A tie"]),
                (WON[h.result] or net > 0) and true or (net < 0 and false or nil), BANNER_Y)
        end
    end

    local choices = B.Choices()
    local hints = {}
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then hints[#hints + 1] = { "PAD3", choices.x[1] } end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    if choices.r then hints[#hints + 1] = { "PADRSHOULDER", choices.r[1] } end
    if betting then
        hints[#hints + 1] = { "PADDUP", L["Amount"], mouse = false }
        hints[#hints + 1] = { "PADDUP", L["More"], pad = false }
        hints[#hints + 1] = { "PADDDOWN", L["Fewer"], pad = false }
    end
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

function W:Close()
    B.EndLesson()                                             -- (closing leaves a lesson, before the table is seen)
    if frame then Counted(); Speak() end
    U.Close(self)
end

function W.Hidden() B.EndLesson() end                         -- (closed, by B, a fight or the game: the lesson is over)

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    Counted()
    U.Open(self)
    B.Relief()
    self:Refresh()
    return true
end

B.Refresh = function() W:Refresh() end
B.Shown = function() return frame ~= nil and frame:IsShown() end

function ControllerCamHUD_Blackjack() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_BLACKJACK = L["Goblin's Twenty-Two"]
ns.RegisterCommand("blackjack", function() W:Toggle() end)   -- (its old name, understood too; not in the help)
ns.RegisterCommand("twentytwo", function() W:Toggle() end, "/cchud twentytwo",
    "open or close Goblin's Twenty-Two against the goblin, for tokens (never gold): a goblin deals and plays to beat you, and a natural pays 3 to 2. Empty the goblin's purse to win the match; now and then NPC players sit with you, or open a table for your party or guild (X). The coach teaches you to keep the tally. Only your tokens are saved")

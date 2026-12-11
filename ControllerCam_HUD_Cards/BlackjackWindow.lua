-- ControllerCam HUD: Blackjack against the house (the window). /cchud blackjack, or its key binding.
-- At the top, the house's cards (one face down until it plays), its total and its bank; under them what just
-- happened and the coach's word (the count, the book); beside that the NPC players sitting with you this match,
-- each with their chips and cards; then your cards and your total; at the bottom your chips and your bet. The end
-- of a hand, and of a match, across the felt. With the controller: between hands the d-pad sets the bet (up and down
-- by B.STEP, left and right by five times that), A deals and Y shows or hides the count; in a hand A hits, X stands,
-- Y doubles (on your first two cards); B closes the window (a hand you were playing waits for you). With the mouse:
-- click the words at the bottom. The d-pad and B are bound to the window while it is open, A, X and Y only while
-- they have a use (ns.PadKeys); a fight closes it and gives every button back.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, B, U = ns.Cards, ns.Blackjack, ns.TableUI   -- (the look every table game shares: TableUI.lua)

local W = { house = {}, you = {}, seats = {} }
ns.BlackjackWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
W.CARDS = 8             -- cards shown in a hand at most (a ninth cannot be under 21)
local GAP = 8
W.SEATS = 2             -- NPC players' places: one each side of the middle (B.SEATS: how many sit down)
local SEAT_W, SEAT_H, SEAT_STEP = 150, 72, 16   -- (their cards overlap, SEAT_STEP apart)
local MIDDLE = 400      -- what is said, and the coach, between the seats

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
    frame = U.Window("ControllerCamHUD_BlackjackWindow", L["Blackjack"], W)
    stage = U.Stage(frame, 40, 396)
    U.Felt(frame, 44, 392)
    frame.sub:SetText(L["A goblin of the Steamwheedle Cartel deals, and plays to beat you. Break the house's bank to win the match; blackjack pays 3 to 2."])

    local x0 = Row(W.house, -82)
    frame.houseName = U.Text(stage, "head")
    frame.houseName:SetPoint("TOPLEFT", stage, "TOPLEFT", x0, -58)
    frame.bank = U.Text(stage, "head", "RIGHT")
    frame.bank:SetPoint("TOPRIGHT", stage, "TOPRIGHT", -x0, -58)
    frame.said = U.Text(stage, "body", "CENTER")
    frame.said:SetPoint("TOP", stage, "TOP", 0, -176)
    frame.said:SetWidth(MIDDLE)
    if frame.said.SetWordWrap then frame.said:SetWordWrap(true) end
    frame.coach = U.Text(stage, "note", "CENTER")
    frame.coach:SetPoint("TOP", frame.said, "BOTTOM", 0, -4)
    frame.coach:SetWidth(MIDDLE)
    if frame.coach.SetWordWrap then frame.coach:SetWordWrap(true) end
    frame.coach:SetTextColor(unpack(U.COLOURS.title))
    for i = 1, W.SEATS do
        local p = U.Panel(stage, SEAT_W, SEAT_H)
        p:SetPoint("TOPLEFT", stage, "TOPLEFT", i == 1 and U.INSET or (U.WIDTH - U.INSET - SEAT_W), -172)
        p.name = U.Text(p, "body")
        p.name:SetPoint("TOPLEFT", p, "TOPLEFT", 6, -5)
        p.chips = U.Text(p, "note")
        p.chips:SetPoint("TOPLEFT", p.name, "BOTTOMLEFT", 0, -2)
        p.state = U.Text(p, "note", "RIGHT")
        p.state:SetPoint("TOPRIGHT", p, "TOPRIGHT", -6, -6)
        p.state:SetTextColor(1, 1, 1)
        p.cards = {}
        for k = 1, W.CARDS do
            p.cards[k] = U.Card(p, "small")
            U.Place(p.cards[k], "BOTTOMLEFT", p, "BOTTOMLEFT", 6 + (k - 1) * SEAT_STEP, 5)
        end
        p:Hide()
        W.seats[i] = p
    end
    Row(W.you, -272)
    frame.youName = U.Text(stage, "head")
    frame.youName:SetPoint("TOPLEFT", stage, "TOPLEFT", x0, -248)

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

local WON = { blackjack = true, win = true, houseBust = true }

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
            p.chips:SetText(seat and L["%d chips"]:format(seat.chips) or L["Out"])
            p.state:SetText(hand and #hand.cards > 0 and B.SeatSaid(hand) or "")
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
    local h = B.hand
    local hidden = h ~= nil and not h.shown
    Paint(W.house, h and h.house, hidden)
    Paint(W.you, h and h.you, false)
    if h and not hidden then
        frame.houseName:SetText(L["The house: %d"]:format(B.Total(h.house)))
    elseif h then
        frame.houseName:SetText(L["The house: %d showing"]:format(B.Value(h.house[1])))
    else
        frame.houseName:SetText(L["The house"])
    end
    frame.youName:SetText(h and (U.GOLD .. L["You: %d"]:format(B.Total(h.you)) .. "|r") or "")
    frame.bank:SetText(L["The house's bank: %d"]:format(B.Bank()))
    Seats(h)
    local said = ""
    if not h then
        said = not B.Over() and L["Set your bet with the d-pad, then A deals."] or ""
    elseif h.phase == "seats" then
        said = L["The others play their hands."]
    elseif h.phase == "house" then
        said = L["The house draws until it beats the best hand standing, or busts."]
    elseif h.phase == "done" then
        said = B.Said(h)
    end
    for _, f in ipairs(h and h.phase == "done" and h.feats or {}) do
        said = (said ~= "" and (said .. "\n") or "") .. U.GOLD .. L["Achievement: %s"]:format(f.name) .. "|r"
    end
    local match = B.MatchSaid()
    if match and not (h and h.phase ~= "done") then
        said = (said ~= "" and (said .. "\n") or "") .. match
    end
    frame.said:SetText(said)
    frame.coach:SetText(B.CoachSaid() or "")
    frame.chips:SetText(L["%d chips"]:format(B.Chips()))
    local betting = B.Betting()
    frame.bet:SetText((h and h.phase ~= "done") and L["Your bet: %d"]:format(h.bet) or (betting and L["Your bet: %d"]:format(B.Bet()) or ""))
    frame.amount:SetText(betting and L["Up and down: %d more or less; left and right: %d"]:format(B.STEP, 5 * B.STEP) or "")

    -- a bet down; the end of a hand across the felt
    if U.Changed(W, "bet", h) then U.Sound("chips") end                     -- (a new hand)
    if U.Changed(W, "done", h and h.phase == "done" and h) then
        local net = (h.paid or 0) - h.bet
        if h.feats then                                                      -- (an achievement, over the hand's end)
            U.Banner(frame, L["Achievement: %s"]:format(h.feats[1].name), true, 220)
        elseif h.over then                                                   -- (the match's end, over the hand's)
            U.Banner(frame, h.over == "won" and L["You broke the house!"]
                or (h.over == "richer" and L["%s wins the match"]:format(B.Mine().winner or "?") or L["The house wins the match"]),
                h.over == "won", 220)
        else
            U.Banner(frame, net > 0 and L["You win %d"]:format(net) or (net < 0 and L["You lose %d"]:format(-net) or L["A push"]),
                WON[h.result] and true or (net < 0 and false or nil), 220)
        end
    end

    local choices = B.Choices()
    local hints = {}
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then hints[#hints + 1] = { "PAD3", choices.x[1] } end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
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
    self:Refresh()
    return true
end

B.Refresh = function() W:Refresh() end

function ControllerCamHUD_Blackjack() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_BLACKJACK = L["Blackjack"]
ns.RegisterCommand("blackjack", function() W:Toggle() end, "/cchud blackjack",
    "open or close Blackjack against the house, for chips (never gold): a goblin deals and plays to beat you, and blackjack pays 3 to 2. Break the house's bank to win the match; now and then NPC players sit with you. The coach teaches card counting. Your chips are kept")

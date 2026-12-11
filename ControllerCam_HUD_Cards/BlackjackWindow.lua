-- ControllerCam HUD: Blackjack against the house (the window). /cchud blackjack, or its key binding.
-- At the top, the house's cards (one face down until it plays) and its total; under them what just happened; then
-- your cards and your total; at the bottom your chips and your bet. With the controller: between hands the d-pad
-- sets the bet (up and down by B.STEP, left and right by five times that) and A deals; in a hand A hits, X stands,
-- Y doubles (on your first two cards); B closes the window (a hand you were playing waits for you). With the mouse:
-- click the words at the bottom. The d-pad and B are bound to the window while it is open, A, X and Y only while
-- they have a use (ns.PadKeys); a fight closes it and gives every button back.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, B, U = ns.Cards, ns.Blackjack, ns.TableUI   -- (the look every table game shares: TableUI.lua)

local W = { house = {}, you = {} }
ns.BlackjackWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
W.CARDS = 8             -- cards shown in a hand at most (a ninth cannot be under 21)
local GAP = 8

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
    frame.sub:SetText(L["A goblin of the Steamwheedle Cartel deals. The house stands on every 17; blackjack pays 3 to 2."])

    local x0 = Row(W.house, -82)
    frame.houseName = U.Text(stage, "head")
    frame.houseName:SetPoint("TOPLEFT", stage, "TOPLEFT", x0, -58)
    frame.said = U.Text(stage, "body", "CENTER")
    frame.said:SetPoint("TOP", stage, "TOP", 0, -186)
    frame.said:SetWidth(U.WIDTH - 60)
    if frame.said.SetWordWrap then frame.said:SetWordWrap(true) end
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
    local said = ""
    if not h then
        said = B.Chips() >= B.MIN and L["Set your bet with the d-pad, then A deals."] or ""
    elseif h.phase == "house" then
        said = L["The house draws to 17."]
    elseif h.phase == "done" then
        said = B.Said(h)
    end
    if B.Chips() < B.MIN and not (h and h.phase ~= "done") then
        said = (said ~= "" and (said .. "\n") or "") .. L["You are out of chips. The house gives you a new stack."]
    end
    frame.said:SetText(said)
    frame.chips:SetText(L["%d chips"]:format(B.Chips()))
    local betting = B.Betting()
    frame.bet:SetText((h and h.phase ~= "done") and L["Your bet: %d"]:format(h.bet) or (betting and L["Your bet: %d"]:format(B.Bet()) or ""))
    frame.amount:SetText(betting and L["Up and down: %d more or less; left and right: %d"]:format(B.STEP, 5 * B.STEP) or "")

    -- a bet down; the end of a hand across the felt
    if U.Changed(W, "bet", h and h.deck) then U.Sound("chips") end           -- (each hand its own deck)
    if U.Changed(W, "done", h and h.phase == "done" and h) then
        local net = (h.paid or 0) - h.bet
        U.Banner(frame, net > 0 and L["You win %d"]:format(net) or (net < 0 and L["You lose %d"]:format(-net) or L["A push"]),
            WON[h.result] and true or (net < 0 and false or nil), 220)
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
    "open or close Blackjack against the house, for chips (never gold): a goblin deals, the house stands on every 17 and blackjack pays 3 to 2. You play it alone; your chips are kept")

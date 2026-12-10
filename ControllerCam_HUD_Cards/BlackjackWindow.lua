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
local C = ns.colors
local K, B = ns.Cards, ns.Blackjack

local W = { house = {}, you = {} }
ns.BlackjackWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
W.CARDS = 8             -- cards shown in a hand at most (a ninth cannot be under 21)
local WIDTH, HEIGHT = 600, 400
local CARD_W, CARD_H = 56, 80
local GOLD = "|cffffd24d"

local frame

function W.Press(key) W:Pad(key) end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Row(list, y)
    for i = 1, W.CARDS do
        local c = K.NewFace(frame, CARD_W, CARD_H, 16)
        c:SetPoint("TOPLEFT", frame, "TOPLEFT", 24 + (i - 1) * (CARD_W + 8), y)
        list[i] = c
    end
end

local function Build()
    frame = CreateFrame("Frame", "ControllerCamHUD_BlackjackWindow", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(0.04, 0.06, 0.08, 0.96)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" } }) do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], frame, side[1])
        t:SetPoint(side[2], frame, side[2])
        t:SetHeight(1)
        t:SetColorTexture(0.95, 0.8, 0.4, 0.6)
    end
    frame.felt = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.felt:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -36)
    frame.felt:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 64)
    frame.felt:SetColorTexture(0.05, 0.2, 0.12, 0.95)
    frame.title = ns.FontString(frame, 15, "LEFT")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -10)
    frame.title:SetText(L["Blackjack"])
    frame.sub = ns.FontString(frame, 9, "LEFT")
    frame.sub:SetPoint("LEFT", frame.title, "RIGHT", 10, -1)
    frame.sub:SetTextColor(unpack(C.muted))
    frame.sub:SetText(L["A goblin of the Steamwheedle Cartel deals. The house stands on every 17; blackjack pays 3 to 2."])

    frame.houseName = ns.FontString(frame, 11, "LEFT")
    frame.houseName:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -46)
    Row(W.house, -64)
    frame.said = ns.FontString(frame, 12, "CENTER")
    frame.said:SetPoint("TOP", frame, "TOP", 0, -160)
    frame.said:SetWidth(WIDTH - 60)
    if frame.said.SetWordWrap then frame.said:SetWordWrap(true) end
    frame.youName = ns.FontString(frame, 11, "LEFT")
    frame.youName:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -198)
    Row(W.you, -216)

    frame.chips = ns.FontString(frame, 12, "LEFT")
    frame.chips:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 18, 38)
    frame.bet = ns.FontString(frame, 12, "RIGHT")
    frame.bet:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 38)
    frame.amount = ns.FontString(frame, 9, "RIGHT")
    frame.amount:SetPoint("BOTTOMRIGHT", frame.bet, "TOPRIGHT", 0, 4)
    frame.amount:SetWidth(360)
    frame.amount:SetTextColor(unpack(C.muted))
    frame.hint = ns.FontString(frame, 9, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 10)
    frame.hint:SetTextColor(unpack(C.muted))

    W.keys = ns.PadKeys("Blackjack", W.KEYS, function(key) W:Pad(key) end, function() frame:Hide() end)
    W.act = {}                                            -- (each of A, X and Y bound only while it has a use)
    for which, key in pairs(W.ACT) do
        W.act[which] = ns.PadKeys("Blackjack" .. which:upper(), { key }, function(k) W:Pad(k) end)
    end
    frame:SetScript("OnHide", ns.Protect(function()
        W.keys:Set(false)
        for _, k in pairs(W.act) do k:Set(false) end
    end))
    frame:Hide()
    W.frame = frame
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
local function Paint(list, cards, hidden)
    for i, c in ipairs(list) do
        local card = cards and cards[i]
        if hidden and i == 2 and card then K.Paint(c, nil, true)
        else K.Paint(c, card, false) end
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
    frame.youName:SetText(h and (GOLD .. L["You: %d"]:format(B.Total(h.you)) .. "|r") or "")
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

    local choices = B.Choices()
    local hints = {}
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then hints[#hints + 1] = { "PAD3", choices.x[1] } end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    if betting then hints[#hints + 1] = { "PADDUP", L["Amount"], mouse = false } end
    hints[#hints + 1] = { "PAD2", L["Close"] }
    ns.Hints(frame.hint, hints, W.Press)
    for which, k in pairs(W.act) do k:Set(choices[which] ~= nil) end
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

function W:Close()
    if frame then frame:Hide() end
    if self.keys then self.keys:Set(false) end
    for _, k in pairs(self.act or {}) do k:Set(false) end
end

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    frame:Show()
    self.keys:Set(true)
    self:Refresh()
    return true
end

B.Refresh = function() W:Refresh() end

function ControllerCamHUD_Blackjack() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_BLACKJACK = L["Blackjack"]
ns.RegisterCommand("blackjack", function() W:Toggle() end, "/cchud blackjack",
    "open or close Blackjack against the house, for chips (never gold): a goblin deals, the house stands on every 17 and blackjack pays 3 to 2. You play it alone; your chips are kept")

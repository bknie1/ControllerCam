-- ControllerCam HUD: Tinderbox, the card game (the window). /cchud tinderbox (or /cchud duel), or its key binding.
-- It opens in the table window of TableUI.lua (U.Window: the look every table game shares), over the whole screen
-- (frame.full: the game needs the room more than the chat does): the game's name across the top, what the buttons do along the bottom, and the game in the body between, laid out each time it changes (W:Layout) so nothing runs
-- into anything else, at any size of text:
--   * at the top, the other player: their Stronghold, block, how many cards they hold, their piles, their banners;
--   * the field fills the middle: the cards played last turn and this turn, left to right, each with what it did
--     (the dice it rolled, the card a Pickpocket took), so the other player's turn can be followed; beside them,
--     whose turn it is, the seconds left, and a line or two about the table;
--   * above the row, your own side; and at the bottom of the body a row of cards with a line over it: your hand
--     while you play, the pool while you draft, your collection between matches. A card you have not earned is a
--     mystery: its face shows the goal that earns it, never the card.
-- With the controller: left and right on the d-pad pick a card; A plays it, takes it in the draft, or starts what
-- the line at the bottom says (practice against the training dummy, open a table, sit down, start the match);
-- X ends your turn, or brings the picked card to the draft (or leaves it at home); Y leaves (during a match, that
-- gives it up), or starts a practice; B closes the window (a match at a table goes on: a turn you do not take ends
-- by itself). With the mouse: click a card to pick it, click it again to play or take it, or click the words at
-- the bottom. Left, right and B are bound to the window while it is open, A, X and Y only while they have a use
-- (ns.PadKeys); a fight closes it and gives every button back.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors
local K, T, D, U = ns.Cards, ns.Table, ns.Duel, ns.TableUI   -- (the look every table game shares: TableUI.lua)

local W = { row = {}, backs = {} }
ns.DuelWindow = W

W.KEYS = { "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
W.MAX_SHOWN = 9         -- cards in the row at most (as many as the window's width takes)
W.SHOWN = 6
W.LOG = 6               -- cards played, shown in a lane of the field at most
W.LANE_GAP = 14         -- between two cards played
W.BACKS = 10            -- their hand's cards shown face down at most
W.PORTRAIT = 72         -- a side's portrait
W.INFO_W = 420          -- a side's words beside it, at most
W.DRAIN = 0.35          -- of the bar a second: what was lost shrinks after a hit
W.SHAKE = 0.4           -- seconds a portrait shakes when its Stronghold is hit
W.FROM_THEM, W.FROM_YOU = { 90, 140 }, { -90, -140 }   -- where a card played flies in from: its side's corner
W.CARD = { min = 136, max = 230, share = 0.3, wide = 0.72 }  -- the row's cards: a share of the body's height
W.CARD_GAP = 10
W.LIFT = 12             -- the picked card stands up this much
local GOLD = "|cffffd24d"
W.BLUE, W.RED, W.GREEN = { 0.55, 0.8, 1 }, { 1, 0.4, 0.35 }, { 0.45, 0.9, 0.45 }
W.FLASH = 2.5           -- seconds a callout stays before it fades (over one more)
local BAR_W, BAR_H = 260, 12
local FP = 12           -- room inside the field

local frame

local function Now() return GetTime and GetTime() or 0 end

local function Colour(rgb, text)
    local function B(x) return math.floor(x * 255 + 0.5) end
    return ("|cff%02x%02x%02x%s|r"):format(B(rgb[1]), B(rgb[2]), B(rgb[3]), text)
end

function W.Press(key) W:Pad(key) end

local function ClassColour(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return c and { c.r, c.g, c.b } or nil
end

local function ClassName(class)
    local names = LOCALIZED_CLASS_NAMES_MALE
    return names and class and names[class] or (class and (class:sub(1, 1) .. class:sub(2):lower())) or ""
end

-- Creature cards in their set's colour; class cards in the class's; starter cards grey
local SET_COLOURS = {
    pack = { 0.55, 0.38, 0.2 }, dragon = { 0.75, 0.2, 0.15 }, demon = { 0.5, 0.2, 0.6 }, elemental = { 0.2, 0.55, 0.8 },
    giant = { 0.45, 0.42, 0.38 }, scourge = { 0.25, 0.45, 0.9 }, bandit = { 0.6, 0.15, 0.15 },
    murloc = { 0.15, 0.6, 0.5 }, goblin = { 0.85, 0.25, 0.15 },
}

-- A card, as the face draws it
function W.Info(key, class)
    local c = D.CARDS[key]
    if not c then return nil end
    local set = D.SET_OF[key]
    local colour = set and SET_COLOURS[set.key] or ((key ~= "strike" and key ~= "guard") and ClassColour(class) or nil)
    return { name = D.Name(key), cost = c.cost, text = D.Text(key), icon = D.Icon(key), colour = colour }
end

-- A card not earned yet: the goal, never the card (a creature card's defeats; a class card's Embers)
function W.Mystery(key, class)
    local goal, progress
    if D.SET_OF[key] then goal, progress = D.Goal(key) else goal, progress = D.RoadGoal(class, key) end
    return { mystery = true, goal = goal, progress = progress }
end

-- A line with a button in it ("No table open. (A) to open one."): with a controller only. With the mouse the
-- words to click are in the footer, and the line says nothing of buttons.
local function Prompt(key, words)
    if not ns.IsGamepadUI() then return nil end
    return words:format(ns.KeyText(key))
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
-- A player's side: their portrait in a gold frame, and beside it (toward the middle of the screen) their name, their
-- Stronghold's bar, its numbers, their piles, and what meets the swings coming. W.mine sits at the bottom left,
-- W.them at the top right, facing each other across the field (flip: their parts right-aligned, toward the left)
local function Side(body, flip)
    local s = { flip = flip }
    local just = flip and "RIGHT" or "LEFT"
    s.ring = body:CreateTexture(nil, "BORDER")
    s.ring:SetColorTexture(U.COLOURS.gold[1], U.COLOURS.gold[2], U.COLOURS.gold[3], 0.85)
    s.portrait = body:CreateTexture(nil, "ARTWORK")
    s.portrait:SetPoint("TOPLEFT", s.ring, "TOPLEFT", 2, -2)
    s.portrait:SetPoint("BOTTOMRIGHT", s.ring, "BOTTOMRIGHT", -2, 2)
    s.name = U.Text(body, "name", just)
    s.barBack = body:CreateTexture(nil, "BORDER")
    s.barBack:SetSize(BAR_W, BAR_H)
    s.barBack:SetColorTexture(0.2, 0.06, 0.05, 1)
    s.loss = body:CreateTexture(nil, "ARTWORK", nil, 1)    -- (what was just lost: shrinks after the bar, W:Step)
    s.loss:SetHeight(BAR_H)
    s.loss:SetPoint("TOPLEFT", s.barBack, "TOPLEFT")
    s.loss:SetColorTexture(1, 0.85, 0.6, 0.9)
    s.bar = body:CreateTexture(nil, "ARTWORK", nil, 2)
    s.bar:SetHeight(BAR_H)
    s.bar:SetPoint("TOPLEFT", s.barBack, "TOPLEFT")
    s.bar:SetColorTexture(0.25, 0.75, 0.3, 1)
    s.line = U.Text(body, "line", just)
    if s.line.SetWordWrap then s.line:SetWordWrap(true) end
    s.piles = U.Text(body, "detail", just)
    s.piles:SetTextColor(unpack(C.muted))
    s.guard = U.Text(body, "line", just)               -- (what meets the swings: dodge, counter, Divine Shield)
    s.guard:SetTextColor(unpack(W.BLUE))
    s.shield = body:CreateTexture(nil, "ARTWORK")         -- (block: a shield and its number, by the bar)
    s.shield:SetSize(18, 18)
    s.shield:SetTexture("Interface\\Icons\\INV_Shield_06")
    s.shield:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    s.shieldText = U.Text(body, "label", just)
    s.shieldText:SetTextColor(unpack(W.BLUE))
    s.callout = U.Text(body, "call", just)            -- (what just happened to this side: "-5", "4 blocked")
    s.callout:SetAlpha(0)
    s.banners = U.Text(body, "body", just)            -- (their cards in play: in the field, by their corner)
    if s.banners.SetWordWrap then s.banners:SetWordWrap(true) end
    return s
end

-- A card played, in the field: a card, and under it what it did
local function LogCard(body)
    local c = U.PlayCard(body, "large")
    c.did = U.Text(body, "detail", "CENTER")
    c.did:SetPoint("TOP", c, "BOTTOM", 0, -4)
    if c.did.SetWordWrap then c.did:SetWordWrap(true) end
    return c
end

-- A lane of the field: the cards one side played on its latest turn, and its name over them
local function Lane(body, flip)
    local lane = { flip = flip, cards = {}, shown = 0 }
    lane.who = U.Text(body, "label", flip and "RIGHT" or "LEFT")
    for i = 1, W.LOG do lane.cards[i] = LogCard(body) end
    return lane
end

local function Build()
    frame = U.Window("ControllerCamHUD_DuelWindow", L["Tinderbox"], W, function() W:Clock() end)
    frame.full = true                                       -- (the whole screen: U.Fit)
    local body = frame.body

    W.them = Side(body, true)
    frame.tabs = U.Text(frame, "label", "RIGHT")            -- (the lobby's tabs, across the top: LB / RB)
    frame.tabs:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -U.PAD, -U.PAD - 4)
    for i = 1, W.BACKS do                                  -- (their hand, face down, along the top)
        local c = U.PlayCard(body, "large")
        W.backs[i] = c
    end

    -- the field: their lane over yours, whose turn and the table on the left, their cards in play on the right
    frame.field = body:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.field:SetColorTexture(unpack(U.COLOURS.felt))
    frame.felt = frame.field
    frame.split = body:CreateTexture(nil, "BORDER")          -- (between the two lanes)
    frame.split:SetColorTexture(U.COLOURS.edge[1], U.COLOURS.edge[2], U.COLOURS.edge[3], 0.35)
    frame.split:SetHeight(1)
    W.lanes = { them = Lane(body, true), mine = Lane(body, false) }
    frame.status = U.Text(body, "label", "LEFT")
    if frame.status.SetWordWrap then frame.status:SetWordWrap(true) end
    frame.turn = U.Text(body, "name", "LEFT")
    frame.fair = U.Text(body, "note", "RIGHT")
    frame.fair:SetTextColor(unpack(C.muted))

    W.mine = Side(body, false)
    frame.why = U.Text(body, "line", "RIGHT")
    frame.why:SetTextColor(1, 0.55, 0.4)

    -- your hand (the pool, your collection), a line over it
    frame.label = U.Text(body, "label", "LEFT")
    frame.more = U.Text(body, "body", "RIGHT")
    frame.more:SetTextColor(unpack(C.muted))
    for i = 1, W.MAX_SHOWN do
        local c = U.PlayCard(body, "large")
        c:EnableMouse(true)
        c:SetScript("OnMouseUp", ns.Protect(function() W:Click(i) end))
        c.lit = c:CreateTexture(nil, "OVERLAY")
        c.lit:SetPoint("TOPLEFT", c, "BOTTOMLEFT", 0, -3)
        c.lit:SetPoint("TOPRIGHT", c, "BOTTOMRIGHT", 0, -3)
        c.lit:SetHeight(3)
        c.lit:SetColorTexture(unpack(U.COLOURS.gold))
        c.lit:Hide()
        c.tag = U.Text(body, "detail", "CENTER")          -- (under the card: whose it is in the draft; in draft)
        c.tag:SetPoint("TOP", c, "BOTTOM", 0, -9)
        W.row[i] = c
    end

    U.Keys(W, "Duel", W.KEYS, frame)                      -- (A, X and Y bound only while they have a use)
    frame:Hide()
end

-- Every frame: the callouts fade, a Stronghold's bar drains after a hit, a portrait shakes when it is hit
function W:Step(dt)
    self:Fade()
    for _, s in ipairs({ W.them, W.mine }) do
        if s and s.lossShare and s.share then
            if s.lossShare > s.share then
                s.lossShare = math.max(s.share, s.lossShare - (dt or 0) * W.DRAIN)
            end
            local w = BAR_W * s.lossShare
            if w > 0.5 and s.lossShare > s.share then s.loss:SetWidth(w); s.loss:Show() else s.loss:Hide() end
        end
        if s and s.shake then
            s.shake = s.shake - (dt or 0)
            local k = math.max(0, s.shake / W.SHAKE)
            local dx = k > 0 and math.sin((W.SHAKE - s.shake) * 70) * 5 * k or 0
            if s.ringAt then
                s.ring:ClearAllPoints()
                s.ring:SetPoint("TOPLEFT", s.ringAt[1], "TOPLEFT", s.ringAt[2] + dx, s.ringAt[3])
            end
            if s.shake <= 0 then s.shake = nil end
        end
    end
end

-- How wide your side's corner is (portrait and words), at this size of window
local function Corner(bw)
    return W.PORTRAIT + 12 + math.floor(math.min(W.INFO_W, bw * 0.3))
end

-- The window sized to the screen, and the hand's cards to the window
function W:Fit()
    U.Fit(frame)
    local bw, bh = frame.bodyW, frame.bodyH
    local h = math.floor(math.max(W.CARD.min * 0.8, math.min(W.CARD.max, bh * W.CARD.share)))
    local w = math.floor(h * W.CARD.wide)
    W.cardW, W.cardH = w, h
    local room = bw - Corner(bw) - W.CARD_GAP * 2
    W.SHOWN = math.max(3, math.min(W.MAX_SHOWN, math.floor((room + W.CARD_GAP) / (w + W.CARD_GAP))))
    for i, c in ipairs(W.row) do
        K.SizePlayCard(c, w, h)
        c.tag:SetWidth(w + W.CARD_GAP - 2)
        if i > W.SHOWN then U.PaintPlay(frame, c, nil); c.tag:SetText(""); c.lit:Hide() end
    end
end

---------------------------------------------------------------------------
-- Laying out: their corner and hand across the top, your corner and hand across the bottom, the field between
---------------------------------------------------------------------------
local function Text(fs, size) return (fs:GetText() or "") ~= "" and K.Height(fs, size * 1.25) or 0 end

local function Width(fs)
    local ok, w = pcall(fs.GetStringWidth, fs)
    return (ok and type(w) == "number" and w > 0) and w or #(fs:GetText() or "") * 7
end

-- A side's corner, its top at y: the portrait at the edge, the words beside it (toward the middle). Its height
local function PlaceSide(s, body, y, bw)
    if (s.name:GetText() or "") == "" then return 0 end
    local P, infoW = W.PORTRAIT, Corner(bw) - W.PORTRAIT - 12
    local edge, toward = s.flip and "TOPRIGHT" or "TOPLEFT", s.flip and -1 or 1
    local px = s.flip and (bw - P) or 0
    s.ring:SetSize(P, P)
    s.ringAt = { body, px, -y }
    s.ring:ClearAllPoints()
    s.ring:SetPoint("TOPLEFT", body, "TOPLEFT", px, -y)
    local x = s.flip and (bw - P - 12) or (P + 12)        -- (the words' edge nearest the portrait)
    local function At(fs, top, w)
        fs:ClearAllPoints()
        fs:SetPoint(edge, body, "TOPLEFT", x, -top)
        if w then fs:SetWidth(w) end
    end
    local top = y
    At(s.name, top, infoW)
    top = top + Text(s.name, 14) + 6
    s.barBack:ClearAllPoints()
    s.barBack:SetPoint(edge, body, "TOPLEFT", x, -top)
    s.shield:ClearAllPoints()
    s.shield:SetPoint(s.flip and "RIGHT" or "LEFT", s.barBack, s.flip and "LEFT" or "RIGHT", 10 * toward, 0)
    s.shieldText:ClearAllPoints()
    s.shieldText:SetPoint(s.flip and "RIGHT" or "LEFT", s.shield, s.flip and "LEFT" or "RIGHT", 4 * toward, 0)
    s.callout:ClearAllPoints()
    s.callout:SetPoint(s.flip and "RIGHT" or "LEFT", s.shieldText, s.flip and "LEFT" or "RIGHT", 16 * toward, 0)
    top = top + BAR_H + 6
    At(s.line, top, infoW)
    top = top + Text(s.line, 12) + 3
    At(s.piles, top, infoW)
    top = top + Text(s.piles, 10) + 3
    At(s.guard, top, infoW)
    top = top + Text(s.guard, 12)
    return math.max(P, top - y)
end

-- A lane's cards, at a size, from x across; the name over them at the lane's top
local function PlaceLane(lane, body, top, x, cw, ch, whoH)
    lane.who:ClearAllPoints()
    if lane.flip then
        local across = lane.shown * (cw + W.LANE_GAP) - W.LANE_GAP
        lane.who:SetPoint("TOPRIGHT", body, "TOPLEFT", x + math.max(across, 0), -top)
    else
        lane.who:SetPoint("TOPLEFT", body, "TOPLEFT", x, -top)
    end
    for i = 1, lane.shown do
        local c = lane.cards[i]
        if c.w ~= cw or c.h ~= ch then K.SizePlayCard(c, cw, ch) end
        U.Place(c, "TOPLEFT", body, "TOPLEFT", x + (i - 1) * (cw + W.LANE_GAP), -(top + whoH + 6))
    end
end

function W:Layout()
    local body, bw, bh = frame.body, frame.bodyW, frame.bodyH
    local gap = U.GAP
    local corner = Corner(bw)

    -- along the bottom: your corner at the left, your hand beside it (the tags under the cards, the line over)
    local tagH = K.Height(W.row[1].tag, 12)
    local rowBottom = tagH + 12
    local cardTop = rowBottom + W.cardH + W.LIFT
    local n = 0
    for i = 1, W.SHOWN do if W.row[i]:IsShown() then n = i end end
    local handX = corner + W.CARD_GAP * 2
    local handW = bw - handX
    local across = n * (W.cardW + W.CARD_GAP) - W.CARD_GAP
    local x0 = handX + math.floor(math.max(0, handW - across) / 2)
    for i = 1, W.SHOWN do
        local c = W.row[i]
        U.Place(c, "BOTTOMLEFT", body, "BOTTOMLEFT", x0 + (i - 1) * (W.cardW + W.CARD_GAP), rowBottom)
        U.Lift(c, c.up and W.LIFT or 0)
    end
    frame.label:ClearAllPoints()
    frame.label:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", handX, cardTop + 8)
    frame.label:SetWidth(handW * 0.55)
    frame.more:ClearAllPoints()
    frame.more:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, cardTop + 8)
    frame.why:ClearAllPoints()                            -- (why a card cannot be played: where the count is)
    frame.why:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, cardTop + 8)
    frame.why:SetWidth(handW * 0.45)
    local rowBlock = cardTop + 8 + math.max(Text(frame.label, 13), Text(frame.why, 12), 16)
    local mineH = PlaceSide(W.mine, body, 0, bw)             -- (measured, then put at the bottom)
    local bottomH = math.max(rowBlock, mineH)
    if mineH > 0 then PlaceSide(W.mine, body, bh - mineH - math.max(0, (rowBlock - mineH) / 2), bw) end

    -- along the top: their corner at the right, their hand face down beside it
    local themH = PlaceSide(W.them, body, 0, bw)
    local backs = W.backsShown or 0
    local bkH = math.max(40, themH)
    local bkW = math.floor(bkH * W.CARD.wide)
    local step = math.floor(bkW * 0.6)
    local bx = bw - corner - W.CARD_GAP * 2 - (backs > 0 and ((backs - 1) * step + bkW) or 0)
    for i = 1, W.BACKS do
        local c = W.backs[i]
        if i <= backs then
            if c.w ~= bkW or c.h ~= bkH then K.SizePlayCard(c, bkW, bkH) end
            U.Place(c, "TOPLEFT", body, "TOPLEFT", bx + (i - 1) * step, 0)
        end
    end
    local y = themH > 0 and (themH + gap) or 0
    if backs > 0 then y = math.max(y, bkH + gap) end

    -- the field between
    local fieldBottom = bh - bottomH - gap
    local fieldH = math.max(120, fieldBottom - y)
    frame.field:ClearAllPoints()
    frame.field:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
    frame.field:SetSize(bw, fieldH)

    -- in it: the two lanes in the middle (theirs over yours); whose turn and the table at the left, over your
    -- cards in play; their cards in play at the right, over the note on the match
    local them, mine = W.lanes.them, W.lanes.mine
    local played = math.max(them.shown, mine.shown)
    local col = math.floor(math.max(220, bw * 0.24))
    local cx0, cx1 = col + FP, bw - col - FP
    local centreW = cx1 - cx0
    local laneH = math.floor((fieldH - FP * 3) / 2)
    local whoH = math.max(Text(them.who, 13), Text(mine.who, 13), 16)
    local cw, ch, didH = 0, 0, 0
    local fit = math.floor((centreW - (math.max(1, played) - 1) * W.LANE_GAP) / math.max(1, played))
    for _ = 1, 2 do                                          -- (twice: what a card did wraps by its width)
        ch = math.floor(math.max(50, math.min(W.cardH, laneH - whoH - 10 - didH, fit / W.CARD.wide)))
        cw = math.floor(ch * W.CARD.wide)
        didH = 0
        for _, lane in ipairs({ them, mine }) do
            for i = 1, lane.shown do
                lane.cards[i].did:SetWidth(cw + W.LANE_GAP - 2)
                didH = math.max(didH, Text(lane.cards[i].did, 10))
            end
        end
    end
    local function Across(lane) return math.max(0, lane.shown * (cw + W.LANE_GAP) - W.LANE_GAP) end
    PlaceLane(them, body, y + FP, cx1 - Across(them), cw, ch, whoH)          -- (theirs: toward their corner)
    PlaceLane(mine, body, y + FP * 2 + laneH, cx0, cw, ch, whoH)             -- (yours: toward yours)
    frame.split:ClearAllPoints()
    frame.split:SetPoint("TOPLEFT", body, "TOPLEFT", cx0, -(y + FP + laneH + FP / 2))
    frame.split:SetWidth(centreW)
    if played > 0 then frame.split:Show() else frame.split:Hide() end

    local textX, textW = FP, col - FP
    if played == 0 then textX, textW = math.floor(bw * 0.2), math.floor(bw * 0.6) end   -- (nothing played: the middle)
    frame.turn:ClearAllPoints()
    frame.turn:SetPoint("TOPLEFT", body, "TOPLEFT", textX, -(y + FP))
    frame.turn:SetWidth(textW)
    frame.status:ClearAllPoints()
    frame.status:SetPoint("TOPLEFT", frame.turn, "BOTTOMLEFT", 0, -8)
    frame.status:SetWidth(textW)
    W.them.banners:ClearAllPoints()
    W.them.banners:SetPoint("TOPRIGHT", body, "TOPLEFT", bw - FP, -(y + FP))
    W.them.banners:SetWidth(col - FP)
    W.mine.banners:ClearAllPoints()
    W.mine.banners:SetWidth(col - FP)
    W.mine.banners:SetPoint("TOPLEFT", body, "TOPLEFT", FP, -(fieldBottom - FP - Text(W.mine.banners, 11)))
    frame.fair:ClearAllPoints()
    frame.fair:SetPoint("BOTTOMRIGHT", body, "TOPLEFT", bw - 8, -(fieldBottom - 6))
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
function W.Left(v)
    if not (v and (v.phase == "play" or v.phase == "draft")) then return nil end
    return math.max(0, math.floor(v.left - (Now() - v.at) + 0.5))
end

function W:Clock()
    if not (frame and frame:IsShown()) then return end
    if D.confirm and not D.Asking(D.confirm.what) then   -- (a "press again" let run out: the button as it was)
        D.confirm = nil
        self:Refresh()
        return
    end
    local v = D.view
    local left = W.Left(v)
    if not (left and v.f) then frame.turn:SetText(""); return end
    local t = D.Table()
    local names = t and t.seats or {}
    local secs = D.practice and "" or (" " .. L["%d s"]:format(left))
    if v.phase == "draft" then
        frame.turn:SetText(D.MyPick() and (GOLD .. L["Your pick"] .. secs .. "|r")
            or (L["%s picks"]:format(names[v.f.draft.next] or "?") .. secs))
    elseif D.MyTurn() then
        frame.turn:SetText(GOLD .. L["Your turn: %d energy"]:format(v.f.sides[D.MySeat()].energy) .. secs .. "|r")
    else
        frame.turn:SetText(L["%s's turn"]:format(names[v.f.toAct] or "?") .. secs)
    end
end

local WHY = {
    energy = L["Not enough energy for this card."],
    opener = L["Only as the first card of your turn."],
    stealth = L["Only from Stealth."],
    points = L["No combo points to spend."],
    shock = L["One shock a turn."],
    health = L["Your Stronghold is too low for this card."],
    lasting = L["Three Lasting cards in play already."],
    copies = L["No more copies: 4 of a common card, 2 of a rare one, 1 of a once-a-match card."],
    full = L["No Strike or Guard left to swap out."],
    pet = L["No pet in play."],
    traps = L["A trap is set already."],
}

-- The swings a side has on their way to the other: their total, and how many
local function Swings(side)
    local total = 0
    for _, w in ipairs(side and side.swings or {}) do total = total + w.amount end
    return total, #(side and side.swings or {})
end

-- A side's portrait: your own face; theirs, their class's crest
local function Portrait(s, class, mine)
    local tex = s.portrait
    if mine and SetPortraitTexture and pcall(SetPortraitTexture, tex, "player") then
        tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        return
    end
    local c = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    if c then
        tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
        tex:SetTexCoord(c[1], c[2], c[3], c[4])
    else
        tex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
end

local function ShowSide(s, side, name, class, mine, other, match)
    s.name:SetText(name or "")
    local colour = ClassColour(class)
    if colour then s.name:SetTextColor(colour[1], colour[2], colour[3]) else s.name:SetTextColor(1, 1, 1) end
    s.guard:SetText("")
    if name then s.ring:Show(); s.portrait:Show(); Portrait(s, class, mine) else s.ring:Hide(); s.portrait:Hide() end
    if not side then
        s.share, s.lossShare, s.seen = nil, nil, nil
        s.loss:Hide()
        s.barBack:Hide(); s.bar:Hide(); s.shield:Hide(); s.shieldText:SetText("")
        s.line:SetText(name and class and ClassName(class) or "")
        s.piles:SetText("")
        s.banners:SetText("")
        return
    end
    s.barBack:Show()
    local share = math.max(0, math.min(1, side.health / D.HEALTH))
    if share > 0 then s.bar:SetWidth(BAR_W * share); s.bar:Show() else s.bar:Hide() end
    if s.seen == match and s.share and share < s.share then  -- (hit: the lost part lingers, the portrait shakes)
        s.lossShare = math.max(s.lossShare or s.share, s.share)
        s.shake = W.SHAKE
    elseif not s.lossShare or s.seen ~= match or share > s.lossShare then
        s.lossShare = share
    end
    s.share, s.seen = share, match
    local parts = { L["Stronghold %d"]:format(math.max(0, side.health)) }
    local incoming, count = Swings(other)
    if incoming > 0 then
        parts[#parts + 1] = Colour(W.RED, (count == 1 and L["Incoming %d"] or L["Incoming %d (%d swings)"])
            :format(incoming, count))
    end
    if side.block > 0 then
        parts[#parts + 1] = L["Block %d"]:format(side.block)
        s.shield:Show()
        s.shieldText:SetText(tostring(side.block))
    else
        s.shield:Hide()
        s.shieldText:SetText("")
    end
    local guard = {}
    if side.immune then guard[#guard + 1] = L["Every attack misses"] end
    if side.evade > 0 then guard[#guard + 1] = L["Evade %d"]:format(side.evade) end
    if side.dodge > 0 then guard[#guard + 1] = L["Dodge %d"]:format(side.dodge) end
    if side.counter > 0 then guard[#guard + 1] = L["Counter %d"]:format(side.counter) end
    if side.soak > 0 then guard[#guard + 1] = L["Ignore %d"]:format(side.soak) end
    if side.saved then guard[#guard + 1] = GOLD .. L["Saved at 1, once"] .. "|r" end
    if side.stealth then guard[#guard + 1] = GOLD .. L["In Stealth"] .. "|r" end
    if side.points > 0 then guard[#guard + 1] = GOLD .. L["Combo %d"]:format(side.points) .. "|r" end
    if #side.traps > 0 then guard[#guard + 1] = GOLD .. L["Traps %d"]:format(#side.traps) .. "|r" end
    s.guard:SetText(table.concat(guard, "   "))
    if mine then parts[#parts + 1] = L["Energy %d of %d"]:format(side.energy, D.ENERGY) end
    if side.venomTurns > 0 then parts[#parts + 1] = L["Poisoned: %d for %d turns"]:format(side.venom, side.venomTurns) end
    s.line:SetText(table.concat(parts, "    "))
    s.piles:SetText(L["Hand %d, draw pile %d, discards %d"]:format(#side.hand, #side.draw, #side.discard))
    local names = {}
    for _, key in ipairs(side.bannerKeys) do
        local what = W.Lasting(key)
        if side.left[key] then what = L["%s, %d turns left"]:format(what, side.left[key]) end
        names[#names + 1] = GOLD .. D.Name(key) .. "|r" .. (what ~= "" and (": " .. what) or "")
    end
    s.banners:SetText(table.concat(names, "\n"))
end

-- What a card that stays in play does, in a few words (beside the side it is in play for)
function W.Lasting(key)
    local c = D.CARDS[key] or {}
    local out = {}
    if c.sharpen then out[#out + 1] = L["+%d on each attack"]:format(c.sharpen) end
    if c.harden then out[#out + 1] = L["+%d on each block"]:format(c.harden) end
    if c.kinSharpen then out[#out + 1] = L["+%d on each Murloc"]:format(c.kinSharpen) end
    if c.heal then out[#out + 1] = L["mends %d each turn"]:format(c.heal) end
    if c.each then out[#out + 1] = L["%d attack each turn"]:format(c.each) end
    if c.ward then out[#out + 1] = L["%d block each turn"]:format(c.ward) end
    if c.keep then out[#out + 1] = L["block stays"] end
    if c.cheap then out[#out + 1] = L["+%d on cheap attacks"]:format(c.cheap) end
    if c.lightMend then out[#out + 1] = L["hits mend %d"]:format(c.lightMend) end
    if c.firstDraw then out[#out + 1] = L["first attack draws %d"]:format(c.firstDraw) end
    if c.chillOn then out[#out + 1] = L["attacks weaken theirs by %d"]:format(c.chillOn) end
    if c.echo then out[#out + 1] = L["big attacks swing again for %d"]:format(c.echo) end
    if c.holyUp then out[#out + 1] = L["+%d holy"]:format(c.holyUp) end
    if c.dull then out[#out + 1] = L["attacks on you -%d"]:format(c.dull) end
    if c.thorns then out[#out + 1] = L["attackers take %d"]:format(c.thorns) end
    if c.steady then out[#out + 1] = L["can't be dazed"] end
    if c.mana then out[#out + 1] = L["+%d energy each turn"]:format(c.mana) end
    if c.evadeEach then out[#out + 1] = L["evade %d each turn"]:format(c.evadeEach) end
    if c.coat then out[#out + 1] = L["hits poison %d"]:format(c.coat) end
    if c.poisonUp then out[#out + 1] = L["poisons +%d"]:format(c.poisonUp) end
    if c.flurry then out[#out + 1] = L["attacks swing again for %d"]:format(c.flurry) end
    if c.cpUp then out[#out + 1] = L["+%d combo"]:format(c.cpUp) end
    if c.finUp then out[#out + 1] = L["finishers +%d"]:format(c.finUp) end
    if c.finKeep then out[#out + 1] = L["finishers keep %d combo"]:format(c.finKeep) end
    if c.finEnergy then out[#out + 1] = L["finishers +%d energy"]:format(c.finEnergy) end
    if c.stealthUp then out[#out + 1] = L["Stealth attacks +%d"]:format(c.stealthUp) end
    if c.attackBlock then out[#out + 1] = L["attacks +%d block"]:format(c.attackBlock) end
    if c.magicUp then out[#out + 1] = L["spells +%d"]:format(c.magicUp) end
    if c.shadowUp then out[#out + 1] = L["Shadow +%d"]:format(c.shadowUp) end
    if c.totemCheap then out[#out + 1] = L["totems -%d energy"]:format(c.totemCheap) end
    if c.totemUp then out[#out + 1] = L["totems +%d"]:format(c.totemUp) end
    if c.counterEach then out[#out + 1] = L["a spell misses each turn"] end
    if c.holyTax then out[#out + 1] = L["Holy costs +%d"]:format(c.holyTax) end
    if c.petSharpen then out[#out + 1] = L["pet +%d"]:format(c.petSharpen) end
    if c.bleed then out[#out + 1] = L["poisons %d"]:format(c.bleed) end
    return table.concat(out, ", ")
end

-- What a card played did, in a few words, under it in the field: the swing it sent (and what more it got from a
-- combo or a card in play), the block it gave (and the defence chain's bonus), and what it left behind. What its
-- swing did when it landed is told in the field's text, at the end of the other player's turn
function W.Did(play)
    local c = D.CARDS[play.key] or {}
    local did = {}
    local function Add(s) did[#did + 1] = s end
    local rolled = 0
    if play.rolls then
        local faces = {}
        for i, r in ipairs(play.rolls) do faces[i] = tostring(r); rolled = rolled + r end
        Add(L["rolled %s"]:format(table.concat(faces, " + ")))
    end
    if play.attack > 0 then
        local more = play.attack - (c.attack or 0) - rolled
        if play.judged ~= nil then
            Add(play.judged and L["judged %s"]:format(D.Name(play.judged)) or L["judged, no Seal"])
            more = 0
        end
        Add("|cffff6659" .. (play.multi and L["swings %d x%d"]:format(play.attack, play.multi)
            or L["swings %d"]:format(play.attack)) .. "|r"
            .. (more > 0 and (" " .. GOLD .. ("(+%d)"):format(more) .. "|r") or ""))
        if play.echo then Add(L["and %d again"]:format(play.echo)) end
    elseif play.judged ~= nil then
        Add(play.judged and L["judged %s"]:format(D.Name(play.judged)) or L["judged, no Seal"])
    end
    if play.block > 0 then Add("|cff8cccff" .. L["+%d block"]:format(play.block) .. "|r") end
    if play.chain == "same" then Add(GOLD .. L["chain: +1 block"] .. "|r")
    elseif play.chain == "mixed" then Add(GOLD .. L["chain: ignore 1"] .. "|r") end
    if (play.mended or 0) > 0 then Add(Colour(W.GREEN, L["mends %d"]:format(play.mended))) end
    if play.school then Add(GOLD .. L["%s again"]:format(L[play.school == "fire" and "Fire" or play.school == "frost"
        and "Frost" or "Arcane"]) .. "|r") end
    if play.inForm then Add(GOLD .. L["in %s"]:format(D.Name(play.inForm)) .. "|r") end
    if play.spent and play.spent > 0 then Add(GOLD .. L["spent %d combo"]:format(play.spent) .. "|r") end
    if play.sprung then Add(GOLD .. L["sprang %s"]:format(D.Name(play.sprung)) .. "|r") end
    if play.stripped then Add(L["removed %s"]:format(D.Name(play.stripped))) end
    if play.element then Add(GOLD .. L["totem: +%d"]:format(c.elementUp or 0) .. "|r") end
    if play.recalled then Add(GOLD .. L["%d totems back"]:format(play.recalled) .. "|r") end
    if c.trap then Add(GOLD .. L["trap set"] .. "|r") end
    if c.venom then Add(L["poison %d for %d turns"]:format(c.venom, c.turns or 1)) end
    if c.draw then Add(L["draws %d"]:format(c.draw)) end
    if c.evade or c.dodge or c.counter or c.immune then Add("|cff8cccff" .. L["ready to dodge"] .. "|r") end
    if c.banner then Add(GOLD .. L["stays in play"] .. "|r") end
    if c.exhaust then Add(L["gone for the match"]) end
    if play.stole then Add(L["took %s"]:format(D.Name(play.stole.key))) end
    return table.concat(did, "\n")
end

---------------------------------------------------------------------------
-- Callouts: what just happened, written large beside the side it happened to, fading after W.FLASH seconds
---------------------------------------------------------------------------
local function Flash(s, parts)
    if #parts == 0 then return end
    s.callout:SetText(table.concat(parts, "   "))
    s.callout:SetAlpha(1)
    s.flashAt = Now()
end

function W:Fade()
    for _, s in ipairs({ W.them, W.mine }) do
        if s and s.flashAt then
            local a = 1 - math.max(0, Now() - s.flashAt - W.FLASH)
            if a <= 0 then s.callout:SetAlpha(0); s.flashAt = nil else s.callout:SetAlpha(a) end
        end
    end
end


-- A card just played: on the side it swings at, the swing coming; on its own side, the block it gave
function W:FlashPlay(play, sideOf)
    local c = D.CARDS[play.key] or {}
    local hit, own = {}, {}
    if play.attack > 0 then hit[#hit + 1] = Colour(W.RED, L["incoming %d"]:format(play.attack)) end
    if c.venom then hit[#hit + 1] = Colour(W.GREEN, L["poisoned"]) end
    if play.block > 0 then own[#own + 1] = Colour(W.BLUE, L["+%d block"]:format(play.block)) end
    if (play.mended or 0) > 0 then own[#own + 1] = Colour(W.GREEN, ("+%d"):format(play.mended)) end
    Flash(sideOf(3 - play.who), hit)
    Flash(sideOf(play.who), own)
end

-- Swings landed at the end of a turn: on the side they landed on, the damage, what was blocked and what missed
function W:FlashLanded(l, sideOf)
    if not l or #l.hits == 0 then return end
    local on, back = {}, {}
    if l.dealt > 0 then on[#on + 1] = Colour(W.RED, ("-%d"):format(l.dealt)) end
    if l.blocked > 0 then on[#on + 1] = Colour(W.BLUE, L["%d blocked"]:format(l.blocked)) end
    if l.missed > 0 then on[#on + 1] = Colour(W.BLUE, L["%d missed"]:format(l.missed)) end
    if l.thorns > 0 then back[#back + 1] = Colour(W.RED, L["-%d thorns"]:format(l.thorns)) end
    if l.mended > 0 then back[#back + 1] = Colour(W.GREEN, ("+%d"):format(l.mended)) end
    Flash(sideOf(l.who), on)
    Flash(sideOf(3 - l.who), back)
end

-- A turn begun: its block falling away, poison, what its cards in play did
function W:FlashBegin(b, sideOf)
    local own, other = {}, {}
    if b.faded > 0 then own[#own + 1] = Colour(W.BLUE, L["block fades (%d)"]:format(b.faded)) end
    if b.poison > 0 then own[#own + 1] = Colour(W.GREEN, L["poison -%d"]:format(b.poison)) end
    if b.heal > 0 then own[#own + 1] = Colour(W.GREEN, ("+%d"):format(b.heal)) end
    if b.ward > 0 then own[#own + 1] = Colour(W.BLUE, L["+%d block"]:format(b.ward)) end
    if b.harmony then own[#own + 1] = GOLD .. L["four totems: +%d energy"]:format(D.HARMONY) .. "|r" end
    if b.swing > 0 then other[#other + 1] = Colour(W.RED, L["incoming %d"]:format(b.swing)) end
    Flash(sideOf(b.who), own)
    Flash(sideOf(3 - b.who), other)
end

-- Something new in the match since the window last looked: its callouts (none for what was there when it opened)
function W:Happened(v, f, mine)
    local turnKey = v.match .. ":" .. f.turn
    local n = #(f.plays or {})
    local sideOf = function(seat) return seat == mine and W.mine or W.them end
    if W.seenTurn == turnKey then
        if n > (W.seenN or 0) and f.last then self:FlashPlay(f.last, sideOf) end
    elseif W.seenTurn ~= nil and f.begun then
        self:FlashBegin(f.begun, sideOf)
        if f.prev and f.prev.landed then self:FlashLanded(f.prev.landed, sideOf) end
        if n > 0 and f.last then self:FlashPlay(f.last, sideOf) end
    end
    W.seenTurn, W.seenN = turnKey, n
end

-- The cards each side played on its latest turn, in its lane (theirs over yours), newest last; and their hand, face
-- down along the top. A card new to a lane flies in from its side
local function ShowLog(f, v, names, mine, theirs, me)
    local turns = {}
    if f then
        for _, turn in ipairs({ f.prev or {}, f.plays or {} }) do
            if turn.who then turns[turn.who] = turn end
        end
    end
    local now = f and f.plays and f.plays.who
    for seat, lane in pairs({ [mine] = W.lanes.mine, [theirs] = W.lanes.them }) do
        local list = {}
        for _, play in ipairs(turns[seat] or {}) do list[#list + 1] = play end
        while #list > W.LOG do table.remove(list, 1) end
        for i, c in ipairs(lane.cards) do
            local play = list[i]
            if play then
                c.from = lane.flip and W.FROM_THEM or W.FROM_YOU
                local secret = D.CARDS[play.key] and D.CARDS[play.key].trap and play.who ~= me
                if secret then                                -- (their trap: face down, until it springs)
                    U.PaintPlay(frame, c, { mystery = true, goal = L["A trap, face down"], progress = "" })
                    c.did:SetText(GOLD .. L["trap set"] .. "|r")
                else
                    U.PaintPlay(frame, c, W.Info(play.key, v.classes[play.who]))
                    c.did:SetText(W.Did(play))
                end
                U.Dim(c, seat == now and 1 or 0.75)
            else
                U.PaintPlay(frame, c, nil)
                c.did:SetText("")
            end
        end
        lane.shown = #list
        local name = names[seat]
        lane.who:SetText(#list > 0 and name and ((seat == now and GOLD or "") .. name
            .. (seat == now and "|r" or "")) or "")
    end
    local held = f and f.sides[theirs] and #f.sides[theirs].hand or 0
    W.backsShown = math.min(W.BACKS, held)
    for i, c in ipairs(W.backs) do
        if i <= W.backsShown then U.PaintPlay(frame, c, nil, true) else U.PaintPlay(frame, c, nil) end
    end
end

local function Lines(...)
    local out = {}
    for i = 1, select("#", ...) do
        local line = select(i, ...)
        if line and line ~= "" then out[#out + 1] = line end
    end
    return table.concat(out, "\n")
end

local function Status(t, v, f, names)
    local grouped = ns.Comm and ns.Comm.GroupChannel()
    local kind = D.Row()
    if not t then
        if kind == "cards" and not grouped then
            return Lines(L["Join a party to play a friend."], Prompt("PAD1", L["Press %s to play the Target Dummy."]))
        end
        local open = Prompt("PAD1", L["%s to open one."])
        return Lines(L["No table open."] .. (open and (" " .. open) or ""), Prompt("PAD4", L["Press %s to play the Target Dummy."]))
    elseif not D.AtTable(t) then
        local sit = #t.seats < D.SEATS and Prompt("PAD1", L["%s to sit down."])
        return Lines(L["%s's table: %s."]:format(t.host, table.concat(names, ", ")) .. (sit and (" " .. sit) or ""))
    elseif not v or v.phase == "wait" then
        if D.Hosting() then
            return #names >= 2 and (Prompt("PAD1", L["%s to start."]) or L["Ready to start."])
                or L["Waiting for your party to sit down."]
        end
        return L["Waiting for %s to start the match."]:format(t.host)
    elseif v.phase == "seal" then
        return L["Sealing both decks."]
    elseif v.phase == "draft" then
        return L["Draft: take turns picking. Cards go home with their owners."]
    elseif v.phase == "play" and f then
        local lines = {}
        local l = f.prev and f.prev.landed
        if l and #l.hits > 0 then
            lines[#lines + 1] = L["Landed on %s: %d blocked, %d missed, %d to the Stronghold."]:format(
                names[l.who] or "?", l.blocked, l.missed, l.dealt)
        end
        local me = D.MySeat()
        if D.MyTurn() then
            local fc = D.Forecast()
            if fc and #fc.hits > 0 then
                lines[#lines + 1] = GOLD .. L["End your turn now: %d blocked, %d missed, you take %d."]:format(
                    fc.blocked, fc.missed, fc.dealt) .. "|r"
            else
                lines[#lines + 1] = L["Nothing is coming at you this turn."]
            end
        elseif me and Swings(f.sides[me]) > 0 then
            lines[#lines + 1] = L["Your swings land when %s ends the turn."]:format(names[f.toAct] or "?")
        end
        return Lines(unpack(lines))
    elseif v.phase == "over" then
        local how, who = v.ended:match("^(%a)(%d?)$")
        who = tonumber(who)
        if how == "t" then return L["The match ends even."] end
        if how == "f" and who then return L["%s wins: %s gave up."]:format(names[who] or "?", names[3 - who] or "?") end
        local won = who and L["%s wins the match."]:format(names[who] or "?") or nil
        local e = D.earned
        local got
        if e and e.embers and e.embers > 0 then
            got = L["+%d Embers"]:format(e.embers)
            local new = {}
            for _, key in ipairs(e.cards or {}) do new[#new + 1] = D.Name(key) end
            if #new > 0 then got = got .. "  " .. GOLD .. L["New card: %s"]:format(table.concat(new, ", ")) .. "|r" end
        end
        if won then return Lines(won, got) end
    end
    return ""
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local t, v = D.Table(), D.view
    local names = t and t.seats or {}
    if v and t and v.host ~= t.host then v = nil end
    local f = v and v.f
    local me = D.MySeat()
    local mine, theirs = me or 2, me and (3 - me) or 1
    local kind, row = D.Row()

    frame.status:SetText(Status(t, v, f, names))
    local sub = ""
    if D.practice then sub = L["Practice"]
    elseif t then sub = L["%s's table"]:format(t.host) end
    if t and v and v.match > 0 and f and v.phase ~= "draft" then sub = sub .. ", " .. L["match %d, turn %d"]:format(v.match, f.turn) end
    frame.sub:SetText(sub)

    -- the line over the row
    if kind == "deck" then
        local _, _, core = D.Row()
        local n = D.Shape(core)
        frame.label:SetText(L["Deck: %d attack, %d block, %d ability."]:format(n.attack, n.block, n.ability))
    elseif kind == "cards" then
        local owned = 0
        for _, item in ipairs(row) do if item.owned then owned = owned + 1 end end
        local label = L["%d of %d cards in collection. Drafting %d of %d:"]:format(owned, #row, #D.Bringing(), D.BRING)
        if ns.db and ns.db.fieldGuide == false then label = label .. "  " .. L["Switch on the Field Guide to earn cards."] end
        frame.label:SetText(label)
    elseif kind == "draft" then
        frame.label:SetText(L["Draft pool:"])
    else
        frame.label:SetText(me and L["Your hand:"] or "")
    end

    -- the two sides (a spectator sees the host's side as its own)
    local playing = f and (v.phase == "play" or v.phase == "over")
    ShowSide(W.them, playing and f.sides[theirs] or nil, names[theirs], v and v.classes[theirs], false,
        playing and f.sides[mine] or nil, v and v.match)
    ShowSide(W.mine, playing and f.sides[mine] or nil, names[mine], v and v.classes[mine], me ~= nil,
        playing and f.sides[theirs] or nil, v and v.match)

    -- the lobby's tabs
    local lobby = kind == "cards" or kind == "deck"
    if lobby then
        local function Tab(on, text) return on and (GOLD .. text .. "|r") or ("|cff8c8c8c" .. text .. "|r") end
        local tabs = Tab(kind == "cards", L["Draft cards"]) .. "    " .. Tab(kind == "deck", L["Your deck"])
        if ns.IsGamepadUI() then tabs = ns.KeyText("PADLSHOULDER") .. "  " .. tabs .. "  " .. ns.KeyText("PADRSHOULDER") end
        frame.tabs:SetText(tabs)
    else
        frame.tabs:SetText("")
    end

    -- the cards played last turn and this one, and what just happened
    ShowLog(playing and f or nil, v, names, mine, theirs, me)
    if playing and v.phase == "play" then self:Happened(v, f, mine) else W.seenTurn, W.seenN = nil, nil end
    local fair = D.fair
    frame.fair:SetText(fair and v and fair.match == v.match and (fair.ok
        and L["Match %d: every play matched the sealed decks"]:format(fair.match)
        or ("|cffff5555" .. L["Match %d: the plays did not match the sealed decks"]:format(fair.match) .. "|r")) or "")

    -- the row of cards: from where the pick is
    D.Picked()                                            -- (the pick kept inside the row)
    local from = math.max(0, math.min((D.pick or 1) - math.ceil(W.SHOWN / 2), #row - W.SHOWN))
    W.from = from
    local why = ""
    for i, c in ipairs(W.row) do
        local item = i <= W.SHOWN and row[from + i]
        c.tag:SetText("")
        c.up = false
        if item then
            local up = from + i == D.pick
            local dim = false
            if (kind == "cards" or kind == "deck") and not item.owned then
                U.PaintPlay(frame, c, W.Mystery(item.key, D.MyClass()), false, (i - 1) * U.DEAL_STEP)
            elseif kind == "deck" then
                U.PaintPlay(frame, c, W.Info(item.key, D.MyClass()), false, (i - 1) * U.DEAL_STEP)
            else
                U.PaintPlay(frame, c, W.Info(item.key, v and v.classes[mine]), false, (i - 1) * U.DEAL_STEP)
            end
            if kind == "hand" then
                local ok, reason = D.CanPlay(f, me, item.place)
                dim = D.MyTurn() and not ok
                if up and not ok and D.MyTurn() then why = WHY[reason] or "" end
            elseif kind == "draft" then
                dim = item.taken ~= nil
                if item.taken then c.tag:SetText(L["Taken by %s"]:format(names[item.taken] or "?"))
                else c.tag:SetText(L["Brought by %s"]:format(names[item.from] or "?")) end
            elseif kind == "deck" then
                if (item.inDeck or 0) > 1 then c.tag:SetText(GOLD .. L["In deck x%d"]:format(item.inDeck) .. "|r")
                elseif (item.inDeck or 0) == 1 then c.tag:SetText(GOLD .. L["In deck"] .. "|r") end
                if up and item.owned then
                    local ok, reason = D.CanAdd(item.key)
                    if not ok and (item.inDeck or 0) == 0 then why = WHY[reason] or "" end
                end
            elseif D.IsBrought(item.key) then
                c.tag:SetText(GOLD .. L["In draft"] .. "|r")
            end
            U.Dim(c, dim and 0.45 or 1)
            c.up = up
            if up then c.lit:Show() else c.lit:Hide() end
        else
            U.PaintPlay(frame, c, nil)
            c.lit:Hide()
        end
    end
    frame.why:SetText(why)
    local more = (why == "" and #row > W.SHOWN) and ("%d / %d"):format(D.pick or 1, #row) or ""
    if kind == "deck" and why == "" then
        local left, key = D.NextCard(D.MyClass())
        local embers = L["Embers %d"]:format(D.Embers())
        if left and key then embers = embers .. ", " .. L["next card in %d"]:format(left) end
        more = embers .. (more ~= "" and ("    " .. more) or "")
    end
    frame.more:SetText(more)
    frame.turn:SetText("")
    W:Clock()

    -- your turn or your pick (at a party's table); the end of the match across the felt
    if U.Changed(W, "turn", not D.practice and ((D.MyTurn() and f and ("t" .. v.match .. ":" .. f.turn))
        or (D.MyPick() and f and f.draft and ("d" .. v.match .. ":" .. (#f.draft.cards[1] + #f.draft.cards[2]))))) then
        U.Sound("turn")
    end
    if U.Changed(W, "over", v and v.phase == "over" and v.ended and (v.match .. ":" .. v.ended)) then
        local who = tonumber(v.ended:match("(%d)$") or "")
        local how = v.ended:sub(1, 1)
        U.Banner(frame, Status(t, v, f, names), how ~= "t" and me and who and (who == me) or nil)
    end

    -- what the buttons do
    local choices = D.Choices()
    local hints = {}
    if #row > 1 then hints[#hints + 1] = { "PADDLEFT", L["Pick a card"], mouse = false } end
    if lobby then hints[#hints + 1] = { "PADRSHOULDER", kind == "deck" and L["Draft cards"] or L["Your deck"] } end
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then hints[#hints + 1] = { "PAD3", choices.x[1] } end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    U.Hints(W, hints, choices)                            -- (B: close, last; the footer grows with the line)
    W:Layout()
end

---------------------------------------------------------------------------
-- The buttons
---------------------------------------------------------------------------
function W:Pad(key)
    if not (frame and frame:IsShown()) then return false end
    local choices = D.Choices()
    local pick = (key == "PAD1" and choices.a) or (key == "PAD3" and choices.x) or (key == "PAD4" and choices.y)
    if pick then
        pick[2]()
    elseif key == "PADLSHOULDER" or key == "PADRSHOULDER" then
        if not D.Tab() then return false end
    elseif key == "PADDLEFT" then D.Move(-1)
    elseif key == "PADDRIGHT" then D.Move(1)
    elseif key == "PAD2" or key == "ESCAPE" then
        self:Close()
        return true
    else
        return false
    end
    self:Refresh()
    return true
end

-- A card clicked: picked, or played (taken) if it was picked already
function W:Click(slot)
    local i = (W.from or 0) + slot
    local _, row = D.Row()
    if not row[i] then return end
    if D.pick == i then
        local choices = D.Choices()
        if (D.MyTurn() or D.MyPick()) and choices.a then choices.a[2]() end
    else
        D.pick = i
    end
    self:Refresh()
end

function W:Close() U.Close(self) end

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    U.Open(self)
    self:Fit()                                            -- (the screen may have changed since: its share)
    D.Collect()                                           -- (cards earned since the last look)
    T.Ask()                                               -- (a table opened before you came)
    self:Refresh()
    return true
end

D.Refresh = function() W:Refresh() end
D.Shown = function() return frame ~= nil and frame:IsShown() end
local before = T.onChange                                 -- (the poker window listens too)
T.onChange = function()
    if before then before() end
    W:Refresh()
end

function ControllerCamHUD_Duel() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_DUEL = L["Tinderbox"]
ns.RegisterCommand("tinderbox", function() W:Toggle() end, "/cchud tinderbox",
    "open or close Tinderbox, the card game: two players, each with a deck of ten cards and the cards they took in a draft, take turns to bring down the other's Stronghold. Play the Target Dummy, or open a table for your party. You earn creature cards by defeating creatures, as your Field Guide counts them")
ns.RegisterCommand("duel", function() W:Toggle() end)    -- (its first name, still understood; not in the help)

-- ControllerCam HUD: Tinderbox, the card game (the window). /cchud tinderbox (or /cchud duel), or its key binding.
-- It opens in the table window of TableUI.lua (U.Window: the look every table game shares), over the whole screen
-- as every table is, on a leather table (U.Leather). The game's name is
-- across the top, what the buttons do along the bottom, and the game in the body between, laid out each time it
-- changes (W:Layout) so nothing runs into anything else, at any size of text:
--   * the left column is yours and the right one theirs: a frame drawn as the HUD draws a unit (the Stronghold as
--     the HUD's own bar, block as a shield's band on it, energy as stones: "2/4 (+1)"), and by it the player
--     themselves, as the game's 3D model (DuelFighters.lua), who acts the match out: swings, spells, guards,
--     blows landing, a fall at the end. A creature card brings its creature onto the table for its attack;
--   * between the columns, top to bottom: their hand face down, held as a fan; the cards each side played on its
--     latest turn in one row (yours from the left, theirs from the right), each with what it did under it; your hand, held as a fan: the
--     card you are on stands whole and the others are smaller, and the whole hand is small while it is not your
--     turn, so the field has the eye. A card they play is shown large over the field for a moment;
--   * in the header, at the right, whose turn it is with an hourglass and its seconds.
-- Between matches the row is your collection or your deck. A card you have not earned is a mystery: its face shows
-- the goal that earns it, never the card. A match that ends stays on the table for a moment, then the lobby is back.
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
local F = ns.DuelFighters

W.KEYS = { "PADDLEFT", "PADDRIGHT", "PADDUP", "PADDDOWN", "PADLSHOULDER", "PADRSHOULDER", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
W.MAX_SHOWN = 10        -- cards in the row at most (a hand is squeezed to fit; the lobby shows W.LOBBY_SHOWN)
W.SHOWN = 6
W.LOG = 6               -- cards played, shown in a lane of the field at most
W.LANE_GAP = 8          -- between two cards played
W.LANE = { most = 0.92, least = 56, mid = 26 }   -- a card played: against your picked card at most; the gap between the sides
-- a card played is never drawn smaller than this tall (`read`) for the totals' sake; the total at the inner end of each
-- lane: its width a share of the field, between least and most (and as wide as its figure), none under `drop`
W.LANE.read = 96
W.LANE.steady = 3       -- a played card's size within this of the last one drawn stays as it was (no flicker)
W.TOTAL = { share = 0.13, least = 84, most = 150, drop = 60 }
W.BACKS = 10            -- their hand's cards shown face down at most
-- a side's column (its frame and its fighter), yours at the left and theirs at the right: a share of the body's width
W.COL = { min = 220, max = 340, share = 0.24 }
-- the picked card of your hand: a share of the body's height (the others are drawn smaller: W.HAND)
W.CARD = { min = 120, max = 300, share = 0.36, wide = 0.72 }
-- your hand, held as a fan. rest: the cards you are not on, while it is your turn, against the one you are (as
-- large as this where the hand fits so, down to `least`); away: the whole hand against that, while it is not your
-- turn (the field has the eye then); lobby: between matches. lapse: how far along a card the next one starts
-- (apart: between matches, where every card is there to be read: side by side).
-- lift: the picked card stands this much higher. dim: the hand's strength while away
W.HAND = { rest = 0.8, least = 0.5, away = 0.78, lobby = 0.8, lapse = 0.8, apart = 1.04, lift = 8, dim = 0.82 }
-- their hand, face down across the top: as tall as this share of your picked card; smaller while it is your turn;
-- the middle cards hang a little lower (arc), as a hand held up to you does
W.BACK = { share = 0.34, away = 0.84, lapse = 0.5, arc = 5 }
W.FIGHTER = { tall = 0.42, wide = 1.15, least = 90 }   -- a fighter: a share of the body's height, of its column's width
W.WORDS = { U.TEXT.label, U.TEXT.line, U.TEXT.body, U.TEXT.detail }   -- the lobby's words: as large as fits
W.BROWSE = 3            -- seconds the picked card stays large after you move along your hand on their turn
W.OVER = 5              -- seconds a finished match stays on the table before the lobby is back
-- a card they play, shown large over the field for a moment (seconds in, held, out; its size against your picked card)
W.SPOT = { fadeIn = 0.12, hold = 1.3, out = 0.35, size = 1.15 }
W.PIPS, W.PIP = 10, 14  -- energy: stones at most, and their size
W.AURAS, W.AURA = 12, 22 -- a side's cards in play, as icons on its frame: at most, and their size
W.TAG = 70              -- a card's tag under it is shown where the card has this much of the row to itself (or is picked)
W.FROM_THEM, W.FROM_YOU = { 0, 90 }, { 0, -110 }   -- where a card played flies in from: its player's hand
-- the turn's hourglass: its size, and where the two bulbs' sand is in the picture (top to bottom, of its height)
W.GLASS = { size = 30, top = { 0.181, 0.484 }, bottom = { 0.516, 0.819 } }
W.HURRY = 10            -- seconds left at which your turn's time turns red (and sounds, once)
W.HARD = 8              -- a hit for this much is a heavy one (the fighter staggers)
W.HIT_GAP = 0.6                          -- (seconds between one card's swing landing and the next)
local GOLD = "|cffffd24d"
W.BLUE, W.RED, W.GREEN = { 0.55, 0.8, 1 }, { 1, 0.4, 0.35 }, { 0.45, 0.9, 0.45 }
W.STEEL, W.SPELL, W.SAND = { 1, 0.62, 0.38 }, { 0.62, 0.72, 1 }, { 0.96, 0.8, 0.42 }
W.BONUS = { 1, 0.82, 0.3 }  -- an energy stone that is this turn's only
W.FLASH = 2.5           -- seconds a callout stays before it fades (over one more)
local BAR_H = 14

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
    murloc = { 0.15, 0.6, 0.5 }, goblin = { 0.85, 0.25, 0.15 }, trade = { 0.8, 0.62, 0.15 },
    goods = { 0.52, 0.47, 0.38 },
}
local BAND_COLOURS = { kobold = { 0.62, 0.52, 0.32 }, gnoll = { 0.55, 0.42, 0.3 }, trogg = { 0.5, 0.5, 0.48 },
                       goods = { 0.52, 0.47, 0.38 } }

-- A card, as the face draws it (now: what it would do if played this moment, D.Preview: a number that is not the
-- printed one is written as it stands, green for more and red for less)
function W.Info(key, class, now)
    local c = D.CARDS[key]
    if not c then return nil end
    local set, band = D.SET_OF[key], D.BAND_OF[key]
    local colour = set and SET_COLOURS[set.key] or (band and BAND_COLOURS[band.goods and "goods" or band.key])
        or ((key ~= "strike" and key ~= "guard") and ClassColour(class) or nil)
    return { name = D.Name(key), cost = c.cost, text = D.Text(key, now), icon = D.Icon(key), colour = colour,
             now = now and ((now.attack or 0) .. "/" .. (now.block or 0)) or nil }
end

-- A card not earned yet: the goal, never the card (a creature card's defeats; a class card's Embers)
function W.Mystery(key, class)
    local goal, progress
    if D.SET_OF[key] or D.BAND_OF[key] then goal, progress = D.Goal(key) else goal, progress = D.RoadGoal(class, key) end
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
-- A player's side, drawn as the HUD draws a unit: their name, their Stronghold as the HUD's own slanted bar (it
-- trails where it was hit, flashes, and wears its block as the silver band a shield is), the number beside it, the
-- energy as stones under it, their cards in play as a row of icons (each with the turns it has left), and a line
-- or two of what stands. Their fighter (DuelFighters.lua) stands by it, and what just happened to them is written
-- over the fighter's head.
-- W.mine is the left column, W.them the right one.
local function Side(body, flip)
    local s = { flip = flip, pips = {} }
    local f = CreateFrame("Frame", nil, body)
    f:SetSize(220, 80)
    s.frame = f
    s.name = U.Text(f, "name", "LEFT")
    s.name:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    s.bar = ns.CreateBar(f, 150, BAR_H, { segments = 4 })
    s.bar:SetColor(unpack(C.friendly))
    s.glow = f:CreateTexture(nil, "BACKGROUND")           -- (swings on their way to it: a red edge that beats)
    s.glow:SetTexture(ns.media.soft)
    s.glow:SetVertexColor(C.angry[1], C.angry[2], C.angry[3], 1)
    s.glow:SetPoint("TOPLEFT", s.bar, "TOPLEFT", -16, 14)
    s.glow:SetPoint("BOTTOMRIGHT", s.bar, "BOTTOMRIGHT", 16, -14)
    s.glow:SetAlpha(0)
    s.turn = f:CreateTexture(nil, "ARTWORK")              -- (a gold line under the bar: this side's turn)
    s.turn:SetColorTexture(U.COLOURS.gold[1], U.COLOURS.gold[2], U.COLOURS.gold[3], 0.9)
    s.turn:SetPoint("TOPLEFT", s.bar, "BOTTOMLEFT", 2, -3)
    s.turn:SetPoint("TOPRIGHT", s.bar, "BOTTOMRIGHT", -6, -3)
    s.turn:SetHeight(2)
    s.turn:Hide()
    s.value = U.Text(f, "call", "LEFT")                   -- (the Stronghold, as a number)
    s.value:SetPoint("LEFT", s.bar, "RIGHT", 8, 0)
    s.shield = f:CreateTexture(nil, "ARTWORK")            -- (block: a shield and its number)
    s.shield:SetSize(17, 17)
    s.shield:SetTexture("Interface\\Icons\\INV_Shield_06")
    s.shield:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    s.shield:SetPoint("LEFT", s.value, "RIGHT", 8, 0)
    s.shieldText = U.Text(f, "label", "LEFT")
    s.shieldText:SetPoint("LEFT", s.shield, "RIGHT", 3, 0)
    s.shieldText:SetTextColor(unpack(W.BLUE))
    for i = 1, W.PIPS do
        local pip = f:CreateTexture(nil, "ARTWORK")
        pip:SetTexture(K.ART.gem)
        pip:SetSize(W.PIP, W.PIP)
        pip:Hide()
        s.pips[i] = pip
    end
    s.energy = U.Text(f, "label", "LEFT")                 -- ("2/4 (+1)": left, of all this turn's, and what of it is extra)
    s.line = U.Text(f, "line", "LEFT")
    if s.line.SetWordWrap then s.line:SetWordWrap(true) end
    s.guard = U.Text(f, "line", "LEFT")                   -- (what meets the swings: dodge, counter, Divine Shield)
    s.guard:SetTextColor(unpack(W.BLUE))
    if s.guard.SetWordWrap then s.guard:SetWordWrap(true) end
    s.piles = U.Text(f, "detail", "LEFT")
    s.piles:SetTextColor(unpack(C.muted))
    s.auras = {}                                          -- (their cards in play: icons, as a unit's buffs are)
    for i = 1, W.AURAS do
        local a = CreateFrame("Frame", nil, f)
        a:SetSize(W.AURA, W.AURA)
        a.edge = a:CreateTexture(nil, "BACKGROUND")
        a.edge:SetAllPoints(a)
        a.edge:SetColorTexture(U.COLOURS.gold[1], U.COLOURS.gold[2], U.COLOURS.gold[3], 0.85)
        a.icon = a:CreateTexture(nil, "ARTWORK")
        a.icon:SetPoint("TOPLEFT", a, "TOPLEFT", 1, -1)
        a.icon:SetPoint("BOTTOMRIGHT", a, "BOTTOMRIGHT", -1, 1)
        a.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        a.left = U.Text(a, "note", "RIGHT")               -- (turns it has left)
        a.left:SetPoint("BOTTOMRIGHT", a, "BOTTOMRIGHT", 1, -1)
        a.left:SetTextColor(1, 1, 1)
        a:Hide()
        s.auras[i] = a
    end
    s.fighter = F.New(body, flip)
    s.callout = U.Text(s.fighter.over, "call", "CENTER")  -- (what just happened to this side: "-5", "4 blocked")
    s.callout:SetPoint("TOP", s.fighter.frame, "TOP", 0, -2)
    if s.callout.SetWordWrap then s.callout:SetWordWrap(true) end
    s.callout:SetAlpha(0)
    return s
end

-- A card played, in the field: a card, and under it what it did
local function LogCard(body)
    local c = U.PlayCard(body, "large")
    c.did = U.Text(body, "body", "CENTER")
    c.did:SetPoint("TOP", c, "BOTTOM", 0, -4)
    if c.did.SetWordWrap then c.did:SetWordWrap(true) end
    return c
end

-- The running total at the end of a lane, where the eye is on the field: a heading (the figure that matters) and a few
-- lines under it, with a thin rule down the side that faces the cards
local function Total(body, flip)
    local t = { flip = flip }
    local justify = flip and "RIGHT" or "LEFT"
    t.head = U.Text(body, "name", justify)
    t.lines = U.Text(body, "body", justify)
    if t.head.SetWordWrap then t.head:SetWordWrap(true) end
    if t.lines.SetWordWrap then t.lines:SetWordWrap(true) end
    t.head:SetText(""); t.lines:SetText("")
    t.rule = body:CreateTexture(nil, "BORDER")
    t.rule:Hide()
    return t
end

-- A lane of the field: the cards one side played on its latest turn (yours from the left, theirs from the right)
local function Lane(body, flip)
    local lane = { flip = flip, cards = {}, shown = 0 }
    for i = 1, W.LOG do lane.cards[i] = LogCard(body) end
    lane.total = Total(body, flip)
    return lane
end

-- The turn's hourglass: the sand of the top bulb sinks as the seconds go, and gathers in the bottom one
local function Glass(body)
    local G = W.GLASS.size
    local g = CreateFrame("Frame", nil, body)
    g:SetSize(G, G)
    for _, key in ipairs({ "top", "bottom" }) do
        local t = g:CreateTexture(nil, "ARTWORK")
        t:SetTexture(K.ART.hourglass)
        g[key] = t
    end
    g.glass = g:CreateTexture(nil, "OVERLAY")
    g.glass:SetAllPoints(g)
    g.glass:SetTexture(K.ART.hourglass)
    g.glass:SetTexCoord(0, 0.5, 0, 1)
    g.glass:SetVertexColor(0.93, 0.86, 0.72)
    g:Hide()
    return g
end

-- share: of the turn's time, what is left (0-1); low: the last seconds (the sand turns red)
local function Sand(g, share, low)
    local G = W.GLASS.size
    share = math.max(0, math.min(1, share))
    local col = low and W.RED or W.SAND
    for _, part in ipairs({ { g.top, W.GLASS.top, share }, { g.bottom, W.GLASS.bottom, 1 - share } }) do
        local tex, v = part[1], part[2]
        local span = (v[2] - v[1]) * part[3]
        if span * G < 0.5 then
            tex:Hide()
        else
            tex:ClearAllPoints()
            tex:SetPoint("TOPLEFT", g, "TOPLEFT", 0, -(v[2] - span) * G)
            tex:SetSize(G, span * G)
            tex:SetTexCoord(0.5, 1, v[2] - span, v[2])
            tex:SetVertexColor(col[1], col[2], col[3])
            tex:Show()
        end
    end
end

local function Build()
    frame = U.Window("ControllerCamHUD_DuelWindow", L["Tinderbox"], W, function() W:Clock() end)
    local body = frame.body
    frame.field = U.Leather(frame)                          -- (a leather table on a wooden window)

    W.them = Side(body, true)
    W.mine = Side(body, false)
    F.Pair(W.mine.fighter, W.them.fighter)
    frame.tabs = U.Text(frame, "label", "RIGHT")            -- (the lobby's tabs, across the top: LB / RB)
    frame.tabs:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -U.PAD, -U.PAD - 4)
    frame.tabMeasure = U.Text(frame, "label", "LEFT")        -- never seen: measures a tab's name
    frame.tabMeasure:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    frame.tabMeasure:SetAlpha(0)
    if frame.EnableMouseWheel then frame:EnableMouseWheel(true) end
    frame:SetScript("OnMouseWheel", ns.Protect(function(_, delta) W:Scroll(-delta) end))
    for i = 1, W.BACKS do                                  -- (their hand, face down, held up across the top)
        local c = U.PlayCard(body, "large")
        U.Glide(c, true)
        W.backs[i] = c
    end
    frame.held = U.Text(body, "label", "LEFT")              -- (how many they hold)
    frame.held:SetTextColor(unpack(K.PALE))

    -- the field: their lane over yours, a seam between
    frame.split = body:CreateTexture(nil, "BORDER")
    frame.split:SetColorTexture(U.COLOURS.edge[1], U.COLOURS.edge[2], U.COLOURS.edge[3], 0.35)
    W.lanes = { them = Lane(body, true), mine = Lane(body, false) }
    W.market = U.Text(body, "name", "CENTER")                -- (the Market, when out: over the seam, for both)
    W.market:SetText("")
    W.meas = U.Text(body, "name", "LEFT")                   -- (measures a total's figure: never shown)
    W.meas:Hide()

    -- whose turn and its hourglass (in the header), a line or two about the table, why a card cannot be played
    frame.glass = Glass(frame)                              -- (in the header, at the right: where the tabs are between matches)
    frame.glass:SetPoint("RIGHT", frame, "TOPRIGHT", -U.PAD, -U.PAD - 12)
    frame.turn = U.Text(frame, "name", "RIGHT")
    frame.turn:SetPoint("RIGHT", frame.glass, "LEFT", -8, 0)
    frame.status = U.Text(body, "label", "LEFT")
    if frame.status.SetWordWrap then frame.status:SetWordWrap(true) end
    frame.why = U.Text(body, "line", "LEFT")
    frame.why:SetTextColor(1, 0.55, 0.4)
    if frame.why.SetWordWrap then frame.why:SetWordWrap(true) end
    frame.fair = U.Text(body, "note", "RIGHT")
    frame.fair:SetTextColor(unpack(C.muted))

    -- your hand (the pool, your collection), held as a fan; a line over it
    frame.label = U.Text(body, "label", "LEFT")
    frame.more = U.Text(body, "body", "RIGHT")
    frame.more:SetTextColor(unpack(C.muted))
    for i = 1, W.MAX_SHOWN do
        local c = U.PlayCard(body, "large")
        U.Glide(c, true)
        c:EnableMouse(true)
        c:SetScript("OnMouseUp", ns.Protect(function(_, button) W:Click(i, button) end))
        c:SetScript("OnEnter", ns.Protect(function() c.hover = true; W.Light(c) end))   -- (lit under the cursor)
        c:SetScript("OnLeave", ns.Protect(function() c.hover = nil; W.Light(c) end))
        c.lit = c:CreateTexture(nil, "BACKGROUND", nil, -2)   -- (the picked card: a gold light round it)
        c.lit:SetTexture(ns.media.soft)
        c.lit:SetVertexColor(U.COLOURS.gold[1], U.COLOURS.gold[2], U.COLOURS.gold[3], 0.9)
        c.lit:SetPoint("TOPLEFT", c, "TOPLEFT", -14, 14)
        c.lit:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", 14, -14)
        c.lit:Hide()
        c.tag = U.Text(body, "detail", "CENTER")          -- (under the card: whose it is in the draft; in draft)
        c.tag:SetPoint("TOP", c, "BOTTOM", 0, -5)
        W.row[i] = c
    end

    -- over the field: a card they play, large for a moment; a creature card's creature; the streak of a swing
    local over = CreateFrame("Frame", nil, body)
    over:SetAllPoints(body)
    over:SetFrameLevel((tonumber(body:GetFrameLevel()) or 1) + 30)
    W.spot = { frame = over, card = U.PlayCard(over, "large"), did = U.Text(over, "label", "CENTER") }
    W.spot.shade = over:CreateTexture(nil, "BACKGROUND")
    W.spot.shade:SetTexture(ns.media.soft)
    W.spot.shade:SetVertexColor(0, 0, 0, 0.75)
    W.spot.shade:SetPoint("TOPLEFT", W.spot.card, "TOPLEFT", -40, 36)
    W.spot.shade:SetPoint("BOTTOMRIGHT", W.spot.card, "BOTTOMRIGHT", 40, -56)
    W.spot.did:SetPoint("TOP", W.spot.card, "BOTTOM", 0, -6)
    over:Hide()
    W.summon = F.NewSummon(body)
    W.fx = ns.DuelEffects.New(body)                       -- (each card's own effect, over all of it)

    U.Keys(W, "Duel", W.KEYS, frame)                      -- (A, X and Y bound only while they have a use)
    frame:Hide()
end

-- Every frame: the callouts fade, the fighters and a creature act, the sand runs, a card shown large goes
function W:Step(dt)
    dt = dt or 0
    self:Fade()
    for _, s in ipairs({ W.them, W.mine }) do
        if s then F.Step(s.fighter, dt) end
    end
    F.SummonStep(W.summon, dt)
    ns.DuelEffects.Step(W.fx, dt)
    local spot = W.spot
    if spot and spot.at then
        local a = ns.Envelope(Now() - spot.at, W.SPOT.fadeIn, W.SPOT.hold, W.SPOT.out)
        if a then
            spot.frame:SetAlpha(a)
        else
            spot.at = nil
            U.PaintPlay(frame, spot.card, nil)
            spot.frame:Hide()
        end
    end
    local g = frame and frame.glass
    if g and g:IsShown() and W.clock then
        local left = W.clock.left - (Now() - W.clock.at)
        Sand(g, left / W.clock.all, W.clock.mine and left <= W.HURRY)
    end
end

-- The window sized to the screen; the columns, the middle between them, and the cards to the window
function W:Fit()
    U.Fit(frame)
    local bw, bh = frame.bodyW, frame.bodyH
    local h = math.floor(math.max(W.CARD.min, math.min(W.CARD.max, bh * W.CARD.share)))
    local w = math.floor(h * W.CARD.wide)
    W.cardW, W.cardH = w, h
    W.col = math.floor(math.max(W.COL.min, math.min(W.COL.max, bw * W.COL.share)))
    W.x0, W.x1 = W.col + U.SEAM, bw - W.col - U.SEAM        -- (the middle: the hands and the lanes)
    W.rowX1 = W.x1
    for _, c in ipairs(W.row) do K.SizePlayCard(c, w, h) end
    W.backH = math.floor(h * W.BACK.share)
    W.backW = math.floor(W.backH * W.CARD.wide)
    for _, c in ipairs(W.backs) do K.SizePlayCard(c, W.backW, W.backH) end
end

---------------------------------------------------------------------------
-- Laying out. The leather is the whole body. Your column is at the left (a line on the table at its top, your
-- fighter, your frame at the bottom); theirs at the right (their frame at the top, their fighter under it). Between the columns: their hand across the top, the row of cards played (yours
-- from the left, theirs from the right), your hand across the bottom.
---------------------------------------------------------------------------
local function Text(fs, size) return (fs:GetText() or "") ~= "" and K.Height(fs, size * 1.25) or 0 end

-- Words in a box `width` wide, each of their lines whole ("+5 block" is never "+5" over "block"): made smaller, to
-- W.FIT_LEAST (lower where the text size is large), where that is what it takes, and only a line still too wide for that
-- wraps
W.FIT_LEAST = 0.75
local function FitLines(fs, width)
    local k, least = K.WholeLines(frame, fs:GetText() or "", fs.baseSize, width, W.FIT_LEAST)
    ns.SetFontScale(fs, k or least, fs.fontFlags)
    fs:SetWidth(width)
end

-- A side's frame, its top left at x, y, w wide. Its height (0 when no one is there)
local function PlaceSide(s, body, x, y, w)
    local f = s.frame
    if (s.name:GetText() or "") == "" then f:Hide(); return 0 end
    f:Show()
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", body, "TOPLEFT", x, -y)
    s.name:SetWidth(w)
    local top = Text(s.name, 14) + 5
    local function At(fs, gap)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -top)
        fs:SetWidth(w)
        local h = Text(fs, fs.baseSize or 12)
        if h > 0 then top = top + h + (gap or 3) end
    end
    if s.bar:IsShown() then
        s.bar:SetBarWidth(math.max(70, w - 92))               -- (room beside it for the number and the block)
        s.bar:ClearAllPoints()
        s.bar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -top)
        top = top + BAR_H + 9
    end
    if (s.pipsShown or 0) > 0 then
        for i = 1, s.pipsShown do
            s.pips[i]:ClearAllPoints()
            s.pips[i]:SetPoint("TOPLEFT", f, "TOPLEFT", (i - 1) * (W.PIP + 2), -top)
        end
        s.energy:ClearAllPoints()
        s.energy:SetPoint("LEFT", s.pips[s.pipsShown], "RIGHT", 7, 0)
        top = top + W.PIP + 6
    end
    if (s.aurasShown or 0) > 0 then
        local per = math.max(1, math.floor((w + 2) / (W.AURA + 2)))
        for i = 1, s.aurasShown do
            s.auras[i]:ClearAllPoints()
            s.auras[i]:SetPoint("TOPLEFT", f, "TOPLEFT", ((i - 1) % per) * (W.AURA + 2),
                -(top + math.floor((i - 1) / per) * (W.AURA + 2)))
        end
        top = top + math.ceil(s.aurasShown / per) * (W.AURA + 2) + 3
    end
    At(s.line)
    At(s.guard)
    At(s.piles, 0)
    f:SetSize(w, top)
    return top
end

-- A lane's cards, at a size, from x across, their tops at `top`
local function PlaceLane(lane, body, top, x, cw, ch)
    for i = 1, lane.shown do
        local c = lane.cards[i]
        if c.w ~= cw or c.h ~= ch then K.SizePlayCard(c, cw, ch) end
        U.Place(c, "TOPLEFT", body, "TOPLEFT", x + (i - 1) * (cw + W.LANE_GAP), -top)
    end
end

-- A lane's running total, from the edge nearest the middle of the field (`edge`) outward over `tw`: its rule down the
-- side the cards are on, the words beside it. None while it has none
local function PlaceTotal(lane, body, top, ch, edge, tw, rgb)
    local t = lane.total
    local has = (t.head:GetText() or "") ~= "" or (t.lines:GetText() or "") ~= ""
    if not has or tw <= 0 then
        t.rule:Hide(); t.head:Hide(); t.lines:Hide()
        return
    end
    local flip = lane.flip
    local inner = tw - 10
    t.rule:ClearAllPoints()
    t.rule:SetColorTexture(rgb[1], rgb[2], rgb[3], 0.7)
    t.rule:SetSize(2, ch)
    t.rule:SetPoint(flip and "TOPRIGHT" or "TOPLEFT", body, "TOPLEFT", edge, -top)
    t.rule:Show()
    local side, from = flip and "TOPRIGHT" or "TOPLEFT", flip and edge - 8 or edge + 8
    FitLines(t.head, inner); FitLines(t.lines, inner)
    t.head:ClearAllPoints(); t.lines:ClearAllPoints()
    t.head:SetPoint(side, body, "TOPLEFT", from, -top)
    t.head:Show(); t.lines:Show()
    t.lines:SetPoint(side, t.head, flip and "BOTTOMRIGHT" or "BOTTOMLEFT", 0, (t.head:GetText() or "") ~= "" and -3 or 0)
    if (t.head:GetText() or "") == "" then
        t.lines:ClearAllPoints()
        t.lines:SetPoint(side, body, "TOPLEFT", from, -top)
    end
end

-- Your hand (the pool, your collection) as a fan along the bottom of the middle: the picked card whole and
-- standing (while big), the others smaller and each a little under the next toward it. The height it takes at
-- rest, and with a card standing
local function PlaceHand(body, kind, big)
    local H = W.HAND
    local n, pick = 0, nil
    for i = 1, W.MAX_SHOWN do
        if W.row[i]:IsShown() then n = i end
        if W.row[i].up then pick = i end
    end
    local lobby = kind ~= "hand"
    local paged = kind == "cards" or kind == "deck"          -- (your collection: a few at a time, side by side)
    local bottom = U.SEAM - 8 + (lobby and (K.Height(W.row[1].tag, 12) + 8) or 0)
    local room = (W.rowX1 or W.x1) - W.x0
    -- the cards you are not on: as large as the room lets them be (a full hand of ten is smaller than one of four)
    local rest = lobby and H.lobby or H.rest
    local lapse = paged and H.apart or H.lapse
    if n > 1 then
        local fit = (room - W.cardW - 3) / ((n - 1) * W.cardW * lapse)
        rest = math.max(H.least, math.min(rest, fit))
    end
    if not lobby and not big then rest = rest * H.away end
    local scale, at, x = {}, {}, 0
    for i = 1, n do
        scale[i] = (i == pick and big) and 1 or rest
        at[i] = x
        local w = W.cardW * scale[i]
        x = x + ((i == n) and w or ((i == pick and big) and (w + 3) or w * lapse))   -- (the picked card: never covered)
    end
    local total = x
    if total > room and n > 1 then                           -- (still too wide: closer together)
        local k = (room - W.cardW * scale[n]) / math.max(1, at[n])
        for i = 1, n do at[i] = at[i] * k end
        total = room
    end
    local x0 = W.x0 + math.floor(math.max(0, room - total) / 2)
    for i = 1, W.MAX_SHOWN do
        local c = W.row[i]
        if i <= n then
            U.Scale(c, scale[i])
            U.Place(c, "BOTTOMLEFT", body, "BOTTOMLEFT", x0 + at[i], bottom + ((i == pick and big) and H.lift or 0))
            U.Raise(c, 2 + i + ((i == pick and big) and 12 or 0))   -- (each over the one at its left: every cost shows)
            local slot = ((i < n) and (at[i + 1] - at[i]) or W.cardW * scale[i]) - 2
            c.tag:SetWidth(math.max(40, slot))
            c.tag:SetAlpha((slot >= W.TAG or i == pick) and 1 or 0)   -- (a squeezed row: the picked card's tag only)
        else
            U.Scale(c, 1)
        end
    end
    return bottom + W.cardH * rest + 6, bottom + W.cardH + H.lift + 6
end

-- Their hand, face down, as a fan across the top of the middle (larger while it is their turn). The height it takes
local function PlaceBacks(body, theirs)
    local B = W.BACK
    local n = W.backsShown or 0
    if n == 0 then frame.held:SetText(""); return U.SEAM - 6 end
    local k = theirs and 1 or B.away
    local w = W.backW * k
    local step = w * B.lapse
    local total = (n - 1) * step + w
    local x0 = W.x0 + math.floor((W.x1 - W.x0 - total) / 2)
    local top = U.SEAM - 8
    local mid = (n + 1) / 2
    for i = 1, n do
        local c = W.backs[i]
        local d = n > 1 and math.abs(i - mid) / (mid - 1) or 0
        U.Scale(c, k)
        U.Place(c, "TOPLEFT", body, "TOPLEFT", x0 + (i - 1) * step, -(top + B.arc * (1 - d * d)))
        U.Raise(c, 1 + i)
    end
    frame.held:ClearAllPoints()
    frame.held:SetPoint("LEFT", body, "TOPLEFT", x0 + total + 8, -(top + W.backH * k / 2))
    return top + W.backH + B.arc + 6
end

function W:Layout()
    local body, bw, bh = frame.body, frame.bodyW, frame.bodyH
    local S, col, x0, x1 = U.SEAM, W.col, W.x0, W.x1
    local colW = col - S
    local kind, playing = W.kind or "cards", W.playing

    -- the middle, bottom and top: your hand and the line over it; their hand
    local restTop, popTop = PlaceHand(body, kind, W.big)
    local lineY = popTop      -- (over the standing card, in a match too: the field keeps one size from turn to turn)
    local room = (W.rowX1 or x1) - x0
    local function Wide(fs) return (fs:GetText() or "") ~= "" and (ns.Plain(fs:GetStringWidth()) or 0) or 0 end
    frame.label:SetWidth(0)
    if frame.labelFull then                                -- (the deck's total always; what follows it where it fits)
        frame.label:SetText(frame.labelFull)
        if Wide(frame.label) + Wide(frame.more) + 14 > room then frame.label:SetText(frame.labelShort) end
    end
    local stacked = Wide(frame.label) + Wide(frame.more) + 14 > room      -- (too long for one line: the count over it)
    frame.label:ClearAllPoints()
    frame.label:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", x0, lineY)
    frame.label:SetWidth(stacked and room or (room - Wide(frame.more) - 14))
    local labelH = Text(frame.label, 13)
    frame.more:ClearAllPoints()
    frame.more:SetPoint("BOTTOMRIGHT", body, "BOTTOMLEFT", x0 + room, lineY + (stacked and (labelH + 3) or 0))
    local bottomH = lineY + (stacked and (labelH + 3 + Text(frame.more, 11)) or math.max(labelH, Text(frame.more, 11))) + 4
    local topH = PlaceBacks(body, W.theirTurn)

    -- the right column: their frame, their fighter
    local fh = math.floor(math.min(colW * W.FIGHTER.wide, bh * W.FIGHTER.tall))
    local themH = PlaceSide(W.them, body, bw - col, S, colW)
    local them = W.them.fighter
    F.Size(them, colW, math.max(W.FIGHTER.least, math.min(fh, bh - S - themH - 4 - S)))
    them.frame:ClearAllPoints()
    them.frame:SetPoint("TOPLEFT", body, "TOPLEFT", bw - col, -(S + themH + 4))
    W.them.callout:SetWidth(colW)
    frame.fair:ClearAllPoints()
    frame.fair:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", -S, S - 6)
    frame.fair:SetWidth(colW)

    -- the left column, from the top: a line about the table and why a card cannot be played (in a match: what
    -- ending your turn would cost you). Between matches they are in the middle, under their hand's place
    local tx, tw, sy = S, colW, S
    if not playing then tx, tw, sy = x0, (W.rowX1 or x1) - x0, topH + 10 end
    frame.status:ClearAllPoints()
    frame.status:SetPoint("TOPLEFT", body, "TOPLEFT", tx, -sy)
    frame.status:SetWidth(tw)
    frame.why:SetWidth(tw)
    local whyH = Text(frame.why, 12)
    -- (between matches the words can be many: a result, the table, Embers. They are made smaller, a step at a
    -- time, until they end over the line that stands over the row)
    local statusH
    for _, size in ipairs(playing and { U.TEXT.line } or W.WORDS) do
        K.Size(frame.status, size)
        statusH = Text(frame.status, size)
        if playing or sy + statusH + 4 + whyH <= bh - bottomH - 4 then break end
    end
    sy = sy + statusH + (statusH > 0 and 4 or 0)
    frame.why:ClearAllPoints()
    frame.why:SetPoint("TOPLEFT", body, "TOPLEFT", tx, -sy)
    sy = sy + whyH
    local wordsEnd = playing and sy or S

    -- ... and from the bottom: your frame, and over it your fighter (as tall as is left, to a least)
    local mineH = PlaceSide(W.mine, body, S, 0, colW)
    if mineH > 0 then PlaceSide(W.mine, body, S, bh - S - mineH + 6, colW) end
    local frameTop = bh - S - mineH + 6
    local mine = W.mine.fighter
    local mh = math.floor(math.max(W.FIGHTER.least, math.min(fh, frameTop - 6 - wordsEnd - 4)))
    F.Size(mine, colW, mh)
    mine.frame:ClearAllPoints()
    mine.frame:SetPoint("TOPLEFT", body, "TOPLEFT", S, -(frameTop - 6 - mh))
    W.mine.callout:SetWidth(colW)

    -- the field between the hands: one row across it. Your cards played this turn (or your last) from the left,
    -- theirs from the right, all at one size: as large as the row lets them be. Under each, what it did
    local laneT, laneM = W.lanes.them, W.lanes.mine
    local fieldTop, fieldBottom = topH + 2, bh - bottomH - 2
    local n = laneT.shown + laneM.shown
    local gaps = math.max(0, laneT.shown - 1) + math.max(0, laneM.shown - 1)
    -- (the totals' width: a share of the field, and as wide as the figure over each; the cards come first: it is
    -- what the row leaves with every card at the least size that reads, and none where that is too little)
    local totalW = 0
    if playing then
        local function Natural(t)
            W.meas:SetText(t.head:GetText() or "")
            return (t.head:GetText() or "") ~= "" and (ns.Plain(W.meas:GetStringWidth()) or 0) + 14 or 0
        end
        local wanted = math.floor(math.max(W.TOTAL.least, math.min(W.TOTAL.most, (x1 - x0) * W.TOTAL.share)))
        wanted = math.max(wanted, Natural(laneM.total), Natural(laneT.total))
        local spare = (x1 - x0) - W.LANE.mid - gaps * W.LANE_GAP - math.max(2, n) * math.ceil(W.LANE.read * W.CARD.wide)
        totalW = math.floor(math.min(wanted, spare / 2, (x1 - x0) * 0.3))
        if totalW < W.TOTAL.drop then totalW = 0 end
    end
    local fit = math.floor((x1 - x0 - W.LANE.mid - 2 * totalW - gaps * W.LANE_GAP) / math.max(2, n))
    -- the cards' size and the line under each (what it did, which wraps by the card's width) depend on each other:
    -- tried until they agree. Where they never do (a line that wraps at one size and not the next) the smaller size
    -- is kept, and a size within W.LANE.steady of the last one drawn stays as it was, so the cards never flicker
    -- between two sizes from one drawing to the next
    local cw, ch, didH = 0, 0, 0
    local function Did(width)
        local most = 0
        for _, lane in ipairs({ laneT, laneM }) do
            for i = 1, lane.shown do
                FitLines(lane.cards[i].did, width + W.LANE_GAP - 2)
                most = math.max(most, Text(lane.cards[i].did, 11))
            end
        end
        return most
    end
    local tried = {}
    for _ = 1, 4 do
        ch = math.floor(math.max(W.LANE.least, math.min(W.cardH * W.LANE.most, fieldBottom - fieldTop - 10 - didH,
            fit / W.CARD.wide)))
        if tried[ch] then
            for size in pairs(tried) do ch = math.min(ch, size) end
            break
        end
        tried[ch] = true
        cw = math.floor(ch * W.CARD.wide)
        didH = Did(cw)
    end
    local last = W.laneCard
    if last and last[2] ~= ch and math.abs(last[2] - ch) <= W.LANE.steady and last[2] <= ch then ch = last[2] end
    cw = math.floor(ch * W.CARD.wide)
    didH = Did(cw)
    local function Across(lane) return math.max(0, lane.shown * (cw + W.LANE_GAP) - W.LANE_GAP) end
    local top = fieldTop + math.max(0, math.floor((fieldBottom - fieldTop - ch - 4 - didH) / 2))
    PlaceLane(laneM, body, top, x0, cw, ch)                                          -- (yours: from your side)
    PlaceLane(laneT, body, top, x1 - Across(laneT), cw, ch)                          -- (theirs: from theirs)
    W.laneCard = { cw, ch }
    PlaceTotal(laneM, body, top, ch, x0 + Across(laneM) + W.LANE_GAP, totalW, W.STEEL)
    PlaceTotal(laneT, body, top, ch, x1 - Across(laneT) - W.LANE_GAP, totalW, W.RED)
    frame.split:ClearAllPoints()                             -- (a seam between the two sides' cards)
    frame.split:SetPoint("TOP", body, "TOPLEFT", (x0 + Across(laneM) + x1 - Across(laneT)) / 2, -(top - 4))
    frame.split:SetSize(1, ch + 8)
    if playing and laneT.shown > 0 and laneM.shown > 0 then frame.split:Show() else frame.split:Hide() end
    W.market:ClearAllPoints()                                -- (the Market: over the seam, on the field)
    W.market:SetPoint("BOTTOM", body, "TOPLEFT", (x0 + Across(laneM) + x1 - Across(laneT)) / 2,
        -math.max(fieldTop + Text(W.market, 13), top - 6))

    -- a card they play, large for a moment: over the middle of the field
    local spot = W.spot
    local sh = math.floor(math.max(80, math.min(W.cardH * W.SPOT.size, fieldBottom - fieldTop - 30)))
    local sw = math.floor(sh * W.CARD.wide)
    if spot.card.w ~= sw or spot.card.h ~= sh then K.SizePlayCard(spot.card, sw, sh) end
    spot.did:SetWidth(sw * 2)
    U.Place(spot.card, "CENTER", body, "TOPLEFT", (x0 + x1) / 2, -((fieldTop + fieldBottom) / 2 - 10))
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
function W.Left(v)
    if not (v and (v.phase == "play" or v.phase == "draft")) then return nil end
    if (v.left or 0) < 0 then return 0 end                   -- (no clock at this table)
    return math.max(0, math.floor(v.left - (Now() - v.at) + 0.5))
end

-- The finished match off the table: the lobby is back (a practice is left; a party's table stays open)
function W:PutAway()
    if not W.overKey or W.putAway == W.overKey then return end
    W.putAway = W.overKey
    if D.practice then D.Leave() end
    self:Refresh()
end

function W:Clock()
    if not (frame and frame:IsShown()) then return end
    if D.confirm and not D.Asking(D.confirm.what) then   -- (a "press again" let run out: the button as it was)
        D.confirm = nil
        self:Refresh()
        return
    end
    local v = D.view
    -- a finished match is put away after a moment, and the lobby is back
    if v and v.phase == "over" and W.overAt and W.putAway ~= W.overKey and Now() - W.overAt >= W.OVER then
        self:PutAway()
        return
    end
    if W.browseAt and Now() - W.browseAt >= W.BROWSE then  -- (your hand, looked through on their turn: small again)
        W.browseAt = nil
        self:Refresh()
        return
    end
    local left = W.Left(v)
    local g = frame.glass
    if not (left and v.f) then
        frame.turn:SetText("")
        W.clock = nil
        g:Hide()
        return
    end
    local t = D.Table()
    local names = t and t.seats or {}
    local mine = D.MyTurn() or D.MyPick()
    local practice = (D.practice and not D.practiceClock) or (v.left or 0) < 0   -- (no clock: the dummy, or the host's choice)
    local low = mine and left <= W.HURRY and not practice
    local secs = "  " .. (low and Colour(W.RED, L["%d s"]:format(left)) or L["%d s"]:format(left))
    if practice then                                      -- (against the dummy: no clock; take your time)
        secs, W.clock = "", nil
        g:Hide()
    else
        W.clock = { left = v.left, at = v.at, all = v.phase == "draft" and D.PICK or D.TURN, mine = mine }
        Sand(g, left / W.clock.all, low)
        g:Show()
    end
    if v.phase == "draft" then
        frame.turn:SetText(D.MyPick() and (GOLD .. L["Your pick"] .. "|r" .. secs)
            or (L["%s picks"]:format(names[v.f.draft.next] or "?") .. secs))
    elseif D.MyTurn() then
        frame.turn:SetText(GOLD .. L["Your turn"] .. "|r" .. secs)
    else
        frame.turn:SetText(L["%s's turn"]:format(names[v.f.toAct] or "?") .. secs)
    end
    if U.Changed(W, "hurry", low and (v.match .. ":" .. (v.f.turn or 0))) then U.Sound("turn") end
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
    coin = L["Not enough coin for this card."],
    finds = L["No find to spend."],
    commonFull = L["Common cards are half your deck at most."],
}
function W.WHY_OF(why) return WHY[why] end

-- The swings a side has on their way to the other: their total, and how many
local function Swings(side)
    local total = 0
    for _, w in ipairs(side and side.swings or {}) do total = total + w.amount end
    return total, #(side and side.swings or {})
end

-- Energy, as stones: one for each of this turn's (side.most), lit while it is unspent; the ones that are this
-- turn's only (side.bonus: a surge, a card that gave energy) are gold. Beside them "2/4 (+1)": left, of all, and
-- how much of that is extra this turn (in red, and under 0, when dazed)
local function ShowEnergy(s, side, acting)
    if not (side and acting) then
        for _, pip in ipairs(s.pips) do pip:Hide() end
        s.pipsShown = 0
        s.energy:SetText("")
        return
    end
    local most = math.max(side.most or 0, side.energy)
    local bonus = side.bonus or 0
    local n = math.min(W.PIPS, most)
    for i, pip in ipairs(s.pips) do
        if i <= n then
            local extra = bonus > 0 and i > n - math.min(bonus, n)
            local col = extra and W.BONUS or K.STONE
            local k = i <= side.energy and 1 or 0.28
            pip:SetVertexColor(col[1] * k + 0.08, col[2] * k + 0.08, col[3] * k + 0.08)
            pip:Show()
        else
            pip:Hide()
        end
    end
    s.pipsShown = n
    local text = ("%d/%d"):format(side.energy, most)
    if bonus > 0 then text = text .. " " .. GOLD .. ("(+%d)"):format(bonus) .. "|r"
    elseif bonus < 0 then text = text .. " " .. Colour(W.RED, ("(%d)"):format(bonus)) end
    s.energy:SetText(text)
    if s.mostSeen and most > s.mostSeen and s.turnSeen == acting then  -- (more came: the new stones land)
        for i = s.mostSeen + 1, n do ns.FX.Pop(s.pips[i], 2.2, 0.25) end
    end
    s.mostSeen, s.turnSeen = most, acting
end

-- who: who stands there (F.Cast); acting: this turn's key while it is this side's turn
local function ShowSide(s, side, name, class, who, other, match, acting)
    s.name:SetText(name or "")
    local colour = ClassColour(class)
    if colour then s.name:SetTextColor(colour[1], colour[2], colour[3]) else s.name:SetTextColor(1, 1, 1) end
    s.guard:SetText("")
    F.Cast(s.fighter, who)
    if not side then
        s.seen, s.health = nil, nil
        s.bar:Hide(); s.value:SetText(""); s.shield:Hide(); s.shieldText:SetText(""); s.turn:Hide()
        ns.FX.Still(s.glow, 0)
        ShowEnergy(s, nil)
        s.line:SetText(name and class and ClassName(class) or "")
        s.piles:SetText("")
        for _, a in ipairs(s.auras) do a:Hide() end
        s.aurasShown = 0
        return
    end
    local health = math.max(0, side.health)
    local share = math.max(0, math.min(1, health / D.HEALTH))
    s.bar:Show()
    s.bar:Update(health, D.HEALTH, s.seen ~= match)           -- (it trails and flashes where it was hit)
    local col = share <= 0.2 and C.angry or (share <= 0.4 and C.combat or C.friendly)
    s.bar:SetColor(col[1], col[2], col[3])
    s.bar:SetAbsorb(side.block > 0 and math.min(side.block, D.HEALTH) or nil)   -- (block: the silver band of a shield)
    s.value:SetText(tostring(health))
    s.share, s.health, s.seen = share, health, match
    if acting then s.turn:Show() else s.turn:Hide() end
    local parts = {}
    local incoming, count = Swings(other)
    if incoming > 0 then
        parts[#parts + 1] = Colour(W.RED, (count == 1 and L["Incoming %d"] or L["Incoming %d (%d swings)"])
            :format(incoming, count))
        ns.FX.Beat(s.glow, 0.25, 0.7, 1.4)
    else
        ns.FX.Still(s.glow, 0)
    end
    if side.block > 0 then
        s.shield:Show()
        s.shieldText:SetText(tostring(side.block))
        if s.blockSeen and side.block ~= s.blockSeen then ns.FX.Pop(s.shieldText, 1.7, 0.2) end
    else
        s.shield:Hide()
        s.shieldText:SetText("")
    end
    s.blockSeen = side.block
    ShowEnergy(s, side, acting)
    local guard = {}
    if side.immune then guard[#guard + 1] = L["Every attack misses"] end
    if side.evade > 0 then guard[#guard + 1] = L["Evade %d"]:format(side.evade) end
    if side.dodge > 0 then guard[#guard + 1] = L["Dodge %d"]:format(side.dodge) end
    if side.counter > 0 then guard[#guard + 1] = L["Counter %d"]:format(side.counter) end
    if side.soak > 0 then guard[#guard + 1] = L["Ignore %d"]:format(side.soak) end
    if side.saved then guard[#guard + 1] = GOLD .. L["Saved at 1, once"] .. "|r" end
    if side.stealth then guard[#guard + 1] = GOLD .. L["In Stealth"] .. "|r" end
    if side.points > 0 then guard[#guard + 1] = GOLD .. L["Combo %d"]:format(side.points) .. "|r" end
    if (side.tax or 0) > 0 then guard[#guard + 1] = L["Next card costs %d more"]:format(side.tax) end   -- (a curse)
    for _, name in ipairs(D.STORE_ORDER) do                -- (what this side keeps from turn to turn: coin, finds)
        local n = side.stores and side.stores[name] or 0
        if n > 0 then guard[#guard + 1] = GOLD .. W.STORE_WORDS[name]:format(n) .. "|r" end
    end
    if #side.traps > 0 then guard[#guard + 1] = GOLD .. L["Traps %d"]:format(#side.traps) .. "|r" end
    s.guard:SetText(table.concat(guard, "   "))
    if side.venomTurns > 0 then
        parts[#parts + 1] = Colour(W.GREEN, L["Poisoned: %d for %d turns"]:format(side.venom, side.venomTurns))
    end
    s.line:SetText(table.concat(parts, "    "))
    s.piles:SetText(L["Draw pile %d, discards %d"]:format(#side.draw, #side.discard))
    local n = math.min(W.AURAS, #side.bannerKeys)
    for i, a in ipairs(s.auras) do
        local key = side.bannerKeys[i]
        if i <= n and key then
            a.icon:SetTexture(D.Icon(key))
            a.left:SetText(side.left[key] and tostring(side.left[key]) or "")
            a.key = key
            a:Show()
        else
            a.key = nil
            a:Hide()
        end
    end
    if s.aurasSeen and n > s.aurasSeen and s.seenAuras == match then ns.FX.Pop(s.auras[n], 1.8, 0.22) end
    s.aurasShown, s.aurasSeen, s.seenAuras = n, n, match
end

-- A store, as a side's frame counts it
W.STORE_WORDS = { coin = L["Coin %d"], finds = L["Finds %d"] }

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
    if play.face and c.rollTable then                     -- (a die picked what it did: that face, as its card)
        Add(L["rolled %s"]:format(play.face))
        c = c.rollTable[play.face] or {}
    end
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
    if play.block > 0 then                               -- (the whole of it; what a chain or a card in play added)
        local more = play.block - (c.block or 0)
        Add("|cff8cccff" .. L["+%d block"]:format(play.block) .. "|r"
            .. (more > 0 and (" " .. GOLD .. ("(+%d)"):format(more) .. "|r") or ""))
    end
    if play.chain == "mixed" then Add(GOLD .. L["chain: ignore 1"] .. "|r") end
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
    if play.hired then Add(GOLD .. L["hired %d from the market"]:format(play.hired) .. "|r") end
    if c.pay and c.pay.coin then Add(GOLD .. L["paid %d coin"]:format(c.pay.coin) .. "|r") end
    if play.bestOf then Add(GOLD .. L["a find: each die rolled twice"] .. "|r") end
    if play.hurled then Add(L["threw %d block"]:format(play.hurled)) end
    local finds = play.gained and play.gained.finds or 0
    if finds > 0 then Add(GOLD .. L["+%d find"]:format(finds) .. "|r") end
    if c.pay and c.pay.finds then Add(GOLD .. L["spent %d find"]:format(c.pay.finds) .. "|r") end
    local coin = play.gained and play.gained.coin or 0
    if coin > 0 then Add(GOLD .. L["+%d coin"]:format(coin) .. "|r")
    elseif coin < 0 then Add(L["%d coin"]:format(coin)) end
    if (play.plundered or 0) > 0 then Add(GOLD .. L["took %d coin"]:format(play.plundered) .. "|r") end
    if (play.ruined or 0) > 0 then Add(L["they lost %d coin"]:format(play.ruined)) end
    if play.market == 0 then Add(L["Market crash"])
    elseif play.market then Add(GOLD .. L["Market x%d"]:format(play.market) .. "|r") end
    if play.bought then Add(GOLD .. L["bought %s"]:format(D.Name(play.bought)) .. "|r") end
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
    ns.FX.Pop(s.callout, 1.5, 0.18)
end

function W:Fade()
    for _, s in ipairs({ W.them, W.mine }) do
        if s and s.flashAt then
            local a = 1 - math.max(0, Now() - s.flashAt - W.FLASH)
            if a <= 0 then s.callout:SetAlpha(0); s.flashAt = nil else s.callout:SetAlpha(a) end
        end
    end
end

-- Is this card's attack a spell (a star of light where it lands), or a blow (claw strokes)?
local function Spell(key)
    local c = D.CARDS[key] or {}
    return (c.magic or c.holy or c.shadow or c.school) and true or false
end

-- A card just played: on the side it swings at, the swing coming; on its own side, the block it gave (gained:
-- energy it gave)
function W:FlashPlay(play, sideOf, gained)
    local c = D.CARDS[play.key] or {}
    local hit, own = {}, {}
    if play.attack > 0 then hit[#hit + 1] = Colour(W.RED, L["incoming %d"]:format(play.attack)) end
    if c.venom then hit[#hit + 1] = Colour(W.GREEN, L["poisoned"]) end
    if play.block > 0 then own[#own + 1] = Colour(W.BLUE, L["+%d block"]:format(play.block)) end
    if (play.mended or 0) > 0 then own[#own + 1] = Colour(W.GREEN, ("+%d"):format(play.mended)) end
    if (gained or 0) > 0 then own[#own + 1] = GOLD .. L["+%d energy"]:format(gained) .. "|r" end
    Flash(sideOf(3 - play.who), hit)
    Flash(sideOf(play.who), own)
end

-- ... and its player's fighter acts it out: a swing or a spell for an attack, a guard for block, a light for a
-- mend or a card that stays. A creature card's creature steps in beside them
function W:ActPlay(play, sideOf)
    local c = D.CARDS[play.key] or {}
    local g = sideOf(play.who).fighter
    local set = D.SET_OF[play.key]
    if set and play.attack > 0 and F.Summon(W.summon, g, play.key, set) then
        F.Act(g, "bless")                                   -- (they send it: the creature does the swinging)
    elseif play.attack > 0 then
        F.Act(g, Spell(play.key) and "cast" or "attack")
    elseif play.block > 0 then
        F.Act(g, "block")
        F.Glow(g, W.BLUE, 0.6)
    elseif c.evade or c.dodge or c.counter or c.immune then
        F.Act(g, "dodge")
    else
        F.Act(g, "bless")
        F.Glow(g, (play.mended or 0) > 0 and W.GREEN or W.BONUS, 0.6)
    end
end

-- ... and the card's own effect (DuelEffects.lua): what it is as it is played, and what came of it (a card stolen
-- and played, a trap sprung, block smashed, coin taken, a mend)
function W:PlayEffects(play, sideOf, secret)
    local E = ns.DuelEffects
    local from, to = sideOf(play.who).fighter, sideOf(3 - play.who).fighter
    local c = D.CARDS[play.key] or {}
    E.Cast(W.fx, play.key, from, to, 0, secret)
    if secret then return end
    if play.stole then E.Cast(W.fx, play.stole.key, from, to, 0.8) end
    if play.sprung then E.Action(W.fx, "trap", from, to, 0.5) end
    if play.stripped then E.Action(W.fx, "shatter", to, from, 0.4, "frost") end
    if play.bought then E.Take(W.fx, play.bought, from) end
    if play.plundered or play.ruined then E.Action(W.fx, "coins", to, from, 0.3, "gold") end
    if (play.mended or 0) > 0 and not (c.heal or c.mend or c.leech) then E.Action(W.fx, "heal", from, to, 0.4, "nature") end
end

-- A card they played, large over the field for a moment, with what it did under it
function W:Spotlight(play, class, secret)
    local spot = W.spot
    spot.frame:Show()
    spot.frame:SetAlpha(0)
    spot.card.from = W.FROM_THEM
    U.PaintPlay(frame, spot.card, nil)                      -- (so the next one flies in afresh)
    if secret then
        U.PaintPlay(frame, spot.card, { mystery = true, goal = L["A trap, face down"], progress = "" })
        spot.did:SetText(GOLD .. L["trap set"] .. "|r")
    else
        U.PaintPlay(frame, spot.card, W.Info(play.key, class))
        spot.did:SetText((W.Did(play):gsub("\n", "   ")))
    end
    spot.at = Now()
end

-- Swings landed at the end of a turn. The side that sent them strikes: its fighter lunges, a streak crosses the
-- table, and where it lands the other is hit, or turns it with block, or steps out of its way. Then, written over
-- the side they landed on: the damage, what was blocked and what missed
function W:FlashLanded(l, sideOf)
    if not l or #l.hits == 0 then return end
    local on, back = {}, {}
    if l.dealt > 0 then on[#on + 1] = Colour(W.RED, ("-%d"):format(l.dealt)) end
    if l.blocked > 0 then on[#on + 1] = Colour(W.BLUE, L["%d blocked"]:format(l.blocked)) end
    if l.missed > 0 then on[#on + 1] = Colour(W.BLUE, L["%d missed"]:format(l.missed)) end
    if l.thorns > 0 then back[#back + 1] = Colour(W.RED, L["-%d thorns"]:format(l.thorns)) end
    if l.mended > 0 then back[#back + 1] = Colour(W.GREEN, ("+%d"):format(l.mended)) end
    local to, from = sideOf(l.who), sideOf(3 - l.who)
    -- each card's swing in turn, so it is seen what every one of them does; the sums are said with the last
    local E = ns.DuelEffects
    for i, hit in ipairs(l.hits) do
        local spell = Spell(hit.key)
        local kind, colour = spell and "burst" or "slash", spell and W.SPELL or W.STEEL
        local after, last = (i - 1) * W.HIT_GAP, i == #l.hits
        local function Arrive()
            if (hit.dealt or 0) > 0 then
                F.Struck(to.fighter, kind, colour, hit.dealt >= W.HARD)
                ns.FX.Jolt(to.frame, to.flip and 7 or -7, 0, 0.26)
            elseif hit.missed then
                F.Act(to.fighter, "dodge")
            elseif (hit.blocked or 0) > 0 or hit.soaked then
                F.Act(to.fighter, "block")
                F.Impact(to.fighter, "burst", W.BLUE)
            end
            if (hit.thorns or 0) > 0 then F.Glow(from.fighter, W.RED, 0.5) end
            if last then
                Flash(to, on)
                Flash(from, back)
            end
        end
        if ns.Calm() then Arrive()
        else
            E.Later(W.fx, after, function() F.Lunge(from.fighter, spell) end)
            E.Strike(W.fx, hit.key, from.fighter, to.fighter, hit, after, Arrive)
        end
    end
end

-- A turn begun: its block falling away, poison, what its cards in play did, energy over the usual
function W:FlashBegin(b, sideOf, f)
    local own, other = {}, {}
    local side = f and f.sides[b.who]
    if b.faded > 0 then own[#own + 1] = Colour(W.BLUE, L["block fades (%d)"]:format(b.faded)) end
    if b.poison > 0 then own[#own + 1] = Colour(W.GREEN, L["poison -%d"]:format(b.poison)) end
    if b.heal > 0 then own[#own + 1] = Colour(W.GREEN, ("+%d"):format(b.heal)) end
    if b.ward > 0 then own[#own + 1] = Colour(W.BLUE, L["+%d block"]:format(b.ward)) end
    if b.harmony then own[#own + 1] = GOLD .. L["four totems: +%d energy"]:format(D.HARMONY) .. "|r"
    elseif side and (side.bonus or 0) > 0 then own[#own + 1] = GOLD .. L["+%d energy"]:format(side.bonus) .. "|r" end
    if b.swing > 0 then other[#other + 1] = Colour(W.RED, L["incoming %d"]:format(b.swing)) end
    local g = sideOf(b.who).fighter
    if b.poison > 0 then F.Glow(g, W.GREEN, 0.6); F.Act(g, "hit")
    elseif b.heal > 0 then F.Glow(g, W.GREEN, 0.6) end
    local E, foe, at = ns.DuelEffects, sideOf(3 - b.who).fighter, 0
    local function Do(name, family)
        E.Action(W.fx, name, g, foe, at, family)
        at = at + 0.35
    end
    if b.poison > 0 then Do("poison", "nature") end
    if b.heal > 0 then Do("heal", "nature") end
    if b.ward > 0 then Do("ward", "steel") end
    if b.harmony or (side and (side.bonus or 0) > 0) then Do("surge", "gold") end
    if (b.coin or 0) > 0 or (b.finds or 0) > 0 then Do("coins", "gold") end
    if b.gone then Do("shatter", "arcane") end
    Flash(sideOf(b.who), own)
    Flash(sideOf(3 - b.who), other)
end

-- Something new in the match since the window last looked: its callouts, and the fighters acting it out (none for
-- what was there when it opened)
function W:Happened(v, f, mine)
    local turnKey = v.match .. ":" .. f.turn
    local n = #(f.plays or {})
    local me = D.MySeat()
    local sideOf = function(seat) return seat == mine and W.mine or W.them end
    local function Played(play, gained)
        self:FlashPlay(play, sideOf, gained)
        self:ActPlay(play, sideOf)
        local c = D.CARDS[play.key]
        local secret = play.who ~= me and c and c.trap and me ~= nil or false
        self:PlayEffects(play, sideOf, secret)
        if play.who ~= me then self:Spotlight(play, v.classes[play.who], secret) end
    end
    if W.seenTurn == turnKey then
        if n > (W.seenN or 0) and f.last then
            local was = W.seenMost and W.seenMost[f.last.who]
            Played(f.last, was and (f.sides[f.last.who].most or 0) - was or 0)
        end
    elseif W.seenTurn ~= nil and f.begun then
        if f.prev then                                        -- (the turn just over: its hand is discarded)
            ns.DuelEffects.Action(W.fx, "discard", sideOf(f.prev.who).fighter)
        end
        self:FlashBegin(f.begun, sideOf, f)
        if f.prev and f.prev.landed then self:FlashLanded(f.prev.landed, sideOf) end
        if n > 0 and f.last then Played(f.last, 0) end
    end
    W.seenTurn, W.seenN = turnKey, n
    W.seenMost = { f.sides[1].most or 0, f.sides[2].most or 0 }
end

-- A card taken in the draft flies to whoever took it (not those already taken when the window opened)
function W:Drafted(v, f, mine)
    local draft = v and v.phase == "draft" and f and f.draft
    if not draft then W.draftSeen = nil; return end
    local n = { #draft.cards[1], #draft.cards[2] }
    local seen = W.draftSeen
    if seen and seen.match == v.match then
        for seat = 1, 2 do
            for i = seen[seat] + 1, n[seat] do
                ns.DuelEffects.Take(W.fx, draft.cards[seat][i], (seat == mine and W.mine or W.them).fighter)
            end
        end
    end
    W.draftSeen = { match = v.match, n[1], n[2] }
end

-- A lane's total, said: the heading and its lines. A heading that changes pops (not with reduced motion)
local function SayTotal(lane, head, lines)
    local t = lane.total
    head = head or ""
    local was = t.head:GetText() or ""
    t.head:SetText(head)
    t.lines:SetText(table.concat(lines or {}, "\n"))
    if head ~= "" and was ~= "" and head ~= was then ns.FX.Pop(t.head, 1.35, 0.18) end
end

-- The Market, while a Market card is out: its rate for both players' income, and the turns it has left
function W.ShowMarket(f, v)
    local m = f and v and v.phase == "play" and f.market
    if not m then W.market:SetText(""); W.market:Hide(); return end
    W.market:SetText(GOLD .. (m.level == 0 and L["Market crash: %d turns"]:format(m.left)
        or L["Market x%d: %d turns"]:format(m.level, m.left)) .. "|r")
    W.market:Show()
end

-- The running totals at the inner end of each lane, so the table is read where the cards are. At the end of theirs: the
-- swings coming at you and what you hold against them, and on your turn what ending it now would cost you. At the end of
-- yours: the swings you are sending and what they hold against them. (The frames keep their own figures.)
function W.ShowTotals(f, v, mine, theirs)
    local them, you = f and f.sides[theirs], f and f.sides[mine]
    if not (them and you and v.phase == "play") then
        SayTotal(W.lanes.them); SayTotal(W.lanes.mine)
        return
    end
    local coming, comingN = Swings(them)
    local going, goingN = Swings(you)
    local head, lines = nil, {}
    if coming > 0 then
        head = Colour(W.RED, L["Incoming %d"]:format(coming))
        if comingN > 1 then lines[#lines + 1] = L["%d swings"]:format(comingN) end
    end
    local fc = D.MyTurn() and D.Forecast() or nil
    if fc and #fc.hits > 0 then                                 -- (your turn, ended now)
        if fc.blocked > 0 then lines[#lines + 1] = Colour(W.BLUE, L["%d blocked"]:format(fc.blocked)) end
        if fc.missed > 0 then lines[#lines + 1] = Colour(W.BLUE, L["%d missed"]:format(fc.missed)) end
        lines[#lines + 1] = fc.dealt > 0 and Colour(W.RED, L["You take %d"]:format(fc.dealt))
            or (GOLD .. L["You take %d"]:format(0) .. "|r")
    elseif you.block > 0 and (coming > 0 or D.MyTurn()) then
        lines[#lines + 1] = Colour(W.BLUE, L["Your block %d"]:format(you.block))
    end
    SayTotal(W.lanes.them, head, lines)

    head, lines = nil, {}
    if going > 0 then
        head = Colour(W.STEEL, L["Sending %d"]:format(going))
        if goingN > 1 then lines[#lines + 1] = L["%d swings"]:format(goingN) end
    end
    if going > 0 or D.MyTurn() then                             -- (what they hold, for the swings you are planning)
        if them.immune then lines[#lines + 1] = Colour(W.BLUE, L["Every attack misses"])
        else
            if them.block > 0 then lines[#lines + 1] = Colour(W.BLUE, L["Their block %d"]:format(them.block)) end
            if them.evade + them.dodge > 0 then
                lines[#lines + 1] = Colour(W.BLUE, L["Their dodge %d"]:format(them.evade + them.dodge))
            end
        end
    end
    SayTotal(W.lanes.mine, head, lines)
end

-- The cards each side played on its latest turn, in its lane (yours from the left, theirs from the right), newest last; and their hand, face
-- down across the top. A card new to a lane flies in from its player's hand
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
                U.Dim(c, seat == now and 1 or 0.7)
            else
                U.PaintPlay(frame, c, nil)
                c.did:SetText("")
            end
        end
        lane.shown = #list
    end
    W.ShowTotals(f, v, mine, theirs)
    W.ShowMarket(f, v)
    local held = f and f.sides[theirs] and #f.sides[theirs].hand or 0
    W.backsShown = math.min(W.BACKS, held)
    for i, c in ipairs(W.backs) do
        c.from = W.FROM_THEM
        if i <= W.backsShown then U.PaintPlay(frame, c, nil, true) else U.PaintPlay(frame, c, nil) end
    end
    frame.held:SetText(held > 0 and ("x%d"):format(held) or "")
end

local function Lines(...)
    local out = {}
    for i = 1, select("#", ...) do
        local line = select(i, ...)
        if line and line ~= "" then out[#out + 1] = line end
    end
    return table.concat(out, "\n")
end

-- Embers, said where the player meets them (the deck tab): what they are and are for, how far the next class
-- card is, and what a match gives (left out while a match's result stands over it: that line says what it gave).
-- The numbers are the rules' own (D.EMBERS)
function W.EmbersText(short)
    local e = D.EMBERS
    local left = D.NextCard(D.MyClass())
    local what = L["Earn Embers to unlock your class cards, one after another."]
    if left then what = what .. " " .. L["Next one in %d."]:format(left) end
    local how = L["Finish a match to earn them: Target Dummy %d, won %d; a player %d, won %d; first win of the day +%d; none if you give up."]
        :format(e.dummy, e.dummyWin, e.player, e.playerWin, e.firstWin)
    if short then return GOLD .. what .. "|r" end
    return GOLD .. what .. "|r\n" .. Colour(C.muted, how)
end

-- How far the next class card is, by name: "5 of 6 Embers for Hammer of Justice" (nil: every one is yours)
function W.NextSaid()
    local left, key = D.NextCard(D.MyClass())
    if not (left and key) then return nil end
    local have = D.Embers()
    return L["%d of %d Embers for %s"]:format(have, have + left, D.Name(key))
end

-- What a finished match gave: the cards it earned first, on a line of their own (the news), then "+4 Embers,
-- 5 of 6 Embers for Hammer of Justice". (The user, 2026-12-11, saw "next class card in 1" after two matches and
-- took it that nothing had come: the second had given two cards, and the next one was a new goal.)
local function Earned(e)
    if e and e.wild then                                   -- (no embers and no card: Duel.lua, Record)
        return ns.Update.WILD_COLOUR .. L["A Wild match: one of your HUDs is out of date, so it earns no Embers or cards."] .. "|r"
    end
    if not (e and e.embers and e.embers > 0) then return nil end
    local got = L["+%d Embers"]:format(e.embers)
    local next = W.NextSaid()
    if next then got = got .. ", " .. next end
    local new = {}
    for _, key in ipairs(e.cards or {}) do new[#new + 1] = D.Name(key) end
    if #new > 0 then return GOLD .. L["New card: %s"]:format(table.concat(new, ", ")) .. "|r\n" .. got end
    return got
end

local function Status(t, v, f, names)
    local grouped = ns.Table.Reach()
    local kind = D.Row()
    local picked = D.Picked()
    if kind == "deck" and picked and picked.group == "draft" then kind = "cards" end
    if not t then
        if kind == "deck" then                             -- (A is "Put in deck" there: no table is opened)
            return Lines(L["No table open."], Prompt("PAD4", L["Press %s to play the Target Dummy."]))
        end
        if kind == "cards" and not grouped then
            return Lines(L["Join a party or a guild to play a friend."], Prompt("PAD1", L["Press %s to play the Target Dummy."]))
        end
        local open = Prompt("PAD1", L["%s to open one."])
        return Lines(L["No table open."] .. (open and (" " .. open) or ""), Prompt("PAD4", L["Press %s to play the Target Dummy."]))
    elseif not D.AtTable(t) then
        local sit = #t.seats < D.SEATS and Prompt("PAD1", L["%s to sit down."])
        return Lines(L["%s's table: %s."]:format(t.host, table.concat(names, ", ")) .. (sit and (" " .. sit) or ""))
    elseif not v or v.phase == "wait" then
        if D.Hosting() then
            return #names >= 2 and (Prompt("PAD1", L["%s to start."]) or L["Ready to start."])
                or L["Waiting for players to sit down."]
        end
        return L["Waiting for %s to start the match."]:format(t.host)
    elseif v.phase == "seal" then
        return L["Sealing both decks."]
    elseif v.phase == "draft" then
        return L["Draft: take turns picking. Cards go home with their owners."]
    elseif v.phase == "play" and f then
        -- what landed is written over the fighters as it lands, and what is coming is on each side's frame: the
        -- one line here is what ending your turn now would cost you
        if D.MyTurn() then
            local fc = D.Forecast()
            if fc and #fc.hits > 0 then
                local parts = { L["End turn: you take %d"]:format(fc.dealt) }
                if fc.blocked > 0 then parts[#parts + 1] = L["%d blocked"]:format(fc.blocked) end
                if fc.missed > 0 then parts[#parts + 1] = L["%d missed"]:format(fc.missed) end
                return (fc.dealt > 0 and Colour(W.RED, parts[1]) or (GOLD .. parts[1] .. "|r"))
                    .. (#parts > 1 and ("\n" .. table.concat(parts, ", ", 2)) or "")
            end
        end
        return ""
    elseif v.phase == "over" and v.ended then
        local how, who = v.ended:match("^(%a)(%d?)$")
        who = tonumber(who)
        if how == "t" then return Lines(L["The match ends even."], Earned(D.earned)) end
        if how == "f" and who then return L["%s wins: %s gave up."]:format(names[who] or "?", names[3 - who] or "?") end
        local won = who and L["%s wins the match."]:format(names[who] or "?") or nil
        if won then return Lines(won, Earned(D.earned)) end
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

    -- a match over stays on the table for W.OVER seconds (W:Clock), then it is put away: the lobby is back, with
    -- how it ended kept in a line
    local overKey = v and v.phase == "over" and v.ended and ((v.host or "") .. ":" .. v.match .. ":" .. v.ended) or nil
    if overKey and W.overKey ~= overKey then W.overKey, W.overAt = overKey, Now() end
    if not overKey then W.overKey, W.overAt = nil, nil end
    local put = overKey ~= nil and W.putAway == overKey
    local playing = f and (v.phase == "play" or (v.phase == "over" and not put)) or false
    if overKey then W.result = Status(t, v, f, names) elseif playing then W.result = nil end
    local matchKey = v and ((v.host or "") .. ":" .. v.match) or nil
    if W.matchKey ~= matchKey then                         -- (a new match: both on their feet again)
        if matchKey and not overKey then W.result = nil end   -- (and the last one's result is said no more)
        W.matchKey = matchKey
        ns.DuelEffects.Clear(W.fx)
        F.Act(W.mine.fighter, "stand")
        F.Act(W.them.fighter, "stand")
    end

    -- (a match just over is held on the table as it ended: the banner across it says how. No row of cards then)
    local held = playing and v.phase == "over"
    W.held = held
    if held then kind, row = "hand", {} end
    local status = held and "" or Status(t, v, f, names)
    if not playing and W.result and W.result ~= "" then
        status = Lines(GOLD .. W.result .. "|r", (not overKey) and status or nil)
    end
    if not playing and kind == "deck" then
        status = Lines(status, W.EmbersText(W.result ~= nil and W.result ~= ""))
    end
    frame.status:SetText(status)
    local sub = ""
    if D.practice then sub = L["Practice"]
    elseif t then sub = L["%s's table"]:format(t.host) end
    if t and v and v.match > 0 and f and v.phase ~= "draft" then sub = sub .. ", " .. L["match %d, turn %d"]:format(v.match, f.turn) end
    frame.sub:SetText(sub)

    -- the line over the row
    if kind == "deck" or kind == "cards" then           -- (your deck's total, always; then the tab's own line)
        local _, _, core = D.Row()
        local n, s = D.Shape(core), D.Shares(core)
        local label = L["Deck: %d cards, up to %d more from the draft."]:format(s.all, D.DraftRoom(core))
        frame.labelShort = label
        label = label .. "   " .. L["Class %d, common %d."]:format(s.class, s.common)
        if kind == "cards" then
            label = label .. "   " .. L["You bring %d to each draft: %d chosen, the rest at random."]:format(
                D.BRING, #D.Bringing())
            if ns.db and ns.db.fieldGuide == false then label = label .. "  " .. L["Switch on the Field Guide to earn cards."] end
        else
            label = label .. "   " .. L["%d attack, %d block, %d ability."]:format(n.attack, n.block, n.ability)
        end
        frame.labelFull = label
        frame.label:SetText(label)
    elseif kind == "draft" then
        frame.labelFull = nil
        frame.label:SetText(L["Draft pool:"])
    else
        frame.labelFull = nil
        frame.label:SetText("")
    end

    -- the two sides (a spectator sees the host's side as its own), and who stands at the table for them: you as
    -- you are, the other player if they are in sight, the Target Dummy in a practice
    local myClass, theirClass = v and v.classes[mine] or D.MyClass(), v and v.classes[theirs]
    local you = (me ~= nil or not t) and { unit = "player", class = myClass, colour = ClassColour(myClass) }
        or (names[mine] and { name = names[mine], class = myClass, colour = ClassColour(myClass) }) or nil
    local they = names[theirs] and ((D.practice and { creature = F.DUMMY, name = names[theirs],
        icon = "Interface\\Icons\\INV_Crate_06" })
        or { name = names[theirs], class = theirClass, colour = ClassColour(theirClass) }) or nil
    local turnKey = playing and v.phase == "play" and (v.match .. ":" .. f.turn) or nil
    ShowSide(W.them, playing and f.sides[theirs] or nil, names[theirs], theirClass, they,
        playing and f.sides[mine] or nil, v and v.match, turnKey and f.toAct == theirs and turnKey or nil)
    ShowSide(W.mine, playing and f.sides[mine] or nil, names[mine], myClass, you,
        playing and f.sides[theirs] or nil, v and v.match, turnKey and f.toAct == mine and turnKey or nil)

    -- the lobby's tabs
    local lobby = kind == "cards" or kind == "deck"
    if lobby then
        local function Tab(on, text) return on and (GOLD .. text .. "|r") or ("|cff8c8c8c" .. text .. "|r") end
        local list = {}
        for _, tab in ipairs(D.Tabs()) do list[#list + 1] = Tab(tab[1] == D.tab, tab[2]) end
        local tabs = table.concat(list, W.TabGap())
        if ns.IsGamepadUI() then tabs = ns.KeyText("PADLSHOULDER") .. "  " .. tabs .. "  " .. ns.KeyText("PADRSHOULDER") end
        frame.tabs:SetText(tabs)
    else
        frame.tabs:SetText("")
    end
    self:TabButtons(lobby, kind)

    -- the cards played last turn and this one, and what just happened
    ShowLog(playing and f or nil, v, names, mine, theirs, me)
    if playing and v.phase == "play" then self:Happened(v, f, mine) else W.seenTurn, W.seenN, W.seenMost = nil, nil, nil end
    self:Drafted(v, f, mine)
    local fair = D.fair
    frame.fair:SetText(fair and v and fair.match == v.match and (fair.ok
        and L["Match %d: every play matched the sealed decks"]:format(fair.match)
        or ("|cffff5555" .. L["Match %d: the plays did not match the sealed decks"]:format(fair.match) .. "|r")) or "")

    -- the row of cards, held as a fan: from where the pick is. Your hand is whole and its picked card large while
    -- the turn (or the pick) is yours, and for a moment after you move along it; small while the field has the eye
    local mineNow = D.MyTurn() or D.MyPick() or kind ~= "hand"
    W.kind, W.playing = kind, playing
    W.theirTurn = playing and v.phase == "play" and f.toAct == theirs
    W.big = mineNow or (W.browseAt ~= nil and Now() - W.browseAt < W.BROWSE)
    -- your collection is shown a few cards at a time, side by side, to be read: as many as fit (with no one across
    -- the table, the row has their column too). A hand or a draft pool is shown whole, squeezed to fit
    W.rowX1 = (not playing and not names[theirs]) and (frame.bodyW - U.SEAM) or W.x1
    local step = W.cardW * W.HAND.lobby * W.HAND.apart
    W.LOBBY_SHOWN = math.max(3, math.min(W.MAX_SHOWN, math.floor((W.rowX1 - W.x0 - W.cardW - 3) / step) + 1))
    W.SHOWN = (kind == "cards" or kind == "deck") and W.LOBBY_SHOWN or W.MAX_SHOWN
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
            elseif kind == "hand" then
                U.PaintPlay(frame, c, W.Info(item.key, v and v.classes[mine], D.Preview(item.place)), false,
                    (i - 1) * U.DEAL_STEP)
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
            elseif kind == "deck" and item.group == "draft" then
                if D.IsBrought(item.key) then c.tag:SetText(GOLD .. L["In draft"] .. "|r") end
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
            U.Dim(c, dim and 0.45 or (W.big and 1 or W.HAND.dim))
            c.up, c.held = up, true
        else
            U.PaintPlay(frame, c, nil)
            c.up, c.held = false, false
        end
        W.Light(c)
    end
    frame.why:SetText(why)
    local more = (#row > W.SHOWN) and ("%d / %d"):format(D.pick or 1, #row) or ""
    if kind == "deck" then
        local embers = W.NextSaid() or L["Embers %d"]:format(D.Embers())
        more = embers .. (more ~= "" and ("    " .. more) or "")
    end
    frame.more:SetText(more)
    frame.turn:SetText("")
    W:Clock()

    -- your turn or your pick (at a party's table); the end of the match across the table, the winner cheering
    -- and the other fallen
    if U.Changed(W, "turn", not D.practice and ((D.MyTurn() and f and ("t" .. v.match .. ":" .. f.turn))
        or (D.MyPick() and f and f.draft and ("d" .. v.match .. ":" .. (#f.draft.cards[1] + #f.draft.cards[2]))))) then
        U.Sound("turn")
    end
    if U.Changed(W, "over", v and v.phase == "over" and v.ended and (v.match .. ":" .. v.ended)) then
        local who = tonumber(v.ended:match("(%d)$") or "")
        local how = v.ended:sub(1, 1)
        U.Banner(frame, Status(t, v, f, names), how ~= "t" and me and who and (who == me) or nil)
        if who and how ~= "t" then
            local won, lost = who == mine and W.mine or W.them, who == mine and W.them or W.mine
            F.Act(lost.fighter, "die")
            F.Act(won.fighter, "cheer")
            ns.DuelEffects.Action(W.fx, "cheer", won.fighter, lost.fighter, 0.4, "gold")
            ns.DuelEffects.Action(W.fx, "defeat", lost.fighter, won.fighter, 0.4, "shadow")
        end
    end

    -- what the buttons do
    local choices = held and { a = { L["Continue"], function() W:PutAway() end } } or D.Choices()
    W.choices = choices
    local hints = {}
    if #row > 1 then hints[#hints + 1] = { "PADDLEFT", L["Pick a card"], mouse = false } end
    if kind == "deck" or kind == "cards" then             -- (your collection: a click acts, either button)
        hints[#hints + 1] = { nil, L["Left-click a card to add it, right-click to take it out"], pad = false }
    end
    -- (with a mouse, a collection longer than the row is gone through with these, or the wheel)
    if #row > W.SHOWN then
        hints[#hints + 1] = { "EARLIER", L["Earlier cards"], pad = false }
        hints[#hints + 1] = { "LATER", L["Later cards"], pad = false }
    end
    if lobby then
        local sorts = { kind = L["Sort: kind"], name = L["Sort: name"], cost = L["Sort: energy"] }
        hints[#hints + 1] = { "PADDUP", sorts[D.sort] }
    end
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
    if W.held and key ~= "PAD2" and key ~= "ESCAPE" then  -- (a match just over: any button puts it away)
        self:PutAway()
        return true
    end
    if key == "EARLIER" or key == "LATER" then return self:Scroll(key == "LATER" and 1 or -1) end
    local choices = D.Choices()
    local pick = (key == "PAD1" and choices.a) or (key == "PAD3" and choices.x) or (key == "PAD4" and choices.y)
    if pick then
        pick[2]()
    elseif key == "PADLSHOULDER" or key == "PADRSHOULDER" then
        if not D.Tab(key == "PADRSHOULDER" and 1 or -1) then return false end
    elseif key == "PADDUP" or key == "PADDDOWN" then
        local kind = D.Row()
        if not ((kind == "deck" or kind == "cards") and D.Sort(key == "PADDDOWN" and -1 or 1)) then return false end
    elseif key == "PADDLEFT" then D.Move(-1); W.browseAt = Now()
    elseif key == "PADDRIGHT" then D.Move(1); W.browseAt = Now()
    elseif key == "PAD2" or key == "ESCAPE" then
        self:Close()
        return true
    else
        return false
    end
    self:Refresh()
    return true
end

-- Along a row longer than the window shows, a rowful at a time (the mouse's wheel and its two buttons)
function W:Scroll(way)
    local _, row = D.Row()
    local shown = W.SHOWN or #row
    if #row <= shown then return false end
    local middle = (W.from or 0) + math.ceil(shown / 2)
    D.pick = math.max(1, math.min(#row, middle + way * math.max(1, shown - 1)))
    W.browseAt = Now()
    self:Refresh()
    return true
end

-- The space between two of the lobby's tabs: a word's apart, a letter's closer
function W.TabGap() return D.sort == "kind" and "    " or "  " end

-- The lobby's tabs, clicked with the mouse: a button over each name, from the right edge of their line
function W:TabButtons(on, kind)
    W.tabClicks = W.tabClicks or {}
    for _, b in pairs(W.tabClicks) do b:Hide() end
    if not on then return end
    local pad = ns.IsGamepadUI()                           -- (the line then begins and ends with LB and RB)
    local function Wide(text)
        frame.tabMeasure:SetText(text)
        local ok, v = pcall(frame.tabMeasure.GetStringWidth, frame.tabMeasure)
        v = ok and ns.Plain(v)
        return (type(v) == "number" and v > 0) and v or 7 * #text
    end
    local after = 0
    local lead = pad and Wide(ns.KeyText("PADLSHOULDER") .. "  ") or 0
    local trail = pad and Wide("  " .. ns.KeyText("PADRSHOULDER")) or 0
    local tabs = D.Tabs()
    for i = #tabs, 1, -1 do
        local tab = { tabs[i][1], tabs[i][2], (i == #tabs and trail or 0) + (i == 1 and lead or 0) }
        local name = tab[1]
        local b = W.tabClicks[name]
        if not b then
            b = CreateFrame("Button", nil, frame)
            b.over = b:CreateTexture(nil, "BACKGROUND")      -- (a soft light behind the name under the cursor)
            b.over:SetAllPoints(b)
            b.over:SetColorTexture(1, 0.82, 0.3, 0.16)
            b.over:Hide()
            b:SetScript("OnEnter", ns.Protect(function(btn) btn.over:Show() end))
            b:SetScript("OnLeave", ns.Protect(function(btn) btn.over:Hide() end))
            W.tabClicks[name] = b
        end
        b:SetScript("OnClick", ns.Protect(function()
            if D.tab ~= name and D.Tab(nil, name) then W:Refresh() end
        end))
        local width = Wide(tab[2]) + tab[3]                 -- (its shoulder button is part of it)
        b:ClearAllPoints()
        b:SetPoint("TOPRIGHT", frame.tabs, "TOPRIGHT", -after, 5)          -- (as tall as the words, and a little)
        b:SetPoint("BOTTOMRIGHT", frame.tabs, "BOTTOMRIGHT", -after, -5)
        b:SetWidth(width)
        b:Show()
        after = after + width + Wide(W.TabGap())
    end
end

-- A card's light: the picked one while the eye is on the row, a fainter one under the cursor
function W.Light(c)
    local picked = c.up and W.big
    if picked or (c.hover and c.held) then
        c.lit:SetAlpha(picked and 1 or 0.55)
        c.lit:Show()
    else
        c.lit:Hide()
    end
end

-- A card clicked. In your collection (your deck, the draft's cards) the left button puts it in and the right takes
-- it out, at once. In a match a click picks it and a second one plays (takes) it: nothing is played by a slip
function W:Click(slot, button)
    local i = (W.from or 0) + slot
    local kind, row = D.Row()
    if W.held or not row[i] then return end
    local right = button == "RightButton"
    if kind == "deck" or kind == "cards" then
        D.pick = i
        W.browseAt = Now()
        local choices, act = D.Choices(), nil
        if kind == "deck" and row[i].group == "draft" then kind = "cards" end
        if kind == "deck" then
            if right then act = choices.x else act = choices.a end
        elseif choices.x and right == (D.IsBrought(row[i].key) and true or false) then
            act = choices.x                                 -- (one action there and back)
        end
        if act then act[2]() end
    elseif right then
        return
    elseif D.pick == i then
        local choices = D.Choices()
        if (D.MyTurn() or D.MyPick()) and choices.a then choices.a[2]() end
    else
        D.pick = i
        W.browseAt = Now()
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
    if D.Resume() then ns.Say(L["Your practice match against the Target Dummy is as you left it."]) end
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
    "open or close Tinderbox, the card game: two players, each with a deck of ten to twenty cards and the cards they took in a draft, take turns to bring down the other's Stronghold. Play the Target Dummy, or open a table for your party or guild. You earn creature cards by defeating creatures, as your Field Guide counts them")
ns.RegisterCommand("duel", function() W:Toggle() end)    -- (its first name, still understood; not in the help)

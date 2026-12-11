-- ControllerCam HUD: the look every table game shares (ns.TableUI): the window and its title, the felt, the band of
-- chips or score above the foot, the line of buttons at the foot, the cards' sizes, the way a card is dealt and
-- turned over, the banner at the end of a hand or a match, and the game's own sounds.
--
-- THE RULE: the card duel, poker and Blackjack (and every table game to come) are drawn from here. Any change to
-- how one table game looks, moves or sounds is made here, so it lands on all of them at once. A window file only
-- says where its own things go and what they say; never its own colours, sizes, fonts, animations or sounds.
--
-- Animations are played by the window itself, every frame (no animation groups: the same on every client):
-- a card dealt drops in and fades up, a card turned over flashes, a banner fades in, holds and fades out.
-- Sounds are the game's own sound kits (nothing shipped), as sound effects at the game's volume for those, and
-- only while "Card games: sounds" is on (ns.db.cardSound).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors
local K = ns.Cards

local U = {}
ns.TableUI = U

U.WIDTH, U.HEIGHT = 760, 480            -- every table game's window
U.INSET = 14                             -- the felt and the bands, in from the window's edge
U.HEAD = 32                              -- the title band
U.FOOT = 26                              -- the band of buttons
U.BAND_Y = 34                            -- the chips or score, up from the foot of the window
U.GOLD = "|cffffd24d"
U.COLOURS = {
    back = { 0.04, 0.06, 0.08, 0.97 },
    head = { 0.08, 0.09, 0.11, 1 },
    foot = { 0.02, 0.03, 0.04, 1 },
    edge = { 0.95, 0.8, 0.4 },
    felt = { 0.05, 0.2, 0.12, 0.95 },
    title = { 1, 0.86, 0.45 },
    gold = { 1, 0.82, 0.3 },
    warn = { 1, 0.55, 0.4 },
    lost = { 0.85, 0.45, 0.4 },
}
-- Text sizes, by what the text is
U.TEXT = { title = 15, sub = 9, head = 12, body = 11, note = 9, small = 8, banner = 22 }
-- The cards of the deck: width, height, the rank's size
U.CARD = { large = { 60, 86, 17 }, board = { 52, 74, 15 }, small = { 26, 36, 9 } }
-- The duel's cards: width, height
U.PLAY = { large = { 100, 136 }, small = { 82, 112 } }

U.DEAL = 0.22                            -- seconds a card takes to come down
U.DEAL_DROP = 16                         -- from how far above
U.DEAL_STEP = 0.06                       -- one card after another
U.FLIP = 0.3                             -- the flash of a card turned over
U.BANNER_IN, U.BANNER_HOLD, U.BANNER_OUT = 0.2, 2.2, 0.6

-- The game's own sounds: for each moment the first of these kits the client has (by name in SOUNDKIT, else
-- its number). The same sound no sooner again than U.SOUND_GAP (a deal of five cards is one rustle, not five).
U.SOUNDS = {
    open = { "IG_SPELLBOOK_OPEN", 829 },
    close = { "IG_SPELLBOOK_CLOSE", 830 },
    deal = { "IG_ABILITY_PAGE_TURN", 836 },                 -- a card down on the felt
    chips = { "LOOT_WINDOW_COIN_SOUND", 120 },              -- a bet, a call, a raise
    turn = { "IG_CHARACTER_INFO_TAB", 841 },                -- your turn, at a party's table
    win = { "IG_QUEST_LIST_COMPLETE", 878 },
    lose = { "IG_QUEST_LOG_ABANDON_QUEST", 846 },
}
U.SOUND_GAP = 0.12

local function Now() return GetTime and GetTime() or 0 end

---------------------------------------------------------------------------
-- Sounds
---------------------------------------------------------------------------
U.heard = {}
function U.Sound(moment)
    if not (ns.db and ns.db.cardSound ~= false) or type(PlaySound) ~= "function" then return nil end
    local now = Now()
    if U.heard[moment] and now - U.heard[moment] < U.SOUND_GAP then return nil end
    for _, kit in ipairs(U.SOUNDS[moment] or {}) do
        local id = kit
        if type(kit) == "string" then id = type(SOUNDKIT) == "table" and SOUNDKIT[kit] or nil end
        if type(id) == "number" then
            local ok, willPlay = pcall(PlaySound, id, "SFX")
            if ok and willPlay ~= false then                -- (a client without that kit says false)
                U.heard[moment] = now
                return id
            end
        end
    end
    return nil
end

-- Something a window watches (whose turn, how a hand ended): true when it has changed since the last look,
-- and was seen before (a window opened on a hand already over does not cheer it again)
function U.Changed(W, key, value)
    W.seen = W.seen or {}
    local before, known = W.seen[key], W.seen[key] ~= nil
    if value == nil then value = false end
    W.seen[key] = value
    return known and before ~= value and value ~= false
end

---------------------------------------------------------------------------
-- Text
---------------------------------------------------------------------------
function U.Text(parent, kind, justify)
    local fs = ns.FontString(parent, U.TEXT[kind] or U.TEXT.body, justify or "LEFT")
    if kind == "sub" or kind == "note" or kind == "small" then fs:SetTextColor(unpack(C.muted)) end
    if kind == "title" then fs:SetTextColor(unpack(U.COLOURS.title)) end
    return fs
end

local function Line(frame, layer, a, b, wide, colour, alpha)
    local t = frame:CreateTexture(nil, layer)
    t:SetPoint(a[1], frame, a[2], a[3] or 0, a[4] or 0)
    t:SetPoint(b[1], frame, b[2], b[3] or 0, b[4] or 0)
    if wide.w then t:SetWidth(wide.w) else t:SetHeight(wide.h) end
    t:SetColorTexture(colour[1], colour[2], colour[3], alpha)
    return t
end

---------------------------------------------------------------------------
-- The window: its back and gold edge, the title band, the foot with the buttons' line, the band of chips or
-- score (frame.score.left, .right and .note above it) and the banner. U.Window(name, title, W, clock): clock
-- runs every half second while it is open (a turn's seconds).
---------------------------------------------------------------------------
function U.Window(name, title, W, clock)
    local frame = CreateFrame("Frame", name, UIParent)
    local col = U.COLOURS
    frame:SetSize(U.WIDTH, U.HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(unpack(col.back))
    frame.head = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.head:SetPoint("TOPLEFT", frame, "TOPLEFT")
    frame.head:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    frame.head:SetHeight(U.HEAD)
    frame.head:SetColorTexture(unpack(col.head))
    frame.foot = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.foot:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT")
    frame.foot:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
    frame.foot:SetHeight(U.FOOT)
    frame.foot:SetColorTexture(unpack(col.foot))
    -- the gold edge all round, and fainter under the title and over the foot
    Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT" }, { "TOPRIGHT", "TOPRIGHT" }, { h = 1 }, col.edge, 0.6)
    Line(frame, "BORDER", { "BOTTOMLEFT", "BOTTOMLEFT" }, { "BOTTOMRIGHT", "BOTTOMRIGHT" }, { h = 1 }, col.edge, 0.6)
    Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT" }, { "BOTTOMLEFT", "BOTTOMLEFT" }, { w = 1 }, col.edge, 0.6)
    Line(frame, "BORDER", { "TOPRIGHT", "TOPRIGHT" }, { "BOTTOMRIGHT", "BOTTOMRIGHT" }, { w = 1 }, col.edge, 0.6)
    Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT", 0, -U.HEAD }, { "TOPRIGHT", "TOPRIGHT", 0, -U.HEAD }, { h = 1 }, col.edge, 0.3)
    Line(frame, "BORDER", { "BOTTOMLEFT", "BOTTOMLEFT", 0, U.FOOT }, { "BOTTOMRIGHT", "BOTTOMRIGHT", 0, U.FOOT },
        { h = 1 }, col.edge, 0.3)

    frame.title = U.Text(frame, "title")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -9)
    frame.title:SetText(title)
    frame.sub = U.Text(frame, "sub")
    frame.sub:SetPoint("LEFT", frame.title, "RIGHT", 10, -1)
    frame.hint = U.Text(frame, "note")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", U.INSET, 8)

    local score = {}
    score.left = U.Text(frame, "head")
    score.left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", U.INSET + 4, U.BAND_Y)
    score.left:SetWidth(U.WIDTH / 2 - U.INSET)
    score.right = U.Text(frame, "head", "RIGHT")
    score.right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -U.INSET - 4, U.BAND_Y)
    score.right:SetWidth(U.WIDTH / 2 - U.INSET)
    score.note = U.Text(frame, "note", "RIGHT")
    score.note:SetPoint("BOTTOMRIGHT", score.right, "TOPRIGHT", 0, 4)
    score.note:SetWidth(U.WIDTH - 2 * U.INSET)
    frame.score = score

    frame.banner = U.Text(frame, "banner", "CENTER")
    frame.banner:SetWidth(U.WIDTH - 80)
    frame.banner:Hide()
    frame.bannerBack = frame:CreateTexture(nil, "ARTWORK")
    frame.bannerBack:SetPoint("LEFT", frame, "LEFT", U.INSET, 0)
    frame.bannerBack:SetPoint("RIGHT", frame, "RIGHT", -U.INSET, 0)
    frame.bannerBack:SetPoint("CENTER", frame.banner, "CENTER")
    frame.bannerBack:SetHeight(42)
    frame.bannerBack:SetColorTexture(0, 0, 0, 0.7)
    frame.bannerBack:Hide()

    frame.moving = {}                                     -- the cards dealt or turned over, still moving
    local wait = 0
    frame:SetScript("OnUpdate", ns.Protect(function(_, dt)
        dt = tonumber(dt) or 0
        U.Step(frame, dt)
        wait = wait - dt
        if wait > 0 then return end
        wait = 0.5
        if clock then clock() end
    end))
    W.frame = frame
    return frame
end

-- The felt the cards lie on, from top down to bottom (both measured from the window's top), with a faint gold edge
function U.Felt(frame, top, bottom)
    local col = U.COLOURS
    local f = frame:CreateTexture(nil, "BACKGROUND", nil, 2)
    f:SetPoint("TOPLEFT", frame, "TOPLEFT", U.INSET, -top)
    f:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -U.INSET, -top)
    f:SetHeight(bottom - top)
    f:SetColorTexture(unpack(col.felt))
    Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT", U.INSET, -top }, { "TOPRIGHT", "TOPRIGHT", -U.INSET, -top },
        { h = 1 }, col.edge, 0.25)
    Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT", U.INSET, -bottom }, { "TOPRIGHT", "TOPRIGHT", -U.INSET, -bottom },
        { h = 1 }, col.edge, 0.25)
    frame.felt = f
    return f
end

-- A panel on the felt (a seat): darker, with a gold line along its foot that lights while it is that seat's turn
function U.Panel(parent, w, h)
    local s = CreateFrame("Frame", nil, parent)
    s:SetSize(w, h)
    s.bg = s:CreateTexture(nil, "BACKGROUND")
    s.bg:SetAllPoints(s)
    s.bg:SetColorTexture(0.02, 0.08, 0.05, 0.9)
    s.turn = s:CreateTexture(nil, "BORDER")
    s.turn:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT")
    s.turn:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT")
    s.turn:SetHeight(3)
    s.turn:SetColorTexture(unpack(U.COLOURS.gold))
    s.turn:Hide()
    return s
end

---------------------------------------------------------------------------
-- The buttons: the d-pad and B bound while the window is open, A, X and Y only while they have a use
---------------------------------------------------------------------------
function U.Keys(W, name, keys, frame)
    W.keys = ns.PadKeys(name, keys, function(key) W:Pad(key) end, function() frame:Hide() end)
    W.act = {}
    for which, key in pairs(W.ACT) do
        W.act[which] = ns.PadKeys(name .. which:upper(), { key }, function(k) W:Pad(k) end)
    end
    frame:SetScript("OnHide", ns.Protect(function()
        W.keys:Set(false)
        for _, k in pairs(W.act) do k:Set(false) end
        U.Settle(frame)
    end))
end

-- The line at the foot: what each button does (hints, { key, words }), with A, X and Y bound by choices
function U.Hints(W, hints, choices)
    hints[#hints + 1] = { "PAD2", L["Close"] }
    ns.Hints(W.frame.hint, hints, W.Press)
    for which, k in pairs(W.act) do k:Set(choices[which] ~= nil) end
end

function U.Open(W)
    W.frame:Show()
    W.keys:Set(true)
    U.Sound("open")
end

function U.Close(W)
    local shown = W.frame and W.frame:IsShown()
    if W.frame then W.frame:Hide() end
    if W.keys then W.keys:Set(false) end
    for _, k in pairs(W.act or {}) do k:Set(false) end
    if shown then U.Sound("close") end
end

---------------------------------------------------------------------------
-- Cards: made in the shared sizes, placed (the place they rest at), lifted (a picked card stands up), dimmed
-- (a card that cannot be played), and painted: a card painted where there was none is dealt (it drops in and
-- fades up, after delay seconds), a card turned from its back to its face flashes.
---------------------------------------------------------------------------
function U.Card(parent, size)
    local s = U.CARD[size] or U.CARD.large
    return K.NewFace(parent, s[1], s[2], s[3])
end

function U.PlayCard(parent, size)
    local s = U.PLAY[size] or U.PLAY.large
    return K.NewPlayCard(parent, s[1], s[2])
end

local function Apply(c, drop)
    local b = c.base
    if not b then return end
    c:ClearAllPoints()
    c:SetPoint(b[1], b[2], b[3], b[4], b[5] + (c.lift or 0) + (drop or 0))
end

function U.Place(c, point, rel, relPoint, x, y)
    c.base = { point, rel, relPoint, x, y }
    Apply(c, c.move and c.move.drop or 0)
end

function U.Lift(c, dy)
    if c.lift == dy then return end
    c.lift = dy
    Apply(c, c.move and c.move.drop or 0)
end

function U.Dim(c, alpha)
    c.rest = alpha or 1
    if not c.move then c:SetAlpha(c.rest) end
end

local function Flash(c)
    if not c.flash then
        c.flash = c:CreateTexture(nil, "OVERLAY", nil, 7)
        c.flash:SetAllPoints(c)
        c.flash:SetColorTexture(1, 0.95, 0.75, 1)
        if c.flash.SetBlendMode then c.flash:SetBlendMode("ADD") end
    end
    c.flash:SetAlpha(0)
    c.flash:Show()
end

local function Moved(c, ident, delay)
    local was = c.was
    c.was = ident
    local frame = c.table
    if not (frame and frame:IsShown()) then return end
    if ident and not was then
        c.move = { kind = "deal", t = -(delay or 0), drop = U.DEAL_DROP }
        c:SetAlpha(0)
        Apply(c, U.DEAL_DROP)
        frame.moving[c] = true
        U.Sound("deal")
    elseif was == "back" and ident and ident ~= "back" then
        c.move = { kind = "flip", t = 0, drop = 0 }
        Flash(c)
        frame.moving[c] = true
        U.Sound("deal")
    end
end

-- frame: the window the card is on (for its animations); a card of the deck: its two letters, or its back
function U.Paint(frame, c, card, back, delay)
    c.table = frame
    K.Paint(c, card, back)
    Moved(c, (card and K.Valid(card) and card) or (back and "back") or nil, delay)
end

-- A card of the duel: info for its face (name, cost, text, icon, colour), or its back
function U.PaintPlay(frame, c, info, back, delay)
    c.table = frame
    K.PaintPlay(c, info, back)
    Moved(c, (info and ((info.name or "?") .. "/" .. tostring(info.cost))) or (back and "back") or nil, delay)
end

-- One frame of every card still moving, and of the banner
function U.Step(frame, dt)
    for c in pairs(frame.moving) do
        local m = c.move
        if not m then
            frame.moving[c] = nil
        else
            m.t = m.t + dt
            if m.kind == "deal" then
                local p = math.max(0, math.min(1, m.t / U.DEAL))
                local ease = 1 - (1 - p) * (1 - p)
                m.drop = U.DEAL_DROP * (1 - ease)
                c:SetAlpha((c.rest or 1) * ease)
                Apply(c, m.drop)
                if p >= 1 then c.move = nil; frame.moving[c] = nil end
            elseif m.kind == "flip" then
                local p = math.max(0, math.min(1, m.t / U.FLIP))
                if c.flash then c.flash:SetAlpha(0.65 * (1 - p)) end
                if p >= 1 then
                    if c.flash then c.flash:Hide() end
                    c.move = nil
                    frame.moving[c] = nil
                end
            end
        end
    end
    local b = frame.bannerAt
    if b then
        local t = Now() - b
        local a
        if t < U.BANNER_IN then a = t / U.BANNER_IN
        elseif t < U.BANNER_IN + U.BANNER_HOLD then a = 1
        else a = 1 - (t - U.BANNER_IN - U.BANNER_HOLD) / U.BANNER_OUT end
        if a <= 0 and t > U.BANNER_IN then                -- (faded out; not at its very start)
            frame.banner:Hide(); frame.bannerBack:Hide()
            frame.bannerAt = nil
        else
            frame.banner:SetAlpha(a); frame.bannerBack:SetAlpha(a)
        end
    end
end

-- Everything at rest at once (the window closed while cards were moving)
function U.Settle(frame)
    for c in pairs(frame.moving or {}) do
        c.move = nil
        if c.flash then c.flash:Hide() end
        c:SetAlpha(c.rest or 1)
        Apply(c, 0)
    end
    frame.moving = {}
end

-- The end of a hand or a match, across the felt: gold when it is yours, with the sound of a win or a loss
-- (good: true a win, false a loss, nil neither)
function U.Banner(frame, text, good, y)
    frame.banner:ClearAllPoints()
    frame.banner:SetPoint("CENTER", frame, "TOP", 0, -(y or U.HEIGHT / 2))
    local col = good == false and U.COLOURS.lost or U.COLOURS.gold
    frame.banner:SetTextColor(col[1], col[2], col[3])
    frame.banner:SetText(text)
    frame.banner:SetAlpha(0); frame.bannerBack:SetAlpha(0)
    frame.banner:Show(); frame.bannerBack:Show()
    frame.bannerAt = Now()
    if good == true then U.Sound("win") elseif good == false then U.Sound("lose") end
end

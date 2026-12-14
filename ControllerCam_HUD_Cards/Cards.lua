-- ControllerCam HUD: a deck of cards, Azeroth's, and the face every card game of the HUD draws (ns.Cards).
-- The four suits are four factions, in two colours as red and black are elsewhere: the Horde and the Goblins red,
-- the Alliance and the Scourge blue, each with its own mark (the Horde's and the Alliance's are the game's own
-- emblems). The same factions, colours and card face are meant for the trading card game to come: its cards will
-- be drawn on K.NewFace with their art and numbers, in their faction's colour; the card duel's cards are drawn on
-- K.NewPlayCard, which is where those cards go next.
-- A card of the deck is two letters: its rank (23456789TJQKA) and its suit (h a g s): "Ah" is the Ace of the
-- Horde. A deck is put in order from a key (Table.lua: T.Order), so every HUD at a table can check the deal.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local K = {}
ns.Cards = K

-- The module's own pictures (docs/make_tinderbox_art.py draws them; the dice and their cup, docs/make_dice_art.py)
K.MEDIA = "Interface\\AddOns\\ControllerCam_HUD_Cards\\Media\\"
K.ART = { face = K.MEDIA .. "card_face", frame = K.MEDIA .. "card_frame", back = K.MEDIA .. "card_back",
          gem = K.MEDIA .. "gem", leather = K.MEDIA .. "leather", wood = K.MEDIA .. "wood",
          slash = K.MEDIA .. "slash", burst = K.MEDIA .. "burst", hourglass = K.MEDIA .. "hourglass",
          felt = K.MEDIA .. "felt", cup = K.MEDIA .. "cup" }
for face = 1, 6 do K.ART["die" .. face] = K.MEDIA .. "die" .. face end

K.RANKS = "23456789TJQKA"
K.SUITS = { "h", "a", "g", "s" }
K.RED, K.BLUE = { 0.82, 0.16, 0.14 }, { 0.16, 0.38, 0.86 }
-- Each faction: its colour, and its mark (a texture, the part of it to show, its width to its height, a tint)
local MEDIA = [[Interface\AddOns\ControllerCam_HUD\Media\]]
K.FACTIONS = {
    h = { key = "horde", colour = K.RED, mark = [[Interface\TargetingFrame\UI-PVP-Horde]],
          coords = { 0.08, 0.58, 0.045, 0.545 }, wide = 1 },
    a = { key = "alliance", colour = K.BLUE, mark = [[Interface\TargetingFrame\UI-PVP-Alliance]],
          coords = { 0.07, 0.58, 0.06, 0.57 }, wide = 1 },
    g = { key = "goblin", colour = K.RED, mark = MEDIA .. "zeppelin_horde", wide = 2 },
    s = { key = "scourge", colour = K.BLUE, mark = MEDIA .. "skull", wide = 1, tint = K.BLUE },
}

function K.Card(i)
    local r, s = (i - 1) % 13 + 1, math.floor((i - 1) / 13) + 1
    return K.RANKS:sub(r, r) .. K.SUITS[s]
end

function K.Valid(card)
    return type(card) == "string" and #card == 2 and K.RANKS:find(card:sub(1, 1), 1, true) ~= nil
        and K.FACTIONS[card:sub(2, 2)] ~= nil
end

function K.Rank(card) return K.RANKS:find(card:sub(1, 1), 1, true) + 1 end   -- 2..14
function K.Suit(card) return card:sub(2, 2) end

-- A rank as it is printed on a card: 2..10, J, Q, K, A
function K.Label(rank)
    if type(rank) == "string" then rank = K.Rank(rank) end
    if rank == 10 then return "10" end
    return K.RANKS:sub(rank - 1, rank - 1)
end

-- Cards written together ("AfKl") taken apart; only real cards
function K.Split(text)
    local out = {}
    for card in (text or ""):gmatch("..") do
        if K.Valid(card) then out[#out + 1] = card end
    end
    return out
end

-- The 52 cards in the order the key makes
function K.Deck(key)
    local order, deck = ns.Table.Order(52, key), {}
    for i, n in ipairs(order) do deck[i] = K.Card(n) end
    return deck
end

---------------------------------------------------------------------------
-- The card face: parchment with rounded corners in a thin printed border (gilt on a Jack, Queen, King or Ace), its
-- rank in a corner in its faction's colour with the faction's mark under it, the mark large in the middle and
-- small again at the far corner; or its back, the deck's oxblood leather. A soft shadow lies under it on the cloth.
-- K.NewFace(parent, width, height, rank text size), then K.Paint(face, card) (or K.Paint(face, nil, true) for the
-- back, nil for none)
---------------------------------------------------------------------------
K.PRINT, K.GILT = { 0.34, 0.27, 0.2 }, { 0.86, 0.66, 0.3 }   -- a card's border: printed; a court card's
K.COURT = { J = true, Q = true, K = true, A = true }

function K.NewFace(parent, w, h, size)
    local c = CreateFrame("Frame", nil, parent)
    c:SetSize(w, h)
    c.shade = c:CreateTexture(nil, "BACKGROUND", nil, -1)  -- (its shadow on the cloth)
    c.shade:SetTexture(ns.media.soft)
    c.shade:SetVertexColor(0, 0, 0, 0.55)
    c.shade:SetPoint("TOPLEFT", c, "TOPLEFT", -3, 1)
    c.shade:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", 4, -4)
    c.face = c:CreateTexture(nil, "BACKGROUND")
    c.face:SetAllPoints(c)
    c.edge = c:CreateTexture(nil, "BORDER")                -- (the printed border)
    c.edge:SetAllPoints(c)
    c.edge:SetTexture(K.ART.frame)
    local inset = math.max(3, math.floor(w * 0.1))
    c.rank = ns.FontString(c, size, "LEFT")
    c.rank.plainInk = true                                 -- (printed: no outline, no shadow)
    ns.SetFontScale(c.rank, 1, "")
    if c.rank.SetShadowColor then c.rank:SetShadowColor(0, 0, 0, 0) end
    c.rank:SetPoint("TOPLEFT", c, "TOPLEFT", inset, -inset + 1)
    c.corner = c:CreateTexture(nil, "ARTWORK")             -- (the mark again, small, under the rank)
    c.corner:SetPoint("TOPLEFT", c.rank, "BOTTOMLEFT", 0, -1)
    c.mark = c:CreateTexture(nil, "ARTWORK")
    c.mark:SetPoint("CENTER", c, "CENTER", 0, -h * 0.08)
    c.foot = c:CreateTexture(nil, "ARTWORK")               -- (and at the far corner, on a card large enough)
    c.foot:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -inset, inset)
    c.w, c.h, c.size = w, h, size
    c:Hide()
    return c
end

local function Mark(t, f, width)
    t:SetTexture(f.mark)
    local x = f.coords or { 0, 1, 0, 1 }
    t:SetTexCoord(x[1], x[2], x[3], x[4])
    t:SetSize(width, width / (f.wide or 1))
    local tint = f.tint or { 1, 1, 1 }
    t:SetVertexColor(tint[1], tint[2], tint[3])
    t:Show()
end

function K.Paint(c, card, back)
    if card and K.Valid(card) then
        local f = K.FACTIONS[K.Suit(card)]
        local court = K.COURT[card:sub(1, 1)]
        local ace = card:sub(1, 1) == "A"
        c.face:SetTexture(K.ART.face)
        c.face:SetVertexColor(1, 1, 1, 1)
        local edge = court and K.GILT or K.PRINT
        c.edge:SetVertexColor(edge[1], edge[2], edge[3], court and 1 or 0.7)
        c.edge:Show()
        c.rank:SetText(K.Label(card))
        c.rank:SetTextColor(f.colour[1] * 0.85, f.colour[2] * 0.85, f.colour[3] * 0.85)
        Mark(c.mark, f, c.w * (f.wide > 1 and (ace and 0.84 or 0.76) or (ace and 0.66 or 0.54)))
        Mark(c.corner, f, c.size * (f.wide > 1 and 1.4 or 0.9))
        if c.w >= 40 then Mark(c.foot, f, c.size * (f.wide > 1 and 1.4 or 0.9)) else c.foot:Hide() end
        c.card = card
        c:Show()
    elseif back then
        c.face:SetTexture(K.ART.back)
        c.face:SetVertexColor(1, 1, 1, 1)
        c.edge:Hide()
        c.rank:SetText("")
        c.corner:Hide()
        c.foot:Hide()
        c.mark:Hide()
        c.card = nil
        c:Show()
    else
        c.card = nil
        c:Hide()
    end
end

---------------------------------------------------------------------------
-- Measuring text: a font string's height and width as the game gives them, or a guess where it cannot say (a
-- secret value, an old client, the tests)
---------------------------------------------------------------------------
local function Plain(v) return type(v) == "number" and not ns.IsSecret(v) and v or nil end

function K.Height(fs, guess)
    local get = fs and fs.GetStringHeight
    if type(get) == "function" then
        local ok, h = pcall(get, fs)
        h = ok and Plain(h)
        if h and h > 0 then return h end
    end
    return guess or 14
end

-- A font string at a new base size (the HUD's text size setting still applies on top)
function K.Size(fs, size)
    fs.baseSize = size
    fs.fontK = nil
    ns.SetFontScale(fs, 1, fs.fontFlags)
end

-- A font string used to measure and never shown: the width of the widest line of `text` in a font of `base` size, as it
-- would be drawn at the HUD's text size and none wrapped (the lines are the ones a "\n" makes), and the height of one line
function K.Measure(parent, text, base)
    local m = K.meas
    if not m then
        m = ns.FontString(parent, base, "LEFT")
        if m.SetWordWrap then m:SetWordWrap(false) end
        m:Hide()
        K.meas = m
    end
    K.Size(m, base)
    m:SetText(text or "")
    local wide = (text or "") ~= "" and Plain(m:GetStringWidth()) or 0
    m:SetText("Xg")
    return wide or 0, K.Height(m, base * 1.25)
end

-- The scale at which every line of `text` fits `width` whole, in a font of `base` size: 1 where they do already, down
-- to `least` (lower where the HUD's text size makes the words large: down to K.LEGIBLE pixels); nil where even that is
-- too wide (that text has to wrap, as a sentence does). The smallest scale it would take comes second
K.LEGIBLE = 9
function K.WholeLines(parent, text, base, width, least)
    local scale = ns.db and ns.db.textScale or 1
    least = math.min(least, math.max(0.5, K.LEGIBLE / (base * scale)))
    local wide = K.Measure(parent, text, base)
    if wide <= width then return 1, least end
    local k = math.floor(width / wide * 97) / 100         -- (a hair under: fonts are not drawn to the pixel)
    if k >= least then return k, least end
    return nil, least
end

---------------------------------------------------------------------------
-- The trading card face (Tinderbox, Duel.lua): parchment in a frame of the card's colour (its class's, its set's,
-- or grey), its cost on a blue stone at the corner, its name, its art (the game's own icon) in a dark bezel, and
-- under a rule what it does. K.NewPlayCard(parent, width, height), then
-- K.PaintPlay(card, { name, cost, text, icon, colour }) (or K.PaintPlay(card, nil, true) for its back, nil for
-- none). A card not earned yet is a mystery: K.PaintPlay(card, { mystery = true, goal, progress }) shows a dark
-- face with the goal that earns it, and nothing of the card itself.
-- The pictures are this module's own (Media: card_face, card_frame, card_back, gem; docs/make_tinderbox_art.py).
-- Everything on the face is sized from the card's width (K.SizePlayCard), and laid out top to bottom each time it
-- is painted: the name takes one line or two beside the cost (under it, across the card, where that is too narrow),
-- the art sits under it, and the words get the rest down to the bottom edge. Each line of the words is an effect and
-- stays whole ("+1 block", never "+1" over "block"): made smaller for that where it reads, and only a sentence too
-- long for it wraps. Words that do not fit the height are made smaller (to K.SHRINK of their size), then cut off
-- with "...": nothing is ever drawn past the card's edge.
---------------------------------------------------------------------------
K.GREY = { 0.62, 0.6, 0.56 }
K.INK, K.PALE = { 0.16, 0.1, 0.05 }, { 0.95, 0.82, 0.55 }
K.BRONZE = { 0.72, 0.52, 0.24 }                -- a mystery's frame
K.STONE = { 0.2, 0.46, 0.95 }                  -- the stone a cost is written on
K.FRAME = 0.06          -- the frame's width, as a share of the card's (as it is drawn in card_frame)
K.INSET = 0.035         -- room inside the frame, round what is written on the face (a share of the width too)
K.SHRINK = 0.72         -- the smallest the words are made to fit
K.SHADE = 5             -- how far a card's shadow reaches past it

function K.NewPlayCard(parent, w, h)
    local c = CreateFrame("Frame", nil, parent)
    c.shade = c:CreateTexture(nil, "BACKGROUND", nil, -1)  -- (the shadow it throws on the table)
    c.shade:SetTexture(ns.media.soft)
    c.shade:SetVertexColor(0, 0, 0, 0.55)
    c.face = c:CreateTexture(nil, "BACKGROUND", nil, 1)
    c.face:SetAllPoints(c)
    c.plate = c:CreateTexture(nil, "BORDER")               -- (the dark bezel round the art)
    c.plate:SetColorTexture(0.1, 0.07, 0.05, 1)
    c.art = c:CreateTexture(nil, "ARTWORK")
    c.art:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    c.rule = c:CreateTexture(nil, "ARTWORK")               -- (between the art and the words)
    c.rule:SetColorTexture(K.INK[1], K.INK[2], K.INK[3], 0.35)
    c.edge = c:CreateTexture(nil, "ARTWORK", nil, 2)       -- (the frame, in the card's colour)
    c.edge:SetAllPoints(c)
    c.gem = c:CreateTexture(nil, "OVERLAY")
    c.gem:SetTexture(K.ART.gem)
    c.gem:SetVertexColor(unpack(K.STONE))
    c.cost = ns.FontString(c, 12, "CENTER")
    c.cost:SetPoint("CENTER", c.gem, "CENTER", 0, 0)
    c.name = ns.FontString(c, 7.5, "LEFT")
    if c.name.SetWordWrap then c.name:SetWordWrap(true) end
    c.mark = ns.FontString(c, 30, "CENTER")              -- (the "?" of a card not earned yet)
    c.mark:SetPoint("CENTER", c.art, "CENTER", 0, 0)
    c.mark:SetTextColor(unpack(K.PALE))
    c.text = ns.FontString(c, 6.5, "CENTER")
    if c.text.SetWordWrap then c.text:SetWordWrap(true) end
    -- (ink on parchment: no outline, no shadow, or the words blur)
    for _, fs in ipairs({ c.name, c.text }) do
        fs.plainInk = true
        if fs.SetShadowColor then fs:SetShadowColor(0, 0, 0, 0) end
    end
    K.SizePlayCard(c, w, h)
    c:Hide()
    return c
end

function K.SizePlayCard(c, w, h)
    w, h = math.floor(w), math.floor(h)
    -- (the same size again changes nothing: its words keep the size they were fitted to, and are not fitted afresh
    -- each time the table is drawn, which made them flicker between two sizes)
    local scale = ns.db and ns.db.textScale or 1
    if c.w == w and c.h == h and c.sizedAt == scale then return end
    c.sizedAt = scale
    c.layKey = nil
    c:SetSize(w, h)
    c.w, c.h = w, h
    c.frameW = math.max(3, math.floor(w * K.FRAME + 0.5))
    c.pad = c.frameW + math.max(2, math.floor(w * K.INSET + 0.5))
    c.shade:ClearAllPoints()
    c.shade:SetPoint("TOPLEFT", c, "TOPLEFT", -K.SHADE, K.SHADE - 2)
    c.shade:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", K.SHADE + 2, -K.SHADE - 3)
    c.gemSize = math.floor(w * 0.22)
    c.gem:SetSize(c.gemSize, c.gemSize)
    c.gem:ClearAllPoints()
    c.gem:SetPoint("TOPLEFT", c, "TOPLEFT", math.floor(c.frameW * 0.35), -math.floor(c.frameW * 0.35))
    K.Size(c.cost, math.max(11, w * 0.115))
    K.Size(c.name, math.max(7.5, w * 0.07))
    K.Size(c.text, math.max(6.5, w * 0.06))
    K.Size(c.mark, math.max(22, w * 0.3))
    c.name:SetWidth(w - c.gemSize - c.pad - c.frameW - 4)
    c.text:SetWidth(w - c.pad * 2)
    c.artSize = math.floor(w * 0.44)
    c.art:SetSize(c.artSize, c.artSize)
    c.plate:ClearAllPoints()
    c.plate:SetPoint("TOPLEFT", c.art, "TOPLEFT", -2, 2)
    c.plate:SetPoint("BOTTOMRIGHT", c.art, "BOTTOMRIGHT", 2, -2)
    c.rule:SetSize(w - c.pad * 2 - 6, 1)
    if c.info or c.back then K.ArrangePlay(c) end
end

-- The face laid out, top to bottom, for what is written on it now
function K.ArrangePlay(c)
    local w, h = c.w, c.h
    -- laid out once for what is on it: the same card, size, words and ink again is left as it is
    local key = table.concat({ w or 0, h or 0, c.name:GetText() or "", c.text:GetText() or "",
        ns.db and ns.db.textScale or 1, tostring(c.text.fontFlags), c.back and "b" or "f" }, "\031")
    if c.layKey == key then return end
    c.layKey = key
    local top = c.frameW + 2
    local gemEdge = math.floor(c.frameW * 0.35)
    local _, line = K.Measure(c, "", c.name.baseSize)
    -- a name takes one line or two beside the cost, made smaller before it takes a third; where even that is too
    -- little (a long name, a narrow card, large text), it goes under the cost, across the card
    local function Fits()
        local nk = 1
        ns.SetFontScale(c.name, nk, c.name.fontFlags)
        while K.Height(c.name, 0) > line * 2.05 and nk > K.SHRINK do
            nk = nk - 0.07
            ns.SetFontScale(c.name, nk, c.name.fontFlags)
        end
        return K.Height(c.name, 0) <= line * 2.05
    end
    local nameX, nameY = gemEdge + c.gemSize + 4, top
    if c.name.SetMaxLines then pcall(c.name.SetMaxLines, c.name, 0) end
    c.name:SetWidth(w - c.gemSize - c.pad - c.frameW - 4)
    if not Fits() then
        nameX, nameY = c.pad, gemEdge + c.gemSize + 2
        c.name:SetWidth(w - c.pad * 2)
        if not Fits() and c.name.SetMaxLines then pcall(c.name.SetMaxLines, c.name, 2) end   -- (two at most)
    end
    local nameH = math.min(K.Height(c.name, 12), line * 2.05)
    c.name:ClearAllPoints()
    c.name:SetPoint("TOPLEFT", c, "TOPLEFT", nameX, -nameY)
    local artTop = math.max(nameY + nameH, gemEdge + c.gemSize) + 5
    c.art:ClearAllPoints()
    c.art:SetPoint("TOP", c, "TOP", 0, -artTop)
    local ruleTop = artTop + c.artSize + 6
    c.rule:ClearAllPoints()
    c.rule:SetPoint("TOP", c, "TOP", 0, -ruleTop)
    local textTop = ruleTop + 5
    local room = h - textTop - c.pad
    -- a card too small for its words (one played, in a full field) is its name, its cost and its picture
    c.small = room < c.text.baseSize * K.SHRINK * 1.25 * 2
    c.text:SetAlpha(c.small and 0 or 1)
    c.rule:SetAlpha(c.small and 0 or 1)
    if c.small then return end
    c.text:ClearAllPoints()
    c.text:SetPoint("TOP", c, "TOP", 0, -textTop)
    if c.text.SetMaxLines then pcall(c.text.SetMaxLines, c.text, 0) end
    c.text:SetHeight(0)
    -- (an effect is a line of its own: "+1 block" stays whole, a little smaller where that is needed; only a sentence
    -- too long for that wraps)
    local k = K.WholeLines(c, c.text:GetText() or "", c.text.baseSize, c.w - c.pad * 2, K.SHRINK) or 1
    ns.SetFontScale(c.text, k, c.text.fontFlags)
    while K.Height(c.text, 0) > room and k > K.SHRINK do  -- (smaller words, while they still overflow)
        k = k - 0.07
        ns.SetFontScale(c.text, k, c.text.fontFlags)
    end
    if K.Height(c.text, 0) > room then                   -- (still too long: cut to the lines that fit)
        local _, one = K.Measure(c, "", c.text.baseSize * k)
        local line = one
        local lines = math.max(1, math.floor(room / line))
        if c.text.SetMaxLines then pcall(c.text.SetMaxLines, c.text, lines) end
        c.text:SetHeight(lines * line)
    end
end

-- Ink for the face's words (dark on parchment), or pale words on a dark face, with the outline those need
local function Words(c, pale)
    local flags = pale and "OUTLINE" or ""
    for _, fs in ipairs({ c.name, c.text }) do
        fs.plainInk = not pale
        ns.SetFontScale(fs, fs.fontK or 1, flags)
        local col = pale and K.PALE or K.INK
        fs:SetTextColor(col[1], col[2], col[3])
    end
end

function K.PaintPlay(c, info, back)
    c.back = nil
    if info and info.mystery then
        c.face:SetTexture(K.ART.face)
        c.face:SetVertexColor(0.24, 0.17, 0.13)
        c.edge:SetTexture(K.ART.frame)
        c.edge:SetVertexColor(unpack(K.BRONZE))
        c.edge:Show()
        c.gem:Hide()
        c.cost:SetText("")
        c.name:SetText("")
        c.plate:Hide()
        c.rule:Hide()
        c.art:SetTexture(ns.media.runes)
        c.art:SetVertexColor(0.5, 0.36, 0.18)
        c.art:Show()
        c.mark:SetText("?")
        Words(c, true)
        c.text:SetText(info.progress and (info.goal .. "\n" .. info.progress) or (info.goal or ""))
        c.info = info
        K.ArrangePlay(c)
        c:Show()
    elseif info then
        local col = info.colour or K.GREY
        c.face:SetTexture(K.ART.face)
        c.face:SetVertexColor(1, 1, 1)
        c.edge:SetTexture(K.ART.frame)
        c.edge:SetVertexColor(col[1], col[2], col[3])
        c.edge:Show()
        c.gem:Show()
        c.cost:SetText(tostring(info.cost or 0))
        c.name:SetText(info.name or "")
        c.plate:Show()
        c.rule:Show()
        c.art:SetTexture(info.icon)
        c.art:SetVertexColor(1, 1, 1)
        c.art:Show()
        c.mark:SetText("")
        Words(c, false)
        c.text:SetText(info.text or "")
        c.info = info
        K.ArrangePlay(c)
        c:Show()
    elseif back then
        c.face:SetTexture(K.ART.back)
        c.face:SetVertexColor(1, 1, 1)
        c.edge:Hide()
        c.gem:Hide()
        c.plate:Hide()
        c.rule:Hide()
        c.art:Hide()
        c.cost:SetText("")
        c.name:SetText("")
        c.text:SetText("")
        c.mark:SetText("")
        c.info, c.back = nil, true
        c:Show()
    else
        c.info = nil
        c:Hide()
    end
end

---------------------------------------------------------------------------
-- Hands: the best five of the cards given (two in hand and up to five on the table)
-- A hand is { kind, ranks... }: kind 9 straight flush down to 1 high card, then the ranks that decide between
-- two of a kind, highest first. K.Score makes it one number: higher wins.
---------------------------------------------------------------------------
local function StraightHigh(present)
    local p = {}
    for r in pairs(present) do p[r] = true end
    if p[14] then p[1] = true end                         -- (the Ace counts low too: A-2-3-4-5)
    for hi = 14, 5, -1 do
        local run = true
        for r = hi - 4, hi do
            if not p[r] then run = false; break end
        end
        if run then return hi end
    end
end

function K.Best(cards)
    local count, bySuit = {}, {}
    for _, c in ipairs(cards) do
        local r, s = K.Rank(c), K.Suit(c)
        count[r] = (count[r] or 0) + 1
        bySuit[s] = bySuit[s] or {}
        table.insert(bySuit[s], r)
    end
    local flush
    for _, ranks in pairs(bySuit) do
        if #ranks >= 5 then flush = ranks end
    end
    if flush then
        local present = {}
        for _, r in ipairs(flush) do present[r] = true end
        local hi = StraightHigh(present)
        if hi then return { 9, hi } end
    end
    local quads, trips, pairs2 = {}, {}, {}
    for r = 14, 2, -1 do
        local n = count[r]
        if n == 4 then quads[#quads + 1] = r
        elseif n == 3 then trips[#trips + 1] = r
        elseif n == 2 then pairs2[#pairs2 + 1] = r end
    end
    local function Rest(skip, n)
        local out = {}
        for r = 14, 2, -1 do
            if count[r] and not skip[r] then
                out[#out + 1] = r
                if #out == n then break end
            end
        end
        for i = #out + 1, n do out[i] = 0 end
        return out
    end
    if quads[1] then return { 8, quads[1], Rest({ [quads[1]] = true }, 1)[1] } end
    if trips[1] and (trips[2] or pairs2[1]) then return { 7, trips[1], math.max(trips[2] or 0, pairs2[1] or 0) } end
    if flush then
        table.sort(flush, function(a, b) return a > b end)
        return { 6, flush[1], flush[2], flush[3], flush[4], flush[5] }
    end
    local hi = StraightHigh(count)
    if hi then return { 5, hi } end
    if trips[1] then
        local k = Rest({ [trips[1]] = true }, 2)
        return { 4, trips[1], k[1], k[2] }
    end
    if pairs2[2] then return { 3, pairs2[1], pairs2[2], Rest({ [pairs2[1]] = true, [pairs2[2]] = true }, 1)[1] } end
    if pairs2[1] then
        local k = Rest({ [pairs2[1]] = true }, 3)
        return { 2, pairs2[1], k[1], k[2], k[3] }
    end
    local k = Rest({}, 5)
    return { 1, k[1], k[2], k[3], k[4], k[5] }
end

function K.Score(hand)
    local v = 0
    for i = 1, 6 do v = v * 15 + (hand[i] or 0) end
    return v
end

-- A hand in words: "Two pair: K and 7"
function K.Name(hand)
    local kind, a, b = hand[1], K.Label(hand[2] or 2), K.Label(hand[3] or 2)
    if kind == 9 then
        if hand[2] == 14 then return L["Royal flush"] end
        return L["Straight flush to %s"]:format(a)
    elseif kind == 8 then return L["Four of a kind: %s"]:format(a)
    elseif kind == 7 then return L["Full house: %s over %s"]:format(a, b)
    elseif kind == 6 then return L["Flush to %s"]:format(a)
    elseif kind == 5 then return L["Straight to %s"]:format(a)
    elseif kind == 4 then return L["Three of a kind: %s"]:format(a)
    elseif kind == 3 then return L["Two pair: %s and %s"]:format(a, b)
    elseif kind == 2 then return L["Pair: %s"]:format(a)
    end
    return L["High card: %s"]:format(a)
end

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
-- The card face: a light card, its rank in a corner in its faction's colour, the faction's mark in the middle;
-- or its back. K.NewFace(parent, width, height, rank text size), then K.Paint(face, card) (or K.Paint(face, nil,
-- true) for the back, nil for none)
---------------------------------------------------------------------------
function K.NewFace(parent, w, h, size)
    local c = CreateFrame("Frame", nil, parent)
    c:SetSize(w, h)
    c.face = c:CreateTexture(nil, "BACKGROUND")
    c.face:SetAllPoints(c)
    c.rank = ns.FontString(c, size, "LEFT")
    c.rank:SetPoint("TOPLEFT", c, "TOPLEFT", 4, -3)
    c.corner = c:CreateTexture(nil, "ARTWORK")             -- (the mark again, small, under the rank)
    c.corner:SetPoint("TOPLEFT", c.rank, "BOTTOMLEFT", 0, -1)
    c.mark = c:CreateTexture(nil, "ARTWORK")
    c.mark:SetPoint("CENTER", c, "CENTER", 0, -h * 0.1)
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
        c.face:SetColorTexture(0.96, 0.93, 0.86, 1)
        c.rank:SetText(K.Label(card))
        c.rank:SetTextColor(f.colour[1], f.colour[2], f.colour[3])
        Mark(c.mark, f, c.w * (f.wide > 1 and 0.78 or 0.56))
        Mark(c.corner, f, c.size * (f.wide > 1 and 1.4 or 0.9))
        c.card = card
        c:Show()
    elseif back then
        c.face:SetColorTexture(0.28, 0.1, 0.08, 1)
        c.rank:SetText("")
        c.corner:Hide()
        c.mark:SetTexture(ns.media.runes)
        c.mark:SetTexCoord(0, 1, 0, 1)
        c.mark:SetSize(c.w * 0.6, c.w * 0.6)
        c.mark:SetVertexColor(0.86, 0.66, 0.3)
        c.mark:Show()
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

---------------------------------------------------------------------------
-- The trading card face (the card duel, Duel.lua): a frame in the card's colour (its class's, or grey), its cost
-- in the corner, its name, its art (the game's own icon) and what it does. K.NewPlayCard(parent, width, height),
-- then K.PaintPlay(card, { name, cost, text, icon, colour }) (or K.PaintPlay(card, nil, true) for its back, nil
-- for none). A card not earned yet is a mystery: K.PaintPlay(card, { mystery = true, goal, progress }) shows its
-- back with the goal that earns it, and nothing of the card itself.
-- Everything on the face is sized from the card's width (K.SizePlayCard), and laid out top to bottom each time it
-- is painted: the name takes one line or two, the art sits under it, and the words get the rest down to the
-- bottom edge. Words that do not fit there are made smaller (to K.SHRINK of their size), then cut off with "...":
-- nothing is ever drawn past the card's edge.
---------------------------------------------------------------------------
K.GREY = { 0.55, 0.52, 0.46 }
K.INK, K.PALE = { 0.16, 0.1, 0.05 }, { 0.95, 0.82, 0.55 }
K.EDGE = 3              -- the coloured frame round the face
K.INSET = 6             -- room inside the face, round what is written on it
K.SHRINK = 0.72         -- the smallest the words are made to fit

function K.NewPlayCard(parent, w, h)
    local c = CreateFrame("Frame", nil, parent)
    c.edge = c:CreateTexture(nil, "BACKGROUND")
    c.edge:SetAllPoints(c)
    c.face = c:CreateTexture(nil, "BORDER")
    c.face:SetPoint("TOPLEFT", c, "TOPLEFT", K.EDGE, -K.EDGE)
    c.face:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -K.EDGE, K.EDGE)
    c.gem = c:CreateTexture(nil, "ARTWORK")
    c.gem:SetColorTexture(0.12, 0.28, 0.62, 1)
    c.cost = ns.FontString(c, 12, "CENTER")
    c.cost:SetPoint("CENTER", c.gem, "CENTER", 0, 0)
    c.name = ns.FontString(c, 9, "LEFT")
    if c.name.SetWordWrap then c.name:SetWordWrap(true) end
    c.art = c:CreateTexture(nil, "ARTWORK")
    c.art:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    c.mark = ns.FontString(c, 30, "CENTER")              -- (the "?" of a card not earned yet)
    c.mark:SetPoint("CENTER", c.art, "CENTER", 0, 0)
    c.mark:SetTextColor(unpack(K.PALE))
    c.text = ns.FontString(c, 8, "CENTER")
    if c.text.SetWordWrap then c.text:SetWordWrap(true) end
    K.SizePlayCard(c, w, h)
    c:Hide()
    return c
end

function K.SizePlayCard(c, w, h)
    w, h = math.floor(w), math.floor(h)
    c:SetSize(w, h)
    c.w, c.h = w, h
    c.gemSize = math.floor(w * 0.17)
    c.gem:SetSize(c.gemSize, c.gemSize)
    c.gem:ClearAllPoints()
    c.gem:SetPoint("TOPLEFT", c, "TOPLEFT", K.EDGE + 2, -(K.EDGE + 2))
    K.Size(c.cost, math.max(11, w * 0.11))
    K.Size(c.name, math.max(9, w * 0.085))
    K.Size(c.text, math.max(8, w * 0.075))
    K.Size(c.mark, math.max(22, w * 0.3))
    c.name:SetWidth(w - c.gemSize - K.EDGE * 2 - 8)
    c.text:SetWidth(w - (K.EDGE + K.INSET) * 2)
    c.artSize = math.floor(w * 0.46)
    c.art:SetSize(c.artSize, c.artSize)
    if c.info or c.back then K.ArrangePlay(c) end
end

-- The face laid out, top to bottom, for what is written on it now
function K.ArrangePlay(c)
    local w, h = c.w, c.h
    local top = K.EDGE + 2
    local nameH = math.min(K.Height(c.name, 12), c.name.baseSize * 2.6)
    c.name:ClearAllPoints()
    c.name:SetPoint("TOPLEFT", c, "TOPLEFT", top + c.gemSize + 4, -top)
    local artTop = top + math.max(c.gemSize, nameH) + 4
    c.art:ClearAllPoints()
    c.art:SetPoint("TOP", c, "TOP", 0, -artTop)
    local textTop = artTop + c.artSize + 5
    local room = h - textTop - K.EDGE - K.INSET
    c.text:ClearAllPoints()
    c.text:SetPoint("TOP", c, "TOP", 0, -textTop)
    if c.text.SetMaxLines then pcall(c.text.SetMaxLines, c.text, 0) end
    c.text:SetHeight(0)
    local k = 1
    ns.SetFontScale(c.text, k, c.text.fontFlags)
    while K.Height(c.text, 0) > room and k > K.SHRINK do  -- (smaller words, while they still overflow)
        k = k - 0.07
        ns.SetFontScale(c.text, k, c.text.fontFlags)
    end
    if K.Height(c.text, 0) > room then                   -- (still too long: cut to the lines that fit)
        local line = c.text.baseSize * k * 1.25
        local lines = math.max(1, math.floor(room / line))
        if c.text.SetMaxLines then pcall(c.text.SetMaxLines, c.text, lines) end
        c.text:SetHeight(lines * line)
    end
end

function K.PaintPlay(c, info, back)
    c.back = nil
    if info and info.mystery then
        c.edge:SetColorTexture(0.55, 0.4, 0.18, 1)
        c.face:SetColorTexture(0.2, 0.09, 0.07, 1)
        c.gem:Hide()
        c.cost:SetText("")
        c.name:SetText("")
        c.art:SetTexture(ns.media.runes)
        c.art:SetVertexColor(0.5, 0.36, 0.18)
        c.art:Show()
        c.mark:SetText("?")
        c.text:SetTextColor(unpack(K.PALE))
        c.text:SetText(info.progress and (info.goal .. "\n" .. info.progress) or (info.goal or ""))
        c.info = info
        K.ArrangePlay(c)
        c:Show()
    elseif info then
        local col = info.colour or K.GREY
        c.edge:SetColorTexture(col[1], col[2], col[3], 1)
        c.face:SetColorTexture(0.96, 0.93, 0.86, 1)
        c.gem:Show()
        c.cost:SetText(tostring(info.cost or 0))
        c.name:SetTextColor(unpack(K.INK))
        c.name:SetText(info.name or "")
        c.art:SetTexture(info.icon)
        c.art:SetVertexColor(1, 1, 1)
        c.art:Show()
        c.mark:SetText("")
        c.text:SetTextColor(unpack(K.INK))
        c.text:SetText(info.text or "")
        c.info = info
        K.ArrangePlay(c)
        c:Show()
    elseif back then
        c.edge:SetColorTexture(0.55, 0.4, 0.18, 1)
        c.face:SetColorTexture(0.28, 0.1, 0.08, 1)
        c.gem:Hide()
        c.cost:SetText("")
        c.name:SetText("")
        c.text:SetText("")
        c.mark:SetText("")
        c.art:SetTexture(ns.media.runes)
        c.art:SetVertexColor(0.86, 0.66, 0.3)
        c.art:Show()
        c.info, c.back = nil, true
        K.ArrangePlay(c)
        c:Show()
    else
        c.info = nil
        c:Hide()
    end
end

---------------------------------------------------------------------------
-- The window every table game of the HUD opens in: three bands, top to bottom, with room round each.
--   header: the game's name, large, and beside it a short line (whose table, which match); a gold rule under it
--   body:   the game's own; frame.body is the space between the two rules, less K.GAP each side. A game lays
--           everything out inside it (frame.bodyW, frame.bodyH), and nothing it draws reaches past it
--   footer: a gold rule, then the line of what the buttons do. The footer grows with that line (a second row of
--           words to click, larger text), and the body ends above it: a game's cards never run into it
-- K.PAD: room inside the window's edge; K.GAP: room between bands, and between things stacked in a body.
-- The window takes the screen, less K.EDGE at each edge, but never the game's chat: it goes beside or above the chat
-- window (its tabs and the box you type in too), whichever leaves it more room. Never less than K.MIN (on a small
-- screen it then covers the chat) nor more than K.MAX.
-- K.NewWindow(name, title) builds it; K.FitWindow(frame) sizes it to the screen (when it opens); K.Footer(frame)
-- after the hint line is written (ns.Hints), which also says the body's size.
---------------------------------------------------------------------------
K.PAD, K.GAP = 22, 12
K.EDGE = 12
K.MIN, K.MAX = { w = 760, h = 520 }, { w = 1800, h = 1100 }
K.GOLD = { 0.95, 0.8, 0.4 }

local function Rule(frame)
    local t = frame:CreateTexture(nil, "BORDER")
    t:SetHeight(1)
    t:SetColorTexture(K.GOLD[1], K.GOLD[2], K.GOLD[3], 0.55)
    return t
end

function K.NewWindow(name, title)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(0.04, 0.05, 0.07, 0.96)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" } }) do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], frame, side[1])
        t:SetPoint(side[2], frame, side[2])
        t:SetHeight(1)
        t:SetColorTexture(K.GOLD[1], K.GOLD[2], K.GOLD[3], 0.6)
    end
    frame.title = ns.FontString(frame, 20, "LEFT")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", K.PAD, -K.PAD * 0.7)
    frame.title:SetTextColor(1, 0.82, 0.3)
    frame.title:SetText(title or "")
    frame.sub = ns.FontString(frame, 11, "LEFT")
    frame.sub:SetPoint("BOTTOMLEFT", frame.title, "BOTTOMRIGHT", 14, 2)
    frame.sub:SetTextColor(unpack(ns.colors.muted))
    frame.headRule = Rule(frame)
    frame.footRule = Rule(frame)
    frame.hint = ns.FontString(frame, 11, "LEFT")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", K.PAD, K.PAD * 0.6)
    frame.hint:SetTextColor(unpack(ns.colors.muted))
    frame.body = CreateFrame("Frame", nil, frame)
    frame.body:SetPoint("TOPLEFT", frame.headRule, "BOTTOMLEFT", 0, -K.GAP)
    frame.body:SetPoint("BOTTOMRIGHT", frame.footRule, "TOPRIGHT", 0, K.GAP)
    K.FitWindow(frame)
    return frame
end

-- Where the game's chat is, in the screen's units: left, bottom, right, top of the chat window with its tabs above
-- it and the box you type in; nil when it is hidden or cannot be read
local CHAT_TABS = 26
function K.ChatRect()
    local chat = DEFAULT_CHAT_FRAME or ChatFrame1
    if not (chat and chat.IsShown and chat:IsShown()) then return nil end
    local l, b, r, t
    local function Add(f, above)
        if not (f and f.GetLeft) then return end
        local ok, fl, fb, fr, ft = pcall(function() return f:GetLeft(), f:GetBottom(), f:GetRight(), f:GetTop() end)
        if not ok then return end
        fl, fb, fr, ft = Plain(fl), Plain(fb), Plain(fr), Plain(ft)
        if not (fl and fb and fr and ft) then return end
        local okS, s = pcall(function() return f:GetEffectiveScale() / UIParent:GetEffectiveScale() end)
        s = okS and Plain(s) or 1
        fl, fb, fr, ft = fl * s, fb * s, fr * s, (ft + (above or 0)) * s
        l, b = l and math.min(l, fl) or fl, b and math.min(b, fb) or fb
        r, t = r and math.max(r, fr) or fr, t and math.max(t, ft) or ft
    end
    Add(chat, CHAT_TABS)
    Add(chat.editBox or _G.ChatFrame1EditBox)
    if not l then return nil end
    return l, b, r, t
end

function K.FitWindow(frame)
    local okW, sw = pcall(UIParent.GetWidth, UIParent)
    local okH, sh = pcall(UIParent.GetHeight, UIParent)
    sw = okW and Plain(sw) or 1366
    sh = okH and Plain(sh) or 768
    local E = K.EDGE
    local room = { E, E, sw - E, sh - E }               -- (left, bottom, right, top: where the window may go)
    local cl, cb, cr, ct = K.ChatRect()
    if cl then                                          -- (beside the chat, or above or below it: the most room)
        local best, most = nil, 0
        for _, r in ipairs({ { cr + E, E, sw - E, sh - E }, { E, E, cl - E, sh - E },
                             { E, ct + E, sw - E, sh - E }, { E, E, sw - E, cb - E } }) do
            local w, h = r[3] - r[1], r[4] - r[2]
            local area = math.min(w, K.MAX.w) * math.min(h, K.MAX.h)
            if w >= K.MIN.w and h >= K.MIN.h and area > most then best, most = r, area end
        end
        room = best or room                             -- (no room beside it: over it, as before)
    end
    local w = math.floor(math.max(K.MIN.w, math.min(K.MAX.w, room[3] - room[1])))
    local h = math.floor(math.max(K.MIN.h, math.min(K.MAX.h, room[4] - room[2])))
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", math.floor((room[1] + room[3]) / 2),
        math.floor((room[2] + room[4]) / 2))
    frame:SetSize(w, h)
    frame.w, frame.h = w, h
    frame.headH = K.PAD * 0.7 + K.Height(frame.title, 22) + 10
    frame.headRule:ClearAllPoints()
    frame.headRule:SetPoint("TOPLEFT", frame, "TOPLEFT", K.PAD, -frame.headH)
    frame.headRule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -K.PAD, -frame.headH)
    frame.hint:SetWidth(w - K.PAD * 2)
    K.Footer(frame)
    return w, h
end

-- The footer, as tall as its hint line is now (call it after ns.Hints); the body's size follows from it
function K.Footer(frame)
    local hint = frame.hint
    local lineH = K.Height(hint, 14)
    local rows = 1
    for _, chip in ipairs(hint.hintChips or {}) do       -- (with the mouse: the rows of words to click)
        if chip:IsShown() and chip.row then rows = math.max(rows, chip.row + 1) end
    end
    local hintH = math.max(lineH, rows * 14)
    frame.footH = K.PAD * 0.6 + hintH + 10
    frame.footRule:ClearAllPoints()
    frame.footRule:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", K.PAD, frame.footH)
    frame.footRule:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -K.PAD, frame.footH)
    frame.bodyW = frame.w - K.PAD * 2
    frame.bodyH = frame.h - frame.headH - frame.footH - K.GAP * 2
    return frame.bodyW, frame.bodyH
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

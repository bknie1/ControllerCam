-- ControllerCam HUD: what the HUD adds to tooltips, beside them.
-- Tooltips are the game's: where it puts them and how they look (with the HUD's look on, the dark glass of
-- the rest of the HUD). Tooltips followed your cursor once, with a see-through background; that is gone.
--
-- The game's tooltips are only looked at here, never filled and never added to. A line an addon adds to one of
-- the game's tooltips is a piece of that tooltip made by the addon, and so is everything the tooltip's own
-- scripts write while an addon is the one showing or hiding it. The game stops trusting what it does after
-- reading such a piece, and it reads tooltips while the controller's cursor moves: seen here as the gamepad
-- bars refusing their own buttons after a visit to a vendor, until a reload. So: our lines for an item hang
-- under its tooltip on a panel of our own (T.Annex), and our own windows explain themselves in a tooltip of
-- our own (T.Own). The panel wears the tooltip's colours and is joined to it, as wide as it is, so the two read as
-- one: its own last part, under a faint line.

local ADDON, ns = ...

local T = {}
ns.Tooltip = T

---------------------------------------------------------------------------
-- Our lines for what a tooltip shows, on a panel of our own under it
---------------------------------------------------------------------------
T.annex = setmetatable({}, { __mode = "k" })
T.ROW, T.FONT = 15, 11         -- a line, and its text: a little larger than it was (it was hard to read)
T.GAP = 6                      -- a line with nothing in it: a small gap between the parts, not a whole line

local function Title(tooltip)
    local ok, text = pcall(function()
        local name = tooltip.GetName and tooltip:GetName()
        local fs = type(name) == "string" and _G[name .. "TextLeft1"]
        return fs and fs.GetText and fs:GetText() or nil
    end)
    if ok and type(text) == "string" and not ns.IsSecret(text) then return text end
end

-- Which way the panel grows when it is wider than the tooltip: away from what the tooltip is about. The game
-- puts an item's tooltip beside the item; grown toward it, the panel covered the item itself.
local function Away(tooltip)
    local ok, side = pcall(function()
        local owner = tooltip:GetOwner()
        local ox = owner and owner.GetCenter and owner:GetCenter()
        local tx = tooltip:GetCenter()
        if type(ox) == "number" and type(tx) == "number" and not ns.IsSecret(ox) and not ns.IsSecret(tx) then
            return ox > tx and "LEFT" or "RIGHT"                -- the owner on the right: grow to the left
        end
        local w = UIParent and UIParent:GetWidth()
        if type(tx) == "number" and type(w) == "number" and not ns.IsSecret(tx) then
            return tx > w / 2 and "LEFT" or "RIGHT"            -- else away from the edge it is near
        end
    end)
    return (ok and side) or "RIGHT"
end
T.Away = Away

-- Where it goes is looked at for a moment while the tooltip settles, then kept until the tooltip shows something
-- else: looked at all the time, a tooltip near the bottom of the screen (the game keeps those on the screen)
-- had it flip between under and over, over and over.
T.SETTLE = 0.3
T.MOVED_ON = 0.3               -- the tooltip about something else for this long: the panel goes
-- Under the tooltip. With no room under it (a tooltip in a corner): right of it, unless what it is about is on
-- that side or the screen ends there; then over it.
local function Spot(a, tooltip, side)
    local function Number(what, frame)
        local ok, v = pcall(function() return frame[what](frame) end)
        if ok and type(v) == "number" and not ns.IsSecret(v) then return v end
    end
    local bottom = Number("GetBottom", tooltip)
    if not bottom or bottom >= a.frame:GetHeight() + 6 then return "below" end
    local right, w = Number("GetRight", tooltip), UIParent and Number("GetWidth", UIParent)
    if side == "RIGHT" and right and w and w - right >= (a.wide or 0) + 4 then return "right" end
    return "over"
end

-- The tooltip's own colours, for the panel to wear: its glass and its edge (the HUD's look: the colour of the
-- item's quality; the game's look: its frame's), or ours when the game does not say
local function Colours(tooltip)
    local S = ns.Skin
    local glass, edge = (S and S.GLASS) or { 0.03, 0.04, 0.07, 0.82 }, (S and S.EDGE) or { 0.55, 0.62, 0.75, 0.55 }
    local p = S and S.active and S.PanelOf and S.PanelOf(tooltip)
    if p then return glass, p.edge or edge end
    local ok, r, g, b, al = pcall(function() return tooltip.NineSlice:GetCenterColor() end)
    if ok and type(r) == "number" and not ns.IsSecret(r) then glass = { r, g, b, al or 1 } end
    local okE, er, eg, eb, ea = pcall(function() return tooltip.NineSlice:GetBorderColor() end)
    if okE and type(er) == "number" and not ns.IsSecret(er) then edge = { er, eg, eb, ea or 1 } end
    return glass, edge
end

-- Its glass and edge, as the tooltip's are now (the HUD colours a tooltip's edge after it is filled: looked at
-- again while it shows). The edge it shares with the tooltip is a faint line between the two, not a border.
local DIVIDE = { below = 1, over = 2, right = 3 }
local function Paint(a, tooltip)
    local f = a.frame
    local glass, edge = Colours(tooltip)
    local key = table.concat({ glass[1], glass[2], glass[3], edge[1], edge[2], edge[3], edge[4] or 1, a.spot or "" }, ",")
    if key == a.painted then return end
    a.painted = key
    f.back:SetColorTexture(glass[1], glass[2], glass[3], math.max(glass[4] or 1, 0.92))     -- solid: it is read
    local between = DIVIDE[a.spot or "below"]
    for i, t in ipairs(f.edges) do
        if i == between then t:SetColorTexture(edge[1], edge[2], edge[3], 0.25 * (edge[4] or 1))
        else t:SetColorTexture(edge[1], edge[2], edge[3], edge[4] or 1) end
    end
end

-- Under the tooltip (or over it), joined to it: one edge between them, and as wide as the tooltip, so the two
-- read as one. Wider than the tooltip: the edge on the item's side stays with the tooltip's and the panel grows
-- the other way.
local function PlaceAnnex(a, tooltip)
    local f = a.frame
    if a.settled then return end
    if a.since and GetTime() - a.since > T.SETTLE and a.spot ~= nil then a.settled = true; return end
    local side = Away(tooltip)
    local spot = Spot(a, tooltip, side)
    local okW, tw = pcall(function() return tooltip:GetWidth() end)
    local fits = okW and type(tw) == "number" and not ns.IsSecret(tw) and (a.wide or 0) <= tw or false
    if spot == a.spot and side == a.side and fits == a.fits then return end
    a.spot, a.side, a.fits = spot, side, fits
    local edge = side == "LEFT" and "RIGHT" or "LEFT"
    f:ClearAllPoints()
    if spot == "below" then
        if fits then
            f:SetPoint("TOPLEFT", tooltip, "BOTTOMLEFT", 0, 1)
            f:SetPoint("TOPRIGHT", tooltip, "BOTTOMRIGHT", 0, 1)
        else
            f:SetPoint("TOP" .. edge, tooltip, "BOTTOM" .. edge, 0, 1)
        end
    elseif spot == "right" then
        f:SetPoint("BOTTOMLEFT", tooltip, "BOTTOMRIGHT", -1, 0)
    else
        if fits then
            f:SetPoint("BOTTOMLEFT", tooltip, "TOPLEFT", 0, -1)
            f:SetPoint("BOTTOMRIGHT", tooltip, "TOPRIGHT", 0, -1)
        else
            f:SetPoint("BOTTOM" .. edge, tooltip, "TOP" .. edge, 0, -1)
        end
    end
    Paint(a, tooltip)
end

local function BuildAnnex(a, tooltip)
    local f = CreateFrame("Frame", nil, tooltip)
    f:SetFrameStrata("TOOLTIP")                              -- over the bags and everything else, like the tooltip
    local okL, level = pcall(function() return tooltip:GetFrameLevel() end)
    if okL and type(level) == "number" and not ns.IsSecret(level) then f:SetFrameLevel(level + 2) end
    a.frame = f
    f.back = f:CreateTexture(nil, "BACKGROUND")
    f.back:SetAllPoints(f)
    -- its edges, as the tooltip's: top, bottom, left, right
    f.edges = {}
    for i, e in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" },
                         { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = f:CreateTexture(nil, "BORDER")
        t:SetPoint(e[1], f, e[1], 0, 0)
        t:SetPoint(e[2], f, e[2], 0, 0)
        if i <= 2 then t:SetHeight(1) else t:SetWidth(1) end
        f.edges[i] = t
    end
    f.edge = f.edges[1]
    local since = 0
    f:SetScript("OnUpdate", ns.Protect(function(self, dt)   -- the tooltip went on to something else: gone
        since = since + dt
        if since < 0.1 then return end
        since = 0
        -- (the game fills its tooltip again now and then, the same item: for a moment it has another title, or
        -- none. Only a title that stays other than ours for a while means the tooltip moved on; hidden at once
        -- for every blink, the panel flickered.)
        if a.title and Title(tooltip) ~= a.title then
            a.otherSince = a.otherSince or GetTime()
            if GetTime() - a.otherSince >= T.MOVED_ON then a.otherSince = nil; self:Hide(); return end
        else
            a.otherSince = nil
        end
        PlaceAnnex(a, tooltip)
        Paint(a, tooltip)
    end))
end

-- A small line of values after a line's text (a price over your last visits): each piece green where it rose,
-- red where it fell. Drawn with the game's lines; a game that draws none leaves the text alone.
T.GRAPH_W, T.GRAPH_H, T.GRAPH_ROW = 64, 14, 20
local WAYS = { up = { 0.36, 0.84, 0.42 }, down = { 0.92, 0.32, 0.28 }, flat = { 0.66, 0.7, 0.78 } }
local function Piece(a, i)
    a.pieces = a.pieces or {}
    local l = a.pieces[i]
    if l == nil then
        local ok, x = pcall(a.frame.CreateLine, a.frame, nil, "ARTWORK")
        l = (ok and type(x) == "table" and x ~= a.frame and x.SetStartPoint) and x or false
        if l then l:SetThickness(1.5) end
        a.pieces[i] = l
    end
    return l or nil
end
-- Draws `values` from `left`, in the row whose top is `top` under the panel's; `from` the pieces used so far
local function Graph(a, values, left, top, from)
    local lo, hi = math.huge, -math.huge
    for _, v in ipairs(values) do lo, hi = math.min(lo, v), math.max(hi, v) end
    local step = T.GRAPH_W / (#values - 1)
    local pad = (T.GRAPH_ROW - T.GRAPH_H) / 2
    local function Y(v)                                         -- (a price that never moved: a level line)
        local share = hi > lo and (v - lo) / (hi - lo) or 0.5
        return -(top + pad + T.GRAPH_H * (1 - share))
    end
    for i = 2, #values do
        local l = Piece(a, from + i - 1)
        if not l then break end
        local was, now = values[i - 1], values[i]
        l.way = (now > was and "up") or (now < was and "down") or "flat"
        local c = WAYS[l.way]
        l:SetColorTexture(c[1], c[2], c[3], 0.95)
        l:SetStartPoint("TOPLEFT", a.frame, left + step * (i - 2), Y(was))
        l:SetEndPoint("TOPLEFT", a.frame, left + step * (i - 1), Y(now))
        l:Show()
    end
    return from + #values - 1
end

local function Width(fs)
    local ok, w = pcall(fs.GetStringWidth, fs)
    if ok and type(w) == "number" and not ns.IsSecret(w) then return w end
    local okT, text = pcall(fs.GetText, fs)
    return (okT and type(text) == "string") and #text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") * 6 or 60
end

-- lines: { { left, right }, ... }, or { text } for a line of its own (with graph = { values }, a small line of
-- them after its text); none: the panel is put away
function T.Annex(tooltip, lines)
    if type(tooltip) ~= "table" then return end
    local a = T.annex[tooltip]
    if not lines or #lines == 0 then
        if a then
            a.lines, a.key = {}, nil
            if a.frame then a.frame:Hide() end
        end
        return
    end
    if not a then
        a = { rows = {} }
        T.annex[tooltip] = a
    end
    -- the game shows a tooltip again and again while it compares (and as the item's details come in): the same
    -- lines for the same item leave the panel as it is, where it is (laid out and placed again, it flickered)
    local parts = {}
    for i, l in ipairs(lines) do
        parts[i] = tostring(l[1]) .. "|" .. tostring(l[2]) .. (l.graph and ("|" .. table.concat(l.graph, ",")) or "")
    end
    local key, title = table.concat(parts, "||"), Title(tooltip)
    local okO, owner = pcall(function() return tooltip.GetOwner and tooltip:GetOwner() end)
    owner = okO and owner or nil
    local shown = a.frame and a.frame:IsShown() and owner == a.owner     -- (another slot: placed anew)
    if shown and key == a.key and title == a.title then return end
    local same = shown and title ~= nil and title == a.title          -- the same item, new lines: keep its place
    a.owner = owner
    a.key = key
    a.lines = lines
    if not a.frame and not pcall(BuildAnnex, a, tooltip) then a.frame = nil end
    local f = a.frame
    if not f then return end
    local C = ns.colors
    a.painted = nil
    Paint(a, tooltip)
    -- a line with a graph is a little taller (where this game draws lines at all); an empty one, a small gap
    local tops, y = {}, 5
    for _, p in ipairs(a.pieces or {}) do if p then p:Hide() end end
    for i, l in ipairs(lines) do
        local graph = type(l.graph) == "table" and #l.graph >= 2 and Piece(a, 1) ~= nil
        local gap = not graph and (l[1] == nil or l[1] == "") and l[2] == nil
        tops[i] = { y = y, graph = graph, h = graph and T.GRAPH_ROW or gap and T.GAP or T.ROW }
        y = y + tops[i].h
    end
    for i, l in ipairs(lines) do
        local r = a.rows[i]
        if not r then
            r = { left = ns.FontString(f, T.FONT, "LEFT"), right = ns.FontString(f, T.FONT, "RIGHT") }
            r.left:SetTextColor(unpack(C.muted))
            a.rows[i] = r
        end
        local at = -(tops[i].y + (tops[i].h - T.ROW) / 2)                   -- (its text in the middle of its row)
        r.left:ClearAllPoints()
        r.left:SetPoint("TOPLEFT", f, "TOPLEFT", 10, at)
        r.right:ClearAllPoints()
        r.right:SetPoint("TOPRIGHT", f, "TOPRIGHT", -10, at)
        r.left:SetText(l[1] or "")
        r.right:SetText(l[2] or "")
        r.left:SetTextColor(unpack(l[2] == nil and C.text or C.muted))      -- a line of its own colours itself
        r.left:Show()
        r.right:Show()
    end
    for i = #lines + 1, #a.rows do
        a.rows[i].left:Hide()
        a.rows[i].right:Hide()
    end
    -- as wide as its longest line needs (each side apart from the other), and no wider: it hangs beside what the
    -- tooltip is about (a merchant's price, the item itself) and should cover as little of it as it can
    local wide, used = 0, 0
    for i, l in ipairs(lines) do
        local room = 0
        if tops[i].graph then                                     -- its graph, after its text
            local left = 10 + Width(a.rows[i].left) + 8
            used = Graph(a, l.graph, left, tops[i].y, used)
            room = 8 + T.GRAPH_W
        end
        if l[2] == nil then wide = math.max(wide, Width(a.rows[i].left) + 20 + room)
        else wide = math.max(wide, Width(a.rows[i].left) + Width(a.rows[i].right) + 34 + room) end
    end
    a.drawn = used
    f:SetWidth(wide)
    a.wide = wide
    f:SetHeight(y + 5)
    if not same then
        a.title, a.spot, a.side, a.fits, a.settled, a.since = title, nil, nil, nil, false, GetTime()
        PlaceAnnex(a, tooltip)
    elseif a.fits then                                         -- the same item, new lines: still no wider?
        local okW, tw = pcall(function() return tooltip:GetWidth() end)
        if not (okW and type(tw) == "number" and not ns.IsSecret(tw) and a.wide <= tw) then
            a.settled, a.spot = false, nil
            PlaceAnnex(a, tooltip)
        end
    end
    f:Show()
end

-- What hangs under a tooltip right now (for the tests and the reports)
function T.AnnexLines(tooltip)
    local a = T.annex[tooltip]
    return a and a.lines or {}
end

---------------------------------------------------------------------------
-- A tooltip of our own, for what our own windows explain
---------------------------------------------------------------------------
function T.Own()
    if T.own == nil then
        local ok, tip = pcall(CreateFrame, "GameTooltip", "ControllerCamHUD_Tip", UIParent, "GameTooltipTemplate")
        T.own = (ok and tip) or false
    end
    return T.own or nil
end

-- ControllerCam HUD: what the HUD adds to tooltips, beside them.
-- Tooltips are the game's: where it puts them and how they look (with the HUD's look on, the dark glass of
-- the rest of the HUD). Tooltips followed your cursor once, with a see-through background; that is gone. One
-- exception to where: an item's tooltip in a vendor's, bag's, bank's or auction house's window is moved beside
-- the window, so it never hides the list's prices (T.Beside).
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
T.SMALL_ROW, T.SMALL_FONT = 13, 10   -- a line marked small (your other characters' counts): a little smaller
T.GAP = 6                      -- a line with nothing in it: a small gap between the parts, not a whole line
-- A set width (2026-12-06: "put a strict width on the tooltip so long sentences wrap"), or the tooltip's own
-- where that is wider: a line of its own wraps inside it instead of making the panel wider
T.WIDTH = 300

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
    if f:IsShown() and tooltip == rawget(_G, "GameTooltip") and T.PlaceCompare then   -- (the comparisons clear of it)
        pcall(T.PlaceCompare)
    end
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
-- Draws `values` from `left`, `wide` across (T.GRAPH_W when not given), in the row whose top is `top` under the
-- panel's; `from` the pieces used so far
local function Graph(a, values, left, top, from, wide)
    local lo, hi = math.huge, -math.huge
    for _, v in ipairs(values) do lo, hi = math.min(lo, v), math.max(hi, v) end
    local step = (wide or T.GRAPH_W) / (#values - 1)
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
    -- its width: the set width, or the tooltip's where that is wider, or what a line in two parts needs
    local okW, tipW = pcall(function() return tooltip:GetWidth() end)
    tipW = (okW and type(tipW) == "number" and not ns.IsSecret(tipW)) and tipW or 0
    local wide = math.max(T.WIDTH, tipW)
    for _, p in ipairs(a.pieces or {}) do if p then p:Hide() end end
    for i, l in ipairs(lines) do
        local r = a.rows[i]
        if not r then
            r = { left = ns.FontString(f, T.FONT, "LEFT"), right = ns.FontString(f, T.FONT, "RIGHT") }
            r.left:SetTextColor(unpack(C.muted))
            a.rows[i] = r
        end
        if l.small and not r.small then r.small = ns.FontString(f, T.SMALL_FONT, "LEFT") end
        if l.small and l[2] ~= nil and not r.smallRight then r.smallRight = ns.FontString(f, T.SMALL_FONT, "RIGHT") end
        r.text = l.small and r.small or r.left                 -- (a small line: the row's smaller text)
        r.rt = (l.small and l[2] ~= nil) and r.smallRight or r.right
        r.text:SetText(l[1] or "")
        r.rt:SetText(l[2] or "")
        if l[2] ~= nil then wide = math.max(wide, Width(r.text) + Width(r.rt) + 34) end
    end
    -- the rows, top to bottom. A line with a graph and no text (the price's last visits): the panel's whole
    -- width, at the bottom; a graph after a line's text, beside it. An empty line: a small gap. A line of its
    -- own wraps inside the panel, as tall as its text needs.
    local drawGraphs = Piece(a, 1) ~= nil
    local tops, y = {}, 5
    for i, l in ipairs(lines) do
        local r = a.rows[i]
        local graph = drawGraphs and type(l.graph) == "table" and #l.graph >= 2
        local full = graph and (l[1] == nil or l[1] == "") and l[2] == nil
        local gap = not graph and (l[1] == nil or l[1] == "") and l[2] == nil
        local row = l.small and T.SMALL_ROW or T.ROW
        local h = graph and T.GRAPH_ROW or gap and T.GAP or row
        if l[2] == nil and not gap and not full then
            local room = wide - 20 - (graph and (8 + T.GRAPH_W) or 0)
            pcall(function() r.text:SetWidth(room); r.text:SetWordWrap(true) end)
            local okH, th = pcall(function() return r.text:GetStringHeight() end)
            if okH and type(th) == "number" and not ns.IsSecret(th) and th + 2 > h then h = math.ceil(th + 2) end
        else
            pcall(function() r.text:SetWidth(0); r.text:SetWordWrap(false) end)
        end
        tops[i] = { y = y, graph = graph, full = full, h = h, row = row }
        y = y + h
    end
    local used = 0
    for i, l in ipairs(lines) do
        local r, t = a.rows[i], tops[i]
        local at = -t.y                                                      -- (a wrapped line: from its top)
        if t.graph and not t.full then at = -(t.y + (t.h - t.row) / 2) end   -- (beside a graph: in the middle)
        r.text:ClearAllPoints()
        r.text:SetPoint("TOPLEFT", f, "TOPLEFT", 10, at)
        r.rt:ClearAllPoints()
        r.rt:SetPoint("TOPRIGHT", f, "TOPRIGHT", -10, at)
        r.text:SetTextColor(unpack(l[2] == nil and C.text or C.muted))      -- a line of its own colours itself
        r.text:Show()
        r.rt:Show()
        -- (the row's other texts put away: the small ones under a plain line, the plain ones under a small line)
        if r.text == r.left then
            if r.small then r.small:Hide() end
        else
            r.left:Hide()
        end
        if r.rt == r.right then
            if r.smallRight then r.smallRight:Hide() end
        else
            r.right:Hide()
        end
        if t.full then
            used = Graph(a, l.graph, 10, t.y, used, wide - 20)
        elseif t.graph then                                    -- its graph, after its text
            used = Graph(a, l.graph, 10 + Width(r.text) + 8, t.y, used)
        end
    end
    for i = #lines + 1, #a.rows do
        a.rows[i].left:Hide()
        a.rows[i].right:Hide()
        if a.rows[i].small then a.rows[i].small:Hide() end
        if a.rows[i].smallRight then a.rows[i].smallRight:Hide() end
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
    if tooltip == rawget(_G, "GameTooltip") and T.PlaceCompare then pcall(T.PlaceCompare) end   -- (clear of it)
end

---------------------------------------------------------------------------
-- An item's tooltip beside the window its item is in, never over the window's list
---------------------------------------------------------------------------
-- The game puts an item's tooltip beside the item itself: at a vendor that is over the next column of the
-- vendor's page, and with our panel under it the prices there were hidden. So while the item is in one of these
-- windows the game's own tooltip is moved (nothing drawn, nothing added to it) to beside the window, on the side
-- of the screen with more room, level with the item. Only its place changes: the game's next tooltip is placed
-- by the game again.
-- Windows that stand together count as one: the bags (each open bag, or the one bag with them all) and the
-- auction house with the Market's pane beside it. The tooltip goes beside the outermost of them.
T.FAMILIES = {
    { "MerchantFrame" },
    { "BankFrame" },
    { "GuildBankFrame" },
    { "AuctionHouseFrame", "AuctionFrame", "ControllerCamHUD_MarketPane" },
    { "ContainerFrameCombinedBags" },
}
for i = 1, 13 do table.insert(T.FAMILIES[5], "ContainerFrame" .. i) end
T.BESIDE_GAP = 4
T.beside = setmetatable({}, { __mode = "k" })   -- the tooltip -> where we put it: { owner, side } (ours, not the game's)

local function Num(frame, what)
    if type(frame) ~= "table" or type(frame[what]) ~= "function" then return nil end
    local ok, v = pcall(frame[what], frame)
    if ok and type(v) == "number" and not ns.IsSecret(v) then return v end
end
local function Scale(frame) return Num(frame, "GetEffectiveScale") or 1 end
local function Shown(frame)
    local ok, v = pcall(function() return frame:IsShown() end)
    return ok and v == true
end

-- The family of windows an item's button is in (its windows that are open now), or nil
function T.FamilyOf(owner)
    local frame = owner
    for _ = 1, 20 do
        if type(frame) ~= "table" then return nil end
        for _, names in ipairs(T.FAMILIES) do
            for _, name in ipairs(names) do
                if rawget(_G, name) == frame then
                    local open = {}
                    for _, n in ipairs(names) do
                        local f = rawget(_G, n)
                        if type(f) == "table" and (f == frame or Shown(f)) then open[#open + 1] = f end
                    end
                    return open
                end
            end
        end
        local ok, parent = pcall(function() return frame:GetParent() end)
        frame = ok and parent or nil
    end
end

-- Moves the game's item tooltip beside the window its item is in. Where the window's place is not known it is
-- left as the game put it.
function T.Beside(tooltip)
    if type(tooltip) ~= "table" or tooltip ~= rawget(_G, "GameTooltip") then return end
    T.HookCompare()
    T.beside[tooltip] = nil
    local okO, owner = pcall(function() return tooltip:GetOwner() end)
    local family = okO and T.FamilyOf(owner)
    if not family then return end
    -- the family's outer edges, on the screen
    local lo, hi, leftF, rightF
    for _, f in ipairs(family) do
        local l, r, s = Num(f, "GetLeft"), Num(f, "GetRight"), Scale(f)
        if l and r then
            if not lo or l * s < lo then lo, leftF = l * s, f end
            if not hi or r * s > hi then hi, rightF = r * s, f end
        end
    end
    local w = UIParent and Num(UIParent, "GetWidth")
    if not (lo and hi and w) then return end
    w = w * Scale(UIParent)
    local side = (w - hi) >= lo and "RIGHT" or "LEFT"
    local to = side == "RIGHT" and rightF or leftF
    -- level with the item (the game keeps the tooltip on the screen)
    local top, itemTop = Num(to, "GetTop"), Num(owner, "GetTop")
    local tipScale = Scale(tooltip)
    local y = (top and itemTop) and (itemTop * Scale(owner) - top * Scale(to)) / tipScale or 0
    local okP = pcall(function()
        if tooltip.SetAnchorType then tooltip:SetAnchorType("ANCHOR_NONE") end   -- (the game's own anchor let go)
        tooltip:ClearAllPoints()
        if side == "RIGHT" then tooltip:SetPoint("TOPLEFT", to, "TOPRIGHT", T.BESIDE_GAP, y)
        else tooltip:SetPoint("TOPRIGHT", to, "TOPLEFT", -T.BESIDE_GAP, y) end
    end)
    if not okP then return end
    T.beside[tooltip] = { owner = owner, side = side }
    T.PlaceCompare()
end

-- The game's comparison tooltips (what you wear in that slot) for a tooltip we moved: further out from it, side
-- by side, never back over the window. With no room that way they stay where the game put them.
T.COMPARE = { "ShoppingTooltip1", "ShoppingTooltip2" }

-- How far our panel under the tooltip reaches past its side ("LEFT" or "RIGHT"): wider than the tooltip, it
-- grows away from the item, which is where the game puts the comparisons; 0 when it does not
local function Overflow(tip)
    local a = T.annex[tip]
    if not (a and a.frame and a.frame:IsShown() and a.spot == "below" and a.fits == false) then return 0 end
    local tw = Num(tip, "GetWidth")
    if not (tw and a.wide and a.wide > tw) then return 0 end
    return a.wide - tw, a.side
end

-- The game's comparisons, where it put them, moved out past our panel when the panel reaches under them
local function ClearOfPanel(tip)
    local over, side = Overflow(tip)
    if over <= 0 then return end
    local t = rawget(_G, T.COMPARE[1])
    if not (type(t) == "table" and Shown(t)) then return end
    local tl, tr, tt = Num(tip, "GetLeft"), Num(tip, "GetRight"), Num(tip, "GetTop")
    local cl, cr, ct = Num(t, "GetLeft"), Num(t, "GetRight"), Num(t, "GetTop")
    if not (tl and tr and tt and cl and cr and ct) then return end
    local y = ct - tt                                           -- (level with the tooltip, as the game had it)
    pcall(function()
        if side == "RIGHT" and cl >= tr - 8 then
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", tip, "TOPRIGHT", over + 4, y)
        elseif side == "LEFT" and cr <= tl + 8 then
            t:ClearAllPoints()
            t:SetPoint("TOPRIGHT", tip, "TOPLEFT", -(over + 4), y)
        end
    end)
end
T.ClearOfPanel = ClearOfPanel

function T.PlaceCompare()
    local tip = rawget(_G, "GameTooltip")
    local b = tip and T.beside[tip]
    if not b then
        if tip then ClearOfPanel(tip) end
        return
    end
    local okO, owner = pcall(function() return tip:GetOwner() end)
    if not okO or owner ~= b.owner then T.beside[tip] = nil; return end
    local tips, need = {}, 0
    for _, name in ipairs(T.COMPARE) do
        local t = rawget(_G, name)
        if type(t) == "table" and Shown(t) then
            tips[#tips + 1] = t
            need = need + (Num(t, "GetWidth") or 0) * Scale(t) + 4
        end
    end
    if #tips == 0 then return end
    local over, growing = Overflow(tip)
    local past = (growing == b.side) and over or 0             -- (our panel reaches out under them: past it)
    need = need + past
    local w = UIParent and Num(UIParent, "GetWidth")
    local l, r, s = Num(tip, "GetLeft"), Num(tip, "GetRight"), Scale(tip)
    if b.side == "RIGHT" then
        if not (r and w) or r * s + need > w * Scale(UIParent) then return end
    elseif not l or l * s - need < 0 then
        return
    end
    local prev = tip
    for i, t in ipairs(tips) do
        local gap = 4 + (i == 1 and past or 0)
        pcall(function()
            t:ClearAllPoints()
            if b.side == "RIGHT" then t:SetPoint("TOPLEFT", prev, "TOPRIGHT", gap, 0)
            else t:SetPoint("TOPRIGHT", prev, "TOPLEFT", -gap, 0) end
        end)
        prev = t
    end
end

-- A comparison tooltip with nothing written on it (the game opened one for an item with nothing to compare, a
-- reagent, and left it at the last one's size: "weird empty tooltips on items") is put away
T.LOOK_LINES = 3            -- lines of a comparison read to tell whether anything is written on it
function T.Empty(t)
    local okN, name = pcall(t.GetName, t)
    name = okN and ns.Plain(name)
    if type(name) ~= "string" then return false end
    local read = false                                          -- (no lines to read: not ours to call empty)
    for i = 1, T.LOOK_LINES do
        local fs = rawget(_G, name .. "TextLeft" .. i)
        if type(fs) == "table" then
            read = true
            local okT, text = pcall(fs.GetText, fs)
            text = okT and ns.Plain(text)
            if type(text) == "string" and text:find("%S") then return false end
        end
    end
    return read
end

function T.HideEmptyCompare()
    for _, name in ipairs(T.COMPARE) do
        local t = rawget(_G, name)
        if type(t) == "table" and Shown(t) and T.Empty(t) then pcall(t.Hide, t) end
    end
end

-- After the game places its comparison tooltips (its own placing runs first; ours only moves them)
do
    local hooked = false
    function T.HookCompare()
        if hooked or type(hooksecurefunc) ~= "function" then return end
        hooked = true
        local tidy = ns.Protect(T.HideEmptyCompare)
        for _, name in ipairs(T.COMPARE) do                     -- (as each opens, once the game has filled it)
            local t = rawget(_G, name)
            if type(t) == "table" and type(t.HookScript) == "function" then
                pcall(t.HookScript, t, "OnShow", function()
                    if C_Timer and C_Timer.After then C_Timer.After(0, tidy) else tidy() end
                end)
            end
        end
        local place = ns.Protect(function() T.HideEmptyCompare(); T.PlaceCompare() end)
        local M = rawget(_G, "TooltipComparisonManager")
        if type(M) == "table" and type(M.AnchorShoppingTooltips) == "function" then
            hooksecurefunc(M, "AnchorShoppingTooltips", place)
        end
        for _, name in ipairs({ "GameTooltip_ShowCompareItem", "GameTooltip_AnchorComparisonTooltips" }) do
            if type(rawget(_G, name)) == "function" then hooksecurefunc(name, place) end
        end
    end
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

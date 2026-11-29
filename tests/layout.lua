-- Where frames land on the screen.
--
-- The mock (wow_mock.lua, hud_mock.lua) has no layout engine: a frame only remembers what was done to it
-- (its anchors in f.points, f.width, f.height, f.scale, f.parent, f.shown, f.alpha). This file works the
-- rectangles out from that, the way the game does, so a test can ask where something is and whether two
-- things touch. tests/layout.py drives it and draws the pictures; it can also be loaded on its own, with
-- plain hand-built tables for frames (tests/test_hud_layout.py does that to test the rules below).
--
-- All rectangles are left, bottom, right, top in UIParent's units, with (0, 0) at the bottom left of the
-- screen, as in the game.
--
-- What is worked out, and how:
--   * an anchor: SetPoint(point, relativeTo, relativePoint, x, y) in every form the game takes. A missing
--     relativeTo is the parent; a frame with no parent hangs on the screen;
--   * one anchor and a size place a frame; two anchors on different sides give its size (they win over a
--     size that was also set, as in the game);
--   * SetAllPoints(other) is the other's rectangle (the parent's when no other is named);
--   * scale: a frame's offsets and its size are in its own units, so they are multiplied by its scale and
--     by every parent's above it;
--   * seen or not: hidden when it, or any parent, is hidden; its alpha is its own times every parent's
--     (unless it ignores its parent's);
--   * a status bar's fill has no anchors of its own: it is the bar's rectangle, cut to the bar's value;
--   * a line (CreateLine) is the box round its two ends;
--   * text has no real measure here. A font string's width is guessed: L.CHAR of the font size for each
--     character (a little under 0.6 is what a proportional font averages), a whole font size for a wide
--     (East Asian) character or a |T...|t picture, and L.LINE of the font size for each line. The game's
--     own numbers would differ by a few units either way. A set width wins over the guess; text longer
--     than its set width wraps onto more lines unless word wrap was switched off;
--   * what cannot be worked out is never guessed at: it comes back as nil and a reason (no anchors, an
--     anchor to something that has no place itself, anchors that go round in a circle).

local L = {
    CHAR = 0.55,              -- a character's width, as a share of the font size
    LINE = 1.2,               -- a line's height, as a share of the font size
    FONT = 12,                -- the font size of a string that was never given one
    screen = { w = 1024, h = 768 },
    root = nil,               -- the frame that is the screen (UIParent); set by L.install or by the caller
}

local FX = { LEFT = 0, RIGHT = 1, CENTER = 0.5, TOP = 0.5, BOTTOM = 0.5, TOPLEFT = 0, TOPRIGHT = 1,
             BOTTOMLEFT = 0, BOTTOMRIGHT = 1 }
local FY = { LEFT = 0.5, RIGHT = 0.5, CENTER = 0.5, TOP = 1, BOTTOM = 0, TOPLEFT = 1, TOPRIGHT = 1,
             BOTTOMLEFT = 0, BOTTOMRIGHT = 0 }
local REGION = { Texture = true, FontString = true, MaskTexture = true, Line = true }
local BUSY = {}

local function Num(v) return type(v) == "number" and v == v and v or nil end

local function Parent(f)
    local p = f.parent
    if type(p) == "table" and p ~= f then return p end
end

---------------------------------------------------------------------------
-- Scale, shown, alpha: down the chain of parents
---------------------------------------------------------------------------
function L.scale(f)
    local s, depth = 1, 0
    while f and depth < 200 do
        if f == L.root then break end
        s = s * (Num(f.scale) or 1)
        f, depth = Parent(f), depth + 1
    end
    return s
end

function L.visible(f)
    local depth = 0
    while f and depth < 200 do
        if f.shown == false then return false end
        f, depth = Parent(f), depth + 1
    end
    return true
end

function L.alpha(f)
    local a, depth = 1, 0
    while f and depth < 200 do
        a = a * (Num(f.alpha) or 1)
        if f.ignoreParentAlpha then break end
        f, depth = Parent(f), depth + 1
    end
    return a
end

---------------------------------------------------------------------------
-- Text: a guess at its size (see the top of this file)
---------------------------------------------------------------------------
-- The words of a text, without the game's colour codes; a picture (|T...|t, |A...|a) becomes one \1
function L.plain(text)
    if type(text) == "number" then text = tostring(text) end
    if type(text) ~= "string" then return type(text) == "table" and "??????" or "" end   -- (a secret value)
    text = text:gsub("||", "\2")
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|n", "\n")
    text = text:gsub("|T.-|t", "\1"):gsub("|A.-|a", "\1"):gsub("|H.-|h", ""):gsub("|h", "")
    return (text:gsub("\2", "|"))
end

-- One line's width in font sizes
local function LineUnits(line)
    local units = 0
    for i = 1, #line do
        local b = line:byte(i)
        if b == 1 then units = units + 1                          -- a picture: a square of the font's size
        elseif b < 0x80 then units = units + L.CHAR
        elseif b >= 0xE3 and b <= 0xED then units = units + 1     -- a wide character (CJK, Hangul)
        elseif b >= 0xC0 then units = units + L.CHAR              -- any other character's first byte
        end
    end
    return units
end

-- A font string's size in its own units: the box it takes, the width and height of the words inside it,
-- and whether there is nothing to see
function L.textSize(f)
    local size = (Num(f.fontSize) or L.FONT) * (Num(f.textScale) or 1)
    local text = L.plain(f.text)
    if text == "" then return Num(f.width) or 0, Num(f.height) or 0, 0, 0, true end
    local natural, lines = 0, 0
    for line in (text .. "\n"):gmatch("(.-)\n") do
        lines = lines + 1
        natural = math.max(natural, LineUnits(line) * size)
    end
    local box, ink = natural, natural
    local set = Num(f.width)
    if set and set > 0 then
        box = set
        if natural > set then
            ink = set
            if f.wordWrap ~= false then lines = math.max(lines, math.ceil(natural / set)) end
        end
    end
    local inkH = lines * size * L.LINE
    return box, Num(f.height) or inkH, ink, inkH, false
end

---------------------------------------------------------------------------
-- Rectangles
---------------------------------------------------------------------------
local Rect

local function Named(rel)
    if type(rel) == "string" then return _G[rel] end
    return rel
end

-- One SetPoint as the mock kept it ({ ... }) -> point, relativeTo, relativePoint, x, y
function L.anchor(f, p)
    local point, a, b, c, d = p[1], p[2], p[3], p[4], p[5]
    if type(a) == "number" then return point, Parent(f), point, a, Num(b) or 0 end      -- (point, x, y)
    local rel = Named(a)
    if type(rel) ~= "table" then rel = Parent(f) end
    if type(b) == "string" then return point, rel, b, Num(c) or 0, Num(d) or 0 end
    if type(b) == "number" then return point, rel, point, b, Num(c) or 0 end            -- (point, rel, x, y)
    return point, rel, point, Num(c) or 0, Num(d) or 0
end

local function Name(f)
    if type(f) ~= "table" then return "the screen" end
    return f.__name or (f.kind and ("a nameless " .. tostring(f.kind))) or "a nameless frame"
end

-- The rectangle of the thing an anchor points at (nil: the screen). acc.approx: it, or something it hangs
-- on, is one of the game's frames with a declared place (L.seed), so what hangs on it is no surer
local function Target(rel, memo, acc)
    if rel == nil or rel == L.root then return { 0, 0, L.screen.w, L.screen.h } end
    local r, why = Rect(rel, memo)
    if memo[rel] and memo[rel] ~= BUSY and memo[rel][3] then acc.approx = true end
    return r, why
end

local function Solve(f, memo, acc)
    if f == L.root then return { 0, 0, L.screen.w, L.screen.h } end
    local points = type(f.points) == "table" and f.points or {}
    local parent = Parent(f)
    -- a status bar's own fill: the bar, cut to its value
    if #points == 0 and parent and parent.barTex == f then
        local r, why = Target(parent, memo, acc)
        if not r then return nil, why end
        local lo, hi, v = Num(parent.min) or 0, Num(parent.max) or 1, Num(parent.value)
        local share = (v and hi > lo) and math.max(0, math.min(1, (v - lo) / (hi - lo))) or 1
        if parent.orientation == "VERTICAL" then return { r[1], r[2], r[3], r[2] + (r[4] - r[2]) * share } end
        return { r[1], r[2], r[1] + (r[3] - r[1]) * share, r[4] }
    end
    -- a line: the box round its two ends
    if type(f.from) == "table" and type(f.to) == "table" then
        local xs, ys = {}, {}
        for i, e in ipairs({ f.from, f.to }) do
            local rel = Named(e[2])
            if type(rel) ~= "table" then rel = parent end
            local r, why = Target(rel, memo, acc)
            if not r then return nil, "its end hangs on " .. Name(rel) .. ": " .. tostring(why) end
            local s = L.scale(f)
            local at = e[1] or "CENTER"
            xs[i] = r[1] + (r[3] - r[1]) * (FX[at] or 0.5) + (Num(e[3]) or 0) * s
            ys[i] = r[2] + (r[4] - r[2]) * (FY[at] or 0.5) + (Num(e[4]) or 0) * s
        end
        local half = (Num(f.thickness) or 1) * L.scale(f) / 2
        return { math.min(xs[1], xs[2]) - half, math.min(ys[1], ys[2]) - half,
                 math.max(xs[1], xs[2]) + half, math.max(ys[1], ys[2]) + half }
    end
    if #points == 0 then return nil, "no anchors" end
    if points[1][1] == "ALL" then
        local rel = Named(points[1][2])
        if type(rel) ~= "table" then rel = parent end
        local r, why = Target(rel, memo, acc)
        if not r then
            if why == "anchor cycle" then return nil, why end
            return nil, "fills " .. Name(rel) .. ": " .. tostring(why)
        end
        return { r[1], r[2], r[3], r[4] }
    end
    local s = L.scale(f)
    local xa, ya = {}, {}                  -- what the anchors say: { share of the width, place on screen }
    for _, p in ipairs(points) do
        local point, rel, relPoint, x, y = L.anchor(f, p)
        if FX[point] == nil or FX[relPoint] == nil then return nil, "an anchor point the game does not have: " .. tostring(point) end
        local r, why = Target(rel, memo, acc)
        if not r then
            if why == "anchor cycle" then return nil, why end      -- (said once, not once for every link)
            return nil, "anchored to " .. Name(rel) .. ": " .. tostring(why)
        end
        local ax = r[1] + (r[3] - r[1]) * FX[relPoint] + x * s
        local ay = r[2] + (r[4] - r[2]) * FY[relPoint] + y * s
        local seenX, seenY = false, false
        for _, e in ipairs(xa) do if e[1] == FX[point] then seenX = true end end
        for _, e in ipairs(ya) do if e[1] == FY[point] then seenY = true end end
        if not seenX then xa[#xa + 1] = { FX[point], ax } end          -- (the first anchor on a side wins)
        if not seenY then ya[#ya + 1] = { FY[point], ay } end
    end
    local w, h
    if f.kind == "FontString" then
        w, h = L.textSize(f)
    else
        w, h = Num(f.width) or 0, Num(f.height) or 0
    end
    local function along(list, size)
        if #list >= 2 then
            local a, b = list[1], list[2]
            local span = math.max(0, (b[2] - a[2]) / (b[1] - a[1]))
            return a[2] - a[1] * span, span
        end
        return list[1][2] - list[1][1] * size * s, size * s
    end
    local left, width = along(xa, w)
    -- (text between two side anchors wraps at that width: its height follows)
    if f.kind == "FontString" and #xa >= 2 and #ya < 2 and not Num(f.height) and width > 0 then
        local _, _, _, inkH = L.textSize(setmetatable({ width = width / s }, { __index = f }))
        h = inkH
    end
    local bottom, height = along(ya, h)
    return { left, bottom, left + width, bottom + height }
end

-- A frame's rectangle { left, bottom, right, top }, or nil and why not. memo: one table for a whole pass
-- over many frames (leave it out to ask about one)
function Rect(f, memo)
    if type(f) ~= "table" then return nil, "not a frame" end
    local m = memo[f]
    if m == BUSY then return nil, "anchor cycle" end
    if m then return m[1] or nil, m[2] end
    memo[f] = BUSY
    local acc = { approx = f.__approx and true or false }
    local ok, r, why = pcall(Solve, f, memo, acc)
    if not ok then r, why = nil, "could not be worked out: " .. tostring(r) end
    memo[f] = { r or false, why, acc.approx }
    return r, why
end
function L.rect(f, memo) return Rect(f, memo or {}) end

-- Where a font string's words are inside its rectangle (by its justification): the part that is drawn
function L.ink(f, r)
    local _, _, inkW, inkH, empty = L.textSize(f)
    if empty then return nil end
    local s = L.scale(f)
    local w, h = math.min(inkW * s, math.max(r[3] - r[1], 0)), inkH * s
    if r[3] - r[1] <= 0 then w = inkW * s end
    -- (between two side anchors the words wrap at the width the anchors give)
    if r[3] - r[1] > 0 and inkW * s > r[3] - r[1] + 0.01 and f.wordWrap ~= false then h = math.max(h, r[4] - r[2]) end
    local jh, jv = f.justifyH or "CENTER", f.justifyV or "MIDDLE"
    local left = jh == "LEFT" and r[1] or jh == "RIGHT" and (r[3] - w) or ((r[1] + r[3]) / 2 - w / 2)
    local bottom = jv == "TOP" and (r[4] - h) or jv == "BOTTOM" and r[2] or ((r[2] + r[4]) / 2 - h / 2)
    return { left, bottom, left + w, bottom + h }
end

---------------------------------------------------------------------------
-- A session of the mock: real answers to the questions the addon asks about places, and who made what
---------------------------------------------------------------------------
-- The file and line that called into the mock (past this file)
local function Caller()
    for level = 3, 9 do
        local info = debug.getinfo(level, "Sl")
        if not info then return nil end
        local src = info.source or ""
        if src:sub(1, 1) == "@" and not src:find("layout%.lua$") then
            return src:sub(2):gsub("\\", "/"), info.currentline
        end
    end
end

local function Tag(f)
    local src, line = Caller()
    if not src then return end
    f.__origin = (src:match("([^/]+)$") or src) .. ":" .. tostring(line)
    -- ours: made by one of the HUD's own files (the core's folder or a module's)
    f.__ours = src:find("/ControllerCam_HUD[^/]*/[^/]+$") ~= nil
end

local patch

local function WrapMaker(f, method)
    local old = f[method]
    if type(old) ~= "function" then return end
    f[method] = function(self, ...)
        local made = old(self, ...)
        if type(made) == "table" and not made.__layout then
            Tag(made)
            patch(made)
        end
        return made
    end
end

-- Give one of the mock's frames the game's answers about where it is. What was set by a test or by the mock
-- itself for one frame (Minimap.GetWidth, a button's own GetWidth) is left alone; so is everything that
-- cannot be worked out, which answers as the mock always did.
function patch(f)
    if f.__layout then return f end
    f.__layout = true
    local function own(method) return rawget(f, method) end
    local function place() return L.rect(f) end
    -- kept, to be read back: the mock does nothing with these
    if not own("SetJustifyH") then f.SetJustifyH = function(self, v) self.justifyH = v end end
    if not own("SetJustifyV") then f.SetJustifyV = function(self, v) self.justifyV = v end end
    if not own("SetColorTexture") then f.SetColorTexture = function(self, r, g, b, a) self.colorTex = { r, g, b, a } end end
    local oldWidth, oldHeight, oldCenter = f.GetWidth, f.GetHeight, f.GetCenter
    if not own("GetWidth") then
        f.GetWidth = function(self)
            if self.kind ~= "FontString" and Num(self.width) then return self.width end
            local r = place()
            if r and r[3] > r[1] then return (r[3] - r[1]) / L.scale(self) end
            return oldWidth(self)
        end
    end
    f.GetHeight = function(self)
        if self.kind ~= "FontString" and Num(self.height) then return self.height end
        local r = place()
        if r and r[4] > r[2] then return (r[4] - r[2]) / L.scale(self) end
        return oldHeight(self)
    end
    if not own("GetSize") then f.GetSize = function(self) return self:GetWidth(), self:GetHeight() end end
    f.GetCenter = function(self)
        if Num(self.cx) and self ~= L.root then return oldCenter(self) end      -- (a test put it somewhere by hand)
        local r = place()
        if not r then return oldCenter(self) end
        local s = L.scale(self)
        return (r[1] + r[3]) / 2 / s, (r[2] + r[4]) / 2 / s
    end
    local function side(i)
        return function(self)
            local r = place()
            if r then return r[i] / L.scale(self) end
        end
    end
    for method, i in pairs({ GetLeft = 1, GetBottom = 2, GetRight = 3, GetTop = 4 }) do
        if not own(method) then f[method] = side(i) end
    end
    if not own("GetRect") then
        f.GetRect = function(self)
            local r = place()
            if not r then return nil end
            local s = L.scale(self)
            return r[1] / s, r[2] / s, (r[3] - r[1]) / s, (r[4] - r[2]) / s
        end
    end
    if not own("GetEffectiveScale") then f.GetEffectiveScale = function(self) return L.scale(self) end end
    if f.kind == "FontString" then
        if not own("GetStringWidth") then
            f.GetStringWidth = function(self) local _, _, ink = L.textSize(self); return ink end
            f.GetUnboundedStringWidth = function(self)
                local _, _, ink = L.textSize(setmetatable({ width = false }, { __index = self }))
                return ink
            end
        end
        if not own("GetStringHeight") then
            f.GetStringHeight = function(self) local _, _, _, inkH = L.textSize(self); return inkH end
        end
    end
    for _, method in ipairs({ "CreateTexture", "CreateFontString", "CreateLine", "CreateMaskTexture",
                              "GetStatusBarTexture" }) do
        if own(method) then WrapMaker(f, method) end
    end
    if own("SetStatusBarTexture") then
        local old = f.SetStatusBarTexture
        f.SetStatusBarTexture = function(self, ...)
            old(self, ...)
            if type(self.barTex) == "table" and not self.barTex.__layout then
                Tag(self.barTex)
                patch(self.barTex)
            end
        end
    end
    return f
end
L.patch = patch

-- Start: before the HUD's files are loaded. Everything made from now on is tagged with the file that made it.
function L.install(mock, w, h)
    L.mock, L.root = mock, UIParent
    L.screen = { w = w or 1024, h = h or 768 }
    UIParent.cx, UIParent.cy = L.screen.w / 2, L.screen.h / 2
    UIParent.width, UIParent.height = L.screen.w, L.screen.h
    for i = 1, #mock.frames do patch(mock.frames[i]) end
    local create = CreateFrame
    function CreateFrame(...)
        local f = create(...)
        if type(f) == "table" then
            Tag(f)
            patch(f)
        end
        return f
    end
    function GetScreenWidth() return L.screen.w end
    function GetScreenHeight() return L.screen.h end
end

-- A frame by its path from the globals: "PartyFrame.MemberFrame1"
function L.find(path)
    local f = _G
    for part in tostring(path):gmatch("[^%.]+") do
        if type(f) ~= "table" then return nil end
        f = f[part]
    end
    return type(f) == "table" and f or nil
end

-- One of the game's own frames, which the mock has without a place: give it the declared one (see
-- tests/layout_game_frames.py). What the mock or the addon set itself is never replaced.
function L.seed(path, source, w, h, point, rel, relPoint, x, y, scale)
    local f = L.find(path)
    if not f then return false end
    f.__approx, f.__path = source or "declared", path
    if w and not Num(f.width) then f.width = w end
    if h and not Num(f.height) then f.height = h end
    if scale and (Num(f.scale) or 1) == 1 then f.scale = scale end
    if point and type(f.points) == "table" and #f.points == 0 then
        f.points = { { point, rel, relPoint, x or 0, y or 0 } }
    end
    return true
end

---------------------------------------------------------------------------
-- Everything, as one text (JSON) for tests/layout.py
---------------------------------------------------------------------------
local function Quote(s)
    s = tostring(s):gsub('[%c"\\]', function(c)
        if c == '"' then return '\\"' elseif c == "\\" then return "\\\\" end
        return ("\\u%04x"):format(c:byte())
    end)
    return '"' .. s .. '"'
end

local function Box(r) return ("[%.2f,%.2f,%.2f,%.2f]"):format(r[1], r[2], r[3], r[4]) end

function L.snapshot(frames)
    frames = frames or L.mock.frames
    local index, memo, out = {}, {}, {}
    for i = 1, #frames do index[frames[i]] = i end
    for i = 1, #frames do
        local f = frames[i]
        local bits = { '"i":' .. i, '"k":' .. Quote(f.kind or "Frame") }
        local function add(key, value) bits[#bits + 1] = '"' .. key .. '":' .. value end
        if f.__name then add("n", Quote(f.__name)) end
        if f.__path then add("path", Quote(f.__path)) end
        local parent = Parent(f)
        if parent and index[parent] then add("p", index[parent]) end
        if f.__origin then add("o", Quote(f.__origin)) end
        if f.__ours then add("ours", "true") end
        if f.__approx then add("approx", Quote(f.__approx)) end
        if f == L.root then add("root", "true") end
        local r, why = Rect(f, memo)
        if r then add("r", Box(r)) else add("e", Quote(why or "?")) end
        if memo[f][3] and not f.__approx then add("on_approx", "true") end
        add("s", ("%.4f"):format(L.scale(f)))
        add("vis", L.visible(f) and "true" or "false")
        add("shown", f.shown ~= false and "true" or "false")
        add("a", ("%.3f"):format(L.alpha(f)))
        local points = type(f.points) == "table" and f.points or {}
        if points[1] and points[1][1] == "ALL" then
            local rel = Named(points[1][2])
            if type(rel) ~= "table" then rel = parent end
            if rel and index[rel] then add("all", index[rel]) end
        end
        if f.kind == "FontString" then
            local text = L.plain(f.text):gsub("\1", "#")
            if text ~= "" then add("txt", Quote(text:sub(1, 60))) end
            if r then
                local ink = L.ink(f, r)
                if ink then add("ink", Box(ink)) end
            end
            add("font", ("%.1f"):format((Num(f.fontSize) or L.FONT) * (Num(f.textScale) or 1)))
        elseif REGION[f.kind or ""] then
            if type(f.texture) == "string" then add("tex", Quote(f.texture))
            elseif type(f.atlas) == "string" then add("tex", Quote("atlas:" .. f.atlas))
            elseif f.texture ~= nil then add("tex", Quote(tostring(f.texture)))
            elseif f.colorTex then add("tex", Quote("colour")) end
            local c = f.colorTex or f.vcolor
            if type(c) == "table" and Num(c[4]) and c[4] <= 0 then add("clear", "true") end
            if parent and parent.barTex == f then add("fill", "true") end
        end
        local unit = type(f.attrs) == "table" and f.attrs.unit
        if type(unit) == "string" then add("unit", Quote(unit)) end
        if f.strata then add("strata", Quote(f.strata)) end
        out[#out + 1] = "{" .. table.concat(bits, ",") .. "}"
    end
    return ('{"screen":[%d,%d],"frames":[%s]}'):format(L.screen.w, L.screen.h, table.concat(out, ",\n"))
end

return L

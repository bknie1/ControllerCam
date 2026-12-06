-- ControllerCam HUD: lists and tables. One way to show what is really a list (materials, prices, names, reasons)
-- as a list: a lead-in sentence, the rows, a closing sentence. Prose leads in and closes; the facts go in rows.
--
--   ns.NameList(names, max)        "A, B, C" or "A, B and 3 more"
--   ns.Bullets(list, lead, trail)  a lead-in line, one bullet a line, a closing line (a string: fits anywhere)
--   ns.Rows(rows, opts)            a table for ns.Block: { label, value, tone }, the value right-aligned; the value
--                                  may be a list of cells (several columns), with opts.head naming them
--   ns.Block(parent, opts)         draws a list of parts (strings and ns.Rows) one under another
--   ns.TipRows(tip, spec)          an option's tip, a string or { lead, rows = { { k, v } }, trail }, on the HUD's
--                                  own tooltip (never the game's, DESIGN.md rule 11)
--
-- Colour only ever repeats what the words and numbers already say (a "to get" count in amber, a profit in green),
-- so nothing is lost for a player who cannot tell the colours apart.

local ADDON, ns = ...
local L = ns.L

---------------------------------------------------------------------------
-- Tones
---------------------------------------------------------------------------
ns.TONES = {
    good = { 0.49, 0.84, 0.56 },
    bad = { 0.92, 0.33, 0.38 },
    warn = { 0.98, 0.77, 0.31 },
    muted = { 0.62, 0.66, 0.74 },
    gold = { 1, 0.82, 0.2 },
}

local function Hex(c)
    return ("ff%02x%02x%02x"):format(math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5),
        math.floor(c[3] * 255 + 0.5))
end

-- A text in a tone's colour ("good", "bad", "warn", "muted", "gold"); unchanged for no tone
function ns.Tone(text, tone)
    local c = tone and ns.TONES[tone]
    text = tostring(text)
    if not c then return text end
    return "|c" .. Hex(c) .. text .. "|r"
end

local function Strip(text)
    return (tostring(text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""))
end

---------------------------------------------------------------------------
-- Names in a line
---------------------------------------------------------------------------
-- "A, B, C" when they all fit (max, 3 by default), else the first max and how many more: "A, B and 3 more".
-- Empty names are skipped. "" for none.
function ns.NameList(names, max)
    max = math.max(1, tonumber(max) or 3)
    local list = {}
    for _, name in ipairs(type(names) == "table" and names or {}) do
        if name ~= nil and name ~= "" then list[#list + 1] = tostring(name) end
    end
    if #list <= max then return table.concat(list, ", ") end
    return L["%s and %d more"]:format(table.concat(list, ", ", 1, max), #list - max)
end

---------------------------------------------------------------------------
-- Bullets
---------------------------------------------------------------------------
ns.BULLET = "\226\128\162 "            -- "• "

-- A lead-in line, one bullet a line, a closing line (lead and trail optional). A string, so it fits any text:
-- a panel's font string, a dialog, a tooltip line.
function ns.Bullets(list, lead, trail)
    local lines = {}
    if lead and lead ~= "" then lines[#lines + 1] = lead end
    for _, item in ipairs(type(list) == "table" and list or {}) do
        if item ~= nil and item ~= "" then lines[#lines + 1] = ns.BULLET .. tostring(item) end
    end
    if trail and trail ~= "" then lines[#lines + 1] = trail end
    return table.concat(lines, "\n")
end

---------------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------------
-- A table for ns.Block. rows = { { label, value, tone } }: value a text or number, or a list of cells for several
-- columns; tone one tone for the whole value or a list of tones, one a cell. opts.head = names of the value
-- columns (shown muted above them); opts.cell = a value column's width when there are several.
function ns.Rows(rows, opts)
    local out = { rows = {}, head = opts and opts.head, cell = opts and opts.cell }
    for _, r in ipairs(type(rows) == "table" and rows or {}) do
        if type(r) == "table" and r[1] ~= nil and r[2] ~= nil then          -- (no value: no row)
            local cells = type(r[2]) == "table" and r[2] or { r[2] }
            local tones = type(r[3]) == "table" and r[3] or {}
            local row = { label = tostring(r[1]), cells = {}, tones = {} }
            for i = 1, #cells do
                row.cells[i] = cells[i] ~= nil and tostring(cells[i]) or ""
                row.tones[i] = type(r[3]) == "string" and r[3] or tones[i]
            end
            out.rows[#out.rows + 1] = row
        end
    end
    return out
end

-- The same table as plain lines, for text that cannot hold columns (and for reading it out):
-- "Peacebloom: Held 3, Needed 10" or "Profit: 87s"
function ns.RowsText(part)
    local lines = {}
    for _, row in ipairs(part and part.rows or {}) do
        local cells = {}
        for i, v in ipairs(row.cells) do
            local head = part.head and part.head[i]
            cells[i] = (head and head ~= "") and (head .. " " .. v) or v
        end
        lines[#lines + 1] = row.label .. ": " .. table.concat(cells, ", ")
    end
    return table.concat(lines, "\n")
end

local function IsRows(part) return type(part) == "table" and type(part.rows) == "table" end

---------------------------------------------------------------------------
-- A block of parts, drawn one under another
---------------------------------------------------------------------------
ns.LIST_CELL = 48          -- a value column's width when a table has several
ns.LIST_GAP = 8            -- between a label and its value

-- How tall a wrapped text is: the game measures it, or an estimate where it cannot
function ns.TextHeight(fs, size, width)
    local text = fs.GetText and fs:GetText()
    if type(text) ~= "string" or text == "" then return 0 end
    local h = fs.GetStringHeight and tonumber(fs:GetStringHeight())
    if h and h > 0 then return math.ceil(h) end
    local per = math.max(10, math.floor((width or 200) / (size * 0.55 * ((ns.db and tonumber(ns.db.textScale)) or 1))))
    local lines = 0
    for line in (Strip(text) .. "\n"):gmatch("(.-)\n") do lines = lines + math.max(1, math.ceil(#line / per)) end
    return lines * (size + 3)
end

-- How wide a one-line text is: the game measures it, or an estimate
local function TextWidth(fs, size)
    local w = fs.GetStringWidth and tonumber(fs:GetStringWidth())
    if w and w > 0 then return math.ceil(w) end
    return math.ceil(#Strip(fs.GetText and fs:GetText() or "") * size * 0.55 * ((ns.db and tonumber(ns.db.textScale)) or 1))
end

local Block = {}
Block.__index = Block

-- opts: size (9), color (the prose's colour), gap (between parts, 3)
function ns.Block(parent, opts)
    opts = opts or {}
    local f = CreateFrame("Frame", nil, parent)
    f.size, f.color, f.gap = opts.size or 9, opts.color, opts.gap or 3
    f.pool, f.used = {}, 0
    for k, v in pairs(Block) do if k ~= "__index" then f[k] = v end end
    f.text, f.parts = "", {}
    return f
end

function Block:Font(justify)
    self.used = self.used + 1
    local fs = self.pool[self.used]
    if not fs then
        fs = ns.FontString(self, self.size)
        self.pool[self.used] = fs
    end
    fs:ClearAllPoints()
    fs:SetJustifyH(justify or "LEFT")
    fs:SetTextColor(unpack(self.color or ns.colors.text))
    fs:Show()
    return fs
end

-- A prose part: wrapped to the width
function Block:Prose(text, y, width)
    local fs = self:Font("LEFT")
    if fs.SetWordWrap then fs:SetWordWrap(true) end
    fs:SetWidth(width)
    fs:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -y)
    fs:SetText(text)
    return ns.TextHeight(fs, self.size, width)
end

-- One line of a table: the label left (cut short with "..." if it must be), each value right-aligned in its column
function Block:Line(label, cells, tones, y, width, cell, labelTone)
    local scale = (ns.db and tonumber(ns.db.textScale)) or 1
    local line = math.max(self.size + 4, math.ceil(self.size * scale * 1.25) + 1)   -- (the text's own height at large sizes)
    local right, valueW = 0, 0
    local n = #cells
    for i = n, 1, -1 do
        local fs = self:Font("RIGHT")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        fs:SetText(ns.Tone(cells[i], tones and tones[i]))
        if n > 1 then
            fs:SetWidth(cell)
            fs:SetPoint("TOPRIGHT", self, "TOPRIGHT", -right, -y)
            right = right + cell
        else
            valueW = TextWidth(fs, self.size)
            fs:SetWidth(math.min(valueW + 2, width * 0.6))
            fs:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, -y)
            right = math.min(valueW + 2, width * 0.6)
        end
    end
    local fs = self:Font("LEFT")
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    fs:SetWidth(math.max(20, width - right - ns.LIST_GAP))
    fs:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -y)
    fs:SetText(ns.Tone(label, labelTone))
    return line
end

function Block:Table(part, y, width)
    local h = 0
    local cell = part.cell or ns.LIST_CELL
    if part.head then
        local muted = {}
        for i = 1, #part.head do muted[i] = "muted" end                     -- the column names, muted
        h = h + self:Line("", part.head, muted, y, width, cell)
    end
    for _, row in ipairs(part.rows) do
        h = h + self:Line(row.label, row.cells, row.tones, y + h, width, cell)
    end
    return h
end

-- Draws the parts (strings and ns.Rows tables; nil and "" are skipped) at the given width; returns the height.
-- .text keeps all of it as plain lines (ns.RowsText for the tables), .parts what was drawn.
function Block:Set(parts, width)
    for i = 1, self.used do self.pool[i]:SetText(""); self.pool[i]:Hide() end
    self.used = 0
    width = width or 200
    local y, texts, drawn = 0, {}, {}
    for _, part in ipairs(type(parts) == "table" and parts or {}) do
        local h = 0
        if IsRows(part) and #part.rows > 0 then
            h = self:Table(part, y, width)
            texts[#texts + 1] = ns.RowsText(part)
        elseif type(part) == "string" and part ~= "" then
            h = self:Prose(part, y, width)
            texts[#texts + 1] = part
        end
        if h > 0 then
            drawn[#drawn + 1] = part
            y = y + h + self.gap
        end
    end
    if y > 0 then y = y - self.gap end
    self.text, self.parts = table.concat(texts, "\n"), drawn
    self:SetWidth(width)
    self:SetHeight(math.max(1, y))
    if y > 0 then self:Show() else self:Hide() end
    return y
end

function Block:GetText() return self.text end

---------------------------------------------------------------------------
-- Option tips
---------------------------------------------------------------------------
-- An option's tip: a text (shown as given, translated by the caller), or { lead, rows = { { k, v } }, trail } of
-- English keys (translated here; a number stays a number). On the HUD's own tooltip only, never the game's:
-- rows with AddDoubleLine, the rest wrapped with AddLine.
local function T(v) return type(v) == "string" and L[v] or (v ~= nil and tostring(v) or nil) end

function ns.TipRows(tip, spec)
    if not tip or spec == nil then return end
    if type(spec) ~= "table" then
        tip:SetText(tostring(spec), 1, 1, 1, 1, true)           -- (a text comes translated)
        return
    end
    local m = ns.TONES.muted
    if spec.lead or spec[1] then tip:AddLine(T(spec.lead or spec[1]), 1, 1, 1, true) end
    for _, row in ipairs(spec.rows or {}) do
        tip:AddDoubleLine(T(row[1]), T(row[2]), m[1], m[2], m[3], 1, 1, 1)
    end
    if spec.trail then tip:AddLine(T(spec.trail), 0.82, 0.82, 0.82, true) end
end

-- The same tip as plain text (for /cchud help and anywhere one line of text is wanted)
function ns.TipText(spec)
    if type(spec) ~= "table" then return T(spec) end
    local lines = {}
    if spec.lead or spec[1] then lines[#lines + 1] = T(spec.lead or spec[1]) end
    for _, row in ipairs(spec.rows or {}) do lines[#lines + 1] = T(row[1]) .. ": " .. T(row[2]) end
    if spec.trail then lines[#lines + 1] = T(spec.trail) end
    return table.concat(lines, "\n")
end

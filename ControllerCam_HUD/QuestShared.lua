-- ControllerCam HUD: which of your quests your party shares.
-- In a party, a quest someone else is on too is marked where you read your quests:
--   the quest list    their names in class colours, just beside the quest ("Anna, Bek", "Whole party")
--   the quest log     a small square in each one's class colour in front of the quest's name
-- The game says who is on what (C_QuestLog.IsUnitOnQuest), so nobody else needs the HUD. The list and the log
-- stay the game's own: nothing of theirs is hooked, moved or rebuilt. They are looked at a few times a second by
-- our own timer. In the list our names hang beside the game's line and its words are left alone; in the log
-- the rows are cut off at the window's edge, so the squares go in front of the name, and where that would
-- push the name onto a second line they stand at the row's left edge instead. A raid is left alone.

local ADDON, ns = ...
local L = ns.L

local S = { on = false }
ns.QuestShared = S

S.EVERY = 0.3                 -- seconds between looks at the list and the log (the game reuses their rows)
S.FRESH = 2                   -- who is on what is asked again after this long (the game hears of it late)
S.NAMES = 2                   -- so many names beside a quest; more are counted ("Anna, Bek +1")
S.ASIDE = 36                  -- how far left of a quest's name ours stand: past the game's quest marker
S.ROOM = 190                  -- less room than this left of the list (moved to the left edge): ours go right
S.TRACKERS = { "CampaignQuestObjectiveTracker", "QuestObjectiveTracker" }
S.DEPTH = 8                   -- how deep in the quest log its rows are looked for

ns.RegisterSetting({
    key = "questShared", kind = "boolean", default = true, command = "questshared", section = "Quests",
    label = "Show which quests your party shares",
    tip = "in a party, a quest someone else is on too is marked: their names beside it in the quest list, in class colours, and a square in each one's colour before its name in the quest log",
})

---------------------------------------------------------------------------
-- Who is on what
---------------------------------------------------------------------------
-- The others in your party (nobody on your own, or in a raid)
function S.Party()
    local out = {}
    if not (IsInGroup and ns.Yes(IsInGroup())) or (IsInRaid and ns.Yes(IsInRaid())) then return out end
    for i = 1, 4 do
        local unit = "party" .. i
        if UnitExists and ns.Yes(UnitExists(unit)) then
            local name = UnitName and ns.Plain((UnitName(unit)))
            local class
            if UnitClass then local _, token = UnitClass(unit); class = ns.Plain(token) end
            out[#out + 1] = { unit = unit, name = name, class = class }
        end
    end
    return out
end

local function IsOn(unit, id)
    local ok, yes = pcall(C_QuestLog.IsUnitOnQuest, unit, id)
    return ok and ns.Yes(yes)
end

local party, answers, answeredAt = nil, {}, -100
local function Forget() party, answers = nil, {} end
S.Forget = Forget

-- The party members on this quest, and how many others there are
function S.With(id)
    local now = GetTime()
    if now - answeredAt > S.FRESH then Forget(); answeredAt = now end
    party = party or S.Party()
    local list = answers[id]
    if not list then
        list = {}
        for _, m in ipairs(party) do
            if IsOn(m.unit, id) then list[#list + 1] = m end
        end
        answers[id] = list
    end
    return list, #party
end

local function ColourOf(m)
    local c = m.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end

local function Byte(v) return math.floor(v * 255 + 0.5) end

local function Named(m)
    local r, g, b = ColourOf(m)
    return ("|cff%02x%02x%02x%s|r"):format(Byte(r), Byte(g), Byte(b), m.name or L["Party member"])
end

-- Beside a quest of the list: who is on it with you, or nil
function S.Words(list, size)
    if #list == 0 then return nil end
    if size >= 2 and #list == size then return "|cffffd100" .. L["Whole party"] .. "|r" end
    local names = {}
    for i = 1, math.min(#list, S.NAMES) do names[i] = Named(list[i]) end
    local text = table.concat(names, ", ")
    if #list > S.NAMES then text = text .. (" +%d"):format(#list - S.NAMES) end
    return text
end

-- In front of a quest's name in the log: a square each (a plain white picture, tinted)
local SQUARE = "|TInterface\\Buttons\\WHITE8X8:%d:%d:0:0:8:8:0:8:0:8:%d:%d:%d|t"
function S.Squares(list, between)
    local out = {}
    for i, m in ipairs(list) do
        local r, g, b = ColourOf(m)
        out[i] = SQUARE:format(8, 8, Byte(r), Byte(g), Byte(b))
    end
    return table.concat(out, between or "")
end

---------------------------------------------------------------------------
-- Reading the game's frames (only ever read)
---------------------------------------------------------------------------
local function Kids(frame)
    if type(frame) ~= "table" or not frame.GetChildren then return {} end
    local ok, list = pcall(function() return { frame:GetChildren() } end)
    return ok and list or {}
end

local function Number(v) return type(v) == "number" and not ns.IsSecret(v) end

local function Asked(f, method)
    if type(f) ~= "table" or not f[method] then return nil end
    local ok, v = pcall(f[method], f)
    if ok and not ns.IsSecret(v) then return v end
end

---------------------------------------------------------------------------
-- The quest list at the side
---------------------------------------------------------------------------
local tags = setmetatable({}, { __mode = "k" })         -- a row of the game's list -> our names beside it

local function Tag(row)
    local tag = tags[row]
    if tag then return tag end
    tag = CreateFrame("Frame", nil, row)                 -- (the row's own: it hides and fades with it)
    tag:SetAllPoints(row)
    tag.text = tag:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    tags[row] = tag
    return tag
end

local function Place(tag, row, header)
    local left = Asked(header, "GetLeft")
    local right = Number(left) and left < S.ROOM or false
    if tag.right == right then return end
    tag.right = right
    tag.text:ClearAllPoints()
    if right then
        tag.text:SetPoint("TOPLEFT", row, "TOPRIGHT", 8, 0)
    else
        tag.text:SetPoint("TOPRIGHT", header, "TOPLEFT", -S.ASIDE, -1)
    end
end

function S:MarkList()
    local seen, marked = 0, 0
    for _, name in ipairs(S.TRACKERS) do
        local module = _G[name]
        if type(module) == "table" then
            for _, row in ipairs(Kids(rawget(module, "ContentsFrame") or module)) do
                local id, header = rawget(row, "id"), rawget(row, "HeaderText")
                if type(id) == "number" and type(header) == "table" then
                    seen = seen + 1
                    local words
                    if ns.ShownPlain(row) then words = S.Words(S.With(id)) end
                    if words then
                        local tag = Tag(row)
                        Place(tag, row, header)
                        if tag.words ~= words then tag.words = words; tag.text:SetText(words) end
                        tag:Show()
                        marked = marked + 1
                    elseif tags[row] then
                        tags[row]:Hide()
                    end
                end
            end
        end
    end
    self.listSeen, self.listMarked = seen, marked
end

---------------------------------------------------------------------------
-- The quest log beside the map
---------------------------------------------------------------------------
local rows = setmetatable({}, { __mode = "k" })          -- a name in the log -> { game, ours, long }
local edges = setmetatable({}, { __mode = "k" })         -- a row too full for squares -> ours at its left edge

local function Titles()
    local titles = {}
    for i = 1, C_QuestLog.GetNumQuestLogEntries() or 0 do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and info.questID then titles[info.questID] = ns.Plain(info.title) end
    end
    return titles
end

-- The rows that name a quest: they carry its id, and their words hold its title (a quest's objective lines
-- carry the id too)
local function FindRows(frame, depth, titles, into)
    for _, kid in ipairs(Kids(frame)) do
        if ns.ShownPlain(kid) then
            local id, text = rawget(kid, "questID"), rawget(kid, "Text")
            local title = type(id) == "number" and titles[id]
            local words = title and Asked(text, "GetText")
            if type(words) == "string" and words:find(title, 1, true) then
                into[#into + 1] = { row = kid, id = id, text = text }
            elseif depth < S.DEPTH then
                FindRows(kid, depth + 1, titles, into)
            end
        end
    end
end

local function Edge(row, squares)
    local edge = edges[row]
    if not edge then
        if not squares then return end
        edge = CreateFrame("Frame", nil, row)
        edge:SetAllPoints(row)
        edge.text = edge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        edge.text:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -2)
        edges[row] = edge
    end
    if squares then edge.text:SetText(squares); edge:Show() else edge:Hide() end
end

-- One row of the log: the squares in front of the quest's name, or at the row's edge, or none
local function MarkRow(row, fs, list)
    local now = Asked(fs, "GetText")
    if type(now) ~= "string" then return false end
    local rec = rows[fs]
    local game = (rec and now == rec.ours) and rec.game or now       -- (the game wrote it anew: its words)
    if #list == 0 then
        if now ~= game then fs:SetText(game) end
        rows[fs] = nil
        Edge(row, nil)
        return false
    end
    local want = S.Squares(list) .. " " .. game
    if rec and rec.long == want then
        Edge(row, S.Squares(list, "\n"))
        return true
    end
    if now ~= want then
        if now ~= game then fs:SetText(game) end
        local before = Asked(fs, "GetStringHeight")
        fs:SetText(want)
        local after = Asked(fs, "GetStringHeight")
        if Number(before) and Number(after) and after > before + 1 then   -- a second line: the row has no room
            fs:SetText(game)
            rows[fs] = { game = game, ours = game, long = want }
            S.tooLong = (S.tooLong or 0) + 1
            Edge(row, S.Squares(list, "\n"))
            return true
        end
        rows[fs] = { game = game, ours = want }
    end
    Edge(row, nil)
    return true
end

function S:MarkLog()
    local frame = _G.QuestMapFrame
    if type(frame) ~= "table" or Asked(frame, "IsVisible") ~= true then return end
    local found = {}
    FindRows(frame, 1, Titles(), found)
    local marked = 0
    local used = {}
    for _, r in ipairs(found) do
        used[r.text] = true
        if MarkRow(r.row, r.text, (S.With(r.id))) then marked = marked + 1 end
    end
    for fs, rec in pairs(rows) do                        -- a row the game now uses for something else
        if not used[fs] and Asked(fs, "GetText") ~= rec.ours then rows[fs] = nil end
    end
    self.logSeen, self.logMarked = #found, marked
end

-- Every mark of ours gone, the log's names in the game's own words again
function S:Clear()
    for _, tag in pairs(tags) do tag:Hide() end
    for _, edge in pairs(edges) do edge:Hide() end
    for fs, rec in pairs(rows) do
        if Asked(fs, "GetText") == rec.ours and rec.ours ~= rec.game then pcall(fs.SetText, fs, rec.game) end
        rows[fs] = nil
    end
    self.marking = false
end

function S:Look()
    party = party or S.Party()
    if #party == 0 then
        if self.marking then self:Clear() end
        Forget()
        return
    end
    self.marking = true
    self:MarkList()
    self:MarkLog()
end

local driver = CreateFrame("Frame")
local since = 0
driver:SetScript("OnUpdate", ns.Protect(function(_, dt)
    if not S.on then return end
    since = since + dt
    if since < S.EVERY then return end
    since = 0
    S:Look()
end))

-- (someone joins or leaves, or takes, hands in or drops a quest: ask the game again at the next look)
driver:SetScript("OnEvent", function() Forget() end)
local EVENTS = { "GROUP_ROSTER_UPDATE", "UNIT_QUEST_LOG_CHANGED", "QUEST_LOG_UPDATE", "QUEST_ACCEPTED",
                 "QUEST_REMOVED", "PLAYER_ENTERING_WORLD" }

function S:Supported()
    local api = C_QuestLog
    return type(api) == "table" and api.IsUnitOnQuest and api.GetNumQuestLogEntries and api.GetInfo and true or false
end

function S:Apply(run)
    local on = run and ns.db.questShared and self:Supported() and true or false
    if on == self.on then return end
    self.on = on
    Forget()
    if on then
        for _, e in ipairs(EVENTS) do pcall(driver.RegisterEvent, driver, e) end
        self:Look()
    else
        driver:UnregisterAllEvents()
        self:Clear()
    end
end

function S.Describe()
    return ("shared with the party %s (the game says who is on a quest: %s), others in the party %d, quest list rows %s marked %s, quest log rows %s marked %s (names too long for squares: %d)"):format(
        tostring(S.on), tostring(S:Supported()), #S.Party(), tostring(S.listSeen or "not looked at"),
        tostring(S.listMarked or 0), tostring(S.logSeen or "not opened"), tostring(S.logMarked or 0), S.tooLong or 0)
end

ns.RegisterModule("questshared", S)

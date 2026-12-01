-- ControllerCam HUD: the stage. A few lines told across the screen like a dialogue, for a story your character
-- recalls or an exchange between what they say and what they think (Stories.lua tells them).
--   * Where a line stands: the screen less a margin all round (as tall as a film's black bars), in three rows (top,
--     middle, bottom) and five places across: far left, left, centre, right, far right (four columns, and the
--     middle between the two inner ones). A line at the top or the bottom keeps its edge to the margin, one far
--     left or far right its side, so a long line grows inwards and never off the screen.
--   * Lines follow a pattern (G.PATTERNS), so where the next one comes up makes sense: an exchange between what is
--     said and what is thought is a dialogue, far left and far right in turn, stepping down; a tale told is a
--     monologue that cascades, one of three ways (G.MONOLOGUE): down the centre, top to bottom; a diagonal, top
--     left through the middle to bottom right and back the other way; or a wave across the four columns. The
--     newest line is bright, the one before it dimmed, the one before that gone: never more than two to read.
--   * A line stays as long as it takes to read, by its length.
--   * What is told is parchment, a thought is pale, what is said out loud is in quotes beside your portrait
--     (shown and hidden with its line: a 3D portrait does not fade with its frame).
-- Draws only: takes no clicks and no buttons, changes nothing of the game's. It is not under the game's screen
-- (UIParent), so a scene that fades the screen away (the camp fire's, a flight's) leaves it to be read.
-- A fight puts it away at once and it picks up at the same line after; so does a window, while it is open.
-- With Reduce animations on a line fades in where it stands and nothing moves.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local N = ns.Narrative
local G = { slots = {} }
ns.Stage = G

G.MARGIN = 0.11                  -- the margin all round: this share of the screen's height (a film's black bar)
G.WIDE = 400                     -- a line is at most this wide
G.SIZE = 14
G.FACE = 36                      -- your portrait, beside what is said out loud
G.IN, G.OUT = 0.7, 0.9           -- a line's fading in, and out
G.RISE = 12                      -- it comes up this far as it fades in
G.OLDER = 0.5                    -- the line before the newest: this dim
G.PACE = 17                      -- reading: letters a second,
G.BREATH = 2                     -- and this long besides,
G.MIN, G.MAX = 5, 17             -- within these;
G.NOTICE = 3                     -- and what your character says or thinks this much more: it comes up unlooked-for
                                 -- (a tale's passages are read as they follow one another)
G.CALM = 2                       -- a fight this long over, and it picks up again
G.STALE = 180                    -- put away for longer than this, it is dropped (yours to pause: G.YOURS)
G.YOURS = 900
G.SLOTS = 4                      -- lines on screen at once, at most (the newest, the one before, one fading out)
G.SHADE = 0.9                    -- the soft dark ground under a line, so it reads over a bright sky or leaves
G.SHADE_X, G.SHADE_Y = 70, 48    -- how far it reaches past the line each way (its edges fade: past the words)
-- the HUD's own frames a line keeps clear of, with this much room (the fishing panel and its catches, the flight
-- bar and the flight game's line): a line that would cover one moves up or down out of its way
G.CLEAR = { "ControllerCamHUD_FishPanel", "ControllerCamHUD_FishGame", "ControllerCamHUD_FishingHint",
            "ControllerCamHUD_FishingAgain", "ControllerCamHUD_Flight", "ControllerCamHUD_FlightGameHint" }
G.GAP = 16
-- across: 0 far left, 1 left, 2 centre, 3 right, 4 far right; down: 1 top, 2 middle, 3 bottom
G.ACROSS = { [0] = "far left", "left", "centre", "right", "far right" }
G.DOWN = { "top", "middle", "bottom" }
G.PATTERNS = {
    dialogue = { { 0, 1 }, { 4, 2 }, { 0, 3 }, { 4, 1 }, { 0, 2 }, { 4, 3 } },
    column = { { 2, 1 }, { 2, 3 } },
    diagonal = { { 0, 1 }, { 2, 2 }, { 4, 3 }, { 4, 1 }, { 2, 2 }, { 0, 3 } },
    wave = { { 0, 1 }, { 1, 3 }, { 3, 1 }, { 4, 3 } },
}
G.MONOLOGUE = { "column", "diagonal", "wave" }   -- a tale's ways, one chosen for each telling
G.COLORS = { tale = N.SAYS, thought = { 0.68, 0.75, 0.84 }, said = { 1, 0.95, 0.82 } }
-- a window open: the stage waits (the game's own panels are asked too)
G.WINDOWS = { "GameMenuFrame", "WorldMapFrame", "SettingsPanel", "MailFrame", "MerchantFrame", "BankFrame",
              "GossipFrame", "QuestFrame", "CharacterFrame", "SpellBookFrame", "PlayerSpellsFrame", "TaxiFrame",
              "FlightMapFrame", "AuctionHouseFrame", "AuctionFrame", "TradeSkillFrame", "ProfessionsFrame",
              "ContainerFrameCombinedBags", "ContainerFrame1", "ControllerCamHUD_Bags", "LootFrame" }

local Num, Try = N.Num, N.Try
local function Clamp01(k) return math.max(0, math.min(1, k)) end
local function Ease(k) k = Clamp01(k); return 1 - (1 - k) * (1 - k) * (1 - k) end

local function Fighting()
    return ns.Yes(Try(InCombatLockdown)) or ns.Yes(Try(UnitAffectingCombat, "player"))
end
G.Fighting = Fighting

function G.WindowOpen()
    if GetUIPanel then
        for _, where in ipairs({ "left", "center", "right", "doublewide", "fullscreen" }) do
            local ok, f = pcall(GetUIPanel, where)
            if ok and f then return true end
        end
    end
    for _, name in ipairs(G.WINDOWS) do
        if ns.ShownPlain(rawget(_G, name)) then return true end
    end
    return false
end

-- How long a line stays, by its length
function G.Hold(line)
    local text = type(line) == "table" and line.text or line
    local notice = (type(line) == "table" and (line.kind == "said" or line.kind == "thought")) and G.NOTICE or 0
    return (ns.Clamp(G.BREATH + #tostring(text or "") / G.PACE, G.MIN, G.MAX) + notice) * ns.ReadingTime()
end

-- How long a script takes, start to finish
function G.Duration(script)
    local t = G.OUT
    for _, line in ipairs(script.lines or {}) do t = t + G.Hold(line) end
    return t
end

---------------------------------------------------------------------------
-- The frame
---------------------------------------------------------------------------
local stage
local driver = CreateFrame("Frame")

local function Build()
    if stage then return end
    stage = CreateFrame("Frame", "ControllerCamHUD_Stage", nil)        -- (not under the screen a scene fades)
    stage:SetFrameStrata("MEDIUM")
    stage:SetAllPoints(UIParent)
    stage:Hide()
    G.frame = stage
    for i = 1, G.SLOTS do
        local s = CreateFrame("Frame", nil, stage)
        s:SetSize(G.WIDE, 40)
        s.shade = s:CreateTexture(nil, "BACKGROUND")
        s.shade:SetTexture(ns.media.soft)
        s.shade:SetVertexColor(0, 0, 0, 1)
        s.shade:SetPoint("TOPLEFT", s, "TOPLEFT", -G.SHADE_X, G.SHADE_Y)
        s.shade:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", G.SHADE_X, -G.SHADE_Y)
        s.shade:SetAlpha(G.SHADE)
        s.text = ns.FontString(s, G.SIZE, "LEFT")
        s.text:SetPoint("TOPLEFT", s, "TOPLEFT", 0, 0)
        s.text:SetShadowOffset(2, -2)                                -- (a deeper shadow than the HUD's own)
        if s.text.SetWordWrap then s.text:SetWordWrap(true) end
        if s.text.SetSpacing then s.text:SetSpacing(3) end
        s.title = ns.FontString(s, 11, "LEFT")
        s.title:SetPoint("BOTTOMLEFT", s, "TOPLEFT", 0, 8)
        s.title:SetTextColor(N.GOLD[1], N.GOLD[2], N.GOLD[3])
        s.face = N.Portrait(s, G.FACE)
        s.face:SetPoint("TOPRIGHT", s, "TOPLEFT", -10, 2)
        s.face:Hide()
        s:Hide()
        G.slots[i] = s
    end
end

-- The room inside the margin on this screen (half of it each way from the centre), and how wide a line may be:
-- three side by side across it, with room for your portrait beside the far left one
function G.Layout()
    Build()
    local w = Num(Try(UIParent.GetWidth, UIParent)) or 1365
    local h = Num(Try(UIParent.GetHeight, UIParent)) or 768
    local scale = Num(Try(UIParent.GetEffectiveScale, UIParent))
    stage:SetScale((scale and scale > 0) and scale or 1)
    local margin = h * G.MARGIN
    G.w, G.h = w, h
    G.hx, G.hy = (w - 2 * margin) / 2, (h - 2 * margin) / 2
    G.wide = math.max(220, math.min(G.WIDE, (2 * G.hx - G.FACE - 10) / 3 - 20))
end

-- A place on the stage: the point of the line that stands there (its edge to the margin), and where that is
G.TITLE = 22                     -- room above a line at the top for a tale's name
function G.Spot(across, down)
    local hx, hy = G.hx or 500, G.hy or 300
    local h, x = "", 0
    if across == 0 then h, x = "LEFT", -hx + G.FACE + 10
    elseif across == 4 then h, x = "RIGHT", hx
    elseif across == 1 then x = -hx / 2
    elseif across == 3 then x = hx / 2 end
    local v, y = "", 0
    if down == 1 then v, y = "TOP", hy - G.TITLE
    elseif down == 3 then v, y = "BOTTOM", -hy end
    local point = (v .. h ~= "") and (v .. h) or "CENTER"
    return point, x, y
end

-- Where a line stands, as its edges (from the centre of the screen): left, right, top, bottom
function G.Bounds(s)
    local w, h = s:GetWidth() or G.wide, s:GetHeight() or 40
    local point = s.point or "CENTER"
    local left = point:find("LEFT") and s.x or point:find("RIGHT") and s.x - w or s.x - w / 2
    local top = point:find("TOP") and s.y or point:find("BOTTOM") and s.y + h or s.y + h / 2
    return left, left + w, top, top - h
end

-- The way a script is told: its own, a dialogue where nothing in it is a tale, else one of a tale's ways (a
-- different one each time, where the commentary is there to choose)
function G.PatternOf(script)
    if script.pattern and G.PATTERNS[script.pattern] then return script.pattern end
    local tale = false
    for _, line in ipairs(script.lines) do if line.kind == "tale" then tale = true end end
    if not tale then return "dialogue" end
    if G.random then
        return G.MONOLOGUE[math.min(#G.MONOLOGUE, math.floor(G.random() * #G.MONOLOGUE) + 1)]
    end
    local C = ns.Commentary
    if C and C.Pick then return C.Pick("stage:monologue", G.MONOLOGUE) end
    return G.MONOLOGUE[math.random(#G.MONOLOGUE)]
end

-- Where a frame is on screen, from the centre, in the stage's measure: the frame and what it draws around it
-- (its words, its shades), as left, right, top, bottom. Nil where the game cannot say.
function G.Taken(f)
    local ss = Num(Try(stage.GetEffectiveScale, stage)) or 1
    local k = (Num(Try(f.GetEffectiveScale, f)) or ss) / ss
    local l, r, t, b
    local function Add(o)
        if not ns.ShownPlain(o) then return end
        local x1, x2 = Num(Try(o.GetLeft, o)), Num(Try(o.GetRight, o))
        local y1, y2 = Num(Try(o.GetBottom, o)), Num(Try(o.GetTop, o))
        if not (x1 and x2 and y1 and y2) or x2 <= x1 or y2 <= y1 then return end   -- (nothing drawn: no room taken)
        l, r = math.min(l or x1, x1), math.max(r or x2, x2)
        b, t = math.min(b or y1, y1), math.max(t or y2, y2)
    end
    Add(f)
    if not l then return nil end
    local got = { pcall(f.GetRegions, f) }
    if got[1] then for i = 2, #got do Add(got[i]) end end
    local w, h = G.w or 1365, G.h or 768
    return l * k - w / 2, r * k - w / 2, t * k - h / 2, b * k - h / 2
end

-- A line that would cover one of the HUD's frames (G.CLEAR) moves up or down out of its way: away from it,
-- towards the middle of the screen
function G.Clear(s)
    for _, name in ipairs(G.CLEAR) do
        local f = rawget(_G, name)
        if ns.ShownPlain(f) then
            local fl, fr, ft, fb = G.Taken(f)
            local l, r, t, b = G.Bounds(s)
            if fl and l < fr + G.GAP and r > fl - G.GAP and b < ft + G.GAP and t > fb - G.GAP then
                if (ft + fb) / 2 < (t + b) / 2 then s.y = s.y + (ft + G.GAP - b)      -- under the line: up
                else s.y = s.y - (t - fb + G.GAP) end                                  -- over it: down
                s.cleared = name
            end
        end
    end
    if s.cleared then                                     -- (never off the screen, whatever stands in the way)
        local _, _, t, b = G.Bounds(s)
        local edge = (G.h or 768) / 2 - 8
        if t > edge then s.y = s.y - (t - edge) elseif b < -edge then s.y = s.y + (-edge - b) end
    end
end

local function Put(s, line, spot)
    s.point, s.x, s.y = G.Spot(spot[1], spot[2])
    s.spot = G.ACROSS[spot[1]] .. ", " .. G.DOWN[spot[2]]
    local color = G.COLORS[line.kind] or G.COLORS.tale
    local text = line.text
    if line.kind == "said" then text = L["“%s”"]:format(text) end
    s.text:SetWidth(G.wide)
    s.text:SetText(text)
    s.text:SetTextColor(color[1], color[2], color[3])
    s:SetSize(G.wide, N.Height(s.text, G.SIZE, G.wide))
    s.cleared = nil
    G.Clear(s)
    s.title:SetText(line.title or "")
    if line.title then s.title:Show() else s.title:Hide() end
    if line.kind == "said" then
        s.face:Show()
        N.Draw(s.face, N.Me())
        N.Talk(s.face)
    else
        s.face:Hide()
    end
    s.line = line
    s:SetAlpha(0)
    s:Show()
end

local function Place(s, alpha, rise)
    s:ClearAllPoints()
    s:SetPoint(s.point or "CENTER", stage, "CENTER", s.x, s.y - (rise or 0))
    s:SetAlpha(alpha)
end

---------------------------------------------------------------------------
-- Telling
---------------------------------------------------------------------------
local function SlotOf(i) return G.slots[(i - 1) % G.SLOTS + 1] end

local function Finish(finished)
    local now = G.now
    if not now then return end
    G.now = nil
    driver:SetScript("OnUpdate", nil)
    if stage then
        for _, s in ipairs(G.slots) do s:Hide(); s.face:Hide(); s.line = nil end
        stage:Hide()
    end
    local script = now.script
    ns.Note("stage: %s after line %d of %d", finished and "told" or ("stopped (" .. tostring(now.why) .. ")"),
        now.i, #script.lines)
    if script.onDone then
        local ok, err = pcall(script.onDone, finished and true or false, now.i, #script.lines)
        if not ok then ns.Error(err) end
    end
end

local function Next()
    local now = G.now
    now.i = now.i + 1
    now.at = GetTime()
    local line = now.script.lines[now.i]
    now.hold = G.Hold(line)
    local pattern = G.PATTERNS[now.pattern]
    Put(SlotOf(now.i), line, pattern[(now.i - 1) % #pattern + 1])
    -- a 3D portrait keeps its own alpha and cannot dim with its line: it goes as the next line comes
    if now.i > 1 then SlotOf(now.i - 1).face:Hide() end
end

local function Paint(t)
    local now = G.now
    local calm = ns.Calm and ns.Calm()
    local k = Clamp01(t / G.IN)
    local newest = SlotOf(now.i)
    Place(newest, k, calm and 0 or G.RISE * (1 - Ease(k)))
    if now.i > 1 then Place(SlotOf(now.i - 1), 1 - (1 - G.OLDER) * k) end
    if now.i > 2 then
        local gone = SlotOf(now.i - 2)
        local a = G.OLDER * (1 - Clamp01(t / G.OUT))
        if a <= 0 then gone:Hide() else Place(gone, a) end
    end
end

local since = 0
local Tick = ns.Protect(function(_, dt)
    local now = G.now
    if not now then driver:SetScript("OnUpdate", nil); return end
    local script, t = now.script, GetTime()
    if script.alive and not script.alive() then now.why = "the moment passed"; return Finish(false) end
    since = since + (dt or 0)
    local look = since >= 0.3
    if look then since = 0 end
    if now.paused then
        if not look then return end
        local limit = now.paused == "you" and G.YOURS or G.STALE
        if t - now.pausedAt > limit then now.why = "put away too long"; return Finish(false) end
        if now.paused == "combat" then
            if Fighting() then now.calmAt = nil
            else
                now.calmAt = now.calmAt or t
                if t - now.calmAt >= G.CALM then G.Resume() end
            end
        elseif now.paused == "window" then
            if not G.WindowOpen() then G.Resume() end
        end
        return
    end
    if Fighting() then return G.Pause("combat") end
    if look and not script.overWindows and G.WindowOpen() then return G.Pause("window") end
    stage:SetAlpha(ns.ShownPlain(UIParent) and 1 or 0)                 -- (the whole interface hidden: this too)
    if now.ending then
        local a = 1 - (t - now.ending) / G.OUT
        if a <= 0 then return Finish(true) end
        for _, s in ipairs(G.slots) do
            if s:IsShown() then s:SetAlpha(math.min(s:GetAlpha(), a)); s.face:Hide() end
        end
        return
    end
    local gone = t - now.at
    if gone >= now.hold then
        if now.i < #script.lines then Next(); Paint(0) else now.ending = t end
        return
    end
    Paint(gone)
end)

-- script = { lines = { { kind = "tale" | "thought" | "said", text, title = over the line }, ... },
--            alive = function: false ends it (the moment it was for has passed),
--            overWindows = true: it does not wait for windows to close,
--            onDone = function(finished, the line reached, how many lines) }
-- Returns whether it began. Nothing while another is being told, in a fight, or with the narrative off.
function G.Play(script)
    if not (N.On() and type(script) == "table" and script.lines and #script.lines > 0) then return false end
    if G.now or Fighting() then return false end
    G.Layout()
    G.now = { script = script, i = 0, pattern = G.PatternOf(script) }
    since = 0
    Next()
    Paint(0)
    stage:SetAlpha(1)
    stage:Show()
    driver:SetScript("OnUpdate", Tick)
    return true
end

function G.Playing() return G.now ~= nil end
function G.Paused() return G.now and G.now.paused or nil end

-- Put away, to pick up at the same line: why = "combat", "window" (both pick up by themselves) or "you"
function G.Pause(why)
    local now = G.now
    if not now or now.paused then return false end
    now.paused, now.pausedAt, now.calmAt = why or "you", GetTime(), nil
    for _, s in ipairs(G.slots) do s.face:Hide() end
    stage:Hide()
    ns.Note("stage: put away (%s) at line %d", now.paused, now.i)
    return true
end

function G.Resume()
    local now = G.now
    if not (now and now.paused) or Fighting() then return false end
    now.paused, now.pausedAt, now.calmAt, now.ending = nil, nil, nil, nil
    now.at = GetTime()                                    -- (the line you were on, from its start)
    local s = SlotOf(now.i)
    if s.line and s.line.kind == "said" then s.face:Show() end
    stage:Show()
    Paint(0)
    return true
end

-- Yours to press: put away, or back
function G.Toggle()
    local now = G.now
    if not now then return nil end
    if now.paused then
        now.paused = "you"                                -- (whatever put it away: you asked for it back)
        return G.Resume() and "resumed" or nil
    end
    return G.Pause("you") and "paused" or nil
end

function G.Stop(why)
    if not G.now then return false end
    G.now.why = why or "stopped"
    Finish(false)
    return true
end

-- What can be read now (for the tests and the debug report): { { spot = "far left, top", kind, text, alpha, x, y,
-- left, right, top, bottom } }, the newest last
function G.Showing()
    local out = {}
    local now = G.now
    if not now or now.paused or not stage or not stage:IsShown() then return out end
    for i = math.max(1, now.i - 2), now.i do
        local s = SlotOf(i)
        if s:IsShown() and s.line == now.script.lines[i] then
            local left, right, top, bottom = G.Bounds(s)
            out[#out + 1] = { spot = s.spot, kind = s.line.kind, text = s.line.text, title = s.line.title,
                              alpha = s:GetAlpha(), x = s.x, y = s.y, left = left, right = right, top = top,
                              bottom = bottom, cleared = s.cleared }
        end
    end
    return out
end

function G.Describe()
    local now = G.now
    if not now then return "stage: quiet" end
    return ("stage: line %d of %d, as a %s%s"):format(now.i, #now.script.lines, tostring(now.pattern),
        now.paused and (" (put away: " .. now.paused .. ")") or "")
end

function G:Apply(run)
    if not (run and N.On()) then G.Stop("off") end
end

ns.RegisterModule("stage", G)

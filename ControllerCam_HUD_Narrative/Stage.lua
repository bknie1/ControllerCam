-- ControllerCam HUD: the stage. A few lines told across the screen like a dialogue, for a story your character
-- recalls or an exchange between what they say and what they think (Stories.lua tells them).
--   * Four spots: the screen less a margin all round (as tall as a film's black bars) is cut in four, and a spot
--     is the middle of each quarter, clear of your character in the centre and of the corners.
--   * The lines zig-zag: top left, bottom right, top right, bottom left, and round again. The newest is bright,
--     the one before it dimmed, the one before that gone: never more than two to read.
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
G.MIN, G.MAX = 5, 17             -- within these
G.CALM = 2                       -- a fight this long over, and it picks up again
G.STALE = 180                    -- put away for longer than this, it is dropped (yours to pause: G.YOURS)
G.YOURS = 900
G.SPOTS = { { -1, 1 }, { 1, -1 }, { 1, 1 }, { -1, -1 } }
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
    return ns.Clamp(G.BREATH + #tostring(text or "") / G.PACE, G.MIN, G.MAX)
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
    for i = 1, #G.SPOTS do
        local s = CreateFrame("Frame", nil, stage)
        s:SetSize(G.WIDE, 40)
        s.shade = s:CreateTexture(nil, "BACKGROUND")
        s.shade:SetTexture(ns.media.soft)
        s.shade:SetVertexColor(0, 0, 0, 1)
        s.shade:SetPoint("TOPLEFT", s, "TOPLEFT", -70, 34)
        s.shade:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", 70, -34)
        s.shade:SetAlpha(0.6)
        s.text = ns.FontString(s, G.SIZE, "LEFT")
        s.text:SetPoint("TOPLEFT", s, "TOPLEFT", 0, 0)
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

-- Where the four spots are on this screen, and how wide a line may be
function G.Layout()
    Build()
    local w = Num(Try(UIParent.GetWidth, UIParent)) or 1365
    local h = Num(Try(UIParent.GetHeight, UIParent)) or 768
    local scale = Num(Try(UIParent.GetEffectiveScale, UIParent))
    stage:SetScale((scale and scale > 0) and scale or 1)
    local margin = h * G.MARGIN
    local innerW, innerH = w - 2 * margin, h - 2 * margin
    G.wide = math.max(220, math.min(G.WIDE, innerW / 2 - 60 - G.FACE))
    for i, spot in ipairs(G.SPOTS) do
        local s = G.slots[i]
        s.x, s.y = spot[1] * innerW / 4, spot[2] * innerH / 4
    end
end

local function Put(s, line)
    local color = G.COLORS[line.kind] or G.COLORS.tale
    local text = line.text
    if line.kind == "said" then text = L["“%s”"]:format(text) end
    s.text:SetWidth(G.wide)
    s.text:SetText(text)
    s.text:SetTextColor(color[1], color[2], color[3])
    s:SetSize(G.wide, N.Height(s.text, G.SIZE, G.wide))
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
    s:SetPoint("CENTER", stage, "CENTER", s.x, s.y - (rise or 0))
    s:SetAlpha(alpha)
end

---------------------------------------------------------------------------
-- Telling
---------------------------------------------------------------------------
local function SlotOf(i) return G.slots[(i - 1) % #G.SPOTS + 1] end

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
    Put(SlotOf(now.i), line)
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
    G.now = { script = script, i = 0 }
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

-- What can be read now (for the tests and the debug report): { { spot, kind, text, alpha } }, the newest last
function G.Showing()
    local out = {}
    local now = G.now
    if not now or now.paused or not stage or not stage:IsShown() then return out end
    for i = math.max(1, now.i - 2), now.i do
        local s = SlotOf(i)
        if s:IsShown() and s.line == now.script.lines[i] then
            out[#out + 1] = { spot = (i - 1) % #G.SPOTS + 1, kind = s.line.kind, text = s.line.text,
                              title = s.line.title, alpha = s:GetAlpha(), x = s.x, y = s.y }
        end
    end
    return out
end

function G.Describe()
    local now = G.now
    if not now then return "stage: quiet" end
    return ("stage: line %d of %d%s"):format(now.i, #now.script.lines,
        now.paused and (" (put away: " .. now.paused .. ")") or "")
end

function G:Apply(run)
    if not (run and N.On()) then G.Stop("off") end
end

ns.RegisterModule("stage", G)

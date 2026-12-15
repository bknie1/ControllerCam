-- ControllerCam HUD: the stage. A few lines told across the screen like a dialogue, for a story your character
-- recalls or an exchange between what they say and what they think (Stories.lua tells them).
--   * Where a line stands: in the room left when a story starts. First a safe margin all round (G.SIDE, G.TOP,
--     G.BOTTOM); then every frame on screen that would be in the way (G.AVOID: the quest list, chat, the minimap
--     and buffs, the damage meter, the bars, the target's card...) is cut off, on whichever side costs the least
--     room. In three rows (top, middle, bottom) and five places across: far left, left, centre, right, far right.
--     A line at the top or the bottom keeps its edge to the room's, one far left or far right its side, so a long
--     line grows inwards. Where two columns do not fit side by side, one column down the middle (G.NARROW).
--   * Every story is told like a conversation (G.PATTERNS.dialogue): far left, then far right, back and forth
--     between the two columns, stepping down from the top to the bottom. The newest line is bright, the one
--     before it dimmed, the one before that gone: never more than two to read.
--   * While a story is told, out of a fight, what is not needed then fades away (G.FADE: the quest list, the
--     party and your own frame), leaving the width of the screen to it; all of it comes back at once when the
--     story ends or a fight begins. The target, a cast, a prompt and the bars are left alone. A switch: storyClear.
--   * A line stays as long as it takes to read, by its length.
--   * What is told is parchment, a thought is pale, what is said out loud is in quotes beside your portrait
--     (shown and hidden with its line: a 3D portrait does not fade with its frame).
-- Draws only: takes no clicks and no buttons, changes nothing of the game's. It is not under the game's screen
-- (UIParent), so a scene that fades the screen away (the camp fire's, a flight's) leaves it to be read.
-- Once begun it plays out: landing, a camp scene ending, the fishing pole put away, a window or the loot of a catch
-- leave it be. Only a fight puts it away (at once), and it picks up after where it was, with what was left of that
-- line (G.AGAIN at least); and you can pause it or put it off yourself.
-- With Reduce animations on a line fades in where it stands and nothing moves.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local N = ns.Narrative
local G = { slots = {} }
ns.Stage = G

G.SIDE = 0.18                    -- the safe margin at each side: this share of the screen's width,
G.TOP, G.BOTTOM = 0.15, 0.15     -- and at the top and the bottom, of its height
-- the frames a line keeps clear of, measured as a story starts (shown, and not faded out of sight)
G.AVOID = { "ObjectiveTrackerFrame", "QuestWatchFrame", "WatchFrame", "ChatFrame1", "GeneralDockManager",
            "ChatFrame1EditBox", "MinimapCluster", "BuffFrame", "DebuffFrame", "DamageMeter", "DamageMeterFrame",
            "GamepadMainActionBarFramePageUnit", "MainMenuBar", "MainActionBar", "MultiBarBottomLeft",
            "MultiBarBottomRight", "MultiBarRight", "MultiBarLeft", "PlayerCastingBarFrame",
            "ControllerCamHUD_CastBar", "TargetFrame", "FocusFrame", "ControllerCamHUD_target",
            "ControllerCamHUD_focus", "ControllerCamHUD_FarmList", "ControllerCamHUD_Compass" }
G.NARROW = 240                   -- a line narrower than this: one column, not two
-- what fades while a story is told: the quest list, your frame and your party's (the HUD's party frames fade
-- themselves, by ns.StoryShade: they set their own alpha as they go)
G.FADE = { "ObjectiveTrackerFrame", "QuestWatchFrame", "WatchFrame", "ControllerCamHUD_FarmList",
           "ControllerCamHUD_Compass", "PlayerFrame", "PetFrame", "ControllerCamHUD_player", "ControllerCamHUD_pet",
           "ControllerCamHUD_vertical", "ControllerCamHUD_vpet", "ControllerCamHUD_Marks", "PartyFrame",
           "CompactPartyFrame" }
G.FADING = 0.6                   -- seconds to fade them away
G.BACK = 0.4                     -- and to bring them back once the story is over (a fight: at once)
G.WIDE = 360                     -- a line is at most this wide
G.SIZE = 12
G.FACE = 36                      -- your portrait, beside what is said out loud
G.IN, G.OUT = 0.7, 0.9           -- a line's fading in, and out
G.RISE = 12                      -- it comes up this far as it fades in
G.OLDER = 0.5                    -- the line before the newest: this dim
G.PACE = 17                      -- reading: letters a second,
G.BREATH = 2                     -- and this long besides,
G.MIN, G.MAX = 5, 17             -- within these;
G.NOTICE = 3                     -- and what your character says or thinks this much more: it comes up unlooked-for
                                 -- (a tale's passages are read as they follow one another)
G.CALM = 2                       -- a fight this long over, and it picks up again,
G.AGAIN = 3                      -- with the rest of the line it was on, and this long of it at least
G.STALE = 180                    -- put away for longer than this, it is dropped (yours to pause: G.YOURS)
G.YOURS = 900
-- Held this long while a story is on screen, it is skipped: right on the d-pad, the hold that skips a quest's voice
-- in quest talk. Only watched, never bound, so a tap is still the game's. A hold begun before the story is let go
-- of first. Not while a menu or pop-up of the game's is open, where right moves its cursor (G.BUSY).
G.HOLD_KEY = "PADDRIGHT"
G.HOLD = 1
G.BUSY = { "GameMenuFrame", "StaticPopup1", "StaticPopup2", "DropDownList1", "DropDownList2" }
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
    single = { { 2, 1 }, { 2, 3 } },              -- (no room for two columns: down the middle, top then bottom)
}
G.COLORS = { tale = N.SAYS, thought = { 0.68, 0.75, 0.84 }, said = { 1, 0.95, 0.82 },
             overheard = { 0.80, 0.86, 0.74 } }   -- (other people's words: a passenger's, a stranger's)

local Num, Try = N.Num, N.Try
local function Clamp01(k) return math.max(0, math.min(1, k)) end
local function Ease(k) k = Clamp01(k); return 1 - (1 - k) * (1 - k) * (1 - k) end

local function Fighting()
    return ns.Yes(Try(InCombatLockdown)) or ns.Yes(Try(UnitAffectingCombat, "player"))
end
G.Fighting = Fighting

-- How long a line stays, by its length
function G.Hold(line)
    local text = type(line) == "table" and line.text or line
    local kind = type(line) == "table" and line.kind
    local notice = (kind == "said" or kind == "thought" or kind == "overheard") and G.NOTICE or 0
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
    -- the hold that skips: a thin bar under the newest line, filling as right is held
    G.bar = stage:CreateTexture(nil, "OVERLAY")
    G.bar:SetTexture(ns.media.bar)
    G.bar:SetVertexColor(N.GOLD[1], N.GOLD[2], N.GOLD[3], 0.8)
    G.bar:SetHeight(2)
    G.bar:Hide()
end

-- The room inside the margin on this screen (half of it each way from the centre), and how wide a line may be:
-- three side by side across it, with room for your portrait beside the far left one
function G.Layout()
    Build()
    local w = Num(Try(UIParent.GetWidth, UIParent)) or 1365
    local h = Num(Try(UIParent.GetHeight, UIParent)) or 768
    local scale = Num(Try(UIParent.GetEffectiveScale, UIParent))
    stage:SetScale((scale and scale > 0) and scale or 1)
    G.w, G.h = w, h
    -- the room, from the middle of the screen: left and bottom below zero
    local left, right = -w / 2 + w * G.SIDE, w / 2 - w * G.SIDE
    local top, bottom = h / 2 - h * G.TOP, -(h / 2 - h * G.BOTTOM)
    G.avoided = {}
    for _, name in ipairs(G.AVOID) do
        local f = rawget(_G, name)
        local seen = f and ns.ShownPlain(f) and (Num(Try(f.GetEffectiveAlpha, f)) or 1) > 0.05
        local l, r, t, b
        if seen then l, r, t, b = G.Taken(f) end
        if l and l < right + G.GAP and r > left - G.GAP and b < top + G.GAP and t > bottom - G.GAP then
            -- in the way: cut it off on the side that leaves the most room
            local best, cut
            local function Try1(nl, nr, nt, nb, side)
                if nr - nl < 60 or nt - nb < 60 then return end
                local area = (nr - nl) * (nt - nb)
                if not best or area > best then best, cut = area, { nl, nr, nt, nb, side } end
            end
            Try1(left, right, top, t + G.GAP, "under it")             -- (the room starts above it)
            Try1(left, right, b - G.GAP, bottom, "over it")
            Try1(r + G.GAP, right, top, bottom, "beside it")
            Try1(left, l - G.GAP, top, bottom, "beside it")
            if cut then
                left, right, top, bottom = cut[1], cut[2], cut[3], cut[4]
                G.avoided[#G.avoided + 1] = name
            end
        end
    end
    G.left, G.right, G.top, G.bottom = left, right, top, -bottom      -- (bottom: how far down, as a distance)
    G.hx = (right - left) / 2
    G.hy = (top - bottom) / 2                                         -- (half the room, top to bottom)
    G.wide = math.min(G.WIDE, (right - left - G.FACE - 10) / 2 - 10)
    G.single = G.wide < G.NARROW                                      -- two columns do not fit: one
    if G.single then G.wide = math.max(160, math.min(G.WIDE, right - left - 20)) end
end

-- A place on the stage: the point of the line that stands there (its edge to the margin), and where that is
G.TITLE = 22                     -- room above a line at the top for a tale's name
function G.Spot(across, down)
    local left, right, top, bottom = G.left or -500, G.right or 500, G.top or 300, G.bottom or 300
    local mid = (left + right) / 2
    local h, x = "", mid
    if across == 0 then h, x = "LEFT", left + G.FACE + 10
    elseif across == 4 then h, x = "RIGHT", right
    elseif across == 1 then x = mid - (right - left) / 4
    elseif across == 3 then x = mid + (right - left) / 4 end
    local v, y = "", (top - bottom) / 2
    if down == 1 then v, y = "TOP", top - G.TITLE
    elseif down == 3 then v, y = "BOTTOM", -bottom end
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

-- The way a script is told: its own where it names one, else as a conversation
function G.PatternOf(script)
    if script.pattern and G.PATTERNS[script.pattern] then return script.pattern end
    return G.single and "single" or "dialogue"
end

---------------------------------------------------------------------------
-- The screen cleared for a story: what is not needed then fades (G.FADE), and comes back when it is over
---------------------------------------------------------------------------
G.faded, G.shade = {}, 0

local function Clearing()
    return ns.db and ns.db.storyClear ~= false
end

-- How much of what fades for a story is still to be seen: 1 all of it, 0 none (for frames that set their own
-- alpha, the HUD's party frames and the screen fade's: they multiply theirs by it)
function ns.StoryShade() return 1 - (G.shade or 0) end
-- Whether a frame is one of those that fade for a story
function ns.StoryFades(f)
    for _, name in ipairs(G.FADE) do if rawget(_G, name) == f then return true end end
    return false
end

local function Fade(dt)
    if not Clearing() then return end
    G.shade = math.min(1, (G.shade or 0) + (dt or 0) / G.FADING)
    local rest = ns.Rest and ns.Rest.frames or {}
    for _, name in ipairs(G.FADE) do
        local f = rawget(_G, name)
        if f and f.SetAlpha and rest[f] == nil and (G.faded[f] or ns.ShownPlain(f)) then   -- (the screen fade's
            -- own frames it fades itself, by ns.StoryShade: it puts its alpha back on them as it goes)
            if G.faded[f] == nil then G.faded[f] = Num(Try(f.GetAlpha, f)) or 1 end
            f:SetAlpha(G.faded[f] * (1 - G.shade))
        end
    end
end

-- All of it as it is to be seen now: by how much of the story's shade is left
local function Shaded()
    local k = 1 - (G.shade or 0)
    for f, a in pairs(G.faded) do pcall(f.SetAlpha, f, a * k) end
    local R = ns.Rest                                    -- (the screen fade's own frames, as it has them)
    if R and R.frames then
        for f, base in pairs(R.frames) do
            if ns.StoryFades(f) and not (R.muted and R.muted[f]) then
                pcall(f.SetAlpha, f, base * (R.active and R.alpha or 1) * k)
            end
        end
    end
end

-- All of it back as it was: at once, or (soft: the story is over, nothing presses) over G.BACK, the way it
-- went. A fight meanwhile brings the rest back at once.
local back = CreateFrame("Frame")
local Return
function G.Unfade(soft)
    back:SetScript("OnUpdate", nil)
    if soft and (G.shade or 0) > 0 and not Fighting() then
        back:SetScript("OnUpdate", Return)
        return
    end
    G.shade = 0
    Shaded()
    G.faded = {}
end
Return = ns.Protect(function(_, dt)
    G.shade = math.max(0, (G.shade or 0) - (dt or 0) / G.BACK)
    if G.shade <= 0 or Fighting() then return G.Unfade() end
    Shaded()
end)
-- (a story begun or taken up while the last one's screen was still coming back: it fades on from there)
function G.Refade() back:SetScript("OnUpdate", nil) end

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
                -- up over it, or down under it: whichever keeps the line in the stage's room, the shorter
                -- way where both do
                local up, down = ft + G.GAP - b, t - fb + G.GAP
                local upFits = t + up <= (G.top or math.huge) + 0.5
                local downFits = b - down >= -(G.bottom or math.huge) - 0.5
                if upFits and (not downFits or up <= down) then s.y = s.y + up
                elseif downFits then s.y = s.y - down
                elseif up <= down then s.y = s.y + up else s.y = s.y - down end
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
    if line.kind == "said" or line.kind == "overheard" then text = L["“%s”"]:format(text) end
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
    if s.face:IsShown() then N.ModelAlpha(s.face, alpha) end      -- (a 3D portrait does not fade with its line)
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
    G.Unfade(true)
    if stage then
        for _, s in ipairs(G.slots) do s:Hide(); s.face:Hide(); s.line = nil end
        if G.bar then G.bar:Hide() end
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

-- Back from being put away: how far in again, 0-1 (1 the rest of the time). The line it was on is well into its
-- hold by then, so without this everything stood there at full strength in one frame.
local function Back()
    local now = G.now
    if not (now and now.back) then return 1 end
    local k = Clamp01((GetTime() - now.back) / G.IN)
    if k >= 1 then now.back = nil end
    return k
end

local function Paint(t)
    local now = G.now
    local calm = ns.Calm and ns.Calm()
    local k = Clamp01(t / G.IN)
    local newest = SlotOf(now.i)
    Place(newest, k, calm and 0 or G.RISE * (1 - Ease(math.min(k, Back()))))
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
    if ns.InBattleground() then G.Stop("battleground"); return end   -- (one being told as you go in: stops)
    local script, t = now.script, GetTime()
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
        end
        return
    end
    if Fighting() then return G.Pause("combat") end
    if G.HoldWatch(dt) then return end
    stage:SetAlpha(ns.ShownPlain(UIParent) and Back() or 0)            -- (the whole interface hidden: this too)
    Fade(dt)
    if now.ending then
        local a = 1 - (t - now.ending) / G.OUT
        if a <= 0 then return Finish(true) end
        for _, s in ipairs(G.slots) do
            if s:IsShown() then
                local v = math.min(s:GetAlpha(), a)
                s:SetAlpha(v)
                -- its portrait goes with it where a model can be faded; where not, it is put away first
                if s.face:IsShown() and not N.ModelAlpha(s.face, v) then s.face:Hide() end
            end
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
--            onDone = function(finished, the line reached, how many lines) }
-- Returns whether it began. Nothing while another is being told, in a fight, or with the narrative off.
function G.Play(script)
    if not (N.On() and type(script) == "table" and script.lines and #script.lines > 0) then return false end
    if G.now or Fighting() or ns.InBattleground() then return false end   -- (never in a battleground)
    if not N.MayTell(script.rank, script.asked) then return false end   -- (one pace for all of it: Narrative.lua)
    N.Told()
    G.Layout()
    G.now = { script = script, i = 0, pattern = G.PatternOf(script) }
    G.now.letGo = ns.KeyHeld(G.HOLD_KEY)                   -- (held already: not a hold to skip this one)
    G.Refade()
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

-- Put away, to pick up where it was: why = "combat" (picks up by itself once the fight is over) or "you"
function G.Pause(why)
    local now = G.now
    if not now or now.paused then return false end
    now.paused, now.pausedAt, now.calmAt = why or "you", GetTime(), nil
    now.left = now.ending and 0 or math.max(0, (now.hold or 0) - (GetTime() - (now.at or GetTime())))
    G.Unfade()                                            -- (a fight, or you: everything back at once)
    for _, s in ipairs(G.slots) do s.face:Hide() end
    stage:Hide()
    ns.Note("stage: put away (%s) at line %d", now.paused, now.i)
    return true
end

function G.Resume()
    local now = G.now
    if not (now and now.paused) or Fighting() then return false end
    now.paused, now.pausedAt, now.calmAt, now.ending = nil, nil, nil, nil
    -- the line you were on, for what was left of it (G.AGAIN at least: it has been out of sight a while)
    now.at = GetTime() - math.max(0, (now.hold or 0) - math.max(now.left or 0, G.AGAIN))
    now.back = GetTime()                                  -- (it fades and rises in again: Back, above)
    G.Refade()
    local s = SlotOf(now.i)
    if s.line and s.line.kind == "said" then s.face:Show() end
    stage:SetAlpha(0)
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

-- A menu or pop-up of the game's open (or a question of ours), where right on the d-pad moves its cursor: its name
function G.Busy()
    for _, name in ipairs(G.BUSY) do
        if ns.ShownPlain(rawget(_G, name)) then return name end
    end
    if ns.Dialog and ns.Dialog.visible then return "a question of ours" end
    return nil
end

-- The bar under the newest line: k of it filled, 0 hidden
function G.HoldShow(k)
    local bar, now = G.bar, G.now
    if not bar then return end
    if not (k and k > 0 and now) then bar:Hide(); return end
    local s = SlotOf(now.i)
    local w = Num(Try(s.GetWidth, s)) or G.WIDE
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", s, "BOTTOMLEFT", 0, -6)
    bar:SetWidth(math.max(1, w * math.min(1, k)))
    bar:Show()
end

-- Each frame: right held fills the bar, then the story is skipped. True when it was.
function G.HoldWatch(dt)
    local now = G.now
    local down = ns.KeyHeld(G.HOLD_KEY)
    if now.letGo then now.letGo = down or nil end         -- (a hold from before the story: let go of first)
    if not down or now.letGo or now.ending or G.Busy() then
        if now.holding then G.HoldShow(0) end
        now.holding = nil
        return false
    end
    now.holding = (now.holding or 0) + (dt or 0)
    if now.holding < G.HOLD then G.HoldShow(now.holding / G.HOLD); return false end
    G.HoldShow(0)
    G.skipped = (G.skipped or 0) + 1
    G.Stop("skipped")
    return true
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
    return ("stage: line %d of %d, as a %s%s; room %.0f to %.0f across, %.0f to %.0f down (of %.0f by %.0f), "
        .. "lines %.0f wide; kept clear of: %s"):format(now.i, #now.script.lines, tostring(now.pattern),
        now.paused and (" (put away: " .. now.paused .. ")") or "", G.left or 0, G.right or 0, G.top or 0,
        -(G.bottom or 0), G.w or 0, G.h or 0, G.wide or 0,
        (G.avoided and #G.avoided > 0) and table.concat(G.avoided, ", ") or "nothing in the way")
        .. ("; skipped with a hold %d times"):format(G.skipped or 0)
end

function G:Apply(run)
    if not (run and N.On()) then G.Stop("off") end
end

ns.RegisterModule("stage", G)

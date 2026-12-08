-- ControllerCam HUD: swing timer (an option, off to begin with).
-- Slim bars on your own frame that fill from one swing of your weapon to the next, with no numbers: upright
-- beside the vertical bars, or two fine lines over the player frame.
--   main hand   ivory
--   ranged      sand; it takes the main hand's place while you shoot (only one of the two runs at a time)
--   off hand    steel blue, a second bar, only with a weapon in your off hand
-- A bar brightens as its swing comes up, and as the blow goes out it flashes and a small light bursts at its
-- end, to be seen out of the corner of your eye (the light stays away with Reduce animations).
--
-- Where the swings come from:
--   * shots: your Auto Shot or wand going off (UNIT_SPELLCAST_SUCCEEDED);
--   * the combat log, where addons may read it: every swing, and which hand it was;
--   * where they may not (WoW Forever): the game's hit event for your target. It does not say who struck, nor
--     with which hand, so a blow counts as your swing only when a hand of yours was due (or had not swung yet),
--     and it is given to the hand that was due first. A blow that comes while both hands are mid-swing is an
--     ability's, your pet's or somebody else's and is left alone. In a group this can be fooled by another's
--     blow landing just as yours was due.
-- A bar that is full and dim is a swing that is ready and waiting (out of reach, say). Haste that comes or goes
-- mid-swing keeps the share already filled.

local ADDON, ns = ...

local SW = { active = false, melee = false, shooting = false, heard = 0, taken = 0, passed = 0 }
ns.Swing = SW

ns.RegisterSetting({
    key = "swingTimer", kind = "boolean", default = false, command = "swing", section = "Frames",
    label = "Swing timer",
    tip = "slim bars on your own frame that fill from one swing to the next, to time abilities and shots between them: main hand, ranged in its place while you shoot, and off hand with a second weapon. Each flashes as its blow goes out",
})

SW.COLORS = {
    main   = { 0.93, 0.91, 0.85 },
    off    = { 0.58, 0.67, 0.80 },
    ranged = { 0.86, 0.72, 0.46 },
}
SW.TOLERANCE = 0.3              -- a blow this close before a hand is due is that hand's swing
SW.LOG_QUIET = 5                -- the log said nothing of you for this long: the hit event counts instead
SW.FLARE = 0.3                  -- how long the light at the bar's end lasts
SW.FADE = 0.2                   -- a bar's fading in as you start to swing, and out once the fight is over
SW.UP = { main = 3, off = 2, gap = 2, from = 3, cast = 6 }     -- upright: widths, and how far from the power bar
SW.FLAT = { h = 2, gap = 2, above = 3 }                         -- over the player frame
-- Auto Shot, a wand's Shoot, Shoot Bow / Gun / Crossbow, Throw
SW.SHOTS = { [75] = true, [5019] = true, [2480] = true, [7918] = true, [7919] = true, [2764] = true, [3018] = true }
SW.DEMO = { main = 2.2, off = 1.6 }

local hands = { main = {}, off = {}, ranged = {} }     -- start, stop (nil: has not swung), landed
SW.hands = hands
local speed = {}                                       -- seconds a swing: main, off (nil: no weapon there), ranged
SW.speed = speed
local native = { shows = 0, hides = 0, gaps = {}, via = {} }     -- what the game's own timer was seen to do
local gameBars = {}                                    -- the game's own swing bars, as read (further down)
local spy = { api = {}, calls = {}, events = {}, order = {} }   -- what feeds those bars, as found out (further down)
local AskApi
SW.native = native

---------------------------------------------------------------------------
-- Timing
---------------------------------------------------------------------------
local function Seconds(v)
    if ns.IsSecret(v) or type(v) ~= "number" or v <= 0 then return nil end
    return v
end

-- A hand's swing is this long now: one that is running keeps the share it has filled
local function SetSpeed(which, new)
    local old = speed[which]
    speed[which] = new
    local h = hands[which]
    if not (new and old and h.stop and new ~= old) then return end
    local now = GetTime()
    if now >= h.stop then return end
    local done = (now - h.start) / (h.stop - h.start)
    h.stop = now + (1 - done) * new
    h.start = h.stop - new
end

function SW.ReadSpeeds()
    if UnitAttackSpeed then
        local ok, main, off = pcall(UnitAttackSpeed, "player")
        if ok then
            if Seconds(main) then SetSpeed("main", main) end
            if Seconds(off) then SetSpeed("off", off)
            elseif not ns.IsSecret(off) then                -- (kept secret: as it was; said to be none: none)
                speed.off = nil
                hands.off.start, hands.off.stop = nil, nil
            end
        end
    end
    if UnitRangedDamage then
        local ok, ranged = pcall(UnitRangedDamage, "player")
        if ok and Seconds(ranged) then SetSpeed("ranged", ranged) end
    end
end

local function Start(which, now)
    local s = speed[which]
    if not s then return false end
    local h = hands[which]
    h.start, h.stop, h.landed = now, now + s, now
    SW.taken = SW.taken + 1
    for _, set in pairs(SW.bars or {}) do
        local bar = set[which == "off" and "off" or "main"]
        if bar and bar:IsShown() then bar:Flash(0.3, SW.COLORS[which], 4) end
    end
    return true
end
SW.Start = Start

-- Due (or not yet swung): a blow now can be this hand's
local function Due(h, now)
    return not h.stop or now >= h.stop - SW.TOLERANCE
end

-- A physical blow of somebody's on your target, with no word on whose: yours when a hand was due
function SW.Blow(now)
    if not SW.melee or SW.shooting then SW.passed = SW.passed + 1; return nil end
    local m, o = hands.main, hands.off
    local mainDue = speed.main and Due(m, now)
    local offDue = speed.off and Due(o, now)
    local which
    if mainDue and offDue then
        -- the one that has waited longest; at the start of a fight, the main hand
        if not m.stop then which = "main"
        elseif not o.stop then which = "off"
        else which = (o.stop < m.stop) and "off" or "main" end
    elseif mainDue then which = "main"
    elseif offDue then which = "off" end
    if not which then SW.passed = SW.passed + 1; return nil end
    Start(which, now)
    return which
end

local function LogInfo()
    if type(CombatLogGetCurrentEventInfo) == "function" then return CombatLogGetCurrentEventInfo end
    if C_CombatLog and type(C_CombatLog.GetCurrentEventInfo) == "function" then return C_CombatLog.GetCurrentEventInfo end
end

local function FromLog()
    local info = LogInfo()
    if not info then return end
    local e = { info() }
    local sub, source = e[2], e[4]
    if ns.IsSecret(sub) or ns.IsSecret(source) or source == nil or source ~= ns.GUID("player") then return end
    local now = GetTime()
    SW.logAt = now
    if sub == "SWING_DAMAGE" or sub == "SWING_MISSED" then
        local off = e[sub == "SWING_DAMAGE" and 21 or 13]
        Start((ns.Yes(off) and speed.off) and "off" or "main", now)
    elseif sub == "SPELL_DAMAGE" or sub == "SPELL_MISSED" then
        -- a strike that goes out in a swing's place (Heroic Strike, Raptor Strike): a physical one of yours
        -- just as the main hand was due is that swing
        local m = hands.main
        if SW.melee and ns.Plain(e[14]) == 1 and m.stop and now >= m.stop - SW.TOLERANCE then Start("main", now) end
    end
end

local NOT_A_BLOW = { HEAL = true, ENERGIZE = true, DRAIN = true, LEECH = true }
local function FromUnit(unit, action, _, _, school)
    if unit ~= "target" or ns.IsSecret(action) or NOT_A_BLOW[action] then return end
    if SW.logAt and GetTime() - SW.logAt <= SW.LOG_QUIET then return end      -- the log is telling it, exactly
    school = ns.Plain(school)
    if type(school) == "number" and school ~= 1 then return end               -- a spell's, not a weapon's
    SW.Blow(GetTime())
end

local function Shot(spellID)
    local now = GetTime()
    local id = ns.Plain(spellID)
    local shot = type(id) == "number" and SW.SHOTS[id]
    -- its ID kept from us: while you are shooting, a cast going off as the next shot was due is that shot
    if not shot and id == nil and SW.shooting then shot = Due(hands.ranged, now) end
    if shot then
        SW.lastShot = now
        Start("ranged", now)
    end
end

local events = CreateFrame("Frame")
local EVENTS = { "PLAYER_ENTER_COMBAT", "PLAYER_LEAVE_COMBAT", "START_AUTOREPEAT_SPELL", "STOP_AUTOREPEAT_SPELL",
                 "UNIT_ATTACK_SPEED", "UNIT_RANGEDDAMAGE", "UNIT_INVENTORY_CHANGED", "PLAYER_EQUIPMENT_CHANGED",
                 "UNIT_SPELLCAST_SUCCEEDED", "UNIT_COMBAT", "PLAYER_ENTERING_WORLD", "PLAYER_DEAD" }
events:SetScript("OnEvent", ns.Protect(function(_, event, unit, a, b, c, d)
    SW.heard = SW.heard + 1
    SW.Wake()                                           -- (something of a swing: looked at every frame again)
    if event == "COMBAT_LOG_EVENT_UNFILTERED" then FromLog()
    elseif event == "UNIT_COMBAT" then FromUnit(unit, a, b, c, d)
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if unit == "player" then Shot(b) end
    elseif event == "PLAYER_ENTER_COMBAT" then SW.melee = true; SW.ReadSpeeds()
    elseif event == "PLAYER_LEAVE_COMBAT" then SW.melee = false
    elseif event == "START_AUTOREPEAT_SPELL" then SW.shooting = true; SW.ReadSpeeds()
    elseif event == "STOP_AUTOREPEAT_SPELL" then SW.shooting = false
    elseif event == "PLAYER_DEAD" then
        SW.melee, SW.shooting = false, false
        for _, h in pairs(hands) do h.start, h.stop = nil, nil end
    elseif event == "PLAYER_ENTERING_WORLD" and not native.hooked then SW.WatchNative(); SW.Spy(); SW.ReadSpeeds()
    elseif event == "PLAYER_ENTERING_WORLD" or unit == nil or unit == "player" or type(unit) == "number" then
        SW.ReadSpeeds()                                 -- haste, or another weapon in hand
    end
end))

---------------------------------------------------------------------------
-- The bars
---------------------------------------------------------------------------
local function AddFlare(bar, upright)
    local t = bar.over:CreateTexture(nil, "OVERLAY")
    t:SetTexture(ns.media.soft)
    t:SetBlendMode("ADD")
    t:SetAlpha(0)
    if upright then t:SetPoint("CENTER", bar, "TOP", 0, 0) else t:SetPoint("CENTER", bar, "RIGHT", 0, 0) end
    bar.flare = t
end

local function Build()
    local UF = ns.UnitFrames
    local v, p = UF.frames.vertical, UF.frames.player
    if not (v and p and v.power and p.health) then return false end
    SW.bars = {}
    local h = UF.LAYOUT.vertical.h
    local up = { upright = true }
    up.main = ns.CreateBar(v.visual, SW.UP.main, h, { vertical = true })
    up.off = ns.CreateBar(v.visual, SW.UP.off, h, { vertical = true })
    up.off:SetPoint("TOPLEFT", up.main, "TOPRIGHT", SW.UP.gap, 0)
    SW.bars.vertical = up
    local w = UF.LAYOUT.player.w
    local flat = {}
    flat.main = ns.CreateBar(p.visual, w, SW.FLAT.h)
    flat.main:SetPoint("BOTTOMLEFT", p.health, "TOPLEFT", 0, SW.FLAT.above)
    flat.off = ns.CreateBar(p.visual, w, SW.FLAT.h)
    flat.off:SetPoint("BOTTOMLEFT", flat.main, "TOPLEFT", 0, SW.FLAT.gap)
    SW.bars.player = flat
    for _, set in pairs(SW.bars) do
        for _, key in ipairs({ "main", "off" }) do
            local bar = set[key]
            bar.shadow:SetAlpha(0.2)
            bar.fill:SetMinMaxValues(0, 1)
            AddFlare(bar, set.upright)
            bar:Hide()
        end
    end
    return true
end

-- Beside the power bar, or past your upright cast bar where that is on
function SW.Place()
    local up = SW.bars and SW.bars.vertical
    if not up then return end
    local v = ns.UnitFrames.frames.vertical
    up.main:ClearAllPoints()
    up.main:SetPoint("TOPLEFT", v.power, "TOPRIGHT", SW.UP.from + (ns.db.castUpright and SW.UP.cast or 0), 0)
end

-- The room the upright bars take beside the vertical bars (the breath bar stands clear of them)
function SW.Room()
    if not (SW.active and SW.bars) then return 0 end
    return SW.UP.main + SW.UP.gap + SW.UP.off + 1
end

-- What a bar shows now: which hand, how far along (0..1), and whether it only waits
local function Inferred(which, now, attacking)
    local h = hands[which]
    if h.stop and now < h.stop then return (now - h.start) / (h.stop - h.start), false end
    if attacking and speed[which] then return 1, true end
    return nil
end

local function Draw(bar, which, part, waiting, now, calm)
    if not part then
        if bar:IsShown() then ns.FadeOut(bar, SW.FADE) end              -- (the fight is over: it fades)
        return
    end
    local c = SW.COLORS[which]
    if bar.hand ~= which then bar.hand = which; bar:SetColor(c[1], c[2], c[3]) end
    bar.fill:SetValue(part)
    bar.fill:SetAlpha(waiting and 0.45 or (0.55 + 0.45 * part))     -- brighter as the swing comes up
    if not bar:IsShown() or ns.Fading(bar) == "out" then ns.FadeIn(bar, SW.FADE) end
    local since = hands[which].landed and (now - hands[which].landed)
    if since and since < SW.FLARE and not calm then
        local k = since / SW.FLARE
        local size = 10 + 14 * k
        bar.flare:SetVertexColor(c[1], c[2], c[3], 1)
        bar.flare:SetSize(size, size)
        bar.flare:SetAlpha(0.9 * (1 - k))
    elseif bar.flare:GetAlpha() ~= 0 then
        bar.flare:SetAlpha(0)
    end
end

local function Demo(now)                                -- /cchud demo: both hands, swinging in turn
    for which, s in pairs(SW.DEMO) do
        speed[which] = speed[which] or s
        if not hands[which].stop or now >= hands[which].stop then Start(which, now) end
    end
end

-- Nothing to draw (no swing running, no auto-attack or shot, no bar up, no demo): the bars are looked at only
-- every SW.IDLE seconds. Anything the game says of a swing (the events above) ends that at once.
SW.IDLE = 0.25
local idleFor, idle = 0, false
local function Busy(now, demo)
    if demo or SW.demo or SW.melee or SW.shooting then return true end
    for _, h in pairs(hands) do
        if (h.stop and now < h.stop) or (h.landed and now - h.landed < SW.FLARE) then return true end
    end
    for _, b in pairs(gameBars) do
        if b.liveAt and now - b.liveAt < 1 then return true end        -- (one of the game's bars is moving)
    end
    for _, set in pairs(SW.bars) do
        if set.main:IsShown() or set.off:IsShown() then return true end
    end
    return false
end

function SW.Wake() idle = false end

local driver = CreateFrame("Frame")
local Tick
function SW.Tick() idle = false; Tick() end
Tick = ns.Protect(function(_, dt)
    if not SW.bars then return end
    if idle then
        idleFor = idleFor + (dt or 0)
        if idleFor < SW.IDLE then return end
    end
    idleFor = 0
    local UF = ns.UnitFrames
    local now = GetTime()
    local demo = UF.fake ~= nil
    if demo then Demo(now); SW.demo = true
    elseif SW.demo then                                 -- the demo is over: nothing of it stays
        SW.demo = nil
        for _, h in pairs(hands) do h.start, h.stop, h.landed = nil, nil, nil end
        speed.main, speed.off, speed.ranged = nil, nil, nil
        SW.ReadSpeeds()
    end
    local melee = SW.melee or demo
    if not demo then
        SW.ReadBars(now)
        SW.HideTheirs(now)
        if (SW.melee or SW.shooting) and (not spy.askedAt or now - spy.askedAt >= 1) then
            spy.askedAt = now
            AskApi("in a fight")
        end
    end
    -- a hand: by the game's own bar where that can be gone by, else as the HUD works it out
    local function State(which, at, attacking)
        if not demo then
            local part, waiting, known = SW.BarPart(which, at, attacking)
            if known then return part, waiting end
        end
        return Inferred(which, at, attacking)
    end
    -- the first bar: your shots while you shoot (or a last one still on its way), else your main hand
    local first = "main"
    local rp, rw = State("ranged", now, SW.shooting)
    if rp and (SW.shooting or not State("main", now, melee)) then first = "ranged" end
    local fp, fw
    if first == "ranged" then fp, fw = rp, rw else fp, fw = State("main", now, melee) end
    local op, ow
    if speed.off then op, ow = State("off", now, melee) end
    local calm = ns.Calm()
    for key, set in pairs(SW.bars) do
        if UF.frames[key].on then
            Draw(set.main, first, fp, fw, now, calm)
            Draw(set.off, "off", op, ow, now, calm)
        end
    end
    idle = not Busy(now, demo)
end)

function SW:Apply(run)
    local want = run and ns.db.swingTimer and true or false
    if want and not self.bars and not Build() then want = false end      -- (your frames are not there yet)
    if want then SW.Place() end
    if want == self.active then return end
    self.active = want
    events:UnregisterAllEvents()
    self.source = nil
    if not want then
        driver:SetScript("OnUpdate", nil)
        for _, set in pairs(self.bars or {}) do set.main:Hide(); set.off:Hide() end
        for _, h in pairs(hands) do h.start, h.stop, h.landed = nil, nil, nil end
        for k in pairs(gameBars) do gameBars[k] = nil end
        SW.HideTheirs()
        self.melee, self.shooting = false, false
        return
    end
    for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
    local log = LogInfo() and pcall(events.RegisterEvent, events, "COMBAT_LOG_EVENT_UNFILTERED")
    self.source = log and "log+unit" or "unit"
    SW.ReadSpeeds()
    SW.WatchNative()
    SW.Spy()
    driver:SetScript("OnUpdate", Tick)
end

---------------------------------------------------------------------------
-- The game's own swing timer round the aiming dot: watched, not followed
---------------------------------------------------------------------------
-- All that is known of it is its name: GamepadReticle.SwingTimer, a Frame, and the reticle's OnSwingTimerShow /
-- OnSwingTimerHide. Whether it shows once a fight or once a swing, and what feeds it, is not known, so for now the
-- HUD only listens (a post-hook runs after the game's own and changes nothing of it) and the debug report says
-- what was seen, against the swings the HUD worked out. If the report shows it comes up once a swing, its start
-- can be taken in place of the inference.
local function NativeFrame()
    local g = _G.GamepadReticle
    if type(g) ~= "table" then return nil, nil end
    local t = g.SwingTimer
    if type(t) == "table" and type(t.GetObjectType) == "function" then return g, t end
    return g, nil
end

-- What the frame looks like, in words (every call guarded: a secret or missing value is just left out)
local function Look(t)
    local out = {}
    local function Try(name)
        local fn = t[name]
        if type(fn) ~= "function" then return end
        local r = { pcall(fn, t) }
        if not table.remove(r, 1) then return end
        for i = 1, #r do
            if ns.IsSecret(r[i]) then r[i] = "secret"
            elseif type(r[i]) == "number" then r[i] = ("%.3f"):format(r[i])
            else r[i] = tostring(r[i]) end
        end
        out[#out + 1] = name .. " " .. table.concat(r, "/")
    end
    for _, name in ipairs({ "GetObjectType", "IsShown", "GetAlpha", "GetWidth", "GetHeight", "GetCooldownTimes",
                            "GetCooldownDuration", "GetMinMaxValues", "GetValue" }) do Try(name) end
    local ok, kids = pcall(function() return { t:GetChildren() } end)
    if ok and #kids > 0 then
        local names = {}
        for i, k in ipairs(kids) do
            local okType, ty = pcall(k.GetObjectType, k)
            names[i] = okType and tostring(ty) or "?"
        end
        out[#out + 1] = "children " .. table.concat(names, ",")
    end
    local okR, regions = pcall(function() return select("#", t:GetRegions()) end)
    if okR then out[#out + 1] = "regions " .. tostring(regions) end
    return table.concat(out, "; ")
end

---------------------------------------------------------------------------
-- The game's own swing bars: followed, where they can be read
---------------------------------------------------------------------------
-- WoW Forever has a swing bar of its own for each hand (Edit Mode: SwingTimerMainHandFrame,
-- SwingTimerOffHandFrame, and one for ranged), and the game knows exactly when each swing goes out. They are
-- big, and can be switched off in Edit Mode; the HUD's slim bars show the same thing from the same numbers.
-- What such a frame is made of is not known from here, so it is looked over for something that holds a least, a
-- most and a value (a status bar: the frame itself, a field of it, or a child), and that is read every frame:
--   * a value that moves is a swing under way, and the HUD's bar shows that share of it (a bar that runs down
--     is turned round);
--   * a value that jumps is the blow going out: the flash;
--   * a bar that has moved in the last while and now stands still is a swing ready and waiting.
-- A bar that never moves (the game may not keep a hidden one up to date), or keeps its numbers secret, is not
-- followed: that hand stays with what the HUD works out itself, and the debug report says which it was.
SW.BARS = { main = { "SwingTimerMainHandFrame" }, off = { "SwingTimerOffHandFrame" },
            ranged = { "SwingTimerRangedFrame", "SwingTimerRangeFrame", "SwingTimerRangedWeaponFrame" } }
SW.BAR_MOVING = 0.25            -- its value changed this lately: the swing is under way
SW.BAR_TRUST = 10               -- it moved this lately: what it shows is taken over the HUD's own working out
SW.BAR_JUMP = 0.5               -- a change of more than this share at once is the swing going out, not time passing
SW.gameBars = gameBars

-- Something that holds a least, a most and a value, and gives them when asked (a status bar)
local function IsMeter(f)
    if not (type(f) == "table" and type(f.GetMinMaxValues) == "function" and type(f.GetValue) == "function") then
        return false
    end
    local ok, lo, hi = pcall(f.GetMinMaxValues, f)
    return ok and (ns.IsSecret(lo) or (type(lo) == "number" and type(hi) == "number")) or false
end

-- The part of a frame that holds the numbers: itself, a field of it, a child, or a child's child
local function Meter(f, depth)
    if IsMeter(f) then return f end
    if (depth or 0) >= 2 then return nil end
    local found
    pcall(function()
        for _, v in pairs(f) do
            if not found and IsMeter(v) then found = v end
        end
    end)
    if found then return found end
    local ok, kids = pcall(function() return { f:GetChildren() } end)
    for _, k in ipairs(ok and kids or {}) do
        found = Meter(k, (depth or 0) + 1)
        if found then return found end
    end
end

local function FindBar(which)
    for _, name in ipairs(SW.BARS[which]) do
        local f = _G[name]
        if type(f) == "table" and type(f.GetObjectType) == "function" then return f, name end
    end
end

local function Landed(which, now)
    hands[which].landed = now
    for _, set in pairs(SW.bars or {}) do
        local bar = set[which == "off" and "off" or "main"]
        if bar and bar:IsShown() then bar:Flash(0.3, SW.COLORS[which], 4) end
    end
end

-- Read each of the game's bars once (every frame, while the timer is on)
function SW.ReadBars(now)
    for which in pairs(SW.BARS) do
        local b = gameBars[which]
        if not b then b = { swings = 0 }; gameBars[which] = b end
        if not b.meter and (not b.soughtAt or now - b.soughtAt >= 2) then
            b.soughtAt = now
            b.frame, b.name = FindBar(which)
            b.meter = b.frame and Meter(b.frame) or nil
        end
        if b.meter then
            local ok, lo, hi = pcall(b.meter.GetMinMaxValues, b.meter)
            local okV, v = pcall(b.meter.GetValue, b.meter)
            if not (ok and okV) then b.state = "would not answer"
            elseif ns.IsSecret(lo) or ns.IsSecret(hi) or ns.IsSecret(v) then b.state = "kept secret"
            elseif type(lo) ~= "number" or type(hi) ~= "number" or type(v) ~= "number" or hi <= lo then
                b.state = "no numbers"
            else
                local p = math.max(0, math.min(1, (v - lo) / (hi - lo)))
                if b.last and p ~= b.last then
                    local d = p - b.last
                    b.liveAt = now
                    if math.abs(d) < SW.BAR_JUMP then b.dir = d > 0 and 1 or -1
                    else                                            -- the blow went out
                        b.swings = b.swings + 1
                        Landed(which, now)
                    end
                end
                b.last = p
                b.part = (b.dir == -1) and (1 - p) or p
                b.state = b.liveAt and "read" or "never moved"
            end
        end
    end
end

-- The game's bars have to be switched on (Edit Mode) to be read: switched off they stand still. So that there are
-- not two sets on the screen, the game's are faded out of sight from the moment one of them is seen to move (not
-- before: until then nothing says the HUD can go by them), and come back when the swing timer is switched off,
-- and while Edit Mode is open, where they are placed.
function SW.HideTheirs(now)
    local want = false
    if SW.active then
        for _, b in pairs(gameBars) do
            if b.liveAt then want = true end
        end
    end
    if want then
        local m = _G.EditModeManagerFrame
        local ok, open = pcall(function() return m and m:IsShown() end)
        if ok and open then want = false end
    end
    if want == (SW.theirsHidden or false) then return end
    SW.theirsHidden = want
    for _, names in pairs(SW.BARS) do
        for _, name in ipairs(names) do
            if _G[name] then ns.SetBlizzardFaded(name, want) end
        end
    end
end

-- What the game's bar says of a hand: its share and whether it only waits, and true; or nothing when that bar
-- is not one to go by (then the HUD's own working out stands)
function SW.BarPart(which, now, attacking)
    local b = gameBars[which]
    if not (b and b.liveAt and b.part and now - b.liveAt < SW.BAR_TRUST) then return nil, nil, false end
    if now - b.liveAt < SW.BAR_MOVING then return b.part, false, true end
    if attacking then return 1, true, true end
    return nil, nil, true
end

-- Everything of the game's with "Swing" in its name: frames, functions, and what a namespace (C_...) holds.
-- Whatever feeds the game's bars is among them, and that could be asked directly.
local function SwingNames()
    local out = {}
    pcall(function()
        for k, v in pairs(_G) do
            if type(k) == "string" then
                if k:find("[Ss]wing") and not k:find("^ControllerCam") then
                    local kind = type(v)
                    if kind == "table" and type(v.GetObjectType) == "function" then
                        local ok, ty = pcall(v.GetObjectType, v)
                        kind = ok and tostring(ty) or "frame"
                    end
                    out[#out + 1] = k .. "=" .. kind
                elseif k:find("^C_") and type(v) == "table" then
                    for name, fn in pairs(v) do
                        if type(name) == "string" and name:find("[Ss]wing") then
                            out[#out + 1] = k .. "." .. name .. "=" .. type(fn)
                        end
                    end
                end
            end
        end
    end)
    table.sort(out)
    if #out > 40 then for i = #out, 41, -1 do out[i] = nil end end
    return #out > 0 and table.concat(out, ", ") or "nothing"
end

local function BarsLine()
    local parts = {}
    for _, which in ipairs({ "main", "off", "ranged" }) do
        local b = gameBars[which]
        if not (b and b.frame) then
            parts[#parts + 1] = which .. " no such frame"
        elseif not b.meter then
            parts[#parts + 1] = ("%s %s holds no bar to read (%s)"):format(which, b.name, Look(b.frame))
        else
            parts[#parts + 1] = ("%s %s %s, %d swings seen, runs %s, last moved %s (%s)"):format(which, b.name,
                b.state or "not read yet", b.swings, b.dir == -1 and "down" or (b.dir == 1 and "up" or "?"),
                b.liveAt and ("%.0f s ago"):format(GetTime() - b.liveAt) or "never", Look(b.meter))
        end
    end
    return table.concat(parts, " | ")
end

-- Which the HUD's bars went by, said plainly
local function Follows()
    local now, by = GetTime(), {}
    for _, which in ipairs({ "main", "off", "ranged" }) do
        local b = gameBars[which]
        if b and b.liveAt and now - b.liveAt < 60 then by[#by + 1] = which end
    end
    if #by == 0 then return "its own inference (the game's bars " .. (SW.theirsHidden and "hidden" or "left as they are") .. ")" end
    return "the game's bars for " .. table.concat(by, ", ") .. (#by < 3 and ", its own inference for the rest" or "")
        .. (SW.theirsHidden and "; the game's bars are faded out of sight" or "")
end

---------------------------------------------------------------------------
-- What feeds the game's swing bars: looked into, for the debug report
---------------------------------------------------------------------------
-- The game's bars stand still while they are switched off, so they cannot be read. What fills them can: the
-- game has C_SwingTimer, a manager frame and mixins for the bars. What those hold and do is not known from
-- here, so the HUD finds out while you fight and the report says it:
--   * every name in C_SwingTimer, and what each of its Get/Is/Has functions answers (asked with nothing, with
--     "player", and with 1, 2 and 3), out of a fight and once a second in one;
--   * every event the manager frame and the bars hear, with what came along;
--   * every method of the bars and the manager as the game calls it, with what it was given, and how long
--     after the swing the HUD had worked out.
-- Only asked and listened to (hooks run after the game's own code): nothing of the game's is changed.
SW.spy = spy

local function Sum(v, deep)
    if ns.IsSecret(v) then return "secret" end
    local t = type(v)
    if t == "number" then return ("%.3f"):format(v) end
    if t == "string" then return '"' .. v:sub(1, 24) .. '"' end
    if t == "boolean" or t == "nil" then return tostring(v) end
    if t == "table" and not deep then
        local out, n = {}, 0
        pcall(function()
            for k, x in pairs(v) do
                n = n + 1
                if n <= 8 then out[#out + 1] = tostring(k) .. "=" .. Sum(x, true) end
            end
        end)
        table.sort(out)
        return "{" .. table.concat(out, ",") .. (n > 8 and ",..." or "") .. "}"
    end
    return t
end

local function Sums(...)
    local out = {}
    for i = 1, math.min(6, select("#", ...)) do out[i] = Sum((select(i, ...))) end
    return table.concat(out, "/")
end

-- A thing seen: counted, its first and its latest form kept, and how long after the HUD's last swing start
local function Seen(book, name, what)
    local r = book[name]
    if not r then
        r = { n = 0, first = what }
        book[name] = r
        spy.order[#spy.order + 1] = name
    end
    r.n = r.n + 1
    r.last = what
    local latest
    for _, h in pairs(hands) do
        if h.start and (not latest or h.start > latest) then latest = h.start end
    end
    if latest then r.after = GetTime() - latest end
end

SW.ASK = { { "", nil }, { "player", "player" }, { "1", 1 }, { "2", 2 }, { "3", 3 } }
function AskApi(where)
    local api = _G.C_SwingTimer
    if type(api) ~= "table" then return end
    pcall(function()
        for name, fn in pairs(api) do
            if type(name) == "string" and type(fn) == "function"
               and (name:find("^Get") or name:find("^Is") or name:find("^Has") or name:find("^Can")) then
                for _, ask in ipairs(SW.ASK) do
                    local r = { pcall(fn, ask[2]) }
                    local key = ("%s(%s) %s"):format(name, ask[1], where)
                    if table.remove(r, 1) then
                        local what = #r > 0 and Sums(unpack(r)) or "nothing"
                        local had = spy.api[key]
                        if not had then spy.api[key] = { first = what, last = what, changes = 0 }
                        elseif had.last ~= what then had.last = what; had.changes = had.changes + 1 end
                    elseif not spy.api[key] then
                        spy.api[key] = { first = "refused", last = "refused", changes = 0 }
                    end
                end
            end
        end
    end)
end

local function Names(t)
    local out = {}
    if type(t) ~= "table" then return "not there" end
    pcall(function()
        for k, v in pairs(t) do
            if type(k) == "string" then out[#out + 1] = k .. (type(v) == "function" and "()" or "=" .. Sum(v, true)) end
        end
    end)
    table.sort(out)
    if #out > 40 then for i = #out, 41, -1 do out[i] = nil end end
    return #out > 0 and table.concat(out, ", ") or "empty"
end

SW.SPIED = { "SwingTimerManagerFrame", "SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame" }
SW.SPY_MIXINS = { "SwingTimerMixin", "SwingTimerManagerMixin" }
function SW.Spy()
    if spy.hooked then return end
    local any
    for _, frameName in ipairs(SW.SPIED) do
        local f = _G[frameName]
        if type(f) == "table" and type(f.GetObjectType) == "function" then
            any = true
            local short = frameName:gsub("^SwingTimer", ""):gsub("Frame$", "")
            if type(f.HookScript) == "function" then
                pcall(f.HookScript, f, "OnEvent", ns.Protect(function(_, event, ...)
                    Seen(spy.events, short .. " " .. tostring(event), Sums(...))
                end))
            end
            local done = {}
            for _, mixinName in ipairs(SW.SPY_MIXINS) do
                local mixin = _G[mixinName]
                if type(mixin) == "table" and type(hooksecurefunc) == "function" then
                    pcall(function()
                        for method, fn in pairs(mixin) do
                            if type(method) == "string" and type(fn) == "function" and not done[method]
                               and type(f[method]) == "function" and method ~= "OnUpdate" then
                                done[method] = true
                                pcall(hooksecurefunc, f, method, ns.Protect(function(_, ...)
                                    Seen(spy.calls, short .. ":" .. method, Sums(...))
                                end))
                            end
                        end
                    end)
                end
            end
        end
    end
    spy.hooked = any or false
    AskApi("at rest")
end

local function SpyLine()
    local function Book(book)
        local out = {}
        for _, name in ipairs(spy.order) do
            local r = book[name]
            if r and #out < 30 then
                out[#out + 1] = ("%s x%d first(%s) last(%s)%s"):format(name, r.n, r.first, r.last,
                    r.after and (" %.2f s after the HUD's swing"):format(r.after) or "")
            end
        end
        return #out > 0 and table.concat(out, "; ") or "none"
    end
    local api = {}
    for key, r in pairs(spy.api) do
        if not (r.first == "refused" or (r.first == "nothing" and r.changes == 0)) then
            api[#api + 1] = ("%s: %s%s"):format(key, r.first,
                r.changes > 0 and (" then %s (%d changes)"):format(r.last, r.changes) or "")
        end
    end
    table.sort(api)
    if #api > 40 then for i = #api, 41, -1 do api[i] = nil end end
    return ("C_SwingTimer holds: %s; it answers: %s; the bars' mixin: %s; the manager's: %s; events heard: %s; calls seen: %s"):format(
        Names(_G.C_SwingTimer), #api > 0 and table.concat(api, "; ") or "nothing asked answered",
        Names(_G.SwingTimerMixin), Names(_G.SwingTimerManagerMixin), Book(spy.events), Book(spy.calls))
end

-- The game's timer came up (or went): when, and how far from the swing the HUD thought had begun
local function NativeSaw(how)
    if not SW.active then return end
    local now = GetTime()
    if how == "hide" then native.hides = native.hides + 1; return end
    native.shows = native.shows + 1
    native.showAt = now
    local nearest
    for _, h in pairs(hands) do
        if h.start and (not nearest or math.abs(h.start - now) < math.abs(nearest)) then nearest = h.start - now end
    end
    if nearest then
        table.insert(native.gaps, ("%+.2f"):format(-nearest))      -- seconds the game's came after the HUD's start
        if #native.gaps > 6 then table.remove(native.gaps, 1) end
    end
    local _, t = NativeFrame()
    if t and (native.looks or 0) < 3 then
        native.looks = (native.looks or 0) + 1
        native.look = Look(t)
    end
end

local function Said(how, via)
    return ns.Protect(function() native.via[via] = (native.via[via] or 0) + 1; NativeSaw(how) end)
end

-- Hooked once, as soon as the game's reticle is there: after its own scripts and methods, never in their place
function SW.WatchNative()
    if native.hooked then return end
    local g, t = NativeFrame()
    if not g then return end
    native.hooked = true
    if t and type(t.HookScript) == "function" then
        pcall(t.HookScript, t, "OnShow", Said("show", "frame OnShow"))
        pcall(t.HookScript, t, "OnHide", Said("hide", "frame OnHide"))
    end
    if type(hooksecurefunc) == "function" then
        if type(g.OnSwingTimerShow) == "function" then
            pcall(hooksecurefunc, g, "OnSwingTimerShow", Said("show", "OnSwingTimerShow"))
        end
        if type(g.OnSwingTimerHide) == "function" then
            pcall(hooksecurefunc, g, "OnSwingTimerHide", Said("hide", "OnSwingTimerHide"))
        end
    end
end

local WATCHED = { "PLAYER_ENTER_COMBAT", "PLAYER_LEAVE_COMBAT", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
                  "PLAYER_TARGET_CHANGED", "UNIT_ATTACK_SPEED", "UNIT_COMBAT", "COMBAT_LOG_EVENT_UNFILTERED",
                  "START_AUTOREPEAT_SPELL", "STOP_AUTOREPEAT_SPELL", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_ATTACK" }

local function NativeLine()
    local g, t = NativeFrame()
    if not g then return "the game's reticle is not there" end
    local parts = {}
    if t then
        local heard = {}
        for _, e in ipairs(WATCHED) do
            for _, f in ipairs({ g, t }) do
                if type(f.IsEventRegistered) == "function" then
                    local ok, yes = pcall(f.IsEventRegistered, f, e)
                    if ok and yes == true then heard[#heard + 1] = (f == g and "reticle:" or "timer:") .. e end
                end
            end
        end
        parts[#parts + 1] = "listens for " .. (#heard > 0 and table.concat(heard, ", ") or "none of those")
    end
    local via = {}
    for k, n in pairs(native.via) do via[#via + 1] = k .. " " .. n end
    table.sort(via)
    parts[#parts + 1] = ("seen %d shown, %d hidden (%s), last shown %s ago"):format(native.shows, native.hides,
        #via > 0 and table.concat(via, ", ") or "by no hook",
        native.showAt and ("%.1f s"):format(GetTime() - native.showAt) or "never")
    parts[#parts + 1] = "came after the HUD's swing start by " ..
        (#native.gaps > 0 and table.concat(native.gaps, " ") or "-") .. " s"
    if native.look then parts[#parts + 1] = "when shown: " .. native.look end
    return table.concat(parts, "; ")
end

-- For the debug report: what it heard, and what the game's own swing timer (round its aiming dot) is made of,
-- should it ever be something to read instead of working swings out
function SW.Describe()
    local found = {}
    local g = _G.GamepadReticle
    if type(g) == "table" then
        pcall(function()
            for k, v in pairs(g) do
                if type(k) == "string" and type(v) == "table" and v.GetObjectType then
                    local l = k:lower()
                    if l:find("swing") or l:find("timer") or l:find("cooldown") or l:find("attack") then
                        found[#found + 1] = k .. "=" .. tostring(v:GetObjectType())
                    end
                end
            end
        end)
    end
    table.sort(found)
    local function S(v) return v and ("%.2f"):format(v) or "-" end
    return ("on %s, from %s, speeds main %s off %s ranged %s, attacking %s, shooting %s, %d events, %d swings taken, %d blows left alone, log last spoke %s, the game's own: %s; its timer: %s; its bars: %s; named Swing in the game: %s; the HUD follows: %s; %s"):format(
        tostring(SW.active), tostring(SW.source or "-"), S(speed.main), S(speed.off), S(speed.ranged),
        tostring(SW.melee), tostring(SW.shooting), SW.heard, SW.taken, SW.passed,
        SW.logAt and ("%.0f s ago"):format(GetTime() - SW.logAt) or "never",
        #found > 0 and table.concat(found, ", ") or "nothing by that name", NativeLine(), BarsLine(), SwingNames(),
        Follows(), SpyLine())
end

ns.RegisterModule("swing", SW)

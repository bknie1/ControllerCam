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
SW.UP = { main = 3, off = 2, gap = 2, from = 3, cast = 6 }     -- upright: widths, and how far from the power bar
SW.FLAT = { h = 2, gap = 2, above = 3 }                         -- over the player frame
-- Auto Shot, a wand's Shoot, Shoot Bow / Gun / Crossbow, Throw
SW.SHOTS = { [75] = true, [5019] = true, [2480] = true, [7918] = true, [7919] = true, [2764] = true, [3018] = true }
SW.DEMO = { main = 2.2, off = 1.6 }

local hands = { main = {}, off = {}, ranged = {} }     -- start, stop (nil: has not swung), landed
SW.hands = hands
local speed = {}                                       -- seconds a swing: main, off (nil: no weapon there), ranged
SW.speed = speed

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
local function State(which, now, attacking)
    local h = hands[which]
    if h.stop and now < h.stop then return (now - h.start) / (h.stop - h.start), false end
    if attacking and speed[which] then return 1, true end
    return nil
end

local function Draw(bar, which, part, waiting, now, calm)
    if not part then
        if bar:IsShown() then bar:Hide() end
        return
    end
    local c = SW.COLORS[which]
    if bar.hand ~= which then bar.hand = which; bar:SetColor(c[1], c[2], c[3]) end
    bar.fill:SetValue(part)
    bar.fill:SetAlpha(waiting and 0.45 or (0.55 + 0.45 * part))     -- brighter as the swing comes up
    if not bar:IsShown() then bar:Show() end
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

local driver = CreateFrame("Frame")
local Tick = ns.Protect(function()
    if not SW.bars then return end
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
        self.melee, self.shooting = false, false
        return
    end
    for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
    local log = LogInfo() and pcall(events.RegisterEvent, events, "COMBAT_LOG_EVENT_UNFILTERED")
    self.source = log and "log+unit" or "unit"
    SW.ReadSpeeds()
    driver:SetScript("OnUpdate", Tick)
end

-- For the debug report: what it heard, and what the game's own swing timer (round its aiming dot) is made of,
-- should it ever be something to read instead of working swings out
function SW.Describe()
    local native = {}
    local g = _G.GamepadReticle
    if type(g) == "table" then
        pcall(function()
            for k, v in pairs(g) do
                if type(k) == "string" and type(v) == "table" and v.GetObjectType then
                    local l = k:lower()
                    if l:find("swing") or l:find("timer") or l:find("cooldown") or l:find("attack") then
                        native[#native + 1] = k .. "=" .. tostring(v:GetObjectType())
                    end
                end
            end
        end)
    end
    table.sort(native)
    local function S(v) return v and ("%.2f"):format(v) or "-" end
    return ("on %s, from %s, speeds main %s off %s ranged %s, attacking %s, shooting %s, %d events, %d swings taken, %d blows left alone, log last spoke %s, the game's own: %s"):format(
        tostring(SW.active), tostring(SW.source or "-"), S(speed.main), S(speed.off), S(speed.ranged),
        tostring(SW.melee), tostring(SW.shooting), SW.heard, SW.taken, SW.passed,
        SW.logAt and ("%.0f s ago"):format(GetTime() - SW.logAt) or "never",
        #native > 0 and table.concat(native, ", ") or "nothing by that name")
end

ns.RegisterModule("swing", SW)

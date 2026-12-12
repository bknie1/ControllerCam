-- ControllerCam HUD: motion. The few curves the HUD's animations share, and one way to fade a frame of ours in
-- and out, so that nothing has to be cut where a short fade reads better.
--   * ns.Ease.Out2 / Out3 / Smooth, ns.Clamp01, ns.Approach, ns.Envelope: the curves, written once.
--   * ns.Pulse and ns.Shake hold still with Reduce animations on (ns.Calm), so a caller cannot forget to ask.
--   * ns.FadeIn / ns.FadeOut / ns.FadeTo run on one driver that sleeps while nothing fades. A second call on a
--     frame takes over from the strength it has reached: opening during a close never snaps. A frame faded out
--     is hidden at the strength it rests at, so a plain Show afterwards finds it whole.
--   * ns.Tween is the same clock for anything else that has to get from here to there.
--   * ns.Glide is a tween with a name on its owner: a new one takes over from the old, and with Reduce animations
--     on it is at its end at once (ns.GlideSettle: all of an owner's at their ends now).
-- Fades are not motion: they run with Reduce animations on too. They only ever write alpha, and are meant for
-- frames of ours: never a frame of the game's, never one the game protects in a fight.

local ADDON, ns = ...

local M = {}
ns.Motion = M
M.FADE = 0.2                     -- a fade's length where none is given (seconds)

---------------------------------------------------------------------------
-- Curves (k: how far along, 0-1; anything outside is held at the ends)
---------------------------------------------------------------------------
local function Clamp01(v)
    if v < 0 then return 0 elseif v > 1 then return 1 end
    return v
end
ns.Clamp01 = Clamp01

ns.Ease = {
    Out2 = function(k) k = 1 - Clamp01(k); return 1 - k * k end,          -- quick, then settling
    Out3 = function(k) k = 1 - Clamp01(k); return 1 - k * k * k end,      -- the same, settling longer
    Smooth = function(k) k = Clamp01(k); return k * k * (3 - 2 * k) end,  -- gently off and gently in
}

-- cur on its way to goal: the same at any frame rate (rate: how much of the way is covered each second, as an
-- exponent: 6 is most of it in half a second). There once it is within `near` of it (0.001 where none is given).
function ns.Approach(cur, goal, dt, rate, near)
    cur = cur + (goal - cur) * (1 - math.exp(-rate * math.max(0, dt)))
    if math.abs(goal - cur) < (near or 0.001) then return goal end
    return cur
end

-- The strength of something that fades in, holds and fades out, t seconds into its life: 0-1, or nil once it
-- is over (and before it began)
function ns.Envelope(t, fadeIn, hold, fadeOut)
    if t < 0 or t >= fadeIn + hold + fadeOut then return nil end
    if t < fadeIn then return t / fadeIn end
    if t < fadeIn + hold then return 1 end
    return 1 - (t - fadeIn - hold) / fadeOut
end

-- A value beating between lo and hi (speed: radians a second, as math.sin(now * speed) was written before).
-- Held at the middle with Reduce animations on.
function ns.Pulse(now, speed, lo, hi)
    local mid = (lo + hi) / 2
    if ns.Calm() then return mid end
    return mid + (hi - lo) / 2 * math.sin(now * speed)
end

-- How far off its place something shaken is, t seconds into a shake that dies away over `time`: 0 once it is
-- over, and always with Reduce animations on
function ns.Shake(t, amp, freq, time)
    if t < 0 or t >= time or ns.Calm() then return 0 end
    return math.sin(t * freq) * amp * (1 - t / time)
end

---------------------------------------------------------------------------
-- The one clock: fades and tweens, asleep while there are none
---------------------------------------------------------------------------
local fades = {}                 -- [frame] = { from, to, t, time, rest, hide, done }
local tweens = {}                -- a list of { t, time, fn, done, ease }
local driver = CreateFrame("Frame")
M.fades, M.tweens, M.driver = fades, tweens, driver

local function Alpha(frame) return ns.AlphaOf(frame) or 1 end

-- A frame's strength, and whatever of it does not follow its frame (a 3D model keeps its own: frame.OnFade)
local function Set(frame, a)
    frame:SetAlpha(a)
    if frame.OnFade then frame:OnFade(a) end
end

-- A fade over: where it was going, hidden if that was asked, and whoever waited for it told
local function End(frame)
    local f = fades[frame]
    if not f then return end
    fades[frame] = nil
    if f.hide then
        frame:Hide()
        Set(frame, f.rest)                              -- (hidden whole: a plain Show finds it as it rests)
    else
        Set(frame, f.to)
    end
    if f.done then f.done(frame) end
end

local Tick
local function Wake() driver:SetScript("OnUpdate", Tick) end

Tick = ns.Protect(function(_, dt)
    dt = dt or 0
    local over
    for frame, f in pairs(fades) do
        f.t = f.t + dt
        if f.t >= f.time or not frame:IsShown() then    -- (hidden by someone else meanwhile: nothing left to fade)
            over = over or {}
            over[#over + 1] = frame
        else
            Set(frame, f.from + (f.to - f.from) * ns.Ease.Out2(f.t / f.time))
        end
    end
    for _, frame in ipairs(over or {}) do End(frame) end
    for i = #tweens, 1, -1 do
        local w = tweens[i]
        w.t = w.t + dt
        if w.t >= w.time then
            table.remove(tweens, i)
            w.over = true
            w.fn(1)
            if w.done then w.done() end
        else
            w.fn((w.ease or ns.Ease.Out2)(w.t / w.time))
        end
    end
    if not next(fades) and #tweens == 0 then driver:SetScript("OnUpdate", nil) end
end)

-- To a strength, and shown: from nothing where it was hidden, from where it is where it shows. Partway there
-- already (it was fading out), it takes that much less time.
function ns.FadeTo(frame, to, time)
    local from = frame:IsShown() and Alpha(frame) or 0
    time = (time or M.FADE) * math.min(1, math.abs(to - from) / math.max(to, from, 0.001))
    if time <= 0 then
        fades[frame] = nil
        Set(frame, to)
        frame:Show()
        return
    end
    fades[frame] = { from = from, to = to, t = 0, time = time, rest = to }
    Set(frame, from)
    frame:Show()
    Wake()
end

function ns.FadeIn(frame, time, to)
    to = to or 1
    local was = fades[frame]
    if was and not was.hide and was.to == to then return end                      -- (on its way there already)
    if not was and frame:IsShown() and Alpha(frame) >= to then return end         -- (there already)
    ns.FadeTo(frame, to, time)
end

-- Out, and then hidden; done(frame) is called once it is. A frame already hidden is simply told so.
function ns.FadeOut(frame, time, done)
    local was = fades[frame]
    if not frame:IsShown() then
        fades[frame] = nil
        if was then Set(frame, was.rest) end
        if done then done(frame) end
        return
    end
    if was and was.hide then                            -- (going already: on the clock it has)
        was.done = done or was.done
        return
    end
    local from = Alpha(frame)
    local rest = was and was.rest or from
    time = (time or M.FADE) * (rest > 0 and math.min(1, from / rest) or 0)
    fades[frame] = { from = from, to = 0, t = 0, time = time, rest = rest, hide = true, done = done }
    if time <= 0 then End(frame) else Wake() end
end

-- A fade left where it is (finish: taken straight to where it was going)
function ns.FadeStop(frame, finish)
    local f = fades[frame]
    if not f then return end
    if finish then End(frame) else fades[frame] = nil end
end

-- "in", "out", or nil: what a frame's fade is doing now
function ns.Fading(frame)
    local f = fades[frame]
    return f and (f.hide and "out" or "in") or nil
end

-- fn(k) each frame for `time` seconds, k eased from 0 to 1 (always called with 1 at the end), then done().
-- Returns the tween: :Finish() takes it to its end now, :Cancel() leaves it where it is.
local Tween = {}
Tween.__index = Tween
local function Drop(w)
    for i = #tweens, 1, -1 do if tweens[i] == w then table.remove(tweens, i) end end
end
function Tween:Cancel() self.over = true; Drop(self) end
function Tween:Finish()
    if self.over then return end
    self.over = true
    Drop(self)
    self.fn(1)
    if self.done then self.done() end
end
function Tween:Running() return not self.over end

function ns.Tween(time, fn, done, ease)
    local w = setmetatable({ t = 0, time = time or M.FADE, fn = fn, done = done, ease = ease }, Tween)
    if w.time <= 0 then w.over = true; fn(1); if done then done() end; return w end
    tweens[#tweens + 1] = w
    fn(0)
    Wake()
    return w
end

---------------------------------------------------------------------------
-- Glides: one thing on its way at a time, by name
---------------------------------------------------------------------------
-- ns.Glide(owner, key, time, fn, done, ease, always): fn(k) each frame as ns.Tween runs it, kept on the owner
-- under `key`. A second glide under the same key takes over from the first, which is left where it was (its done
-- is never called). With Reduce animations on nothing travels: fn(1) and done() at once, unless `always` (a fade,
-- which is not motion: the caller then moves nothing in fn). Returns the tween, or nil where there was none to run.
function ns.Glide(owner, key, time, fn, done, ease, always)
    local all = owner.glides
    if not all then all = {}; owner.glides = all end
    if all[key] then all[key]:Cancel(); all[key] = nil end
    if not always and ns.Calm() then
        fn(1)
        if done then done() end
        return nil
    end
    local w
    w = ns.Tween(time, fn, function()
        if all[key] == w then all[key] = nil end
        if done then done() end
    end, ease)
    if w:Running() then all[key] = w end
    return w
end

-- Is one of the owner's glides on its way (under this key, or any)?
function ns.Gliding(owner, key)
    local all = owner.glides
    if not all then return false end
    if key then return all[key] ~= nil end
    return next(all) ~= nil
end

-- Every glide of the owner's (or the one under `key`) at its end now
function ns.GlideSettle(owner, key)
    local all = owner.glides
    if not all then return end
    if key then
        local w = all[key]
        all[key] = nil
        if w then w:Finish() end
        return
    end
    local list = {}
    for k, w in pairs(all) do list[#list + 1] = { k, w } end
    for _, kw in ipairs(list) do
        if all[kw[1]] == kw[2] then all[kw[1]] = nil end
        kw[2]:Finish()
    end
end

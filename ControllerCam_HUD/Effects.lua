-- ControllerCam HUD: effects the game animates for us. Motion.lua moves things from Lua, a frame at a time; what
-- is here is handed to the game's own animation groups once and then costs no Lua at all while it plays. That
-- matters where an effect plays many times over (a full stack's fire burns on every hidden row in a fight).
--   * ns.FX.Emitter: particles. Sparks, flames, drops, motes, chips: each a texture that goes from here to
--     there, grows or shrinks, fades in and out and may turn from one colour to another. Lighting one is three
--     calls; after that the game plays it.
--   * ns.FX.Flash, Ring, Pop, Jolt, Beat: the one-shots a bar wants. A light that comes up and dies, a ring
--     that opens out, something landing with a bounce, a kick off its place and back, a glow that beats.
-- Where this client has no animation groups (or lacks one of the kinds), the same things run from Lua: the
-- particles exactly as they did, the one-shots more plainly (a flash still flashes; nothing jolts). FX.Says
-- tells the debug report which way it went.
-- Only ever on textures and frames of ours: never a frame of the game's, never one it protects in a fight.
-- Nothing here writes an anchor of anything but a particle: a jolt moves what is drawn, not where it stands.

local ADDON, ns = ...

local FX = {}
ns.FX = FX
FX.NATIVE = true                 -- (false: everything runs from Lua)
FX.MOST = 64                     -- one emitter never keeps more pieces than this

---------------------------------------------------------------------------
-- What the game's animations can do here: asked once, on a texture of our own
---------------------------------------------------------------------------
local caps
local WHITE = { 1, 1, 1 }

-- A colour as the game's colour animation wants it
local function ColorOf(r, g, b, a)
    return CreateColor(r, g, b, a or 1)
end

local function Anim(group, kind, order)
    local a = group:CreateAnimation(kind)
    if type(a) ~= "table" then error("no " .. kind) end
    if order then a:SetOrder(order) end
    return a
end

local function Group(region)
    local g = region.CreateAnimationGroup and region:CreateAnimationGroup()
    if type(g) ~= "table" then error("no animation groups") end
    return g
end

-- A particle's animations: one group moves and sizes it for its whole life, another fades it in and then out
-- and turns its colour (in order, so it needs a group of its own).
--
-- A texture has ONE strength in the game: SetAlpha and the fourth number of SetVertexColor write the same
-- value, and a colour set with a strength of 1 makes a texture that was unseen seen again. (Seen in the game
-- on 2026-12-08: spent flames stood at full strength on a callout's row.) So a particle at rest is always
-- left with SetAlpha(0) as the last word, and the colour animation carries the very strength the fade has at
-- that moment: whichever of the two the game applies last, the particle is as strong as it should be.
local function Wire(t, color)
    local p = t.fx
    local move, fade = Group(t), Group(t)
    local go, size = Anim(move, "Translation"), Anim(move, "Scale")
    size:SetOrigin("CENTER", 0, 0)
    size:SetScaleFrom(1, 1)
    size:SetScaleTo(1, 1)
    local up, down = Anim(fade, "Alpha", 1), Anim(fade, "Alpha", 2)
    up:SetFromAlpha(0)
    down:SetToAlpha(0)
    if color then
        p.turn, p.turned = Anim(fade, "VertexColor", 1), Anim(fade, "VertexColor", 2)
        p.turn:SetStartColor(ColorOf(1, 1, 1, 0))
        p.turn:SetEndColor(ColorOf(1, 1, 1, 0))
        p.turned:SetStartColor(ColorOf(1, 1, 1, 0))
        p.turned:SetEndColor(ColorOf(1, 1, 1, 0))
    end
    if type(move.Play) ~= "function" or type(move.Stop) ~= "function" then error("no way to play them") end
    p.move, p.fade, p.go, p.size, p.up, p.down = move, fade, go, size, up, down
end

local scratch
function FX.Ask()
    if caps then return caps end
    caps = { groups = false, color = false }
    if not FX.NATIVE then return caps end
    scratch = scratch or CreateFrame("Frame")
    local function Try(color)
        local t = scratch:CreateTexture(nil, "BACKGROUND")
        t:SetAlpha(0)
        t.fx = {}
        Wire(t, color)
    end
    if pcall(Try, true) then
        caps.groups, caps.color = true, true
    elseif pcall(Try, false) then
        caps.groups = true
    end
    return caps
end

-- Asked again at the next use (for the tests, and after FX.NATIVE is changed)
function FX.Forget() caps = nil end

-- For the debug report: who plays the effects
function FX.Says()
    if not caps then return "effects: nothing played yet" end
    if not caps.groups then
        return FX.NATIVE and "effects: this client has no animation groups we can use; the HUD plays them itself"
            or "effects: the HUD plays them itself (the game's animations are switched off)"
    end
    return "effects: the game's own animations play them" .. (caps.color and "" or "; a change of colour is the HUD's (no colour animation here)")
        .. "; told to play, a group says it plays: " .. (caps.plays == nil and "not asked yet" or caps.plays and "yes" or "NO")
end

---------------------------------------------------------------------------
-- Particles
--   local em = ns.FX.Emitter(host, "BACKGROUND", "ADD")
--   local s = em.shot                 -- what the next particle is like: kept between particles, so set only
--   s.tex, s.w, s.h = ...             --   what differs. tex: the picture; w, h: its size
--   s.anchor, s.point, s.x, s.y       -- where it starts: its middle at x, y from that point of that region
--   s.dx, s.dy, s.life                -- how far it goes, in how many seconds
--   s.shrink                          -- its size at the end (1: as it began; 0.5: half)
--   s.peak, s.swell, s.gone           -- its strength at most, and how far into its life it gets there and is
--                                     --   gone again (0.2 and 1: up over a fifth, then down to the end)
--   s.soft                            -- eased up and down (a flame) rather than evenly (a drop)
--   s.c1, s.c2                        -- its colour ({ r, g, b }), and what it turns into by the end (or nil)
--   local t = em:Piece(now)           -- the texture the next one will use (t.own is the caller's to keep)
--   em:Emit(t, now)                   -- lit
--   em:Tick(dt, now)                  -- every frame while em:Up(now): nothing to do when the game plays them
--   em:Clear()                        -- all of it gone at once
-- The pieces are the emitter's own, used again and again.
---------------------------------------------------------------------------
local Emitter = {}
Emitter.__index = Emitter

function FX.Emitter(host, layer, blend)
    local em = setmetatable({ host = host, layer = layer or "ARTWORK", blend = blend, shot = {},
                              live = {}, pool = {}, ring = {}, at = 0, till = 0 }, Emitter)
    local s = em.shot
    s.point, s.x, s.y, s.dx, s.dy, s.life = "BOTTOMLEFT", 0, 0, 0, 0, 1
    s.w, s.h, s.shrink, s.peak, s.swell, s.gone, s.soft, s.c1 = 8, 8, 1, 1, 0.2, 1, false, WHITE
    return em
end

local function New(em)
    local t = em.host:CreateTexture(nil, em.layer)
    if em.blend then t:SetBlendMode(em.blend) end
    t:SetAlpha(0)
    t.fx = { till = 0 }
    return t
end

-- The game's animations turned out not to work here after all: this emitter, and every one after it, from Lua
local function Fall(em)
    if caps then caps.groups = false end
    em.native = false
    for i = #em.ring, 1, -1 do
        local t = em.ring[i]
        local p = t.fx
        if p.move then pcall(p.move.Stop, p.move); pcall(p.fade.Stop, p.fade) end
        t:Hide()
        p.hid = nil
        em.pool[#em.pool + 1] = t
        em.ring[i] = nil
    end
    em.at, em.till, em.tints = 0, 0, nil
end

local function Native(em)
    if em.native == nil then em.native = FX.Ask().groups end
    if em.native and not caps.groups then Fall(em) end
    return em.native
end
function Emitter:Native() return Native(self) end

-- The game's pieces stand in a ring and are lit in turn: by the time one comes round again it has played out.
-- Where it has not (more particles a second than before), the ring gets one more.
function Emitter:Piece(now)
    if Native(self) then
        local ring = self.ring
        local i = self.at + 1
        if i > #ring then i = 1 end
        local t = ring[i]
        if not t or (t.fx.till > now and #ring < FX.MOST) then
            t = New(self)
            if pcall(Wire, t, caps.color) then
                table.insert(ring, i, t)
            else
                self.pool[#self.pool + 1] = t
                Fall(self)
                return self:Piece(now)
            end
        end
        self.at = i
        return t
    end
    return table.remove(self.pool) or New(self)
end

function Emitter:Emit(t, now)
    local s, p = self.shot, t.fx
    local c1, c2 = s.c1, s.c2
    local life = s.life
    if p.name ~= s.tex then p.name = s.tex; t:SetTexture(s.tex) end
    if self.native then
        if p.hid then p.hid = nil; t:Show() end            -- (put away by Clear)
        if p.w ~= s.w or p.h ~= s.h then p.w, p.h = s.w, s.h; t:SetSize(s.w, s.h) end
        t:SetPoint("CENTER", s.anchor, s.point, s.x, s.y)
        local e = c2 or c1
        local recolor = p.r1 ~= c1[1] or p.g1 ~= c1[2] or p.b1 ~= c1[3] or p.r2 ~= e[1] or p.g2 ~= e[2] or p.b2 ~= e[3]
        if p.life ~= life or p.swell ~= s.swell or p.gone ~= s.gone then
            p.life, p.swell, p.gone = life, s.swell, s.gone
            recolor = true                                 -- (the colour it has at its strongest moves with these)
            p.go:SetDuration(life)
            p.size:SetDuration(life)
            p.up:SetDuration(life * s.swell)
            p.down:SetDuration(life * (s.gone - s.swell))
            if p.turn then
                p.turn:SetDuration(life * s.swell)
                p.turned:SetDuration(life * (s.gone - s.swell))
            end
        end
        if p.dx ~= s.dx or p.dy ~= s.dy then p.dx, p.dy = s.dx, s.dy; p.go:SetOffset(s.dx, s.dy) end
        if p.shrink ~= s.shrink then p.shrink = s.shrink; p.size:SetScaleTo(s.shrink, s.shrink) end
        if p.peak ~= s.peak then
            p.peak = s.peak
            recolor = true
            p.up:SetToAlpha(s.peak)
            p.down:SetFromAlpha(s.peak)
        end
        if p.soft ~= s.soft then
            p.soft = s.soft
            p.up:SetSmoothing(s.soft and "OUT" or "NONE")
            p.down:SetSmoothing(s.soft and "IN" or "NONE")
            if p.turn then
                p.turn:SetSmoothing(s.soft and "OUT" or "NONE")
                p.turned:SetSmoothing(s.soft and "IN" or "NONE")
            end
        end
        if recolor then
            p.r1, p.g1, p.b1, p.r2, p.g2, p.b2 = c1[1], c1[2], c1[3], e[1], e[2], e[3]
            t:SetVertexColor(c1[1], c1[2], c1[3], 1)
            t:SetAlpha(0)                                  -- (the last word: at rest it is not seen)
            if p.turn then                                 -- its colour, and its strength, by way of the strongest
                local k = s.swell / s.gone
                local mr, mg, mb = c1[1] + (e[1] - c1[1]) * k, c1[2] + (e[2] - c1[2]) * k, c1[3] + (e[3] - c1[3]) * k
                local mid = ColorOf(mr, mg, mb, s.peak)
                p.turn:SetStartColor(ColorOf(c1[1], c1[2], c1[3], 0))
                p.turn:SetEndColor(mid)
                p.turned:SetStartColor(mid)
                p.turned:SetEndColor(ColorOf(e[1], e[2], e[3], 0))
            end
        end
        p.tint = c2 and not p.turn or nil                  -- (no colour animation here: Tick turns it)
        if p.tint then self.tints = true end
        if p.till > now then p.move:Stop(); p.fade:Stop() end
        p.move:Play()
        p.fade:Play()
        if caps.plays == nil and t:IsVisible() and p.fade.IsPlaying then      -- (once, for the debug report)
            caps.plays = p.fade:IsPlaying() and true or false
        end
        p.born, p.till = now, now + life
        if p.till > self.till then self.till = p.till end
        return
    end
    p.w, p.h, p.life, p.swell, p.gone, p.shrink, p.peak, p.soft = s.w, s.h, life, s.swell, s.gone, s.shrink, s.peak, s.soft
    p.anchor, p.point, p.x, p.y, p.dx, p.dy = s.anchor, s.point, s.x, s.y, s.dx, s.dy
    p.r1, p.g1, p.b1 = c1[1], c1[2], c1[3]
    p.age = 0
    if c2 then                                             -- (its strength goes in its colour: one call a frame less)
        p.r2, p.g2, p.b2 = c2[1], c2[2], c2[3]
        t:SetAlpha(1)
        t:SetVertexColor(p.r1, p.g1, p.b1, 0)
    else
        p.r2 = nil
        t:SetVertexColor(p.r1, p.g1, p.b1, 1)
        t:SetAlpha(0)
    end
    t:SetSize(p.w, p.h)
    t:Show()
    self.live[#self.live + 1] = t
end

-- Is any of it still up?
function Emitter:Up(now)
    if self.native then return now < self.till end
    return #self.live > 0
end

function Emitter:Tick(dt, now)
    if self.native then
        if self.tints then                                 -- the colour's change, where the game has no animation for it
            local any
            for _, t in ipairs(self.ring) do
                local p = t.fx
                if p.tint and p.till > now then
                    any = true
                    local k = (now - p.born) / p.life
                    t:SetVertexColor(p.r1 + (p.r2 - p.r1) * k, p.g1 + (p.g2 - p.g1) * k, p.b1 + (p.b2 - p.b1) * k, 1)
                    t:SetAlpha(0)                          -- (its strength is the fade's to set, and none at rest)
                end
            end
            self.tints = any
        end
        return
    end
    local live = self.live
    for i = #live, 1, -1 do
        local t = live[i]
        local p = t.fx
        p.age = p.age + dt
        local k = p.age / p.life
        if k >= 1 then
            t:Hide()
            table.remove(live, i)
            self.pool[#self.pool + 1] = t
        else
            local a
            if k < p.swell then a = k / p.swell
            elseif k < p.gone then a = 1 - (k - p.swell) / (p.gone - p.swell)
            else a = 0 end
            if p.soft then a = math.sin(a * math.pi / 2) end
            a = a * p.peak
            if p.shrink ~= 1 then
                local z = 1 - (1 - p.shrink) * k
                t:SetSize(p.w * z, p.h * z)
            end
            if p.r2 then
                t:SetVertexColor(p.r1 + (p.r2 - p.r1) * k, p.g1 + (p.g2 - p.g1) * k, p.b1 + (p.b2 - p.b1) * k, a)
            else
                t:SetAlpha(a)
            end
            t:SetPoint("CENTER", p.anchor, p.point, p.x + p.dx * k, p.y + p.dy * k)     -- (its one point: moved)
        end
    end
end

function Emitter:Clear(now)
    if self.native then
        now = now or GetTime()
        for _, t in ipairs(self.ring) do
            local p = t.fx
            if p.till > now then
                p.move:Stop()
                p.fade:Stop()
            end
            p.till = 0
            if not p.hid then p.hid = true; t:Hide() end   -- (at rest it is not seen anyway; put away all the same)
        end
        self.till, self.tints = 0, nil
        return
    end
    local live = self.live
    for i = #live, 1, -1 do
        local t = live[i]
        t:Hide()
        self.pool[#self.pool + 1] = t
        live[i] = nil
    end
end

-- How many pieces it keeps (for the tests and the self-check)
function Emitter:Count() return #self.ring + #self.live + #self.pool end

---------------------------------------------------------------------------
-- One-shots. Each keeps its animations on the region it plays on, built at its first use.
---------------------------------------------------------------------------
local function Linear(k) return k end

-- region.fxOne[key]: what `build` made for it, or false where the game's animations are not to be had
local function One(region, key, build)
    local all = region.fxOne
    if not all then all = {}; region.fxOne = all end
    local o = all[key]
    if o == nil then
        o = false
        if FX.Ask().groups then
            local ok, made = pcall(build, region)
            if ok and made then o = made end
        end
        all[key] = o
    end
    return o
end

local function Halt(region, key)
    local o = region.fxOne and region.fxOne[key]
    if o and o.group then o.group:Stop() end
    local w = region.fxTween and region.fxTween[key]
    if w then w:Cancel(); region.fxTween[key] = nil end
end

local function Tween(region, key, time, fn, done)
    region.fxTween = region.fxTween or {}
    region.fxTween[key] = ns.Tween(time, fn, function()
        region.fxTween[key] = nil
        if done then done() end
    end, Linear)
end

-- A light that comes up and dies: to `peak` over `rise` seconds, gone again over `fall`. The region is one that
-- rests unseen (alpha 0), and is left that way. Not motion: it plays with Reduce animations on too.
function FX.Flash(region, peak, rise, fall)
    peak, rise, fall = peak or 1, rise or 0.05, fall or 0.3
    Halt(region, "flash")
    local o = One(region, "flash", function(r)
        local g = Group(r)
        local up, down = Anim(g, "Alpha", 1), Anim(g, "Alpha", 2)
        up:SetFromAlpha(0)
        up:SetSmoothing("OUT")
        down:SetToAlpha(0)
        down:SetSmoothing("IN")
        return { group = g, up = up, down = down }
    end)
    region:Show()
    if o then
        region:SetAlpha(0)
        o.up:SetToAlpha(peak)
        o.up:SetDuration(rise)
        o.down:SetFromAlpha(peak)
        o.down:SetDuration(fall)
        o.group:Play()
        return
    end
    Tween(region, "flash", rise + fall, function(k)
        local t = k * (rise + fall)
        region:SetAlpha(peak * (t < rise and t / rise or 1 - (t - rise) / fall))
    end, function() region:SetAlpha(0) end)
end

-- A ring of light opening out: from `from` times its size to `to` times, fading from `peak` to nothing, over
-- `time` seconds. The region rests unseen. With Reduce animations on, and where the game's animations are not
-- to be had, it does not reach out: it only fades, at its own size.
function FX.Ring(region, from, to, time, peak)
    from, to, time, peak = from or 0.4, to or 1.6, time or 0.4, peak or 1
    Halt(region, "ring")
    local o = not ns.Calm() and One(region, "ring", function(r)
        local g = Group(r)
        local size, fade = Anim(g, "Scale"), Anim(g, "Alpha")
        size:SetOrigin("CENTER", 0, 0)
        size:SetSmoothing("OUT")
        fade:SetToAlpha(0)
        return { group = g, size = size, fade = fade }
    end)
    region:Show()
    if o then
        region:SetAlpha(0)
        o.size:SetScaleFrom(from, from)
        o.size:SetScaleTo(to, to)
        o.size:SetDuration(time)
        o.fade:SetFromAlpha(peak)
        o.fade:SetDuration(time)
        o.group:Play()
        return
    end
    Tween(region, "ring", time, function(k) region:SetAlpha(peak * (1 - k)) end, function() region:SetAlpha(0) end)
end

-- Something landing: drawn at `from` times its size and settling to its own over `time` seconds (from over 1:
-- it slams in; under 1: it swells up). Motion: not with Reduce animations, nor without the game's animations.
function FX.Pop(region, from, time)
    Halt(region, "pop")
    if ns.Calm() then return false end
    local o = One(region, "pop", function(r)
        local g = Group(r)
        local size = Anim(g, "Scale")
        size:SetOrigin("CENTER", 0, 0)
        size:SetScaleTo(1, 1)
        size:SetSmoothing("OUT")
        return { group = g, size = size }
    end)
    if not o then return false end
    o.size:SetScaleFrom(from or 1.3, from or 1.3)
    o.size:SetDuration(time or 0.18)
    o.group:Play()
    return true
end

-- A kick: drawn dx, dy off its place at once and back again, `time` seconds in all (`out` of them on the way
-- there: a quarter where none is given; shorter hits harder). Where it stands (its anchors) is never touched.
-- Motion: not with Reduce animations, nor without the game's animations.
function FX.Jolt(region, dx, dy, time, out)
    Halt(region, "jolt")
    if ns.Calm() then return false end
    local o = One(region, "jolt", function(r)
        local g = Group(r)
        local out, back = Anim(g, "Translation", 1), Anim(g, "Translation", 2)
        out:SetSmoothing("OUT")
        back:SetSmoothing("IN_OUT")
        return { group = g, out = out, back = back }
    end)
    if not o then return false end
    time = time or 0.2
    out = math.min(out or time * 0.25, time * 0.9)
    o.out:SetOffset(dx or 0, dy or 0)
    o.out:SetDuration(out)
    o.back:SetOffset(-(dx or 0), -(dy or 0))
    o.back:SetDuration(time - out)
    o.group:Play()
    return true
end

-- A glow that beats between two strengths, there and back in `period` seconds, until FX.Still. With Reduce
-- animations on, and where the game's animations are not to be had, it holds steady halfway.
function FX.Beat(region, lo, hi, period)
    lo, hi, period = lo or 0.5, hi or 1, period or 1
    local o = not ns.Calm() and One(region, "beat", function(r)
        local g = Group(r)
        g:SetLooping("BOUNCE")
        local a = Anim(g, "Alpha")
        a:SetSmoothing("IN_OUT")
        return { group = g, a = a }
    end)
    region:Show()
    if not o then
        Halt(region, "beat")
        region:SetAlpha((lo + hi) / 2)
        return false
    end
    if o.on and o.lo == lo and o.hi == hi and o.period == period then return true end     -- (beating so already)
    o.group:Stop()
    o.on, o.lo, o.hi, o.period = true, lo, hi, period
    region:SetAlpha(lo)
    o.a:SetFromAlpha(lo)
    o.a:SetToAlpha(hi)
    o.a:SetDuration(period / 2)
    o.group:Play()
    return true
end

-- The beat stopped: the region at `alpha` (0 where none is given)
function FX.Still(region, alpha)
    local o = region.fxOne and region.fxOne.beat
    if o then o.on = false end
    Halt(region, "beat")
    region:SetAlpha(alpha or 0)
end

-- Whatever plays on it, stopped where the region rests
function FX.Stop(region)
    for key, o in pairs(region.fxOne or {}) do
        if o and o.group then o.group:Stop(); o.on = false end
    end
    for key, w in pairs(region.fxTween or {}) do w:Cancel(); region.fxTween[key] = nil end
end

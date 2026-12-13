-- ControllerCam HUD: Tinderbox's effects (ns.DuelEffects). Every card shows what it does: as it is played (on
-- the side that played it, or the one it works on) and, for a swing, again as it lands, one after another. Each
-- begins with the card's own picture over its player, and then moves in a way that fits the card: a fireball flies,
-- claws rake, a shield closes, roots come up, coins spill. A card says how by what it is (D.CARDS: its school,
-- its kind, its icon), so a new card has an animation without being told one; E.OVERRIDE names the few that want
-- their own.
--
-- All of it is textures of ours moved from Lua, on one frame over the table (E.New), stepped by the window
-- (E.Step). With Reduce animations on, nothing moves: what was to happen on landing happens at once.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local K = ns.Cards
local D = ns.Duel

local E = {}
ns.DuelEffects = E

local HUD = "Interface\\AddOns\\ControllerCam_HUD\\Media\\"
local function Art(name)
    if name == "slash" then return K.ART.slash end
    if name == "burst" then return K.ART.burst end
    if name == "card" then return K.ART.back end
    return HUD .. name
end

-- A family's colour and its own piece of art
E.FAMILY = {
    fire = { { 1, 0.48, 0.12 }, "flame" },
    frost = { { 0.5, 0.8, 1 }, "crystal" },
    arcane = { { 0.8, 0.5, 1 }, "runes" },
    storm = { { 0.6, 0.82, 1 }, "bolt" },
    shadow = { { 0.65, 0.32, 0.9 }, "skull" },
    holy = { { 1, 0.86, 0.38 }, "halo" },
    nature = { { 0.45, 0.95, 0.35 }, "leaf" },
    water = { { 0.25, 0.82, 0.8 }, "gust" },
    earth = { { 0.8, 0.6, 0.38 }, "roots" },
    beast = { { 0.95, 0.72, 0.42 }, "slash" },
    blood = { { 0.92, 0.22, 0.2 }, "slash" },
    goblin = { { 1, 0.55, 0.15 }, "bomb" },
    gold = { { 1, 0.8, 0.2 }, "disc" },
    steel = { { 0.9, 0.92, 1 }, "slash" },
}
-- (words of a card's icon or name, looked for in this order)
local WORDS = {
    { "lightning", "storm" }, { "thunder", "storm" }, { "fire", "fire" }, { "flame", "fire" }, { "immolat", "fire" },
    { "frost", "frost" }, { "ice", "frost" }, { "blizzard", "frost" }, { "arcane", "arcane" },
    { "shadow", "shadow" }, { "death", "shadow" }, { "curse", "shadow" }, { "holy", "holy" }, { "seal", "holy" },
    { "blessing", "holy" }, { "powerword", "holy" }, { "nature", "nature" }, { "druid", "nature" },
    { "coin", "gold" }, { "bomb", "goblin" }, { "gizmo", "goblin" },
}
local SETS = { pack = "beast", dragon = "fire", demon = "shadow", elemental = "water", giant = "earth",
               scourge = "frost", bandit = "blood", murloc = "water", goblin = "goblin", trade = "gold" }
-- (cards whose look their fields do not say: family, and the way a swing of theirs lands)
E.OVERRIDE = {
    aimedshot = { "beast", "arrow" }, entangling = { "earth" }, hibernate = { "nature" }, execute = { "blood" },
    shieldwall = { "steel" }, backstab = { "blood" }, ambush = { "blood" }, vanish = { "shadow" },
}

function E.Family(key)
    local c = D.CARDS[key] or {}
    local o = E.OVERRIDE[key]
    if o then return o[1] end
    if c.school and E.FAMILY[c.school] then return c.school end
    local set = D.SET_OF and D.SET_OF[key]
    if set and SETS[set.key] then return SETS[set.key] end
    local said = (tostring(c.icon or "") .. " " .. tostring(c.name or key)):lower():gsub("interface\\icons\\", "")
    for _, w in ipairs(WORDS) do
        if said:find(w[1], 1, true) then return w[2] end
    end
    if c.holy then return "holy" end
    if c.shadow then return "shadow" end
    if c.magic then return "arcane" end
    return "steel"
end

-- How a swing of this card lands
local function Blow(key, c, family)
    local o = E.OVERRIDE[key]
    if o and o[2] then return o[2] end
    local said = (tostring(c.icon or "") .. " " .. tostring(c.name or key)):lower()
    local function Has(...)
        for _, w in ipairs({ ... }) do if said:find(w, 1, true) then return true end end
    end
    if c.multi then return "rain" end
    if family == "storm" then return "zap" end
    if Has("bomb", "dynamite", "grenade", "rocket", "sapper") then return "bomb" end
    if Has("shot", "arrow", "spear", "dart") then return "arrow" end
    if Has("hammer", "smite", "judge") then return "smite" end
    if c.magic then return "bolt" end
    if Has("bite", "claw", "rake", "swipe", "shred", "maul", "pounce", "ravage") or family == "beast" or c.tribe then
        return "claw"
    end
    return "slash"
end

local function Swings(c)
    return (c.attack or c.each or c.roll or c.finisher or c.multi or c.sting or c.combo) and true or false
end

-- What a card shows: its family's colour and art, how its swing lands (blow, nil for none), and what it does the
-- moment it is played (now: { move, on = "self" or "other" }, at least one)
function E.Look(key)
    local c = D.CARDS[key]
    if not c then return nil end
    local family = E.Family(key)
    local f = E.FAMILY[family]
    local look = { key = key, family = family, colour = f[1], art = f[2], icon = (D.Icon and D.Icon(key)) or c.icon,
                   now = {} }
    local function Now(move, on) look.now[#look.now + 1] = { move, on = on or "self" } end
    if Swings(c) then look.blow = Blow(key, c, family) end
    if c.trap then Now("trap") end
    if c.immune then Now("bubble") end
    if c.block or c.harden or c.ward or c.hold then Now("ward") end
    if c.heal or c.mend or c.saves or c.lightMend or c.leech then Now("heal") end
    if c.totem then Now("totem")
    elseif c.banner or c.aura or c.seal or c.form or c.sharpen then Now("aura") end
    if c.stealth then Now("smoke") end
    if c.evade or c.dodge then Now("blur") end
    if c.counter then Now("counter") end
    if c.draw or c.kinDraw or c.raise or c.redeem or c.focus then Now("cards") end
    if c.steal or c.plunder then Now("steal") end
    if c.energy or c.surge or c.mana then Now("surge") end
    if c.coin or c.market or c.gain or c.hire or c.ruin or c.income then Now("coins") end
    if c.hurt then Now("blood") end
    if c.daze then Now("daze", "other") end
    if c.chill or c.chillOn then Now("chill", "other") end
    if c.venom or c.sting then Now("poison", "other") end
    if look.blow then Now("windup")
    elseif #look.now == 0 then Now("nova") end
    return look
end

---------------------------------------------------------------------------
-- The frame and its pieces
---------------------------------------------------------------------------
function E.New(parent)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints(parent)
    frame:SetFrameLevel((tonumber(parent:GetFrameLevel()) or 1) + 44)
    return { frame = frame, live = {}, pool = {} }
end

local function Num(v) v = ns.Plain(v); return type(v) == "number" and v or nil end

-- Where a fighter stands, in the effect frame's own points from its bottom left (and where the client cannot say
-- yet: by their side of the table)
local function Where(s, side)
    local ok, x, y = pcall(side.frame.GetCenter, side.frame)
    local okL, left = pcall(s.frame.GetLeft, s.frame)
    local okB, bottom = pcall(s.frame.GetBottom, s.frame)
    x, y, left, bottom = ok and Num(x), ok and Num(y), okL and Num(left), okB and Num(bottom)
    if x and y and left and bottom then
        local okS, sc = pcall(s.frame.GetEffectiveScale, s.frame)
        local okU, usc = pcall(UIParent.GetEffectiveScale, UIParent)
        sc, usc = okS and Num(sc), okU and Num(usc)
        local k = (sc and usc and sc > 0 and usc > 0) and (usc / sc) or 1
        return { x = x * k - left, y = y * k - bottom }
    end
    local w = Num(s.frame.GetWidth and s.frame:GetWidth()) or 1200
    return { x = side.flip and w * 0.86 or w * 0.14, y = side.flip and 420 or 160 }
end

-- One piece: it starts after `delay`, lives `life` seconds, and fn(k) (0 to 1) says where it is: x, y, width,
-- height, alpha, turn
local function Piece(s, delay, life, art, colour, fn, blend)
    s.live[#s.live + 1] = { t = -(delay or 0), life = life, art = art, colour = colour, fn = fn,
                            blend = blend or "BLEND" }
end

local function Later(s, delay, run)
    s.live[#s.live + 1] = { t = -(delay or 0), life = 0, run = run }
end
E.Later = Later

local function Release(s, p)
    if p.tex then
        p.tex:Hide()
        s.pool[#s.pool + 1] = p.tex
        p.tex = nil
    end
end

function E.Step(s, dt)
    if not s or #s.live == 0 then return end
    local now, keep = s.live, {}
    s.live = {}                                       -- (what a piece starts as it ends goes into a fresh list)
    for _, p in ipairs(now) do
        p.t = p.t + (dt or 0)
        if p.t < 0 then
            keep[#keep + 1] = p
        elseif p.run then
            ns.Protect(p.run)()
        else
            local t = p.tex
            if not t then
                t = table.remove(s.pool) or s.frame:CreateTexture(nil, "OVERLAY")
                p.tex = t
                t:SetTexture(p.art)
                if t.SetBlendMode then t:SetBlendMode(p.blend) end
                t:SetVertexColor(p.colour[1], p.colour[2], p.colour[3])
                t:Show()
            end
            local k = p.life > 0 and math.min(1, p.t / p.life) or 1
            local x, y, w, h, a, turn = p.fn(k)
            t:ClearAllPoints()
            t:SetPoint("CENTER", s.frame, "BOTTOMLEFT", x, y)
            t:SetSize(math.max(1, w), math.max(1, h))
            t:SetAlpha(math.max(0, math.min(1, a)))
            if t.SetRotation then pcall(t.SetRotation, t, turn or 0) end
            if p.t >= p.life then Release(s, p) else keep[#keep + 1] = p end
        end
    end
    for _, p in ipairs(s.live) do keep[#keep + 1] = p end
    s.live = keep
end

function E.Clear(s)
    if not s then return end
    for _, p in ipairs(s.live) do Release(s, p) end
    s.live = {}
end

---------------------------------------------------------------------------
-- The moves. Each: (s, look, at, from, delay) where `at` is where it happens and `from` where it comes from
---------------------------------------------------------------------------
local WHITE = { 1, 1, 1 }
local function Fade(k, rise, fall)                     -- up over `rise` of its life, down over the last `fall`
    rise, fall = rise or 0.15, fall or 0.35
    if k < rise then return k / rise end
    if k > 1 - fall then return (1 - k) / fall end
    return 1
end
local function Out(k) return 1 - (1 - k) * (1 - k) end
local function Lerp(a, b, k) return a + (b - a) * k end

local function Glow(s, at, colour, size, delay, life, peak)
    Piece(s, delay, life or 0.45, Art("disc"), colour, function(k)
        local d = size * (0.6 + 0.6 * Out(k))
        return at.x, at.y, d, d, (peak or 0.55) * Fade(k, 0.2, 0.6)
    end, "ADD")
end

local function Burst(s, at, colour, size, delay)
    Glow(s, at, colour, size, delay, 0.35, 0.8)
    Piece(s, delay, 0.4, Art("burst"), colour, function(k)
        local d = size * (0.4 + Out(k))
        return at.x, at.y, d, d, Fade(k, 0.05, 0.7), k * 0.8
    end, "ADD")
end

-- Small pieces flung out from a point
local function Fling(s, at, art, colour, n, far, size, delay, life, fall)
    for i = 1, n do
        local a = (i / n) * 2 * math.pi + i * 0.7
        local reach = far * (0.6 + 0.4 * ((i * 37) % 10) / 10)
        Piece(s, delay, life or 0.55, art, colour, function(k)
            local e = Out(k)
            return at.x + math.cos(a) * reach * e, at.y + math.sin(a) * reach * e - (fall or 0) * k * k,
                   size, size, Fade(k, 0.05, 0.5), a + k * 3
        end)
    end
end

local function Ring(s, at, colour, from, to, delay, life)
    Piece(s, delay, life or 0.5, Art("ring"), colour, function(k)
        local d = Lerp(from, to, Out(k))
        return at.x, at.y, d, d, Fade(k, 0.1, 0.6)
    end, "ADD")
end

-- The card's own picture over its player: what was played, at a glance
local function Badge(s, look, at, delay)
    local y = at.y + 120
    Glow(s, { x = at.x, y = y }, look.colour, 120, delay, 0.9, 0.6)
    Piece(s, delay, 0.9, look.icon or Art("disc"), WHITE, function(k)
        local d = 56 * (k < 0.18 and Lerp(1.8, 1, k / 0.18) or 1)
        return at.x, y + 14 * k, d, d, Fade(k, 0.12, 0.3)
    end)
end

local function Fly(s, from, to, art, colour, size, delay, life, arc, spin, blend)
    local turn = math.atan2 and math.atan2(to.y - from.y, to.x - from.x) or 0
    Piece(s, delay, life, art, colour, function(k)
        return Lerp(from.x, to.x, k), Lerp(from.y, to.y, k) + math.sin(k * math.pi) * (arc or 0), size, size,
               Fade(k, 0.1, 0.05), spin and k * spin or turn
    end, blend)
end

local M = {}
E.MOVES = M

-- (swings: they return how long until they strike)
function M.bolt(s, look, at, from, delay)
    for i = 1, 5 do
        Fly(s, from, at, Art("disc"), look.colour, 46 - i * 6, delay + i * 0.025, 0.36, 40, nil, "ADD")
    end
    Fly(s, from, at, Art(look.art), WHITE, 58, delay, 0.36, 40, look.art == "gust" and 9 or nil)
    Burst(s, at, look.colour, 150, delay + 0.36)
    Fling(s, at, Art(look.art), look.colour, 7, 90, 22, delay + 0.36, 0.5, 40)
    return 0.36
end

function M.zap(s, look, at, from, delay)
    local dx, dy = at.x - from.x, at.y - from.y
    local long = math.sqrt(dx * dx + dy * dy)
    local turn = math.atan2 and math.atan2(dy, dx) or 0
    for i = 0, 2 do
        Piece(s, delay + i * 0.09, 0.08, Art("bolt"), look.colour, function()
            return (from.x + at.x) / 2, (from.y + at.y) / 2 + (i - 1) * 8, math.max(40, long), 70 - i * 10, 1, turn
        end, "ADD")
    end
    Burst(s, at, look.colour, 140, delay + 0.1)
    return 0.12
end

function M.arrow(s, look, at, from, delay)
    Fly(s, from, at, Art("needle"), WHITE, 64, delay, 0.22, 14)
    for i = 1, 3 do Fly(s, from, at, Art("soft"), look.colour, 40 - i * 8, delay + i * 0.02, 0.22, 14, nil, "ADD") end
    Burst(s, at, look.colour, 100, delay + 0.22)
    return 0.22
end

local function Strokes(s, at, colour, n, size, delay, gap)
    for i = 1, n do
        local off = (i - (n + 1) / 2) * 24
        local turn = (i % 2 == 0) and 1.4 or -0.15
        Piece(s, delay + (i - 1) * gap, 0.3, Art("slash"), colour, function(k)
            local d = size * Lerp(0.5, 1.15, Out(k))
            return at.x + off, at.y - off * 0.3, d, d, Fade(k, 0.08, 0.6), turn
        end, "ADD")
    end
end

function M.slash(s, look, at, from, delay)
    Strokes(s, at, look.colour, 1, 170, delay + 0.1, 0)
    Fling(s, at, Art("burst"), look.colour, 5, 80, 18, delay + 0.14, 0.4, 30)
    return 0.14
end

function M.claw(s, look, at, from, delay)
    -- (claws are not leaves: a Druid's cat and bear cards strike in the beasts' colour)
    local colour = look.family == "nature" and E.FAMILY.beast[1] or look.colour
    Strokes(s, at, colour, 3, 150, delay + 0.1, 0.07)
    Fling(s, at, Art("disc"), E.FAMILY.blood[1], 6, 70, 10, delay + 0.2, 0.45, 90)
    return 0.18
end

function M.smite(s, look, at, from, delay)
    Piece(s, delay, 0.34, Art("hammer"), WHITE, function(k)
        return at.x, at.y + 190 * (1 - k * k), 110, 110, Fade(k, 0.15, 0.05), 1.6 - 2.2 * k
    end)
    Burst(s, at, look.colour, 180, delay + 0.34)
    Ring(s, { x = at.x, y = at.y - 60 }, look.colour, 40, 220, delay + 0.34, 0.4)
    return 0.34
end

function M.rain(s, look, at, from, delay)
    for i = 1, 9 do
        local dx = ((i * 53) % 9 - 4) * 24
        local d = delay + (i - 1) * 0.06
        Piece(s, d, 0.34, Art(look.art), look.art == "slash" and look.colour or WHITE, function(k)
            return at.x + dx + 40 * (1 - k), at.y - 30 + 230 * (1 - k), 40, 40, Fade(k, 0.1, 0.1), k * 2
        end)
        Glow(s, { x = at.x + dx, y = at.y - 30 }, look.colour, 60, d + 0.34, 0.3, 0.5)
    end
    return 0.4
end

function M.bomb(s, look, at, from, delay)
    Fly(s, from, at, Art("bomb"), WHITE, 58, delay, 0.5, 170, 7)
    Burst(s, at, E.FAMILY.fire[1], 230, delay + 0.5)
    Fling(s, at, Art("flame"), WHITE, 9, 120, 30, delay + 0.5, 0.55, 60)
    Fling(s, at, Art("cloud"), { 0.35, 0.32, 0.3 }, 5, 70, 70, delay + 0.6, 0.8)
    return 0.5
end

-- (what happens the moment it is played)
function M.windup(s, look, at, from, delay)
    for i = 1, 6 do
        local a = i / 6 * 2 * math.pi
        Piece(s, delay, 0.45, Art("disc"), look.colour, function(k)
            local r = 100 * (1 - Out(k))
            return at.x + math.cos(a + k * 2) * r, at.y + math.sin(a + k * 2) * r, 22, 22, Fade(k, 0.2, 0.2)
        end, "ADD")
    end
    Glow(s, at, look.colour, 140, delay + 0.3, 0.4)
end

function M.nova(s, look, at, from, delay)
    Ring(s, at, look.colour, 50, 280, delay, 0.55)
    Ring(s, at, look.colour, 30, 200, delay + 0.12, 0.5)
    Fling(s, at, Art(look.art), look.art == "slash" and look.colour or WHITE, 8, 130, 30, delay, 0.6)
end

function M.ward(s, look, at, from, delay)
    local colour = look.family == "holy" and look.colour or { 0.55, 0.75, 1 }
    Piece(s, delay, 0.9, Art("ring"), colour, function(k)
        local d = k < 0.3 and Lerp(320, 210, Out(k / 0.3)) or 210 + 8 * math.sin(k * 18)
        return at.x, at.y, d * 0.85, d, Fade(k, 0.2, 0.35)
    end, "ADD")
    Glow(s, at, colour, 190, delay + 0.15, 0.7, 0.35)
end

function M.bubble(s, look, at, from, delay)
    M.ward(s, { family = "holy", colour = E.FAMILY.holy[1] }, at, from, delay)
    Ring(s, at, E.FAMILY.holy[1], 260, 230, delay + 0.2, 0.9)
end

function M.heal(s, look, at, from, delay)
    local green = look.family == "holy" and look.colour or E.FAMILY.nature[1]
    local art = look.family == "holy" and "halo" or "flower"
    for i = 1, 9 do
        local dx = ((i * 41) % 9 - 4) * 17
        Piece(s, delay + (i - 1) * 0.05, 0.75, Art(art), art == "flower" and WHITE or green, function(k)
            return at.x + dx + 10 * math.sin(k * 6 + i), at.y - 80 + 170 * k, 24, 24, Fade(k, 0.2, 0.4)
        end)
    end
    Glow(s, at, green, 200, delay, 0.9, 0.4)
end

function M.aura(s, look, at, from, delay)
    for i = 1, 6 do
        local a = i / 6 * 2 * math.pi
        Piece(s, delay, 1.1, Art(look.art), look.art == "slash" and look.colour or WHITE, function(k)
            local t = a + k * 5
            return at.x + math.cos(t) * 90, at.y - 40 + math.sin(t) * 28 + 90 * k, 30, 30, Fade(k, 0.15, 0.3)
        end)
    end
    Ring(s, { x = at.x, y = at.y - 60 }, look.colour, 80, 210, delay, 0.8)
end

function M.totem(s, look, at, from, delay)
    local foot = { x = at.x + (at.x < 500 and 90 or -90), y = at.y - 60 }
    Piece(s, delay, 1.1, look.icon or Art("pennant"), WHITE, function(k)
        local rise = Out(math.min(1, k / 0.3))
        return foot.x, foot.y - 50 + 70 * rise, 46, 62 * rise, Fade(k, 0.05, 0.25)
    end)
    Ring(s, { x = foot.x, y = foot.y - 20 }, look.colour, 20, 170, delay + 0.25, 0.6)
    Fling(s, { x = foot.x, y = foot.y - 20 }, Art("cloud"), { 0.6, 0.48, 0.32 }, 5, 55, 36, delay + 0.2, 0.5)
end

function M.smoke(s, look, at, from, delay)
    for i = 1, 10 do
        local dx, dy = ((i * 47) % 10 - 5) * 17, ((i * 29) % 10 - 5) * 14
        Piece(s, delay + (i % 4) * 0.05, 0.9, Art("cloud"), { 0.32, 0.3, 0.36 }, function(k)
            local d = 60 + 70 * k
            return at.x + dx * (1 + k), at.y + dy + 40 * k, d, d * 0.8, 0.85 * Fade(k, 0.15, 0.55)
        end)
    end
end

function M.blur(s, look, at, from, delay)
    for i = 1, 3 do
        Piece(s, delay + (i - 1) * 0.08, 0.45, Art("wing"), { 0.75, 0.88, 1 }, function(k)
            return at.x + (at.x < 500 and -1 or 1) * (30 + 45 * i) * Out(k), at.y, 130, 130, 0.7 * Fade(k, 0.1, 0.7)
        end, "ADD")
    end
end

function M.counter(s, look, at, from, delay)
    Piece(s, delay, 0.55, Art("runes"), E.FAMILY.arcane[1], function(k)
        return at.x, at.y, 170, 110, Fade(k, 0.2, 0.2)
    end, "ADD")
    Fling(s, at, Art("crystal"), WHITE, 8, 120, 24, delay + 0.5, 0.45, 50)
    Ring(s, at, E.FAMILY.arcane[1], 60, 240, delay + 0.5, 0.35)
end

function M.daze(s, look, at, from, delay)
    for i = 1, 4 do
        local a = i / 4 * 2 * math.pi
        Piece(s, delay, 1.1, Art("burst"), E.FAMILY.gold[1], function(k)
            local t = a + k * 9
            return at.x + math.cos(t) * 62, at.y + 95 + math.sin(t) * 18, 30, 30, Fade(k, 0.1, 0.25), t
        end, "ADD")
    end
end

function M.chill(s, look, at, from, delay)
    for i = 1, 6 do
        local a = i / 6 * 2 * math.pi
        Piece(s, delay + i * 0.04, 0.8, Art("crystal"), WHITE, function(k)
            local d = 34 * Out(math.min(1, k * 3))
            return at.x + math.cos(a) * 70, at.y - 20 + math.sin(a) * 80, d, d, Fade(k, 0.05, 0.3)
        end)
    end
    Glow(s, at, E.FAMILY.frost[1], 200, delay, 0.8, 0.45)
end

function M.poison(s, look, at, from, delay)
    local green = { 0.5, 0.9, 0.2 }
    for i = 1, 9 do
        local dx = ((i * 31) % 9 - 4) * 18
        Piece(s, delay + (i - 1) * 0.06, 0.6, Art("disc"), green, function(k)
            local d = 10 + 14 * k
            return at.x + dx, at.y - 60 + 110 * k, d, d, 0.9 * Fade(k, 0.2, 0.4)
        end)
    end
    Piece(s, delay + 0.1, 0.8, Art("skull"), green, function(k)
        return at.x, at.y + 80 + 20 * k, 46, 46, Fade(k, 0.2, 0.4)
    end)
end

function M.blood(s, look, at, from, delay)
    Fling(s, at, Art("disc"), E.FAMILY.blood[1], 9, 60, 14, delay, 0.7, 140)
    Glow(s, at, E.FAMILY.blood[1], 160, delay, 0.5, 0.5)
end

function M.cards(s, look, at, from, delay)
    for i = 1, 3 do
        local start = { x = at.x + (at.x < 500 and 260 or -260), y = at.y + 230 }
        local stop = { x = at.x + (i - 2) * 30, y = at.y + 10 }
        Piece(s, delay + (i - 1) * 0.12, 0.45, Art("card"), WHITE, function(k)
            local e = Out(k)
            return Lerp(start.x, stop.x, e), Lerp(start.y, stop.y, e), 44, 60, Fade(k, 0.15, 0.2), (1 - e) * 3
        end)
    end
end

function M.steal(s, look, at, from, delay)
    for i = 1, 2 do
        Fly(s, from, at, Art("card"), WHITE, 56, delay + (i - 1) * 0.15, 0.55, 90, 6)
    end
    Glow(s, at, E.FAMILY.shadow[1], 160, delay + 0.6, 0.45)
end

function M.surge(s, look, at, from, delay)
    for i = 1, 10 do
        local a = i / 10 * 2 * math.pi
        Piece(s, delay + (i % 3) * 0.05, 0.5, Art("disc"), E.FAMILY.gold[1], function(k)
            local r = 140 * (1 - k * k)
            return at.x + math.cos(a) * r, at.y + math.sin(a) * r, 18, 18, Fade(k, 0.3, 0.1)
        end, "ADD")
    end
    Burst(s, at, E.FAMILY.gold[1], 90, delay + 0.52)
end

function M.coins(s, look, at, from, delay)
    for i = 1, 14 do
        local vx, vy = ((i * 43) % 14 - 7) * 15, 130 + ((i * 17) % 7) * 18
        Piece(s, delay + (i % 5) * 0.04, 0.8, Art("disc"), E.FAMILY.gold[1], function(k)
            return at.x + vx * k, at.y + vy * k - 230 * k * k, 20 * math.abs(math.cos(k * 9 + i)) + 4, 20,
                   Fade(k, 0.05, 0.2)
        end)
    end
end

function M.trap(s, look, at, from, delay)
    Piece(s, delay, 0.9, Art("net"), { 0.85, 0.75, 0.55 }, function(k)
        local d = Lerp(170, 90, Out(k))
        return at.x, at.y - 75 * Out(k), d, d * (1 - 0.6 * k), Fade(k, 0.1, 0.45)
    end)
end

-- (the hand going to the discards as a turn ends: cards turned over and dropped)
function M.discard(s, look, at, from, delay)
    for i = 1, 4 do
        local x = at.x + (i - 2.5) * 36
        Piece(s, delay + (i - 1) * 0.07, 0.55, Art("card"), WHITE, function(k)
            return x + (i - 2.5) * 30 * k, at.y + 60 - 150 * k * k, 36, 50, 0.9 * Fade(k, 0.1, 0.4), (i - 2.5) * k * 1.4
        end)
    end
end

-- (what is done to a side that no card of its own shows)
function M.shatter(s, look, at, from, delay)
    Fling(s, at, Art("crystal"), { 0.6, 0.75, 1 }, 7, 80, 24, delay, 0.6, 160)
end

function M.spikes(s, look, at, from, delay)                    -- thorns: needles back at the one who struck
    for i = 1, 3 do
        Fly(s, at, { x = from.x, y = from.y + (i - 2) * 40 }, Art("needle"), { 0.6, 0.9, 0.4 }, 40,
            delay + i * 0.05, 0.3, 20)
    end
end

function M.cheer(s, look, at, from, delay)
    for i = 0, 3 do
        local p = { x = at.x + ((i * 61) % 4 - 1.5) * 70, y = at.y + 90 + (i % 2) * 80 }
        local colour = E.FAMILY[({ "gold", "fire", "nature", "frost" })[i + 1]][1]
        Burst(s, p, colour, 110, delay + i * 0.3)
        Fling(s, p, Art("disc"), colour, 10, 90, 10, delay + i * 0.3, 0.8, 90)
    end
end

function M.defeat(s, look, at, from, delay)
    M.smoke(s, look, at, from, delay)
    Piece(s, delay + 0.3, 1.4, Art("ghost"), WHITE, function(k)
        return at.x, at.y + 40 + 120 * k, 80, 80, Fade(k, 0.2, 0.5)
    end)
end

---------------------------------------------------------------------------
-- What the window asks for
---------------------------------------------------------------------------
local function Calm() return ns.Calm() end

-- A card just played, `delay` seconds from now: its picture over the one who played it, and what it does at once.
-- from: their fighter; to: the other's. secret: a trap of theirs, face down (its picture is not to be seen)
function E.Cast(s, key, from, to, delay, secret)
    local look = s and E.Look(key)
    if not look or Calm() then return look end
    local a, b = Where(s, from), Where(s, to)
    delay = delay or 0
    if secret then
        Badge(s, { colour = E.FAMILY.steel[1], icon = Art("card") }, a, delay)
        M.trap(s, look, a, b, delay + 0.15)
        return look
    end
    Badge(s, look, a, delay)
    delay = delay + 0.15
    for _, n in ipairs(look.now) do
        if n.on == "other" then M[n[1]](s, look, b, a, delay) else M[n[1]](s, look, a, b, delay) end
        delay = delay + 0.15
    end
    return look
end

-- A card's swing landing, `delay` seconds from now: its picture over its player, its blow across the table, and
-- then arrive() (what the other side does about it). hit: the record of it (missed, blocked, thorns)
function E.Strike(s, key, from, to, hit, delay, arrive)
    local look = s and E.Look(key)
    if not look or Calm() then
        if arrive then arrive() end
        return
    end
    delay = delay or 0
    local a, b = Where(s, from), Where(s, to)
    Badge(s, look, a, delay)
    local takes = M[look.blow or "bolt"](s, look, b, a, delay + 0.12) or 0.3
    local at = delay + 0.12 + takes
    if hit and hit.missed then M.blur(s, look, b, a, at - 0.1)
    elseif hit and (hit.blocked or 0) > 0 then M.ward(s, look.family == "holy" and { family = "" } or look, b, a, at) end
    if hit and (hit.thorns or 0) > 0 then M.spikes(s, look, b, a, at + 0.1) end
    if arrive then Later(s, at, arrive) end
end

-- Something that happens to one side: "heal", "poison", "ward", "surge", "shatter", "aura", "cheer", "defeat",
-- "daze", "chill", "trap", "cards"
function E.Action(s, name, on, other, delay, family)
    if not s or Calm() or not M[name] then return end
    local f = E.FAMILY[family or "steel"]
    local a = Where(s, on)
    M[name](s, { family = family or "steel", colour = f[1], art = f[2] }, a, other and Where(s, other) or a, delay or 0)
end

-- A card taken in the draft: its picture flies to whoever took it
function E.Take(s, key, to, from)
    local look = s and E.Look(key)
    if not look or Calm() then return end
    local b = Where(s, to)
    local a = from and Where(s, from) or { x = Num(s.frame:GetWidth()) and s.frame:GetWidth() / 2 or 600, y = 200 }
    Fly(s, a, { x = b.x, y = b.y + 100 }, look.icon or Art("disc"), WHITE, 58, 0, 0.55, 110)
    Burst(s, { x = b.x, y = b.y + 100 }, look.colour, 90, 0.55)
end

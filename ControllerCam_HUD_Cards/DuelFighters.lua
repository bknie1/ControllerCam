-- ControllerCam HUD: Tinderbox's fighters (ns.DuelFighters). The two players stand at the table as the game's own
-- 3D models, turned to each other, and act out the match: a card played is a swing, a spell or a guard; swings
-- that land cross the table as a streak and strike the other; a Stronghold brought down is a fall.
--
--   F.New(parent, flip)          a fighter (flip: it stands on the right, facing left)
--   F.Cast(g, who)               who stands there: { unit = "player" }, { name = "Kel" } (found in your party, raid
--                                or as your target), { creature = id } (the Target Dummy), with { class, icon } for
--                                the crest drawn where no model can be: a player out of sight, a client without
--                                models, a creature it has never seen
--   F.Size(g, w, h)              (the window places g.frame itself)
--   F.Act(g, what)               "attack", "cast", "bless", "block", "dodge", "hit", "crit", "die", "cheer", "stand"
--   F.Impact(g, kind, colour)    "slash" or "burst" on it
--   F.Glow(g, colour)            a light behind it, coming up and dying
--   F.Strike(a, b, kind, colour, land)   a lunges, a streak crosses to b, then land() (the hit itself)
--   F.Step(g, dt)                every frame, while the window is open
--   F.Summon(sm, g, key, set)    a creature card's creature beside g: it attacks and is gone (at the end of this file)
--
-- Nothing here is needed for the game to be played: every call into a model is checked and guarded, and a fighter
-- that cannot be drawn is a crest. With "Reduce animations" on, fighters stand still: no lunge, no streak, no
-- gesture (a light and a mark still show where a blow landed).
--
-- From the Talk window's models (Talk.lua): the game sets a model's pose afresh once it has loaded it, so ours is
-- put back then; a model is moved with SetPosition, never its frame or its camera (those reload it, and it
-- flashes); an animation plays once, so the stance is set again when it ends.

local ADDON = ...
local ns = ControllerCamHUD.ns
local K = ns.Cards

local F = {}
ns.DuelFighters = F

-- The game's animation numbers. For each act, the first of these the model has (HasAnimation, where the client
-- can say; otherwise the first)
F.ANIMS = {
    stand = { 0 },
    attack = { 17, 16, 18 },        -- a one-handed swing, bare hands, two hands
    cast = { 53, 32, 51 },          -- a spell thrown at someone
    bless = { 54, 33, 32 },         -- a spell cast on yourself or all round
    block = { 24, 21, 20, 36 },     -- shield up, a parry
    dodge = { 30, 20 },
    hit = { 9, 8 },                 -- struck
    crit = { 10, 9 },               -- struck hard
    die = { 1 },
    cheer = { 68, 55 },             -- a cheer, a roar
}
F.STAYS = { die = true }            -- (not followed by the stance: a fallen fighter stays down)
F.FACING = 0.95                     -- how far each is turned to the other (radians; 0 faces you)
F.LUNGE, F.LUNGE_TIME = 0.45, 0.34  -- a swing: this far toward the other (the model's own units), there and back
F.RECOIL, F.RECOIL_TIME = 0.2, 0.3  -- struck: this far away from the blow
F.STREAK = 0.2                      -- seconds a swing takes to cross the table
F.DUMMY = 2673                      -- the Target Dummy's creature
F.CHECK, F.GIVE_UP = 0.25, 4        -- a model asked for is looked at this often, for this long, before the crest stays
F.SHARE = 0.5                       -- the crest's size, of the fighter's smaller side

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
end
local function Plain(v) if ns.IsSecret and ns.IsSecret(v) then return nil end return v end
local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end

F.told = {}                         -- (for the debug report: what was asked for and what came of it)
function F.Says()
    local out = {}
    for _, key in ipairs({ "you", "them", "summon" }) do
        local t = F.told[key]
        if t then out[#out + 1] = ("%s %s: %s"):format(key, tostring(t.who), tostring(t.how)) end
    end
    return "fighters: " .. (#out > 0 and table.concat(out, "; ") or "none yet")
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
function F.New(parent, flip)
    local g = { flip = flip, w = 160, h = 200 }
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(g.w, g.h)
    g.frame = f
    g.shadow = f:CreateTexture(nil, "BACKGROUND")           -- (the ground under its feet)
    g.shadow:SetTexture(ns.media.soft)
    g.shadow:SetVertexColor(0, 0, 0, 0.55)
    g.glow = f:CreateTexture(nil, "BACKGROUND", nil, 1)     -- (a light behind it: a heal, a blessing, poison)
    g.glow:SetTexture(ns.media.soft)
    if g.glow.SetBlendMode then g.glow:SetBlendMode("ADD") end
    g.glow:SetAlpha(0)
    -- the crest, where no model stands: a round stone in the class's colour, and its sign on it
    g.stone = f:CreateTexture(nil, "BORDER")
    g.stone:SetTexture(K.ART.gem)
    g.crest = f:CreateTexture(nil, "ARTWORK")
    g.crest:SetPoint("CENTER", g.stone, "CENTER", 0, 0)

    local ok, model = pcall(CreateFrame, "PlayerModel", nil, f)
    if ok and type(model) == "table" and type(model.SetUnit) == "function" then
        model:SetAllPoints(f)
        model:Hide()
        g.model = model
        Try(model.SetScript, model, "OnModelLoaded", function() g.loaded = true; F.Pose(g) end)
        Try(model.SetScript, model, "OnAnimFinished", function()
            if g.act and not F.STAYS[g.act] then g.act = nil; F.Play(g, "stand") end
        end)
    end

    g.over = CreateFrame("Frame", nil, f)                   -- (over the model: where a blow shows)
    g.over:SetAllPoints(f)
    g.over:SetFrameLevel((tonumber(f:GetFrameLevel()) or 1) + 6)
    g.mark = g.over:CreateTexture(nil, "OVERLAY")
    if g.mark.SetBlendMode then g.mark:SetBlendMode("ADD") end
    g.mark:SetPoint("CENTER", f, "CENTER", 0, 0)
    g.mark:SetAlpha(0)
    F.Size(g, g.w, g.h)
    f:Hide()
    return g
end

function F.Size(g, w, h)
    w, h = math.max(40, math.floor(w)), math.max(40, math.floor(h))
    g.w, g.h = w, h
    g.frame:SetSize(w, h)
    g.shadow:ClearAllPoints()
    g.shadow:SetPoint("CENTER", g.frame, "BOTTOM", 0, h * 0.07)
    g.shadow:SetSize(w * 0.85, h * 0.16)
    g.glow:ClearAllPoints()
    g.glow:SetPoint("CENTER", g.frame, "CENTER", 0, 0)
    g.glow:SetSize(w * 1.25, h * 1.1)
    local side = math.floor(math.min(w, h) * F.SHARE)
    g.stone:ClearAllPoints()
    g.stone:SetPoint("CENTER", g.frame, "CENTER", 0, h * 0.04)
    g.stone:SetSize(side * 1.3, side * 1.3)
    g.crest:SetSize(side, side)
    local m = math.floor(math.min(w, h) * 0.8)
    g.mark:SetSize(m, m)
end

---------------------------------------------------------------------------
-- Who stands there
---------------------------------------------------------------------------
-- The unit a player's name belongs to, if they are in sight: your target, or one of your party or raid
local function UnitOf(name)
    if type(name) ~= "string" or name == "" then return nil end
    local short = name:match("^([^%-]+)") or name
    local function Is(unit)
        local n = Plain(Try(UnitName, unit))
        if type(n) ~= "string" or (n ~= name and n ~= short) then return false end
        if UnitIsVisible and not ns.Yes(Try(UnitIsVisible, unit)) then return false end
        return true
    end
    if Is("target") then return "target" end
    for i = 1, 4 do if Is("party" .. i) then return "party" .. i end end
    local n = Num(Try(GetNumGroupMembers)) or 0
    if n > 5 then
        for i = 1, math.min(40, n) do if Is("raid" .. i) then return "raid" .. i end end
    end
    return nil
end

-- The crest: your own portrait, a class's sign, or an icon
local function Crest(g, who)
    local tex = g.crest
    local col = who.colour or { 0.75, 0.62, 0.4 }
    g.stone:SetVertexColor(col[1], col[2], col[3])
    if who.unit == "player" and SetPortraitTexture and pcall(SetPortraitTexture, tex, "player") then
        tex:SetTexCoord(0, 1, 0, 1)
        return
    end
    local c = who.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[who.class]
    if c then
        tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
        tex:SetTexCoord(c[1], c[2], c[3], c[4])
    else
        tex:SetTexture(who.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        tex:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    end
end

local function ShowModel(g, on)
    if g.model then if on then g.model:Show() else g.model:Hide() end end
    if on then g.stone:Hide(); g.crest:Hide() else g.stone:Show(); g.crest:Show() end
    g.drawn = on and "model" or "crest"
    local t = F.told[g.flip and "them" or "you"]
    if t then t.how = g.drawn end
end

-- Has the model something to show yet? (a client that cannot say is believed once OnModelLoaded has run)
local function Loaded(g)
    local m = g.model
    if not m then return false end
    if g.loaded then return true end
    local id = Num(Try(m.GetModelFileID, m))
    if id and id > 0 then return true end
    local path = Plain(Try(m.GetModel, m))
    return type(path) == "string" and path ~= ""
end

function F.Cast(g, who)
    if not who then
        g.key = nil
        g.frame:Hide()
        return
    end
    local unit = who.unit or UnitOf(who.name)
    local key = (unit and ("u:" .. unit .. ":" .. tostring(who.name))) or (who.creature and ("c:" .. who.creature))
        or ("x:" .. tostring(who.class) .. ":" .. tostring(who.name))
    g.frame:Show()
    if g.key == key then return end
    g.key, g.loaded, g.act, g.waited, g.checkIn = key, false, nil, 0, 0
    g.lunge, g.asked = nil, false
    F.told[g.flip and "them" or "you"] = { who = key, how = "crest" }
    Crest(g, who)
    ShowModel(g, false)
    local m = g.model
    if not m then return end
    Try(m.ClearModel, m)
    if unit then
        g.asked = pcall(m.SetUnit, m, unit)
    elseif who.creature and type(m.SetCreature) == "function" then
        g.asked = pcall(m.SetCreature, m, who.creature)
    end
    if g.asked then m:Show(); F.Pose(g) end          -- (shown so it loads; the crest stays until it has)
end

-- The model as it should stand: full length, turned to the other, in its stance (or what it is in the middle of)
function F.Pose(g)
    local m = g.model
    if not (m and g.asked) then return end
    Try(m.SetPortraitZoom, m, 0)
    Try(m.SetCamDistanceScale, m, 1)
    Try(m.SetFacing, m, g.flip and -F.FACING or F.FACING)
    Try(m.SetPosition, m, 0, g.lunge or 0, 0)
    F.Play(g, g.act or "stand")
end

---------------------------------------------------------------------------
-- Acting
---------------------------------------------------------------------------
function F.Play(g, what)
    local m = g.model
    if not (m and g.asked) then return false end
    local list = F.ANIMS[what] or F.ANIMS.stand
    local id = list[1]
    if type(m.HasAnimation) == "function" then
        for _, a in ipairs(list) do
            if ns.Yes(Try(m.HasAnimation, m, a)) then id = a; break end
        end
    end
    Try(m.SetAnimation, m, id)
    return true
end

function F.Act(g, what)
    if not g.key then return end
    if what ~= "stand" and what ~= "die" and ns.Calm() then return end    -- (Reduce animations: it stands)
    if g.act == "die" and what ~= "stand" then return end                 -- (down stays down, until the next match)
    g.act = what ~= "stand" and what or nil
    F.Play(g, what)
end

-- The model moved sideways, toward the other (dy over 0) or away, there and back; the frame never moves
local function Shove(g, dy, time)
    local m = g.model
    if not (m and g.asked) or ns.Calm() then return end
    local way = g.flip and -1 or 1
    if g.shove then g.shove:Cancel() end
    g.shove = ns.Tween(time, function(k)
        local there = k < 0.35 and (k / 0.35) or (1 - (k - 0.35) / 0.65)    -- (out fast, back slower)
        g.lunge = dy * way * there
        Try(m.SetPosition, m, 0, g.lunge, 0)
    end, function() g.lunge = nil; Try(m.SetPosition, m, 0, 0, 0) end)
end

function F.Glow(g, colour, peak)
    if not g.key then return end
    g.glow:SetVertexColor(colour[1], colour[2], colour[3])
    ns.FX.Flash(g.glow, peak or 0.8, 0.08, 0.7)
end

-- A blow shown on it: claw strokes ("slash") or a star of light ("burst"), in a colour
function F.Impact(g, kind, colour)
    if not g.key then return end
    g.mark:SetTexture(kind == "slash" and K.ART.slash or K.ART.burst)
    g.mark:SetTexCoord(g.flip and 1 or 0, g.flip and 0 or 1, 0, 1)       -- (the strokes come from the other side)
    g.mark:SetVertexColor(colour[1], colour[2], colour[3])
    ns.FX.Flash(g.mark, 1, 0.04, 0.45)
    ns.FX.Pop(g.mark, 0.55, 0.16)
end

-- A streak of light across the table (made once, on the window's body, over the cards)
function F.Streak(parent)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetAllPoints(parent)
    holder:SetFrameLevel((tonumber(parent:GetFrameLevel()) or 1) + 40)
    local s = { holder = holder }
    s.head = holder:CreateTexture(nil, "OVERLAY")
    s.head:SetTexture(ns.media.spark or ns.media.soft)
    s.tail = holder:CreateTexture(nil, "ARTWORK")
    s.tail:SetTexture(ns.media.soft)
    for _, t in ipairs({ s.head, s.tail }) do
        if t.SetBlendMode then t:SetBlendMode("ADD") end
        t:SetAlpha(0)
    end
    return s
end

-- a swings at b: a's gesture and lunge, the streak from a to b, and then land() (what the blow did)
function F.Strike(streak, a, b, kind, colour, land)
    if not (a.key and b.key) or ns.Calm() or not streak then
        if land then land() end
        return
    end
    F.Act(a, kind == "burst" and "cast" or "attack")
    Shove(a, F.LUNGE, F.LUNGE_TIME)
    local ax, ay = a.frame:GetCenter()
    local bx, by = b.frame:GetCenter()
    local px, py = streak.holder:GetLeft(), streak.holder:GetBottom()
    ax, ay, bx, by, px, py = Num(ax), Num(ay), Num(bx), Num(by), Num(px), Num(py)
    if not (ax and ay and bx and by and px and py) then
        if land then land() end
        return
    end
    local sc = Num(Try(streak.holder.GetEffectiveScale, streak.holder)) or 1
    local usc = Num(Try(UIParent.GetEffectiveScale, UIParent)) or 1
    local k0 = (sc > 0 and usc > 0) and (usc / sc) or 1       -- (GetCenter is in the screen's units)
    ax, ay, bx, by = ax * k0 - px, ay * k0 - py, bx * k0 - px, by * k0 - py
    local head, tail = streak.head, streak.tail
    head:SetVertexColor(colour[1], colour[2], colour[3])
    tail:SetVertexColor(colour[1], colour[2], colour[3])
    head:SetSize(46, 46)
    tail:SetSize(110, 22)
    if streak.run then streak.run:Cancel() end
    streak.run = ns.Tween(F.STREAK, function(k)
        local x, y = ax + (bx - ax) * k, ay + (by - ay) * k + math.sin(k * math.pi) * 26   -- (a low arc)
        local back = math.max(0, k - 0.18)
        local tx, ty = ax + (bx - ax) * back, ay + (by - ay) * back + math.sin(back * math.pi) * 26
        head:ClearAllPoints()
        head:SetPoint("CENTER", streak.holder, "BOTTOMLEFT", x, y)
        tail:ClearAllPoints()
        tail:SetPoint("CENTER", streak.holder, "BOTTOMLEFT", tx, ty)
        local a1 = k < 0.15 and k / 0.15 or 1
        head:SetAlpha(a1)
        tail:SetAlpha(a1 * 0.6)
    end, function()
        head:SetAlpha(0)
        tail:SetAlpha(0)
        if land then land() end
    end, ns.Ease.Smooth)
end

-- Struck: the blow's mark, a light in its colour, the recoil and the wince (hard: a heavy blow)
function F.Struck(g, kind, colour, hard)
    F.Impact(g, kind, colour)
    F.Glow(g, colour, hard and 0.9 or 0.55)
    F.Act(g, hard and "crit" or "hit")
    Shove(g, -F.RECOIL * (hard and 1.5 or 1), F.RECOIL_TIME)
end

-- Every frame: a model asked for is looked at until it has loaded (then it takes the crest's place), or given up on
function F.Step(g, dt)
    if not (g.key and g.asked) or g.drawn == "model" then return end
    g.waited = (g.waited or 0) + dt
    g.checkIn = (g.checkIn or 0) - dt
    if g.checkIn > 0 then return end
    g.checkIn = F.CHECK
    if Loaded(g) then
        ShowModel(g, true)
        F.Pose(g)
    elseif g.waited > F.GIVE_UP then
        g.asked = false                                   -- (nothing came: the crest stays)
        if g.model then g.model:Hide() end
        local t = F.told[g.flip and "them" or "you"]
        if t then t.how = "crest (no model came)" end
    end
end

---------------------------------------------------------------------------
-- A creature card's creature: it steps onto the table beside the fighter who played it, attacks, and is gone.
--   F.NewSummon(parent)              one stand-in, used for every creature card in turn
--   F.Summon(sm, g, key, set)        the creature of card `key` (of set `set`), beside fighter g
-- Which creature: the card's own (F.CREATURES, as Classic numbers them), and where the client cannot draw that one
-- (it draws only creatures it has met), one of the set's kind out of your Field Guide's bestiary: a creature you
-- have fought yourself. Beasts are too many kinds for that (a boar is no wolf), so a beast card shows its own
-- creature or none. Nothing comes of a creature that cannot be drawn: the card plays as ever.
---------------------------------------------------------------------------
F.CREATURES = {
    wolfpack = 69, spider = 30, raptor = 685,           -- Timber Wolf, Forest Spider, Stranglethorn Raptor
    whelps = 1042, imp = 416, voidwalker = 1860, infernal = 89,
    blade = 116, tidehunter = 127, oracle = 517,        -- Defias Bandit, Murloc Tidehunter, Murloc Oracle
}
F.SUMMON = { fadeIn = 0.15, hold = 1.25, out = 0.3, wait = 0.35, size = 0.75, aside = 0.36 }

function F.NewSummon(parent)
    local sm = { tries = {} }
    local f = CreateFrame("Frame", nil, parent)
    f:SetFrameLevel((tonumber(parent:GetFrameLevel()) or 1) + 36)
    f:Hide()
    sm.frame = f
    sm.shadow = f:CreateTexture(nil, "BACKGROUND")
    sm.shadow:SetTexture(ns.media.soft)
    sm.shadow:SetVertexColor(0, 0, 0, 0.5)
    local ok, model = pcall(CreateFrame, "PlayerModel", nil, f)
    if ok and type(model) == "table" and type(model.SetCreature) == "function" then
        model:SetAllPoints(f)
        sm.model = model
        Try(model.SetScript, model, "OnModelLoaded", function() sm.loaded = true; F.SummonPose(sm) end)
    end
    return sm
end

-- Creatures of a set's kind out of your bestiary (the Field Guide's journal), the most fought first
function F.Kin(set)
    local out = {}
    if not set or set.key == "pack" or set.tid == 7 then return out end
    local journal = ns.db and ns.db.journal
    local beasts = type(journal) == "table" and type(journal.beasts) == "table" and journal.beasts or {}
    local found = {}
    for _, e in pairs(beasts) do
        if type(e) == "table" and e.tid == set.tid and type(e.npc) == "number" and (tonumber(e.kills) or 0) > 0 then
            found[#found + 1] = e
        end
    end
    table.sort(found, function(a, b)
        if (a.kills or 0) ~= (b.kills or 0) then return (a.kills or 0) > (b.kills or 0) end
        return a.npc < b.npc
    end)
    for i = 1, math.min(3, #found) do out[i] = found[i].npc end
    return out
end

function F.SummonPose(sm)
    local m = sm.model
    if not m then return end
    Try(m.SetPortraitZoom, m, 0)
    Try(m.SetCamDistanceScale, m, 1)
    Try(m.SetFacing, m, sm.flip and -F.FACING or F.FACING)
    Try(m.SetPosition, m, 0, 0, 0)
end

local function Ask(sm)
    local m = sm.model
    local npc = table.remove(sm.tries, 1)
    if not npc then return false end
    sm.loaded, sm.waited, sm.npc = false, 0, npc
    Try(m.ClearModel, m)
    if not pcall(m.SetCreature, m, npc) then return Ask(sm) end
    F.SummonPose(sm)
    return true
end

function F.Summon(sm, g, key, set)
    local m = sm and sm.model
    if not (m and g and g.key) or ns.Calm() then return false end
    local tries = {}
    if F.CREATURES[key] then tries[#tries + 1] = F.CREATURES[key] end
    for _, npc in ipairs(F.Kin(set)) do tries[#tries + 1] = npc end
    if #tries == 0 then return false end
    local S = F.SUMMON
    local w, h = g.w * S.size, g.h * S.size
    sm.flip, sm.tries, sm.t, sm.shown = g.flip, tries, nil, false
    sm.frame:ClearAllPoints()
    sm.frame:SetPoint("BOTTOM", g.frame, "BOTTOM", g.w * S.aside * (g.flip and -1 or 1), 0)
    sm.frame:SetSize(w, h)
    sm.shadow:ClearAllPoints()
    sm.shadow:SetPoint("CENTER", sm.frame, "BOTTOM", 0, h * 0.07)
    sm.shadow:SetSize(w * 0.8, h * 0.15)
    sm.shadow:SetAlpha(0)
    m:SetAlpha(0)
    sm.frame:Show()
    sm.on = Ask(sm)
    if not sm.on then sm.frame:Hide() end
    F.told.summon = { who = tostring(key), how = sm.on and "asked" or "not asked" }
    return sm.on
end

-- Every frame: wait for the creature to be drawn (the next one, when it is not); then it fades in, attacks, and
-- fades out
function F.SummonStep(sm, dt)
    if not (sm and sm.on) then return end
    local m, S = sm.model, F.SUMMON
    if not sm.t then
        sm.waited = (sm.waited or 0) + dt
        local id = Num(Try(m.GetModelFileID, m))
        local path = Plain(Try(m.GetModel, m))
        if sm.loaded or (id and id > 0) or (type(path) == "string" and path ~= "") then
            sm.t = 0
            F.SummonPose(sm)
            local anim = F.ANIMS.attack[2]
            if type(m.HasAnimation) == "function" then
                for _, a in ipairs({ 16, 17, 18 }) do
                    if ns.Yes(Try(m.HasAnimation, m, a)) then anim = a; break end
                end
            end
            Try(m.SetAnimation, m, anim)
            if F.told.summon then F.told.summon.how = "drawn: " .. tostring(sm.npc) end
        elseif sm.waited > S.wait then
            if not Ask(sm) then
                sm.on = false
                sm.frame:Hide()
                if F.told.summon then F.told.summon.how = "none could be drawn" end
            end
        end
        return
    end
    sm.t = sm.t + dt
    local a = ns.Envelope(sm.t, S.fadeIn, S.hold, S.out)
    if not a then
        sm.on = false
        sm.frame:Hide()
        Try(m.ClearModel, m)
        return
    end
    m:SetAlpha(a)
    sm.shadow:SetAlpha(a)
end

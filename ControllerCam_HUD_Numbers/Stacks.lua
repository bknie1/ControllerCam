-- ControllerCam HUD: stacks at full.
-- Some buffs of yours build up in stacks and are worth the most when they are full: a paladin's Echo of Command
-- (what Seal of Command builds; the Seal itself never stacks) at three, a shaman's Maelstrom Weapon at five. The
-- moment one is full it calls out with your cooldowns (Numbers.lua), at the top of their stack: its icon and
-- "Echo of Command", popping gold. In a fight it stays there, pinned, until the stacks are spent or the buff
-- is gone; out of a fight it holds its beat and fades like any other. Still full when a fight starts: it comes
-- back and is pinned.
--
-- In a fight this game keeps your buffs to itself: the list of them comes back empty of anything an addon may
-- look at (names, numbers, counts). So a listed buff is asked for by its spell (GetPlayerAuraBySpellID), which
-- needs no list. Its count may still be one we can hand on but not look at, so there is no telling the moment
-- it is full. Then the game shows it for us: the same icon and words, "Echo of Command" in gold, stand just
-- over the callouts inside a window that is as wide as a bar the game fills from the count itself (empty below
-- full, whole at full). Nothing shows until it is full, as with the callout; only the pop is missing.
--
-- And in a fight the game may answer nothing asked by spell either (seen: found 98 times out of a fight, never
-- in one). What is left is the whole list of what is on you, every detail of it hidden: which one is Echo of
-- Command can't be looked at. So the game sorts that out as well (the sieve, below): for every hidden buff a
-- row with the same icon and words, behind three such windows: one open only if the buff's spell number is at
-- least Echo of Command's, one only if it is at most that, one only if its count is full.
--
-- Only the buffs listed here: plenty of buffs stack without it being news (a paladin's Vengeance), so nothing
-- is guessed from a count that grows.
--
-- The buffs kept in sight (Tracked.lua: a druid's Clearcasting, and any you add) go the same way, as a stack
-- that is full while it is on you at all: the callout while it is up, pinned in a fight, let go when it is spent
-- or fades; in a fight that hides it, the game shows it for us (the sieve, with no count to wait for).

local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local N = ns.Numbers

local S = { active = false, watch = {}, rows = {}, ever = {},
            tally = { reads = 0, fight = 0, short = 0, shortFight = 0, found = 0, foundFight = 0, secret = 0,
                      refused = 0, by = {}, source = {}, lists = 0, noLists = 0, hidden = 0, sieved = 0, unsieved = 0 },
            sieve = {}, cands = {}, found = {} }
ns.Stacks = S

-- Full at this many: the buff's spell, its name in English (should the game not tell the spell's name in your
-- language), how many, whose. A fifth, true: a buff kept in sight (Tracked.lua), full while it is on you; its
-- spell may be missing (one of yours known by its name only)
S.STACKS = {
    { 1311703, "Echo of Command", 3, "PALADIN" },
    { 1311704, "Echo of Righteousness", 3, "PALADIN" },
    { 53817, "Maelstrom Weapon", 5, "SHAMAN" },
    { 344179, "Maelstrom Weapon", 5, "SHAMAN" },
}
S.KNOWN = S.STACKS
S.SIEVE = 64                       -- at most this many rows of the sieve (hidden buffs times listed spells)
S.ROWS = 2                         -- at most this many buffs the game shows for us at once
S.ICON, S.SIZE, S.WIDE = 22, 18, 300
S.UP = 74                          -- those sit this far over the cooldown callouts' start: clear of their pop
S.ROW = 28                         -- from one to the next
S.TALL = 66                        -- a row's window is this tall: room for its flames to rise over the words
S.GOLD = { 1, 0.82, 0.3 }
local READ = 0.1

local function Num(v)
    v = ns.Plain(v)
    return type(v) == "number" and v or nil
end

local function SpellName(id)
    local get = (C_Spell and C_Spell.GetSpellName) or GetSpellInfo
    if not get then return nil end
    local ok, n = pcall(get, id)
    return ok and type(n) == "string" and not ns.IsSecret(n) and n ~= "" and n or nil
end

local function SpellIcon(id)
    local get = (C_Spell and C_Spell.GetSpellTexture) or GetSpellTexture
    if not get then return nil end
    local ok, tex = pcall(get, id)
    return ok and ns.Plain(tex) or nil
end

local byId, byName, tracked, lowered
local function Class()
    if not UnitClass then return nil end
    local ok, _, c = pcall(UnitClass, "player")
    return ok and type(c) == "string" and not ns.IsSecret(c) and c or nil
end

-- What is listed now: the stacks (with "Stacks at full" on), and the buffs kept in sight (with that on)
local function Lists()
    byId, byName, tracked, lowered = {}, {}, {}, {}
    local known = {}
    if ns.db and ns.db.stackFull then
        for _, k in ipairs(S.STACKS) do known[#known + 1] = k end
        -- the Echoes of other Seals, learned as they were seen on you (below), from sessions before too
        local have = {}
        for _, k in ipairs(S.STACKS) do have[k[1]] = true end
        for id, name in pairs(ns.db.stackEchoes or {}) do
            if type(id) == "number" and type(name) == "string" and not have[id] then
                known[#known + 1] = { id, name, 3, "PALADIN" }
            end
        end
    end
    if ns.db and ns.db.trackBuffs and ns.Tracked then
        local class = Class()
        for _, e in ipairs(ns.Tracked.Watched(class)) do
            if #e.ids == 0 then known[#known + 1] = { nil, e.name, 1, class, true } end
            for _, id in ipairs(e.ids) do known[#known + 1] = { id, e.name, 1, class, true } end
        end
    end
    S.KNOWN = known
    for _, k in ipairs(known) do
        if k[1] then byId[k[1]] = k[3] end
        byName[k[2]] = k[3]
        local n = k[1] and SpellName(k[1])
        if n then byName[n] = k[3] end
        if k[5] then                                                  -- (one you typed: in any case)
            if k[1] then tracked[k[1]] = true end
            tracked[k[2]] = true
            lowered[k[2]:lower()] = k[3]
            if n then tracked[n] = true end
        end
    end
end

-- The list of buffs kept in sight changed (Tracked.lua): read again
function S.Relist() byId = nil end

-- Is this a buff kept in sight (full while it is on you)?
function S.Tracked(name, id)
    if not byId then Lists() end
    return (id and tracked[id]) or (type(name) == "string" and (tracked[name] or lowered[name:lower()]) and true)
        or false
end

-- Every Seal leaves an Echo of its own (Echo of Command, Echo of Righteousness...), each a buff with its own
-- spell. In a fight only the spell's number can pick one out, so an Echo read on you out of a fight is kept,
-- with its number, for good: full at three like the others
function S.Learn(id, name)
    if not ns.db then return end
    ns.db.stackEchoes = ns.db.stackEchoes or {}
    if ns.db.stackEchoes[id] then return end
    ns.db.stackEchoes[id] = name
    ns.Note("stacks: learned %s (%d)", name, id)
    byId = nil
end

-- How many stacks is full for this buff; nil for one that isn't listed
function S.Top(name, id)
    if not byId then Lists() end
    return (id and byId[id]) or byName[name] or (type(name) == "string" and lowered[name:lower()]) or nil
end

-- A listed buff, asked for by its spell: the effect (its details may be ones we can't look at), or nil.
-- Second: false when the game has no such call or refused it (then your buffs are read as a list instead)
-- The game has more than one way to be asked, and in a fight may answer one and not another: each is tried in
-- turn, and which one answered is counted for the debug report
S.WAYS = {
    { "GetPlayerAuraBySpellID", function(f, id) return f(id) end },
    { "GetUnitAuraBySpellID", function(f, id) return f("player", id) end },
    { "GetAuraDataBySpellName", function(f, id, name) return f("player", name, "HELPFUL") end },
}
local function BySpell(id, name)
    local A, could, fighting = C_UnitAuras, false, nil
    for _, way in ipairs(S.WAYS) do
        local f = A and A[way[1]]
        local byName = way[1] == "GetAuraDataBySpellName"
        if f and ((byName and name) or (not byName and id)) then
            local ok, a = pcall(way[2], f, id, name)
            if not ok then
                S.tally.refused = S.tally.refused + 1
            else
                could = true
                if a ~= nil and not ns.IsSecret(a) and type(a) == "table" then
                    if fighting == nil then fighting = ns.Yes(UnitAffectingCombat and UnitAffectingCombat("player")) end
                    local key = way[1] .. (fighting and " in a fight" or "")
                    S.tally.by[key] = (S.tally.by[key] or 0) + 1
                    return a, true
                end
            end
        end
    end
    return nil, could
end

-- Everything that helps and is on you, as the game lists it (details may be hidden), or nil
local function All()
    local get = C_UnitAuras and C_UnitAuras.GetUnitAuras
    if not get or (ns.UnitFrames and ns.UnitFrames.fake) then return nil end
    local ok, all = pcall(get, "player", "HELPFUL")
    if ok and type(all) == "table" and not ns.IsSecret(all) then return all end
end

local function ByIndex()
    local get, list = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex, {}
    if not get then return nil end
    for i = 1, 40 do
        local ok, a = pcall(get, "player", i, "HELPFUL")
        if not ok or a == nil then break end
        list[#list + 1] = a
    end
    return list
end

local function ByInstance()
    local ids, get = C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs, C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID
    if not (ids and get) then return nil end
    local ok, all = pcall(ids, "player", "HELPFUL")
    if not ok or type(all) ~= "table" then return nil end
    local list = {}
    for _, id in ipairs(all) do
        local got, a = pcall(get, "player", id)
        if got and a ~= nil then list[#list + 1] = a end
    end
    return list
end

-- The game's own row of your buffs (top right): each button's picture and count, as the game set them. No
-- spell there, so such a one is told by its picture
local function Buttons()
    local frames = BuffFrame and BuffFrame.auraFrames
    if type(frames) ~= "table" then return nil end
    local list = {}
    for _, b in ipairs(frames) do
        if type(b) == "table" and b.IsShown and b:IsShown() then
            local info = b.buttonInfo
            local tex = b.Icon and b.Icon.GetTexture and b.Icon:GetTexture()
            if type(info) == "table" and info.texture ~= nil then tex = info.texture end
            local count = type(info) == "table" and info.count or nil
            if tex ~= nil then list[#list + 1] = { byIcon = true, iconId = tex, applications = count } end
        end
    end
    return list
end

S.SOURCES = {
    { "GetUnitAuras", function() return All() end },
    { "GetAuraDataByIndex", ByIndex },
    { "GetAuraDataByAuraInstanceID", ByInstance },
    { "the game's buff buttons", Buttons },
}

-- For the debug report: what each of those gives in a fight (the last look)
local function Kind(v)
    if v == nil then return "nil" end
    if ns.IsSecret(v) then return "secret" end
    return type(v)
end
local function Fields(t, max)
    if type(t) ~= "table" or ns.IsSecret(t) then return Kind(t) end
    local out = {}
    for k, v in pairs(t) do
        if type(k) == "string" and #out < (max or 30) then out[#out + 1] = k .. "=" .. Kind(v) end
    end
    table.sort(out)
    return "{" .. table.concat(out, ", ") .. "}"
end
function S.Probe()
    local out, A = {}, C_UnitAuras or {}
    local function Try(label, f, ...)
        if not f then out[#out + 1] = label .. ": missing"; return end
        local ok, v = pcall(f, ...)
        local says = ok and Kind(v) or ("refused: " .. tostring(v):sub(1, 80))
        if ok and type(v) == "table" and not ns.IsSecret(v) then
            says = ("table of %d; first %s"):format(#v, Fields(v[1]))
            if #v == 0 and next(v) ~= nil then says = "one: " .. Fields(v) end
        end
        out[#out + 1] = label .. ": " .. says
        return ok and v or nil
    end
    Try("GetUnitAuras(player, HELPFUL)", A.GetUnitAuras, "player", "HELPFUL")
    local ids = Try("GetUnitAuraInstanceIDs(player, HELPFUL)", A.GetUnitAuraInstanceIDs, "player", "HELPFUL")
    Try("GetAuraDataByIndex(player, 1, HELPFUL)", A.GetAuraDataByIndex, "player", 1, "HELPFUL")
    if type(ids) == "table" and not ns.IsSecret(ids) and ids[1] ~= nil then
        Try("GetAuraDataByAuraInstanceID(player, first)", A.GetAuraDataByAuraInstanceID, "player", ids[1])
    end
    Try("GetAuraSlots(player, HELPFUL)", A.GetAuraSlots, "player", "HELPFUL")
    Try("UnitBuff(player, 1)", UnitBuff, "player", 1)
    Try("UnitAura(player, 1, HELPFUL)", UnitAura, "player", 1, "HELPFUL")
    local frames = BuffFrame and BuffFrame.auraFrames
    if type(frames) == "table" then
        local shown, first = 0, nil
        for _, b in ipairs(frames) do
            if type(b) == "table" and b.IsShown and b:IsShown() then shown = shown + 1; first = first or b end
        end
        out[#out + 1] = ("the game's buff buttons: %d, %d shown"):format(#frames, shown)
        if first then
            out[#out + 1] = "a button: " .. Fields(first, 40)
            out[#out + 1] = "its buttonInfo: " .. Fields(first.buttonInfo, 40)
            local ok, tex = pcall(function() return first.Icon:GetTexture() end)
            out[#out + 1] = "its picture: " .. (ok and Kind(tex) or "refused")
        end
    else
        out[#out + 1] = "the game's buff buttons: none (BuffFrame.auraFrames is " .. Kind(frames) .. ")"
    end
    S.probe = out
end

local function OwnBuffs()
    local U = ns.Unit
    if not U then return {} end
    local list, missed
    if U.Filtered then list, missed = U.Filtered("player", "HELPFUL", "HELPFUL|PLAYER", 40) end
    if not list then
        list = {}
        for i = 1, 40 do
            local a = U.Aura and U.Aura("player", i, "HELPFUL|PLAYER")
            if not a then break end
            list[#list + 1] = a
        end
    end
    return list, missed
end

-- One listed buff that is on you: its count where we may read it, and whether it just filled
local function Take(key, top, a, id, here)
    local w = S.watch[key]
    if not w then
        w = { name = key, key = key }
        S.watch[key] = w
    end
    here[key] = true
    local count = Num(a.applications)
    w.top, w.aura, w.id = top, a, id or w.id
    w.tracked = S.Tracked(key, id)
    w.icon = Num(a.icon) or ns.Plain(a.icon) or w.icon or (id and SpellIcon(id))
    if count == nil and w.count ~= nil and not w.tracked then
        ns.Note("stacks: the game keeps %s's count to itself now (it shows it for us once full)", w.name)
    end
    w.count = count
    local full = w.tracked or (count and count >= top) or false
    if full and not w.full then
        w.fresh = true                                               -- just filled: it calls out
        ns.Note("stacks: %s is full at %d", w.name, count)
    end
    w.full = full
    w.label = w.name
    return count
end

-- Read the listed buffs that are on you (S.watch, by name): each asked for by its spell, and, for a client
-- without that call, picked out of the list of your buffs
local function Read()
    local T = S.tally
    local fighting = ns.Yes(UnitAffectingCombat and UnitAffectingCombat("player"))
    T.reads = T.reads + 1
    if fighting then T.fight = T.fight + 1 end
    if not byId then Lists() end
    local here, asked, found = {}, true, {}
    for _, k in ipairs(S.KNOWN) do
        local a, could = BySpell(k[1], (k[1] and SpellName(k[1])) or k[2])
        if not could then asked = false end
        if a then
            found[k[2]] = true
            local name = ns.Plain(a.name)
            if type(name) ~= "string" or name == "" then name = SpellName(k[1]) or k[2] end
            if not here[name] then
                local count = Take(name, k[3], a, k[1], here)
                T.found = T.found + 1
                if fighting then T.foundFight = T.foundFight + 1 end
                if count == nil and not k[5] then T.secret = T.secret + 1 end
            end
        end
    end
    -- everything on you, as the game lists it: one whose spell we may read is taken as it is; one whose spell
    -- is hidden goes to the sieve
    local cands = {}
    local function One(a)
        if type(a) ~= "table" or ns.IsSecret(a) then return end
        local sid = a.spellId
        if a.byIcon or ns.IsSecret(sid) then
            cands[#cands + 1] = a
            return
        end
        local id = Num(sid)
        local top = id and byId[id]
        if not top then return end
        local name = ns.Plain(a.name)
        if type(name) ~= "string" or name == "" then name = SpellName(id) end
        for _, k in ipairs(S.KNOWN) do
            if k[1] == id then found[k[2]] = true; name = name or k[2] end
        end
        if name and not here[name] then Take(name, top, a, id, here) end
    end
    -- the game has several lists of what is on you, and in a fight may hand over one and not another: the first
    -- that gives anything is used, and which it was is counted for the debug report
    local source
    for _, src in ipairs(S.SOURCES) do
        local ok, list = pcall(src[2])
        if ok and type(list) == "table" and #list > 0 then
            source = src[1]
            for _, a in ipairs(list) do One(a) end
            break
        end
    end
    if fighting then
        local key = source or "nothing"
        T.source[key] = (T.source[key] or 0) + 1
        if source then T.lists = T.lists + 1 else T.noLists = T.noLists + 1 end
        if #cands > T.hidden then T.hidden = #cands end
        if not S.probeAt or GetTime() - S.probeAt > 3 then
            S.probeAt = GetTime()
            pcall(S.Probe)
        end
    end
    S.cands, S.found = cands, found
    -- the list of your buffs: for a client that can't be asked by spell, and for the debug report
    local list, missed = OwnBuffs()
    local unsure, said = missed and true or false, {}
    if missed then T.short = T.short + 1 end
    if missed and fighting then T.shortFight = T.shortFight + 1 end
    for _, a in ipairs(list) do
        local name, id = ns.Plain(a.name), Num(a.spellId)
        local count = Num(a.applications)
        if type(name) == "string" and name ~= "" and id then
            local ev = S.ever[name]
            if not ev then
                ev = { id = id, most = 0 }
                S.ever[name] = ev
            end
            if count then ev.most = math.max(ev.most, count) elseif a.applications ~= nil then ev.secret = true end
            if fighting then ev.fight = true end
            if #said < 12 then said[#said + 1] = ("%s (%d) %s"):format(name, id, count and tostring(count) or "?") end
            if not byId[id] and name:find("^Echo of ") then S.Learn(id, name) end
            if not byId then Lists() end
            -- a buff kept in sight read under a number its list did not have: learned (Tracked.lua)
            if not byId[id] and S.Tracked(name) and ns.Tracked then ns.Tracked.Seen(name, id) end
            if not byId then Lists() end
            local top = S.Top(name, id)
            if top and not asked and not here[name] then Take(name, top, a, id, here) end
        else
            unsure = true                                            -- one nobody can tell apart
        end
    end
    S.said = said
    for key, w in pairs(S.watch) do
        if not here[key] and (asked or not unsure) then              -- gone (asked by its spell, that is sure;
            w.full = false                                           -- from a list, never while one in it can't
            S.watch[key] = nil                                       -- be told apart): its callout is let go
        end
    end
end

local holder = CreateFrame("Frame", nil, UIParent)
holder:SetSize(10, 10)
holder:SetFrameStrata("HIGH")
holder:Hide()
S.holder = holder

-- A full stack burns. Behind the words a glow beats, and flames rise through them, gold at the foot and red at
-- the tip for a paladin's holy fire (a shaman's is pale and blue): the way a chain's count wears its spell
-- (CastBar.lua). Full: glow and flames; Subtle: the glow only; not at Classic or None, nor with Reduce
-- animations. The pieces are each alert's own, used again and again. The flames are particles the game plays
-- for us where it can (ns.FX.Emitter): lit, a flame costs no Lua at all.
S.FLAMES = {
    PALADIN = { { 1, 0.86, 0.4 }, { 1, 0.3, 0.16 } },
    SHAMAN = { { 0.8, 0.93, 1 }, { 0.3, 0.55, 1 } },
}
S.FIRE_RATE, S.FIRE_LIFE, S.FIRE_RISE = 18, 0.7, 34
S.fires = {}

-- Whose colours a listed buff burns in
function S.Flame(id, name)
    for _, k in ipairs(S.KNOWN) do
        if (id and k[1] == id) or k[2] == name then return S.FLAMES[k[4]] or S.FLAMES.PALADIN end
    end
    return S.FLAMES.PALADIN
end

-- host: the frame the pieces belong to; at: where the words start (x0, y0 from its bottom left); text: the words
local function Fire(host, at, text, x0, y0)
    local f = { host = host, at = at, text = text, x0 = x0, y0 = y0, owe = 0, colors = S.FLAMES.PALADIN }
    f.em = ns.FX.Emitter(host, "BACKGROUND", "ADD")                  -- (behind the letters)
    f.live, f.pool = f.em.live, f.em.pool
    local s = f.em.shot                                              -- what every flame of this fire is like:
    s.tex, s.anchor, s.point, s.y = ns.media.flame, at, "BOTTOMLEFT", y0 + 3
    s.shrink, s.peak, s.swell, s.gone, s.soft = 0.55, 0.75, 0.5 / 1.15, 1 / 1.15, true
    f.glow = host:CreateTexture(nil, "BACKGROUND")
    f.glow:SetTexture(ns.media.soft)
    f.glow:SetBlendMode("ADD")
    f.glow:SetAlpha(0)
    S.fires[#S.fires + 1] = f
    return f
end

local function FireOut(f)
    f.em:Clear()
    f.owe = 0
    f.glow:SetAlpha(0)
    f.burning, f.heat = false, 0
end

-- on: the stack is full now. The glow comes up and dies down (f.heat, S.FIRE_HEAT), and a fire that is no
-- longer fed burns out: the flames that are up finish their rise, none follow. Switched off (the effects
-- level, Reduce animations), it is simply out.
--
-- In a fight every row of the sieve burns, seen or not (which of them the game shows can't be known here), so
-- a frame's work for one fire is kept small: nothing at all for a fire that is out; the words' width asked
-- again only now and then (S.FIRE_WIDE: it changes with the words, FireWords, and the text size); the glow's
-- place and colour set only when they change; and a flame is three calls when it is lit and nothing after
-- that, where the game plays it (where the HUD has to, three calls a frame, its strength in its colour).
-- A flame the game plays keeps the size, the drift, the rise and the life it was first given (t.own), so
-- lighting it again changes only where it stands.
S.FIRE_HEAT = 8
S.FIRE_WIDE = 1                    -- the words are measured again this often (seconds)
local function FireWide(f, now)
    if f.wide and now - f.wideAt < S.FIRE_WIDE and now >= f.wideAt then return f.wide end
    local wide = f.text.GetStringWidth and f.text:GetStringWidth() or 0
    if ns.IsSecret(wide) or type(wide) ~= "number" or wide < 20 then wide = 120 end
    f.wide, f.wideAt = wide, now
    return wide
end
-- Other words on a fire's text: measured again at its next frame
local function FireWords(f) f.wide = nil end

local function FireTick(f, dt, now, on, level, calm)
    if not on and not f.burning then return end                      -- (out, and to stay out)
    level = level or (ns.Effects and ns.Effects() or "full")
    if calm == nil then calm = ns.Calm() end
    if calm or not (level == "full" or level == "subtle") then
        if f.burning then FireOut(f) end
        return
    end
    dt = math.max(0, math.min(0.1, dt))
    f.heat = ns.Approach(f.heat or 0, on and 1 or 0, dt, S.FIRE_HEAT, 0.02)
    local em = f.em
    if not on and f.heat <= 0 and not em:Up(now) then
        FireOut(f)
        return
    end
    f.burning = true
    local wide = FireWide(f, now)
    local gold, red = f.colors[1], f.colors[2]
    if f.glowWide ~= wide or f.glowRed ~= red then                   -- (where and what it is: only when it changes)
        f.glowWide, f.glowRed = wide, red
        f.glow:SetVertexColor(red[1], red[2], red[3], 1)
        f.glow:SetSize(wide + 64, 50)
        f.glow:ClearAllPoints()
        f.glow:SetPoint("CENTER", f.at, "BOTTOMLEFT", f.x0 + wide / 2, f.y0 + 10)
    end
    f.glow:SetAlpha(0.3 * f.heat * (0.75 + 0.25 * math.sin(now * 7)))
    if level == "full" and on then
        f.owe = f.owe + dt * S.FIRE_RATE
        local s = em.shot
        s.c1, s.c2 = gold, red
        while f.owe >= 1 do
            f.owe = f.owe - 1
            local t = em:Piece(now)
            local o = t.own
            if not o or not em.native then                           -- (the HUD's own are thrown anew each time)
                o = o or {}
                t.own = o
                o.size = 14 + 10 * math.random()
                o.drift = (math.random() - 0.5) * 10
                o.rise = S.FIRE_RISE * (0.6 + 0.4 * math.random())
                o.life = S.FIRE_LIFE * (0.7 + 0.6 * math.random())
            end
            s.w, s.h, s.dx, s.dy, s.life = o.size, o.size * 1.3, o.drift, o.rise, o.life
            s.x = f.x0 - 6 + math.random() * (wide + 12)
            em:Emit(t, now)
        end
    end
    em:Tick(dt, now)
end

S.Fire, S.FireTick, S.FireWords = Fire, FireTick, FireWords     -- (for the tests)

-- One buff the game shows for us: a bar the game fills from the count (never seen itself), and a window as wide
-- as what is filled, with the icon and the words in it
local function Row(i)
    local r = S.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, holder)
    r:SetSize(S.WIDE, S.TALL)
    r:SetPoint("BOTTOMLEFT", holder, "CENTER", 0, (i - 1) * S.ROW - S.ICON / 2)
    r.gate = CreateFrame("StatusBar", nil, r)
    r.gate:SetAllPoints(r)
    r.gate:SetStatusBarTexture(ns.media.bar)
    r.gate:SetStatusBarColor(0, 0, 0, 0)
    r.window = CreateFrame("Frame", nil, r)
    r.window:SetAllPoints(r.gate:GetStatusBarTexture())
    if r.window.SetClipsChildren then r.window:SetClipsChildren(true) end
    r.glow = r.window:CreateTexture(nil, "BACKGROUND")
    r.glow:SetTexture(ns.media.soft)
    r.glow:SetBlendMode("ADD")
    r.glow:SetVertexColor(S.GOLD[1], S.GOLD[2], S.GOLD[3], 0.5)
    r.glow:SetSize(S.ICON * 2.6, S.ICON * 2.6)
    r.glow:SetPoint("CENTER", r, "BOTTOMLEFT", S.ICON / 2, S.ICON / 2)
    r.icon = r.window:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(S.ICON, S.ICON)
    r.icon:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.text = ns.FontString(r.window, S.SIZE, "LEFT")
    r.text:SetPoint("LEFT", r, "BOTTOMLEFT", S.ICON + 5, S.ICON / 2)
    r.text:SetTextColor(S.GOLD[1], S.GOLD[2], S.GOLD[3], 1)
    r.fire = Fire(r.window, r, r.text, S.ICON + 5, 2)
    r.fire.row = r
    r:Hide()
    S.rows[i] = r
    return r
end

-- The count, handed to the bar as the game gave it (one we can't look at)
local function Fill(bar, from, to, aura)
    bar:SetMinMaxValues(from, to)
    local v = aura and aura.applications
    if v == nil then v = 0 end
    if not pcall(bar.SetValue, bar, v) then
        S.tally.refused = S.tally.refused + 1                        -- (the game would not take the count)
        pcall(bar.SetValue, bar, 0)
    end
end

local function Sorted()
    local order = {}
    for _, w in pairs(S.watch) do order[#order + 1] = w end
    table.sort(order, function(a, b) return a.name < b.name end)
    return order
end

-- A buff just full calls out with the cooldowns, and one still full as a fight starts comes back; while you
-- fight it is held there (Numbers.lua lets it go once it isn't full, or the fight is over)
local function CallOut(now)
    local RC = N and N.Soon
    if not (RC and RC.Start and RC.active) then return end
    local fighting = ns.Yes(UnitAffectingCombat and UnitAffectingCombat("player"))
    local dead = ns.Yes(UnitIsDeadOrGhost and UnitIsDeadOrGhost("player"))
    for _, w in pairs(S.watch) do
        w.pin = fighting and not dead
        local live = false
        for _, c in ipairs(RC.live) do
            if c.t == w then
                live = true
                if w.full and c.label ~= w.label then c.label = w.label; c.w.text:SetText(w.label) end   -- (it grew on)
            end
        end
        if w.full and not dead and (w.fresh or fighting) then
            if not live then
                w.kind, w.gen, w.readyAt = "full", (w.gen or 0) + 1, now
                RC.Start(w)
                S.shown = (S.shown or 0) + 1
            end
        end
        w.fresh = nil
    end
end

-- The buffs whose count we can't look at: the game shows each one's icon and words, once it is full
local function Draw()
    local hidden = {}
    for _, w in ipairs(Sorted()) do
        if w.count == nil and not w.tracked and #hidden < S.ROWS then hidden[#hidden + 1] = w end
    end
    for i = 1, math.max(#S.rows, #hidden) do
        local w = hidden[i]
        local r = (w or S.rows[i]) and Row(i)
        if r and not w then
            r:Hide()
            r.w = nil
        elseif r then
            r.w = w
            r.icon:SetTexture(w.icon or 134400)
            if r.said ~= w.name then                                 -- (other words: its fire measures them again)
                r.said = w.name
                r.text:SetText(w.name)
                FireWords(r.fire)
            end
            r.fire.colors = S.Flame(w.id, w.name)
            Fill(r.gate, w.top - 1, w.top, w.aura)
            r:Show()
        end
    end
end

-- The sieve: one row for one hidden buff and one listed spell. Three bars the game fills (never seen), and three
-- windows one inside the other, each as wide as what its bar says:
--   lo: filled once the buff's spell number is at least the listed one   (window: the filled part)
--   hi: filled once it is more than the listed one                       (window: the part not filled)
--   count: filled once the count is full                                 (window: the filled part)
-- The icon and words sit in the innermost, so they show only for that spell at full.
local function Bar(parent, on)
    local b = CreateFrame("StatusBar", nil, parent)
    b:SetAllPoints(on)
    b:SetStatusBarTexture(ns.media.bar)
    b:SetStatusBarColor(0, 0, 0, 0)
    return b
end

local function Window(parent)
    local w = CreateFrame("Frame", nil, parent)
    if w.SetClipsChildren then w:SetClipsChildren(true) end
    return w
end

local function SieveRow(i)
    local r = S.sieve[i]
    if r then return r end
    r = CreateFrame("Frame", nil, holder)
    r:SetSize(S.WIDE, S.TALL)
    r:SetPoint("BOTTOMLEFT", holder, "CENTER", 0, -S.ICON / 2)
    r.lo, r.hi, r.count = Bar(r, r), Bar(r, r), Bar(r, r)
    r.w1 = Window(r)
    r.w1:SetAllPoints(r.lo:GetStatusBarTexture())
    r.w2 = Window(r.w1)
    r.w2:SetPoint("TOPLEFT", r.hi:GetStatusBarTexture(), "TOPRIGHT", 0, 0)
    r.w2:SetPoint("BOTTOMRIGHT", r.hi, "BOTTOMRIGHT", 0, 0)
    r.w3 = Window(r.w2)
    r.w3:SetAllPoints(r.count:GetStatusBarTexture())
    r.glow = r.w3:CreateTexture(nil, "BACKGROUND")
    r.glow:SetTexture(ns.media.soft)
    r.glow:SetBlendMode("ADD")
    r.glow:SetVertexColor(S.GOLD[1], S.GOLD[2], S.GOLD[3], 0.5)
    r.glow:SetSize(S.ICON * 2.6, S.ICON * 2.6)
    r.glow:SetPoint("CENTER", r, "BOTTOMLEFT", S.ICON / 2, S.ICON / 2)
    r.icon = r.w3:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(S.ICON, S.ICON)
    r.icon:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.text = ns.FontString(r.w3, S.SIZE, "LEFT")
    r.text:SetPoint("LEFT", r, "BOTTOMLEFT", S.ICON + 5, S.ICON / 2)
    r.text:SetTextColor(S.GOLD[1], S.GOLD[2], S.GOLD[3], 1)
    r.fire = Fire(r.w3, r, r.text, S.ICON + 5, 2)
    r.fire.row = r
    r:Hide()
    S.sieve[i] = r
    return r
end

local function Hand(bar, from, to, v)
    bar:SetMinMaxValues(from, to)
    if v == nil then v = 0 end
    return pcall(bar.SetValue, bar, v)
end

local function Sieve()
    local n, class = 0, Class()
    local T = S.tally
    -- each buff its own height, so two that show at once stand one over the other (which of the rows shows
    -- can't be known here: that is the point of them)
    local slots, slotOf = 0, {}
    for _, k in ipairs(S.KNOWN) do
        if k[1] and not S.found[k[2]] and (not class or not k[4] or k[4] == class) then
            if not slotOf[k[2]] then slotOf[k[2]] = slots; slots = slots + 1 end
            local slot = math.min(slotOf[k[2]], 3)
            local icon, name, asked                                  -- (the spell's own, asked once a read)
            for _, a in ipairs(S.cands) do
                if n < S.SIEVE then
                    if not asked then asked, icon, name = true, SpellIcon(k[1]), SpellName(k[1]) end
                    local r = SieveRow(n + 1)
                    -- (one of the game's buttons has no spell: it is told by its picture)
                    local is, v = k[1], a.spellId
                    if a.byIcon then is, v = Num(icon), a.iconId end
                    local count = a.applications
                    if k[5] then count = 1 end                       -- (kept in sight: full while it is on you)
                    local ok = is and Hand(r.lo, is - 1, is, v) and Hand(r.hi, is, is + 1, v)
                        and Hand(r.count, k[3] - 1, k[3], count)
                    if ok then
                        n = n + 1
                        -- what the row says and where it stands: set when it becomes another spell's row, not
                        -- ten times a second (the hidden numbers above are handed over every time)
                        if r.k ~= k or r.slot ~= slot or r.icon_ ~= icon or r.name_ ~= name then
                            r.k, r.slot, r.icon_, r.name_ = k, slot, icon, name
                            r:ClearAllPoints()
                            r:SetPoint("BOTTOMLEFT", holder, "CENTER", 0, slot * S.ROW - S.ICON / 2)
                            r.icon:SetTexture(icon or 134400)
                            r.text:SetText(name or k[2])
                            FireWords(r.fire)
                            r.fire.colors = S.FLAMES[k[4]] or S.FLAMES.PALADIN
                        end
                        r:Show()
                        T.sieved = T.sieved + 1
                    else
                        T.unsieved = T.unsieved + 1                  -- (the game would not take the numbers)
                    end
                end
            end
        end
    end
    for i = n + 1, #S.sieve do S.sieve[i]:Hide() end
    S.sieving = n
end

-- Where those stand: over the start of the cooldown callouts, wherever those are (and were dragged to)
function S.Place()
    local x, y = 150, -40
    if N and N.Soon and N.Soon.Spot then x, y = N.Soon.Spot() end
    holder:ClearAllPoints()
    holder:SetPoint("CENTER", UIParent, "CENTER", x, y + S.UP)
    S.x, S.y = x, y + S.UP
end

local readIn = 0
holder:SetScript("OnUpdate", ns.Protect(function(_, dt)
    if not S.active then return end
    local now = GetTime()
    readIn = readIn - dt
    if readIn <= 0 then
        readIn = READ
        Read()
        CallOut(now)
        S.Place()
        Draw()
        Sieve()
    end
    -- what burns: a callout of a full stack (its own fire, lit while it is one), and each row that is shown
    local RC = N and N.Soon
    for _, c in ipairs(RC and RC.live or {}) do
        if c.kind == "full" and c.w and c.w.text then
            local f = c.w.stackFire
            if not f then
                f = Fire(c.w, c.w.text, c.w.text, 0, 0)
                c.w.stackFire = f
            end
            if f.of ~= c or f.said ~= c.label then                   -- (another's row now, or its words changed)
                f.of, f.said = c, c.label
                FireWords(f)
            end
            f.colors = S.Flame(c.t and c.t.id, c.t and c.t.name)
            f.lit = now
        end
    end
    local level, calm = ns.Effects and ns.Effects() or "full", ns.Calm()
    for _, f in ipairs(S.fires) do
        local on
        if f.row then on = f.row:IsShown() and true or false else on = f.lit == now end
        if on or f.burning then FireTick(f, dt, now, on, level, calm) end
    end
end))

-- For the debug report: what else the game tells in a fight that might give a full stack away (a spell the
-- game casts for you at that moment, a line of its own combat text). Each kind once, with how often
S.heard, S.heardN = {}, 0
local ears = CreateFrame("Frame")
ears:SetScript("OnEvent", ns.Protect(function(_, event, ...)
    if not (S.active and ns.Yes(UnitAffectingCombat and UnitAffectingCombat("player"))) then return end
    local key
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unit, _, id = ...
        if unit ~= "player" then return end
        id = ns.Plain(id)
        key = ("cast %s %s"):format(tostring(id or "hidden"), id and SpellName(id) or "?")
    elseif event == "COMBAT_TEXT_UPDATE" then
        local kind = ns.Plain((...))
        local a, b
        if C_CombatText and C_CombatText.GetCurrentEventInfo then
            local ok, x, y = pcall(C_CombatText.GetCurrentEventInfo)
            if ok then a, b = ns.Plain(x), ns.Plain(y) end
        end
        key = ("combat text %s: %s, %s"):format(tostring(kind), tostring(a), tostring(b))
    else
        local parts = { event }
        for i = 1, math.min(select("#", ...), 4) do parts[#parts + 1] = tostring(ns.Plain((select(i, ...)))) end
        key = table.concat(parts, " ")
    end
    if not S.heard[key] then
        if S.heardN >= 60 then return end
        S.heardN = S.heardN + 1
        S.heard[key] = 0
    end
    S.heard[key] = S.heard[key] + 1
end))
for _, event in ipairs({ "UNIT_SPELLCAST_SUCCEEDED", "COMBAT_TEXT_UPDATE", "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW",
                         "SPELL_ACTIVATION_OVERLAY_SHOW" }) do
    pcall(ears.RegisterEvent, ears, event)
end

function S:Apply(run)
    local want = run and (ns.db.stackFull or ns.db.trackBuffs) and true or false
    if want and self.active then
        -- one of the two switched: what it lists goes at once (its callout is let go), the rest stays
        byId = nil
        for key, w in pairs(S.watch) do
            if (w.tracked and not ns.db.trackBuffs) or (not w.tracked and not ns.db.stackFull) then
                w.full = false
                S.watch[key] = nil
            end
        end
    end
    if want and not self.active then
        self.active = true
        byId = nil
        S.watch = {}
        S.Place()
        holder:Show()
    elseif not want and self.active then
        self.active = false
        for _, w in pairs(S.watch) do w.full = false end              -- (its callout is let go)
        S.watch = {}
        for _, r in ipairs(S.rows) do r:Hide(); r.w = nil end
        for _, r in ipairs(S.sieve) do r:Hide() end
        for _, f in ipairs(S.fires) do FireOut(f) end
        S.cands, S.found = {}, {}
        holder:Hide()
    end
end

-- For the debug report
function S.Describe()
    local out = { ("on: %s, called out: %d"):format(tostring(S.active), S.shown or 0) }
    local lit, kept = 0, 0
    for _, f in ipairs(S.fires) do
        if f.burning then lit = lit + 1 end
        kept = kept + f.em:Count()
    end
    out[#out + 1] = ("%s; fires burning now: %d of %d, flames kept: %d"):format(ns.FX.Says(), lit, #S.fires, kept)
    for _, w in ipairs(Sorted()) do
        out[#out + 1] = ("%s: %s of %d%s"):format(w.name, w.count and tostring(w.count) or "count kept secret",
            w.top, w.full and ", full" or "")
    end
    if #out == 1 then out[#out + 1] = "none of the listed buffs is on you" end
    local T = S.tally
    out[#out + 1] = ("reads: %d (%d in a fight); a listed buff found by its spell %d times (%d in a fight), its count "
        .. "kept secret %d times; the game refused %d times; the list of your buffs came short %d times (%d in a fight)")
        :format(T.reads, T.fight, T.found, T.foundFight, T.secret, T.refused, T.short, T.shortFight)
    local ways = {}
    for _, way in ipairs(S.WAYS) do
        ways[#ways + 1] = ("%s %s, answered %d times, %d in a fight"):format(way[1],
            C_UnitAuras and C_UnitAuras[way[1]] and "there" or "missing", T.by[way[1]] or 0, T.by[way[1] .. " in a fight"] or 0)
    end
    out[#out + 1] = "can ask by spell: " .. table.concat(ways, "; ")
    out[#out + 1] = ("in a fight: everything on you listed %d times, not listed %d times; most buffs with a hidden spell: "
        .. "%d; rows the game sorts out for us now: %d (handed over %d times, refused %d times)"):format(
        T.lists, T.noLists, T.hidden, S.sieving or 0, T.sieved, T.unsieved)
    local from = {}
    for key, n in pairs(T.source) do from[#from + 1] = ("%s %d times"):format(key, n) end
    table.sort(from)
    out[#out + 1] = "in a fight, what is on you came from: " .. (#from > 0 and table.concat(from, "; ") or "no fight yet")
    for _, line in ipairs(S.probe or {}) do out[#out + 1] = "in a fight: " .. line end
    local heard = {}
    for key, n in pairs(S.heard) do heard[#heard + 1] = ("%s (%d)"):format(key, n) end
    table.sort(heard)
    for _, line in ipairs(heard) do out[#out + 1] = "heard in a fight: " .. line end
    out[#out + 1] = "your buffs now: " .. (S.said and #S.said > 0 and table.concat(S.said, "; ") or "none told")
    -- every buff of yours told this session: its spell, the most it was read at
    local names = {}
    for name in pairs(S.ever) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local ev = S.ever[name]
        out[#out + 1] = ("seen: %s (%d): most %d%s%s"):format(name, ev.id, ev.most,
            ev.secret and ", count kept secret at times" or "", ev.fight and ", told in a fight" or "")
    end
    return out
end
ns.RegisterModule("stacks at full", S)

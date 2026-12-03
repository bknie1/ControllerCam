-- ControllerCam HUD: your character's class in their voice. Now and then, at a moment that matters, your
-- character has a word or a thought because of their class (Class_*.lua), and their people's way of being it: a
-- Forsaken mage and a tauren druid do not sound alike. On the commentary's card.
-- Rare and earned, never routine, so that it is noticed every time: nothing is said in a fight; each kind of
-- moment at most every K.EVERY, any two at least K.APART apart.
--   trainer   at your class's trainer, on a visit where you learn something new there
--   learned   a new spell or rank learned anywhere else
--   hard      after a special fight (never during one): a long one (K.LONG), or a close call (K.CLOSE)
--   pet       your pet called    \
--   form      a form, a stance or stealth taken out of a fight   > the first time for this character above all
--   totem     a totem set down   |  (K.FIRST), then only now and then (K.AGAIN)
--   seal      a Seal taken       /  (this game's rules: a Judgement does not use up a Seal)
-- The class's lines for the occasions every voice has (a level gained, a boss, a ride) join your people's there
-- (Stories.lua: S.Pool).

local ns = ControllerCamHUD.ns
local S = ns.Stories
local N = ns.Narrative
local K = { last = {}, counted = {} }
S.ClassMoments, ns.ClassMoments = K, K

K.EVERY = 2 * 3600               -- a kind of moment at most this often (real play time)
K.APART = 30 * 60                -- and any two at least this far apart
K.CHANCE = { trainer = 0.6, learned = 0.4, hard = 0.6 }   -- how often a moment that comes is spoken of
K.FIRST = { pet = true, form = true, totem = true, seal = true }   -- these above all the first time
K.AGAIN = 0.15                   -- after the first time: this often
K.ALOUD = 0.4                    -- how often a word out loud comes with the thought
K.LONG = 60                      -- a fight this long is worth a word after
K.CLOSE = 0.2                    -- and so is one that left you under this share of your health
K.AFTER = 2                      -- that word this long after the fight
K.SETTLE = 2                     -- after learning, this long for the rest of a visit's spells
K.QUIET = 10                     -- after logging in, this long before a pet or a form is news

local Num, Try = N.Num, N.Try
local function Str(v) v = ns.Plain(v); return (type(v) == "string" and v ~= "") and v or nil end
local function Roll() return (K.random or S.random or math.random)() end
local function Fighting()
    return ns.Yes(Try(InCombatLockdown)) or ns.Yes(Try(UnitAffectingCombat, "player"))
end

function K.On()
    local C = ns.Commentary
    return S.On() and C and C.On() and S.classes[S.Class() or ""] ~= nil
end

-- A moment of your class's: a thought (and now and then a word out loud), when it has earned one
function K.Moment(occasion, why)
    K.counted[occasion] = (K.counted[occasion] or 0) + 1
    if not K.On() or Fighting() then return false end
    local now = GetTime()
    if K.lastAny and now - K.lastAny < K.APART then return false end
    local firstKey = "class:first:" .. occasion
    local told = S.Mine().told
    local first = K.FIRST[occasion] and not told[firstKey]
    if not first then
        if K.last[occasion] and now - K.last[occasion] < K.EVERY then return false end
        if Roll() >= (K.FIRST[occasion] and K.AGAIN or K.CHANCE[occasion] or K.AGAIN) then return false end
    end
    local thought = S.Line("thought", occasion)
    local said = (not thought or Roll() < K.ALOUD) and S.Line("said", occasion) or nil
    if not (thought or said) then return false end
    local C = ns.Commentary
    if not C.Say({ said = said, thought = thought, rank = C.RANK.LESSER }) then return false end
    K.last[occasion], K.lastAny = now, now
    if K.FIRST[occasion] then told[firstKey] = true end
    ns.Note("stories: %s, a class moment (%s%s)", occasion, tostring(why), first and ", the first" or "")
    return true
end

---------------------------------------------------------------------------
-- What the game says
---------------------------------------------------------------------------
local function ClassTrainer()
    return not (IsTradeskillTrainer and ns.Yes(Try(IsTradeskillTrainer)))
end

local function SealName(spell)
    local name
    if C_Spell and C_Spell.GetSpellName then name = Str(Try(C_Spell.GetSpellName, spell)) end
    if not name and GetSpellInfo then name = Str(Try(GetSpellInfo, spell)) end
    return name and name:lower():find("^seal of") ~= nil
end

-- Your health as a share, or nil where the game keeps it from add-ons
local function Health()
    local now, most = Num(Try(UnitHealth, "player")), Num(Try(UnitHealthMax, "player"))
    return now and most and most > 0 and now / most or nil
end

local function HasPet() return ns.Yes(Try(UnitExists, "pet")) end
local function Form() return Num(Try(GetShapeshiftForm)) or 0 end
local function Totems()
    local n = 0
    for slot = 1, 4 do
        if ns.Yes(Try(GetTotemInfo, slot)) then n = n + 1 end
    end
    return n
end

-- A fight over: worth a word only if it was a long one or a close call, and you are standing at the end of it
function K.FightOver()
    local fight = K.fight
    K.fight = nil
    if not fight then return end
    local long = GetTime() - fight.at >= K.LONG
    local close = fight.lowest and fight.lowest <= K.CLOSE
    if not (long or close) then return end
    if ns.Yes(Try(UnitIsDeadOrGhost, "player")) then return end
    C_Timer.After(K.AFTER, ns.Protect(function()
        K.Moment("hard", long and close and "long and close" or long and "a long fight" or "a close call")
    end))
end

local watch = CreateFrame("Frame")
K.watch = watch
watch:SetScript("OnEvent", ns.Protect(function(_, event, a, _, c)
    local now = GetTime()
    if event == "TRAINER_SHOW" then
        K.atTrainer = ClassTrainer()
    elseif event == "TRAINER_CLOSED" then
        K.atTrainer = nil
    elseif event == "LEARNED_SPELL_IN_TAB" or event == "LEARNED_SPELL_IN_SKILL_LINE" then
        K.learnedAt = now                                              -- (the rest of a visit's spells come too)
        local there = K.atTrainer
        C_Timer.After(K.SETTLE, ns.Protect(function()
            if K.learnedAt and GetTime() - K.learnedAt >= K.SETTLE - 0.05 then
                K.learnedAt = nil
                K.Moment(there and "trainer" or "learned", there and "learned at the trainer" or "a new spell")
            end
        end))
    elseif event == "PLAYER_REGEN_DISABLED" then
        K.fight = { at = now, lowest = Health() }
    elseif event == "UNIT_HEALTH" then
        local fight, h = K.fight, a == "player" and Health() or nil
        if fight and h and (not fight.lowest or h < fight.lowest) then fight.lowest = h end
    elseif event == "PLAYER_REGEN_ENABLED" then
        K.FightOver()
    elseif event == "UNIT_PET" then
        if a == "player" then
            local has = HasPet()
            if has and not K.pet and now - (K.since or now) >= K.QUIET then K.Moment("pet", "your pet") end
            K.pet = has
        end
    elseif event == "UPDATE_SHAPESHIFT_FORM" or event == "UPDATE_SHAPESHIFT_FORMS" then
        local form = Form()
        if form ~= 0 and form ~= K.form and now - (K.since or now) >= K.QUIET then K.Moment("form", "form " .. form) end
        K.form = form
    elseif event == "PLAYER_TOTEM_UPDATE" then
        local n = Totems()
        if n > (K.totems or 0) then K.Moment("totem", "a totem") end
        K.totems = n
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if a == "player" and SealName(c) then K.Moment("seal", "a Seal") end
    end
end))

K.EVENTS = { "TRAINER_SHOW", "TRAINER_CLOSED", "LEARNED_SPELL_IN_TAB", "LEARNED_SPELL_IN_SKILL_LINE",
             "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_HEALTH", "UNIT_PET", "UPDATE_SHAPESHIFT_FORM",
             "PLAYER_TOTEM_UPDATE", "UNIT_SPELLCAST_SUCCEEDED" }

function K:Apply(run)
    local want = run and true or false
    if want == (self.running == true) then return end
    self.running = want
    if want then
        for _, e in ipairs(K.EVENTS) do pcall(watch.RegisterEvent, watch, e) end
        K.since, K.pet, K.form = GetTime(), HasPet(), Form()
    else
        watch:UnregisterAllEvents()
    end
end

function K.Describe()
    local class = S.Class()
    local voice = S.classes[class or ""]
    local seen = {}
    for k, v in pairs(K.counted) do seen[#seen + 1] = ("%s %d"):format(k, v) end
    table.sort(seen)
    return ("class voice: %s%s; class moments the game showed: %s"):format(tostring(class),
        voice and "" or " (none written)", #seen > 0 and table.concat(seen, ", ") or "none yet")
end

ns.RegisterModule("classmoments", K)

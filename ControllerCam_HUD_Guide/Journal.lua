-- ControllerCam HUD: the field guide's journal (what you learned by playing, kept).
-- One record for the creatures you fought (Bestiary.lua) and the places you walked (Places.lua):
--   * what the world is, shared by all your characters: a creature's kind, where it lives, what it carries; a
--     place's name and the places within it. What one character learned, the others can read.
--   * what each character did: its own kills, the places it walked and the level it was then.
--   * the news: the last things the journal learned, for the Field Guide's first page (Recent), and a line in chat
--     as it learns them (the option "Field guide news"; held until a fight is over). A creature or a place, an item
--     found for the first time, and each milestone after: never each kill, only the counts the bestiary and the
--     gathering marks (Guide.lua) say are worth telling.
-- Everything here comes from what you saw and did: nothing is looked up.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local J = { pending = {} }
ns.GuideJournal = J

J.NEWS_MOST = 60             -- things learned, kept for the Field Guide's first page (the oldest go first)
J.HOLD = 3                   -- seconds the chat line waits for more news to tell with it

ns.RegisterSetting({
    key = "guideNews", kind = "boolean", default = true, command = "guidenews", section = "Fishing",
    label = "Field Guide news",
    tip = "a line in chat when you learn something new for your Field Guide: a creature's kind and home, its habits, what it carries, a new place. Held until a fight is over",
})

---------------------------------------------------------------------------
-- Reading what was saved, carefully
---------------------------------------------------------------------------
local function Num(v) return tonumber(v) end
local function Str(v) return (type(v) == "string" and v ~= "") and v or nil end
local function Key(k) return (type(k) == "number" or (type(k) == "string" and k ~= "")) and k or nil end

J.MILES = 6                      -- the bestiary's milestones (Bestiary.lua's B.MILESTONES), as the record keeps them
J.OLD_KIN_STEPS = { 1, 2, 4, 5 } -- a kin's step told before: the milestone its defeats reach now (1, 8, 25, 60)

-- { [key] = n } with numbers only
J.LOOT_KEPT = 40                 -- kinds of loot kept for a creature when the record is read (a boss's: the Bestiary's
                                 -- LOOT_RANKED; an ordinary creature's are fewer, LOOT_MOST)
function J.Counts(old, most)
    local out, n = {}, 0
    for k, v in pairs(type(old) == "table" and old or {}) do
        if Key(k) and tonumber(v) and (not most or n < most) then
            out[k] = math.max(0, tonumber(v))
            n = n + 1
        end
    end
    return out
end

-- A list of a few distinct words
function J.Words(old, most)
    local out = {}
    for _, v in ipairs(type(old) == "table" and old or {}) do
        if Str(v) and #out < most then out[#out + 1] = v end
    end
    return out
end

local function Beast(e)
    if type(e) ~= "table" or not Str(e.name) then return nil end
    return { name = e.name, npc = Num(e.npc), type = Str(e.type), tid = Num(e.tid), family = Str(e.family),
             class = Str(e.class), lo = Num(e.lo), hi = Num(e.hi), boss = e.boss == true or nil,
             seen = math.max(0, Num(e.seen) or 0), kills = math.max(0, Num(e.kills) or 0),
             looted = math.max(0, Num(e.looted) or 0), deaths = math.max(0, Num(e.deaths) or 0),
             first = Num(e.first), last = Num(e.last), lastKill = Num(e.lastKill),
             maps = J.Counts(e.maps, 12), loot = J.Counts(e.loot, J.LOOT_KEPT), body = J.Counts(e.body, 8),
             casts = J.Counts(e.casts, 8), rep = J.Counts(e.rep, 4),
             said = J.Words(e.said, 3), acts = J.Words(e.acts, 3) }
end

local function Place(p)
    if type(p) ~= "table" or not Str(p.name) then return nil end
    local subs = {}
    for name, yes in pairs(type(p.subs) == "table" and p.subs or {}) do
        if Str(name) and yes then subs[name] = true end
    end
    return { name = p.name, parent = Num(p.parent), continent = Str(p.continent), kind = Str(p.kind),
             first = Num(p.first), subs = subs }
end

local function Char(c)
    c = type(c) == "table" and c or {}
    local out = { kills = J.Counts(c.kills), died = J.Counts(c.died), places = {} }
    for key, p in pairs(type(c.places) == "table" and c.places or {}) do
        if Key(key) and type(p) == "table" then
            local subs = {}
            for name, at in pairs(type(p.subs) == "table" and p.subs or {}) do
                if Str(name) and tonumber(at) then subs[name] = tonumber(at) end
            end
            out.places[key] = { first = Num(p.first), level = Num(p.level), visits = math.max(0, Num(p.visits) or 0),
                                last = Num(p.last), subs = subs }
        end
    end
    return out
end

function J.Clean(old)
    old = type(old) == "table" and old or {}
    local out = { beasts = {}, places = {}, chars = {}, news = {}, kin = {} }
    for key, e in pairs(type(old.beasts) == "table" and old.beasts or {}) do
        if Key(key) then out.beasts[key] = Beast(e) end
    end
    for key, p in pairs(type(old.places) == "table" and old.places or {}) do
        if Key(key) then out.places[key] = Place(p) end
    end
    for who, c in pairs(type(old.chars) == "table" and old.chars or {}) do
        if Str(who) then out.chars[who] = Char(c) end
    end
    for _, n in ipairs(type(old.news) == "table" and old.news or {}) do
        if type(n) == "table" and Str(n.page) and Key(n.key) and tonumber(n.at) and #out.news < J.NEWS_MOST then
            out.news[#out.news + 1] = { at = tonumber(n.at), page = n.page, key = n.key, step = Num(n.step) or 1,
                                        who = Str(n.who), note = Str(n.note), count = Num(n.count),
                                        more = Num(n.more) }
        end
    end
    -- how far each kin has been told: the milestone reached (a record from before the six milestones told four
    -- steps, at 1, 8, 25 and 60 defeats: each is read as the milestone those defeats reach, so none is told twice)
    local before = old.miles ~= J.MILES
    for word, step in pairs(type(old.kin) == "table" and old.kin or {}) do
        if Str(word) and Num(step) then out.kin[word] = before and (J.OLD_KIN_STEPS[Num(step)] or Num(step)) or Num(step) end
    end
    out.miles = J.MILES
    return out
end
ns.RegisterSaved("journal", J.Clean)

function J.Data()
    local db = ns.db
    if type(db.journal) ~= "table" then db.journal = J.Clean(nil) end
    return db.journal
end

---------------------------------------------------------------------------
-- Who you are, and what you did
---------------------------------------------------------------------------
function J.Me()
    return (ns.Inventory and ns.Inventory.Me and ns.Inventory.Me()) or "?"
end

function J.Mine()
    local chars = J.Data().chars
    local me = J.Me()
    chars[me] = chars[me] or Char(nil)
    return chars[me]
end

-- Your name, short: the part before the realm
function J.Short(who)
    return type(who) == "string" and (who:match("^([^%-]+)") or who) or "?"
end

function J.Now() return time and time() or 0 end

-- A day, in the game's own words where it has them
function J.Day(at)
    if not (at and date) then return "?" end
    local ok, text = pcall(date, "%d %b %Y", at)
    return ok and type(text) == "string" and text:gsub("^0", "") or "?"
end

-- How long ago, in a few words: "just now", "12 min ago", "3 h ago", "yesterday", "4 days ago", then the day
function J.Ago(at)
    at = tonumber(at)
    if not at then return "?" end
    local s = math.max(0, J.Now() - at)
    if s < 60 then return L["just now"] end
    if s < 3600 then return L["%d min ago"]:format(math.floor(s / 60)) end
    if s < 86400 then return L["%d h ago"]:format(math.floor(s / 3600)) end
    if s < 2 * 86400 then return L["yesterday"] end
    if s < 7 * 86400 then return L["%d days ago"]:format(math.floor(s / 86400)) end
    return J.Day(at)
end

---------------------------------------------------------------------------
-- The news: what was learned, newest first
---------------------------------------------------------------------------
-- page: "bestiary", "fauna", "places" or "item"; key: the creature's or place's, or the item's number; step: what
-- was learned (the page says in words: 1 is a new entry); quiet: on the Recent page only, not in chat; note: a name
-- to go with it (a place found within a zone, or "kin:Defias" for a creature's kin as a whole); count: the defeats
-- that taught it, or the mark an item's count passed
function J.News(page, key, step, quiet, note, count)
    local news = J.Data().news
    for _, n in ipairs(news) do
        if n.page == page and n.key == key and n.step == step and n.note == note then return false end
    end
    -- the places found within one zone are one piece of news, the latest named and the rest counted (walking through
    -- a zone finds a dozen, and they would push everything else off the page)
    local more
    if page == "places" and step == 2 then
        for i = #news, 1, -1 do
            local n = news[i]
            if n.page == page and n.key == key and n.step == step then
                more = (more or 0) + (n.more or 0) + 1
                table.remove(news, i)
            end
        end
    end
    table.insert(news, 1, { at = J.Now(), page = page, key = key, step = step, who = J.Me(), note = note,
                            count = count, more = more })
    while #news > J.NEWS_MOST do table.remove(news) end
    if not quiet and ns.db.guideNews ~= false then
        J.pending[#J.pending + 1] = { page = page, key = key, step = step, note = note, count = count }
        J.Later()
    end
    if ns.GuideWindow then ns.GuideWindow:Refresh() end
    return true
end

-- The chat line waits a moment for more news to tell with it, and for a fight to end
function J.Later()
    if J.waiting then return end
    J.waiting = true
    local function Tell()
        J.waiting = false
        J.Tell()
    end
    if C_Timer and C_Timer.After then C_Timer.After(J.HOLD, ns.Protect(Tell)) else Tell() end
end

-- In chat, short: what is new on one line ("[Field Guide] New entry for Defias!"), and each that is known better
-- on its own, with how many have been defeated ("[Field Guide] Defias: more learned (25 kills)"). Several steps
-- of one at once: new (if it is) and the furthest.
function J.Tell()
    if #J.pending == 0 then return end
    if InCombatLockdown and InCombatLockdown() then return end       -- (told when the fight is over)
    local P = ns.GuidePages
    local order, best, isNew = {}, {}, {}
    for _, n in ipairs(J.pending) do
        local name
        if P and P.NewsWords then name = P.NewsWords(n) end
        if name then
            local was = best[name]
            if not was then order[#order + 1] = name end
            if not was or (n.step or 1) > (was.step or 1) then best[name] = n end
            if (n.step or 1) <= 1 then isNew[name] = true end
        end
    end
    J.pending = {}
    local new = {}
    for _, name in ipairs(order) do
        if isNew[name] then new[#new + 1] = name end
    end
    if #new > 0 then
        local shown = {}
        for i = 1, math.min(#new, J.NAMES) do shown[i] = new[i] end
        local words = table.concat(shown, ", ")
        if #new > J.NAMES then words = words .. (" +%d"):format(#new - J.NAMES) end
        print((#new > 1 and L["[Field Guide] New entries for %s!"] or L["[Field Guide] New entry for %s!"]):format(words))
    end
    for _, name in ipairs(order) do
        local n = best[name]
        if (n.step or 1) > 1 then
            local full = n.step >= ((ns.Bestiary and ns.Bestiary.FULL) or J.MILES)
            if n.count then
                print((full and L["[Field Guide] %s: entry complete (%d kills)"] or L["[Field Guide] %s: more learned (%d kills)"])
                    :format(name, n.count))
            else
                print((full and L["[Field Guide] %s: entry complete"] or L["[Field Guide] %s: more learned"]):format(name))
            end
        end
    end
end
J.NAMES = 3                      -- names in a line of new entries, at most (then how many more)

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function() J.Tell() end))
function J.Listen(on)
    if on then pcall(events.RegisterEvent, events, "PLAYER_REGEN_ENABLED") else events:UnregisterAllEvents() end
    if not on then J.pending = {} end
end

-- ControllerCam HUD: the field guide's journal pages (what the window shows of the journal).
-- Four pages, each a list and an entry beside it, as the item pages are (GuideWindow.lua draws them all):
--   * Recent (the journal's news, the Field Guide's first page): what the guide recorded or learned lately, newest
--     first and each entry once, with how long ago; A opens the entry on its own page.
--   * Bestiary and Fauna: the creatures you came across (Fauna: beasts and critters; the Bestiary: the rest),
--     each entry telling as much as you know of it (Bestiary.lua's steps), and what the next step takes.
--   * Places: the zones you walked, the places found within them, what lives there, what you gathered and
--     fished there, and when this character first came.
-- A page here is a table: List(alt, filter) -> rows { key, name, icon, sub, out }; Detail(row) -> { name, icon,
-- npc (its likeness), facts, head, where, lore }; Summary(list, filter); filters (X goes round them); orders
-- (Y: by name, or the other); Activate(row) (A) with its verb.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local J, B, P = ns.GuideJournal, ns.Bestiary, ns.GuidePlaces

local S = {}
ns.GuidePages = S

S.PLACE_ICON = "Interface\\Icons\\INV_Misc_Map_01"
S.INSTANCE_ICON = "Interface\\Icons\\INV_Misc_Key_03"
S.TOP = 3                    -- places shown for a creature
S.LIVES = 6                  -- creatures shown for a place
S.SUBS = 14                  -- places within shown for a zone
-- what each milestone teaches (the last: "known fully"); every one also opens a part of its story. Plain nouns
-- (the user, 2026-12-13: "now known: what it carries" read badly)
S.STEP_WORDS = { L["its kind and home"], L["its habits"], L["its loot"], L["more of their story"],
                 L["more of their story"] }
S.LIKENESSES = 12            -- kin shown in turn beside a kin's entry, at most
S.RANKS = { elite = L["Elite"], rare = L["Rare"], rareelite = L["Rare elite"], worldboss = L["Boss"] }
S.KINDS = { party = L["Dungeon"], raid = L["Raid"], pvp = L["Battleground"], arena = L["Arena"] }

local function Ink() return ns.GuideWindow and ns.GuideWindow.ink or {} end
local function Muted(text)
    local G = ns.Guide
    return ((G and G.Grey and G.Grey()) or (Ink().parchment and "|cff5c4a32" or "|cff9aa3b5")) .. text .. "|r"
end
local function Count(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end

-- A part of a story not yet learned: the shape of its words, each one a smudge of ink as long as the word, and a
-- line in the book's own voice on why it can't be read yet. The words themselves are never in it.
S.BLOT = "Interface\\Buttons\\WHITE8x8"
S.BLOT_TALL, S.BLOT_PER = 7, 5   -- a smudge's height, and its width for each letter of the word under it
S.BLOT_WORDS = 22                -- on the entry, only the first words' shapes (all of them on the reading page)
S.SMUDGES = {
    L["Someone spilt ink over this part."],
    L["Someone has scribbled over this part and drawn a murloc in the margin."],
    L["This page got wet, and the ink has run."],
    L["A ring from a mug of tea sits over this part."],
    L["This part is sealed with wax, to be opened later."],
    L["The pages here are stuck together. Best not to ask with what."],
}
function S.Blot(text, most)
    local ink = Ink().blot or { 78, 84, 98 }
    local out = {}
    for word in tostring(text or ""):gmatch("%S+") do
        if most and #out >= most then break end
        local letters = word:gsub("[%p\128-\191]", "")             -- (letters only, one for each character)
        local wide = math.max(2, #letters) * S.BLOT_PER
        out[#out + 1] = ("|T%s:%d:%d:0:0:8:8:0:8:0:8:%d:%d:%d|t"):format(S.BLOT, S.BLOT_TALL, wide, ink[1], ink[2], ink[3])
    end
    return table.concat(out, " ")
end
function S.Smudge(at) return S.SMUDGES[((at or 1) - 1) % #S.SMUDGES + 1] end
local function Join(lines)
    local out = {}
    for i = 1, table.maxn(lines) do if lines[i] then out[#out + 1] = lines[i] end end
    return #out > 0 and table.concat(out, "\n") or nil
end
local function ZoneName(key)
    local place = J.Data().places[key]
    return (place and place.name) or ns.Guide.ZoneName(key)
end
-- The keys of a table of counts, the most first (then by name), at most so many
local function Most(t, most, name)
    local list = {}
    for k, n in pairs(t or {}) do list[#list + 1] = { k = k, n = n, name = name and name(k) or tostring(k) } end
    table.sort(list, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        return a.name < b.name
    end)
    while #list > most do table.remove(list) end
    return list
end

---------------------------------------------------------------------------
-- Creatures
---------------------------------------------------------------------------
function S.CreatureIcon(e, step)
    if step == 0 then return B.UNKNOWN end
    return B.ICONS[e.tid or 0] or B.UNKNOWN
end

local function Levels(e)
    if e.boss and not e.lo then return L["Level ??"] end
    if not e.lo then return nil end
    if e.lo == e.hi then return L["Level %d"]:format(e.lo) end
    return L["Level %d to %d"]:format(e.lo, e.hi)
end

-- The kin a creature belongs to, as the game writes a guild or a title under a name: "<Twilight's Hammer>". Only
-- once you have fought one (before that the guide does not know), and never under the kin's own name
function S.KinTag(key, name)
    local kin = B.Step(key) >= 1 and B.KinOf(key)
    if not (kin and kin.name and kin.name ~= name) then return nil end
    return "<" .. kin.name .. ">"
end

local function CreatureRow(key, e, step)
    local sub
    if step == 0 then
        sub = L["seen, not fought yet"]
    else
        sub = L["Defeated: %d"]:format(e.kills)
        local levels = Levels(e)
        if levels then sub = sub .. "     " .. levels end
        if step >= 2 and S.RANKS[e.class or ""] then sub = sub .. "     " .. S.RANKS[e.class] end
        local tag = S.KinTag(key, e.name)                          -- (first: the row cuts off its end, not this)
        if tag then sub = tag .. "   " .. sub end
    end
    return { key = key, name = e.name, icon = S.CreatureIcon(e, step), sub = sub, out = step == 0, kills = e.kills,
             step = step }
end

local function CreatureList(fauna, alt, filter)
    local mine = J.Mine().kills
    local out = {}
    for key, e in pairs(J.Data().beasts) do
        if (B.FAUNA[e.tid or 0] or false) == fauna then
            local keep = filter == 1 or (filter == 2 and (mine[key] or 0) > 0) or (filter == 3 and e.kills == 0)
            if keep then out[#out + 1] = CreatureRow(key, e, (B.Step(key))) end
        end
    end
    table.sort(out, function(a, b)
        if alt and a.kills ~= b.kills then return a.kills > b.kills end
        if a.name ~= b.name then return a.name < b.name end
        return tostring(a.key) < tostring(b.key)
    end)
    return out
end

-- What is known of a creature, in words
function S.CreatureDetail(row)
    local key = row.key
    local e = B.Get(key)
    if not e then return nil end
    local step, _, more = B.Step(key)
    local facts, lore = {}, {}
    local mine = J.Mine().kills[key] or 0
    if step == 0 then
        facts[#facts + 1] = e.seen == 1 and L["Seen once, not fought yet."] or L["Seen %d times, not fought yet."]:format(e.seen)
    else
        local what = e.type or L["Of a kind the game did not name"]
        if step >= 2 and e.family and e.family ~= e.type then what = what .. ", " .. e.family end
        if step >= 2 and S.RANKS[e.class or ""] then what = what .. ", " .. S.RANKS[e.class] end
        facts[#facts + 1] = what
        facts[#facts + 1] = Levels(e)
        if mine == e.kills then
            facts[#facts + 1] = L["Defeated: %d"]:format(e.kills)
        else
            facts[#facts + 1] = L["Defeated: %d, %d of them by you"]:format(e.kills, mine)
        end
    end
    local kin = step >= 1 and B.KinOf(key)
    if kin then
        facts[#facts + 1] = L["Kin: %s, %d kinds known, %d of them defeated"]:format(kin.name, kin.n, kin.kills + e.kills)
    end
    if step >= 1 and B.Worth(e) > 1 then facts[#facts + 1] = L["Each one counts as %d defeats."]:format(B.Worth(e)) end
    if step >= B.FULL then
        if e.deaths == 1 then facts[#facts + 1] = L["It has killed you once."]
        elseif e.deaths > 1 then facts[#facts + 1] = L["It has killed you %d times."]:format(e.deaths) end
        facts[#facts + 1] = L["First met %s, last defeated %s."]:format(J.Day(e.first), J.Day(e.lastKill or e.last))
    end
    if more then
        local next = S.STEP_WORDS[step + 1]
        local told = B.LoreOf(key)
        if next == L["more of their story"] and not (told and told[step + 1]) then next = nil end   -- (none written)
        facts[#facts + 1] = Muted(step == B.FULL - 1 and L["Defeat %d more to know it fully."]:format(more)
            or next and L["Defeat %d more to learn %s."]:format(more, next)
            or L["Defeat %d more for its next milestone."]:format(more))
        if kin and step >= 1 then facts[#facts + 1] = Muted(L["Every %s you defeat counts towards it."]:format(kin.word)) end
    end
    -- where it lives (only where you last saw it, before you fought one)
    local where = {}
    local here = ns.Guide.Here()
    for i, m in ipairs(Most(e.maps, step == 0 and 1 or S.TOP, ZoneName)) do
        local line = ("%d. %s"):format(i, m.name)
        if m.k == here then line = line .. "  " .. Muted(L["here"]) end
        where[#where + 1] = line
    end
    -- its story: every part the milestones opened, from the first, each under its own small heading, then the next
    -- one smudged out (before you fight one, only the smudged shape of its first part). Then its habits, and what it
    -- carried. The window shows as much of the story as it has room for, and A turns to the next page (GuideWindow.lua).
    local story = {}
    local parts = B.LoreOf(key)
    if parts then
        for at = 1, math.min(step, #parts) do
            local part = parts[at]
            story[#story + 1] = Muted(L["Part %d of %d of their story"]:format(at, #parts)) .. "\n" .. part.text
                .. (part.ask and ("\n" .. part.ask) or "") .. "\n"
        end
        local locked = parts[step + 1]
        if locked then
            story.locked = S.Blot(locked.text, S.BLOT_WORDS) .. "\n" .. Muted(S.Smudge(step + 1)) .. "\n"
        end
    end
    if step >= 2 then
        local casts = {}
        for _, c in ipairs(Most(e.casts, 4)) do casts[#casts + 1] = c.name end
        if #casts > 0 then lore[#lore + 1] = L["Casts: %s"]:format(table.concat(casts, ", ")) end
        for _, act in ipairs(e.acts) do lore[#lore + 1] = (act:gsub("%%s", function() return e.name end)) end
        local me = ns.Plain(UnitName and UnitName("player")) or "?"
        for _, said in ipairs(e.said) do
            lore[#lore + 1] = "\"" .. said:gsub("%%n", function() return me end) .. "\""
        end
        local rep = {}
        for _, r in ipairs(Most(e.rep, 3)) do rep[#rep + 1] = ("%s %+d"):format(r.k, r.n) end
        if #rep > 0 then lore[#lore + 1] = L["Defeating them changed your standing: %s"]:format(table.concat(rep, ", ")) end
    end
    if step >= 3 then
        local carried = {}
        for _, l in ipairs(Most(e.loot, 5, ns.Guide.Name)) do carried[#carried + 1] = ("%s (%d)"):format(l.name, l.n) end
        if #carried > 0 then
            lore[#lore + 1] = L["Looted from %d: %s"]:format(e.looted, table.concat(carried, ", "))
        end
        local body = {}
        for _, l in ipairs(Most(e.body, 3, ns.Guide.Name)) do body[#body + 1] = ("%s (%d)"):format(l.name, l.n) end
        if #body > 0 then lore[#lore + 1] = L["Taken from its body: %s"]:format(table.concat(body, ", ")) end
    end
    return { name = e.name, icon = S.CreatureIcon(e, step), npc = step >= 1 and e.npc or nil, facts = Join(facts),
             head = #where > 0 and (step == 0 and L["Last seen"] or L["Where it lives"]) or nil, where = Join(where),
             lore = S.StoryText(story, #story, lore), story = story, habits = lore, tag = S.KinTag(key, e.name),
             kinNpcs = kin and S.Likenesses(key, kin) or nil }
end

-- An entry's words under "Where it lives": the first `shown` parts of its story, then (when parts were left out)
-- an "A Next Page" line, else the next part smudged out; then its habits
function S.StoryText(story, shown, habits)
    local out = {}
    for i = 1, math.min(shown, #story) do out[#out + 1] = story[i] end
    if shown < #story then
        out[#out + 1] = Muted(L["%s Next Page"]:format(ns.ByInput(ns.KeyText and ns.KeyText("PAD1") or "A", ">>"))) .. "\n"
    elseif story.locked then
        out[#out + 1] = story.locked
    end
    for _, line in ipairs(habits or {}) do out[#out + 1] = line end
    return Join(out)
end

-- A kin's likenesses: the one chosen first, then every other of its kin you came across, the most defeated first
-- (the entry shows them in turn: GuideWindow.lua)
function S.Likenesses(key, kin)
    local beasts, list = J.Data().beasts, {}
    for k in pairs(kin.keys) do
        local x = beasts[k]
        if x and x.npc and k ~= key then list[#list + 1] = { npc = x.npc, kills = x.kills, name = x.name } end
    end
    table.sort(list, function(a, b)
        if a.kills ~= b.kills then return a.kills > b.kills end
        return a.name < b.name
    end)
    local out = {}
    local own = beasts[key] and beasts[key].npc
    if own then out[1] = own end
    for _, x in ipairs(list) do
        if #out >= S.LIKENESSES then break end
        out[#out + 1] = x.npc
    end
    return out
end

-- A: its story as far as you know it, a part to a page (the window's reading view), with the kin's likenesses
function S.ReadStory(row, W)
    local key = row.news and row.news.key or row.key
    local e = B.Get(key)
    local parts, step = B.LoreOf(key)
    if not (e and parts and step and step >= 1 and W and W.Read) then return false end
    local pages = {}
    for i = 1, math.min(step, #parts) do
        pages[i] = parts[i].text .. (parts[i].ask and ("\n\n" .. parts[i].ask) or "")
    end
    local _, _, more = B.Step(key)
    local locked = parts[#pages + 1]                               -- (the next part, smudged, under the last)
    local foot = more and locked and (S.Blot(locked.text) .. "\n" .. Muted(S.Smudge(#pages + 1)) .. "\n\n"
        .. Muted(L["Defeat %d more to learn %s."]:format(more, L["more of their story"]))) or nil
    local kin = B.KinOf(key)
    local shown = W.storyShown
    local from = (type(shown) == "number" and shown < #pages) and shown + 1 or nil   -- (where the entry left off)
    -- titled with the creature's name and its kin under it, as on its entry (a kin's own row: the kin's name)
    local title = (kin and row.name == kin.name) and kin.name or e.name
    W:Read(title, pages, foot, kin and S.Likenesses(key, kin) or { e.npc }, #parts, from, S.KinTag(key, title))
    return true
end

local function CreatureSummary(fauna)
    return function(list, filter, page)
        local known, fully = 0, 0
        for key, e in pairs(J.Data().beasts) do
            if (B.FAUNA[e.tid or 0] or false) == fauna then
                known = known + 1
                if B.Step(key) >= B.FULL then fully = fully + 1 end
            end
        end
        local text = L["Known: %d, %d of them fully"]:format(known, fully)
        if filter ~= 1 then text = text .. "     " .. L["Showing: %s"]:format(page.filters[filter]) end
        return text
    end
end

S.bestiary = {
    filters = { L["everything"], L["defeated by you"], L["not fought yet"] },
    orders = { L["By name"], L["By most defeated"] },
    List = function(alt, filter) return CreatureList(false, alt, filter) end,
    Detail = S.CreatureDetail,
    Summary = CreatureSummary(false),
    Activate = S.ReadStory,
    verb = L["Read"],
    empty = L["No creature met yet. Every creature you see is added here, and you learn more of a kind with each one you defeat."],
}
S.fauna = {
    filters = S.bestiary.filters,
    orders = S.bestiary.orders,
    List = function(alt, filter) return CreatureList(true, alt, filter) end,
    Detail = S.CreatureDetail,
    Summary = CreatureSummary(true),
    Activate = S.ReadStory,
    verb = L["Read"],
    empty = L["No beast met yet. The wolves, boars and rabbits you come across go in here."],
}

---------------------------------------------------------------------------
-- Places
---------------------------------------------------------------------------
local function PlaceRow(key, p, my)
    local parts = { p.continent or S.KINDS[p.kind or ""] }
    local subs = Count(p.subs)
    if subs > 0 then parts[#parts + 1] = L["%d places within"]:format(subs) end
    parts[#parts + 1] = my and (my.visits == 1 and L["visited once"] or L["visited %d times"]:format(my.visits))
        or L["not yet by you"]
    local words = {}
    for i = 1, table.maxn(parts) do if parts[i] then words[#words + 1] = parts[i] end end
    return { key = key, name = p.name, icon = (p.kind and S.KINDS[p.kind]) and S.INSTANCE_ICON or S.PLACE_ICON,
             sub = table.concat(words, "     "), out = not my, last = my and my.last or 0 }
end

-- Who lives in a place, by what you saw there: { key, name, n, step }, the most seen first
function S.Lives(key)
    local out = {}
    for k, e in pairs(J.Data().beasts) do
        local n = e.maps[key]
        if n and n > 0 then out[#out + 1] = { key = k, name = e.name, n = n, e = e } end
    end
    table.sort(out, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        return a.name < b.name
    end)
    return out
end

local function Jobs(name)
    local memory = ns.db.remarkMemory                                -- (the commentary's count, when it keeps one)
    local mine = type(memory) == "table" and type(memory.chars) == "table" and memory.chars[J.Me()]
    return type(mine) == "table" and type(mine.quests) == "table" and tonumber(mine.quests[name]) or nil
end

function S.PlaceDetail(row)
    local key = row.key
    local p = J.Data().places[key]
    if not p then return nil end
    local my = J.Mine().places[key]
    local facts, lore = {}, {}
    facts[#facts + 1] = S.KINDS[p.kind or ""] or p.continent
    if my then
        facts[#facts + 1] = my.level and L["You first came here %s, at level %d."]:format(J.Day(my.first), my.level)
            or L["You first came here %s."]:format(J.Day(my.first))
        facts[#facts + 1] = my.visits == 1 and L["Visited once"] or L["Visited %d times"]:format(my.visits)
    else
        facts[#facts + 1] = L["This character has not been here yet. Your other characters found what is listed."]
    end
    local lives = S.Lives(key)
    local lo, hi
    for _, c in ipairs(lives) do
        if B.Step(c.key) >= 1 and c.e.lo then
            lo, hi = math.min(lo or c.e.lo, c.e.lo), math.max(hi or c.e.hi, c.e.hi)
        end
    end
    if lo then
        facts[#facts + 1] = lo == hi and L["Creatures here: level %d"]:format(lo) or L["Creatures here: level %d to %d"]:format(lo, hi)
    end
    local jobs = Jobs(p.name)
    if jobs and jobs > 0 then facts[#facts + 1] = L["Jobs done here: %d"]:format(jobs) end
    -- the places within: the ones this character has not found yet are faint
    local subs = {}
    for name in pairs(p.subs) do subs[#subs + 1] = name end
    table.sort(subs)
    local where = {}
    for i = 1, math.min(S.SUBS, #subs) do
        local name = subs[i]
        where[#where + 1] = (my and my.subs[name]) and name or Muted(name)
    end
    if #subs > S.SUBS then where[#where + 1] = Muted(L["and %d more"]:format(#subs - S.SUBS)) end
    -- who lives here, and what you took here
    local names = {}
    for i = 1, #lives do names[#names + 1] = lives[i].name end
    if #names > 0 then lore[#lore + 1] = L["Lives here: %s"]:format(ns.NameList(names, S.LIVES)) end
    local seen = ns.db.guideSeen
    local took = {}
    for id, places in pairs(type(seen) == "table" and type(seen.items) == "table" and seen.items or {}) do
        local n = type(places) == "table" and tonumber(places[key])
        if n and n > 0 and ns.Guide.Gathered(ns.Guide.Kind(id)) then took[id] = n end
    end
    local gathered = {}
    for _, t in ipairs(Most(took, 4, ns.Guide.Name)) do gathered[#gathered + 1] = ("%s (%d)"):format(t.name, t.n) end
    if #gathered > 0 then lore[#lore + 1] = L["Gathered here: %s"]:format(table.concat(gathered, ", ")) end
    local log = ns.db.fishLog
    local fished = type(log) == "table" and type(log.zones) == "table" and log.zones[p.name]
    local catches = type(fished) == "table" and tonumber(fished.n) or 0
    if catches > 0 then lore[#lore + 1] = L["Fish caught here: %d"]:format(catches) end
    local Sl = ns.Sellers
    if Sl and Sl.All then
        local who = {}
        for _, seller in pairs(Sl.All()) do
            if seller.zone == p.name and type(seller.name) == "string" then who[#who + 1] = seller.name end
        end
        table.sort(who)
        if #who > 0 then
            lore[#lore + 1] = L["Merchants met here: %s"]:format(ns.NameList(who, 4))
        end
    end
    return { name = p.name, icon = row.icon, facts = Join(facts), head = #where > 0 and L["Places within"] or nil,
             where = Join(where), lore = Join(lore) }
end

S.places = {
    filters = { L["everything"], L["visited by you"], L["not yet by you"] },
    orders = { L["By name"], L["By latest visit"] },
    List = function(alt, filter)
        local mine = J.Mine().places
        local out = {}
        for key, p in pairs(J.Data().places) do
            local my = mine[key]
            if filter == 1 or (filter == 2 and my) or (filter == 3 and not my) then out[#out + 1] = PlaceRow(key, p, my) end
        end
        table.sort(out, function(a, b)
            if alt and a.last ~= b.last then return a.last > b.last end
            if a.name ~= b.name then return a.name < b.name end
            return tostring(a.key) < tostring(b.key)
        end)
        return out
    end,
    Detail = S.PlaceDetail,
    Summary = function(list, filter, page)
        local text = L["Known: %d, %d of them visited by you"]:format(Count(J.Data().places), Count(J.Mine().places))
        if filter ~= 1 then text = text .. "     " .. L["Showing: %s"]:format(page.filters[filter]) end
        return text
    end,
    empty = L["No place yet. Every zone you walk into goes in here, with the places you find within it."],
}

---------------------------------------------------------------------------
-- Recent: what was recorded and learned lately (the Field Guide's first page)
---------------------------------------------------------------------------
-- An item's icon, by its number
function S.ItemIcon(id)
    if type(id) == "number" and C_Item and C_Item.GetItemIconByID then
        local ok, found = pcall(C_Item.GetItemIconByID, id)
        if ok and (type(found) == "number" or type(found) == "string") then return found end
    end
    return 134400
end

-- An item's entry, as its own page shows it (Guide.lua): its facts and where it is found
function S.ItemDetail(row)
    local G, id = ns.Guide, row.key
    if not (G and type(id) == "number") then return nil end
    local where = G.WhereLines(id)
    return { name = G.Name(id), icon = S.ItemIcon(id), facts = Join(G.Facts(id)),
             head = #where > 0 and L["Where"] or nil, where = Join(where),
             lore = ns.FishLore and ns.FishLore.fish and ns.FishLore.fish[id] or nil }
end

-- What a milestone taught, in a few words: the part of their story it opened (where the lore is written), else the
-- facts it brought; with the defeats that taught it
local function Milestone(n, key)
    local what
    if n.step >= B.FULL then
        what = L["known fully"]
    else
        local parts = B.LoreOf(key)
        if parts and parts[n.step] then
            what = L["part %d of their story"]:format(n.step)
        elseif S.STEP_WORDS[n.step] == L["more of their story"] then
            what = L["no more of their story is written"]          -- (nothing was learned: say so)
        else
            what = L["learned %s"]:format(S.STEP_WORDS[n.step] or "?")
        end
    end
    if n.count then return L["%d kills: %s"]:format(n.count, what) end
    return what
end

-- A piece of news in words: the name of what it is about, and what was learned
function S.NewsWords(n)
    if n.page == "places" then
        local p = J.Data().places[n.key]
        if not p then return nil end
        if n.step == 2 and n.note then
            if (n.more or 0) > 0 then return p.name, L["found: %s and %d more"]:format(n.note, n.more) end
            return p.name, L["found: %s"]:format(n.note)
        end
        return p.name, L["a new place"]
    end
    if n.page == "item" then
        if type(n.key) ~= "number" or not ns.Guide then return nil end
        if n.step <= 1 then return ns.Guide.Name(n.key), L["a new find"] end
        return ns.Guide.Name(n.key), L["%d taken"]:format(n.count or 0)
    end
    local e = B.Get(n.key)
    if not e then return nil end
    local kin = type(n.note) == "string" and n.note:match("^kin:(.+)$")
    if n.step <= 1 then return kin or e.name, L["a new entry"] end    -- (its kin as a whole: Defias)
    return kin or e.name, Milestone(n, n.key)
end

-- Which entry a piece of news is about (the page's rows: each entry once), or nil for a creature that has kin and no
-- news of its own kind (its kin's rows tell it)
function S.NewsEntry(n, name)
    if not name then return nil end
    if n.page == "places" then return "p:" .. name end
    if n.page == "item" then return "i:" .. tostring(n.key) end
    if not n.note and B.KinOf(n.key) then return nil end
    return "c:" .. name
end
S.EARLIER = 3                    -- earlier news of the same entry, said on its page

S.journal = {
    List = function()
        -- each entry once, at the latest it learned (newest first), with how long ago; a creature with kin goes
        -- under its kin's name (the kin's own rows), and who learned it is said on its page, not here
        local out, had = {}, {}
        for i, n in ipairs(J.Data().news) do
            local name, what = S.NewsWords(n)
            local id = S.NewsEntry(n, name)
            if id and not had[id] then
                had[id] = true
                local icon = S.PLACE_ICON
                if n.page == "item" then icon = S.ItemIcon(n.key)
                elseif n.page ~= "places" then icon = S.CreatureIcon(B.Get(n.key), n.step) end
                out[#out + 1] = { key = i, news = n, entry = id, name = name, icon = icon,
                                  sub = what .. "     " .. J.Ago(n.at) }
            end
        end
        return out
    end,
    Detail = function(row)
        local n = row.news
        local d
        if n.page == "item" then d = S.ItemDetail({ key = n.key })
        else
            local page = S[n.page]
            d = page and page.Detail({ key = n.key, icon = row.icon })
        end
        if not d then return nil end
        if type(n.note) == "string" and n.note:find("^kin:") then             -- (a kin: by its name, and every
            d.name = row.name                                                    -- one of it you met in turn)
            d.cycle = d.kinNpcs
        end
        -- when, and by whom; then what else it learned of this entry lately, newest first
        local lines = { Muted(L["Learned %s by %s."]:format(J.Day(n.at), J.Short(n.who))) }
        local earlier = {}
        for _, x in ipairs(J.Data().news) do
            if x ~= n and #earlier < S.EARLIER then
                local name, what = S.NewsWords(x)
                if S.NewsEntry(x, name) == row.entry then earlier[#earlier + 1] = ("%s (%s)"):format(what, J.Ago(x.at)) end
            end
        end
        if #earlier > 0 then lines[2] = Muted(L["Earlier: %s"]:format(table.concat(earlier, "; "))) end
        d.facts = table.concat(lines, "\n") .. (d.facts and ("\n" .. d.facts) or "")
        return d
    end,
    Summary = function()
        local beasts, fully = 0, 0
        for key in pairs(J.Data().beasts) do
            beasts = beasts + 1
            if B.Step(key) >= B.FULL then fully = fully + 1 end
        end
        return L["Creatures known: %d (%d fully).  Places: %d.  Shared by all your characters."]:format(beasts, fully,
            Count(J.Data().places))
    end,
    Activate = function(row, W)
        local n = row.news
        if not (n and W) then return false end
        local page = n.page
        if page == "item" then                                       -- (an item's page is its kind's)
            page = ns.Guide and ns.Guide.Kind(n.key)
            if not page then return false end
        elseif page ~= "places" then                                 -- (a creature's page is the one it is on now)
            local e = B.Get(n.key)
            page = (e and B.FAUNA[e.tid or 0]) and "fauna" or "bestiary"
        end
        W:Show(page, n.key)
        return true
    end,
    verb = L["Open"],
    empty = L["Nothing here yet. Each creature, place and find in the Field Guide appears here, newest first, along with each new thing you learn about them."],
}

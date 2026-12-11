-- ControllerCam HUD, dungeon maps: each dungeon's quests, in the dungeon log beside its map.
--
-- Where they come from, all of it the game's own or what you did:
--   * Your quest log: the game files a dungeon's quests under the dungeon's name ("Ruins of Lordaeron"), so those
--     are its quests, with their objectives and whether they are ready to turn in.
--   * The game's quest lines (C_QuestLine): the chain each of those quests belongs to, so the rest of the chain is
--     known too: done, in your log, or not taken yet.
--   * The quests the game marks as there to take on the dungeon's zone maps (a "!" on its map): one tagged as a
--     dungeon's, one of a chain already known, or any dungeon quest there when the zone has only that dungeon.
--   * What you saw: who offered you a quest and where you stood (QUEST_DETAIL), kept once the quest turns out to be
--     one of a dungeon's. Kept per account (dungeonQuests).
--   * Who you met: talking to someone who gives or takes a dungeon quest of the table, out in the world, teaches
--     where they stand (you are next to them), for every quest of theirs. Kept per account (dungeonGivers).
--   * The table gathered by hand (DungeonQuestData.lua, D.QUESTS): facts only, for your side; the game and your
--     play fill in and win over it. No other addon's data.
--
-- A quest with a place can be marked: one in your log through the game's own quest tracking (SetSuperTrackedQuestID),
-- one not taken yet with the game's own map waypoint (SetUserWaypoint) where it starts.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local D = ns.DungeonMapData
local M = ns.DungeonMaps

local Q = { offers = {}, asked = {}, loading = {}, heard = {}, found = {} }
M.Q = Q

Q.KEPT = 60                    -- quests kept, at most, per dungeon
Q.LOG = 120                    -- rows of the quest log read, at most
Q.CHAIN = 40                   -- quests of a chain read, at most
Q.DUNGEON_TAG = 81             -- the game's tag for a dungeon quest
Q.RAID_TAG = 62                -- and for a raid's
Q.GIVERS = 400                 -- givers met, kept at most

local function Call(fn, ...)
    if type(fn) ~= "function" then return false end
    return pcall(fn, ...)
end

local function Num(v)
    v = ns.Plain(v)
    return type(v) == "number" and v or tonumber(v)
end

local function Text(v)
    v = ns.Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end

local function Share(v)
    v = Num(v)
    return v and v > 0 and v < 1 and v or nil
end

-- { [dungeon key] = { [questID] = { t = title, npc = who offered it, map, x, y = where, line = its chain } } }
ns.RegisterSaved("dungeonQuests", function(v)
    local out = {}
    if type(v) ~= "table" then return out end
    for key, list in pairs(v) do
        if D.byKey[key] and type(list) == "table" then
            local clean, n = {}, 0
            for id, rec in pairs(list) do
                id = tonumber(id)
                if id and type(rec) == "table" and n < Q.KEPT then
                    local x, y, map = Share(rec.x), Share(rec.y), tonumber(rec.map)
                    clean[id] = { t = type(rec.t) == "string" and rec.t or nil,
                                  npc = type(rec.npc) == "string" and rec.npc or nil,
                                  map = x and y and map or nil, x = map and x or nil, y = map and y or nil,
                                  line = tonumber(rec.line) }
                    n = n + 1
                end
            end
            if n > 0 then out[key] = clean end
        end
    end
    return out
end)

-- { [the giver's name, or a quest's number] = { map, x, y = where you stood, at = that part of the zone,
-- npc = who offered that quest, when kept by its number } }
ns.RegisterSaved("dungeonGivers", function(v)
    local out, n = {}, 0
    if type(v) ~= "table" then return out end
    for key, rec in pairs(v) do
        if (type(key) == "string" or type(key) == "number") and type(rec) == "table" and n < Q.GIVERS then
            local x, y, map = Share(rec.x), Share(rec.y), tonumber(rec.map)
            if x and y and map then
                out[key] = { map = map, x = x, y = y, at = type(rec.at) == "string" and rec.at or nil,
                             npc = type(rec.npc) == "string" and rec.npc or nil }
                n = n + 1
            end
        end
    end
    return out
end)

-- A quest of the table with where you met its giver laid over it: what you saw wins over the table
local function WhereMet(row, id)
    local all = ns.db and ns.db.dungeonGivers
    if type(all) ~= "table" or row.item or row.inside then return row end
    local met = (id and all[id]) or (row.npc and all[row.npc])
    if met then
        row.npc = met.npc or row.npc
        row.map, row.x, row.y, row.at = met.map, met.x, met.y, met.at
        row.near, row.zone = nil, nil
    end
    return row
end

local function Kept(key)
    local all = ns.db and ns.db.dungeonQuests
    if type(all) ~= "table" then return nil end
    all[key] = all[key] or {}
    return all[key]
end

---------------------------------------------------------------------------
-- Which dungeon a heading of the quest log is
---------------------------------------------------------------------------
function Q.Norm(name)
    if type(name) ~= "string" then return nil end
    name = name:lower():gsub("^%s+", ""):gsub("%s+$", ""):gsub("^the ", "")
    return name ~= "" and name or nil
end

function Q.DungeonOf(heading)
    local want = Q.Norm(Text(heading))
    if not want then return nil end
    for _, d in ipairs(D.list) do
        if Q.Norm(M.Name(d)) == want or Q.Norm(d.name) == want then return d end
    end
end

local function DungeonTag(id)
    local ok, tag = Call(C_QuestLog and C_QuestLog.GetQuestTagInfo, id)
    local t = ok and type(tag) == "table" and Num(tag.tagID)
    return t == Q.DUNGEON_TAG or t == Q.RAID_TAG
end

---------------------------------------------------------------------------
-- Your quest log: which of its quests are a dungeon's
---------------------------------------------------------------------------
-- The map a quest of yours points to: where its next step is, else the zone the game files it in
function Q.MapOf(id)
    local ok, map = Call(C_QuestLog and C_QuestLog.GetNextWaypoint, id)
    map = ok and Num(map) or nil
    if map and map > 0 then return map end
    for _, fn in ipairs({ _G.GetQuestUiMapID, C_TaskQuest and C_TaskQuest.GetQuestZoneID }) do
        local okF, m = Call(fn, id)
        m = okF and Num(m)
        if m and m > 0 then return m end
    end
end

-- The words of a quest: its name and its goals, as the log has them
local function Words(id, title)
    local parts = { title or "" }
    local ok, list = Call(C_QuestLog and C_QuestLog.GetQuestObjectives, id)
    for _, o in ipairs(ok and type(list) == "table" and list or {}) do
        parts[#parts + 1] = type(o) == "table" and Text(o.text) or ""
    end
    return Q.Norm(" " .. table.concat(parts, " ") .. " ") or ""
end

-- The dungeons whose way in lies in the zone a heading or a map names: { d, ... }
local function InZone(zone)
    return zone and D.byZone[zone] or {}
end

local function ZoneNamed(heading)
    local want = Q.Norm(heading)
    if not want then return nil end
    for zone in pairs(D.byZone) do
        if Q.Norm(M.MapName(zone)) == want then return zone end
    end
end

-- Which dungeon a quest of your log is, and how that was found: (d, how), or (nil, why not). The game files a
-- dungeon's quests under the dungeon's own name, or under its zone with the quest tagged (Dungeon). In order:
-- the heading names it; then, for a quest tagged (Dungeon) or (Raid): kept from before or in the table, its
-- name or goals name the dungeon, the map it points to is the dungeon's (by name, or by the game's Adventure
-- Guide), that map's or the heading's zone has only that dungeon.
function Q.Match(id, title, heading)
    local d = Q.DungeonOf(heading)
    if d then return d, "its heading" end
    if not DungeonTag(id) then return nil, "not a dungeon quest" end
    for key, list in pairs(ns.db and ns.db.dungeonQuests or {}) do
        if type(list) == "table" and list[id] and D.byKey[key] then return D.byKey[key], "kept" end
    end
    for key, list in pairs(D.QUESTS or {}) do
        for _, r in ipairs(type(list) == "table" and list or {}) do
            if type(r) == "table" and Num(r.id) == id and D.byKey[key] then return D.byKey[key], "the table" end
        end
    end
    local words = Words(id, title)
    for _, each in ipairs(D.list) do
        for _, name in ipairs({ Q.Norm(M.Name(each)), Q.Norm(each.name) }) do
            if name and #name > 3 and words:find(name, 1, true) then return each, "its words" end
        end
    end
    local map = Q.MapOf(id)
    if map then
        d = Q.DungeonOf(M.MapName(map))
        if d then return d, "its map" end
        local okJ, jid = Call(_G.EJ_GetInstanceForMap, map)
        jid = okJ and Num(jid)
        if jid and M.GuideDungeon then
            d = M.GuideDungeon(jid)
            if d then return d, "the Adventure Guide" end
        end
        local here = InZone(M.ZoneOf(map))
        if #here == 1 then return here[1], "its map's zone" end
    end
    local zone = ZoneNamed(heading)
    local there = InZone(zone)
    if #there == 1 then return there[1], "its zone" end
    if #there > 1 then return nil, ("%s has %d dungeons"):format(tostring(heading), #there) end
    return nil, map and ("its map %d is no dungeon's zone"):format(map) or "nothing says which dungeon"
end

-- Every quest in the log that is a dungeon's: { id, title, d, how }. What was read is kept for the debug report
-- (every quest tagged (Dungeon) or (Raid), and what it was matched to or why not)
function Q.Log()
    local out, seen = {}, {}
    local C = C_QuestLog
    local ok, n = Call(C and C.GetNumQuestLogEntries)
    n = ok and Num(n) or 0
    local heading
    for i = 1, math.min(n, Q.LOG) do
        local okI, info = Call(C.GetInfo, i)
        if okI and type(info) == "table" then
            local id = Num(info.questID)
            if info.isHeader then
                heading = Text(info.title)
            elseif id and not info.isHidden then
                local title = Text(info.title)
                local d, how = Q.Match(id, title, heading)
                if d then out[#out + 1] = { id = id, title = title, d = d, how = how } end
                if how ~= "not a dungeon quest" then
                    seen[#seen + 1] = { id = id, title = title, heading = heading, key = d and d.key, how = how }
                end
            end
        end
    end
    Q.seen = seen
    return out
end

-- The debug report: every dungeon quest of the log, and what it was matched to or why not
function Q.LogReport()
    Q.Log()
    local parts = {}
    for _, q in ipairs(Q.seen or {}) do
        parts[#parts + 1] = ("%s (%d) under %s: %s"):format(tostring(q.title), q.id, tostring(q.heading),
            q.key and (q.key .. " by " .. q.how) or ("not matched, " .. q.how))
    end
    return ("dungeon quests in your log (%d): %s"):format(#parts, #parts > 0 and table.concat(parts, "; ") or "none")
end

function Q.Title(id)
    local ok, title = Call(C_QuestLog and C_QuestLog.GetTitleForQuestID, id)
    title = ok and Text(title)
    if title then return title end
    if not Q.loading[id] then                                       -- (the game sends it later; drawn again then)
        Q.loading[id] = true
        Call(C_QuestLog and C_QuestLog.RequestLoadQuestByID, id)
    end
    return nil
end

function Q.Done(id)
    local ok, done = Call(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, id)
    return ok and ns.Yes(done) or false
end

function Q.InLog(id)
    local ok, i = Call(C_QuestLog and C_QuestLog.GetLogIndexForQuestID, id)
    i = ok and Num(i) or nil
    return i ~= nil and i > 0
end

-- What the log says of a quest of yours: its objectives { text, done }, ready to turn in, and where to go next
function Q.Progress(id)
    local C = C_QuestLog
    local goals = {}
    local ok, list = Call(C and C.GetQuestObjectives, id)
    for _, o in ipairs(ok and type(list) == "table" and list or {}) do
        local text = type(o) == "table" and Text(o.text)
        if text then goals[#goals + 1] = { text = text, done = ns.Yes(o.finished) } end
    end
    local okR, ready = Call(C and C.ReadyForTurnIn, id)
    local okC, complete = Call(C and C.IsComplete, id)
    local okW, where = Call(C and C.GetNextWaypointText, id)
    return goals, (okR and ns.Yes(ready)) or (okC and ns.Yes(complete)) or false, okW and Text(where) or nil
end

-- The chain a quest belongs to, on one of the dungeon's maps
function Q.LineOf(id, d)
    local C = _G.C_QuestLine
    if type(C) ~= "table" then return nil end
    for _, zone in ipairs(d.zones) do
        local ok, info = Call(C.GetQuestLineInfo, id, zone)
        local line = ok and type(info) == "table" and Num(info.questLineID)
        if line then return line end
    end
end

function Q.Chain(line)
    local C = _G.C_QuestLine
    local ok, list = Call(type(C) == "table" and C.GetQuestLineQuests, line)
    local out = {}
    for i, id in ipairs(ok and type(list) == "table" and list or {}) do
        if i > Q.CHAIN then break end
        id = Num(id)
        if id then out[#out + 1] = id end
    end
    return out
end

-- The quests of the log under a dungeon's heading are kept as its own, with who offered each and where, when seen
function Q.Learn()
    local n = 0
    for _, q in ipairs(Q.Log()) do
        local kept = Kept(q.d.key)
        if kept then
            local rec = kept[q.id]
            if not rec then
                local count = 0
                for _ in pairs(kept) do count = count + 1 end
                if count < Q.KEPT then rec = {}; kept[q.id] = rec; n = n + 1 end
            end
            if rec then
                rec.t = q.title or rec.t
                local offer = Q.offers[q.id]
                if offer then
                    rec.npc, rec.map, rec.x, rec.y = offer.npc or rec.npc, offer.map or rec.map, offer.x or rec.x,
                        offer.y or rec.y
                end
                rec.line = rec.line or Q.LineOf(q.id, q.d)
            end
        end
    end
    if n > 0 then ns.Note("dungeon quests: %d more known from the quest log", n) end
    return n
end

---------------------------------------------------------------------------
-- The game's quests to take on the dungeon's maps
---------------------------------------------------------------------------
function Q.Ask(d)
    local C = _G.C_QuestLine
    if type(C) ~= "table" then return end
    for _, zone in ipairs(d.zones) do
        if not Q.asked[zone] then
            Q.asked[zone] = true
            Call(C.RequestQuestLinesForMap, zone)
        end
    end
end

-- The quests the game shows as there to take on the dungeon's zone maps that are the dungeon's: { id, title, map, x,
-- y, line }
function Q.Offered(d, known, lines)
    local C = _G.C_QuestLine
    local out = {}
    if type(C) ~= "table" then return out end
    Q.Ask(d)
    for _, zone in ipairs(d.zones) do
        local ok, list = Call(C.GetAvailableQuestLines, zone)
        local alone = #(D.byZone[zone] or {}) == 1
        for _, q in ipairs(ok and type(list) == "table" and list or {}) do
            local id = type(q) == "table" and Num(q.questID)
            local line = id and Num(q.questLineID)
            if id and (known[id] or (line and lines[line]) or (alone and DungeonTag(id))) then
                out[#out + 1] = { id = id, title = Text(q.questName), map = zone, x = Share(q.x), y = Share(q.y),
                                  line = line }
            end
        end
    end
    return out
end

-- The quests of the hand-gathered table for a dungeon, for your side and class: { [id] = { t, npc (who gives it, or
-- the item it starts from), map, x, y, near (that spot is the giver's part of the zone, not the giver), zone (the
-- giver's zone when no spot is known), inside, item, to (who takes it back), min (the level it needs), after (a quest
-- of the table before it), needs (one that is not), level } }
-- Whether a quest of the table is offered to you: its side, class and race (race: the game's own word for it, as
-- UnitRace gives it second, "Scourge" or "Tauren", or a list of them). What the game will not say passes.
function Q.Fits(r)
    local ok, side = Call(UnitFactionGroup, "player")
    side = ok and Text(side)
    local okC, _, class = Call(UnitClass, "player")
    class = okC and Text(class)
    local okR, _, race = Call(rawget(_G, "UnitRace"), "player")
    race = okR and Text(race)
    if r.side and side and r.side ~= side then return false end
    if r.class and class and r.class ~= class then return false end
    if r.race and race then
        local races = type(r.race) == "table" and r.race or { r.race }
        for _, one in ipairs(races) do if one == race then return true end end
        return false
    end
    return true
end

function Q.Registry(d)
    local out = {}
    local list = D.QUESTS and D.QUESTS[d.key]
    if type(list) ~= "table" then return out end
    for _, r in ipairs(list) do
        local id = type(r) == "table" and Num(r.id)
        if id and Q.Fits(r) then
            local x, y = Share(r.x), Share(r.y)
            local map = x and y and Num(r.map) or nil
            out[id] = WhereMet({ t = Text(r.name), npc = Text(r.from), map = map, x = map and x or nil,
                        y = map and y or nil, near = map and r.near == true or nil,
                        zone = not map and (Num(r.zone) or Num(r.map)) or nil, inside = r.inside == true or nil,
                        item = r.item == true or nil, to = Text(r.to), min = Num(r.min), after = Num(r.after),
                        needs = Text(r.needs), level = Num(r.level), at = Text(r.at) }, id)
        end
    end
    return out
end

---------------------------------------------------------------------------
-- A dungeon's quests, as the log beside its map shows them
---------------------------------------------------------------------------
-- { mine = { { id, title, goals, ready, next, to, npc, map, x, y, zone, inside, item } }, open = { { id, title, npc,
-- map, x, y, after, zone, inside, item, min, chain, final } }, done = { { id, title, done, to, npc, map, x, y, ... } },
-- registry = the table's rows for you, d = the dungeon }. Every quest carries who gives it and where, as far as
-- known; the ones done too, for a friend in your party who still needs them.
function Q.For(d)
    Q.Learn()
    local mine, open, done = {}, {}, {}
    local seen = {}
    local registry = Q.Registry(d)
    for _, q in ipairs(Q.Log()) do
        if q.d == d then
            local goals, ready, nextStep = Q.Progress(q.id)
            mine[#mine + 1] = { id = q.id, title = q.title or Q.Title(q.id) or L["Quest %d"]:format(q.id),
                                goals = goals, ready = ready, next = nextStep, mine = true,
                                to = registry[q.id] and registry[q.id].to, level = registry[q.id] and registry[q.id].level }
            seen[q.id] = true
        end
    end
    local kept = ns.db and ns.db.dungeonQuests and ns.db.dungeonQuests[d.key] or {}
    local known, lines = {}, {}
    for id, rec in pairs(kept) do
        known[id] = rec
        if rec.line then lines[rec.line] = true end
    end
    for line in pairs(lines) do
        for _, id in ipairs(Q.Chain(line)) do known[id] = known[id] or {} end
    end
    for id, r in pairs(registry) do                         -- (what you saw first, the table where you saw nothing)
        local rec = known[id]
        if not rec then
            known[id] = r
        else
            local placed = rec.map ~= nil
            known[id] = { t = rec.t or r.t, npc = rec.npc or r.npc, map = placed and rec.map or r.map,
                          x = placed and rec.x or r.x, y = placed and rec.y or r.y, near = not placed and r.near or nil,
                          line = rec.line, after = r.after }
        end
    end
    local offered = {}
    for _, q in ipairs(Q.Offered(d, known, lines)) do offered[q.id] = q end
    local ids = {}
    for id in pairs(known) do ids[#ids + 1] = id end
    for id in pairs(offered) do if not known[id] then ids[#ids + 1] = id end end
    table.sort(ids)
    for _, id in ipairs(ids) do
        if not seen[id] then
            seen[id] = true
            local rec, o = known[id] or {}, offered[id] or {}
            local offer = Q.offers[id]
            if offer and kept[id] == nil and ns.db and ns.db.dungeonQuests then   -- (offered you: where, kept)
                local count = 0
                for _ in pairs(kept) do count = count + 1 end
                if count < Q.KEPT then
                    ns.db.dungeonQuests[d.key] = kept
                    kept[id] = { npc = offer.npc, map = offer.map, x = offer.x, y = offer.y }
                    rec = kept[id]
                end
            elseif offer then
                rec = { npc = offer.npc or rec.npc, map = offer.map or rec.map, x = offer.x or rec.x,
                        y = offer.y or rec.y, t = rec.t }
            end
            local title = Q.Title(id) or rec.t or o.title or (registry[id] and registry[id].t) or L["Quest %d"]:format(id)
            if Q.Done(id) then
                local reg = registry[id] or {}
                local map = o.map or rec.map
                done[#done + 1] = { id = id, title = title, done = true, level = reg.level, to = reg.to,
                                    npc = rec.npc, map = map, x = o.x or rec.x, y = o.y or rec.y,
                                    near = not o.map and rec.near or nil, zone = not map and reg.zone or nil,
                                    inside = reg.inside and d or nil, item = reg.item and rec.npc == reg.npc or nil,
                                    at = rec.npc == reg.npc and reg.at or nil }
            elseif Q.InLog(id) then                         -- (of its chain, filed under another heading)
                local goals, ready, nextStep = Q.Progress(id)
                mine[#mine + 1] = { id = id, title = title, goals = goals, ready = ready, next = nextStep, mine = true,
                                    to = registry[id] and registry[id].to, level = registry[id] and registry[id].level }
            else
                local reg = registry[id] or {}
                local before = reg.after
                local after
                if before and not Q.Done(before) then
                    after = Q.Title(before) or (registry[before] and registry[before].t) or L["Quest %d"]:format(before)
                elseif not before and reg.needs then
                    after = reg.needs
                end
                local map = o.map or rec.map
                open[#open + 1] = { id = id, title = title, npc = rec.npc, map = map, x = o.x or rec.x,
                                    y = o.y or rec.y, near = not o.map and rec.near or nil, after = after,
                                    zone = not map and reg.zone or nil,
                                    inside = reg.inside and d or nil, item = reg.item and rec.npc == reg.npc or nil,
                                    min = reg.min, level = reg.level, at = rec.npc == reg.npc and reg.at or nil }
            end
        end
    end
    for _, q in ipairs(mine) do                             -- (yours: who gave it, and where)
        local rec, reg = known[q.id] or {}, registry[q.id] or {}
        q.npc, q.map, q.x, q.y = rec.npc or reg.npc, rec.map or reg.map, rec.x or reg.x, rec.y or reg.y
        q.near = rec.near
        q.zone = not q.map and reg.zone or nil
        q.inside = reg.inside and d or nil
        q.item = reg.item and q.npc == reg.npc or nil
        q.at = q.npc == reg.npc and reg.at or nil
    end
    Q.Found(open)
    Q.heard.asked = (Q.heard.asked or 0) + 1
    return { mine = mine, open = Q.Chains(open, mine, registry), done = done, registry = registry, d = d }
end

-- A quest of the table by its name, in any dungeon's list, offered to you (an earlier step known only by name)
function Q.Named(name)
    for _, d in ipairs(D.list) do
        for _, r in ipairs(D.QUESTS and D.QUESTS[d.key] or {}) do
            if r.name == name and Q.Fits(r) then return r, d end
        end
    end
end

-- The steps to a quest, the first one first: { { id, title, npc, map, zone, inside, item, done, here, inLog } }. The
-- table's chain behind it, and before that the quest it needs, when only its name is known (then who gives it is
-- found by that name, else unknown). A step before one you did or are on is done.
function Q.Steps(q, list)
    local registry = list and list.registry or {}
    local ids, id = {}, q.final or q.id
    while id and registry[id] and #ids < Q.CHAIN do
        table.insert(ids, 1, id)
        id = registry[id].after
    end
    if #ids == 0 then ids = { q.final or q.id } end
    local steps = {}
    local first = registry[ids[1]]
    if first and first.needs and not first.after then
        local r, d = Q.Named(first.needs)
        if r then
            local x, y = Share(r.x), Share(r.y)
            local map = x and y and Num(r.map) or nil
            steps[1] = WhereMet({ id = Num(r.id), title = r.name, npc = Text(r.from), map = map, x = map and x,
                         y = map and y, zone = not map and (Num(r.zone) or Num(r.map)) or nil,
                         inside = r.inside and d or nil, item = r.item == true or nil, at = Text(r.at) }, Num(r.id))
        else
            steps[1] = { title = first.needs }
        end
    end
    for _, sid in ipairs(ids) do
        local r = registry[sid] or {}
        steps[#steps + 1] = { id = sid, title = Q.Title(sid) or r.t or (sid == q.id and q.title)
                                  or L["Quest %d"]:format(sid),
                              npc = r.npc, map = r.map, x = r.x, y = r.y, zone = r.zone,
                              inside = r.inside and list.d or nil, item = r.item, at = r.at, near = r.near }
    end
    if #steps == 1 and not first then                        -- (not in the table: what the quest itself says)
        local s = steps[1]
        s.title, s.npc, s.map, s.zone, s.inside, s.item = q.title, q.npc, q.map, q.zone, q.inside, q.item
        s.x, s.y, s.near, s.at = q.x, q.y, q.near, q.at
    end
    local past = false
    for i = #steps, 1, -1 do
        local s = steps[i]
        s.inLog = s.id and Q.InLog(s.id) and true or nil
        s.done = past or (s.id and Q.Done(s.id)) or nil
        if s.done or s.inLog then past = true end
    end
    for _, s in ipairs(steps) do
        if not s.done then s.here = true; break end
    end
    return steps
end

-- Where the game's map shows a quest to take (its "!") in a zone: x, y; nil when it shows none there (not yours to
-- take yet, or not a quest the game puts on its map). Each zone's offers are asked for once, read once per drawing.
function Q.Spot(id, zone, seen)
    local C = _G.C_QuestLine
    zone = Num(zone)
    if not (id and zone and type(C) == "table") then return nil end
    local list = seen and seen[zone]
    if list == nil then
        if not Q.asked[zone] then
            Q.asked[zone] = true
            Call(C.RequestQuestLinesForMap, zone)
        end
        local ok, got = Call(C.GetAvailableQuestLines, zone)
        list = ok and type(got) == "table" and got or false
        if seen then seen[zone] = list end
    end
    for _, o in ipairs(list or {}) do
        if type(o) == "table" and Num(o.questID) == id then
            local x, y = Share(o.x), Share(o.y)
            if x and y then return x, y end
        end
    end
end

-- The quests to take whose giver stands somewhere not known: placed where the game's map shows them, when it does
-- (the giver's own "!" wins over the table's part of the zone)
function Q.Found(open)
    local seen = {}
    for _, q in ipairs(open) do
        if not (q.item or q.inside) and (q.near or not (q.map and q.x and q.y)) then
            local zone = q.zone or q.map
            local x, y = Q.Spot(q.id, zone, seen)
            if x then
                q.map, q.x, q.y, q.zone, q.near, q.game = Num(zone), x, y, nil, nil, true
                Q.found[q.id] = true
            end
        end
    end
end

-- The table's chains: a quest that ends a chain of the table (no quest of it comes after it) and is not reached yet
-- is shown once, by its own name and level, with the step you are at: "Starts with A (1 of 4)", "Next: B (2 of 4)",
-- or the step that is in your log. The steps themselves are not listed besides. The entry is marked and shown on the
-- map where that step starts (its id is the step's).
Q.CHAIN = 30                                            -- steps followed back, at most (a loop in the table stops)
function Q.Chains(open, mine, registry)
    local byId, inLog, followed = {}, {}, {}
    for _, q in ipairs(open) do byId[q.id] = q end
    for _, q in ipairs(mine) do inLog[q.id] = true end
    for _, r in pairs(registry) do
        if r.after and registry[r.after] then followed[r.after] = true end
    end
    local hidden, swap = {}, {}
    for _, q in ipairs(open) do
        local reg = registry[q.id]
        if reg and reg.after and registry[reg.after] and not followed[q.id] then
            local steps, id = {}, q.id
            while id and registry[id] and #steps < Q.CHAIN do
                table.insert(steps, 1, id)
                id = registry[id].after
            end
            local at
            for i, sid in ipairs(steps) do
                if not Q.Done(sid) then at = i; break end
            end
            if at and at < #steps then
                local sid = steps[at]
                local step = byId[sid]
                local entry = { id = sid, final = q.id, title = q.title, level = q.level,
                                chain = { step = at, of = #steps } }
                if inLog[sid] then
                    entry.chain.title, entry.chain.inLog = Q.Title(sid) or registry[sid].t, true
                elseif step then
                    for k, v in pairs(step) do
                        if entry[k] == nil and k ~= "level" then entry[k] = v end
                    end
                    entry.chain.title = step.title
                    hidden[sid] = true
                end
                for i = at + 1, #steps - 1 do hidden[steps[i]] = true end
                swap[q.id] = entry
            end
        end
    end
    local out = {}
    for _, q in ipairs(open) do
        if swap[q.id] then out[#out + 1] = swap[q.id]
        elseif not hidden[q.id] then out[#out + 1] = q end
    end
    return out
end

-- The quests a press of RB goes through, in the order of the log: yours, then the ones to take whose giver's zone is
-- known (shown on its map)
function Q.Showable(list)
    local out = {}
    for _, q in ipairs(list.mine) do out[#out + 1] = q end
    for _, q in ipairs(list.open) do
        if not (q.chain and q.chain.inLog) and ((q.map and q.x and q.y) or q.zone) then out[#out + 1] = q end
    end
    return out
end

-- Who to go to for a quest, and where: the quest's own giver; a chain whose step is in your log has none of its own,
-- so the giver of the step you are on
function Q.Giver(q, list)
    if q.npc or q.map or q.zone or q.inside then return q end
    for _, s in ipairs(Q.Steps(q, list)) do
        if s.here then
            return { id = s.id or q.id, title = s.title, npc = s.npc, map = s.map, x = s.x, y = s.y, near = s.near,
                     zone = s.zone, inside = s.inside, item = s.item, at = s.at }
        end
    end
    return q
end

-- A quest's title as the log shows it: its level first when the table knows it, "[22] The New Plague"
function Q.Label(q)
    if q.level then return L["[%d] %s"]:format(q.level, q.title) end
    return q.title
end

-- Where a quest not taken yet starts, in words: "From Name, Zone" / "Starts in Zone"; the first step of a chain:
-- "Speak with Name in Zone to start the chain"
function Q.Where(q, start)
    if q.item and q.npc then return L["Starts from an item: %s"]:format(q.npc) end
    if q.inside then                                    -- (the giver is in the dungeon: said so, never read as a
        local place = M.Name(q.inside)                  -- town, and no zone outside named)
        if q.at then place = q.at .. ", " .. place end
        if q.npc then return L["From %s, inside %s"]:format(q.npc, place) end
        return L["Starts inside %s"]:format(place)
    end
    local zone = (q.map and M.MapName(q.map)) or (q.zone and M.MapName(q.zone))
    if q.at then zone = zone and (q.at .. ", " .. zone) or q.at end     -- (the part of it, where known)
    if start and q.npc and zone then return L["Speak with %s in %s to start the chain"]:format(q.npc, zone) end
    if start and q.npc then return L["Speak with %s to start the chain"]:format(q.npc) end
    if q.npc and zone then return L["From %s, %s"]:format(q.npc, zone) end
    if q.npc then return L["From %s"]:format(q.npc) end
    if zone then return L["Starts in %s"]:format(zone) end
    return L["Where it starts is not known yet"]
end

-- Marked on the game's own map: yours through its quest tracking, one to take with its waypoint where it starts
function Q.Mark(q)
    if q.mine then
        local ok = Call(C_SuperTrack and C_SuperTrack.SetSuperTrackedQuestID, q.id)
        Q.marked = ok and q.id or Q.marked
        return ok
    end
    if q.inside or not (q.map and q.x and q.y) then return false end   -- (inside: no waypoint out in the world)
    local P = _G.UiMapPoint
    local okC, can = Call(C_Map and C_Map.CanSetUserWaypointOnMap, q.map)
    if not (type(P) == "table" and type(P.CreateFromCoordinates) == "function" and okC and ns.Yes(can)) then
        return false
    end
    local okP, point = Call(P.CreateFromCoordinates, q.map, q.x, q.y)
    if not (okP and point and Call(C_Map.SetUserWaypoint, point)) then return false end
    Call(C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    Q.marked = q.id
    return true
end

-- Is the game's waypoint the one on this giver? (Read back from the game, so one set before a reload counts.) False
-- where the game gives no way to clear it.
function Q.Pinned(q)
    if not (q and q.map and q.x and q.y) or type(C_Map and C_Map.ClearUserWaypoint) ~= "function" then return false end
    local ok, point = Call(C_Map.GetUserWaypoint)
    local at = ok and type(point) == "table" and point.position
    if type(at) ~= "table" then return false end
    local x, y = Num(at.x), Num(at.y)
    return (x and y and Num(point.uiMapID) == q.map and math.abs(x - q.x) < 0.002 and math.abs(y - q.y) < 0.002)
        or false
end

-- The waypoint taken off the map again
function Q.Unpin()
    if not Call(C_Map and C_Map.ClearUserWaypoint) then return false end
    Call(C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint, false)
    Q.marked = nil
    return true
end

-- The quests that can be marked, in the order the log shows them
function Q.Markable(list)
    local out = {}
    for _, q in ipairs(list.mine) do out[#out + 1] = q end
    for _, q in ipairs(list.open) do
        if q.map and q.x and q.y then out[#out + 1] = q end
    end
    return out
end

---------------------------------------------------------------------------
-- What you saw: who offered a quest and where
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
Q.events = events

-- Is the one you are talking to a player? (A quest they share with you, or one from your own bags: no giver there)
local function FromAPlayer()
    local ok, player = Call(UnitIsPlayer, "npc")
    return ok and ns.Yes(player)
end

function Q.Offer()
    if FromAPlayer() then return end
    local okI, id = Call(GetQuestID)
    id = okI and Num(id)
    if not id or id == 0 then return end
    local okN, npc = Call(UnitName, "npc")
    local map, x, y = M.Spot()
    Q.offers[id] = { npc = okN and Text(npc) or nil, map = map, x = x, y = y }
    Q.heard.offers = (Q.heard.offers or 0) + 1
end

-- Does the table have them giving a dungeon quest, or taking one back?
local function InTable(name)
    for _, list in pairs(D.QUESTS or {}) do
        for _, r in ipairs(list) do
            if (r.from == name and not r.item) or r.to == name then return true end
        end
    end
    return false
end

local function Row(id)
    for _, list in pairs(D.QUESTS or {}) do
        for _, r in ipairs(list) do
            if r.id == id then return r end
        end
    end
end

-- Talking to someone (their quest window, or their gossip): when the table has them giving or taking a dungeon quest,
-- where you stand is where they are. Kept by their name; a quest offered by someone the table does not name for it
-- (the game in another language, or Forever moved it) is kept by its number. Nothing inside a dungeon, or where the
-- game keeps your position from addons (M.Spot).
function Q.Meet(event)
    if FromAPlayer() then return false end
    local okN, name = Call(UnitName, "npc")
    name = okN and Text(name)
    if not name then return false end
    local keys = {}
    if InTable(name) then keys[1] = name end
    if event == "QUEST_DETAIL" then
        local okI, id = Call(GetQuestID)
        id = okI and Num(id)
        local r = id and Row(id)
        if r and not (r.item or r.inside) and r.from ~= name then keys[#keys + 1] = id end
    end
    local all = ns.db and ns.db.dungeonGivers
    if #keys == 0 or type(all) ~= "table" then return false end
    local map, x, y = M.Spot()
    if not map then return false end
    local okP, part = Call(GetSubZoneText)
    for _, key in ipairs(keys) do
        all[key] = { map = map, x = x, y = y, at = okP and Text(part) or nil,
                     npc = type(key) == "number" and name or nil }
    end
    Q.heard.met = (Q.heard.met or 0) + 1
    if M.Shown() then M.Later() end
    return true
end

Q.TALK = { QUEST_DETAIL = true, QUEST_GREETING = true, GOSSIP_SHOW = true, QUEST_COMPLETE = true }

events:SetScript("OnEvent", ns.Protect(function(_, event)
    if Q.TALK[event] then
        if event == "QUEST_DETAIL" then Q.Offer() end
        Q.Meet(event)
    elseif event == "QUEST_ACCEPTED" or event == "QUEST_LOG_UPDATE" or event == "QUEST_DATA_LOAD_RESULT"
            or event == "QUESTLINE_UPDATE" then
        if event == "QUEST_ACCEPTED" then Q.Learn() end
        if M.Shown() and (M.LogShown() or M.mode == "giver") then M.Later() end
    end
end))

function Q.Listen(on)
    if on then
        for _, e in ipairs({ "QUEST_DETAIL", "QUEST_GREETING", "GOSSIP_SHOW", "QUEST_COMPLETE", "QUEST_ACCEPTED",
                             "QUEST_LOG_UPDATE", "QUEST_DATA_LOAD_RESULT", "QUESTLINE_UPDATE" }) do
            pcall(events.RegisterEvent, events, e)
        end
    else
        events:UnregisterAllEvents()
    end
end

function Q.Report()
    local parts = {}
    for key, list in pairs(ns.db and ns.db.dungeonQuests or {}) do
        local n, lines, placed = 0, {}, 0
        for _, rec in pairs(list) do
            n = n + 1
            if rec.line then lines[rec.line] = true end
            if rec.map then placed = placed + 1 end
        end
        local nl = 0
        for _ in pairs(lines) do nl = nl + 1 end
        parts[#parts + 1] = ("%s %d (chains %d, places %d)"):format(key, n, nl, placed)
    end
    table.sort(parts)
    local found = 0
    for _ in pairs(Q.found) do found = found + 1 end
    local met = 0
    for _ in pairs(ns.db and ns.db.dungeonGivers or {}) do met = met + 1 end
    return ("dungeon quests kept: %s; offers seen %d, logs drawn %d, givers found on the game's map %d, marked %s; givers met %d (%d this time)"):format(
        #parts > 0 and table.concat(parts, ", ") or "none", Q.heard.offers or 0, Q.heard.asked or 0, found,
        tostring(Q.marked), met, Q.heard.met or 0)
end

if M.running then Q.Listen(true) end                    -- (the module already running when this file loaded)

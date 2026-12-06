-- Flyover.lua
-- On a flight, now and then a thought about the zone passing below, on the commentary's card: something seen from
-- the air, something heard rising from it, the news people pass around about what goes on there, or your own time
-- there. News can follow what you did: a line for before you finished a zone's work, another for after. Memories
-- come only of what you did (a quest you handed in, as many jobs there, a visit on foot).
-- The lines are in Flyover_Eastern.lua and Flyover_Kalimdor.lua, by map number (written by docs/narrative/WRITING.md).
--
-- When: crossing into a zone on a flight, after F.SETTLE seconds over it (the zone you took off from after
-- F.SETTLE_FROM), a thought F.CHANCE of the time; at most F.MOST a flight, F.APART apart. Never while a tale is on
-- the stage or the card is in use, and only calm (a fight S.CALM_FOR behind you), as every thought.
local ns = ControllerCamHUD.ns
local S = ns.Stories
local N = ns.Narrative
local F = { zones = {} }
S.Over = F

F.CHANCE = 0.5                   -- into a zone on a flight: a thought about it this often
F.SETTLE = 8                     -- over it this long first (a border only clipped is not a zone flown over)
F.SETTLE_FROM = 45               -- the zone the flight took off from: this long (you were only just down there)
F.APART = 150                    -- thoughts of the land below at least this far apart
F.MOST = 2                       -- and at most this many a flight
F.WEIGHT = { memory = 3, news = 3, seen = 2, heard = 1 }   -- which kind first, as a draw (one that has none: the next)

local Num, Try = N.Num, N.Try
local function Str(v) v = ns.Plain(v); return (type(v) == "string" and v ~= "") and v or nil end
local function Roll() return (S.random or math.random)() end
local function Since(at) return at and (GetTime() - at) or math.huge end

-- A file of lines: { [map number] = { seen = { lines }, heard = { lines }, news = { lines }, memory = { lines } } }.
-- A line is its text, or { text, side =, before = quest title, after = quest title, quest = quest title, jobs = n,
-- been = true } (Flyover_*.lua says what each means)
function S.Flyover(continent, zones)
    if type(zones) ~= "table" then return end
    for map, z in pairs(zones) do
        if type(map) == "number" and type(z) == "table" then F.zones[map] = z end
    end
end

---------------------------------------------------------------------------
-- What you did there, as the commentary remembers it (Commentary.lua)
---------------------------------------------------------------------------
local function Mine()
    local C = ns.Commentary
    return C and C.Mine and C.Mine() or {}
end

-- A quest handed in, by its title
function F.Did(title)
    local titles = Mine().titles
    return type(titles) == "table" and titles[title] ~= nil
end

-- Jobs done in a zone (by its name)
function F.Jobs(zone)
    local quests = Mine().quests
    return type(quests) == "table" and tonumber(quests[zone]) or 0
end

-- Walked there before (a visit on foot, or a job done there)
function F.Been(zone)
    local visits = Mine().visits
    return (type(visits) == "table" and visits[zone] ~= nil) or F.Jobs(zone) > 0
end

-- Whether a line may be thought here, by you, now
function F.Fits(line, zone)
    if type(line) == "string" then return true end
    if type(line) ~= "table" or type(line[1]) ~= "string" then return false end
    if line.side and line.side ~= Str(Try(UnitFactionGroup, "player")) then return false end
    if line.before and F.Did(line.before) then return false end
    if line.after and not F.Did(line.after) then return false end
    if line.quest and not F.Did(line.quest) then return false end
    if line.jobs and F.Jobs(zone) < (tonumber(line.jobs) or 0) then return false end
    if line.been and not F.Been(zone) then return false end
    return true
end

-- The kinds in the order to try: drawn by F.WEIGHT
local function Order()
    local left, out = {}, {}
    for kind, w in pairs(F.WEIGHT) do left[#left + 1] = { kind, w } end
    table.sort(left, function(a, b) return a[1] < b[1] end)            -- (the same draw for the same roll)
    while #left > 0 do
        local all = 0
        for _, k in ipairs(left) do all = all + k[2] end
        local r, pick = Roll() * all, #left
        for i, k in ipairs(left) do
            r = r - k[2]
            if r < 0 then pick = i; break end
        end
        out[#out + 1] = table.remove(left, pick)[1]
    end
    return out
end

-- A thought about the zone below: the line, what to call once it is shown (remembered then), and its kind; or nil.
-- Of a kind, a line not had yet; all had, they rest (S.AGAIN) and come round again.
function F.Line(map, zone)
    local z = map and F.zones[map]
    if type(z) ~= "table" then return nil end
    local mine = S.Mine()
    for _, kind in ipairs(Order()) do
        local pool = z[kind]
        if type(pool) == "table" then
            local key = "fly:" .. map .. ":" .. kind
            local seen = mine.seen[key]
            if not seen then seen = {}; mine.seen[key] = seen end
            local left, fits = {}, 0
            for i, line in ipairs(pool) do
                if F.Fits(line, zone) then
                    fits = fits + 1
                    if not seen[i] then left[#left + 1] = i end
                end
            end
            if #left == 0 and fits > 0 then                              -- all had that fit: resting, or rested
                local now = time and time() or 0
                if not mine.done[key] then mine.done[key] = now
                elseif now - mine.done[key] >= S.AGAIN then
                    mine.seen[key], mine.done[key] = {}, nil
                    return F.Line(map, zone)
                end
            end
            if #left > 0 then
                local i = left[math.min(#left, math.floor(Roll() * #left) + 1)]
                local line = pool[i]
                return type(line) == "table" and line[1] or line, function() S.Mine().seen[key][i] = true end, kind
            end
        end
    end
    return nil
end

-- Think it now, on the card: whether it was
function F.Say(map, zone)
    local C = ns.Commentary
    if not (C and C.On()) then return false end
    local line, heard, kind = F.Line(map, zone)
    if not line then return false end
    if not C.Say({ thought = line, rank = C.RANK.ROAD }) then return false end
    heard()
    F.last = ("%s over %s (%s)"):format(kind, tostring(zone or map), tostring(map))
    F.lastAt = GetTime()
    F.said = (F.said or 0) + 1
    ns.Note("flyover: %s", F.last)
    return true
end

-- Each second of a flight (S.Step), when nothing else is said or told: did = the flight's own notes
function F.Step(now, did)
    local map, zone = S.Where()
    if not map then return false end
    if did.overMap ~= map then
        did.from = did.from == nil and map or did.from         -- (the first zone of the flight: where it took off)
        did.overMap, did.overAt, did.overRolled = map, now, false
    end
    if did.overRolled then return false end
    local settle = (map == did.from) and F.SETTLE_FROM or F.SETTLE
    if now - did.overAt < settle then return false end
    if (did.over or 0) >= F.MOST or Since(F.lastAt) < F.APART then return false end
    did.overRolled = true                                     -- (one roll a zone)
    if not F.zones[map] or Roll() >= F.CHANCE then return false end
    if not F.Say(map, zone) then return false end
    did.over = (did.over or 0) + 1
    return true
end

function F.Describe()
    local n = 0
    for _ in pairs(F.zones) do n = n + 1 end
    local map = S.Where()
    return ("flyover: %d zones with lines (here %s); said %d%s"):format(n, F.zones[map or false] and "has some" or "has none",
        F.said or 0, F.last and ("; last: " .. F.last) or "")
end

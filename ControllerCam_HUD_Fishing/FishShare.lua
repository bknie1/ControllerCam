-- ControllerCam HUD: your guild's fishing board (the fish journal's Guild page).
-- On unless you leave it (its option; once left, A on that page joins again): left, nothing of your catches is
-- sent and nothing of your guildmates' is read. Joined, your best catches go to your guild, and your guildmates' come to
-- you, by the HUD's quiet messages (Comm.lua), never to anyone outside the guild:
--   * a catch is sent when it is your heaviest of its kind at that water this week, or your best rated (its
--     stars, FishLog.lua: Size, Fight, Condition and Markings, twelve at most);
--   * what you land waits and goes in one message, at most once in S.GUILD_EVERY seconds, so the guild chat is
--     never crowded.
-- Every HUD keeps what it heard (with the HUD's settings, for the account). That is how the board lasts without a
-- server: opening the Guild page (now and then) and each login (late) ask the guild what it knows of this week and
-- of the water you stand at; the HUDs that know answer with the best they hold, after a random moment, leaving out
-- what someone else has said already (Comm.AnswerLater). A guildmate who was away hears it all again that way.
-- Two boards: this week's (Monday to Sunday: the heaviest of each kind anywhere, and the best rated), and each
-- water's, kept for good (the three heaviest of each kind, one a guildmate, and the best rated).
-- Honesty: the game says who sent a message, but what it says is only that player's HUD's word, and anyone can
-- change their own HUD. So the page says each catch is as their HUD says; a catch heard from its angler replaces a
-- copy passed on by someone else; a weight no fish of that kind can have (with the heaviest lure and a full meter)
-- or a star count past three is not taken; and players on your ignore list are not heard. Nothing is won but a
-- place on a board.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local S = { rejected = 0, heard = 0, shared = 0, answered = 0, said = {} }
ns.FishShare = S

S.GAME, S.VERSION = "fish", 1
S.KEEP_WEEKS = 2        -- every record of this week and the last is kept; older ones only while among a water's best
S.TOP = 3               -- a water's board: the three heaviest of each kind, one a guildmate
S.MOST = 2000           -- records kept at most (the oldest go first)
S.ANSWER = 12           -- records in one answer at most
S.LINES = 14            -- kinds shown on a board at most
S.GUILD_EVERY = 180     -- your bests go to the guild gathered, at most this often (seconds)
S.ASK_EVERY = 600       -- the boards are asked for at most this often
S.ASK_LOGIN = 90        -- and once a session, this long after logging in
S.MAX_SIZE = 3.5        -- the heaviest a fish can be against the usual for its kind (heaviest lure, full meter: 3.4)
S.MIN_SIZE = 0.5        -- and the lightest
S.UNKNOWN_MAX = 80      -- a fish whose name this client does not know yet: at most this many pounds
S.DAYS_BACK = 400       -- a catch older than this many days is not taken
S.REMARK = 60           -- a guildmate's record at your water is said at most once in this many seconds

local function Now() return GetTime and GetTime() or 0 end
local function Me() return ns.Comm and ns.Comm.Me() end
local GOLD, GREY = "|cffffd24d", "|cff9aa3b5"

-- Joined (the option), and able to talk to the guild now
function S.Joined() return ns.db ~= nil and ns.db.guildFish ~= false end
function S.On()
    return S.Joined() and ns.db.comm ~= false and ns.Comm ~= nil and ns.Comm.InGuild()
end

function S.Join(on)
    local def
    for _, d in ipairs(ns.settings) do if d.key == "guildFish" then def = d end end
    if def then ns.Set(def, on and true or false) else ns.db.guildFish = on and true or false end
    if on then S.Ask(true) end
    if ns.FishJournal then ns.FishJournal:Refresh() end
end

-- Days since 1970, by your clock; weeks start on Monday (day 0 was a Thursday)
function S.Today() return math.floor((time and time() or 0) / 86400) end
function S.Week(day) return math.floor((day + 3) / 7) end

---------------------------------------------------------------------------
-- The records
---------------------------------------------------------------------------
-- One record: kind ("w" the heaviest, "r" the best rated), who caught it, the fish (item id), its weight in tenths
-- of a pound, its stars ("2131": Size, Fight, Condition, Markings), the water (the game's map number), the day,
-- via: who passed it on (nil when it came from its angler, or is yours), and wild: caught on a HUD older than the
-- newest known then (Update.lua; known only first-hand), marked and ranked after the rest
ns.RegisterSaved("fishShare", function(old)
    local keep = { recs = {}, zones = {} }
    if type(old) ~= "table" then return keep end
    for key, r in pairs(type(old.recs) == "table" and old.recs or {}) do
        if type(key) == "string" and type(r) == "table" and type(r.who) == "string" and (r.kind == "w" or r.kind == "r")
            and tonumber(r.id) and tonumber(r.w) and type(r.s) == "string" and r.s:match("^[123][123][123][123]$")
            and tonumber(r.map) and tonumber(r.d) then
            keep.recs[key] = { kind = r.kind, who = r.who, id = tonumber(r.id), w = tonumber(r.w), s = r.s,
                map = tonumber(r.map), d = tonumber(r.d), via = type(r.via) == "string" and r.via or nil,
                wild = r.wild == true or nil }
        end
    end
    for map, name in pairs(type(old.zones) == "table" and old.zones or {}) do
        if tonumber(map) and type(name) == "string" then keep.zones[tonumber(map)] = name end
    end
    return keep
end)

function S.Saved()
    if type(ns.db.fishShare) ~= "table" then ns.db.fishShare = { recs = {}, zones = {} } end
    return ns.db.fishShare
end

function S.Key(r) return table.concat({ r.kind, r.who, r.id, r.map, S.Week(r.d) }, "|") end

function S.StarSum(s)
    local n = 0
    for i = 1, #s do n = n + (tonumber(s:sub(i, i)) or 0) end
    return n
end

function S.StarText(stars)
    local out = {}
    for _, k in ipairs(ns.FishLog.QUALITIES) do out[#out + 1] = ns.Clamp(tonumber(stars and stars[k]) or 1, 1, 3) end
    return table.concat(out)
end

-- Is this one better than that one of the same kind? (heavier; or rated higher, the heavier when equal)
local function Better(r, than)
    if r.kind == "r" then
        local a, b = S.StarSum(r.s), S.StarSum(than.s)
        if a ~= b then return a > b end
    end
    return r.w > than.w
end

-- Records kept from before names were whole are under a first name alone. A record under the whole name takes over
-- the one under its first name (the same angler), keeping the better of the two
local function TakeOver(r)
    local recs = S.Saved().recs
    local first = ns.Comm and ns.Comm.First(r.who)
    if not first or first == r.who then return end
    local bare = { kind = r.kind, who = first, id = r.id, map = r.map, d = r.d }
    local old = recs[S.Key(bare)]
    if not old then return end
    recs[S.Key(bare)] = nil
    old.who = r.who
    local key = S.Key(old)
    if not recs[key] or Better(old, recs[key]) then recs[key] = old end
end

-- Your own records from then, to your whole name (done once your whole name is known)
function S.Mend()
    local me = Me()
    if not (me and ns.db and me:find(" ", 1, true)) or S.mended == me then return end
    S.mended = me
    local first, mine = ns.Comm.First(me), {}
    local recs = S.Saved().recs
    for _, r in pairs(recs) do
        if r.who == first then mine[#mine + 1] = r end
    end
    for _, r in ipairs(mine) do
        TakeOver({ kind = r.kind, who = me, id = r.id, map = r.map, d = r.d })
        r.via = nil
    end
end

-- Keep a record. A catch from its angler replaces a copy passed on; a copy never replaces what came first-hand.
-- True when it was news.
function S.Put(r)
    local recs = S.Saved().recs
    TakeOver(r)
    local key = S.Key(r)
    local had = recs[key]
    if had then
        if had.via and not r.via then
            if had.w == r.w and had.s == r.s then had.via = nil; return false end      -- (the same catch: now first-hand)
        elseif r.via and not had.via then return false
        elseif not Better(r, had) then return false end
    end
    recs[key] = r
    S.puts = (S.puts or 0) + 1
    if S.puts % 50 == 0 then S.Prune() end
    return true
end

-- What a board holds: for each kind, the heaviest (one a guildmate, best first) and the best rated
function S.Leaders(map, week)
    local best = {}                                     -- id -> { heavy = { who -> r }, rated = r }
    for _, r in pairs(S.Saved().recs) do
        if (not map or r.map == map) and (not week or S.Week(r.d) == week) then
            local b = best[r.id] or { heavy = {} }
            best[r.id] = b
            if r.kind == "w" then
                local mine = b.heavy[r.who]
                if not mine or (mine.wild and not r.wild) or (not mine.wild == not r.wild and r.w > mine.w) then
                    b.heavy[r.who] = r
                end
            elseif not b.rated or (b.rated.wild and not r.wild) or (not b.rated.wild == not r.wild and Better(r, b.rated)) then
                b.rated = r
            end
        end
    end
    local out = {}
    for id, b in pairs(best) do
        local heavy = {}
        for _, r in pairs(b.heavy) do heavy[#heavy + 1] = r end
        table.sort(heavy, function(x, y)
            if not x.wild ~= not y.wild then return not x.wild end                 -- (Wild catches after)
            if x.w ~= y.w then return x.w > y.w end
            return x.who < y.who
        end)
        out[id] = { heavy = heavy, rated = b.rated }
    end
    return out
end

-- The heaviest of a kind heard of at a water (any week)
function S.Heaviest(id, map)
    local b = S.Leaders(map)[id]
    return b and b.heavy[1]
end

-- Old records go, unless still among a water's best; then the oldest, past S.MOST
function S.Prune()
    local saved = S.Saved()
    local week = S.Week(S.Today())
    local keep, maps = {}, {}
    for _, r in pairs(saved.recs) do maps[r.map] = true end
    for map in pairs(maps) do
        for _, b in pairs(S.Leaders(map)) do
            for i = 1, math.min(S.TOP, #b.heavy) do keep[b.heavy[i]] = true end
            if b.rated then keep[b.rated] = true end
        end
    end
    local list = {}
    for key, r in pairs(saved.recs) do
        if week - S.Week(r.d) >= S.KEEP_WEEKS and not keep[r] then saved.recs[key] = nil
        else list[#list + 1] = { key = key, d = r.d } end
    end
    if #list > S.MOST then
        table.sort(list, function(a, b) if a.d ~= b.d then return a.d < b.d end return a.key < b.key end)
        for i = 1, #list - S.MOST do saved.recs[list[i].key] = nil end
    end
end

---------------------------------------------------------------------------
-- Names and what is possible
---------------------------------------------------------------------------
function S.FishName(id)
    local e = ns.FishLog.Log().fish[id]
    if e and e.name then return e.name end
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if get then
        local ok, name = pcall(get, id)
        if ok and type(name) == "string" and not ns.IsSecret(name) then return name end
    end
end

function S.WaterName(map)
    local name = S.Saved().zones[map]
    if name then return name end
    if C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, map)
        if ok and type(info) == "table" and type(info.name) == "string" and not ns.IsSecret(info.name) then return info.name end
    end
    return ("#%d"):format(map)
end

-- Could a catch like this be landed? (the weights are the HUD's own, FishLog.lua: J.Weigh)
function S.Plausible(r)
    if not (r.id and r.id > 0 and r.map and r.map > 0 and r.w and r.w > 0 and r.d) then return false end
    if not r.s:match("^[123][123][123][123]$") then return false end
    local today = S.Today()
    if r.d > today + 1 or r.d < today - S.DAYS_BACK then return false end
    local lb = r.w / 10
    local name = S.FishName(r.id)
    if not name then return lb <= S.UNKNOWN_MAX end
    if not ns.FishLog.IsFish(r.id, 1) then return false end
    local base, said = ns.FishLog.Base(r.id, name)
    if said then return lb >= base and lb < base + 1 end
    return lb >= math.min(0.1, base) and lb >= base * S.MIN_SIZE - 0.1 and lb <= base * S.MAX_SIZE
end

---------------------------------------------------------------------------
-- On the wire (topic "fish"): "c" and catches, "`" between them, each "w6291,42,2131,1411,20430" (kind and fish,
-- tenths of a pound, stars, water, day) and ",Remy" when it is passed on for its angler; "a" and what is asked:
-- "w<week>" this week's board, "z<map>" a water's
---------------------------------------------------------------------------
function S.Encode(r, relay)
    local text = ("%s%d,%d,%s,%d,%d"):format(r.kind, r.id, r.w, r.s, r.map, r.d)
    if relay then text = text .. "," .. ns.Comm.Clean(r.who):gsub(",", "") end
    return text
end

function S.Decode(text)
    local kind, id, w, s, map, d, who = text:match("^([wr])(%d+),(%d+),(%d+),(%d+),(%d+),?(.*)$")
    if not kind then return nil end
    return { kind = kind, id = tonumber(id), w = tonumber(w), s = s, map = tonumber(map), d = tonumber(d),
             who = who ~= "" and who or nil }
end

---------------------------------------------------------------------------
-- Your catch (FishLog.lua: J:Catch)
---------------------------------------------------------------------------
function S.Landed(id, name, weight, stars, map, water)
    if not (weight and stars and map) then return end
    S.Mend()
    local me = Me()
    if not me then return end
    if water and water ~= "" then S.Saved().zones[map] = water end
    local before = S.Heaviest(id, map)
    local base = { who = me, id = id, w = math.floor(weight * 10 + 0.5), s = S.StarText(stars), map = map, d = S.Today(),
                   wild = ns.Update and ns.Update.WildFrom("you") or nil }
    local news = {}
    for _, kind in ipairs({ "w", "r" }) do
        local r = { kind = kind }
        for k, v in pairs(base) do r[k] = v end
        if S.Put(r) then news[#news + 1] = r end       -- (kept even before you join: your own bests)
    end
    if not S.On() then return end
    for _, r in ipairs(news) do ns.Comm.Gather(S.GAME, "c", S.Key(r), S.Encode(r), S.GUILD_EVERY) end
    S.shared = S.shared + #news
    if before and before.who ~= me and base.w > before.w then          -- the water's record was a guildmate's
        ns.Say(L["The heaviest %s your guild has heard of in %s is yours now: %s (%s's was %s)."]:format(
            name or S.FishName(id) or "?", S.WaterName(map), ns.FishLog.Pounds(base.w / 10), before.who,
            ns.FishLog.Pounds(before.w / 10)))
    end
end

---------------------------------------------------------------------------
-- What is heard
---------------------------------------------------------------------------
function S.Heard(text, sender)
    S.Mend()
    local me = Me()
    for _, piece in ipairs(ns.Comm.Pieces(text)) do
        local r = S.Decode(piece)
        if r then
            if r.who then r.via = sender else r.who = sender end
            if not r.via then r.wild = ns.Update and ns.Update.WildFrom(sender) or nil end
            ns.Comm.Said(S.GAME, S.Key(r))                      -- (said already: an answer leaves it out)
            if r.who == me or (r.via and ns.Comm.Ignored(r.who)) then
                -- (ours, passed back; or an ignored player's, passed on)
            elseif not S.Plausible(r) then
                S.rejected = S.rejected + 1
                ns.Note("fish share: not taken from %s: %s", sender, piece)
            else
                S.heard = S.heard + 1
                local first = r.kind == "w" and not r.via
                local before = first and S.Heaviest(r.id, r.map)
                if S.Put(r) and first then S.Remark(r, before) end
            end
        end
    end
    if ns.FishJournal then ns.FishJournal:Refresh() end
end

-- A guildmate landed the heaviest of a kind heard of at the water you are fishing now
function S.Remark(r, before)
    if not (ns.Fishing and ns.Fishing.active) then return end
    if before and r.w <= before.w then return end
    local _, map = ns.FishLog.Where()
    if map ~= r.map or Now() - (S.said[r.who] or -1e9) < S.REMARK then return end
    S.said[r.who] = Now()
    ns.Say(L["%s landed %s, %s: the heaviest your guild has heard of here."]:format(r.who, S.FishName(r.id) or "?",
        ns.FishLog.Pounds(r.w / 10)))
end

-- What to answer when asked: the best of a scope, the most remarkable first
function S.Answer(scope)
    local week = tonumber(scope:match("^w(%d+)$"))
    local map = tonumber(scope:match("^z(%d+)$"))
    if not (week or map) then return {} end
    local out = {}
    for _, b in pairs(S.Leaders(map, week)) do
        for i = 1, math.min(week and 1 or S.TOP, #b.heavy) do out[#out + 1] = b.heavy[i] end
        if b.rated then out[#out + 1] = b.rated end
    end
    local function Worth(r)
        local name = S.FishName(r.id)
        local base = name and ns.FishLog.Base(r.id, name) or 1
        return r.kind == "r" and S.StarSum(r.s) / 4 or (r.w / 10) / base
    end
    table.sort(out, function(a, b)
        local x, y = Worth(a), Worth(b)
        if x ~= y then return x > y end
        return S.Key(a) < S.Key(b)
    end)
    while #out > S.ANSWER do table.remove(out) end
    return out
end

function S.Asked(scope)
    local me, items = Me(), {}
    for _, r in ipairs(S.Answer(scope)) do
        items[#items + 1] = { key = S.Key(r), piece = S.Encode(r, r.who ~= me) }
    end
    if #items == 0 then return end
    S.answered = S.answered + 1
    ns.Comm.AnswerLater(S.GAME, "c", "GUILD", nil, items)
end

-- Ask the guild what it knows: this week's board, and the water you stand at
function S.Ask(force)
    if not S.On() then return false end
    if not force and Now() - (S.askedAt or -1e9) < S.ASK_EVERY then return false end
    S.askedAt = Now()
    local _, map = ns.FishLog.Where()
    local any = false
    for _, scope in ipairs({ "w" .. S.Week(S.Today()), map and ("z" .. map) or false }) do
        if scope and ns.Comm.Send(S.GAME, "a" .. scope, "GUILD") then any = true end
    end
    return any
end

if ns.Comm then
    ns.Comm.Offer(S.GAME, S.VERSION)
    ns.Comm.Listen(S.GAME, function(body, sender, channel)
        if channel ~= "GUILD" or not S.On() or ns.Comm.Ignored(sender) then return end
        local kind, rest = body:sub(1, 1), body:sub(2)
        if kind == "c" then S.Heard(rest, sender)
        elseif kind == "a" then S.Asked(rest) end
    end)
end
C_Timer.After(S.ASK_LOGIN, function() S.Mend(); if S.On() then S.Ask(true) end end)   -- (late, so logins do not crowd it)

ns.RegisterSetting({
    key = "guildFish", kind = "boolean", default = true, command = "guildfish", section = "Fishing",
    label = "Your guild's fishing board",
    tip = "joined: your best catches are sent to your guild in the background, and your guildmates' catches appear on the Guild board on the Field Guide's Fish page, as their HUDs report them. Off: nothing is sent or read",
    onChange = function(on)
        if on then S.Ask(true) end
        if ns.FishJournal then ns.FishJournal:Refresh() end
    end,
})

---------------------------------------------------------------------------
-- The Guild board on the Field Guide's Fish page (FishJournal.lua): this week, the water you are at, then every
-- water heard of
---------------------------------------------------------------------------
local function Count(board)
    local who, kinds = {}, 0
    for _, b in pairs(board) do
        kinds = kinds + 1
        for _, r in ipairs(b.heavy) do who[r.who] = true end
        if b.rated then who[b.rated.who] = true end
    end
    local n = 0
    for _ in pairs(who) do n = n + 1 end
    return n, kinds
end

function S.Rows()
    S.Mend()
    local out = {}
    local week = S.Week(S.Today())
    local n, kinds = Count(S.Leaders(nil, week))
    out[1] = { kind = "week", week = week, name = L["This week"], sub = L["Anglers: %d     Kinds: %d"]:format(n, kinds) }
    local _, here = ns.FishLog.Where()
    local maps = {}
    for _, r in pairs(S.Saved().recs) do maps[r.map] = true end
    if here then maps[here] = true end
    local waters = {}
    for map in pairs(maps) do
        local a, k = Count(S.Leaders(map))
        waters[#waters + 1] = { kind = "water", map = map, name = S.WaterName(map), here = map == here,
            sub = (map == here and (L["Where you are"] .. "     ") or "") .. L["Anglers: %d     Kinds: %d"]:format(a, k) }
    end
    table.sort(waters, function(a, b) if a.here ~= b.here then return a.here end return a.name < b.name end)
    for _, w in ipairs(waters) do out[#out + 1] = w end
    return out
end

-- (your own records from before names were whole are kept by the first name)
function S.IsMe(name)
    local me = name ~= nil and Me()
    return me and (name == me or name == ns.Comm.First(me)) or false
end
local function Who(name) return S.IsMe(name) and L["you"] or name end
local function Angler(r) return Who(r.who) .. (r.wild and ns.Update and ns.Update.WildTag() or "") end

local function Rated(r)
    return ("|T%s:0|t %d/12 %s"):format(ns.FishLog.STAR, S.StarSum(r.s), Angler(r))
end

-- The chosen row: icon, name, facts, the board's lines: each kind's name, and under it its heaviest (a water's:
-- the best few anglers) and whose catch earned the most stars. gold and grey: the colours of a name and of a
-- quiet word, as the page shows them (a book's ink, or the dark page's)
function S.Detail(item, gold, grey)
    gold, grey = gold or GOLD, grey or GREY
    local board = item.kind == "week" and S.Leaders(nil, item.week) or S.Leaders(item.map)
    local kinds = {}
    for id, b in pairs(board) do kinds[#kinds + 1] = { id = id, b = b, name = S.FishName(id) or ("item:" .. id) } end
    table.sort(kinds, function(a, b) if a.name ~= b.name then return a.name < b.name end return a.id < b.id end)
    local lines = {}
    for i = 1, math.min(S.LINES, #kinds) do
        local k = kinds[i]
        local heavy = {}
        for j = 1, math.min(item.kind == "week" and 1 or S.TOP, #k.b.heavy) do
            local r = k.b.heavy[j]
            heavy[#heavy + 1] = ns.FishLog.Pounds(r.w / 10) .. " " .. Angler(r)
                .. (item.kind == "week" and (" (" .. S.WaterName(r.map) .. ")") or "")
        end
        local line = table.concat(heavy, ", ")
        if k.b.rated then line = line .. grey .. (line ~= "" and "     " or "") .. Rated(k.b.rated) .. "|r" end
        lines[#lines + 1] = gold .. k.name .. "|r\n" .. line
    end
    local facts
    if not ns.Comm.InGuild() then
        facts = L["You are not in a guild. The board is for a guild's anglers."]
    elseif not S.Joined() then
        facts = L["Join to share your best catches with your guild and see theirs. Only your guild hears them, and nothing is sent until you join."]
    elseif not S.Others(board) then
        facts = L["Nothing heard from your guild yet. Your best catches go to your guild, and theirs come here."]
    else
        facts = L["Heard from %d of your guild's anglers. Each catch is as their HUD reported it."]:format((Count(board)))
    end
    return ns.media.bobber, item.name, facts, table.concat(lines, "\n")
end

-- How you stand on a water's board: the kinds on it, how many of them you hold the heaviest of, and whether
-- anyone but you is on it
function S.Standing(map)
    local me, board = Me(), S.Leaders(map)
    local kinds, lead = 0, 0
    for _, b in pairs(board) do
        if b.heavy[1] then
            kinds = kinds + 1
            if b.heavy[1].who == me then lead = lead + 1 end
        end
    end
    return kinds, lead, S.Others(board)
end

-- The same in a line, for the fishing interface and the Field Guide (nil: no guild, or its talk is off)
function S.StandingWords(map)
    if not (ns.Comm and ns.Comm.InGuild()) or ns.db.comm == false then return nil end
    if not S.Joined() then return L["Guild board: not joined"] end
    local kinds, lead, others = S.Standing(map)
    if not others then return L["Guild board: no guildmate has a catch here yet"] end
    return L["Guild board: you hold %d of %d records here"]:format(lead, kinds)
end

-- A kind you just landed against the board at this water: a guildmate's heaviest, or that the heaviest is yours
-- (nil: nobody else has landed one here, so there is nothing to compare)
function S.Compare(id, map)
    if not (S.On() and id and map) then return nil end
    local b = S.Leaders(map)[id]
    local r = b and b.heavy[1]
    if not r then return nil end
    local pounds = ns.FishLog.Pounds(r.w / 10)
    if r.who ~= Me() then return L["Your guild's heaviest here: %s, %s"]:format(pounds, r.who) end
    if #b.heavy > 1 then return L["Your guild's heaviest here is yours: %s"]:format(pounds) end
    return nil
end

-- Is anyone but you on this board?
function S.Others(board)
    local me = Me()
    for _, b in pairs(board) do
        for _, r in ipairs(b.heavy) do if r.who ~= me then return true end end
        if b.rated and b.rated.who ~= me then return true end
    end
    return false
end

-- Can A join from the page? (in a guild, not joined yet)
function S.CanJoin() return ns.Comm.InGuild() and not S.Joined() end

-- The page was opened: ask what the guild knows (now and then)
function S.Opened() S.Ask(false) end

function S.Describe()
    local n, first = 0, 0
    for _, r in pairs(ns.db and S.Saved().recs or {}) do
        n = n + 1
        if not r.via then first = first + 1 end
    end
    return ("guild fishing board: joined %s, on %s, %d records (%d first-hand), shared %d, heard %d, not taken %d, answered %d, %d waiting"):format(
        tostring(S.Joined()), tostring(S.On()), n, first, S.shared, S.heard, S.rejected, S.answered,
        ns.Comm.Waiting(S.GAME, "c"))
end

-- ControllerCam HUD: MyPlace, your own profile among the players whose HUD yours hears (ns.MyPlace). Your own
-- character is never one of the "other players": on the Field Guide's Games page it is your MyPlace row, where you
-- see what other HUDs are told of you and choose it.
--
-- What a profile holds, and nothing more: your favourite games (picked from the HUD's games), your high scores from
-- what the HUD already keeps (the card duel's record and your creature cards, Blackjack, the flight game), and the
-- other characters you have linked yourself. No gear, no place, no gold, no play time. It goes with your HUD's hello
-- (Comm.lua), as its third part: "f:duel+poker,d:12+3,c:14,b:540+31+40,o:250,r:23,a:Remy+Tal" (o: what
-- you owe Blackjack's house). With sharing off it is
-- "x", and other HUDs learn only that you have the HUD (its version and the games it can play, which a game at a
-- table needs to know).
--
-- Each character is its own profile: other players hear each of your characters as itself. Two things link them,
-- and only these:
--   * you: "these are my characters", the characters you link here (each one the HUD has seen on this account);
--   * a guild note the game shows, such as "alt of Remy" (read from the game's guild roster, the public note only;
--     the main must be in the guild too).
-- The HUD never guesses an alt any other way.
-- The same on all your characters (this account's): the sharing switch, your favourite games and the characters you
-- linked. The scores are the ones the HUD keeps for the account, except creature cards, which each character earns.
-- What another HUD says of its player (a version, a score) can be made up: it is shown as what that HUD says.

local ADDON, ns = ...
local L = ns.L

local P = {
    MAX_ALTS = 9,           -- characters a profile names at most
    MAX_NAME = 97,          -- bytes of a name (two parts of 12 letters, each up to 4 bytes, and a space)
    MAX_SCORE = 999999,     -- a number another HUD says is never shown bigger than this
    SAY_AGAIN = 5,          -- seconds after a change before your group is told
    ROSTER_EVERY = 30,      -- seconds the guild notes are read again at most
}
ns.MyPlace = P

-- The games a favourite may be, in the HUD's order (their names are the Games page's)
P.GAMES = { "duel", "poker", "blackjack", "dice", "flight", "fish" }
P.IS_GAME = {}
for _, g in ipairs(P.GAMES) do P.IS_GAME[g] = true end

local function Now() return GetTime and GetTime() or 0 end

-- Your choices, the same on all your characters
function P.Db()
    if not ns.db then return nil end
    local d = ns.db.myPlace
    if type(d) ~= "table" then d = {}; ns.db.myPlace = d end
    if type(d.fav) ~= "table" then d.fav = {} end
    if type(d.linked) ~= "table" then d.linked = {} end
    return d
end

function P.Me() return ns.Comm and ns.Comm.Me() end

function P.Sharing()
    local d = P.Db()
    return d ~= nil and d.share ~= false
end
function P.Favourite(key)
    local d = P.Db()
    return d ~= nil and d.fav[key] == true
end
function P.Linked(name)
    local d = P.Db()
    if d == nil or name == nil then return false end
    local first = ns.Comm and ns.Comm.First(name)                          -- (a link made before names were whole)
    return d.linked[name] == true or (first ~= nil and d.linked[first] == true)
end

-- A change is told to your group a moment later (the guild hears it at your next login: it is spoken to rarely)
function P.Changed()
    if P.soon or not C_Timer then return end
    P.soon = true
    C_Timer.After(P.SAY_AGAIN, function()
        P.soon = false
        local M = ns.Comm
        local channel = M and M.GroupChannel()
        if channel then M.Send("hi", M.HelloBody(), channel) end
    end)
end

function P.SetSharing(on)
    local d = P.Db()
    if not d then return end
    d.share = on and true or false
    P.Changed()
end
function P.SetFavourite(key, on)
    local d = P.Db()
    if not (d and P.IS_GAME[key]) then return end
    d.fav[key] = on and true or nil
    P.Changed()
end
function P.SetLinked(name, on)
    local d = P.Db()
    if not (d and name) then return end
    d.linked[name] = on and true or nil
    local first = ns.Comm and ns.Comm.First(name)
    if first and first ~= name then d.linked[first] = nil end
    P.Changed()
end

-- Your characters on this account: the ones the HUD keeps a record of (Inventory.lua, one a character), this one
-- first
function P.Characters()
    local me = P.Me()
    local out, seen = {}, {}
    if me then out[1], seen[me] = me, true end
    local rest = {}
    for key in pairs(ns.db and type(ns.db.inventory) == "table" and ns.db.inventory or {}) do
        -- a record is kept by the first name (Inventory.lua): the whole name is the one noted when that
        -- character was last played
        local name = ns.Comm and ns.Comm.Name(key)
        local rec = ns.db.inventory[key]
        if name and type(rec) == "table" and type(rec.full) == "string" and ns.Comm.First(rec.full) == name then
            name = rec.full
        end
        if me and ns.Comm.First(name) == ns.Comm.First(me) then
            if type(rec) == "table" and me:find(" ", 1, true) then rec.full = me end
        elseif name and not seen[name] then seen[name] = true; rest[#rest + 1] = name end
    end
    table.sort(rest)
    for _, name in ipairs(rest) do out[#out + 1] = name end
    return out
end

-- The characters you linked to this one: none unless this one is linked too
function P.Alts()
    local me, out = P.Me(), {}
    if not P.Linked(me) then return out end
    for _, name in ipairs(P.Characters()) do
        if name ~= me and P.Linked(name) and #out < P.MAX_ALTS then out[#out + 1] = name end
    end
    return out
end

---------------------------------------------------------------------------
-- Your scores, from what the HUD keeps
---------------------------------------------------------------------------
local function Db(key) return ns.db and type(ns.db[key]) == "table" and ns.db[key] or nil end

function P.DuelRecord()
    local won, lost, even, bot = 0, 0, 0, 0
    local log = Db("cardDuelLog") or {}
    for _, m in ipairs(log) do
        if m.result == "won" then won = won + 1 elseif m.result == "lost" then lost = lost + 1 else even = even + 1 end
        if m.bot then bot = bot + 1 end
    end
    return { played = #log, won = won, lost = lost, even = even, bot = bot, log = log }
end

-- Creature cards this character has earned (and how many there are, while the card games are loaded)
function P.CardsEarned()
    local all = Db("cardCollection")
    local me = ns.Inventory and ns.Inventory.Me and ns.Inventory.Me()
    local mine = all and me and all[me]
    local n = 0
    for _ in pairs(type(mine) == "table" and type(mine.owned) == "table" and mine.owned or {}) do n = n + 1 end
    return n, ns.Duel and ns.Duel.CREATURE and #ns.Duel.CREATURE or nil
end

-- What a Blackjack player owes the house now (Blackjack.lua has the rule): the chips the house put on the table
-- for them (b.lent: the first stack and every new one), less the chips they hold and have staked. Their faction
-- pays it off while they stay away: for each whole day since they last played (b.playedAt) a thirtieth of it, so
-- P.DEBT_DAYS away clears it. Worked out here from what is kept, so the Field Guide and the profile are right
-- while the card games are not loaded; Blackjack writes it down as paid when the player comes back (B.Relief).
P.DEBT_DAYS = 30
P.HOUSE_STACK = 1000    -- (Blackjack's B.STACK: a record from before the debt was kept was lent one stack)
function P.HouseDebt(b, now)
    if type(b) ~= "table" then return 0 end
    local lent = tonumber(b.lent) or P.HOUSE_STACK
    local debt = math.max(0, lent - (tonumber(b.chips) or lent) - (tonumber(b.staked) or 0))
    local at = tonumber(b.playedAt)
    now = tonumber(now) or (time and time()) or 0
    if debt > 0 and at and now > at then
        local days = math.floor((now - at) / 86400)
        if days > 0 then debt = math.max(0, debt - math.ceil(debt * days / P.DEBT_DAYS)) end
    end
    return math.floor(debt)
end

function P.Scores()
    local s = {}
    local r = P.DuelRecord()
    if r.played > 0 then s.duel = { won = r.won, lost = r.lost } end
    local cards = P.CardsEarned()
    if cards > 0 then s.cards = cards end
    local b = Db("blackjack")
    if b and tonumber(b.hands) and b.hands > 0 then
        s.blackjack = { most = math.floor(tonumber(b.most) or tonumber(b.chips) or 0), won = math.floor(tonumber(b.won) or 0),
                        hands = math.floor(b.hands), debt = P.HouseDebt(b) }
    end
    local best = (Db("flightGameBoard") or {})[1]
    if type(best) == "table" and tonumber(best.rounds) then s.flight = math.floor(best.rounds) end
    local raid = Db("flightGameBombing")
    if type(raid) == "table" and tonumber(raid.score) and raid.score > 0 then s.bombing = math.floor(raid.score) end
    return s
end

---------------------------------------------------------------------------
-- On the wire
---------------------------------------------------------------------------
local function Word(v) return (tostring(v):gsub("[;,:+%^%c|`~]", ""):gsub("%s+", " "):match("^ ?(.-) ?$")) end

-- Your profile as it is shared (whether or not you share it)
function P.Shared()
    local parts = {}
    local fav = {}
    for _, key in ipairs(P.GAMES) do if P.Favourite(key) then fav[#fav + 1] = key end end
    if #fav > 0 then parts[#parts + 1] = "f:" .. table.concat(fav, "+") end
    local s = P.Scores()
    if s.duel then parts[#parts + 1] = ("d:%d+%d"):format(s.duel.won, s.duel.lost) end
    if s.cards then parts[#parts + 1] = ("c:%d"):format(s.cards) end
    if s.blackjack then
        parts[#parts + 1] = ("b:%d+%d+%d"):format(s.blackjack.most, s.blackjack.won, s.blackjack.hands)
        parts[#parts + 1] = ("o:%d"):format(s.blackjack.debt)      -- (its own part: a HUD from before reads the rest)
    end
    if s.flight then parts[#parts + 1] = ("r:%d"):format(s.flight) end
    if s.bombing then parts[#parts + 1] = ("m:%d"):format(s.bombing) end   -- (its own part: a HUD from before skips it)
    local alts = {}
    for _, name in ipairs(P.Alts()) do alts[#alts + 1] = Word(name) end
    if #alts > 0 then parts[#parts + 1] = "a:" .. table.concat(alts, "+") end
    return table.concat(parts, ",")
end

-- Your profile as your hello says it: "x" when you keep it to yourself
function P.Body()
    return P.Sharing() and P.Shared() or "x"
end

local function Number(v)
    v = tonumber(v)
    if not v then return nil end
    return math.min(math.max(math.floor(v), 0), P.MAX_SCORE)
end

-- Another HUD's profile, as it said it: { private = true }, or what it shares. Anything not understood is left out.
function P.Read(text)
    if type(text) ~= "string" then return nil end
    if text == "x" then return { private = true } end
    local p = { fav = {}, alts = {} }
    local had = {}
    for key, value in text:gmatch("(%a):([^,]*)") do
        if key == "f" then
            for g in value:gmatch("[%w_]+") do
                if P.IS_GAME[g] and not had[g] then had[g] = true; p.fav[#p.fav + 1] = g end
            end
        elseif key == "d" then
            local w, l = value:match("^(%d+)%+(%d+)$")
            if w then p.duel = { won = Number(w), lost = Number(l) } end
        elseif key == "c" then
            p.cards = value:match("^%d+$") and Number(value) or nil
        elseif key == "b" then
            local m, w, h = value:match("^(%d+)%+(%d+)%+(%d+)$")
            if m then p.blackjack = { most = Number(m), won = Number(w), hands = Number(h) } end
        elseif key == "o" then
            p.debt = value:match("^%d+$") and Number(value) or nil
        elseif key == "r" then
            p.flight = value:match("^%d+$") and Number(value) or nil
        elseif key == "m" then
            p.bombing = value:match("^%d+$") and Number(value) or nil
        elseif key == "a" then
            for name in value:gmatch("[^+]+") do
                name = Word(name)
                if name ~= "" and #name <= P.MAX_NAME and #p.alts < P.MAX_ALTS and not had["@" .. name] then
                    had["@" .. name] = true
                    p.alts[#p.alts + 1] = name
                end
            end
        end
    end
    return p
end

---------------------------------------------------------------------------
-- Guild notes: "alt of Remy", read from the game's roster
---------------------------------------------------------------------------
P.NOTES = { "^alt of (%S+ %S+)", "^(%S+ %S+)'s alt", "^alt[%s:%-]+(%S+ %S+)",
            "^alt of (%S+)", "^(%S+)'s alt", "^(%S+)s alt", "^alt[%s:%-]+(%S+)", "^(%S+) alt$" }

-- The mains a public note may name, as written ("remy", lower case), the likeliest first: "alt of Remy", "Remy's
-- alt", "Remys alt", "alt: Remy", "Remy alt". The guild's roster says which is a member.
function P.NoteMains(note)
    local out = {}
    if type(note) ~= "string" or ns.IsSecret(note) then return out end
    local text = note:lower():gsub("^%s+", ""):gsub("%s+$", "")
    for _, pattern in ipairs(P.NOTES) do
        local main = text:match(pattern)
        main = main and main:gsub("[%p]+$", "")
        if main and main ~= "" then out[#out + 1] = main end
    end
    return out
end

-- Who is whose alt, by the guild's notes: { [alt] = main }, both in the guild. Read again at most every
-- P.ROSTER_EVERY seconds (and the game asked to bring the roster up to date).
function P.GuildMains()
    local M = ns.Comm
    if P.mains and Now() - P.mainsAt < P.ROSTER_EVERY then return P.mains end
    local out = {}
    P.mains, P.mainsAt = out, Now()
    if not (M and M.InGuild() and GetNumGuildMembers and GetGuildRosterInfo) then return out end
    local ask = (C_GuildInfo and C_GuildInfo.GuildRoster) or GuildRoster
    if type(ask) == "function" then pcall(ask) end
    local ok, n = pcall(GetNumGuildMembers)
    n = ok and tonumber(ns.Plain(n)) or 0
    local names, notes = {}, {}
    for i = 1, math.min(n, 1000) do
        local got, name, _, _, _, _, _, note = pcall(GetGuildRosterInfo, i)
        name = got and M.Name(name)
        if name then
            names[name:lower()] = name
            local first = M.First(name):lower()                     -- (the first name, while one member has it)
            if first ~= name:lower() then
                if names[first] == nil then names[first] = name elseif names[first] ~= name then names[first] = false end
            end
            note = ns.Plain(note)
            if type(note) == "string" and note ~= "" then notes[name] = note end
        end
    end
    for name, note in pairs(notes) do
        for _, main in ipairs(P.NoteMains(note)) do
            local real = names[main]
            if real and real ~= name then out[name] = real; break end
        end
    end
    return out
end

-- The guild notes' word on a player: the main they are an alt of, and the alts that name them
function P.GuildWord(name)
    local mains = P.GuildMains()
    local first = ns.Comm and ns.Comm.First(name)          -- (should the roster give a first name alone)
    local alts = {}
    for alt, main in pairs(mains) do if main == name or main == first then alts[#alts + 1] = alt end end
    table.sort(alts)
    return mains[name] or (first and mains[first]), alts
end

-- ControllerCam HUD: quiet messages between players' HUDs (ns.Comm). The games played with other players, and the
-- party's quest news (Quests.lua), go through here. Nothing of it shows in anyone's chat: these are the game's addon
-- messages (C_ChatInfo.SendAddonMessage), under the HUD's one prefix, CCHUD.
--
-- On the wire, every message is "<version>^<topic>^<body>":
--   * version: Comm.VERSION (1). A HUD that hears a newer one says nothing of it in chat; it keeps the newest
--     version heard (and from whom) for the debug report, and leaves the message alone.
--   * topic: what the message is about, a short word ("hi", a game's name); a module listens for its own.
--   * body: free text. One longer than fits in one message (the game takes 255 bytes) goes as parts, each marked
--     "<version>+<id>.<part>.<parts>^<topic>^<piece>", and is put together again on arrival (Comm.MAX_PARTS at most,
--     the pieces of one message waiting Comm.PARTS_WAIT seconds for the rest).
--   * The first HUDs said "done:<quest>" to the party (Quests.lua), with no version. That is still understood, as
--     version 0 ("<topic>:<body>"), and still said that way (Comm.Send with legacy), so older HUDs hear it too.
-- Channels: "PARTY", "RAID" (a party in a raid is told as the raid), "GUILD", "WHISPER" (a player by name), and
-- "SAY" / "YELL" for players near you (said, never shown; whether the server carries them is for the two-player
-- test to show). There is no channel to everyone: Forever's server refuses addon messages on custom channels.
-- What the client allows, as found on Forever (another addon's notes, 2026-11): custom channels refuse addon
-- messages; the guild carries them, but each one may disturb every guild member's chat and a player who sends many
-- may lose later ones, so the guild is spoken to rarely (Comm.GUILD_EVERY seconds apart, a few at most at once).
-- Whether the guild and whispers deliver here, and whether what arrives turns secret in an instance or a fight,
-- only two players can show: the debug report's "messages" section counts what was sent and what came back, by
-- channel and by where you were, and "/cchud comm ping <name>" asks another HUD to answer.
--   * Nothing is sent in a fight, while the game holds back chat (C_ChatInfo.InChatMessagingLockdown) or inside an
--     instance: it waits until that is over (or is given up after Comm.STALE seconds). What arrives is read only
--     when the game lets us read it (a secret message or name is counted and left alone).
--   * Throttling: the game takes about ten messages at once from a prefix and one a second after that. Ours stays
--     under it (Comm.BURST at once, one every Comm.EVERY seconds), the rest wait in order; a send the game refuses
--     as too quick is tried again a little later.
--   * A whisper goes only to someone who can hear it: a member of your group, or a player whose HUD was heard
--     lately (Comm.Has). A whisper to a player who is not online would say so in your chat, and one to a player
--     without the HUD is lost, so neither is sent: the call answers false.
-- Players without the HUD: a HUD says hello ("hi") to a group it joins and when someone new joins, with its
-- version and the games it plays; Comm.Has(name) is true for the ones heard. A game asks before it counts on
-- someone. To the guild, hello is said once a session, and each HUD that hears a new one answers it alone by
-- whisper (never the whole guild), so HUDs find each other whoever logged in first.

local ADDON, ns = ...
local L = ns.L

local M = {
    VERSION = 1,
    PREFIX = "CCHUD",
    MAX = 255,              -- the game's limit for one message, in bytes
    MAX_PARTS = 16,         -- a message of more parts than this is not sent (nor put together)
    PARTS_WAIT = 30,        -- seconds the pieces of a message wait for the rest
    BURST = 6, EVERY = 1.2, -- messages at once, then one every this many seconds (the game: about 10, then 1/s)
    GUILD_BURST = 3, GUILD_EVERY = 8,   -- the guild: rarely (GuildMap, on this client, sends a position every 3-5 s)
    RETRY = 2,              -- seconds before a send the game refused as too quick is tried again
    STALE = 60,             -- seconds a message waits (a fight, an instance) before it is given up
    QUEUE = 40,             -- messages waiting at most
    HEARD = 900,            -- a HUD heard this many seconds ago still counts as there
    ASK_EVERY = 300,        -- seconds between quiet asks around (the Field Guide's Social page, while it is open)
    ASK_ONE = 60,           -- seconds between quiet asks of one player
    LOG = 16,               -- lines of what was sent and heard, kept for /cchud comm and the debug report
}
ns.Comm = M
M.listeners, M.peers, M.queue, M.parts = {}, {}, {}, {}
M.stats = { sent = {}, refused = {}, codes = {}, heard = {}, echo = {}, secret = {}, held = {}, dropped = 0 }
M.log = {}
M.tokens, M.guildTokens, M.at = M.BURST, M.GUILD_BURST, 0
M.nextId = 0

-- The game's names for what SendAddonMessage answers (Enum.SendAddonMessageResult), where it has them
local RESULT = { [0] = "Success", [3] = "AddonMessageThrottle", [5] = "NotInGroup", [8] = "ChannelThrottle", [9] = "GeneralError" }
function M.ResultName(code)
    local enum = Enum and Enum.SendAddonMessageResult
    if type(enum) == "table" then
        for name, v in pairs(enum) do if v == code then return name end end
    end
    return RESULT[code] or tostring(code)
end
local THROTTLED = { [3] = true, [8] = true }

local function Now() return GetTime and GetTime() or 0 end
local function Bump(t, k, n) t[k] = (t[k] or 0) + (n or 1) end

local function Log(line)
    local log = M.log
    log[#log + 1] = ("%.1f %s"):format(Now(), line)
    if #log > M.LOG then table.remove(log, 1) end
    ns.Note("comm: %s", line)
end

-- A player on this client is "First Last", and both parts are the name: two players share a first name, and a
-- whisper to the first name alone reaches no one. The game writes it with a space, with a hyphen ("Norkus-Sunstrider"),
-- or in two parts (UnitName); all three are read as the one name. A realm, where a client names one, is no part of
-- it. nil when it is secret or not a name.
local function Realm()
    local realm = GetNormalizedRealmName and ns.Plain(GetNormalizedRealmName())
    return type(realm) == "string" and realm or ""
end
function M.Name(name, last)
    if type(name) ~= "string" or ns.IsSecret(name) then return nil end
    local realm = Realm()
    if type(last) == "string" and not ns.IsSecret(last) and last ~= "" and last ~= realm then
        local ending = name:sub(-(#last + 1))
        if name ~= last and ending ~= " " .. last and ending ~= "-" .. last then name = name .. " " .. last end
    end
    if realm ~= "" and #name > #realm + 1 and name:sub(-(#realm + 1)) == "-" .. realm then name = name:sub(1, -(#realm + 2)) end
    name = name:gsub("%-", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
    return name ~= "" and name or nil
end

function M.First(name) return type(name) == "string" and name:match("^%S+") or nil end

-- The same player? Equal names, or one of them is the other's first name alone (all the game gave, that time)
function M.Same(a, b)
    if not (a and b) then return false end
    if a == b then return true end
    if not a:find(" ", 1, true) then return a == M.First(b) end
    if not b:find(" ", 1, true) then return b == M.First(a) end
    return false
end

-- A unit's whole name: the two parts of UnitName, and by the unit's GUID where those give the first alone
function M.UnitFull(unit)
    if not UnitName then return nil end
    local ok, name, last = pcall(UnitName, unit)
    if not ok then return nil end
    local full = M.Name(name, last)
    if full and not full:find(" ", 1, true) and GetUnitName then          -- (UnitName can leave the last name out)
        local okG, whole = pcall(GetUnitName, unit, true)
        whole = okG and M.Name(whole) or nil
        if whole and M.First(whole) == full then full = whole end
    end
    if full and not full:find(" ", 1, true) and ns.NameByGUID then
        local first, second = ns.NameByGUID(unit)
        if first and second then full = M.Name(first, second) or full end
    end
    return full
end

-- Your own name, whole. Our own messages come back from the server under it, and are never another player's: what
-- the server calls you (M.self, read off our own copy) is taken over what the unit says.
local function Me()
    local mine = M.UnitFull("player")
    if M.self and mine and M.Same(mine, M.self) then return M.self end
    return mine
end
M.Me = Me

-- Where you are, in a word, for the counts of what turned secret: "open world", "party dungeon", "pvp"... and ", in
-- a fight"
local function Where()
    local inside, kind = false, nil
    if IsInInstance then
        local ok, a, b = pcall(IsInInstance)
        if ok then inside, kind = ns.Yes(a), ns.Plain(b) end
    end
    local place = inside and ((kind or "instance") .. " instance") or "open world"
    if InCombatLockdown and InCombatLockdown() then place = place .. ", in a fight" end
    return place
end
M.Where = Where

-- Is sending held back now? The reason, or nil
function M.Held()
    if InCombatLockdown and InCombatLockdown() then return "fight" end
    local lock = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if type(lock) == "function" then
        local ok, held = pcall(lock)
        if ok and (ns.IsSecret(held) or held) then return "chat lockdown" end
    end
    if IsInInstance then
        local ok, inside = pcall(IsInInstance)
        if ok and (ns.IsSecret(inside) or inside) then return "instance" end
    end
end

-- Which group channel your group is: "RAID", "PARTY" or nil
function M.GroupChannel()
    if IsInRaid and IsInRaid() then return "RAID" end
    if IsInGroup and IsInGroup() then return "PARTY" end
end

function M.InGuild()
    if not IsInGuild then return false end
    local ok, yes = pcall(IsInGuild)
    return ok and ns.Yes(yes)
end

-- Is this player in your group? (by name, as the game gives the group's names)
function M.InGroup(name)
    if not name then return false end
    local raid = IsInRaid and IsInRaid()
    local n = raid and 40 or 4
    for i = 1, n do
        local unit = (raid and "raid" or "party") .. i
        if UnitExists and UnitExists(unit) and M.Same(M.UnitFull(unit), name) then return true end
    end
    return false
end

-- Has this player's HUD been heard lately? (the peer's record, or nil)
function M.Has(name)
    local p = name and M.peers[name]
    if p and Now() - p.seen <= M.HEARD then return p end
end

-- Does this player's HUD play this game (at least at this version)?
function M.Plays(name, game, version)
    local p = M.Has(name)
    local v = p and p.games and p.games[game]
    return v ~= nil and v >= (version or 1)
end

---------------------------------------------------------------------------
-- Listening
---------------------------------------------------------------------------
-- fn(body, sender, channel, version): sender is the short name the game gave (never secret: a message from a
-- secret name is left alone). One listener a topic: a module that loads again replaces its own.
function M.Listen(topic, fn) M.listeners[topic] = fn end

-- The games this HUD plays, with their versions (sent with hello): games add theirs as they load
M.games = {}
function M.Offer(game, version) M.games[game] = version or 1 end

---------------------------------------------------------------------------
-- Sending
---------------------------------------------------------------------------
local function Refill()
    local now = Now()
    local dt = math.max(0, now - M.at)
    M.at = now
    M.tokens = math.min(M.BURST, M.tokens + dt / M.EVERY)
    M.guildTokens = math.min(M.GUILD_BURST, M.guildTokens + dt / M.GUILD_EVERY)
end

-- The pieces a body goes as: one message, or parts, each within the game's limit. nil when it is too long.
function M.Wire(topic, body, legacy)
    body = body or ""
    if legacy then
        local text = topic .. ":" .. body
        return #text <= M.MAX and { text } or nil
    end
    local whole = M.VERSION .. "^" .. topic .. "^" .. body
    if #whole <= M.MAX then return { whole } end
    M.nextId = M.nextId % 999 + 1
    local id = M.nextId
    local room = M.MAX - #(("%d+%d.%d.%d^%s^"):format(M.VERSION, id, M.MAX_PARTS, M.MAX_PARTS, topic))
    local n = math.ceil(#body / room)
    if n > M.MAX_PARTS then return nil end
    local out = {}
    for i = 1, n do
        out[i] = ("%d+%d.%d.%d^%s^%s"):format(M.VERSION, id, i, n, topic, body:sub((i - 1) * room + 1, i * room))
    end
    return out
end

local function RawSend(text, channel, target)
    local send = C_ChatInfo and C_ChatInfo.SendAddonMessage
    if type(send) ~= "function" then return false, "no SendAddonMessage" end
    local call = (channel == "WHISPER" and type(securecall) == "function") and securecall or nil
    -- (securecall for a whisper: so the chat's "last whisper" is not written in our name)
    local ok, r
    if call then ok, r = pcall(call, send, M.PREFIX, text, channel, target)
    else ok, r = pcall(send, M.PREFIX, text, channel, target) end
    if not ok then return false, "error: " .. tostring(r) end
    if r == nil or r == true or r == 0 then return true end
    if r == false then return false, 9 end
    return false, r
end

local Pump
local function Schedule(delay)
    delay = delay or M.EVERY
    local at = Now() + delay
    if M.pumpAt and M.pumpAt <= at + 0.05 then return end     -- (a turn already comes as soon)
    M.pumpAt = at
    C_Timer.After(delay, function()
        if M.pumpAt == at then M.pumpAt = nil end
        Pump()
    end)
end

Pump = function()
    if not M.registered then M.Register() end
    local held = M.Held()
    local now = Now()
    local i, wideWait = 1, nil              -- (the guild's slow turn holds up the guild's messages alone)
    while i <= #M.queue do
        local m = M.queue[i]
        if now - m.at > M.STALE then                        -- waited too long (a long fight): given up
            table.remove(M.queue, i)
            M.stats.dropped = M.stats.dropped + 1
            Log(("given up after %ds: %s %s"):format(M.STALE, m.channel, m.topic))
        elseif held and not (held == "instance" and m.inside) then
            Bump(M.stats.held, held)
            M.heldFor = held
            Schedule(1)
            return
        else
            M.heldFor = nil
            Refill()
            local guild = m.channel == "GUILD" or m.channel == "YELL"   -- (the wide ones: rarely)
            if M.tokens < 1 then
                Schedule(math.max(0.1, (1 - M.tokens) * M.EVERY))
                return
            end
            if guild and M.guildTokens < 1 then
                wideWait = (1 - M.guildTokens) * M.GUILD_EVERY
                i = i + 1
            else
                local ok, code = RawSend(m.text, m.channel, m.target)
                if not ok and THROTTLED[code] then
                    M.tokens = 0
                    Bump(M.stats.codes, M.ResultName(code))
                    Schedule(M.RETRY)
                    return
                end
                table.remove(M.queue, i)
                M.tokens = M.tokens - 1
                if guild then M.guildTokens = M.guildTokens - 1 end
                if ok then
                    Bump(M.stats.sent, m.channel)
                    if m.echo then M.waiting[m.channel .. "\0" .. m.text] = now end
                    if m.part == 1 or not m.part then
                        Log(("> %s%s %s%s"):format(m.channel, m.target and (" " .. m.target) or "", m.topic,
                            m.parts and (" (%d parts)"):format(m.parts) or ""))
                    end
                else
                    Bump(M.stats.refused, m.channel)
                    Bump(M.stats.codes, type(code) == "number" and M.ResultName(code) or tostring(code))
                    Log(("refused %s %s: %s"):format(m.channel, m.topic, type(code) == "number" and M.ResultName(code) or tostring(code)))
                end
            end
        end
    end
    if wideWait then Schedule(math.max(0.1, wideWait)) end
end
M.wire = {}                     -- a player's name, to the one the server wrote it as
M.waiting = {}                  -- what we sent to a group or the guild, waiting for the server's copy back to us

-- Send a body under a topic. channel: "PARTY", "RAID", "GUILD", "WHISPER" (with target), or "GROUP" (your raid or
-- party, whichever you are in). opts.legacy: as version 0 ("topic:body"), for HUDs before this one. opts.replace:
-- a key; a message still waiting under the same key (and channel) is dropped for this one (where you are now
-- replaces where you were). opts.inside: it may go from inside an instance (never in a fight or a chat lockdown):
-- the one word that says you have left the map, as you go in.
-- Answers true when it is on its way (queued), false and why when it cannot go at all.
function M.Send(topic, body, channel, target, opts)
    if ns.db and ns.db.comm == false then return false, "off" end
    if type(topic) ~= "string" or not topic:match("^[%w_]+$") then return false, "topic" end
    if channel == "GROUP" then channel = M.GroupChannel() end
    if channel == "PARTY" or channel == "RAID" then
        if not M.GroupChannel() then return false, "no group" end
        if channel == "PARTY" and IsInRaid and IsInRaid() then channel = "RAID" end
    elseif channel == "GUILD" then
        if not M.InGuild() then return false, "no guild" end
    elseif channel == "WHISPER" then
        target = M.Name(target)
        if not target then return false, "no one" end
        if target == Me() then return false, "yourself" end
        if not (M.InGroup(target) or M.Has(target) or M.wire[target] or (opts and opts.seated)) then   -- (written to us, or a seat at your table)
            Log(("not whispered (no HUD heard, not in your group): %s %s"):format(target, topic))
            return false, "not heard"
        end
    elseif channel ~= "SAY" and channel ~= "YELL" then
        return false, "channel"
    end
    local pieces = M.Wire(topic, body, opts and opts.legacy)
    if not pieces then
        Log(("too long, not sent: %s (%d bytes)"):format(topic, #(body or "")))
        return false, "too long"
    end
    if #M.queue + #pieces > M.QUEUE then
        M.stats.dropped = M.stats.dropped + #pieces
        Log("too many waiting, not sent: " .. topic)
        return false, "queue"
    end
    local now = Now()
    local replace = opts and opts.replace
    if replace then
        for i = #M.queue, 1, -1 do
            local q = M.queue[i]
            if q.replace == replace and q.channel == channel then table.remove(M.queue, i) end
        end
    end
    for i, text in ipairs(pieces) do
        M.queue[#M.queue + 1] = { text = text, channel = channel, target = target and (M.wire[target] or target), topic = topic, at = now, replace = replace,
            part = #pieces > 1 and i or nil, parts = #pieces > 1 and #pieces or nil,
            echo = channel ~= "WHISPER" and i == 1, inside = opts and opts.inside }
    end
    Pump()
    return true
end

---------------------------------------------------------------------------
-- Receiving
---------------------------------------------------------------------------
-- The text of a message, read: version, topic, body, and for a part its id, index and count. nil: not ours.
function M.Read(text)
    local v, rest = text:match("^(%d+)%^(.*)$")
    if v then
        local topic, body = rest:match("^([%w_]+)%^(.*)$")
        if topic then return tonumber(v), topic, body end
        return nil
    end
    local pv, id, i, n, prest = text:match("^(%d+)%+(%d+)%.(%d+)%.(%d+)%^(.*)$")
    if pv then
        local topic, body = prest:match("^([%w_]+)%^(.*)$")
        if topic then return tonumber(pv), topic, body, tonumber(id), tonumber(i), tonumber(n) end
        return nil
    end
    local topic, body = text:match("^([%a_]+):(.*)$")          -- version 0: the first HUDs' "done:<quest>"
    if topic then return 0, topic, body end
end

local function Deliver(version, topic, body, sender, channel)
    Bump(M.stats.heard, channel)
    if version > M.VERSION then
        if not M.newer or version > M.newer.version then M.newer = { version = version, from = sender } end
        return
    end
    Log(("< %s %s %s"):format(channel, sender, topic))
    local fn = M.listeners[topic]
    if fn then
        local ok, err = pcall(fn, body, sender, channel, version)
        if not ok then ns.Error(err) end
    end
end

function M.OnMessage(prefix, text, channel, sender)
    if prefix ~= M.PREFIX then return end
    if ns.db and ns.db.comm == false then return end
    if ns.IsSecret(text) or ns.IsSecret(channel) or ns.IsSecret(sender) then
        Bump(M.stats.secret, Where())                    -- the game kept it to itself: where that happens
        return
    end
    if type(text) ~= "string" or type(channel) ~= "string" then return end
    local who = M.Name(sender)
    if not who then return end
    local key, mine = channel .. "\0" .. text, Me()
    if who == mine or (M.waiting[key] and M.Same(who, mine)) then     -- our own, back from the server: it went out
        if who:find(" ", 1, true) then M.self = who end
        local at = M.waiting[key]
        if at then
            M.waiting[key] = nil
            local e = M.stats.echo[channel] or { n = 0, total = 0 }
            e.n, e.total = e.n + 1, e.total + (Now() - at)
            M.stats.echo[channel] = e
        end
        return
    end
    M.wire[who] = sender                                  -- (a whisper goes back to the name as the server wrote it)
    local version, topic, body, id, i, n = M.Read(text)
    if not version then return end
    if version <= M.VERSION and M.peers[who] then M.peers[who].seen = Now() end
    if not id then return Deliver(version, topic, body, who, channel) end
    if n > M.MAX_PARTS or i < 1 or i > n then return end
    local key = who .. "\0" .. id
    local p = M.parts[key]
    if not p or p.n ~= n or p.topic ~= topic then
        p = { n = n, topic = topic, got = 0, pieces = {}, at = Now() }
        M.parts[key] = p
    end
    if not p.pieces[i] then p.pieces[i], p.got = body, p.got + 1 end
    if p.got == n then
        M.parts[key] = nil
        Deliver(version, topic, table.concat(p.pieces), who, channel)
    end
end

-- Pieces still waiting for the rest after PARTS_WAIT are given up
function M.Sweep()
    local now = Now()
    for key, p in pairs(M.parts) do
        if now - p.at > M.PARTS_WAIT then M.parts[key] = nil; M.stats.dropped = M.stats.dropped + 1 end
    end
    for key, at in pairs(M.waiting) do
        if now - at > M.PARTS_WAIT then
            M.waiting[key] = nil
            local channel = key:match("^(%u+)")
            if channel then Bump(M.stats.echo, channel .. " no copy back") end
        end
    end
end

---------------------------------------------------------------------------
-- For games played with the guild (the fishing board, the flight game's board, places on the map)
---------------------------------------------------------------------------
-- A body is a kind (one letter) and pieces, "`" between them; a piece is fields, "~" between them. A field never
-- holds either mark, nor "^" or a control character (Comm.Clean takes them out).
M.SEP, M.FIELD = "`", "~"
function M.Clean(v)
    if v == nil or ns.IsSecret(v) then return "" end
    return (tostring(v):gsub("[`~%^%c|]", ""))
end
function M.Pack(...)
    local out = {}
    for i = 1, select("#", ...) do out[i] = M.Clean((select(i, ...))) end
    return table.concat(out, M.FIELD)
end
function M.Unpack(piece)
    local out = {}
    for field in (piece .. M.FIELD):gmatch("(.-)" .. M.FIELD) do out[#out + 1] = field end
    return out
end
function M.Pieces(body)
    local out = {}
    for piece in body:gmatch("[^" .. M.SEP .. "]+") do out[#out + 1] = piece end
    return out
end

-- Is this player on your ignore list? (the game's own list)
function M.Ignored(name)
    local F = C_FriendList
    if not (name and F and F.IsIgnored) then return false end
    local ok, yes = pcall(F.IsIgnored, name)
    return ok and ns.Yes(yes)
end

-- Pieces for the guild wait and go together, at most once in `every` seconds (the first a little after the
-- first piece); a piece under the same key replaces the one waiting. kind: the body's first letter.
M.gathered = {}
function M.Gather(topic, kind, key, piece, every)
    local g = M.gathered[topic .. kind]
    if not g then
        g = { list = {}, at = -1e9 }
        M.gathered[topic .. kind] = g
    end
    for i = #g.list, 1, -1 do
        if g.list[i].key == key then table.remove(g.list, i) end
    end
    g.list[#g.list + 1] = { key = key, piece = piece }
    while #g.list > 12 do table.remove(g.list, 1) end
    if g.soon then return end
    g.soon = true
    C_Timer.After(math.max(20, (every or 180) - (Now() - g.at)), function()
        g.soon = false
        local pieces = {}
        for _, p in ipairs(g.list) do pieces[#pieces + 1] = p.piece end
        g.list = {}
        if #pieces > 0 and M.Send(topic, kind .. table.concat(pieces, M.SEP), "GUILD") then g.at = Now() end
    end)
end
function M.Waiting(topic, kind)
    local g = M.gathered[topic .. kind]
    return g and #g.list or 0
end

-- An answer to a question asked of many: it waits a random moment (M.ANSWER_WAIT), and what someone else said
-- in the meantime is left out, so the first answer stops the rest repeating it. items: { key =, piece = }; said:
-- M.Said(topic, key) for every piece heard, by whoever.
M.ANSWER_WAIT = { 1, 6 }
M.said = {}
function M.Said(topic, key) M.said[topic .. "|" .. key] = Now() end
function M.AnswerLater(topic, kind, channel, target, items)
    if #items == 0 then return end
    local asked = Now()
    local lo, hi = M.ANSWER_WAIT[1], M.ANSWER_WAIT[2]
    C_Timer.After(lo + (M.random or math.random)() * (hi - lo), function()
        local pieces = {}
        for _, it in ipairs(items) do
            local at = M.said[topic .. "|" .. it.key]
            if not (at and at >= asked) then pieces[#pieces + 1] = it.piece end
        end
        if #pieces > 0 then M.Send(topic, kind .. table.concat(pieces, M.SEP), channel, target) end
    end)
end

---------------------------------------------------------------------------
-- Hello: who has the HUD, its version and its games
---------------------------------------------------------------------------
function M.HelloBody()
    local list = {}
    for game, v in pairs(M.games) do list[#list + 1] = game .. "=" .. v end
    table.sort(list)
    local version = ns.Update and ns.Update.Mine()
    local body = (version or "?") .. ";" .. table.concat(list, ",")
    if ns.MyPlace then body = body .. ";" .. ns.MyPlace.Body() end         -- your profile, or "x"
    return body
end

-- body "1.6.17;derby=1,flight=1" and, from a HUD with MyPlace, ";" and its profile (MyPlace.lua: "x" when its
-- player keeps it to themselves). An older HUD reads the first two and leaves the rest.
M.Listen("hi", function(body, sender, channel)
    local version, games, rest = body:match("^([^;]*);?([^;]*)(.*)$")
    local p = { version = version, games = {}, seen = Now(), channel = channel }
    for game, v in (games or ""):gmatch("([%w_]+)=(%d+)") do p.games[game] = tonumber(v) end
    if ns.MyPlace and rest and rest ~= "" and not M.Ignored(sender) then p.profile = ns.MyPlace.Read(rest:sub(2)) end
    local new = not M.peers[sender]
    M.peers[sender] = p
    if ns.Update then ns.Update.Heard(version, sender, channel) end    -- a newer HUD than yours: one line in chat
    -- someone new in your group: they are answered, once, so both HUDs know each other (never in the guild)
    if new and (channel == "PARTY" or channel == "RAID") and not M.answered then
        M.answered = true
        C_Timer.After(1 + math.random() * 2, function()
            M.answered = false
            M.Send("hi", M.HelloBody(), channel)
        end)
    end
    -- a guildmate's hello, new to you: answered to them alone, by whisper (yours went out before they logged in)
    if new and channel == "GUILD" and not M.Ignored(sender) then
        C_Timer.After(2 + math.random() * 6, function() M.Send("hi", M.HelloBody(), "WHISPER", sender) end)
    end
end)

-- A ping, for the two-player test: answered by whisper with how it came, so the asker learns that whispers and
-- the channel it came by reach this HUD and come back
M.Listen("ping", function(body, sender, channel)
    M.peers[sender] = M.peers[sender] or { games = {}, version = "?" }
    M.peers[sender].seen = Now()
    M.Send("pong", ("%s;%s;%s"):format(body or "", channel, Where()), "WHISPER", sender)
    M.Send("hi", M.HelloBody(), "WHISPER", sender)        -- and hello: the asker learns this HUD's version and games
end)
M.Listen("pong", function(body, sender, channel)
    M.peers[sender] = M.peers[sender] or { games = {}, version = "?" }            -- (an answer: their HUD is there)
    M.peers[sender].seen = Now()
    M.peers[sender].channel = M.peers[sender].channel or channel
    local sentAt, how, where = body:match("^([%d%.]*);(%u*);(.*)$")
    local took = tonumber(sentAt) and Now() - tonumber(sentAt)
    M.pongs = M.pongs or {}
    table.insert(M.pongs, 1, ("%s heard your %s ping%s (they were in the %s); their answer came by %s"):format(
        sender, how or "?", took and (" in %.1fs"):format(took) or "", where or "?", channel))
    while #M.pongs > 6 do table.remove(M.pongs) end
    if (M.loudUntil or 0) > Now() then ns.Say(M.pongs[1]) end   -- (only for /cchud comm ping; kept for /cchud comm)
end)

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
local groupSize = 0

function M.Register()
    if M.registered then return end
    local reg = C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix
    if type(reg) == "function" then
        local ok, r = pcall(reg, M.PREFIX)
        M.registered = true
        M.prefixAnswer = ok and (r == nil and "ok" or tostring(r == 0 and "ok" or r)) or ("error: " .. tostring(r))
    else
        M.prefixAnswer = "no RegisterAddonMessagePrefix"
    end
end

local function Hello(channel)
    if channel then M.Send("hi", M.HelloBody(), channel) end
end

local function Roster()
    local n = (GetNumGroupMembers and GetNumGroupMembers()) or 0
    n = ns.Plain(n) or 0
    local grew = n > groupSize
    groupSize = n
    if grew and n > 1 and not M.helloSoon then              -- you joined, or someone did: hello, once for a burst
        M.helloSoon = true
        C_Timer.After(2, function() M.helloSoon = false; Hello(M.GroupChannel()) end)
    end
end

events:SetScript("OnEvent", ns.Protect(function(_, event, a, b, c, d)
    if event == "CHAT_MSG_ADDON" then return M.OnMessage(a, b, c, d) end
    if event == "GROUP_ROSTER_UPDATE" then return Roster() end
    if event == "PLAYER_ENTERING_WORLD" then
        M.Register()
        if not M.started then
            M.started = true
            Roster()
            C_Timer.After(30 + math.random() * 30, function()   -- once a session, late, so logins do not crowd it
                if M.InGuild() then Hello("GUILD") end
            end)
            local function tick() M.Sweep(); C_Timer.After(10, tick) end
            C_Timer.After(10, tick)
        end
    end
end))
for _, e in ipairs({ "CHAT_MSG_ADDON", "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD" }) do
    pcall(events.RegisterEvent, events, e)
end

ns.RegisterSetting({
    key = "comm", kind = "boolean", default = true, command = "commsend", section = "Quests, chat and map",
    label = "Talk to other players' HUDs",
    tip = "your HUD and other players' HUDs exchange hidden messages for games and quest news (never seen in chat). Off: nothing is sent or read",
})

---------------------------------------------------------------------------
-- The debug report's "messages" section, and /cchud comm
---------------------------------------------------------------------------
local function Pairs(t, fmt)
    local out = {}
    for k, v in pairs(t) do out[#out + 1] = (fmt or "%s %s"):format(k, type(v) == "number" and v or tostring(v)) end
    table.sort(out)
    return #out > 0 and table.concat(out, ", ") or "none"
end

function M.Describe()
    local S = M.stats
    local out = {}
    local has = function(t, k) return t and type(t[k]) == "function" and "yes" or "no" end
    out[#out + 1] = ("client: SendAddonMessage %s, prefix %s (%s), InChatMessagingLockdown %s, securecall %s, version %d"):format(
        has(C_ChatInfo, "SendAddonMessage"), M.PREFIX, M.prefixAnswer or "not yet", has(C_ChatInfo, "InChatMessagingLockdown"),
        type(securecall) == "function" and "yes" or "no", M.VERSION)
    out[#out + 1] = ("now: %s, held back %s, in a guild %s, group %s, %d waiting"):format(Where(), M.Held() or "no",
        tostring(M.InGuild()), M.GroupChannel() or "none", #M.queue)
    out[#out + 1] = "sent: " .. Pairs(S.sent) .. "; refused: " .. Pairs(S.refused) .. "; answers: " .. Pairs(S.codes)
    local echo = {}
    for ch, e in pairs(S.echo) do
        echo[#echo + 1] = type(e) == "table" and ("%s %d back (%.1fs on average)"):format(ch, e.n, e.total / e.n)
            or ("%s %d"):format(ch, e)
    end
    table.sort(echo)
    out[#out + 1] = "our copy back from the server: " .. (#echo > 0 and table.concat(echo, ", ") or "none yet")
    out[#out + 1] = "heard: " .. Pairs(S.heard) .. "; secret (left alone): " .. Pairs(S.secret)
        .. "; held back: " .. Pairs(S.held) .. "; given up: " .. S.dropped
    local peers = {}
    for name, p in pairs(M.peers) do
        local games = {}
        for g, v in pairs(p.games or {}) do games[#games + 1] = g .. v end
        table.sort(games)
        peers[#peers + 1] = ("%s %s by %s %ds ago%s"):format(name, p.version or "?", p.channel or "?",
            math.floor(Now() - (p.seen or 0)), #games > 0 and (" [" .. table.concat(games, " ") .. "]") or "")
    end
    table.sort(peers)
    out[#out + 1] = "HUDs heard: " .. (#peers > 0 and table.concat(peers, "; ") or "none")
    if ns.Update then
        out[#out + 1] = ("your HUD %s; newer heard: %s%s"):format(ns.Update.Mine() or "?", tostring(ns.db and ns.db.newerHUD or "none"),
            ns.Update.heardFrom and (" (from " .. ns.Update.heardFrom .. ")") or "")
    end
    if M.newer then out[#out + 1] = ("a newer HUD's messages (version %d) from %s"):format(M.newer.version, M.newer.from) end
    for _, line in ipairs(M.pongs or {}) do out[#out + 1] = "ping: " .. line end
    for _, line in ipairs(M.log) do out[#out + 1] = line end
    return out
end

-- Ask the HUDs that can hear you to answer: your group, your guild and players near you, and one player by name
-- if given (whispered; only them, with alone). Each answer comes back by whisper (a pong), and its sender is
-- counted as heard. Nothing shows in chat unless loud (/cchud comm ping, the two-player test). The channels asked.
function M.Ping(name, alone, loud)
    local stamp = ("%.1f"):format(Now())
    local sent = {}
    for _, ch in ipairs(alone and {} or { M.GroupChannel() or false, M.InGuild() and "GUILD" or false, "SAY", "YELL" }) do
        if ch and M.Send("ping", stamp, ch) then sent[#sent + 1] = ch end
    end
    name = name and M.Name(name)
    if name and M.Same(name, Me()) then name = nil end                       -- (yourself: never one of the others)
    if name then
        M.peers[name] = M.peers[name] or { games = {}, version = "?", seen = Now() }
        if M.Send("ping", stamp, "WHISPER", name) then sent[#sent + 1] = "WHISPER " .. name end
    end
    if loud then
        M.loudUntil = Now() + 30
        ns.Say(L["Asked the HUDs in reach to reply: %s."]:format(#sent > 0 and table.concat(sent, ", ") or L["nobody to ask"]))
    end
    return sent
end

-- Quietly, now and then: every HUD in reach (at most once in ASK_EVERY seconds), or one player (once in ASK_ONE).
-- False when asked too lately, or when talking to other HUDs is off.
M.asked = {}
function M.Ask(name)
    if ns.db and ns.db.comm == false then return false end
    local key = name and M.Name(name) or "*"
    if (M.asked[key] or -math.huge) > Now() - (name and M.ASK_ONE or M.ASK_EVERY) then return false end
    M.asked[key] = Now()
    M.Ping(name, name ~= nil)
    return true
end

ns.RegisterCommand("comm", function(arg, msg)
    local word, rest = (arg or ""):match("^(%S*)%s*(.-)$")
    rest = type(msg) == "string" and msg:match("^%s*%S+%s+%S+%s+(.-)%s*$") or rest   -- (the name as typed, both parts)
    if word == "ping" then
        M.Ping(rest ~= "" and rest or nil, nil, true)
        return
    end
    for _, line in ipairs(M.Describe()) do print("  " .. line) end
end, "/cchud comm [ping <name>]", "the hidden messages between HUDs: what was sent and received, and a test with another player")

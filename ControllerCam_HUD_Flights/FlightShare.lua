-- ControllerCam HUD: your guild's board in the flight game.
-- On unless you leave it (its option, Flight game: your guild's board): left, nothing of your runs is sent and
-- nothing of your guildmates' is read. Joined, a run that makes your board (FlightGame.lua: G:Record) goes to
-- your guild, and your guildmates' runs come to the board the game shows at a flight's end and in
-- /cchud flightscores, ranked by rounds cleared (G.TakeRuns, G.Board), by the HUD's quiet messages (Comm.lua),
-- never to anyone outside the guild:
--   * runs wait and go in one message, at most once in F.GUILD_EVERY seconds;
--   * each login (late), and joining, ask the guild for its best runs; each HUD answers with its own few best,
--     after a random moment, leaving out what someone else has said already (Comm.AnswerLater). Only your own runs
--     are ever sent: a guildmate's run is heard from that guildmate.
-- Honesty: the game says who sent a message, but a run is only that player's HUD's word. A run past what the game
-- allows (F.MOST_*), or dated in the future, is not taken, and players on your ignore list are not heard.
-- Nothing of FlightGame.lua is changed: its G:Record is followed from here.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local F = { sent = 0, heard = 0, rejected = 0, answered = 0 }
ns.FlightShare = F

F.GAME, F.VERSION = "flight", 1
F.GUILD_EVERY = 120     -- runs go to the guild gathered, at most this often (seconds)
F.ANSWER = 5            -- your best runs in an answer
F.ASK_LOGIN = 100       -- the guild is asked once a session, this long after logging in
F.MOST_ROUNDS = 60      -- a run past these is not taken
F.MOST_SCORE = 100000
F.MOST_DEATHS = 500
F.DAYS_BACK = 400

local G = ns.FlightGame

function F.Joined() return ns.db ~= nil and ns.db.guildFlight ~= false end
function F.On() return F.Joined() and ns.db.comm ~= false and ns.Comm ~= nil and ns.Comm.InGuild() end

---------------------------------------------------------------------------
-- On the wire (topic "flight"): "c" and runs, "`" between them, each character~class~rounds~score~deaths~date~route;
-- "a" asks for the guild's best
---------------------------------------------------------------------------
function F.Encode(r)
    return ns.Comm.Pack(r.character or r.name or "", r.class or "", r.rounds or 0, r.score or 0, r.deaths or 0,
        r.date or 0, r.route or "")
end

function F.Decode(piece)
    local f = ns.Comm.Unpack(piece)
    if #f < 7 then return nil end
    local function Text(v) return v ~= "" and v or nil end
    return { character = Text(f[1]), class = Text(f[2]), rounds = tonumber(f[3]), score = tonumber(f[4]),
             deaths = tonumber(f[5]), date = tonumber(f[6]), route = Text(f[7]) }
end

local function Whole(n, most) return type(n) == "number" and n >= 0 and n <= most and n == math.floor(n) end

function F.Plausible(r)
    if not (r.character and Whole(r.rounds, F.MOST_ROUNDS) and Whole(r.score, F.MOST_SCORE)
            and Whole(r.deaths, F.MOST_DEATHS) and type(r.date) == "number") then return false end
    if r.rounds <= 0 and r.score <= 0 then return false end
    local now = time and time() or 0
    return r.date <= now + 86400 and r.date >= now - F.DAYS_BACK * 86400
end

function F.Key(r) return (r.character or "?") .. "|" .. tostring(r.date) end

---------------------------------------------------------------------------
-- Your runs: the one just recorded goes to the guild; your best few answer the guild's question
---------------------------------------------------------------------------
function F.Ran(entry)
    if not (entry and F.On()) then return end
    ns.Comm.Gather(F.GAME, "c", F.Key(entry), F.Encode(entry), F.GUILD_EVERY)
    F.sent = F.sent + 1
end

function F.Best()
    local out = {}
    for _, r in ipairs(G and G.Mine() or {}) do
        if r.from == "you" or r.from == nil then out[#out + 1] = r end
        if #out >= F.ANSWER then break end
    end
    return out
end

function F.Asked()
    local items = {}
    for _, r in ipairs(F.Best()) do items[#items + 1] = { key = F.Key(r), piece = F.Encode(r) } end
    if #items == 0 then return end
    F.answered = F.answered + 1
    ns.Comm.AnswerLater(F.GAME, "c", "GUILD", nil, items)
end

function F.Heard(text, sender)
    local runs = {}
    for _, piece in ipairs(ns.Comm.Pieces(text)) do
        local r = F.Decode(piece)
        if r and F.Plausible(r) then
            runs[#runs + 1] = r
            ns.Comm.Said(F.GAME, F.Key(r))
        else
            F.rejected = F.rejected + 1
            ns.Note("flight share: not taken from %s: %s", sender, piece)
        end
    end
    if #runs > 0 and G and G.TakeRuns then F.heard = F.heard + G.TakeRuns(sender, runs) end
end

function F.Ask()
    if F.On() then return ns.Comm.Send(F.GAME, "a", "GUILD") end
    return false
end

if ns.Comm then
    ns.Comm.Offer(F.GAME, F.VERSION)
    ns.Comm.Listen(F.GAME, function(body, sender, channel)
        if channel ~= "GUILD" or not F.On() or ns.Comm.Ignored(sender) then return end
        local kind = body:sub(1, 1)
        if kind == "c" then F.Heard(body:sub(2), sender)
        elseif kind == "a" then F.Asked() end
    end)
end
C_Timer.After(F.ASK_LOGIN, function() if G and G.Mend then G.Mend() end; F.Ask() end)

-- A run recorded on your board: followed from here, so the game's own file stays as it is
if G and G.Record then
    local record = G.Record
    function G:Record(...)
        local entry = record(self, ...)
        if entry then
            local ok, err = pcall(F.Ran, entry)
            if not ok then ns.Error(err) end
        end
        return entry
    end
end

ns.RegisterSetting({
    key = "guildFlight", kind = "boolean", default = true, command = "guildflight", section = "Quests, chat and map",
    label = "Flight game: your guild's board",
    tip = "joined: a run that makes your board is sent to your guild in the background, and your guildmates' runs join the board at a flight's end, ranked by rounds cleared, as their HUDs report them. Off: nothing is sent or read",
    onChange = function(on) if on then F.Ask() end end,
})

function F.Describe()
    return ("guild flight board: joined %s, on %s, sent %d, heard %d new, not taken %d, answered %d, %d waiting"):format(
        tostring(F.Joined()), tostring(F.On()), F.sent, F.heard, F.rejected, F.answered,
        ns.Comm and ns.Comm.Waiting(F.GAME, "c") or 0)
end

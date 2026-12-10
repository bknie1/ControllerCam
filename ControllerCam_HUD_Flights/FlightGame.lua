-- ControllerCam HUD: a game on the way, played while a flight master's mount carries you (Flights.lua shows the
-- flight bar at the top of the screen). The game is played in the middle of the screen, over you on your mount,
-- so the names of the zones you fly into (the game's own, high in the middle) stay in sight above it.
--   * On a flight it is offered, not started: one line under the flight bar says which button starts it (and
--     your best on the board, and the flight gold you have to spend), and that one button is the only one taken
--     until you press it. An option turns it off altogether.
--   * Playing: your mount (the same one the flight bar shows) flies a lane of open sky. A flaps it up and it
--     sinks again on its own. Treetops rise from below and zeppelins drift past at all heights (mostly the
--     goblins', now and then the Horde's or the Alliance's, the factions' with the game's own badge), sometimes a
--     treetop with a zeppelin over it and a gap between; how tall, how big, how wide the gap and how far apart all
--     vary. Clouds drift behind as scenery only.
--   * Your side's zeppelins drifting by are friends: flying into one does no harm (the goblins' and the other
--     side's still bump you), and now and then, flown through or alongside, one hands you a life or scatter nets
--     for a while (each net goes out as three, spreading). The left stick edges your mount a little forward or back.
--   * Riders of the other side come the other way (the game's own portraits of their peoples, on their mounts).
--     X fires a net: a rider it catches is grounded, never slain, and floats down under a parachute. Each is
--     worth flight gold, more for a run of catches. Some riders throw a net at you.
--   * Lives and rounds: a bump, a net on you or a drake's fire costs a life, and a moment's grace follows (you
--     blink). Each round is a stretch of open sky and then something to get through, in turn: one of your side's
--     zeppelins crossing while the other side's riders net at it; one of their zeppelins coming in, its nets
--     thrown straight, in a fan, curving or weaving; a drake breathing a sweep of fire and curving fireballs.
--     Getting through clears the round: its gold is banked and a life comes back. Out of lives you are shot down:
--     the fall costs a share of the run's banked gold (G.FALL_SHARE, at least G.FALL_LEAST) and the round's
--     unbanked gold goes with the round; A flies the same round again from its start, every life back and the
--     upgrades kept. Each round is a little harder than the last.
--   * Upgrades for flight gold: LB chooses one, RB buys it, and the line under the lane says what it does in
--     numbers (the net's reach, nets at once, lives); the nets drawn grow with their reach. They are the run's:
--     bought with the gold of that run (banked or not), and gone when the next run starts from round one. So
--     they are cheap. What you earned, what was lost when shot down and what you spent in the easy game are
--     kept apart.
--   * The easy game (an option): the upgrades you buy stay yours from flight to flight, paid for out of all the
--     flight gold you ever earned and still have; in return no best is kept, of a run or of a route. A run is
--     easy or not from its start to its end.
--   * You ride it: your own portrait (the game's) sits on your mount, cut round.
--   * One board for every run, whatever the route or the character (the HUD's saved data is the account's):
--     runs are ranked by the rounds cleared, then by their gold. Landing in the middle of a round, its gold is
--     bonus gold: yours, but not on the board. At the flight's end a short fanfare shows the run and the board
--     going by with its place lit, and clears itself (or at any button). /cchud flightscores lists it too.
--     Each entry says who flew it and from where (G.Entry): ready for runs other players send one day.
--   * How it is played shows under the lane as a run starts (and briefly when it comes back), then the buttons
--     and the upgrade on offer stay there.
--   * Y again is high altitude: the game is put away (the flight bar stays) and every button is the game's
--     again, but the one that brings it back. A fight, the landing or the HUD stopping put it away at once.
-- Its buttons are bound with key bindings of its own only while it is played (ns.PadKeys), never in a fight,
-- and given back on landing. Nothing of the game's flight, map or buttons is touched. With fewer animations
-- the riders and zeppelins fly straight, the clouds behind stand still, the grounded drop straight down and
-- nothing tilts or spins. The treetop, zeppelins, drake, cloud and net are drawings of our own
-- (docs/make_flight_art.py); the fire is the HUD's own painted flame.
--   * The lane is drawn large (G.SCALE: twice what it first was) and at a size of your own on top of that
--     (Flight game size); its words keep a size that reads, whatever the lane's. Its top stays under the zone
--     names until it is too large for that.
--   * It looks alive: the sky is the hour's (night with stars, dawn, day, dusk), a far treeline and wind streaks
--     go by behind, your mount swells with each flap and tumbles when shot down, a catch closes the net round
--     the rider with a burst and its gold rising from it, a hit shakes the lane and flushes it red, their
--     zeppelin and the drake flinch when netted and the zeppelin smokes on its way down. All of that is drawing
--     only (nothing of it is ever in the way), and none of it moves with fewer animations.
--   * It flies: your mount glides on spread wings (our own drawing, tinted for the mount), rocking and bobbing on
--     the air, and a flap is one stroke of them; you hold a net gun (ours too) and the nets leave its mouth as it
--     kicks back. Their riders glide on a wing of their own, bank into their weave, and a thrower draws back with
--     the net in hand before it throws (G.WINDUP: you see it coming); their zeppelin glints where its nets will
--     come from just before it throws.
--   * It sounds like the game: coins as a rider is netted, a chime for a round cleared, a dull note when shot
--     down, a flourish at the flight's end (the game's own sound kits, G.SOUNDS; an option turns them off).
--
-- For later, not built yet: hazards (a goblin's parachuted dynamite you can set off and must fly clear of);
-- catching parachuting loot and goodies with your fishing line; a drake that dives across the lane.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local G = { state = "off", gold = 0, purse = 0, streak = 0, grounded = 0, fired = 0, bumps = 0, netted = 0,
            burned = 0, active = false, pick = 1, roundNo = 1, lives = 0, grace = 0 }
ns.FlightGame = G

local MEDIA = "Interface\\AddOns\\ControllerCam_HUD\\Media\\"
G.ART = { tree = MEDIA .. "treetop", zeppelin = MEDIA .. "zeppelin", cloud = MEDIA .. "cloud",
          Horde = MEDIA .. "zeppelin_horde", Alliance = MEDIA .. "zeppelin_alliance", drake = MEDIA .. "dragon",
          net = MEDIA .. "net", wing = MEDIA .. "flightwing", gun = MEDIA .. "netgun" }
G.BADGE = { Alliance = "Interface\\TargetingFrame\\UI-PVP-Alliance", Horde = "Interface\\TargetingFrame\\UI-PVP-Horde" }

G.W, G.H = 300, 140                -- the lane, in its own units: as wide as the flight bar, and how tall
G.SCALE = 2.7                      -- drawn this much larger on the screen (twice what it first was), times your own
                                   -- size for it (Flight game size)
G.TOP = 0.145                      -- the lane's top: this share of the screen's height over its middle, just under
                                   -- the zone names the game shows high in the middle (their foot: 0.15), over you on
                                   -- your mount (a share, so it sits as high on any screen and at any UI scale)
G.FLOOR = 56                       -- its foot keeps this far from the screen's (room for the lines under it): a lane
                                   -- too large for both is let up over the zone names
G.WORDS = 1.5                      -- its words are drawn this much larger than the HUD's (not as large as the lane)
G.FAR, G.FAR_SPEED = 7, 0.35       -- a far treeline behind: how many trees, how fast they go by (of the lane's speed)
G.STREAKS = 5                      -- streaks of wind in the lane at once, at most
G.STARS = 9                        -- stars in a night sky
G.POPS, G.SPARKS = 5, 18           -- gold rising from a catch, and sparks, at once at most
G.SHAKE, G.FLASH = 0.3, 0.35       -- a hit shakes the lane this long, and flushes it red this long
G.X = 48                           -- where your mount flies, from the lane's left
G.NUDGE, G.NUDGE_SPEED = 26, 70    -- the left stick edges it forward or back: this far at most, this fast
G.STICK_DEAD = 0.25                -- (a stick at rest reads a little off the middle)
G.EDGE = 10                        -- your mount keeps this far from the lane's top and bottom
G.GRAVITY, G.FLAP, G.FALL = 240, 120, 160    -- how fast it sinks, how hard a flap lifts it, its fastest fall
G.SPEED = 44                       -- treetops (and the zeppelins with them) go by this fast (units a second)
G.SPACING = { 1.7, 3.6 }           -- the next treetop or zeppelin comes after this many seconds (between the two)
G.FIRST = 3                        -- the first one after this long: time to read how it is played
G.TREE = { 26, 80 }                -- how tall a treetop alone rises (its height in the lane)
G.ZEP_W = { 42, 72 }               -- how wide a zeppelin is (it is half as tall)
G.ZEP_Y = { 30, 118 }              -- where a zeppelin alone drifts (its middle)
G.PAIR = 0.35                      -- how often a treetop comes with a zeppelin over it
G.LONE_ZEP = 0.45                  -- otherwise, how often it is a zeppelin alone (else a treetop alone)
G.GAP = { 52, 76 }                 -- the gap between a treetop and the zeppelin over it
G.PAIR_TREE = { 22, 52 }           -- how tall the treetop under a zeppelin is
G.DRIFT = { 0, 14 }                -- a zeppelin alone drifts a little faster than the wind, by this much
G.NEUTRAL = 0.7                    -- most zeppelins drifting by are the goblins'; the rest the Horde's or the Alliance's
G.THINGS = 10                      -- treetops and zeppelins in the lane at once, at most
-- Your side's zeppelins drifting by are friends: flying into one does no harm, and now and then its crew hands you
-- something as you pass through or alongside: a life, or scatter nets for a while (each net goes out as three)
G.ALONGSIDE = 8                    -- this much further out than a bump still counts as alongside
G.GIFT, G.GIFT_WAIT = 0.5, 30      -- how often one hands you something, and never twice within this long
G.SCATTER_TIME = 10                -- scatter nets: how long they last
G.SCATTER_SPREAD = 55              -- how fast the outer two of a scatter shot spread up and down
G.CLOUDS, G.CLOUD_SPEED = 3, 14    -- the clouds behind: how many, how fast they drift (scenery only)
G.INTRO, G.AGAIN = 7, 3            -- how long how it is played shows: as a run starts, and when it comes back
G.RIDER_EVERY = { 2.2, 4.2 }       -- a rider every this many seconds (between the two)
G.RIDER_SPEED = { 60, 80 }
G.RIDERS = 4                       -- riders in the lane at once, at most
G.SHOOTERS = 0.25                  -- how many riders throw a net at you as they pass
G.NET_SPEED, G.NET_EVERY, G.NETS = 190, 0.5, 3   -- a net's speed, how often one can be fired, how many fly at once
G.HIT = 13                         -- a net this close to a rider catches it
G.FOE_SPEED, G.FOE_HIT = 115, 11   -- the other side's nets: how fast, how close counts
G.CURVE = 150                      -- how hard a curving net or fireball bends on its way
G.WEAVE = 16                       -- how far a weaving net swings up and down
G.REACH = 7                        -- how close your mount (its middle) can come to a treetop or zeppelin: forgiving
G.DAZED = 1.2                      -- a hit fogs the net gun this long
G.DROP = 34                        -- a grounded rider floats down this fast
G.YOU, G.RIDER = 24, 18            -- sizes of your mount and a rider's
G.ME = 13                          -- your own portrait on your mount: how large, and where from its middle
G.ME_AT = { 3, 8 }
-- How it flies, drawn (none of it moves with fewer animations, and none of it is ever in the way):
G.WING, G.WING_AT = 44, { -3, 5 }  -- your mount's wings: how wide their picture is, where their root sits from its middle
G.GLIDE = 0.32                     -- held out and up a little as it glides (radians), rocking gently,
G.GLIDE_ROCK, G.GLIDE_BOB = 0.07, 1.2      -- and its body bobbing on the air this far
G.BEAT = 0.34                      -- a flap: one stroke of the wings, this long: up, then hard down, then back
G.WING_TINT = { gryphon = { 1, 0.9, 0.72 }, windrider = { 0.95, 0.72, 0.46 }, bat = { 0.52, 0.42, 0.5 } }
-- The net gun, in your hands: where the hand holding it sits from your mount's middle, how long it is drawn, and
-- where a net leaves it (the muzzle, from your mount's middle: the nets start there)
G.GUN_AT, G.GUN_W = { 9, 5 }, 22
G.MUZZLE = { 17, 6 }
G.RECOIL = 0.18                    -- it kicks up and back this long as a net leaves
-- Their riders bank into their weave, and a thrower draws back first, the net in hand, for this long: you see it
-- coming
G.WINDUP = 0.4
G.RIDER_WING = 30
G.WORTH = 5                        -- a catch is worth 1 flight gold, one more for each in a run, up to this
-- Lives: a run starts with these (Thick harness: more); after a hit nothing hits you for a moment
G.LIVES, G.GRACE = 3, 1.6
G.DOWN_WAIT = 1.2                  -- shot down: A flies the round again after this long
-- A fall (shot down) costs this share of the run's banked gold, and at least this much (never more than there is).
-- A share, not a set sum: it stings as much in round 12 as in round 2, three falls still leave more than half
-- of a good run, and a clean run beats one with falls that cleared as many rounds.
G.FALL_SHARE, G.FALL_LEAST = 0.15, 5
-- The board: every run's rounds cleared and gold, the best this many kept. At the flight's end it shows this
-- long (any button clears it sooner), this many rows in sight, going by this fast (rows a second) after a beat.
G.BOARD_SIZE = 25
G.GUILD_SIZE = 60                  -- guildmates' runs kept (the best of them), for the board shown at the flight's end
G.FANFARE, G.FANFARE_FADE = 10, 0.6
G.BOARD_ROWS, G.BOARD_SPEED, G.BOARD_BEAT = 5, 2.5, 1.2
-- Rounds: open sky for this long (the first, then each after), then the round's event, in turn
G.EVENT_FIRST, G.EVENT_EVERY = 30, 25
G.EVENTS = { "escort", "boss", "drake" }
G.HARDER, G.HARDEST = 0.15, 2      -- each round this much harder (more often, more of them), up to twice as hard
G.SHIP_W, G.SHIP_SPEED = 84, 22            -- your side's zeppelin: how wide, how fast it crosses
G.ESCORT_RIDERS = { 1.0, 1.8 }             -- riders come this often while it crosses
G.ESCORT_BONUS, G.ESCORT_LOSS = 12, 4      -- what seeing it across is worth, less this for each net on it
G.BOSS_W, G.BOSS_HP = 100, 8               -- their zeppelin: how wide, how many nets bring it down
G.BOSS_SHOT = { 1.4, 2.2 }                 -- it throws this often
G.PATTERNS = { "aimed", "lob", "fan", "wave" }   -- how: straight, curving, three in a fan, weaving (the first raid
                                                 -- of a run: the first three)
G.BOSS_TIME, G.BOSS_BONUS = 30, 25         -- it sails off after this long; bringing it down is worth this
G.DRAKE_W, G.DRAKE_HP = 90, 10             -- a drake: how wide, how many nets drive it off
G.DRAKE_EVERY = { 2.4, 3.4 }               -- between its attacks
G.DRAKE_INHALE = 0.8                       -- it draws breath first (its mouth glows): time to get clear
G.DRAKE_BREATH, G.DRAKE_SWEEP = 1.1, 36    -- a breath: this long, sweeping from this far above you to below (or up)
G.DRAKE_TIME, G.DRAKE_BONUS = 32, 30       -- it flies off after this long; driving it off is worth this
G.FIRE_SPEED, G.FIRE_HIT = 120, 8          -- its fire: how fast, how close counts
G.FIRES = 28                               -- fire in the lane at once, at most
-- Upgrades: three levels each, at these prices (a run's own gold has to do: the first within a few catches)
G.UPGRADES = {
    { key = "net", label = "Wider net", tip = "catches riders from further away", cost = { 10, 20, 35 } },
    { key = "reload", label = "Quick reload", tip = "fire again sooner, and one more net in the air", cost = { 10, 20, 35 } },
    { key = "harness", label = "Thick harness", tip = "one more life each run", cost = { 15, 30, 50 } },
}
-- The game's own sounds (nothing shipped): for each moment the first of these sound kits the client has (by its
-- name in SOUNDKIT, else its number), played as a sound effect, at the game's own volume for those. Moments that
-- come often (a flap, a net fired) stay quiet, and a hit is felt in the lane rather than heard.
G.SOUNDS = {
    catch = { "LOOT_WINDOW_COIN_SOUND", 120 },                                  -- coins: a rider netted, gold won
    cleared = { "IG_QUEST_LIST_COMPLETE", 878 },                                -- a round cleared
    down = { "IG_QUEST_LOG_ABANDON_QUEST", 846 },                               -- shot down
    landed = { "UI_SCENARIO_STAGE_END", "IG_QUEST_LIST_COMPLETE", 878 },        -- the flight's end
    first = { "UI_CHALLENGES_NEW_RECORD", "UI_SCENARIO_STAGE_END", "IG_QUEST_LIST_COMPLETE", 878 },   -- first on it
}
G.SOUND_GAP = 0.12                 -- (the same sound no sooner again than this)
G.KEYS = { "PAD1", "PAD3", "PAD4", "PADLSHOULDER", "PADRSHOULDER" }   -- A flap, X net, Y high altitude, LB, RB
G.START = "PAD4"                   -- the one button bound while the game is offered or away at high altitude

-- Flight gold: all you have earned, what you spent on upgrades, what was lost when shot down (what is left is
-- yours to spend), the most on one run, the board, and the upgrades bought
local function Count(old)
    local n = tonumber(old)
    return (n and n >= 0) and math.floor(n) or 0
end
ns.RegisterSaved("flightGold", Count)
ns.RegisterSaved("flightGoldSpent", Count)
ns.RegisterSaved("flightGoldLost", Count)
ns.RegisterSaved("flightGameBest", Count)

-- The board ranks runs by the rounds cleared, then by their gold; of two alike, the one flown first stays above
function G.Ranks(a, b)
    if a.rounds ~= b.rounds then return a.rounds > b.rounds end
    if a.score ~= b.score then return a.score > b.score end
    return (a.date or 0) < (b.date or 0)
end

local function Text(v) return (type(v) == "string" and v ~= "") and v or nil end

-- One run on the board, whole in itself (it can be sent as it is, and stands alone wherever it arrives):
--   name       who flew it, as the board shows them (on this client: the character's name; another player's
--              HUD may send a name of their own choosing)
--   character  the character that flew it;  class  its class file (for its colour)
--   rounds     rounds cleared;  score  the gold of those rounds;  deaths  times shot down
--   date       when it ended (time());  route  "From > To"
--   from       whose HUD it came from: "you" for a run flown on this account, else the guildmate who sent it
--   guild      (a guildmate's run only) the guild it arrived in
-- Anything else is left out, so what is saved stays small and plain. (Runs saved before these names: who, falls
-- and at are read as character, deaths and date.)
function G.Entry(r)
    if type(r) ~= "table" or not tonumber(r.rounds) or not tonumber(r.score) then return nil end
    local character = Text(r.character) or Text(r.who)
    return { name = Text(r.name) or character, character = character, class = Text(r.class),
             rounds = Count(r.rounds), score = Count(r.score), deaths = Count(r.deaths or r.falls),
             date = tonumber(r.date or r.at), route = Text(r.route), from = Text(r.from) or "you",
             guild = Text(r.guild) }
end

-- A list of runs, cleaned, ranked and no longer than it keeps
local function Ranked(old, keep, guildmates)
    local out = {}
    for _, r in ipairs(type(old) == "table" and old or {}) do
        local e = G.Entry(r)
        if e and (e.from ~= "you") == (guildmates and true or false) then out[#out + 1] = e end
    end
    table.sort(out, G.Ranks)
    while #out > keep do table.remove(out) end
    return out
end

-- Your runs (the old best on each route is left as it was, unread), and your guildmates' as they arrive
ns.RegisterSaved("flightGameBoard", function(old) return Ranked(old, G.BOARD_SIZE) end)
ns.RegisterSaved("flightGameGuild", function(old) return Ranked(old, G.GUILD_SIZE, true) end)
ns.RegisterSaved("flightGameUpgrades", function(old)
    local out = {}
    for _, u in ipairs(G.UPGRADES) do
        local n = type(old) == "table" and tonumber(old[u.key]) or 0
        out[u.key] = math.max(0, math.min(#u.cost, math.floor(n or 0)))
    end
    return out
end)

local function Random() return (G.random or math.random)() end
local function Fancy() return math.random() end           -- (for scenery: the game's own dice are left alone)
local function Between(range) return range[1] + (range[2] - range[1]) * Random() end
local function Sign() return Random() < 0.5 and 1 or -1 end

local function Plain(v) if ns.IsSecret(v) then return nil end return v end
local function OnTaxi()
    if type(UnitOnTaxi) ~= "function" then return false end
    local ok, on = pcall(UnitOnTaxi, "player")
    return ok and ns.Yes(on)
end

-- On a flight the flight bar shows (it is what the game is played under)
function G.Flying()
    local F = ns.Flights
    return F ~= nil and F.flight ~= nil and OnTaxi()
end

---------------------------------------------------------------------------
-- Flight gold and upgrades
---------------------------------------------------------------------------
-- Is this the easy game? (A run is what it was when it started; between runs, what the option says)
function G.Easy()
    if G.started then return G.easy and true or false end
    return ns.db and ns.db.flightGameEasy and true or false
end

-- All you ever earned and still have: less what you spent in the easy game and lost, less this round's gold
-- (not banked yet)
function G.Savings()
    local db = ns.db or {}
    return math.max(0, (db.flightGold or 0) - (db.flightGoldSpent or 0) - (db.flightGoldLost or 0) - (G.purse or 0))
end

-- Yours to spend on upgrades: this run's gold, less what the run spent; in the easy game, your savings
function G.Wallet()
    if G.Easy() then return G.Savings() end
    if not G.started then return 0 end
    return math.max(0, (G.gold or 0) - (G.runSpent or 0))
end

-- An upgrade's level: this run's; in the easy game, the one you keep
function G.Level(key)
    if not G.Easy() then return G.started and G.ups and tonumber(G.ups[key]) or 0 end
    local up = ns.db and ns.db.flightGameUpgrades
    return up and tonumber(up[key]) or 0
end

-- What each upgrade gives at a level: the net's reach, nets in the air at once, lives
function G.Value(key, lvl)
    if key == "net" then return G.HIT + 3 * lvl end
    if key == "reload" then return G.NETS + lvl end
    return G.LIVES + lvl
end

-- What the next level of it does, in numbers
function G.Effect(key, lvl)
    local a, b = G.Value(key, lvl), G.Value(key, lvl + 1)
    if key == "net" then return L["net reach %d to %d"]:format(a, b) end
    if key == "reload" then return L["%d to %d nets at once"]:format(a, b) end
    return L["%d to %d lives"]:format(a, b)
end

function G.Hit() return G.Value("net", G.Level("net")) end
function G.Nets() return G.Value("reload", G.Level("reload")) end
function G.Reload() return G.NET_EVERY - 0.08 * G.Level("reload") end
function G.Lives() return G.Value("harness", G.Level("harness")) end

-- The route this flight flies ("From > To"), when both ends are known
function G.Route()
    local F = ns.Flights
    local fl = F and F.flight
    return fl and F.Route and F.Route(fl.from, fl.to) or nil
end

---------------------------------------------------------------------------
-- Who comes the other way: the other side's peoples, on the other side's mounts. Their faces are the game's own
-- portraits of each people (its atlas where it has one, else its sheet of race icons).
---------------------------------------------------------------------------
G.PEOPLES = {
    Alliance = { mount = "gryphon", races = { "Human", "Dwarf", "NightElf", "Gnome" } },
    Horde = { mount = "windrider", races = { "Orc", "Scourge", "Tauren", "Troll" } },
}
local ATLAS_NAME = { Scourge = "undead", NightElf = "nightelf" }
G.RACE_SHEET = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Races"

-- Your side and theirs ("Horde" or "Alliance"); a player of no side yet flies with the Horde against the Alliance
function G.Sides()
    local ok, faction = false, nil
    if type(UnitFactionGroup) == "function" then ok, faction = pcall(UnitFactionGroup, "player") end
    faction = ok and Plain(faction) or nil
    if faction == "Alliance" then return "Alliance", "Horde" end
    return "Horde", "Alliance"
end

function G.Others()
    local _, theirs = G.Sides()
    return G.PEOPLES[theirs]
end

-- A people's face on a texture: true when the game had one
function G.Face(tex, race, female)
    local sex = female and "female" or "male"
    local atlas = "raceicon-" .. (ATLAS_NAME[race] or race:lower()) .. "-" .. sex
    if tex.SetAtlas and C_Texture and C_Texture.GetAtlasInfo then
        local ok, info = pcall(C_Texture.GetAtlasInfo, atlas)
        if ok and Plain(info) then
            tex:SetTexCoord(0, 1, 0, 1)
            tex:SetAtlas(atlas)
            return true
        end
    end
    local coords = type(RACE_ICON_TCOORDS) == "table" and RACE_ICON_TCOORDS[race:upper() .. "_" .. sex:upper()]
    if type(coords) == "table" and #coords >= 4 then
        tex:SetTexture(G.RACE_SHEET)
        tex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
        return true
    end
    return false
end

---------------------------------------------------------------------------
-- The game itself (no drawing here)
---------------------------------------------------------------------------
-- The clouds behind: scenery, never in the way
local function Cloud(x)
    return { x = x, y = G.H * (0.45 + 0.45 * Random()), w = 70 + 50 * Random() }
end

-- The sky as a round starts: you in the middle, nothing in the lane yet, open sky until the round's event, every
-- life (a new run's, or the same round flown again after a fall)
local function Fresh(self)
    self.y, self.vy = G.H / 2, 0
    self.things, self.riders, self.nets, self.foes, self.fires = {}, {}, {}, {}, {}
    self.phase, self.ship, self.boss, self.drake = "open", nil, nil, nil
    self.nextEvent = (self.roundNo or 1) == 1 and G.EVENT_FIRST or G.EVENT_EVERY
    self.lives, self.purse, self.streak = G.Lives(), 0, 0
    self.cool, self.dazed, self.grace, self.downAt = 0, 0, 0, nil
    self.nudge, self.scatter, self.giftAt = 0, 0, nil
    self.word, self.wordUntil, self.banner, self.bannerUntil = nil, nil, nil, nil
    self.shake, self.flash, self.flapAt, self.firedAt, self.smoke = 0, 0, nil, nil, 0
end

-- A new run: round one, every life, no gold yet
function G:NewRun()
    self.clouds = {}
    for i = 1, G.CLOUDS do self.clouds[i] = Cloud((i - 0.5) * (G.W / G.CLOUDS) + 30 * Random()) end
    self.easy = ns.db.flightGameEasy and true or false             -- (as the option stands now, for the whole run)
    self.ups, self.runSpent = {}, 0                                 -- this run's upgrades: none yet
    self.roundNo, self.clock = 1, 0
    Fresh(self)
    self.nextThing, self.nextRider = G.FIRST, G.FIRST + 0.6
    self.gold, self.grounded, self.fired, self.bumps, self.netted, self.burned = 0, 0, 0, 0, 0, 0
    self.falls, self.fallen, self.lost, self.fee = 0, 0, 0, 0
    self.fx, self.streaks, self.far = {}, {}, {}
    for i = 1, G.FAR do self.far[i] = { x = (i - 0.5) * (G.W + 60) / G.FAR - 30, h = 16 + 18 * Fancy() } end
    self.nextStreak = 0
    self.route = G.Route()
    self.toldBest = false
    self.started = true
end

-- One of the game's sounds for a moment of the game (Flight game: sounds). Returns the kit played, if any.
function G.Sound(moment)
    if not (ns.db and ns.db.flightGameSound ~= false) or type(PlaySound) ~= "function" then return nil end
    local now = GetTime and GetTime() or 0
    G.heard = G.heard or {}
    if G.heard[moment] and now - G.heard[moment] < G.SOUND_GAP then return nil end
    for _, kit in ipairs(G.SOUNDS[moment] or {}) do
        local id = kit
        if type(kit) == "string" then id = type(SOUNDKIT) == "table" and SOUNDKIT[kit] or nil end
        if type(id) == "number" then
            local ok, willPlay = pcall(PlaySound, id, "SFX")
            if ok and willPlay ~= false then                         -- (a client without that kit says false)
                G.heard[moment] = now
                return id
            end
        end
    end
    return nil
end

function G:Say(text, seconds)
    self.word, self.wordUntil = text, (GetTime() or 0) + (seconds or 1.5)
end

-- What just happened, drawn for a moment (never in the way): gold rising from a catch, and sparks
function G:Pop(x, y, text)
    local fx = self.fx
    if not fx then return end
    local n = 0
    for _, f in ipairs(fx) do if f.text then n = n + 1 end end
    if n >= G.POPS then return end
    fx[#fx + 1] = { text = text, x = x, y = y, vy = ns.Calm() and 0 or 16, age = 0, life = 1.1 }
end

function G:Burst(x, y, n, r, g, b)
    local fx = self.fx
    if not fx or ns.Calm() then return end
    for i = 1, n do
        if #fx >= G.SPARKS + G.POPS then return end
        local a, v = Fancy() * 6.283, 30 + 50 * Fancy()
        fx[#fx + 1] = { x = x, y = y, vx = math.cos(a) * v - 20, vy = math.sin(a) * v, age = 0, life = 0.3 + 0.3 * Fancy(),
                        r = r, g = g, b = b, size = 4 + 4 * Fancy() }
    end
end

-- Large, in the middle of the lane: a round cleared, shot down, a new run
function G:Banner(text, seconds)
    self.banner, self.bannerUntil, self.bannerAt = text, (GetTime() or 0) + (seconds or 2.5), GetTime() or 0
end

-- Each round a little harder than the last
function G:Hard()
    return math.min(G.HARDEST, 1 + G.HARDER * ((self.roundNo or 1) - 1))
end

-- Flight gold won: this run's, this round's (banked when the round is cleared), all you have earned, the most on
-- one run
function G:Earn(n)
    if n <= 0 then return end
    local db = ns.db
    self.gold = self.gold + n
    self.purse = (self.purse or 0) + n
    db.flightGold = (db.flightGold or 0) + n
    if self.easy then return end                                    -- (the easy game keeps no best)
    if self.gold > (db.flightGameBest or 0) then db.flightGameBest = self.gold end
end

-- Where your mount flies across the lane: G.X, edged forward or back with the left stick
function G:MountX()
    return G.X + (self.nudge or 0)
end

-- The left stick, sideways (-1 back to 1 forward; 0 at rest). Only read, never bound: on a flight it moves nothing
-- of the game's.
function G.Stick()
    local P = C_GamePad
    if type(P) ~= "table" or type(P.GetDeviceMappedState) ~= "function" then return 0 end
    local ok, state = pcall(P.GetDeviceMappedState)
    if not ok or type(state) ~= "table" or type(state.sticks) ~= "table" then return 0 end
    local stick = state.sticks[1]
    local x = type(stick) == "table" and Plain(stick.x) or nil
    if type(x) ~= "number" or math.abs(x) < G.STICK_DEAD then return 0 end
    return math.max(-1, math.min(1, x))
end

function G:Flap()
    if self.state ~= "playing" or self.phase == "down" then return false end
    self.vy = G.FLAP
    self.flapAt = self.clock
    if self.fx and not ns.Calm() and #self.fx < G.SPARKS then             -- a puff of air under the wings
        self.fx[#self.fx + 1] = { x = self:MountX() - 4, y = self.y - 9, vx = -G.SPEED, vy = -26, age = 0, life = 0.35,
                                  r = 0.85, g = 0.92, b = 1, size = 7, puff = true }
    end
    return true
end

function G:Fire()
    if self.state ~= "playing" or self.phase == "down" or self.cool > 0 or self.dazed > 0
            or #self.nets >= G.Nets() * ((self.scatter or 0) > 0 and 3 or 1) then
        return false
    end
    local x, y = self:MountX() + G.MUZZLE[1], self.y + G.MUZZLE[2]  -- (out of your net gun's mouth)
    self.nets[#self.nets + 1] = { x = x, y = y, spin = 0, from = x }
    if (self.scatter or 0) > 0 then                                 -- scatter nets: two more, spreading up and down
        self.nets[#self.nets + 1] = { x = x, y = y, vy = G.SCATTER_SPREAD, spin = 0, from = x }
        self.nets[#self.nets + 1] = { x = x, y = y, vy = -G.SCATTER_SPREAD, spin = 0, from = x }
    end
    self:Burst(x + 2, y, 3, 0.9, 0.95, 1)                           -- (a puff at the muzzle)
    self.cool = G.Reload()
    self.firedAt = self.clock
    self.fired = self.fired + 1
    return true
end

function G:Ground(r)
    r.down, r.fall, r.downAt = true, G.DROP, self.clock
    self.streak = self.streak + 1
    self.grounded = self.grounded + 1
    local worth = math.min(G.WORTH, self.streak)
    self:Pop(r.x, r.y + 12, ("+%d"):format(worth))
    self:Burst(r.x, r.y, 6, 1, 0.84, 0.45)
    G.Sound("catch")
    if not self:Earn(worth) then self:Say(L["Grounded! +%d"]:format(worth)) end
end

-- What a fall costs, of this much banked gold: a share, at least a little, never more than there is
function G.Fee(banked)
    banked = math.max(0, banked or 0)
    return math.min(banked, math.max(G.FALL_LEAST, math.floor(banked * G.FALL_SHARE + 0.5)))
end

-- Shot down: the round's unbanked gold goes with the round, and the fall costs a share of what was banked (both
-- said plainly); A flies the same round again from its start, the upgrades kept
function G:ShotDown()
    local lost = self.purse or 0
    local fee = G.Fee(self.gold - lost)
    ns.db.flightGoldLost = (ns.db.flightGoldLost or 0) + lost + fee
    self.gold = math.max(0, self.gold - lost - fee)
    self.purse, self.lost, self.fee = 0, lost, fee
    self.falls = (self.falls or 0) + 1
    self.fallen = (self.fallen or 0) + fee
    self.phase, self.downAt = "down", self.clock
    self.ship, self.boss, self.drake = nil, nil, nil
    self.foes, self.fires, self.nets = {}, {}, {}
    self.scatter = 0
    self.word, self.wordUntil = nil, nil
    self:Banner(fee > 0 and L["Shot down! The fall costs %d gold"]:format(fee) or L["Shot down!"], 3)
    if lost > 0 then self:Say(L["The round's %d unbanked gold is lost too"]:format(lost), 3) end
    G.Sound("down")
    ns.Note("flight game: shot down in round %d, the fall cost %d, %d unbanked lost, %d gold left", self.roundNo,
        fee, lost, self.gold)
end

-- A hit: a bump, a net on you or fire. It costs a life (not while you blink after the last one) and fogs the net
-- gun a moment; the last life lost, you are shot down.
function G:Hurt(why)
    if self.grace > 0 or self.phase == "down" then return false end
    self.lives = self.lives - 1
    self.grace, self.dazed = G.GRACE, G.DAZED
    self.shake, self.flash = G.SHAKE, G.FLASH
    local x = self:MountX()
    if why == "fire" then self:Burst(x, self.y, 7, 1, 0.55, 0.2) else self:Burst(x, self.y, 7, 1, 0.5, 0.45) end
    self.streak = 0
    if why == "bump" then self.bumps = self.bumps + 1
    elseif why == "net" then self.netted = self.netted + 1
    else self.burned = self.burned + 1 end
    if self.lives <= 0 then
        self.lives = 0
        self:ShotDown()
        return true
    end
    if why == "bump" then self:Say(L["Bumped! Lives left: %d"]:format(self.lives))
    elseif why == "net" then self:Say(L["Netted! Lives left: %d"]:format(self.lives))
    else self:Say(L["Scorched! Lives left: %d"]:format(self.lives)) end
    return true
end

-- Your side's zeppelin, flown through or alongside: no harm done, and now and then (never twice in a short while)
-- its crew hands you something. A life when you are short of one, else a life or scatter nets for a while; scatter
-- nets when your lives are all drawn already.
function G:Gift(z)
    if self.phase == "down" or (self.giftAt and self.clock - self.giftAt < G.GIFT_WAIT) or Random() >= G.GIFT then
        return false
    end
    self.giftAt = self.clock
    self:Burst(z.x, z.y, 6, 0.6, 0.9, 1)
    local x = self:MountX()
    if self.lives < G.LIFE_SLOTS and (self.lives < G.Lives() or Random() < 0.5) then
        self.lives = self.lives + 1
        self:Pop(x, self.y + 14, "+1")
        self:Say(L["Your side's zeppelin: one more life!"], 2.5)
        ns.Note("flight game: a life from your side's zeppelin")
        return "life"
    end
    self.scatter = G.SCATTER_TIME
    self:Say(L["Your side's zeppelin: scatter nets for %d seconds!"]:format(G.SCATTER_TIME), 2.5)
    ns.Note("flight game: scatter nets from your side's zeppelin")
    return "scatter"
end

-- Shot down, A again: the same round from its start, every life back; the run's gold (less the fall) and its
-- upgrades kept
function G:Again()
    if self.phase ~= "down" or self.clock - (self.downAt or 0) < G.DOWN_WAIT then return false end
    Fresh(self)
    self.nextThing, self.nextRider = 1.5, 2
    self:Banner(L["Round %d"]:format(self.roundNo), 2)
    ns.Note("flight game: round %d again", self.roundNo)
    return true
end

-- The upgrades: LB chooses the next one (and says what it does), RB buys the one chosen
function G:Next()
    self.pick = self.pick % #G.UPGRADES + 1
    local u = G.UPGRADES[self.pick]
    local lvl = G.Level(u.key)
    local text = ("%s: %s"):format(L[u.label], L[u.tip])
    if lvl < #u.cost then text = ("%s (%s)"):format(text, G.Effect(u.key, lvl)) end
    self:Say(text, 3)
end

function G:Buy()
    local u = G.UPGRADES[self.pick]
    local lvl = G.Level(u.key)
    if lvl >= #u.cost then
        self:Say(L["%s is fully upgraded"]:format(L[u.label]), 2)
        return false
    end
    local cost, have = u.cost[lvl + 1], G.Wallet()
    if have < cost then
        self:Say(L["%d more flight gold for that"]:format(cost - have), 2)
        return false
    end
    local effect = G.Effect(u.key, lvl)
    if G.Easy() then                                                -- kept, and paid for out of your savings
        ns.db.flightGoldSpent = (ns.db.flightGoldSpent or 0) + cost
        ns.db.flightGameUpgrades[u.key] = lvl + 1
    else                                                            -- the run's, paid for with the run's gold
        self.runSpent = (self.runSpent or 0) + cost
        self.ups = self.ups or {}
        self.ups[u.key] = lvl + 1
    end
    if u.key == "harness" and self.started and self.phase ~= "down" then self.lives = self.lives + 1 end   -- (now)
    self:Say(L["%s %d: %s"]:format(L[u.label], lvl + 1, effect), 3)
    ns.Note("flight game: bought %s %d for %d", u.key, lvl + 1, cost)
    return true
end

-- A treetop: { kind = "tree", x, top (how tall it rises), w }. Drawn as tall as it rises (its picture is twice as
-- tall as it is wide), so a taller one is a larger tree, not a stretched one.
local function Tree(x, top)
    return { kind = "tree", x = x, top = top, w = (top + 4) / 2 }
end
-- Whose zeppelin drifts by: mostly the goblins', now and then the Horde's or the Alliance's
local function Side()
    local r = Random()
    if r < G.NEUTRAL then return "neutral" end
    return r < G.NEUTRAL + (1 - G.NEUTRAL) / 2 and "Horde" or "Alliance"
end
-- A zeppelin: { kind = "zeppelin", side, x, y (the middle of its envelope), w, h, drift, base, phase }
local function Zeppelin(x, y, w, drift, side)
    return { kind = "zeppelin", side = side or Side(), x = x, y = y, base = y, w = w, h = w / 2, drift = drift,
             phase = Random() * 6.28 }
end

-- What comes next, and when: a treetop alone, a zeppelin alone, or a treetop with a zeppelin over it and a gap
-- to fly through. Each leaves a way past.
function G:Spawn()
    local r = Random()
    local at = G.W + 40
    if r < G.PAIR then
        local top = Between(G.PAIR_TREE)
        local w = Between(G.ZEP_W)
        local gap = Between(G.GAP)
        self.things[#self.things + 1] = Tree(at, top)
        self.things[#self.things + 1] = Zeppelin(at, top + gap + w / 2 * 0.3, w, 0)   -- (keeps pace: the gap stays)
    elseif r < G.PAIR + (1 - G.PAIR) * G.LONE_ZEP then
        self.things[#self.things + 1] = Zeppelin(at, Between(G.ZEP_Y), Between(G.ZEP_W), Between(G.DRIFT))
    else
        self.things[#self.things + 1] = Tree(at, Between(G.TREE))
    end
    while #self.things > G.THINGS do table.remove(self.things, 1) end
end

-- Is your mount (its middle at x, else G.X, and y) touching it? Forgiving: the canopy is taken narrower than drawn,
-- the zeppelin is its envelope only. (pad: this much further out still counts)
function G.Touches(t, y, pad, x)
    local dx = math.abs(t.x - (x or G.X))
    local reach = G.REACH + (pad or 0)
    if t.kind == "tree" then
        return dx < t.w * 0.36 + reach and y < t.top + reach - 4
    end
    local a, b = t.w * 0.42 + reach, t.h * 0.3 + reach
    local dy = y - t.y
    return (dx / a) ^ 2 + (dy / b) ^ 2 < 1
end

-- Is this point on a zeppelin's envelope (or a drake's body)?
local function OnEnvelope(z, x, y, pad)
    local a, b = z.w * 0.45 + (pad or 0), z.h * 0.32 + (pad or 0)
    return ((x - z.x) / a) ^ 2 + ((y - z.y) / b) ^ 2 < 1
end

-- Something thrown left, from (x, y), that reaches the height ty as it reaches tx: straight, or bending on its
-- way (curve: how hard, up or down), or weaving up and down (weave: how far)
local function Shot(list, speed, x, y, tx, ty, curve, weave)
    local t = math.max(20, x - tx) / speed
    local ay = curve or 0
    local s = { x = x, y = y, cy = y, vx = speed, vy = (ty - y - 0.5 * ay * t * t) / t, ay = ay, amp = weave or 0,
                t = 0, spin = 0 }
    list[#list + 1] = s
    return s
end

-- A net of theirs, at you or at your side's zeppelin
local function Throw(self, x, y, tx, ty, at, curve, weave)
    Shot(self.foes, G.FOE_SPEED, x, y, tx, ty, curve, weave).at = at
end

-- Its way along: a little further left, bending or weaving as it was thrown
local function Fly(s, dt)
    s.t = (s.t or 0) + dt
    s.x = s.x - (s.vx or G.FOE_SPEED) * dt
    s.vy = (s.vy or 0) + (s.ay or 0) * dt
    s.cy = (s.cy or s.y) + s.vy * dt
    s.y = s.cy + (s.amp or 0) * math.sin(s.t * 7)
end

-- Their zeppelin throws: straight at you, curving, three in a fan, or weaving
local function Volley(self, b)
    local kind = G.PATTERNS[math.floor(Random() * b.patterns) + 1] or "aimed"
    local x, y, me = b.x - b.w * 0.4, b.y, self:MountX()
    if kind == "fan" then
        for _, dy in ipairs({ -36, 0, 36 }) do Throw(self, x, y, me, self.y + dy, "you") end
    elseif kind == "lob" then
        Throw(self, x, y, me, self.y, "you", Sign() * G.CURVE)
    elseif kind == "wave" then
        Throw(self, x, y, me, self.y, "you", 0, G.WEAVE)
    else
        Throw(self, x, y, me, self.y, "you")
    end
    b.last = kind
end

-- The drake's mouth (its head is at its left)
local function Mouth(d)
    return d.x - d.w * 0.46, d.y + d.h * 0.08
end

-- Something to get through, ending each round: an escort, a raid, a drake, in turn
function G:BeginEvent(kind)
    kind = kind or G.EVENTS[((self.roundNo or 1) - 1) % #G.EVENTS + 1]
    local mine, theirs = G.Sides()
    local cycle = math.floor(((self.roundNo or 1) - 1) / #G.EVENTS)       -- (each time round, a tougher one)
    if kind == "escort" then
        local w = G.SHIP_W
        self.ship = { kind = "zeppelin", side = mine, x = G.W + w / 2, y = G.H * 0.62, base = G.H * 0.62, w = w,
                      h = w / 2, hits = 0, phase = 0 }
        self.phase = "escort"
        self.nextRider = 0.8
        self:Say(L["Your side's zeppelin: keep their nets off it!"], 3)
    elseif kind == "boss" then
        local w = G.BOSS_W
        local hp = G.BOSS_HP + 3 * cycle
        self.boss = { kind = "zeppelin", side = theirs, x = G.W + w / 2, y = G.H / 2, w = w, h = w / 2,
                      hp = hp, full = hp, shot = 2.5, time = 0, patterns = cycle > 0 and #G.PATTERNS or 3 }
        self.phase = "boss"
        self:Say(L["Their zeppelin: net it down before it nets you!"], 3)
    else
        local w = G.DRAKE_W
        local hp = G.DRAKE_HP + 3 * cycle
        self.drake = { x = G.W + w / 2, y = G.H / 2, w = w, h = w / 2, hp = hp, full = hp, time = 0, wait = 2.2,
                       attacks = 0 }
        self.phase = "drake"
        self:Say(L["A drake! Dodge its fire, and net it to drive it off"], 3)
    end
end

-- The round's event is over: the round is cleared, its gold banked, a life back, and on to the next
function G:EndEvent(text)
    self.phase, self.ship, self.boss, self.drake = "open", nil, nil, nil
    self.nextEvent = G.EVENT_EVERY
    self.nextThing = math.max(self.nextThing, 1.2)
    local banked = self.purse or 0
    self.purse = 0
    self.lives = math.min(math.max(G.Lives(), self.lives), self.lives + 1)
    if text then self:Say(text, 3) end
    self:Banner(L["Round %d cleared: %d gold banked"]:format(self.roundNo, banked), 3)
    G.Sound("cleared")
    ns.Note("flight game: round %d cleared, %d banked", self.roundNo, banked)
    -- past your best on the board (said once a run; the easy game keeps no place on it)
    local best = G.Best()
    if not self.easy and not self.toldBest and best and self.roundNo > best.rounds then
        self.toldBest = true
        self:Say(L["Past your best: rounds cleared %d"]:format(self.roundNo), 3)
    end
    self.roundNo = self.roundNo + 1
end

---------------------------------------------------------------------------
-- The board: every run, whatever the route or the character, ranked by the rounds cleared, then by gold
---------------------------------------------------------------------------
-- Your best run on it (flown on this account)
function G.Best()
    for _, r in ipairs(ns.db and ns.db.flightGameBoard or {}) do
        if r.from == "you" then return r end
    end
    return nil
end

-- Who you are, for the board: your character's name and class (where the game says)
local function Who()
    local name, class
    if type(UnitName) == "function" then
        local ok, n = pcall(UnitName, "player")
        name = ok and Plain(n) or nil
    end
    if type(UnitClass) == "function" then
        local ok, _, file = pcall(UnitClass, "player")
        class = ok and Plain(file) or nil
    end
    return Text(name), Text(class)
end

-- The guild you are in now (nil out of one)
function G.GuildName()
    if type(GetGuildInfo) ~= "function" then return nil end
    local ok, name = pcall(GetGuildInfo, "player")
    return ok and Text(Plain(name)) or nil
end

-- Your runs, as they are kept: each whole in itself, ready to be sent as it is
function G.Mine()
    return ns.db and ns.db.flightGameBoard or {}
end

-- Runs a guildmate's HUD sent (from: who sent them; guild: the guild they came in, else yours now). Each is
-- cleaned, marked as theirs (never as yours, whatever it says), and kept once however often it comes; the best
-- G.GUILD_SIZE are kept. Nothing is sent from here. Returns how many new ones were kept. (Just after logging in
-- the game may not say your guild yet: such runs are kept without one and take it when the board is next read.)
function G.TakeRuns(from, runs, guild)
    from, guild = Text(from), Text(guild) or G.GuildName()
    if not from or from == "you" or type(runs) ~= "table" or not ns.db then return 0 end
    local kept, added = ns.db.flightGameGuild, {}
    for _, r in ipairs(runs) do
        local e = G.Entry(r)
        if e then
            e.from, e.guild = from, guild
            local seen = false
            for _, k in ipairs(kept) do
                if k.from == from and k.character == e.character and k.date == e.date and k.rounds == e.rounds
                        and k.score == e.score then
                    seen = true
                    break
                end
            end
            if not seen then
                kept[#kept + 1] = e
                added[e] = true
            end
        end
    end
    table.sort(kept, G.Ranks)
    while #kept > G.GUILD_SIZE do table.remove(kept) end
    local n = 0
    for _, r in ipairs(kept) do if added[r] then n = n + 1 end end
    if n > 0 then ns.Note("flight game: %d runs from %s (%s)", n, from, tostring(guild)) end
    return n
end

-- The board as it is shown: your runs and your guildmates' (of the guild you are in now), ranked together
function G.Board()
    local list = {}
    for _, r in ipairs(G.Mine()) do list[#list + 1] = r end
    local guild = G.GuildName()
    if guild then
        for _, r in ipairs(ns.db and ns.db.flightGameGuild or {}) do
            r.guild = r.guild or guild                          -- (heard before the game said your guild)
            if r.guild == guild then list[#list + 1] = r end
        end
    end
    table.sort(list, G.Ranks)
    return list
end

-- The run as it ends, on the board: the rounds it cleared and its banked gold. The round it was in when the
-- flight landed is not finished: its gold is bonus gold, yours but not on the board. Returns the run's entry
-- (nil when it is not among your best kept, or not on it at all); its place on the board as shown is G.place.
function G:Record()
    local db = ns.db
    local board = db.flightGameBoard
    self.bonus = self.phase ~= "down" and (self.purse or 0) or 0
    self.place, self.entry = nil, nil
    local rounds, score = (self.roundNo or 1) - 1, math.max(0, (self.gold or 0) - self.bonus)
    if self.easy or (rounds <= 0 and score <= 0) then return nil end
    local character, class = Who()
    local entry = G.Entry({ character = character, class = class, rounds = rounds, score = score,
                            deaths = self.falls, date = type(time) == "function" and time() or nil,
                            route = self.route, from = "you" })
    board[#board + 1] = entry
    table.sort(board, G.Ranks)
    while #board > G.BOARD_SIZE do table.remove(board) end
    local kept = false
    for _, r in ipairs(board) do if r == entry then kept = true end end
    if not kept then return nil end
    self.entry = entry
    for i, r in ipairs(G.Board()) do if r == entry then self.place = i end end
    ns.Note("flight game: on the board at %s (%d rounds, %d gold, %d deaths, %d bonus)", tostring(self.place),
        rounds, score, self.falls or 0, self.bonus)
    return entry
end

-- The drake: comes in, draws breath (its mouth glows), then breathes a sweep of fire across where you were, or
-- throws two fireballs that curve in on you; it flies off in the end, or sooner when netted enough
local function StepDrake(self, d, dt, hard)
    d.time = d.time + dt
    if d.fled then
        d.x, d.y = d.x + 70 * dt, d.y + 45 * dt
        if d.y > G.H + d.h then self:EndEvent() end
        return
    end
    if d.time > G.DRAKE_TIME and not d.breath then d.leaving, d.inhale = true, nil end
    if d.leaving then
        d.x, d.y = d.x + 60 * dt, d.y + 20 * dt
        if d.x > G.W + d.w then self:EndEvent(L["The drake flies off"]) end
        return
    end
    d.x = math.max(G.W - 56, d.x - 45 * dt)
    if not (d.inhale or d.breath) then d.y = G.H / 2 + math.sin(d.time * 0.6) * (G.H / 2 - 36) end
    local mx, my = Mouth(d)
    if d.inhale then
        d.inhale = d.inhale - dt
        if d.inhale <= 0 then
            d.inhale = nil
            if d.attacks % 2 == 1 then                       -- a breath, sweeping across where you were
                d.breath, d.puff = G.DRAKE_BREATH, 0
                d.from, d.to = d.aim + d.dir * G.DRAKE_SWEEP, d.aim - d.dir * G.DRAKE_SWEEP
            else                                             -- two fireballs, bending in from above and below
                for _, way in ipairs({ 1, -1 }) do
                    Shot(self.fires, G.FIRE_SPEED * 0.85, mx, my, self:MountX(), self.y, way * G.CURVE).big = true
                end
                d.wait = Between(G.DRAKE_EVERY) / hard
            end
        end
    elseif d.breath then
        d.breath = d.breath - dt
        d.puff = d.puff - dt
        while d.puff <= 0 do
            local p = 1 - math.max(0, d.breath) / G.DRAKE_BREATH
            if #self.fires < G.FIRES then
                Shot(self.fires, G.FIRE_SPEED, mx, my, self:MountX(), d.from + (d.to - d.from) * p)
            end
            d.puff = d.puff + 0.06
        end
        if d.breath <= 0 then
            d.breath = nil
            d.wait = Between(G.DRAKE_EVERY) / hard
        end
    elseif d.x <= G.W - 54 then
        d.wait = d.wait - dt
        if d.wait <= 0 then
            d.attacks = d.attacks + 1
            d.inhale, d.aim, d.dir = G.DRAKE_INHALE, self.y, Sign()
        end
    end
end

function G:Step(dt)
    local calm = ns.Calm()
    local down = self.phase == "down"
    local hard = self:Hard()
    self.clock = self.clock + dt
    -- you: a flap lifts, and it sinks again on its own; the lane's top and bottom only hold it in
    self.vy = math.max(-G.FALL, self.vy - G.GRAVITY * dt)
    self.y = self.y + self.vy * dt
    if self.y < G.EDGE then
        self.y, self.vy = G.EDGE, 0
    elseif self.y > G.H - G.EDGE then
        self.y, self.vy = G.H - G.EDGE, math.min(self.vy, 0)
    end
    -- the left stick edges you a little forward or back (and you stay where it left you)
    if not down then
        local push = G.Stick()
        if push ~= 0 then
            self.nudge = math.max(-G.NUDGE, math.min(G.NUDGE, (self.nudge or 0) + push * G.NUDGE_SPEED * dt))
        end
    end
    local me = self:MountX()
    self.cool = math.max(0, self.cool - dt)
    self.dazed = math.max(0, self.dazed - dt)
    self.grace = math.max(0, self.grace - dt)
    self.scatter = math.max(0, (self.scatter or 0) - dt)
    -- scenery, and what just happened (drawing only: nothing here is ever in the way)
    self.shake, self.flash = math.max(0, (self.shake or 0) - dt), math.max(0, (self.flash or 0) - dt)
    local fx = self.fx or {}
    for i = #fx, 1, -1 do
        local f = fx[i]
        f.age = f.age + dt
        f.x, f.y = f.x + (f.vx or 0) * dt, f.y + (f.vy or 0) * dt
        if f.age >= f.life then table.remove(fx, i) end
    end
    if not calm then
        for _, h in ipairs(self.far or {}) do                              -- the far treeline goes by slowly
            h.x = h.x - G.SPEED * G.FAR_SPEED * dt
            if h.x < -30 then h.x, h.h = h.x + G.W + 60, 16 + 18 * Fancy() end
        end
        local streaks = self.streaks or {}
        self.nextStreak = (self.nextStreak or 0) - dt
        if self.nextStreak <= 0 and #streaks < G.STREAKS then               -- wind, faster round by round
            self.nextStreak = (0.3 + 0.7 * Fancy()) / hard
            streaks[#streaks + 1] = { x = G.W + 30, y = 8 + (G.H - 16) * Fancy(), v = (200 + 140 * Fancy()) * hard,
                                      w = 16 + 26 * Fancy() }
        end
        for i = #streaks, 1, -1 do
            local s = streaks[i]
            s.x = s.x - s.v * dt
            if s.x < -s.w then table.remove(streaks, i) end
        end
        local b = self.boss
        if b and b.down then                                               -- their zeppelin smokes on its way down
            self.smoke = (self.smoke or 0) - dt
            if self.smoke <= 0 and #fx < G.SPARKS then
                self.smoke = 0.12
                fx[#fx + 1] = { x = b.x + (Fancy() - 0.5) * b.w * 0.5, y = b.y, vx = 14, vy = 30, age = 0, life = 0.8,
                                r = 0.5, g = 0.5, b = 0.55, size = 10, puff = true }
            end
        end
    end
    -- the clouds behind drift slowly (and stand still with fewer animations)
    if not calm then
        for i, c in ipairs(self.clouds) do
            c.x = c.x - G.CLOUD_SPEED * dt
            if c.x < -c.w / 2 then self.clouds[i] = Cloud(G.W + c.w / 2 + 20 * Random()) end
        end
    end
    -- open sky for a while, then the round's event
    if self.phase == "open" then
        self.nextEvent = self.nextEvent - dt
        if self.nextEvent <= 0 then self:BeginEvent() end
    end
    -- treetops and zeppelins come by (not while something is happening), more often round by round
    if self.phase == "open" then
        self.nextThing = self.nextThing - dt
        if self.nextThing <= 0 then
            self:Spawn()
            self.nextThing = Between(G.SPACING) / math.sqrt(hard)
        end
    end
    local mine = G.Sides()
    for i = #self.things, 1, -1 do
        local t = self.things[i]
        t.x = t.x - (G.SPEED + (t.drift or 0)) * dt
        if t.kind == "zeppelin" then
            t.y = calm and t.base or (t.base + math.sin(self.clock * 1.1 + t.phase) * (t.drift > 0 and 4 or 0))
        end
        if t.x < -t.w then
            table.remove(self.things, i)
        elseif t.kind == "zeppelin" and t.side == mine then            -- your side's: a friend, never a bump
            if not t.met and not down and G.Touches(t, self.y, G.ALONGSIDE, me) then
                t.met = true
                self:Gift(t)
            end
        elseif not t.bumped and not down and G.Touches(t, self.y, nil, me) then
            t.bumped = true
            self:Hurt("bump")
        end
    end
    -- your side's zeppelin crosses slowly
    local ship = self.ship
    if ship then
        ship.x = ship.x - G.SHIP_SPEED * dt
        ship.y = calm and ship.base or (ship.base + math.sin(self.clock * 0.9) * 3)
        if ship.x < -ship.w / 2 then
            local bonus = math.max(0, G.ESCORT_BONUS - G.ESCORT_LOSS * ship.hits)
            self:Earn(bonus)
            self:EndEvent(bonus > 0 and L["Seen safely across: +%d"]:format(bonus) or L["It made it across, tangled"])
        end
    end
    -- their zeppelin comes in, throws at you, and sails off in the end (or goes down under its parachutes)
    local boss = self.boss
    if boss then
        boss.time = boss.time + dt
        if boss.down then
            boss.x, boss.y = boss.x - G.SPEED * 0.5 * dt, boss.y - 22 * dt
            if boss.y < -boss.h then self:EndEvent() end
        elseif boss.time > G.BOSS_TIME then
            boss.x, boss.y = boss.x + 50 * dt, boss.y + 16 * dt
            if boss.x > G.W + boss.w then self:EndEvent(L["Their zeppelin sails off"]) end
        else
            boss.x = math.max(G.W - 64, boss.x - 40 * dt)
            boss.y = G.H / 2 + math.sin(boss.time * 0.7) * (G.H / 2 - 36)
            boss.shot = boss.shot - dt
            if boss.shot <= 0 and boss.x <= G.W - 60 then
                Volley(self, boss)
                boss.shot = Between(G.BOSS_SHOT) / hard
            end
        end
    end
    if self.drake then StepDrake(self, self.drake, dt, hard) end
    -- riders come the other way (more of them while your side's zeppelin crosses, none in a raid or with a drake)
    if self.phase == "open" or self.phase == "escort" then
        self.nextRider = self.nextRider - dt
        if self.nextRider <= 0 then
            self.nextRider = Between(self.phase == "escort" and G.ESCORT_RIDERS or G.RIDER_EVERY) / hard
            if #self.riders < G.RIDERS then
                local who = G.Others()
                local race = who.races[math.floor(Random() * #who.races) + 1] or who.races[1]
                local mount = (race == "Scourge" and Random() < 0.5) and "bat" or who.mount
                local base = 16 + (G.H - 32) * Random()
                self.riders[#self.riders + 1] = { x = G.W + 12, y = base, base = base, speed = Between(G.RIDER_SPEED),
                    race = race, female = Random() < 0.5, mount = mount, phase = Random() * 6.28,
                    shooter = Random() < G.SHOOTERS * hard }
            end
        end
    end
    for i = #self.riders, 1, -1 do
        local r = self.riders[i]
        if r.down then                              -- grounded: down under its parachute, drifting with the wind
            r.x = r.x - G.SPEED * dt
            r.y = r.y - r.fall * dt
            if r.y < -16 then table.remove(self.riders, i) end
        else
            r.x = r.x - r.speed * dt
            r.y = calm and r.base or (r.base + math.sin(self.clock * 1.6 + r.phase) * 6)
            -- a net at your side's zeppelin, or at you: drawn back first, the net in hand (G.WINDUP), then thrown
            -- (the throw starts that much further off, so you have as long to get clear as before)
            local lead = (r.speed or 0) * G.WINDUP
            if not r.threw and not down then
                if ship and r.x > ship.x and r.x - ship.x < 120 + lead then
                    r.threw, r.windup, r.aim = true, G.WINDUP, "ship"
                elseif r.shooter and r.x - me < 150 + lead and r.x - me > 60 + lead then
                    r.threw, r.windup, r.aim = true, G.WINDUP, "you"      -- (from the third round some curve)
                    r.curve = (self.roundNo >= 3 and Random() < 0.4) and Sign() * G.CURVE * 0.7 or nil
                end
            end
            if r.windup then
                r.windup = r.windup - dt
                if down then
                    r.windup = nil
                elseif r.windup <= 0 then
                    r.windup = nil
                    r.thrownAt = self.clock
                    if r.aim == "ship" and ship then Throw(self, r.x - 8, r.y, ship.x, ship.y, "ship")
                    elseif r.aim == "you" then Throw(self, r.x - 8, r.y, me, self.y, "you", r.curve) end
                end
            end
            if r.x < -14 then table.remove(self.riders, i) end
        end
    end
    -- their nets fly left: on you they cost a life, on your side's zeppelin they cost the escort's reward
    for i = #self.foes, 1, -1 do
        local f = self.foes[i]
        Fly(f, dt)
        f.spin = f.spin + dt * 5
        if not down and self.grace <= 0 and math.abs(f.x - me) < G.FOE_HIT and math.abs(f.y - self.y) < G.FOE_HIT then
            table.remove(self.foes, i)
            self:Hurt("net")
            if self.phase == "down" then break end          -- (shot down: every net is gone)
        elseif ship and f.at == "ship" and OnEnvelope(ship, f.x, f.y) then
            table.remove(self.foes, i)
            ship.hits = ship.hits + 1
            self:Say(L["A net on your side's zeppelin"])
        elseif f.x < -10 or f.y < -10 or f.y > G.H + 10 then
            table.remove(self.foes, i)
        end
    end
    if self.phase == "down" then down = true end          -- (shot down just now)
    -- the drake's fire: nothing stops it but getting out of the way
    for i = #self.fires, 1, -1 do
        local f = self.fires[i]
        Fly(f, dt)
        local reach = f.big and G.FIRE_HIT + 2 or G.FIRE_HIT
        if not down and self.grace <= 0 and (f.x - me) ^ 2 + (f.y - self.y) ^ 2 < reach * reach then
            table.remove(self.fires, i)
            self:Hurt("fire")
            if self.phase == "down" then break end          -- (shot down: the fire is gone)
        elseif f.x < -10 or f.y < -14 or f.y > G.H + 14 then
            table.remove(self.fires, i)
        end
    end
    -- your nets fly ahead: a rider, a net of theirs, their zeppelin or the drake
    local reach = G.Hit()
    local drake = self.drake
    for i = #self.nets, 1, -1 do
        local n = self.nets[i]
        n.x = n.x + G.NET_SPEED * dt
        n.y = n.y + (n.vy or 0) * dt
        n.spin = n.spin + dt * 6
        local done = false
        for _, r in ipairs(self.riders) do
            if not r.down and math.abs(r.x - n.x) < reach and math.abs(r.y - n.y) < reach then
                self:Ground(r)
                done = true
                break
            end
        end
        if not done then
            for j, f in ipairs(self.foes) do
                if math.abs(f.x - n.x) < G.FOE_HIT + 2 and math.abs(f.y - n.y) < G.FOE_HIT + 2 then
                    self:Burst(f.x, f.y, 3, 0.85, 0.92, 1)
                    table.remove(self.foes, j)
                    done = true
                    break
                end
            end
        end
        if not done and boss and not boss.down and boss.time <= G.BOSS_TIME and OnEnvelope(boss, n.x, n.y) then
            done = true
            boss.hp, boss.hitAt = boss.hp - 1, self.clock
            self:Burst(n.x, n.y, 3, 0.85, 0.92, 1)
            if boss.hp <= 0 then
                boss.down = true
                self.foes = {}
                G.Sound("catch")
                if not self:Earn(G.BOSS_BONUS) then self:Say(L["Their zeppelin is down! +%d"]:format(G.BOSS_BONUS), 3) end
            end
        end
        if not done and drake and not drake.fled and not drake.leaving and OnEnvelope(drake, n.x, n.y) then
            done = true
            drake.hp, drake.hitAt = drake.hp - 1, self.clock
            self:Burst(n.x, n.y, 3, 0.85, 0.92, 1)
            if drake.hp <= 0 then
                drake.fled, drake.inhale, drake.breath = true, nil, nil
                G.Sound("catch")
                if not self:Earn(G.DRAKE_BONUS) then self:Say(L["The drake flees! +%d"]:format(G.DRAKE_BONUS), 3) end
            end
        end
        if done or n.x > G.W + 10 or n.y < -10 or n.y > G.H + 10 then table.remove(self.nets, i) end
    end
end

---------------------------------------------------------------------------
-- Its buttons: bound only while it is played; one button while it is offered or away at high altitude
---------------------------------------------------------------------------
local playKeys, startKey
local function Keys()
    if playKeys then return end
    playKeys = ns.PadKeys("FlightGame", G.KEYS, function(key) G:Pad(key) end, function() G:Pause("fight") end)
    startKey = ns.PadKeys("FlightStart", { G.START }, function() G:Toggle() end)
end

function G:Pad(key)
    if key == "PAD1" then
        if self.phase == "down" then self:Again() else self:Flap() end
    elseif key == "PAD3" then self:Fire()
    elseif key == "PAD4" then self:Toggle()
    elseif key == "PADLSHOULDER" then self:Next()
    elseif key == "PADRSHOULDER" then self:Buy()
    end
end

-- What is bound, set to what the moment wants (what is let go of first, then what is taken)
G.bound = "none"
function G:Bind()
    Keys()
    local want = "none"
    if self.active and not InCombatLockdown() and G.Flying() then
        if self.state == "playing" then want = "play"
        elseif self.state == "offered" or self.state == "paused" then want = "start" end
    end
    if want == self.bound then return end
    if want ~= "play" then playKeys:Set(false) end
    if want ~= "start" then startKey:Set(false) end
    if want == "play" then playKeys:Set(true) elseif want == "start" then startKey:Set(true) end
    self.bound = want
end

---------------------------------------------------------------------------
-- In the middle of the screen
---------------------------------------------------------------------------
local frame, sky, hint

-- A button as your controller shows it (its own icon where the HUD has one), else its name
local function KeyText(key)
    if ns.KeyText then
        local ok, text = pcall(ns.KeyText, key)
        if ok and type(text) == "string" and text ~= "" then return text end
    end
    local text = GetBindingText and GetBindingText(key) or key
    return (type(text) == "string" and text ~= "") and text or key
end
G.KeyText = KeyText

local function Tex(parent, layer, sub, path)
    local t = parent:CreateTexture(nil, layer, nil, sub)
    if path then t:SetTexture(path) end
    return t
end

-- How large the lane is drawn (G.SCALE times your own size for it), how large its words, and where its middle is
-- (screen pixels from the middle of the screen): its top under the zone names, unless its foot would leave the
-- screen
function G.Size()
    local own = ns.Clamp(tonumber(ns.db and ns.db.flightGameScale) or 1, 0.5, 1.25)
    local s = G.SCALE * own
    local _, half = UIParent:GetCenter()
    half = (type(half) == "number" and half > 0) and half or 384
    local top = math.max(G.TOP * half * 2, G.H * s + G.FLOOR - half)
    return s, G.WORDS * math.sqrt(own), top - G.H * s / 2
end

-- The lane: in the middle of the screen, over you on your mount. Its words are in a frame of their own over
-- it, at their own size (k: one of the lane's units in theirs).
local function Place(f)
    local s, words, y = G.Size()
    f:SetScale(s)
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", 0, y / s)
    f.size = s
    if not f.words then return end
    local k = s / words
    f.words:SetScale(words / s)
    f.k = k
    f.word:SetWidth((G.W - 40) * k)
    f.banner:SetWidth((G.W - 20) * k)
    for _, fs in ipairs(f.lines) do fs:SetWidth(math.min(G.W * k + 80, 940 / words)) end
    f.word:ClearAllPoints()
    f.word:SetPoint("TOP", f, "TOP", 0, -16 * k)
end

-- The one line while it is offered or away: under the flight bar's own lines
local function Anchor(f, below)
    local bar = ns.Flights and ns.Flights.frame and ns.Flights.frame.bar
    f:ClearAllPoints()
    if bar then f:SetPoint("TOP", bar, "BOTTOM", 0, below)
    else f:SetPoint("TOP", UIParent, "TOP", 0, -150) end
end

local function Zep(parent, sub)                         -- a zeppelin's picture, and its side's badge on the cloth
    local t = Tex(parent, "BORDER", sub)
    local b = Tex(parent, "BORDER", sub + 1)
    b:SetTexCoord(0, 40 / 64, 0, 40 / 64)
    t:Hide()
    b:Hide()
    return t, b
end

G.LIFE_SLOTS = G.LIVES + 3                              -- (as many lives as Thick harness can give)
G.NET_SLOTS = (G.NETS + 3) * 3                          -- (as many nets as Quick reload and scatter nets can fly)

local function Build()
    -- the frame: the lane and the lines under it (never clipped); the sky inside it: what is drawn in the lane
    -- (clipped to it, where the game can)
    frame = CreateFrame("Frame", "ControllerCamHUD_FlightGameLane", UIParent)
    frame:SetSize(G.W, G.H)
    frame:SetFrameStrata("MEDIUM")
    sky = CreateFrame("Frame", nil, frame)
    sky:SetAllPoints(frame)
    if sky.SetClipsChildren then pcall(sky.SetClipsChildren, sky, true) end
    frame.sky = sky
    local words = CreateFrame("Frame", nil, frame)                   -- its words, at a size of their own
    words:SetAllPoints(frame)
    words:SetFrameLevel((frame:GetFrameLevel() or 1) + 5)
    frame.words = words
    local back = Tex(frame, "BACKGROUND", -2, ns.media.soft)         -- a soft evening sky, no box
    back:SetVertexColor(0.1, 0.2, 0.38, 0.7)
    back:SetPoint("TOPLEFT", frame, "TOPLEFT", -60, 10)
    back:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 60, -60)          -- (and under the lines below it)
    frame.back = back
    G.starTex = {}
    for i = 1, G.STARS do                                              -- stars, in a night sky
        local t = Tex(sky, "BACKGROUND", -1, ns.media.spark)
        t:SetSize(4, 4)
        t:SetPoint("CENTER", frame, "BOTTOMLEFT", (i * 0.618 % 1) * G.W, G.H * (0.5 + 0.45 * (i * 0.381 % 1)))
        t:Hide()
        G.starTex[i] = t
    end
    G.sun = Tex(sky, "BACKGROUND", -1, ns.media.halo)                  -- the sun or the moon, low and far
    G.sun:SetSize(46, 46)
    G.sun:SetPoint("CENTER", frame, "BOTTOMLEFT", G.W * 0.8, G.H * 0.78)
    G.farTex = {}
    for i = 1, G.FAR do                                                -- a far treeline, dim
        local t = Tex(sky, "BACKGROUND", 1, G.ART.tree)
        t:Hide()
        G.farTex[i] = t
    end
    local haze = Tex(sky, "BACKGROUND", 2, ns.media.soft)              -- haze over the ground, under the treetops
    haze:SetVertexColor(0.02, 0.05, 0.08, 0.55)
    haze:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", -40, 22)
    haze:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 40, -22)
    G.streakTex = {}
    for i = 1, G.STREAKS do                                            -- streaks of wind
        local t = Tex(sky, "BACKGROUND", 3, ns.media.soft)
        t:SetVertexColor(1, 1, 1, 0.16)
        t:Hide()
        G.streakTex[i] = t
    end
    G.flashTex = Tex(sky, "OVERLAY", 6, ns.media.soft)                 -- a hit flushes the lane red
    G.flashTex:SetVertexColor(0.9, 0.15, 0.12, 1)
    G.flashTex:SetPoint("TOPLEFT", frame, "TOPLEFT", -50, 30)
    G.flashTex:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 50, -30)
    G.flashTex:SetBlendMode("ADD")
    G.flashTex:Hide()
    G.sparkTex = {}
    for i = 1, G.SPARKS do                                             -- sparks, puffs and smoke
        local t = Tex(sky, "OVERLAY", 3, ns.media.spark)
        t:Hide()
        G.sparkTex[i] = t
    end
    G.popText = {}
    for i = 1, G.POPS do                                               -- gold rising from a catch
        local fs = ns.FontString(sky, 7, "CENTER")
        fs:SetTextColor(1, 0.84, 0.45)
        fs:Hide()
        G.popText[i] = fs
    end
    G.cloudTex = {}
    for i = 1, G.CLOUDS do                                             -- the clouds behind, faint
        local t = Tex(sky, "BACKGROUND", -1, G.ART.cloud)
        t:SetVertexColor(0.9, 0.94, 1, 0.28)
        t:Hide()
        G.cloudTex[i] = t
    end
    G.thingTex, G.thingBadge = {}, {}
    for i = 1, G.THINGS do                                             -- treetops and zeppelins
        G.thingTex[i], G.thingBadge[i] = Zep(sky, 0)
    end
    G.shipTex, G.shipBadge = Zep(sky, 2)                               -- your side's zeppelin, crossing
    G.bossTex, G.bossBadge = Zep(sky, 4)                               -- theirs, raiding
    G.drakeTex = Tex(sky, "BORDER", 6, G.ART.drake)                    -- a drake
    G.drakeTex:Hide()
    G.drakeGlow = Tex(sky, "BORDER", 7, ns.media.halo)                 -- its mouth, glowing as it draws breath
    G.drakeGlow:SetVertexColor(1, 0.6, 0.2, 0.9)
    G.drakeGlow:Hide()
    G.bossChute = {}
    for i = 1, 2 do
        local t = Tex(sky, "BORDER", 3, ns.media.halo)
        t:SetSize(30, 16)
        t:SetVertexColor(1, 0.95, 0.85, 0.85)
        t:Hide()
        G.bossChute[i] = t
    end
    G.bossGlint = Tex(sky, "OVERLAY", 3, ns.media.halo)                -- where its next nets come from, just before
    G.bossGlint:SetVertexColor(1, 0.55, 0.4, 0.9)
    G.bossGlint:SetBlendMode("ADD")
    G.bossGlint:Hide()
    G.bossTrack = Tex(sky, "OVERLAY", 1)                               -- (what it has taken already: dark)
    G.bossTrack:SetColorTexture(0.03, 0.05, 0.09, 0.8)
    G.bossTrack:SetHeight(3)
    G.bossTrack:Hide()
    G.bossBar = Tex(sky, "OVERLAY", 2)                                  -- how many nets it can still take
    G.bossBar:SetColorTexture(0.92, 0.33, 0.38, 0.9)
    G.bossBar:SetHeight(3)
    G.bossBar:Hide()
    G.riderTex = {}
    for i = 1, G.RIDERS do
        local r = {}
        r.mount = Tex(sky, "ARTWORK", 1)
        r.mount:SetSize(G.RIDER, G.RIDER)
        r.mount:SetTexCoord(0.9, 0.1, 0.1, 0.9)                        -- (facing the other way; the icon's frame off)
        r.face = Tex(sky, "ARTWORK", 3)
        r.face:SetSize(12, 12)
        r.chute = Tex(sky, "ARTWORK", 0, ns.media.halo)                -- a small parachute, once grounded
        r.chute:SetSize(22, 12)
        r.chute:SetVertexColor(1, 0.95, 0.85, 0.85)
        r.net = Tex(sky, "OVERLAY", 0, G.ART.net)                      -- and the net round it
        r.net:SetSize(G.RIDER + 6, G.RIDER + 6)
        r.net:SetVertexColor(0.85, 0.9, 1, 0.9)
        r.wing = Tex(sky, "ARTWORK", 0, G.ART.wing)                    -- its mount's wing (swept back: to the right)
        r.wing:SetSize(G.RIDER_WING, G.RIDER_WING / 2)
        r.wing:SetTexCoord(1, 0, 0, 1)
        r.held = Tex(sky, "OVERLAY", 1, G.ART.net)                     -- a net drawn back, about to be thrown
        r.held:SetVertexColor(1, 0.55, 0.45, 0.95)
        for _, t in pairs(r) do t:Hide() end
        G.riderTex[i] = r
    end
    G.netTex, G.netTrail = {}, {}
    for i = 1, G.NET_SLOTS do                                          -- your nets (more with Quick reload, and
        local t = Tex(sky, "OVERLAY", 1, G.ART.net)                    -- three a shot with scatter nets)
        t:SetSize(10, 10)
        t:SetVertexColor(0.85, 0.92, 1, 0.95)
        t:Hide()
        G.netTex[i] = t
        local trail = Tex(sky, "OVERLAY", 0, ns.media.soft)             -- and the air behind each
        trail:SetVertexColor(0.85, 0.92, 1, 0.3)
        trail:Hide()
        G.netTrail[i] = trail
    end
    G.foeTex = {}
    for i = 1, 10 do                                                   -- theirs, reddish
        local t = Tex(sky, "OVERLAY", 1, G.ART.net)
        t:SetSize(14, 14)
        t:SetVertexColor(1, 0.55, 0.45, 0.95)
        t:Hide()
        G.foeTex[i] = t
    end
    G.fireTex = {}
    for i = 1, G.FIRES do                                              -- the drake's fire (the HUD's painted flame)
        local t = Tex(sky, "OVERLAY", 2, ns.media.flame)
        t:SetSize(12, 12)
        t:Hide()
        G.fireTex[i] = t
    end
    local you = Tex(sky, "ARTWORK", 4)                                 -- your mount, cut round, in a thin gold ring
    you:SetSize(G.YOU, G.YOU)
    you:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    if sky.CreateMaskTexture then
        pcall(function()
            local mask = sky:CreateMaskTexture()
            mask:SetTexture(ns.media.disc, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(you)
            you:AddMaskTexture(mask)
        end)
    end
    frame.you = you
    local me = Tex(sky, "ARTWORK", 6)                                  -- you, riding it: your own portrait, cut round
    me:SetSize(G.ME, G.ME)
    if sky.CreateMaskTexture then
        pcall(function()
            local mask = sky:CreateMaskTexture()
            mask:SetTexture(ns.media.disc, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(me)
            me:AddMaskTexture(mask)
        end)
    end
    me:Hide()
    frame.me = me
    -- its wings, behind it (the far one dimmer), turning about their root; your net gun in your hands, over you
    frame.wingFar = Tex(sky, "ARTWORK", 2, G.ART.wing)
    frame.wingNear = Tex(sky, "ARTWORK", 3, G.ART.wing)
    for _, t in ipairs({ frame.wingFar, frame.wingNear }) do t:SetSize(G.WING, G.WING / 2) end
    frame.gun = Tex(sky, "ARTWORK", 7, G.ART.gun)
    frame.gun:SetSize(G.GUN_W, G.GUN_W / 2)
    local ring = Tex(sky, "ARTWORK", 5, ns.media.ring)
    ring:SetVertexColor(1, 0.84, 0.45, 0.95)
    ring:SetPoint("TOPLEFT", you, "TOPLEFT", -2, 2)
    ring:SetPoint("BOTTOMRIGHT", you, "BOTTOMRIGHT", 2, -2)
    frame.ring = ring
    -- your lives, top left: small copies of your mount (the lost ones faint), and the round beside them
    G.lifeTex = {}
    for i = 1, G.LIFE_SLOTS do
        local t = Tex(frame, "OVERLAY", 1)
        t:SetSize(10, 10)
        t:SetTexCoord(0.1, 0.9, 0.1, 0.9)
        t:SetPoint("TOPLEFT", frame, "TOPLEFT", 4 + (i - 1) * 12, -4)
        t:Hide()
        G.lifeTex[i] = t
    end
    frame.roundText = ns.FontString(words, 9, "LEFT")
    frame.roundText:SetTextColor(unpack(C.muted))
    frame.score = ns.FontString(words, 10, "RIGHT")                    -- this run's gold, small, in a corner
    frame.score:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -5)
    frame.score:SetTextColor(unpack(C.caution))
    frame.word = ns.FontString(words, 10, "CENTER")                    -- what just happened
    frame.word:SetPoint("TOP", frame, "TOP", 0, -16)
    frame.word:SetWidth(G.W - 40)
    frame.word:SetTextColor(unpack(C.text))
    frame.banner = ns.FontString(words, 14, "CENTER")                  -- a round cleared, shot down
    frame.banner:SetPoint("CENTER", frame, "CENTER", 0, 14)
    frame.banner:SetWidth(G.W - 20)
    frame.banner:SetTextColor(unpack(C.caution))
    -- under the lane: how it is played as a run starts, then the buttons and the upgrade on offer
    frame.lines = {}
    for i = 1, 3 do
        local fs = ns.FontString(words, 9, "CENTER")
        fs:SetPoint("TOP", i == 1 and frame or frame.lines[i - 1], "BOTTOM", 0, i == 1 and -6 or -3)
        fs:SetWidth(G.W + 120)                                         -- (one line each: Place gives them room)
        fs:SetTextColor(unpack(C.muted))
        frame.lines[i] = fs
    end
    Place(frame)
    frame:Hide()
    G.frame = frame
    -- the one line while it is offered, or away at high altitude
    hint = CreateFrame("Frame", "ControllerCamHUD_FlightGameHint", UIParent)
    hint:SetSize(G.W, 14)
    hint:SetFrameStrata("MEDIUM")
    Anchor(hint, -36)
    hint.text = ns.FontString(hint, 9, "LEFT")
    hint.text:SetPoint("LEFT", hint, "LEFT", 0, 0)
    hint.text:SetTextColor(unpack(C.muted))
    hint:Hide()
    G.hint = hint
end

-- Things come into the lane at its right and leave at its left: faded at the edges (in case the game does not
-- clip what we draw to the lane)
local function Edge(x, w)
    return ns.Clamp(math.min((G.W + w / 2 - x) / w, (x + w / 2) / w), 0, 1)
end

local ox, oy = 0, 0                                      -- (a hit shakes everything in the lane by this much)
local function At(t, x, y)
    t:ClearAllPoints()
    t:SetPoint("CENTER", frame, "BOTTOMLEFT", x + ox, y + oy)
end

local function Turn(t, angle)
    if t.SetRotation then pcall(t.SetRotation, t, angle) end
end

-- The sky by the hour (the game's own clock): { r, g, b }, the sun or moon's { r, g, b, alpha }, and whether the
-- stars are out. Where the game does not say, a soft evening (as it always was).
G.SKIES = {
    night = { { 0.03, 0.06, 0.2 }, { 0.8, 0.86, 1, 0.5 }, true },
    dawn = { { 0.34, 0.24, 0.3 }, { 1, 0.7, 0.45, 0.6 }, false },
    day = { { 0.16, 0.36, 0.58 }, { 1, 0.95, 0.75, 0.55 }, false },
    dusk = { { 0.26, 0.17, 0.34 }, { 1, 0.55, 0.35, 0.6 }, false },
    evening = { { 0.1, 0.2, 0.38 }, { 1, 0.9, 0.75, 0.3 }, false },
}
function G.Sky()
    local h
    if type(GetGameTime) == "function" then
        local ok, hour = pcall(GetGameTime)
        if ok and type(hour) == "number" and not ns.IsSecret(hour) then h = hour end
    end
    if not h then return "evening" end
    if h < 5 or h >= 21 then return "night" end
    if h < 8 then return "dawn" end
    if h < 17 then return "day" end
    if h < 19 then return "dusk" end
    return "evening"
end

-- How far your mount's wingtips are raised (radians, over how the wing is drawn): held out and up a little as
-- it glides, rocking gently; a flap one stroke (up, hard down, back to the glide); limp when shot down; still with
-- fewer animations
local function Ease(a, b, k) k = ns.Clamp(k, 0, 1) return a + (b - a) * (1 - math.cos(k * math.pi)) / 2 end
function G.WingLift(self, calm, down)
    if down then return -0.5 end
    if calm then return G.GLIDE end
    local clock = self.clock or 0
    local glide = G.GLIDE + G.GLIDE_ROCK * math.sin(clock * 1.7)
    local p = self.flapAt and (clock - self.flapAt) / G.BEAT or 1
    if p < 0 or p >= 1 then return glide end
    if p < 0.25 then return Ease(glide, 0.95, p / 0.25) end                -- up,
    if p < 0.6 then return Ease(0.95, -0.55, (p - 0.25) / 0.35) end        -- hard down,
    return Ease(-0.55, glide, (p - 0.6) / 0.4)                             -- and back out to the glide
end

-- A zeppelin on its picture: its side's colours, and the game's own badge of the side on the cloth
local function DrawZep(t, b, z, alpha)
    if not z or alpha <= 0 then
        t:Hide()
        b:Hide()
        return
    end
    local art = G.ART[z.side] or G.ART.zeppelin
    if t.art ~= art then
        t:SetTexture(art)
        t.art = art
    end
    t:ClearAllPoints()
    t:SetSize(z.w, z.h)
    t:SetPoint("CENTER", frame, "BOTTOMLEFT", z.x + ox, z.y - z.h * 0.14 + oy)   -- (the envelope sits high in the picture)
    t:SetAlpha(alpha)
    t:SetVertexColor(1, 1, 1, 1)
    local clock, calm = G.clock or 0, ns.Calm()
    if z.down then
        t:SetVertexColor(0.65, 0.65, 0.7, 1)
    elseif z.hitAt and clock - z.hitAt < 0.12 and not calm then        -- netted just now: it flinches
        t:SetVertexColor(1, 0.6, 0.55, 1)
    end
    -- it rides the air: a slow sway (nose down once it is going down)
    Turn(t, calm and 0 or (z.down and -0.22 or math.sin(clock * 0.8 + (z.phase or 0)) * 0.035))
    t:Show()
    local badge = G.BADGE[z.side]
    if badge then
        b:SetTexture(badge)
        b:SetSize(z.h * 0.42, z.h * 0.42)
        At(b, z.x - z.w * 0.2, z.y)
        b:SetAlpha(alpha)
        b:Show()
    else
        b:Hide()
    end
end

-- How it is played, in three short lines
function G.HowTo()
    return {
        L["%s flap  ·  dodge treetops, nets, fire and zeppelins: your side's are friends"]:format(KeyText("PAD1")),
        L["%s net riders for flight gold  ·  left stick: forward and back  ·  %s high altitude"]:format(KeyText("PAD3"),
            KeyText("PAD4")),
        L["Clear rounds to climb the board  ·  shot down: the round again, for %d%% of your gold  ·  %s %s upgrades"]
            :format(math.floor(G.FALL_SHARE * 100 + 0.5), KeyText("PADLSHOULDER"), KeyText("PADRSHOULDER")),
    }
end

-- The upgrade on offer (what it does, in numbers), and what you have to spend
function G.Shop()
    local u = G.UPGRADES[G.pick] or G.UPGRADES[1]
    local lvl = G.Level(u.key)
    local offer
    if lvl >= #u.cost then
        offer = L["%s is fully upgraded"]:format(L[u.label])
    else
        offer = L["%s %s %d: %s, %d gold"]:format(KeyText("PADRSHOULDER"), L[u.label], lvl + 1, G.Effect(u.key, lvl),
            u.cost[lvl + 1])
    end
    -- (the left bumper's on the left, the right one's to its right: as they sit on the controller)
    return ("%s  ·  %s  ·  %s"):format(L["%s next"]:format(KeyText("PADLSHOULDER")), offer,
        L["%d gold to spend"]:format(G.Wallet()))
end

local function Hide(...)
    for i = 1, select("#", ...) do select(i, ...):Hide() end
end

function G:Draw(now)
    if not frame then return end
    local calm = ns.Calm()
    if frame.size ~= (G.Size()) then Place(frame) end                   -- (your size for it changed)
    local clock = self.clock or 0
    local fl = ns.Flights and ns.Flights.flight
    local kind = fl and fl.mount or "gryphon"
    local mountArt = ns.Flights.MOUNTS[kind] or ns.Flights.MOUNTS.gryphon
    if frame.youKind ~= kind then
        frame.you:SetTexture(mountArt)
        for _, t in ipairs(G.lifeTex) do t:SetTexture(mountArt) end
        frame.youKind = kind
    end
    -- a hit shakes the lane (less and less) and flushes it red
    local shake = (not calm and (self.shake or 0) > 0) and self.shake / G.SHAKE or 0
    ox, oy = math.sin(now * 71) * 3 * shake, math.cos(now * 53) * 2.2 * shake
    if (self.flash or 0) > 0 and not calm then
        G.flashTex:SetAlpha(0.3 * self.flash / G.FLASH)
        G.flashTex:Show()
    else
        G.flashTex:Hide()
    end
    -- the sky: the hour's, with the sun or the moon low and far, and stars at night
    local skyKind = G.Sky()
    if frame.skyKind ~= skyKind then
        local sky = G.SKIES[skyKind]
        frame.skyKind = skyKind
        frame.back:SetVertexColor(sky[1][1], sky[1][2], sky[1][3], 0.7)
        G.sun:SetVertexColor(unpack(sky[2]))
        for _, t in ipairs(G.starTex) do if sky[3] then t:Show() else t:Hide() end end
        local dim = sky[3] and 0.5 or 1
        for _, t in ipairs(G.farTex) do t:SetVertexColor(0.1 * dim, 0.16 * dim, 0.2 * dim, 1) end
    end
    if G.SKIES[skyKind][3] then
        for i, t in ipairs(G.starTex) do t:SetAlpha(calm and 0.6 or (0.45 + 0.35 * math.sin(now * 1.7 + i * 2.1))) end
    end
    -- the far treeline, and streaks of wind
    for i, t in ipairs(G.farTex) do
        local h = self.far and self.far[i]
        if h then
            t:ClearAllPoints()
            t:SetSize(h.h / 2, h.h)
            t:SetPoint("BOTTOM", frame, "BOTTOMLEFT", h.x + ox * 0.4, -3 + oy * 0.4)
            t:SetAlpha(0.55 * Edge(h.x, h.h / 2))
            t:Show()
        else
            t:Hide()
        end
    end
    for i, t in ipairs(G.streakTex) do
        local s = not calm and self.streaks and self.streaks[i]
        if s then
            t:SetSize(s.w, 1.5)
            At(t, s.x, s.y)
            t:SetAlpha(Edge(s.x, s.w))
            t:Show()
        else
            t:Hide()
        end
    end
    -- you: gliding on spread wings (they rock, the body bobs on the air), a flap one stroke of them, kicked back a
    -- little as a net leaves your gun, tumbling when shot down
    local down = self.phase == "down"
    local flap = (not calm and self.flapAt) and math.max(0, 1 - (clock - self.flapAt) / 0.22) or 0
    local kick = (not calm and self.firedAt) and math.max(0, 1 - (clock - self.firedAt) / G.RECOIL) or 0
    frame.you:SetSize(G.YOU * (1 + 0.1 * flap), G.YOU * (1 - 0.05 * flap))
    local mx = self:MountX()
    local bob = calm and 0 or math.sin(clock * 1.3) * G.GLIDE_BOB
    local my = self.y + bob
    At(frame.you, mx - 1.2 * kick, my)
    local tilt = down and -0.6 - (calm and 0 or (clock - (self.downAt or clock)) * 4) or ns.Clamp(self.vy / 400, -0.35, 0.3)
    Turn(frame.you, (calm and not down) and 0 or tilt)
    local lean = (calm and not down) and 0 or tilt
    local cos, sin = math.cos(lean), math.sin(lean)
    local function Off(ax, ay) return mx - 1.2 * kick + ax * cos - ay * sin, my + ax * sin + ay * cos end
    -- the wings: their tip raised this far (radians) over how they are drawn, the far one a little higher
    local lift = G.WingLift(self, calm, down)
    local tint = G.WING_TINT[frame.youKind] or G.WING_TINT.gryphon
    for i, t in ipairs({ frame.wingNear, frame.wingFar }) do
        local far = i == 2
        At(t, Off(G.WING_AT[1] + (far and 3 or 0), G.WING_AT[2] + (far and 2 or 0)))
        Turn(t, lean - lift - (far and 0.14 or 0))
        local k = far and 0.62 or 1
        t:SetVertexColor(tint[1] * k, tint[2] * k, tint[3] * k, 1)
        t:Show()
    end
    -- you on its back (the game's own portrait of you), leaning with it
    if frame.meFor ~= self.runNo then                                   -- (asked for afresh each time it is shown)
        frame.meFor = self.runNo
        frame.hasMe = false
        if type(SetPortraitTexture) == "function" then
            frame.hasMe = pcall(SetPortraitTexture, frame.me, "player") and true or false
        end
    end
    if frame.hasMe then
        At(frame.me, Off(G.ME_AT[1] - 0.8 * kick, G.ME_AT[2]))           -- (rocked back a little as it fires)
        Turn(frame.me, lean + 0.18 * kick)
        frame.me:Show()
    else
        frame.me:Hide()
    end
    -- your net gun, held out ahead of you: it kicks up and back as a net leaves its mouth, and greys while fogged
    local gx, gy = Off(G.GUN_AT[1] - 2.5 * kick, G.GUN_AT[2])
    At(frame.gun, gx, gy)
    Turn(frame.gun, lean + 0.4 * kick)
    if self.dazed > 0 then frame.gun:SetVertexColor(0.55, 0.58, 0.62, 1) else frame.gun:SetVertexColor(1, 1, 1, 1) end
    frame.gun:Show()
    local fog = self.dazed > 0 and (calm and 0.55 or (0.45 + 0.35 * math.abs(math.sin(now * 10)))) or 1
    if self.grace > 0 and not calm and math.floor(now * 8) % 2 == 0 then fog = 0.25 end   -- (blinking: safe)
    if down then fog = 0.4 end
    for _, t in ipairs({ frame.you, frame.ring, frame.me, frame.wingNear, frame.wingFar, frame.gun }) do
        t:SetAlpha(fog)
    end
    -- your lives, and the round
    local most = math.min(G.LIFE_SLOTS, math.max(G.Lives(), self.lives))
    for i, t in ipairs(G.lifeTex) do
        if i <= most then
            t:SetAlpha(i <= self.lives and 1 or 0.22)
            t:Show()
        else
            t:Hide()
        end
    end
    frame.roundText:ClearAllPoints()
    frame.roundText:SetPoint("LEFT", G.lifeTex[math.max(1, most)], "RIGHT", 5, 0)
    frame.roundText:SetText(L["Round %d"]:format(self.roundNo) .. (self.easy and ("  ·  " .. L["Easy"]) or "")
        .. ((self.scatter or 0) > 0 and ("  ·  " .. L["Scatter nets"]) or ""))
    -- the clouds behind
    for i, t in ipairs(G.cloudTex) do
        local c = self.clouds[i]
        if c then
            t:SetSize(c.w, c.w / 2)
            At(t, c.x, c.y)
            t:SetAlpha(Edge(c.x, c.w))
            t:Show()
        else
            t:Hide()
        end
    end
    -- treetops rise from the lane's foot (swaying a little in the wind); zeppelins drift
    for i, t in ipairs(G.thingTex) do
        local th = self.things[i]
        local a = th and Edge(th.x, th.w) or 0
        if th and th.kind == "tree" and a > 0 then
            G.thingBadge[i]:Hide()
            if t.art ~= G.ART.tree then
                t:SetTexture(G.ART.tree)
                t.art = G.ART.tree
            end
            local sway = calm and 0 or math.sin(clock * 1.3 + th.top) * 1.2
            t:ClearAllPoints()
            t:SetSize(th.w + sway, th.top + 4)
            t:SetPoint("BOTTOM", frame, "BOTTOMLEFT", th.x + ox, -4 + oy)
            t:SetAlpha(a)
            t:SetVertexColor(1, 1, 1, 1)
            Turn(t, 0)
            t:Show()
        else
            DrawZep(t, G.thingBadge[i], th, a)
        end
    end
    -- your side's zeppelin, and theirs (with how many nets it can still take, and its parachutes once down)
    DrawZep(G.shipTex, G.shipBadge, self.ship, self.ship and Edge(self.ship.x, self.ship.w) or 0)
    local boss = self.boss
    DrawZep(G.bossTex, G.bossBadge, boss, boss and Edge(boss.x, boss.w) or 0)
    for i, t in ipairs(G.bossChute) do
        if boss and boss.down then
            local sway = calm and 0 or math.sin(now * 2.4 + i) * 2
            At(t, boss.x + (i == 1 and -0.25 or 0.25) * boss.w + sway, boss.y + boss.h * 0.55)
            t:Show()
        else
            t:Hide()
        end
    end
    -- the drake, its wings beating, its mouth glowing as it draws breath
    local d = self.drake
    if d then
        local beat = calm and 0 or math.sin(now * 7)
        At(G.drakeTex, d.x, d.y + beat * 1.5)
        G.drakeTex:SetSize(d.w, d.h * (1 + 0.07 * beat))
        G.drakeTex:SetAlpha(Edge(d.x, d.w))
        if d.hitAt and clock - d.hitAt < 0.12 and not calm then
            G.drakeTex:SetVertexColor(1, 0.6, 0.55, 1)                      -- netted just now: it flinches
        else
            G.drakeTex:SetVertexColor(1, 1, 1, 1)
        end
        G.drakeTex:Show()
        if d.inhale or d.breath then
            local mx, my = Mouth(d)
            local grow = d.inhale and (1 - d.inhale / G.DRAKE_INHALE) or 1
            local size = 8 + 16 * grow + ((calm or not d.inhale) and 0 or math.sin(now * 30) * 2)
            At(G.drakeGlow, mx, my)
            G.drakeGlow:SetSize(size, size)
            G.drakeGlow:Show()
        else
            G.drakeGlow:Hide()
        end
    else
        Hide(G.drakeTex, G.drakeGlow)
    end
    if boss and not boss.down and boss.time <= G.BOSS_TIME and boss.x <= G.W - 60 and boss.shot < G.WINDUP then
        local k = 1 - boss.shot / G.WINDUP
        local size = calm and 16 or (6 + 14 * k)
        At(G.bossGlint, boss.x - boss.w * 0.4, boss.y)
        G.bossGlint:SetSize(size, size)
        G.bossGlint:SetAlpha(calm and 0.8 or (0.4 + 0.5 * k))
        G.bossGlint:Show()
    else
        G.bossGlint:Hide()
    end
    local foe = (boss and not boss.down and boss) or (d and not d.fled and not d.leaving and d) or nil
    if foe then
        -- (what it can still take runs down smoothly, over what it has taken already)
        local share = foe.hp / (foe.full or G.BOSS_HP)
        if frame.foe ~= foe then frame.foe, frame.foeShare = foe, share end
        frame.foeShare = calm and share or (frame.foeShare + (share - frame.foeShare) * 0.2)
        G.bossTrack:ClearAllPoints()
        G.bossTrack:SetPoint("LEFT", frame, "BOTTOMLEFT", foe.x - foe.w * 0.35 + ox, foe.y + foe.h * 0.46 + oy)
        G.bossTrack:SetWidth(foe.w * 0.7)
        G.bossTrack:Show()
        G.bossBar:ClearAllPoints()
        G.bossBar:SetPoint("LEFT", frame, "BOTTOMLEFT", foe.x - foe.w * 0.35 + ox, foe.y + foe.h * 0.46 + oy)
        G.bossBar:SetWidth(math.max(1, foe.w * 0.7 * frame.foeShare))
        G.bossBar:Show()
    else
        frame.foe = nil
        Hide(G.bossBar, G.bossTrack)
    end
    -- riders
    for i, rt in ipairs(G.riderTex) do
        local r = self.riders[i]
        if r and Edge(r.x, G.RIDER) > 0 then
            local a = Edge(r.x, G.RIDER)
            if rt.mountKind ~= r.mount then
                rt.mount:SetTexture(ns.Flights.MOUNTS[r.mount] or ns.Flights.MOUNTS.gryphon)
                rt.mountKind = r.mount
            end
            if rt.race ~= r.race or rt.female ~= r.female then
                rt.hasFace = G.Face(rt.face, r.race, r.female)
                rt.race, rt.female = r.race, r.female
            end
            -- it glides, a few strokes of its wing now and then, and banks into its weave (nose up as it climbs);
            -- a thrower draws back with the net in hand, then follows through
            local glide, bank, back = 0.12, 0, 0
            if not calm and not r.down then
                local t = (clock * 0.55 + r.phase) % 1
                glide = 0.12 + (t < 0.3 and 0.55 * math.sin(t / 0.3 * math.pi * 3) or 0) + 0.05 * math.sin(clock * 1.9 + r.phase)
                local climb = math.cos(clock * 1.6 + r.phase) * 6 * 1.6
                bank = -math.atan(climb / math.max(20, r.speed or 60))
                if r.windup then back = 1 - ns.Clamp(r.windup / G.WINDUP, 0, 1)
                elseif r.thrownAt and clock - r.thrownAt < 0.18 then back = -(1 - (clock - r.thrownAt) / 0.18) end
            end
            local rx = r.x + 2.5 * math.max(0, back)
            local turn = r.down and 0 or (bank - 0.22 * back)
            rt.mount:SetSize(G.RIDER, G.RIDER)
            At(rt.mount, rx, r.y)
            At(rt.face, rx - 5, r.y + 8)
            if not r.down then Turn(rt.mount, turn) end
            At(rt.wing, rx + 3, r.y + 4)
            Turn(rt.wing, turn + glide)
            rt.mount:SetAlpha(a * (r.down and 0.8 or 1))
            rt.face:SetAlpha(a)
            rt.wing:SetAlpha(a * (r.down and 0.6 or 1))
            rt.wing:SetVertexColor(unpack(G.WING_TINT[r.mount] or G.WING_TINT.gryphon))
            rt.mount:Show()
            rt.wing:Show()
            if rt.hasFace then rt.face:Show() else rt.face:Hide() end
            if r.windup and not r.down then                         -- the net in hand, drawn back as it grows
                local size = calm and 12 or (6 + 7 * math.max(0, back))
                rt.held:SetSize(size, size)
                At(rt.held, rx - 9, r.y + 3)
                rt.held:SetAlpha(a)
                rt.held:Show()
            else
                rt.held:Hide()
            end
            if r.down then
                local sway = calm and 0 or math.sin(now * 3 + r.phase) * 2
                -- the net closes round it as it is caught, and it swings under its parachute
                local close = (calm or not r.downAt) and 0 or math.max(0, 1 - (clock - r.downAt) / 0.25)
                local size = (G.RIDER + 6) * (1 + 1.2 * close)
                Turn(rt.mount, calm and 0 or math.sin(now * 3 + r.phase) * 0.25)
                At(rt.chute, r.x + sway, r.y + 17)
                At(rt.net, r.x, r.y)
                rt.net:SetSize(size, size)
                rt.chute:SetAlpha(a * (1 - close))
                rt.net:SetAlpha(a)
                rt.chute:Show()
                rt.net:Show()
            else
                rt.chute:Hide()
                rt.net:Hide()
            end
        else
            Hide(rt.mount, rt.face, rt.chute, rt.net, rt.wing, rt.held)
        end
    end
    -- nets: yours (as wide as they reach, opening as they leave, the air streaked behind them) and theirs; the
    -- drake's fire
    local netSize = G.Hit() * 1.2                                       -- (the mesh shows at this size)
    for _, pair in ipairs({ { G.netTex, self.nets }, { G.foeTex, self.foes }, { G.fireTex, self.fires } }) do
        local mine = pair[1] == G.netTex
        local fire = pair[1] == G.fireTex
        for i, t in ipairs(pair[1]) do
            local n = pair[2][i]
            if n then
                At(t, n.x, n.y)
                if mine then
                    local open = calm and 1 or math.min(1, 0.5 + (n.x - (n.from or n.x)) / 40)
                    t:SetSize(netSize * open, netSize * open)
                    local trail = G.netTrail[i]
                    if trail and not calm then
                        trail:SetSize(18, netSize * 0.5)
                        At(trail, n.x - 11, n.y)
                        trail:Show()
                    elseif trail then
                        trail:Hide()
                    end
                end
                if fire then
                    local s = (n.big and 15 or 10) + (calm and 0 or math.min(4, (n.t or 0) * 6))
                    if not calm then s = s * (1 + 0.12 * math.sin(now * 23 + i)) end        -- (it flickers)
                    t:SetSize(s, s)
                elseif not calm then
                    Turn(t, n.spin)
                end
                t:Show()
            else
                t:Hide()
                if mine and G.netTrail[i] then G.netTrail[i]:Hide() end
            end
        end
    end
    -- what just happened: sparks, puffs and smoke, and gold rising from a catch
    local sparks, pops = 0, 0
    for _, f in ipairs(self.fx or {}) do
        local p = f.age / f.life
        if f.text then
            pops = pops + 1
            local fs = G.popText[pops]
            if fs then
                fs:SetText(f.text)
                At(fs, f.x, f.y)
                fs:SetAlpha(p < 0.6 and 1 or (1 - p) / 0.4)
                fs:Show()
            end
        else
            sparks = sparks + 1
            local t = G.sparkTex[sparks]
            if t then
                local size = f.size * (f.puff and (1 + 1.5 * p) or (1 - 0.5 * p))
                t:SetSize(size, size)
                t:SetVertexColor(f.r or 1, f.g or 1, f.b or 1, (f.puff and 0.45 or 1) * (1 - p))
                At(t, f.x, f.y)
                t:Show()
            end
        end
    end
    for i = sparks + 1, #G.sparkTex do G.sparkTex[i]:Hide() end
    for i = pops + 1, #G.popText do G.popText[i]:Hide() end
    -- this run's gold: it lights up as it grows, and goes red a moment when a fall takes from it
    if frame.goldShown ~= self.gold then
        if frame.goldShown and self.gold > frame.goldShown then frame.goldAt, frame.goldLess = now, false
        elseif frame.goldShown then frame.goldAt, frame.goldLess = now, true end
        frame.goldShown = self.gold
    end
    local lit = (not calm and frame.goldAt) and math.max(0, 1 - (now - frame.goldAt) / (frame.goldLess and 1.2 or 0.4))
        or 0
    local to = frame.goldLess and C.danger or { 1, 1, 1 }
    frame.score:SetTextColor(C.caution[1] + (to[1] - C.caution[1]) * lit, C.caution[2] + (to[2] - C.caution[2]) * lit,
        C.caution[3] + (to[3] - C.caution[3]) * lit)
    frame.score:SetText(L["%d flight gold"]:format(self.gold))
    if self.wordUntil and now < self.wordUntil then
        frame.word:SetText(self.word)
        frame.word:Show()
    else
        frame.word:Hide()
    end
    if self.bannerUntil and now < self.bannerUntil then
        -- (it drops into place, and fades at the end)
        local k = frame.k or 1
        local drop = calm and 0 or math.max(0, 1 - (now - (self.bannerAt or 0)) / 0.25)
        frame.banner:ClearAllPoints()
        frame.banner:SetPoint("CENTER", frame, "CENTER", 0, (14 + 12 * drop * drop) * k)
        frame.banner:SetText(self.banner)
        frame.banner:SetAlpha(calm and 1 or math.min(1, self.bannerUntil - now) * (1 - drop))
        frame.banner:Show()
    else
        frame.banner:Hide()
    end
    -- under the lane: how it is played as a run starts (fading at the end), then the buttons and the upgrade;
    -- shot down: where you are and what you have left, and A to fly the round again
    local lines = frame.lines
    local left = (self.introUntil or 0) - now
    if down then
        local ready = self.clock - (self.downAt or 0) >= G.DOWN_WAIT
        lines[1]:SetText(L["Shot down in round %d with %d flight gold"]:format(self.roundNo, self.gold))
        lines[2]:SetText(L["%s fly round %d again, upgrades kept"]:format(KeyText("PAD1"), self.roundNo))
        lines[3]:SetText(G.Shop())
        for i = 1, 3 do
            lines[i]:SetTextColor(unpack(i == 2 and C.text or C.muted))
            lines[i]:SetAlpha((i == 2 and not ready) and 0.4 or 1)
            lines[i]:Show()
        end
    elseif left > 0 then
        local how = G.HowTo()
        for i = 1, 3 do
            lines[i]:SetText(how[i])
            lines[i]:SetTextColor(unpack(C.text))
            lines[i]:SetAlpha(calm and 1 or math.min(1, left))
            lines[i]:Show()
        end
    else
        lines[1]:SetText(("%s   %s   %s"):format(L["%s flap"]:format(KeyText("PAD1")), L["%s net"]:format(KeyText("PAD3")),
            L["%s high altitude"]:format(KeyText("PAD4"))))
        lines[2]:SetText(G.Shop())
        for i = 1, 2 do
            lines[i]:SetTextColor(unpack(C.muted))
            lines[i]:SetAlpha(1)
            lines[i]:Show()
        end
        lines[3]:Hide()
    end
end

-- The line under the flight bar while it is offered: the button, your best on the board, gold to spend
function G.Offer()
    local parts = { L["%s: a game on the way"]:format(KeyText(G.START)) }
    local best = G.Best()
    if G.Easy() then parts[#parts + 1] = L["Easy"]
    elseif best then parts[#parts + 1] = L["your best: rounds cleared %d, %d gold"]:format(best.rounds, best.score) end
    local wallet = G.Wallet()
    if wallet > 0 then parts[#parts + 1] = L["%d flight gold to spend on upgrades"]:format(wallet) end
    return table.concat(parts, "  ·  ")
end

-- What shows: the lane while it is played, the one line while it is offered or away
function G:Show()
    local flying = self.active and G.Flying()
    local lane = flying and self.state == "playing"
    local line = flying and (self.state == "offered" or self.state == "paused") and not InCombatLockdown()
    if not frame and not (lane or line) then return end
    if not frame then Build() end
    if lane then
        Place(frame)
        if ns.db.textShade ~= false then frame.back:Show() else frame.back:Hide() end
        frame:Show()
    else
        frame:Hide()
    end
    if line then
        Anchor(hint, -36)
        local text
        if self.state == "paused" then
            text = L["%s: back to the game (%d flight gold)"]:format(KeyText(G.START), self.gold)
        else
            text = G.Offer()
        end
        hint.text:SetText(text)
        hint:Show()
    else
        hint:Hide()
    end
end

---------------------------------------------------------------------------
-- The flight's end: a short fanfare, the run as it ended, and the board going by with its place lit. Never in
-- the way: it takes no button and no mouse, clears itself, and clears at once at any button (read, never bound),
-- a fight or the next flight. With fewer animations it stands still, the run's place in sight from the start.
---------------------------------------------------------------------------
local board
local ROW_H = 13
G.ROW_H = ROW_H

local function BuildBoard()
    board = CreateFrame("Frame", "ControllerCamHUD_FlightGameBoard", UIParent)
    board:SetSize(G.W, 70 + ROW_H * (G.BOARD_ROWS + 1))                  -- (the title down to the last row)
    board:SetFrameStrata("MEDIUM")
    if board.EnableMouse then board:EnableMouse(false) end               -- (never in the way of a click)
    local back = Tex(board, "BACKGROUND", -2, ns.media.soft)              -- a soft shade, no box
    back:SetVertexColor(0.04, 0.06, 0.11, 0.72)
    board.back = back
    local glow = Tex(board, "BACKGROUND", -1, ns.media.halo)              -- the fanfare: light behind the title
    glow:SetVertexColor(1, 0.84, 0.45, 1)
    glow:SetBlendMode("ADD")
    glow:Hide()
    board.glow = glow
    board.title = ns.FontString(board, 14, "CENTER")
    board.title:SetTextColor(unpack(C.caution))
    board.title:SetWidth(G.W + 40)
    board.sum = ns.FontString(board, 9, "CENTER")                         -- the run: rounds, gold, falls; bonus
    board.sum:SetPoint("TOP", board.title, "BOTTOM", 0, -4)
    board.sum:SetWidth(G.W + 40)
    board.place = ns.FontString(board, 9, "CENTER")                       -- its place on the board
    board.place:SetPoint("TOP", board.sum, "BOTTOM", 0, -3)
    board.place:SetWidth(G.W + 40)
    board.place:SetTextColor(unpack(C.muted))
    local list = CreateFrame("Frame", nil, board)                          -- the rows in sight, clipped to them
    list:SetSize(G.W, ROW_H * G.BOARD_ROWS)
    list:SetPoint("TOP", board.place, "BOTTOM", 0, -(ROW_H + 4))
    if list.SetClipsChildren then pcall(list.SetClipsChildren, list, true) end
    board.list = list
    local function Cells(parent, row)
        local c = {}
        c.rank = ns.FontString(parent, 9, "RIGHT")
        c.rank:SetWidth(24)
        c.rank:SetPoint("RIGHT", row, "LEFT", 30, 0)
        c.name = ns.FontString(parent, 9, "LEFT")
        c.name:SetWidth(150)
        c.name:SetPoint("LEFT", row, "LEFT", 38, 0)
        c.rounds = ns.FontString(parent, 9, "RIGHT")
        c.rounds:SetWidth(70)
        c.rounds:SetPoint("RIGHT", row, "LEFT", 232, 0)
        c.gold = ns.FontString(parent, 9, "RIGHT")
        c.gold:SetWidth(60)
        c.gold:SetPoint("RIGHT", row, "LEFT", 292, 0)
        return c
    end
    local head = CreateFrame("Frame", nil, board)                          -- what each column is
    head:SetSize(G.W, ROW_H)
    head:SetPoint("BOTTOM", list, "TOP", 0, 2)
    board.head = Cells(board, head)
    board.head.rank:SetText("#")
    board.head.rounds:SetText(L["Rounds cleared"])
    board.head.gold:SetText(L["Gold"])
    for _, fs in pairs(board.head) do fs:SetTextColor(unpack(C.muted)) end
    board.rows = {}
    for i = 1, G.BOARD_ROWS + 1 do                                         -- (one more: a row half in sight)
        local row = CreateFrame("Frame", nil, list)
        row:SetSize(G.W, ROW_H)
        row.lit = Tex(row, "BACKGROUND", 0, ns.media.soft)                 -- this run's row, lit
        row.lit:SetVertexColor(1, 0.84, 0.45, 1)
        row.lit:SetPoint("TOPLEFT", row, "TOPLEFT", 4, 1)
        row.lit:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, -1)
        row.lit:Hide()
        row.cells = Cells(row, row)
        row:Hide()
        board.rows[i] = row
    end
    back:SetPoint("TOPLEFT", board.title, "TOPLEFT", -40, 14)
    back:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", 60, -16)
    board:Hide()
    G.board = board
end

-- Where it shows: where the lane was, in the middle of the screen, at the size the lane's words have
local function PlaceBoard()
    local _, words, y = G.Size()
    board:SetScale(words)
    board:ClearAllPoints()
    board:SetPoint("CENTER", UIParent, "CENTER", 0, y / words)
end

-- Is any of the controller's buttons down? (Read only: nothing is bound for it, so every press stays the game's)
local function PadDown()
    local P = C_GamePad
    if type(P) ~= "table" or type(P.GetDeviceMappedState) ~= "function" then return false end
    local ok, state = pcall(P.GetDeviceMappedState)
    if not ok or type(state) ~= "table" or type(state.buttons) ~= "table" then return false end
    for _, down in pairs(state.buttons) do if down == true then return true end end
    return false
end
G.PadDown = PadDown

-- How far down the board the rows in sight start (in rows): this run's place in the middle where it can be
function G.BoardTarget(place, count)
    local most = math.max(0, count - G.BOARD_ROWS)
    if not place then return most end
    return ns.Clamp(place - math.ceil(G.BOARD_ROWS / 2), 0, most)
end

-- The flight has landed with a run played: the fanfare, then the board going by (yours and your guildmates')
function G:Fanfare()
    if not board then BuildBoard() end
    local list, place = G.Board(), self.place
    local calm = ns.Calm()
    local target = G.BoardTarget(place, #list)
    -- (rolled in from below the rows in sight, like credits, and quicker when it has further to go)
    local from = calm and target or -G.BOARD_ROWS
    self.ending = { at = GetTime() or 0, place = place, list = list, from = from, target = target, offset = from,
                    speed = math.max(G.BOARD_SPEED, (target - from) / 4), held = PadDown() }
    local rounds, score = (self.roundNo or 1) - 1, math.max(0, (self.gold or 0) - (self.bonus or 0))
    local sum = { L["Rounds cleared: %d"]:format(rounds), L["%d flight gold"]:format(score) }
    if (self.falls or 0) > 0 then sum[#sum + 1] = L["Falls: %d, -%d gold"]:format(self.falls, self.fallen or 0) end
    local text = table.concat(sum, "  ·  ")
    if (self.bonus or 0) > 0 then
        text = text .. "\n" .. L["+%d bonus gold: the round you landed in, not on the board"]:format(self.bonus)
    end
    board.sum:SetText(text)
    board.title:SetText(place == 1 and L["First on the board!"] or L["The flight's end"])
    if self.easy then board.place:SetText(L["The easy game keeps no place on the board"])
    elseif place then board.place:SetText(L["Place %d of %d on the board"]:format(place, #list))
    else board.place:SetText(L["Not on the board this time"]) end
    PlaceBoard()
    if ns.db.textShade ~= false then board.back:Show() else board.back:Hide() end
    board:SetAlpha(calm and 1 or 0)
    board:Show()
    G.Sound(place == 1 and "first" or "landed")
    self:DrawBoard(GetTime() or 0)
    ns.Note("flight game: the flight's end, place %s of %d", tostring(place), #list)
end

function G:HideBoard(why)
    if not self.ending then return end
    self.ending = nil
    if board then board:Hide() end
    ns.Note("flight game: the board cleared (%s)", tostring(why))
end

function G:DrawBoard(now)
    local e = self.ending
    if not (e and board) then return end
    local calm = ns.Calm()
    local age = now - e.at
    local list = e.list
    -- in, and out at the end
    board:SetAlpha(calm and 1 or ns.Clamp(math.min(age / 0.25, (G.FANFARE - age) / G.FANFARE_FADE), 0, 1))
    -- the fanfare: the title drops into place as a burst of light behind it grows and fades
    local drop = calm and 0 or math.max(0, 1 - age / 0.3)
    board.title:ClearAllPoints()
    board.title:SetPoint("TOP", board, "TOP", 0, 14 * drop * drop)
    local burst = calm and 1 or math.min(1, age / 0.9)
    if burst < 1 then
        local size = 30 + 230 * burst
        board.glow:ClearAllPoints()
        board.glow:SetPoint("CENTER", board.title, "CENTER", 0, 0)
        board.glow:SetSize(size, size * 0.45)
        board.glow:SetAlpha(0.75 * (1 - burst))
        board.glow:Show()
    else
        board.glow:Hide()
    end
    -- the board going by: from below the rows in sight up to this run's place (still with fewer animations)
    if calm then
        e.offset = e.target
    elseif age > G.BOARD_BEAT then
        e.offset = math.min(e.target, e.from + (age - G.BOARD_BEAT) * e.speed)
    end
    local slot = 0
    local first = math.max(1, math.floor(e.offset) + 1)
    for i = first, math.min(#list, first + G.BOARD_ROWS) do
        local p = i - 1 - e.offset                                         -- (rows from the top of those in sight)
        if p > -1 and p < G.BOARD_ROWS and slot < #board.rows then
            slot = slot + 1
            local row, r = board.rows[slot], list[i]
            row:ClearAllPoints()
            row:SetPoint("TOP", board.list, "TOP", 0, -p * ROW_H)
            row:SetAlpha(ns.Clamp(math.min(p + 1, G.BOARD_ROWS - p), 0, 1))
            local cells, lit = row.cells, i == e.place
            cells.rank:SetText(("%d."):format(i))
            cells.name:SetText(r.name or r.character or "?")
            cells.rounds:SetText(tostring(r.rounds))
            cells.gold:SetText(tostring(r.score))
            local c = r.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[r.class]
            if c then cells.name:SetTextColor(c.r, c.g, c.b) else cells.name:SetTextColor(unpack(C.text)) end
            for _, k in ipairs({ "rank", "rounds", "gold" }) do
                cells[k]:SetTextColor(unpack(lit and C.caution or C.text))
            end
            if lit then
                row.lit:SetAlpha(calm and 0.22 or (0.18 + 0.08 * math.sin(age * 3)))
                row.lit:Show()
            else
                row.lit:Hide()
            end
            row:Show()
        end
    end
    for i = slot + 1, #board.rows do board.rows[i]:Hide() end
end

-- Every frame while it shows: drawn, and cleared in time, at a button, in a fight
function G:BoardTick()
    local e = self.ending
    if not e then return end
    local now = GetTime() or 0
    local down = PadDown()
    if down and not e.held then return self:HideBoard("a button") end
    e.held = down                                               -- (held as it came up: let go first)
    if InCombatLockdown() then return self:HideBoard("fight") end
    if now - e.at >= G.FANFARE then return self:HideBoard("done") end
    self:DrawBoard(now)
end

---------------------------------------------------------------------------
-- Offered, played, at high altitude, put away
---------------------------------------------------------------------------
function G:Play()
    if not (self.active and G.Flying()) or InCombatLockdown() then return false end
    self.runNo = (self.runNo or 0) + 1                          -- (each time it is shown: your portrait afresh)
    if self.started then
        self.introUntil = (GetTime() or 0) + G.AGAIN                -- (back from high altitude: a reminder)
    else
        self:NewRun()
        self.introUntil = (GetTime() or 0) + G.INTRO
    end
    self.state = "playing"
    self:Bind()
    self:Show()
    self:Draw(GetTime())
    ns.Note("flight game: playing (flight gold %d, round %d)", self.gold, self.roundNo)
    return true
end

function G:Pause(why)
    if self.state ~= "playing" then return false end
    self.state = "paused"
    self:Bind()
    self:Show()
    ns.Note("flight game: high altitude (%s)", tostring(why or "you"))
    return true
end

function G:Toggle()
    if self.state == "playing" then return self:Pause("you") end
    return self:Play()
end

-- Off the flight (landed, the option off, the HUD stopped, Edit Mode): everything given back, the run over and
-- on the board. The landing is not your doing: the round's gold is kept, as bonus gold. Landed, the flight's
-- end shows the run and the board.
function G:Stop(why)
    local was = self.state
    self.state = "off"
    self:Bind()
    if frame then frame:Hide() end
    if hint then hint:Hide() end
    self.shownFor = nil                                       -- (the next flight shows its line afresh)
    if was ~= "off" then
        if self.started then
            self:Record()
            if why == "landed" then self:Fanfare() end
            ns.Note("flight game: over (%s), round %d, %d grounded, flight gold %d, route %s", tostring(why),
                self.roundNo, self.grounded, self.gold, tostring(self.route))
        end
        self.started = false
    end
    self.purse = 0
end

-- Every frame: a flight begins (offered), ends (put away), a fight comes (high altitude); the game moves on
function G:Tick(dt)
    local flying = G.Flying() and not ns.arranging
    if not flying then
        if self.state ~= "off" then self:Stop(G.Flying() and "arranging" or "landed") end
        if self.ending then self:BoardTick() end
        return
    end
    if self.ending then self:HideBoard("flying") end
    if self.state == "off" then
        self.state = "offered"
        self.started = false
    end
    if self.state == "playing" and InCombatLockdown() then self:Pause("fight") end
    self:Bind()
    if self.state == "playing" then
        self:Step(math.min(dt, 0.1))
        if frame and not frame:IsShown() then self:Show() end
        self:Draw(GetTime())
    elseif self.shownFor ~= self.state .. tostring(InCombatLockdown()) then
        self:Show()
    end
    self.shownFor = self.state .. tostring(InCombatLockdown())
end

local driver = CreateFrame("Frame")
local Tick = ns.Protect(function(_, dt) G:Tick(dt or 0) end)
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function()
    if G.active then G:Tick(0) end                            -- (landed or lost control: looked at at once)
end))

function G:Apply(run)
    -- (played on a controller's buttons: with mouse and keyboard it is not offered)
    self.active = run and ns.db.flightGame and ns.IsGamepadUI() and true or false
    if self.active then
        driver:SetScript("OnUpdate", Tick)
        pcall(events.RegisterEvent, events, "PLAYER_CONTROL_GAINED")
        pcall(events.RegisterEvent, events, "PLAYER_REGEN_ENABLED")
    else
        driver:SetScript("OnUpdate", nil)
        events:UnregisterAllEvents()
        self:Stop("off")
        self:HideBoard("off")
    end
    self.shownFor = nil
end

---------------------------------------------------------------------------
-- A key binding, commands, the debug report
---------------------------------------------------------------------------
function G.Command()
    if not G.active and ns.db.flightGame and ns.ShouldRun() and not ns.IsGamepadUI() then
        ns.Say(L["The flight game is played with a controller, in the Gamepad UI."])
    elseif not G.active then
        ns.Say(L["The flight game is off: /cchud flightgame on"])
    elseif not G.Flying() then
        ns.Say(L["The flight game is played on a flight."])
    elseif InCombatLockdown() then
        ns.Say(L["Not in a fight."])
    else
        G:Toggle()
    end
end

local Command = ns.Protect(function() G.Command() end)
function ControllerCamHUD_FlightGame() Command() end
BINDING_NAME_CCHUD_FLIGHTGAME = L["Flight game: play / high altitude"]

ns.RegisterCommand("flightplay", function() G.Command() end, "/cchud flightplay",
    "on a flight: start the flight game, or take it to high altitude and back")

-- The board, your flight gold, and the upgrades you have
ns.RegisterCommand("flightscores", function()
    local db = ns.db
    ns.Say(L["Flight game: earned %d, spent %d, lost %d, %d to spend."]:format(db.flightGold or 0,
        db.flightGoldSpent or 0, db.flightGoldLost or 0, G.Savings()))
    local list = G.Board()
    for i, r in ipairs(list) do
        print(("  %d. %s  ·  %s  ·  %s"):format(i, r.name or r.character or "?", L["Rounds cleared: %d"]:format(r.rounds),
            L["%d flight gold"]:format(r.score)))
    end
    if #list == 0 then print("  " .. L["No runs on the board yet."]) end
    local ups = {}
    for _, u in ipairs(G.UPGRADES) do ups[#ups + 1] = ("%s %d/%d"):format(L[u.label], G.Level(u.key), #u.cost) end
    print("  " .. table.concat(ups, ", "))
end, "/cchud flightscores", "the flight game: the board of every run, your flight gold and your upgrades")

function G.Describe()
    local db = ns.db or {}
    local routes = #G.Board()
    local ups = {}
    for _, u in ipairs(G.UPGRADES) do ups[#ups + 1] = u.key .. " " .. G.Level(u.key) end
    return ("on %s, %s, buttons %s, %s, round %d, lives %d, flight gold now %d (unbanked %d; earned %d, spent %d, "
        .. "lost %d, best %d, board %d), grounded %d, nets %d, bumps %d, netted %d, burned %d, upgrades %s, easy %s, "
        .. "this run spent %d, falls %d, board place %s, kept upgrades " .. table.concat((function()
            local kept = {}
            for _, u in ipairs(G.UPGRADES) do
                kept[#kept + 1] = u.key .. " " .. tostring(db.flightGameUpgrades and db.flightGameUpgrades[u.key] or 0)
            end
            return kept
        end)(), ", ")):format(
        tostring(G.active), G.state, G.bound, tostring(G.phase), G.roundNo or 1, G.lives or 0, G.gold or 0,
        G.purse or 0, db.flightGold or 0, db.flightGoldSpent or 0, db.flightGoldLost or 0, db.flightGameBest or 0,
        routes, G.grounded or 0, G.fired or 0, G.bumps or 0, G.netted or 0, G.burned or 0, table.concat(ups, ", "),
        tostring(G.Easy()), G.runSpent or 0, G.falls or 0, tostring(G.place))
end

ns.RegisterModule("flightgame", G)

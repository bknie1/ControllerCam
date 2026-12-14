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
--   * It sounds like the game: coins as a rider is netted, a trap shutting when a net lands on something it does
--     not bring down, a chime for a round cleared, a dull note when shot down, a flourish at the flight's end (the
--     game's own sound kits, G.SOUNDS, at the game's own volume: an option turns them off).
--   * The other side's zeppelins drifting by are gunships: a few nets bring one down for more gold than a rider,
--     and now and then it throws back, its own way only (its pennant's colour), a taste of their raid.
--   * Later rounds bring the Scourge on bats (plague orbs that weave) and small wind elementals (two nets each;
--     their gusts throw you up or down instead of costing a life). The rounds' events: an escort, their zeppelin's
--     raid, an ambush (riders rush you in waves, some charging straight at you), a drake, a race against their
--     champion (who nets more of the Scourge's bats crossing the sky), a necropolis (plague,
--     and its bats sent out) and Al'Akir, lord of the winds (gusts, lightning that flashes where it will strike,
--     and wind elementals sent out).
--   * Power-ups drift by: a reflecting shield (their throws fly back as your nets). Once a round, a little way in,
--     a tailwind and still air come by together: the sky a step (10%) faster and fuller (more riders, more often:
--     a hail of them, for those who like it) or slower and emptier, for the rest of the run. A player sets the sky
--     to their liking as they play, with no easy or hard to choose; neither pays more, and the board ranks by
--     rounds cleared, whatever the pace. Rarely a hero answers: Thrall (the Horde's) or Jaina (the Alliance's)
--     strikes every foe in the sky.
--   * Their riders come in sizes from the second round: big ones (three nets, worth more) and quick small ones.
--     Wind elementals dart about, take three nets and throw two gusts at a time.
--   * Hidden until every upgrade is full: the gunsmith's work (Weighted nets, Oiled barrel, Steady hands), kept
--     for every flight and paid for out of your savings, dear and in small steps.
--   * Your side helps: now and then one of yours flies by in a ring (an archer, a defender or a healer); fly into
--     them and they fly with you a while. Before a raider, the goblins' balloon may come: keep their nets off it
--     and it bombs the raider for a quarter of its strength.
--   * Naxxramas's trench: from the second round, now and then (the first time always), a way into it drifts by.
--     Fly into it and the lane turns: you fly down the trench seen from behind your mount, the left stick takes
--     you side to side, and your nets fly away into it, smaller as they go. The Scourge's bats come at you out of
--     the dark at its end, growing as they near, and throw plague; plague clouds rise from its floor. Bats netted
--     pay as anywhere; getting through pays a bonus, and the open sky is there again as you left it. Drawn in a
--     frame of its own (G.deep), from what the lane already has: no new art.
--   * A bombing run: from the third round, a crate of goblin bombs drifts by now and then, in the trench's
--     stead (the first time always). Fly into it and you fly low over the Scourge's camp, seen from the side as
--     ever: LB drops a bomb (a mark on the ground ahead shows where it will land), RB lights a flare that draws
--     their plague off you. Their spires fling plague up at you; fly into a building and it bumps you. What you
--     wreck pays flight gold, getting through a bonus, and your best bombing run is kept. LB and RB are the same
--     keys the game already binds while it is played: only what they do changes, and only over the camp.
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
          net = MEDIA .. "net", gun = MEDIA .. "netgun", pennant = MEDIA .. "pennant", necropolis = MEDIA .. "necropolis",
          windlord = MEDIA .. "windlord", windling = MEDIA .. "windling", gust = MEDIA .. "gust",
          balloon = MEDIA .. "balloon", bomb = MEDIA .. "bomb" }
-- each mount's own wing: an eagle's feathers on a gryphon, leather on a wind rider and on a bat
G.WINGS = { gryphon = MEDIA .. "wing_gryphon", windrider = MEDIA .. "wing_windrider", bat = MEDIA .. "wing_bat" }
-- the power-ups, in the game's own icons
G.PICKUP_ART = { shield = "Interface\\Icons\\Spell_Holy_PowerWordShield", fast = "Interface\\Icons\\Ability_Rogue_Sprint",
                 slow = "Interface\\Icons\\Spell_Nature_Slow", trench = "Interface\\Icons\\Spell_Shadow_RaiseDead",
                 raid = MEDIA .. "bomb" }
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
G.RIDERS = 4                       -- riders in the lane at once, at most (in open sky)
G.RIDER_SLOTS = 8                  -- (and in an ambush, when they rush you)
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
G.BEAT = 0.62                      -- a flap: one slow stroke of the wings, this long: up, then hard down, then back
G.RIDER_STROKE = 2.6               -- a rider's mount beats its wings once in this long, and glides the rest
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
G.EVENTS = { "escort", "boss", "ambush", "drake", "rival", "necropolis", "windlord" }
G.RAIDERS = { boss = true, drake = true, necropolis = true, windlord = true }   -- (the rounds a raider ends)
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
-- Their gunships: the other side's zeppelins drifting by take a few nets to bring down (worth more than a rider),
-- and now and then throw back; each throws one way only (as their raiding zeppelin does), its pennant's colour
G.GUN_HP = { 3, 5 }
G.GUN_BONUS = 8
G.GUN_SHOT = { 3.5, 5.5 }
G.GUN_COLOUR = { aimed = { 1, 0.36, 0.3 }, lob = { 1, 0.66, 0.24 }, fan = { 0.76, 0.48, 1 }, wave = { 0.44, 0.95, 0.5 } }
-- The Scourge on bats (from the fourth round, and the necropolis's own): they swoop more and throw plague, slow
-- green orbs that weave; small wind elementals (from the fifth, and the wind lord's): two nets each, and their
-- gusts throw you up or down rather than cost a life
G.SCOURGE, G.SCOURGE_FROM = 0.3, 4
G.WINDLINGS, G.WINDLINGS_FROM = 0.25, 5
G.WINDLING_HP, G.WINDLING_SPEED = 3, { 50, 66 }
G.ORB_SPEED, G.GUST_SPEED = 80, 100
G.GUST_PUSH = 165                          -- a gust on you: thrown up or down this hard
-- A wind elemental will not hold still: it darts up or down every so often (hard to net), and throws twice, the
-- second gust of each throw a little off the first (get clear of one and the other may have you)
G.DART_EVERY, G.DART, G.DART_SPEED = { 0.8, 1.4 }, { 18, 34 }, 110
G.WIND_THROWS, G.WIND_AGAIN, G.GUST_OFF = 2, 0.7, 22
-- Their riders come in sizes (from the second round): a big one is slower, takes three nets, always throws and is
-- worth more; a small one is quick and harder to hit
G.SIZES_FROM, G.BIG, G.SMALL = 2, 0.18, 0.2
G.BIG_SIZE, G.BIG_HP, G.BIG_WORTH, G.BIG_SPEED = 1.45, 3, 3, 0.75
G.SMALL_SIZE, G.SMALL_SPEED = 0.7, 1.3
-- The necropolis: it floats in, throws plague and sends out its bats; brought down by nets
G.NECRO_W, G.NECRO_HP, G.NECRO_BONUS = 92, 14, 35
G.NECRO_EVERY = { 1.8, 2.6 }
-- The lord of the winds: gusts, lightning that flashes where it will strike, and wind elementals sent out
G.LORD_W, G.LORD_HP, G.LORD_BONUS = 96, 16, 40
G.LORD_EVERY = { 1.7, 2.5 }
G.BOLT_WARN, G.BOLT_LIFE, G.BOLT_HIT = 0.8, 0.25, 8   -- lightning: flashes this long first, strikes this long, this near
-- Power-ups drifting by now and then: a shield that throws their nets back. And once each round, a little way in,
-- a tailwind (high) and still air (low) come by together: take one, or neither. A tailwind makes the sky a little
-- faster and fuller (riders come more often, more of them at once: a hail of them, if that is how you like it),
-- still air a little slower and emptier, for the rest of the run. No more gold either way: the board is rounds
-- cleared, so each player sets the sky to their own liking as they play.
G.PICKUP_EVERY = { 22, 34 }
G.PICKUP_REACH = 12
G.PICKUP_SLIDE = 90                -- a power-up inside a treetop or a zeppelin you would bump slides out, up or
                                   -- down, this fast (units a second): one you can't reach is no offer (the
                                   -- user, 2026-12-13: they came on top of zeppelins)
G.SHIELD_TIME = 8
G.PACE_STEP, G.PACE_MIN, G.PACE_MAX = 0.1, 0.6, 2.0
G.PACE_SPEED = 0.5                 -- a step moves the sky only half as much (110%: 5% faster); the rest is how many
G.PACE_OFFER = 4                   -- (both offered this long into each round)
-- Now and then a hero of your side answers (a power-up, rare, from the second round, once a round): Thrall's
-- chain lightning (the Horde's) or Jaina's frost (the Alliance's) strikes every foe in the sky; a raider loses
-- a quarter of its strength (never the last of it)
G.HERO, G.HERO_FROM, G.HERO_HIT = 0.15, 2, 0.25
G.HERO_DELAY, G.HERO_SHOW = 0.5, 2.2       -- the strike comes this long after you take it; the hero shows this long
G.HEROES = {
    Horde = { name = "Thrall", race = "Orc", art = "Interface\\Icons\\Spell_Nature_ChainLightning", colour = { 0.6, 0.8, 1 } },
    Alliance = { name = "Jaina", race = "Human", female = true, art = "Interface\\Icons\\Spell_Frost_FrostNova",
                 colour = { 0.65, 0.9, 1 } },
}
-- Allies: now and then one of your own side flies by (a ring round them); fly into them and they fly with you for
-- a while. An archer throws nets of their own at what is ahead, a defender flies just ahead of you and takes what
-- is thrown your way (a few throws), a healer mends a lost life now and then.
G.ALLY_EVERY, G.ALLY_FIRST = { 40, 60 }, 18
G.ALLY_TIME, G.ALLY_REACH = 25, 14
G.ALLY_SHOT, G.ALLY_BLOCKS = 1.6, 4
G.ALLY_MEND, G.ALLY_MENDS = 8, 2
G.ALLIES = {
    archer = { art = "Interface\\Icons\\INV_Weapon_Bow_07", colour = { 1, 0.85, 0.45 } },
    defender = { art = "Interface\\Icons\\INV_Shield_06", colour = { 0.75, 0.82, 1 } },
    healer = { art = "Interface\\Icons\\Spell_Holy_FlashHeal", colour = { 0.6, 1, 0.7 } },
}
G.ALLY_KINDS = { "archer", "defender", "healer" }
-- The goblins' balloon: before a raider comes, now and then their balloon drifts in to be seen through. Keep
-- their nets off it (it takes a few) and when the raider comes it flies over it and drops a bomb: a quarter of
-- the raider's strength (never the last of it).
G.BALLOON, G.BALLOON_LEAD = 0.6, 16        -- how often, and this long before the raider
G.BALLOON_HP, G.BALLOON_W = 4, 34
G.BOMB = 0.25
-- A race: their champion flies beside you and races you for the Scourge's bats crossing the sky. Catch more
-- than they do for the most gold, a draw for a little; their nets catch bats only, never you.
G.RIVAL_TIME, G.RIVAL_EVERY, G.RIVAL_SHOT = 24, { 0.7, 1.2 }, 1.1
G.RIVAL_WIN, G.RIVAL_DRAW = 20, 8
G.RIVAL_AT, G.RIVAL_CLIMB, G.RIVAL_AIM = 36, 70, 9   -- where they fly (ahead of you), how fast they climb, how near
                                                     -- a bat's height they fire
-- An ambush: their riders rush you in waves, some throwing, some charging straight at you (net them or get out
-- of their way); come through it for this much
G.AMBUSH_WAVES, G.AMBUSH_EVERY, G.AMBUSH_BONUS = 3, 4.5, 15
G.CHARGE_SPEED, G.CHARGE_TURN = 1.3, 45     -- a charger: this much faster, turning toward you this fast
-- Naxxramas's trench: from the second round, now and then, a way into the necropolis's trench drifts by (the
-- first time always, after that not every round). Fly into it and the lane turns: you fly down the trench seen
-- from behind your mount, the left stick takes you side to side and the nets fly away into it. The Scourge's bats
-- come at you out of the dark at its end, growing as they near, and throw plague; plague clouds rise from its
-- floor. Get through for a bonus, then the open sky again, the run as it was.
G.TRENCH_FROM, G.TRENCH_CHANCE = 2, 0.4    -- (from this round; after the first time, offered this often a round)
G.TRENCH_OFFER = 12                        -- (this long into the round)
G.TRENCH_TIME, G.TRENCH_BONUS = 28, 25     -- how long the run down it lasts; getting through is worth this
G.TRENCH_OUT = 1.4                         -- the light at its end, as you fly out
-- How it is seen: a point at (lx across, ly up, z deep) is drawn at the lane's middle + (lx, ly) / z, from its
-- vanishing point (G.TRENCH_VP over the lane's foot). You fly at depth 1; things come into sight at G.TRENCH_FAR.
G.TRENCH_VP, G.TRENCH_FAR = 92, 10
G.TRENCH_WALL, G.TRENCH_FLOOR, G.TRENCH_LIP = 140, -86, 34   -- its walls (either side), its floor, their tops
G.TRENCH_ME = -44                          -- the height you fly at
G.TRENCH_SIDE, G.TRENCH_MOVE = 104, 175    -- how far to either side you can go, and how fast at the stick's full
G.TRENCH_SPEED = 3.6                       -- how fast the trench goes by (depth a second)
G.TRENCH_SEG, G.TRENCH_STRIPS = 1, 3       -- a buttress at every step of depth, the wall between in strips
G.TRENCH_BATS, G.TRENCH_BAT_SPEED = { 1.0, 1.7 }, { 2.4, 3.2 }   -- a bat this often, coming this fast
G.TRENCH_BAT_SLOTS, G.TRENCH_THROW = 6, 6  -- bats at once; a thrower throws once it is this near
G.TRENCH_ORB = 4.4                         -- their plague, coming at you
G.TRENCH_CLOUDS, G.TRENCH_CLOUD_W = { 1.9, 3.0 }, 50   -- plague clouds from the floor: this often, this wide
G.TRENCH_NET = 7.5                         -- your nets, flying away into it
G.TRENCH_DODGE = 16                        -- their plague misses you by this much or more (across)
G.TRENCH_BAT_W = 46                        -- a bat, wing to wing, as large as it is drawn at your depth
-- A bombing run: from the third round, now and then a crate of goblin bombs drifts by in the trench's stead (the
-- first time always). Fly into it and you fly low over the Scourge's camp: LB drops a bomb, RB lights a flare that
-- draws their plague off you. Wreck what you can before the camp is behind you; the open sky waits as it was.
G.RAID_FROM = 3                            -- (from this round; offered instead of the trench, half the time)
G.RAID_TIME, G.RAID_BONUS = 30, 10         -- how long the camp goes by beneath you; getting through is worth this
G.RAID_OUT = 1.2                           -- (the camp behind you: this long, then the open sky)
G.RAID_GROUND = 8                          -- the camp's ground, over the lane's foot
G.RAID_SPEED = 52                          -- it goes by this fast
G.RAID_EVERY = { 1.2, 2.2 }                -- the next of their buildings after this long (between the two)
G.RAID_LOAD, G.RAID_FLARES = 16, 3         -- bombs and flares in the crate
G.RAID_BOMB_EVERY = 0.4                    -- a bomb no sooner than this after the last
G.RAID_FALL = 260                          -- a bomb falls this hard (it keeps your speed: it drops straight down)
G.RAID_BLAST = 7                           -- it wrecks a building it lands this near (past its edge)
G.RAID_FLARE = 2.5                         -- a flare burns this long, and their plague goes after it instead of you
G.RAID_SPIRE_EVERY = { 2.4, 3.4 }          -- a spire flings plague at you this often
G.RAID_SHOT, G.RAID_TURN = 62, 1.5         -- their plague: how fast, and how hard it turns after you (or a flare)
G.RAID_SHOT_LIFE, G.RAID_SHOT_HIT = 4, 9
G.RAID_SLOTS, G.RAID_BOMBS, G.RAID_SHOTS = 7, 6, 6   -- buildings, bombs and plague in sight at once, at most
-- Their buildings: how wide and tall, how many bombs each takes, what it pays, and how often it comes
G.CAMP = {
    cauldron = { w = 20, h = 12, hp = 1, worth = 3, often = 0.4 },
    spire = { w = 11, h = 34, hp = 1, worth = 5, often = 0.4 },
    ziggurat = { w = 42, h = 30, hp = 2, worth = 10, often = 0.2 },
}
G.CAMP_KINDS = { "cauldron", "spire", "ziggurat" }
-- Upgrades: three levels each, at these prices (a run's own gold has to do: the first within a few catches)
G.UPGRADES = {
    { key = "net", label = "Wider net", tip = "catches riders from further away", cost = { 10, 20, 35 } },
    { key = "reload", label = "Quick reload", tip = "fire again sooner, and one more net in the air", cost = { 10, 20, 35 } },
    { key = "harness", label = "Thick harness", tip = "one more life each run", cost = { 15, 30, 50 } },
}
-- The gunsmith's work: hidden until every upgrade above is full (in one run, or kept in the easy game), then on
-- offer for good. Kept for every flight after, and paid for out of your savings (the flight gold you have kept):
-- dear, and small steps, so a player who has flown a long while has an edge, never a different game.
G.MASTERY = {
    { key = "heavy", label = "Weighted nets", tip = "each net counts for more against what takes several",
      cost = { 150, 300, 500 }, mastery = true },
    { key = "swift", label = "Oiled barrel", tip = "your nets fly faster", cost = { 150, 300, 500 }, mastery = true },
    { key = "steady", label = "Steady hands", tip = "a hit fogs your net gun for less long", cost = { 120, 240, 400 },
      mastery = true },
}
-- The game's own sounds (nothing shipped): for each moment the first of these sound kits the client has (by its
-- name in SOUNDKIT, else its number), played as a sound effect, at the game's own volume for those. Moments that
-- come often (a flap, a net fired) stay quiet, and a hit is felt in the lane rather than heard.
G.SOUNDS = {
    catch = { "LOOT_WINDOW_COIN_SOUND", 120 },                                  -- coins: a rider netted, gold won
    trap = { "UI_PET_BATTLES_TRAP_READY", { find = "TRAP" } },                  -- a net on something it did not bring down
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
    if (a.wild and true or false) ~= (b.wild and true or false) then return not a.wild end   -- (Wild runs after)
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
--   wild       flown on a HUD older than the newest one known then (Update.lua): marked, and ranked after the rest
-- Anything else is left out, so what is saved stays small and plain. (Runs saved before these names: who, falls
-- and at are read as character, deaths and date.)
function G.Entry(r)
    if type(r) ~= "table" or not tonumber(r.rounds) or not tonumber(r.score) then return nil end
    local character = Text(r.character) or Text(r.who)
    return { name = Text(r.name) or character, character = character, class = Text(r.class),
             rounds = Count(r.rounds), score = Count(r.score), deaths = Count(r.deaths or r.falls),
             date = tonumber(r.date or r.at), route = Text(r.route), from = Text(r.from) or "you",
             guild = Text(r.guild), wild = r.wild == true or nil }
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
-- Your best bombing run: the gold its wrecks paid, how many of the camp's buildings, when, and who flew it
ns.RegisterSaved("flightGameBombing", function(old)
    if type(old) ~= "table" or not tonumber(old.score) then return nil end
    local function N(v) return math.max(0, math.floor(tonumber(v) or 0)) end
    return { score = N(old.score), wrecked = N(old.wrecked), of = N(old.of), date = tonumber(old.date),
             character = Text(old.character) }
end)
-- The gunsmith's: whether it is open to you, and what you have of it
ns.RegisterSaved("flightGameMastery", function(old)
    local out = { open = type(old) == "table" and old.open == true or nil }
    for _, u in ipairs(G.MASTERY) do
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

-- The gunsmith's: open to you (for good, once found), the level of one
function G.Open()
    local m = ns.db and ns.db.flightGameMastery
    return type(m) == "table" and m.open == true
end

function G.Mastery(key)
    local m = ns.db and ns.db.flightGameMastery
    return type(m) == "table" and tonumber(m[key]) or 0
end

-- What LB goes through: the upgrades, and the gunsmith's once open
function G.Shelf()
    local list = {}
    for _, u in ipairs(G.UPGRADES) do list[#list + 1] = u end
    if G.Open() then for _, u in ipairs(G.MASTERY) do list[#list + 1] = u end end
    return list
end

function G.LevelOf(u) return u.mastery and G.Mastery(u.key) or G.Level(u.key) end

-- Every upgrade full (this run's, or the easy game's kept ones)
function G.Full()
    for _, u in ipairs(G.UPGRADES) do if G.Level(u.key) < #u.cost then return false end end
    return true
end

-- What a net does against what takes several (Weighted nets), how fast it flies (Oiled barrel), how long a hit
-- fogs the gun (Steady hands)
function G.Blow() return 1 + 0.25 * G.Mastery("heavy") end
function G.NetSpeed() return G.NET_SPEED * (1 + 0.15 * G.Mastery("swift")) end
function G.Dazed() return G.DAZED * (1 - 0.25 * G.Mastery("steady")) end

-- What each upgrade gives at a level: the net's reach, nets in the air at once, lives
function G.Value(key, lvl)
    if key == "net" then return G.HIT + 3 * lvl end
    if key == "reload" then return G.NETS + lvl end
    return G.LIVES + lvl
end

-- What the next level of it does, in numbers
function G.Effect(key, lvl)
    if key == "heavy" then return L["each net counts %d%% to %d%%"]:format(100 + 25 * lvl, 125 + 25 * lvl) end
    if key == "swift" then return L["nets fly %d%% to %d%% as fast"]:format(100 + 15 * lvl, 115 + 15 * lvl) end
    if key == "steady" then return L["a hit fogs your gun %d%% to %d%% as long"]:format(100 - 25 * lvl, 75 - 25 * lvl) end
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
    self.things, self.riders, self.nets, self.foes, self.fires, self.bolts, self.pickups = {}, {}, {}, {}, {}, {}, {}
    self.phase, self.ship, self.boss, self.drake = "open", nil, nil, nil
    self.nextEvent = (self.roundNo or 1) == 1 and G.EVENT_FIRST or G.EVENT_EVERY
    self.lives, self.purse, self.streak = G.Lives(), 0, 0
    self.cool, self.dazed, self.grace, self.downAt = 0, 0, 0, nil
    self.nudge, self.scatter, self.giftAt = 0, 0, nil
    self.word, self.wordUntil, self.banner, self.bannerUntil = nil, nil, nil, nil
    self.shake, self.flash, self.flapAt, self.firedAt, self.smoke = 0, 0, nil, nil, 0
    self.shield = 0
    self.nextPickup = Between(G.PICKUP_EVERY)
    self.ally, self.recruit, self.nextAlly = nil, nil, G.ALLY_FIRST
    self.balloon, self.bomb, self.balloonTried = nil, nil, false
    self.hero, self.heroDone, self.ambush = nil, false, nil
    self.rival, self.rivalNets = nil, {}
    self.paceOffer = G.PACE_OFFER
    self.trench, self.trenchOffer = nil, G.TRENCH_OFFER
    self.raid = nil
end

-- A new run: round one, every life, no gold yet
function G:NewRun()
    self.clouds = {}
    for i = 1, G.CLOUDS do self.clouds[i] = Cloud((i - 0.5) * (G.W / G.CLOUDS) + 30 * Random()) end
    self.easy = ns.db.flightGameEasy and true or false             -- (as the option stands now, for the whole run)
    self.ups, self.runSpent = {}, 0                                 -- this run's upgrades: none yet
    self.roundNo, self.clock = 1, 0
    self.pace = 1                                                   -- (the sky's pace: the run's, set as it is played)
    Fresh(self)
    self.nextThing, self.nextRider = G.FIRST, G.FIRST + 0.6
    self.gold, self.grounded, self.fired, self.bumps, self.netted, self.burned = 0, 0, 0, 0, 0, 0
    self.falls, self.fallen, self.lost, self.fee = 0, 0, 0, 0
    self.fx, self.streaks, self.far = {}, {}, {}
    for i = 1, G.FAR do self.far[i] = { x = (i - 0.5) * (G.W + 60) / G.FAR - 30, h = 16 + 18 * Fancy() } end
    self.nextStreak = 0
    self.route = G.Route()
    self.toldBest, self.toldGun = false, false
    self.trenchSeen, self.trenchRuns = false, 0                      -- (Naxxramas's trench: not offered yet)
    self.raidSeen, self.raidRuns = false, 0                          -- (nor a bombing run)
    self.started = true
    if self.easy and G.Full() then G.Unlock(self) end              -- (the easy game's kept upgrades, all full)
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
        if type(kit) == "table" then id = G.FindSound(kit.find) end
        if type(id) == "number" then
            local ok, willPlay = pcall(PlaySound, id, "SFX")
            if ok and willPlay ~= false then                         -- (a client without that kit says false)
                G.heard[moment] = now
                if not G.told[moment] then                           -- (which one, once: for the HUD's report)
                    G.told[moment] = true
                    ns.Note("flight game: the %s sound is kit %s", moment, tostring(id))
                end
                return id
            end
        end
    end
    return nil
end
G.told = {}

-- The first of the game's own sound kits whose name holds this word (by name, A to Z), looked up once
function G.FindSound(word)
    G.found = G.found or {}
    if G.found[word] ~= nil then return G.found[word] or nil end
    local names = {}
    if type(SOUNDKIT) == "table" then
        for name, id in pairs(SOUNDKIT) do
            if type(name) == "string" and type(id) == "number" and name:find(word, 1, true) then names[#names + 1] = name end
        end
    end
    table.sort(names)
    G.found[word] = names[1] and SOUNDKIT[names[1]] or false
    return G.found[word] or nil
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

-- The sky's pace: how fast it goes (a step only half felt), how much more often riders come, how many at once
function G:Speed() return 1 + ((self.pace or 1) - 1) * G.PACE_SPEED end
function G:Swarm() return self.pace or 1 end
function G:RiderCap()
    return math.min(G.RIDER_SLOTS, G.RIDERS + math.max(0, math.floor(((self.pace or 1) - 1) / 0.25 + 0.01)))
end

-- Where your mount flies across the lane: G.X, edged forward or back with the left stick
function G:MountX()
    return G.X + (self.nudge or 0)
end

-- Where you are drawn in the lane: on your mount, or down Naxxramas's trench behind it
function G:Me()
    local tr = self.trench
    if tr then return G.W / 2 + tr.lx, G.TRENCH_VP + G.TRENCH_ME end
    return self:MountX(), self.y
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
    if self.state ~= "playing" or self.phase == "down" or self.trench then return false end
    self.vy = G.FLAP
    self.flapAt = self.clock
    if self.fx and not ns.Calm() and #self.fx < G.SPARKS then             -- a puff of air under the wings
        self.fx[#self.fx + 1] = { x = self:MountX() - 4, y = self.y - 9, vx = -G.SPEED, vy = -26, age = 0, life = 0.35,
                                  r = 0.85, g = 0.92, b = 1, size = 7, puff = true }
    end
    return true
end

-- Your own nets in the air (an archer's fly with them, and do not count against yours)
function G.OwnNets(nets)
    local n = 0
    for _, net in ipairs(nets) do if not net.ally then n = n + 1 end end
    return n
end

function G:Fire()
    local nets = self.trench and self.trench.nets or self.nets
    if self.state ~= "playing" or self.phase == "down" or self.raid or self.cool > 0 or self.dazed > 0
            or G.OwnNets(nets) >= G.Nets() * ((self.scatter or 0) > 0 and 3 or 1) then
        return false
    end
    if self.trench then return self:TrenchFire() end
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
    if r.quarry and self.rival then self.rival.you = self.rival.you + 1 end   -- (one more to you in the race)
    self.streak = self.streak + 1
    self.grounded = self.grounded + 1
    local worth = math.min(G.WORTH, self.streak) + (r.worth or 0)   -- (a big one: more)
    self:Pop(r.x, r.y + 12 * (r.size or 1), ("+%d"):format(worth))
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
    if self.raid then self:EndRaid() end                            -- (over the camp: the sky as it was, then cleared)
    local lost = self.purse or 0
    local fee = G.Fee(self.gold - lost)
    ns.db.flightGoldLost = (ns.db.flightGoldLost or 0) + lost + fee
    self.gold = math.max(0, self.gold - lost - fee)
    self.purse, self.lost, self.fee = 0, lost, fee
    self.falls = (self.falls or 0) + 1
    self.fallen = (self.fallen or 0) + fee
    self.phase, self.downAt = "down", self.clock
    self.ship, self.boss, self.drake, self.ambush = nil, nil, nil, nil
    self.foes, self.fires, self.nets, self.bolts = {}, {}, {}, {}
    self.scatter, self.shield = 0, 0
    self.ally, self.recruit, self.balloon, self.bomb, self.hero = nil, nil, nil, nil, nil
    self.rival, self.rivalNets = nil, {}
    self.trench = nil                                               -- (shot down in the trench: out of it)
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
    self.grace, self.dazed = G.GRACE, G.Dazed()
    self.shake, self.flash = G.SHAKE, G.FLASH
    local x, y = self:Me()
    if why == "fire" then self:Burst(x, y, 7, 1, 0.55, 0.2) else self:Burst(x, y, 7, 1, 0.5, 0.45) end
    self.streak = 0
    if why == "bump" or why == "ram" then self.bumps = self.bumps + 1
    elseif why == "net" then self.netted = self.netted + 1
    else self.burned = self.burned + 1 end
    if self.lives <= 0 then
        self.lives = 0
        self:ShotDown()
        return true
    end
    if why == "bump" then self:Say(L["Bumped! Lives left: %d"]:format(self.lives))
    elseif why == "ram" then self:Say(L["Rammed! Lives left: %d"]:format(self.lives))
    elseif why == "net" then self:Say(L["Netted! Lives left: %d"]:format(self.lives))
    elseif why == "plague" then self:Say(L["Plagued! Lives left: %d"]:format(self.lives))
    elseif why == "bolt" then self:Say(L["Struck by lightning! Lives left: %d"]:format(self.lives))
    else self:Say(L["Scorched! Lives left: %d"]:format(self.lives)) end
    return true
end

-- A gust on you: no life lost, but it throws you up (struck from below) or down
function G:Push(f)
    if self.phase == "down" then return false end
    local up = f.y < self.y
    self.vy = up and G.GUST_PUSH or -G.GUST_PUSH
    self.shake = G.SHAKE * 0.5
    self:Burst(self:MountX(), self.y, 5, 0.8, 0.9, 1)
    self:Say(up and L["A gust throws you up!"] or L["A gust throws you down!"], 1.2)
    return true
end

-- Your reflecting shield: what they threw flies back at them, as a net of yours
function G:Reflect(f)
    self.nets[#self.nets + 1] = { x = f.x, y = f.y, vy = -(f.vy or 0) * 0.3, spin = 0, from = f.x - 20 }
    self:Burst(f.x, f.y, 4, 0.6, 0.85, 1)
    return true
end

-- A power-up flown into: the shield, a hero of your side, or a tailwind or still air (the sky a step faster and
-- fuller, or slower and emptier, for the rest of the run; the gold the same). The other of the pair goes with it.
function G:Take(kind)
    self:Burst(self:MountX(), self.y, 6, 0.7, 0.9, 1)
    if kind == "shield" then
        self.shield = G.SHIELD_TIME
        self:Say(L["Reflecting shield: their throws fly back at them for %d seconds"]:format(G.SHIELD_TIME), 2.5)
    elseif kind == "hero" then
        local mine = G.Sides()
        self.hero = { side = mine, t = 0 }
        self.heroDone = true
        self:Say(mine == "Alliance" and L["Jaina answers! Her frost strikes every foe in the sky"]
            or L["Thrall answers! His chain lightning strikes every foe in the sky"], 3)
    elseif kind == "trench" then
        self:EnterTrench()
    elseif kind == "raid" then
        self:EnterRaid()
    else
        local step = kind == "fast" and G.PACE_STEP or -G.PACE_STEP
        self.pace = ns.Clamp(math.floor(((self.pace or 1) + step) * 10 + 0.5) / 10, G.PACE_MIN, G.PACE_MAX)
        local now = math.floor(self.pace * 100 + 0.5)
        self:Say((kind == "fast" and L["Tailwind: the sky a little faster, and fuller (%d%% now)"]
            or L["Still air: the sky a little slower, and emptier (%d%% now)"]):format(now), 2.5)
        for _, p in ipairs(self.pickups or {}) do                    -- (the other of the two goes with it)
            if p.pair then p.gone = true end
        end
    end
    ns.Note("flight game: took %s", kind)
    return true
end

-- A blow to a raider or the drake from a hero or the goblins' bomb: this share of its strength, never the last
function G.Strike(foe, share)
    if not foe or foe.down or foe.fled or foe.leaving then return 0 end
    local take = math.min(math.max(1, math.ceil((foe.full or foe.hp) * share)), foe.hp - 1)
    if take <= 0 then return 0 end
    foe.hp, foe.hitAt = foe.hp - take, nil
    return take
end

-- The hero's strike: every rider in the sky grounded (each worth as a catch), every gunship brought down, every
-- throw and fire gone, a raider a quarter weaker. Returns where it struck (for the lightning drawn to each).
function G:HeroStrike()
    local at = {}
    for _, r in ipairs(self.riders) do
        if not r.down and r.x < G.W + 4 then
            at[#at + 1] = { x = r.x, y = r.y }
            self:Ground(r)
        end
    end
    for _, t in ipairs(self.things) do
        if t.gun and not t.down and t.x < G.W + t.w / 2 then
            at[#at + 1] = { x = t.x, y = t.y }
            t.down, t.hp = true, 0
            self:Earn(G.GUN_BONUS)
            self:Pop(t.x, t.y + 10, ("+%d"):format(G.GUN_BONUS))
        end
    end
    for _, list in ipairs({ self.foes, self.fires }) do
        for _, f in ipairs(list) do if #at < 12 then at[#at + 1] = { x = f.x, y = f.y } end end
    end
    self.foes, self.fires, self.bolts = {}, {}, {}
    local foe = (self.boss and not self.boss.down and self.boss) or self.drake
    if G.Strike(foe, G.HERO_HIT) > 0 then
        at[#at + 1] = { x = foe.x, y = foe.y }
        foe.hitAt = self.clock
    end
    for _, p in ipairs(at) do self:Burst(p.x, p.y, 4, 0.7, 0.88, 1) end
    self.shake = G.SHAKE * 0.6
    ns.Note("flight game: the hero struck %d", #at)
    return at
end

-- One of your side, flying by: { kind, race, female } (who they are is chosen as they come)
function G.Ally(kind)
    local people = G.PEOPLES[(G.Sides())]
    return { kind = kind, race = people.races[math.floor(Random() * #people.races) + 1] or people.races[1],
             female = Random() < 0.5 }
end

-- An ally of your side, flown into: with you for a while, each kind its own way
function G:Recruit(kind, who)
    local people = G.PEOPLES[(G.Sides())]
    who = who or G.Ally(kind)
    self.ally = { kind = kind, race = who.race, female = who.female, mount = people.mount, x = who.x or self:MountX(),
                  y = who.y or self.y, left = G.ALLY_TIME, cool = 0.6, blocks = G.ALLY_BLOCKS, mends = 0, mend = G.ALLY_MEND }
    self.recruit = nil
    self:Burst(self:MountX(), self.y, 6, 1, 0.9, 0.6)
    self:Say(kind == "archer" and L["An archer joins you: their nets fly with yours for %d seconds"]:format(G.ALLY_TIME)
        or kind == "defender" and L["A defender joins you: they fly ahead and take what is thrown at you"]
        or L["A healer joins you: they mend a lost life now and then"], 3)
    ns.Note("flight game: a %s joined", kind)
    return self.ally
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
    local shelf = G.Shelf()
    self.pick = (self.pick or 0) % #shelf + 1
    local u = shelf[self.pick]
    local lvl = G.LevelOf(u)
    local text = ("%s: %s"):format(L[u.label], L[u.tip])
    if lvl < #u.cost then text = ("%s (%s)"):format(text, G.Effect(u.key, lvl)) end
    self:Say(text, 3)
end

function G:Buy()
    local u = G.Shelf()[self.pick] or G.UPGRADES[1]
    local lvl = G.LevelOf(u)
    if lvl >= #u.cost then
        self:Say(L["%s is fully upgraded"]:format(L[u.label]), 2)
        return false
    end
    local cost, have = u.cost[lvl + 1], u.mastery and G.Savings() or G.Wallet()
    if have < cost then
        self:Say((u.mastery and L["%d more saved flight gold for that"] or L["%d more flight gold for that"])
            :format(cost - have), 2)
        return false
    end
    local effect = G.Effect(u.key, lvl)
    if u.mastery then                                               -- the gunsmith's: kept, out of your savings
        ns.db.flightGoldSpent = (ns.db.flightGoldSpent or 0) + cost
        ns.db.flightGameMastery[u.key] = lvl + 1
    elseif G.Easy() then                                                -- kept, and paid for out of your savings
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
    if not u.mastery and G.Full() then G.Unlock(self) end
    return true
end

-- Every upgrade full: the gunsmith's work is on offer from now on (said once, the first time)
function G.Unlock(self)
    local m = ns.db.flightGameMastery
    if type(m) ~= "table" then m = {} ns.db.flightGameMastery = m end
    if m.open then return false end
    m.open = true
    self:Banner(L["The gunsmith has more for you"], 3)
    self:Say(L["Kept for every flight after, and paid for out of your savings: see them among the upgrades"], 4)
    ns.Note("flight game: the gunsmith's upgrades are open")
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
    local z = { kind = "zeppelin", side = side or Side(), x = x, y = y, base = y, w = w, h = w / 2, drift = drift,
                phase = Random() * 6.28 }
    local _, theirs = G.Sides()
    if z.side == theirs then                                -- the other side's: a gunship (G.GUN_HP nets bring it down)
        z.gun = G.PATTERNS[math.floor(Random() * #G.PATTERNS) + 1] or "aimed"
        z.hp = math.floor(Between(G.GUN_HP) + 0.5)
        z.full, z.shot = z.hp, Between(G.GUN_SHOT)
    end
    return z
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

-- Where a power-up at (x, y) is clear of what you would bump (a treetop; a zeppelin not your side's; their
-- raider): the nearest height in the lane, above or below, or nil where it is clear already
function G.ClearOf(list, x, y)
    local mine = G.Sides()
    for _, t in ipairs(list) do
        if t and not t.down and t.x and t.w and not (t.kind == "zeppelin" and t.side == mine)
                and G.Touches(t, y, 0, x) then
            local lo, hi = G.PICKUP_REACH, G.H - G.PICKUP_REACH
            if t.kind == "tree" then
                return math.min(hi, t.top + G.REACH + 2)
            end
            local b = (t.h or t.w) * 0.3 + G.REACH + 2
            local up, down = t.y + b, t.y - b
            local best = math.abs(up - y) <= math.abs(down - y) and up or down
            if best > hi then best = down elseif best < lo then best = up end
            return math.max(lo, math.min(hi, best))
        end
    end
    return nil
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

-- Something of theirs thrown, at you or at your side's zeppelin: a net, a plague orb (slow, weaving) or a gust
local function Throw(self, x, y, tx, ty, at, curve, weave, kind)
    local speed = kind == "orb" and G.ORB_SPEED or kind == "gust" and G.GUST_SPEED or G.FOE_SPEED
    local s = Shot(self.foes, speed, x, y, tx, ty, curve, weave or (kind == "orb" and 8 or nil))
    s.at, s.kind = at, kind
    return s
end

-- Its way along: a little further left, bending or weaving as it was thrown
local function Fly(s, dt)
    s.t = (s.t or 0) + dt
    s.x = s.x - (s.vx or G.FOE_SPEED) * dt
    s.vy = (s.vy or 0) + (s.ay or 0) * dt
    s.cy = (s.cy or s.y) + s.vy * dt
    s.y = s.cy + (s.amp or 0) * math.sin(s.t * 7)
end

-- Their zeppelin throws: straight at you, curving, three in a fan, or weaving (a gunship only its own way)
local function Volley(self, b, kind)
    kind = kind or G.PATTERNS[math.floor(Random() * b.patterns) + 1] or "aimed"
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

-- Who comes the other way: one of their riders, the Scourge on a bat, or a small wind elemental
local function NewRider(self, kind, hard, x, base)
    base = base or (16 + (G.H - 32) * Random())
    local r = { x = x or (G.W + 12), y = base, base = base, kind = kind }
    if kind == "wind" then
        r.speed, r.hp, r.shooter, r.swoop = Between(G.WINDLING_SPEED), G.WINDLING_HP, true, 9
    elseif kind == "scourge" then
        r.speed, r.race, r.mount, r.swoop = Between(G.RIDER_SPEED), "Scourge", "bat", 12
        r.shooter = Random() < 0.5
    else
        local who = G.Others()
        r.speed = Between(G.RIDER_SPEED)
        r.race = who.races[math.floor(Random() * #who.races) + 1] or who.races[1]
        r.female = Random() < 0.5
        r.mount = (r.race == "Scourge" and Random() < 0.5) and "bat" or who.mount
    end
    if not kind and (self.roundNo or 1) >= G.SIZES_FROM then        -- (from the second round, some big, some small)
        local roll = Random()
        if roll < G.BIG then
            r.size, r.hp, r.worth, r.speed, r.shooter = G.BIG_SIZE, G.BIG_HP, G.BIG_WORTH, r.speed * G.BIG_SPEED, true
        elseif roll < G.BIG + G.SMALL then
            r.size, r.speed = G.SMALL_SIZE, r.speed * G.SMALL_SPEED
        end
    end
    if kind == "wind" then r.dart, r.dartTo = Between(G.DART_EVERY), base end
    r.phase = Random() * 6.28
    if r.shooter == nil then r.shooter = Random() < G.SHOOTERS * (hard or 1) end
    return r
end
G.NewRider = NewRider

-- The necropolis and the lord of the winds: their attacks, in turn
local function Attack(self, b, hard)
    local x, y, me = b.x - b.w * 0.4, b.y, self:MountX()
    b.turn = (b.turn or 0) + 1
    if b.kind == "necropolis" then
        if b.turn % 3 == 0 then                                          -- out come its bats
            for _, dy in ipairs({ 18, -18 }) do
                if #self.riders < G.RIDERS then
                    local r = NewRider(self, "scourge", hard, b.x - b.w * 0.3, ns.Clamp(b.y + dy, 16, G.H - 16))
                    r.shooter = true
                    self.riders[#self.riders + 1] = r
                end
            end
            self:Say(L["The necropolis sends out its bats"], 2)
        else                                                              -- plague, three orbs in a fan
            for _, dy in ipairs({ -30, 0, 30 }) do Throw(self, x, y - b.h * 0.1, me, self.y + dy, "you", nil, nil, "orb") end
        end
        b.shot = Between(G.NECRO_EVERY) / hard
    elseif b.kind == "windlord" then
        local turn = b.turn % 3
        if turn == 1 then                                                 -- gusts, in a fan
            for _, dy in ipairs({ -28, 0, 28 }) do Throw(self, x, y, me, self.y + dy, "you", nil, nil, "gust") end
        elseif turn == 2 then                                             -- lightning: where you are, and elsewhere
            local other = self.y > G.H / 2 and self.y - 40 - 30 * Random() or self.y + 40 + 30 * Random()
            for _, at in ipairs({ self.y, ns.Clamp(other, 14, G.H - 14) }) do
                if #self.bolts < 4 then self.bolts[#self.bolts + 1] = { y = at, warn = G.BOLT_WARN, life = G.BOLT_LIFE } end
            end
        else                                                              -- wind elementals, sent out
            for _, dy in ipairs({ 22, -22 }) do
                if #self.riders < G.RIDERS then
                    self.riders[#self.riders + 1] = NewRider(self, "wind", hard, b.x - b.w * 0.2,
                        ns.Clamp(b.y + dy, 16, G.H - 16))
                end
            end
            self:Say(L["Al'Akir sends out the winds"], 2)
        end
        b.shot = Between(G.LORD_EVERY) / hard
    else
        Volley(self, b)
        b.shot = Between(G.BOSS_SHOT) / hard
    end
end

-- Is this point on a raider: a zeppelin's envelope, the necropolis's stone, the wind lord's body?
function G.HitsBoss(b, x, y)
    if b.kind == "necropolis" then
        return ((x - b.x) / (b.w * 0.44)) ^ 2 + ((y - b.y + b.h * 0.05) / (b.h * 0.3)) ^ 2 < 1
    elseif b.kind == "windlord" then
        return ((x - b.x) / (b.w * 0.3)) ^ 2 + ((y - b.y - b.h * 0.15) / (b.h * 0.35)) ^ 2 < 1
    end
    return OnEnvelope(b, x, y)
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
    if self.balloon and not self.balloon.down then self.balloon.go = true end   -- (off to drop its bomb)
    if kind == "rival" then
        local who = G.Others()
        self.rival = { race = who.races[math.floor(Random() * #who.races) + 1] or who.races[1], female = Random() < 0.5,
                       mount = who.mount, side = theirs, x = -20, y = G.H * 0.3, cool = 1.2, score = 0, you = 0,
                       time = G.RIVAL_TIME, next = 0.5 }
        self.rivalNets = {}
        self.phase = "rival"
        self:Say(L["Their champion races you for the Scourge's bats: catch more than they do"], 3.5)
    elseif kind == "ambush" then
        self.ambush = { waves = math.min(G.AMBUSH_WAVES + cycle, 5), sent = 0, next = 0.6 }
        self.phase = "ambush"
        self:Say(L["An ambush! Riders rush you: net them, or get out of their way"], 3)
    elseif kind == "escort" then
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
    elseif kind == "necropolis" or kind == "windlord" then
        local necro = kind == "necropolis"
        local w = necro and G.NECRO_W or G.LORD_W
        local hp = (necro and G.NECRO_HP or G.LORD_HP) + 3 * cycle
        self.boss = { kind = kind, x = G.W + w / 2, y = G.H / 2, w = w, h = w, hp = hp, full = hp, shot = 2.5,
                      time = 0, turn = 0 }
        self.phase = "boss"
        self:Say(necro and L["A necropolis of the Scourge! Dodge its plague and its bats, and net it down"]
            or L["Al'Akir, lord of the winds! His gusts throw you about; his lightning strikes where it flashes"], 3.5)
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
    self.phase, self.ship, self.boss, self.drake, self.ambush = "open", nil, nil, nil, nil
    self.bolts = {}
    self.balloonTried, self.heroDone = false, false
    self.paceOffer = G.PACE_OFFER                                   -- (the next round's tailwind and still air)
    self.trenchOffer = G.TRENCH_OFFER                               -- (and now and then, the way into the trench)
    if self.balloon then self.balloon.leaving = true end            -- (its bomb not dropped: it drifts off)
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
        name = ns.Comm and ns.Comm.Me() or (ok and Plain(n)) or nil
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

-- Runs kept from before names were whole say the first name alone: yours take your whole name (once it is known),
-- a guildmate's the whole name of who sent them
function G.Mend()
    local C, db = ns.Comm, ns.db
    if not (C and db) then return end
    local me = C.Me()
    if me and me:find(" ", 1, true) then
        local first = C.First(me)
        for _, r in ipairs(db.flightGameBoard or {}) do
            if r.from == "you" and r.character == first then
                r.character = me
                if r.name == first then r.name = me end
            end
        end
    end
    for _, r in ipairs(db.flightGameGuild or {}) do
        if r.from and r.character ~= r.from and r.character == C.First(r.from) then
            r.character, r.name = r.from, r.from
        end
    end
end

-- Your runs, as they are kept: each whole in itself, ready to be sent as it is
function G.Mine()
    G.Mend()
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
    local C = ns.Comm
    local function Same(a, b) return a == b or (C ~= nil and C.Same(a, b)) end
    for _, r in ipairs(runs) do
        local e = G.Entry(r)
        if e then
            e.from, e.guild = from, guild
            e.wild = ns.Update and ns.Update.WildFrom(from) or nil
            -- (an older HUD names its own runs by the first name: the sender's whole name is on the message)
            if C and e.character ~= from and e.character == C.First(from) then e.character, e.name = from, from end
            local seen = false
            for _, k in ipairs(kept) do
                if Same(k.from, from) and Same(k.character, e.character) and k.date == e.date and k.rounds == e.rounds
                        and k.score == e.score then
                    seen = true
                    if #from > #k.from then k.from = from end                    -- (the whole names, now known)
                    if #(e.character or "") > #(k.character or "") then k.character, k.name = e.character, e.name end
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
    G.Mend()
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
                            route = self.route, from = "you",
                            wild = ns.Update and ns.Update.WildFrom("you") or nil })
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

-- Their champion: they fly just ahead of you, climb and dive after the nearest bat and net it when level with
-- it. The bats come for a while; when the last has gone by, the race is decided and they fly off.
function G:StepRival(dt, real, me, hard, down)
    local nets = self.rivalNets or {}
    for i = #nets, 1, -1 do                                 -- their nets: bats only
        local n = nets[i]
        n.x, n.spin = n.x + G.NET_SPEED * dt, n.spin + dt * 6
        local hit = false
        for _, r in ipairs(self.riders) do
            if r.quarry and not r.down and math.abs(r.x - n.x) < G.HIT and math.abs(r.y - n.y) < G.HIT then
                r.down, r.fall, r.downAt, r.by = true, G.DROP, self.clock, "rival"
                if self.rival then self.rival.score = self.rival.score + 1 end
                self:Burst(r.x, r.y, 6, 1, 0.45, 0.4)
                hit = true
                break
            end
        end
        if hit or n.x > G.W + 10 then table.remove(nets, i) end
    end
    local v = self.rival
    if not v then return end
    if v.leaving then
        v.x, v.y = v.x + 70 * dt, v.y + 30 * dt
        if v.x > G.W + 20 or v.y > G.H + 20 then self.rival = nil end
        return
    end
    v.x = v.x + (G.X + G.RIVAL_AT - v.x) * math.min(1, 2 * real)
    local aim
    for _, r in ipairs(self.riders) do
        if r.quarry and not r.down and r.x > v.x + 20 and r.x < G.W and (not aim or r.x < aim.x) then aim = r end
    end
    local ty = aim and aim.y or G.H / 2
    v.y = ns.Clamp(v.y + ns.Clamp(ty - v.y, -G.RIVAL_CLIMB * dt, G.RIVAL_CLIMB * dt), G.EDGE, G.H - G.EDGE)
    v.cool = v.cool - real
    if aim and v.cool <= 0 and math.abs(aim.y - v.y) < G.RIVAL_AIM then
        nets[#nets + 1] = { x = v.x + 10, y = v.y, spin = 0, from = v.x + 10 }
        v.cool, v.firedAt = G.RIVAL_SHOT / math.sqrt(hard), self.clock
    end
    self.rivalNets = nets
    if self.phase ~= "rival" or down then return end
    v.time, v.next = v.time - real, v.next - real
    if v.time > 0 then
        if v.next <= 0 then                                 -- the Scourge's bats cross: they throw nothing
            v.next = Between(G.RIVAL_EVERY) / math.sqrt(hard)
            if #self.riders < G.RIDER_SLOTS then
                local r = NewRider(self, "scourge", hard)
                r.shooter, r.quarry = false, true
                self.riders[#self.riders + 1] = r
            end
        end
        return
    end
    for _, r in ipairs(self.riders) do if r.quarry and not r.down then return end end   -- (the last still crossing)
    v.leaving = true
    local you, them = v.you, v.score
    ns.Note("flight game: the race against their champion, %d to %d", you, them)
    if you > them then
        self:Earn(G.RIVAL_WIN)
        self:EndEvent(L["You beat their champion, %d to %d: +%d"]:format(you, them, G.RIVAL_WIN))
    elseif you == them then
        self:Earn(G.RIVAL_DRAW)
        self:EndEvent(L["A draw with their champion, %d each: +%d"]:format(you, G.RIVAL_DRAW))
    else
        self:EndEvent(L["Their champion wins, %d to %d"]:format(them, you))
    end
end

-- Your ally: they keep beside you (a defender just ahead), each doing their part, and fly home when their time is
-- up (or a defender has taken all they can)
function G:StepAlly(dt, real, me)
    local a = self.ally
    if not a then return end
    a.left = a.left - real
    if not a.leaving and (a.left <= 0 or (a.kind == "defender" and a.blocks <= 0)) then
        a.leaving = true
        self:Say(L["Your ally flies home"], 2)
    end
    local tx, ty
    if a.leaving then
        tx, ty = a.x - 40, a.y + 60
    elseif a.kind == "defender" then
        tx, ty = me + 22, self.y
    else
        tx, ty = me - 12, self.y + (self.y < G.H - 44 and 26 or -26)
    end
    local k = math.min(1, (a.leaving and 1.5 or 4) * real)
    a.x, a.y = a.x + (tx - a.x) * k, a.y + (ty - a.y) * k
    if a.leaving then
        if a.y > G.H + 20 or a.x < -20 then self.ally = nil end
        return
    end
    if a.kind == "archer" then                              -- a net of their own at what is ahead, now and then
        a.cool = a.cool - real
        if a.cool <= 0 then
            local aim
            for _, r in ipairs(self.riders) do
                if not r.down and r.x > a.x + 24 and r.x < G.W - 4 and (not aim or r.x < aim.x) then aim = r end
            end
            if not aim then
                for _, t in ipairs(self.things) do
                    if t.gun and not t.down and t.x > a.x + 24 and t.x < G.W - 4 then aim = t break end
                end
            end
            local foe = (self.boss and not self.boss.down and self.boss) or self.drake
            if not aim and foe and foe.x < G.W - 30 then aim = foe end
            if aim then
                local x = a.x + 10
                local vy = ns.Clamp((aim.y - a.y) / (math.max(20, aim.x - x) / G.NET_SPEED), -140, 140)
                self.nets[#self.nets + 1] = { x = x, y = a.y, vy = vy, spin = 0, from = x, ally = true }
                a.cool, a.firedAt = G.ALLY_SHOT, self.clock
            else
                a.cool = 0.3
            end
        end
    elseif a.kind == "healer" then                          -- a lost life mended now and then
        if self.lives < G.Lives() and a.mends < G.ALLY_MENDS and self.phase ~= "down" then
            a.mend = a.mend - real
            if a.mend <= 0 then
                a.mend, a.mends = G.ALLY_MEND, a.mends + 1
                self.lives = self.lives + 1
                a.mendedAt = self.clock
                self:Pop(me, self.y + 14, "+1")
                self:Burst(me, self.y, 6, 0.6, 1, 0.7)
                self:Say(L["Your healer mends a life"], 2)
            end
        else
            a.mend = G.ALLY_MEND
        end
    end
end

-- The goblins' balloon: it drifts in and waits over the lane while you keep their nets off it; when the raider
-- comes it flies over it and drops its bomb, then drifts off. Netted too often, it goes down.
function G:StepBalloon(dt)
    local b = self.balloon
    if b then
        local foe = (self.boss and not self.boss.down and self.boss) or (self.drake and not self.drake.fled
            and not self.drake.leaving and self.drake) or nil
        if b.down then
            b.x, b.y = b.x - G.SPEED * 0.5 * dt, b.y - 30 * dt
            if b.y < -30 then self.balloon = nil end
        elseif b.leaving or (b.go and not foe) or (b.go and b.dropped) then
            b.x, b.y = b.x + 30 * dt, b.y + 22 * dt
            if b.y > G.H + 30 or b.x > G.W + 30 then self.balloon = nil end
        elseif b.go then                                    -- over the raider, then the bomb
            b.x = b.x + ns.Clamp(foe.x - b.x, -60 * dt, 60 * dt)
            b.y = b.y + ns.Clamp(G.H - 14 - b.y, -30 * dt, 30 * dt)
            if math.abs(foe.x - b.x) < 4 and foe.x <= G.W - 54 then
                b.dropped = true
                self.bomb = { x = b.x, y = b.y - 10, vy = 0 }
                self:Say(L["The goblins drop their bomb!"], 2)
            end
        else
            b.x = math.max(G.W * 0.42, b.x - 26 * dt)
            b.y = G.H * 0.72 + (ns.Calm() and 0 or math.sin(self.clock * 1.2 + b.phase) * 3)
        end
    end
    local bomb = self.bomb
    if bomb then
        local foe = (self.boss and not self.boss.down and self.boss) or (self.drake and not self.drake.fled
            and not self.drake.leaving and self.drake) or nil
        if not foe then self.bomb = nil return end
        bomb.vy = bomb.vy - 260 * dt
        bomb.y = bomb.y + bomb.vy * dt
        bomb.x = bomb.x + ns.Clamp(foe.x - bomb.x, -80 * dt, 80 * dt)
        if bomb.y <= foe.y + foe.h * 0.15 then
            self.bomb = nil
            local took = G.Strike(foe, G.BOMB)
            foe.hitAt = self.clock
            self:Burst(bomb.x, bomb.y, 12, 1, 0.62, 0.25)
            self:Burst(bomb.x, bomb.y, 6, 1, 0.9, 0.5)
            self.shake = G.SHAKE * 0.7
            G.Sound("trap")
            self:Say(L["The goblins' bomb hits! A quarter of its strength is gone"], 2.5)
            ns.Note("flight game: the goblins' bomb took %d", took)
        end
    end
end

---------------------------------------------------------------------------
-- Naxxramas's trench: seen from behind your mount, everything coming at you out of the dark at its far end
---------------------------------------------------------------------------
-- Where a point down the trench is drawn in the lane (lx across, ly up, z deep), and how large things are there
function G.Deep(lx, ly, z)
    local k = 1 / math.max(0.05, z)
    return G.W / 2 + lx * k, G.TRENCH_VP + ly * k, k
end

-- The way in, flown into: down the trench. The open sky waits as it was (its riders, its round, your nets in the
-- air) and is there again when you come out.
function G:EnterTrench()
    self.trench = { t = 0, lx = 0, vlx = 0, scroll = 0, passed = 0, bats = {}, orbs = {}, clouds = {}, nets = {},
                    nextBat = 1.2, nextCloud = 2.4, caught = 0 }
    self.trenchRuns = (self.trenchRuns or 0) + 1
    self.cool = 0
    self:Banner(L["Naxxramas"], 2.5)
    self:Say(L["Down its trench: the left stick takes you side to side, %s nets the Scourge's bats, keep clear of the plague"]
        :format(G.KeyText and G.KeyText("PAD3") or "X"), 4)
    ns.Note("flight game: into Naxxramas's trench in round %d", self.roundNo)
    return self.trench
end

-- Out the far end: the bonus, and the open sky as you left it (what was thrown at you then is long past, and a
-- moment's grace to find your way again)
function G:LeaveTrench()
    local tr = self.trench
    if not tr then return false end
    self.trench = nil
    self.foes, self.fires, self.bolts = {}, {}, {}
    self.grace = math.max(self.grace or 0, G.GRACE)
    self:Earn(G.TRENCH_BONUS)
    self:Pop(self:MountX(), self.y + 14, ("+%d"):format(G.TRENCH_BONUS))
    self:Burst(self:MountX(), self.y, 8, 0.55, 1, 0.5)
    self:Banner(L["Through Naxxramas! +%d"]:format(G.TRENCH_BONUS), 3)
    G.Sound("cleared")
    ns.Note("flight game: through Naxxramas's trench, %d bats netted", tr.caught)
    return true
end

-- A net fired down the trench, from your gun: away from you, smaller as it goes (scatter nets: three, spreading
-- to either side)
function G:TrenchFire()
    local tr = self.trench
    local lx, ly = tr.lx, G.TRENCH_ME + 4
    tr.nets[#tr.nets + 1] = { lx = lx, ly = ly, z = 1, spin = 0 }
    if (self.scatter or 0) > 0 then
        tr.nets[#tr.nets + 1] = { lx = lx, ly = ly, z = 1, spin = 0, vlx = G.SCATTER_SPREAD }
        tr.nets[#tr.nets + 1] = { lx = lx, ly = ly, z = 1, spin = 0, vlx = -G.SCATTER_SPREAD }
    end
    local x, y = G.Deep(lx, ly + 10, 1)
    self:Burst(x, y, 3, 0.9, 0.95, 1)
    self.cool = G.Reload()
    self.firedAt = self.clock
    self.fired = self.fired + 1
    return true
end

-- Something of theirs reaching you down the trench (plague thrown, a cloud, a bat in your way): the shield takes
-- it, a moment's grace lets it by, else it costs a life. Returns false when it shot you down (out of the trench).
local function Reaches(self, why)
    local x, y = self:Me()
    if self.shield > 0 then
        self:Burst(x, y, 5, 0.6, 0.85, 1)
    elseif self.grace <= 0 then
        self:Hurt(why)
    end
    return self.trench ~= nil
end

-- One step down the trench: you side to side, its walls going by, the Scourge's bats and plague coming at you,
-- your nets flying away into it; at its end, the light, and out
function G:StepTrench(dt, real, hard, calm)
    local tr = self.trench
    tr.t = tr.t + real
    local deep = G.TRENCH_SPEED * dt                                -- (how far the trench went by)
    -- you: the left stick takes you side to side, its walls hold you in
    tr.vlx = G.Stick() * G.TRENCH_MOVE
    tr.lx = ns.Clamp(tr.lx + tr.vlx * real, -G.TRENCH_SIDE, G.TRENCH_SIDE)
    local me = tr.lx
    -- its walls going by (scenery: still with fewer animations)
    if not calm then
        tr.scroll = tr.scroll + deep
        while tr.scroll >= G.TRENCH_SEG do tr.scroll, tr.passed = tr.scroll - G.TRENCH_SEG, tr.passed + 1 end
    end
    -- out of the dark ahead: the Scourge's bats, and plague clouds rising from the floor (none near its end)
    local ending = tr.t >= G.TRENCH_TIME
    if not ending then
        tr.nextBat = tr.nextBat - real
        if tr.nextBat <= 0 then
            tr.nextBat = Between(G.TRENCH_BATS) / (hard * self:Swarm())
            if #tr.bats < G.TRENCH_BAT_SLOTS then
                local base = (Random() * 2 - 1) * G.TRENCH_SIDE
                tr.bats[#tr.bats + 1] = { kind = "scourge", lx = base, base = base, z = G.TRENCH_FAR,
                                          ly = G.TRENCH_ME + (Random() - 0.5) * 24, speed = Between(G.TRENCH_BAT_SPEED),
                                          phase = Random() * 6.28, shooter = Random() < 0.45 * hard }
            end
        end
        tr.nextCloud = tr.nextCloud - real
        if tr.nextCloud <= 0 then
            tr.nextCloud = Between(G.TRENCH_CLOUDS) / math.sqrt(hard)
            tr.clouds[#tr.clouds + 1] = { lx = (Random() * 2 - 1) * (G.TRENCH_SIDE - 10), z = G.TRENCH_FAR,
                                          phase = Random() * 6.28 }
        end
    end
    -- their bats: weaving as they come, a thrower draws back and throws its plague at where you are; one that
    -- reaches you where you fly rams you. A netted one falls to the floor and is carried by.
    for i = #tr.bats, 1, -1 do
        local b = tr.bats[i]
        b.was = b.z
        if b.down then
            b.z, b.ly = b.z - deep, b.ly - G.DROP * 1.6 * dt
            if b.z < 1 or b.ly < G.TRENCH_FLOOR then table.remove(tr.bats, i) end
        else
            b.z = b.z - b.speed * dt
            b.lx = calm and b.base or ns.Clamp(b.base + math.sin(tr.t * 1.5 + b.phase) * 22, -G.TRENCH_SIDE - 10,
                G.TRENCH_SIDE + 10)
            if b.shooter and not b.threw and b.z <= G.TRENCH_THROW then b.threw, b.windup = true, G.WINDUP end
            if b.windup then
                b.windup = b.windup - dt
                if b.windup <= 0 then
                    b.windup, b.thrownAt = nil, self.clock
                    local time = math.max(0.35, (b.z - 1) / G.TRENCH_ORB)
                    tr.orbs[#tr.orbs + 1] = { lx = b.lx, ly = b.ly, z = b.z, vlx = (me - b.lx) / time,
                                              vly = (G.TRENCH_ME - b.ly) / time, t = 0, phase = b.phase }
                end
            end
            if b.was >= 1 and b.z < 1 and math.abs(b.lx - me) < G.TRENCH_DODGE + 6 then
                b.x, b.y = G.Deep(b.lx, b.ly, 1)
                if self.shield > 0 then self:Ground(b)                -- (your shield throws it off)
                elseif not Reaches(self, "ram") then return end
            end
            if b.z < 0.5 then table.remove(tr.bats, i) end
        end
        b.x, b.y = G.Deep(b.lx, b.ly, math.max(0.5, b.z))           -- (where it is drawn: for what shows there)
    end
    -- their plague, coming at you (it misses if you are elsewhere as it arrives)
    for i = #tr.orbs, 1, -1 do
        local o = tr.orbs[i]
        o.was, o.t = o.z, o.t + dt
        o.z = o.z - G.TRENCH_ORB * dt
        o.lx, o.ly = o.lx + o.vlx * dt, o.ly + o.vly * dt
        if o.was >= 1 and o.z < 1 and math.abs(o.lx - me) < G.TRENCH_DODGE then
            table.remove(tr.orbs, i)
            if not Reaches(self, "plague") then return end
        elseif o.z < 0.4 then
            table.remove(tr.orbs, i)
        end
    end
    -- plague clouds from the floor, carried by: fly round them
    for i = #tr.clouds, 1, -1 do
        local c = tr.clouds[i]
        local was = c.z
        c.z = c.z - G.TRENCH_SPEED * dt
        if was >= 1 and c.z < 1 and math.abs(c.lx - me) < G.TRENCH_CLOUD_W / 2 + 6 then
            if not Reaches(self, "plague") then return end
        end
        if c.z < 0.6 then table.remove(tr.clouds, i) end
    end
    -- your nets fly away into it: a bat they pass close by is netted (wider nets reach further), and their
    -- plague can be netted out of the air
    local reach = G.Hit() * 1.8
    local fly = G.TRENCH_NET * G.NetSpeed() / G.NET_SPEED
    for i = #tr.nets, 1, -1 do
        local n = tr.nets[i]
        local was = n.z
        n.z = n.z + fly * dt
        n.lx = n.lx + (n.vlx or 0) * dt
        n.spin = n.spin + dt * 6
        local done = false
        for _, b in ipairs(tr.bats) do
            if not b.down and n.z >= b.z - 0.15 and was <= (b.was or b.z) + 0.15 and math.abs(b.lx - n.lx) < reach then
                b.x, b.y = G.Deep(b.lx, b.ly, b.z)
                self:Ground(b)
                tr.caught = tr.caught + 1
                done = true
                break
            end
        end
        if not done then
            for j, o in ipairs(tr.orbs) do
                if n.z >= o.z - 0.15 and was <= (o.was or o.z) + 0.15 and math.abs(o.lx - n.lx) < G.TRENCH_DODGE then
                    local x, y = G.Deep(o.lx, o.ly, o.z)
                    self:Burst(x, y, 3, 0.6, 1, 0.5)
                    table.remove(tr.orbs, j)
                    done = true
                    break
                end
            end
        end
        if done or n.z > G.TRENCH_FAR or math.abs(n.lx) > G.TRENCH_WALL then table.remove(tr.nets, i) end
    end
    -- its end: once nothing more is coming, the light ahead, and out
    if tr.out or (ending and (#tr.bats + #tr.orbs + #tr.clouds == 0 or tr.t >= G.TRENCH_TIME + 4)) then
        tr.out = (tr.out or 0) + real
        if tr.out >= G.TRENCH_OUT then self:LeaveTrench() end
    end
end

---------------------------------------------------------------------------
-- A bombing run over the Scourge's camp: the same lane and the same mount, the camp going by beneath you
---------------------------------------------------------------------------
-- The crate flown into: its bombs and flares are yours, and the camp comes. The open sky's riders, things and
-- friends wait as they were (out of sight) and are there again when the camp is behind you.
function G:EnterRaid()
    self.raid = { t = 0, camp = {}, bombs = {}, shots = {}, flares = {}, bombsLeft = G.RAID_LOAD,
                  flaresLeft = G.RAID_FLARES, next = 1.4, bombCool = 0, score = 0, wrecked = 0, built = 0,
                  saved = { things = self.things, riders = self.riders, nets = self.nets, pickups = self.pickups,
                            ally = self.ally, recruit = self.recruit, balloon = self.balloon, hero = self.hero } }
    self.things, self.riders, self.nets, self.pickups = {}, {}, {}, {}
    self.ally, self.recruit, self.balloon, self.hero = nil, nil, nil, nil
    self.foes, self.fires, self.bolts = {}, {}, {}                  -- (what was thrown at you is behind you)
    self.raidRuns = (self.raidRuns or 0) + 1
    self:Banner(L["Bombing run"], 2.5)
    self:Say(L["%s drops a bomb where the mark ahead shows, %s lights a flare to draw their plague off you"]
        :format(G.KeyText and G.KeyText("PADLSHOULDER") or "LB", G.KeyText and G.KeyText("PADRSHOULDER") or "RB"), 4)
    ns.Note("flight game: a bombing run in round %d", self.roundNo)
    return self.raid
end

-- The open sky again, as it was (also when shot down over the camp)
function G:EndRaid()
    local r = self.raid
    if not r then return false end
    self.raid = nil
    local s = r.saved
    self.things, self.riders, self.nets, self.pickups = s.things or {}, s.riders or {}, s.nets or {}, s.pickups or {}
    self.ally, self.recruit, self.balloon, self.hero = s.ally, s.recruit, s.balloon, s.hero
    self.foes, self.fires, self.bolts = {}, {}, {}
    return r
end

-- Your best bombing run, kept (not the easy game's): the gold its wrecks paid. Returns true when this one is it.
function G.RaidBest() return ns.db and ns.db.flightGameBombing end
function G:KeepRaid(r)
    if self.easy or r.score <= 0 then return false end
    local best = G.RaidBest()
    if best and best.score >= r.score then return false end
    ns.db.flightGameBombing = { score = r.score, wrecked = r.wrecked, of = r.built, date = time and time() or 0,
                                character = (Who()) }
    return true
end

-- The camp behind you: the bonus, what you wrecked of it, your best if it is one, and the open sky
function G:LeaveRaid()
    local r = self:EndRaid()
    if not r then return false end
    self.grace = math.max(self.grace or 0, G.GRACE)
    self:Earn(G.RAID_BONUS)
    self:Pop(self:MountX(), self.y + 14, ("+%d"):format(G.RAID_BONUS))
    self:Burst(self:MountX(), self.y, 8, 1, 0.7, 0.35)
    local best = self:KeepRaid(r)
    self:Banner(L["Camp bombed: %d of %d wrecked, +%d"]:format(r.wrecked, r.built, G.RAID_BONUS), 3)
    if best then
        self:Say(L["Your best bombing run: %d gold from the camp"]:format(r.score), 3)
        G.Sound("first")
    else
        G.Sound("cleared")
    end
    ns.Note("flight game: bombing run done, %d of %d wrecked for %d", r.wrecked, r.built, r.score)
    return true
end

-- Where a bomb dropped now would land: straight down from you (it keeps your speed) on what is at this mark now,
-- since the camp goes by beneath it as it falls (the sky's pace speeds both alike)
function G:BombMark()
    local fall = math.max(0, self.y - 6 - G.RAID_GROUND)
    return self:MountX() + G.RAID_SPEED * math.sqrt(2 * fall / G.RAID_FALL)
end

-- LB over the camp: a bomb, straight down from your mount
function G:Bomb()
    local r = self.raid
    if not r or self.state ~= "playing" or self.phase == "down" or r.out then return false end
    if r.bombsLeft <= 0 then self:Say(L["No bombs left"], 1.5) return false end
    if r.bombCool > 0 or #r.bombs >= G.RAID_BOMBS then return false end
    r.bombsLeft, r.bombCool = r.bombsLeft - 1, G.RAID_BOMB_EVERY
    r.bombs[#r.bombs + 1] = { x = self:MountX(), y = self.y - 6, vy = 0, spin = 0 }
    self.firedAt = self.clock
    return true
end

-- RB over the camp: a flare, dropped behind you; their plague goes after it while it burns
function G:Flare()
    local r = self.raid
    if not r or self.state ~= "playing" or self.phase == "down" or r.out then return false end
    if r.flaresLeft <= 0 then self:Say(L["No flares left"], 1.5) return false end
    r.flaresLeft = r.flaresLeft - 1
    r.flares[#r.flares + 1] = { x = self:MountX() - 6, y = self.y - 4, vx = -G.RAID_SPEED * 0.5, vy = -14, t = 0 }
    self:Burst(self:MountX() - 6, self.y - 4, 6, 1, 0.75, 0.3)
    self:Say(L["Flare! Their plague goes after it"], 1.5)
    return true
end

-- One of their buildings, coming in at the lane's right
local function Building()
    local roll, kind = Random(), "spire"
    for _, k in ipairs(G.CAMP_KINDS) do
        roll = roll - G.CAMP[k].often
        if roll < 0 then kind = k break end
    end
    local c = G.CAMP[kind]
    return { kind = kind, x = G.W + c.w / 2 + 4, w = c.w, h = c.h, hp = c.hp, worth = c.worth,
             shot = Between(G.RAID_SPIRE_EVERY) * 0.6 }
end

-- One step over the camp: its buildings going by, your bombs falling, their spires' plague after you (or your
-- flare), a building in your way; once the camp is behind you, the open sky
function G:StepRaid(dt, real, hard, calm, me)
    local r = self.raid
    r.t = r.t + real
    r.bombCool = math.max(0, r.bombCool - real)
    local ground = G.RAID_SPEED * dt
    local ending = r.t >= G.RAID_TIME
    if not ending then
        r.next = r.next - real
        if r.next <= 0 then
            r.next = Between(G.RAID_EVERY) / math.sqrt(hard)
            if #r.camp < G.RAID_SLOTS then
                r.camp[#r.camp + 1] = Building()
                r.built = r.built + 1
            end
        end
    end
    -- their buildings, going by beneath you; a spire flings plague at you (once in sight, as it winds up)
    for i = #r.camp, 1, -1 do
        local b = r.camp[i]
        b.x = b.x - ground
        if b.wreck then
            b.wreck = b.wreck + real
        else
            if b.kind == "spire" and b.x < G.W - 6 and b.x > me - 20 then
                if b.windup then
                    b.windup = b.windup - dt
                    if b.windup <= 0 and #r.shots < G.RAID_SHOTS then
                        b.windup = nil
                        local x, y = b.x, G.RAID_GROUND + b.h
                        local dx, dy = me - x, self.y - y
                        local len = math.max(1, math.sqrt(dx * dx + dy * dy))
                        r.shots[#r.shots + 1] = { x = x, y = y, vx = G.RAID_SHOT * dx / len, vy = G.RAID_SHOT * dy / len,
                                                  t = 0 }
                    end
                else
                    b.shot = b.shot - real
                    if b.shot <= 0 then b.shot, b.windup = Between(G.RAID_SPIRE_EVERY) / hard, G.WINDUP end
                end
            end
            -- flown into: a bump (once)
            if not b.bumped and math.abs(b.x - me) < b.w / 2 + 6 and self.y - 6 < G.RAID_GROUND + b.h then
                b.bumped = true
                if self.shield > 0 then self:Burst(me, self.y, 5, 0.6, 0.85, 1)
                else
                    self:Hurt("bump")
                    if not self.raid then return end                -- (shot down: out of it)
                end
            end
        end
        if b.x < -b.w then table.remove(r.camp, i) end
    end
    -- your bombs: straight down, and a building they land on is hit (two for a ziggurat), wrecked, paid for
    for i = #r.bombs, 1, -1 do
        local m = r.bombs[i]
        m.vy = m.vy + G.RAID_FALL * dt
        m.y = m.y - m.vy * dt
        m.spin = m.spin + dt * 4
        local landed = false
        for _, b in ipairs(r.camp) do
            if not b.wreck and math.abs(b.x - m.x) < b.w / 2 + G.RAID_BLAST and m.y <= G.RAID_GROUND + b.h then
                landed = true
                b.hp, b.hitAt = b.hp - 1, self.clock
                self:Burst(m.x, m.y, 7, 1, 0.6, 0.25)
                if b.hp <= 0 then
                    b.wreck, b.windup = 0, nil
                    r.wrecked = r.wrecked + 1
                    r.score = r.score + b.worth
                    self:Pop(b.x, G.RAID_GROUND + b.h + 10, ("+%d"):format(b.worth))
                    self:Burst(b.x, G.RAID_GROUND + b.h / 2, 9, 0.5, 1, 0.4)
                    G.Sound("catch")
                    self:Earn(b.worth)
                else
                    G.Sound("trap")
                end
                break
            end
        end
        if not landed and m.y <= G.RAID_GROUND then                  -- (a miss: dust on the ground)
            landed = true
            self:Burst(m.x, G.RAID_GROUND + 2, 4, 0.7, 0.6, 0.45)
        end
        if landed then table.remove(r.bombs, i) end
    end
    -- your flares: drifting back and down, burning a while
    local lure
    for i = #r.flares, 1, -1 do
        local f = r.flares[i]
        f.t = f.t + real
        f.x, f.y = f.x + f.vx * dt, math.max(G.RAID_GROUND + 4, f.y + f.vy * dt)
        if f.t >= G.RAID_FLARE then table.remove(r.flares, i) elseif not lure then lure = f end
    end
    -- their plague: it turns after you; while a flare burns, everything in the air goes after it instead and is
    -- spent on it (gone with it as it burns out), never on you
    for i = #r.shots, 1, -1 do
        local s = r.shots[i]
        s.t = s.t + dt
        if lure and not s.lure then s.lure = lure end
        local tx, ty = me, self.y
        if s.lure then tx, ty = s.lure.x, s.lure.y end
        local dx, dy = tx - s.x, ty - s.y
        local len = math.max(1, math.sqrt(dx * dx + dy * dy))
        local k = math.min(1, G.RAID_TURN * dt)
        s.vx = s.vx + (G.RAID_SHOT * dx / len - s.vx) * k
        s.vy = s.vy + (G.RAID_SHOT * dy / len - s.vy) * k
        s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
        local gone = s.t >= G.RAID_SHOT_LIFE or s.x < -10 or s.y > G.H + 10
        if not gone and s.lure and (len < G.RAID_SHOT_HIT or s.lure.t >= G.RAID_FLARE) then
            gone = true
            self:Burst(s.x, s.y, 4, 1, 0.8, 0.4)
        elseif not gone and not s.lure and len < G.RAID_SHOT_HIT then
            gone = true
            if self.shield > 0 then self:Burst(me, self.y, 5, 0.6, 0.85, 1)
            elseif self.grace <= 0 then
                table.remove(r.shots, i)
                self:Hurt("plague")
                if not self.raid then return end
            end
        end
        if gone and r.shots[i] == s then table.remove(r.shots, i) end
    end
    -- the camp behind you (nothing of theirs left in sight, or a little after): a moment, then the open sky
    if r.out or (ending and (#r.camp + #r.shots == 0 or r.t >= G.RAID_TIME + 6)) then
        r.out = (r.out or 0) + real
        if r.out >= G.RAID_OUT then self:LeaveRaid() end
    end
end

-- The clock on your net gun, a hit's fog and grace, scatter nets; what just happened, drawn for a moment
local function Settle(self, dt, real)
    self.cool = math.max(0, self.cool - real)
    self.dazed = math.max(0, self.dazed - real)
    self.grace = math.max(0, self.grace - real)
    self.scatter = math.max(0, (self.scatter or 0) - real)
    -- scenery, and what just happened (drawing only: nothing here is ever in the way)
    self.shake, self.flash = math.max(0, (self.shake or 0) - dt), math.max(0, (self.flash or 0) - dt)
    local fx = self.fx or {}
    for i = #fx, 1, -1 do
        local f = fx[i]
        f.age = f.age + real
        f.x, f.y = f.x + (f.vx or 0) * real, f.y + (f.vy or 0) * real
        if f.age >= f.life then table.remove(fx, i) end
    end
    return fx
end

function G:Step(dt)
    local calm = ns.Calm()
    local down = self.phase == "down"
    local hard = self:Hard()
    local real = dt
    self.clock = self.clock + real
    -- the sky's pace (tailwinds and still air taken): everything in the sky goes a little faster or slower (the
    -- waits between things, and your net gun and your shield, keep to the clock: no more gold either way); riders
    -- come more or less often, below
    dt = dt * self:Speed()
    self.shield = math.max(0, (self.shield or 0) - real)
    if self.trench and not down then                                -- (down Naxxramas's trench: the sky waits)
        Settle(self, dt, real)
        return self:StepTrench(dt, real, hard, calm)
    end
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
    local fx = Settle(self, dt, real)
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
        -- their zeppelin smokes on its way down (the necropolis green), and so does a gunship, from half its nets
        local b = self.boss
        local smoking = (b and b.down and b.kind ~= "windlord") and b or nil
        for _, t in ipairs(self.things) do
            if not smoking and t.gun and (t.down or t.hp <= t.full / 2) and t.x < G.W then smoking = t end
        end
        self.smoke = (self.smoke or 0) - real
        if smoking and self.smoke <= 0 and #fx < G.SPARKS then
            self.smoke = smoking.down and 0.12 or 0.3
            local green = smoking.kind == "necropolis"
            fx[#fx + 1] = { x = smoking.x + (Fancy() - 0.5) * smoking.w * 0.5, y = smoking.y, vx = 14, vy = 30, age = 0,
                            life = 0.8, r = green and 0.45 or 0.5, g = green and 0.75 or 0.5, b = green and 0.45 or 0.55,
                            size = 10, puff = true }
        end
    end
    -- the clouds behind drift slowly (and stand still with fewer animations)
    if not calm then
        for i, c in ipairs(self.clouds) do
            c.x = c.x - G.CLOUD_SPEED * dt
            if c.x < -c.w / 2 then self.clouds[i] = Cloud(G.W + c.w / 2 + 20 * Random()) end
        end
    end
    -- over the Scourge's camp: the open sky waits (its riders, its round) until the camp is behind you
    if self.raid and not down then return self:StepRaid(dt, real, hard, calm, me) end
    -- open sky for a while, then the round's event
    if self.phase == "open" then
        self.nextEvent = self.nextEvent - real
        -- (a raider on its way: now and then the goblins' balloon comes first, to be seen through to it)
        local coming = G.EVENTS[((self.roundNo or 1) - 1) % #G.EVENTS + 1]
        if not self.balloonTried and not self.balloon and self.nextEvent <= G.BALLOON_LEAD
                and G.RAIDERS[coming] then
            self.balloonTried = true
            if Random() < G.BALLOON then
                self.balloon = { x = G.W + 24, y = G.H * 0.72, hits = 0, phase = Random() * 6.28 }
                self:Say(L["The goblins' balloon! Keep their nets off it, and it bombs the raider to come"], 3)
            end
        end
        if self.nextEvent <= 0 then self:BeginEvent() end
        -- a little way into each round: a tailwind and still air, together (take one, or neither)
        if self.paceOffer and not down then
            self.paceOffer = self.paceOffer - real
            if self.paceOffer <= 0 then
                self.paceOffer = nil
                local pace = self.pace or 1
                if pace < G.PACE_MAX - 0.01 then
                    self.pickups[#self.pickups + 1] = { kind = "fast", x = G.W + 12, y = G.H * 0.72, phase = 0, pair = true }
                end
                if pace > G.PACE_MIN + 0.01 then
                    self.pickups[#self.pickups + 1] = { kind = "slow", x = G.W + 12, y = G.H * 0.28, phase = 3.1, pair = true }
                end
                if not self.toldPace then
                    self.toldPace = true
                    self:Say(L["A tailwind above, still air below: take one to set the sky's pace, or neither"], 3.5)
                end
            end
        end
        -- further in, now and then: the way into Naxxramas's trench (the first time always)
        if self.trenchOffer and not down then
            self.trenchOffer = self.trenchOffer - real
            if self.trenchOffer <= 0 then
                self.trenchOffer = nil
                local round = self.roundNo or 1
                local raids = round >= G.RAID_FROM
                local way
                if round >= G.TRENCH_FROM and self.nextEvent > 6 then
                    if not self.trenchSeen then way = "trench"
                    elseif raids and not self.raidSeen then way = "raid"       -- (the first time: always)
                    elseif Random() < G.TRENCH_CHANCE then
                        way = (raids and Random() < 0.5) and "raid" or "trench"
                    end
                end
                if way == "trench" then
                    self.trenchSeen = true
                    self.pickups[#self.pickups + 1] = { kind = "trench", x = G.W + 12, y = G.H * 0.5, phase = 1.6 }
                    self:Say(L["A way into Naxxramas! Fly into it to run its trench"], 3.5)
                elseif way == "raid" then
                    self.raidSeen = true
                    self.pickups[#self.pickups + 1] = { kind = "raid", x = G.W + 12, y = G.H * 0.5, phase = 1.6 }
                    self:Say(L["Goblin bombs! Fly into the crate for a bombing run over the Scourge's camp"], 3.5)
                end
            end
        end
    end
    -- an ambush: their riders in waves, some throwing, some charging at you; through it, the round is cleared
    local ambush = self.ambush
    if ambush and not down then
        ambush.next = ambush.next - real
        if ambush.sent < ambush.waves and ambush.next <= 0 then
            ambush.sent, ambush.next = ambush.sent + 1, G.AMBUSH_EVERY / hard
            local many = math.max(3, math.floor(4 * self:Swarm() + 0.5))   -- (a fuller sky: bigger waves)
            for i = 1, many do
                if #self.riders < G.RIDER_SLOTS then
                    local kind
                    if self.roundNo >= G.WINDLINGS_FROM and Random() < G.WINDLINGS then kind = "wind"
                    elseif self.roundNo >= G.SCOURGE_FROM and Random() < G.SCOURGE then kind = "scourge" end
                    local r = NewRider(self, kind, hard, G.W + 12 + (i - 1) * 16,
                        ns.Clamp(18 + (G.H - 36) * (i - 0.5) / many + (Random() - 0.5) * 14, 16, G.H - 16))
                    r.ambush = true
                    if (i + ambush.sent) % 2 == 0 then                -- a charger: straight at you, faster
                        r.charge, r.shooter, r.speed = true, false, r.speed * G.CHARGE_SPEED
                    else
                        r.shooter = true
                    end
                    self.riders[#self.riders + 1] = r
                end
            end
        elseif ambush.sent >= ambush.waves then
            local left = 0
            for _, r in ipairs(self.riders) do if r.ambush and not r.down then left = left + 1 end end
            if left == 0 then
                self:Earn(G.AMBUSH_BONUS)
                self:EndEvent(L["You came through the ambush: +%d"]:format(G.AMBUSH_BONUS))
            end
        end
    end
    -- treetops and zeppelins come by (not while something is happening), more often round by round
    if self.phase == "open" then
        self.nextThing = self.nextThing - real
        if self.nextThing <= 0 then
            self:Spawn()
            self.nextThing = Between(G.SPACING) / math.sqrt(hard)
        end
    end
    local mine = G.Sides()
    for i = #self.things, 1, -1 do
        local t = self.things[i]
        t.x = t.x - (G.SPEED + (t.drift or 0)) * dt
        if t.down then                                                   -- a gunship brought down: it sinks
            t.y = t.y - 22 * dt
        elseif t.kind == "zeppelin" then
            t.y = calm and t.base or (t.base + math.sin(self.clock * 1.1 + t.phase) * (t.drift > 0 and 4 or 0))
        end
        if t.x < -t.w or (t.down and t.y < -t.h) then
            table.remove(self.things, i)
        elseif t.kind == "zeppelin" and t.side == mine then            -- your side's: a friend, never a bump
            if not t.met and not down and G.Touches(t, self.y, G.ALONGSIDE, me) then
                t.met = true
                self:Gift(t)
            end
        elseif not t.down then
            if t.gun and not down then                                   -- a gunship throws now and then, from ahead
                if not self.toldGun and t.x < G.W - 10 then
                    self.toldGun = true
                    self:Say(L["Their gunship: %d nets bring it down, and it throws back"]:format(t.full), 3)
                end
                t.shot = t.shot - dt
                if t.shot <= 0 then
                    if t.x - me > 70 and t.x < G.W - 10 then Volley(self, t, t.gun) end
                    t.shot = Between(G.GUN_SHOT) / hard
                end
            end
            if not t.bumped and not down and G.Touches(t, self.y, nil, me) then
                t.bumped = true
                self:Hurt("bump")
                if self.phase == "down" then down = true end
            end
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
        if boss.down and boss.kind == "windlord" then                     -- driven off: he rises and thins away
            boss.y, boss.fade = boss.y + 30 * dt, (boss.fade or 0) + dt
            if boss.fade > 1.2 then self:EndEvent() end
        elseif boss.down then
            boss.x, boss.y = boss.x - G.SPEED * 0.5 * dt, boss.y - 22 * dt
            if boss.y < -boss.h then self:EndEvent() end
        elseif boss.time > G.BOSS_TIME then
            boss.x, boss.y = boss.x + 50 * dt, boss.y + 16 * dt
            if boss.x > G.W + boss.w then
                self:EndEvent(boss.kind == "necropolis" and L["The necropolis drifts away"]
                    or boss.kind == "windlord" and L["The storm passes"] or L["Their zeppelin sails off"])
            end
        else
            boss.x = math.max(G.W - 64, boss.x - 40 * dt)
            boss.y = G.H / 2 + math.sin(boss.time * 0.7) * (G.H / 2 - math.max(36, boss.h * 0.42))
            boss.shot = boss.shot - dt
            if boss.shot <= 0 and boss.x <= G.W - 60 then Attack(self, boss, hard) end
        end
    end
    if self.drake then StepDrake(self, self.drake, dt, hard) end
    -- riders come the other way (more of them while your side's zeppelin crosses, none in a raid or with a drake)
    if self.phase == "open" or self.phase == "escort" then
        -- an ally of your side flies by now and then (not while one is with you): fly into them
        self.nextAlly = (self.nextAlly or G.ALLY_FIRST) - real
        if self.nextAlly <= 0 then
            self.nextAlly = Between(G.ALLY_EVERY)
            if not self.ally and not self.recruit and not down then
                local who = G.Ally(G.ALLY_KINDS[math.floor(Random() * #G.ALLY_KINDS) + 1] or "archer")
                who.x, who.y, who.phase = G.W + 14, 28 + (G.H - 56) * Random(), Random() * 6.28
                self.recruit = who
            end
        end
        self.nextRider = self.nextRider - real
        if self.nextRider <= 0 then
            self.nextRider = Between(self.phase == "escort" and G.ESCORT_RIDERS or G.RIDER_EVERY) / (hard * self:Swarm())
            if #self.riders < self:RiderCap() then
                local kind                                      -- (later rounds: the Scourge, and the winds)
                if self.roundNo >= G.WINDLINGS_FROM and Random() < G.WINDLINGS then kind = "wind"
                elseif self.roundNo >= G.SCOURGE_FROM and Random() < G.SCOURGE then kind = "scourge" end
                self.riders[#self.riders + 1] = NewRider(self, kind, hard)
            end
        end
    end
    -- power-ups drift by now and then: fly into one to take it
    if not down then
        self.nextPickup = (self.nextPickup or G.PICKUP_EVERY[1]) - real
        if self.nextPickup <= 0 then
            self.nextPickup = Between(G.PICKUP_EVERY)
            if #self.pickups < 2 then
                local kind = "shield"
                if not self.heroDone and self.roundNo >= G.HERO_FROM and Random() < G.HERO then kind = "hero" end
                self.pickups[#self.pickups + 1] = { kind = kind, x = G.W + 12, y = 24 + (G.H - 48) * Random(),
                                                    phase = Random() * 6.28 }
            end
        end
    end
    local solid = self.things
    if self.boss and not self.boss.down then
        solid = {}
        for k, t in ipairs(self.things) do solid[k] = t end
        solid[#solid + 1] = self.boss
    end
    for i = #self.pickups, 1, -1 do
        local p = self.pickups[i]
        p.x = p.x - G.SPEED * dt
        local to = G.ClearOf(solid, p.x, p.y)                  -- (inside what you would bump: out it slides)
        if to then
            local step = G.PICKUP_SLIDE * dt
            p.y = (math.abs(to - p.y) <= step) and to or (p.y + (to > p.y and step or -step))
        end
        if p.gone then
            table.remove(self.pickups, i)
        elseif not down and math.abs(p.x - me) < G.PICKUP_REACH and math.abs(p.y - self.y) < G.PICKUP_REACH then
            table.remove(self.pickups, i)
            self:Take(p.kind)
        elseif p.x < -12 then
            table.remove(self.pickups, i)
        end
    end
    -- one of your side, flying by slower than the sky: fly into them and they come with you
    local rc = self.recruit
    if rc then
        rc.x = rc.x - G.SPEED * 0.7 * dt
        rc.y = rc.y + (calm and 0 or math.cos(self.clock * 1.4 + rc.phase) * 6 * dt)
        if not down and math.abs(rc.x - me) < G.ALLY_REACH and math.abs(rc.y - self.y) < G.ALLY_REACH then
            self:Recruit(rc.kind, rc)
        elseif rc.x < -16 then
            self.recruit = nil
        end
    end
    self:StepAlly(dt, real, me)
    -- a hero of your side: they come, and a moment later strike every foe in the sky
    local hero = self.hero
    if hero then
        hero.t = hero.t + real
        if not hero.zaps and hero.t >= G.HERO_DELAY then hero.zaps, hero.struckAt = self:HeroStrike(), self.clock end
        if hero.t >= G.HERO_SHOW then self.hero = nil end
    end
    self:StepBalloon(dt)
    self:StepRival(dt, real, me, hard, down)
    for i = #self.riders, 1, -1 do
        local r = self.riders[i]
        if r.down and r.kind == "wind" then         -- a wind elemental netted: it blows apart
            r.x = r.x - G.SPEED * dt
            if self.clock - (r.downAt or 0) > 0.6 then table.remove(self.riders, i) end
        elseif r.down then                          -- grounded: down under its parachute, drifting with the wind
            r.x = r.x - G.SPEED * dt
            r.y = r.y - r.fall * dt
            if r.y < -16 then table.remove(self.riders, i) end
        else
            r.x = r.x - r.speed * dt
            if r.charge then                            -- a charger turns toward you as it comes (until it is past)
                if r.x > me then
                    local dy = self.y - r.base
                    r.base = r.base + ns.Clamp(dy, -G.CHARGE_TURN * dt, G.CHARGE_TURN * dt)
                end
                r.y = r.base
                local guard = self.ally
                if guard and guard.kind == "defender" and not guard.leaving and guard.blocks > 0
                        and math.abs(r.x - guard.x) < 11 and math.abs(r.y - guard.y) < 12 then
                    guard.blocks = guard.blocks - 1                 -- (your defender takes it on)
                    self:Ground(r)
                elseif not r.rammed and not down and math.abs(r.x - me) < 11 and math.abs(r.y - self.y) < 12 then
                    r.rammed = true
                    if self.shield > 0 then self:Ground(r)          -- (your shield throws it off)
                    else
                        self:Hurt("ram")
                        if self.phase == "down" then down = true end
                    end
                end
            else
                if r.kind == "wind" and not r.down then         -- a wind elemental darts up or down now and then
                    r.dart = (r.dart or 1) - dt
                    if r.dart <= 0 then
                        r.dart = Between(G.DART_EVERY)
                        r.dartTo = ns.Clamp(r.base + Sign() * Between(G.DART), 16, G.H - 16)
                    end
                    local to = r.dartTo or r.base
                    r.base = r.base + ns.Clamp(to - r.base, -G.DART_SPEED * dt, G.DART_SPEED * dt)
                end
                r.y = calm and r.base or (r.base + math.sin(self.clock * 1.6 + r.phase) * (r.swoop or 6))
            end
            -- a net at your side's zeppelin, or at you: drawn back first, the net in hand (G.WINDUP), then thrown
            -- (the throw starts that much further off, so you have as long to get clear as before)
            local lead = (r.speed or 0) * G.WINDUP
            local bal = self.balloon
            if bal and (bal.down or bal.go or bal.leaving) then bal = nil end
            if r.again then                                  -- (a wind elemental, ready to throw again)
                r.again = r.again - dt
                if r.again <= 0 then r.again, r.threw = nil, false end
            end
            if not r.threw and not down and not r.down then
                if ship and r.x > ship.x and r.x - ship.x < 120 + lead then
                    r.threw, r.windup, r.aim = true, G.WINDUP, "ship"
                elseif bal and r.x > bal.x and r.x - bal.x < 120 + lead and r.phase < 3.14 then   -- (half of them)
                    r.threw, r.windup, r.aim = true, G.WINDUP, "balloon"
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
                    local kind = r.kind == "scourge" and "orb" or r.kind == "wind" and "gust" or nil
                    local bal = self.balloon
                    if r.aim == "ship" and ship then Throw(self, r.x - 8, r.y, ship.x, ship.y, "ship", nil, nil, kind)
                    elseif r.aim == "balloon" and bal then
                        Throw(self, r.x - 8, r.y, bal.x, bal.y + 5, "balloon", nil, nil, kind)
                    elseif r.aim == "you" then
                        Throw(self, r.x - 8, r.y, me, self.y, "you", r.curve, nil, kind)
                        if kind == "gust" then                  -- (a second gust, a little off the first)
                            Throw(self, r.x - 8, r.y, me, ns.Clamp(self.y + Sign() * G.GUST_OFF, 8, G.H - 8), "you",
                                nil, nil, kind)
                        end
                    end
                    if r.kind == "wind" then
                        r.throws = (r.throws or 0) + 1
                        if r.throws < G.WIND_THROWS then r.again = G.WIND_AGAIN end
                    end
                end
            end
            if r.x < -14 then table.remove(self.riders, i) end
        end
    end
    -- their nets fly left: on you they cost a life, on your side's zeppelin they cost the escort's reward
    local foes = self.foes
    local guard = self.ally
    if not (guard and guard.kind == "defender" and not guard.leaving and guard.blocks > 0) then guard = nil end
    local bal = self.balloon
    if bal and bal.down then bal = nil end
    for i = #foes, 1, -1 do
        local f = foes[i]
        Fly(f, dt)
        f.spin = f.spin + dt * 5
        local near = not down and math.abs(f.x - me) < G.FOE_HIT and math.abs(f.y - self.y) < G.FOE_HIT
        if guard and f.at ~= "ship" and f.at ~= "balloon" and (f.x - guard.x) ^ 2 + (f.y - guard.y) ^ 2 < 144 then
            table.remove(foes, i)                           -- your defender takes it
            guard.blocks = guard.blocks - 1
            self:Burst(f.x, f.y, 4, 0.75, 0.82, 1)
            if guard.blocks <= 0 then guard = nil end
        elseif bal and f.at == "balloon" and (f.x - bal.x) ^ 2 + (f.y - bal.y - 5) ^ 2 < 225 then
            table.remove(foes, i)
            bal.hits, bal.hitAt = bal.hits + 1, self.clock
            self:Burst(f.x, f.y, 3, 1, 0.6, 0.45)
            if bal.hits >= G.BALLOON_HP then
                bal.down = true
                self:Say(L["The goblins' balloon is down: no bomb this time"], 2.5)
                bal = nil
            else
                self:Say(L["A net on the goblins' balloon: %d more and it is down"]:format(G.BALLOON_HP - bal.hits), 2)
            end
        elseif near and (self.shield > 0 or f.kind == "gust" or self.grace <= 0) then
            table.remove(foes, i)
            if self.shield > 0 then self:Reflect(f)
            elseif f.kind == "gust" then self:Push(f)
            else
                self:Hurt(f.kind == "orb" and "plague" or "net")
                if self.phase == "down" then break end      -- (shot down: every net is gone)
            end
        elseif ship and f.at == "ship" and OnEnvelope(ship, f.x, f.y) then
            table.remove(foes, i)
            ship.hits = ship.hits + 1
            self:Say(L["A net on your side's zeppelin"])
        elseif f.x < -10 or f.y < -10 or f.y > G.H + 10 then
            table.remove(foes, i)
        end
    end
    if self.phase == "down" then down = true end          -- (shot down just now)
    -- the drake's fire: nothing stops it but getting out of the way
    for i = #self.fires, 1, -1 do
        local f = self.fires[i]
        Fly(f, dt)
        local reach = f.big and G.FIRE_HIT + 2 or G.FIRE_HIT
        local g = self.ally
        if g and g.kind == "defender" and not g.leaving and g.blocks > 0 and (f.x - g.x) ^ 2 + (f.y - g.y) ^ 2 < 144 then
            table.remove(self.fires, i)                     -- (your defender takes the fire too)
            g.blocks = g.blocks - 1
            self:Burst(f.x, f.y, 4, 1, 0.7, 0.3)
        elseif not down and (self.shield > 0 or self.grace <= 0) and (f.x - me) ^ 2 + (f.y - self.y) ^ 2 < reach * reach then
            table.remove(self.fires, i)
            if self.shield > 0 then                         -- (the shield takes fire, though it cannot throw it back)
                self:Burst(f.x, f.y, 4, 1, 0.7, 0.3)
            else
                self:Hurt("fire")
                if self.phase == "down" then break end      -- (shot down: the fire is gone)
            end
        elseif f.x < -10 or f.y < -14 or f.y > G.H + 14 then
            table.remove(self.fires, i)
        end
    end
    -- the wind lord's lightning: it flashes where it will strike, then strikes across the lane at that height
    local bolts = self.bolts
    for i = #bolts, 1, -1 do
        local b = bolts[i]
        if b.warn > 0 then
            b.warn = b.warn - dt
            if b.warn <= 0 and not down and math.abs(self.y - b.y) < G.BOLT_HIT then
                if self.shield > 0 then self:Burst(me, self.y, 5, 0.7, 0.85, 1)
                elseif self.grace <= 0 then
                    self:Hurt("bolt")
                    if self.phase == "down" then down = true break end
                end
            end
        else
            b.life = b.life - dt
            if b.life <= 0 then table.remove(bolts, i) end
        end
    end
    -- your nets fly ahead: a rider, a net of theirs, a gunship, the raider or the drake
    local reach = G.Hit()
    local blow = G.Blow()
    local drake = self.drake
    for i = #self.nets, 1, -1 do
        local n = self.nets[i]
        n.x = n.x + G.NetSpeed() * dt
        n.y = n.y + (n.vy or 0) * dt
        n.spin = n.spin + dt * 6
        local done = false
        for _, r in ipairs(self.riders) do
            local rr = reach * (0.55 + 0.45 * (r.size or 1))   -- (a big one is easier to hit, a small one harder)
            if not r.down and math.abs(r.x - n.x) < rr and math.abs(r.y - n.y) < rr then
                if (r.hp or 1) - blow > 0.001 then           -- (a wind elemental or a big one takes several)
                    r.hp, r.hitAt = r.hp - blow, self.clock
                    self:Burst(n.x, n.y, 3, 0.85, 0.92, 1)
                    G.Sound("trap")
                else
                    self:Ground(r)
                end
                done = true
                break
            end
        end
        if not done then
            for _, t in ipairs(self.things) do
                if t.gun and not t.down and OnEnvelope(t, n.x, n.y) then
                    done = true
                    t.hp, t.hitAt = t.hp - blow, self.clock
                    self:Burst(n.x, n.y, 3, 0.85, 0.92, 1)
                    if t.hp <= 0.001 then
                        t.down = true
                        G.Sound("catch")
                        self:Earn(G.GUN_BONUS)
                        self:Pop(t.x, t.y + 10, ("+%d"):format(G.GUN_BONUS))
                        self:Say(L["Their gunship is down! +%d"]:format(G.GUN_BONUS), 2.5)
                    else
                        G.Sound("trap")
                    end
                    break
                end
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
        if not done and boss and not boss.down and boss.time <= G.BOSS_TIME and G.HitsBoss(boss, n.x, n.y) then
            done = true
            boss.hp, boss.hitAt = boss.hp - blow, self.clock
            self:Burst(n.x, n.y, 3, 0.85, 0.92, 1)
            if boss.hp <= 0.001 then
                boss.down = true
                self.foes, self.bolts = {}, {}
                G.Sound("catch")
                if boss.kind == "necropolis" then
                    self:Earn(G.NECRO_BONUS)
                    self:Say(L["The necropolis falls! +%d"]:format(G.NECRO_BONUS), 3)
                elseif boss.kind == "windlord" then
                    self:Earn(G.LORD_BONUS)
                    self:Say(L["Al'Akir is driven off! +%d"]:format(G.LORD_BONUS), 3)
                else
                    self:Earn(G.BOSS_BONUS)
                    self:Say(L["Their zeppelin is down! +%d"]:format(G.BOSS_BONUS), 3)
                end
            else
                G.Sound("trap")
            end
        end
        if not done and drake and not drake.fled and not drake.leaving and OnEnvelope(drake, n.x, n.y) then
            done = true
            drake.hp, drake.hitAt = drake.hp - blow, self.clock
            self:Burst(n.x, n.y, 3, 0.85, 0.92, 1)
            if drake.hp <= 0.001 then
                drake.fled, drake.inhale, drake.breath = true, nil, nil
                G.Sound("catch")
                if not self:Earn(G.DRAKE_BONUS) then self:Say(L["The drake flees! +%d"]:format(G.DRAKE_BONUS), 3) end
            else
                G.Sound("trap")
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
    elseif key == "PADLSHOULDER" then if self.raid then self:Bomb() else self:Next() end    -- (over the camp: bombs,
    elseif key == "PADRSHOULDER" then if self.raid then self:Flare() else self:Buy() end    -- flares; else the shop)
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

local function Hide(...)
    for i = 1, select("#", ...) do select(i, ...):Hide() end
end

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
G.NET_SLOTS = (G.NETS + 3) * 3 + 4                      -- (as many nets as Quick reload and scatter nets can fly,
                                                        -- and an archer's)

-- Naxxramas's trench, drawn in a frame of its own over the lane (the open sky behind it hidden while you are in
-- it): its dark, the plague light at its far end and the necropolis over it, its floor and walls in strips going
-- by, a buttress at each step of depth, the edges of its walls and floor; the Scourge's bats, their plague, the
-- clouds from the floor; your nets; and you, on your mount seen from behind, its wings spread either side.
G.TRENCH_PIECES = math.ceil((G.TRENCH_FAR - 1) / G.TRENCH_SEG)   -- (steps of depth in sight)
local function BuildTrench()
    local deep = CreateFrame("Frame", nil, frame)
    deep:SetAllPoints(frame)
    if deep.SetClipsChildren then pcall(deep.SetClipsChildren, deep, true) end
    deep:Hide()
    G.deep = deep
    local d = {}
    G.trenchTex = d
    d.back = Tex(deep, "BACKGROUND", -8)                               -- the trench's dark
    d.back:SetColorTexture(0.03, 0.045, 0.05, 0.95)
    d.back:SetAllPoints(frame)
    d.sky = Tex(deep, "BACKGROUND", -7, ns.media.soft)                 -- a sickly sky over its walls
    d.sky:SetVertexColor(0.2, 0.3, 0.2, 0.55)
    d.sky:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    d.sky:SetPoint("BOTTOMRIGHT", frame, "BOTTOMLEFT", G.W, G.TRENCH_VP - 4)
    d.glow = Tex(deep, "BACKGROUND", -6, ns.media.halo)                -- plague light at its far end
    d.glow:SetVertexColor(0.45, 1, 0.42, 1)
    d.glow:SetBlendMode("ADD")
    d.necro = Tex(deep, "BACKGROUND", -5, G.ART.necropolis)            -- the necropolis over it, dark
    d.floor, d.wall, d.slime, d.rib = {}, { {}, {} }, {}, { {}, {} }
    for i = 1, G.TRENCH_PIECES * G.TRENCH_STRIPS do
        d.floor[i] = Tex(deep, "BORDER", 0)
        d.floor[i]:SetColorTexture(1, 1, 1, 1)
        for side = 1, 2 do
            d.wall[side][i] = Tex(deep, "BORDER", 2)
            d.wall[side][i]:SetColorTexture(1, 1, 1, 1)
        end
    end
    for i = 1, G.TRENCH_PIECES + 1 do
        d.slime[i] = Tex(deep, "BORDER", 1, ns.media.soft)              -- a channel of plague down its middle
        d.slime[i]:SetBlendMode("ADD")
        for side = 1, 2 do
            d.rib[side][i] = Tex(deep, "BORDER", 3)
            d.rib[side][i]:SetColorTexture(1, 1, 1, 1)
        end
    end
    d.lines = {}                                                       -- the edges of its walls and floor
    for i = 1, 4 do
        local ok, l = pcall(deep.CreateLine, deep, nil, "BORDER", nil, 4)
        if ok and type(l) == "table" and l.SetStartPoint then
            l:SetColorTexture(0.62, 0.78, 0.56, 0.7)
            if l.SetThickness then l:SetThickness(1.2) end
            d.lines[#d.lines + 1] = l
        end
    end
    d.shadow = Tex(deep, "BORDER", 5, ns.media.halo)                   -- your shadow on its floor
    d.shadow:SetVertexColor(0, 0, 0, 0.6)
    d.clouds = {}
    for i = 1, 5 do
        local c = { puff = Tex(deep, "ARTWORK", -2, ns.media.halo), core = Tex(deep, "ARTWORK", -1, ns.media.halo) }
        c.puff:SetVertexColor(0.38, 0.72, 0.32, 0.7)
        c.core:SetVertexColor(0.55, 1, 0.45, 0.8)
        c.core:SetBlendMode("ADD")
        d.clouds[i] = c
    end
    d.bats = {}
    for i = 1, G.TRENCH_BAT_SLOTS do
        local b = {}
        b.left = Tex(deep, "ARTWORK", 0, G.WINGS.bat)                  -- seen from the front: a wing either side
        b.right = Tex(deep, "ARTWORK", 0, G.WINGS.bat)
        b.right:SetTexCoord(1, 0, 0, 1)
        b.body = Tex(deep, "ARTWORK", 1, ns.Flights and ns.Flights.MOUNTS and ns.Flights.MOUNTS.bat)
        b.body:SetTexCoord(0.1, 0.9, 0.1, 0.9)
        b.face = Tex(deep, "ARTWORK", 2, ns.media.skull)
        b.face:SetVertexColor(0.8, 1, 0.75, 1)
        b.held = Tex(deep, "ARTWORK", 3, ns.media.halo)                -- its plague, drawn back to throw
        b.held:SetVertexColor(0.5, 1, 0.45, 0.95)
        b.held:SetBlendMode("ADD")
        b.net = Tex(deep, "ARTWORK", 4, G.ART.net)                     -- netted
        b.net:SetVertexColor(0.85, 0.9, 1, 0.9)
        for _, t in pairs(b) do t:Hide() end
        d.bats[i] = b
    end
    d.orbs = {}
    for i = 1, 10 do
        local t = Tex(deep, "OVERLAY", 0, ns.media.halo)
        t:SetVertexColor(0.5, 1, 0.45, 0.95)
        t:SetBlendMode("ADD")
        t:Hide()
        d.orbs[i] = t
    end
    d.nets = {}
    for i = 1, G.NET_SLOTS do
        local t = Tex(deep, "OVERLAY", 1, G.ART.net)
        t:SetVertexColor(0.85, 0.92, 1, 0.95)
        t:Hide()
        d.nets[i] = t
    end
    -- you, from behind: your mount's wings spread either side of it, you on its back, in their thin gold ring
    d.left = Tex(deep, "OVERLAY", 2, G.WINGS.gryphon)
    d.right = Tex(deep, "OVERLAY", 2, G.WINGS.gryphon)
    d.right:SetTexCoord(1, 0, 0, 1)
    for _, t in ipairs({ d.left, d.right }) do t:SetSize(G.WING, G.WING / 2) end
    d.you = Tex(deep, "OVERLAY", 3)
    d.you:SetSize(G.YOU * 1.15, G.YOU * 1.15)
    d.you:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    d.me = Tex(deep, "OVERLAY", 5)
    d.me:SetSize(G.ME, G.ME)
    if deep.CreateMaskTexture then
        for _, t in ipairs({ d.you, d.me }) do
            pcall(function()
                local mask = deep:CreateMaskTexture()
                mask:SetTexture(ns.media.disc, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                mask:SetAllPoints(t)
                t:AddMaskTexture(mask)
            end)
        end
    end
    d.ring = Tex(deep, "OVERLAY", 4, ns.media.ring)
    d.ring:SetVertexColor(1, 0.84, 0.45, 0.95)
    d.ring:SetPoint("TOPLEFT", d.you, "TOPLEFT", -2, 2)
    d.ring:SetPoint("BOTTOMRIGHT", d.you, "BOTTOMRIGHT", 2, -2)
    d.shield = Tex(deep, "OVERLAY", 6, ns.media.ring)
    d.shield:SetVertexColor(0.6, 0.85, 1, 0.9)
    d.shield:SetBlendMode("ADD")
    d.shield:Hide()
end

-- A bombing run, drawn in a frame of its own over the open sky (which shows behind it as ever): the camp's ground
-- and the plague light over it, its buildings, the mark where a bomb would land, your bombs, their plague, your flares
local function BuildRaid()
    local camp = CreateFrame("Frame", nil, frame)
    camp:SetAllPoints(frame)
    camp:SetFrameLevel((frame:GetFrameLevel() or 1) + 2)
    if camp.SetClipsChildren then pcall(camp.SetClipsChildren, camp, true) end
    camp:Hide()
    G.camp = camp
    local d = { camp = {}, bombs = {}, shots = {}, flares = {} }
    G.raidTex = d
    d.haze = Tex(camp, "BACKGROUND", -1, ns.media.soft)               -- plague light over the camp
    d.haze:SetVertexColor(0.35, 0.8, 0.3, 0.3)
    d.haze:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", -20, 0)
    d.haze:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 20, 46)
    d.ground = Tex(camp, "BACKGROUND", 0)                              -- its ground
    d.ground:SetColorTexture(0.1, 0.09, 0.08, 1)
    d.ground:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    d.ground:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, G.RAID_GROUND)
    for i = 1, G.RAID_SLOTS do                                         -- their buildings
        local c = { art = Tex(camp, "BORDER", 1, G.ART.necropolis), block = Tex(camp, "BORDER", 1),
                    roof = Tex(camp, "BORDER", 2), glow = Tex(camp, "ARTWORK", 0, ns.media.halo) }
        c.block:SetColorTexture(1, 1, 1, 1)
        c.roof:SetColorTexture(1, 1, 1, 1)
        c.glow:SetBlendMode("ADD")
        for _, t in pairs(c) do t:Hide() end
        d.camp[i] = c
    end
    d.mark = Tex(camp, "ARTWORK", 2, ns.media.ring)                    -- where a bomb dropped now lands
    d.mark:Hide()
    for i = 1, G.RAID_BOMBS do
        d.bombs[i] = Tex(camp, "OVERLAY", 1, G.ART.bomb)
        d.bombs[i]:SetSize(9, 9)
        d.bombs[i]:Hide()
    end
    for i = 1, G.RAID_SHOTS do                                         -- their plague, and your flares: a glow and
        local s = { glow = Tex(camp, "OVERLAY", 2, ns.media.halo), core = Tex(camp, "OVERLAY", 3, ns.media.spark) }
        s.glow:SetBlendMode("ADD")
        Hide(s.glow, s.core)
        d.shots[i] = s
    end
    for i = 1, G.RAID_FLARES do                                        -- a bright heart
        local f = { glow = Tex(camp, "OVERLAY", 2, ns.media.halo), core = Tex(camp, "OVERLAY", 3, ns.media.spark) }
        f.glow:SetBlendMode("ADD")
        Hide(f.glow, f.core)
        d.flares[i] = f
    end
end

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
    local fxl = CreateFrame("Frame", nil, frame)                     -- what just happened, over the open sky and
    fxl:SetAllPoints(frame)                                          -- the trench alike
    fxl:SetFrameLevel((frame:GetFrameLevel() or 1) + 3)
    if fxl.SetClipsChildren then pcall(fxl.SetClipsChildren, fxl, true) end
    frame.fx = fxl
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
    G.flashTex = Tex(fxl, "OVERLAY", 6, ns.media.soft)                 -- a hit flushes the lane red
    G.flashTex:SetVertexColor(0.9, 0.15, 0.12, 1)
    G.flashTex:SetPoint("TOPLEFT", frame, "TOPLEFT", -50, 30)
    G.flashTex:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 50, -30)
    G.flashTex:SetBlendMode("ADD")
    G.flashTex:Hide()
    G.sparkTex = {}
    for i = 1, G.SPARKS do                                             -- sparks, puffs and smoke
        local t = Tex(fxl, "OVERLAY", 3, ns.media.spark)
        t:Hide()
        G.sparkTex[i] = t
    end
    G.popText = {}
    for i = 1, G.POPS do                                               -- gold rising from a catch
        local fs = ns.FontString(fxl, 7, "CENTER")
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
    G.thingTex, G.thingBadge, G.thingPennant = {}, {}, {}
    for i = 1, G.THINGS do                                             -- treetops and zeppelins
        G.thingTex[i], G.thingBadge[i] = Zep(sky, 0)
        local flag = Tex(sky, "BORDER", 0, G.ART.pennant)              -- (a gunship's pennant, in how it throws)
        flag:SetSize(14, 7)
        flag:Hide()
        G.thingPennant[i] = flag
    end
    G.shipTex, G.shipBadge = Zep(sky, 2)                               -- your side's zeppelin, crossing
    G.bossTex, G.bossBadge = Zep(sky, 4)                               -- theirs, raiding
    G.lordTex = Tex(sky, "BORDER", 5)                                  -- the necropolis, or the lord of the winds
    G.lordTex:Hide()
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
    for i = 1, G.RIDER_SLOTS do
        local r = {}
        r.glow = Tex(sky, "ARTWORK", -1, ns.media.halo)                -- a charger's: red, behind it
        r.glow:SetVertexColor(1, 0.3, 0.25, 1)
        r.glow:SetBlendMode("ADD")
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
        r.wing = Tex(sky, "ARTWORK", 0, G.WINGS.gryphon)               -- its mount's wing (swept back: to the right)
        r.wing:SetSize(G.RIDER_WING, G.RIDER_WING / 2)
        r.wing:SetTexCoord(1, 0, 0, 1)
        r.held = Tex(sky, "OVERLAY", 1, G.ART.net)                     -- a net drawn back, about to be thrown
        r.held:SetVertexColor(1, 0.55, 0.45, 0.95)
        r.wind = Tex(sky, "ARTWORK", 1, G.ART.windling)               -- or a small wind elemental
        r.wind:SetSize(22, 22)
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
    for i = 1, 16 do                                                   -- theirs: nets reddish, plague, gusts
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
    G.boltWarn, G.boltTex = {}, {}
    for i = 1, 4 do                                                    -- lightning: where it will strike, then it
        local w = Tex(sky, "OVERLAY", 2, ns.media.soft)
        w:SetVertexColor(0.75, 0.85, 1, 1)
        w:SetBlendMode("ADD")
        w:Hide()
        G.boltWarn[i] = w
        local t = Tex(sky, "OVERLAY", 4, ns.media.bolt)
        t:SetVertexColor(0.85, 0.92, 1, 1)
        t:SetBlendMode("ADD")
        t:Hide()
        G.boltTex[i] = t
    end
    G.pickTex = {}
    for i = 1, 5 do                                                    -- power-ups: the game's icon, cut round, glowing
        local p = {}
        p.glow = Tex(sky, "ARTWORK", 0, ns.media.halo)
        p.glow:SetSize(30, 30)
        p.glow:SetBlendMode("ADD")
        p.icon = Tex(sky, "ARTWORK", 1)
        p.icon:SetSize(15, 15)
        p.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        if sky.CreateMaskTexture then
            pcall(function()
                local mask = sky:CreateMaskTexture()
                mask:SetTexture(ns.media.disc, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                mask:SetAllPoints(p.icon)
                p.icon:AddMaskTexture(mask)
            end)
        end
        p.ring = Tex(sky, "ARTWORK", 2, ns.media.ring)
        p.ring:SetPoint("TOPLEFT", p.icon, "TOPLEFT", -2, 2)
        p.ring:SetPoint("BOTTOMRIGHT", p.icon, "BOTTOMRIGHT", 2, -2)
        for _, t in pairs(p) do t:Hide() end
        G.pickTex[i] = p
    end
    -- one of your side: flying by in a ring of their colour (fly into them), then with you; their part's icon over
    -- them
    local function Flier()                                             -- (a rider flying your way: an ally, a rival)
        local f = {}
        f.glow = Tex(sky, "ARTWORK", 0, ns.media.halo)
        f.glow:SetBlendMode("ADD")
        f.ring = Tex(sky, "ARTWORK", 3, ns.media.ring)
        f.wing = Tex(sky, "ARTWORK", 1, G.WINGS.gryphon)
        f.wing:SetSize(G.RIDER_WING, G.RIDER_WING / 2)
        f.mount = Tex(sky, "ARTWORK", 2)
        f.mount:SetSize(G.RIDER, G.RIDER)
        f.mount:SetTexCoord(0.1, 0.9, 0.1, 0.9)
        f.face = Tex(sky, "ARTWORK", 4)
        f.face:SetSize(12, 12)
        f.icon = Tex(sky, "ARTWORK", 4)
        f.icon:SetSize(10, 10)
        f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        for _, t in pairs(f) do t:Hide() end
        return f
    end
    G.allyTex = Flier()
    -- their champion in a race, their side's badge over them, and their nets (red, flying ahead with yours)
    G.rivalTex = Flier()
    G.rivalTex.icon:SetSize(12, 12)
    G.rivalTex.icon:SetTexCoord(0, 40 / 64, 0, 40 / 64)
    G.rivalTex.glow:SetVertexColor(1, 0.35, 0.3, 1)
    G.rivalNetTex = {}
    for i = 1, 6 do
        local t = Tex(sky, "OVERLAY", 1, G.ART.net)
        t:SetSize(14, 14)
        t:SetVertexColor(1, 0.5, 0.42, 0.95)
        t:Hide()
        G.rivalNetTex[i] = t
    end
    -- the goblins' balloon, and their bomb
    G.balloonTex = Tex(sky, "BORDER", 1, G.ART.balloon)
    G.balloonTex:SetSize(G.BALLOON_W, G.BALLOON_W)
    G.balloonTex:Hide()
    G.balloonChute = Tex(sky, "BORDER", 0, ns.media.halo)              -- (the goblin's parachute, once it is down)
    G.balloonChute:SetSize(18, 10)
    G.balloonChute:SetVertexColor(1, 0.95, 0.85, 0.85)
    G.balloonChute:Hide()
    G.bombTex = Tex(sky, "OVERLAY", 3, G.ART.bomb)
    G.bombTex:SetSize(12, 12)
    G.bombTex:Hide()
    -- a hero of your side, high over the lane in a glow, and their lightning (or frost) to every foe
    G.heroGlow = Tex(sky, "OVERLAY", 5, ns.media.halo)
    G.heroGlow:SetBlendMode("ADD")
    G.heroGlow:Hide()
    G.heroFace = Tex(sky, "OVERLAY", 6)
    G.heroFace:SetSize(26, 26)
    G.heroFace:Hide()
    G.heroRing = Tex(sky, "OVERLAY", 7, ns.media.ring)
    G.heroRing:SetPoint("TOPLEFT", G.heroFace, "TOPLEFT", -2, 2)
    G.heroRing:SetPoint("BOTTOMRIGHT", G.heroFace, "BOTTOMRIGHT", 2, -2)
    G.heroRing:Hide()
    G.zapTex = {}
    for i = 1, 12 do
        local t = Tex(sky, "OVERLAY", 4, ns.media.bolt)
        t:SetBlendMode("ADD")
        t:Hide()
        G.zapTex[i] = t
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
    frame.wingFar = Tex(sky, "ARTWORK", 2, G.WINGS.gryphon)
    frame.wingNear = Tex(sky, "ARTWORK", 3, G.WINGS.gryphon)
    for _, t in ipairs({ frame.wingFar, frame.wingNear }) do t:SetSize(G.WING, G.WING / 2) end
    frame.gun = Tex(sky, "ARTWORK", 7, G.ART.gun)
    frame.gun:SetSize(G.GUN_W, G.GUN_W / 2)
    local ring = Tex(sky, "ARTWORK", 5, ns.media.ring)
    ring:SetVertexColor(1, 0.84, 0.45, 0.95)
    ring:SetPoint("TOPLEFT", you, "TOPLEFT", -2, 2)
    ring:SetPoint("BOTTOMRIGHT", you, "BOTTOMRIGHT", 2, -2)
    frame.ring = ring
    local shield = Tex(sky, "OVERLAY", 5, ns.media.ring)               -- your reflecting shield, round you
    shield:SetVertexColor(0.6, 0.85, 1, 0.9)
    shield:SetBlendMode("ADD")
    shield:Hide()
    frame.shield = shield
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
    BuildTrench()
    BuildRaid()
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
    local u = G.Shelf()[G.pick] or G.UPGRADES[1]
    local lvl = G.LevelOf(u)
    local offer
    if lvl >= #u.cost then
        offer = L["%s is fully upgraded"]:format(L[u.label])
    else
        offer = L["%s %s %d: %s, %d gold"]:format(KeyText("PADRSHOULDER"), L[u.label], lvl + 1, G.Effect(u.key, lvl),
            u.cost[lvl + 1])
    end
    -- (the left bumper's on the left, the right one's to its right: as they sit on the controller)
    return ("%s  ·  %s  ·  %s"):format(L["%s next"]:format(KeyText("PADLSHOULDER")), offer,
        u.mastery and L["%d saved gold to spend"]:format(G.Savings()) or L["%d gold to spend"]:format(G.Wallet()))
end


-- The open sky, seen from the side: the hour's sky, you on your mount, and everything flying by
function G:DrawSide(now, calm, clock)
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
    for i, t in ipairs({ frame.wingNear, frame.wingFar }) do
        local far = i == 2
        At(t, Off(G.WING_AT[1] + (far and 3 or 0), G.WING_AT[2] + (far and 2 or 0)))
        Turn(t, lean - lift - (far and 0.14 or 0))
        local k = far and 0.62 or 1                                     -- (the far one in shadow)
        t:SetVertexColor(k, k, k, 1)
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
    -- your reflecting shield round you, blinking as it runs out
    if (self.shield or 0) > 0 and not down then
        local size = G.YOU + 16 + (calm and 0 or 2 * math.sin(now * 6))
        frame.shield:SetSize(size, size)
        At(frame.shield, mx, my)
        local ending = not calm and self.shield < 1.5 and math.floor(now * 8) % 2 == 0
        frame.shield:SetAlpha(ending and 0.3 or 0.9)
        frame.shield:Show()
    else
        frame.shield:Hide()
    end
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
        -- a gunship's pennant, in the colour of how it throws; it stands out as it is about to throw
        local flag = G.thingPennant[i]
        if th and th.gun and not th.down and a > 0 then
            local c = G.GUN_COLOUR[th.gun] or G.GUN_COLOUR.aimed
            local soon = (th.shot < G.WINDUP and th.x - self:MountX() > 70) and (1 - th.shot / G.WINDUP) or 0
            flag:SetVertexColor(c[1] + (1 - c[1]) * soon * 0.6, c[2] + (1 - c[2]) * soon * 0.6,
                c[3] + (1 - c[3]) * soon * 0.6, 1)
            flag:SetSize(14 * (1 + 0.4 * soon), 7 * (1 + 0.4 * soon))
            At(flag, th.x + th.w * 0.45 + 6, th.y + th.h * 0.3)
            Turn(flag, calm and 0 or math.sin(now * 6 + th.phase) * 0.15)
            flag:SetAlpha(a)
            flag:Show()
        else
            flag:Hide()
        end
    end
    -- your side's zeppelin, and theirs (with how many nets it can still take, and its parachutes once down)
    DrawZep(G.shipTex, G.shipBadge, self.ship, self.ship and Edge(self.ship.x, self.ship.w) or 0)
    local boss = self.boss
    local lord = boss and boss.kind ~= "zeppelin" and boss or nil       -- (the necropolis, or the lord of the winds)
    DrawZep(G.bossTex, G.bossBadge, (boss and not lord) and boss or nil, boss and Edge(boss.x, boss.w) or 0)
    if lord then
        local art = G.ART[lord.kind]
        if G.lordTex.art ~= art then
            G.lordTex:SetTexture(art)
            G.lordTex.art = art
        end
        local swell = (calm or lord.kind ~= "windlord") and 0 or 0.03 * math.sin(now * 5)
        G.lordTex:SetSize(lord.w * (1 + swell), lord.h * (1 - swell))
        At(G.lordTex, lord.x, lord.y + (calm and 0 or math.sin(now * 1.3) * 2))
        G.lordTex:SetAlpha(Edge(lord.x, lord.w) * (lord.fade and math.max(0, 1 - lord.fade / 1.2) or 1))
        if lord.down and lord.kind == "necropolis" then
            G.lordTex:SetVertexColor(0.6, 0.62, 0.6, 1)
        elseif lord.hitAt and clock - lord.hitAt < 0.12 and not calm then
            G.lordTex:SetVertexColor(1, 0.6, 0.55, 1)                       -- netted just now: it flinches
        else
            G.lordTex:SetVertexColor(1, 1, 1, 1)
        end
        Turn(G.lordTex, (lord.down and lord.kind == "necropolis") and -0.2 or (calm and 0 or math.sin(now * 0.8) * 0.03))
        G.lordTex:Show()
    else
        G.lordTex:Hide()
    end
    for i, t in ipairs(G.bossChute) do
        if boss and boss.down and not lord then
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
        if boss.kind == "necropolis" then G.bossGlint:SetVertexColor(0.5, 1, 0.45, 0.9)
        elseif boss.kind == "windlord" then G.bossGlint:SetVertexColor(0.65, 0.85, 1, 0.9)
        else G.bossGlint:SetVertexColor(1, 0.55, 0.4, 0.9) end
        At(G.bossGlint, boss.x - boss.w * 0.4, boss.y - (boss.kind == "necropolis" and boss.h * 0.1 or 0))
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
        if r and r.kind == "wind" and Edge(r.x, 22) > 0 then             -- a small wind elemental, whirling
            Hide(rt.mount, rt.face, rt.chute, rt.net, rt.wing, rt.held)
            local a = Edge(r.x, 22)
            if r.charge and not r.down then                         -- (a charger: red behind it)
                rt.glow:SetSize(34, 34)
                At(rt.glow, r.x + 3, r.y)
                rt.glow:SetAlpha(a * (calm and 0.5 or (0.4 + 0.2 * math.sin(now * 8))))
                rt.glow:Show()
            else
                rt.glow:Hide()
            end
            local gone = r.down and math.min(1, (clock - (r.downAt or clock)) / 0.6) or 0
            local swell = (r.windup and not calm) and 0.18 * (1 - ns.Clamp(r.windup / G.WINDUP, 0, 1)) or 0
            rt.wind:SetSize(22 * (1 + gone + swell), 22 * (1 + gone + swell))
            At(rt.wind, r.x, r.y)
            Turn(rt.wind, calm and 0 or math.sin(clock * 3 + r.phase) * 0.12)
            if r.hitAt and clock - r.hitAt < 0.12 and not calm then rt.wind:SetVertexColor(1, 0.7, 0.7, 1)
            else rt.wind:SetVertexColor(1, 1, 1, 1) end
            rt.wind:SetAlpha(a * (1 - gone))
            rt.wind:Show()
        elseif r and Edge(r.x, G.RIDER * (r.size or 1)) > 0 then
            rt.wind:Hide()
            local s = r.size or 1                                   -- (big ones, small ones)
            local a = Edge(r.x, G.RIDER * s)
            if rt.mountKind ~= r.mount then
                rt.mount:SetTexture(ns.Flights.MOUNTS[r.mount] or ns.Flights.MOUNTS.gryphon)
                rt.wing:SetTexture(G.WINGS[r.mount] or G.WINGS.gryphon)
                rt.mountKind = r.mount
            end
            local scourge = r.kind == "scourge"
            if rt.race ~= r.race or rt.female ~= r.female or rt.scourge ~= scourge then
                if scourge then                                     -- the Scourge: a skull, not a people's face
                    rt.face:SetTexture(ns.media.skull)
                    rt.face:SetTexCoord(0, 1, 0, 1)
                    rt.face:SetVertexColor(0.8, 1, 0.75, 1)
                    rt.hasFace = true
                else
                    rt.face:SetVertexColor(1, 1, 1, 1)
                    rt.hasFace = G.Face(rt.face, r.race, r.female)
                end
                rt.held:SetTexture(scourge and ns.media.halo or G.ART.net)
                rt.held:SetVertexColor(scourge and 0.5 or 1, scourge and 1 or 0.55, scourge and 0.45 or 0.45, 0.95)
                rt.race, rt.female, rt.scourge = r.race, r.female, scourge
            end
            -- it glides, a few strokes of its wing now and then, and banks into its weave (nose up as it climbs);
            -- a thrower draws back with the net in hand, then follows through
            local glide, bank, back = 0.12, 0, 0
            if not calm and not r.down then
                local t = (clock / G.RIDER_STROKE + r.phase) % 1               -- (one slow stroke, then a long glide)
                glide = 0.12 + (t < 0.3 and 0.5 * math.sin(t / 0.3 * math.pi * 2) or 0) + 0.04 * math.sin(clock * 1.9 + r.phase)
                local climb = math.cos(clock * 1.6 + r.phase) * 6 * 1.6
                bank = -math.atan(climb / math.max(20, r.speed or 60))
                if r.windup then back = 1 - ns.Clamp(r.windup / G.WINDUP, 0, 1)
                elseif r.thrownAt and clock - r.thrownAt < 0.18 then back = -(1 - (clock - r.thrownAt) / 0.18) end
            end
            local rx = r.x + 2.5 * s * math.max(0, back)
            local turn = r.down and 0 or (bank - 0.22 * back)
            if r.charge and not r.down then                         -- a charger: head down, red behind it
                turn = calm and 0 or (0.25 + bank * 0.5)
                rt.glow:SetSize(G.RIDER * 2 * s, G.RIDER * 2 * s)
                At(rt.glow, rx + 4 * s, r.y)
                rt.glow:SetAlpha(a * (calm and 0.5 or (0.4 + 0.2 * math.sin(now * 8))))
                rt.glow:Show()
            else
                rt.glow:Hide()
            end
            rt.mount:SetSize(G.RIDER * s, G.RIDER * s)
            rt.face:SetSize(12 * s, 12 * s)
            rt.wing:SetSize(G.RIDER_WING * s, G.RIDER_WING / 2 * s)
            At(rt.mount, rx, r.y)
            At(rt.face, rx - 5 * s, r.y + 8 * s)
            if not r.down then Turn(rt.mount, turn) end
            At(rt.wing, rx + 3 * s, r.y + 4 * s)
            Turn(rt.wing, turn + glide)
            rt.mount:SetAlpha(a * (r.down and 0.8 or 1))
            rt.face:SetAlpha(a)
            rt.wing:SetAlpha(a * (r.down and 0.6 or 1))
            if scourge then                                          -- (the Scourge's bats, sickly)
                rt.mount:SetVertexColor(0.72, 0.95, 0.72, 1)
                rt.wing:SetVertexColor(0.72, 0.95, 0.72, 1)
            elseif r.hitAt and clock - r.hitAt < 0.12 and not calm then   -- (a big one, netted but still up)
                rt.mount:SetVertexColor(1, 0.7, 0.7, 1)
                rt.wing:SetVertexColor(1, 0.7, 0.7, 1)
            else
                rt.mount:SetVertexColor(1, 1, 1, 1)
                rt.wing:SetVertexColor(1, 1, 1, 1)
            end
            rt.mount:Show()
            rt.wing:Show()
            if rt.hasFace then rt.face:Show() else rt.face:Hide() end
            if r.windup and not r.down then                         -- the net in hand, drawn back as it grows
                local size = calm and 12 or (6 + 7 * math.max(0, back))
                rt.held:SetSize(size, size)
                At(rt.held, rx - 9 * s, r.y + 3 * s)
                rt.held:SetAlpha(a)
                rt.held:Show()
            else
                rt.held:Hide()
            end
            if r.down then
                local sway = calm and 0 or math.sin(now * 3 + r.phase) * 2
                -- the net closes round it as it is caught, and it swings under its parachute
                local close = (calm or not r.downAt) and 0 or math.max(0, 1 - (clock - r.downAt) / 0.25)
                local size = (G.RIDER + 6) * s * (1 + 1.2 * close)
                Turn(rt.mount, calm and 0 or math.sin(now * 3 + r.phase) * 0.25)
                rt.chute:SetSize(22 * s, 12 * s)
                At(rt.chute, r.x + sway, r.y + 17 * s)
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
            Hide(rt.mount, rt.face, rt.chute, rt.net, rt.wing, rt.held, rt.wind, rt.glow)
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
                    if n.ally then t:SetVertexColor(1, 0.88, 0.5, 0.95) else t:SetVertexColor(0.85, 0.92, 1, 0.95) end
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
                if pair[1] == G.foeTex then                                     -- a net, a plague orb or a gust
                    local k = n.kind or "net"
                    if t.kind ~= k then
                        t.kind = k
                        if k == "orb" then
                            t:SetTexture(ns.media.halo)
                            t:SetVertexColor(0.5, 1, 0.45, 0.95)
                            t:SetBlendMode("ADD")
                        elseif k == "gust" then
                            t:SetTexture(G.ART.gust)
                            t:SetVertexColor(0.85, 0.93, 1, 0.95)
                            t:SetBlendMode("BLEND")
                        else
                            t:SetTexture(G.ART.net)
                            t:SetVertexColor(1, 0.55, 0.45, 0.95)
                            t:SetBlendMode("BLEND")
                        end
                    end
                    local size = k == "orb" and (16 + (calm and 0 or 2 * math.sin(now * 9 + i))) or k == "gust" and 15 or 14
                    t:SetSize(size, size)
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
    -- lightning: a flicker where it will strike, then the bolt across the lane
    for i, w in ipairs(G.boltWarn) do
        local b, t = self.bolts and self.bolts[i], G.boltTex[i]
        if b and b.warn > 0 then
            local k = 1 - b.warn / G.BOLT_WARN
            w:SetSize(G.W + 40, 3 + 4 * k)
            At(w, G.W / 2, b.y)
            w:SetAlpha(calm and 0.6 or (0.2 + 0.5 * k) * (0.7 + 0.3 * math.sin(now * 30)))
            w:Show()
            t:Hide()
        elseif b then
            t:SetSize(G.W + 20, 24)
            At(t, G.W / 2, b.y)
            t:SetAlpha(calm and 1 or b.life / G.BOLT_LIFE)
            t:Show()
            w:Hide()
        else
            w:Hide()
            t:Hide()
        end
    end
    -- power-ups drifting by, bobbing and glowing
    for i, pt in ipairs(G.pickTex) do
        local p = self.pickups and self.pickups[i]
        if p then
            if pt.kind ~= p.kind then
                pt.kind = p.kind
                local hero = p.kind == "hero" and G.HEROES[(G.Sides())]
                pt.icon:SetTexture(hero and hero.art or G.PICKUP_ART[p.kind])
                local c = hero and hero.colour or p.kind == "shield" and { 0.6, 0.85, 1 } or p.kind == "fast" and { 1, 0.85, 0.4 }
                    or p.kind == "trench" and { 0.45, 1, 0.4 } or p.kind == "raid" and { 1, 0.62, 0.3 } or { 0.7, 1, 0.8 }
                pt.glow:SetVertexColor(c[1], c[2], c[3], 1)
                pt.ring:SetVertexColor(c[1], c[2], c[3], 1)
            end
            local y = p.y + (calm and 0 or math.sin(now * 2.2 + p.phase) * 3)
            local a = Edge(p.x, 16)
            local big = (p.kind == "trench" or p.kind == "raid") and (1.5 + (calm and 0 or 0.08 * math.sin(now * 5))) or 1   -- (the way in)
            pt.icon:SetSize(15 * big, 15 * big)
            pt.glow:SetSize(30 * big, 30 * big)
            At(pt.icon, p.x, y)
            At(pt.glow, p.x, y)
            pt.glow:SetAlpha(a * (calm and 0.6 or (0.45 + 0.25 * math.sin(now * 4))))
            pt.icon:SetAlpha(a)
            pt.ring:SetAlpha(a)
            for _, t in pairs(pt) do if type(t) == "table" then t:Show() end end
        else
            for _, t in pairs(pt) do if type(t) == "table" then t:Hide() end end
        end
    end
    self:DrawFriends(now, calm, clock)
end

-- Down Naxxramas's trench, seen from behind your mount: everything drawn smaller the deeper it is (G.Deep), and
-- dimmer, coming out of the dark at its far end
local function Paint(t, x, y, w, h, r, g, b, a)
    if a <= 0 or w <= 0 or h <= 0 then t:Hide() return end
    t:SetSize(w, h)
    At(t, x, y)
    t:SetVertexColor(r, g, b, 1)
    t:SetAlpha(a)
    t:Show()
end

function G:DrawTrench(now, calm, clock)
    local d, tr = G.trenchTex, self.trench
    local cx, vp, far = G.W / 2, G.TRENCH_VP, G.TRENCH_FAR
    local wall, floor, lip = G.TRENCH_WALL, G.TRENCH_FLOOR, G.TRENCH_LIP
    local function Dim(z) return 1 - 0.75 * ns.Clamp((z - 1) / (far - 1), 0, 1) end
    local out = tr.out and ns.Clamp(tr.out / G.TRENCH_OUT, 0, 1) or 0
    -- the plague light at its far end (at the end, it opens out round you), and the necropolis over it
    local glow = 52 + (calm and 0 or 6 * math.sin(now * 2.2)) + 520 * out * out
    d.glow:SetSize(glow, glow * 0.8)
    At(d.glow, cx, vp)
    d.glow:SetAlpha(0.55 + 0.45 * out)
    d.glow:Show()
    local size = 36 + 30 * ns.Clamp(tr.t / G.TRENCH_TIME, 0, 1)
    Paint(d.necro, cx, vp + size * 0.32, size, size, 0.3, 0.42, 0.32, 0.8 * (1 - out))
    d.sky:Show()
    d.back:Show()
    -- its floor and walls in strips going by, a buttress at each step of depth, the plague channel down its middle
    local seg, strips = G.TRENCH_SEG, G.TRENCH_STRIPS
    local scroll, passed = tr.scroll or 0, tr.passed or 0
    for k = 0, G.TRENCH_PIECES - 1 do
        local za = 1 + k * seg - scroll
        local odd = (k + passed) % 2 == 1
        for j = 0, strips - 1 do
            local i = k * strips + j + 1
            local z0 = math.max(0.92, za + j * seg / strips)
            local z1 = za + (j + 1) * seg / strips
            if z1 <= z0 then
                Hide(d.floor[i], d.wall[1][i], d.wall[2][i])
            else
                local zm = (z0 + z1) / 2
                local f, a = Dim(zm), ns.Clamp(far - zm, 0, 1)
                local shade = (odd and 0.84 or 1) * (1 - 0.05 * j) * f
                local near, back = wall / z0, wall / z1
                for side = 1, 2 do
                    local sign = side == 1 and -1 or 1
                    Paint(d.wall[side][i], cx + sign * (near + back) / 2, vp + (floor + lip) / (2 * zm), near - back,
                        (lip - floor) / zm, 0.3 * shade, 0.31 * shade, 0.36 * shade, a)
                end
                local fshade = (odd and 0.75 or 1) * f
                Paint(d.floor[i], cx, vp + floor * (1 / z0 + 1 / z1) / 2, 2 * wall / zm, -floor * (1 / z0 - 1 / z1),
                    0.12 * fshade, 0.14 * fshade, 0.12 * fshade, a)
            end
        end
    end
    for k = 0, G.TRENCH_PIECES do
        local z = 1 + k * seg - scroll
        local i = k + 1
        local a = ns.Clamp((z - 0.95) / 0.2, 0, 1) * ns.Clamp(far + 0.2 - z, 0, 1)
        local f = Dim(z)
        for side = 1, 2 do
            local sign = side == 1 and -1 or 1
            Paint(d.rib[side][i], cx + sign * (wall - 4) / z, vp + (floor + lip + 8) / (2 * z), 9 / z, (lip + 8 - floor) / z,
                0.5 * f, 0.53 * f, 0.45 * f, a)
        end
        local z0, z1 = math.max(0.92, z), z + seg
        local pulse = calm and 1 or (0.8 + 0.2 * math.sin(now * 2.5 - z))
        if k < G.TRENCH_PIECES and z1 > z0 then
            local zm = (z0 + z1) / 2
            Paint(d.slime[i], cx, vp + floor * (1 / z0 + 1 / z1) / 2, 24 / zm, -floor * (1 / z0 - 1 / z1) + 2,
                0.35, 0.9, 0.3, 0.4 * Dim(zm) * pulse * ns.Clamp(far - zm, 0, 1))
        else
            d.slime[i]:Hide()
        end
    end
    -- the edges of its walls and floor, from its far end to you
    local edges = { { -wall, lip }, { -wall, floor }, { wall, floor }, { wall, lip } }
    for i, l in ipairs(d.lines) do
        local e = edges[i]
        l:SetStartPoint("BOTTOMLEFT", frame, cx + ox, vp + oy)
        l:SetEndPoint("BOTTOMLEFT", frame, cx + e[1] / 0.92 + ox, vp + e[2] / 0.92 + oy)
        l:Show()
    end
    -- plague clouds rising from its floor
    for i, ct in ipairs(d.clouds) do
        local c = tr.clouds[i]
        if c then
            local x, y, k = G.Deep(c.lx, (floor + G.TRENCH_ME + 24) / 2, math.max(0.6, c.z))
            local a = ns.Clamp(far - c.z, 0, 1) * ns.Clamp((c.z - 0.6) / 0.3, 0, 1)
            local swell = calm and 0 or 0.08 * math.sin(now * 3 + c.phase)
            Paint(ct.puff, x, y, G.TRENCH_CLOUD_W * 1.45 * k * (1 + swell), 74 * k, 0.38, 0.72, 0.32, 0.75 * a)
            Paint(ct.core, x, y - 6 * k, G.TRENCH_CLOUD_W * 0.8 * k, 40 * k * (1 - swell), 0.55, 1, 0.45, 0.6 * a)
        else
            Hide(ct.puff, ct.core)
        end
    end
    -- the Scourge's bats, coming at you: wings beating, a thrower drawing back its plague; netted, they fall
    for i, bt in ipairs(d.bats) do
        local b = tr.bats[i]
        if b and b.z <= far then
            local x, y, k = G.Deep(b.lx, b.ly, math.max(0.5, b.z))
            local f = Dim(b.z)
            local a = ns.Clamp(far - b.z, 0, 1) * (b.down and ns.Clamp(1 - (clock - (b.downAt or clock)) / 1.4, 0, 1) or 1)
            local w = G.TRENCH_BAT_W * k
            local lift = b.down and -0.5 or (calm and 0.15 or (0.15 + 0.45 * math.sin(clock * 9 + b.phase)))
            local spin = (b.down and not calm) and (clock - (b.downAt or clock)) * 3 or 0
            for side, t in ipairs({ bt.left, bt.right }) do
                Paint(t, x, y + 2 * k, w, w / 2, 0.72 * f, 0.95 * f, 0.72 * f, a)
                Turn(t, spin + (side == 1 and -lift or lift))
            end
            Paint(bt.body, x, y, 20 * k, 20 * k, 0.72 * f, 0.95 * f, 0.72 * f, a)
            Turn(bt.body, spin)
            Paint(bt.face, x, y + 7 * k, 11 * k, 11 * k, 0.8 * f, f, 0.75 * f, a)
            if b.windup and not b.down then
                local grow = 1 - ns.Clamp(b.windup / G.WINDUP, 0, 1)
                Paint(bt.held, x, y - 9 * k, (calm and 14 or (6 + 10 * grow)) * k, (calm and 14 or (6 + 10 * grow)) * k,
                    0.5, 1, 0.45, a)
            else
                bt.held:Hide()
            end
            if b.down then
                Paint(bt.net, x, y, w * 0.8, w * 0.8, 0.85, 0.9, 1, a)
                Turn(bt.net, spin)
            else
                bt.net:Hide()
            end
        else
            Hide(bt.left, bt.right, bt.body, bt.face, bt.held, bt.net)
        end
    end
    -- their plague, growing as it comes
    for i, t in ipairs(d.orbs) do
        local o = tr.orbs[i]
        if o then
            local wob = calm and 0 or math.sin((o.t or 0) * 7 + (o.phase or 0)) * 4
            local x, y, k = G.Deep(o.lx + wob, o.ly, math.max(0.5, o.z))
            local s = (14 + (calm and 0 or 2 * math.sin(now * 9 + i))) * k
            Paint(t, x, y, s, s, 0.5, 1, 0.45, 0.95 * ns.Clamp(far - o.z, 0, 1))
        else
            t:Hide()
        end
    end
    -- your nets, flying away into it, smaller as they go
    local netSize = G.Hit() * 1.5
    for i, t in ipairs(d.nets) do
        local n = tr.nets[i]
        if n then
            local x, y, k = G.Deep(n.lx, n.ly, n.z)
            local open = calm and 1 or math.min(1, 0.55 + (n.z - 1) * 1.5)
            Paint(t, x, y, netSize * k * open, netSize * k * open, 0.85, 0.92, 1, 0.95 * ns.Clamp(far - n.z, 0, 1))
            if not calm then Turn(t, n.spin) end
        else
            t:Hide()
        end
    end
    -- you, from behind: banking as you go side to side, the wings beating, you on its back
    local fl = ns.Flights and ns.Flights.flight
    local kind = fl and fl.mount or "gryphon"
    if d.kind ~= kind then
        d.you:SetTexture(ns.Flights.MOUNTS[kind] or ns.Flights.MOUNTS.gryphon)
        local wing = G.WINGS[kind] or G.WINGS.gryphon
        d.left:SetTexture(wing)
        d.right:SetTexture(wing)
        d.kind = kind
    end
    local mx, my = cx + tr.lx, vp + G.TRENCH_ME + (calm and 0 or math.sin(clock * 1.3) * G.GLIDE_BOB)
    local bank = calm and 0 or -(tr.vlx or 0) / G.TRENCH_MOVE * 0.32
    local cos, sin = math.cos(bank), math.sin(bank)
    local function Off(ax, ay) return mx + ax * cos - ay * sin, my + ax * sin + ay * cos end
    local lift = calm and G.GLIDE or (G.GLIDE + 0.32 * math.sin(clock * 6))
    At(d.left, Off(0, 4))
    At(d.right, Off(0, 4))
    Turn(d.left, bank - lift)
    Turn(d.right, bank + lift)
    At(d.you, mx, my)
    Turn(d.you, bank)
    if d.meFor ~= self.runNo then                                       -- (your portrait, asked for afresh)
        d.meFor = self.runNo
        d.hasMe = type(SetPortraitTexture) == "function" and pcall(SetPortraitTexture, d.me, "player") and true or false
    end
    At(d.me, Off(0, 9))
    Turn(d.me, bank)
    local fog = self.dazed > 0 and (calm and 0.55 or (0.45 + 0.35 * math.abs(math.sin(now * 10)))) or 1
    if self.grace > 0 and not calm and math.floor(now * 8) % 2 == 0 then fog = 0.25 end   -- (blinking: safe)
    for _, t in ipairs({ d.left, d.right, d.you, d.ring }) do
        t:SetAlpha(fog)
        t:Show()
    end
    if d.hasMe then
        d.me:SetAlpha(fog)
        d.me:Show()
    else
        d.me:Hide()
    end
    Paint(d.shadow, cx + tr.lx / 1.06, vp + floor / 1.06 + 3, G.WING * 1.3, 10, 0, 0, 0, 0.5)
    if (self.shield or 0) > 0 then
        local s = G.YOU * 1.15 + 18 + (calm and 0 or 2 * math.sin(now * 6))
        local ending = not calm and self.shield < 1.5 and math.floor(now * 8) % 2 == 0
        Paint(d.shield, mx, my, s, s, 0.6, 0.85, 1, ending and 0.3 or 0.9)
    else
        d.shield:Hide()
    end
end

-- Over the Scourge's camp: its buildings going by on the ground (a spire's plague brightening as it winds up, a
-- wreck burning a moment), the mark where a bomb dropped now lands (lit when one of theirs is on it), your bombs
-- falling, their plague, your flares. Fewer animations: no flicker or pulse, bombs do not tumble.
function G:DrawRaid(now, calm, clock)
    local d, r = G.raidTex, self.raid
    local base = G.RAID_GROUND
    local mx = self:BombMark()
    local on = false
    for _, b in ipairs(r.camp) do
        if not b.wreck and math.abs(b.x - mx) < b.w / 2 + G.RAID_BLAST then on = true break end
    end
    if r.bombsLeft > 0 and not r.out and self.phase ~= "down" then
        Paint(d.mark, mx, base + 1, 16, 6, 1, on and 0.85 or 0.75, on and 0.3 or 0.55, on and 1 or 0.5)
    else
        d.mark:Hide()
    end
    for i, c in ipairs(d.camp) do
        local b = r.camp[i]
        if b then
            local a = Edge(b.x, b.w)
            local hit = b.hitAt and clock - b.hitAt < 0.12
            local wk = b.wreck
            local dim = wk and 0.45 or 1
            local k = wk and 0.4 or 1                                   -- (a wreck: rubble)
            local hr, hg = hit and 1 or dim, hit and 0.55 or dim
            local top
            if b.kind == "ziggurat" then
                local h = b.h * k
                Paint(c.art, b.x, base + h / 2, b.w, h, 0.8 * hr, 0.85 * hg, 0.8 * hg, a)
                Hide(c.block, c.roof)
                top = base + h
            else
                c.art:Hide()
                local spire = b.kind == "spire"
                local h = (spire and b.h or b.h * 0.75) * k
                local w = spire and b.w * 0.6 or b.w
                Paint(c.block, b.x, base + h / 2, w, h, (spire and 0.24 or 0.17) * hr, (spire and 0.18 or 0.16) * hg,
                    (spire and 0.28 or 0.18) * hg, a)
                if wk then c.roof:Hide()
                else Paint(c.roof, b.x, base + h, spire and b.w or b.w + 4, 3, 0.36 * hr, 0.32 * hg, 0.4 * hg, a) end
                top = base + h
            end
            if wk then                                                  -- burning a moment
                local life = 1 - wk / 1.6
                if life > 0 then
                    Paint(c.glow, b.x, base + b.h * 0.3, b.w * 1.4, b.h, 1, 0.5, 0.2,
                        a * life * (calm and 0.6 or (0.5 + 0.3 * math.sin(now * 12 + i))))
                else
                    c.glow:Hide()
                end
            else                                                        -- the brew, the plague, its light
                local p = b.windup and (1 - b.windup / G.WINDUP) or 0
                local size = (b.kind == "ziggurat" and b.w * 0.6 or b.w * 1.3) * (1 + p)
                Paint(c.glow, b.x, top, size, size, 0.45, 1, 0.4,
                    a * math.min(1, (calm and 0.6 or (0.5 + 0.15 * math.sin(now * 3 + i))) + p))
            end
        else
            Hide(c.art, c.block, c.roof, c.glow)
        end
    end
    for i, t in ipairs(d.bombs) do
        local m = r.bombs[i]
        if m then
            At(t, m.x, m.y)
            Turn(t, calm and 0 or m.spin)
            t:Show()
        else
            t:Hide()
        end
    end
    for i, s in ipairs(d.shots) do
        local o = r.shots[i]
        if o then
            Paint(s.glow, o.x, o.y, 14, 14, 0.45, 1, 0.4, 0.9)
            Paint(s.core, o.x, o.y, 5, 5, 0.85, 1, 0.8, 1)
        else
            Hide(s.glow, s.core)
        end
    end
    for i, f in ipairs(d.flares) do
        local fl = r.flares[i]
        if fl then
            local fade = math.min(1, (G.RAID_FLARE - fl.t) / 0.5)
            local size = 20 * (calm and 1 or (1 + 0.15 * math.sin(now * 23 + i)))
            Paint(f.glow, fl.x, fl.y, size, size, 1, 0.65, 0.25, fade)
            Paint(f.core, fl.x, fl.y, 6, 6, 1, 0.95, 0.75, fade)
        else
            Hide(f.glow, f.core)
        end
    end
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
        local wing = G.WINGS[kind] or G.WINGS.gryphon                   -- (its own kind of wing)
        frame.wingFar:SetTexture(wing)
        frame.wingNear:SetTexture(wing)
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
        .. ((self.scatter or 0) > 0 and ("  ·  " .. L["Scatter nets"]) or "")
        .. ((self.shield or 0) > 0 and ("  ·  " .. L["Shield"]) or "")
        .. ((self.rival and not self.rival.leaving) and ("  ·  " .. L["You %d, their champion %d"]:format(self.rival.you,
            self.rival.score)) or "")
        .. (math.abs((self.pace or 1) - 1) > 0.01 and ("  ·  " .. L["Sky %d%%"]:format(math.floor(self.pace * 100 + 0.5)))
            or "")
        .. ((self.trench and self.trench.t < G.TRENCH_TIME) and ("  ·  " .. L["Naxxramas, %d s left"]
            :format(math.ceil(G.TRENCH_TIME - self.trench.t))) or "")
        .. (self.raid and ("  ·  " .. L["Bombing run: %d bombs, %d flares"]:format(self.raid.bombsLeft,
            self.raid.flaresLeft)) or ""))
    -- the open sky, or Naxxramas's trench (the sky waits behind it as it was)
    if self.trench then
        sky:Hide()
        G.deep:Show()
        self:DrawTrench(now, calm, clock)
    else
        G.deep:Hide()
        sky:Show()
        self:DrawSide(now, calm, clock)
    end
    if self.raid and not self.trench then                           -- (over the Scourge's camp)
        G.camp:Show()
        self:DrawRaid(now, calm, clock)
    else
        G.camp:Hide()
    end
    local down = self.phase == "down"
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
    elseif self.trench then
        lines[1]:SetText(("%s   %s   %s"):format(L["Left stick: side to side"], L["%s net"]:format(KeyText("PAD3")),
            L["%s high altitude"]:format(KeyText("PAD4"))))
        lines[2]:SetText(G.Shop())
        for i = 1, 2 do
            lines[i]:SetTextColor(unpack(C.muted))
            lines[i]:SetAlpha(1)
            lines[i]:Show()
        end
        lines[3]:Hide()
    elseif self.raid then                                           -- (LB and RB: bombs and flares, no shop)
        lines[1]:SetText(("%s   %s   %s   %s"):format(L["%s flap"]:format(KeyText("PAD1")),
            L["%s bomb"]:format(KeyText("PADLSHOULDER")), L["%s flare"]:format(KeyText("PADRSHOULDER")),
            L["%s high altitude"]:format(KeyText("PAD4"))))
        lines[2]:SetText(L["Wrecked %d, %d gold"]:format(self.raid.wrecked, self.raid.score))
        for i = 1, 2 do
            lines[i]:SetTextColor(unpack(C.muted))
            lines[i]:SetAlpha(1)
            lines[i]:Show()
        end
        lines[3]:Hide()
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

-- Your side's help: an ally (flying by, or with you), the goblins' balloon and its bomb, a hero and their strike
-- A rider flying your way (an ally, their champion): their mount and wing, gliding, their face, the icon over them;
-- they lean back as a net leaves. Returns where they are drawn.
local function DrawFlier(at, a, mount, alpha, now, calm, clock)
    if at.mountKind ~= mount then
        at.mount:SetTexture(ns.Flights.MOUNTS[mount] or ns.Flights.MOUNTS.gryphon)
        at.wing:SetTexture(G.WINGS[mount] or G.WINGS.gryphon)
        at.mountKind = mount
    end
    if at.race ~= a.race or at.female ~= a.female then
        at.hasFace = G.Face(at.face, a.race, a.female)
        at.race, at.female = a.race, a.female
    end
    local x, y = a.x, a.y + (calm and 0 or math.sin(now * 2.1) * 1.5)
    local stroke = (clock / G.RIDER_STROKE * 1.4) % 1
    local glide = (calm and 0.1) or (0.1 + (stroke < 0.3 and 0.5 * math.sin(stroke / 0.3 * math.pi * 2) or 0))
    At(at.wing, x - 3, y + 4)
    Turn(at.wing, -glide)
    At(at.mount, x, y)
    At(at.face, x + 5, y + 8)
    At(at.icon, x, y + 17)
    local kick = (not calm and a.firedAt) and math.max(0, 1 - (clock - a.firedAt) / G.RECOIL) or 0
    Turn(at.mount, calm and 0 or (0.12 * kick + math.sin(now * 1.6) * 0.05))
    for _, t in ipairs({ at.mount, at.wing, at.icon }) do t:SetAlpha(alpha) t:Show() end
    at.face:SetAlpha(alpha)
    if at.hasFace then at.face:Show() else at.face:Hide() end
    return x, y
end

function G:DrawFriends(now, calm, clock)
    local at = G.allyTex
    local a = self.ally or self.recruit
    if a then
        local info = G.ALLIES[a.kind] or G.ALLIES.archer
        if at.kind ~= a.kind then
            at.icon:SetTexture(info.art)
            at.glow:SetVertexColor(info.colour[1], info.colour[2], info.colour[3], 1)
            at.ring:SetVertexColor(info.colour[1], info.colour[2], info.colour[3], 1)
            at.kind = a.kind
        end
        local alpha = Edge(a.x, G.RIDER)
        if self.ally and not a.leaving and a.left < 3 and not calm and math.floor(now * 6) % 2 == 0 then
            alpha = alpha * 0.45                                         -- (blinking: about to fly home)
        end
        local x, y = DrawFlier(at, a, a.mount or G.PEOPLES[(G.Sides())].mount, alpha, now, calm, clock)
        local recruit = self.recruit == a
        at.glow:SetSize(recruit and 40 or 26, recruit and 40 or 26)
        At(at.glow, x, y)
        at.glow:SetAlpha(alpha * (recruit and (calm and 0.6 or (0.45 + 0.25 * math.sin(now * 4))) or 0.25))
        at.ring:SetSize(G.RIDER + 10, G.RIDER + 10)
        At(at.ring, x, y)
        at.ring:SetAlpha(recruit and alpha or 0)
        if a.mendedAt and not calm and clock - a.mendedAt < 0.6 then     -- (a healer glows as they mend)
            at.glow:SetAlpha(alpha * 0.8)
        end
        at.glow:Show()
        at.ring:Show()
    else
        for _, t in pairs(at) do if type(t) == "table" and t.Hide then t:Hide() end end
    end
    -- their champion, in a race: a red glow behind them, their side's badge over them; their nets
    local rt, v = G.rivalTex, self.rival
    if v then
        if rt.side ~= v.side then
            rt.icon:SetTexture(G.BADGE[v.side] or G.BADGE.Alliance)
            rt.side = v.side
        end
        local alpha = Edge(v.x, G.RIDER)
        local x, y = DrawFlier(rt, v, v.mount, alpha, now, calm, clock)
        rt.glow:SetSize(30, 30)
        At(rt.glow, x, y)
        rt.glow:SetAlpha(alpha * (calm and 0.35 or (0.3 + 0.1 * math.sin(now * 3))))
        rt.glow:Show()
        rt.ring:Hide()
    else
        for _, t in pairs(rt) do if type(t) == "table" and t.Hide then t:Hide() end end
    end
    for i, t in ipairs(G.rivalNetTex) do
        local n = self.rivalNets and self.rivalNets[i]
        if n then
            local open = calm and 1 or math.min(1, 0.5 + (n.x - (n.from or n.x)) / 40)
            t:SetSize(14 * open, 14 * open)
            At(t, n.x, n.y)
            if not calm then Turn(t, n.spin) end
            t:Show()
        else
            t:Hide()
        end
    end
    -- the goblins' balloon, swaying, red a moment when netted; under its parachute once down
    local b = self.balloon
    if b then
        local sway = calm and 0 or math.sin(now * 1.5 + b.phase) * 0.06
        At(G.balloonTex, b.x, b.y)
        Turn(G.balloonTex, b.down and (calm and 0.4 or 0.4 + math.sin(now * 3) * 0.2) or sway)
        if b.hitAt and clock - b.hitAt < 0.12 and not calm then G.balloonTex:SetVertexColor(1, 0.6, 0.55, 1)
        elseif b.down then G.balloonTex:SetVertexColor(0.6, 0.6, 0.6, 1)
        else G.balloonTex:SetVertexColor(1, 1, 1, 1) end
        G.balloonTex:SetAlpha(Edge(b.x, G.BALLOON_W))
        G.balloonTex:Show()
        if b.down then
            At(G.balloonChute, b.x + 10, b.y + 6)
            G.balloonChute:Show()
        else
            G.balloonChute:Hide()
        end
    else
        Hide(G.balloonTex, G.balloonChute)
    end
    local bomb = self.bomb
    if bomb then
        At(G.bombTex, bomb.x, bomb.y)
        Turn(G.bombTex, calm and 0 or clock * 5)
        G.bombTex:Show()
    else
        G.bombTex:Hide()
    end
    -- a hero of your side, high over the middle of the lane, and their strike to every foe
    local hero = self.hero
    if hero then
        local info = G.HEROES[hero.side] or G.HEROES.Horde
        if G.heroFace.side ~= hero.side then
            G.heroFace.has = G.Face(G.heroFace, info.race, info.female)
            if not G.heroFace.has then G.heroFace:SetTexture(info.art) G.heroFace:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
            G.heroGlow:SetVertexColor(info.colour[1], info.colour[2], info.colour[3], 1)
            G.heroRing:SetVertexColor(info.colour[1], info.colour[2], info.colour[3], 1)
            G.heroFace.side = hero.side
        end
        local hx, hy = G.W / 2, G.H - 20
        local come = calm and 1 or math.min(1, hero.t / 0.3)
        local go = math.min(1, (G.HERO_SHOW - hero.t) / 0.4)
        local alpha = math.max(0, math.min(come, go))
        At(G.heroFace, hx, hy - 8 * (1 - come))
        G.heroGlow:SetSize(60, 60)
        At(G.heroGlow, hx, hy)
        G.heroGlow:SetAlpha(alpha * (calm and 0.6 or (0.5 + 0.2 * math.sin(now * 9))))
        G.heroFace:SetAlpha(alpha)
        G.heroRing:SetAlpha(alpha)
        G.heroFace:Show()
        G.heroGlow:Show()
        G.heroRing:Show()
        local zaps = hero.zaps or {}
        local fade = hero.struckAt and math.max(0, 1 - (clock - hero.struckAt) / 0.6) or 0
        for i, t in ipairs(G.zapTex) do
            local z = zaps[i]
            if z and fade > 0 then
                local dx, dy = z.x - hx, z.y - hy
                local len = math.sqrt(dx * dx + dy * dy)
                t:SetSize(math.max(8, len), 14 + (calm and 0 or 4 * math.sin(now * 40 + i)))
                At(t, hx + dx / 2, hy + dy / 2)
                Turn(t, math.atan2 and math.atan2(dy, dx) or math.atan(dy, dx))
                t:SetVertexColor(info.colour[1], info.colour[2], info.colour[3], 1)
                t:SetAlpha(calm and 1 or fade)
                t:Show()
            else
                t:Hide()
            end
        end
    else
        Hide(G.heroFace, G.heroGlow, G.heroRing)
        for _, t in ipairs(G.zapTex) do t:Hide() end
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
    if self.easy then board.place:SetText(L["Easy runs don't go on the board"])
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
            cells.name:SetText((r.name or r.character or "?") .. (r.wild and ns.Update.WildTag() or ""))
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
        print(("  %d. %s  ·  %s  ·  %s"):format(i, (r.name or r.character or "?") .. (r.wild and ns.Update.WildTag() or ""),
            L["Rounds cleared: %d"]:format(r.rounds),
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
    local text = ("on %s, %s, buttons %s, %s, round %d, lives %d, flight gold now %d (unbanked %d; earned %d, spent %d, "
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
    local smith = {}
    for _, u in ipairs(G.MASTERY) do smith[#smith + 1] = u.key .. " " .. G.Mastery(u.key) end
    text = text .. (G.raid and (", bombing run in, %.0f s, %d wrecked"):format(G.raid.t, G.raid.wrecked)
        or (", bombing run out (%d this run)"):format(G.raidRuns or 0))
    return text .. (", sky %d%%, ally %s, gunsmith %s (%s), trench %s (%d this run)"):format(
        math.floor((G.pace or 1) * 100 + 0.5), G.ally and G.ally.kind or "none", G.Open() and "open" or "hidden",
        table.concat(smith, ", "), G.trench and ("in, %.0f s"):format(G.trench.t) or "out", G.trenchRuns or 0)
end

ns.RegisterModule("flightgame", G)

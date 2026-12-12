-- ControllerCam HUD: something to do while the float is out. Offered, never started by itself, like the game on
-- a flight: with a fishing pole in your hands one button (Y, or the shoulder button your fishing does not use)
-- starts it, the same button puts it away and brings it back, and it is the only button it takes. An option turns
-- it off altogether. A fight, putting the pole away or switching it off give the button back at once.
-- Played on the cast bar itself, while your line is out: the fish's shadow swims back and forth along the line,
-- and a pale band on the bar shows how far your lure reaches. Hold a trigger and the lure runs along the line;
-- let go and it drifts back. Keep the fish inside the band and the fish grows curious, the band turns gold and a
-- meter under the bar fills. Whatever you land next is the heavier for it (the weights are made up for the
-- journal anyway), and the meter starts again. It carries over from cast to cast, a fish that gets away costs
-- half of it, and every catch in a row without one getting away makes the fish a little quicker.
--   * The lure has weight: held, it gathers speed; let go, it runs on a little further, slows over about a
--     second and only then drifts back, with a small bounce at the near end. So the trigger can be let go of in
--     good time before the float dips (a trigger still held when you hook is a different button to the game).
--   * The time left on your line counts: the fish is quick while the line is fresh and tires as it runs out, and
--     the longer the float has been out the bolder it is, so the meter fills faster near the end (its shadow
--     grows with it).
--   * The water counts (by the game's map of where you stand, G.WATERS): the sea has a swell that carries lure
--     and fish along, a swamp's fish lies still and then darts, cold water makes it slow and your lure slide
--     further, a city's canal has small nervous fish. Each has its own tint and its own little things adrift on
--     the bar (foam, bubbles, snow, ripples); none of them with fewer animations.
--   * Its words stay small and few, so the buttons of your fishing (said just under them: Fishing.lua) keep
--     their place. They are written at the HUD's own text size, not at the cast bar's (which is drawn large
--     while you fish). How it is played shows for a few seconds as you start it or bring it back, in two short
--     lines, and then goes. After that there is one small line at most: catches in a row at the meter's left,
--     what the next catch is worth at its right, each only when there is something to say; and a word for a
--     moment when a curious fish is landed.
--
--   * The lure counts (G.LURE): four of them, chosen on the fish journal's Tackle page and earned by fishing. The
--     plain hook is the game as described here. The bright spinner reaches further and fills the meter faster,
--     for half the weight and better odds of fine markings; the lead sinker is heavy and reaches less far, for
--     more weight; the feathered fly makes the fish quicker, and its Fight stars count for more. A lure is the
--     game's own: it has nothing to do with the bait on your pole, which is the game's and decides what you can
--     catch at all (the game does not say which bait is on a pole, only for how long).
--   * Each line is remembered for the journal's stars (FishLog.lua): how long it was played and how long your
--     lure was beside the fish (the catch's Fight), and the catches in a row (its Condition).
--
-- It cannot touch your fishing: the trigger is only looked at (the way the screen at rest looks at it), your cast
-- and your hook are the same presses as ever, and with the game put away or off every catch is exactly what it
-- would have been. The one button it binds (ns.PadKeys) is never one your fishing uses. That button is the game's
-- while your line is out; between casts it opens the fish journal (G:Press), so no second button is taken.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local G = { active = false, state = "off", y = 0.2, s = 0.5, goal = 0.5, m = 0, streak = 0, turn = 0 }
ns.FishGame = G

G.W = 260                     -- the cast bar's length: the line the game is played on
G.BAND = 18                   -- how tall the band of your lure's reach is drawn on the bar
G.SINK, G.RISE = 0.9, 0.6     -- the lure's top speed along the line while the trigger is held, and drifting back
G.PULL, G.SLACK = 2.8, 1.1    -- its weight: how fast it gathers speed while held, and loses it (then turns) let go
G.BOUNCE, G.SETTLE = 0.3, 0.12   -- at the near end it bounces back with this much of its speed; slower, it stays
G.EASE = 3                    -- the fish gathers speed and turns this fast (it does not jerk)
G.TIRES = 0.4                 -- the fish: this much quicker than usual on a fresh line, as much slower as it runs out
G.BOLD = 0.8                  -- the meter fills this much faster by the time the line has run out
G.LAST = 4                    -- the last seconds of the line: the band beats
G.MOTES = 6                   -- little things adrift on the bar, by the water
G.INTRO = 6                   -- how it is played shows this long (counted while it is on screen), then goes
G.ROW = 4                     -- room between its lines of words (screen pixels)
G.NEAR = 0.16                 -- how close (of the line's length) counts as beside the fish
G.FILL, G.DRAIN = 0.11, 0.035 -- the meter per second, beside the fish and away from it
G.SWIM, G.QUICKER, G.FASTEST = 0.45, 0.03, 0.9     -- the fish's speed, more per catch in a row, at most
G.BONUS = 0.6                 -- a full meter makes the next catch this much heavier
G.UNDER = -24                 -- the meter and the words: this far under the line (under what bites, said there)
local PAD = 10                -- the lure and the fish keep this far from the ends of the line
G.STARTS = { "PAD4", "PADRSHOULDER", "PADLSHOULDER" }   -- the button that starts it: the first your fishing leaves free
G.SPINNER_AT, G.FLY_AT = 20, 5   -- fish landed for the bright spinner; catches in a row for the feathered fly

ns.RegisterSetting({
    key = "fishGame", kind = "boolean", default = true, command = "fishgame", section = "Fishing",
    label = "A game while the float is out",
    tip = "with a fishing pole in your hands a small game is offered on the cast bar; press one button to start it (only that button is bound, never one you fish with): hold a trigger and your lure runs along the line, let go and it drifts back; keep it beside the shadow of the fish. The better you do, the heavier the made-up weight of your next catch. Press the same button to put it away. Your cast and your catch are unaffected",
})
-- Before, the game was off unless switched on, and nobody had been offered it: it is offered to everyone once (an
-- offer starts nothing; off in the options stays off from then on)
ns.RegisterSaved("fishGameOffered", function(old) return old == true end)
local function OfferOnce()
    if ns.db and not ns.db.fishGameOffered then ns.db.fishGame, ns.db.fishGameOffered = true, true end
end
OfferOnce()

ns.RegisterSetting({
    key = "fishJournalKey", kind = "boolean", default = true, command = "fishjournalkey", section = "Fishing",
    label = "Field Guide on the fishing game's button",
    tip = "with a fishing pole in your hands and no line out, press the fishing game's button (Y) to open the Field Guide at its Fish page, with your catches, your lures and your guild's board; while the float is out, the button works for the fishing game as before. No other button is bound. Off: between casts the button works as usual",
})

local frame

---------------------------------------------------------------------------
-- The lures: a choice of the game's own, made in the journal (FishJournal.lua, its Tackle page)
---------------------------------------------------------------------------
-- reach: how far your lure reaches (x G.NEAR); fill: how fast the meter fills; bonus: what a curious fish adds to
-- the weight (x G.BONUS); pull, slack: its weight (how fast it gathers speed held, and loses it let go); swim,
-- wait: the fish's speed and how long it keeps a heading; fight: what the time beside the fish counts for in the
-- catch's Fight stars; marks: the odds of fine markings. icon: an item of the game's whose picture it borrows.
G.LURES = { "hook", "spinner", "sinker", "fly" }
G.LURE = {
    hook = { icon = 6256, name = L["Plain hook"],
             does = L["The standard lure: an even reach, an even fish, and the full weight for a curious one."] },
    spinner = { icon = 6529, name = L["Bright spinner"], reach = 1.35, fill = 1.3, bonus = 0.5, fight = 0.8, marks = 2,
                does = L["Its flash carries, so your lure reaches a third further and the meter fills faster. It draws the showy fish, so fine Markings turn up about twice as often, but a curious fish adds only half the weight."] },
    sinker = { icon = 6533, name = L["Lead sinker"], reach = 0.8, pull = 0.7, slack = 0.7, bonus = 1.5,
               does = L["It is heavy, so your lure gathers speed slowly, slides further when you let go and reaches less far. It fishes deep, where the big ones lie, so a curious fish adds half as much weight again. Use it to win Size stars."] },
    fly = { icon = 17056, name = L["Feathered fly"], swim = 1.25, wait = 0.7, fight = 1.35,
            does = L["It dances on the water and the fish chases it, quicker and turning sooner. A fish worked this hard counts for a third more towards its Fight stars."] },
}
for _, lure in pairs(G.LURE) do
    for _, k in ipairs({ "reach", "fill", "bonus", "pull", "slack", "swim", "wait", "fight", "marks" }) do
        lure[k] = lure[k] or 1
    end
end

-- Is this lure yours yet? The plain hook always; the others by what your journal holds.
function G.Unlocked(key)
    if key == "hook" then return true end
    local log = ns.FishLog.Log()
    if key == "spinner" then return (tonumber(log.total) or 0) >= G.SPINNER_AT end
    if key == "fly" then return (tonumber(log.streak) or 0) >= G.FLY_AT end
    if key == "sinker" then
        for _, e in pairs(log.fish) do
            if e.q and (e.q.size or 0) >= 2 then return true end
        end
    end
    return false
end

-- How a lure is earned, with how far along you are
function G.Earned(key)
    local log = ns.FishLog.Log()
    if key == "spinner" then
        return L["Yours after %d fish landed (so far: %d)."]:format(G.SPINNER_AT, math.min(G.SPINNER_AT, tonumber(log.total) or 0))
    elseif key == "fly" then
        return L["Yours after %d catches in a row in the game, with none getting away (your best: %d)."]:format(G.FLY_AT, tonumber(log.streak) or 0)
    elseif key == "sinker" then
        return L["Yours after you land a fish of two-star Size."]
    end
    return nil
end

-- The lure in use: its key and what it does (the plain hook until another is chosen, and yours)
function G.Lure()
    local key = ns.FishLog.Log().lure
    if not (key and G.LURE[key] and G.Unlocked(key)) then key = "hook" end
    return key, G.LURE[key]
end

-- Chosen in the journal: true when it is yours and now in use
function G.Choose(key)
    if not (G.LURE[key] and G.Unlocked(key)) then return false end
    ns.FishLog.Log().lure = key
    G.rig, G.rigKey = G.LURE[key], key
    return true
end

-- (the lure in use, looked up now and then, not every frame: the driver below keeps it)
local function Rig()
    if not G.rig then G.rigKey, G.rig = G.Lure() end
    return G.rig
end

-- What a fully curious fish adds to the weight of the catch, with the lure in use
function G.Bonus() return G.BONUS * Rig().bonus end

-- A lure that has become yours is said once (asked after every catch: FishLog.lua)
function G.Tackle()
    if not (ns.db and ns.db.fishGame) then return end
    local log = ns.FishLog.Log()
    log.lures = type(log.lures) == "table" and log.lures or {}
    for _, key in ipairs(G.LURES) do
        if key ~= "hook" and not log.lures[key] and G.Unlocked(key) then
            log.lures[key] = true
            ns.Say(L["A new lure for the fishing game: %s. Choose it under Tackle on the Field Guide's Fish page."]:format(G.LURE[key].name))
        end
    end
end

---------------------------------------------------------------------------
-- The water: what kind it is where you stand, and what that does
---------------------------------------------------------------------------
-- swim: the fish's speed; wait: how long it keeps a heading (x); slide: how fast a let-go lure loses its speed
-- (under 1: it slides further); swell: a slow current that carries lure and fish; dart: it lies still, then
-- goes this much faster; tint: the band; shadow: the fish; mote: what is adrift on the bar
G.KINDS = {
    lake = { swim = 1, wait = 1, slide = 1, tint = { 1, 1, 1 }, shadow = { 0.08, 0.16, 0.24 }, mote = "ripple" },
    sea = { swim = 1.05, wait = 1, slide = 1, swell = 0.5, tint = { 0.75, 0.9, 1 }, shadow = { 0.04, 0.1, 0.26 },
            mote = "foam" },
    swamp = { swim = 0.9, wait = 1.5, slide = 1, dart = 1.7, tint = { 0.75, 1, 0.6 }, shadow = { 0.07, 0.15, 0.06 },
              mote = "bubble" },
    cold = { swim = 0.8, wait = 1.2, slide = 0.65, tint = { 0.85, 0.97, 1 }, shadow = { 0.12, 0.2, 0.3 },
             mote = "snow" },
    city = { swim = 1.1, wait = 0.6, slide = 1, small = true, tint = { 0.85, 0.95, 0.85 },
             shadow = { 0.1, 0.14, 0.14 }, mote = "ripple" },
}
-- By the game's map number (the journal's own list of waters: FishLog.lua). A zone with sea fish is taken for
-- its coast; whatever is not here is a lake.
G.WATERS = {
    [1411] = "sea", [1413] = "sea", [1438] = "sea", [1439] = "sea", [1443] = "sea", [1444] = "sea", [1446] = "sea",
    [1447] = "sea", [1417] = "sea", [1420] = "sea", [1421] = "sea", [1424] = "sea", [1425] = "sea", [1434] = "sea",
    [1436] = "sea", [1437] = "sea",
    [1445] = "swamp", [1435] = "swamp", [1448] = "swamp", [1449] = "swamp", [1431] = "swamp", [1422] = "swamp",
    [1423] = "swamp",
    [1452] = "cold", [1426] = "cold", [1416] = "cold",
    [1453] = "city", [1454] = "city", [1456] = "city", [1457] = "city", [1458] = "city",
}

-- The kind of water here, and what it does
function G.Water()
    local _, map = ns.FishLog.Where()
    local kind = map and G.WATERS[map] or "lake"
    return kind, G.KINDS[kind]
end

-- How much of your line's time is left (1 fresh, 0 run out); nil when the game does not say how long it is
function G.Left(now)
    local cast = ns.FishLog.cast
    if not (cast and cast.ends and cast.began and cast.ends > cast.began) then return nil end
    return ns.Clamp((cast.ends - (now or GetTime())) / (cast.ends - cast.began), 0, 1)
end

-- The trigger that sinks the lure: the left one, or the right one when the left one is your fishing button
function G.Key()
    local keys = ns.Fishing and ns.Fishing.Keys() or {}
    for _, key in ipairs(keys) do
        if key == "PADLTRIGGER" then return "PADRTRIGGER" end
    end
    return "PADLTRIGGER"
end

-- Is it held? Only looked at: nothing is bound and no press is taken.
function G.Held()
    local key = G.Key()
    if IsKeyDown then
        local ok, down = pcall(IsKeyDown, key)
        if ok and ns.Yes(down) then return true end
    end
    return ns.Rest and ns.Rest.PadDown and ns.Rest.PadDown(key) or false
end

local function Random() return (G.random or math.random)() end

---------------------------------------------------------------------------
-- What the fishing tells it
---------------------------------------------------------------------------
-- A catch is being weighed: how curious was the fish? (0-1; the meter starts again) And, for its stars, how this
-- line was played: only while the game is being played, so with it put away a catch is plain.
function G:Take()
    if not self.active then return 0 end
    local m = self.m
    self.m = 0
    if m > 0.05 then
        self.said, self.saidUntil = L["A curious one: +%d%%"]:format(math.floor(m * G.Bonus() * 100 + 0.5)), GetTime() + 4
    end
    local play
    if self.state == "playing" then
        local rig = Rig()
        play = { out = self.out or 0, beside = self.beside or 0, fight = rig.fight, marks = rig.marks,
                 row = self.streak + 1, lure = self.rigKey }
    end
    self.out, self.beside = 0, 0
    return m, play
end

function G:Landed()
    if not self.active then return end
    self.streak = self.streak + 1
    local log = ns.FishLog.Log()
    if self.streak > (tonumber(log.streak) or 0) then log.streak = self.streak end
end

function G:Away()
    if not self.active then return end
    self.m, self.streak = self.m / 2, 0
end

---------------------------------------------------------------------------
-- On the cast bar
---------------------------------------------------------------------------
-- Where it is played: on our cast bar (drawn at its size: larger while you fish front and centre), or where the
-- game's own cast bar sits when ours is off
function G.Spot()
    local CB = ns.CastBar
    if CB and CB.active and CB.bar then return "castbar", CB.bar, CB.frame end
    local native = _G.PlayerCastingBarFrame
    if type(native) == "table" and native.GetObjectType then return "native", native, nil end
    return "screen", UIParent, nil
end

function G.Place()
    if not frame then return end
    local where, anchor, scaled = G.Spot()
    frame:ClearAllPoints()
    frame:SetScale(scaled and scaled:GetScale() or 1)
    if where == "screen" then
        frame:SetPoint("TOP", UIParent, "BOTTOM", 0, 300)
    else
        frame:SetPoint("TOP", anchor, "CENTER", 0, 0)            -- its top edge along the line itself
    end
    G.where, G.scale = where, scaled and scaled:GetScale() or 1
end

local function Build()
    frame = CreateFrame("Frame", "ControllerCamHUD_FishGame", UIParent)
    frame:SetSize(G.W, 60)
    frame:SetFrameStrata("MEDIUM")
    frame:SetFrameLevel(40)                                       -- over the cast bar
    G.Place()
    frame.shade = frame:CreateTexture(nil, "BACKGROUND", nil, -2) -- a soft shade under the words, no box
    frame.shade:SetTexture(ns.media.soft)
    frame.shade:SetVertexColor(0, 0, 0, 0.5)
    frame.shade:SetPoint("TOPLEFT", frame, "TOPLEFT", -50, G.UNDER + 6)
    frame.shade:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 50, G.UNDER + 6)
    frame.band = frame:CreateTexture(nil, "ARTWORK")              -- how far your lure reaches, on the line
    frame.band:SetTexture(ns.media.soft)
    frame.band:SetBlendMode("ADD")
    frame.band:SetSize(2 * G.NEAR * (G.W - 2 * PAD), G.BAND)
    frame.fish = frame:CreateTexture(nil, "ARTWORK", nil, 1)      -- the fish's shadow, swimming along the line
    frame.fish:SetTexture(ns.media.fish)
    frame.fish:SetSize(22, 22)
    frame.fish:SetVertexColor(0.08, 0.16, 0.24, 0.85)
    frame.lure = frame:CreateTexture(nil, "OVERLAY")              -- your lure, in the middle of its band
    frame.lure:SetTexture(ns.media.spark)
    frame.lure:SetBlendMode("ADD")
    frame.lure:SetSize(12, 12)
    frame.glow = frame:CreateTexture(nil, "ARTWORK", nil, 2)      -- a ring round the lure, beating while the fish is by
    frame.glow:SetTexture(ns.media.ring)
    frame.glow:SetBlendMode("ADD")
    frame.glow:SetVertexColor(1, 0.84, 0.35, 0)
    frame.tip = frame:CreateTexture(nil, "OVERLAY")               -- a spark at the meter's end while it fills
    frame.tip:SetTexture(ns.media.spark)
    frame.tip:SetBlendMode("ADD")
    frame.tip:SetSize(10, 10)
    frame.motes = {}                                              -- adrift on the bar, by the water
    for i = 1, G.MOTES do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetBlendMode("ADD")
        t:Hide()
        frame.motes[i] = t
    end
    frame.track = frame:CreateTexture(nil, "BACKGROUND")         -- the meter: how curious the fish is
    frame.track:SetSize(G.W, 3)
    frame.track:SetPoint("TOP", frame, "TOP", 0, G.UNDER)
    frame.track:SetColorTexture(0.03, 0.05, 0.09, 0.85)
    frame.fill = frame:CreateTexture(nil, "ARTWORK")
    frame.fill:SetHeight(3)
    frame.fill:SetPoint("LEFT", frame.track, "LEFT", 0, 0)
    frame.fill:SetColorTexture(1, 0.82, 0.3, 1)
    -- its words: in a frame of their own at the HUD's text size, whatever size the cast bar is drawn at
    local words = CreateFrame("Frame", nil, frame)
    words:SetAllPoints(frame)
    frame.words = words
    frame.title = ns.FontString(words, 9, "LEFT")                -- what there is to do; later, catches in a row
    frame.title:SetPoint("TOPLEFT", frame.track, "BOTTOMLEFT", 0, -G.ROW)
    frame.title:SetTextColor(unpack(C.muted))
    frame.bonus = ns.FontString(words, 9, "RIGHT")               -- what it is worth
    frame.bonus:SetPoint("TOPRIGHT", frame.track, "BOTTOMRIGHT", 0, -G.ROW)
    frame.bonus:SetTextColor(unpack(C.cast))
    frame.text = ns.FontString(words, 9, "CENTER")               -- how it is played, for a moment
    frame.text:SetTextColor(unpack(C.muted))
    frame.foot = CreateFrame("Frame", nil, words)                -- the foot of its words: what comes next (the
    frame.foot:SetSize(10, 1)                                    -- buttons of your fishing) hangs under it
    frame.shade:SetPoint("BOTTOM", frame.foot, "BOTTOM", 0, -8)
    frame.parts = { frame.band, frame.fish, frame.lure, frame.glow, frame.tip, frame.track, frame.fill }
    G.Words(nil, nil)
    frame:Hide()
    G.frame = frame
end

local function KeyName(key)
    if ns.KeyText then return ns.KeyText(key) end                  -- (your controller's own icons: PadIcons.lua)
    local text = GetBindingText and GetBindingText(key) or key
    return (type(text) == "string" and text ~= "") and text or key
end

-- Along the line: 0 its start, 1 its end
local function Along(v) return PAD + v * (G.W - 2 * PAD) end

-- The button that starts it and puts it away: Y, or a shoulder button, whichever your fishing leaves free
function G.StartKey()
    local F = ns.Fishing
    local taken = {}
    for _, key in ipairs(F and F.Keys and F.Keys() or {}) do taken[key] = true end
    if F and F.BACK then taken[F.BACK] = true end
    if F and F.HOOK then taken[F.HOOK] = true end
    for _, key in ipairs(G.STARTS) do
        if not taken[key] then return key end
    end
    return G.STARTS[1]
end

-- Its words, laid out: one small line under the meter (left: what there is to do, or catches in a row; right:
-- what the next catch is worth) and one under that, each only when it has something to say. offer: only the one
-- line, where the meter would be. The foot comes right under the last of them.
function G.Words(left, right, under, offer)
    if not frame then return end
    local scale = frame:GetScale() or 1
    if type(scale) ~= "number" or scale <= 0 then scale = 1 end
    frame.words:SetScale(1 / scale)
    local _, size = frame.text:GetFont()
    local row = (type(size) == "number" and size or 9) + G.ROW
    local function Line(fs, text)
        if text and text ~= "" then
            fs:SetText(text)
            fs:Show()
            return true
        end
        fs:SetText("")
        fs:Hide()
        return false
    end
    local first = Line(frame.title, left)
    first = Line(frame.bonus, right) or first
    local depth = first and row or 0
    frame.text:SetWidth(G.W * scale)
    frame.text:ClearAllPoints()
    if offer then
        frame.text:SetPoint("TOP", frame, "TOP", 0, G.UNDER * scale)
        depth = -G.UNDER * scale - G.ROW                      -- (measured from the line itself, not the meter)
        frame.foot:ClearAllPoints()
        frame.foot:SetPoint("TOP", frame.text, "BOTTOM", 0, 0)
        Line(frame.text, under)
        frame.rows = 1
        return
    end
    frame.text:SetPoint("TOP", frame.track, "BOTTOM", 0, -G.ROW - depth)
    local second = Line(frame.text, under)
    if second then depth = depth + row end
    frame.foot:ClearAllPoints()
    frame.foot:SetPoint("TOP", frame.track, "BOTTOM", 0, -G.ROW - depth)
    frame.rows = (first and 1 or 0) + (second and 1 or 0)
end

-- While it is offered or put away only one line shows: how to start it (or bring it back)
local function Offer(self)
    for _, t in ipairs(frame.parts) do t:Hide() end
    for _, t in ipairs(frame.motes) do t:Hide() end
    local key = KeyName(G.StartKey())
    frame.text:SetTextColor(unpack(C.muted))
    G.Words(nil, nil, self.state == "away" and L["%s: back to the game"]:format(key)
        or L["%s: a game while the float is out"]:format(key), true)
end

-- What is adrift on the bar, by the water: { texture, size, r, g, b, alpha, dx, dy (a second), life }
local MOTE = {
    foam = { "spark", 9, 1, 1, 1, 0.5, 26, 0, 2.6 },                -- crests, carried along by the swell
    bubble = { "ring", 5, 0.7, 1, 0.6, 0.55, 0, 9, 1.6 },           -- rising out of the mud
    snow = { "spark", 5, 1, 1, 1, 0.6, -5, -10, 2.2 },              -- drifting down onto the water
    ripple = { "ring", 6, 0.8, 0.92, 1, 0.45, 0, 0, 1.8 },          -- a ring widening where something stirred
}

local function Motes(self, dt, water, calm)
    local style = MOTE[water.mote]
    self.drift = self.drift or {}
    if calm or not style then
        for _, t in ipairs(frame.motes) do t:Hide() end
        return
    end
    self.nextMote = (self.nextMote or 0) - dt
    for i, t in ipairs(frame.motes) do
        local m = self.drift[i]
        if not m and self.nextMote <= 0 then
            self.nextMote = style[9] / G.MOTES * (0.6 + 0.8 * Random())
            m = { x = PAD + Random() * (G.W - 2 * PAD), y = water.mote == "snow" and 14 or (Random() * 4 - 2), age = 0 }
            if water.mote == "ripple" and Random() < 0.5 then m.x = PAD + self.s * (G.W - 2 * PAD) end   -- (the fish stirs)
            self.drift[i] = m
            t:SetTexture(ns.media[style[1]])
        end
        if m then
            m.age = m.age + dt
            local p = m.age / style[9]
            if p >= 1 then
                self.drift[i] = nil
                t:Hide()
            else
                local dx = style[7] * (water.swell and math.sin((self.clock or 0) * 0.9) or 1)
                m.x, m.y = m.x + dx * dt, m.y + style[8] * dt
                local size = style[2] * (water.mote == "ripple" and (1 + 2.2 * p) or 1)
                t:SetSize(size, size)
                t:SetVertexColor(style[3], style[4], style[5], style[6] * math.sin(p * math.pi))
                t:ClearAllPoints()
                t:SetPoint("CENTER", frame, "TOPLEFT", ns.Clamp(m.x, 0, G.W), m.y)
                t:Show()
            end
        else
            t:Hide()
        end
    end
end

function G:Draw(now, dt)
    if self.state ~= "playing" then return Offer(self) end
    for _, t in ipairs(frame.parts) do t:Show() end
    dt = dt or 0
    local calm = ns.Calm()
    local _, water = G.Water()
    local left = G.Left(now)
    local bold = left and (1 - left) or 0
    local fx = Along(self.s)
    local heading = self.goal >= self.s                    -- (which way the fish is swimming just now)
    if (self.sv or 0) ~= 0 then heading = self.sv > 0 end
    -- the fish's shadow: larger and darker the bolder it is, weaving a little as it swims
    local rig = Rig()
    local big = (water.small and 18 or 22) + 6 * bold
    frame.fish:SetSize(big * (calm and 1 or (1 + 0.06 * math.sin(now * 9))), big)
    frame.fish:ClearAllPoints()
    frame.fish:SetPoint("CENTER", frame, "TOPLEFT", fx, calm and 0 or math.sin(now * 3) * 1.5)
    frame.fish:SetVertexColor(water.shadow[1], water.shadow[2], water.shadow[3], 0.7 + 0.25 * bold)
    if heading then frame.fish:SetTexCoord(0, 1, 0, 1) else frame.fish:SetTexCoord(1, 0, 0, 1) end
    local near = math.abs(self.y - self.s) < G.NEAR * rig.reach
    self.near = near
    -- the band warms to gold while the fish is in it and cools again (it does not flick), and beats in the
    -- line's last seconds
    self.warm = ns.Clamp((self.warm or 0) + (near and 1 or -1) * (calm and 1 or dt * 5), 0, 1)
    local w = self.warm
    local cast = ns.FishLog.cast
    local last = cast and cast.ends and cast.ends - now < G.LAST and not calm
    local beat = last and (0.5 + 0.5 * math.sin(now * 9)) or 0
    local x = Along(self.y)
    local tint = water.tint
    frame.band:ClearAllPoints()
    frame.band:SetPoint("CENTER", frame, "TOPLEFT", x, 0)
    frame.band:SetWidth(2 * G.NEAR * rig.reach * (G.W - 2 * PAD))       -- (the lure in use reaches this far)
    frame.band:SetHeight(G.BAND + 4 * w + 3 * beat)
    frame.band:SetVertexColor(tint[1] + (1 - tint[1]) * w, tint[2] + (0.84 - tint[2]) * w, tint[3] + (0.35 - tint[3]) * w,
        0.22 + 0.33 * w + 0.12 * beat)
    -- the lure: stretched a little by its own speed, with a ring that beats while the fish is by
    local stretch = calm and 0 or math.min(6, math.abs(self.v or 0) * 7)
    frame.lure:SetSize(12 + stretch, 12 - stretch * 0.3)
    frame.lure:ClearAllPoints()
    frame.lure:SetPoint("CENTER", frame, "TOPLEFT", x, 0)
    local ring = 16 + (calm and 0 or 5 * (0.5 + 0.5 * math.sin(now * 6)))
    frame.glow:SetSize(ring, ring)
    frame.glow:ClearAllPoints()
    frame.glow:SetPoint("CENTER", frame, "TOPLEFT", x, 0)
    frame.glow:SetVertexColor(1, 0.84, 0.35, 0.7 * w)
    Motes(self, dt, water, calm)
    -- the meter, with a spark at its end while it fills
    frame.fill:SetWidth(math.max(0.01, G.W * self.m))
    frame.tip:ClearAllPoints()
    frame.tip:SetPoint("CENTER", frame.track, "LEFT", G.W * self.m, 0)
    frame.tip:SetAlpha((near and self.m < 1 and self.m > 0) and (calm and 0.8 or (0.6 + 0.4 * math.sin(now * 14))) or 0)
    -- its words: how it is played for a few seconds (again when its trigger changes), then only what counts
    local key = G.Key()
    if self.introKey ~= key then self.introKey, self.intro = key, G.INTRO end
    self.intro = math.max(0, (self.intro or 0) - dt)
    local worth = math.floor(self.m * G.Bonus() * 100 + 0.5)
    local right = worth >= 1 and L["Next catch +%d%%"]:format(worth) or nil
    local left = self.streak > 1 and L["%d in a row"]:format(self.streak) or nil
    local under
    if self.saidUntil and now < self.saidUntil then
        under = self.said
        frame.text:SetTextColor(unpack(C.cast))
    elseif self.intro > 0 then
        left = left or L["Keep your lure beside the fish"]
        under = L["Hold %s: the lure runs along the line"]:format(KeyName(key)) .. "   "
            .. L["%s: put it away"]:format(KeyName(G.StartKey()))
        frame.text:SetTextColor(unpack(C.muted))
    end
    G.Words(left, right, under)
end

-- The water moves on: only while your line is out
function G:Step(dt)
    local held = G.Held()
    self.held = held
    local rig = Rig()
    local cast = ns.FishLog.cast
    if cast ~= self.castOf then self.castOf, self.out, self.beside = cast, 0, 0 end    -- (a fresh line)
    local _, water = G.Water()
    local left = G.Left()
    local bold = left and (1 - left) or 0
    self.clock = (self.clock or 0) + dt
    -- the sea's swell: a slow current, the same for lure and fish
    local swell = (water.swell and not ns.Calm()) and water.swell * 0.25 * math.sin(self.clock * 0.9) or 0
    -- your lure has weight: held, it gathers speed; let go, it runs on, slows, and only then drifts back
    local v = self.v or 0
    if held then
        v = math.min(G.SINK, v + G.PULL * rig.pull * dt)
    else
        v = math.max(-G.RISE, v - G.SLACK * (v > 0 and water.slide * rig.slack or 1) * dt)
    end
    local y = self.y + (v + swell) * dt
    if y <= 0 then                                          -- the near end: a small bounce, then it lies there
        y = 0
        v = (not held and -v > G.SETTLE) and -v * G.BOUNCE or math.max(v, 0)
    elseif y >= 1 then
        y, v = 1, math.min(v, 0)
    end
    self.y, self.v = y, v
    -- the fish changes its mind now and then (a swamp's lies still when it gets there, until its time is up)
    self.turn = self.turn - dt
    local there = math.abs(self.s - self.goal) < 0.02
    if self.turn <= 0 or (there and not water.dart) then
        self.goal = 0.1 + 0.8 * Random()
        self.turn = (1.2 + 1.4 * Random()) * water.wait * rig.wait
    end
    -- quick on a fresh line, tired as it runs out; quicker for every catch in a row
    local speed = math.min(G.FASTEST, G.SWIM + G.QUICKER * self.streak) * water.swim * rig.swim * (water.dart or 1)
        * (left and (1 + G.TIRES * (2 * left - 1)) or 1)
    local d = self.goal - self.s
    local want = math.abs(d) < 0.005 and 0 or (d > 0 and speed or -speed)
    local sv = self.sv or 0
    sv = sv + ns.Clamp(want - sv, -G.EASE * dt, G.EASE * dt)
    if d * sv > 0 and math.abs(d) < math.abs(sv) * dt then sv = d / dt end      -- (it stops there, not past it)
    self.sv = sv
    self.s = ns.Clamp(self.s + (sv + swell) * dt, 0.04, 0.96)
    local near = math.abs(self.y - self.s) < G.NEAR * rig.reach
    self.m = ns.Clamp(self.m + (near and G.FILL * rig.fill * (1 + G.BOLD * bold) or -G.DRAIN) * dt, 0, 1)
    self.out = (self.out or 0) + dt                         -- (for the catch's Fight stars)
    if near then self.beside = (self.beside or 0) + dt end
end

function G:Refresh() end

-- Only while you are fishing: your line is out (the game, or the line that offers it), or it just came in and
-- there is something to say about it
function G:Want()
    if not (self.active and self.state ~= "off" and not ns.arranging and not InCombatLockdown()
            and ns.Fishing.HasPole()) then
        return false
    end
    if ns.FishLog.cast ~= nil then return true end
    return self.state == "playing" and self.saidUntil ~= nil and GetTime() < self.saidUntil
end

-- Offered with a pole in your hands, off without one (and offered afresh the next time)
function G:Follow()
    local pole = self.active and ns.Fishing.HasPole() and not ns.Fishing.paused    -- (off: its button goes too)
    if not pole then
        self.state = "off"
    elseif self.state == "off" then
        self.state = "offered"
    end
end

-- The one button: bound while it is offered, played or put away, never in a fight or in Edit Mode. With the game
-- off it is still bound while you hold a pole, for the journal (unless that is off too).
local starts = {}
local function StartKeys(key)
    if not starts[key] then starts[key] = ns.PadKeys("FishStart", { key }, function() G:Press() end) end
    return starts[key]
end
G.bound = nil

-- Does the button open the journal between casts? (the Field Guide's Fish page; while the guide is open the
-- button is the guide's own, as all its buttons are)
function G:Opens()
    local guide = ns.GuideWindow and ns.GuideWindow.frame
    return self.book and ns.db.fishJournalKey and ns.FishJournal ~= nil
        and ns.Fishing.HasPole() and not ns.Fishing.paused and not (guide and guide:IsShown()) and true or false
end

function G:Bind()
    local want = nil
    if not InCombatLockdown() and not ns.arranging
            and ((self.active and self.state ~= "off") or self:Opens()) then
        want = G.StartKey()
    end
    if want == self.bound then return end
    if self.bound then StartKeys(self.bound):Set(false) end
    if want then StartKeys(want):Set(true) end
    self.bound = want
end

local driver = CreateFrame("Frame")
local since = 1
driver:SetScript("OnUpdate", ns.Protect(function(_, dt)
    if not (G.active or G.book) then return end
    since = since + dt
    if since >= 0.25 then
        since = 0
        G.rigKey, G.rig = G.Lure()                              -- (the lure in use)
        G:Follow()
        G:Bind()
        local want = G:Want()
        if want and not frame then Build() end
        if frame and want ~= frame:IsShown() then
            if want then
                G.Place()
                if ns.db.textShade ~= false then frame.shade:Show() else frame.shade:Hide() end
                frame:Show()
            else
                frame:Hide()
            end
        end
        if frame and want then
            local where, _, scaled = G.Spot()
            if where ~= G.where or (scaled and scaled:GetScale() or 1) ~= G.scale then G.Place() end
        end
    end
    if not (frame and frame:IsShown()) then return end
    if ns.FishLog.cast ~= nil and G.state == "playing" then G:Step(math.min(dt, 0.1)) end   -- the water moves
    G:Draw(GetTime(), math.min(dt, 0.1))
end))

-- The button, pressed. While your line is out it is the game's. Between casts it opens the Field Guide at its
-- Fish page (your catches, lures and guild board): the float is what the game is played on, so nothing of it is
-- lost.
function G:Press()
    local out = ns.FishLog.cast ~= nil and self.active and self.state ~= "off"
    local guide = ns.GuideWindow and ns.GuideWindow.frame
    if guide and guide:IsShown() then return false end       -- (the guide is open: the button is the guide's own)
    if not out and self:Opens() then return ns.FishJournal:Toggle() end
    return self:Toggle()
end

-- The game itself: offered or put away -> played; played -> put away
function G:Toggle()
    if self.state == "playing" then
        self.state = "away"
    elseif self.state == "offered" or self.state == "away" then
        self.state = "playing"
        self.intro, self.introKey = G.INTRO, G.Key()            -- (how it is played, for a moment)
    else
        return false
    end
    since = 1                                                -- (shown or hidden at once)
    ns.Note("fish game: %s", self.state)
    return true
end

local function Command()
    if not G.active and ns.db.fishGame and ns.ShouldRun() and not ns.IsGamepadUI() then
        ns.Say(L["The fishing game is played with a controller, in the Gamepad UI."])
    elseif not G.active then
        ns.Say(L["The fishing game is off: /cchud fishgame on"])
    elseif G.state == "off" then
        ns.Say(L["The fishing game is played with a fishing pole in your hands."])
    else
        G:Toggle()
    end
end
ns.RegisterCommand("fishplay", Command, "/cchud fishplay",
    "with a fishing pole in your hands: start the fishing game, or put it away and bring it back")

function G:Apply(run)
    OfferOnce()                                               -- (the settings are read by now)
    -- (played on a controller's trigger and buttons: with mouse and keyboard it is not offered)
    self.active = run and ns.db.fishGame and ns.db.fishJournal and ns.IsGamepadUI() and true or false
    self.book = run and ns.db.fishJournal and ns.IsGamepadUI() and true or false    -- (its button, for the journal)
    self.rig = nil
    if not self.active then
        self.m, self.streak, self.state = 0, 0, "off"
        if frame then frame:Hide() end
    end
    self:Bind()
    since = 1
end

function G.Describe()
    local left = G.Left()
    local yours = {}
    for _, key in ipairs(G.LURES) do
        if G.Unlocked(key) then yours[#yours + 1] = key end
    end
    return ("on %s, %s, button %s (opens the journal between casts: %s), shown %s (%s), trigger %s (held %s), lure %.2f at speed %.2f, meter %.2f, in a row %d, "
        .. "water %s, line left %s; lure in use %s, yours %s; this line played %.1f s, beside the fish %.1f s"):format(
        tostring(G.active), G.state, tostring(G.bound), tostring(G:Opens()), tostring(frame and frame:IsShown() or false),
        tostring(G.where), G.Key(), tostring(G.Held()), G.y, G.v or 0, G.m, G.streak, (G.Water()),
        left and ("%.2f"):format(left) or "not said", (G.Lure()), table.concat(yours, " "), G.out or 0, G.beside or 0)
end

ns.RegisterModule("fishgame", G)

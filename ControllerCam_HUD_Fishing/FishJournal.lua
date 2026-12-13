-- ControllerCam HUD: the fish journal (the Field Guide's Fish page).
-- The journal has no window of its own: it is the Fish page of the Field Guide (GuideWindow.lua draws it, as it
-- draws every page), and this file says what that page lists. /cchud journal, its key binding, or, with a fishing
-- pole in your hands and no line out, the fishing game's button (Y: FishGame.lua) open the Field Guide there, at
-- your latest catch. X goes round what the page shows:
--   * Every fish: every fish the guide knows, landed or not: where it is found, what it pays, and for the ones
--     you have landed how many, your heaviest, its best stars (Size, Fight, Condition, Markings: FishLog.lua)
--     and what you have learned of it. A fish's first lines come with the first catch; two stars in a quality
--     open that quality's lines (where it lives, how it is caught, how it is cooked, what people say), and a line
--     still closed says how it is opened.
--   * Your catches: only what you have landed, fish first, then whatever else came up on the line.
--   * Waters: every place you have fished: how many, which kinds, and a few lines about the place.
--   * Tackle: the lures of the fishing game: what each changes, how it is earned, and A puts one to use. Under
--     them, how a catch earns its stars.
--   * Guild board: your guild's fishing board (FishShare.lua): this week's, then each water's. On unless you
--     leave it; left, A joins again, and the page says what joining sends.
-- A does what the chosen row is for: a fish goes on your farm list, a lure is put to use, the board is joined.
-- With the Field Guide switched off there is nowhere to show it: the command says so, and why.
-- The book itself is kept by FishLog.lua; the lines about fish and waters are in FishLore.lua.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local W = {}
ns.FishJournal = W

W.PAGE = "fishing"                        -- the Field Guide's page this is
W.EVERY, W.LANDED, W.WATERS, W.TACKLE, W.GUILD = 1, 2, 3, 4, 5
W.VIEWS = { L["Every fish"], L["Your catches"], L["Waters"], L["Tackle"], L["Guild board"] }

-- The Field Guide's own colours for a heading and for a quiet line (a book's ink, or the dark page's)
local function Gold() local GW = ns.GuideWindow return (GW and GW.ink and GW.ink.gold) or "|cffffd24d" end
local function Grey() return (ns.Guide and ns.Guide.Grey and ns.Guide.Grey()) or "|cff9aa3b5" end

local function Icon(id, icon)
    if icon then return icon end
    if id and C_Item and C_Item.GetItemIconByID then
        local ok, found = pcall(C_Item.GetItemIconByID, id)
        if ok and (type(found) == "number" or type(found) == "string") then return found end
    end
    return ns.media.bobber
end

-- A kind's best stars, all four in a line; and how many it has of the twelve
local function StarLine(e)
    local J, out = ns.FishLog, {}
    for _, k in ipairs(J.QUALITIES) do out[#out + 1] = J.QualityName(k) .. " " .. J.Stars(e.q and e.q[k] or 0) end
    return table.concat(out, "    ")
end
local function StarCount(e)
    local n = 0
    for _, k in ipairs(ns.FishLog.QUALITIES) do n = n + (e.q and e.q[k] or 0) end
    return n
end
W.StarCount = StarCount

local function Price(id)
    local M = ns.Market
    return M and M.Auction and M.Auction(id) or nil
end

-- A kind's stars so far, of the twelve
local function StarWords(e)
    local J = ns.FishLog
    return ("|T%s:0|t %d / %d"):format(J.STAR, StarCount(e), #J.QUALITIES * J.FULL)
end

-- A catch's second line: how many, your heaviest, its stars; by price, what it sells for
local function CatchSub(row, byPrice)
    local J, e = ns.FishLog, row.e
    local sub = e.best and ("x%d     %s"):format(e.n, J.Pounds(e.best)) or ("x%d"):format(e.n)
    if e.fish then sub = sub .. "     " .. StarWords(e) end
    if byPrice and row.price and ns.Guide then sub = sub .. "     " .. ns.Guide.Coin(row.price) end
    return sub
end

-- A fish's second line among every fish: what it sells for and the skill it takes, as the guide's other pages
-- say them (red: beyond your skill), and its stars once you have landed one
local function FishSub(row)
    local G, GW = ns.Guide, ns.GuideWindow
    local sub = row.price and G.Coin(row.price) or L["no price yet"]
    if row.need then
        local need = ("%s %d"):format(G.KindName("fishing"), row.need)
        local red = row.out and GW and GW.ink and GW.ink.red
        sub = sub .. "     " .. (red and (red .. need .. "|r") or need)
    end
    if row.e and row.e.fish then sub = sub .. "     " .. StarWords(row.e) end
    return sub
end

local function ByPrice(a, b)
    if (a.price or -1) ~= (b.price or -1) then return (a.price or -1) > (b.price or -1) end
    if a.name ~= b.name then return a.name < b.name end
    return a.id < b.id
end

---------------------------------------------------------------------------
-- What the page lists
---------------------------------------------------------------------------
-- Every kind landed: fish first, then the rest, each by name (or the dearest first)
function W.Fish(byPrice)
    local out = {}
    for id, e in pairs(ns.FishLog.Log().fish) do
        out[#out + 1] = { id = id, e = e, name = e.name or ("item:" .. id), icon = Icon(id, e.icon), price = Price(id) }
    end
    table.sort(out, function(a, b)
        if byPrice then return ByPrice(a, b) end
        if a.e.fish ~= b.e.fish then return a.e.fish end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    for _, row in ipairs(out) do row.sub = CatchSub(row, byPrice) end
    return out
end

-- Every fish the guide knows (the ones beyond your skill greyed, as on its other pages), and any fish you landed
-- that it does not
function W.Every(byPrice)
    local G, log = ns.Guide, ns.FishLog.Log()
    local out, seen = {}, {}
    for _, item in ipairs(G and G.List and G.List("fishing", byPrice, 1) or {}) do
        local e = log.fish[item.id]
        seen[item.id] = true
        out[#out + 1] = { id = item.id, e = e, name = (e and e.name) or item.name, price = item.price, need = item.need,
                          out = item.out, icon = Icon(item.id, e and e.icon) }
    end
    for id, e in pairs(log.fish) do
        if e.fish and not seen[id] then
            out[#out + 1] = { id = id, e = e, name = e.name or ("item:" .. id), icon = Icon(id, e.icon), price = Price(id) }
        end
    end
    table.sort(out, function(a, b)
        if byPrice then return ByPrice(a, b) end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    for _, row in ipairs(out) do row.sub = FishSub(row) end
    return out
end

-- Every water fished, by name
function W.Waters()
    local out = {}
    for name, z in pairs(ns.FishLog.Log().zones) do
        local kinds = 0
        for _ in pairs(z.fish) do kinds = kinds + 1 end
        out[#out + 1] = { key = "water:" .. name, name = name, z = z, kinds = kinds, icon = ns.media.bobber,
                          sub = ("x%d"):format(z.n) }
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

-- The lures of the fishing game, in their order (none without the game's file)
function W.Tackle()
    local out, G = {}, ns.FishGame
    if not (G and G.LURES) then return out end
    local using = G.Lure()
    for _, key in ipairs(G.LURES) do
        local lure = G.LURE[key]
        local row = { key = "lure:" .. key, lureKey = key, lure = lure, name = lure.name, yours = G.Unlocked(key),
                      using = key == using, icon = Icon(lure.icon) }
        row.sub = (row.using and L["In use"]) or (row.yours and L["Yours"]) or L["Not yours yet"]
        out[#out + 1] = row
    end
    return out
end

-- Your guild's board: this week, the water you are at, then every water heard of (FishShare.lua)
function W.Board()
    local S = ns.FishShare
    if not S then return {} end
    S.Opened()                                             -- (what does the guild know? asked now and then)
    local out = S.Rows()
    for _, row in ipairs(out) do
        row.key = row.kind == "week" and "week" or ("map:" .. tostring(row.map))
        row.icon = ns.media.bobber
    end
    return out
end

-- The whole book in a line: how many landed, how many kinds, how many got away, and the heaviest
function W.Summary()
    local log = ns.FishLog.Log()
    local kinds, heavy, heaviest = 0, nil, nil
    for id, e in pairs(log.fish) do
        kinds = kinds + 1
        if e.best and (not heavy or e.best > heavy) then heavy, heaviest = e.best, e.name or ("item:" .. id) end
    end
    local text = L["%d landed, %d kinds, %d got away"]:format(log.total, kinds, log.away)
    if heavy then text = text .. "     " .. L["Heaviest: %s, %s"]:format(heaviest, ns.FishLog.Pounds(heavy)) end
    return text
end

-- How a catch earns its stars, under the lures: each in a line, with what helps
function W.Rules()
    return Gold() .. L["How a catch earns its stars"] .. "|r\n"
        .. L["Size is the weight against the usual for its kind. A curious fish weighs more, so keep the meter full."] .. "\n"
        .. L["Fight is how much of the line's time your lure stayed beside the fish."] .. "\n"
        .. L["Condition is your catches in a row with none getting away. Three in a row earn two stars, six earn three."] .. "\n"
        .. L["Markings are luck. A curious fish betters the odds."] .. "\n"
        .. Grey() .. L["Fight and Condition are earned in the fishing game. Without it a catch has one star in each."] .. "|r"
end

---------------------------------------------------------------------------
-- The chosen row's entry
---------------------------------------------------------------------------
-- Your guild's heaviest of this kind, at any water: a guildmate's, or that it is yours
local function GuildLine(id)
    local S = ns.FishShare
    if not (S and S.On()) then return nil end
    local r = S.Heaviest(id)
    if not r then return nil end
    local pounds = ns.FishLog.Pounds(r.w / 10)
    if S.IsMe(r.who) then
        local b = S.Leaders()[id]
        if b and #b.heavy > 1 then return L["Your guild's heaviest is yours: %s"]:format(pounds) end
        return nil
    end
    return L["Your guild's heaviest: %s, %s, at %s"]:format(pounds, r.who, S.WaterName(r.map))
end

local function FishEntry(row)
    local J, G, e = ns.FishLog, ns.Guide, row.e
    local facts = {}
    if e then
        facts[#facts + 1] = L["Landed: %d"]:format(e.n)
        if e.best then facts[#facts + 1] = L["Heaviest: %s, at %s"]:format(J.Pounds(e.best), e.bestAt or "?") end
        if e.firstAt then
            facts[#facts + 1] = L["First landed: %s"]:format(e.firstAt) .. (e.first and ("  (" .. e.first .. ")") or "")
        end
        facts[#facts + 1] = GuildLine(row.id)
        if e.fish then facts[#facts + 1] = StarLine(e) end
        if J.Mastered(e) then facts[#facts + 1] = Gold() .. L["You know this fish fully, with three stars in all four."] .. "|r" end
    else
        facts[#facts + 1] = Grey() .. L["Not landed yet"] .. "|r"
        facts[#facts + 1] = GuildLine(row.id)
    end
    local where, hearsay
    if G and G.Facts then
        for _, line in ipairs(G.Facts(row.id)) do facts[#facts + 1] = line end
        if G.Kind(row.id) == "fishing" then where, hearsay = G.WhereLines(row.id) end
    end
    local lore = ns.FishLore and ns.FishLore.Story(row.id, e, Gold(), Grey()) or nil
    if hearsay then
        local said = L["By repute means what gatherers say of the old world. What you gather yourself replaces it."]
        lore = lore and (lore .. "\n\n" .. said) or said
    end
    local has = where and #where > 0
    return { name = row.name, icon = row.icon, facts = table.concat(facts, "\n"),
             where = has and table.concat(where, "\n") or nil, head = has and L["Where"] or nil, lore = lore }
end

local function WaterEntry(row)
    local z, log = row.z, ns.FishLog.Log()
    local facts = { L["Landed here: %d"]:format(z.n), L["Kinds found here: %d"]:format(row.kinds) }
    local names = {}
    for id in pairs(z.fish) do names[#names + 1] = (log.fish[id] and log.fish[id].name) or ("item:" .. id) end
    table.sort(names)
    while #names > 8 do table.remove(names) end
    if #names > 0 then facts[#facts + 1] = table.concat(names, ", ") end
    local S = ns.FishShare
    facts[#facts + 1] = z.map and S and S.StandingWords and S.StandingWords(z.map) or nil
    return { name = row.name, icon = row.icon, facts = table.concat(facts, "\n"),
             lore = z.map and ns.FishLore and ns.FishLore.waters[z.map] or nil }
end

local function LureEntry(row)
    local G, lure = ns.FishGame, row.lure
    local state
    if row.using then state = Gold() .. L["In use"] .. "|r"
    elseif row.yours then
        state = ns.ByInput(L["Yours. Press %s to use it."]:format(ns.KeyText and ns.KeyText("PAD1") or "A"),
            L["Yours. Click %s to use it."]:format(L["Use this lure"]))
    else state = Grey() .. (G.Earned(row.lureKey) or "") .. "|r" end
    if not ns.db.fishGame then
        state = state .. "\n" .. Grey() .. L["The lures are for the fishing game, which is off (/cchud fishgame on)."] .. "|r"
    end
    return { name = lure.name, icon = row.icon, facts = lure.does .. "\n" .. state, lore = W.Rules() }
end

local function BoardEntry(row)
    local icon, name, facts, lines = ns.FishShare.Detail(row, Gold(), Grey())
    return { name = name, icon = icon, facts = facts, lore = (lines and lines ~= "") and lines or nil }
end

---------------------------------------------------------------------------
-- The page, as the Field Guide asks for it (GuideWindow.lua: a page's source)
---------------------------------------------------------------------------
local S = { filters = W.VIEWS, orders = { L["By name"], L["By price"] } }
W.Source = S

-- Only the lists of fish have two orders; the others keep their own
function S.Ordered(filter) return filter == W.EVERY or filter == W.LANDED end

function S.List(byPrice, filter)
    if filter == W.WATERS then return W.Waters() end
    if filter == W.TACKLE then return W.Tackle() end
    if filter == W.GUILD then return W.Board() end
    if filter == W.LANDED then return W.Fish(byPrice) end
    return W.Every(byPrice)
end

-- Where a view opens: Tackle at the lure in use
function S.Start(filter)
    if filter ~= W.TACKLE then return 1 end
    for i, row in ipairs(W.Tackle()) do
        if row.using then return i end
    end
    return 1
end

function S.Detail(row)
    if row.lure then return LureEntry(row) end
    if row.z then return WaterEntry(row) end
    if row.kind then return BoardEntry(row) end
    return FishEntry(row)
end

function S.Summary(list, filter)
    local parts = { Gold() .. (W.VIEWS[filter] or "") .. "|r" }
    local G = ns.Guide
    if filter == W.EVERY then
        local landed = 0
        for _, row in ipairs(list) do if row.e then landed = landed + 1 end end
        local my = G and G.MySkill and G.MySkill("fishing")
        if my then parts[#parts + 1] = ("%s %d"):format(G.KindName("fishing"), my) end
        parts[#parts + 1] = L["%d of %d kinds landed"]:format(landed, #list)
    elseif filter == W.LANDED then
        parts[#parts + 1] = W.Summary()
    elseif filter == W.WATERS then
        parts[#parts + 1] = L["Waters fished: %d"]:format(#list)
    elseif filter == W.TACKLE then
        for _, row in ipairs(list) do
            if row.using then parts[#parts + 1] = L["Lure in use: %s"]:format(row.name) end
        end
    elseif filter == W.GUILD and ns.FishShare then
        local _, map = ns.FishLog.Where()
        parts[#parts + 1] = map and ns.FishShare.StandingWords(map) or nil
    end
    return table.concat(parts, "     ")
end

function S.Empty(filter)
    if filter == W.TACKLE then return L["The lures are for the fishing game, which is off (/cchud fishgame on)."] end
    return L["Nothing landed yet. Take a pole to the water."]
end

-- What A does with the chosen row, in a word or two (nothing: A has no use there)
function S.Verb(row)
    if row.lure then return row.yours and not row.using and L["Use this lure"] or nil end
    if row.kind then return ns.FishShare.CanJoin() and L["Join your guild's board"] or nil end
    if row.z then return nil end
    return L["Farm list"]
end

function S.Activate(row, GW)
    if row.lure then
        if not (row.yours and not row.using and ns.FishGame and ns.FishGame.Choose(row.lureKey)) then return false end
        ns.Note("fish journal: the lure in use is %s", row.lureKey)
        GW:Refresh()
        return true
    elseif row.kind then
        if not ns.FishShare.CanJoin() then return false end
        ns.FishShare.Join(true)
        ns.Note("fish journal: joined the guild's fishing board")
        return true
    elseif row.z then
        return false
    end
    GW:Farm()
    return true
end

---------------------------------------------------------------------------
-- The way in
---------------------------------------------------------------------------
-- The Field Guide's window, while the Field Guide is on
function W.Guide()
    local GW = ns.GuideWindow
    if GW and GW.Show and ns.Guide and ns.Guide.active and ns.db.fieldGuide ~= false then return GW end
    return nil
end

-- Is the Field Guide open at the Fish page?
function W:Shown()
    local GW = ns.GuideWindow
    return GW and GW.frame and GW.frame:IsShown() and GW.page == W.PAGE and true or false
end

-- The view shown now (nil: the page is not open)
function W:View()
    return self:Shown() and ns.GuideWindow.filter or nil
end

-- Open the Field Guide at the Fish page: your catches, at the latest one of this session (or a view and a row asked for)
function W:Open(view, key)
    local GW = W.Guide()
    if not GW then
        ns.Say(L["Your catches, your lures and your guild's board are on the Field Guide's Fish page. The Field Guide is off: switch it on in the HUD's options to see them."])
        return false
    end
    local latest = ns.FishLog.feed and ns.FishLog.feed[1]
    GW:Show(W.PAGE, key or (not view and latest and latest.id) or nil, view or W.LANDED)
    ns.db.fishGuideSeen = true
    return true
end

function W:Close()
    if self:Shown() then ns.GuideWindow:Close() end
end

function W:Toggle()
    if self:Shown() then self:Close(); return false end
    return self:Open()
end

-- Something it shows has changed (a catch, a guildmate's, a lure earned)
function W:Refresh()
    if self:Shown() then ns.GuideWindow:Refresh() end
end

ns.RegisterSaved("fishGuideSeen", function(old) return old and true or false end)

function ControllerCamHUD_FishJournal() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_FISHJOURNAL = L["Field Guide: Fish page"]
ns.RegisterCommand("journal", function() W:Toggle() end, "/cchud journal",
    "open or close the Field Guide at its Fish page: every kind you have landed, your heaviest of each and its best stars, what you have learned of it, the waters you have fished, the lures of the fishing game and your guild's board")

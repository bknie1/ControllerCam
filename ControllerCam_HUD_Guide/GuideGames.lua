-- ControllerCam HUD: the Field Guide's Games page (ns.GuidePages.games): the games the HUD plays, your scores in
-- each, and the players around you whose HUD yours has heard. Until the games have a better home, this is the way
-- in with the controller: A on a game opens it (the card duel, poker, Blackjack); A on a player asks their HUD to
-- answer, and the answer shows in chat; A on "Ask who is around" asks every HUD that can hear you (your group,
-- your guild, players near you). X shows everything, the games, or the players.
-- The scores are read from what is saved (the card duel's record and collection, your Blackjack chips, your flight
-- game runs and your guildmates', the guild's fishing records), so they show even with that game's module off.
-- The players: every HUD heard this session (Comm.peers: its version, the games it plays, how and when it was last
-- heard; one not heard for Comm.HEARD seconds is greyed), and the members of your group whose HUD has not been
-- heard. A HUD is heard when it says hello (as it joins your group, or logs in while you are on), when it answers
-- a ping, or when it sends a game's message. The page is drawn again every G.LIVE seconds while it is open.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local S = ns.GuidePages

local G = {}
ns.GuideGames = G

G.LIVE = 2                  -- seconds between redraws while the page is open
G.RECENT = 5                -- card duel matches told on its entry
G.TOP = 3                   -- runs and records told on an entry
G.ICON = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Stack_01"   -- the page's tab
G.PLAYER_ICON = "Interface\\Icons\\INV_Misc_GroupNeedMore"
G.ASK_ICON = "Interface\\Icons\\INV_Misc_Spyglass_03"

-- The games, in the order they are listed: their command (A opens it), icon, and the name other HUDs offer it by
G.GAMES = {
    { key = "duel", command = "duel", icon = "Interface\\Icons\\INV_Sword_04", name = L["Card duel"] },
    { key = "poker", command = "poker", icon = "Interface\\Icons\\INV_Misc_Coin_04", name = L["Poker"] },
    { key = "blackjack", command = "blackjack", icon = "Interface\\Icons\\INV_Misc_Coin_02", name = L["Blackjack"] },
    { key = "flight", icon = "Interface\\Icons\\Ability_Mount_Wyvern_01", name = L["Flight game"] },
    { key = "fish", icon = "Interface\\Icons\\INV_Misc_Fish_02", name = L["Guild fishing board"] },
}
G.BY_KEY = {}
for _, g in ipairs(G.GAMES) do G.BY_KEY[g.key] = g end

local CHANNELS = { PARTY = L["your party"], RAID = L["your raid"], GUILD = L["your guild"], WHISPER = L["a whisper"],
                   SAY = L["nearby"], YELL = L["nearby"] }

local function Muted(text)
    local Gd = ns.Guide
    return ((Gd and Gd.Grey and Gd.Grey()) or "|cff9aa3b5") .. text .. "|r"
end
local function Now() return GetTime and GetTime() or 0 end
local function Db(key) return ns.db and type(ns.db[key]) == "table" and ns.db[key] or nil end

-- How long ago, from the game's clock (what Comm keeps)
function G.Ago(at)
    local s = math.max(0, Now() - (tonumber(at) or 0))
    if s < 60 then return L["just now"] end
    if s < 3600 then return L["%d min ago"]:format(math.floor(s / 60)) end
    return L["%d h ago"]:format(math.floor(s / 3600))
end

function G.MultiplayerOn() return ns.db ~= nil and ns.db.comm ~= false and ns.Comm ~= nil end

---------------------------------------------------------------------------
-- Your scores
---------------------------------------------------------------------------
function G.DuelRecord()
    local won, lost, even, bot = 0, 0, 0, 0
    local log = Db("cardDuelLog") or {}
    for _, m in ipairs(log) do
        if m.result == "won" then won = won + 1 elseif m.result == "lost" then lost = lost + 1 else even = even + 1 end
        if m.bot then bot = bot + 1 end
    end
    return { played = #log, won = won, lost = lost, even = even, bot = bot, log = log }
end

function G.CardsEarned()
    local all = Db("cardCollection")
    local me = ns.Inventory and ns.Inventory.Me and ns.Inventory.Me()
    local mine = all and me and all[me]
    local n = 0
    for _ in pairs(type(mine) == "table" and type(mine.owned) == "table" and mine.owned or {}) do n = n + 1 end
    return n, ns.Duel and ns.Duel.CREATURE and #ns.Duel.CREATURE or nil
end

local function Sub(g)
    if g.key == "duel" then
        local r = G.DuelRecord()
        if r.played == 0 then return L["Not played yet"] end
        return L["Won %d, lost %d"]:format(r.won, r.lost)
    elseif g.key == "poker" then
        return L["Against NPC players, or your party"]
    elseif g.key == "blackjack" then
        local b = Db("blackjack")
        if not (b and tonumber(b.hands) and b.hands > 0) then return L["Not played yet"] end
        return L["Chips %d, hands won %d of %d"]:format(tonumber(b.chips) or 0, tonumber(b.won) or 0, b.hands)
    elseif g.key == "flight" then
        local best = (Db("flightGameBoard") or {})[1]
        if not best then return L["Not played yet"] end
        return L["Your best: %d rounds"]:format(tonumber(best.rounds) or 0)
    elseif g.key == "fish" then
        local share = Db("fishShare")
        local n = 0
        for _ in pairs(share and type(share.recs) == "table" and share.recs or {}) do n = n + 1 end
        return n > 0 and L["Records on the board: %d"]:format(n) or L["No records yet"]
    end
    return ""
end

-- Who in your pool plays this game
local function Players(key)
    local out = {}
    for name, p in pairs(ns.Comm and ns.Comm.peers or {}) do
        if type(p.games) == "table" and p.games[key] then out[#out + 1] = name end
    end
    table.sort(out)
    return out
end

local RESULTS = { won = L["Won"], lost = L["Lost"], even = L["Even"] }

local function GameFacts(g)
    local lines = {}
    if g.key == "duel" then
        local r = G.DuelRecord()
        local earned, of = G.CardsEarned()
        lines[#lines + 1] = r.played > 0 and L["Played %d: won %d, lost %d, even %d. Against the training dummy: %d."]:format(
            r.played, r.won, r.lost, r.even, r.bot) or L["Not played yet."]
        lines[#lines + 1] = of and L["Creature cards earned: %d of %d."]:format(earned, of)
            or L["Creature cards earned: %d."]:format(earned)
        for i = 1, math.min(G.RECENT, #r.log) do
            local m = r.log[i]
            lines[#lines + 1] = Muted(L["%s against %s, %d turns"]:format(RESULTS[m.result] or "?",
                m.bot and L["the training dummy"] or tostring(m.against or "?"), tonumber(m.turns) or 0))
        end
    elseif g.key == "poker" then
        lines[#lines + 1] = L["Texas Hold'em for chips, never gold: against 1 to 4 NPC players, or at your party's table."]
    elseif g.key == "blackjack" then
        local b = Db("blackjack")
        if b and tonumber(b.hands) and b.hands > 0 then
            lines[#lines + 1] = L["Chips %d (the most you held: %d). Hands won %d of %d."]:format(tonumber(b.chips) or 0,
                tonumber(b.most) or 0, tonumber(b.won) or 0, b.hands)
        else
            lines[#lines + 1] = L["Not played yet."]
        end
        lines[#lines + 1] = L["Against the goblin house, for chips, never gold."]
    elseif g.key == "flight" then
        local mine, theirs = Db("flightGameBoard") or {}, Db("flightGameGuild") or {}
        if #mine == 0 and #theirs == 0 then lines[#lines + 1] = L["No runs yet. The flight game plays on a flight."] end
        for i = 1, math.min(G.TOP, #mine) do
            lines[#lines + 1] = L["Yours: %d rounds, %s"]:format(tonumber(mine[i].rounds) or 0, mine[i].route or "?")
        end
        for i = 1, math.min(G.TOP, #theirs) do
            lines[#lines + 1] = Muted(L["%s: %d rounds, %s"]:format(theirs[i].name or "?", tonumber(theirs[i].rounds) or 0,
                theirs[i].route or "?"))
        end
    elseif g.key == "fish" then
        local share = Db("fishShare")
        local recs = {}
        for _, r in pairs(share and type(share.recs) == "table" and share.recs or {}) do
            if r.kind == "w" then recs[#recs + 1] = r end
        end
        table.sort(recs, function(a, b) return (a.w or 0) > (b.w or 0) end)
        if #recs == 0 then lines[#lines + 1] = L["No records yet. Your guildmates' best catches show here as they come in."] end
        for i = 1, math.min(G.TOP, #recs) do
            local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(recs[i].id)
            lines[#lines + 1] = L["%s: %s, %.1f lb"]:format(recs[i].who, type(name) == "string" and name or L["a fish"],
                (recs[i].w or 0) / 10)
        end
    end
    return table.concat(lines, "\n")
end

local LORE = {
    duel = L["A opens it. Practise against the training dummy, or open a table for your party. You earn creature cards by defeating creatures, as your Field Guide counts them."],
    poker = L["A opens it. Play against NPC players, or open a table for your party."],
    blackjack = L["A opens it. The house always deals."],
    flight = L["The flight game starts on a flight. Your guildmates' best runs come in as they fly."],
    fish = L["Your best catch of each kind goes to your guild, and theirs come to you. The Fish page has the rest."],
}

---------------------------------------------------------------------------
-- The players
---------------------------------------------------------------------------
-- The members of your group, by name
local function Group()
    local out = {}
    local raid = IsInRaid and IsInRaid()
    for i = 1, raid and 40 or 4 do
        local unit = (raid and "raid" or "party") .. i
        if UnitExists and UnitExists(unit) then
            local name = ns.Comm.Short(UnitName(unit))
            if name and not (ns.IsSecret and ns.IsSecret(name)) then out[name] = true end
        end
    end
    return out
end

local function GameNames(p)
    local out = {}
    for _, g in ipairs(G.GAMES) do
        if type(p.games) == "table" and p.games[g.key] then out[#out + 1] = g.name end
    end
    return out
end

local function PlayerRows()
    local out, M = {}, ns.Comm
    if not M then return out end
    local me = M.Short(UnitName and UnitName("player"))
    local group = Group()
    for name, p in pairs(M.peers) do
        if name ~= me then
            local fresh = M.Has(name) ~= nil
            out[#out + 1] = { key = "player:" .. name, kind = "player", who = name, peer = p, name = name,
                              icon = G.PLAYER_ICON, out = not fresh, seen = p.seen or 0,
                              sub = L["HUD %s, heard by %s %s"]:format(p.version or "?", CHANNELS[p.channel or ""] or "?",
                                  G.Ago(p.seen)) }
        end
    end
    table.sort(out, function(a, b)
        if a.out ~= b.out then return not a.out end
        if a.seen ~= b.seen then return a.seen > b.seen end
        return a.name < b.name
    end)
    for name in pairs(group) do
        if name ~= me and not M.peers[name] then
            out[#out + 1] = { key = "player:" .. name, kind = "player", who = name, name = name, icon = G.PLAYER_ICON,
                              out = true, sub = L["In your group: no HUD heard"] }
        end
    end
    return out
end

local function PlayerFacts(row)
    local p, M = row.peer, ns.Comm
    local lines = {}
    if not p then
        lines[1] = L["In your group. Their HUD has not been heard: they may not have it, or their messages do not reach you yet."]
        return table.concat(lines, "\n")
    end
    lines[#lines + 1] = L["Their HUD: version %s."]:format(p.version or "?")
    lines[#lines + 1] = L["Last heard %s, by %s."]:format(G.Ago(p.seen), CHANNELS[p.channel or ""] or "?")
    if M.InGroup(row.who) then lines[#lines + 1] = L["In your group."] end
    local games = GameNames(p)
    lines[#lines + 1] = #games > 0 and L["Plays: %s."]:format(table.concat(games, ", ")) or L["No games heard of yet."]
    if not M.Has(row.who) then lines[#lines + 1] = Muted(L["Not heard lately: they may have logged off."]) end
    return table.concat(lines, "\n")
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
S.games = {
    live = G.LIVE,
    filters = { L["everything"], L["games"], L["players"] },
    List = function(_, filter)
        local out = {}
        if filter ~= 3 then
            for _, g in ipairs(G.GAMES) do
                out[#out + 1] = { key = "game:" .. g.key, kind = "game", game = g, name = g.name, icon = g.icon, sub = Sub(g) }
            end
        end
        if filter ~= 2 then
            out[#out + 1] = { key = "ask", kind = "ask", name = L["Ask who is around"], icon = G.ASK_ICON,
                              sub = L["Every HUD in your group, your guild and near you is asked to answer"] }
            for _, row in ipairs(PlayerRows()) do out[#out + 1] = row end
        end
        return out
    end,
    Detail = function(row)
        if row.kind == "game" then
            local who = Players(row.game.key)
            return { name = row.name, icon = row.icon, facts = GameFacts(row.game), head = L["Players who play it"],
                     where = #who > 0 and table.concat(who, ", ") or Muted(L["None heard yet."]),
                     lore = LORE[row.game.key] }
        elseif row.kind == "ask" then
            return { name = row.name, icon = row.icon,
                     facts = L["A asks every HUD that can hear you to answer: your group, your guild, and players near you. Each answer shows in chat, and the player joins this list."],
                     lore = L["A HUD is also heard when it says hello: as its player joins your group, or logs in while you are on."] }
        end
        return { name = row.name, icon = row.icon, facts = PlayerFacts(row),
                 lore = row.peer and L["A asks their HUD to answer. The answer shows in chat, with how it came back."] or nil }
    end,
    Summary = function(list, filter, page)
        local M = ns.Comm
        local text
        if not G.MultiplayerOn() then
            text = L["Talking to other players' HUDs is off: switch it on in the options to see other players here."]
        else
            local heard, fresh = 0, 0
            local me = M.Short(UnitName and UnitName("player"))
            for name in pairs(M.peers) do
                if name ~= me then
                    heard = heard + 1
                    if M.Has(name) then fresh = fresh + 1 end
                end
            end
            text = L["Players with the HUD heard: %d (%d lately).  You are in %s."]:format(heard, fresh,
                M.GroupChannel() and (M.InGuild() and L["a group and a guild"] or L["a group"])
                    or (M.InGuild() and L["a guild"] or L["no group or guild"]))
        end
        if filter ~= 1 then text = text .. "     " .. L["Showing: %s"]:format(page.filters[filter]) end
        return text
    end,
    verb = function(row)
        if row.kind == "game" then return row.game.command and L["Play"] or nil end
        if row.kind == "ask" then return G.MultiplayerOn() and L["Ask"] or nil end
        return (row.peer and G.MultiplayerOn()) and L["Ping"] or nil
    end,
    Activate = function(row, W)
        if row.kind == "game" then
            local cmd = row.game.command
            if not cmd then return false end
            if W then W:Close() end                                  -- (the game's window in its place)
            if ns.commands[cmd] then
                ns.commands[cmd]("", cmd)
            elseif ns.ModuleForCommand and ns.ModuleForCommand(cmd) then
                ns.ModuleList.Off(ns.ModuleForCommand(cmd))         -- (its module is off: how to switch it on)
            end
            return true
        end
        if not G.MultiplayerOn() then return false end
        if row.kind == "ask" then ns.Comm.Ping() return true end
        if row.peer then ns.Comm.Ping(row.who, true) return true end
        return false
    end,
    empty = L["Nothing to show here."],
}

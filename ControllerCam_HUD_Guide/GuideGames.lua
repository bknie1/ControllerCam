-- ControllerCam HUD: the Field Guide's Social page (ns.GuidePages.games, its key from when it was named Games): the
-- games the HUD plays, your scores in each, and the players around you whose HUD yours has heard. Its list has two
-- parts, each a row that folds and opens what is under it (A, or a click): Games, with each game under it, and
-- MyPlace, with you and each player under it. The list is the first two steps and the entry beside it the third.
-- A on a game opens it (Tinderbox, poker, Blackjack, Liar's Dice). While the page is open, the HUD quietly asks
-- the HUDs that can hear you (your group, your guild, players near you) to say hello, every Comm.ASK_EVERY
-- seconds, and the player you look at when they have not been heard lately. Nothing of it shows in chat.
-- The scores are read from what is saved (Tinderbox's record and collection, your Blackjack and Liar's Dice chips, your flight
-- game runs and your guildmates', the guild's fishing records), so they show even with that game's module off.
-- The players: first your own, MyPlace (MyPlace.lua): what other HUDs are told of you, and A opens its choices
-- below it (share it or not, your favourite games, which of your characters are linked). Then every other HUD heard
-- this session (Comm.peers: its version, the games it plays, how and when it was last heard, and its profile, as
-- that HUD tells it; one not heard for Comm.HEARD seconds is greyed), and the members of your group whose HUD has
-- not been heard. A HUD is heard when it says hello (as it joins your group, or logs in while you are on), when it answers
-- one of those quiet asks, or when it sends a game's message. The page is drawn again every G.LIVE seconds while it is open.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local S = ns.GuidePages

local G = {}
ns.GuideGames = G

G.LIVE = 2                  -- seconds between redraws while the page is open
G.RECENT = 5                -- Tinderbox matches told on its entry
G.TOP = 3                   -- runs and records told on an entry
G.ICON = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Stack_01"   -- the page's tab
G.PLAYER_ICON = "Interface\\Icons\\INV_Misc_GroupNeedMore"
G.ASK_ICON = "Interface\\Icons\\INV_Misc_Spyglass_03"
G.MY_ICON = "Interface\\Icons\\INV_Misc_Note_02"
G.SHARE_ICON = "Interface\\Icons\\INV_Letter_15"
G.folded = {}               -- the parts folded this session ("games", "myplace"): both open when the game starts

-- The games, in the order they are listed: their command (A opens it), icon, and the name other HUDs offer it by
G.GAMES = {
    { key = "duel", command = "duel", icon = "Interface\\Icons\\INV_Sword_04", name = L["Tinderbox"] },
    { key = "poker", command = "squabble", icon = "Interface\\Icons\\INV_Misc_Coin_04", name = L["Five Card Squabble"] },
    { key = "blackjack", command = "twentytwo", icon = "Interface\\Icons\\INV_Misc_Coin_02", name = L["Goblin's Twenty-Two"] },
    { key = "dice", command = "bones", icon = "Interface\\AddOns\\ControllerCam_HUD_Cards\\Media\\die5", name = L["Fibber's Bones"] },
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

-- Inviting a player to your group, as the game's own invite does: not one already in it, and only while you have
-- no group or lead the one you have (the game says the rest in chat: offline, already in a group, and so on)
local function Call(f, ...) if type(f) ~= "function" then return false end local ok, r = pcall(f, ...) return ok and r end
function G.InviteCall() return (C_PartyInfo and C_PartyInfo.InviteUnit) or InviteUnit end
function G.CanInvite(who)
    if type(who) ~= "string" or not G.InviteCall() or not ns.Comm then return false end
    if ns.Comm.Same(who, ns.Comm.Me()) or ns.Comm.InGroup(who) then return false end
    if ns.Yes(Call(IsInGroup)) and not ns.Yes(Call(UnitIsGroupLeader, "player")) then return false end
    return true
end
function G.Invite(who)
    if not G.CanInvite(who) then return false end
    return (pcall(G.InviteCall(), ns.Comm.wire and ns.Comm.wire[who] or who))
end

---------------------------------------------------------------------------
-- Your scores
---------------------------------------------------------------------------
-- (MyPlace keeps the scores' reading: what you share is what you see here)
function G.DuelRecord() return ns.MyPlace.DuelRecord() end
function G.CardsEarned() return ns.MyPlace.CardsEarned() end

local function Sub(g)
    if g.key == "duel" then
        local r = G.DuelRecord()
        if r.played == 0 then return L["Not played yet"] end
        return L["Won %d, lost %d"]:format(r.won, r.lost)
    elseif g.key == "poker" then
        return L["Against NPC players, or friends"]
    elseif g.key == "blackjack" then
        local b = Db("blackjack")
        if not (b and tonumber(b.hands) and b.hands > 0) then return L["Not played yet"] end
        local debt = ns.MyPlace.HouseDebt(b)
        if debt > 0 then return L["Tokens %d, debt to the goblin %d"]:format(tonumber(b.chips) or 0, debt) end
        return L["Tokens %d, no debt to the goblin"]:format(tonumber(b.chips) or 0)
    elseif g.key == "dice" then
        local d = Db("liarsDice")
        if not (d and tonumber(d.games) and d.games > 0) then return L["Against goblins, or friends"] end
        return L["Tokens %d, games won %d of %d"]:format(tonumber(d.chips) or 0, tonumber(d.won) or 0, d.games)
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
        lines[#lines + 1] = r.played > 0 and L["Played %d: won %d, lost %d, even %d. Against the Target Dummy: %d."]:format(
            r.played, r.won, r.lost, r.even, r.bot) or L["Not played yet."]
        lines[#lines + 1] = of and L["Creature cards earned: %d of %d."]:format(earned, of)
            or L["Creature cards earned: %d."]:format(earned)
        for i = 1, math.min(G.RECENT, #r.log) do
            local m = r.log[i]
            lines[#lines + 1] = Muted(L["%s against %s, %d turns"]:format(RESULTS[m.result] or "?",
                m.bot and L["the Target Dummy"] or tostring(m.against or "?"), tonumber(m.turns) or 0))
                .. (m.wild and ns.Update.WildTag() or "")
        end
    elseif g.key == "poker" then
        lines[#lines + 1] = L["Five shared cards, for tokens, never gold: against 1 to 4 NPC players, or at a table with your party or guild."]
    elseif g.key == "blackjack" then
        local b = Db("blackjack")
        if b and tonumber(b.hands) and b.hands > 0 then
            local debt = ns.MyPlace.HouseDebt(b)
            if debt > 0 then
                lines[#lines + 1] = L["Tokens %d (the most you held: %d). Debt to the goblin: %d."]:format(
                    tonumber(b.chips) or 0, tonumber(b.most) or 0, debt)
                lines[#lines + 1] = Muted(L["Your faction pays the debt off while you stay away from the table: all of it in a month."])
            else
                lines[#lines + 1] = L["Tokens %d (the most you held: %d). No debt to the goblin."]:format(
                    tonumber(b.chips) or 0, tonumber(b.most) or 0)
            end
        else
            lines[#lines + 1] = L["Not played yet."]
        end
        if b and tonumber(b.matches) and b.matches > 0 then
            lines[#lines + 1] = L["Matches won: %d of %d."]:format(tonumber(b.matchesWon) or 0, b.matches)
        end
        lines[#lines + 1] = L["Against the goblin, for tokens, never gold: empty its purse to win the match. Alone, or at a table with your party or guild."]
        local Bj = ns.Blackjack                                         -- (its achievements, while the card games are on)
        if Bj and Bj.FEATS then
            local feats = b and type(b.feats) == "table" and b.feats or {}
            local n = 0
            for _, f in ipairs(Bj.FEATS) do if feats[f.key] then n = n + 1 end end
            lines[#lines + 1] = L["Achievements: %d of %d"]:format(n, #Bj.FEATS)
            for _, f in ipairs(Bj.FEATS) do
                local line = ("%s: %s"):format(f.name, f.says)
                lines[#lines + 1] = feats[f.key] and ("|cffffd24d" .. line .. "|r") or Muted(line)
            end
        end
    elseif g.key == "dice" then
        local d = Db("liarsDice")
        if d and tonumber(d.games) and d.games > 0 then
            lines[#lines + 1] = L["Tokens %d (the most you held: %d). Games won %d of %d."]:format(tonumber(d.chips) or 0,
                tonumber(d.most) or 0, tonumber(d.won) or 0, d.games)
        else
            lines[#lines + 1] = L["Not played yet."]
        end
        lines[#lines + 1] = L["Five bones under a cup each, ones wild, for tokens, never gold: against 1 to 4 goblins, or at a table with your party or guild."]
    elseif g.key == "flight" then
        local mine, theirs = Db("flightGameBoard") or {}, Db("flightGameGuild") or {}
        if #mine == 0 and #theirs == 0 then lines[#lines + 1] = L["No runs yet. Play the flight game on a flight."] end
        for i = 1, math.min(G.TOP, #mine) do
            lines[#lines + 1] = L["Yours: %d rounds, %s"]:format(tonumber(mine[i].rounds) or 0, mine[i].route or "?")
        end
        local raid = Db("flightGameBombing")                           -- (its bombing runs: your best)
        if type(raid) == "table" and tonumber(raid.score) then
            lines[#lines + 1] = L["Your best bombing run: %d gold, %d of %d wrecked."]:format(raid.score,
                tonumber(raid.wrecked) or 0, tonumber(raid.of) or 0)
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
    duel = L["Press A to open it. Play the Target Dummy, or open a table for your party or guild. You earn creature cards by defeating creatures, as your Field Guide counts them."],
    poker = L["Press A to open it. Play against NPC players, or open a table for your party or guild."],
    blackjack = L["Press A to open it. The goblin always deals, and plays to beat you. Take a lesson to learn to keep the tally."],
    dice = L["Press A to open it. Play against goblins, or open a table for your party or guild."],
    flight = L["Play the flight game on a flight. Your guildmates' best runs appear as they fly."],
    fish = L["Your best catch of each kind is sent to your guild, and theirs to you. The rest is on the Fish page."],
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
            local name = ns.Comm.UnitFull(unit)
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
    local me = M.Me()
    local group = Group()
    for name, p in pairs(M.peers) do
        if name ~= me then
            local fresh = M.Has(name) ~= nil
            local sub = L["HUD %s, heard by %s %s"]:format(p.version or "?", CHANNELS[p.channel or ""] or "?", G.Ago(p.seen))
                .. (ns.Update.Wild(p.version) and ns.Update.WildTag() or "")
            out[#out + 1] = { key = "player:" .. name, kind = "player", who = name, peer = p, name = name,
                              icon = G.PLAYER_ICON, out = not fresh, seen = p.seen or 0, sub = sub }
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

-- A profile's lines: favourite games, high scores, linked characters (yours, or as another HUD tells it)
local function ProfileLines(p, lines, mine)
    local fav = {}
    for _, key in ipairs(p.fav or {}) do
        local g = G.BY_KEY[key]
        if g then fav[#fav + 1] = g.name end
    end
    lines[#lines + 1] = #fav > 0 and L["Favourite games: %s."]:format(table.concat(fav, ", ")) or L["No favourite games picked."]
    local scores = #lines
    if p.duel then lines[#lines + 1] = L["Tinderbox: won %d, lost %d."]:format(p.duel.won, p.duel.lost) end
    if p.cards then lines[#lines + 1] = L["Creature cards: %d."]:format(p.cards) end
    if p.blackjack then
        local debt = p.debt or p.blackjack.debt                -- (a HUD from before the debt was kept says none)
        if not debt then
            lines[#lines + 1] = L["Goblin's Twenty-Two: the most tokens held %d, hands won %d of %d."]:format(p.blackjack.most,
                p.blackjack.won, p.blackjack.hands)
        elseif debt > 0 then
            lines[#lines + 1] = L["Goblin's Twenty-Two: the most tokens held %d, debt to the goblin %d."]:format(p.blackjack.most, debt)
        else
            lines[#lines + 1] = L["Goblin's Twenty-Two: the most tokens held %d, no debt to the goblin."]:format(p.blackjack.most)
        end
    end
    if p.flight then lines[#lines + 1] = L["Flight game: best run %d rounds."]:format(p.flight) end
    if p.bombing then lines[#lines + 1] = L["Flight game: best bombing run %d gold."]:format(p.bombing) end
    if #lines == scores then lines[#lines + 1] = L["No high scores yet."] end
end

-- A player's other characters, small and grey under their name: there for convenience only, since they are not the
-- one you play with. The ones they linked themselves (p.alts) and what the guild's notes say. Nil when none.
local function Aside(name, p, mine)
    local parts = {}
    if p and p.alts and #p.alts > 0 then
        parts[#parts + 1] = (mine and L["Your other characters: %s."] or L["Their other characters, as they say: %s."]):format(
            table.concat(p.alts, ", "))
    end
    local main, alts = ns.MyPlace.GuildWord(name)
    if main then
        parts[#parts + 1] = (mine and L["Your guild note says this is %s's alt."] or L["Alt of %s, says the guild note."]):format(main)
    end
    if #alts > 0 then
        parts[#parts + 1] = (mine and L["Guild notes name these as your alts: %s."] or L["Their alts, say the guild notes: %s."]):format(
            table.concat(alts, ", "))
    end
    return #parts > 0 and table.concat(parts, "  ") or nil
end

local function PlayerFacts(row)
    local p, M = row.peer, ns.Comm
    local lines = {}
    if not p then
        lines[1] = L["In your group. No word from their HUD yet: they may not have it, or their messages have not reached you."]
        return table.concat(lines, "\n")
    end
    lines[#lines + 1] = L["Their HUD: version %s."]:format(p.version or "?")
    if ns.Update.Wild(p.version) then
        lines[#lines + 1] = L["Wild: %s is out. Until they update, their scores and matches are marked Wild and ranked after the rest."]:format(
            ns.Update.Latest())
    end
    lines[#lines + 1] = L["Last heard %s, by %s."]:format(G.Ago(p.seen), CHANNELS[p.channel or ""] or "?")
    if M.InGroup(row.who) then lines[#lines + 1] = L["In your group."] end
    local games = GameNames(p)
    lines[#lines + 1] = #games > 0 and L["Plays: %s."]:format(table.concat(games, ", ")) or L["No games heard of yet."]
    if M.Ignored(row.who) then
        lines[#lines + 1] = Muted(L["On your ignore list: their HUD's details are hidden."])
    elseif not p.profile then
        lines[#lines + 1] = Muted(L["No MyPlace received: their HUD is older, or has not sent you a hello yet."])
    elseif p.profile.private then
        lines[#lines + 1] = L["They keep their MyPlace to themselves."]
    else
        lines[#lines + 1] = L["Their MyPlace:"]
        ProfileLines(p.profile, lines)
    end
    if not M.Has(row.who) then lines[#lines + 1] = Muted(L["Not heard lately: they may have logged off."]) end
    return table.concat(lines, "\n")
end

---------------------------------------------------------------------------
-- MyPlace: your own row, and your choices below it while it is open
---------------------------------------------------------------------------
G.myOpen = false

local function MyRows(out)
    local P = ns.MyPlace
    local me = P.Me()
    out[#out + 1] = { key = "me", kind = "me", name = L["MyPlace: %s"]:format(me or "?"), icon = G.MY_ICON,
                      sub = P.Sharing() and L["Add me on MyPlace: your favourite games and high scores"]
                          or L["Not shared: other players see only that you have the HUD"] }
    if not G.myOpen then return end
    out[#out + 1] = { key = "me:share", kind = "share", name = L["Share my MyPlace"], icon = G.SHARE_ICON,
                      sub = P.Sharing() and L["On: your favourite games and high scores are sent with your hello"]
                          or L["Off: other players see only that you have the HUD"] }
    for _, g in ipairs(G.GAMES) do
        out[#out + 1] = { key = "me:fav:" .. g.key, kind = "fav", game = g, name = L["Favourite: %s"]:format(g.name),
                          icon = g.icon, out = not P.Favourite(g.key),
                          sub = P.Favourite(g.key) and L["One of your favourites"] or L["Not a favourite"] }
    end
    for _, name in ipairs(P.Characters()) do
        out[#out + 1] = { key = "me:char:" .. name, kind = "char", who = name, icon = G.PLAYER_ICON,
                          name = name == me and L["%s (this character)"]:format(name) or name, out = not P.Linked(name),
                          sub = P.Linked(name) and L["Linked: shown to others as one of your characters"]
                              or L["Not linked: shown to others as a separate player"] }
    end
end

local function MyFacts()
    local P, M = ns.MyPlace, ns.Comm
    local me = P.Me() or "?"
    local lines = {}
    local mine = P.Read(P.Shared())
    if P.Sharing() then
        lines[#lines + 1] = L["What other players see of %s:"]:format(me)
    else
        lines[#lines + 1] = L["Not shared: other players see only that %s has the HUD, its version and the games it can play. If shared, they would see:"]:format(me)
    end
    local version = ns.Update and ns.Update.Mine()
    lines[#lines + 1] = L["Your HUD: version %s."]:format(version or "?")
    if ns.Update and ns.Update.Wild(version) then
        lines[#lines + 1] = L["Wild: %s is out. Until you update, your new scores and matches are marked Wild and ranked after the rest."]:format(
            ns.Update.Latest())
    end
    ProfileLines(mine, lines, true)
    if not G.MultiplayerOn() then
        lines[#lines + 1] = Muted(L["Talking to other players' HUDs is off, so nobody can see your MyPlace."])
    end
    return table.concat(lines, "\n")
end

local MY_LORE = {
    me = L["Add me on MyPlace. Press A for your choices below this line: share it or not, your favourite games, and which of your characters are linked. Your group sees a change a moment later; your guild, when you next log in."],
    meMouse = L["Add me on MyPlace. Click it for your choices below this line: share it or not, your favourite games, and which of your characters are linked. Your group sees a change a moment later; your guild, when you next log in."],
    share = L["On: other players see your favourite games, your high scores and the characters you linked. Off: they see only that you have the HUD, its version and the games it can play, which a game at a table needs."],
    fav = L["Your favourite games show on your MyPlace."],
    char = L["Linked characters show on each other's MyPlace as one player's. Your characters are linked only here, or by a guild note such as “alt of Remy”."],
}

-- With mouse and keyboard the row is clicked
local LORE_MOUSE = {
    duel = L["Click it to open it. Play the Target Dummy, or open a table for your party or guild. You earn creature cards by defeating creatures, as your Field Guide counts them."],
    poker = L["Click it to open it. Play against NPC players, or open a table for your party or guild."],
    blackjack = L["Click it to open it. The goblin always deals, and plays to beat you. Take a lesson to learn to keep the tally."],
    dice = L["Click it to open it. Play against goblins, or open a table for your party or guild."],
}

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
S.games = {
    click = true,           -- (a row clicked with the mouse does what A does: a game opens at once)
    live = G.LIVE,
    List = function()
        local out = {}
        out[#out + 1] = { key = "part:games", kind = "part", part = "games", name = L["Games"], icon = G.ICON,
                          sub = L["The HUD's games, and your best in each"] }
        if not G.folded.games then
            for _, g in ipairs(G.GAMES) do
                out[#out + 1] = { key = "game:" .. g.key, kind = "game", game = g, name = g.name, icon = g.icon, sub = Sub(g),
                                  depth = 1 }
            end
        end
        if G.MultiplayerOn() then ns.Comm.Ask() end                 -- (quietly, now and then: who is around)
        local players = PlayerRows()
        out[#out + 1] = { key = "part:myplace", kind = "part", part = "myplace", name = L["MyPlace"], icon = G.MY_ICON,
                          sub = L["You, and players with the HUD: %d"]:format(#players) }
        if not G.folded.myplace then
            local from = #out + 1
            MyRows(out)
            for i = from, #out do out[i].depth = out[i].key == "me" and 1 or 2 end   -- (your choices under your row)
            for _, row in ipairs(players) do row.depth = 1; out[#out + 1] = row end
        end
        return out
    end,
    Detail = function(row)
        if row.kind == "part" then
            return { name = row.name, icon = row.icon,
                     facts = row.part == "games"
                         and L["Every game the HUD plays. Choose one to see your scores in it and who else plays it."]
                         or L["Your own MyPlace, and every player whose HUD yours has heard. Choose one to see what they share."],
                     lore = ns.ByInput(L["Press A to fold this part of the list, and again to open it."],
                         L["Click it to fold this part of the list, and again to open it."]) }
        elseif row.kind == "game" then
            local who = Players(row.game.key)
            return { name = row.name, icon = row.icon, facts = GameFacts(row.game), head = L["Players who play it"],
                     where = #who > 0 and table.concat(who, ", ") or Muted(L["None heard yet."]),
                     lore = ns.ByInput(LORE[row.game.key], LORE_MOUSE[row.game.key] or LORE[row.game.key]) }
        elseif row.kind == "me" then
            return { name = row.name, icon = row.icon, facts = MyFacts(), head = L["The same on all your characters"],
                     aside = Aside(ns.MyPlace.Me(), ns.MyPlace.Read(ns.MyPlace.Shared()), true),
                     where = L["Sharing, favourite games and linked characters. The scores are this account's, except creature cards, which each character earns."],
                     lore = ns.ByInput(MY_LORE.me, MY_LORE.meMouse) }
        elseif row.kind == "share" or row.kind == "fav" or row.kind == "char" then
            return { name = row.name, icon = row.icon, facts = row.sub, head = L["The same on all your characters"],
                     where = MY_LORE[row.kind], lore = ns.ByInput(MY_LORE.me, MY_LORE.meMouse) }
        end
        local p = row.peer
        if p and G.MultiplayerOn() and not ns.Comm.Has(row.who) then ns.Comm.Ask(row.who) end   -- (quietly: still there?)
        local shown = p and p.profile and not p.profile.private and not ns.Comm.Ignored(row.who) and p.profile or nil
        return { name = row.name, icon = row.icon, facts = PlayerFacts(row), aside = Aside(row.who, shown) }
    end,
    Summary = function(list, filter, page)
        local M = ns.Comm
        local text
        if not G.MultiplayerOn() then
            text = L["Talking to other players' HUDs is off: switch it on in the options to see other players here."]
        else
            local heard, fresh = 0, 0
            local me = M.Me()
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
        return text
    end,
    verb = function(row)
        local P = ns.MyPlace
        if row.kind == "part" then return G.folded[row.part] and L["Open"] or L["Fold"] end
        if row.kind == "game" then return row.game.command and L["Play"] or nil end
        if row.kind == "me" then return G.myOpen and L["Done"] or L["Edit"] end
        if row.kind == "share" then return P.Sharing() and L["Stop sharing"] or L["Share"] end
        if row.kind == "fav" then return P.Favourite(row.game.key) and L["Drop"] or L["Pick"] end
        if row.kind == "char" then return P.Linked(row.who) and L["Unlink"] or L["Link"] end
        if row.kind == "player" and G.CanInvite(row.who) then return L["Invite"] end
        return nil
    end,
    Activate = function(row, W)
        if row.kind == "part" then G.folded[row.part] = not G.folded[row.part] return true end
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
        local P = ns.MyPlace
        if row.kind == "me" then G.myOpen = not G.myOpen return true end
        if row.kind == "share" then P.SetSharing(not P.Sharing()) return true end
        if row.kind == "fav" then P.SetFavourite(row.game.key, not P.Favourite(row.game.key)) return true end
        if row.kind == "char" then P.SetLinked(row.who, not P.Linked(row.who)) return true end
        if row.kind == "player" then return G.Invite(row.who) end
        return false
    end,
    empty = L["Nothing to show here."],
}

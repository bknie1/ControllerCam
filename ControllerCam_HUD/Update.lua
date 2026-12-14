-- ControllerCam HUD: one short line in chat when other players have a newer HUD than yours.
-- The game gives addons no internet, so the only way to hear of a newer version is from other players: every HUD
-- says its version in its hello (Comm.lua: to a group as you join it or someone joins yours, to the guild once a
-- session, never in a fight). Nothing more is sent for this.
--   * A version heard that is above yours, compared part by part as numbers ("1.6.20" above "1.6.9"), is kept in
--     the saved settings, so the line is said at login too, until the HUD you have is as new.
--   * Said once a session at most: at login, or the first time it is heard.
--   * A version is only what another player's HUD says, and that can be made up, so the line says only that an
--     update is available: no version, no name, no link, and nothing to download. A player on your ignore list is
--     not listened to.
-- Wild: scores and play from a HUD older than the newest version yours has heard of (yours too, while it is behind)
-- still count and show, but marked Wild and ranked after the rest, since an older HUD may play by older rules (the
-- user, 2026-12-14: "almost like a modded player addon profile would flag someone as cheating to unlock cards").
-- An older HUD still works with newer ones for everything else (hellos, the guild map, tables).

local ADDON, ns = ...
local L = ns.L

local U = {}
ns.Update = U
U.LOGIN_WAIT = 8        -- seconds after login before the line, so the game's own login lines do not bury it
U.MAX_PARTS = 6         -- a version of more parts than this (or a part of more than 6 digits) is not a version

function U.On() return ns.db ~= nil and ns.db.updateNotice ~= false end

-- "1.6.19" as numbers { 1, 6, 19 }; nil when it is not plain numbers and dots
function U.Parse(v)
    if type(v) ~= "string" or ns.IsSecret(v) or #v > 40 then return nil end
    if not v:match("^%d[%d%.]*$") or v:find("%.%.") or v:find("%.$") then return nil end
    local parts = {}
    for n in v:gmatch("%d+") do
        if #n > 6 then return nil end
        parts[#parts + 1] = tonumber(n)
    end
    if #parts > U.MAX_PARTS then return nil end
    return parts
end

-- 1 when a is newer than b, -1 when older, 0 when the same (a missing part counts as 0: "1.6" is "1.6.0")
function U.Compare(a, b)
    local pa, pb = U.Parse(a), U.Parse(b)
    if not (pa and pb) then return nil end
    for i = 1, math.max(#pa, #pb) do
        local x, y = pa[i] or 0, pb[i] or 0
        if x ~= y then return x > y and 1 or -1 end
    end
    return 0
end

-- Your HUD's version, from its toc ("## Version"): nil when the game does not say
function U.Mine()
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    if type(get) ~= "function" then return nil end
    local ok, v = pcall(get, "ControllerCam_HUD", "Version")
    if ok and U.Parse(v) then return v end
end

function U.Tell()
    if U.told or not U.On() then return end
    U.told = true
    print(L["%s has an update available!"]:format("|cff66ccffControllerCam HUD|r"))
end

-- A HUD's hello was heard, with its version (Comm.lua calls this)
function U.Heard(version, sender, channel)
    if not U.Parse(version) then return end
    if ns.Comm and ns.Comm.Ignored(sender) then return end
    if not (U.Parse(U.newest) and U.Compare(U.newest, version) ~= -1) then U.newest = version end   -- (for Wild)
    if not U.On() then return end
    local mine = U.Mine()
    if not mine or U.Compare(version, mine) ~= 1 then return end
    local kept = ns.db.newerHUD
    if not (U.Parse(kept) and U.Compare(kept, version) ~= -1) then
        ns.db.newerHUD = version
        U.heardFrom = sender                -- (for the debug report: who said the newest)
    end
    U.Tell()
end

-- At login: a newer version heard in an earlier session is said again, or forgotten once you have it
function U.Login()
    local kept, mine = ns.db and ns.db.newerHUD, U.Mine()
    if kept == nil then return end
    if not (U.Parse(kept) and mine) then
        if not U.Parse(kept) then ns.db.newerHUD = nil end
        return
    end
    if U.Compare(kept, mine) ~= 1 then ns.db.newerHUD = nil; return end
    C_Timer.After(U.LOGIN_WAIT, U.Tell)
end

-- The newest version known: yours, or a newer one heard (this session, or kept from an earlier one)
function U.Latest()
    local best = U.Mine()
    for _, v in ipairs({ ns.db and ns.db.newerHUD or false, U.newest or false }) do
        if v and U.Parse(v) and (not U.Parse(best) or U.Compare(v, best) == 1) then best = v end
    end
    return best
end

-- Is a version Wild (older than the newest known)? False when it is not known
function U.Wild(version) return U.Compare(version, U.Latest()) == -1 end

-- Is this player's HUD Wild now? ("you", or nil, for your own)
function U.WildFrom(name)
    local C = ns.Comm
    if name == nil or name == "you" or (C and C.Me and C.Same and C.Same(name, C.Me())) then return U.Wild(U.Mine()) end
    local p = C and C.peers and (C.peers[name] or (C.Name and C.peers[C.Name(name)]))
    return p ~= nil and U.Wild(p.version)
end

U.WILD_COLOUR = "|cffd9822b"
function U.WildTag() return " " .. U.WILD_COLOUR .. L["Wild"] .. "|r" end

ns.RegisterSetting({
    key = "updateNotice", kind = "boolean", default = true, command = "updatenotice", section = "Quests, chat and map",
    label = "Say when an update is available",
    tip = "addons have no internet access, so you hear of a newer version only from other players' HUDs in your group or guild. When one does, you get one line in chat, then one at each login until you update",
})

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function()
    if U.started then return end
    U.started = true
    U.Login()
end))
pcall(events.RegisterEvent, events, "PLAYER_ENTERING_WORLD")

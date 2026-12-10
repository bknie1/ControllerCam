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
    if not U.On() or not U.Parse(version) then return end
    if ns.Comm and ns.Comm.Ignored(sender) then return end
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

ns.RegisterSetting({
    key = "updateNotice", kind = "boolean", default = true, command = "updatenotice", section = "Quests, chat and map",
    label = "Say when an update is available",
    tip = "the game gives addons no internet, so your HUD learns of a newer version only from other players' HUDs in your group or guild; when it does, one line in chat says so, then once at each login until you update",
})

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function()
    if U.started then return end
    U.started = true
    U.Login()
end))
pcall(events.RegisterEvent, events, "PLAYER_ENTERING_WORLD")

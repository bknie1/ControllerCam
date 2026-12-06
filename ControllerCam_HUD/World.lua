-- ControllerCam HUD: chat and map.
--   * Chat: the chat windows fade out after a few seconds without new messages, so the screen stays clear; a new
--     message, typing or the pointer on a window brings them back. Only their alpha is set (their own fading is
--     the game's code, never called by us), and put back as it was when off.
--   * Map: your coordinates under the world map.

local ADDON, ns = ...
local L = ns.L

local W = { chatActive = false, chatSaved = {}, mapActive = false }
ns.World = W

ns.RegisterSetting({
    key = "chatFade", kind = "boolean", default = true, command = "chatfade", section = "General",
    label = "Chat fades when quiet", tip = "chat text fades out after a few seconds without new messages",
})
ns.RegisterSetting({
    key = "chatTime", kind = "number", default = 45, min = 5, max = 300, command = "chattime", section = "General",
    label = "Seconds before chat fades", tip = "how long chat text stays before it fades",
})
ns.RegisterSetting({
    key = "mapCoords", kind = "boolean", default = true, command = "mapcoords", section = "General",
    label = "Coordinates on the map", tip = "your coordinates under the world map",
})

-- The chat windows fade out when chat is quiet: chatTime seconds after the last message they go down to nothing
-- over W.CHAT_FADE seconds, and the next message (or typing, or the pointer on a window) brings them back at
-- once. Only their alpha is set, from a timer of our own: the windows' own fading (SetFading, SetTimeVisible) is
-- the game's code, and run by us it runs in our name (in a battleground the game then fails every frame). Off,
-- each window has the alpha it had.
W.CHAT_FADE, W.CHAT_TICK = 1.5, 0.05
W.CHAT_EVENTS = { "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE", "CHAT_MSG_WHISPER",
                  "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM", "CHAT_MSG_PARTY",
                  "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING",
                  "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER",
                  "CHAT_MSG_CHANNEL", "CHAT_MSG_SYSTEM", "CHAT_MSG_BG_SYSTEM_NEUTRAL", "CHAT_MSG_BG_SYSTEM_ALLIANCE",
                  "CHAT_MSG_BG_SYSTEM_HORDE", "CHAT_MSG_LOOT", "CHAT_MSG_MONEY", "CHAT_MSG_COMBAT_XP_GAIN",
                  "CHAT_MSG_SKILL", "CHAT_MSG_ACHIEVEMENT", "CHAT_MSG_GUILD_ACHIEVEMENT", "CHAT_MSG_MONSTER_SAY",
                  "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_EMOTE", "CHAT_MSG_MONSTER_WHISPER",
                  "CHAT_MSG_RAID_BOSS_EMOTE", "CHAT_MSG_RAID_BOSS_WHISPER" }
W.lastLine = 0

local function ChatFrames()
    local list = {}
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        local f = rawget(_G, "ChatFrame" .. i)
        if type(f) == "table" and f.SetAlpha then list[#list + 1] = f end
    end
    return list
end
W.ChatFrames = ChatFrames

-- Someone typing, or the pointer on a window: chat is being looked at
local function ChatLookedAt()
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        local box = rawget(_G, "ChatFrame" .. i .. "EditBox")
        if type(box) == "table" and box.HasFocus then
            local ok, focus = pcall(box.HasFocus, box)
            if ok and not ns.IsSecret(focus) and focus == true then return true end
        end
    end
    for f in pairs(W.chatSaved) do
        if f.IsMouseOver and ns.ShownPlain(f) then
            local ok, over = pcall(f.IsMouseOver, f)
            if ok and not ns.IsSecret(over) and over == true then return true end
        end
    end
    return false
end

-- How far faded the windows should be now: 1 seen, 0 gone
function W.ChatAlpha(now)
    local quiet = now - W.lastLine - (tonumber(ns.db.chatTime) or 45)
    if quiet <= 0 then return 1 end
    local a = 1 - quiet / W.CHAT_FADE
    return a > 0.01 and a or 0
end

function W.ChatTick()
    if not W.chatActive then return end
    local now = GetTime()
    for _, f in ipairs(ChatFrames()) do                          -- (a window the game made since)
        if W.chatSaved[f] == nil then W.chatSaved[f] = ns.AlphaOf(f) or 1 end
    end
    if ChatLookedAt() then W.lastLine = now end
    local a = W.ChatAlpha(now)
    W.chatAlpha = a
    for f, base in pairs(W.chatSaved) do
        local want = base * a
        if math.abs((ns.AlphaOf(f) or 1) - want) > 0.004 then f:SetAlpha(want) end
    end
end

-- A new line: back at once
function W.ChatWake()
    W.lastLine = GetTime()
    if W.chatActive then W.ChatTick() end
end

local chatWatch, chatSince = CreateFrame("Frame"), 0
chatWatch:SetScript("OnEvent", ns.Protect(function() W.ChatWake() end))
local ChatUpdate = ns.Protect(function(_, dt)
    chatSince = chatSince + dt
    if chatSince < W.CHAT_TICK then return end
    chatSince = 0
    W.ChatTick()
end)

function W:ApplyChat(want)
    if want and not self.chatActive then
        for _, e in ipairs(W.CHAT_EVENTS) do pcall(chatWatch.RegisterEvent, chatWatch, e) end
        chatWatch:SetScript("OnUpdate", ChatUpdate)
        self.chatActive = true
        W.lastLine = GetTime()
        W.ChatTick()
    elseif not want and self.chatActive then
        chatWatch:UnregisterAllEvents()
        chatWatch:SetScript("OnUpdate", nil)
        for f, was in pairs(self.chatSaved) do f:SetAlpha(was) end
        self.chatSaved, self.chatActive, self.chatAlpha = {}, false, nil
    end
end

ns.RegisterSetting({
    key = "menuReload", kind = "boolean", default = true, command = "menureload", section = "General",
    label = "Reload button by the game menu",
    tip = "while the game's menu (Escape) is open, a Reload UI button of the HUD's own sits under it; the menu itself is left as it is",
})

---------------------------------------------------------------------------
-- Reload UI by the game's menu. Our own button, hung under the menu and shown while it is up: nothing is added to
-- the menu itself (an entry of an addon's in one of this client's menus has left the game refusing its own
-- actions), and nothing of the menu's is hooked: it is looked at.
---------------------------------------------------------------------------
local reload
W.RELOAD_GAP = 64      -- below the menu: the game's own prompt for closing it sits just under the menu, and keeps that room
local function ReloadButton()
    if reload then return reload end
    local b = CreateFrame("Button", "ControllerCamHUD_ReloadButton", UIParent, "UIPanelButtonTemplate")
    b:SetSize(160, 26)
    b:SetFrameStrata("FULLSCREEN_DIALOG")
    b:SetText(type(RELOADUI) == "string" and RELOADUI or "Reload UI")
    b:SetScript("OnClick", function()
        local go = (C_UI and C_UI.Reload) or ReloadUI
        if go then go() end
    end)
    b:Hide()
    reload, W.reload = b, b
    return b
end

function W:MenuReload()
    local menu = _G.GameMenuFrame
    if self.menuReloadOn and menu and ns.ShownPlain(menu) then
        local b = ReloadButton()
        if not b:IsShown() then
            b:ClearAllPoints()
            b:SetPoint("TOP", menu, "BOTTOM", 0, -W.RELOAD_GAP)
            b:Show()
        end
    elseif reload and reload:IsShown() then
        reload:Hide()
    end
end

local menuWatch, since = CreateFrame("Frame"), 0
menuWatch:SetScript("OnUpdate", ns.Protect(function(_, dt)
    since = since + dt
    if since < 0.1 then return end
    since = 0
    W:MenuReload()
end))

---------------------------------------------------------------------------
-- Map coordinates: a child of the map, so it only works while the map is open
---------------------------------------------------------------------------
local coords
local function PlayerCoords()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
    local map = C_Map.GetBestMapForUnit("player")
    if not map then return nil end
    local pos = C_Map.GetPlayerMapPosition(map, "player")       -- nil in instances that hide it
    if not pos then return nil end
    local x, y = pos:GetXY()
    if ns.IsSecret(x) or ns.IsSecret(y) or not x or (x == 0 and y == 0) then return nil end
    return x * 100, y * 100
end

local since = 0
local OnUpdate = ns.Protect(function(self, dt)
    since = since + dt
    if since < 0.2 then return end
    since = 0
    local x, y = PlayerCoords()
    if x then self.text:SetText(("%.1f, %.1f"):format(x, y)) else self.text:SetText("") end
end)

function W:ApplyMap(want)
    local map = _G.WorldMapFrame
    if want and type(map) == "table" and not coords then
        coords = CreateFrame("Frame", "ControllerCamHUD_MapCoords", map)
        coords:SetSize(160, 20)
        -- at the right end of the map's own path (World > Kalimdor > ...), which is empty there; along the bottom
        -- the controller's line of buttons (A Select, B Back) covered it
        local nav = map.NavBar
        coords:SetFrameStrata("HIGH")
        if type(nav) == "table" then
            coords:SetPoint("RIGHT", nav, "RIGHT", -10, 0)
            coords.text = ns.FontString(coords, 13, "RIGHT")
            coords.text:SetPoint("RIGHT", coords, "RIGHT", 0, 0)
        else
            coords:SetPoint("BOTTOM", map, "BOTTOM", 0, 6)
            coords.text = ns.FontString(coords, 13, "CENTER")
            coords.text:SetPoint("CENTER", coords, "CENTER", 0, 0)
        end
        W.coords = coords
    end
    if not coords then self.mapActive = false; return end
    if want then
        coords:SetScript("OnUpdate", OnUpdate)
        since = 1
        coords:Show()
    else
        coords:SetScript("OnUpdate", nil)
        coords:Hide()
    end
    self.mapActive = want and true or false
end

---------------------------------------------------------------------------
-- The game's red messages in the middle of the screen ("Spell is not ready yet.", "Not enough mana"): out of
-- sight when you would rather not have them (the game has no setting for it). The frame stays the game's and
-- keeps working; only its alpha is kept at 0 while this is on, and put back when it is off.
---------------------------------------------------------------------------
ns.RegisterSetting({
    key = "quietErrors", kind = "boolean", default = false, command = "quieterrors", section = "General",
    label = "Hide the game's red error messages",
    tip = "Spell is not ready yet, Not enough mana and the like in the middle of the screen are kept out of sight",
})
function W:ApplyErrors(want)
    local f = _G.UIErrorsFrame
    if type(f) ~= "table" or not f.SetAlpha then self.errorsQuiet = false; return end
    if want and not self.errorsQuiet then
        ns.KeepAlpha(f, 0)
    elseif not want and self.errorsQuiet then
        ns.KeepAlpha(f, nil)
        f:SetAlpha(1)
    end
    self.errorsQuiet = want and true or false
end

-- Only the "not ready yet" ones (on by default): pressing a button before its cooldown is done is no mistake worth
-- red text in the middle of the screen. Every other message shows as the game shows it. The game's frame keeps
-- its own handler; ours stands in front of it and passes on everything but these.
ns.RegisterSetting({
    key = "quietNotReady", kind = "boolean", default = true, command = "notready", section = "General",
    label = "Hide the not-ready-yet errors",
    tip = "Spell is not ready yet, Ability is not ready yet and Item is not ready yet stay out of the middle of the screen; the game's other red messages still show",
})
W.NOT_READY = { "ERR_SPELL_COOLDOWN", "ERR_ABILITY_COOLDOWN", "ERR_ITEM_COOLDOWN", "SPELL_FAILED_NOT_READY" }
W.notReadyHidden = 0
function W.NotReady(msg)
    if type(msg) ~= "string" or ns.IsSecret(msg) then return false end
    for _, key in ipairs(W.NOT_READY) do
        if _G[key] == msg then return true end
    end
    return false
end
function W:WrapErrors()
    if self.errorsWrapped then return end
    local f = _G.UIErrorsFrame
    if type(f) ~= "table" or not (f.GetScript and f.SetScript) then return end
    local ok, game = pcall(f.GetScript, f, "OnEvent")
    if not ok or type(game) ~= "function" then return end
    f:SetScript("OnEvent", function(frame, event, ...)
        if W.notReadyOn and event == "UI_ERROR_MESSAGE" then
            local a, b = ...                                   -- (the message comes second, or alone on older games)
            local okN, hide = pcall(function() return W.NotReady(b) or W.NotReady(a) end)
            if okN and hide then W.notReadyHidden = W.notReadyHidden + 1; return end
        end
        return game(frame, event, ...)
    end)
    self.errorsWrapped = true
end

function W:Apply(run)
    self.menuReloadOn = run and ns.db.menuReload and true or false
    self:MenuReload()
    self:ApplyChat(run and ns.db.chatFade and true or false)
    self:ApplyMap(run and ns.db.mapCoords and true or false)
    self:ApplyErrors(run and ns.db.quietErrors and true or false)
    self.notReadyOn = run and ns.db.quietNotReady and true or false
    if self.notReadyOn then self:WrapErrors() end
end

ns.RegisterCheck(function(row, run, db)
    local wantChat = (run and db.chatFade) and true or false
    row(wantChat and "chat fades when quiet" or "chat fading is the game's own", W.chatActive == wantChat)
    if _G.WorldMapFrame then
        local wantMap = (run and db.mapCoords) and true or false
        row(wantMap and "the map shows your coordinates" or "the map is left alone", W.mapActive == wantMap)
    end
end)

---------------------------------------------------------------------------
-- The weather where you stand, as the game tells it (C_Weather, where this game has it; WEATHER_CHANGED when it
-- turns): { kind = "clear" | "rain" | "snow" | "sand" | "other", strength = "light" | "steady" | "heavy" or nil
-- (an intensity on a scale not known), type and intensity = the game's own values }, or nil where the game does
-- not say (no such call here, or a value it keeps from addons). Read by the commentary (a word when it turns)
-- and the flights (the report as you come in to land).
---------------------------------------------------------------------------
W.SKY = { [0] = "clear", [1] = "rain", [2] = "snow", [3] = "sand", [4] = "other" }
W.SKY_NAMES = { clear = "clear", rain = "rain", snow = "snow", sandstorm = "sand" }
local function SkyKind(t)
    local enum = rawget(_G, "Enum") and Enum.WeatherType
    if type(enum) == "table" then
        for name, value in pairs(enum) do
            if value == t and type(name) == "string" then return W.SKY_NAMES[name:lower()] or "other" end
        end
    end
    return W.SKY[t] or "other"
end
function ns.WeatherNow()
    local CW = rawget(_G, "C_Weather")
    local get = type(CW) == "table" and CW.GetCurrentWeather
    if type(get) ~= "function" then return nil end
    local ok, info = pcall(get)
    if not ok or type(info) ~= "table" or ns.IsSecret(info.type) or ns.IsSecret(info.intensity) then return nil end
    local t, level = tonumber(info.type) or 0, tonumber(info.intensity)     -- (no type: clear, as the game has it)
    local strength
    if level and level >= 0 and level <= 1 then
        strength = level < 0.34 and "light" or level > 0.66 and "heavy" or "steady"
    end
    return { kind = SkyKind(t), strength = strength, type = t, intensity = level }
end

ns.RegisterModule("world", W)

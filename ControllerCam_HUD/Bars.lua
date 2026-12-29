-- ControllerCam HUD: slimmer gamepad action bars.
-- The game's gamepad bars keep doing everything they do: buttons, bindings, the held-trigger sets, the action
-- editor, compact mode. This only takes weight off them: the heavy background art is made invisible and the
-- whole cluster is drawn smaller. Off by default.

local ADDON, ns = ...
local L = ns.L

local B = { active = false, hidden = {} }
ns.Bars = B

ns.RegisterSetting({
    key = "bars", kind = "boolean", default = false, command = "bars", section = "Gamepad bars",
    label = "Slim gamepad bars", tip = "hide the heavy art behind the gamepad action bars and draw them smaller",
})
ns.RegisterSetting({
    key = "barScale", kind = "number", default = 0.85, min = 0.6, max = 1.2, percent = true, command = "barscale",
    section = "Gamepad bars", label = "Gamepad bar size", tip = "size of the gamepad bars while slim bars are on, in percent",
})

B.MAIN = "GamepadMainActionBarFrame"
local PAGE = "GamepadMainActionBarFramePageUnit"
B.BARS = {
    PAGE .. "TopCenteredAnchorTopBar", PAGE .. "LeftCenteredAnchorLeftBar",
    PAGE .. "RightCenteredAnchorRightBar", PAGE .. "BottomCenteredAnchorBottomBar",
    PAGE .. "TopCenteredAnchorPossessBar", PAGE .. "TopCenteredAnchorStanceBar",
    PAGE .. "FriendlyTargetingActionBar", PAGE .. "HostileTargetingActionBar", PAGE .. "ShortcutsActionBar",
}
local BAR_ART = { "BackgroundWatermark", "LeftButtonFrame", "RightButtonFrame" }
local PAGE_ART = { "LeftShoulderBackground", "RightShoulderBackground" }
local REASSERT = 0.5          -- the game shows its art again now and then: hide it again this often

-- The art textures that exist in this client
function B:Art()
    local list = {}
    local function add(owner, fields)
        if type(owner) ~= "table" then return end
        for _, field in ipairs(fields) do
            local tex = rawget(owner, field)
            if type(tex) == "table" and tex.SetAlpha then list[#list + 1] = tex end
        end
    end
    for _, name in ipairs(self.BARS) do add(_G[name], BAR_ART) end
    add(_G[PAGE], PAGE_ART)
    return list
end

local function HideArt()
    for _, tex in ipairs(B:Art()) do
        if B.hidden[tex] == nil then                       -- (its own alpha, even if the restyle hid it first)
            B.hidden[tex] = (ns.Skin and ns.Skin.Original(tex)) or tex:GetAlpha() or 1
        end
        tex:SetAlpha(0)
    end
end

local function ShowArt()
    for tex, alpha in pairs(B.hidden) do tex:SetAlpha(alpha) end
    B.hidden = {}
end

local function SetScale(frame, scale)
    (frame.SetScaleBase or frame.SetScale)(frame, scale)
end

-- Where the bars stand is the game's: Edit Mode's (2026-12-28, a player: the bar moved in Edit Mode did not stay
-- there). A frame's offsets count in its own scale, so a bar drawn smaller would slide toward the point it hangs
-- from. The point the game last gave it is kept, and while slim it stands on that same spot, as Edit Mode itself
-- does when it resizes one of its frames: the offsets made larger by as much as the bar was made smaller.
local function Plain(v) return not ns.IsSecret(v) and v or nil end
local function GamePoint(main)
    if not (main.GetNumPoints and main.GetPoint) or Plain(main:GetNumPoints()) ~= 1 then return nil end
    local p, rel, rp, x, y = main:GetPoint(1)
    p, rp, x, y = Plain(p), Plain(rp), Plain(x), Plain(y)
    if type(p) ~= "string" or type(x) ~= "number" or type(y) ~= "number" then return nil end
    return { p, rel, rp or p, x, y }
end

-- Stand the bars on the game's spot, k times smaller than the game draws them (1: as the game has them)
function B.Place(main, k)
    local p = B.point
    if not (p and main and k and k > 0) then return false end
    if InCombatLockdown() then B.late = true; return false end   -- (once the fight is over)
    B.late, B.placing = false, true
    local ok = pcall(main.SetPoint, main, p[1], p[2], p[3], p[4] / k, p[5] / k)
    B.placing = false
    return ok
end

-- The game places the bars again (Edit Mode, a new screen size): that is the spot now
local function GameMoved(main)
    if B.placing then return end
    B.point = GamePoint(main) or B.point
    if B.active then B.Place(main, ns.db.barScale) end
end

local driver = CreateFrame("Frame")
local since = 0
local OnUpdate = ns.Protect(function(_, dt)
    since = since + dt
    if since >= REASSERT then
        since = 0
        HideArt()
    end
end)

function B:Apply(run)
    local db = ns.db
    local main = _G[self.MAIN]
    -- (the gamepad bars are only there in the Gamepad UI: with mouse and keyboard they are left as the game has them)
    local want = run and db.bars and ns.IsGamepadUI() and not ns.arranging and type(main) == "table" and true or false
    if want then
        if not self.hooked and hooksecurefunc and main.SetPoint then
            hooksecurefunc(main, "SetPoint", ns.Protect(GameMoved))
            self.hooked = true
        end
        if not self.active then
            self.point = GamePoint(main) or self.point             -- (where the game has it, before we shrink it)
            self.active = true
            self.scaleWas = main:GetScale() or 1
            driver:SetScript("OnUpdate", OnUpdate)
        end
        SetScale(main, self.scaleWas * db.barScale)
        self.Place(main, db.barScale)
        HideArt()
    elseif self.active then
        self.active = false
        driver:SetScript("OnUpdate", nil)
        ShowArt()
        if main then
            SetScale(main, self.scaleWas or 1)
            self.Place(main, 1)                                    -- (its spot as the game gave it)
        end
        self.scaleWas = nil
    end
end

driver:RegisterEvent("PLAYER_REGEN_ENABLED")             -- (a spot the game gave in a fight: taken after it)
driver:SetScript("OnEvent", ns.Protect(function()
    if B.late then B.Place(_G[B.MAIN], B.active and ns.db.barScale or 1) end
end))

ns.RegisterCheck(function(row, run, db)
    local main = _G[B.MAIN]
    if not main then
        row("this client has the gamepad action bars", not (run and db.bars), "GamepadMainActionBarFrame not found")
        return
    end
    local want = (run and db.bars and ns.IsGamepadUI() and not ns.arranging) and true or false
    row(want and "the gamepad bars are slimmed" or "the gamepad bars are left alone", B.active == want)
    if want then row("the gamepad bars' background art was found", #B:Art() > 0, #B:Art() .. " textures") end
end)

---------------------------------------------------------------------------
-- Compact or full: the game's own Edit Mode setting for its gamepad bars, switched from here
---------------------------------------------------------------------------
function B.CompactSetting()
    local enum = Enum and Enum.EditModeGamepadMainActionBarSetting
    if type(enum) ~= "table" then return nil end
    for k, v in pairs(enum) do
        if type(k) == "string" and k:lower():find("compact") then return v end
    end
end

function B:IsCompact()
    local main = _G[self.MAIN]
    local page = main and main.PageUnit
    if page and page.ShouldUseCompactLayout then
        local ok, v = pcall(page.ShouldUseCompactLayout, page)
        if ok then return v and true or false end
    end
    local setting = self.CompactSetting()
    if main and setting and main.GetSettingValueBool then
        local ok, v = pcall(main.GetSettingValueBool, main, setting)
        if ok then return v and true or false end
    end
    return nil
end

function B:SetCompact(on)
    if InCombatLockdown() then return false, L["Not in combat."] end
    local main = _G[self.MAIN]
    if not main then return false, L["This client has no gamepad bars."] end
    local manager, setting, ok = _G.EditModeManagerFrame, self.CompactSetting(), false
    if setting and type(manager) == "table" and manager.OnSystemSettingChange then
        ok = pcall(manager.OnSystemSettingChange, manager, main, setting, on and 1 or 0)
        if ok and manager.SaveLayouts then pcall(manager.SaveLayouts, manager) end
    end
    if not ok and main.SetUseCompactLayout then ok = pcall(main.SetUseCompactLayout, main, on) end
    if not ok then return false, L["Addons can't change this on this client; use Edit Mode."] end
    return true
end

ns.RegisterCommand("compact", function(arg)
    local now = B:IsCompact()
    local want = ns.Toggle(arg, now or false)
    local ok, why = B:SetCompact(want)
    if ok then ns.Say(L["gamepad bars: %s"]:format(want and L["compact"] or L["full"])) else ns.Say(why) end
end, "/cchud compact on | off", "the game's gamepad bars in compact or full mode (the same as its Edit Mode setting)")

ns.RegisterModule("bars", B)

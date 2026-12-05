-- ControllerCam HUD: the first run.
-- The HUD comes in the same download as ControllerCam, and not everyone who wants the camera wants a new
-- interface. So the first time it loads beside ControllerCam it rests (switched off, the game untouched) and
-- asks: the camera with the HUD, or the camera alone. Installed on its own, or with settings from before,
-- it does not ask. Switching the HUD on or off yourself answers the question just the same.
-- /cchud welcome asks again.
--
-- A second question follows a yes, and comes once to anyone using the HUD on one of the game's built-in
-- layouts: shall the screen be set up for it (Presets.SCREEN, a layout added to the game's Edit Mode)?
-- Someone who arranged a layout of their own is not asked. /cchud setup asks again.
-- With mouse and keyboard the layout offered is CCHUD (Mouse/Keyboard), while the HUD runs there too (Options:
-- "always", on to begin with): the game keeps the layouts of the two interfaces apart. Each is asked about once.
-- A yes makes the other interface's layout too where the game shows how its layouts are marked (Share.KindFields),
-- so CCHUD is there with the controller however you set up. The game remembers a layout for each interface and
-- switches to it by itself; on a switch to an interface still on the game's own layout, where ours is is said once.

local ADDON, ns = ...
local L = ns.L

local W = {}
ns.Welcome = W

W.DELAY = 3          -- seconds after login, so the question is not lost among the loading screen's last moments

function W.CameraLoaded()
    local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    if type(loaded) ~= "function" then return false end
    local ok, yes = pcall(loaded, "ControllerCam")
    if ok and (yes == true or yes == 1) then return true end
    return type(_G.ControllerCam) == "table" and type(_G.ControllerCam.ExportSetup) == "function"
end

function W.Answer(hud)
    local db = ns.db
    db.asked, db.enabled = true, hud and true or false
    ns.Apply()
    if ns.RefreshOptions then ns.RefreshOptions() end
    if hud then
        ns.Say(L["The HUD is on, with a controller and with mouse and keyboard. Its options: Options > AddOns > ControllerCam > HUD, or /cchud."])
        if ns.IsPending() then ns.Say(L["Changes are applied when combat ends."]) end
        W.Later(0.5, function() if W.CanOfferScreen() then W.AskScreen() end end)
    else
        ns.Say(L["Camera only: the HUD rests and the game's interface is as it was. /cchud on switches it on."])
    end
end

function W.Later(seconds, fn)
    if C_Timer and C_Timer.After then C_Timer.After(seconds, ns.Protect(fn)) end
end

-- Is the screen question due? Only with the HUD on, only once for each interface, and only on a built-in
-- layout of the game. With mouse and keyboard only while the HUD runs there, and where the game gives us its
-- Modern layout to make it from.
function W.CanOfferScreen()
    local db = ns.db
    if not (db and db.enabled and db.asked ~= false) then return false end
    if ns.Presets.ScreenKind() == "mouse" then
        if db.screenAskedMouse or not ns.ShouldRun() or not ns.Presets.MouseLayout() then return false end
    elseif db.screenAsked then
        return false
    end
    local layout = ns.Share and ns.Share.Layout()
    return layout ~= nil and layout.builtin ~= nil
end

local function Asked(kind, yes)
    if kind == "mouse" then ns.db.screenAskedMouse = yes else ns.db.screenAsked = yes end
end

function W.Screen(yes, kind)
    kind = kind or ns.Presets.ScreenKind()
    if not yes then Asked(kind, true); return end
    if InCombatLockdown() then ns.Say(L["Not in combat."]); return end       -- it asks again next time
    Asked(kind, true)
    local ok, name, switched, mine = ns.Presets:Screen(kind)
    if ok and switched then
        ns.Say(L["The game's layout is now '%s'."]:format(name))
    elseif ok and mine then
        ns.Say(L["A layout named '%s' was added to the game's Edit Mode for this character only, as your account's layouts are full. Choose it there to use it (Game Menu > Edit Mode > Layout)."]:format(name))
    elseif ok then
        ns.Say(L["A layout named '%s' was added to the game's Edit Mode. Choose it there to use it (Game Menu > Edit Mode > Layout)."]:format(name))
    elseif name == "full" then                         -- (nothing of yours is ever taken away to make room)
        ns.Say(L["The game has no room for another layout of yours, so '%s' was not added. Your layouts are kept: delete one in Edit Mode, then /cchud setup."]:format(ns.Presets.ScreenName(kind)))
    else
        ns.Say(L["The game's layout was left as it is."])
    end
    if not ok then return end
    -- the other interface's too, where the game shows how to mark it: you then find ours in either
    local other, otherMine, otherKind = ns.Presets:OtherScreen(kind)
    if other then
        Asked(otherKind, true)
        local where = otherKind == "pad"
            and L["'%s' was added too, for the Gamepad UI. The game keeps a layout for each interface and switches between them by itself: choose it once in Edit Mode while you play with the controller."]
            or L["'%s' was added too, for mouse and keyboard. The game keeps a layout for each interface and switches between them by itself: choose it once in Edit Mode while you play with mouse and keyboard."]
        ns.Say(where:format(other))
        if otherMine then ns.Note("layout: '%s' kept for this character only", other) end
    end
end

-- Ours is there for the interface in use, but the game still uses its own built-in layout with it: say once for
-- each interface where to choose it (the game remembers the choice and switches to it by itself). Addons can't
-- choose a layout.
function W.Point()
    local db = ns.db
    if not (db and db.enabled and db.asked ~= false) or InCombatLockdown() then return false end
    local kind = ns.Presets.ScreenKind()
    local flag = kind == "mouse" and "screenPointedMouse" or "screenPointed"
    if db[flag] or (kind == "mouse" and not ns.ShouldRun()) then return false end
    local layout = ns.Share and ns.Share.Layout()
    local name = ns.Presets.ScreenName(kind)
    if not (layout and layout.builtin) or not ns.Share.HasLayout(name, kind) then return false end
    db[flag] = true
    ns.Say(L["With this interface the game uses its own layout. '%s' is in the list here: Game Menu > Edit Mode > Layout. The game remembers one layout for the controller and one for mouse and keyboard."]:format(name))
    return true
end

-- What is due for the screen with the interface now in use: the question, or where ours is
local function ScreenDue()
    if InCombatLockdown() then return end
    if W.CanOfferScreen() then W.AskScreen() else W.Point() end
end

-- The interface switched without a reload (Core.lua): what is due for its layout
function W.Switched()
    W.Later(1, ScreenDue)
end

-- (asked in a window of our own, Core.lua: never in the game's dialog box)
local function Define()
    if W.defined then return end
    W.defined = true
    local specs = {}
    specs["CCHUD_SCREEN"] = {
        text = L["Set up the screen for the controller too? This adds a layout named CCHUD to the game's Edit Mode, for you to choose there: it puts the cooldown rows under the target, clear of the gamepad buttons. Your own layouts are kept (/cchud setup offers this again)."],
        button1 = L["Set it up"], button2 = L["Not now"],
        OnAccept = function() W.Screen(true, "pad") end,
        OnCancel = function(_, _, reason)
            if reason ~= "timeout" and reason ~= "override" then W.Screen(false, "pad") end
        end,
        timeout = 0, whileDead = true, hideOnEscape = false,
    }
    specs["CCHUD_SCREEN_MOUSE"] = {
        text = L["Set up the screen for the HUD with mouse and keyboard too? This adds a layout named CCHUD (Mouse/Keyboard) to the game's Edit Mode, for you to choose there: the game's Modern layout with the cooldown rows under the target. Your own layouts are kept (/cchud setup offers this again)."],
        button1 = L["Set it up"], button2 = L["Not now"],
        OnAccept = function() W.Screen(true, "mouse") end,
        OnCancel = function(_, _, reason)
            if reason ~= "timeout" and reason ~= "override" then W.Screen(false, "mouse") end
        end,
        timeout = 0, whileDead = true, hideOnEscape = false,
    }
    specs["CCHUD_WELCOME"] = {
        text = L["ControllerCam comes with a controller interface, the HUD: its own unit frames, nameplates, cast bar and more while the Gamepad UI is in use. Do you want it, or the camera alone?"],
        button1 = L["Camera + HUD"], button2 = L["Camera only"],
        OnAccept = function() W.Answer(true) end,
        -- closed by the game (another dialog took its place, say) is not an answer: it asks again next time
        OnCancel = function(_, _, reason)
            if reason ~= "timeout" and reason ~= "override" then W.Answer(false) end
        end,
        timeout = 0, whileDead = true, hideOnEscape = false,
    }
    for which, spec in pairs(specs) do ns.Dialog.Define(which, spec) end
end

function W.Ask()
    Define()
    return ns.Dialog.Show("CCHUD_WELCOME")
end

function W.AskScreen()
    Define()
    return ns.Dialog.Show(ns.Presets.ScreenKind() == "mouse" and "CCHUD_SCREEN_MOUSE" or "CCHUD_SCREEN")
end

-- At login, before anything is applied (Core.lua)
function W.Login()
    local db = ns.db
    if not db then return end
    if db.asked == false then
        if db.enabled then                       -- you switched it on yourself since: that was the answer
            db.asked = true
        elseif not W.CameraLoaded() then         -- installed on its own: it is wanted
            db.asked, db.enabled = true, true
        else
            W.Later(W.DELAY, function() if ns.db.asked == false then W.Ask() end end)
            return
        end
    end
    W.Later(W.DELAY, ScreenDue)
end

ns.RegisterCommand("welcome", function() W.Ask() end, "/cchud welcome",
    "ask again: the camera with the HUD, or the camera alone")
ns.RegisterCommand("setup", function()
    if ns.db.asked == false then W.Ask(); return end
    local layout = ns.Share and ns.Share.Layout()
    if not layout then ns.Say(L["This client does not let addons change the layout."]); return end
    Asked(ns.Presets.ScreenKind(), false)
    W.AskScreen()
end, "/cchud setup", "offer the screen layout made for the HUD again (the game's Edit Mode)")

-- ControllerCam HUD: the Field Guide (its macro).
-- With a controller the way into the guide is a button on your bar. So the guide makes one macro ("/cchud guide")
-- and puts it on the first empty place of the gamepad bars, once on each character. /cchud guidebar does it again.
-- With mouse and keyboard it goes on the first empty button of the action bars you can see instead (once on each
-- character there too: a player who never picks up a controller had none, 2026-12-13).
--   * Only an empty place is filled. Nothing is moved or written over: a place is looked at before and after,
--     and with something already on your cursor nothing is touched at all.
--   * Taken off, it stays off.
--   * Never in a fight. The bar is not turned to another page (that taints the game's bar: FormSets.lua).
-- The places are the game's own (GamepadActionBarBindingUtil, which is only asked): three pages of 32, the
-- first eight pressed alone, then with the left trigger, the right one, and both; its own buttons (jump and the
-- like) are not places a macro can go.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local M = {}
ns.GuideMacro = M

M.NAME = "Field Guide"                    -- (the macro's name: the game takes sixteen letters)
M.OLD_NAMES = { "Field guide" }          -- (what it was called before: renamed where found, staying on your bar)
M.BODY = "/cchud guide"
M.ICON = 133741                           -- a book
M.WAIT = 12                               -- seconds after you arrive: the bars are filled in by then
local PAGES, PER_PAGE, PER_BAR = 3, 32, 8
local HOLD = { [0] = {}, { "PADLTRIGGER" }, { "PADRTRIGGER" }, { "PADLTRIGGER", "PADRTRIGGER" } }
local PRESS = { "PADDLEFT", "PADDUP", "PADDRIGHT", "PADDDOWN", "PAD3", "PAD4", "PAD2", "PAD1" }

ns.RegisterSetting({
    key = "guideMacro", kind = "boolean", default = true, command = "guidemacro", section = "Fishing",
    label = "Field Guide button on your bar",
    tip = "once on each character, a Field Guide macro goes into the first empty place on your gamepad bars, or with mouse and keyboard on the action bars you can see; nothing on them is moved or written over, and if you take it off it stays off (/cchud guidebar puts it there again)",
})
local function Whom(old)
    local out = {}
    for who, yes in pairs(type(old) == "table" and old or {}) do
        if type(who) == "string" and yes then out[who] = true end
    end
    return out
end
ns.RegisterSaved("guideMacroDone", Whom)               -- (on the gamepad bars, for these characters)
ns.RegisterSaved("guideMacroDoneKeys", Whom)           -- (on the action bars, with mouse and keyboard)

-- The action bars with mouse and keyboard, in the order a macro goes on them: each button's name and the key
-- binding that presses it
M.KEY_BARS = {
    { "ActionButton", "ACTIONBUTTON" }, { "MultiBarBottomLeftButton", "MULTIACTIONBAR1BUTTON" },
    { "MultiBarBottomRightButton", "MULTIACTIONBAR2BUTTON" }, { "MultiBarRightButton", "MULTIACTIONBAR3BUTTON" },
    { "MultiBarLeftButton", "MULTIACTIONBAR4BUTTON" }, { "MultiBar5Button", "MULTIACTIONBAR5BUTTON" },
    { "MultiBar6Button", "MULTIACTIONBAR6BUTTON" }, { "MultiBar7Button", "MULTIACTIONBAR7BUTTON" },
}

local function G(name) return rawget(_G, name) end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok or ns.IsSecret(a) then return nil end
    return a, b
end

local function Who()
    return (ns.Inventory and ns.Inventory.Me and ns.Inventory.Me()) or "?"
end

-- Every place a macro can go, in order: { storage, page, id }
function M.Places()
    local util = G("GamepadActionBarBindingUtil")
    local out = {}
    if type(util) ~= "table" then return out end
    for page = 1, PAGES do
        for id = 1, PER_PAGE do
            if Call(util.IsBindablePageUnitSlotID, id) then
                local storage = Call(util.GetGamepadStorageSlotIndexFromPageAndPageUnitSlotID, page, id)
                if type(storage) == "number" then out[#out + 1] = { storage = storage, page = page, id = id } end
            end
        end
    end
    return out
end

-- In sight: the button and every frame it sits in shown
local function Seen(f)
    local depth = 0
    while type(f) == "table" and depth < 12 do
        if not ns.ShownPlain(f) then return false end
        if f == UIParent then return true end
        f = f.GetParent and f:GetParent() or nil
        depth = depth + 1
    end
    return true
end

-- Every button of the action bars you can see, in order: { storage (its action slot), button, command }
function M.KeyPlaces()
    local out = {}
    for _, bar in ipairs(M.KEY_BARS) do
        for i = 1, 12 do
            local b = G(bar[1] .. i)
            if type(b) == "table" and Seen(b) then
                local slot = rawget(b, "action")
                if type(slot) ~= "number" and b.GetAttribute then slot = tonumber(Call(b.GetAttribute, b, "action")) end
                if type(slot) == "number" and not ns.IsSecret(slot) and slot > 0 then
                    out[#out + 1] = { storage = slot, button = bar[1] .. i, command = bar[2] .. i }
                end
            end
        end
    end
    return out
end

-- The places for the way you play now, and where the "done" is kept
local function ForNow()
    if ns.IsGamepadUI() then return M.Places(), ns.db.guideMacroDone end
    return M.KeyPlaces(), ns.db.guideMacroDoneKeys
end

-- Is this slot's action our macro?
local function Named(name)
    if name == M.NAME then return true end
    for _, old in ipairs(M.OLD_NAMES) do if name == old then return true end end
    return false
end
local function Ours(slot)
    if Named(Call(G("GetActionText"), slot)) then return true end
    local kind, id = Call(G("GetActionInfo"), slot)
    return kind == "macro" and Named(Call(G("GetMacroInfo"), id))
end

local function Empty(slot)
    local has = G("HasAction")
    if type(has) ~= "function" then return false end
    local ok, a = pcall(has, slot)
    if not ok or ns.IsSecret(a) or a then return false end        -- (not sure it is empty: it is not)
    return Call(G("GetActionInfo"), slot) == nil
end

-- The buttons that press a place, as your controller shows them
function M.Words(place)
    local bar, at = math.floor((place.id - 1) / PER_BAR), (place.id - 1) % PER_BAR + 1
    local parts = {}
    local keys = { unpack(HOLD[bar] or {}) }
    keys[#keys + 1] = PRESS[at]
    for _, key in ipairs(keys) do parts[#parts + 1] = ns.KeyText and ns.KeyText(key) or key end
    return table.concat(parts, " + ")
end

-- The macro, made when it is not there (for all your characters; among this one's own when those are full)
function M.Macro()
    local index = Call(G("GetMacroIndexByName"), M.NAME)
    if type(index) == "number" and index > 0 then
        local name = Call(G("GetMacroInfo"), index)
        if name and name ~= M.NAME then Call(G("EditMacro"), index, M.NAME, M.ICON, M.BODY) end
        return index
    end
    for _, old in ipairs(M.OLD_NAMES) do                           -- (made under its old name: renamed in place,
        index = Call(G("GetMacroIndexByName"), old)                --  so a bar that holds it keeps it)
        if type(index) == "number" and index > 0 then
            Call(G("EditMacro"), index, M.NAME, M.ICON, M.BODY)
            return index
        end
    end
    local all, own = Call(G("GetNumMacros"))
    local perCharacter
    if (tonumber(all) or 0) >= (G("MAX_ACCOUNT_MACROS") or 120) then
        if (tonumber(own) or 0) >= (G("MAX_CHARACTER_MACROS") or 18) then return nil end
        perCharacter = true
    end
    Call(G("CreateMacro"), M.NAME, M.ICON, M.BODY, perCharacter)
    index = Call(G("GetMacroIndexByName"), M.NAME)
    return (type(index) == "number" and index > 0) and index or nil
end

-- The key that presses an action bar button, as the game names it ("SHIFT-2"), or nil
function M.KeyOf(place)
    local key = place.command and Call(G("GetBindingKey"), place.command)
    if type(key) ~= "string" or key == "" then return nil end
    local text = Call(G("GetBindingText"), key)
    return type(text) == "string" and text ~= "" and text or key
end

-- Puts it on the first empty place. Returns what happened: "placed" (and the place), "there" (it is on your bars
-- already), "full", "nobars", "nomacro", "combat", "cursor" (you hold something) or "refused"
function M.Put()
    if InCombatLockdown() then return "combat" end
    local places = ForNow()
    if #places == 0 then return "nobars" end
    for _, place in ipairs(places) do
        if Ours(place.storage) then return "there", place end
    end
    if Call(G("GetCursorInfo")) ~= nil then return "cursor" end    -- (what you hold is yours: left on the cursor)
    local free
    for _, place in ipairs(places) do
        if Empty(place.storage) then free = place; break end
    end
    if not free then return "full" end
    local index = M.Macro()
    if not index then return "nomacro" end
    Call(G("PickupMacro"), index)
    if Call(G("GetCursorInfo")) == nil then return "refused" end
    Call(G("PlaceAction"), free.storage)
    if Call(G("GetCursorInfo")) ~= nil then
        -- something came back onto the cursor: the place was not empty after all. Put back as it was.
        if Ours(free.storage) then Call(G("PlaceAction"), free.storage) end
        Call(G("ClearCursor"))
        return "refused"
    end
    if not Ours(free.storage) then return "refused" end
    return "placed", free
end

local SAID = {
    full = L["No empty place on your gamepad bars. The Field Guide macro is in your macros: put it where you like."],
    nobars = L["This game has no gamepad bars to put the Field Guide on. Open it with its macro or key binding."],
    fullKeys = L["No empty button on your action bars. The Field Guide macro is in your macros: put it where you like."],
    nobarsKeys = L["No action bar in sight to put the Field Guide on. Open it from your bags, with /cchud guide, or with its key binding."],
    nomacro = L["No room for another macro, so the Field Guide has no button yet."],
    combat = L["Your bars can't be changed in a fight. Try again after it."],
    cursor = L["Put down what you're holding first."],
    refused = L["The Field Guide could not be put on your bar."],
}

-- Done and said. asked: you asked for it (every answer is said); by itself only what you should know is said
local function Where(place)
    if not place then return "" end
    if place.page then return (" page %d place %d"):format(place.page, place.id) end
    return (" %s (action %d)"):format(tostring(place.button), place.storage)
end

-- What it says of an action bar button: its key, if it has one
local function OnKeys(place, there)
    local key = M.KeyOf(place)
    if there then
        return key and L["The Field Guide is already on your action bar, on %s."]:format(key)
            or L["The Field Guide is already on your action bar."]
    end
    return key and L["The Field Guide is on your action bar, on %s."]:format(key) or L["The Field Guide is on your action bar."]
end

function M.Do(asked)
    local pad = ns.IsGamepadUI()
    local _, done = ForNow()
    local what, place = M.Put()
    ns.Note("guide macro: %s%s", what, Where(place))
    M.last = what .. Where(place)
    if what == "placed" then
        ns.Say(pad and L["The Field Guide is on your bar, page %d: %s."]:format(place.page, M.Words(place))
            or OnKeys(place))
    elseif asked then
        if what == "there" then
            ns.Say(pad and L["The Field Guide is already on your bar, page %d: %s."]:format(place.page, M.Words(place))
                or OnKeys(place, true))
        else
            ns.Say((not pad and SAID[what .. "Keys"]) or SAID[what])
        end
    elseif what == "full" then
        M.Macro()
        ns.Say(pad and SAID.full or SAID.fullKeys)
    end
    if what == "placed" or what == "there" or what == "full" then done[Who()] = true end
    return what, place
end

-- A macro made under its old name ("Field guide") takes the new one, where it stands: once, out of a fight
function M.Rename()
    if M.renamed or InCombatLockdown() then return end
    M.renamed = true
    local names = { M.NAME, unpack(M.OLD_NAMES) }
    for _, name in ipairs(names) do
        local index = Call(G("GetMacroIndexByName"), name)
        if type(index) == "number" and index > 0 then
            if Call(G("GetMacroInfo"), index) ~= M.NAME then Call(G("EditMacro"), index, M.NAME, M.ICON, M.BODY) end
            return
        end
    end
end

-- Once on each character, with the controller (the gamepad bars are not in use with mouse and keyboard: it waits)
function M.First()
    if ns.Guide and ns.Guide.active then M.Rename() end
    if not (ns.Guide and ns.Guide.active and ns.db.guideMacro) then return end
    local places, done = ForNow()
    if done[Who()] or InCombatLockdown() then return end
    if #places == 0 then return end
    M.Do(false)
end

-- Looked at now and then until it has been done (a fight, or something on your cursor, only puts it off)
local watch, since, tries, lastPad = CreateFrame("Frame"), -M.WAIT, 0, nil
watch:SetScript("OnUpdate", ns.Protect(function(_, dt)
    since = since + dt
    if since < 3 then return end
    since = 0
    if tries >= 5 or not ns.db then return end
    if InCombatLockdown() or Call(G("GetCursorInfo")) ~= nil then return end
    if not (ns.Guide and ns.Guide.active and ns.db.guideMacro) then return end
    local pad = ns.IsGamepadUI()
    if pad ~= lastPad then tries, lastPad = 0, pad end            -- (a change of the way you play: tried afresh)
    if not (pad and ns.db.guideMacroDone or ns.db.guideMacroDoneKeys)[Who()] then
        tries = tries + 1
        M.First()
    end
end))

ns.RegisterCommand("guidebar", function() M.Do(true) end, "/cchud guidebar",
    "put the Field Guide's button on the first empty place of your gamepad bars, or with mouse and keyboard your action bars (nothing on them is moved or written over)")

---------------------------------------------------------------------------
-- A Field Guide button on your bags (the user, 2026-12-13: "selectable via inventory as a button"). It is the
-- game's own kind of button (UIPanelButtonTemplate), a child of the bag window, so it comes and goes with it and
-- needs no macro (nothing to lose): just above the game's bag window's top left corner, or in the header of the
-- HUD's own bag window, left of your gold. A plain button, never protected: it works in a fight too. With mouse
-- and keyboard only, and only on your bags, never the bank: the controller's cursor doesn't reach it (the user,
-- 2026-12-13); with the controller the Field Guide is in the bag window's Y menu instead.
---------------------------------------------------------------------------
ns.RegisterSetting({
    key = "guideBagButton", kind = "boolean", default = true, command = "guidebagbutton", section = "Fishing",
    label = "Field Guide button on your bags",
    tip = "with mouse and keyboard, a Field Guide button on your bag window: open your bags and click it (with a controller it is in the bag window's menu, Y)",
})

M.BAG_WINDOWS = { "ContainerFrameCombinedBags", "ContainerFrame1" }
local bagButton

-- The bag window in sight, or nil: the HUD's own (then true too) while it stands in for the game's; at the bank
-- the side of it that shows your bags
function M.BagWindow()
    local B = ns.Bags
    if B and B.active and B.open then
        if B.view ~= "bank" then
            if B.frame and ns.ShownPlain(B.frame) then return B.frame, true end
        elseif B.beside and ns.ShownPlain(B.beside) and B.besideState and B.besideState.view == "bags" then
            return B.beside, true
        end
        return nil
    end
    for _, name in ipairs(M.BAG_WINDOWS) do
        local f = G(name)
        if ns.ShownPlain(f) then return f end
    end
end

local function BagButton()
    if bagButton then return bagButton end
    local b = CreateFrame("Button", "ControllerCamHUD_BagGuideButton", UIParent, "UIPanelButtonTemplate")
    b:SetSize(120, 22)
    b:SetText(L["Field Guide"])
    b:RegisterForClicks("AnyUp")
    b:SetScript("OnClick", ns.Protect(function()
        ns.Note("Field Guide from the bags")
        if ns.GuideWindow then ns.GuideWindow:Toggle() end
    end))
    b:Hide()
    bagButton, M.bagButton = b, b
    return b
end

function M.ShowBagButton()
    local window, ours
    if ns.db and ns.db.guideBagButton and ns.Guide and ns.Guide.active and not ns.IsGamepadUI() then
        window, ours = M.BagWindow()
    end
    if not window then
        if bagButton and bagButton:IsShown() then bagButton:Hide() end
        return
    end
    local b = BagButton()
    if b.on ~= window then
        b:SetParent(window)
        b:ClearAllPoints()
        if ours and window.money then b:SetPoint("RIGHT", window.money, "LEFT", -10, 0)
        else b:SetPoint("BOTTOMLEFT", window, "TOPLEFT", 6, 2) end
        if window.GetFrameLevel and b.SetFrameLevel then b:SetFrameLevel((window:GetFrameLevel() or 1) + 5) end
        b.on = window
    end
    if not b:IsShown() then b:Show() end
end

local bagSince = 0
local bagWatch = CreateFrame("Frame")
bagWatch:SetScript("OnUpdate", ns.Protect(function(_, dt)
    bagSince = bagSince + dt
    if bagSince < 0.25 then return end
    bagSince = 0
    M.ShowBagButton()
end))

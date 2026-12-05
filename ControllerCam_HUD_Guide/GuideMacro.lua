-- ControllerCam HUD: the Field Guide (its macro).
-- With a controller the way into the guide is a button on your bar. So the guide makes one macro ("/cchud guide")
-- and puts it on the first empty place of the gamepad bars, once on each character. /cchud guidebar does it again.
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
    tip = "once on each character, a Field Guide macro goes into the first empty place on your gamepad bars; nothing on them is moved or written over, and if you take it off it stays off (/cchud guidebar puts it there again)",
})
ns.RegisterSaved("guideMacroDone", function(old)
    local out = {}
    for who, yes in pairs(type(old) == "table" and old or {}) do
        if type(who) == "string" and yes then out[who] = true end
    end
    return out
end)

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

-- Puts it on the first empty place. Returns what happened: "placed" (and the place), "there" (it is on your bars
-- already), "full", "nobars", "nomacro", "combat", "cursor" (you hold something) or "refused"
function M.Put()
    if InCombatLockdown() then return "combat" end
    local places = M.Places()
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
    nobars = L["This game has no gamepad bars to put the Field Guide on. Its macro or key binding opens it."],
    nomacro = L["No room for another macro, so the Field Guide has no button yet."],
    combat = L["Your bars can't be changed in a fight. Try again after it."],
    cursor = L["Put down what you're holding first."],
    refused = L["The game would not put the Field Guide on your bar."],
}

-- Done and said. asked: you asked for it (every answer is said); by itself only what you should know is said
function M.Do(asked)
    local what, place = M.Put()
    ns.Note("guide macro: %s%s", what, place and (" (page %d, place %d)"):format(place.page, place.id) or "")
    M.last = what .. (place and (" page %d place %d"):format(place.page, place.id) or "")
    if what == "placed" then
        ns.Say(L["The Field Guide is on your bar, page %d: %s."]:format(place.page, M.Words(place)))
    elseif asked then
        if what == "there" then
            ns.Say(L["The Field Guide is already on your bar, page %d: %s."]:format(place.page, M.Words(place)))
        else
            ns.Say(SAID[what])
        end
    elseif what == "full" then
        M.Macro()
        ns.Say(SAID.full)
    end
    if what == "placed" or what == "there" or what == "full" then ns.db.guideMacroDone[Who()] = true end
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
    if not (ns.Guide and ns.Guide.active and ns.db.guideMacro and ns.IsGamepadUI()) then return end
    if ns.db.guideMacroDone[Who()] or InCombatLockdown() then return end
    if #M.Places() == 0 then return end
    M.Do(false)
end

-- Looked at now and then until it has been done (a fight, or something on your cursor, only puts it off)
local watch, since, tries = CreateFrame("Frame"), -M.WAIT, 0
watch:SetScript("OnUpdate", ns.Protect(function(_, dt)
    since = since + dt
    if since < 3 then return end
    since = 0
    if tries >= 5 or not ns.db then return end
    if InCombatLockdown() or Call(G("GetCursorInfo")) ~= nil then return end
    if ns.Guide and ns.Guide.active and ns.db.guideMacro and ns.IsGamepadUI() and not ns.db.guideMacroDone[Who()] then
        tries = tries + 1
        M.First()
    end
end))

ns.RegisterCommand("guidebar", function() M.Do(true) end, "/cchud guidebar",
    "put the Field Guide's button on the first empty place of your gamepad bars (nothing on them is moved or written over)")

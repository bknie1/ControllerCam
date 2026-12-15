-- ControllerCam HUD: quest items, one press away.
-- Some quests hand you an item to use on something ("use the Tainted Meat on a boar"). With mouse and keyboard the
-- game's quest list puts a small button beside such a quest; the Gamepad UI gives no way to press it. So:
--   * The item (one at a time) sits above your bars like the game's extra action button: its icon, how many you
--     have, its cooldown, and the press that uses it. A click uses it too, and a right-click switches.
--   * The press is the game's own: once on each character a "Quest Item" macro goes into the first empty place of
--     your gamepad bars (as the Field Guide's does: nothing moved or written over; taken off, it stays off). Its
--     button shows the item, and the game uses it on your target, or on you, as the item needs. Never into the
--     cluster the game's stance bar (or possess bar) stands in for: in a form, an aura or Stealth that cluster is
--     the form's own, and its press does the form's ability (the user, 2026-12-13: LT + A was the item and a
--     Paladin aura's button at once). A macro of ours found there moves to a free place, once, out of a fight.
--   * No button of the controller is taken: in play every one of them is the game's (the face buttons, the d-pad,
--     the shoulders and triggers through its own bindings; L3 is auto-run, R3 the ping). The two key bindings
--     (the game's key bindings, under AddOns) are yours to set, on whatever you have free.
-- Only where it is wanted: an item shows while you are close to its quest's place (within QI.NEAR yards; only when
-- the game has no place for the quest, anywhere in the zone whose map shows it) or while your target is what its
-- quest names. An item for a quest elsewhere (a dungeon's, or across the zone) stays in your bags until you get there.
-- Which item, when there are several of those: the one you chose (right-click, the Next key, /cchud questitem
-- next) while it is still there; else the quest you focus; else the quest that names your target; else the
-- nearest quest; else one you track; else the one you got last.
-- In a fight nothing of it can change: the macro and the button are the game's protected kind, which only change
-- out of combat. The item that was shown when the fight began stays (its count and cooldown keep up); a switch
-- asked for in a fight is made the moment it ends.
-- With mouse and keyboard the game's own quest list already shows the button: while it shows this very item, ours
-- steps aside (its key binding still works).

local ADDON, ns = ...
local L = ns.L

local QI = { list = {}, shown = nil, why = nil, placed = "not tried", told = false }
ns.QuestItems = QI

QI.MACRO = "Quest Item"                -- (the macro's name: the game takes sixteen letters)
QI.ICON = 134400                       -- a question mark, while there is no item (the macro shows the item's own)
QI.BUTTON = "ControllerCamHUD_QuestItem"
QI.SIZE = 46
QI.UP = 50                             -- above the middle of the gamepad bars (between the stance and pet buttons)
QI.EVERY = 3                           -- seconds between looks while nothing happens (distances change as you go)
QI.SOON = 0.2                          -- an event's look waits this long, so a burst of them is looked at once
QI.KEEP_SEEN = 60                      -- quests remembered for "the one you got last"
QI.NEAR = 200                          -- yards from a quest's place on the map that count as "here"
QI.LEAVE = 260                         -- and once here, how far before it is not (no flicker on the edge)

ns.RegisterSetting({
    key = "questButton", kind = "boolean", default = true, command = "questbutton", section = "Quests",
    label = "Quest item button",
    tip = "the item a quest asks you to use (on boars, say) appears above your bars with the button that uses it, while you are in the quest's area or your target is the one it names; with several, the quest you focus or the one naming your target comes first",
})
ns.RegisterSetting({
    key = "questButtonBar", kind = "boolean", default = true, command = "questbuttonbar", section = "Quests",
    label = "Quest item on your gamepad bar",
    tip = "once on each character, a Quest Item macro goes into the first empty place of your gamepad bars, so the item works with a press, in a fight too; nothing is moved or written over, and if you take it off it stays off (/cchud questitem bar puts it back)",
})
ns.RegisterSaved("questItemBarDone", function(old)
    local out = {}
    for who, yes in pairs(type(old) == "table" and old or {}) do
        if type(who) == "string" and yes then out[who] = true end
    end
    return out
end)
ns.RegisterSaved("questItemSeen", function(old)
    local out = {}
    for id, at in pairs(type(old) == "table" and old or {}) do
        if type(id) == "number" and type(at) == "number" then out[id] = at end
    end
    return out
end)

local function G(name) return rawget(_G, name) end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok or ns.IsSecret(a) then return nil end
    return a, b, c, d
end
local function Who()
    return (ns.Inventory and ns.Inventory.Me and ns.Inventory.Me()) or "?"
end

---------------------------------------------------------------------------
-- What the game says
---------------------------------------------------------------------------
local function ItemID(link)
    if type(link) == "number" then return link end
    if type(link) ~= "string" then return nil end
    local id = C_Item and C_Item.GetItemInfoInstant and Call(C_Item.GetItemInfoInstant, link)
    return tonumber(id) or tonumber(link:match("item:(%d+)"))
end

function QI.Count(id)
    local n = (C_Item and C_Item.GetItemCount and Call(C_Item.GetItemCount, id)) or Call(G("GetItemCount"), id)
    return tonumber(n) or 0
end

local function Cooldown(id)
    local fn = (C_Container and C_Container.GetItemCooldown) or G("GetItemCooldown")
    local start, duration = Call(fn, id)
    return tonumber(start) or 0, tonumber(duration) or 0
end

local function Ask(name, id)
    local fn = C_QuestLog and C_QuestLog[name]
    return Call(fn, id)
end

local function Done(info)
    local c = info.isComplete
    if c == true or c == 1 then return true end
    return (Ask("IsComplete", info.questID) == true or Ask("ReadyForTurnIn", info.questID) == true) and true or false
end

-- Every quest item you hold: { item, quest, title, index, icon, count }, one per item, in the log's order
function QI.Find()
    local out, have = {}, {}
    local special = G("GetQuestLogSpecialItemInfo")
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo and special) then return out end
    -- (the game gives two counts, entries and quests: only the first, or the second is taken for a number base)
    for i = 1, tonumber((Call(C_QuestLog.GetNumQuestLogEntries))) or 0 do
        local info = Call(C_QuestLog.GetInfo, i)
        if type(info) == "table" and not info.isHeader and type(info.questID) == "number" then
            local link, icon, _, whenDone = Call(special, i)
            local id = link and ItemID(link)
            if id and not have[id] and (whenDone or not Done(info)) then
                local count = QI.Count(id)
                if count > 0 then
                    have[id] = true
                    out[#out + 1] = { item = id, quest = info.questID, title = info.title or "?", index = i,
                                      icon = icon, count = count, link = link }
                end
            end
        end
    end
    return out
end

-- A unit's name, if it is something you could use an item on (not you)
local function NameOf(unit)
    local ok, there = pcall(UnitExists or function() return false end, unit)
    if not (ok and ns.Yes(there)) then return nil end
    if UnitIsUnit and ns.Yes(Call(UnitIsUnit, unit, "player")) then return nil end
    local name = ns.Plain(Call(UnitName, unit))
    return type(name) == "string" and name ~= "" and name or nil
end

-- What you are aimed at: your target, and what the controller's soft targeting has picked out
QI.AIMED = { "target", "softenemy", "softinteract" }
local function Aimed()
    local out, have = {}, {}
    for _, unit in ipairs(QI.AIMED) do
        local name = NameOf(unit)
        if name and not have[name] then have[name] = true; out[#out + 1] = name end
    end
    return out
end

-- Does a quest's objective name this? ("Mottled Boar slain", "Use the meat on a Mottled Boar")
local function Names(quest, name)
    local list = Ask("GetQuestObjectives", quest)
    if type(list) ~= "table" then return false end
    name = name:lower()
    for _, o in ipairs(list) do
        if type(o) == "table" and type(o.text) == "string" and not ns.IsSecret(o.text)
                and o.text:lower():find(name, 1, true) then
            return true
        end
    end
    return false
end

-- How far a quest's place is (squared yards), and whether it is on this continent (false: the number means little).
-- 0 is the game not knowing (as Quests.lua reads it), not "right here".
local function Far(quest)
    local sq, continent = Ask("GetDistanceSqToQuest", quest)
    return (type(sq) == "number" and sq > 0) and sq or nil, continent
end

-- The quests the game puts on the map of the zone you are in
local function OnThisMap()
    local set = {}
    local map = C_Map and C_Map.GetBestMapForUnit and Call(C_Map.GetBestMapForUnit, "player")
    local list = map and Ask("GetQuestsOnMap", map)
    if type(list) ~= "table" then return set end
    for _, q in ipairs(list) do
        if type(q) == "table" and type(q.questID) == "number" then set[q.questID] = true end
    end
    return set
end

-- Is this item wanted here? "target" (your target is what its quest names), "near" (you are close to its quest's
-- place), "zone" (the game has no place for it, but puts it on this zone's map), or nil: somewhere else. When the
-- game knows the place, only that counts: the rest of the zone (its flight point, say) is not where the item goes.
QI.near = {}
function QI.Here(e, map, names)
    for _, name in ipairs(names or {}) do
        if Names(e.quest, name) then return "target", name end
    end
    local sq, continent = Far(e.quest)
    if sq then
        local yards = QI.near[e.quest] and QI.LEAVE or QI.NEAR
        if continent ~= false and sq <= yards * yards then return "near" end
        return nil
    end
    if type(map) == "function" then map = map() end              -- (asked only when an item needs the zone)
    if map and map[e.quest] then return "zone" end
    return nil
end

-- Which of them, and why (list: the ones wanted here; all: every one you hold, so a choice of yours is kept
-- while you are away from its quest)
function QI.Choose(list, all)
    if QI.mine then
        for _, e in ipairs(list) do if e.item == QI.mine then return e, "chosen" end end
        local held = false
        for _, e in ipairs(all or list) do if e.item == QI.mine then held = true end end
        if not held then QI.mine = nil end                       -- (gone: its quest done, or the item used up)
    end
    if #list == 0 then return nil, nil end
    local focus = ns.Quests and ns.Quests.Focused and ns.Quests.Focused()
    for _, e in ipairs(list) do if e.quest == focus then return e, "focused" end end
    for _, e in ipairs(list) do if e.here == "target" then return e, "target" end end
    local best, bestFar
    for _, e in ipairs(list) do
        local d = Far(e.quest)
        if d and (not bestFar or d < bestFar) then best, bestFar = e, d end
    end
    if best then return best, "nearest" end
    for _, e in ipairs(list) do
        if Ask("GetQuestWatchType", e.quest) ~= nil then return e, "tracked" end
    end
    local seen = ns.db and ns.db.questItemSeen or {}
    best = list[1]
    for _, e in ipairs(list) do
        local a, b = seen[e.quest] or 0, seen[best.quest] or 0
        if a > b or (a == b and e.quest > best.quest) then best = e end
    end
    return best, "recent"
end

-- When each quest's item was first seen (for "the one you got last"); only the last few are kept
local function Remember(list)
    local seen = ns.db.questItemSeen
    local now = time and time() or 0
    for _, e in ipairs(list) do if not seen[e.quest] then seen[e.quest] = now end end
    local all = {}
    for id, at in pairs(seen) do all[#all + 1] = { id, at } end
    if #all > QI.KEEP_SEEN then
        table.sort(all, function(a, b) return a[2] > b[2] end)
        for i = QI.KEEP_SEEN + 1, #all do seen[all[i][1]] = nil end
    end
end

---------------------------------------------------------------------------
-- The macro on your gamepad bar (the press that uses it, in a fight too)
---------------------------------------------------------------------------
local PAGES, PER_PAGE, PER_BAR = 3, 32, 8
local HOLD = { [0] = {}, { "PADLTRIGGER" }, { "PADRTRIGGER" }, { "PADLTRIGGER", "PADRTRIGGER" } }
local PRESS = { "PADDLEFT", "PADDUP", "PADDRIGHT", "PADDDOWN", "PAD3", "PAD4", "PAD2", "PAD1" }

-- The cluster the game's stance bar or possess bar stands in for (its setting "Page1LeftBar": page 1, the left
-- trigger's), as { page, bar } pairs; bar 0 is no trigger, 1 the left, 2 the right, 3 both (the game's Top, Left,
-- Right and Bottom bars)
local CLUSTER = { Top = 0, Left = 1, Right = 2, Bottom = 3 }
QI.OVERRIDES = { "GamepadStanceBarOverride", "GamepadPossessBarOverride" }
function QI.Overridden()
    local out = {}
    for _, cvar in ipairs(QI.OVERRIDES) do
        local value = tonumber(ns.Plain(Call(G("GetCVar"), cvar)))
        local names = type(Enum) == "table" and Enum[cvar]
        for name, v in pairs(type(names) == "table" and names or {}) do
            local page, bar = tostring(name):match("^Page(%d+)(%a+)Bar$")
            if v == value and page and CLUSTER[bar] then
                out[#out + 1] = { page = tonumber(page), bar = CLUSTER[bar], by = cvar }
            end
        end
    end
    return out
end

-- Is this place under one of them? (then its press is not always the macro's) Gives the setting's name
function QI.Covered(place)
    local bar = math.floor((place.id - 1) / PER_BAR)
    for _, o in ipairs(QI.Overridden()) do
        if o.page == place.page and o.bar == bar then return o.by end
    end
end

-- Every place of the gamepad bars a macro can go, in order: { storage, page, id } (the game's own sums)
function QI.Places()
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

-- The page it goes on: the one your bars open on. A press on another page uses it only while that page is turned
-- to; on page 1 the same buttons are something else (the user, 2026-12-14: it sat on page 2, and LT + A cast
-- Consecrate)
QI.HOME = 1

-- The buttons that press a place, as your controller shows them ("LT + X"; "Page 2: LT + X" off page 1)
function QI.Words(place)
    local bar, at = math.floor((place.id - 1) / PER_BAR), (place.id - 1) % PER_BAR + 1
    local keys = { unpack(HOLD[bar] or {}) }
    keys[#keys + 1] = PRESS[at]
    local parts = {}
    for _, key in ipairs(keys) do parts[#parts + 1] = ns.KeyText and ns.KeyText(key) or key end
    local words = table.concat(parts, " + ")
    if place.page ~= QI.HOME then return L["Page %d: %s"]:format(place.page, words) end
    return words
end

local function Ours(slot)
    if Call(G("GetActionText"), slot) == QI.MACRO then return true end
    local kind, id = Call(G("GetActionInfo"), slot)
    return kind == "macro" and Call(G("GetMacroInfo"), id) == QI.MACRO
end

local function Empty(slot)
    local ok, a = pcall(G("HasAction") or function() return true end, slot)
    if not ok or ns.IsSecret(a) or a then return false end        -- (not sure it is empty: it is not)
    return Call(G("GetActionInfo"), slot) == nil
end

-- Where the macro sits on your bars now (it may have been moved), or nil
function QI.Place()
    for _, place in ipairs(QI.Places()) do
        if Ours(place.storage) then return place end
    end
end

function QI.Body(id)
    if id then return "#showtooltip\n/use item:" .. id end
    return "#showtooltip\n/cchud questitem"
end

-- The macro's index, made when it is not there (among this character's own: each has its own quests)
function QI.Macro(make)
    local index = Call(G("GetMacroIndexByName"), QI.MACRO)
    if type(index) == "number" and index > 0 then return index end
    if not make then return nil end
    local all, own = Call(G("GetNumMacros"))
    local perCharacter = (tonumber(own) or 0) < (G("MAX_CHARACTER_MACROS") or 18)
    if not perCharacter and (tonumber(all) or 0) >= (G("MAX_ACCOUNT_MACROS") or 120) then return nil end
    Call(G("CreateMacro"), QI.MACRO, QI.ICON, QI.Body(QI.shown and QI.shown.item), perCharacter or nil)
    index = Call(G("GetMacroIndexByName"), QI.MACRO)
    return (type(index) == "number" and index > 0) and index or nil
end

-- The macro uses the item shown (out of a fight: the game refuses a change to a macro in one)
function QI.Point()
    if InCombatLockdown() then return false end
    local index = QI.Macro(false)
    if not index then return false end
    local body = QI.Body(QI.shown and QI.shown.item)
    local _, _, now = Call(G("GetMacroInfo"), index)
    if now == body then return false end
    Call(G("EditMacro"), index, QI.MACRO, QI.ICON, body)
    ns.Note("quest item: the bar macro now %s", body:gsub("\n", " "))
    return true
end

-- The first empty place on page 1 that no stance or possess bar stands over, or nil
local function Free(places)
    for _, place in ipairs(places) do
        if place.page == QI.HOME and Empty(place.storage) and not QI.Covered(place) then return place end
    end
end

-- Not where its press always uses it: under a stance bar, or on another page
function QI.Astray(place)
    return place ~= nil and (place.page ~= QI.HOME or QI.Covered(place) ~= nil)
end

-- Ours astray: moved to a free place (once each time the HUD loads). "moved" and the place, or nil
local function MoveOut(there, places)
    if not QI.Astray(there) or QI.moveTried then return nil end
    QI.moveTried = true
    if Call(G("GetCursorInfo")) ~= nil then return nil end
    local free = Free(places)
    if not free then return nil end
    Call(G("PickupAction"), there.storage)
    if Call(G("GetCursorInfo")) == nil then return nil end
    Call(G("PlaceAction"), free.storage)
    if Call(G("GetCursorInfo")) ~= nil then                      -- (refused: back where it was)
        Call(G("PlaceAction"), there.storage)
        Call(G("ClearCursor"))
        return nil
    end
    if not Ours(free.storage) then return nil end
    ns.Note("quest item: moved from page %d place %d (under %s) to page %d place %d", there.page, there.id,
        tostring(QI.Covered(there) or "no stance bar"), free.page, free.id)
    QI.movedFrom = there
    return "moved", free
end

-- Puts it on the first empty place. Returns "placed" (and the place), "moved" (out from under a stance bar),
-- "there", "full", "nobars", "nomacro", "combat", "cursor" (you hold something) or "refused"
function QI.Put()
    if InCombatLockdown() then return "combat" end
    local places = QI.Places()
    if #places == 0 then return "nobars" end
    local there = QI.Place()
    if there then
        local moved, to = MoveOut(there, places)
        if moved then return moved, to end
        return "there", there
    end
    if Call(G("GetCursorInfo")) ~= nil then return "cursor" end    -- (what you hold is yours: left on the cursor)
    local free = Free(places)
    if not free then return "full" end
    local index = QI.Macro(true)
    if not index then return "nomacro" end
    QI.Point()
    Call(G("PickupMacro"), index)
    if Call(G("GetCursorInfo")) == nil then return "refused" end
    Call(G("PlaceAction"), free.storage)
    if Call(G("GetCursorInfo")) ~= nil then
        if Ours(free.storage) then Call(G("PlaceAction"), free.storage) end
        Call(G("ClearCursor"))
        return "refused"
    end
    if not Ours(free.storage) then return "refused" end
    return "placed", free
end

local SAID = {
    full = L["No empty place on your gamepad bars. The Quest Item macro is in your macros: put it where you like."],
    nobars = L["This game has no gamepad bars here. Click the quest item, or set a key for it in the game's key bindings."],
    nomacro = L["No room for another macro, so the quest item has no button on your bar."],
    combat = L["Your bars can't be changed in a fight. Try again after it."],
    cursor = L["Put down what you're holding first."],
    refused = L["The Quest Item could not be put on your bar."],
}

function QI.Bar(asked)
    local what, place = QI.Put()
    QI.placed = what .. (place and (" page %d place %d"):format(place.page, place.id) or "")
    ns.Note("quest item: bar macro %s", QI.placed)
    if what == "placed" then
        ns.Say(L["The quest item is on your bar, page %d: %s."]:format(place.page, QI.Words(place)))
    elseif what == "moved" and QI.movedFrom and QI.movedFrom.page ~= QI.HOME then
        ns.Say(L["The quest item moved to page 1: %s. On page %d it only worked while that page was showing."]
            :format(QI.Words(place), QI.movedFrom.page))
    elseif what == "moved" then
        ns.Say(L["The quest item moved to page %d: %s. In a form or aura the game's stance bar takes over the buttons it was on."]
            :format(place.page, QI.Words(place)))
    elseif asked then
        if what == "there" then
            ns.Say(L["The quest item is already on your bar, page %d: %s."]:format(place.page, QI.Words(place)))
        else
            ns.Say(SAID[what])
        end
    elseif what == "full" then
        QI.Macro(true)
        QI.Point()
        ns.Say(SAID.full)
    end
    if what == "placed" or what == "moved" or what == "there" or what == "full" then
        ns.db.questItemBarDone[Who()] = true
    end
    return what, place
end

---------------------------------------------------------------------------
-- The button above your bars
---------------------------------------------------------------------------
local button

local function Tip(self)
    local tip = ns.Tooltip and ns.Tooltip.Own()
    local e = QI.shown
    if not (tip and e) then return end
    tip:SetOwner(self, "ANCHOR_TOP")
    if tip.SetHyperlink then pcall(tip.SetHyperlink, tip, "item:" .. e.item) end
    tip:AddLine(e.title, 1, 0.82, 0)
    if #QI.list > 1 then tip:AddLine(L["Right-click: the next quest item"], 0.7, 0.7, 0.7) end
    tip:Show()
end

local function Button()
    if button then return button end
    local ok, b = pcall(CreateFrame, "Button", QI.BUTTON, UIParent, "SecureActionButtonTemplate")
    if not ok or not b then return nil end
    button = b
    QI.button = b
    if b.RegisterForClicks then pcall(b.RegisterForClicks, b, "AnyUp", "AnyDown") end
    b:SetSize(QI.SIZE, QI.SIZE)
    b:SetFrameStrata("MEDIUM")
    b:SetAttribute("type", "item")
    b:SetAttribute("type2", "macro")                              -- right-click: the next one (a slash command)
    b:SetAttribute("macrotext2", "/cchud questitem next")
    b.edge = b:CreateTexture(nil, "BACKGROUND")                    -- a thin dark edge, as the game's buttons have
    b.edge:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.edge:SetSize(QI.SIZE + 4, QI.SIZE + 4)
    b.edge:SetColorTexture(0, 0, 0, 0.8)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    if b.icon.SetTexCoord then b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
    local okC, cd = pcall(CreateFrame, "Cooldown", nil, b, "CooldownFrameTemplate")
    if okC and cd then cd:SetAllPoints(); b.cooldown = cd end
    b.count = ns.FontString and ns.FontString(b, 12, "RIGHT") or b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 3)
    b.press = ns.FontString and ns.FontString(b, 10, "CENTER") or b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.press:SetPoint("TOP", b, "BOTTOM", 0, -3)
    b.many = ns.FontString and ns.FontString(b, 9, "LEFT") or b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.many:SetPoint("BOTTOMLEFT", b, "TOPRIGHT", -8, -6)
    b:SetScript("OnEnter", ns.Protect(Tip))
    b:SetScript("OnLeave", ns.Protect(function()
        local tip = ns.Tooltip and ns.Tooltip.Own()
        if tip then tip:Hide() end
    end))
    b:Hide()
    return b
end

-- The press that uses it, as you would make it here: the macro's place with the controller, your key otherwise
function QI.PressText()
    if ns.IsGamepadUI() then
        local place = QI.Place()
        if place then return QI.Words(place), place end
    end
    local key = GetBindingKey and Call(GetBindingKey, "CLICK " .. QI.BUTTON .. ":LeftButton")
    if type(key) == "string" and key ~= "" then return ns.KeyText and ns.KeyText(key) or key end
    return nil
end

-- What changes in a fight too: the count, the cooldown, the colour (out of range, can't be used now)
function QI:Look()
    local b, e = button, self.shown
    if not (b and e) then return end
    local n = QI.Count(e.item)
    b.count:SetText(n > 1 and tostring(n) or "")
    if b.cooldown then
        local start, duration = Cooldown(e.item)
        if duration > 0 then b.cooldown:SetCooldown(start, duration) else b.cooldown:SetCooldown(0, 0) end
    end
    local usable = n > 0
    local fn = (C_Item and C_Item.IsUsableItem) or G("IsUsableItem")
    if usable and fn then usable = Call(fn, e.item) ~= false end
    local range = (C_Item and C_Item.IsItemInRange) or G("IsItemInRange")
    local near = true
    -- (asked out of a fight, or of an enemy: newer clients refuse an addon the range to a friend in a fight)
    local ask = range and UnitExists and ns.Yes(UnitExists("target"))
        and (not InCombatLockdown() or (UnitCanAttack and ns.Yes(UnitCanAttack("player", "target"))))
    if ask then near = Call(range, e.item, "target") ~= false end
    if not usable then b.icon:SetVertexColor(0.4, 0.4, 0.4)
    elseif not near then b.icon:SetVertexColor(0.9, 0.3, 0.3)
    else b.icon:SetVertexColor(1, 1, 1) end
end

-- Is the game's own quest list showing this very item's button? (mouse and keyboard: then ours steps aside)
QI.TRACKERS = { "QuestObjectiveTracker", "CampaignQuestObjectiveTracker", "BonusObjectiveTracker",
                "WorldQuestObjectiveTracker" }
function QI.GameShows(e)
    if not e then return false end
    for _, name in ipairs(QI.TRACKERS) do
        local module = G(name)
        local used = type(module) == "table" and rawget(module, "usedRightEdgeFrames")
        if type(used) == "table" then
            for _, f in pairs(used) do
                if type(f) == "table" and ns.Yes(Call(f.IsVisible, f)) then
                    local index = Call(f.GetAttribute, f, "questLogIndex") or rawget(f, "questLogIndex")
                    if index == e.index then return true end
                end
            end
        end
    end
    for i = 1, 25 do                                             -- (the older quest list: WatchFrameItem1, 2, ...)
        local f = G("WatchFrameItem" .. i)
        if type(f) ~= "table" then break end
        if ns.Yes(Call(f.IsVisible, f)) and Call(f.GetID, f) == e.index then return true end
    end
    return false
end

-- Where it sits: above the middle of the gamepad bars, or where the game's extra button sits with the mouse
local function Middle(f)
    if type(f) ~= "table" or not f.GetCenter then return nil end
    local x, y = Call(f.GetCenter, f)
    if type(x) ~= "number" or type(y) ~= "number" or (x == 0 and y == 0) then return nil end
    local s = Call(f.GetEffectiveScale, f) or 1
    return x * s, y * s
end

function QI.Spot()
    local s = Call(UIParent.GetEffectiveScale, UIParent) or 1
    if ns.IsGamepadUI() then
        local x, y = Middle(G("GamepadMainActionBarFramePageUnit"))
        if x then return "BOTTOMLEFT", x / s, y / s + QI.UP, "bars" end
    end
    local extra = G("ExtraAbilityContainer") or G("ExtraActionBarFrame")
    local x, y = Middle(extra)
    if x then
        local busy = ns.ShownPlain(G("ExtraActionBarFrame")) or ns.ShownPlain(G("ZoneAbilityFrame"))
        return "BOTTOMLEFT", x / s - (busy and QI.SIZE * 1.6 or 0), y / s, busy and "beside the extra button" or "extra"
    end
    return "BOTTOM", 0, 200, "bottom"
end

-- Everything that only changes out of a fight: which item, the macro, the button's item, shown or not, its place
function QI:Settle()
    if InCombatLockdown() then self.waiting = true; return end
    self.waiting = nil
    local run = self.active
    local e = run and self.best or nil
    local changed = (e and e.item) ~= (self.shown and self.shown.item)
    self.shown = e
    if run and ns.db.questButtonBar and ns.IsGamepadUI() and e then
        if not ns.db.questItemBarDone[Who()] then
            QI.Bar(false)
        elseif not QI.moveTried then                            -- (placed before under what a form takes over)
            if QI.Astray(QI.Place()) then QI.Bar(false) end
        end
    end
    if run then QI.Point() end
    if not e then
        if button and button:IsShown() then button:Hide() end
        self.hidden = run and "no quest item" or "off"
        return
    end
    local b = Button()
    if not b then return end
    if b:GetAttribute("item") ~= "item:" .. e.item then b:SetAttribute("item", "item:" .. e.item) end
    local icon = e.icon or (C_Item and C_Item.GetItemIconByID and Call(C_Item.GetItemIconByID, e.item))
    b.icon:SetTexture(icon)
    local press = QI.PressText()
    b.press:SetText(press or "")
    b.many:SetText(#self.list > 1 and ("%d/%d"):format(self.at or 1, #self.list) or "")
    local point, x, y, where = QI.Spot()
    b:ClearAllPoints()
    b:SetPoint(point, UIParent, point, x, y)
    self.where = where
    local doubled = not ns.IsGamepadUI() and QI.GameShows(e)
    self.hidden = doubled and "the game's quest list shows it" or nil
    if doubled then b:Hide() else b:Show() end
    self:Look()
    if changed then ns.Note("quest item: %d (%s) shown, %s", e.item, tostring(e.title), tostring(self.why)) end
    if not doubled and not ns.db.questItemTold then self:Tell(press) end
end

-- Once: which button it is, and why it is there
function QI:Tell(press)
    local e = self.shown
    if not e then return end
    ns.db.questItemTold = true
    local name = (C_Item and C_Item.GetItemInfo and Call(C_Item.GetItemInfo, e.item)) or e.title
    if ns.IsGamepadUI() and press then
        ns.Say(L["Quest item: press %s to use %s, on your target when it needs one. It's a button on your gamepad bar, so it works in a fight too."]
            :format(press, name))
    else
        ns.Say(L["Quest item: click %s above your bars to use it, on your target when it needs one. Or set a key for it in the game's key bindings."]
            :format(name))
    end
    if #self.list > 1 then
        ns.Say(L["To switch between them: right-click it, or set a key for Next quest item in the game's key bindings."])
    end
end

---------------------------------------------------------------------------
-- Looking: on the game's events (a little later, all at once) and every few seconds
---------------------------------------------------------------------------
-- The ones wanted here (each marked with why: e.here), and which quests you are near now
function QI.Wanted(all)
    local names, out, near, map = Aimed(), {}, {}, nil
    local function Zone()                                         -- the zone's quest list, once, and only if wanted
        if map == nil then map = OnThisMap() end
        return map
    end
    for _, e in ipairs(all) do
        e.here, e.aimed = QI.Here(e, Zone, names)
        if e.here then out[#out + 1] = e end
        if e.here == "near" then near[e.quest] = true end
    end
    QI.near = near
    return out
end

local ELSEWHERE = L["Your quest items are for other places. Each one appears where its quest is, or when your target is the one its quest names."]

function QI:Refresh()
    if not self.active then
        self.all, self.list, self.best, self.why = {}, {}, nil, nil
        self:Settle()
        return
    end
    self.all = QI.Find()
    Remember(self.all)
    self.list = QI.Wanted(self.all)
    self.best, self.why = QI.Choose(self.list, self.all)
    self.at = nil
    for i, e in ipairs(self.list) do if self.best and e.item == self.best.item then self.at = i end end
    if InCombatLockdown() then
        self.waiting = (self.best and self.best.item) ~= (self.shown and self.shown.item) or nil
        self:Look()
        return
    end
    self:Settle()
end

-- The next one (your choice, kept while it is there)
function QI:Next()
    if not self.active then return false end
    if InCombatLockdown() then
        self.nextLater = true
        ns.Say(L["The quest item switches after the fight. Buttons can't change during a fight."])
        return false
    end
    self.all = QI.Find()
    self.list = QI.Wanted(self.all)
    if #self.all == 0 then ns.Say(L["No quest item in your bags right now."]); return false end
    if #self.list == 0 then ns.Say(ELSEWHERE); return false end
    local cur = self.shown and self.shown.item
    local at = 0
    for i, e in ipairs(self.list) do if e.item == cur then at = i end end
    local e = self.list[at % #self.list + 1]
    self.mine = e.item
    self:Refresh()
    if #self.list > 1 then ns.Say(L["Quest item now: %s (%s)."]:format(
        (C_Item and C_Item.GetItemInfo and Call(C_Item.GetItemInfo, e.item)) or tostring(e.item), e.title)) end
    return true
end
function ControllerCamHUD_QuestItemNext() QI:Next() end
BINDING_NAME_CCHUD_QUESTITEMNEXT = L["Next quest item"]
_G["BINDING_NAME_CLICK " .. QI.BUTTON .. ":LeftButton"] = L["Use the quest item shown above your bars"]

local soon, last = nil, 0
local watcher = CreateFrame("Frame")
watcher:SetScript("OnUpdate", ns.Protect(function()
    if not QI.active then return end
    local now = GetTime()
    if (soon and now >= soon) or now - last >= QI.EVERY then
        soon, last = nil, now
        QI:Refresh()
    elseif button and QI.shown and now - (QI.looked or 0) >= 0.2 then
        QI.looked = now
        QI:Look()
    end
end))
QI.EVENTS = { "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "QUEST_WATCH_LIST_CHANGED",
              "SUPER_TRACKING_CHANGED", "BAG_UPDATE_DELAYED", "BAG_UPDATE_COOLDOWN", "PLAYER_TARGET_CHANGED",
              "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "UPDATE_BINDINGS", "ACTIONBAR_SLOT_CHANGED",
              "UPDATE_MACROS", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "PLAYER_ENTERING_WORLD",
              "PLAYER_SOFT_ENEMY_CHANGED", "PLAYER_SOFT_INTERACT_CHANGED" }
for _, event in ipairs(QI.EVENTS) do pcall(watcher.RegisterEvent, watcher, event) end
watcher:SetScript("OnEvent", ns.Protect(function(_, event)
    if not QI.active then return end
    if event == "PLAYER_REGEN_DISABLED" then
        QI.fight = (QI.fight or 0) + 1
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then                     -- what waited for the fight to end, now
        if QI.nextLater then QI.nextLater = nil; QI:Next() else QI:Refresh() end
        return
    end
    if event == "BAG_UPDATE_COOLDOWN" then QI:Look(); return end
    if event == "UPDATE_MACROS" or event == "ACTIONBAR_SLOT_CHANGED" then
        if not soon then soon = GetTime() + QI.SOON end         -- (the macro may have been moved: its press)
        return
    end
    soon = GetTime() + QI.SOON
end))

function QI:Apply(run)
    local want = run and ns.db.questButton and true or false
    if self.active ~= want then ns.Note("quest item: %s", want and "on" or "off") end
    self.active = want
    if not self.listed and ns.Debug and type(ns.Debug.SECTIONS) == "table" then      -- (in the debug reports)
        self.listed = true
        table.insert(ns.Debug.SECTIONS, { "quest items", function() return QI.Describe() end })
    end
    self:Refresh()
end

---------------------------------------------------------------------------
-- /cchud questitem [next | bar], and the debug report
---------------------------------------------------------------------------
ns.RegisterCommand("questitem", function(arg)
    arg = (arg or ""):lower()
    if arg == "next" then QI:Next(); return end
    if arg == "bar" then QI.Bar(true); return end
    if not QI.active then ns.Say(("%s: %s"):format(L["Quest item button"], ns.OnOff(false))); return end
    QI:Refresh()
    local e = QI.shown or QI.best
    if not e then ns.Say(#(QI.all or {}) > 0 and ELSEWHERE or L["No quest item in your bags right now."]); return end
    ns.Say(L["Quest item now: %s (%s)."]:format(
        (C_Item and C_Item.GetItemInfo and Call(C_Item.GetItemInfo, e.item)) or tostring(e.item), e.title))
end, "/cchud questitem [next | bar]", "the quest item shown above your bars: switch to the next, or put its button on your gamepad bar")

function QI.Describe()
    local out = {}
    out[#out + 1] = ("on %s, interface %s, in a fight %s, waiting for it to end %s"):format(tostring(QI.active),
        ns.IsGamepadUI() and "gamepad" or "mouse", tostring(InCombatLockdown() and true or false),
        tostring(QI.waiting or false))
    local found, all = {}, QI.all or {}
    for _, e in ipairs(all) do
        local sq, continent = Far(e.quest)
        found[#found + 1] = ("%d x%d for %s (quest %d, log %d): %s%s, %s"):format(e.item, e.count, tostring(e.title),
            e.quest, e.index, e.here and ("here, " .. e.here) or "elsewhere", e.aimed and (" (" .. e.aimed .. ")") or "",
            sq and ("%d yards%s"):format(math.floor(math.sqrt(sq) + 0.5), continent == false and ", other continent" or "")
            or "no distance")
    end
    out[#out + 1] = ("found %d, %d wanted here: %s"):format(#all, #QI.list,
        #found > 0 and table.concat(found, "; ") or "none")
    local e = QI.shown
    out[#out + 1] = ("shown: %s, because %s%s; button %s at %s%s"):format(e and tostring(e.item) or "none",
        tostring(QI.why), (QI.why == "target" and e and e.aimed) and (" (" .. e.aimed .. ")") or "",
        button and (button:IsShown() and "shown" or "hidden") or "not made", tostring(QI.where),
        QI.hidden and (", hidden: " .. QI.hidden) or "")
    local place = QI.Place()
    local index = QI.Macro(false)
    local _, _, body = Call(G("GetMacroInfo"), index or 0)
    out[#out + 1] = ("bar macro: %s; on the bar %s; last try %s; done for %s %s; body %s"):format(
        index and ("#" .. index) or "none", place and ("page %d place %d (%s%s)"):format(place.page, place.id,
        tostring(QI.Words(place)), QI.Covered(place) and (", under " .. QI.Covered(place)) or "") or "no", tostring(QI.placed), Who(), tostring(ns.db.questItemBarDone[Who()] or false),
        type(body) == "string" and body:gsub("\n", " ") or "?")
    local use = GetBindingKey and Call(GetBindingKey, "CLICK " .. QI.BUTTON .. ":LeftButton")
    local nextKey = GetBindingKey and Call(GetBindingKey, "CCHUD_QUESTITEMNEXT")
    out[#out + 1] = ("keys: use %s, next %s; told %s; fights seen %d"):format(tostring(use or "none"),
        tostring(nextKey or "none"), tostring(ns.db.questItemTold or false), QI.fight or 0)
    return out
end

ns.RegisterModule("questitems", QI)

-- ControllerCam HUD: each talent spec its own gamepad bar.
-- The classic action bar keeps a layout for each of your two specs; the gamepad bar's own storage (three sets of
-- 28 from slot 181, and eight for each stance from 281; see FormSets.lua) does not: switch spec and the same
-- actions stay on it. So here the whole gamepad bar is kept for each spec:
--   * while you play, what is on it is remembered for the spec you are in (a moment after any change);
--   * when the spec changes, what was remembered for the new one is put back, button by button, as dragging
--     does it (pick up, place). A spec seen for the first time starts with the bar as it stands.
-- A spec only changes out of combat, so nothing here needs the game's page turned (which the game refuses an
-- addon: FormSets.lua). Spells, items and macros are put back. A button holding anything else (a mount, an
-- equipment set) is left as it is, whichever spec you are in.

local ADDON, ns = ...
local L = ns.L

-- The sets' slots, the stances' (as far as the game calls them valid), and the waits: before looking after an
-- event (the game changes many buttons at once), and before a second try at what would not go on
local B = { FIRST = 181, LAST = 264, STANCE_FIRST = 281, STANCE_LAST = 344, WAIT = 0.5, AGAIN = 1.5, notes = {} }
ns.SpecBars = B

local function G(name) return rawget(_G, name) end
local function Pass(ok, ...)
    if ok then return ... end
end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    return Pass(pcall(fn, ...))
end

local function Note(fmt, ...)
    local line = fmt:format(...)
    B.notes[#B.notes + 1] = line
    if #B.notes > 10 then table.remove(B.notes, 1) end
    ns.Note("specbars: %s", line)
end

-- The spec you are in: the game's talent group (1 or 2), or nil where the game has none
function B.Group()
    local SI = G("C_SpecializationInfo")
    for _, fn in ipairs({ type(SI) == "table" and SI.GetActiveSpecGroup or false, G("GetActiveSpecGroup") or false,
                          G("GetActiveTalentGroup") or false }) do
        local n = ns.Plain(Call(fn))
        if type(n) == "number" and n >= 1 then return n end
    end
end

local PICKUP = {
    spell = function() return (C_Spell and C_Spell.PickupSpell) or G("PickupSpell") end,
    item = function() return (C_Item and C_Item.PickupItem) or G("PickupItem") end,
    macro = function() return G("PickupMacro") end,
}

function B.Available()
    return type(G("GetActionInfo")) == "function" and type(G("PlaceAction")) == "function"
        and type(G("PickupAction")) == "function" and B.Group() ~= nil
end

function B.On()
    return ns.db and ns.db.specBars and ns.ShouldRun() and B.Available() and true or false
end

ns.RegisterSetting({
    key = "specBars", kind = "boolean", default = true, command = "specbars", section = "Gamepad bars", basic = true,
    label = "Each spec its own gamepad bar",
    tip = "the game keeps one gamepad bar for both of your specs; with this, the whole bar (all three sets and each form's own actions) is remembered for each spec and put back when you switch, so you never rearrange it by hand",
    available = function() return B.Available() end,
})

-- What is kept: { ["Name-Realm"] = { last = 1, bars = { [1] = { ["181"] = "spell:5176", ... }, [2] = { ... } } } }
ns.RegisterSaved("specBarsKept", function(v)
    local out = {}
    for who, rec in pairs(type(v) == "table" and v or {}) do
        if type(who) == "string" and type(rec) == "table" then
            local keep = { last = type(rec.last) == "number" and rec.last or nil, bars = {} }
            for group, bar in pairs(type(rec.bars) == "table" and rec.bars or {}) do
                if type(group) == "number" and type(bar) == "table" then
                    local copy = {}
                    for slot, action in pairs(bar) do
                        if type(slot) == "string" and type(action) == "string" then copy[slot] = action end
                    end
                    keep.bars[group] = copy
                end
            end
            out[who] = keep
        end
    end
    return out
end)

local function Mine()
    local who = ns.FormSets.Character()
    local kept = ns.db.specBarsKept
    kept[who] = kept[who] or { bars = {} }
    return kept[who]
end

-- The gamepad bar's slots: the three sets, and the stances' as far as the game has them
function B.Slots()
    if B.slots then return B.slots end
    local slots = {}
    for slot = B.FIRST, B.LAST do slots[#slots + 1] = slot end
    local api = G("C_GamepadUI")
    local valid = type(api) == "table" and api.IsValidGamepadActionStorageSlotIndex
    if type(valid) == "function" then
        for slot = B.STANCE_FIRST, B.STANCE_LAST do
            if ns.Plain(Call(valid, slot)) == true then slots[#slots + 1] = slot end
        end
    end
    B.slots = slots
    return slots
end

-- What a slot holds: "spell:5176", "macro:3", "?" for something that cannot be told, nil for nothing
local function Read(slot)
    local kind, id = Call(G("GetActionInfo"), slot)
    kind, id = ns.Plain(kind), ns.Plain(id)
    if type(kind) == "string" and id ~= nil then return kind .. ":" .. tostring(id) end
    if Call(G("HasAction"), slot) then return "?" end
end

function B.Snapshot()
    local bar = {}
    for _, slot in ipairs(B.Slots()) do bar[tostring(slot)] = Read(slot) end
    return bar
end

-- One kept action back onto its slot, as dragging does it; true when it is there afterwards
local function Place(slot, kind, id)
    Call(G("ClearCursor"))
    Call(PICKUP[kind](), id)
    if Call(G("GetCursorInfo")) == nil then return false end
    Call(G("PlaceAction"), slot)
    Call(G("ClearCursor"))                               -- (what was on the slot before is in the hand now: dropped)
    return Read(slot) ~= nil
end

local function Clear(slot)
    Call(G("ClearCursor"))
    Call(G("PickupAction"), slot)
    Call(G("ClearCursor"))
end

-- A kept bar put back. Only the slots that differ are touched. Returns how many were placed, cleared, would not
-- go on (tried again a moment later: a spell may not be yours yet), and were left (not a spell, item or macro).
function B.Restore(bar)
    local placed, cleared, failed, left = 0, 0, 0, 0
    for _, slot in ipairs(B.Slots()) do
        local want, have = bar[tostring(slot)], Read(slot)
        if want ~= have then
            local kind, id = (want or ""):match("^(%a+):(.+)$")
            if have == "?" or (want and not PICKUP[kind]) or (want and not PICKUP[kind]()) then
                left = left + 1
            elseif not want then
                Clear(slot)
                cleared = cleared + 1
            elseif Place(slot, kind, tonumber(id) or id) then
                placed = placed + 1
            else
                failed = failed + 1
            end
        end
    end
    return placed, cleared, failed, left
end

-- What is on the bar now, remembered for the spec it belongs to
function B.Save()
    local mine = Mine()
    mine.bars[B.group] = B.Snapshot()
    mine.last = B.group
end

-- The spec changed (or the bar is still the other spec's from last time): the new one's bar put back, or, for a
-- spec never seen, the bar as it stands taken as its own
function B.Changed(group)
    if InCombatLockdown() then B.waiting = true; return end
    B.waiting = nil
    local mine = Mine()
    local bar = mine.bars[group]
    local from = B.group
    B.group, mine.last = group, group
    if not bar then
        B.Save()
        Note("spec %s seen for the first time (from %s): the bar as it stands is its own", tostring(group), tostring(from))
        ns.Say(L["This spec starts with the gamepad bar you have now. From here on each spec keeps its own: rearrange this one and the other stays as it was."])
        return
    end
    local placed, cleared, failed, left = B.Restore(bar)
    Note("spec %s (from %s): %d put back, %d cleared, %d would not go on, %d left alone", tostring(group),
        tostring(from), placed, cleared, failed, left)
    if placed + cleared > 0 then ns.Say(L["Your gamepad bar is back as you left it in this spec."]) end
    if failed > 0 and C_Timer and C_Timer.After then
        -- (once more, a moment on: the new spec's spells may not be yours the instant it changes. Nothing is
        -- remembered meanwhile, or a button still empty would be remembered as empty.)
        B.holding = true
        C_Timer.After(B.AGAIN, ns.Protect(function()
            B.holding = nil
            if not B.On() or B.group ~= group or B.Group() ~= group then return end
            if InCombatLockdown() then B.waiting = true; return end
            local p, c, f, l = B.Restore(bar)
            Note("spec %s, second try: %d put back, %d cleared, %d would not go on, %d left alone", tostring(group), p, c, f, l)
        end))
    end
end

-- A look, a moment after anything that may have changed the bar or the spec
function B.Look()
    B.timer = nil
    if not B.On() or B.holding then return end
    local group = B.Group()
    if not B.group then                                  -- the first look: whose bar is this?
        local last = Mine().last
        B.group = last or group
    end
    if group ~= B.group then B.Changed(group) else B.Save() end
end

function B.Soon()
    if B.timer or not (C_Timer and C_Timer.After) then return end
    B.timer = true
    C_Timer.After(B.WAIT, ns.Protect(B.Look))
end

function B:Apply(run)
    if run then B.Soon() end
end
ns.RegisterModule("specbars", B)

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "ACTIONBAR_SLOT_CHANGED", "ACTIVE_TALENT_GROUP_CHANGED",
                         "PLAYER_TALENT_UPDATE", "PLAYER_SPECIALIZATION_CHANGED", "PLAYER_REGEN_ENABLED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", ns.Protect(function(_, event, slot)
    if not ns.db then return end
    if event == "ACTIONBAR_SLOT_CHANGED" then
        slot = ns.Plain(slot)
        if type(slot) == "number" and slot ~= 0 and (slot < B.FIRST or slot > B.STANCE_LAST) then return end
    elseif event == "PLAYER_REGEN_ENABLED" and not B.waiting then
        return
    end
    B.Soon()
end))

ns.RegisterCheck(function(row, run, db)
    -- (a game without specs, or whose bar cannot be read: the option is not offered, and there is nothing to check)
    if not (run and db.specBars and B.Available()) then return end
    local mine = ns.db.specBarsKept[ns.FormSets.Character()]
    local kept = 0
    for _ in pairs(mine and mine.bars or {}) do kept = kept + 1 end
    row("each spec keeps its own gamepad bar", true, ("in spec %s; a bar kept for %d"):format(tostring(B.Group()), kept))
end)

function B.Describe()
    local out = { ("available %s, on %s, spec now %s, the bar is spec %s's, %d slots"):format(tostring(B.Available()),
        tostring(ns.db and ns.db.specBars), tostring(B.Group()), tostring(B.group), #B.Slots()) }
    local mine = ns.db and ns.db.specBarsKept and ns.db.specBarsKept[ns.FormSets.Character()]
    for group, bar in pairs(mine and mine.bars or {}) do
        local n = 0
        for _ in pairs(bar) do n = n + 1 end
        out[#out + 1] = ("spec %s: %d buttons kept"):format(tostring(group), n)
    end
    for _, line in ipairs(B.notes) do out[#out + 1] = line end
    return out
end

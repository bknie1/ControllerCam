-- ControllerCam HUD: a warlock's spare Soul Shards destroyed. Off until you switch it on: nothing brings one back.
--   * More than the number you set (10): those over it go.
--   * Your soul bag full (every one you wear): the shards lying in your other bags go, and one out of the soul
--     bag, so the next has room.
-- Shards in your other bags go first. Only ever a Soul Shard: the cursor is asked what it holds before anything
-- is deleted. Never in a fight (it waits for the end), with something on your cursor, or marked as kept.
-- It is done by itself as your bags change. A game that deletes only on a press of yours refuses that: then it
-- is not tried again on this version of the game, and the key binding does it instead. No press is listened for
-- (see ns.PadKeys, Core.lua: catching presses and passing them on makes the game refuse its own actions).

local ADDON, ns = ...
local L = ns.L

local SH = { running = false, destroyed = 0 }
ns.Shards = SH

ns.RegisterSetting({
    key = "shardSpare", kind = "boolean", default = false, command = "shards", section = "Bags, bank and vendor",
    share = false,                                       -- (never switched on by somebody else's setup)
    label = "Destroy spare Soul Shards (Warlock)",
    tip = "Soul Shards over the number below are destroyed, and one whenever your soul bag is full so the next has room. Those in your other bags go first. Never in a fight. A destroyed shard cannot be brought back",
})
ns.RegisterSetting({
    key = "shardLimit", kind = "number", default = 10, min = 1, max = 60, step = 1, command = "shardlimit",
    section = "Bags, bank and vendor", share = false, label = "Soul Shards to keep",
    tip = "with more Soul Shards than this in your bags, those over it are destroyed",
})

SH.ID = 6265
SH.SOUL_BAG = 4               -- the family of a soul bag
SH.WAIT = 0.4                 -- seconds for your bags to settle before they are counted
SH.REST = 1                   -- and after destroying, before they are counted again

local function Plain(v) if ns.IsSecret(v) then return nil end return v end
local function Global(name) return rawget(_G, name) end
local function Num(v) return tonumber(Plain(v)) end
local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
end

function SH.Warlock()
    local ok, _, class = pcall(UnitClass, "player")
    return ok and Plain(class) == "WARLOCK"
end

local function Build()
    local _, build = Try(Global("GetBuildInfo"))
    return tostring(build or "?")
end
-- Has this version of the game refused to delete without a press?
function SH.NeedsPress() return ns.db.shardRefused == Build() end

local function Holding()
    local kind, id = Try(Global("GetCursorInfo"))
    return Plain(kind) == "item" and Plain(id) == SH.ID
end
local function CursorBusy()
    local kind = Try(Global("GetCursorInfo"))
    return ns.IsSecret(kind) or kind ~= nil or ns.Yes(Try(Global("SpellIsTargeting")))
end

-- Your shards (the first to go first), how many, how many outside the soul bags, and whether those are full.
-- nil when a shard is on its way somewhere, or the game does not say.
function SH.Scan()
    local C = C_Container
    if not (C and C.GetContainerNumSlots and C.GetContainerNumFreeSlots and C.GetContainerItemInfo) then return nil end
    local list, count, outside, soulBags, room = {}, 0, 0, 0, 0
    for bag = 0, math.max(NUM_BAG_SLOTS or 4, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 0) do
        local slots = Num(Try(C.GetContainerNumSlots, bag)) or 0
        local free, family = Try(C.GetContainerNumFreeSlots, bag)
        local soul = bag > 0 and slots > 0 and Num(family) == SH.SOUL_BAG
        if soul then
            soulBags = soulBags + 1
            room = room + (Num(free) or 1)               -- (not told: as if there were room)
        end
        for slot = 1, slots do
            local info = Try(C.GetContainerItemInfo, bag, slot)
            if type(info) == "table" and Plain(info.itemID) == SH.ID then
                if ns.IsSecret(info.isLocked) or info.isLocked then return nil end
                local n = Num(info.stackCount) or 1
                count = count + n
                if not soul then outside = outside + n end
                list[#list + 1] = { bag = bag, slot = slot, n = n, soul = soul }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.soul ~= b.soul then return not a.soul end
        if a.n ~= b.n then return a.n < b.n end
        if a.bag ~= b.bag then return a.bag > b.bag end
        return a.slot > b.slot
    end)
    return list, count, outside, soulBags > 0 and room == 0
end

-- How many are spare, and the list they come from
function SH.Spare()
    local list, count, outside, full = SH.Scan()
    if not list then return 0 end
    local over = count - (Num(ns.db.shardLimit) or 10)
    local spill = full and outside + 1 or 0
    return math.min(count, math.max(0, over, spill)), list
end

local function May()
    return SH.running and not InCombatLockdown() and not CursorBusy() and not ns.db.sell.keep[SH.ID]
        and Global("DeleteCursorItem") ~= nil and GetTime() >= (SH.restUntil or 0)
end

-- One shard (or n of a stack) onto the cursor and deleted: true, or false when the game kept it, or nil when it
-- never came onto the cursor
local function Destroy(s, n)
    if n < s.n then
        Try(C_Container.SplitContainerItem, s.bag, s.slot, n)
    else
        Try(C_Container.PickupContainerItem, s.bag, s.slot)
    end
    if not Holding() then
        Try(Global("ClearCursor"))
        return nil
    end
    Try(Global("DeleteCursorItem"))
    if Holding() then
        Try(Global("ClearCursor"))
        return false
    end
    return true
end

local Soon
-- Every spare shard destroyed. press: from your own key binding
function SH.Run(press)
    if not May() or (SH.NeedsPress() and not press) then return 0 end
    local spare, list = SH.Spare()
    local done = 0
    for _, s in ipairs(list or {}) do
        if done >= spare then break end
        local n = math.min(s.n, spare - done)
        local ok = Destroy(s, n)
        if ok == false then
            ns.Note("shards: the game would not delete one (%s)", press and "a press" or "by itself")
            if press then
                ns.Say(L["Your Soul Shards could not be destroyed. Destroy them from the game's bags."])
            else
                ns.db.shardRefused = Build()
                ns.Say(L["A Soul Shard can only be destroyed with a key press. Set a key for Destroy spare Soul Shards in the game's key bindings."])
            end
        end
        if not ok then break end
        done = done + n
    end
    if done > 0 then
        SH.destroyed = SH.destroyed + done
        SH.restUntil = GetTime() + SH.REST               -- (your bags say so a moment later: not counted twice)
        ns.Say(L["Spare Soul Shards destroyed: %d"]:format(done))
        Soon(SH.REST + 0.1)
    end
    return done
end

local pending = false
function Soon(wait)
    if pending or not SH.running then return end
    pending = true
    C_Timer.After(wait or SH.WAIT, ns.Protect(function()
        pending = false
        local rest = (SH.restUntil or 0) - GetTime()
        if rest > 0 then return Soon(rest + 0.1) end      -- (too soon after the last: looked at once it is time)
        SH.Run(false)
    end))
end

function ControllerCamHUD_Shards()
    ns.Protect(function()
        if not SH.running then
            if SH.Warlock() then ns.Say(L["Spare Soul Shards are kept. Type /cchud shards on to destroy them."]) end
        elseif SH.Run(true) == 0 and SH.Spare() == 0 then
            ns.Say(L["No Soul Shard is spare."])
        end
    end)()
end
BINDING_NAME_CCHUD_SHARDS = L["Destroy spare Soul Shards"]

local EVENTS = { "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD", "CURSOR_CHANGED" }
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function() Soon() end))

function SH:Apply(run)
    local want = run and ns.db.shardSpare and SH.Warlock() and true or false
    if want and not self.running then
        for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
    elseif not want and self.running then
        events:UnregisterAllEvents()
    end
    self.running = want
    Soon()
end

ns.RegisterModule("shards", SH)

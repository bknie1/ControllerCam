-- ControllerCam HUD: what you own, and keeping it tidy.
--   * Sort: one action (a key binding, /cchud sort, or the button in the options) tidies your bags, and the
--     bank too while it is open. It is the game's own sorting, so its options (which way to sort, bags left
--     out of sorting) are the ones that count.
--   * Counts: an item's tooltip says how many you have in your bags and bank, and how many your other
--     characters on this account hold. What each character carries is noted whenever their bags change, and
--     their bank when it is open.
--   * Gold: /cchud gold lists every character's gold and the total.

local ADDON, ns = ...
local L = ns.L

local I = { active = false }
ns.Inventory = I

ns.RegisterSetting({
    key = "invTotals", kind = "boolean", default = true, command = "invtotals", section = "Bags, bank and vendor",
    label = "Item counts in tooltips",
    tip = "in an item's tooltip, how many you have in your bags and bank, and how many your other characters have",
})

-- What each character holds: [name-realm] = { class, money, bags = { [itemID] = n }, bank = { ... }, seen,
-- prof = { [kind] = { name, rank, cap, at, recipes, via, uses = { [itemID] = level } } } (Professions.lua) }
ns.RegisterSaved("inventory", function(old)
    local out = {}
    if type(old) ~= "table" then return out end
    for who, rec in pairs(old) do
        if type(who) == "string" and type(rec) == "table" then
            local clean = { class = type(rec.class) == "string" and rec.class or nil,
                            money = tonumber(rec.money) or 0, bags = {}, bank = {}, seen = tonumber(rec.seen) or 0,
                            level = tonumber(rec.level),
                            faction = type(rec.faction) == "string" and rec.faction or nil }
            -- what they wear: [slot] = the item's string ("item:1234:0:..."), for upgrades for them (Vendor.lua)
            if type(rec.worn) == "table" then
                clean.worn = {}
                for slot, item in pairs(rec.worn) do
                    if type(slot) == "number" and type(item) == "string" and item:find("^item:%d+") then
                        clean.worn[slot] = item
                    end
                end
            end
            for _, place in ipairs({ "bags", "bank" }) do
                if type(rec[place]) == "table" then
                    for id, n in pairs(rec[place]) do
                        if type(id) == "number" and type(n) == "number" and n > 0 then clean[place][id] = n end
                    end
                end
            end
            if type(rec.prof) == "table" then
                clean.prof = {}
                for kind, p in pairs(rec.prof) do
                    if type(kind) == "string" and type(p) == "table" then
                        local c = { name = type(p.name) == "string" and p.name or nil, rank = tonumber(p.rank),
                                    cap = tonumber(p.cap), at = tonumber(p.at), recipes = tonumber(p.recipes),
                                    via = type(p.via) == "string" and p.via or nil }
                        if type(p.uses) == "table" then
                            c.uses = {}
                            for id, level in pairs(p.uses) do
                                if type(id) == "number" and tonumber(level) then c.uses[id] = tonumber(level) end
                            end
                        end
                        if type(p.why) == "table" then
                            c.why = {}
                            for id, list in pairs(p.why) do
                                if type(id) == "number" and type(list) == "table" then
                                    local keep = {}
                                    for _, r in ipairs(list) do
                                        if type(r) == "table" and type(r.n) == "string" and tonumber(r.l) and #keep < 5 then
                                            keep[#keep + 1] = { n = r.n, l = tonumber(r.l) }
                                        end
                                    end
                                    if #keep > 0 then c.why[id] = keep end
                                end
                            end
                        end
                        if type(p.crafts) == "table" then
                            c.crafts = {}
                            for id, list in pairs(p.crafts) do
                                if type(id) == "number" and type(list) == "table" then
                                    local keep = {}
                                    for _, k in ipairs(list) do
                                        if type(k) == "table" and tonumber(k.p) and #keep < 6 then
                                            keep[#keep + 1] = { p = tonumber(k.p), n = tonumber(k.n) or 1, m = tonumber(k.m) or 1 }
                                        end
                                    end
                                    if #keep > 0 then c.crafts[id] = keep end
                                end
                            end
                        end
                        clean.prof[kind] = c
                    end
                end
            end
            out[who] = clean
        end
    end
    return out
end)

-- Your realm, as the game writes it in a name ("Area52"): the game's own short form, or its full name with the
-- spaces and hyphens taken out (the same thing). Kept once known. "" while the game has not said yet (as it
-- loads), and on a game that never names one.
local function Bare(realm) return (realm:gsub("[%s%p]", "")) end
local realmKnown
local function Realm()
    if realmKnown then return realmKnown end
    local realm = GetNormalizedRealmName and ns.Plain(GetNormalizedRealmName())
    if type(realm) ~= "string" or realm == "" then
        realm = GetRealmName and ns.Plain(GetRealmName())
        realm = type(realm) == "string" and (realm:gsub("[%s%-]", "")) or ""
    end
    if realm ~= "" then realmKnown = realm end
    return realm
end

local function Me()
    local name = UnitName("player")
    if ns.IsSecret(name) or not name then return nil end
    return name .. "-" .. Realm()
end
I.Me = Me

-- One record a character. The same character was noted twice where the realm's name came and went (missing as
-- the game loads; one game named its realm one week and not the next): once as "Name-Realm", once as "Name-",
-- and the one no longer written to showed in tooltips as another character with old counts. They are put
-- together: what is known now stays, the older one only fills what is missing.
local function Fold(all, me, rec)
    local name, realm = me:match("^([^-]+)-(.*)$")
    if not name then return end
    local same = {}
    for who, other in pairs(all) do
        local n, r = tostring(who):match("^([^-]+)-(.*)$")
        if who ~= me and type(other) == "table" and n == name
            and (r == "" or realm == "" or Bare(r) == Bare(realm)) then
            same[#same + 1] = who
        end
    end
    table.sort(same, function(a, b) return (tonumber(all[a].seen) or 0) > (tonumber(all[b].seen) or 0) end)
    for _, who in ipairs(same) do
        local old = all[who]
        for _, place in ipairs({ "bags", "bank" }) do
            if type(old[place]) == "table" and next(rec[place] or {}) == nil then rec[place] = old[place] end
        end
        if (rec.money or 0) == 0 then rec.money = tonumber(old.money) or 0 end
        for _, key in ipairs({ "class", "level", "faction", "worn", "seen" }) do
            if rec[key] == nil then rec[key] = old[key] end
        end
        if type(old.prof) == "table" then
            rec.prof = rec.prof or {}
            for kind, p in pairs(old.prof) do
                if rec.prof[kind] == nil then rec.prof[kind] = p end
            end
        end
        all[who] = nil
        ns.Note("inventory: %s was noted twice: %s put together with %s", name, who, me)
    end
end

local folded = {}
local function Record()
    local me = Me()
    if not me or not ns.db then return nil end
    -- (no realm yet, and the game still loading: it will say in a moment; nothing is noted under half a name)
    if me:sub(-1) == "-" and type(IsLoggedIn) == "function" and not IsLoggedIn() then return nil end
    ns.db.inventory = ns.db.inventory or {}
    local rec = ns.db.inventory[me]
    if not rec then
        rec = { bags = {}, bank = {}, money = 0 }
        ns.db.inventory[me] = rec
    end
    if not folded[me] then
        folded[me] = true
        Fold(ns.db.inventory, me, rec)
    end
    local _, class = UnitClass("player")
    rec.class = ns.Plain(class) or rec.class
    local level = ns.Plain(UnitLevel and UnitLevel("player"))
    if type(level) == "number" and level > 0 then rec.level = level end
    local faction = UnitFactionGroup and ns.Plain((UnitFactionGroup("player")))
    if type(faction) == "string" and faction ~= "" then rec.faction = faction end
    return rec
end

-- What you wear, slot by slot: the item's string out of its link (enchant and suffix kept: an "of the Bear"
-- is only known by them)
local function Worn()
    local out = {}
    for slot = 1, 19 do
        local ok, link = pcall(GetInventoryItemLink, "player", slot)
        link = ok and ns.Plain(link)
        local item = type(link) == "string" and link:match("(item:[%-%d:]+)")
        if item then out[slot] = item end
    end
    return out
end
I.Worn = Worn

---------------------------------------------------------------------------
-- Which bags are which
---------------------------------------------------------------------------
local function CarriedBags()
    local list = {}
    for bag = 0, (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4) do list[#list + 1] = bag end
    return list
end

-- The keyring, by either of the names a client gives it. This client numbers it -1, the old bank's own id: read as
-- part of the bank, its keys and its empty slots turned up in the bank window (28 free slots at a full bank).
local function IsKeyring(bag)
    local index = Enum and Enum.BagIndex
    return bag == rawget(_G, "KEYRING_CONTAINER") or (type(index) == "table" and bag == index.Keyring)
end
I.IsKeyring = IsKeyring

local function BankBags()
    local list, seen = {}, {}
    local function add(bag)
        if not seen[bag] and not IsKeyring(bag) then seen[bag] = true; list[#list + 1] = bag end
    end
    add(BANK_CONTAINER or -1)
    -- the bank's bags come after your own (the backpack, your bags and the reagent bag: they are never the bank's:
    -- one counted as a bank bag showed up as an extra bag, with its slots in the bank's total), each id once
    local mine = math.max(NUM_TOTAL_EQUIPPED_BAG_SLOTS or 0, NUM_BAG_SLOTS or 4)
    local first = mine + 1
    for bag = first, first + (NUM_BANKBAGSLOTS or 7) - 1 do add(bag) end
    if REAGENTBANK_CONTAINER then add(REAGENTBANK_CONTAINER) end
    -- the newer bank: your character's tabs, as the game lists them (any the range above missed)
    local fetch = C_Bank and C_Bank.FetchPurchasedBankTabIDs
    local kind = Enum and Enum.BankType and Enum.BankType.Character
    if type(fetch) == "function" and kind ~= nil then
        local ok, ids = pcall(fetch, kind)
        for _, bag in ipairs(ok and type(ids) == "table" and ids or {}) do
            bag = ns.Plain(bag)
            if type(bag) == "number" then add(bag) end
        end
    end
    return list
end
I.BankBags = BankBags

local function Count(bags)
    local out = {}
    for _, bag in ipairs(bags) do
        local ok, slots = pcall(C_Container.GetContainerNumSlots, bag)
        for slot = 1, (ok and slots) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local id = info and info.itemID
            if id and not ns.IsSecret(id) then
                local n = info.stackCount
                if ns.IsSecret(n) or type(n) ~= "number" then n = 1 end
                out[id] = (out[id] or 0) + n
            end
        end
    end
    return out
end

function I:ScanBags()
    local rec = Record()
    if not rec then return end
    local carried = CarriedBags()
    local keyring = rawget(_G, "KEYRING_CONTAINER")           -- (your keys are on you too)
    if type(keyring) == "number" then carried[#carried + 1] = keyring end
    rec.bags = Count(carried)
    if GetInventoryItemLink then rec.worn = Worn() end
    local money = GetMoney and GetMoney()
    if type(money) == "number" and not ns.IsSecret(money) then rec.money = money end
    rec.seen = time and time() or 0
end

function I:ScanBank()
    local rec = Record()
    if not rec or not self.bankOpen then return end
    rec.bank = Count(BankBags())
end

---------------------------------------------------------------------------
-- Counts in an item's tooltip
---------------------------------------------------------------------------
local function ClassName(who, class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    local short = who:match("^([^-]+)") or who
    if c then return ("|cff%02x%02x%02x%s|r"):format(c.r * 255, c.g * 255, c.b * 255, short) end
    return short
end

-- The lines for one item: { { left, right }, ... }, short: "Bag x26  Bank x40", and on the first line the total
-- across your characters when others hold some too: "(x80)"
local BAG, BANK, SUM = "|cffffffff", "|cff8fd0ff", "|cffffd24a"
local function Where(bags, bank)
    local parts = {}
    if bags > 0 then parts[#parts + 1] = L["Bag"] .. " " .. BAG .. "x" .. bags .. "|r" end
    if bank > 0 then parts[#parts + 1] = L["Bank"] .. " " .. BANK .. "x" .. bank .. "|r" end
    return table.concat(parts, "  ")
end

function I.Lines(id)
    local all = ns.db and ns.db.inventory
    if not all or not id then return {} end
    local me = Me()
    local lines, total = {}, 0
    local function add(who, rec, mine)
        local bags, bank = rec.bags[id] or 0, rec.bank[id] or 0
        if bags + bank == 0 then return end
        total = total + bags + bank
        lines[#lines + 1] = { mine and L["You"] or ClassName(who, rec.class), Where(bags, bank) }
    end
    if me and all[me] then add(me, all[me], true) end
    local others = {}
    for who in pairs(all) do if who ~= me then others[#others + 1] = who end end
    table.sort(others)
    for _, who in ipairs(others) do add(who, all[who], false) end
    if #lines > 1 then lines[1][2] = lines[1][2] .. "  " .. SUM .. "(x" .. total .. ")|r" end
    return lines
end

-- The same, for the panel under a tooltip, in the user's own layout (2026-12-06):
--   Inventory: 26 (Bank: 40) [66]
--    - Hetkani 14            (your other characters, the most first, a little smaller)
--   Total: 80
-- Nil when none of yours hold any. Your other characters: five at most, then how many more.
local GREY = "|cff9aa3b5"
I.MOST_OTHERS = 5
function I.Short(id)
    local all = ns.db and ns.db.inventory
    if not all or not id then return nil end
    local me = Me()
    local mine = me and all[me]
    local bags, bank = mine and mine.bags[id] or 0, mine and mine.bank[id] or 0
    local others, total = {}, bags + bank
    for who, rec in pairs(all) do
        local n = who ~= me and ((rec.bags[id] or 0) + (rec.bank[id] or 0)) or 0
        if n > 0 then others[#others + 1] = { who = who, rec = rec, n = n }; total = total + n end
    end
    if total == 0 then return nil end
    table.sort(others, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.who < b.who end)
    local text
    if bags + bank == 0 then text = GREY .. L["none"] .. "|r"
    elseif bank == 0 then text = BAG .. bags .. "|r"
    else
        text = BAG .. bags .. "|r " .. GREY .. "(" .. L["Bank"] .. ":|r " .. BANK .. bank .. "|r" .. GREY .. ")|r"
            .. " " .. GREY .. "[|r" .. (bags + bank) .. GREY .. "]|r"
    end
    local lines = { { GREY .. L["Inventory"] .. ":|r " .. text } }
    for i = 1, math.min(I.MOST_OTHERS, #others) do
        local o = others[i]
        lines[#lines + 1] = { GREY .. " - |r" .. ClassName(o.who, o.rec.class) .. " " .. o.n, small = true }
    end
    if #others > I.MOST_OTHERS then
        lines[#lines + 1] = { GREY .. " - " .. L["and %d more"]:format(#others - I.MOST_OTHERS) .. "|r", small = true }
    end
    if #others > 0 then lines[#lines + 1] = { GREY .. L["Total"] .. ":|r " .. SUM .. total .. "|r" } end
    return lines
end

-- (they hang under the tooltip on a panel of ours, Tooltip.lua: nothing is added to the game's tooltip). In this
-- order: the advice, its word first (what to do with it, at a glance), with the auction line; then the facts, a
-- line each (what a merchant asks, its look); how many you and your other characters hold; what its stats are
-- worth to you, where they did not fit beside its lines; and the price's last visits, a graph across the bottom.
local function OnItem(tooltip, data)
    if not tooltip or not (ns.Tooltip and ns.Tooltip.Annex) then return end
    local id = data and data.id
    local lines = {}
    -- not under the comparison tooltips beside it (what you wear): one panel, under the item pointed at
    local okN, name = pcall(tooltip.GetName, tooltip)
    name = okN and ns.Plain(name)
    local comparing = type(name) == "string" and name:find("ShoppingTooltip", 1, true) ~= nil
    local graph
    if I.active and id and not ns.IsSecret(id) and not comparing then
        local prices, advice = {}, {}
        if ns.Market then prices, advice, graph = ns.Market.TipLines(id, tooltip) end   -- what it costs, is worth
        local function part(list)                                                  -- (a small gap between parts)
            if #list == 0 then return end
            if #lines > 0 then lines[#lines + 1] = { "" } end
            for _, l in ipairs(list) do lines[#lines + 1] = l end
        end
        part(advice)
        local facts = {}
        for _, l in ipairs(prices) do facts[#facts + 1] = l end
        if ns.TransmogSets then                                                    -- its look: in your collection yet?
            for _, l in ipairs(ns.TransmogSets.TipLines(data)) do facts[#facts + 1] = l end
        end
        part(facts)
        part(ns.db.invTotals and I.Short(id) or {})                                -- how many you have, and where
        part(ns.Stats and ns.Stats.Lines(tooltip) or {})                           -- what its stats are worth to you
        part(ns.CookLore and ns.CookLore.TipLines(id) or {})                       -- a dish: how Azeroth cooks it
        if graph then                                                              -- the price's last visits, last,
            lines[#lines + 1] = { graph = graph }
            local change, range = ns.Market.GraphWords(id, #graph)                 -- with its figures, small, under it
            if change then lines[#lines + 1] = { change, range, small = true } end
        end
    end
    -- what you wear, beside it: its stats' worth too, beside its lines (and the changes' lines under them), as
    -- much as fits inside it; no panel under it, so what does not fit is left out
    if I.active and comparing and ns.Stats then ns.Stats.Lines(tooltip) end
    -- an item in a vendor's, bag's, bank's or auction house's window: its tooltip beside the window, not over it
    if I.active and not comparing and ns.Tooltip.Beside then ns.Tooltip.Beside(tooltip) end
    ns.Tooltip.Annex(tooltip, lines)
end

---------------------------------------------------------------------------
-- Sorting: the game's own
---------------------------------------------------------------------------
-- Where the cursor is: "bank" when it points into the bank's window, "bags" in your bags, nil elsewhere
local function InFrame(frame, names)
    for _ = 1, 12 do
        if type(frame) ~= "table" then return false end
        local ok, name = pcall(frame.GetName, frame)
        if ok and type(name) == "string" then
            for _, n in ipairs(names) do if name:find(n, 1, true) == 1 then return true end end
        end
        frame = frame.GetParent and frame:GetParent()
    end
    return false
end
local BANK_FRAMES = { "BankFrame", "BankPanel", "AccountBank", "ReagentBank", "BankSlotsFrame" }
local BAG_FRAMES = { "ContainerFrame", "CombinedBags" }
function I.Focus()
    local frame
    if GetMouseFoci then local f = GetMouseFoci(); frame = f and f[1]
    elseif GetMouseFocus then frame = GetMouseFocus() end
    if InFrame(frame, BANK_FRAMES) then return "bank" end
    if InFrame(frame, BAG_FRAMES) then return "bags" end
end

-- The bank: the game's current way (the bank tab you are on: your character's or your account's), else the
-- older calls. Says so when this client has neither.
function I.SortBank()
    local CC = C_Container
    if CC.SortBank and Enum and Enum.BankType then
        local kind = Enum.BankType.Character
        local panel = _G.BankPanel or (_G.BankFrame and rawget(_G.BankFrame, "BankPanel"))
        if panel and panel.GetActiveBankType then
            local ok, t = pcall(panel.GetActiveBankType, panel)
            if ok and t ~= nil then kind = t end
        end
        local ok = pcall(CC.SortBank, kind)
        if ok then return true end
    end
    local any = false
    for _, name in ipairs({ "SortBankBags", "SortReagentBankBags", "SortAccountBankBags" }) do
        if CC[name] and pcall(CC[name]) then any = true end
    end
    if not any then ns.Say(L["This client's bank cannot be sorted from here."]) end
    return any
end

-- The item IDs in your bank right now (while it is open, or live: the caller knows it is), else as last seen:
-- { [itemID] = count }
function I.BankIds(live)
    if live or I.bankOpen then return Count(BankBags()) end
    local rec = Record()
    return rec and rec.bank or {}
end

-- What the game's sort follows, and the empty slots left among the filled ones, read only: "right to left false,
-- ...; bag 1 (Trade Goods): 12/16 filled, 2 empty before its last item; ...". Written to the debug notes before
-- each sort and a moment after, to tell the game's own grouping (a bag set to one kind of item, a bag the sort
-- leaves alone) from a sort that stopped short.
function I.SortFacts()
    local CC = C_Container
    local function Ask(name, ...)
        local fn = CC and CC[name]
        if type(fn) ~= "function" then return "?" end
        local ok, v = pcall(fn, ...)
        if not ok or ns.IsSecret(v) then return "?" end
        return tostring(v)
    end
    local parts = { ("right to left %s, loot left to right %s, backpack left out %s"):format(
        Ask("GetSortBagsRightToLeft"), Ask("GetInsertItemsLeftToRight"), Ask("GetBackpackAutosortDisabled")) }
    local flags = Enum and Enum.BagSlotFlags
    for bag = 0, 5 do
        local size = tonumber(Ask("GetContainerNumSlots", bag))
        if size and size > 0 then
            local used, last = 0, 0
            for slot = 1, size do
                if Ask("GetContainerItemID", bag, slot) ~= "nil" then used, last = used + 1, slot end
            end
            local set = {}
            if bag > 0 and type(flags) == "table" then
                for name, value in pairs(flags) do
                    if Ask("GetBagSlotFlag", bag, value) == "true" then set[#set + 1] = name end
                end
                table.sort(set)
            end
            parts[#parts + 1] = ("bag %d%s: %d/%d filled, %d empty before its last item"):format(bag,
                #set > 0 and (" (" .. table.concat(set, ", ") .. ")") or "", used, size, last - used)
        end
    end
    return table.concat(parts, "; ")
end

-- The bags the game's sort leaves alone: "Ignore this bag: Cleanup" in a bag's own menu (Y on its icon). Their
-- items stay where they are, empty slots and all, while the rest is sorted around them. { 0, 2 } (0: the backpack)
function I.LeftOut()
    local CC, out = C_Container, {}
    local ok, v = pcall(CC.GetBackpackAutosortDisabled)
    if ok and v == true then out[#out + 1] = 0 end
    local flag = Enum and Enum.BagSlotFlags and Enum.BagSlotFlags.DisableAutoSort
    if flag and CC.GetBagSlotFlag then
        for bag = 1, 5 do
            local okSize, size = pcall(CC.GetContainerNumSlots, bag)
            local okFlag, on = pcall(CC.GetBagSlotFlag, bag, flag)
            if okSize and type(size) == "number" and size > 0 and okFlag and on == true then out[#out + 1] = bag end
        end
    end
    return out
end

-- Sorts what the cursor points at. With the bank open: the bank, unless the cursor is in your bags (the
-- controller's cursor does not always tell us where it is, so the bank is the default there); pressing again
-- within a few seconds sorts your bags too. Says what it sorted.
local AGAIN = 3
function I:Sort()
    local sort = C_Container and C_Container.SortBags
    if not sort then ns.Say(L["This client has no bag sorting."]); return false end
    local now = GetTime and GetTime() or 0
    local focus = I.Focus()
    local again = self.bankSortedAt and now - self.bankSortedAt < AGAIN
    if self.bankOpen and focus ~= "bags" and not (again and focus == nil) then
        if not I.SortBank() then return false end
        self.bankSortedAt = now
        ns.Say(focus == "bank" and L["Bank sorted."] or L["Bank sorted. Press again to sort your bags."])
        return true
    end
    self.bankSortedAt = nil
    local okFacts, facts = pcall(I.SortFacts)
    if okFacts then ns.Note("sort: before: %s", facts) end
    sort()
    if C_Timer and C_Timer.After then
        C_Timer.After(2, function()
            local ok, after = pcall(I.SortFacts)
            if ok then ns.Note("sort: after: %s", after) end
        end)
    end
    ns.Say(I.SortedLine())
    return true
end

-- What a bag sort says: how many bags the game left out of it ("Ignore this bag: Cleanup"), as their gaps stay
function I.SortedLine()
    local said, ok, out = L["Bags sorted."], pcall(I.LeftOut)
    local n = ok and #out or 0
    ns.Note("sort: left out: %s", ok and table.concat(out, ", ") or tostring(out))
    if n == 1 then return L["Bags sorted. 1 bag ignored."] end
    if n > 1 then return L["Bags sorted. %d bags ignored."]:format(n) end
    return said
end
function ControllerCamHUD_Sort() ns.Protect(function() I:Sort() end)() end
BINDING_NAME_CCHUD_SORT = L["Sort your bags (and the bank while it is open)"]

ns.RegisterCommand("sort", function() I:Sort() end, "/cchud sort", "sort your bags, and the bank while it is open")

-- Your gold, by where it can be spent together: the characters of one realm and one side (gold can't be sent
-- across either). { groups = { { realm, faction, label, total, who = { names, richest first } } } (the richest
-- group first), total }. A group's label is its realm and its side, as far as they are known ("" when neither).
function I.Gold()
    local all = ns.db and ns.db.inventory or {}
    local by, groups, total = {}, {}, 0
    for who, rec in pairs(all) do
        local realm = tostring(who):match("^[^-]+-(.*)$") or ""
        local faction = type(rec.faction) == "string" and rec.faction or ""
        local key = realm .. "|" .. faction
        local g = by[key]
        if not g then
            local side = rawget(_G, "FACTION_" .. faction:upper())
            side = type(side) == "string" and side or faction
            local parts = {}
            if realm ~= "" then parts[#parts + 1] = realm end
            if side ~= "" then parts[#parts + 1] = side end
            g = { realm = realm, faction = faction, label = table.concat(parts, ", "), total = 0, who = {} }
            by[key] = g
            groups[#groups + 1] = g
        end
        local money = tonumber(rec.money) or 0
        g.total, total = g.total + money, total + money
        g.who[#g.who + 1] = who
    end
    for _, g in ipairs(groups) do
        table.sort(g.who, function(a, b)
            local ma, mb = all[a].money or 0, all[b].money or 0
            if ma ~= mb then return ma > mb end
            return a < b
        end)
    end
    table.sort(groups, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        return a.label < b.label
    end)
    return { groups = groups, total = total }
end

ns.RegisterCommand("gold", function()
    local all = ns.db.inventory or {}
    local gold = I.Gold()
    local several = #gold.groups > 1
    for _, g in ipairs(gold.groups) do
        -- (more than one realm or side: each under its own heading, with its own total)
        if several then print(("  |cffffd24a%s: %s|r"):format(g.label ~= "" and g.label or "-", ns.Money(g.total))) end
        for _, who in ipairs(g.who) do
            print(((several and "    " or "  ") .. "%s: %s"):format(ClassName(who, all[who].class), ns.Money(all[who].money or 0)))
        end
    end
    ns.Say(L["Gold on this account: %s"]:format(ns.Money(gold.total)))
end, "/cchud gold", "list the gold on each of your characters, and the total")

---------------------------------------------------------------------------
-- The right stick button, while a bag window is open: it moves the item you point at (at the bank, a vendor,
-- in a trade, at the mailbox), and sorts when you point at nothing. Only while those windows are open, and
-- never in a fight: the rest of the time R3 does what you have it do. L3 is never taken: it is your auto-run.
-- While R3 is ours for either, holding it on an item asks what to do with it instead (ItemActions.lua): the
-- press and the release are both told to our button, and what a tap does happens as it is let go.
---------------------------------------------------------------------------
ns.RegisterSetting({
    key = "padSort", kind = "boolean", default = true, command = "padsort", section = "Bags, bank and vendor",
    label = "R3 sorts while your bags are open",
    tip = "while your bags or the bank are open, press the right stick button to sort them (otherwise it works as usual)",
})
ns.RegisterSetting({
    key = "padMove", kind = "boolean", default = true, command = "padmove", section = "Bags, bank and vendor",
    label = "R3 moves the item you point at (bank, vendor, trade, mailbox)",
    tip = "while one of those is open, press the right stick button to move the item you point at: into or out of the bank, to the vendor, into the trade, or onto the letter. With nothing under the cursor, it sorts your bags",
})
I.KEY = "PADRSTICK"
I.HOLD = 0.45                                   -- R3 held this long, then let go: the item's actions

local owner = CreateFrame("Frame")
local function BagsOpen()
    local combined = _G.ContainerFrameCombinedBags
    if combined and combined:IsShown() then return true end
    for i = 1, (NUM_CONTAINER_FRAMES or 13) do
        local f = _G["ContainerFrame" .. i]
        if f and f:IsShown() then return true end
    end
    local bank = _G.BankFrame
    return bank and bank:IsShown() and true or false
end

function I:Keys()
    local V = ns.Vendor
    -- (the HUD's bag window with the controller: R3 is its own there, the game's tooltip switch as in the game's
    -- bags; sorting is in its Y, moving is its X)
    local B = ns.Bags
    local theirs = B and B.active and B.open and B.hasPad and true or false
    local sort = self.active and ns.db.padSort and BagsOpen() and not theirs or false
    local move = self.active and ns.db.padMove and V and V:MoveOpen() and not theirs or false
    local hold = (sort or move) and ns.db.padActions and ns.ItemActions ~= nil or false
    if sort == self.sortKey and move == self.moveKey and hold == self.holdKey then return end
    if InCombatLockdown() then return end             -- bindings change only out of a fight: next look
    if ns.KeyHeld(I.KEY) then return end              -- (R3 held: once it is let go, the next look)
    self.sortKey, self.moveKey, self.holdKey = sort, move, hold
    self.stickDownAt = nil
    ClearOverrideBindings(owner)
    if move or hold then SetOverrideBindingClick(owner, true, I.KEY, "ControllerCamHUD_StickKey", "LeftButton")
    elseif sort then SetOverrideBinding(owner, true, I.KEY, "CCHUD_SORT") end
    if hold and ns.IsGamepadUI() and not ns.db.actionsTold then   -- (said once: nothing on screen tells of a hold)
        ns.db.actionsTold = true
        ns.Say(L["Hold R3 on an item to try it on, mark it, see its details or destroy it. The game's bags have no buttons for these."])
    end
end

-- R3 where things can be moved: the item you point at moves; pointing at nothing, the bags are sorted
function I:Stick()
    local V = ns.Vendor
    if self.moveKey and V and V.Pointed() then return V:QuickMove() end
    if self.sortKey then return self:Sort() end
    if V then return V:QuickMove() end                -- (says to point at an item)
end
-- Pressed and let go: a tap sorts or moves, a hold on an item asks about it. Our button is told of both, so
-- everything happens as it is let go, once (a click with no press told, as the mock's, is a tap)
function I:StickClick(down)
    if down == true then
        self.stickDownAt = self.holdKey and GetTime() or nil
        return
    end
    local at = self.stickDownAt
    self.stickDownAt = nil
    if at and GetTime() - at >= I.HOLD and ns.db.padActions then
        if ns.ItemActions and ns.ItemActions:Open() then return true end
        local V = ns.Vendor                             -- held away from any item, at the bank: its materials
        if V and V.bankOpen and V:OpenMaterials() then return true end
    end
    return self:Stick()
end
local stick = CreateFrame("Button", "ControllerCamHUD_StickKey", UIParent)
stick:RegisterForClicks("AnyDown", "AnyUp")
stick:SetScript("OnClick", ns.Protect(function(_, _, down) I:StickClick(down) end))

---------------------------------------------------------------------------
-- Your gold across your characters, on screen: one line over the game's bag window while it is open, by its top
-- right corner ("All your characters: 51g 20s"; with characters on more than one realm or side, first what the
-- ones you can send gold to have together). A line of our own, on a frame of our own: nothing of the game's bag
-- window is touched, ours is only placed by it. Nothing with one character alone: the bags say that already.
---------------------------------------------------------------------------
function I.GoldLine()
    local gold = I.Gold()
    local count = 0
    for _, g in ipairs(gold.groups) do count = count + #g.who end
    if count < 2 then return nil end
    local all = L["All your characters: %s"]:format(ns.MoneyColored(gold.total))
    if #gold.groups < 2 then return all end
    local me = Me()
    for _, g in ipairs(gold.groups) do
        for _, who in ipairs(g.who) do
            if who == me and #g.who > 1 and g.label ~= "" then
                return ("%s: %s   %s"):format(g.label, ns.MoneyColored(g.total), all)
            end
        end
    end
    return all
end

-- The game's bag window in sight (not while the HUD's own bag window stands in for it)
local function BagWindow()
    local B = ns.Bags
    if B and B.active and B.open then return nil end
    for _, name in ipairs({ "ContainerFrameCombinedBags", "ContainerFrame1" }) do
        local f = rawget(_G, name)
        if ns.ShownPlain(f) then return f end
    end
end

function I:ShowGold()
    local window = self.active and BagWindow() or nil
    local text = window and I.GoldLine() or nil
    local line = self.goldLine
    if not text then
        if line then line:Hide() end
        self.goldOn = nil
        return
    end
    if not line then
        line = CreateFrame("Frame", nil, UIParent)
        line:SetSize(10, 14)
        line.label = ns.FontString(line, 11, "RIGHT")
        line.label:SetPoint("RIGHT", line, "RIGHT", 0, 0)
        self.goldLine = line
    end
    if self.goldOn ~= window then
        line:ClearAllPoints()
        line:SetPoint("BOTTOMRIGHT", window, "TOPRIGHT", -8, 3)
        self.goldOn = window
    end
    line.label:SetText(text)
    line:Show()
end

local since = 0
owner:SetScript("OnUpdate", ns.Protect(function(_, dt)
    since = since + dt
    if since < 0.25 then return end
    since = 0
    I:Keys()
    I:ShowGold()
end))

---------------------------------------------------------------------------
-- Listening
---------------------------------------------------------------------------
local pending = false
local function Soon()
    if pending then return end
    pending = true
    C_Timer.After(0.3, function()
        pending = false
        local ok, err = pcall(function() I:ScanBags(); I:ScanBank() end)
        if not ok then ns.Error(err) end
    end)
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event)
    if event == "BANKFRAME_OPENED" then I.bankOpen = true
    elseif event == "BANKFRAME_CLOSED" then I:ScanBank(); I.bankOpen = false; I.bankSortedAt = nil; return end
    Soon()
end))

local listening = false
function I:Apply(run)
    -- what you carry is noted whenever the addon is loaded (the counts stay right for your other characters);
    -- the counts show in tooltips while the HUD runs
    if not self.watching then
        self.watching = true
        for _, e in ipairs({ "BAG_UPDATE_DELAYED", "PLAYER_MONEY", "BANKFRAME_OPENED", "BANKFRAME_CLOSED",
                             "PLAYERBANKSLOTS_CHANGED", "PLAYERREAGENTBANKSLOTS_CHANGED", "PLAYER_ENTERING_WORLD",
                             "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP" }) do
            pcall(events.RegisterEvent, events, e)
        end
        Soon()
    end
    self.active = run and true or false
    if self.active and not listening and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
        and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
        listening = true
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, ns.Protect(OnItem))
    end
end

ns.RegisterModule("inventory", I)

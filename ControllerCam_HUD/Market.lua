-- ControllerCam HUD: what things are worth.
--   * Vendor: what an item sells for, each and for a full stack, in its tooltip.
--   * Auction house: the lowest buyout per item you have seen while browsing, remembered with when you saw it,
--     in the tooltip too ("Auction: 1g 20s each, 3 days ago"). Nothing is searched for you: only what the
--     auction house shows you is noted.
-- The prices of both go into the item details window as well (ItemInfo.lua).

local ADDON, ns = ...
local L = ns.L

local M = { active = false }
ns.Market = M

ns.RegisterSetting({
    key = "vendorPrice", kind = "boolean", default = true, command = "vendorprice", section = "Bags, bank and vendor",
    label = "Vendor prices in tooltips", tip = "what an item sells for at a vendor, each and for a full stack",
})
ns.RegisterSetting({
    key = "auctionPrice", kind = "boolean", default = true, command = "auctionprice", section = "Bags, bank and vendor",
    label = "Auction prices in tooltips",
    tip = "the lowest buyout you have seen for an item at the auction house, and how long ago",
})

ns.RegisterSetting({
    key = "auctionScan", kind = "boolean", default = true, command = "auctionscan", section = "Bags, bank and vendor",
    label = "Read the auction house when you visit",
    tip = "the first visit in a while reads every price at once (allowed once every 15 minutes); /cchud scan starts a read",
})
ns.RegisterSetting({
    key = "auctionVerdict", kind = "boolean", default = true, command = "auctionverdict", section = "Bags, bank and vendor",
    label = "Best use of an item", tip = "in an item's tooltip, what to do with it: sell it at the auction house (and how much more that brings), sell it to a vendor, keep it, or keep it for a quest",
})
ns.RegisterSetting({
    key = "adviceUnsure", kind = "number", default = 1, min = 1, max = 2, command = "adviceunsure",
    section = "Bags, bank and vendor", choices = { "Keep", "Sell" },
    label = "Item advice: when unsure",
    tip = "Keep: only grey items and items you mark as junk are advised for sale; everything else is kept, with its prices. Sell: items with no reason to keep them go to the auction house where that pays, or else to a vendor",
})
M.UNSURE_NAMES = { L["Keep"], L["Sell"] }
ns.RegisterSetting({
    key = "craftCost", kind = "boolean", default = true, command = "craftcost", section = "Bags, bank and vendor",
    label = "Crafting cost in tooltips",
    tip = "for something your characters make: what its materials cost, and what it makes at the auction house after them and the house's cut",
})
ns.RegisterSaved("auctionScanAt", function(old) return tonumber(old) or 0 end)

-- Over its limit, a store keeps what you posted at the auction house first, then what was read most recently.
-- (It used to keep whichever came first in the saved table's order, which is no order: a different few hundred
-- items lost their prices and their history at each login.)
function M.Newest(list, max, when)
    local ids = {}
    for id in pairs(list) do ids[#ids + 1] = id end
    if #ids <= max then return list end
    local saved = rawget(_G, "ControllerCamHUDDB")                   -- (while the settings are read: the old ones)
    local ledger = (ns.db and ns.db.ahLedger) or (type(saved) == "table" and type(saved.ahLedger) == "table"
        and saved.ahLedger) or {}
    table.sort(ids, function(a, b)
        local x, y = ledger[a] ~= nil, ledger[b] ~= nil
        if x ~= y then return x end
        local s, t = when(list[a]), when(list[b])
        if s ~= t then return s > t end
        return a < b
    end)
    local out = {}
    for i = 1, max do out[ids[i]] = list[ids[i]] end
    return out
end

-- [itemID] = { p = lowest buyout each of another seller (copper), t = when (time()), n = their auctions up,
-- q = their items up, mine = your own auctions up then, own = true when only yours were up (p is then yours) }
local MAX = 6000
ns.RegisterSaved("auction", function(old)
    local out = {}
    if type(old) ~= "table" then return out end
    for id, rec in pairs(old) do
        if type(id) == "number" and type(rec) == "table" and tonumber(rec.p) and tonumber(rec.t) then
            out[id] = { p = tonumber(rec.p), t = tonumber(rec.t), n = tonumber(rec.n), q = tonumber(rec.q),
                        mine = tonumber(rec.mine), own = rec.own == true or nil }
        end
    end
    return M.Newest(out, MAX, function(r) return r.t end)
end)

local function Plain(v) if ns.IsSecret(v) then return nil end return v end

-- What merchants sell things for, as seen at their windows: [itemID] = copper each. Only what a merchant has
-- plenty of, for money (thread, flux, vials): what a crafting material costs to get, when no auction has it.
local MAX_MERCHANT = 2000
ns.RegisterSaved("merchantPrice", function(old)
    local out, n = {}, 0
    if type(old) ~= "table" then return out end
    for id, each in pairs(old) do
        if n >= MAX_MERCHANT then break end
        if type(id) == "number" and tonumber(each) and tonumber(each) > 0 then out[id] = tonumber(each); n = n + 1 end
    end
    return out
end)

function M.MerchantPrice(id)
    local list = ns.db and ns.db.merchantPrice
    return list and list[id] or nil
end

-- Which merchant you last saw it at: [itemID] = { name, zone } (The Mentor says where a material is sold)
ns.RegisterSaved("merchantSeen", function(old)
    local out, n = {}, 0
    if type(old) ~= "table" then return out end
    for id, rec in pairs(old) do
        if n >= MAX_MERCHANT then break end
        if type(id) == "number" and type(rec) == "table" and type(rec[1]) == "string" and type(rec[2]) == "string" then
            out[id] = { rec[1], rec[2] }; n = n + 1
        end
    end
    return out
end)

-- The open merchant's name and the zone you are in, or nil
local function Merchant()
    local ok, name = pcall(UnitName or function() end, "npc")
    local okZ, zone = pcall(GetRealZoneText or GetZoneText or function() end)
    name, zone = ok and Plain(name), okZ and Plain(zone)
    if type(name) ~= "string" or name == "" or type(zone) ~= "string" or zone == "" then return nil end
    return name, zone
end

-- The lowest price of each day, for the last 30 days: [itemID] = { { d = day number, p = copper }, ... }
local DAYS, MAX_HISTORY = 30, 5000
ns.RegisterSaved("auctionHistory", function(old)
    local out = {}
    if type(old) ~= "table" then return out end
    for id, list in pairs(old) do
        if type(id) == "number" and type(list) == "table" then
            local clean = {}
            for _, e in ipairs(list) do
                if type(e) == "table" and tonumber(e.d) and tonumber(e.p) then
                    clean[#clean + 1] = { d = tonumber(e.d), p = tonumber(e.p), o = tonumber(e.o), x = tonumber(e.x),
                                          c = tonumber(e.c) }
                end
            end
            if #clean > 0 then out[id] = clean end
        end
    end
    return M.Newest(out, MAX_HISTORY, function(h) return h[#h].d end)
end)

-- Items you marked to sell at the auction house, whatever the advice says (a pet you could learn, a potion you
-- could drink): [itemID] = true. The Market's R3 marks and unmarks.
ns.RegisterSaved("ahSell", function(old)
    local out = {}
    for id, on in pairs(type(old) == "table" and old or {}) do
        if type(id) == "number" and on == true then out[id] = true end
    end
    return out
end)
local function Today() return math.floor((time and time() or 0) / 86400) end
M.Today = Today

function M.History(id)
    local h = ns.db and ns.db.auctionHistory and ns.db.auctionHistory[id]
    return h or {}
end

local function Remember(id, each)
    local db = ns.db
    db.auctionHistory = db.auctionHistory or {}
    local h = db.auctionHistory[id]
    if not h then h = {}; db.auctionHistory[id] = h end
    local day = Today()
    local last = h[#h]
    if last and last.d == day then
        last.o = last.o or last.p                                  -- (a day kept before candles: its lowest)
        if each < last.p then last.p = each end
        if not last.x or each > last.x then last.x = each end
        last.c = each
    else
        -- p the day's lowest; for its candle: o where it opened (the first read), x the highest, c the last read
        h[#h + 1] = { d = day, p = each, o = each, x = each, c = each }
        while #h > DAYS do table.remove(h, 1) end
    end
end

-- A candle for each of the last `count` (14) days you read a price on, oldest first: { d, o = opened,
-- h = highest, l = lowest, c = closed }. Days you did not visit have none, so the candles stand side by side.
-- A day read once has no move of its own (it opened and closed on the same price): its candle opens where the
-- day before closed, so it shows the change from visit to visit, as a trading chart does. A day read more
-- than once keeps its own opening price.
function M.Candles(id, count)
    local out, prev = {}, nil
    for _, e in ipairs(M.History(id)) do
        local c = e.c or e.p
        local moved = e.o and (e.o ~= c or (e.x and e.x ~= e.p))
        local o = (moved and e.o) or (prev and prev.c) or e.o or e.p
        local candle = { d = e.d, o = o, c = c, l = math.min(e.p, o, c), h = math.max(e.x or e.p, o, c) }
        out[#out + 1] = candle
        prev = candle
    end
    count = count or 14
    while #out > count do table.remove(out, 1) end
    return out
end

-- Where the price went from your visit before last to your last: the change each (copper), as a share
-- (+0.12 = 12% up), the price now, the day of the last visit; or nil with fewer than two days of prices
function M.Change(id)
    local h = M.History(id)
    local last, prev = h[#h], h[#h - 1]
    if not (last and prev) then return nil end
    local now, was = last.c or last.p, prev.c or prev.p
    if not (was and was > 0 and now) then return nil end
    return now - was, (now - was) / was, now, last.d
end

-- The usual price: the middle of the last days before today (nil without them)
function M.Usual(id, days)
    local h, today, list = M.History(id), Today(), {}
    for i = #h, 1, -1 do
        local e = h[i]
        if e.d < today and e.d >= today - (days or 7) then list[#list + 1] = e.p end
    end
    if #list == 0 then return nil end
    table.sort(list)
    return list[math.ceil(#list / 2)], #list
end

-- Where today's price stands against the usual: a share (+0.12 = 12% above), or nil
function M.Trend(id)
    local now = M.Auction(id)
    local usual = M.Usual(id, 7)
    if not (now and usual and usual > 0) then return nil end
    return (now - usual) / usual
end

---------------------------------------------------------------------------
-- Reading
---------------------------------------------------------------------------
-- Sell price each, and how many make a stack
function M.Vendor(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not get then return nil end
    local ok, _, _, _, _, _, _, _, stack, _, _, price = pcall(get, id)
    price, stack = ok and Plain(price), ok and Plain(stack)
    if type(price) ~= "number" or price <= 0 then return nil end
    return price, (type(stack) == "number" and stack > 1) and stack or 1
end

-- How many make a stack (1 when not known): also for an item no vendor buys (most quest items), which M.Vendor
-- leaves out altogether
function M.Stack(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not get then return 1 end
    local ok, _, _, _, _, _, _, _, stack = pcall(get, id)
    stack = ok and Plain(stack)
    return (type(stack) == "number" and stack > 1) and stack or 1
end

function M.Auction(id)
    local rec = ns.db and ns.db.auction and ns.db.auction[id]
    if not rec then return nil end
    return rec.p, rec.t
end

local function Ago(t)
    local s = math.max(0, (time and time() or 0) - t)
    if s < 3600 then return L["just now"] end
    if s < 86400 then return L["%d hours ago"]:format(math.floor(s / 3600)) end
    return L["%d days ago"]:format(math.floor(s / 86400))
end
M.Ago = Ago

-- Under the advice, for a material of a recipe too far off to keep it for: which, and where to learn it
function M.LaterLines(id, verdict, want)
    if verdict == "quest" or (type(want) == "table" and want.recipe) then return {} end
    local Rc = ns.Recipes
    return Rc and Rc.Later(id) or {}
end

-- The price lines for an item: { { left, right }, ... }, short and in the coins' colours: "13c  2s 60c x20"
local GREY = "|cff9aa3b5"
local function Price(each, stack)
    local M_ = ns.MoneyColored
    if stack and stack > 1 then return M_(each) .. "   " .. M_(each * stack) .. GREY .. " x" .. stack .. "|r" end
    return M_(each)
end

-- A change in price as it is said everywhere: "+30c (+25%)" green, "-1s 20c (-8%)" red, "0%" grey
local GREEN, RED = "|cff6fe06a", "|cffff6060"
function M.ChangeText(by, share)
    if by == 0 then return GREY .. "0%|r" end
    local pct = math.floor(math.abs(share) * 100 + 0.5)
    local sign = by > 0 and "+" or "-"
    return (by > 0 and GREEN or RED) .. sign .. ns.Money(math.abs(by)) .. " (" .. sign .. pct .. "%)|r"
end

-- The same, short, for the auction line under a tooltip: "+25%" green, "-8%" red, "0%" grey
function M.ShareText(by, share)
    if by == 0 then return GREY .. "0%|r" end
    local pct = math.floor(math.abs(share) * 100 + 0.5)
    return (by > 0 and GREEN or RED) .. (by > 0 and "+" or "-") .. pct .. "%|r"
end

-- Where the price closed on each of the last `count` (14) days you read it, oldest first: the small line
-- beside the change, under an item's tooltip
function M.Closes(id, count)
    local h, out = M.History(id), {}
    for i = math.max(1, #h - (count or 14) + 1), #h do out[#out + 1] = h[i].c or h[i].p end
    return out
end

-- The light figures under the graph (2026-12-06: "the line graphs could benefit from some light text data too
-- to show % or value trends"): how far the price went over the days the graph covers, green up, red down, and its
-- lowest and highest on those days. -> left, right; nil with fewer than two days.
function M.GraphWords(id, count)
    local h = M.History(id)
    local from = math.max(1, #h - (count or 14) + 1)
    local first, last = h[from], h[#h]
    if not (first and last) or first == last then return nil end
    local was, now = first.c or first.p, last.c or last.p
    if not (was and was > 0 and now) then return nil end
    local lo, hi = math.huge, 0
    for i = from, #h do
        local v = h[i].c or h[i].p
        if v then lo, hi = math.min(lo, v), math.max(hi, v) end
    end
    local days = math.max(1, (last.d or 0) - (first.d or 0))
    local left = L["%s in %d days"]:format(M.ShareText(now - was, (now - was) / was), days)
    local right = GREY .. L["low %s, high %s"]:format(ns.Money(lo), ns.Money(hi)) .. "|r"
    return left, right
end

function M.Lines(id)
    local lines = {}
    local verdict, more, want
    if ns.db.auctionVerdict then verdict, more, want = M.Verdict(id) end
    if ns.db.vendorPrice and not verdict then                 -- (with advice: its scorecard has the vendor's price)
        local each, stack = M.Vendor(id)
        if each then lines[#lines + 1] = { L["Vendor"], Price(each, stack) } end
    end
    if ns.db.auctionVerdict then
        if verdict then
            -- what each way of using it is worth, the advice's own first (M.Scorecard)
            for _, r in ipairs(M.Scorecard(id, verdict, more, want, nil, true)) do
                lines[#lines + 1] = { r[1], r[2] .. (r.note and (GREY .. "  " .. r.note .. "|r") or "") }
            end
            -- where the recipe it is kept for is learned (Recipes.lua)
            for _, text in ipairs(verdict == "keep" and type(want) == "table" and want.lines or {}) do
                lines[#lines + 1] = { "", GREY .. text .. "|r" }
            end
            for i, text in ipairs(M.LaterLines(id, verdict, want)) do
                lines[#lines + 1] = { i == 1 and L["Recipes"] or "", GREY .. text .. "|r" }
            end
            -- a skill-up: the recipes it is for, as the profession's window showed them (orange, yellow)
            if verdict == "skill" then
                for i, r in ipairs(ns.Professions.Recipes(want, id)) do
                    lines[#lines + 1] = { i == 1 and L["Recipes"] or "", ns.Professions.RecipeText(r) }
                end
            end
        end
    end
    for _, l in ipairs(ns.ItemLibrary and ns.ItemLibrary.Lines(id) or {}) do lines[#lines + 1] = l end
    if ns.db.auctionPrice then
        local each, t = M.Auction(id)
        if each then
            local _, stack = M.Vendor(id)
            lines[#lines + 1] = { L["Auction"], Price(each, stack) .. "  " .. GREY .. Ago(t) .. "|r" }
            local by, share = M.Change(id)
            if by then lines[#lines + 1] = { L["Since your last visit"], M.ChangeText(by, share) } end
        end
    end
    if ns.db.auctionVerdict then
        local head, detail = M.CraftWords(M.CraftValue(id), true)
        if head then lines[#lines + 1] = { L["Crafting"], head } end
        if detail then lines[#lines + 1] = { "", GREY .. detail .. "|r" } end
    end
    for _, l in ipairs(M.CostLines(id)) do lines[#lines + 1] = l end
    return lines
end

-- What making one costs, by a recipe of yours, against what it sells for: { { label, value } } (TSM's crafting
-- cost): "Materials: 20s", "Profit: +94s" (after the house's cut), or which material has no price yet
function M.CostLines(id)
    local out = {}
    local P = ns.Professions
    if not (ns.db.craftCost and P and P.MakeCost) then return out end
    local c = P.MakeCost(id)
    if not c then return out end
    if c.missing then
        out[1] = { L["Materials"], GREY .. L["no price for %s yet"]:format(P.ItemName(c.missing)) .. "|r" }
        return out
    end
    out[1] = { L["Materials"], ns.MoneyColored(math.floor(c.cost + 0.5)) }
    if c.profit then
        local p = math.floor(c.profit + 0.5)
        out[2] = { L["Profit"], p >= 0 and ("|cff6fe06a+|r" .. ns.MoneyColored(p)) or ("|cffff6060-|r" .. ns.MoneyColored(-p)) }
    end
    return out
end

-- The panel under an item's tooltip: narrow, one line each, read top to bottom. The advice first, its keyword and
-- its gain picked out and its reason under it; after a small gap the facts (what a merchant asks for it, when it
-- is one of theirs; the prices; the change since your last visit with its graph; how many you hold):
--   Auction for +46s 25c  80% chance of sale
--   lighter armor than you wear
--
--   Cost: 45s
--   Vendor: 12s 50c
--   Auction: 75s (2 hours ago)  +8%  ~~~
--   You: Bag x2  ·  Sol x1
local GOLD, GAIN = "|cffffd100", "|cff6fe06a"
local function Labelled(label, value) return { GREY .. label .. ":|r " .. value } end

-- What the merchant asks for it, when the tooltip is over one of the merchant's items (or one to buy back):
-- price, how many for it
function M.MerchantCost(tooltip)
    if type(tooltip) ~= "table" or not tooltip.GetOwner then return nil end
    local ok, owner = pcall(tooltip.GetOwner, tooltip)
    if not ok or type(owner) ~= "table" or not owner.GetName then return nil end
    local okN, name = pcall(owner.GetName, owner)
    name = okN and Plain(name)
    if type(name) ~= "string" or not name:find("^MerchantItem%d+ItemButton$") then return nil end
    local okI, index = pcall(owner.GetID, owner)
    index = okI and Plain(index)
    if type(index) ~= "number" or index < 1 then return nil end
    local merchant = _G.MerchantFrame
    local tab = type(merchant) == "table" and rawget(merchant, "selectedTab")
    local price, count
    if tab == 2 then                                             -- the buyback tab
        if GetBuybackItemInfo then
            local okB, _, _, p, q = pcall(GetBuybackItemInfo, index)
            if okB then price, count = p, q end
        end
    else
        if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
            local okM, info = pcall(C_MerchantFrame.GetItemInfo, index)
            if okM and type(info) == "table" then price, count = info.price, info.stackCount end
        end
        if price == nil and GetMerchantItemInfo then
            local okM, _, _, p, q = pcall(GetMerchantItemInfo, index)
            if okM then price, count = p, q end
        end
    end
    price, count = Plain(price), Plain(count)
    if type(price) ~= "number" or price <= 0 then return nil end           -- paid in tokens or items: not ours to say
    return price, (type(count) == "number" and count > 1) and count or 1
end

-- One of a material as it is, against crafted (Professions.CraftValue), in words: the comparison and what it
-- comes from, or why there is none:
--   "Craft into Golden Rod: 94s each vs 43s as it is"
--   "Golden Rod sells for 1g 20s at auction; the other materials cost 20s"
-- or "Crafting into Copper Chain Belt isn't worth the effort: ...", or "No auction price for Golden Rod yet: ..."
function M.CraftWords(c, colored)
    if type(c) ~= "table" then return nil end
    local P = ns.Professions
    local money = colored and ns.MoneyColored or ns.Money
    local function Round(v) return math.max(0, math.floor(v + 0.5)) end
    if c.missing then
        return L["No auction price for %s yet: visit the auction house to compare"]:format(P.ItemName(c.missing))
    end
    local name = P.ItemName(c.product)
    local smelt = c.kind == "mining"
    local head
    if c.each <= 0 then
        head = L["Crafting into %s isn't worth the effort: the materials cost more than it sells for"]:format(name)
    else
        local made, own = money(Round(c.each)), money(Round(c.own or 0))
        if c.worth then
            head = (smelt and L["Smelt into %s: %s each vs %s as it is"] or L["Craft into %s: %s each vs %s as it is"])
                :format(name, made, own)
        else
            head = (smelt and L["Smelting into %s isn't worth the effort: %s each vs %s as it is"]
                or L["Crafting into %s isn't worth the effort: %s each vs %s as it is"]):format(name, made, own)
        end
    end
    local detail
    if c.held then                                     -- what you hold is not to buy, and the words say which
        local held = {}
        for _, rid in ipairs(c.held) do held[#held + 1] = P.ItemName(rid) end
        detail = L["%s sells for %s at auction; you already hold the %s, so the other materials cost you %s"]:format(
            name, money(Round(c.price)), table.concat(held, ", "), money(Round(c.others or 0)))
    elseif (c.others or 0) > 0 then
        detail = L["%s sells for %s at auction; the other materials cost %s"]:format(name, money(Round(c.price)),
            money(Round(c.others)))
    else
        detail = L["%s sells for %s at auction"]:format(name, money(Round(c.price)))
    end
    return head, detail, c.stale and L["these prices are %d days old"]:format(c.stale) or nil
end

-- The comparison for an item, when one of your recipes makes something of it (nil otherwise)
function M.CraftValue(id, bound)
    local P = ns.Professions
    if not (P and P.CraftValue and type(id) == "number") then return nil end
    local own = math.max((not bound and M.Auction(id) or 0) * 0.95, M.Vendor(id) or 0)   -- (after the house's cut)
    return P.CraftValue(id, own)
end

-- The advice, in lines of its own: { { text }, ... }; under it, for a material, what it is worth crafted
local function AdviceTail(lines, verdict, want, id)
    for _, text in ipairs(M.LaterLines(id, verdict, want)) do lines[#lines + 1] = { GREY .. text .. "|r" } end
    if verdict ~= "quest" and verdict ~= "equip" and verdict ~= "disenchant" then
        local c = (type(want) == "table" and want.value) or M.CraftValue(id)
        local head, detail, stale = M.CraftWords(c, true)
        if head then lines[#lines + 1] = { head } end
        if detail then lines[#lines + 1] = { GREY .. detail .. "|r" } end
        if stale then lines[#lines + 1] = { GREY .. stale .. "|r" } end
    end
    return lines
end

function M.Advice(verdict, more, want, id)
    return AdviceTail(M.AdviceOnly(verdict, more, want, id), verdict, want, id)
end

-- The advice under an item's tooltip, in the user's own layout (2026-12-06):
--   Keep: Hetkani's Cooking (150, now 74)
--   Auction: [arrow] 1s 53c  75%  11 hours ago
-- The best way first, its word in gold; then the auction line (the lowest price, which way it went since your
-- visit before last, the chance one sells, when the house was read); then why it is not kept, where that says
-- something (gear: how it compares with yours). No vendor line: the game's own "Sell Price" says it, unless a
-- vendor is the best way. What a material is kept for on another character is said short ("Hetkani's Cooking
-- (150, now 74)"); its recipe and where it is sold show on that character. Under it, one line more: what a
-- merchant sells it for (it caps what buyers pay), else, away from a vendor, the first of the advice's details.
-- All of it is in the Item details window (ItemInfo.lua).
local NOTHING = "no known need for it"
function M.TipAdvice(verdict, more, want, id, atVendor)
    local lines, rest = {}, {}
    local w = type(want) == "table" and want or {}
    local function Line(label, text, best) return { (best and GOLD or GREY) .. label .. ":|r " .. (text or "") } end
    local chance = (verdict == "auction" and w.chance) or M.SellChance(id) or M.CHANCE
    local auction = M.AuctionText(id, chance)
    -- another character's use, short; yours in full
    local short = (w.recipe and not w.recipe.mine and w.short)
        or (w.ahead and not w.ahead.mine and ns.Professions.AheadShort and ns.Professions.AheadShort(w.ahead))
    local note
    for _, r in ipairs(M.Scorecard(id, verdict, more, want)) do
        local line
        if r.kind == "auction" then
            note = note or r.note
            -- (auction prices asked off: the line only where it is the advice)
            if r.best or ns.db.auctionPrice then line = Line(L["Auction"], auction or r[2], r.best) end
        elseif r.kind == "vendor" then
            if r.best then
                local why = (w.plain and w.why) or (ns.db.sell and ns.db.sell.junk[id] and L["you marked it as junk"])
                    or (M.Quality(id) == 0 and L["grey items seldom sell at auction"])
                    or (M.Auction(id) and L["the auction house would bring little more"]) or L["no better use known"]
                local each = ns.db.vendorPrice and M.Vendor(id)
                line = Line(L["Vendor"], (each and (ns.MoneyColored(each) .. "  ") or "") .. GREY .. why .. "|r", true)
            end
        elseif r.kind == "keep" then
            local text = (r.best and short) or r[2]
            local said = verdict == "auction" and w.plain and w.why and text:find(w.why, 1, true)   -- (said under it)
            if r.best or not (said or text:find(L[NOTHING], 1, true)) then
                line = Line(verdict == "equip" and L["Equip"] or L["Keep"], text, r.best)
            end
        else                                                    -- Disenchant, Craft
            line = Line(r.kind == "disenchant" and L["Disenchant"] or L["Craft"], r[2], r.best)
        end
        if line and r.best then
            table.insert(lines, 1, line)
            -- sold: why, in a line under it ("crafters buy these at the auction house")
            if r.kind == "auction" and w.plain and w.why then rest[#rest + 1] = { GREY .. w.why .. "|r" } end
        elseif line then
            table.insert(rest, r.kind == "auction" and 1 or #rest + 1, line)
        end
    end
    for _, l in ipairs(rest) do lines[#lines + 1] = l end
    if note then
        lines[#lines + 1] = { GREY .. note .. "|r" }
    elseif not atVendor and not short then
        local more_, most = {}, 1
        if verdict == "skill" then                  -- what it is made into, the recipes with the window's arrows
            local all = M.AdviceOnly(verdict, more, want, id)
            for i = 3, #all do more_[#more_ + 1] = all[i] end
            most = 2
        end
        for _, t in ipairs(verdict == "keep" and w.lines or {}) do more_[#more_ + 1] = { GREY .. t .. "|r" } end
        AdviceTail(more_, verdict, want, id)
        for i = 1, math.min(most, #more_) do lines[#lines + 1] = more_[i] end
    end
    return lines
end

function M.AdviceOnly(verdict, more, want, id)
    local lines = { { GREY .. L["Recommendation"] .. ":|r" } }
    local function add(text) lines[#lines + 1] = { text } end
    local word = GOLD .. ((verdict == "auction" and L["Auction"]) or (verdict == "vendor" and L["Vendor"])
        or (verdict == "equip" and L["Equip"]) or (verdict == "quest" and L["Quest"]) or L["Keep"]) .. "|r"
    if verdict == "quest" then
        add(word)
        add(GREY .. ns.Quests.WantText(want) .. "|r")
        return lines
    end
    if verdict == "equip" then
        add(word)
        add(GREY .. L["better than what you wear"] .. "|r")
        local specs = M.SpecWords(want)
        if specs then add(GREY .. specs .. "|r") end
        local worth = M.WorthWords(want, true)                         -- binds when equipped: or sell it
        if worth then add(GREY .. worth .. "|r") end
        return lines
    end
    if verdict == "keep" then                                          -- and why: always
        add(word)
        local why = M.SpecWords(want) or (type(want) == "table" and want.why)
        if why then add(GREY .. why .. "|r") end
        for _, text in ipairs(type(want) == "table" and want.lines or {}) do add(GREY .. text .. "|r") end
        local worth = M.WorthWords(want, true) or M.FetchWords(want, true)
        if worth then add(GREY .. worth .. "|r") end
        return lines
    end
    if verdict == "disenchant" then
        -- Disenchant for +12s, who and their skill, and what it gives
        local de = GOLD .. L["Disenchant"] .. "|r"
        if more and more > 0 then add(L["%s for %s"]:format(de, GAIN .. "+" .. ns.Money(more) .. "|r")) else add(de) end
        add(GREY .. ns.Professions.Words(want) .. "|r")
        if want.skill then add(GREY .. L["what it gives still gives a skill-up"] .. "|r") end
        for _, m in ipairs(want.mats or {}) do add("   " .. ns.Professions.MatText(m)) end
        return lines
    end
    if verdict == "skill" then
        -- Keep for Cooking 221/225, and under it the recipes that still give a point, with the window's arrows
        add(L["%s for %s"]:format(word, ns.Professions.Words(want)))
        if want.via then add(GREY .. L["made into %s"]:format(ns.Professions.ItemName(want.via)) .. "|r") end
        for _, r in ipairs(ns.Professions.Recipes(want, id)) do add("   " .. ns.Professions.RecipeText(r)) end
    elseif verdict == "craft" then
        add(word)                                                      -- (the comparison follows: M.Advice)
    else
        if more and more > 0 then add(L["%s for %s"]:format(word, GAIN .. "+" .. ns.Money(more) .. "|r")) else add(word) end
        local chance = verdict == "auction" and type(want) == "table" and want.chance
        if chance then add(GREY .. L["%d%% chance of sale"]:format(math.floor(chance * 100 + 0.5)) .. "|r") end
        local why = (verdict == "auction" or verdict == "vendor") and type(want) == "table" and want.plain and want.why
        if why then add(GREY .. why .. "|r") end
    end
    return lines
end

-- The auction line's words: an arrow for which way the price went since your visit before last (green up, red
-- down; none when it held), the lowest price, the chance one sells, and when the house was read. Nil with no
-- price read. The arrows are the HUD's own (Media), coloured here: the game's fonts have none.
local ARROW = "|TInterface\\AddOns\\ControllerCam_HUD\\Media\\arrow_%s:11:11:0:0:16:16:0:16:0:16:%d:%d:%d|t "
function M.Marker(id)
    local by = M.Change(id)
    if not by or by == 0 then return "" end
    if by > 0 then return ARROW:format("up", 111, 224, 106) end
    return ARROW:format("down", 255, 96, 96)
end
function M.AuctionText(id, chance)
    local each, t = M.Auction(id)
    if not each then return nil end
    local text = M.Marker(id) .. ns.MoneyColored(each)
    if chance then text = text .. "  " .. ("%d%%"):format(math.floor(chance * 100 + 0.5)) end
    return text .. GREY .. "  " .. Ago(t) .. "|r"
end

-- The tooltip panel's parts: the facts (what a merchant asks, what making it costs), the advice (with the
-- auction line), and the price's last visits, for a graph at the bottom of the panel, as wide as it is. Short,
-- a line each (2026-12-05: "often very crowded, hard to read"; 2026-12-06: tighter still, the user's layout).
-- At a vendor the graph shows only where the price moved.
function M.TipLines(id, tooltip)
    local prices, advice, graph = {}, {}, nil
    local atVendor = (ns.Vendor and ns.Vendor.merchantOpen) and true or false
    local cost, count = M.MerchantCost(tooltip)
    if cost then
        prices[#prices + 1] = Labelled(L["Cost"], ns.MoneyColored(cost) .. (count > 1 and (GREY .. " x" .. count .. "|r") or ""))
    end
    local verdict, more, want
    if ns.db.auctionVerdict then verdict, more, want = M.Verdict(id) end
    if ns.db.vendorPrice and not verdict then                 -- (with advice: a vendor's line only where it is best)
        local each = M.Vendor(id)
        if each then prices[#prices + 1] = Labelled(L["Vendor"], ns.MoneyColored(each)) end
    end
    if ns.db.auctionPrice and M.Auction(id) then
        if not verdict then prices[#prices + 1] = Labelled(L["Auction"], M.AuctionText(id, M.SellChance(id))) end
        local by = M.Change(id)
        if by and not (atVendor and by == 0) then graph = M.Closes(id, 14) end
    end
    if not atVendor then
        local parts = {}
        for _, l in ipairs(M.CostLines(id)) do parts[#parts + 1] = GREY .. l[1] .. ":|r " .. l[2] end
        if #parts > 0 then prices[#prices + 1] = { table.concat(parts, "   ") } end
    end
    if verdict then advice = M.TipAdvice(verdict, more, want, id, atVendor) end
    return prices, advice, graph
end

---------------------------------------------------------------------------
-- The best use of an item: keep it, sell it to a vendor, or put it up at the auction house
---------------------------------------------------------------------------
local CUT = 0.95                                     -- what the auction house leaves you of a sale
M.BETTER, M.WORTH = 1.1, 100                         -- a tenth more than a vendor (after all the below), a silver a stack
-- and never for pennies: at least 10 copper more for each one, and something that sells for at least 25 copper
-- (Smooth Pebble at 8c against a vendor's 4c is not worth a trip to the auction house, however big a stack)
M.MIN_EACH, M.MIN_PRICE = 10, 25
-- The deposit: lost when an auction does not sell (given back when it does). The game works it out from the
-- item's vendor price and the auction's length; a share of the vendor price for a 24-hour auction stands in
-- for it here, as the real one can only be asked for an item put in the auction house's sell slot.
M.DEPOSIT = 0.30
M.CHANCE = 0.7                                       -- the chance of a sale when nothing says otherwise

function M.Deposit(id)
    local each = M.Vendor(id)
    return (each or 0) * M.DEPOSIT
end

-- The sell chance: how likely ONE auction of it is to sell before its time runs out, at `ask` each (the
-- suggested price when not given). The house shows what is up, never what sold, so the market's part is a
-- judgement, rounded to 5% (it is no more exact than that). It starts at 60% and moves by:
--   the asking price against the cheapest OTHER seller (your own auctions never count as the market) and
--   against the usual price (under sells, over waits);
--   how many other sellers' auctions are up (plenty is a busy market; next to none, few buyers look), or none
--   but yours;
--   where the price went this week (rising, falling, jumping about) and on how many days it was seen;
--   a price held up by the vendor floor, and a price read days ago.
-- A merchant who sells it for no more than you ask settles it: hardly anyone buys it here (5%).
-- Then what really happened to your own auctions of it (M.OWN_WEIGHT): each one that ended, sold or came back,
-- counts against the market's guess as one more try, so after a few it is mostly your own record.
-- Returns the chance (0.05 to 0.95) and what moved it, biggest first: { { text =, d = +/- share }, ... }.
M.ODDS = 0.60
M.OWN_WEIGHT = 3                         -- the market's guess counts as three auctions of your own
function M.Outcomes(id)
    local rec = ns.db and ns.db.ahLedger and ns.db.ahLedger[id]
    if not rec then return 0, 0 end
    return rec.sold or 0, rec.back or 0
end

function M.SellChance(id, ask)
    local rec = ns.db and ns.db.auction and ns.db.auction[id]
    if not rec then return nil end
    ask = ask or M.Suggest(id)
    local now = time and time() or 0
    local p, why = M.ODDS, {}
    local function By(d, text) p = p + d; why[#why + 1] = { text = text, d = d } end
    local function Done()
        p = math.floor(math.max(0.05, math.min(0.95, p)) * 20 + 0.5) / 20
        table.sort(why, function(a, b) return math.abs(a.d) > math.abs(b.d) end)
        return p, why
    end
    local shop = M.MerchantPrice(id)
    if ask and shop and ask >= shop * 0.98 then
        By(0.05 - p, L["a merchant sells it for %s"]:format(ns.Money(math.floor(shop + 0.5))))
        return Done()
    elseif shop then                                   -- under it: still, most buyers know where to get it
        By(-0.20, L["a merchant sells it for %s"]:format(ns.Money(math.floor(shop + 0.5))))
    end
    if rec.own then By(-0.10, L["only yours are up"]) end
    local age = now - (rec.t or 0)
    if age > 3 * 86400 then By(-0.15, L["old prices"]) elseif age > 86400 then By(-0.05, L["old prices"]) end
    local low = not rec.own and rec.p or nil
    if ask and low and low > 0 then
        local r = ask / low
        if r <= 0.96 then By(0.15, L["under the lowest"]) elseif r < 1 then By(0.10, L["under the lowest"])
        elseif r > 1.15 then By(-0.20, L["over the lowest"]) elseif r > 1.02 then By(-0.10, L["over the lowest"]) end
    end
    local usual, days = M.Usual(id, 7)
    if ask and usual and usual > 0 then
        local u = ask / usual
        if u <= 0.85 then By(0.10, L["under the usual"]) elseif u <= 1 then By(0.05, L["under the usual"])
        elseif u > 1.3 then By(-0.15, L["over the usual"]) elseif u > 1.15 then By(-0.05, L["over the usual"]) end
    end
    if (days or 0) >= 3 then By(0.05, L["seen on several days"]) end
    if rec.n then
        if rec.n >= 30 then By(0.05, L["a busy market"]) elseif rec.n <= 2 then By(-0.10, L["hardly any up"]) end
    end
    local trend = M.Trend(id)
    if trend and trend > 0.10 then By(0.05, L["prices rising"])
    elseif trend and trend < -0.15 then By(-0.10, L["prices falling"]) end
    local lo, hi, today = nil, nil, Today()
    for _, e in ipairs(M.History(id)) do
        if e.d > today - 7 and e.d <= today then
            lo, hi = math.min(lo or e.p, e.p), math.max(hi or e.p, e.p)
        end
    end
    if (days or 0) >= 3 and lo and hi > lo * 1.6 then By(-0.05, L["prices jump about"]) end
    local vendor = M.Vendor(id)
    if ask and vendor and ask * CUT <= vendor * 1.06 then By(-0.05, L["held up by the vendor floor"]) end
    -- your own auctions of it that ended: sold, or came back (Sales.lua counts them)
    local sold, back = M.Outcomes(id)
    if sold + back > 0 then
        local market = math.max(0.05, math.min(0.95, p))
        p = market
        local own = (market * M.OWN_WEIGHT + sold) / (M.OWN_WEIGHT + sold + back)
        local d = own - market
        if math.abs(d) >= 0.025 then
            By(d, (d > 0 and L["yours sold here before"] or L["yours went unsold before"])
                .. " (" .. L["%d of %d auctions sold"]:format(sold, sold + back) .. ")")
        else
            p = own
        end
    end
    return Done()
end
M.ICON = {
    auction = "|TInterface\\Minimap\\Tracking\\Auctioneer:14:14|t",
    vendor = "|TInterface\\Icons\\INV_Misc_Coin_01:14:14:0:0:64:64:5:59:5:59|t",
    keep = "|TInterface\\Icons\\INV_Misc_Bag_08:14:14:0:0:64:64:5:59:5:59|t",
    quest = "|TInterface\\GossipFrame\\ActiveQuestIcon:14:14|t",
    starts = "|TInterface\\GossipFrame\\AvailableQuestIcon:14:14|t",
    disenchant = "|TInterface\\Icons\\Trade_Engraving:14:14:0:0:64:64:5:59:5:59|t",
}
M.WORDS = { auction = L["Auction house"], vendor = L["Vendor"], keep = L["Keep"], equip = L["Equip"], quest = L["Quest"],
            disenchant = L["Disenchant"] }

-- How much better or worse, as a whole percent: "+12%", "-3%" (gain: Vendor.Gains' share)
function M.Pct(gain)
    local n = math.min(999, math.floor(math.abs(gain) * 100 + 0.5))
    return ((gain < 0 and n > 0) and "-" or "+") .. n .. "%"
end

-- A spec of yours in words: its name, "Retribution (other spec)"; one the game gives no name for is said
-- plainly ("your other spec", "talent tree 2"; the one you have on: "this spec", or nil)
local function SpecLabel(s)
    if s.rel == "current" then return s.name end
    if s.rel == "other" then return s.name and L["%s (other spec)"]:format(s.name) or L["your other spec"] end
    return s.name and L["%s (not your spec)"]:format(s.name) or L["talent tree %d"]:format(s.tree or 0)
end

-- Which of your specs an upgrade is for and by how much, in words (want.specs: Vendor.Gains' entries it is better
-- for; want.also: the others it is gear for, with how much it would change), or nil when there is nothing to say:
-- "Upgrade: +12% Retribution, -3% Holy (other spec)". How much is by the stats, against what it would take the
-- place of (2026-12-05: "tell you if something is an upgrade for you straight up"); never by an item level.
-- The spec you have on, unnamed, is "this spec" beside others, or left out (its percent alone where there is one).
function M.SpecWords(want)
    local specs = type(want) == "table" and want.specs
    if type(specs) ~= "table" or #specs == 0 then return nil end
    local also = type(want.also) == "table" and want.also or {}
    local parts, named = {}, false
    local alone = #specs + #also == 1
    local function add(s)
        local label = SpecLabel(s)
        named = named or label ~= nil or s.gain ~= nil
        if not label and not (alone and s.gain) then label = L["this spec"] end
        if s.gain then label = label and (M.Pct(s.gain) .. " " .. label) or M.Pct(s.gain) end
        parts[#parts + 1] = label
    end
    for _, s in ipairs(specs) do add(s) end
    for _, s in ipairs(also) do if s.gain then add(s) end end
    if not named then return nil end
    return L["Upgrade: %s"]:format(table.concat(parts, ", "))
end

-- Gear for you that is no upgrade: how it compares with yours for each spec of yours, "against yours: -8%
-- Retribution, -3% Holy (other spec)"; nil for anything else, or where the game gives no stats to go by
function M.AgainstWords(id)
    local V = ns.Vendor
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not (V and V.Gains and get) then return nil end
    local ok, _, _, _, equipLoc, _, classID = pcall(get, id)
    if not (ok and (classID == 2 or classID == 4)) then return nil end
    local parts = {}
    local gains = V.Gains(id, equipLoc)
    for _, e in ipairs(gains) do
        if e.better then return nil end
        if e.gain then
            local label = SpecLabel(e) or (#gains > 1 and L["this spec"]) or nil
            parts[#parts + 1] = label and (M.Pct(e.gain) .. " " .. label) or M.Pct(e.gain)
        end
    end
    if #parts == 0 then return nil end
    return L["against yours: %s"]:format(table.concat(parts, ", "))
end

-- The best use in words, with its icon: "Auction house +22c  80% likely to sell", "Skill-up: Alchemy 50/150"
function M.BestText(verdict, more, want)
    local right
    if verdict == "skill" then
        right = M.ICON.keep .. " " .. L["Skill-up: %s"]:format(ns.Professions.Words(want))
    elseif verdict == "craft" then
        return M.ICON.keep .. " " .. ns.Professions.Words(want)
    elseif verdict == "disenchant" then
        right = M.ICON.disenchant .. " " .. L["Disenchant"] .. GREY .. "  " .. ns.Professions.Words(want) .. "|r"
    elseif verdict == "quest" then
        local icon = (type(want) == "table" and want.starts) and M.ICON.starts or M.ICON.quest
        return icon .. " " .. L["Quest: %s"]:format(ns.Quests.WantText(want))
    else
        right = (M.ICON[verdict] or "") .. " " .. (M.WORDS[verdict] or tostring(verdict))
        local specs = (verdict == "equip" or verdict == "keep") and M.SpecWords(want)
        if not specs and verdict == "keep" and type(want) == "table" then specs = want.why end   -- (Keep says why)
        if specs then right = right .. GREY .. "  " .. specs .. "|r" end
        local worth = (verdict == "equip" or verdict == "keep") and (M.WorthWords(want, true) or M.FetchWords(want, true))
        if worth then right = right .. GREY .. "  ·  " .. worth .. "|r" end
        local plain = (verdict == "auction" or verdict == "vendor") and type(want) == "table" and want.plain and want.why
        if plain then right = right .. GREY .. "  " .. plain .. "|r" end
    end
    if more and verdict ~= "skill" then right = right .. "  |cff6fe06a+|r" .. ns.MoneyColored(more) end
    local chance = verdict == "auction" and type(want) == "table" and want.chance
    if chance then right = right .. GREY .. "  " .. L["%d%% likely to sell"]:format(math.floor(chance * 100 + 0.5)) .. "|r" end
    return right
end

-- The whole auction house read lately (in the last three days): an item it had none of is not sold there
M.LATELY = 3 * 86400
function M.ReadLately()
    local read = ns.db and ns.db.auctionReadAt or 0
    return read > 0 and (time and time() or 0) - read < M.LATELY
end

-- An item's quality (0 grey ... ), or nil
function M.Quality(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not get then return nil end
    local ok, _, _, quality = pcall(get, id)
    quality = ok and Plain(quality)
    return type(quality) == "number" and quality or nil
end

-- Enough prices to go by: the whole house read in the last two weeks, or 20 prices noted in that time
M.FRESH_DATA = 14 * 86400
function M.HasData()
    local db = ns.db
    if not db then return false end
    local now = time and time() or 0
    if (db.auctionReadAt or 0) > 0 and now - db.auctionReadAt < M.FRESH_DATA then return true end
    local n = 0
    for _, rec in pairs(db.auction or {}) do
        if now - (rec.t or 0) < M.FRESH_DATA then
            n = n + 1
            if n >= 20 then return true end
        end
    end
    return false
end

-- "auction" (with how much more it brings than a vendor), "vendor", "keep", "quest" (with what a quest of yours
-- wants it for: Quests.lua), "skill" (with who can still learn from it: Professions.lua), or nil when there is
-- nothing to say. bound: it cannot go to the auction house.
-- "keep" always comes with its reason (want.why, shown beside it): never a bare Keep
local function Kept(why, want)
    want = type(want) == "table" and want or {}
    want.why = why
    return "keep", nil, want
end
M.Kept = Kept

-- Kept for being in one of the game's equipment sets (V.EquipmentSetOf: its name, or "" without one)
function M.SetWords(set)
    if set ~= "" then return L["in your equipment set %s"]:format(set) end
    return L["in one of your equipment sets"]
end

-- Do you wear one of these now?
function M.Wearing(id)
    if not GetInventoryItemLink then return false end
    for slot = 1, 19 do
        local ok, link = pcall(GetInventoryItemLink, "player", slot)
        link = ok and Plain(link)
        if type(link) == "string" and tonumber(link:match("item:(%d+)")) == id then return true end
    end
    return false
end

-- How many of these are in your bags
function M.InBags(id)
    if not (C_Container and C_Container.GetContainerItemInfo) then return 0 end
    local n = 0
    for bag = 0, (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4) do
        local okN, slots = pcall(C_Container.GetContainerNumSlots, bag)
        for slot = 1, (okN and tonumber(slots)) or 0 do
            local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
            if ok and type(info) == "table" and Plain(info.itemID) == id then
                local count = Plain(info.stackCount)
                n = n + (type(count) == "number" and count or 1)
            end
        end
    end
    return n
end

-- Is every one of these in your bags bound to you? (nil when none is there to look at)
function M.BoundInBags(id)
    if not (C_Container and C_Container.GetContainerItemInfo) then return nil end
    local seen, free = false, false
    for bag = 0, (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4) do
        local okN, slots = pcall(C_Container.GetContainerNumSlots, bag)
        for slot = 1, (okN and tonumber(slots)) or 0 do
            local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
            if ok and type(info) == "table" and Plain(info.itemID) == id then
                seen = true
                if Plain(info.isBound) ~= true then free = true end
            end
        end
    end
    if not seen then return nil end
    return not free
end

-- An upgrade that binds when equipped and is not bound yet could be sold instead: what it fetches at the
-- auction house goes with the advice (want.worth, each), and want.rich when that is clearly more than an
-- upgrade is worth to you: at least M.BOE_RICH for each level of yours (10g 50s at 42; an item for 21 gold at
-- 42 is half a riding skill) and ten times a vendor's price.
M.BOE_RICH = 2500
function M.BoeWorth(id, bound, want)
    if bound == nil then bound = M.BoundInBags(id) end
    if bound then return want end
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not get then return want end
    local ok, bind = pcall(function() return select(14, get(id)) end)
    if not ok or Plain(bind) ~= 2 then return want end                -- 2: binds when equipped
    local price = M.Auction(id)
    if not price then return want end
    want = type(want) == "table" and want or {}
    want.worth = price
    local level = Plain(UnitLevel and UnitLevel("player"))
    level = type(level) == "number" and level or 1
    want.rich = price * CUT >= math.max(M.BOE_RICH * level, (M.Vendor(id) or 0) * 10)
    return want
end

-- What a BoE upgrade fetches, in words: "worth 12g 40s at auction", and when that beats wearing it
function M.WorthWords(want, colored)
    if type(want) ~= "table" or not want.worth then return nil end
    local money = colored and ns.MoneyColored(want.worth) or ns.Money(want.worth)
    local text = L["worth %s at auction"]:format(money)
    if want.rich then text = text .. ": " .. L["more than it is worth to wear"] end
    return text
end

-- The default is to sell it: at the auction house where that pays, else to a vendor. Unless it is an upgrade
-- for you or another character of yours, it gives one of yours a skill-up (or an enchanter of yours would
-- rather disenchant it), a quest you can still do wants it, or you use it (what you wear, your one tool of its
-- kind, the best potion of its kind you carry, what you chose to keep). Each of those says which and why.
function M.Verdict(id, bound)
    local sell = ns.db.sell
    if sell and sell.keep[id] then
        return Kept(sell.fav and sell.fav[id] and L["you marked it as a favourite"] or L["you chose to keep it"])
    end
    if sell and sell.junk[id] then return "vendor" end
    -- marked in the Market to sell at the auction house: so it is, whatever else could keep it
    if ns.db.ahSell and ns.db.ahSell[id] and not bound then
        local more, how = M.Fetches(id, bound)
        how = how or { chance = M.SellChance(id) }
        how.why, how.plain, how.marked = L["you marked it for the auction house"], true, true
        return "auction", more, how
    end
    local quest = ns.Quests and ns.Quests.ItemWant and ns.Quests.ItemWant(id)
    if quest then return "quest", nil, quest end                         -- a quest of yours still needs it
    -- a recipe or a skill book one of your characters can still use (Recipes.lua)
    local book = ns.Recipes and ns.Recipes.Book(id)
    if book then return Kept(book.why, M.WithFetch(id, bound, book)) end
    -- A quest item no quest of yours needs (Green Hills of Stranglethorn pages once the quest is done, Gorilla
    -- Fangs) is never kept: the auction house where there is any market for it, else a vendor, else nothing is
    -- said. The best consumable of its kind you carry (a potion, Rumsey Rum) is kept unless the auction house
    -- pays clearly more.
    local soft, questItem
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if get then
        local ok, _, _, _, equipLoc, _, classID, subclassID = pcall(get, id)
        if ok and classID == 12 then questItem = true end                 -- a quest item (none of yours wants it)
        local Vn = ns.Vendor
        if ok and Vn and Vn.IsTool and Vn.IsTool(id, classID, subclassID) and Vn.LastTool(id) then
            return Kept(L["your only tool of its kind"])
        end
        local V = ns.Vendor
        if ok and V and V.Gains and (classID == 2 or classID == 4) then
            local specs, also = {}, {}
            for _, e in ipairs(V.Gains(id, equipLoc)) do
                if e.better then specs[#specs + 1] = e elseif e.gain then also[#also + 1] = e end
            end
            if #specs > 0 then
                -- better than what you wear: put it on. Better only for another spec of yours: kept for it.
                -- (which specs and by how much, when there is something to say: M.SpecWords)
                local want = { specs = specs, also = also }
                if not M.SpecWords(want) then want = nil end
                want = M.BoeWorth(id, bound, want)                         -- (what it would fetch instead)
                for _, spec in ipairs(specs) do
                    if spec.rel == "current" then
                        if want then return "equip", nil, want end
                        return "equip"
                    end
                end
                -- (gear of one of your equipment sets says so first: it is already that spec's)
                local set = V.EquipmentSetOf and V.EquipmentSetOf(id)
                if set then return Kept(M.SetWords(set)) end
                return Kept(L["an upgrade for another spec of yours"], want)
            end
        end
        if ok and V and V.KeepConsumable and classID == 0 and V.KeepConsumable(id, nil, classID) then
            soft = true                                                    -- the best of its kind you carry
        end
        -- one you wear is kept; another of it in your bags is a spare, yours to sell (unless it is an upgrade
        -- somewhere, said above, or for another character of yours, below)
        local gear = ok and (classID == 2 or classID == 4)
        local worn = gear and M.Wearing(id)
        local spare = worn and M.InBags(id) > 0
        if worn and not spare then
            return Kept(L["you wear it"])
        end
        -- in one of the game's equipment sets: always yours to keep
        local set = gear and not spare and V and V.EquipmentSetOf and V.EquipmentSetOf(id)
        if set then
            return Kept(M.SetWords(set))
        end
        -- the best you own for one of your specs (your Protection sword and shield while you play Holy)
        if gear and not spare and V and V.BestFor then
            local best = V.BestFor(id, equipLoc)
            if #best > 0 then
                local names = {}
                for _, spec in ipairs(best) do if spec.name then names[#names + 1] = spec.name end end
                return Kept(#names > 0 and L["your %s gear"]:format(table.concat(names, ", "))
                    or L["gear for one of your specs"])
            end
        end
        -- something you use and keep (a sleeping bag, a toy, a hearthstone), and anything unique. Not a companion
        -- pet (Miscellaneous, Companion Pets): one more of those is for sale, like any other goods.
        local pet = ok and classID == 15 and subclassID == 2
        if ok and not pet and V and V.Reusable and V.Reusable(id) then return Kept(L["you use it"]) end
        if ok and not pet and V and V.UniqueKeep and V.UniqueKeep(id, nil, classID) then return Kept(L["unique, and yours"]) end
        -- an upgrade for another character of yours: "Upgrade for Sol" (mail it over)
        if ok and V and V.AltUpgrades and (classID == 2 or classID == 4) then
            local alts = V.AltUpgrades(id, equipLoc, bound)
            if #alts > 0 then
                local names = {}
                for i, c in ipairs(alts) do
                    if i <= 3 then names[#names + 1] = (c.who:match("^([^-]+)") or c.who) end
                end
                return Kept(L["Upgrade for %s"]:format(table.concat(names, ", ")), M.BoeWorth(id, bound, { alts = alts }))
            end
        end
        -- gear one of your enchanters would rather disenchant than sell (Professions.lua)
        if ok and (classID == 2 or classID == 4) and ns.Professions and ns.Professions.Disenchant then
            local own = math.max((not bound and M.Auction(id) or 0) * CUT, M.Vendor(id) or 0)
            local de = ns.Professions.Disenchant(id, own, bound)
            if de then
                local more = de.value and de.value > own and math.floor(de.value - own + 0.5) or nil
                return "disenchant", more, de
            end
        end
        -- white, or an unbound green that binds when equipped, below what you wear or not your armour type: to a
        -- vendor, or the auction house where it pays clearly more (whatever "when unsure" says: this is sure)
        if ok and V and V.PlainlySellable and (classID == 2 or classID == 4) then
            if bound == nil then bound = M.BoundInBags(id) end
            local plain = V.PlainlySellable(id, equipLoc, bound, classID, subclassID)
            if plain then
                local more, how = M.Fetches(id, bound)
                if more then
                    how = how or {}
                    how.why, how.plain = plain, true
                    return "auction", more, how
                end
                if M.Vendor(id) then return "vendor", nil, { why = plain, plain = true } end
            end
        end
        -- bound gear no spec of yours can use (a dungeon's mail once you wear plate): a vendor's, saying why. Only
        -- bound: what is not can go to the auction house, and the advice below covers it.
        if ok and V and V.BoundSale and (classID == 2 or classID == 4) then
            if bound == nil then bound = M.BoundInBags(id) end
            local why = bound and V.BoundSale(id, nil, true)
            if why and M.Vendor(id) then return "vendor", nil, { why = why, plain = true, unusable = true } end
        end
    end
    -- a Cooking or First Aid material one of your characters could still level with, also for a recipe not
    -- learned yet: kept, with where the recipe is learned (Recipes.lua). A recipe the profession's window showed
    -- as still giving a point says so as ever (a skill-up).
    local cook = ns.Recipes and ns.Recipes.Keep(id)
    if cook then
        local P = ns.Professions
        local learnt = P and P.Wants(id)
        if learnt and (learnt.mine or not cook.recipe.mine) then return "skill", nil, learnt end
        if not cook.recipe.mine then                                 -- (yours come before another character's)
            local ahead = P and P.Ahead(id)
            if ahead and ahead.mine then return Kept(P.AheadWords(ahead), { ahead = ahead }) end
        end
        return Kept(cook.why, M.WithFetch(id, bound, cook))
    end
    if soft and not M.Fetches(id, bound) then return Kept(L["your best of its kind"]) end
    -- grey: to a vendor. It may be up at the auction house for more, but grey things there seldom sell
    if M.Quality(id) == 0 then
        if M.Vendor(id) then return "vendor" end
        return nil
    end
    local want = ns.Professions and ns.Professions.Wants(id)
    if want then return "skill", nil, want end                             -- one of yours still learns from it
    -- what one of your professions will use soon (the levelling guides' next steps, the recipes ahead)
    local ahead = ns.Professions and ns.Professions.Ahead and ns.Professions.Ahead(id)
    if ahead then return Kept(ns.Professions.AheadWords(ahead), { ahead = ahead }) end
    -- one of Forever's own materials (ItemLibrary.lua) a profession of one of your characters uses: kept for it
    local IL = ns.ItemLibrary
    local yours = IL and IL.YoursUse(id)
    if yours then
        return Kept(L["one of your characters uses it: %s"]:format(yours), M.WithFetch(id, bound, { library = true }))
    end
    local vendor = M.Vendor(id)
    local auction = not bound and M.Auction(id)
    local own = math.max((auction or 0) * CUT, vendor or 0)
    local craft = ns.Professions and ns.Professions.Crafts(id, own)
    if craft then return "craft", math.floor(craft.each - own + 0.5), craft end   -- worth more made into something
    local more, how = M.Fetches(id, bound)
    if more then
        if M.Novelty(id) then                       -- a pet, a mount, a toy, a holiday thing: sold, not kept unsure
            how = how or {}
            how.why, how.plain, how.novelty = L["collectors look for these at the auction house"], true, true
            return "auction", more, how
        end
        if IL and IL.Get(id) then                   -- a Forever material: crafters buy it, sold, not kept unsure
            how = how or {}
            how.why, how.plain, how.library = L["crafters buy these at the auction house"], true, true
            return "auction", more, how
        end
        if M.KeepWhenUnsure() then return M.Unsure(id, more, how) end
        return "auction", more, how
    end
    if vendor then
        if M.KeepWhenUnsure() then return M.Unsure(id) end
        return "vendor"
    end
    -- a quest item no vendor buys, with buyers at the auction house all the same: there, however little it brings
    if questItem and auction then
        if M.KeepWhenUnsure() then return M.Unsure(id, 0, { chance = M.SellChance(id) or M.CHANCE }) end
        return "auction", nil, { chance = M.SellChance(id) or M.CHANCE }
    end
    return nil
end

-- When nothing says what an item is for: kept (the setting "Item advice: when unsure", Keep, the default) or sold
-- (Sell: the auction house where it pays, else a vendor). Only grey items and your junk are junk either way.
function M.KeepWhenUnsure() return (tonumber(ns.db and ns.db.adviceUnsure) or 1) ~= 2 end

-- Kept for want of a reason to sell it: what the auction house could fetch goes with it, as a note (want.fetch:
-- its price each; want.gain: over a vendor, each; want.chance), and the Market still offers it for sale
-- (want.unsure)
function M.Unsure(id, gain, how)
    local want = type(how) == "table" and how or {}
    want.unsure = true
    if gain then want.gain, want.fetch = gain, M.Auction(id) end
    return Kept(L["kept: not marked or known as junk"], want)
end

-- With a keep for a recipe: what the auction house would give for it instead (want.fetch), to choose by
function M.WithFetch(id, bound, want)
    if not bound then want.fetch = M.Auction(id) end
    return want
end

-- The note: "could fetch 7s at the auction house"
function M.FetchWords(want, colored)
    if type(want) ~= "table" or not want.fetch then return nil end
    return L["could fetch %s at the auction house"]:format(colored and ns.MoneyColored(want.fetch) or ns.Money(want.fetch))
end

-- The auction house when what it can be expected to bring is clearly more than a vendor pays, and the
-- difference over a full stack is worth the trip (a silver). Expected: it sells (its chance, M.SellChance) for
-- the price after the house's cut; or it does not, the deposit is lost and it goes to a vendor after all.
-- How much more it brings, and { chance, deposit }; or nil.
function M.Fetches(id, bound)
    local auction = not bound and M.Auction(id)
    if not auction then return nil end
    local v = M.Vendor(id) or 0
    local p = M.SellChance(id) or M.CHANCE
    local expect = p * auction * CUT + (1 - p) * (v - M.Deposit(id))
    local stack = M.Stack(id)                 -- (not M.Vendor's: with no vendor price, that said a stack of one)
    if expect > v * M.BETTER and (expect - v) * stack >= M.WORTH and expect - v >= M.MIN_EACH
        and auction >= M.MIN_PRICE then
        return math.floor(expect - v + 0.5), { chance = p, deposit = M.Deposit(id) }
    end
    return nil
end

-- A collectible: a companion pet, a mount, a holiday thing (Miscellaneous: 2, 5, 3) or a toy. One more of these
-- is for sale like any goods (2026-12-05: the user's Ancona Chicken sat in their bags as "Keep"; "novelty items
-- are often of auction value").
M.NOVELTY = { [2] = true, [3] = true, [5] = true }
function M.Novelty(id)
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if get then
        local ok, _, _, _, _, _, classID, subclassID = pcall(get, id)
        if ok and classID == 15 and M.NOVELTY[subclassID or -1] then return true end
    end
    if C_ToyBox and C_ToyBox.GetToyInfo then
        local ok, toy = pcall(C_ToyBox.GetToyInfo, id)
        if ok and toy ~= nil and not ns.IsSecret(toy) then return true end
    end
    return false
end

-- What one is expected to bring at the auction house at `price`: sold (its chance) for the price after the
-- house's cut, or not, the deposit lost and a vendor paid after all (as M.Fetches reckons it)
function M.Expected(id, price, chance)
    local v = M.Vendor(id) or 0
    return chance * price * CUT + (1 - chance) * (v - M.Deposit(id))
end

---------------------------------------------------------------------------
-- What each way of using an item is worth, side by side (2026-12-05: "rate item value and show how something
-- adds up as a keep, vendor, auction"). The advice's own way first, its name in gold; the others after it:
--   Sell at auction    ~37s  40% likely to sell     (expected, after the cut, the chance and a lost deposit)
--   Sell to a vendor   25c
--   Keep               a collectible: keep it if you want it      (why it is kept, or why not)
-- with Disenchant or Craft where one of yours would rather. Each, for one (stack: the vendor's price for a
-- stack too). Returns { { label, text, kind =, best =, note = } }; note: what a merchant sells it for, which no
-- buyer at the auction house pays more than.
---------------------------------------------------------------------------
function M.Scorecard(id, verdict, more, want, bound, stack)
    local rows = {}
    if not verdict then return rows end
    local w = type(want) == "table" and want or {}
    local money = ns.MoneyColored
    local grey = M.Quality(id) == 0
    local function add(kind, label, text, note) rows[#rows + 1] = { label, text, kind = kind, note = note } end
    if not bound and not grey then
        local price = M.Auction(id)
        if price then
            local chance = (verdict == "auction" and w.chance) or M.SellChance(id) or M.CHANCE
            local expect = math.max(0, math.floor(M.Expected(id, price, chance) + 0.5))
            local shop = M.MerchantPrice(id)
            add("auction", L["Sell at auction"], "~" .. money(expect) .. GREY .. "  "
                .. L["%d%% likely to sell"]:format(math.floor(chance * 100 + 0.5)) .. "|r",
                shop and L["a merchant sells it for %s"]:format(ns.Money(math.floor(shop + 0.5))) or nil)
        elseif verdict ~= "quest" and not M.ReadLately() and (M.Novelty(id) or (M.Quality(id) or 0) >= 2
            or (ns.ItemLibrary and ns.ItemLibrary.Get(id))) then
            -- (a collectible, gear, or a Forever material: worth a look. Read lately and none up: the house
            -- doesn't sell it)
            add("auction", L["Sell at auction"], GREY .. L["no price read yet"] .. "|r")
        end
    end
    local each, size = M.Vendor(id)
    if each then add("vendor", L["Sell to a vendor"], stack and Price(each, size) or money(each)) end
    if verdict == "disenchant" then
        add("disenchant", L["Disenchant"], (w.value and ("~" .. money(math.floor(w.value + 0.5)) .. "  ") or "")
            .. GREY .. ns.Professions.Words(want) .. "|r")
    elseif verdict == "craft" then
        add("craft", L["Craft"], (w.each and (money(math.floor(w.each + 0.5)) .. "  ") or "")
            .. GREY .. ns.Professions.Words(want) .. "|r")
    end
    local keeps = verdict == "keep" or verdict == "quest" or verdict == "equip" or verdict == "skill"
    if keeps or not grey then
        local label, text = L["Keep"], nil
        -- gear that is no upgrade: how it compares with yours ("against yours: -8% Retribution")
        local against = (not keeps or (verdict == "keep" and w.unsure)) and M.AgainstWords(id) or nil
        -- a Forever material: the professions that use it (ItemLibrary.lua)
        local uses = ns.ItemLibrary and ns.ItemLibrary.UsesText(id, true)
        if verdict == "quest" then text = L["Quest: %s"]:format(ns.Quests.WantText(want))
        elseif verdict == "equip" then label, text = L["Equip"], M.SpecWords(want) or L["better than what you wear"]
        elseif verdict == "skill" then text = L["Skill-up: %s"]:format(ns.Professions.Words(want))
        elseif verdict == "keep" and w.unsure then
            text = M.Novelty(id) and L["a collectible: keep it if you want it"] or uses or against
                or L["no known need for it"]
        elseif verdict == "keep" then text = M.SpecWords(want) or w.why or L["you use it"]
        elseif w.novelty then text = L["a collectible: keep it if you want it"]
        elseif w.library and uses then text = uses
        elseif ns.db.sell and ns.db.sell.junk[id] then text = L["you marked it as junk"]
        elseif w.plain and w.why then text = (not w.marked and against) or w.why
        else text = against or L["no known need for it"] end
        add("keep", label, keeps and text or (GREY .. text .. "|r"))
    end
    local best = (verdict == "auction" or verdict == "vendor" or verdict == "disenchant" or verdict == "craft")
        and verdict or "keep"
    local out = {}
    for _, r in ipairs(rows) do
        if r.kind == best then r.best = true; out[#out + 1] = r end
    end
    for _, r in ipairs(rows) do if not r.best then out[#out + 1] = r end end
    for _, r in ipairs(out) do r[1] = (r.best and GOLD or GREY) .. r[1] .. "|r" end
    return out
end

---------------------------------------------------------------------------
-- What to ask: a price each, and why. "patient" (the default): just under the lowest when few are up, a touch
-- under when many are, and never chasing a market that is unusually low today (it waits for buyers instead).
-- "quick": 5% under the lowest, for a sale now. Never below what a vendor would pay (after the house's cut).
---------------------------------------------------------------------------
ns.RegisterSetting({
    key = "ahStrategy", kind = "boolean", default = false, command = "ahquick", section = "Bags, bank and vendor",
    label = "Quick sales at the auction house",
    tip = "price 5% under the lowest for a sale now; off: patient prices, just under the lowest, that sell when buyers come",
})

local FRESH = 6 * 3600
local function Round(p)
    if p >= 10000 then return math.floor(p / 100) * 100 end         -- over a gold: whole silver
    return math.max(1, math.floor(p))
end

-- Both go by the cheapest OTHER seller: your own auctions are never undercut (that only lowered your own price,
-- day after day, with nobody else selling). With only yours up, it asks what yours ask. And never as much as a
-- merchant sells it for: nobody pays that here.
-- What one of an item is worth by its materials, for an item the house has no price for yet:
--   "made": what a recipe of yours makes it from costs (Professions.MakeCost), asked with the house's cut on top
--            so a sale gives back what the materials cost;
--   "disenchant": what disenchanting it gives sells for at the house (each material by its chance).
-- The price and how, or nil when a material that matters has no price either.
function M.MaterialValue(id)
    local P = ns.Professions
    if not P or type(id) ~= "number" then return nil end
    local made = P.MakeCost and P.MakeCost(id)
    if made and made.cost and made.cost > 0 then return made.cost / 0.95, "made" end
    local mats = P.DisenchantMats and P.DisenchantMats(id)
    if not mats then return nil end
    local value = 0
    for _, m in ipairs(mats) do
        local price = M.Auction(m.id)
        if price then value = value + price * m.n * m.chance
        elseif m.chance >= 0.2 then return nil end                 -- (a shard that seldom comes matters little)
    end
    if value <= 0 then return nil end
    return value, "disenchant"
end

function M.Suggest(id, quick)
    if quick == nil then quick = ns.db.ahStrategy end
    local now = time and time() or 0
    local rec = ns.db.auction and ns.db.auction[id]
    local fresh = rec and now - rec.t < FRESH
    local low = fresh and not rec.own and rec.p or nil
    local usual = M.Usual(id, 7)
    local base = low or usual or (rec and rec.p)
    local price, why
    if not base then                                                -- no price yet: what its materials are worth
        local value, how = M.MaterialValue(id)
        if not value then return nil end
        price = value
        why = how == "made" and L["no auction price yet: asked what its materials cost, with the house's cut on top"]
            or L["no auction price yet: asked what its disenchanted materials sell for"]
    elseif fresh and rec.own then
        price, why = rec.p, L["only yours are up: priced the same as yours, never under them"]
    elseif quick then
        price, why = base * 0.95, L["5% under the lowest, for a quick sale"]
    elseif usual and low and low < usual * 0.75 then
        price, why = usual * 0.9, L["the market is unusually low today: priced near its usual, to wait for buyers"]
    elseif (rec and rec.n or 0) <= 5 then
        price, why = base - 1, L["just under the lowest: few are up, it should sell"]
    else
        price, why = base * 0.99, L["a touch under the lowest: many are up"]
    end
    if base and not low and not (fresh and rec.own) then why = L["no fresh prices: from the usual price (read the house for today's)"] end
    local vendor = M.Vendor(id)
    if vendor and price * 0.95 < vendor * 1.05 then
        price, why = vendor * 1.05 / 0.95, L["held above what a vendor pays"]
    end
    local shop = M.MerchantPrice(id)
    if shop and price >= shop * 0.98 then
        price, why = shop * 0.95, L["a merchant sells it for %s: asked a little under that"]:format(ns.Money(math.floor(shop + 0.5)))
    end
    return Round(price), why
end

---------------------------------------------------------------------------
-- Reading the whole auction house at once (when the game allows it), a slice at a time so nothing stutters
---------------------------------------------------------------------------
local SLICE, WAIT = 400, 15 * 60
local reader = CreateFrame("Frame")

-- Your own name, and whether an auction's seller is you (by name, or name-realm)
local function Me()
    local ok, name = pcall(UnitName or function() end, "player")
    name = ok and Plain(name)
    return type(name) == "string" and name ~= "" and name or nil
end
function M.IsMine(owner, full)
    local me = Me()
    if not me then return false end
    for _, who in ipairs({ Plain(owner), Plain(full) }) do
        if type(who) == "string" and (who == me or who:sub(1, #me + 1) == me .. "-") then return true end
    end
    return false
end

-- The whole house, a slice at a time: each item's cheapest other seller, how many of theirs are up, and how
-- many of yours (your own auctions are counted apart and never taken for the market's price)
local function ReadAll(count, info)
    local i, low, n, listings, quantity = 1, {}, 0, {}, {}
    local mine, mineLow = {}, {}
    M.readMine = 0
    reader:SetScript("OnUpdate", ns.Protect(function()
        local stop = math.min(count, i + SLICE - 1)
        for k = i, stop do
            local ok, _, _, c, _, _, _, _, _, _, buyout, _, _, _, owner, full, _, id = pcall(info, k)
            c, buyout, id = ok and Plain(c), ok and Plain(buyout), ok and Plain(id)
            if type(id) == "number" and type(buyout) == "number" and buyout > 0 and type(c) == "number" and c > 0 then
                local each = buyout / c
                if M.IsMine(owner, full) then
                    mine[id] = (mine[id] or 0) + 1
                    if not mineLow[id] or each < mineLow[id] then mineLow[id] = each end
                    M.readMine = M.readMine + 1
                else
                    if not low[id] or each < low[id] then low[id] = each end
                    listings[id] = (listings[id] or 0) + 1
                    quantity[id] = (quantity[id] or 0) + c
                end
            end
        end
        i = stop + 1
        if i > count then
            reader:SetScript("OnUpdate", nil)
            for id, each in pairs(low) do M.Note(id, each, listings[id], quantity[id], mine[id] or 0); n = n + 1 end
            for id, each in pairs(mineLow) do
                if not low[id] then M.NoteOwn(id, each, mine[id]); n = n + 1 end
            end
            ns.db.auctionReadAt = time and time() or 0
            M.scanning = nil
            ns.Note("market: house read, %d auctions, %d of them yours (left out of the prices)", count, M.readMine)
            ns.Say(L["Auction house read: %d prices noted."]:format(n))
        end
    end))
end
M.ReadAll = ReadAll

function M:Scan(quiet)
    if self.scanning then return false end
    local now = time and time() or 0
    if now - (ns.db.auctionScanAt or 0) < WAIT then
        if not quiet then
            ns.Say(L["The auction house can be read again in %d minutes."]:format(
                math.ceil((WAIT - (now - ns.db.auctionScanAt)) / 60)))
        end
        return false
    end
    local AH = C_AuctionHouse
    if AH and AH.ReplicateItems then                           -- the newer auction house
        if not pcall(AH.ReplicateItems) then return false end
        self.scanning = "replicate"
    elseif QueryAuctionItems and CanSendAuctionQuery then      -- the older one
        local ok, _, all = pcall(CanSendAuctionQuery)
        if not (ok and all) then
            if not quiet then ns.Say(L["The auction house cannot be read all at once right now."]) end
            return false
        end
        if not pcall(QueryAuctionItems, "", nil, nil, 0, false, -1, true) then return false end
        self.scanning = "all"
    else
        if not quiet then ns.Say(L["This client cannot read the whole auction house."]) end
        return false
    end
    ns.db.auctionScanAt = now
    ns.Say(L["Reading the auction house..."])
    return true
end

ns.RegisterCommand("scan", function() M:Scan() end, "/cchud scan",
    "read every price at the auction house at once (open it first; every 15 minutes)")

---------------------------------------------------------------------------
-- Noting what the auction house shows (the newer and the older auction house alike)
---------------------------------------------------------------------------
-- each: the cheapest another seller asks. listings, quantity: how many auctions and items of theirs were up,
-- mine: how many of yours (when the whole house was read)
function M.Note(id, each, listings, quantity, mine)
    id, each = Plain(id), Plain(each)
    if type(id) ~= "number" or type(each) ~= "number" or each <= 0 then return end
    local db = ns.db
    db.auction = db.auction or {}
    local now = time and time() or 0
    local rec = db.auction[id]
    each = math.floor(each + 0.5)
    Remember(id, each)
    -- a scan replaces an old price; within the hour the lowest seen counts (a price of yours never does)
    local recent = rec and not rec.own and now - rec.t < 3600
    if recent and rec.p <= each and not listings then return end
    db.auction[id] = { p = (recent and rec.p < each) and rec.p or each, t = now,
                       n = listings or (rec and rec.n), q = quantity or (rec and rec.q),
                       mine = mine or (rec and rec.mine) }
    M.noted = (M.noted or 0) + 1
end

-- Only your own auctions of it were up: noted as yours (own), so nothing undercuts them. Its history is not
-- written: that is the market's prices, and yours are not the market.
function M.NoteOwn(id, each, mine)
    id, each = Plain(id), Plain(each)
    if type(id) ~= "number" or type(each) ~= "number" or each <= 0 then return end
    ns.db.auction = ns.db.auction or {}
    ns.db.auction[id] = { p = math.floor(each + 0.5), t = time and time() or 0, n = 0, q = 0, mine = mine or 1, own = true }
    M.noted = (M.noted or 0) + 1
end

function M.Supply(id)
    local rec = ns.db and ns.db.auction and ns.db.auction[id]
    if rec then return rec.n, rec.q end
end

local function FromOldList()
    if not (GetNumAuctionItems and GetAuctionItemInfo) then return end
    local n = GetNumAuctionItems("list") or 0
    if M.scanning == "all" then                                   -- the whole house: a slice at a time
        M.scanning = "reading"
        ReadAll(n, function(i) return GetAuctionItemInfo("list", i) end)
        return
    end
    local low = {}
    for i = 1, n do
        local ok, _, _, count, _, _, _, _, _, _, buyout, _, _, _, owner, full, _, id = pcall(GetAuctionItemInfo, "list", i)
        count, buyout, id = ok and Plain(count), ok and Plain(buyout), ok and Plain(id)
        if type(id) == "number" and type(buyout) == "number" and buyout > 0 and type(count) == "number" and count > 0
            and not M.IsMine(owner, full) then
            local each = buyout / count
            if not low[id] or each < low[id] then low[id] = each end
        end
    end
    for id, each in pairs(low) do M.Note(id, each) end
end

local function FromBrowse()
    local AH = C_AuctionHouse
    if not (AH and AH.GetBrowseResults) then return end
    local ok, results = pcall(AH.GetBrowseResults)
    if not ok or type(results) ~= "table" then return end
    for _, r in ipairs(results) do
        local key = r.itemKey
        -- (a lowest price that may be your own says nothing of the market: its search says, below)
        if key and not Plain(r.containsOwnerItem) then M.Note(key.itemID, r.minPrice) end
    end
end

-- A search's results, cheapest first: the first that is not yours is the market's price
local function FirstOther(count, get, price)
    for i = 1, math.min(tonumber(count) or 0, 50) do
        local ok, r = pcall(get, i)
        if not ok or type(r) ~= "table" then return nil end
        if not Plain(r.containsOwnerItem) then return Plain(r[price]) end
    end
    return nil
end

local function FromCommodity(id)
    local AH = C_AuctionHouse
    if not (AH and AH.GetCommoditySearchResultInfo) then return end
    local okN, n = pcall(AH.GetNumCommoditySearchResults or function() return 1 end, id)
    M.Note(id, FirstOther(okN and Plain(n) or 1, function(i) return AH.GetCommoditySearchResultInfo(id, i) end, "unitPrice"))
end

local function FromItem(key)
    local AH = C_AuctionHouse
    if not (AH and AH.GetItemSearchResultInfo and type(key) == "table") then return end
    local okN, n = pcall(AH.GetNumItemSearchResults or function() return 1 end, key)
    M.Note(key.itemID, FirstOther(okN and Plain(n) or 1, function(i) return AH.GetItemSearchResultInfo(key, i) end, "buyoutAmount"))
end

-- What the open merchant sells for money and without running out: noted (M.MerchantPrice). How many were noted.
function M.ReadMerchant()
    if not (GetMerchantNumItems and GetMerchantItemLink) then return 0 end
    local okN, n = pcall(GetMerchantNumItems)
    n = okN and Plain(n)
    local db, noted = ns.db, 0
    db.merchantPrice = db.merchantPrice or {}
    db.merchantSeen = db.merchantSeen or {}
    local who, zone = Merchant()
    for i = 1, (type(n) == "number" and n) or 0 do
        local okL, link = pcall(GetMerchantItemLink, i)
        link = okL and Plain(link)
        local id = type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
        local price, count, available, extended
        if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
            local okM, info = pcall(C_MerchantFrame.GetItemInfo, i)
            if okM and type(info) == "table" then
                price, count, available, extended = info.price, info.stackCount, info.numAvailable, info.hasExtendedCost
            end
        end
        if price == nil and GetMerchantItemInfo then
            local okM, _, _, p, q, a, _, _, x = pcall(GetMerchantItemInfo, i)
            if okM then price, count, available, extended = p, q, a, x end
        end
        price, count, available, extended = Plain(price), Plain(count), Plain(available), Plain(extended)
        if id and type(price) == "number" and price > 0 and available == -1 and not extended then
            db.merchantPrice[id] = price / ((type(count) == "number" and count > 0) and count or 1)
            if who then db.merchantSeen[id] = { who, zone } end
            noted = noted + 1
        end
    end
    return noted
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event, arg)
    if event == "MERCHANT_SHOW" or event == "MERCHANT_UPDATE" then M.ReadMerchant()
    elseif event == "AUCTION_HOUSE_SHOW" then
        if M.active and ns.db.auctionScan then C_Timer.After(1, function() M:Scan(true) end) end
    elseif event == "REPLICATE_ITEM_LIST_UPDATE" then
        if M.scanning == "replicate" and C_AuctionHouse.GetNumReplicateItems then
            M.scanning = "reading"
            ReadAll(C_AuctionHouse.GetNumReplicateItems() or 0, C_AuctionHouse.GetReplicateItemInfo)
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        if M.scanning == "replicate" or M.scanning == "all" then M.scanning = nil end
    elseif event == "AUCTION_ITEM_LIST_UPDATE" then FromOldList()
    elseif event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" or event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then FromBrowse()
    elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then FromCommodity(arg)
    elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then FromItem(arg) end
end))

function M:Apply(run)
    -- prices are noted whenever the auction house is open, also in the mouse UI (they stay right for later)
    if not self.watching then
        self.watching = true
        for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "REPLICATE_ITEM_LIST_UPDATE",
                             "AUCTION_ITEM_LIST_UPDATE", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED",
                             "AUCTION_HOUSE_BROWSE_RESULTS_ADDED", "COMMODITY_SEARCH_RESULTS_UPDATED",
                             "ITEM_SEARCH_RESULTS_UPDATED", "MERCHANT_SHOW", "MERCHANT_UPDATE" }) do
            pcall(events.RegisterEvent, events, e)
        end
    end
    self.active = run and true or false
end

ns.RegisterModule("market", M)

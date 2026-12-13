-- ControllerCam HUD: the Market's Buy page, the auction house's goods by kind or by name, and buying them.
--   * three steps, each a list (B goes back one): the kinds of goods (the house's own categories, as its own
--     window lists them), what is up of a kind (or of a name you searched, Y), then every auction of one item,
--     cheapest first.
--   * each line says how its price stands: under or over its usual price (the Market's own history), under what
--     a vendor pays, or over what a merchant sells it for. The pane beside it has the chart.
--   * goods sold in bulk (cloth, ore, herbs): you choose how many (the d-pad), the house sells you the cheapest
--     first, and it says the price before you pay. Others: A buys one out, X bids on it.
--   * nothing is bought without your press on a question of ours that names the item and the price.
-- The house's own calls do the work (C_AuctionHouse): its window stays open under the Market and follows along.

local ns = ControllerCamHUD.ns
local L = ns.L

local B = { level = "cats", path = {}, amount = 1 }
ns.AuctionShop = B

local GREY, GREEN, GOLD, RED = "|cff9aa3b5", "|cff6fe06a", "|cffffd25a", "|cffff6060"
B.ICON = "Interface\\Icons\\INV_Misc_Bag_08"                -- a kind of goods
B.MORE_AT = 3                                               -- this near the end of what was found: ask for more
B.DEAL = 0.1                                                -- 10% from the usual price: a bargain, or dear

local function Plain(v) if ns.IsSecret(v) then return nil end return v end
local function AH() return C_AuctionHouse end
local function Mouse() return ns.IsGamepadUI ~= nil and not ns.IsGamepadUI() end   -- (nothing is pressed: clicked)
local function Log(...) if ns.AuctionSales then ns.AuctionSales.Log(...) end end
local function Refresh() local P = ns.AuctionPanel; if P and P.view and P.view:IsShown() then P:Refresh() end end

---------------------------------------------------------------------------
-- The kinds of goods
---------------------------------------------------------------------------
-- The house's own categories (its window's list, Blizzard_AuctionHouseUI), else the item classes by their names
B.CLASSES = { 2, 4, 1, 0, 7, 9, 3, 15, 12, 17 }
function B.Categories()
    local cats = rawget(_G, "AuctionCategories")
    if type(cats) == "table" and #cats > 0 then return cats end
    if B.built then return B.built end
    local out = {}
    for _, class in ipairs(B.CLASSES) do
        local get = (C_Item and C_Item.GetItemClassInfo) or GetItemClassInfo
        local ok, name = pcall(get or function() end, class)
        if ok and type(name) == "string" and name ~= "" then
            out[#out + 1] = { name = name, filters = { { classID = class } } }
        end
    end
    B.built = out
    return out
end

-- The kinds under where you are (the top, or a kind's own)
local function Under()
    local at = B.path[#B.path]
    if not at then return B.Categories() end
    return type(at.subCategories) == "table" and at.subCategories or {}
end

local function Shown(c)                                     -- (the game's token has a window of its own)
    return type(c) == "table" and type(c.name) == "string" and not (c.flags and c.flags.WOW_TOKEN_FLAG)
end

---------------------------------------------------------------------------
-- Asking the house (it takes one question at a time: a question too soon waits for it)
---------------------------------------------------------------------------
local function Ready()
    local A = AH()
    if not (A and A.IsThrottledMessageSystemReady) then return true end
    local ok, ready = pcall(A.IsThrottledMessageSystemReady)
    return not ok or ready ~= false
end

local function Ask(what)
    if Ready() then B.waiting = nil; return what() end
    B.waiting = what
    return true
end

local SORTS = function()
    local S = Enum and Enum.AuctionHouseSortOrder
    return { { sortOrder = S and S.Price or 0, reverseSort = false }, { sortOrder = S and S.Name or 1, reverseSort = false } }
end

-- What is up of a kind (`cat`), or of a name (`text`): the house lists each item once, with its lowest price
function B.Browse(cat, text)
    local A = AH()
    if not (A and A.SendBrowseQuery) then return false end
    B.level, B.results, B.full, B.asked = "results", nil, false, nil
    B.cat, B.text = cat, text
    B.item, B.mine = nil, nil
    local query = { searchString = text or "", sorts = SORTS(), filters = {},
                    itemClassFilters = cat and cat.filters or {} }
    Log("browse %s%s", cat and tostring(cat.name) or "-", text and (" \"" .. text .. "\"") or "")
    return Ask(function() return pcall(A.SendBrowseQuery, query) end)
end

-- Every auction of one item
function B.Look(e)
    local A = AH()
    if not (A and A.SendSearchQuery and e and e.itemKey) then return false end
    B.level, B.item, B.lots, B.amount = "item", e, nil, 1
    B.commodity = e.commodity
    Log("look at %s", tostring(e.known))
    return Ask(function() return pcall(A.SendSearchQuery, e.itemKey, SORTS(), true) end)
end

---------------------------------------------------------------------------
-- The house's answers
---------------------------------------------------------------------------
local function KeyInfo(key)
    local A = AH()
    if not (A and A.GetItemKeyInfo) then return nil end
    local ok, info = pcall(A.GetItemKeyInfo, key)
    return ok and type(info) == "table" and info or nil
end

local function KeyOf(key)
    return ("%s:%s:%s:%s"):format(tostring(key.itemID), tostring(key.itemLevel or 0), tostring(key.itemSuffix or 0),
        tostring(key.battlePetSpeciesID or 0))
end

function B.ReadBrowse()
    local A = AH()
    if not (A and A.GetBrowseResults) then return end
    local ok, list = pcall(A.GetBrowseResults)
    if not ok or type(list) ~= "table" then return end
    local out = {}
    for _, r in ipairs(list) do
        local key = r.itemKey
        local id = type(key) == "table" and Plain(key.itemID) or nil
        if type(id) == "number" then
            local info = KeyInfo(key)
            out[#out + 1] = { shop = "result", key = "r:" .. KeyOf(key), id = id, itemKey = key, count = 0,
                              n = tonumber(Plain(r.totalQuantity)) or 0, low = tonumber(Plain(r.minPrice)),
                              own = Plain(r.containsOwnerItem) and true or false,
                              known = info and Plain(info.itemName) or nil, icon = info and Plain(info.iconFileID) or nil,
                              commodity = info and Plain(info.isCommodity) }
        end
    end
    local okF, full = pcall(A.HasFullBrowseResults or function() return true end)
    B.results, B.full = out, not okF or full ~= false
    if B.mine then B.full = true; B.MergeMine() end
    Log("browse found %d%s", #out, B.full and "" or " (more to come)")
end

-- Bulk goods: the price steps, cheapest first; `through` is how many others sell at this price or less
function B.ReadCommodity(id)
    local A = AH()
    if not (B.item and B.item.id == id and A and A.GetCommoditySearchResultInfo) then return end
    B.commodity = true
    local okN, n = pcall(A.GetNumCommoditySearchResults, id)
    n = okN and tonumber(Plain(n)) or 0
    local out, through = {}, 0
    for i = 1, n do
        local ok, r = pcall(A.GetCommoditySearchResultInfo, id, i)
        if ok and type(r) == "table" then
            local q, each = tonumber(Plain(r.quantity)) or 0, tonumber(Plain(r.unitPrice))
            local own = (tonumber(Plain(r.numOwnerItems)) or 0) >= q and q > 0
            if not own then through = through + q end
            out[#out + 1] = { shop = "tier", key = "t:" .. i, id = id, count = 0, n = q, each = each, own = own,
                              through = through, left = tonumber(Plain(r.timeLeftSeconds)), known = B.item.known,
                              icon = B.item.icon }
        end
    end
    B.lots = out
    Log("commodity %d: %d prices, %d for sale by others", id, #out, through)
end

-- Other goods: each auction, with its buyout and bid
function B.ReadItems(key)
    local A = AH()
    if not (B.item and type(key) == "table" and Plain(key.itemID) == B.item.id and A and A.GetItemSearchResultInfo) then return end
    B.commodity = false
    local okN, n = pcall(A.GetNumItemSearchResults, key)
    n = okN and tonumber(Plain(n)) or 0
    local out = {}
    for i = 1, n do
        local ok, r = pcall(A.GetItemSearchResultInfo, key, i)
        if ok and type(r) == "table" then
            local aid = Plain(r.auctionID)
            local link = Plain(r.itemLink)
            out[#out + 1] = { shop = "lot", key = "l:" .. tostring(aid), aid = aid, id = B.item.id, count = 0,
                              n = tonumber(Plain(r.quantity)) or 1, buyout = tonumber(Plain(r.buyoutAmount)),
                              bid = tonumber(Plain(r.bidAmount)), min = tonumber(Plain(r.minBid)),
                              band = tonumber(Plain(r.timeLeft)), own = Plain(r.containsOwnerItem) and true or false,
                              highest = ns.AuctionSales and ns.AuctionSales.IsYou(r.bidder),
                              link = link, known = (type(link) == "string" and link:match("|h%[(.-)%]|h")) or B.item.known,
                              icon = B.item.icon }
        end
    end
    B.lots = out
    Log("item %d: %d auctions", B.item.id, #out)
end

---------------------------------------------------------------------------
-- The page's list
---------------------------------------------------------------------------
-- The kinds where you are; inside a kind, all of it first
function B.List()
    if B.level == "item" then return B.lots or {} end
    if B.level == "results" then return B.results or {} end
    local out, at = {}, B.path[#B.path]
    if not at then out = B.Mine() end
    if at then
        out[1] = { shop = "cat", key = "c:all", cat = at, all = true, known = L["All of %s"]:format(at.name), count = 0,
                   icon = B.ICON }
    end
    for i, c in ipairs(Under()) do
        if Shown(c) then
            out[#out + 1] = { shop = "cat", key = "c:" .. #B.path .. ":" .. i, cat = c, known = c.name, count = 0,
                              icon = B.ICON }
        end
    end
    return out
end

-- Near the end of what was found: the house is asked for more (once for each length of the list)
function B.More(index)
    local A = AH()
    if B.level ~= "results" or B.full or not (A and A.RequestMoreBrowseResults) then return end
    local n = #(B.results or {})
    if index < n - B.MORE_AT or B.asked == n then return end
    B.asked = n
    Ask(function() return pcall(A.RequestMoreBrowseResults) end)
end

---------------------------------------------------------------------------
-- What a price says: against its usual price, what a vendor pays and what a merchant asks
---------------------------------------------------------------------------
-- (text, good: true a good buy, false a dear one, nil nothing to say either way; pct: how far from usual)
function B.Deal(id, each)
    local M, money = ns.Market, ns.MoneyColored
    if not (id and each and each > 0) then return "", nil end
    local merchant = M.MerchantPrice and M.MerchantPrice(id)
    if merchant and each >= merchant then return RED .. L["a merchant sells it for %s"]:format(money(merchant) .. RED) .. "|r", false end
    local vendor = M.Vendor(id)
    if vendor and each < vendor then
        return GREEN .. L["under what a vendor pays (%s)"]:format(money(vendor) .. GREEN) .. "|r", true
    end
    local usual = M.Usual(id, 7)
    if not (usual and usual > 0) then return GREY .. L["no usual price known yet"] .. "|r", nil end
    local pct = (each - usual) / usual
    local whole = math.floor(math.abs(pct) * 100 + 0.5)
    if pct <= -B.DEAL then return GREEN .. L["%d%% under its usual price"]:format(whole) .. "|r", true, pct, usual end
    if pct >= B.DEAL then return RED .. L["%d%% over its usual price"]:format(whole) .. "|r", false, pct, usual end
    return GREY .. L["about its usual price"] .. "|r", nil, pct, usual
end

local function Each(e)
    if e.shop == "result" then return e.low end
    if e.shop == "tier" then return e.each end
    if e.shop == "lot" and e.buyout then return math.floor(e.buyout / math.max(1, e.n or 1) + 0.5) end
end
B.Each = Each

-- A row: its name, what it is doing, its price, one more word, and whether it is a good buy
function B.Row(e, name)
    local money = ns.MoneyColored
    if e.mine then return name, GREY .. (e.names or "") .. "|r", "", "", false end
    if e.shop == "cat" then
        local subs = type(e.cat.subCategories) == "table" and #e.cat.subCategories or 0
        return name, subs > 0 and (GREY .. L["%d kinds"]:format(subs) .. "|r") or "", "", "", false
    end
    local deal, good = B.Deal(e.id, Each(e))
    if e.shop == "result" then
        if e.paid and e.boughtN and e.boughtN > 0 then
            local paid = GREY .. L["you paid %s each"]:format(money(math.floor(e.paid / e.boughtN + 0.5)) .. GREY) .. "|r"
            deal = deal ~= "" and (deal .. GREY .. "  ·  |r" .. paid) or paid
        end
        local up = (e.n or 0) > 0 and (GREY .. L["%d up"]:format(e.n) .. "|r") or (GREY .. L["none up now"] .. "|r")
        local fav = B.IsFavourite(e) and (GOLD .. "  " .. L["favourite"] .. "|r") or ""
        return name, deal, e.low and (GREY .. L["from"] .. "|r " .. money(e.low)) or "",
            up .. (e.own and (GOLD .. "  " .. L["yours too"] .. "|r") or "") .. fav, good
    end
    local count = (e.n or 1) > 1 and (GREY .. " x" .. e.n .. "|r") or ""
    if e.own then return name .. count, GOLD .. L["yours"] .. "|r", money(Each(e) or 0) .. GREY .. " " .. L["each"] .. "|r", "", false end
    if e.shop == "tier" then
        return name .. count, deal, money(e.each or 0) .. GREY .. " " .. L["each"] .. "|r",
            e.left and (GREY .. L["%s left"]:format(ns.AuctionSales.Left(e.left)) .. "|r") or "", good
    end
    local P = ns.AuctionPanel
    local band = P.BandText(e.band)
    local bid = e.min and (GREY .. L["bid %s"]:format(money(e.min) .. GREY) .. "|r") or ""
    if e.highest then bid = GREEN .. L["you are the highest bidder"] .. "|r" end
    return name .. count, deal, e.buyout and money(e.buyout) or (GREY .. L["bid only"] .. "|r"),
        bid .. (band ~= "" and (GREY .. "  ·  " .. band .. "|r") or ""), good
end

-- The pane's table for one auction (or price step) of the chosen item
function B.Rows(e)
    local money = ns.MoneyColored
    if e.shop == "tier" then
        return ns.Rows({
            { L["Quantity"], e.n },
            { L["Buyout each"], e.each and money(e.each) or nil },
            { L["Up to this price"], (not e.own) and e.through or nil },
        })
    elseif e.shop == "lot" then
        return ns.Rows({
            { L["Quantity"], e.n or 1 },
            { L["Buyout"], e.buyout and money(e.buyout) or nil },
            { L["Least next bid"], e.min and money(e.min) or nil },
            { L["Time left"], ns.AuctionPanel.BandText(e.band) },
        })
    end
    return nil
end

-- What to make of it, and why
function B.Why(e)
    local money, M = ns.MoneyColored, ns.Market
    if e.own then return L["This one is yours: you can't buy your own auction."] end
    local each = Each(e)
    local _, good, pct, usual = B.Deal(e.id, each)
    local merchant = M.MerchantPrice and M.MerchantPrice(e.id)
    local vendor = M.Vendor(e.id)
    local lines = {}
    if merchant and each and each >= merchant then
        lines[1] = L["A merchant sells it for %s, no more than here: buy it there."]:format(money(merchant))
    elseif vendor and each and each < vendor then
        lines[1] = L["A vendor pays %s for it, more than it costs here: bought here and sold to a vendor, it earns the difference."]:format(money(vendor))
    elseif good == true then
        lines[1] = L["It costs %d%% less than its usual %s: a good time to buy, if you need it."]:format(
            math.floor(-pct * 100 + 0.5), money(usual))
    elseif good == false then
        lines[1] = L["It costs %d%% more than its usual %s: buy only if you need it now; it is usually cheaper."]:format(
            math.floor(pct * 100 + 0.5), money(usual))
    elseif usual then
        lines[1] = L["About its usual %s: a fair price."]:format(money(usual))
    elseif each then
        lines[1] = L["No usual price known yet: one is worked out from each day you read the house's prices."]
    end
    if e.shop == "result" then
        lines[#lines + 1] = Mouse() and L["Click it again to see every auction of it, cheapest first."]
            or L["Press A to see every auction of it, cheapest first."]
    elseif e.shop == "tier" then
        lines[#lines + 1] = Mouse()
            and L["You buy the cheapest first: choose how many with - and +, and you see the price before you pay."]
            or L["You buy the cheapest first: choose how many with the d-pad, and you see the price before you pay."]
    elseif e.shop == "lot" and e.buyout then
        lines[#lines + 1] = Mouse()
            and L["Buy it out now, or bid instead: with a bid it is yours if no one bids more before it ends."]
            or L["Press A to buy it out now, or X to bid instead: it is yours if no one bids more before it ends."]
    elseif e.shop == "lot" then
        lines[#lines + 1] = L["Bids only: it is yours if no one bids more before it ends."]
    end
    if B.ItemOf(e) then
        if Mouse() then
            lines[#lines + 1] = B.IsFavourite(e)
                and L["Click %s to take it off your favourites."]:format(L["Remove favourite"])
                or L["Click %s to add it to your favourites, the first line of the Buy page, to buy it again quickly."]
                    :format(L["Add favourite"])
        else
            lines[#lines + 1] = B.IsFavourite(e) and L["Press RB to take it off your favourites."]
                or L["Press RB to add it to your favourites, the first line of the Buy page, to buy it again quickly."]
        end
    end
    return table.concat(lines, "\n")
end

-- The header over the page
function B.Says(list)
    if not (AH() and AH().SendBrowseQuery) then return L["This client's auction house cannot be browsed from here."] end
    if B.level == "cats" then
        local kinds = Mouse() and L["Choose a kind of goods, or click %s to search by name."]:format(L["Search"])
            or L["Choose a kind of goods, or press Y to search by name."]
        return #B.path == 0 and kinds
            or L["%s: choose a kind, or the first line for all of it."]:format(B.path[#B.path].name)
    end
    if B.level == "results" then
        if not B.results then return L["Asking the house..."] end
        if B.mine == "ahFavs" then return L["Your favourites, with what the house asks now."] end
        if B.mine == "ahBought" then return L["What you bought here before, the latest first."] end
        if #list == 0 then return L["Nothing of that is up."] end
        return L["%d found, cheapest first."]:format(#list) .. (B.full and "" or (" " .. L["More as you go down."]))
    end
    if not B.lots then return L["Asking the house..."] end
    if #list == 0 then return L["None of it is up any more."] end
    local up = 0
    for _, e in ipairs(list) do up = up + (e.own and 0 or (e.n or 1)) end
    return L["%s: %d for sale, cheapest first."]:format(tostring(B.item.known or ""), up)
end

-- Where you are: the kinds you went into, or what you searched for
function B.Where()
    local parts = {}
    for _, c in ipairs(B.path) do parts[#parts + 1] = c.name end
    if B.mine then parts[#parts + 1] = B.mine == "ahFavs" and L["Favourites"] or L["Bought before"] end
    if B.text and B.text ~= "" then parts[#parts + 1] = L["Search"] .. ": \"" .. B.text .. "\"" end
    if B.level == "item" and B.item then parts[#parts + 1] = tostring(B.item.known or "") end
    return #parts > 0 and (GREY .. table.concat(parts, "  >  ") .. "|r") or ""
end

---------------------------------------------------------------------------
-- Moving about
---------------------------------------------------------------------------
-- A on the chosen line: into a kind, what is up of it, or buy it
function B.Act(e)
    if not e then return false end
    if e.mine then return B.OpenMine(e.mine) end
    if e.shop == "cat" then
        local subs = type(e.cat.subCategories) == "table" and #e.cat.subCategories or 0
        if e.all or subs == 0 then return B.Browse(e.cat) end
        B.path[#B.path + 1] = e.cat
        return true
    elseif e.shop == "result" then return B.Look(e)
    elseif e.shop == "tier" then return B.AskBuy()
    elseif e.shop == "lot" then return B.AskBuyout(e)
    end
    return false
end

-- B: one step back (false at the top: the Market goes back to the house)
function B.Up()
    if B.level == "item" then B.level, B.item, B.lots = "results", nil, nil; return true end
    if B.level == "results" then B.level, B.results, B.text, B.cat, B.mine = "cats", nil, nil, nil, nil; return true end
    if #B.path > 0 then B.path[#B.path] = nil; return true end
    return false
end

-- A name you typed: what is up by that name (within the kind you are in)
function B.Search(text)
    text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return false end
    return B.Browse(B.path[#B.path], text)
end

-- How many to buy of bulk goods: the d-pad, one at a time (five past 40), round from all to one
function B.Amount(way)
    local most = 0
    for _, e in ipairs(B.lots or {}) do if not e.own then most = e.through end end
    if most <= 0 then return false end
    local n = B.amount or 1
    local step = n >= 40 and 5 or 1
    n = n + way * step
    if n > most then n = 1 elseif n < 1 then n = most end
    B.amount = n
    return true
end

-- What `n` of the bulk goods cost, the cheapest first (others' only), and how many there are
function B.Cost(n)
    local cost, got = 0, 0
    for _, e in ipairs(B.lots or {}) do
        if not e.own and got < n then
            local take = math.min(e.n, n - got)
            cost, got = cost + take * (e.each or 0), got + take
        end
    end
    return cost, got
end

-- Choosing a price step: as many as are for sale up to it
function B.Chose(e)
    if e and e.shop == "tier" and not e.own and e.through > 0 then B.amount = e.through end
end

---------------------------------------------------------------------------
-- Buying: always asked first, in a window of ours, with the item and the price
---------------------------------------------------------------------------
local function Money() local ok, m = pcall(GetMoney or function() return 0 end); return ok and tonumber(m) or 0 end

-- Bulk goods: the house says the price for that many first (it may have moved); then we ask you
function B.AskBuy()
    local A = AH()
    local e = B.item
    if not (e and A and A.StartCommoditiesPurchase) then return false end
    local cost, n = B.Cost(B.amount or 1)
    if n <= 0 then return false end
    B.buying = { id = e.id, n = n, cost = cost, name = e.known, item = e }
    local ok, err = pcall(A.StartCommoditiesPurchase, e.id, n)
    Log("buy %s x%d: about %s, asked the house%s", tostring(e.known), n, ns.Money(cost), ok and "" or (": " .. tostring(err)))
    if ok then ns.Say(L["Asking the house for the price..."]) else B.buying = nil end
    return ok
end

function B.Priced(unit, total)
    local b, A = B.buying, AH()
    if not b then return end
    unit, total = tonumber(Plain(unit)), tonumber(Plain(total))
    if not total then return end
    b.total = total
    local short = total > Money()
    ns.Dialog.Define("CCHUD_AH_BUY", {
        text = "%s\n\n%s",
        button1 = not short and L["Buy"] or nil, button2 = L["Don't buy"],
        Footer = function()
            if short then return RED .. L["You have %s: not enough."]:format(ns.MoneyColored(Money())) .. "|r" end
            if b.cost > 0 and total > b.cost * 1.02 then
                return GOLD .. L["The price rose since the list was read: it was %s."]:format(ns.MoneyColored(b.cost)) .. "|r"
            end
        end,
        OnAccept = function()
            local ok, err = pcall(A.ConfirmCommoditiesPurchase, b.id, b.n)
            Log("buy %s x%d for %s: %s", tostring(b.name), b.n, ns.Money(total), ok and "confirmed" or ("refused: " .. tostring(err)))
        end,
        OnCancel = function()
            if A.CancelCommoditiesPurchase then pcall(A.CancelCommoditiesPurchase) end
            B.buying = nil
        end,
    })
    ns.Dialog.Show("CCHUD_AH_BUY", L["Buy %d %s for %s?"]:format(b.n, tostring(b.name), ns.MoneyColored(total)),
        L["%s each. It comes to you by mail."]:format(ns.MoneyColored(unit or math.floor(total / math.max(1, b.n)))))
end

-- Other goods: buy one out, or bid on it
function B.AskBuyout(e)
    local A = AH()
    if not (e and e.buyout and not e.own and A and A.PlaceBid) then return false end
    local short = e.buyout > Money()
    ns.Dialog.Define("CCHUD_AH_BUYOUT", {
        text = "%s\n\n%s",
        button1 = not short and L["Buy out"] or nil, button2 = L["Don't buy"],
        Footer = function()
            if short then return RED .. L["You have %s: not enough."]:format(ns.MoneyColored(Money())) .. "|r" end
            local deal = B.Deal(e.id, Each(e))
            return deal ~= "" and deal or nil
        end,
        OnAccept = function()
            if B.Place(e, e.buyout, "buy out") then
                B.buying = { id = e.id, n = e.n or 1, cost = e.buyout, total = e.buyout, name = e.known, item = B.item }
            end
        end,
    })
    return ns.Dialog.Show("CCHUD_AH_BUYOUT", L["Buy out %s for %s?"]:format(tostring(e.known) ..
        ((e.n or 1) > 1 and (" x" .. e.n) or ""), ns.MoneyColored(e.buyout)), L["It comes to you by mail."])
end

function B.CanBid(e) return e and e.shop == "lot" and not e.own and not e.highest and e.min and AH() and AH().PlaceBid and true or false end

function B.AskBid(e)
    if not B.CanBid(e) then return false end
    local short = e.min > Money()
    ns.Dialog.Define("CCHUD_AH_BID", {
        text = "%s\n\n%s",
        button1 = not short and L["Bid"] or nil, button2 = L["Don't bid"],
        Footer = function()
            if short then return RED .. L["You have %s: not enough."]:format(ns.MoneyColored(Money())) .. "|r" end
        end,
        OnAccept = function() B.Place(e, e.min, "bid") end,
    })
    return ns.Dialog.Show("CCHUD_AH_BID", L["Bid %s on %s?"]:format(ns.MoneyColored(e.min), tostring(e.known)),
        L["If no one bids more before it ends, it comes to you by mail; if someone does, your money comes back by mail."])
end

function B.Place(e, amount, what)
    local A = AH()
    local ok, err = pcall(A.PlaceBid, e.aid, amount)
    Log("%s %s (auction %s) for %s: %s", what, tostring(e.known), tostring(e.aid), ns.Money(amount),
        ok and "asked" or ("refused: " .. tostring(err)))
    if not ok then ns.Error(err) end
    return ok
end

-- The house's word on it
function B.Bought(kind)
    Log("purchase: %s", kind)
    if kind == "failed" then ns.Say(L["The purchase did not go through. Reading the list again."])
    elseif kind == "gone" then ns.Say(L["Those are gone or the price moved. Reading the list again."])
    else ns.Say(L["Bought: it comes to you by mail."]); B.Remember(B.buying) end
    B.buying = nil
    if B.item then C_Timer.After(0.3, function() if B.item then B.Look(B.item); Refresh() end end) end
end

---------------------------------------------------------------------------
-- Favourites, and what you bought before (2026-12-06, the user: "let the user add/remove favorite auction items so
-- they can quick buy later. Buy history would be good to quick access those items"): two lines at the top of the
-- Buy page, each read from the house with what it asks now. RB on an item adds it or takes it off; a favourite is
-- starred in the house's own window too where the game has that (C_AuctionHouse.SetFavoriteItem). Every purchase
-- the house confirms is kept, the latest first. The Market keeps both lists itself, so they work on any client;
-- where the house cannot search for a list of items (SearchForItemKeys), they are shown without prices.
---------------------------------------------------------------------------
B.MAX_FAVS, B.MAX_BOUGHT = 100, 40
B.FAV_ICON = "Interface\\Icons\\INV_Misc_Note_01"
B.BOUGHT_ICON = "Interface\\Icons\\INV_Misc_Coin_02"

local function Saved(max)
    return function(old)
        local out, list = {}, {}
        if type(old) ~= "table" then return out end
        for k, r in pairs(old) do
            if type(k) == "string" and type(r) == "table" and type(r.id) == "number" then
                list[#list + 1] = { k = k, r = r }
            end
        end
        table.sort(list, function(a, b) return (tonumber(a.r.t) or 0) > (tonumber(b.r.t) or 0) end)
        for i = 1, math.min(#list, max) do
            local k, r = list[i].k, list[i].r
            out[k] = { id = r.id, lv = tonumber(r.lv) or 0, sfx = tonumber(r.sfx) or 0, pet = tonumber(r.pet) or 0,
                       name = type(r.name) == "string" and r.name or nil,
                       icon = (type(r.icon) == "number" or type(r.icon) == "string") and r.icon or nil, c = r.c == true or nil,
                       t = tonumber(r.t) or 0, n = tonumber(r.n), paid = tonumber(r.paid), times = tonumber(r.times) }
        end
        return out
    end
end
ns.RegisterSaved("ahFavs", Saved(B.MAX_FAVS))
ns.RegisterSaved("ahBought", Saved(B.MAX_BOUGHT))

local function Store(which) ns.db[which] = ns.db[which] or {}; return ns.db[which] end
local function Count(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end; return n end
local function Stamp() return (time and time()) or 0 end

local function ItemKey(r)
    return { itemID = r.id, itemLevel = r.lv or 0, itemSuffix = r.sfx or 0, battlePetSpeciesID = r.pet or 0 }
end

-- The item a line is of: a line of what was found, or the item whose auctions are listed
function B.ItemOf(e)
    if not e then return nil end
    if e.shop == "result" and e.itemKey then return e end
    if (e.shop == "tier" or e.shop == "lot") and B.item and B.item.itemKey then return B.item end
    return nil
end

local function Record(it, old)
    local key = it.itemKey
    local r = old or {}
    r.id, r.lv, r.sfx, r.pet = it.id, tonumber(key.itemLevel) or 0, tonumber(key.itemSuffix) or 0,
        tonumber(key.battlePetSpeciesID) or 0
    r.name, r.icon, r.c, r.t = it.known or r.name, it.icon or r.icon, it.commodity and true or nil, Stamp()
    return r
end

local function Trim(t, max)
    while Count(t) > max do
        local oldest, at
        for k, r in pairs(t) do if not at or (r.t or 0) < at then oldest, at = k, r.t or 0 end end
        t[oldest] = nil
    end
end

function B.IsFavourite(e)
    local it = B.ItemOf(e)
    return it and ns.db.ahFavs and ns.db.ahFavs[KeyOf(it.itemKey)] ~= nil or false
end

-- RB: added to your favourites, or taken off
function B.Favourite(e)
    local it = B.ItemOf(e)
    if not it then return false end
    local favs, k = Store("ahFavs"), KeyOf(it.itemKey)
    local on = favs[k] == nil
    if on then favs[k] = Record(it); Trim(favs, B.MAX_FAVS) else favs[k] = nil end
    local A = AH()
    if A and A.SetFavoriteItem then pcall(A.SetFavoriteItem, it.itemKey, on) end      -- (its window's star)
    local name = tostring(it.known or "")
    ns.Say(on and L["%s added to your favourites: the first line of the Buy page."]:format(name)
        or L["%s taken off your favourites."]:format(name))
    Log("favourite %s: %s", name, on and "on" or "off")
    return true
end

-- A purchase the house confirmed: kept, the latest first
function B.Remember(b)
    local it = b and b.item
    if not (it and it.itemKey) then return end
    local bought, k = Store("ahBought"), KeyOf(it.itemKey)
    local r = Record(it, bought[k])
    r.n, r.paid, r.times = b.n, b.total or b.cost, (r.times or 0) + 1
    bought[k] = r
    Trim(bought, B.MAX_BOUGHT)
end

-- What is in one, the latest first: its first few names
local function Names(which)
    local list = {}
    for _, r in pairs(ns.db[which] or {}) do list[#list + 1] = r end
    table.sort(list, function(a, b) return (a.t or 0) > (b.t or 0) end)
    local out = {}
    for i = 1, math.min(#list, 3) do out[i] = tostring(list[i].name or "?") end
    return table.concat(out, ", ") .. (#list > 3 and ", ..." or "")
end

-- The two lines at the top of the Buy page (each only once it has something in it)
function B.Mine()
    local out = {}
    if Count(ns.db.ahFavs) > 0 then
        out[#out + 1] = { shop = "cat", key = "c:favs", mine = "ahFavs", known = L["Favourites"], names = Names("ahFavs"),
                          count = 0, icon = B.FAV_ICON }
    end
    if Count(ns.db.ahBought) > 0 then
        out[#out + 1] = { shop = "cat", key = "c:bought", mine = "ahBought", known = L["Bought before"],
                          names = Names("ahBought"), count = 0, icon = B.BOUGHT_ICON }
    end
    return out
end

-- A line of one you kept, as the house had not said what it asks for it
local function Kept(k, r)
    return { shop = "result", key = "r:" .. k, id = r.id, itemKey = ItemKey(r), count = 0, n = 0, low = nil,
             known = r.name, icon = r.icon, commodity = r.c, kept = true }
end

-- Into one of them: the house asked what it asks for each now
function B.OpenMine(which)
    B.level, B.results, B.full, B.asked = "results", nil, true, nil
    B.cat, B.text, B.item, B.mine = nil, nil, nil, which
    local A, keys = AH(), {}
    for _, r in pairs(ns.db[which] or {}) do keys[#keys + 1] = ItemKey(r) end
    Log("open %s: %d", which, #keys)
    if A and A.SearchForItemKeys and #keys > 0 then
        return Ask(function() return pcall(A.SearchForItemKeys, keys, SORTS()) end)
    end
    B.results = {}
    B.MergeMine()
    return true
end

-- What the house said, with the ones it did not (none up now), in the list's own order
function B.MergeMine()
    local which = B.mine
    if not (which and B.results) then return end
    local saved, seen = ns.db[which] or {}, {}
    for _, e in ipairs(B.results) do
        local k = KeyOf(e.itemKey)
        seen[k] = true
        local r = saved[k]
        if r then e.paid, e.boughtN, e.t = r.paid, r.n, r.t; e.known = e.known or r.name; e.icon = e.icon or r.icon end
    end
    for k, r in pairs(saved) do
        if not seen[k] then
            local e = Kept(k, r)
            e.paid, e.boughtN, e.t = r.paid, r.n, r.t
            B.results[#B.results + 1] = e
        end
    end
    if which == "ahBought" then
        table.sort(B.results, function(a, b) return (a.t or 0) > (b.t or 0) end)
    else
        table.sort(B.results, function(a, b)
            if (a.n > 0) ~= (b.n > 0) then return a.n > 0 end
            return tostring(a.known or "") < tostring(b.known or "")
        end)
    end
end

---------------------------------------------------------------------------
-- The search box: always on the Buy page, under the Broker's lines, looking like a place to type (2026-12-06: a
-- black strip shown only while typing; the user: "needs to be more obviously styled"): a brass edge, a magnifier,
-- "Search" in grey while empty, the edge lit while you type, what you searched for kept in it. Y or a click types
-- in it; Enter searches, Escape leaves it as it was.
---------------------------------------------------------------------------
B.BOX_W, B.BOX_H = 260, 24
local SEARCH_ICON = "Interface\\Common\\UI-Searchbox-Icon"
local EDGE, LIT = { 0.86, 0.69, 0.28, 0.75 }, { 1, 0.85, 0.35, 1 }

local function Edge(box, c)
    for _, t in ipairs(box.edges) do t:SetColorTexture(c[1], c[2], c[3], c[4]) end
end

local function Typing(box)
    if not box.HasFocus then return false end
    local ok, v = pcall(box.HasFocus, box)
    return ok and v == true
end

local function Placeholder(box)
    local typing = Typing(box)
    local empty = (box:GetText() or "") == ""
    if empty and not typing then box.hint:Show() else box.hint:Hide() end
    Edge(box, typing and LIT or EDGE)
end

function B.Build(view, under)
    local box = CreateFrame("EditBox", nil, view)
    box:SetPoint("TOPLEFT", under, "TOPLEFT", 0, 0)
    box:SetSize(B.BOX_W, B.BOX_H)
    if box.SetAutoFocus then box:SetAutoFocus(false) end
    if box.SetMaxLetters then box:SetMaxLetters(60) end
    if ChatFontNormal and box.SetFontObject then box:SetFontObject(ChatFontNormal) end
    local probe = ns.FontString(view, 12, "LEFT")           -- (the HUD's own face, at its text size)
    local face, size, flags = probe:GetFont()
    probe:Hide()
    if face and box.SetFont then pcall(box.SetFont, box, face, size, flags) end
    if box.SetTextInsets then box:SetTextInsets(24, 8, 0, 0) end
    if box.EnableMouse then box:EnableMouse(true) end
    box.back = box:CreateTexture(nil, "BACKGROUND")
    box.back:SetAllPoints(box)
    box.back:SetColorTexture(0.01, 0.02, 0.015, 0.95)
    box.edges = {}
    for i, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
                            { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = box:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], box, side[1], 0, 0)
        t:SetPoint(side[2], box, side[2], 0, 0)
        if i <= 2 then t:SetHeight(1) else t:SetWidth(1) end
        box.edges[i] = t
    end
    box.icon = box:CreateTexture(nil, "ARTWORK")
    box.icon:SetTexture(SEARCH_ICON)
    box.icon:SetSize(14, 14)
    box.icon:SetPoint("LEFT", box, "LEFT", 6, 0)
    box.icon:SetVertexColor(0.86, 0.69, 0.28, 1)
    box.hint = ns.FontString(box, 11, "LEFT")
    box.hint:SetPoint("LEFT", box, "LEFT", 24, 0)
    box.hint:SetTextColor(0.6, 0.64, 0.71)
    box.hint:SetText(L["Search"])
    box:SetScript("OnEnterPressed", ns.Protect(function(self)
        local text = self:GetText()
        self:ClearFocus()
        if B.Search(text) then ns.AuctionPanel.index, ns.AuctionPanel.selected = 1, nil end
        Refresh()
    end))
    box:SetScript("OnEscapePressed", ns.Protect(function(self) self:ClearFocus() end))
    box:SetScript("OnEditFocusGained", ns.Protect(function(self) Placeholder(self) end))
    box:SetScript("OnEditFocusLost", ns.Protect(function(self)
        self:SetText(B.text or "")                           -- (left without Enter: as it was)
        Placeholder(self)
    end))
    box:SetScript("OnTextChanged", ns.Protect(function(self) Placeholder(self) end))
    box:Hide()
    B.box = box
    return box
end

-- On the Buy page, or not: shown with what was searched for in it
function B.Bar(on)
    local box = B.box
    if not box then return nil end
    if not on then
        if Typing(box) then box:ClearFocus() end
        box:Hide()
        return nil
    end
    if not Typing(box) then box:SetText(B.text or "") end
    box:Show()
    Placeholder(box)
    return box
end

function B.Type()
    local box = B.box
    if not box then return false end
    box:SetText(B.text or "")
    box:Show()
    box:SetFocus()
    if box.HighlightText then box:HighlightText() end
    Placeholder(box)
    return true
end

---------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event, a1, a2)
    if event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" or event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then
        if B.level ~= "results" then return end
        B.ReadBrowse()
    elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then B.ReadCommodity(Plain(a1))
    elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then B.ReadItems(a1)
    elseif event == "ITEM_KEY_ITEM_INFO_RECEIVED" then
        for _, e in ipairs(B.results or {}) do
            if not e.known then
                local info = KeyInfo(e.itemKey)
                if info then e.known, e.icon, e.commodity = Plain(info.itemName), Plain(info.iconFileID), Plain(info.isCommodity) end
            end
        end
    elseif event == "COMMODITY_PRICE_UPDATED" then B.Priced(a1, a2); return
    elseif event == "COMMODITY_PRICE_UNAVAILABLE" then B.Bought("gone")
    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" or event == "AUCTION_HOUSE_PURCHASE_COMPLETED" then B.Bought("done")
    elseif event == "COMMODITY_PURCHASE_FAILED" then B.Bought("failed")
    elseif event == "BID_ADDED" then
        ns.Say(L["Your bid is in: if no one bids more, it comes to you by mail."])
        Log("bid placed")
        if B.item then B.Look(B.item) end
    elseif event == "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then
        local what = B.waiting
        B.waiting = nil
        if what then what() end
        return
    elseif event == "AUCTION_HOUSE_CLOSED" then
        B.level, B.path, B.results, B.lots, B.item, B.text, B.cat, B.waiting, B.buying = "cats", {}, nil, nil, nil, nil, nil, nil, nil
        B.mine = nil
        return
    end
    local P = ns.AuctionPanel
    if P and P.mode == "buy" then Refresh() end
end))

local EVENTS = { "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED",
                 "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "ITEM_KEY_ITEM_INFO_RECEIVED",
                 "COMMODITY_PRICE_UPDATED", "COMMODITY_PRICE_UNAVAILABLE", "COMMODITY_PURCHASE_SUCCEEDED",
                 "COMMODITY_PURCHASE_FAILED", "AUCTION_HOUSE_PURCHASE_COMPLETED", "BID_ADDED",
                 "AUCTION_HOUSE_THROTTLED_SYSTEM_READY", "AUCTION_HOUSE_CLOSED" }
function B:Apply(run)
    if run and ns.db.ahPanel and not self.active then
        self.active = true
        for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
    elseif not (run and ns.db.ahPanel) and self.active then
        self.active = false
        events:UnregisterAllEvents()
    end
end

function B.Describe()
    return { ("buy page: at %s, %d kinds deep, %s results, %s auctions, buying %s; %d favourites, %d bought before (%s)"):format(
        tostring(B.level), #B.path, tostring(B.results and #B.results), tostring(B.lots and #B.lots),
        tostring(B.buying and B.buying.name), Count(ns.db.ahFavs), Count(ns.db.ahBought),
        (AH() and AH().SearchForItemKeys) and "with prices" or "without prices") }
end

ns.RegisterModule("auctionshop", B)

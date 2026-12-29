-- ControllerCam HUD: the Market, a tab of the auction house.
-- The auction house gets one more tab, "Market". It answers one question:
-- what in my bags should I sell here, and for how much?
--   * the list: what you carry that the house takes. First what is worth selling here (it brings more than a
--     vendor pays, after the house's cut), each with the price we would ask and why; then the rest.
--   * beside the house, a pane that only shows (nothing in it to press): the chosen item's price chart for the
--     last 30 days, its usual price, how many are up, what a vendor pays, and the reasoning in full.
--   * A opens the post sheet for the chosen item: the suggested price (patient, the default, or quick sale), which
--     you can change (d-pad left and right a little, LB and RB by a tenth), how many (up and down) and how long
--     (Y: 12, 24 or 48 hours); beside it the deposit, the house's cut, what you get, the cheapest other seller and
--     the chance it sells at your price, with why. A again posts it; B closes the sheet.
--   * by default only what you would sell is listed: what you keep for your professions (a recipe of yours
--     still learns from it, or it is worth more made into something) and what you marked to keep are left
--     out until you ask for them (RB, or the switch in the options).
--   * four pages, turned with the triggers (LT, RT) and named along the top: buy, your bags, your auctions, your
--     sales. Buy (Shop.lua): the house's goods by kind or by name, each auction of one, and buying (asked first).
--   * by default it opens over the house's own window as the house opens (switch: ahFirst); the house's window
--     stays open under it, and its tabs take you back to it.
--   * your auctions: what you have up (time left, and whether another seller asks less), what sold (its money
--     comes by mail) and what you bid on; A cancels one (asked first: the deposit is lost), X reads them again.
--   * your sales: what you posted from
--     here before, the best sellers first, each with how it did (how many of its auctions sold, about how much
--     that earned) and what to do about it: keep selling it (post what you carry, or make or farm more), ask
--     less, or stop posting it.
--   * a tape along the bottom, as on a stock exchange: where prices went since your visit before last, green
--     for up and red for down; what you carry and what you sold first, then the busy markets that moved most.
--   * the Exchange (switch: ahExchange): a trading game on a page of its own, with play money (chits), nine
--     trading houses whose prices follow real goods, the Goblin back room's four shells that hold them, and a
--     murloc's coin with nothing behind it (Exchange.lua). The board moves at a bell, at most every two hours.
--     Your account first, then what you hold, then the board. A opens the trade sheet (buy, sell, and once the
--     Cartel counts you Friendly short and puts; Y the kind of trade, the d-pad how many, A again to trade, B to close it);
--     on a put, A uses it. Y opens the Broker's lessons. Nothing in it is gold or an auction.
--   * the Broker: a goblin auctioneer's counter (the auctioneer you talk to as its portrait), who greets you
--     with one of the game's own goblin lines when the Market opens (a switch turns it off).
-- From the controller: up and down choose (the pane follows), A opens the post sheet, X switches patient and quick, Y how
-- long, LB reads all prices, RB shows or hides what you keep, R3 marks it to sell, the triggers turn the pages, B goes
-- back to the house (Back stays the game's). With a mouse: point at a row to choose it, click it for its post sheet
-- and again to post (on your auctions: to cancel it, asked first; to buy: asked first).
-- Posting needs your press (the game requires it); nothing is ever posted by itself.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L, C = ns.L, ns.colors

local AP = { rows = {}, index = 1, perPage = 8 }
ns.AuctionPanel = AP

ns.RegisterSetting({
    key = "ahVoice", kind = "boolean", default = true, command = "ahvoice", section = "Bags, bank and vendor",
    label = "Auctioneer's greeting on the Market",
    tip = "a goblin auctioneer says one short line, from the game's sounds, when you open the Market. Off: no greeting",
})
ns.RegisterSetting({
    key = "ahShowKept", kind = "boolean", default = false, command = "ahkept", section = "Bags, bank and vendor",
    label = "Market: show what you keep",
    tip = "the Market lists what you keep too: what your professions still learn from or make into something worth more, and what you marked to keep; off: only what you would sell",
})
ns.RegisterSetting({
    key = "ahFirst", kind = "boolean", default = true, command = "ahfirst", section = "Bags, bank and vendor",
    label = "Market opens with the auction house",
    tip = "the Market opens over the auction house window, which stays open underneath (its tabs still take you back to it). Off: the auction house opens as usual, with the Market as a tab",
})
ns.RegisterSetting({
    key = "ahCandles", kind = "boolean", default = false, command = "ahcandles", section = "Bags, bank and vendor",
    label = "Market: price chart as candles",
    tip = "the Market's price chart is a candle for each day you visited the auction house, the last 14 (where the price opened, went highest and lowest, and closed: green when it closed higher, red lower); off: a line of the day's lowest price over 30 days",
})
ns.RegisterSetting({
    key = "ahTicker", kind = "boolean", default = true, command = "ahticker", section = "Bags, bank and vendor",
    label = "Market: price tape",
    tip = "a tape along the bottom of the Market: where prices went since your visit before last, green up and red down, for what you carry and sold and for the busy markets that moved most; off: no tape",
})
ns.RegisterSetting({
    key = "ahExchange", kind = "boolean", default = true, command = "ahexchange", section = "Bags, bank and vendor",
    label = "Market: the Exchange",
    tip = "a page of the Market with a trading game played with chits, never gold: shares of nine trading houses whose prices follow the goods you read at the auction house, the Goblin back room's shells (traded at Booty Bay, Gadgetzan and Everlook), a murloc's coin, short selling and puts, and the Broker's lessons on trading. The board moves at most every two hours, when you read the auction house; off: no such page",
})
ns.RegisterSetting({
    key = "ahBagsAway", kind = "boolean", default = true, command = "ahbags", section = "Bags, bank and vendor",
    label = "Market: close your bags with the d-pad",
    tip = "your bags open with the auction house, over the Market, and while they are open some of your buttons control them. With this on, your first d-pad press in the Market closes them. Off: they stay open until you close them",
})
-- How long an auction runs: 1, 2 or 3, the house's own three lengths (this client: 12, 24 and 48 hours; the
-- chip says the game's own names for them). 48 hours by default: an auction that runs longer meets more buyers,
-- and its deposit, lost only when it does not sell, is small beside what it fetches.
AP.DURATION = 3
ns.RegisterSaved("ahDuration", function(old) local d = tonumber(old); return (d == 1 or d == 2 or d == 3) and d or AP.DURATION end)
-- (1.6.13: the Y button had left many on 12 hours, which did not say how long it was; each is set to 48 once)
ns.RegisterSaved("ahDurationV", function(old) return tonumber(old) end)
ns.RegisterSaved("auctionReadAt", function(old) return tonumber(old) or 0 end)
-- What you posted here and what of it sold: [itemID] = { posted = items, lots = auctions, sold = auctions,
-- name = its name, t = when you last posted it, asked = what you asked for all of `al` auctions (those posted
-- since asking prices are kept: what a sale earned is reckoned from them), back = auctions that came back
-- unsold, soldAt = when one last sold, v = 2 }
-- sold and back are counted by Sales.lua. Before 1.6.13 (no v) they never were: this client sends no chat line
-- for a sale, so every count stood at 0 sold and said "unsold". Those are cleared once; what was posted stays.
local MAX_LEDGER = 2000
ns.RegisterSaved("ahLedger", function(old)
    local out, n = {}, 0
    if type(old) ~= "table" then return out end
    for id, rec in pairs(old) do
        if n >= MAX_LEDGER then break end
        if type(id) == "number" and type(rec) == "table" then
            local counted = tonumber(rec.v) == 2
            out[id] = { posted = tonumber(rec.posted) or 0, lots = tonumber(rec.lots),
                        sold = counted and tonumber(rec.sold) or 0, back = counted and tonumber(rec.back) or 0,
                        name = type(rec.name) == "string" and rec.name or nil, t = tonumber(rec.t) or 0,
                        asked = tonumber(rec.asked), al = tonumber(rec.al), soldAt = tonumber(rec.soldAt), v = 2 }
            n = n + 1
        end
    end
    return out
end)

local PANE_W, PANE_H = 340, 380
local SIDE = PANE_W + 20                                -- the pane's column, inside the Market at its right
-- How much of the screen the Market takes, as the Field Guide does (2026-12-06: over the house, it was the house's
-- size with the pane hanging out beside it; the user: "you can use more of the screen like the field guide").
-- It covers the house and its tabs too: the Market's own pages say where you are, and B or the Back chip goes back.
AP.WIDE, AP.TALL = 0.86, 0.84
AP.LEAST_W, AP.LEAST_H = 1000, 560
local ROW, FOOT, MAX_ROWS = 40, 25, 10                  -- (FOOT: room round the actions, over their own height)
local TOP = 70                                          -- where the rows begin (Layout makes it fit the header)
local TAPE_H = 18                                       -- the tape, between the rows and the actions
AP.TAPE_SPEED, AP.TAPE_MAX = 28, 20                     -- how fast it runs (a second), how many prices it carries
local GREY, GREEN, GOLD, RED = "|cff9aa3b5", "|cff6fe06a", "|cffffd25a", "|cffff6060"
-- The three lengths by the game's own names for them (its auction house says those), else in hours
AP.HOURS = { 12, 24, 48 }
AP.DURATION_NAMES = { "AUCTION_DURATION_ONE", "AUCTION_DURATION_TWO", "AUCTION_DURATION_THREE" }
function AP.DurationName(d)
    local name = rawget(_G, AP.DURATION_NAMES[d] or "")
    if type(name) == "string" and name ~= "" and not ns.IsSecret(name) then return name end
    return L["%d h"]:format(AP.HOURS[d] or 24)
end
-- the Broker's colours: a goblin's counter, dark green felt under brass
local FELT, BRASS = { 0.035, 0.06, 0.04 }, { 0.86, 0.69, 0.28 }
AP.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD1", "PAD2", "PAD3", "PAD4", "PADLSHOULDER",
            "PADRSHOULDER", "PADRSTICK", "PADLTRIGGER", "PADRTRIGGER",
            "ESCAPE" }   -- while up (Escape: B's step back, as its chip says with no controller; 2026-12-28)
-- The Market's pages, in order (the triggers go from one to the next): the house's goods to buy, what to sell of
-- your bags, your auctions and bids, and your sales (how what you posted before did)
AP.MODES = { "buy", "sell", "mine", "book" }
AP.mode = "sell"
-- The colours of a price going up, down or nowhere
local UP, DOWN, FLAT = { 0.36, 0.84, 0.42 }, { 0.92, 0.32, 0.28 }, { 0.66, 0.7, 0.78 }
-- The greeting: the game's own goblin NPC greetings (sound kits, each a few short lines the game picks from):
-- GoblinMaleGruffNPCGreetings, then GoblinMaleZanyNPCGreetings for a client without the first
AP.VOICE = { 5958, 5964 }
AP.GREET_AGAIN = 60                                -- seconds before it greets you again
local view, pane

---------------------------------------------------------------------------
-- What you carry that the auction house takes: one entry per item, with every stack of it. What is worth
-- selling here comes first (the most gained over a vendor for each one first), then what has a price, then the
-- rest. The order goes by each one, never by how many you carry, so posting some of an item leaves it in its
-- place. What you keep is left out unless you asked for it: the second result is how many were left out.
---------------------------------------------------------------------------
local KEPT = { keep = true, equip = true, skill = true, craft = true, quest = true, disenchant = true }

function AP.Sellable(showKept)
    if showKept == nil then showKept = ns.db.ahShowKept end
    local byId, list = {}, {}
    for bag = 0, (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4) do
        local ok, slots = pcall(C_Container.GetContainerNumSlots, bag)
        for slot = 1, (ok and slots) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local id = info and info.itemID
            if id and not ns.IsSecret(id) and not info.isBound and not info.isLocked then
                local n = info.stackCount
                if ns.IsSecret(n) or type(n) ~= "number" then n = 1 end
                local e = byId[id]
                if not e then
                    e = { id = id, count = 0, bag = bag, slot = slot, stack = n, link = info.hyperlink,
                          icon = info.iconFileID, stacks = {} }
                    byId[id] = e
                    list[#list + 1] = e
                end
                e.count = e.count + n
                e.stacks[#e.stacks + 1] = { bag = bag, slot = slot, n = n }
                if n > e.stack then e.bag, e.slot, e.stack = bag, slot, n end      -- the one put in the house's slot
            end
        end
    end
    local M = ns.Market
    local shown, hidden = {}, 0
    for _, e in ipairs(list) do
        e.price, e.why = M.Suggest(e.id)
        if e.price then e.chance, e.odds = M.SellChance(e.id, e.price) end   -- at the price we would ask
        e.value = (e.price or 0) * e.count
        e.trend = M.Trend(e.id)
        local verdict, more, want = M.Verdict(e.id)
        e.verdict, e.more, e.want = verdict, more, want
        -- kept only for want of a reason to sell (Item advice: when unsure, Keep): still yours to sell here
        local unsure = verdict == "keep" and type(want) == "table" and want.unsure
        if unsure then e.more = want.gain end
        e.worth = (verdict == "auction" or (unsure and want.gain ~= nil)) and e.price ~= nil
        e.each = e.worth and (e.more or 0) or 0               -- gained over a vendor, for each one
        e.gain = e.each * e.count                             -- and for all you carry
        e.kept = (KEPT[verdict] and not unsure) or false
        if showKept or not e.kept then shown[#shown + 1] = e else hidden = hidden + 1 end
    end
    table.sort(shown, function(a, b)
        if a.worth ~= b.worth then return a.worth end
        if a.each ~= b.each then return a.each > b.each end
        if (a.price ~= nil) ~= (b.price ~= nil) then return a.price ~= nil end
        if (a.price or 0) ~= (b.price or 0) then return (a.price or 0) > (b.price or 0) end
        return a.id < b.id
    end)
    return shown, hidden
end

-- How many of it to post: all you carry, until you choose fewer (d-pad left and right). The choice is kept for
-- each item until your bags change.
AP.want = {}
function AP.Amount(e)
    local count = e.count or 1
    local want = AP.want[e.id]
    if not want then return count end
    return math.max(1, math.min(count, want))
end

-- One fewer or one more (five at a time past 40); past one it goes round to all, past all to one
function AP.Step(e, way)
    local count = e.count or 1
    if count <= 1 then return 1 end
    local n, step = AP.Amount(e), count > 40 and 5 or 1
    if way < 0 then
        if n <= 1 then n = count
        else n = math.max(1, (n % step == 0 and n - step) or (n - n % step)) end
    else
        if n >= count then n = 1
        else n = math.min(count, n + step - (n % step)) end
    end
    AP.want[e.id] = n < count and n or nil
    return n
end

-- The most one auction of it may hold (its stack size), or nil
local function MaxStack(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not get then return nil end
    local ok, _, _, _, _, _, _, _, stack = pcall(get, id)
    if not ok or ns.IsSecret(stack) or type(stack) ~= "number" or stack < 1 then return nil end
    return stack
end

-- How the older auction house posts what you chose of it (all, unless fewer) in one press: auctions of `size`, `stacks` of them. An even
-- split when one exists of at least a quarter stack (25 of a 20-stack: 5 auctions of 5); otherwise full
-- stacks now and `rest` left for the next press (23 of a 20-stack: one of 20, then 3), rather than 23
-- auctions of one.
function AP.Plan(e, n)
    local max = MaxStack(e.id) or e.stack or 1
    local count = n or AP.Amount(e)
    if count <= max then return count, 1, 0 end
    for size = max, 1, -1 do
        if count % size == 0 then
            if size * 4 >= max then return size, count / size, 0 end
            break
        end
    end
    local stacks = math.floor(count / max)
    return max, stacks, count - max * stacks
end

-- What one press posts of it: how many, and how many are left for another press
local function Newer() return C_AuctionHouse and C_AuctionHouse.PostCommodity and ItemLocation
                              and ItemLocation.CreateFromBagAndSlot end
function AP.WillPost(e)
    if Newer() then return AP.Amount(e), 0 end
    local size, stacks, rest = AP.Plan(e)
    return size * stacks, rest
end

local function TrendText(t)
    if not t then return GREY .. "-|r" end
    local pct = math.floor(math.abs(t) * 100 + 0.5)
    if pct < 3 then return GREY .. "= " .. pct .. "%|r" end
    if t > 0 then return GREEN .. "^ " .. pct .. "%|r" end                -- above its usual: a good time to sell
    return "|cffff6060v " .. pct .. "%|r"
end
AP.TrendText = TrendText

-- One line on why (or why not) to sell it here
-- The Broker's word on the chance to sell, by how likely it is, the share after it: "Even odds (55%)". Two ways
-- of saying each, so the rows do not all say the same.
-- (the narrative off, Narrative.lua: no Broker, the Market says it plainly)
local function Voiced() return not ns.Narrative or ns.Narrative.On() end
AP.Voiced = Voiced
function AP.Odds(p, id)
    if not p then return nil end
    if not Voiced() then return L["%d%% to sell"]:format(math.floor(p * 100 + 0.5)) end
    local list
    if p >= 0.9 then list = { L["Sure to go (%d%%)"], L["That one sells itself (%d%%)"] }
    elseif p >= 0.7 then list = { L["I think it'll sell (%d%%)"], L["Should find a buyer (%d%%)"] }
    elseif p >= 0.5 then list = { L["Even odds (%d%%)"], L["Could go either way (%d%%)"] }
    elseif p >= 0.3 then list = { L["A bit of a gamble (%d%%)"], L["Might sit a while (%d%%)"] }
    else list = { L["I wouldn't hold my breath (%d%%)"], L["Long odds, friend (%d%%)"] } end
    return list[((AP.voice or 0) + (id or 0)) % #list + 1]:format(math.floor(p * 100 + 0.5))
end

local SAYS = "|cffe8dcb8"                                      -- the Broker's remarks: warm parchment

-- Near a vendor's price: both numbers, so it is yours to choose (posting it is never held back)
function AP.NearVendor(e)
    local v = ns.Market.Vendor(e.id)
    if not (v and e.price) then return GREY .. L["a vendor pays as much"] .. "|r" end
    return GREY .. L["a vendor pays %s; here %s after the cut"]:format(ns.Money(v), ns.Money(math.floor(e.price * 0.95)))
        .. "|r"
end

function AP.Reason(e)
    if e.worth then
        local odds = AP.Odds(e.chance, e.id)
        return GREEN .. L["+%s over a vendor"]:format(ns.MoneyColored(e.more or 0)) .. "|r" .. GREY .. "  " .. (e.why or "") .. "|r"
            .. (odds and ("  " .. SAYS .. odds .. "|r") or "")
    end
    if not e.price then return GREY .. L["no price known yet"] .. "|r" end
    if e.verdict == "keep" and type(e.want) == "table" and e.want.unsure then return AP.NearVendor(e) end
    if e.verdict == "keep" or e.verdict == "equip" then              -- (and which of your specs it is for)
        local specs = ns.Market.SpecWords(e.want)
        if not specs and e.verdict == "keep" and type(e.want) == "table" then specs = e.want.why end   -- (why kept)
        local worth = ns.Market.WorthWords(e.want)                     -- (a BoE: or sell it)
        return GREY .. ns.Market.WORDS[e.verdict] .. (specs and ("  " .. specs) or "")
            .. (worth and ("  ·  " .. worth) or "") .. "|r"
    end
    if e.verdict == "quest" then return GREY .. L["Quest: %s"]:format(ns.Quests.WantText(e.want)) .. "|r" end
    if e.verdict == "skill" then return GREY .. L["Skill-up: %s"]:format(ns.Professions.Words(e.want)) .. "|r" end
    if e.verdict == "craft" then return GREY .. ns.Professions.Words(e.want) .. "|r" end
    if e.verdict == "disenchant" then
        return GREY .. L["Disenchant"] .. "  " .. ns.Professions.Words(e.want) .. "|r"
    end
    return AP.NearVendor(e)
end

---------------------------------------------------------------------------
-- Your sales: what you posted from here before, and what to do about each
---------------------------------------------------------------------------
-- How an item you posted here has done: { kind, lots, sold, back, rate, earned, fresh }. Only auctions that
-- ended count (sold, or came back: Sales.lua follows each); one still up says nothing yet.
--   kind "keep": most of those sold (6 in 10 or more): keep selling it.
--        "slow": some did: ask less, or post fewer at a time.
--        "stop": hardly any did (1 in 4 or fewer): the deposits cost more than it brings.
--        "soon": too few ended to tell (under two), or posted in the last two days with some still up.
--   lots: auctions that ended. earned: about what its sales brought after the house's cut, from what you asked
--   (nil for auctions posted before asking prices were kept).
AP.GOOD, AP.POOR, AP.SETTLE = 0.6, 0.25, 2 * 86400
function AP.Standing(rec, now)
    now = now or (time and time() or 0)
    local sold, back = rec.sold or 0, rec.back or 0
    local lots = sold + back
    local rate = lots > 0 and math.min(1, sold / lots) or 0
    local fresh = (rec.lots or 0) > lots and now - (rec.t or 0) < AP.SETTLE
    local kind
    if lots < 2 then kind = "soon"
    elseif rate >= AP.GOOD then kind = "keep"
    elseif fresh then kind = "soon"
    elseif rate <= AP.POOR then kind = "stop"
    else kind = "slow" end
    local earned
    if (rec.al or 0) > 0 and (rec.asked or 0) > 0 and sold > 0 then
        earned = math.floor(sold * rec.asked / rec.al * 0.95 + 0.5)
    end
    return { kind = kind, lots = lots, sold = sold, back = back, rate = rate, earned = earned, fresh = fresh }
end

-- How to have more of a good seller to sell: post what you carry; with none on you, make more where a recipe
-- of yours makes it at a profit (and what that is for each, after its materials and the house's cut), else
-- farm more
function AP.More(e)
    if (e.count or 0) > 0 then return L["post the %d you carry"]:format(e.count), "post" end
    local P = ns.Professions
    local c = P and P.MakeCost and P.MakeCost(e.id)
    if c and c.profit and c.profit >= 1 then
        return L["none on you: make more, %s each after materials"]:format("+" .. ns.Money(c.profit)), "craft"
    end
    return L["none on you: farm more"], "farm"
end

-- The advice for an item you sold before: its word (in its colour), why, and for a good seller what to do next
function AP.SaleWords(e)
    local s = e.sale
    if not s then return nil end
    local why = L["%d of %d auctions sold"]:format(s.sold, s.lots)
    if s.lots == 0 then return GREY .. L["Too soon to tell"] .. "|r", L["none has ended yet"] end
    if s.kind == "keep" then
        if s.earned then why = why .. ", " .. L["about %s earned"]:format(ns.Money(s.earned)) end
        return GREEN .. L["Keep selling"] .. "|r", why, (AP.More(e))
    elseif s.kind == "slow" then
        return GOLD .. L["Sells slowly"] .. "|r", why .. ": " .. L["ask less, or post fewer at a time"]
    elseif s.kind == "stop" then
        return RED .. L["Stop posting it"] .. "|r", why .. ": " .. L["the deposits cost more than it brings"]
    end
    if s.fresh then why = why .. ": " .. L["the rest may still be up"] end
    return GREY .. L["Too soon to tell"] .. "|r", why
end

-- Everything you posted from here, the best sellers first (most earned, then most sold), then the slow, the
-- too soon to tell and what to stop. What you carry of one is its bag entry (so it posts as ever); the rest
-- have nothing to post (count 0).
local SALE_ORDER = { keep = 1, slow = 2, soon = 3, stop = 4 }
function AP.Book()
    local M, now = ns.Market, time and time() or 0
    local carried = {}
    for _, e in ipairs((AP.Sellable(true))) do carried[e.id] = e end
    local list = {}
    for id, rec in pairs(ns.db.ahLedger or {}) do
        if (rec.posted or 0) > 0 then
            local e = carried[id]
            if not e then
                e = { id = id, count = 0, stacks = {}, known = rec.name, worth = false, each = 0, gain = 0 }
                e.price, e.why = M.Suggest(id)
                if e.price then e.chance, e.odds = M.SellChance(id, e.price) end
                e.trend = M.Trend(id)
            end
            e.sale, e.rec = AP.Standing(rec, now), rec
            list[#list + 1] = e
        end
    end
    table.sort(list, function(a, b)
        local x, y = SALE_ORDER[a.sale.kind], SALE_ORDER[b.sale.kind]
        if x ~= y then return x < y end
        if (a.sale.earned or 0) ~= (b.sale.earned or 0) then return (a.sale.earned or 0) > (b.sale.earned or 0) end
        if a.sale.sold ~= b.sale.sold then return a.sale.sold > b.sale.sold end
        return a.id < b.id
    end)
    return list
end

---------------------------------------------------------------------------
-- The tape: where prices went from your visit before last to your last one
---------------------------------------------------------------------------
-- An item's name when the game has it at hand (or the name it was posted under), else nil
local function KnownName(id)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local ok, name = pcall(get, id)
    if ok and type(name) == "string" and not ns.IsSecret(name) and name ~= "" then return name end
    local rec = ns.db.ahLedger and ns.db.ahLedger[id]
    return rec and rec.name or nil
end

-- What the tape carries, in order: { { id, name, by = copper each, share, now, mine } }. Yours first (what
-- `ids` lists, and all you posted here), the biggest moves first; then the busy markets (ten auctions up or
-- more, a silver or more each) that moved most. Only prices read in the last three days, and only moves of
-- under five times the price (a lone auction at a silly price is no market).
AP.TAPE_DAYS, AP.TAPE_BUSY, AP.TAPE_MIN = 3, 10, 100
function AP.Tape(ids, limit)
    local M, today = ns.Market, ns.Market.Today()
    limit = limit or AP.TAPE_MAX
    local seen, mine, rest = {}, {}, {}
    local function Entry(id, own)
        if seen[id] then return nil end
        local by, share, now, day = M.Change(id)
        if not by or day < today - AP.TAPE_DAYS or math.abs(share) > 5 then return nil end
        local name = KnownName(id)
        if not name then return nil end
        return { id = id, name = name, by = by, share = share, now = now, mine = own }
    end
    local function Bigger(a, b)
        local x, y = math.abs(a.share), math.abs(b.share)
        if x ~= y then return x > y end
        return a.id < b.id
    end
    local function Mine(id)
        local e = Entry(id, true)
        seen[id] = true
        if e then mine[#mine + 1] = e end
    end
    for _, id in ipairs(ids or {}) do Mine(id) end
    for id in pairs(ns.db.ahLedger or {}) do Mine(id) end
    table.sort(mine, Bigger)
    for id in pairs(ns.db.auctionHistory or {}) do
        local rec = ns.db.auction and ns.db.auction[id]
        if rec and (rec.n or 0) >= AP.TAPE_BUSY then
            local e = Entry(id, false)
            if e and e.now >= AP.TAPE_MIN and math.abs(e.share) >= 0.03 then rest[#rest + 1] = e end
        end
    end
    table.sort(rest, Bigger)
    local out = {}
    for _, e in ipairs(mine) do if #out < limit then out[#out + 1] = e end end
    for _, e in ipairs(rest) do if #out < limit then out[#out + 1] = e end end
    return out
end

-- A change in words: "+30c (+25%)" in green, "-1s 20c (-8%)" in red, "0%" in grey where it stood still
function AP.ChangeText(by, share)
    return ns.Market.ChangeText(by, share)                     -- (said the same under an item's tooltip)
end

-- The tape's text: each price as "Linen Cloth 1s 50c +30c (+25%)", one after the other
function AP.TapeText(entries)
    local parts = {}
    for i, e in ipairs(entries or {}) do
        parts[i] = (e.mine and "|cffffffff" or "|cffc9cdd6") .. e.name .. "|r " .. GREY .. ns.Money(e.now) .. "|r "
            .. AP.ChangeText(e.by, e.share)
    end
    return table.concat(parts, "      ")
end

local function KeyName(key)
    local text = GetBindingText and GetBindingText(key) or key
    return (type(text) == "string" and text ~= "") and text or key
end

local function Letter(key) return ns.PadIcons and ns.PadIcons.Letter and ns.PadIcons.Letter(key) or nil end
-- With mouse and keyboard no button is pressed: every action is clicked
local function Mouse() return ns.IsGamepadUI ~= nil and not ns.IsGamepadUI() end

local function KeyText(key)
    if Mouse() then                                          -- (the button's own words, as it says them)
        if key == "PADLSHOULDER" then return "|cffffffff" .. L["Read all prices"] .. "|r" end
        if key == "PADRSHOULDER" then
            return "|cffffffff" .. (ns.db.ahShowKept and L["Hide kept"] or L["Show kept"]) .. "|r"
        end
    end
    local letter = Letter(key)
    return letter and ("|cffffffff" .. letter .. "|r") or KeyName(key)
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function HouseFrame() return _G.AuctionHouseFrame or _G.AuctionFrame end

-- A brass rule along the top and the bottom, and a fainter one below the top (a counter's edge)
local function Edge(frame)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 0.85 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 0.85 },
                            { "TOPLEFT", "TOPRIGHT", -3, 0.3 } }) do
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], frame, side[1], 0, side[3])
        t:SetPoint(side[2], frame, side[2], 0, side[3])
        t:SetHeight(1)
        t:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], side[4])
    end
end

-- A line of text's height, from its font (the HUD's text size included), and a text's height when the game
-- can tell it (`lines` lines otherwise)
local function LineH(fs)
    local _, size = fs:GetFont()
    return (tonumber(size) or 10) * 1.25
end
local function TextH(fs, lines)
    local h = fs.GetStringHeight and fs:GetStringHeight()
    if type(h) == "number" and h > 0 then return h end
    return LineH(fs) * (lines or 1)
end
local function Lines(text) return select(2, tostring(text or ""):gsub("\n", "\n")) + 1 end
local function OneLine(fs) if fs.SetWordWrap then fs:SetWordWrap(false) end end

-- The header's lines as wide as the Market (cut short rather than running out of it), and the rows under
-- them, wherever the HUD's text size puts their last line
local barWidth = 720                                         -- (the action row's width, from the last layout)
-- How many rows fit between the header and the actions (on one line or two), with the tape over them
local function FitRows()
    if not AP.viewHeight then return end
    local foot = FOOT + (AP.barH or 24) + (ns.db.ahTicker and (TAPE_H + 2) or 0)
    AP.perPage = math.max(3, math.min(MAX_ROWS, math.floor((AP.viewHeight - TOP - foot) / ROW)))
end

-- A row's name cut short where the price begins (a long name ran under it)
local function NameRoom(r)
    local function Wide(fs)
        local v = fs.GetStringWidth and fs:GetStringWidth()
        return type(v) == "number" and v or 0
    end
    local row, icon = barWidth - 20, math.min(40, ROW - 10)  -- (as Layout made them)
    r.name:SetWidth(math.max(40, row - (8 + icon + 8) - Wide(r.price) - 16))
    r.why:ClearAllPoints()
    r.why:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 8 + icon + 8, 3)
    r.why:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -math.max(70, 8 + Wide(r.trend) + 12), 3)
end

local function Layout(width)
    width = math.max(400, (width or 720) - SIDE + 10)        -- (the list's share: the pane has the rest)
    barWidth = width
    local w = math.max(200, width - 64 - 14)
    view.status:SetWidth(w - 60)                             -- (the page number sits at its right)
    view.order:SetWidth(w)
    view.keptNote:SetWidth(w)
    AP.noteWide = w
    TOP = math.max(60, math.floor(10 + LineH(view.title) + 3 + LineH(view.status) + 2 + LineH(view.order) + 2
        + math.max(LineH(view.keptNote), 24) + 6 + 0.5))        -- (24: the Buy page's search box on that line)
    -- each row as tall as its name over its reason at the HUD's text size (2026-12-06: at 1.5 the two lines
    -- were taller than the row and ran into each other), its icon as tall as the row allows
    local first = AP.rows[1]
    if first then ROW = math.max(40, math.floor(LineH(first.name) + LineH(first.why) + 8 + 0.5)) end
    local icon = math.min(40, ROW - 10)
    for i, r in ipairs(AP.rows) do
        r:SetHeight(ROW - 2)
        r.icon:SetSize(icon, icon)
        r.name:ClearAllPoints()
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 8 + icon + 8, -3)
        r.why:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 8 + icon + 8, 3)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", view, "TOPLEFT", 10, -TOP - (i - 1) * ROW)
        r:SetPoint("TOPRIGHT", view, "TOPRIGHT", -SIDE, -TOP - (i - 1) * ROW)
    end
end

-- The Broker's motto between his name and the pages, cut short to the room left (2026-12-06: it ran under the
-- pages' names), and left out where too little is left to read
local function FitMotto()
    local motto = view and view.motto
    if not motto then return end
    local function Wide(fs)
        local v = fs.GetStringWidth and fs:GetStringWidth()
        return type(v) == "number" and v or 0
    end
    local tabs = view.tabsWide or Wide(view.tabs)
    local most = barWidth - 64 - Wide(view.title) - 36       -- (the pages' room, with no motto)
    view.tabs:SetWidth(tabs > most and most or 0)            -- (0: as wide as its words)
    local room = barWidth - 64 - Wide(view.title) - 8 - math.min(tabs, most) - 20
    if room < 80 then motto:SetAlpha(0); motto:SetWidth(1); return end
    local full = view.mottoWide or 0                         -- (its whole width, measured before any was set)
    motto:SetWidth(full > 0 and math.min(room, full) or room)
    motto:SetAlpha(1)
end
AP.FitMotto = FitMotto

-- The actions, one row along the bottom: a chip each, its controller button (a white letter on a black disc,
-- as the pad in use prints it; the game's own icon for a pad without letters) and what it does. The button,
-- or a click on the chip, does it.
local DISC = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local function Chip(parent, key, onClick)
    local b = CreateFrame("Button", nil, parent)
    b.key, b.on = key, true
    b.back = b:CreateTexture(nil, "BACKGROUND")
    b.back:SetAllPoints(b)
    b.back:SetColorTexture(0, 0, 0, 0.55)
    b.lit = b:CreateTexture(nil, "BORDER")
    b.lit:SetAllPoints(b)
    b.lit:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.18)
    b.lit:Hide()
    b.rule = b:CreateTexture(nil, "BORDER")
    b.rule:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    b.rule:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    b.rule:SetHeight(1)
    b.rule:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.55)
    b.rim = b:CreateTexture(nil, "ARTWORK")                -- a white rim round a black disc
    b.rim:SetTexture(DISC)
    b.rim:SetVertexColor(1, 1, 1, 0.9)
    b.rim:SetPoint("LEFT", b, "LEFT", 4, 0)
    b.disc = b:CreateTexture(nil, "OVERLAY")
    b.disc:SetTexture(DISC)
    b.disc:SetVertexColor(0, 0, 0, 1)
    b.disc:SetPoint("CENTER", b.rim, "CENTER", 0, 0)
    b.letter = ns.FontString(b, 10, "CENTER")
    b.letter:SetPoint("CENTER", b.rim, "CENTER", 0, 0)
    b.letter:SetTextColor(1, 1, 1)
    b.label = ns.FontString(b, 11, "LEFT")
    b.label:SetPoint("LEFT", b.rim, "RIGHT", 6, 0)
    OneLine(b.label)
    -- with mouse and keyboard it is drawn as a button: outlined, and no controller button on it
    b.frame = {}
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = b:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], b, side[1], 0, 0)
        t:SetPoint(side[2], b, side[2], 0, 0)
        if side[2] == "TOPRIGHT" and side[1] == "TOPLEFT" then t:SetHeight(1) else t:SetWidth(1) end
        t:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.55)
        t:Hide()
        b.frame[#b.frame + 1] = t
    end
    b:SetScript("OnClick", ns.Protect(function(self)
        if key == "PAD1" and AP.PadClick() then AP:Key("PAD1", "cursor")    -- (the game's cursor pressing it: AP.Aim)
        elseif self.on then onClick() end
    end))
    b:SetScript("OnEnter", ns.Protect(function(self) self.lit:Show() end))
    b:SetScript("OnLeave", ns.Protect(function(self) self.lit:Hide() end))
    return b
end

-- A chip that goes both ways gets a "-" and a "+" at its ends, to be clicked (FitChip): step(-1), step(1)
local function Stepper(b, step)
    b.step = step
    for _, way in ipairs({ { "less", -1, "-", "LEFT", 3 }, { "more", 1, "+", "RIGHT", -3 } }) do
        local n = CreateFrame("Button", nil, b)
        n.back = n:CreateTexture(nil, "BACKGROUND")
        n.back:SetAllPoints(n)
        n.back:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.3)
        n.text = ns.FontString(n, 13, "CENTER")
        n.text:SetPoint("CENTER", n, "CENTER", 0, 0)
        n.text:SetText(way[3])
        n:SetPoint(way[4], b, way[4], way[5], 0)
        n:SetScript("OnClick", ns.Protect(function() if b.on then step(way[2]) end end))
        n:SetScript("OnEnter", ns.Protect(function(self) self.back:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.6) end))
        n:SetScript("OnLeave", ns.Protect(function(self) self.back:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.3) end))
        n:Hide()
        b[way[1]] = n
    end
end

-- What a chip says it does, and whether it can now
local function ChipSays(b, text, on)
    b.label:SetText(text)
    b.on = on ~= false
    b:SetAlpha(b.on and 1 or 0.45)
end

-- Each chip as wide as what it says, side by side; the whole row smaller when it would not fit
-- A chip sized to its button and its words: (width, height)
local function FitChip(b)
        local letter, icons
        if b.pair then                                       -- two buttons, one chip: "LT RT"
            local one, two = Letter(b.pair[1]), Letter(b.pair[2])
            if one and two then letter = one .. " " .. two else icons = KeyName(b.pair[1]) .. " " .. KeyName(b.pair[2]) end
        elseif b.key then
            letter = b.glyph or Letter(b.key)
            if not letter then icons = KeyName(b.key) end
        end
        local d = math.floor(LineH(b.letter) + 5 + 0.5)
        local mouse = Mouse()
        if mouse then letter, icons = nil, nil end
        for _, t in ipairs(b.frame) do if mouse then t:Show() else t:Hide() end end
        local ends = b.step and (d + 6) or 0                   -- (the "-" and the "+", with either way of playing)
        if b.step then
            for _, n in ipairs({ b.less, b.more }) do
                n:SetSize(d, d)
                n:Show()
            end
        end
        b.rim:ClearAllPoints()
        b.rim:SetPoint("LEFT", b, "LEFT", 4 + ends, 0)         -- (the controller's button stands after the "-")
        local w = d
        if not letter and not icons then                     -- the mouse's only: no button to name
            w = 0
            b.letter:SetText("")
            -- (a sliver: a texture never sized is as big as its file, 64 across, and that pushed the chip's
            -- words under the next chip: the chart's Candles chip read as an empty one)
            b.rim:SetSize(1, d)
            b.rim:SetAlpha(0); b.disc:Hide()
        elseif letter then
            if #letter > 2 then w = d + 4 * #letter elseif #letter > 1 then w = d + 8 end
            b.letter:SetText(letter)
            b.rim:SetSize(w, d)
            b.disc:SetSize(w - 3, d - 3)
            b.rim:Show(); b.disc:Show()
        else
            b.letter:SetText(icons)                          -- the game's own icon for this pad
            if b.pair then w = d * 2 + 4 end
            b.rim:SetSize(w, d)
            b.rim:SetAlpha(0); b.disc:Hide()
        end
        if letter then b.rim:SetAlpha(1) end
        b.label:ClearAllPoints()                             -- (from the chip's edge: a picture's size never moves them)
        b.label:SetPoint("LEFT", b, "LEFT", 4 + w + 6 + ends, 0)
        local text = b.label.GetStringWidth and b.label:GetStringWidth()
        local width = math.floor(4 + w + 6 + (type(text) == "number" and text or 60) + 10 + 2 * ends + 0.5)
        local h = d + 6
        b:SetSize(width, h)
        b.wide = width
        return width, h
end

local function LayoutBar(bar, chips)
    if Mouse() then                                          -- (the pages' names along the top are clicked)
        local kept = {}
        for _, b in ipairs(chips) do if b ~= view.pages then kept[#kept + 1] = b end end
        chips = kept
    end
    local x, tall = 0, 0
    for _, b in ipairs(view.allChips or {}) do b:Hide() end
    for _, b in ipairs(chips) do
        b:Show()
        local width, h = FitChip(b)
        x = x + width + 6
        if h > tall then tall = h end
    end
    -- one line where they fit; else as many as they need, each as full as it goes (2026-12-06: shrunk to fit on
    -- one line, the actions were too small to read). Only a chip wider than the room by itself makes them smaller.
    x = math.max(1, x - 6)
    local room = math.max(200, barWidth - 24)
    local lines = { {} }
    local used = 0
    for _, b in ipairs(chips) do
        local line = lines[#lines]
        if #line > 0 and used + 6 + b.wide > room then line = {}; lines[#lines + 1] = line; used = 0 end
        used = used + (#line > 0 and 6 or 0) + b.wide
        line[#line + 1] = b
    end
    local widest = 0
    for n, line in ipairs(lines) do
        local at = 0
        for _, b in ipairs(line) do
            b:ClearAllPoints()
            b:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", at, (#lines - n) * (tall + 4))
            at = at + b.wide + 6
        end
        widest = math.max(widest, at - 6)
    end
    x = math.max(1, widest)
    local k = x > room and room / x or 1
    tall = #lines * tall + (#lines - 1) * 4
    AP.barH = tall * k                                       -- (how many rows fit over it: FitRows)
    bar:SetScale(k)
    bar:SetSize(x, tall)
    bar:ClearAllPoints()
    bar:SetPoint("BOTTOMLEFT", bar:GetParent(), "BOTTOMLEFT", 12 / k, 8 / k)
    bar.k = k
    return tall * k
end

local function Felt(frame, alpha)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(FELT[1], FELT[2], FELT[3], alpha)
    Edge(frame)
end

-- The Broker's portrait: the auctioneer you are talking to, drawn by the game (round, in a brass ring); the
-- auctioneer's own map icon away from one
local PORTRAIT_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local AUCTIONEER_ICON = "Interface\\Minimap\\Tracking\\Auctioneer"
local function BuildPortrait(parent)
    local ring = parent:CreateTexture(nil, "BORDER")
    ring:SetSize(46, 46)
    ring:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, -7)
    ring:SetTexture(PORTRAIT_MASK)
    ring:SetVertexColor(BRASS[1], BRASS[2], BRASS[3], 0.95)
    local p = parent:CreateTexture(nil, "ARTWORK")
    p:SetSize(42, 42)
    p:SetPoint("CENTER", ring, "CENTER", 0, 0)
    if parent.CreateMaskTexture then
        local ok, mask = pcall(parent.CreateMaskTexture, parent)
        if ok and type(mask) == "table" and mask ~= parent and mask.SetTexture then
            mask:SetTexture(PORTRAIT_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(p)
            pcall(p.AddMaskTexture, p, mask)
        end
    end
    p.ring = ring
    return p
end

function AP.Portrait()
    local p = view and view.portrait
    if not p then return nil end
    -- the Broker, or a plain Market with the narrative off
    view.title:ClearAllPoints()
    if Voiced() then
        p:Show(); p.ring:Show(); view.motto:Show()
        view.title:SetPoint("TOPLEFT", view, "TOPLEFT", 64, -10)
        view.title:SetText(L["The Broker"])
    else
        p:Hide(); p.ring:Hide(); view.motto:Hide()
        view.title:SetPoint("TOPLEFT", view, "TOPLEFT", 12, -10)
        view.title:SetText(L["Market"])
        p.from = "none"
        return p.from
    end
    if SetPortraitTexture and UnitExists and UnitExists("npc") and pcall(SetPortraitTexture, p, "npc") then
        p:SetTexCoord(0, 1, 0, 1)
        p.from = "npc"
    else
        p:SetTexture(AUCTIONEER_ICON)
        p:SetTexCoord(0, 1, 0, 1)
        p.from = "icon"
    end
    return p.from
end

-- The face buttons and the shoulders, watched while the Market is up as well as bound (2026-12-06: Y did nothing on
-- the Exchange, and the debug report heard the d-pad and the triggers but not one face button: over the auction
-- house the game's own pad navigation takes them before an addon's bindings, as at the Transmogrify window). The
-- binding comes first: its click is a real press, and buying, bidding and posting are refused without one (2026-12-06:
-- A on a stack of Heavy Leather did nothing; the watch had acted as the button went down, the binding's click came as
-- it came up and was let be as the same press, and the purchase, asked outside a press, was refused). The watch acts
-- only for a press the binding never told: AP.ECHO after it is let go. A binding told while the button is held claims
-- that press, so the watch leaves it be. While a question of ours, a menu of the game's or one of its pop-ups is up,
-- the pad is theirs: the watch takes nothing. That is
-- judged as things stood the frame before the press: a menu the game opens on that same press (Y over the house's
-- window may be its context menu) is the game answering it too, not a reason to let it go. Each watched press is
-- noted for the debug report, with what was up.
AP.WATCH = { "PAD1", "PAD2", "PAD3", "PAD4", "PADLSHOULDER", "PADRSHOULDER", "PADRSTICK" }
AP.WATCHED = {}
for _, key in ipairs(AP.WATCH) do AP.WATCHED[key] = true end
AP.ECHO = 0.35
AP.heard = { binding = 0, held = 0, again = 0, left = 0, bags = 0 }
AP.press = { held = {}, claimed = {}, pending = {}, acted = {} }
-- The d-pad's buttons are secure ones (ns.PadKeys): while the game's bags are open under the Market they are aimed
-- at the bags' own close button (AP.AimBags)
AP.SECURE = { PADDUP = true, PADDDOWN = true, PADDLEFT = true, PADDRIGHT = true }
AP.TRIGGERS = { PADLTRIGGER = true, PADRTRIGGER = true }
AP.POPUPS = { "StaticPopup1", "StaticPopup2", "DropDownList1", "GameMenuFrame" }

local function Now() return GetTime and GetTime() or 0 end

-- What has the pad instead of the Market (its name), or nil
function AP.Busy()
    if ns.Dialog and ns.Dialog.visible then return "a question of ours" end
    local Menu = rawget(_G, "Menu")
    if type(Menu) == "table" and type(Menu.GetManager) == "function" then
        local ok, man = pcall(Menu.GetManager)
        if ok and type(man) == "table" and type(man.IsAnyMenuOpen) == "function" then
            local okA, any = pcall(man.IsAnyMenuOpen, man)
            if okA and any == true then return "a menu of the game's" end
        end
    end
    for _, name in ipairs(AP.POPUPS) do
        local f = rawget(_G, name)
        if type(f) == "table" and f.IsShown and f:IsShown() then return name end
    end
    return nil
end

-- A watched button's binding told (a click: a real press)
function AP:Key(key, how)
    local press = AP.press
    if press.bagsPad then                                   -- (the bags had the pad as it went down: their press)
        press.pending[key] = nil
        return
    end
    if press.pending[key] then press.pending[key] = nil                     -- the press the watch saw: the binding's
    elseif press.claimed[key] then AP.heard.again = AP.heard.again + 1; return
    elseif press.acted[key] and Now() - press.acted[key] < AP.ECHO then AP.heard.again = AP.heard.again + 1; return
    end
    if ns.KeyHeld(key) then press.claimed[key] = true end                  -- (let go of: the watch clears it)
    AP.heard[how] = (AP.heard[how] or 0) + 1
    -- (a question of ours is up and the cursor's press landed on our button behind it: it is the question's A)
    if how == "cursor" and ns.Dialog and ns.Dialog.visible then ns.Dialog.Click(1); return end
    self:Pad(key)
end

function AP.WatchKeys()
    local press, before = AP.press, AP.press.busy          -- (what was up the frame before)
    local any = false
    for _, key in ipairs(AP.WATCH) do
        local down = ns.KeyHeld(key)
        any = any or down
        if down and key == "PAD1" then press.lastA = Now() end
        if down and not press.held[key] and not press.claimed[key] then
            local now = AP.Busy()
            ns.Note("market: %s seen held (before: %s, now: %s, bound: %s, the bags had the pad: %s)", key,
                tostring(before or "nothing"), tostring(now or "nothing"), tostring(AP.keys and AP.keys.on or false),
                tostring(press.bagsPad or false))
            if before or not (AP.keys and AP.keys.on) then AP.heard.left = AP.heard.left + 1
            elseif press.bagsPad then AP.heard.bags = AP.heard.bags + 1       -- the bags' press, not ours as well
            else press.pending[key] = { up = nil } end                       -- the binding's, if it tells it
        end
        local wait = press.pending[key]
        if not down then
            press.claimed[key] = nil
            if wait and not wait.up then wait.up = Now() end
        end
        if wait and wait.up and Now() - wait.up >= AP.ECHO then            -- never told: the game had it
            press.pending[key], press.acted[key] = nil, Now()
            ns.Note("market: %s heard only held", key)
            AP.heard.held = AP.heard.held + 1
            AP:Pad(key)
        end
        press.held[key] = down
    end
    press.busy = AP.Busy()
    -- whose the pad was before a press: judged only while no button is held, since the press itself may move it
    -- (B closes the bags; a trigger hands the pad to the game's next window)
    for key in pairs(AP.TRIGGERS) do any = any or ns.KeyHeld(key) end
    if not any then press.bagsPad = (AP.BagsOpen() and AP.BagsHavePad()) and true or false end
end

-- The game opens your bags with the auction house, and the Market lists your bags itself (the user: "we don't need
-- the bag to open"). The Market never shuts them itself. It used to (CloseAllBags), and that ran the game's own
-- closing of a window inside the Market's code, the gamepad bar's check of whose buttons are live with it, in the
-- Market's name: 2026-12-06, after a cancel, the game then refused its own SetPreferredGamepadInteractTarget as
-- the house closed, and the bar's state was found written by ControllerCam_HUD_Market. Only the game opens and
-- shuts its windows (see the Dialog in Core.lua).
-- Left open they are in the way twice over (2026-12-08, the user, from a screenshot: the bags lay over the trade
-- sheet; Y opened the bags' own menu, A used what the game's cursor was on in them, and B closed them and, a
-- moment later, left the Market). The Gamepad UI steers one of its windows at a time and hands the pad from one
-- to the next on the triggers (GamepadMode.FrameControlsManager, read here and never called). While the bags have
-- it, the face buttons are theirs before any binding of ours; the d-pad still reaches us. So:
--   * a press made while the bags had the pad is the bags' and nothing of the Market's (AP.press.bagsPad, judged
--     while no button is held: the press itself may move the pad). A trigger then is the game handing the pad
--     back, not a page of ours.
--   * the d-pad's buttons are secure ones, aimed at the bags' own close button while the bags are open under the
--     Market (AP.AimBags): the first press of the d-pad clicks it in the game's own code, on your press, as the
--     game's cursor would, and the Market is told after. Switch: ahBagsAway.
--   * the Broker's line says so while they are open (AP.BagsSay).
-- Not yet seen in the game.
AP.BAGS = { "ContainerFrameCombinedBags", "ContainerFrame1", "ContainerFrame2", "ContainerFrame3", "ContainerFrame4",
            "ContainerFrame5", "ContainerFrame6" }
local function Shown(f) return type(f) == "table" and f.IsShown and f:IsShown() and true or false end

-- The first of the game's bag windows that is open, or false
function AP.BagsOpen()
    for _, name in ipairs(AP.BAGS) do
        local f = rawget(_G, name)
        if Shown(f) then return f end
    end
    return false
end

-- A frame of the game's that is a bag window or inside one
local function InBags(f)
    for _ = 1, 10 do
        if type(f) ~= "table" then return false end
        for _, name in ipairs(AP.BAGS) do
            if rawequal(f, rawget(_G, name)) then return true end
        end
        local ok, up = pcall(function() return f:GetParent() end)
        f = ok and up or nil
    end
    return false
end

-- Whether the game's pad is on its bags: true or false where the Gamepad UI says which window it steers (or its
-- cursor says which button it is on), nil where neither can be read
function AP.BagsHavePad()
    local mode = rawget(_G, "GamepadMode")
    local m = type(mode) == "table" and rawget(mode, "FrameControlsManager")
    if type(m) == "table" then
        local f = rawget(m, "focusedFrame")
        if ns.IsSecret(f) then return nil end
        if rawget(m, "isUIFocused") == false then return false end
        return InBags(f)
    end
    local nav = rawget(_G, "SmartNavigation")
    if type(nav) == "table" and type(nav.GetCurrentButton) == "function" then
        if type(nav.IsCursorHidden) == "function" then
            local okH, hidden = pcall(nav.IsCursorHidden, nav)
            if okH and not ns.IsSecret(hidden) and hidden then return false end
        end
        local ok, b = pcall(nav.GetCurrentButton, nav)
        if ok and type(b) == "table" then return InBags(b) end
        return false
    end
    return nil
end

-- A bag window's own close button, or nil
function AP.CloseOf(bags)
    local close = rawget(bags, "CloseButton")
    if type(close) ~= "table" then close = rawget(_G, tostring(bags.GetName and bags:GetName() or "") .. "CloseButton") end
    if type(close) ~= "table" or type(close.Click) ~= "function" then return nil end
    return close
end

-- The d-pad aimed at the bags' own close button while they are open under the Market over the house, and at
-- nothing otherwise. Attributes change out of combat only; in a fight the keys are unbound anyway.
function AP.AimBags()
    local open = AP.BagsOpen()
    local close = nil
    local house = HouseFrame()
    if open and ns.db.ahBagsAway and view and view:IsShown() and Shown(house) then close = AP.CloseOf(open) end
    if close ~= AP.bagsAim and AP.keys and not InCombatLockdown() then
        local any = false
        for key in pairs(AP.SECURE) do
            local b = AP.keys.secure and AP.keys.secure[key] and AP.keys.buttons[key]
            if b then
                b:SetAttribute("type", close and "click" or nil)
                b:SetAttribute("clickbutton", close)
                any = true
            end
        end
        AP.bagsAim = any and close or nil
        if any then ns.Note("market: the d-pad is aimed at %s", close and "the bags' close button" or "nothing") end
    end
    if not open and AP.bagsPutAt then                        -- (they went on a press of the d-pad)
        if Now() - AP.bagsPutAt < 1 then
            AP.bagsPut = (AP.bagsPut or 0) + 1
            ns.Note("market: the d-pad put the game's bags away")
        end
        AP.bagsPutAt = nil
    end
    local state = open and not Mouse() and ((AP.BagsHavePad() and "pad") or "open") or nil
    if state ~= AP.bagsState then                            -- (the Broker's line says it)
        AP.bagsState = state
        if view and view:IsShown() then AP:Refresh() end
    end
end

---------------------------------------------------------------------------
-- A, over the auction house
---------------------------------------------------------------------------
-- The gamepad UI's cursor presses A on whatever button it is on, before any binding of ours hears it. Left alone it
-- sat on the house's own buttons under the Market (2026-12-09, the user: "Pressing A with the exchange open just
-- closes the exchange. Pressing A with the bag open does nothing"; the screenshot shows the cursor at the house's
-- top corner, under the Market). So while the Market is up over the house the cursor is kept on our own button that
-- says A, with the game's call made for addons (SmartNavigation:SetTargetButtonForFrame, as the Sets tab, the
-- quest window and the dungeon map do): the game presses it for you, and that click is the Market's A. While the
-- bags have the pad it goes on their own close button instead, so A puts them away. Nothing of the game's is
-- written to or pressed by us. Not in a fight; not while a menu or pop-up of the game's is up.
AP.AIM_EVERY = 0.2

-- Whether a click on a button of ours is the game's cursor pressing it for the pad: A is down, or only just was
function AP.PadClick()
    if ns.KeyHeld("PAD1") then return true end
    return AP.press.lastA ~= nil and Now() - AP.press.lastA < AP.ECHO
end

-- The button of ours that says A on what the Market shows now, or nil
function AP.AButton()
    if not view then return nil end
    if AP.sheet and AP.mode ~= "exchange" then return view.salePost end
    for _, c in ipairs(view.chips or {}) do
        if c.key == "PAD1" and c:IsShown() then return c end
    end
    return nil
end

function AP.Aim()
    local nav = rawget(_G, "SmartNavigation")
    if type(nav) ~= "table" or type(nav.SetTargetButtonForFrame) ~= "function"
            or type(nav.GetCurrentButton) ~= "function" then return end
    local house = HouseFrame()
    if InCombatLockdown() or not ns.IsGamepadUI() or ns.KeyHeld("PAD1")      -- (never under a press)
            or not (view and view:IsShown() and Shown(house)) then return end
    local window, button
    local bags = AP.BagsOpen()
    if bags and AP.BagsHavePad() then
        if not ns.db.ahBagsAway then return end
        window, button = bags, AP.CloseOf(bags)
    else
        local busy = AP.Busy()
        if busy and busy ~= "a question of ours" then return end             -- (the cursor is the menu's)
        window, button = house, AP.AButton()
    end
    if not button then return end
    local ok, at = pcall(nav.GetCurrentButton, nav)
    if ok and rawequal(at, button) then return end
    if AP.aimedAt and Now() - AP.aimedAt < AP.AIM_EVERY then return end
    AP.aimedAt = Now()
    if pcall(nav.SetTargetButtonForFrame, nav, window, button) then
        AP.aims = (AP.aims or 0) + 1
        if button ~= AP.aimedOn then
            AP.aimedOn = button
            ns.Note("market: the game's cursor sent to %s", window == house and "our A button" or "the bags' close button")
        end
    end
end

-- Over the game's bags, which the gamepad UI opens with the house and draws over anything lower; under a pop-up of
-- the game's while one is up, so it can still be read. Our own questions stay above (Core.lua).
AP.LAYER, AP.UNDER_POPUP = "FULLSCREEN", "HIGH"
function AP.SetLayer()
    if not view then return end
    local busy, layer = AP.Busy(), AP.LAYER
    for _, name in ipairs(AP.POPUPS) do
        if busy == name then layer = AP.UNDER_POPUP end
    end
    if layer == AP.layer then return end
    AP.layer = layer
    view:SetFrameStrata(layer)
    if pane then pane:SetFrameStrata(layer) end
end

-- What the Broker says of the bags while they are open under the Market, or nil
function AP.BagsSay()
    if not AP.bagsState then return nil end
    if AP.bagsAim then
        if AP.bagsState == "pad" then
            return L["The controller is on your bags. Press the d-pad to put them away and use the Market again."]
        end
        return L["Your bags are open behind the Market. Press the d-pad to put them away."]
    end
    if AP.bagsState == "pad" then
        return L["The controller is on your bags. Press B to close them and use the Market again."]
    end
    return nil
end

function AP.BagsAway(first)
    AP.AimBags()
    if first then AP.bagsUntil = Now() + 1 end
    if not AP.bagsUntil then return end
    if Now() > AP.bagsUntil then AP.bagsUntil = nil; return end
    if AP.BagsOpen() then
        AP.bagsUntil = nil                                   -- (once a visit)
        AP.bagsUnder = (AP.bagsUnder or 0) + 1
        ns.Note("market: the game's bags are open under it (left to the game)")
    end
end

-- The post sheet (2026-12-06, the user: "it also isn't immediately obvious I have selected something to sell. I think
-- it would be good to have a selling interface"; LB and RB were shown along the bottom and the bags covered the
-- pane's figures): a step of its own in the list's place, under the header and clear of the pane, where the game's
-- bags open. The item at its top, every control of it on it, each with its button; what it costs and brings beside
-- them, and why the price; A to post and B to leave it along its foot. Nothing is posted until A.
function AP.BuildSale()
    local sale = CreateFrame("Frame", nil, view)
    sale.back = sale:CreateTexture(nil, "BACKGROUND")
    sale.back:SetAllPoints(sale)
    sale.back:SetColorTexture(0.015, 0.025, 0.02, 0.94)
    Edge(sale)
    sale.icon = sale:CreateTexture(nil, "ARTWORK")
    sale.icon:SetPoint("TOPLEFT", sale, "TOPLEFT", 14, -14)
    sale.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    sale.kicker = ns.FontString(sale, 11, "LEFT")
    sale.kicker:SetTextColor(BRASS[1], BRASS[2], BRASS[3])
    OneLine(sale.kicker)
    sale.name = ns.FontString(sale, 16, "LEFT")
    OneLine(sale.name)
    sale.facts = ns.Block(sale, { size = 11 })
    sale.why = ns.FontString(sale, 11, "LEFT")
    sale.why:SetTextColor(unpack(C.text))
    if sale.why.SetJustifyV then sale.why:SetJustifyV("TOP") end
    sale.note = ns.FontString(sale, 10, "LEFT")
    sale.note:SetTextColor(unpack(C.muted))
    OneLine(sale.note)
    sale:Hide()
    view.sale = sale
    return sale
end

-- The list, inside the auction house
local function BuildView()
    view = CreateFrame("Frame", "ControllerCamHUD_MarketView", UIParent)
    view:SetFrameStrata("DIALOG")
    view:EnableMouse(true)
    Felt(view, 1)
    view.portrait = BuildPortrait(view)
    view.title = ns.FontString(view, 16, "LEFT")
    view.title:SetPoint("TOPLEFT", view, "TOPLEFT", 64, -10)
    view.title:SetText(L["The Broker"])
    view.title:SetTextColor(1, 0.82, 0.32)
    view.motto = ns.FontString(view, 11, "LEFT")
    view.motto:SetPoint("LEFT", view.title, "RIGHT", 8, -1)
    OneLine(view.motto)
    view.motto:SetTextColor(BRASS[1], BRASS[2], BRASS[3])
    view.motto:SetText(L["Market"] .. "  -  " .. L["every coin counted, friend"])
    view.mottoWide = view.motto.GetStringWidth and tonumber(view.motto:GetStringWidth()) or nil
    view.status = ns.FontString(view, 11, "LEFT")
    view.status:SetPoint("TOPLEFT", view.title, "BOTTOMLEFT", 0, -3)
    view.status:SetTextColor(unpack(C.text))                 -- the Broker talking
    OneLine(view.status)
    view.order = ns.FontString(view, 10, "LEFT")              -- how fresh his prices are
    view.order:SetPoint("TOPLEFT", view.status, "BOTTOMLEFT", 0, -2)
    view.order:SetTextColor(BRASS[1], BRASS[2], BRASS[3])
    OneLine(view.order)
    view.keptNote = ns.FontString(view, 10, "LEFT")           -- what is left out of the list, on a line of its own
    view.keptNote:SetPoint("TOPLEFT", view.order, "BOTTOMLEFT", 0, -2)
    view.keptNote:SetTextColor(unpack(C.muted))
    OneLine(view.keptNote)
    view.tabs = ns.FontString(view, 12, "RIGHT")              -- the pages, the one shown in gold
    view.tabs:SetPoint("TOPRIGHT", view, "TOPRIGHT", -(SIDE + 4), -12)
    OneLine(view.tabs)
    view.tabMeasure = ns.FontString(view, 12, "LEFT")          -- never seen: measures a page's name
    view.tabMeasure:SetPoint("TOPLEFT", view, "TOPLEFT", 0, 0)
    view.tabMeasure:SetAlpha(0)
    view.pageText = ns.FontString(view, 11, "RIGHT")
    view.pageText:SetPoint("TOPRIGHT", view.tabs, "BOTTOMRIGHT", -18, -4)
    view.pageText:SetTextColor(unpack(C.muted))
    -- the page before and the page after, on each side of the page's number: clicked (the wheel goes a line at a
    -- time; with a controller the cursor turns the page as it goes past the last line)
    for _, way in ipairs({ { "pageBack", -1, "<", "RIGHT", "LEFT", -2 }, { "pageOn", 1, ">", "LEFT", "RIGHT", 2 } }) do
        local b = CreateFrame("Button", nil, view)
        b:SetSize(16, 16)
        b:SetPoint(way[4], view.pageText, way[5], way[6], 0)
        b.back = b:CreateTexture(nil, "BACKGROUND")
        b.back:SetAllPoints(b)
        b.back:SetColorTexture(1, 0.82, 0.3, 0.16)
        b.back:Hide()
        b.text = ns.FontString(b, 12, "CENTER")
        b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
        b.text:SetText(way[3])
        b:SetScript("OnClick", ns.Protect(function() AP:TurnPage(way[2]) end))
        b:SetScript("OnEnter", ns.Protect(function(self) self.back:Show() end))
        b:SetScript("OnLeave", ns.Protect(function(self) self.back:Hide() end))
        b:Hide()
        view[way[1]] = b
    end

    for i = 1, MAX_ROWS do
        local r = CreateFrame("Button", nil, view)
        r:SetHeight(ROW - 2)
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints(r)
        r.hl:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.14)
        r.hl:Hide()
        r.mark = r:CreateTexture(nil, "ARTWORK")                -- worth selling here: a green bar down its left
        r.mark:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
        r.mark:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
        r.mark:SetWidth(3)
        r.mark:SetColorTexture(0.44, 0.88, 0.42, 0.95)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(32, 32)
        r.icon:SetPoint("LEFT", r, "LEFT", 8, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = ns.FontString(r, 12, "LEFT")                 -- (its place and the row's height: Layout)
        OneLine(r.name)
        r.why = ns.FontString(r, 10, "LEFT")
        r.why:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -70, 3)   -- (on the bottom line: "RIGHT" pulled it to the middle)
        if r.why.SetWordWrap then r.why:SetWordWrap(false) end
        r.price = ns.FontString(r, 12, "RIGHT")
        r.price:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -3)
        r.trend = ns.FontString(r, 10, "RIGHT")
        r.trend:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -8, 3)
        -- point at a row to choose it (the pane follows); press it to post it
        -- (with a mouse, passing over only lights it: on the way to a button nothing else is chosen)
        r:SetScript("OnEnter", ns.Protect(function(self)
            if not self.at then return end
            if Mouse() then self.hl:Show() else AP:Choose(self.at) end
        end))
        r:SetScript("OnLeave", ns.Protect(function(self)
            if Mouse() and self.at ~= AP.index then self.hl:Hide() end
        end))
        r:SetScript("OnClick", ns.Protect(function(self)
            if not self.at then return end
            if AP.index ~= self.at then AP:Choose(self.at)
            elseif AP.mode == "exchange" then AP:Pad("PAD1")       -- (the Exchange: as A, trade it or play it)
            elseif AP.mode == "mine" then AP:AskCancel()           -- (your auctions: it asks first)
            elseif AP.mode == "buy" then AP:Pad("PAD1")             -- (to buy: it asks first)
            elseif AP.sheet then AP:Post()                         -- (the post sheet open: it posts)
            else AP:Sheet() end
        end))
        AP.rows[i] = r
    end

    view.bar = CreateFrame("Frame", nil, view)
    view.post = Chip(view.bar, "PAD1", function() AP:Pad("PAD1") end)   -- (opens the post sheet; in it, posts)
    local sale = AP.BuildSale()                                -- the post sheet: in the list's place, its own controls
    view.price = Chip(sale, "PADDRIGHT", function() AP:Price(1) end)      -- the price, a little
    view.price.glyph = "<>"
    view.priceBig = Chip(sale, "PADRSHOULDER", function() AP:Price(1, true) end)       -- and a lot
    view.priceBig.pair = { "PADLSHOULDER", "PADRSHOULDER" }
    view.sheetAmount = Chip(sale, "PADDUP", function() AP:Amounts(1) end)
    view.sheetAmount.glyph = "^v"                             -- the d-pad, up and down
    view.advised = Chip(sale, "PAD3", function() AP:Advised() end)
    view.saleDuration = Chip(sale, "PAD4", function() AP:Duration() end)
    view.salePost = Chip(sale, "PAD1", function() AP:Post() end)
    view.saleCancel = Chip(sale, "PAD2", function() AP:CloseSheet() end)
    -- (a right-click: the other way, as the d-pad's left and down and LB)
    for _, pair in ipairs({ { view.price, function(up) AP:Price(up and 1 or -1) end },
                            { view.priceBig, function(up) AP:Price(up and 1 or -1, true) end },
                            { view.sheetAmount, function(up) AP:Amounts(up and 1 or -1) end } }) do
        local b, act = pair[1], pair[2]
        if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
        b:SetScript("OnClick", ns.Protect(function(self, button) if self.on then act(button ~= "RightButton") end end))
    end
    Stepper(view.price, function(way) AP:Price(way) end)
    Stepper(view.priceBig, function(way) AP:Price(way, true) end)
    Stepper(view.sheetAmount, function(way) AP:Amounts(way) end)
    sale.chips = { view.price, view.priceBig, view.sheetAmount, view.saleDuration, view.advised, view.salePost,
                   view.saleCancel }
    view.strategy = Chip(view.bar, "PAD3", function() AP:Strategy() end)
    view.duration = Chip(view.bar, "PAD4", function() AP:Duration() end)
    view.scan = Chip(view.bar, "PADLSHOULDER", function() ns.Market:Scan() end)
    view.kept = Chip(view.bar, "PADRSHOULDER", function() AP:ShowKept() end)
    view.mark = Chip(view.bar, "PADRSTICK", function() AP:Mark() end)
    view.chartKind = Chip(view.bar, nil, function() AP:ChartKind() end)   -- (the mouse only; and in the options)
    view.pages = Chip(view.bar, "PADRTRIGGER", function() AP:Page(1) end)
    view.pages.pair = { "PADLTRIGGER", "PADRTRIGGER" }        -- (left: the page before)
    view.cancel = Chip(view.bar, "PAD1", function() AP:AskCancel() end)
    view.reread = Chip(view.bar, "PAD3", function() AP:Reread() end)
    view.leave = Chip(view.bar, "PAD2", function() AP:Pad("PAD2") end)  -- (on the Buy page: one step back)
    local Shop = ns.AuctionShop
    view.open = Chip(view.bar, "PAD1", function() AP:Pad("PAD1") end)
    view.buyAmount = Chip(view.bar, "PADDRIGHT", function() AP:Pad("PADDRIGHT") end)
    view.buyAmount.glyph = "<>"
    view.bid = Chip(view.bar, "PAD3", function() AP:Pad("PAD3") end)
    view.find = Chip(view.bar, "PAD4", function() AP:Pad("PAD4") end)
    view.fav = Chip(view.bar, "PADRSHOULDER", function() AP:Pad("PADRSHOULDER") end)   -- a favourite, or not
    view.xBuy = Chip(view.bar, "PAD1", function() AP:Pad("PAD1") end)       -- the Exchange: buy a share,
    view.xSell = Chip(view.bar, "PAD3", function() AP:Pad("PAD3") end)      -- a lesson's level: ring its bell,
    view.xBook = Chip(view.bar, "PAD4", function() AP:Pad("PAD4") end)      -- the lessons, or the houses again
    view.xAmount = Chip(view.bar, "PADDRIGHT", function() AP:Pad("PADDRIGHT") end)   -- the trade sheet: how many,
    view.xAmount.glyph = "<>"                                 -- (a right-click: one fewer, as the d-pad's left)
    if view.xAmount.RegisterForClicks then view.xAmount:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    view.xAmount:SetScript("OnClick", ns.Protect(function(self, button)
        if self.on then AP:Pad(button == "RightButton" and "PADDLEFT" or "PADDRIGHT") end
    end))
    view.xKind = Chip(view.bar, "PAD4", function() AP:Pad("PAD4") end)      -- and which kind of trade
    view.amount = Chip(view.bar, "PADDRIGHT", function() AP:Amounts(1) end)   -- (d-pad left: one fewer)
    view.amount.glyph = "<>"                                  -- the d-pad, left and right, on every controller
    Stepper(view.amount, function(way) AP:Amounts(way) end)
    for _, b in ipairs({ view.buyAmount, view.xAmount }) do
        Stepper(b, function(way) AP:Pad(way < 0 and "PADDLEFT" or "PADDRIGHT") end)
    end
    -- each page's actions, in their order along the bottom
    AP.CHIPS = {
        sell = { view.post, view.amount, view.strategy, view.duration, view.scan, view.kept, view.mark,
                 view.chartKind, view.pages, view.leave },
        mine = { view.cancel, view.reread, view.pages, view.leave },
        buy = { view.open, view.buyAmount, view.bid, view.find, view.fav, view.pages, view.leave },
        sheet = {},                                           -- (the sheet's own, on it: AP.DrawSale)
        book = { view.post, view.pages, view.leave },
        exchange = { view.xBuy, view.xBook, view.scan, view.pages, view.leave },
        xsheet = { view.xBuy, view.xAmount, view.xKind, view.leave },
        xbook = { view.xBuy, view.xBook, view.pages, view.leave },       -- the lessons: play one
        xlevel = { view.xBuy, view.xSell, view.xBook, view.leave },      -- a lesson played: trade, the bell, back
    }
    view.allChips = { view.post, view.amount, view.strategy, view.duration, view.scan, view.kept, view.mark,
                      view.chartKind, view.pages, view.cancel, view.reread, view.leave, view.open, view.buyAmount,
                      view.bid, view.find, view.xBuy,
                      view.xSell, view.xBook, view.xAmount, view.xKind, view.fav }
    view.chips = AP.CHIPS.sell
    -- the tape, over the actions: what it shows at its left, the prices running by beside it
    view.tapeLabel = ns.FontString(view, 10, "LEFT")
    view.tapeLabel:SetTextColor(BRASS[1], BRASS[2], BRASS[3])
    view.tapeLabel:SetText(L["Since your last visit"])
    OneLine(view.tapeLabel)
    view.tape = CreateFrame("Frame", nil, view)
    view.tape:SetHeight(TAPE_H)
    if view.tape.SetClipsChildren and pcall(view.tape.SetClipsChildren, view.tape, true) then view.tape.clips = true end
    view.tape.text = ns.FontString(view.tape, 11, "LEFT")
    view.tape.text:SetPoint("LEFT", view.tape, "LEFT", 0, 0)
    view.tape.text:SetTextColor(unpack(C.text))
    OneLine(view.tape.text)
    view.tape.one = ns.FontString(view.tape, 11, "LEFT")       -- never seen: measures one round of the tape
    view.tape.one:SetPoint("LEFT", view.tape, "LEFT", 0, 0)
    view.tape.one:SetAlpha(0)
    OneLine(view.tape.one)
    view.tapeLabel:Hide(); view.tape:Hide()
    view.empty = ns.FontString(view, 12, "CENTER")
    view.empty:SetPoint("CENTER", view, "CENTER", 0, 10)
    view.empty:SetTextColor(unpack(C.muted))
    view.empty:SetText(L["Nothing in your bags can be sold here."])
    view.empty:Hide()
    if Shop then                                             -- the Buy page's search box, on the note's line
        view.searchAt = CreateFrame("Frame", nil, view)
        view.searchAt:SetSize(1, 1)
        view.searchAt:SetPoint("TOPLEFT", view.order, "BOTTOMLEFT", 0, -3)
        Shop.Build(view, view.searchAt)
    end

    -- the controller: its buttons are bound to the Market while it is up (ns.PadKeys); the rest stay the game's
    AP.keys = ns.PadKeys("Market", AP.KEYS, function(key)
        if AP.TRIGGERS[key] and AP.press.bagsPad then       -- (the game handing the pad back from the bags)
            AP.heard.bags = AP.heard.bags + 1
            ns.Note("market: %s left to the game (the bags had the pad)", key)
            return
        end
        if AP.SECURE[key] and AP.bagsAim then AP.bagsPutAt = Now() end   -- (this press clicked the bags' close)
        if AP.WATCHED[key] then AP:Key(key, "binding") else AP:Pad(key) end
    end, function() AP:HideView() end, AP.SECURE)
    if view.EnableMouseWheel then view:EnableMouseWheel(true) end   -- the wheel goes down the list
    view:SetScript("OnMouseWheel", ns.Protect(function(_, delta)
        if AP.xsheet then AP:Pad(delta > 0 and "PADDRIGHT" or "PADDLEFT")   -- (the trade sheet: how many)
        elseif not AP.sheet then AP:Choose((AP.index or 1) - delta) end
    end))
    view:SetScript("OnUpdate", ns.Protect(function() AP.WatchKeys(); AP.BagsAway(); AP.SetLayer(); AP.Aim() end))
    view:SetScript("OnHide", ns.Protect(function()
        AP.keys:Set(false)
        AP.Tip(nil)                                          -- (its tooltip goes with it)
    end))
    view:Hide()
    AP.view = view
end

-- The pane beside the house: the chosen item's prices. It only shows; nothing in it takes a press.
local function BuildPane()
    pane = CreateFrame("Frame", "ControllerCamHUD_MarketPane", view or UIParent)   -- (in the Market, over it)
    pane:SetSize(PANE_W, PANE_H)
    pane:SetFrameStrata(AP.layer or AP.LAYER)
    pane:EnableMouse(false)
    Felt(pane, 1)
    pane.icon = pane:CreateTexture(nil, "ARTWORK")
    pane.icon:SetSize(30, 30)
    pane.icon:SetPoint("TOPLEFT", pane, "TOPLEFT", 12, -12)
    pane.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    pane.title = ns.FontString(pane, 14, "LEFT")
    pane.title:SetPoint("TOPLEFT", pane.icon, "TOPRIGHT", 8, -1)
    pane.title:SetWidth(PANE_W - 62)
    if pane.title.SetWordWrap then pane.title:SetWordWrap(false) end
    pane.best = ns.FontString(pane, 11, "LEFT")               -- under the name, two lines at most
    pane.best:SetPoint("TOPLEFT", pane.title, "BOTTOMLEFT", 0, -2)
    pane.best:SetWidth(PANE_W - 62)
    pane.best:SetJustifyH("LEFT")
    local cw, ch = PANE_W - 24, 96
    pane.chart = CreateFrame("Frame", nil, pane)
    pane.chart:SetSize(cw, ch)
    pane.chart.back = pane.chart:CreateTexture(nil, "BACKGROUND")
    pane.chart.back:SetAllPoints(pane.chart)
    pane.chart.back:SetColorTexture(1, 1, 1, 0.03)
    pane.chart.height = ch - 4
    pane.chart.bars = {}
    for i = 1, 30 do
        local b = pane.chart:CreateTexture(nil, "ARTWORK")
        b:SetWidth(cw / 30 - 2)
        b:SetPoint("BOTTOMLEFT", pane.chart, "BOTTOMLEFT", (i - 1) * (cw / 30) + 1, 0)
        b:Hide()
        pane.chart.bars[i] = b
    end
    pane.chart.usual = pane.chart:CreateTexture(nil, "OVERLAY")
    pane.chart.usual:SetHeight(1)
    pane.chart.usual:SetColorTexture(0.55, 0.85, 1, 0.8)
    pane.chart.usual:Hide()
    -- what a vendor pays: an amber line across, named at its left, so you see how near the market is to it
    pane.chart.vendor = pane.chart:CreateTexture(nil, "OVERLAY")
    pane.chart.vendor:SetHeight(1)
    pane.chart.vendor:SetColorTexture(0.98, 0.62, 0.22, 0.9)
    pane.chart.vendor:Hide()
    pane.chart.vendorTag = ns.FontString(pane.chart, 9, "LEFT")
    pane.chart.vendorTag:SetTextColor(0.98, 0.62, 0.22)
    OneLine(pane.chart.vendorTag)
    pane.chart.vendorTag:Hide()
    pane.chart.empty = ns.FontString(pane.chart, 10, "CENTER")
    pane.chart.empty:SetPoint("TOP", pane.chart, "TOP", 0, -4)
    pane.chart.empty:SetWidth(cw - 20)
    pane.chart.empty:SetTextColor(unpack(C.muted))
    -- the prices down its right side: the highest and lowest it shows, each on a faint line of its own, and
    -- the last price at its own height, in the colour of its last move
    pane.chart.grid = {}
    for i, name in ipairs({ "hi", "lo" }) do
        local g = pane.chart:CreateTexture(nil, "BORDER")
        g:SetHeight(1)
        g:SetColorTexture(1, 1, 1, 0.09)
        g:Hide()
        pane.chart.grid[i] = g
        local fs = ns.FontString(pane.chart, 9, "RIGHT")
        fs:SetTextColor(unpack(C.muted))
        OneLine(fs)
        fs:Hide()
        pane.chart[name] = fs
    end
    pane.chart.tag = ns.FontString(pane.chart, 10, "RIGHT")
    OneLine(pane.chart.tag)
    pane.chart.tag:Hide()
    pane.caption = ns.FontString(pane, 10, "LEFT")            -- what the chart shows
    pane.caption:SetPoint("TOPLEFT", pane.chart, "BOTTOMLEFT", 0, -3)
    pane.caption:SetWidth(cw)
    pane.caption:SetTextColor(unpack(C.muted))
    OneLine(pane.caption)
    pane.facts = ns.FontString(pane, 11, "LEFT")
    pane.facts:SetPoint("TOPLEFT", pane.caption, "BOTTOMLEFT", 0, -6)
    pane.facts:SetWidth(cw)
    pane.facts:SetJustifyH("LEFT")
    pane.table = ns.Block(pane, { size = 11 })               -- an auction's or a bid's facts, a row each
    pane.table:SetPoint("TOPLEFT", pane.facts, "BOTTOMLEFT", 0, -8)
    pane.table:Hide()
    pane.why = ns.FontString(pane, 11, "LEFT")
    pane.why:SetPoint("TOPLEFT", pane.facts, "BOTTOMLEFT", 0, -8)
    pane.why:SetWidth(cw)
    pane.why:SetJustifyH("LEFT")
    pane.why:SetTextColor(unpack(C.text))
    pane:Hide()
    AP.panel = pane
end

-- Our tab on the house, after its own
local function LastTab(house)
    local tabs = rawget(house, "Tabs")
    if type(tabs) == "table" and type(tabs[#tabs]) == "table" then return tabs[#tabs] end
    local name, last = house.GetName and house:GetName() or nil, nil
    for i = 1, 10 do
        local t = name and _G[name .. "Tab" .. i]
        if type(t) == "table" and t.IsShown and t:IsShown() then last = t end
    end
    return last
end

local function BuildTab(house)
    local tab = CreateFrame("Button", "ControllerCamHUD_MarketTab", house)
    tab:SetSize(96, 28)
    tab.back = tab:CreateTexture(nil, "BACKGROUND")
    tab.back:SetAllPoints(tab)
    tab.back:SetColorTexture(FELT[1], FELT[2], FELT[3], 0.94)
    tab.edge = tab:CreateTexture(nil, "BORDER")
    tab.edge:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", 0, 0)
    tab.edge:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", 0, 0)
    tab.edge:SetHeight(2)
    tab.label = ns.FontString(tab, 12, "CENTER")
    tab.label:SetPoint("CENTER", tab, "CENTER", 0, 0)
    tab:SetScript("OnClick", ns.Protect(function() AP:Toggle() end))
    local last = LastTab(house)
    if last then
        tab:SetPoint("LEFT", last, "RIGHT", 6, 0)
        -- the house's own tabs put the house back in front
        local name = house.GetName and house:GetName()
        local seen = {}
        for _, t in ipairs(type(rawget(house, "Tabs")) == "table" and house.Tabs or {}) do seen[#seen + 1] = t end
        for i = 1, 10 do seen[#seen + 1] = name and _G[name .. "Tab" .. i] or nil end
        for _, t in ipairs(seen) do
            if type(t) == "table" and t.HookScript then pcall(t.HookScript, t, "OnClick", ns.Protect(function() AP:HideView() end)) end
        end
    else
        tab:SetPoint("TOPLEFT", house, "BOTTOMLEFT", 16, 0)
    end
    AP.tab, AP.tabHouse = tab, house
    return tab
end

local function TabLook()
    local tab = AP.tab
    if not tab then return end
    local on = view and view:IsShown()
    tab.label:SetText(L["Market"])
    if on then
        tab.label:SetTextColor(1, 0.86, 0.4)
        tab.edge:SetColorTexture(1, 0.82, 0.3, 0.95)
    else
        tab.label:SetTextColor(unpack(C.text))
        tab.edge:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.45)
    end
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
-- The price chart, one of two (switched with ahCandles, R3 on the Market):
--   a line: the day's lowest price over the last 30 days, each day joined to the next, green where it went up,
--   red where it went down; today's point in gold, the usual price as a pale level line across.
--   candles: a candle for each of the last 14 days you read prices on, side by side, the last at the right: a
--   thin wick from the day's lowest to its highest read, a body from where it opened to where it closed, green
--   when it closed higher, red lower. A day read once opens where the day before closed (Market.Candles).
-- Both fill the chart with the prices they show (not from nothing up), with the highest, the lowest and the
-- last price down the right side. With one day of prices so far it says so.
local function Way(from, to)
    if to > from then return "up", UP elseif to < from then return "down", DOWN end
    return "flat", FLAT
end

local function LinePiece(chart, i)
    chart.lines = chart.lines or {}
    local l = chart.lines[i]
    if l == nil then
        local ok, x = pcall(chart.CreateLine, chart, nil, "ARTWORK")
        l = (ok and type(x) == "table" and x ~= chart and x.SetStartPoint) and x or false
        if l then l:SetThickness(2) end
        chart.lines[i] = l
    end
    return l or nil
end

local function Dot(chart, i)
    chart.dots = chart.dots or {}
    local d = chart.dots[i]
    if not d then
        d = chart:CreateTexture(nil, "OVERLAY")
        d:SetTexture(ns.media.soft)
        d:SetSize(7, 7)
        chart.dots[i] = d
    end
    return d
end

local function Candle(chart, i)
    chart.candles = chart.candles or {}
    local k = chart.candles[i]
    if not k then
        k = { wick = chart:CreateTexture(nil, "ARTWORK"), body = chart:CreateTexture(nil, "OVERLAY") }
        k.wick:SetWidth(2)
        chart.candles[i] = k
    end
    return k
end

-- The prices run down the chart's right side (AXIS wide); the days are drawn in what is left of it
local AXIS = 46
local function PlotWidth(chart) return math.max(60, (chart:GetWidth() or 296) - AXIS) end

local function Level(chart, y)                                   -- the usual price, across the days
    chart.usual:ClearAllPoints()
    chart.usual:SetPoint("BOTTOMLEFT", chart, "BOTTOMLEFT", 0, y)
    chart.usual:SetPoint("BOTTOMRIGHT", chart, "BOTTOMRIGHT", -AXIS, y)
    chart.usual:Show()
end

-- What the chart spans, bottom to top: the prices it shows (and the usual price) with a little room over and
-- under, so a move fills the chart instead of lying flat along its top
local function Span(lo, hi, usual, vendor)
    if usual then lo, hi = math.min(lo, usual), math.max(hi, usual) end
    if vendor then lo, hi = math.min(lo, vendor), math.max(hi, vendor) end
    local room = math.max((hi - lo) * 0.12, hi * 0.04, 1)
    return math.max(0, lo - room), hi + room
end

-- What a vendor pays for one, when it is near enough to the market's prices to say something (at least 40% of the
-- lowest shown): far under them, it would only flatten the chart
AP.VENDOR_NEAR = 0.4
local function NearVendor(id, lo)
    local v = ns.Market.Vendor(id)
    if v and lo and v >= lo * AP.VENDOR_NEAR then return v end
    return nil
end

-- What a vendor pays for one, as a line across the days
local function VendorLine(chart, y, vendor)
    if not vendor then return end
    chart.vendor:ClearAllPoints()
    chart.vendor:SetPoint("BOTTOMLEFT", chart, "BOTTOMLEFT", 0, y)
    chart.vendor:SetPoint("BOTTOMRIGHT", chart, "BOTTOMRIGHT", -AXIS, y)
    chart.vendor:Show()
    chart.vendorTag:ClearAllPoints()
    chart.vendorTag:SetPoint("BOTTOMLEFT", chart, "BOTTOMLEFT", 2, y + 1)
    chart.vendorTag:SetText(L["Vendor"] .. " " .. ns.Money(math.floor(vendor + 0.5)))
    chart.vendorTag:Show()
end

-- A price short enough for the chart's side: its two biggest coins ("1g 20s", "45s 10c")
local function Short(v)
    v = math.floor(v + 0.5)
    if v >= 10000 then
        local g, s = math.floor(v / 10000), math.floor(v / 100) % 100
        return s > 0 and (g .. "g " .. s .. "s") or (g .. "g")
    end
    return ns.Money(v)
end
AP.Short = Short

-- Down the right side: the highest and the lowest price shown, each level with a faint line across, and the
-- last price at its own height in the colour of its last move. A label the last price would sit on gives way.
local function Axis(chart, Y, lo, hi, last, colour, fmt)
    fmt = fmt or Short
    local yl = Y(last)
    for i, at in ipairs({ { "hi", hi }, { "lo", lo } }) do
        local fs, g, y = chart[at[1]], chart.grid[i], Y(at[2])
        g:ClearAllPoints()
        g:SetPoint("BOTTOMLEFT", chart, "BOTTOMLEFT", 0, y)
        g:SetPoint("BOTTOMRIGHT", chart, "BOTTOMRIGHT", -AXIS, y)
        g:Show()
        fs:ClearAllPoints()
        fs:SetPoint("RIGHT", chart, "BOTTOMRIGHT", -2, y)
        fs:SetText(fmt(at[2]))
        -- (a label is hidden where it would sit on the price's own tag: as near as a line of its text, at least 10;
        -- a narrow range at a large text size put the Exchange's shells' labels over each other)
        local room = math.max(10, LineH(fs))
        if math.abs(y - yl) < room or (i == 2 and math.abs(y - Y(hi)) < room) then fs:Hide() else fs:Show() end
    end
    chart.tag:ClearAllPoints()
    chart.tag:SetPoint("RIGHT", chart, "BOTTOMRIGHT", -2, yl)
    chart.tag:SetText(fmt(last))
    chart.tag:SetTextColor(colour[1], colour[2], colour[3])
    chart.tag:Show()
end

local function Candles(chart, id, usual)
    local list = ns.Market.Candles(id, 14)
    if #list == 0 then return end
    local lo, hi = math.huge, 0                                  -- the candles' own range, so a move shows
    for _, c in ipairs(list) do
        if c.l < lo then lo = c.l end
        if c.h > hi then hi = c.h end
    end
    local vendor = NearVendor(id, lo)
    local low, high = Span(lo, hi, usual, vendor)
    local w, tall, today = PlotWidth(chart), chart.height, ns.Market.Today()
    -- side by side, the last at the right; a week's width at least, so a few candles are not drawn fat
    local slot = w / math.max(#list, 7)
    local wide = math.max(3, math.floor(slot * 0.62))
    local function Y(v) return tall * (v - low) / (high - low) end
    local last, lastColour
    for i, c in ipairs(list) do
        local x = w - slot * (#list - i + 0.5)
        local way, colour = Way(c.o, c.c)
        local k = Candle(chart, i)
        k.way, k.d = way, c.d
        local a = (c.d == today or i == #list) and 1 or 0.82
        k.wick:ClearAllPoints()
        k.wick:SetPoint("BOTTOM", chart, "BOTTOMLEFT", x, Y(c.l))
        k.wick:SetSize(1, math.max(1, Y(c.h) - Y(c.l)))
        k.wick:SetColorTexture(colour[1], colour[2], colour[3], a)
        local bottom, top = math.min(c.o, c.c), math.max(c.o, c.c)
        k.body:ClearAllPoints()
        k.body:SetPoint("BOTTOM", chart, "BOTTOMLEFT", x, Y(bottom))
        k.body:SetSize(wide, math.max(2, Y(top) - Y(bottom)))
        k.body:SetColorTexture(colour[1], colour[2], colour[3], a)
        k.wick:Show()
        k.body:Show()
        last, lastColour = c.c, colour
    end
    if #list == 1 then
        chart.empty:SetText(L["One day of prices so far: a candle is added each day you visit the auction house."])
        chart.empty:Show()
    end
    if usual then Level(chart, Y(usual)) end
    VendorLine(chart, Y(vendor or 0), vendor)
    Axis(chart, Y, lo, hi, last, lastColour)
end

-- series (the Exchange): a house's prices, { { d, p } }, drawn as a line in their own numbers, with no usual
-- price and no vendor: the newest thirty by their order (their d is a bell's number, twelve to a day; counted as
-- days, as they were through 1.6.18, none of them fell within the thirty days and the chart stood empty). Those
-- with past = true are the house's books from before you came (Exchange.lua, X.Books): drawn faint.
local function Chart(id, series)
    local chart = pane.chart
    local h = series or ns.Market.History(id)
    local today = ns.Market.Today()
    local top = 0
    for _, e in ipairs(h) do if e.p > top then top = e.p end end
    for i = 1, 30 do chart.bars[i]:Hide() end
    for _, l in pairs(chart.lines or {}) do if l then l:Hide() end end
    for _, d in pairs(chart.dots or {}) do d:Hide() end
    for _, k in pairs(chart.candles or {}) do k.wick:Hide(); k.body:Hide() end
    for _, g in ipairs(chart.grid) do g:Hide() end
    chart.hi:Hide(); chart.lo:Hide(); chart.tag:Hide()
    chart.usual:Hide()
    chart.vendor:Hide(); chart.vendorTag:Hide()
    local function Back(i, e) return series and (#h - i) or (today - e.d) end
    local books = 0
    if series then
        for i, e in ipairs(h) do if e.past and Back(i, e) < 30 then books = books + 1 end end
    end
    chart.books = books
    pane.caption:SetText((books > 0 and L["Faded: prices from before you joined"])
        or (series and L["A price at each bell: green up, red down"])
        or (ns.db.ahCandles and L["Each visit a candle: green closed higher, red lower"])
        or L["30 days, the day's lowest: green up, red down"])
    if top == 0 then chart.empty:SetText(L["No price history yet: read the auction house on a few days."]); chart.empty:Show(); return end
    chart.empty:Hide()
    local usual = not series and ns.Market.Usual(id, 7) or nil
    if ns.db.ahCandles and not series then Candles(chart, id, usual); return end
    if LinePiece(chart, 1) then                               -- a line, where this game draws lines
        local w = PlotWidth(chart)
        local points, lo, hi = {}, math.huge, 0
        for i, e in ipairs(h) do
            local back = Back(i, e)
            if back >= 0 and back < 30 then
                points[#points + 1] = { x = w * (29 - back) / 29, p = e.p, today = back == 0 and not e.past, past = e.past }
                lo, hi = math.min(lo, e.p), math.max(hi, e.p)
            end
        end
        if #points == 0 then
            chart.empty:SetText(L["No price history yet: read the auction house on a few days."])
            chart.empty:Show()
            return
        end
        local vendor = not series and NearVendor(id, lo) or nil
        local low, high = Span(lo, hi, usual, vendor)
        local function Y(v) return chart.height * (v - low) / (high - low) end
        table.sort(points, function(a, b) return a.x < b.x end)
        local lastColour = FLAT
        for i, pt in ipairs(points) do
            pt.y = Y(pt.p)
            local d = Dot(chart, i)
            d:ClearAllPoints()
            d:SetPoint("CENTER", chart, "BOTTOMLEFT", pt.x, pt.y)
            if pt.today then d:SetVertexColor(1, 0.85, 0.3, 1)
            else d:SetVertexColor(0.85, 0.87, 0.9, pt.past and 0.4 or 1) end
            d.past = pt.past
            d:Show()
            if i > 1 then
                local q = points[i - 1]
                local way, colour = Way(q.p, pt.p)              -- each day's piece by where it went
                lastColour = colour
                local l = LinePiece(chart, i - 1)
                if l then
                    l.way = way
                    l:SetColorTexture(colour[1], colour[2], colour[3], pt.past and 0.45 or 0.95)
                    l:SetStartPoint("BOTTOMLEFT", chart, q.x, q.y)
                    l:SetEndPoint("BOTTOMLEFT", chart, pt.x, pt.y)
                    l:Show()
                end
            end
        end
        if #points == 1 and not series then
            chart.empty:SetText(L["One day of prices so far: the line grows each day you visit the auction house."])
            chart.empty:Show()
        end
        if usual then Level(chart, Y(usual)) end
        VendorLine(chart, Y(vendor or 0), vendor)
        Axis(chart, Y, lo, hi, points[#points].p, lastColour, series and ns.Exchange.Fmt)
        return
    end
    local last                                                -- bars, where it does not
    for i, e in ipairs(h) do
        local slot = 30 - Back(i, e)
        if slot >= 1 and slot <= 30 then
            local b = chart.bars[slot]
            b:SetHeight(math.max(2, chart.height * e.p / top))
            local way, colour = Way(last or e.p, e.p)
            b.way = way
            if slot == 30 and not e.past then b:SetColorTexture(1, 0.85, 0.3, 0.95)   -- today, or the last bell
            else b:SetColorTexture(colour[1], colour[2], colour[3], e.past and 0.35 or 0.75) end
            b:Show()
        end
        last = e.p
    end
    if usual then
        chart.usual:ClearAllPoints()
        chart.usual:SetPoint("BOTTOMLEFT", chart, "BOTTOMLEFT", 0, chart.height * usual / top)
        chart.usual:SetPoint("BOTTOMRIGHT", chart, "BOTTOMRIGHT", 0, chart.height * usual / top)
        chart.usual:Show()
    end
end

local function ItemName(e)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local ok, name, _, quality = pcall(get, e.id)
    return (ok and name) or e.known or ("item " .. e.id), ok and quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality] or nil
end

local function Icon(e)
    return e.icon or (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(e.id)) or 134400
end

-- The sheet for `e`, `foot` above the Market's bottom edge: the whole width (the pane steps aside; the game's bags
-- open over where it is). The controls down the left; what it costs and brings beside them, then why the price,
-- under them or in a column of its own, whichever fits (at a large text size, its first reason only).
function AP.DrawSale(e, foot)
    local sale = view.sale
    sale:ClearAllPoints()
    sale:SetPoint("TOPLEFT", view, "TOPLEFT", 10, -TOP)
    sale:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -10, foot)
    local W = math.max(300, barWidth + SIDE - 30)              -- (the Market's width, as Layout split it)
    local H = math.max(200, (AP.viewHeight or 600) - TOP - foot)
    local pad = 14
    local name, q = ItemName(e)
    sale.icon:SetTexture(Icon(e))
    sale.kicker:SetText(L["Selling"])
    sale.name:SetText(name .. GREY .. " x" .. e.count .. "|r")
    if q then sale.name:SetTextColor(q.r, q.g, q.b) else sale.name:SetTextColor(unpack(C.text)) end
    local head = math.floor(LineH(sale.kicker) + 3 + LineH(sale.name) + 0.5)
    local icon = math.max(32, math.min(48, head))
    sale.icon:SetSize(icon, icon)
    sale.kicker:ClearAllPoints()
    sale.kicker:SetPoint("TOPLEFT", sale.icon, "TOPRIGHT", 12, 0)
    sale.name:ClearAllPoints()
    sale.name:SetPoint("TOPLEFT", sale.kicker, "BOTTOMLEFT", 0, -3)
    sale.name:SetWidth(W - pad * 2 - icon - 12)
    local top = pad + math.max(icon, head) + 14
    -- its foot: A posts, B leaves it, and the reminder over them
    local by = pad - 4
    view.salePost:Show(); view.saleCancel:Show()
    local _, ph = FitChip(view.salePost)
    FitChip(view.saleCancel)
    view.salePost:ClearAllPoints()
    view.salePost:SetPoint("BOTTOMLEFT", sale, "BOTTOMLEFT", pad, by)
    view.saleCancel:ClearAllPoints()
    view.saleCancel:SetPoint("LEFT", view.salePost, "RIGHT", 10, 0)
    sale.note:ClearAllPoints()
    sale.note:SetPoint("BOTTOMLEFT", sale, "BOTTOMLEFT", pad, by + ph + 6)
    sale.note:SetWidth(W - pad * 2)
    sale.note:SetText(Mouse() and L["Nothing is posted until you click the post button."]
        or L["Nothing is posted until you press A."])
    local bottom = H - (by + ph + 6 + LineH(sale.note) + 10)     -- (how far down the rest may go)
    -- the controls, a line each, LB RB beside the d-pad's price where it fits
    local cw = 0
    for _, b in ipairs({ view.price, view.priceBig, view.sheetAmount, view.saleDuration, view.advised }) do
        b:Show()
        FitChip(b)
    end
    local beside = view.price.wide + 8 + view.priceBig.wide <= math.max(320, (W - pad * 3) * 0.45)
    cw = math.max(beside and (view.price.wide + 8 + view.priceBig.wide) or math.max(view.price.wide, view.priceBig.wide),
        view.sheetAmount.wide, view.saleDuration.wide, view.advised.wide)
    local y = top
    for _, b in ipairs({ view.price, view.sheetAmount, view.saleDuration, view.advised }) do
        local h = b:GetHeight()
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", sale, "TOPLEFT", pad, -y)
        if b == view.price then
            view.priceBig:ClearAllPoints()
            if beside then
                view.priceBig:SetPoint("LEFT", b, "RIGHT", 8, 0)
            else
                y = y + h + 6
                view.priceBig:SetPoint("TOPLEFT", sale, "TOPLEFT", pad, -y)
            end
        end
        y = y + h + 6
    end
    local controlsEnd = y
    -- what it costs and brings beside them; why the price where it fits
    local x = pad * 2 + cw
    local rest = W - x - pad
    local stacked = rest < 240                                   -- (too narrow beside them: under them)
    local fx, fy, fw = x, top, rest
    if stacked then fx, fy, fw = pad, controlsEnd + 6, W - pad * 2 end
    sale.facts:ClearAllPoints()
    sale.facts:SetPoint("TOPLEFT", sale, "TOPLEFT", fx, -fy)
    local fh = sale.facts:Set({ AP.SheetRows(e) }, fw)
    local why = AP.SheetWhy(e)
    local function Tall(text, width)                             -- (wrapped: the game measures it, or a guess)
        sale.why:SetWidth(width)
        sale.why:SetText(text)
        local okH, h = pcall(sale.why.GetStringHeight, sale.why)
        if okH and type(h) == "number" and h > 0 then return h end
        local _, size = sale.why:GetFont()
        size = tonumber(size) or 11
        local per, lines = math.max(10, math.floor(width / (size * 0.55))), 0
        for line in (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "\n"):gmatch("(.-)\n") do
            lines = lines + math.max(1, math.ceil(#line / per))
        end
        return lines * size * 1.25
    end
    local function Put(text, wx, wy, width)
        sale.why:ClearAllPoints()
        sale.why:SetPoint("TOPLEFT", sale, "TOPLEFT", wx, -wy)
        sale.why:SetWidth(width)
        sale.why:SetText(text)
        sale.why:Show()
    end
    local first = why:match("^[^\n]*") or why
    local placed = false
    for _, text in ipairs({ why, first }) do
        local spots = {
            { fx, fy + fh + 10, fw },                                -- under its figures
            { pad, (stacked and (fy + fh + 10) or controlsEnd + 8), stacked and fw or cw },   -- under the controls
        }
        if not stacked and rest >= 2 * 230 + pad then                -- a column of its own
            local half = math.floor((rest - pad) / 2)
            sale.facts:ClearAllPoints()
            sale.facts:SetPoint("TOPLEFT", sale, "TOPLEFT", fx, -fy)
            spots[#spots + 1] = { fx + half + pad, top, rest - half - pad, half }
        end
        for _, at in ipairs(spots) do
            if at[4] then                                            -- (the figures in the first half)
                local h2 = sale.facts:Set({ AP.SheetRows(e) }, at[4])
                if fy + h2 <= bottom then fh = h2 else sale.facts:Set({ AP.SheetRows(e) }, fw) end
                if fy + h2 > bottom then at = nil end
            end
            if at and at[2] + Tall(text, at[3]) <= bottom then
                Put(text, at[1], at[2], at[3])
                placed = true
                break
            end
        end
        if placed then break end
    end
    if not placed then sale.why:SetText(""); sale.why:Hide() end
    sale:Show()
end

AP.ItemName, AP.Icon = ItemName, Icon

-- The lowest and highest of the days' lowest prices in the last `days` days (today among them), or nil
function AP.Range(id, days)
    local today, lo, hi = ns.Market.Today(), nil, nil
    for _, d in ipairs(ns.Market.History(id)) do
        if d.d > today - (days or 7) and d.d <= today then
            if not lo or d.p < lo then lo = d.p end
            if not hi or d.p > hi then hi = d.p end
        end
    end
    return lo, hi
end

-- The chosen item's numbers, a line each: what we ask (each and for all you carry), the lowest up now and how
-- long ago it was read, the usual price and the week's low and high, how many are up, what a vendor pays,
-- and what you posted of it here and how much of that sold
function AP.Facts(e)
    local M, money, dash = ns.Market, ns.MoneyColored, GREY .. "-|r"
    local lines = {}
    if e.price and e.count == 0 then                              -- (one you sold before and carry none of)
        lines[#lines + 1] = L["Would ask %s each"]:format(money(e.price))
    elseif e.price then
        local n = AP.Amount(e)
        if n < e.count then
            lines[#lines + 1] = L["Asking %s each, %s for the %d you let go; %d stay with you"]:format(money(e.price),
                money(e.price * n), n, e.count - n)
        else
            lines[#lines + 1] = L["Asking %s each, %s for all %d"]:format(money(e.price), money(e.price * e.count), e.count)
        end
    end
    local low, at = M.Auction(e.id)
    lines[#lines + 1] = L["Lowest"] .. " " .. (low and money(low) or dash) .. "   " .. TrendText(e.trend)
        .. (at and (GREY .. "   " .. L["read %s"]:format(M.Ago(at)) .. "|r") or "")
    local usual = M.Usual(e.id, 7)
    local lo, hi = AP.Range(e.id, 7)
    lines[#lines + 1] = L["Usual"] .. " " .. (usual and money(usual) or dash)
        .. (lo and (GREY .. "   " .. L["7 days: %s to %s"]:format(money(lo) .. GREY, money(hi) .. GREY) .. "|r") or "")
    local by, share = M.Change(e.id)                              -- (as the tape says it)
    if by then lines[#lines + 1] = L["Since your last visit"] .. " " .. AP.ChangeText(by, share) end
    local listings, quantity = M.Supply(e.id)
    if listings then lines[#lines + 1] = L["Up: %d auctions, %d items"]:format(listings, quantity or listings) end
    local vendor = M.Vendor(e.id)
    if e.count == 0 then
        lines[#lines + 1] = L["Vendor"] .. " " .. (vendor and (money(vendor) .. " " .. L["each"]) or dash)
    else
        lines[#lines + 1] = L["Vendor"] .. " " .. (vendor and L["%s each, %s for all %d"]:format(money(vendor),
            money(vendor * e.count), e.count) or dash)
    end
    if e.chance then
        local said = {}
        for i, w in ipairs(e.odds or {}) do
            if i > 4 then break end                                  -- what moved it most
            said[#said + 1] = (w.d > 0 and (GREEN .. "+ ") or "|cffff7060- ") .. w.text .. "|r"
        end
        lines[#lines + 1] = SAYS .. AP.Odds(e.chance, e.id) .. "|r" .. (#said > 0 and ("   " .. table.concat(said, "  ")) or "")
    end
    local rec = ns.db.ahLedger and ns.db.ahLedger[e.id]
    if rec and (rec.posted or 0) > 0 then
        lines[#lines + 1] = GOLD .. L["You posted %d here, %d auctions sold"]:format(rec.posted, rec.sold or 0) .. "|r"
    end
    return lines
end

-- The pane: the chosen item's chart and numbers, and the reasoning in full
local function ShowPane(e)
    if not pane then BuildPane() end
    if not (e and view and view:IsShown()) then pane:Hide(); return end
    local M = ns.Market
    pane:ClearAllPoints()
    pane:SetPoint("TOPRIGHT", view, "TOPRIGHT", -10, -10)
    local name, q = ItemName(e)
    pane.icon:SetTexture(Icon(e))
    pane.title:SetText(name)
    if q then pane.title:SetTextColor(q.r, q.g, q.b) else pane.title:SetTextColor(unpack(C.text)) end
    -- the gain over a vendor is said once, for each one (as the list is ordered)
    local best = e.verdict and (L["Best"] .. ": " .. M.BestText(e.verdict, e.more, e.want)) or ""
    pane.best:SetText(best)
    local head = 12 + math.max(30, TextH(pane.title) + 2 + TextH(pane.best, 1))
    pane.chart:ClearAllPoints()
    pane.chart:SetPoint("TOPLEFT", pane, "TOPLEFT", 12, -(head + 8))
    pane.chart:Show(); pane.caption:Show(); pane.facts:Show()   -- (a lesson of the Exchange hides them)
    pane.best:ClearAllPoints()
    pane.best:SetPoint("TOPLEFT", pane.title, "BOTTOMLEFT", 0, -2)
    pane.facts:ClearAllPoints()
    pane.facts:SetPoint("TOPLEFT", pane.caption, "BOTTOMLEFT", 0, -6)
    if pane.big then pane.big:Hide() end
    Chart(e.id)
    local facts = AP.Facts(e)
    pane.facts:SetText(table.concat(facts, "\n"))
    local why = e.why or L["No price known: read the auction house first."]
    if e.verdict == "skill" then                                     -- the recipes it still gives a point for
        local recipes = ns.Professions.Recipes(e.want, e.id)
        if #recipes > 0 then
            local list = {}
            for i, r in ipairs(recipes) do list[i] = ns.Professions.RecipeText(r) end
            why = L["Recipes"] .. ":\n" .. table.concat(list, "\n")
        end
        if e.want and e.want.via then                                -- the point is in what it is made into
            why = L["made into %s"]:format(ns.Professions.ItemName(e.want.via)) .. "\n" .. why
        end
    elseif e.verdict == "craft" and e.want then                      -- as it is, against crafted
        local list = {}
        for _, text in ipairs({ ns.Market.CraftWords(e.want.value) }) do list[#list + 1] = text end
        if #list > 0 then why = table.concat(list, "\n") end
    elseif e.verdict == "disenchant" and e.want then                 -- what it gives
        local list = {}
        for i, m in ipairs(e.want.mats or {}) do list[i] = ns.Professions.MatText(m) end
        why = L["Disenchant"] .. ":\n" .. table.concat(list, "\n")
    end
    if e.sale then                                                   -- your sales: how it did, and what to do
        local word, reason, more = AP.SaleWords(e)
        local list = { word, GREY .. reason .. "|r" }
        if e.sale.back > 0 then list[#list + 1] = GREY .. L["%d came back unsold"]:format(e.sale.back) .. "|r" end
        if more then list[#list + 1] = more end
        if e.price and e.why then list[#list + 1] = GREY .. e.why .. "|r" end
        why = table.concat(list, "\n")
    end
    if AP.IsMine(e) then why = AP.MineWhy(e) end              -- your auctions and bids: what to do and why
    if e.shop then why = ns.AuctionShop.Why(e) end                  -- the house's goods: how the price stands
    pane.why:SetText(why)
    local rows = (AP.IsMine(e) and AP.MineRows(e)) or (e.shop and ns.AuctionShop.Rows(e)) or nil   -- (the post
                                                                     -- sheet's figures are on it: AP.DrawSale)
    local table_ = pane.table:Set(rows and { rows } or {}, pane.chart:GetWidth())
    pane.why:ClearAllPoints()
    pane.why:SetPoint("TOPLEFT", rows and pane.table or pane.facts, "BOTTOMLEFT", 0, -8)
    pane:SetHeight(math.floor(head + 8 + pane.chart:GetHeight() + 3 + LineH(pane.caption) + 6 + TextH(pane.facts, #facts) + 8
        + (rows and (table_ + 8) or 0) + TextH(pane.why, Lines(why)) + 14 + 0.5))
    pane:Show()
end

-- The Exchange's pane, beside its list:
--   your account: what you are worth, large, and the change since the bell before; a line of your worth by bell;
--   what is in chits, shares, shorts and puts; how you do against the whole market; whether shorts and puts are
--   open to you; when the next bell can ring.
--   a house or the coin: its trader, its prices, its numbers, what the trader says and what you carry of its goods
--   that sells well now. With the trade sheet open, the trade in a table (what it costs, the cut, your chits after,
--   the most it can lose) and what the trade means, in words.
--   a lesson from the Broker's book: its words only.
local BOOK, PURSE = "Interface\\Icons\\INV_Misc_Book_09", "Interface\\Icons\\INV_Misc_Coin_01"
local AMBER = "|cffffb84d"                                  -- the board's prices, as an old quote screen showed them
local function HowName(how)
    local names = { buy = L["Buy"], sell = L["Sell"], short = L["Sell short"], cover = L["Buy back"],
                    put = L["Put at today's price"], putlow = L["Put a tenth under"] }
    return names[how] or how
end
AP.HowName = HowName

-- The trade sheet's table: { { label, value, kind } }, and what the trade means
function AP.TradeRows(t)
    local X = ns.Exchange
    local q = X.Quote(t.how, t.key, t.n)
    local rows = { { L["Trade"], HowName(t.how) .. "  x" .. (q.n or t.n) } }   -- (the price each: on the line above)
    if q.price then
        if q.strike then
            rows[#rows + 1] = { L["Each put costs"], X.Fmt(q.each) }
            rows[#rows + 1] = { L["You may sell at"], X.Fmt(q.strike) }   -- (how long, and the most it loses: in words)
        end
        rows[#rows + 1] = { L["The cut"], X.Chits(q.cut), "muted" }
        if q.set then rows[#rows + 1] = { L["Set aside"], X.Chits(q.set) } end
        if q.cost >= 0 then rows[#rows + 1] = { L["It costs"], X.Chits(q.cost) }
        else rows[#rows + 1] = { L["You get"], X.Chits(-q.cost), "good" } end
        if q.gain then rows[#rows + 1] = { L["Gain or loss"], X.GainText(q.gain) } end
        rows[#rows + 1] = { L["Chits after"], X.Chits(q.after), q.after < 0 and "bad" or nil }
        if t.how == "short" then rows[#rows + 1] = { L["The most you can lose"], L["no limit"], "bad" }
        elseif q.worst and not q.strike then rows[#rows + 1] = { L["The most you can lose"], X.Chits(q.worst), "warn" } end
    end
    local words = {
        buy = L["You own them from now on: their worth follows the price."],
        sell = L["You get today's price, less the cut."],
        short = L["You sell borrowed shares now and must buy them back later. If the price rises, there is no limit to what you can lose; the Broker buys them back for you if your loss nears what you set aside."],
        cover = L["You buy back the shares you owe. What you set aside comes back to you."],
    }
    local why = words[t.how]
    if q.strike then
        why = L["For %d bells you may sell %d shares at %s each, whatever the price is then. The most you can lose is what you pay now."]:format(X.PUT_BELLS, q.n, X.Fmt(q.strike))
    end
    if q.why then why = RED .. q.why .. "|r\n" .. GREY .. why .. "|r" end
    return ns.Rows(rows), why
end

local function Big()
    if not pane.big then
        pane.big = ns.FontString(pane, 22, "LEFT")
        pane.big:SetTextColor(1, 1, 1)
        OneLine(pane.big)
    end
    return pane.big
end

local function ShowHousePane(e)
    if not pane then BuildPane() end
    if not (e and view and view:IsShown()) then pane:Hide(); return end
    local X = ns.Exchange
    pane:ClearAllPoints()
    pane:SetPoint("TOPRIGHT", view, "TOPRIGHT", -10, -10)
    pane.table:Set({}, pane.chart:GetWidth())
    pane.title:SetTextColor(1, 0.82, 0.32)
    local big = Big()
    big:Hide()
    if e.lesson then
        pane.icon:SetTexture(BOOK)
        pane.title:SetText(e.lesson.title)
        pane.best:SetText("")
        pane.chart:Hide(); pane.caption:Hide(); pane.facts:Hide()
        local head = 12 + math.max(30, TextH(pane.title) + 2)
        local why = (e.learned or e.passed or not e.level) and X.LessonText(e.lesson)
            or (GREY .. L["Play it, or meet it on the real board, to hear the Broker explain it."] .. "|r")
        if e.level then why = GOLD .. L["The task: %s"]:format(e.level.task) .. "|r\n" .. why end
        pane.why:SetText(why)
        pane.why:ClearAllPoints()
        pane.why:SetPoint("TOPLEFT", pane, "TOPLEFT", 12, -(head + 8))
        pane:SetHeight(math.floor(head + 8 + TextH(pane.why, Lines(why)) + 14 + 0.5))
        pane:Show()
        return
    end
    local facts, said, rows, series = {}, {}, nil, {}
    local bigH = 0
    local level = X.Level()                                  -- (a lesson being played: its practice board)
    if e.account then                                        -- your account
        pane.icon:SetTexture(PURSE)
        pane.title:SetText(L["Your account"])
        big:ClearAllPoints()
        big:SetPoint("TOPLEFT", pane.title, "BOTTOMLEFT", 0, -4)
        big:SetText(X.Chits(X.Worth()))
        big:Show()
        bigH = TextH(big) + 4
        local share, gain = X.WorthChange()
        pane.best:ClearAllPoints()
        pane.best:SetPoint("TOPLEFT", big, "BOTTOMLEFT", 0, -2)
        pane.best:SetText(share and L["%s (%s) since the bell before"]:format(X.GainText(gain), X.ShareText(share))
            or (GREY .. L["Your worth by bell starts with this one."] .. "|r"))
        for i, w in ipairs(X.DB().worth) do series[i] = { d = w.d, p = w.v } end
        local db = X.DB()
        local inShares, inShorts, inPuts = 0, 0, 0
        for key, held in pairs(db.held) do inShares = inShares + held.n * (X.Price(key) or 0) end
        for key in pairs(db.shorts) do inShorts = inShorts + X.ShortWorth(key) end
        for _, p in ipairs(db.puts) do inPuts = inPuts + X.PutWorth(p) end
        facts[#facts + 1] = L["To spend"] .. " " .. X.Chits(db.chits)
        facts[#facts + 1] = L["In shares and coins"] .. " " .. X.Chits(inShares)
        if next(db.shorts) then facts[#facts + 1] = L["In shorts"] .. " " .. X.Chits(inShorts) end
        if #db.puts > 0 then facts[#facts + 1] = L["In puts, if used now"] .. " " .. X.Chits(inPuts) end
        local you, market = X.Score()
        if level then you = nil end                          -- (a practice board keeps no score, weeks or standing)
        if you then facts[#facts + 1] = L["Since you started: you %s, the whole market %s"]:format(X.ShareText(you), X.ShareText(market)) end
        local week = not level and db.week                   -- the weeks closed, you against the fund
        if week and week.n > 0 then
            facts[#facts + 1] = L["Weeks closed ahead of the Skyborne fund: %d of %d"]:format(week.won, week.n)
        end
        -- your standing with the cartel, as the game shows a reputation: the rank, and the points to the next
        if level then
            said[#said + 1] = GOLD .. L["The task: %s"]:format(level.task) .. "|r"
            if level.done then                               -- how it ended, and what it teaches
                said[#said + 1] = (level.done.won and (GREEN .. L["Passed: %s."]:format(level.lesson.title))
                    or (RED .. L["Not this time: read the task again and have another go."])) .. "|r "
                    .. GREY .. L["You ended worth %s."]:format(X.Chits(level.done.worth)) .. "|r"
                said[#said + 1] = X.LessonText(level.lesson)
            end
        else
            local _, rank, rep, after = X.Standing()
            facts[#facts + 1] = L["Steamwheedle Cartel"] .. ": " .. X.StandingName(rank)
                .. (after and (GREY .. ("  %d / %d"):format(rep - rank.at, after.at - rank.at) .. "|r") or "")
            facts[#facts + 1] = X.Unlocked() and (GREEN .. L["Short selling and puts are open to you."] .. "|r")
                or (GREY .. X.LockedText() .. "|r")
            local wait = not X.Stale() and X.NextBell()       -- the bell: when the board can move again
            facts[#facts + 1] = GREY .. (wait and L["The next bell can ring in %d min, when you read the auction house."]:format(math.ceil(wait / 60))
                or L["The next bell rings when you read the auction house."]) .. "|r"
            if not (next(db.held) or next(db.shorts) or #db.puts > 0 or db.trades) and X.Price("sky") then
                said[#said + 1] = GOLD .. (Mouse()
                    and L["To begin, choose a house on the board below and click %s to trade a share of it."]:format(L["Trade"])
                    or L["To begin, choose a house on the board below and press A to trade a share of it."]) .. "|r"
            end
        end
        for _, line in ipairs(X.News()) do said[#said + 1] = line end   -- what happened at the last bell
    else                                                     -- a house or the coin
        local h = e.x
        pane.icon:SetTexture(Icon({ id = h.icon }))
        pane.title:SetText(h.name)
        pane.best:ClearAllPoints()
        pane.best:SetPoint("TOPLEFT", pane.title, "BOTTOMLEFT", 0, -2)
        pane.best:SetText(GREY .. h.trader .. ", " .. h.race .. "  ·  " .. X.SIDES[h.side] .. "  ·  " .. h.goods .. "|r")
        for _, c in ipairs(X.Books(h.key)) do series[#series + 1] = { p = c.v, past = true } end
        for _, c in ipairs(X.Closes(h.key)) do series[#series + 1] = { d = c.d, p = c.v } end
        local v = X.Price(h.key)
        local t = AP.xsheet and AP.xsheet.key == h.key and AP.xsheet or nil
        local share, goods = X.Change(h.key)
        if v then
            facts[#facts + 1] = L["Price"] .. " " .. AMBER .. X.Fmt(v) .. "|r   " .. X.ShareText(share)
                .. ((share and not h.coin and not h.inside) and (GREY .. "   " .. L["on %d goods"]:format(goods) .. "|r") or "")
        end
        if t then                                            -- the trade sheet
            local why
            rows, why = AP.TradeRows(t)
            said[#said + 1] = why
        else
            facts[#facts + 1] = GREY .. X.Temper(h) .. "|r"   -- (a shell's: what it holds, its worth and its gap)
            local n, paid = X.Held(h.key)
            if n > 0 then
                facts[#facts + 1] = L["You hold %d, paid %s, worth %s now."]:format(n, X.Chits(paid), X.Chits(n * (v or 0)))
            end
            local s = X.Short(h.key)
            if s then
                facts[#facts + 1] = L["You are short %d, set aside %s; buying back now: %s."]:format(s.n, X.Chits(s.set),
                    X.GainText(s.at - s.n * (v or 0)))
            end
            if level and not level.done then said[#said + 1] = GOLD .. L["The task: %s"]:format(level.task) .. "|r" end
            local line = X.Headline(h.key)
            if line then said[#said + 1] = line .. GREY .. "  - " .. h.trader .. "|r" end
            if h.coin then said[#said + 1] = GREY .. L["The Broker: ask what stands behind it. Here, nothing but a murloc."] .. "|r" end
            for _, hot in ipairs(X.Hot(h.key)) do said[#said + 1] = hot end
        end
    end
    local head = 12 + math.max(30, TextH(pane.title) + 2 + bigH + TextH(pane.best, 1))
    pane.facts:SetText(table.concat(facts, "\n"))
    if #facts > 0 then pane.facts:Show() else pane.facts:Hide() end
    local table_ = pane.table:Set(rows and { rows } or {}, pane.chart:GetWidth())
    local why = table.concat(said, "\n")
    pane.why:SetText(why)
    local words = TextH(pane.facts, math.max(1, #facts)) + 8 + (rows and (table_ + 8) or 0)
        + (#said > 0 and TextH(pane.why, Lines(why)) or 0) + 14
    pane.chart:ClearAllPoints()
    pane.chart:SetPoint("TOPLEFT", pane, "TOPLEFT", 12, -(head + 8))
    pane.facts:ClearAllPoints()
    local chartH = 0
    if not rows then
        pane.chart:Show(); pane.caption:Show()
        Chart(nil, series)
        if e.account then pane.caption:SetText(L["Your worth at each bell: green up, red down"]) end
        chartH = pane.chart:GetHeight() + 3 + LineH(pane.caption) + 6
    end
    -- the trade sheet takes the chart's place; so do words that need the room down to the Market's foot (a long
    -- house at a large text size on a small screen). (The actions sit left of the pane, under the list.)
    local room = AP.viewHeight and (AP.viewHeight - 10 - FOOT - 12)
    if rows or (room and head + 8 + chartH + words > room) then
        pane.chart:Hide(); pane.caption:Hide()
        chartH = 0
        pane.facts:SetPoint("TOPLEFT", pane, "TOPLEFT", 12, -(head + 8))
    else
        pane.facts:SetPoint("TOPLEFT", pane.caption, "BOTTOMLEFT", 0, -6)
    end
    pane.why:ClearAllPoints()
    pane.why:SetPoint("TOPLEFT", rows and pane.table or pane.facts, "BOTTOMLEFT", 0, -8)
    pane:SetHeight(math.floor(head + 8 + chartH + words + 0.5))
    pane:Show()
end

-- A row of the Exchange: your account (what you are worth, today's change); something you hold (shares, a short,
-- a put: what it is worth now and what it gained or lost); a house or the coin on the board (its trader and goods,
-- its price in amber and its last move); or a lesson (and what the wider world calls it). The green bar: yours.
local function HouseRow(r, e)
    local X = ns.Exchange
    r.icon:SetAlpha(1)
    r.name:SetTextColor(unpack(C.text))
    r.mark:Hide()
    if e.lesson then
        r.icon:SetTexture(BOOK)
        r.name:SetText(e.lesson.title)
        r.name:SetTextColor(1, 0.82, 0.32)
        r.why:SetText(GREY .. L["In the wider world: %s."]:format(e.lesson.world) .. "|r")
        r.price:SetText(e.passed and (GREEN .. L["Passed"] .. "|r") or (e.level and (GREY .. L["Not played"] .. "|r")) or "")
        r.trend:SetText("")
        if e.passed then r.mark:Show() end
        return
    end
    if e.account then
        local share, gain = X.WorthChange()
        r.icon:SetTexture(PURSE)
        r.name:SetText(L["Your account"])
        r.name:SetTextColor(1, 0.82, 0.32)
        r.why:SetText(GREY .. L["%s to spend"]:format(X.Chits(X.DB().chits)) .. "|r")
        r.price:SetText("|cffffffff" .. X.Chits(X.Worth()) .. "|r")
        r.trend:SetText(share and (X.GainText(gain) .. " " .. X.ShareText(share)) or "")
        return
    end
    local h = e.x
    local v = X.Price(h.key) or 0
    r.icon:SetTexture(Icon({ id = h.icon }))
    if e.holding then
        r.mark:Show()
        if e.holding == "shares" then
            local n, paid = X.Held(h.key)
            r.name:SetText(h.name)
            r.why:SetText(GREY .. L["%d shares, paid %s"]:format(n, X.Chits(paid)) .. "|r")
            r.price:SetText(X.Chits(n * v))
            r.trend:SetText(X.GainText(n * v - paid))
        elseif e.holding == "short" then
            local s = X.Short(h.key)
            r.name:SetText(L["Short: %s"]:format(h.name))
            r.why:SetText(GREY .. L["%d shares owed, %s set aside"]:format(s.n, X.Chits(s.set)) .. "|r")
            r.price:SetText(X.Chits(X.ShortWorth(h.key)))
            r.trend:SetText(X.GainText(s.at - s.n * v))
        else
            local p = e.put
            r.name:SetText(L["Put: %s"]:format(h.name))
            r.why:SetText(GREY .. (p.left <= 1 and L["%d shares at %s, runs out at the next bell"]:format(p.n, X.Fmt(p.strike))
                or L["%d shares at %s, %d bells left"]:format(p.n, X.Fmt(p.strike), p.left)) .. "|r")
            r.price:SetText(X.Chits(X.PutWorth(p)))
            r.trend:SetText(X.GainText(X.PutWorth(p) - p.paid))
        end
        return
    end
    r.name:SetText(h.name)
    r.why:SetText((X.Word(h.key) and (GOLD .. L["Word from the road"] .. "|r" .. GREY .. "  ·  |r") or "")
        .. GREY .. h.trader .. ", " .. h.race .. "  ·  " .. X.SIDES[h.side] .. "  ·  " .. h.goods .. "|r")
    local price = X.Price(h.key)
    r.price:SetText(price and (AMBER .. X.Fmt(price) .. "|r") or (GREY .. L["no data"] .. "|r"))
    r.trend:SetText(price and X.ShareText((X.Change(h.key))) or "")
end

-- The Exchange's actions along the bottom: on the page, trade (or use a put) and the lessons; in the trade sheet,
-- the trade itself with what it costs, how many, the kind of trade, and back
function AP.ExchangeChips(chosen)
    local X, t = ns.Exchange, AP.xsheet
    for _, kit in ipairs(X.Sounds()) do                      -- the bell that just rang, coins paid at it
        if PlaySound then pcall(PlaySound, kit, "SFX") end
    end
    if t then
        view.chips = AP.CHIPS.xsheet
        local q = X.Quote(t.how, t.key, t.n)
        ChipSays(view.xBuy, L["Confirm: %s"]:format(X.Chits(math.abs(q.cost or 0))), not q.why)
        ChipSays(view.xAmount, L["How many"])
        ChipSays(view.xKind, L["Kind of trade"])
        view.status:SetText(L["Trading %s: choose the kind of trade and how many, then confirm."]:format(X.BY[t.key].name))
        return
    end
    local level = X.Level()
    if AP.lessons and not level then                         -- the lessons: A plays the one chosen
        view.chips = AP.CHIPS.xbook
        ChipSays(view.xBuy, L["Play"], chosen ~= nil and chosen.level ~= nil)
        ChipSays(view.xBook, L["Houses"])
        return
    end
    view.chips = level and AP.CHIPS.xlevel or AP.CHIPS.exchange
    if level and level.done then
        ChipSays(view.xBuy, L["Play again"])
    elseif chosen and chosen.put then
        ChipSays(view.xBuy, L["Use the put"], X.PutWorth(chosen.put) > 0)
    else
        ChipSays(view.xBuy, L["Trade"], chosen ~= nil and chosen.x ~= nil and X.Price(chosen.x.key) ~= nil)
    end
    if level then ChipSays(view.xSell, level.last and L["Close the lesson"] or L["Ring the bell"], not level.done) end
    ChipSays(view.xBook, L["Lessons"])
end

-- The Broker's header, in his own words: what is worth selling here (best on top), how fresh his prices are,
-- and what he kept back. A few ways of saying each; which one is picked when the Market opens (AP.voice), so
-- the words do not change under you while you choose.
local function Pick(list) return list[(AP.voice or 0) % #list + 1] end

function AP.Sales(worth, more, total)
    if not Voiced() then
        if total == 0 then return L["Nothing in your bags to sell here."] end
        if worth == 0 then return L["Nothing sells better here than at a vendor today; %d might, with patience."]:format(more) end
        return L["Best first: %d sell better here than at a vendor, %d more with patience."]:format(worth, more)
    end
    if total == 0 then return L["Empty bags, friend. Bring me something to sell."] end
    if worth == 0 then
        return Pick({ L["Nothing here beats a vendor today. %d might, with a little patience."],
                      L["No sure profits in these bags, friend. %d could pay if you wait."] }):format(more)
    end
    return Pick({ L["Best on top: %d here beat any vendor, %d more for the patient."],
                  L["%d pay better here than at a vendor, best first. %d more if you wait."],
                  L["Top of the pile pays best: %d sure sales, %d more if you can wait."] }):format(worth, more)
end

-- seen: prices known; read: when the whole house was last read (0: never). Within the hour the prices are
-- fresh; after six hours he says to read them again (LB).
function AP.Board(seen, read)
    local M, scan = ns.Market, KeyText("PADLSHOULDER")
    local age = (read or 0) > 0 and math.max(0, (time and time() or 0) - read) or nil
    local second = (AP.voice or 0) % 2 == 1
    if not Voiced() then
        if not age then return L["No prices yet: press %s to read the auction house."]:format(scan) end
        if age < 3600 then return L["Prices read just now: %d."]:format(seen) end
        if age < 6 * 3600 then return L["%d prices, read %s."]:format(seen, M.Ago(read)) end
        return L["%d prices, read %s. Press %s to read them again."]:format(seen, M.Ago(read), scan)
    end
    if not age then
        return Pick({ L["Haven't read the board yet. %s and I'll fetch every price."],
                      L["No prices yet, friend. Press %s and I'll read the whole board."] }):format(scan)
    elseif age < 3600 then
        return Pick({ L["Prices fresh off the board, friend: %d of them."],
                      L["Just read the board: %d prices, still warm."] }):format(seen)
    elseif age < 6 * 3600 then
        if second then return L["%d prices, read %s. Near enough, friend."]:format(seen, M.Ago(read)) end
        return L["Last look at the board was %s: %d prices."]:format(M.Ago(read), seen)
    end
    if second then return L["Prices from %s, stale as old bread. Press %s and I'll read the board again."]:format(M.Ago(read), scan) end
    return L["%d prices, but I read them %s. %s and I'll look again."]:format(seen, M.Ago(read), scan)
end

function AP.Kept(hidden)
    local key = KeyText("PADRSHOULDER")
    if not Voiced() then
        if ns.db.ahShowKept then return L["Showing what you keep too. Press %s to hide it."]:format(key) end
        if (hidden or 0) == 0 then return "" end
        return L["Kept back: %d, for your professions, your gear and your marks. Press %s to show them."]:format(hidden, key)
    end
    if ns.db.ahShowKept then
        return Pick({ L["Your keepers are on the list too. Press %s and I'll tuck them away."],
                      L["Showing what you keep as well. Press %s to hide it again."] }):format(key)
    end
    if (hidden or 0) == 0 then return "" end
    return Pick({ L["%d kept back: trade goods, gear to wear, things you marked. Press %s to show them."],
                  L["Set %d aside for your crafts, your back and your marks. %s if you want them."] }):format(hidden, key)
end

-- A size the game has laid out, or the one to count on while it has not
local function Measure(frame, what, else_)
    local ok, v = pcall(function() return frame[what](frame) end)
    if ok and type(v) == "number" and not ns.IsSecret(v) and v > 0 then return v end
    return else_
end

-- Where the item's tooltip goes, with the pane (its chart) in the Market's right column: right of the Market or
-- left of it where the screen has room; else in the column, under the pane. Never over the pane or the list.
-- -> point, frame, its point, x, y
AP.TIP_W, AP.TIP_H = 300, 200
function AP.TipPlace(wide, tall)
    local w = Measure(UIParent, "GetWidth", 0)
    local right, left = Measure(view, "GetRight"), Measure(view, "GetLeft")
    local beside = (pane and pane:IsShown()) and pane or nil
    if right and w - right >= wide + 8 then return "TOPLEFT", view, "TOPRIGHT", 8, 0 end
    if left and left >= wide + 8 then return "TOPRIGHT", view, "TOPLEFT", -8, 0 end
    if beside then return "TOPLEFT", beside, "BOTTOMLEFT", 0, -6 end
    return "TOPRIGHT", view, "TOPRIGHT", -10, -10              -- (where the pane would be)
end

-- The chosen item's own tooltip, beside the Market: what the game says of it (stats, use, vendor price...), on a
-- tooltip of our own (never the game's), so the Broker's numbers sit beside the item and do not replace it
function AP.Tip(e)
    local T = ns.Tooltip
    local tip = T and T.Own and T.Own()
    if not tip then return end
    if not (e and view and view:IsShown()) then
        pcall(tip.Hide, tip)
        return
    end
    pcall(tip.SetOwner, tip, view, "ANCHOR_NONE")
    local ok = false
    if e.bag and e.slot and tip.SetBagItem then ok = pcall(tip.SetBagItem, tip, e.bag, e.slot) end
    if not ok and e.link and tip.SetHyperlink then ok = pcall(tip.SetHyperlink, tip, e.link) end
    if not ok and e.id and tip.SetItemByID then ok = pcall(tip.SetItemByID, tip, e.id) end
    if not ok then pcall(tip.Hide, tip); return end
    pcall(tip.Show, tip)
    -- placed once it is filled, so its own size says where it fits (with our lines under it, if it has any)
    local wide, tall = Measure(tip, "GetWidth", AP.TIP_W), Measure(tip, "GetHeight", AP.TIP_H)
    local a = T.annex and T.annex[tip]
    if a and a.frame and a.frame:IsShown() then
        wide, tall = math.max(wide, a.wide or 0), tall + Measure(a.frame, "GetHeight", 0)
    end
    local point, to, theirs, x, y = AP.TipPlace(wide, tall)
    pcall(tip.ClearAllPoints, tip)
    pcall(tip.SetPoint, tip, point, to, theirs, x, y)
end

-- The header over your sales: how many of what you posted sell well, and about what they earned in all
function AP.BookSays(list)
    if #list == 0 then
        return Voiced() and L["Nothing in my book under your name yet, friend. Post from here and I keep count."]
            or L["Nothing posted from here yet: what you post from the Market is counted, and what of it sells."]
    end
    local good, earned = 0, 0
    for _, e in ipairs(list) do
        if e.sale.kind == "keep" then good = good + 1 end
        earned = earned + (e.sale.earned or 0)
    end
    local text = (Voiced() and L["Your book, friend, best first: %d of %d sell well."]
        or L["Your sales, best first: %d of %d sell well."]):format(good, #list)
    if earned > 0 then text = text .. " " .. L["About %s earned in all."]:format(ns.MoneyColored(earned)) end
    return text
end

-- The tape: over the actions (`foot` up from the Market's bottom), its label at the left and the prices
-- beside it. They run by, right to left, round and round, where they are too many to fit and the game can
-- cut them off at the tape's ends; otherwise (and with Reduce animations) they stand still, cut short.
local function RunTape(text, foot)
    local t, label = view.tape, view.tapeLabel
    if text == "" or not ns.db.ahTicker then
        t:Hide(); label:Hide()
        t:SetScript("OnUpdate", nil)
        t.said = nil
        return
    end
    label:ClearAllPoints()
    label:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 12, foot + 3)
    t:ClearAllPoints()
    t:SetPoint("BOTTOMLEFT", label, "BOTTOMRIGHT", 10, -3)
    t:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -(SIDE + 2), foot)
    label:Show(); t:Show()
    local calm = ns.Calm and ns.Calm()
    if t.said == text and t.calm == calm then return end      -- the same prices: it runs on from where it was
    t.said, t.calm = text, calm
    local gap = "      "
    t.one:SetText(text .. gap)
    local round = t.one.GetStringWidth and t.one:GetStringWidth()
    local room = Measure(t, "GetWidth", 0)
    t.text:ClearAllPoints()
    t.text:SetPoint("LEFT", t, "LEFT", 0, 0)
    if t.clips and not calm and type(round) == "number" and round > 0 and room > 0 and round > room then
        t.text:SetWidth(round * 2 + 4)
        t.text:SetText(text .. gap .. text .. gap)
        -- (new prices on a tape that was running: it runs on from where it had got to, not from its start again)
        t.round, t.x, t.running = round, t.running and -((-(t.x or 0)) % round) or 0, true
        t.text:ClearAllPoints()
        t.text:SetPoint("LEFT", t, "LEFT", t.x, 0)
        t:SetScript("OnUpdate", ns.Protect(function(self, dt)
            self.x = self.x - (tonumber(dt) or 0) * AP.TAPE_SPEED
            if -self.x >= self.round then self.x = self.x + self.round end
            self.text:ClearAllPoints()
            self.text:SetPoint("LEFT", self, "LEFT", self.x, 0)
        end))
    else
        t.running = false
        t:SetScript("OnUpdate", nil)
        t.text:SetWidth(room > 0 and room or 560)
        t.text:SetText(text)
    end
end

-- Drawn again once where the actions came out on more lines (or fewer) than the rows were fitted to
function AP:Refresh()
    local per = self.perPage
    self:Draw()
    FitRows()
    if self.perPage ~= per and view and view:IsShown() then self:Draw() end
    local bags = view and view:IsShown() and AP.BagsSay()
    if bags then view.status:SetText(GOLD .. bags .. "|r") end
end

function AP:Draw()
    if not view or not view:IsShown() then return end
    local M = ns.Market
    local list, hidden
    local mode = AP.mode or "sell"
    if mode == "exchange" and not (ns.db.ahExchange and ns.Exchange) then mode = "sell"; AP.mode = mode end
    AP.book = mode == "book" or nil
    if mode == "exchange" and ns.Exchange.Playing() then AP.lessons = nil end   -- (a lesson played: its board)
    if mode == "exchange" then list, hidden = AP.lessons and ns.Exchange.Book() or ns.Exchange.List(), 0
    elseif mode == "book" then list, hidden = AP.Book(), 0
    elseif mode == "mine" then list, hidden = AP.Mine(), 0
    elseif mode == "buy" then list, hidden = ns.AuctionShop.List(), 0
    else list, hidden = AP.Sellable() end
    AP.list, AP.hidden = list, hidden
    -- keep the item you had chosen under the cursor when the list changes around it (an auction by its number)
    if AP.selected then
        for i, e in ipairs(list) do if (e.key or e.id) == AP.selected then AP.index = i; break end end
    end
    AP.index = math.max(1, math.min(AP.index, math.max(1, #list)))
    local chosen = list[AP.index]
    AP.chosen, AP.selected = chosen, chosen and (chosen.key or chosen.id) or nil
    if chosen and chosen.x then ns.Exchange.Chose(chosen.x.key) end     -- (a thin day: its lesson)
    if AP.sheet and not (chosen and chosen.id == AP.sheet.id and chosen.count > 0 and (mode == "sell" or mode == "book")) then
        AP.sheet = nil                                       -- (what it was for is gone, or another page is shown)
    end
    if AP.sheet then                                         -- the post sheet: your price, its chance and why
        chosen.advised, chosen.advisedWhy = chosen.price, chosen.why
        chosen.price = AP.sheet.price
        chosen.chance, chosen.odds = M.SellChance(chosen.id, chosen.price)
    end
    if not AP.sheet and view.sale then view.sale:Hide() end
    view.chips = AP.sheet and AP.CHIPS.sheet or AP.CHIPS[mode]
    view.tabs:SetWidth(0)
    view.tabs:SetText(AP.TabsText(mode))
    view.tabsWide = view.tabs.GetStringWidth and tonumber(view.tabs:GetStringWidth()) or nil
    AP.TabButtons(mode)
    FitMotto()
    FitRows()                                                -- (the actions as last laid out)
    local per = AP.perPage
    local pages = math.max(1, math.ceil(#list / per))
    AP.page = math.ceil(AP.index / per)
    local worth, seen = 0, 0
    for _, e in ipairs(list) do if e.worth then worth = worth + 1 end end
    for _ in pairs(ns.db.auction or {}) do seen = seen + 1 end
    local read = ns.db.auctionReadAt or 0
    local Shop = ns.AuctionShop
    local posting = Mouse() and L["Posting %s: set your price, how many and how long, then click the post button."]
        or L["Posting %s: set your price, how many and how long, then press A to post it."]
    view.status:SetText((AP.sheet and posting:format(ItemName(chosen)))
        or (mode == "exchange" and (AP.lessons and ns.Exchange.BookSays() or ns.Exchange.Says()))
        or (mode == "book" and AP.BookSays(list)) or (mode == "mine" and AP.MineSays(list))
        or (mode == "buy" and Shop.Says(list)) or AP.Sales(worth, #list - worth, #list))
    view.order:SetText(AP.Board(seen, read))
    -- the Buy page's search box on the note's line, where you are beside it
    local search = Shop and Shop.Bar and Shop.Bar(mode == "buy")
    view.keptNote:ClearAllPoints()
    if search then
        view.keptNote:SetPoint("LEFT", search, "RIGHT", 10, 0)
        view.keptNote:SetWidth(math.max(80, (AP.noteWide or 400) - Shop.BOX_W - 10))
    else
        view.keptNote:SetPoint("TOPLEFT", view.order, "BOTTOMLEFT", 0, -2)
        view.keptNote:SetWidth(AP.noteWide or 400)
    end
    view.keptNote:SetText((mode == "sell" and AP.Kept(hidden)) or (mode == "buy" and Shop.Where())
        or (mode == "exchange" and (GREY .. (ns.Exchange.Playing() and L["A practice board: nothing here touches your real account."]
            or L["Play money only: chits buy nothing outside this board."]) .. "|r")) or "")
    view.empty:SetText((mode == "exchange" and "")            -- (its lists are never empty: every lesson is listed)
        or (mode == "book" and L["Nothing posted from here yet."])
        or (mode == "mine" and L["None of yours are up, and you have no bids."]) or (mode == "buy" and "")
        or L["Nothing in your bags can be sold here."])
    if mode == "buy" then Shop.More(AP.index) end           -- (near the end of what was found: more of it)
    -- the tape: what you carry and sold, then the movers; made again when prices were read or your bags changed
    if mode == "sell" or not AP.bagIds then
        AP.bagIds = {}
        if mode == "sell" then for i, e in ipairs(list) do AP.bagIds[i] = e.id end end
    end
    local exchange = mode == "exchange"                       -- (the Exchange: its houses run by instead)
    local tapeKey = (exchange and ("x" .. ns.Exchange.Stamp() .. "|") or "") .. table.concat(AP.bagIds, ",") .. "|" .. (M.noted or 0) .. "|" .. M.Today()
    if tapeKey ~= AP.tapeKey then
        AP.tapeKey = tapeKey
        AP.tapeText = ns.db.ahTicker and (exchange and ns.Exchange.TapeText() or AP.TapeText(AP.Tape(AP.bagIds))) or ""
    end
    view.pageText:SetText(pages > 1 and ("%d / %d"):format(AP.page, pages) or "")
    AP.pages = pages
    for _, b in ipairs({ view.pageBack, view.pageOn }) do
        if pages > 1 then b:Show() else b:Hide() end
    end
    local pageW = view.pageText.GetStringWidth and tonumber(view.pageText:GetStringWidth()) or 0
    if pages > 1 then pageW = pageW + 40 end                   -- (and the arrows on each side)
    view.status:SetWidth(math.max(100, (AP.noteWide or 400) - math.max(60, pageW + 12)))
    for i, r in ipairs(AP.rows) do
        local at = (AP.page - 1) * per + i
        local e = i <= per and list[at] or nil
        r.entry, r.at = e, e and at or nil
        if e and (e.x or e.lesson or e.account) then           -- the Exchange: your account, a house, a lesson
            HouseRow(r, e)
            NameRoom(r)
            if at == AP.index then r.hl:Show() else r.hl:Hide() end
            r:Show()
        elseif e then
            local name, q = ItemName(e)
            r.icon:SetTexture(Icon(e))
            r.name:SetText(name .. (e.count > 0 and (GREY .. " x" .. e.count .. "|r") or ""))
            if q then r.name:SetTextColor(q.r, q.g, q.b) else r.name:SetTextColor(unpack(C.text)) end
            local good = e.worth
            if e.auction or e.bid or e.shop then             -- your auctions and bids; the house's goods
                local why, price, under
                if e.shop then name, why, price, under, good = Shop.Row(e, name)
                else name, why, price, under, good = AP.MineRow(e) end
                r.name:SetText(name)
                r.why:SetText(why)
                r.price:SetText(price)
                r.trend:SetText(under)
            elseif e.sale then                                   -- your sales: how it did, and for a good one what next
                local word, why, more = AP.SaleWords(e)
                r.why:SetText(word .. GREY .. "  " .. why .. (more and ("  ·  " .. more) or "") .. "|r")
                good = e.sale.kind == "keep"
            else
                r.why:SetText(AP.Reason(e))
            end
            if not (e.auction or e.bid or e.shop) then
                r.price:SetText(e.price and (ns.MoneyColored(e.price) .. GREY .. " " .. L["each"] .. "|r")
                    or (GREY .. L["no data"] .. "|r"))
                r.trend:SetText(TrendText(e.trend))
            end
            NameRoom(r)
            if good then r.mark:Show() else r.mark:Hide() end
            r.icon:SetAlpha(good and 1 or 0.6)
            if at == AP.index then r.hl:Show() else r.hl:Hide() end
            r:Show()
        else
            r:Hide()
        end
    end
    local quick = ns.db.ahStrategy
    ChipSays(view.strategy, quick and L["Quick sale"] or L["Patient"])
    ChipSays(view.duration, AP.DurationName(ns.db.ahDuration or AP.DURATION))
    ChipSays(view.scan, L["Read all prices"])
    ChipSays(view.kept, ns.db.ahShowKept and L["Hide kept"] or L["Show kept"], mode == "sell")
    ChipSays(view.pages, L["Pages"])                      -- (which: along the top, the one shown in gold)
    ChipSays(view.chartKind, ns.db.ahCandles and L["Line"] or L["Candles"])
    ChipSays(view.mark, (chosen and ns.db.ahSell and ns.db.ahSell[chosen.id]) and L["Unmark"] or L["Mark to sell"],
        chosen ~= nil and mode == "sell")
    ChipSays(view.leave, L["Back"])
    ChipSays(view.cancel, L["Cancel auction"], chosen ~= nil and AP.CanCancel(chosen))
    ChipSays(view.reread, L["Read again"])
    if mode == "buy" then AP.ShopChips(chosen) end
    if exchange then                                         -- the Exchange: trade, the lessons; or the trade sheet
        AP.ExchangeChips(chosen)
        if AP.said then view.status:SetText(RED .. AP.said .. "|r"); AP.said = nil end
        if chosen then view.empty:Hide() else view.empty:Show() end
        RunTape(AP.tapeText or "", 8 + LayoutBar(view.bar, view.chips) + 5)
        ShowHousePane(chosen)
        AP.Tip(nil)
        return
    end
    if not chosen then
        view.empty:Show()
        ChipSays(view.post, L["Post"], false)
        ChipSays(view.amount, L["%d of %d"]:format(0, 0), false)
        RunTape(AP.tapeText or "", 8 + LayoutBar(view.bar, view.chips) + 5)
        ShowPane(nil)
        AP.Tip(nil)
        return
    end
    view.empty:Hide()
    local amount = AP.Amount(chosen)
    ChipSays(view.amount, L["%d of %d"]:format(amount, chosen.count), chosen.count > 1)
    if chosen.price and chosen.count > 0 then
        local n, rest = AP.WillPost(chosen)
        if amount < chosen.count and rest == 0 then          -- fewer than you carry: how many of how many, each
            ChipSays(view.post, L["Post %d of %d for %s each"]:format(n, chosen.count, ns.MoneyColored(chosen.price)))
        elseif rest > 0 or n == 1 then                       -- one, or the older house in uneven stacks (the rest next)
            ChipSays(view.post, L["Post %d for %s"]:format(n, ns.MoneyColored(chosen.price * n)))
        else
            ChipSays(view.post, L["Post all %d for %s"]:format(n, ns.MoneyColored(chosen.price * n)))
        end
    else
        ChipSays(view.post, L["Post"], false)
    end
    local foot = 8 + LayoutBar(view.bar, view.chips) + 5
    RunTape(AP.tapeText or "", foot)
    if AP.sheet then                                         -- the post sheet, in the list's place
        for _, r in ipairs(AP.rows) do r:Hide() end
        view.keptNote:SetText("")
        ChipSays(view.price, L["Your price"] .. ": " .. ns.MoneyColored(chosen.price) .. " " .. L["each"])
        ChipSays(view.priceBig, L["Price by 10%"])
        ChipSays(view.sheetAmount, L["How many"] .. ": " .. L["%d of %d"]:format(amount, chosen.count), chosen.count > 1)
        ChipSays(view.saleDuration, L["How long"] .. ": " .. AP.DurationName(ns.db.ahDuration or AP.DURATION))
        ChipSays(view.advised, L["Suggested price"] .. (chosen.advised and (": " .. ns.MoneyColored(chosen.advised)) or ""),
            chosen.advised ~= nil and chosen.price ~= chosen.advised)
        ChipSays(view.salePost, view.post.label:GetText(), view.post.on)
        ChipSays(view.saleCancel, L["Cancel"])
        AP.DrawSale(chosen, foot + ((ns.db.ahTicker and (AP.tapeText or "") ~= "") and (TAPE_H + 4) or 0))
    elseif view.sale then
        view.sale:Hide()
    end
    local item = not chosen.cat and chosen or nil            -- (a kind of goods: no item to show)
    ShowPane((not AP.sheet) and item or nil)                 -- (the post sheet takes its place)
    AP.Tip(item)                                             -- after the pane: placed clear of its chart
end

---------------------------------------------------------------------------
-- Your auctions: what you have up, what sold, and what you bid on (the house's own lists, Sales.lua)
---------------------------------------------------------------------------
-- Every auction of yours, the sold ones first (their money waits in the mail), then the soonest to end; then
-- your bids. Each entry carries the house's record of it (auction or bid) and its key ("a:" or "b:" and its number).
function AP.Mine()
    local S = ns.AuctionSales
    local list = {}
    for _, o in ipairs(S.owned or {}) do
        list[#list + 1] = { id = o.id, key = "a:" .. o.aid, count = 0, known = o.name, link = o.link, auction = o }
    end
    table.sort(list, function(a, b)
        local x, y = a.auction, b.auction
        if (x.sold and true or false) ~= (y.sold and true or false) then return x.sold and true or false end
        local lx, ly = x.left or math.huge, y.left or math.huge
        if lx ~= ly then return lx < ly end
        return x.aid < y.aid
    end)
    for _, b in ipairs(S.bids or {}) do
        list[#list + 1] = { id = b.id, key = "b:" .. b.aid, count = 0, known = b.name, link = b.link, bid = b }
    end
    return list
end

-- The cheapest other seller's price when it is under yours, else nil and whether yours are the cheapest (nil:
-- not known, no price of others read)
function AP.Undercut(o)
    if not (o and o.each) or o.sold then return nil, nil end
    local rec = ns.db.auction and ns.db.auction[o.id]
    if not rec then return nil, nil end
    if rec.own then return nil, true end                      -- (only yours are up)
    if not rec.p then return nil, nil end
    if rec.p < o.each then return rec.p, false end
    return nil, true
end

-- How long a bid's auction has left, as the house says it: a span, not a time
AP.BANDS = { [0] = "under 30 min", "30 min to 2 h", "2 to 12 h", "over 12 h" }
function AP.BandText(band) return AP.BANDS[band] and L[AP.BANDS[band]] or "" end

function AP.CanCancel(e)
    return e and e.auction and not e.auction.sold and C_AuctionHouse and C_AuctionHouse.CancelAuction and true or false
end

-- A row of your auctions: its name, what it is doing, its price, the cheapest other seller, and whether all is well
function AP.MineRow(e)
    local money, S = ns.MoneyColored, ns.AuctionSales
    local name = ItemName(e)
    local o, b = e.auction, AP.MyBid(e)
    if o then
        name = name .. ((o.n or 1) > 1 and (GREY .. " x" .. o.n .. "|r") or "")
        if o.sold then
            return name, GREEN .. L["Sold"] .. "|r" .. GREY .. "  " .. L["the money comes by mail"] .. "|r",
                money(o.buyout or o.bid or 0), "", true
        end
        local left = S.LeftNow(o)
        local why = left and L["%s left"]:format(S.Left(left)) or ""
        if o.bid and o.bidder then why = why .. GREY .. "  ·  " .. L["bid %s"]:format(money(o.bid) .. GREY) .. "|r" end
        local low, cheapest = AP.Undercut(o)
        local under = (low and (RED .. L["undercut: %s"]:format(money(low) .. RED) .. "|r"))
            or (cheapest and (GREEN .. L["yours are the cheapest"] .. "|r")) or ""
        local price = o.each and (money(o.each) .. GREY .. " " .. L["each"] .. "|r") or (GREY .. L["bid only"] .. "|r")
        return name, why, price, under, cheapest and true or false
    end
    local state = (b.highest == true and (GREEN .. L["you are the highest bidder"] .. "|r"))
        or (b.highest == false and (RED .. L["outbid"] .. "|r")) or ""
    local band = AP.BandText(b.band)
    local why = state .. ((state ~= "" and band ~= "") and (GREY .. "  ·  |r") or "") .. GREY .. band .. "|r"
    return name, why, money(b.bid or 0) .. GREY .. " " .. L["your bid"] .. "|r",
        b.buyout and (GREY .. L["Buyout"] .. " " .. money(b.buyout) .. "|r") or "", b.highest == true
end

-- The pane's table for an auction or a bid of yours: a row a fact
function AP.MineRows(e)
    local money, S = ns.MoneyColored, ns.AuctionSales
    local o, b = e.auction, AP.MyBid(e)
    if o then
        local low, cheapest = AP.Undercut(o)
        local left = S.LeftNow(o)
        return ns.Rows({
            { L["Quantity"], o.n or 1 },
            { L["Buyout each"], o.each and money(o.each) or nil },
            { L["Buyout in all"], ((o.n or 1) > 1 and o.buyout) and money(o.buyout) or nil },
            { L["Highest bid"], (o.bid and o.bidder) and money(o.bid) or nil },
            { L["Time left"], o.sold and L["Sold"] or (left and S.Left(left)) or nil, o.sold and "good" or nil },
            { L["Cheapest other seller"], (low and money(low)) or (cheapest and L["yours are the cheapest"]) or nil,
              low and "bad" or "good" },
        })
    end
    return ns.Rows({
        { L["Your bid"], b.bid and money(b.bid) or nil },
        { L["Least next bid"], (b.highest == false and b.min) and money(b.min) or nil },
        { L["Buyout"], b.buyout and money(b.buyout) or nil },
        { L["Time left"], AP.BandText(b.band) },
        { L["Highest bidder"], (b.highest == true and L["you"]) or (b.highest == false and L["someone else"]) or nil,
          b.highest == true and "good" or "bad" },
    })
end

-- Your own bid on an entry: a record of yours, never the house's goods' bid price (a number on those)
function AP.MyBid(e) return type(e) == "table" and type(e.bid) == "table" and e.bid or nil end
-- An entry of yours: an auction you posted or a bid you made
function AP.IsMine(e) return type(e) == "table" and (e.auction ~= nil or AP.MyBid(e) ~= nil) end

-- What to do about one of yours, and why
function AP.MineWhy(e)
    local o, b = e.auction, AP.MyBid(e)
    if o then
        if o.sold then return L["It sold. The money comes to your mailbox, less the house's cut; nothing to do here."] end
        local low, cheapest = AP.Undercut(o)
        if low then
            return L["Another seller asks %s, under your %s, and buyers take the cheapest first. Cancel and post it again under theirs if that is worth losing the deposit; or wait, and yours sell once theirs have."]:format(
                ns.MoneyColored(low), ns.MoneyColored(o.each))
        end
        if cheapest then return L["Yours are the cheapest up, so buyers see them first: leave them up."] end
        if Mouse() then
            return L["No other seller's price read yet: read all prices to see whether anyone asks less."]
        end
        return L["No other seller's price read yet: read all prices (LB) to see whether anyone asks less."]
    end
    if not b then return nil end
    if b.highest == true then
        return L["You are the highest bidder: if no one bids more before it ends, it comes to you by mail."]
    elseif b.highest == false then
        return L["Someone bid more, and your money comes back by mail. Bid again only if it is still worth it to you."]
    end
    return L["Your bid stands until someone bids more or the auction ends."]
end

-- The header over your auctions: how many are up, sold and bid on, and how many were undercut
function AP.MineSays(list)
    local S = ns.AuctionSales
    if not (C_AuctionHouse and C_AuctionHouse.QueryOwnedAuctions) then
        return L["This client's auction house cannot list your auctions here."]
    end
    if not S.owned then return L["Reading your auctions..."] end
    if #list == 0 then return L["None of yours are up, and you have no bids."] end
    local up, sold, bids, under = 0, 0, 0, 0
    for _, e in ipairs(list) do
        if e.bid then bids = bids + 1
        elseif e.auction.sold then sold = sold + 1
        else
            up = up + 1
            if AP.Undercut(e.auction) then under = under + 1 end
        end
    end
    local text = L["Your auctions: %d up, %d sold. Your bids: %d."]:format(up, sold, bids)
    if under > 0 then text = text .. " " .. RED .. L["Undercut by another seller: %d."]:format(under) .. "|r" end
    return text
end

-- Cancel one of yours: asked first, in a window of ours (the deposit is lost, and the house may charge for it)
function AP:AskCancel()
    local e = self.chosen
    if not AP.CanCancel(e) then return false end
    local o = e.auction
    ns.Dialog.Define("CCHUD_AH_CANCEL", {
        text = "%s\n\n%s",
        button1 = L["Cancel auction"], button2 = L["Keep it up"],
        Footer = function()
            local AH = C_AuctionHouse
            if not AH.GetCancelCost then return nil end
            local ok, cost = pcall(AH.GetCancelCost, o.aid)
            cost = ok and not ns.IsSecret(cost) and tonumber(cost) or nil
            if cost and cost > 0 then return L["Cancelling costs %s."]:format(ns.MoneyColored(cost)) end
        end,
        OnAccept = function() AP.Cancel(o) end,
    })
    return ns.Dialog.Show("CCHUD_AH_CANCEL",
        L["Cancel your auction of %s?"]:format(ItemName(e) .. ((o.n or 1) > 1 and (" x" .. o.n) or "")),
        L["It comes back to you by mail; the deposit is not given back."])
end

function AP.Cancel(o)
    local AH = C_AuctionHouse
    if not (AH and AH.CancelAuction) then return false end
    local ok, err = pcall(AH.CancelAuction, o.aid)
    ns.AuctionSales.Log("cancel auction %d (%s x%d): %s", o.aid, tostring(o.name), o.n or 1,
        ok and "asked" or ("refused: " .. tostring(err)))
    if ok then
        ns.Say(L["Cancelled: it comes back to you by mail."])
        C_Timer.After(0.5, function() ns.AuctionSales.Ask() end)
    else
        ns.Error(err)
    end
    return ok
end

-- Ask the house for your auctions and bids again (the page follows when it answers)
function AP:Reread()
    local S = ns.AuctionSales
    S.Ask()
    S.AskBids()
    self:Refresh()
end

---------------------------------------------------------------------------
-- The post sheet: A on one of your bags' items. Before it goes up you set its price (the d-pad left and right a
-- little, LB and RB by a tenth), how many (up and down) and how long (Y); X goes back to the suggested price;
-- A posts it, B closes the sheet. Beside it, at the price you set: the deposit, the house's cut, what you get,
-- what a vendor pays, the cheapest other seller and the chance it sells, with why.
---------------------------------------------------------------------------
function AP:Sheet()
    local e = self.chosen
    if not (e and e.price and e.count > 0 and e.bag) then                 -- (said in the debug report: why not)
        ns.Note("market: no post sheet for %s (price %s, count %s, bag %s)", tostring(e and (e.name or e.id)),
            tostring(e and e.price), tostring(e and e.count), tostring(e and e.bag))
        return false
    end
    ns.Note("market: post sheet for %s", tostring(e.name or e.id))
    AP.sheet = { id = e.id, price = math.max(1, math.floor(e.price + 0.5)) }
    self:Refresh()
    return true
end

function AP:CloseSheet()
    AP.sheet = nil
    self:Refresh()
end

-- A step of the price: about 1% of it (10% with `big`), as a coin a person would type (1, 2 or 5 of a size)
AP.STEPS = { 1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 20000, 50000, 100000, 200000, 500000 }
function AP.PriceStep(price, big)
    local want, step = price * (big and 0.1 or 0.01), 1
    for _, s in ipairs(AP.STEPS) do if s <= want then step = s end end
    return step
end

-- The price one step up or down: on a whole number of steps, so presses land on round coins
function AP:Price(way, big)
    local s = AP.sheet
    if not s then return false end
    local step = AP.PriceStep(s.price, big)
    local p = way > 0 and (math.floor(s.price / step) + 1) * step or (math.ceil(s.price / step) - 1) * step
    s.price = math.max(1, p)
    self:Refresh()
    return true
end

function AP:Advised()
    local e = self.chosen
    if not (AP.sheet and e and e.advised) then return false end
    AP.sheet.price = math.max(1, math.floor(e.advised + 0.5))
    self:Refresh()
    return true
end

-- What the house keeps as a deposit for this post (given back when it sells), as the house reckons it; nil when
-- this client cannot say
function AP.DepositFor(e, n, dur)
    local AH = C_AuctionHouse
    if not (Newer() and e.bag and e.slot) then return nil end
    local loc = ItemLocation:CreateFromBagAndSlot(e.bag, e.slot)
    local okS, status = pcall(AH.GetItemCommodityStatus, loc)
    local commodity = okS and Enum and Enum.ItemCommodityStatus and status == Enum.ItemCommodityStatus.Commodity
    local ok, d
    if commodity and AH.CalculateCommodityDeposit then ok, d = pcall(AH.CalculateCommodityDeposit, e.id, dur, n)
    elseif not commodity and AH.CalculateItemDeposit then ok, d = pcall(AH.CalculateItemDeposit, loc, dur, n) end
    if not ok or ns.IsSecret(d) then return nil end
    return tonumber(d)
end

AP.CUT = 0.05                                               -- what the house keeps of a sale
-- The cheapest other seller's price, or nil (and whether only yours are up)
local function Others(id)
    local rec = ns.db.auction and ns.db.auction[id]
    if not rec then return nil, false end
    if rec.own then return nil, true end
    return rec.p, false
end

function AP.SheetRows(e)
    local money = ns.MoneyColored
    local n = AP.Amount(e)
    local all = e.price * n
    local get = math.floor(all * (1 - AP.CUT) + 0.5)
    local vendor = ns.Market.Vendor(e.id)
    local low = Others(e.id)
    local dep = AP.DepositFor(e, n, ns.db.ahDuration or AP.DURATION)
    local pct = e.chance and math.floor(e.chance * 100 + 0.5)
    return ns.Rows({
        { L["Your price"], money(e.price) .. " " .. L["each"] },
        { L["In all"], n > 1 and money(all) or nil },
        { L["How long"], AP.DurationName(ns.db.ahDuration or AP.DURATION) },
        { L["Deposit"], dep and money(dep) or nil },
        { L["The house's cut"], money(math.floor(all * AP.CUT + 0.5)) },
        { L["You get if it sells"], money(get), "good" },
        { L["A vendor pays"], vendor and money(vendor * n) or nil, (vendor and vendor * n >= get) and "bad" or "muted" },
        { L["Cheapest other seller"], low and money(low) or nil, (low and e.price > low) and "warn" or "good" },
        { L["Chance to sell"], pct and (pct .. "%") or nil,
          pct and (pct >= 60 and "good" or pct >= 35 and "warn" or "bad") or nil },
    })
end

-- Why your price stands where it does: against the cheapest other seller, a vendor and a merchant; the deposit;
-- and what was suggested, with its reason (what moved the chance is in the facts above it)
function AP.SheetWhy(e)
    local money, M = ns.MoneyColored, ns.Market
    local lines = {}
    local low, only = Others(e.id)
    if low and e.price < low then
        lines[#lines + 1] = L["Under the cheapest other seller (%s): buyers see yours first."]:format(money(low))
    elseif low and e.price == low then
        lines[#lines + 1] = L["The same as the cheapest other seller: buyers take either."]
    elseif low then
        lines[#lines + 1] = L["Over the cheapest other seller (%s): yours sell once theirs have, if buyers wait that long."]:format(money(low))
    elseif only then
        lines[#lines + 1] = L["Only yours are up: no one sells it cheaper, but few buyers come looking."]
    else
        lines[#lines + 1] = L["No other seller's price read yet: read all prices first, on your bags."]
    end
    local vendor = M.Vendor(e.id)
    if vendor and e.price * (1 - AP.CUT) <= vendor then
        lines[#lines + 1] = L["After the house's cut you get no more than a vendor pays (%s each): the vendor is the better buyer."]:format(money(vendor))
    end
    local merchant = M.MerchantPrice and M.MerchantPrice(e.id)
    if merchant and e.price >= merchant * 0.98 then
        lines[#lines + 1] = L["A merchant sells it for %s: few pay more than that here."]:format(money(merchant))
    end
    local dep = AP.DepositFor(e, AP.Amount(e), ns.db.ahDuration or AP.DURATION)
    if dep and dep > 0 then
        lines[#lines + 1] = L["The deposit, %s, comes back if it sells and is lost if it does not."]:format(money(dep))
    end
    if e.advised and e.advised ~= e.price then
        lines[#lines + 1] = GREY .. L["Suggested: %s (%s)."]:format(money(e.advised) .. GREY, tostring(e.advisedWhy or "")) .. "|r"
    end
    return table.concat(lines, "\n")
end

-- The Buy page's actions, as the chosen line has them
function AP.ShopChips(e)
    local Shop, money = ns.AuctionShop, ns.MoneyColored
    local open, on = L["Open"], e ~= nil
    if e and e.shop == "result" then open = L["See its auctions"]
    elseif e and e.shop == "tier" then
        local cost, n = Shop.Cost(Shop.amount or 1)
        open, on = L["Buy %d for %s"]:format(n, money(cost)), n > 0 and not e.own
    elseif e and e.shop == "lot" then
        open, on = e.buyout and L["Buy out for %s"]:format(money(e.buyout)) or L["Buy out"], (e.buyout and not e.own) and true or false
    end
    ChipSays(view.open, open, on)
    local most = 0
    for _, x in ipairs(Shop.lots or {}) do if not x.own then most = x.through or 0 end end
    ChipSays(view.buyAmount, L["%d of %d"]:format(math.min(Shop.amount or 1, most), most),
        Shop.level == "item" and Shop.commodity and most > 1)
    ChipSays(view.bid, (e and e.min) and L["Bid %s"]:format(money(e.min)) or L["Bid"], Shop.CanBid(e))
    ChipSays(view.find, L["Search"])
    ChipSays(view.fav, Shop.IsFavourite(e) and L["Remove favourite"] or L["Add favourite"], Shop.ItemOf(e) ~= nil)
end

-- The list changed under the cursor (a step in or out on the Buy page): it starts at the top
function AP:Fresh()
    self.index, self.selected = 1, nil
    self:Refresh()
end

---------------------------------------------------------------------------
-- Choosing
---------------------------------------------------------------------------
-- The page before (-1) or after (1) of a long list: the cursor on its first line, round from the last to the first
function AP:TurnPage(way)
    local per, pages = self.perPage or 1, self.pages or 1
    if pages <= 1 then return end
    local page = ((self.page or 1) - 1 + way) % pages + 1
    self:Choose((page - 1) * per + 1)
end

function AP:Choose(at)
    local n = #(self.list or {})
    if n == 0 then return end
    self.index = math.max(1, math.min(n, at))
    local e = self.list[self.index]
    self.selected = e.key or e.id
    if self.mode == "buy" then ns.AuctionShop.Chose(e) end  -- (a price step: as many as are up to it)
    self:Refresh()
end

function AP:Strategy()
    ns.db.ahStrategy = not ns.db.ahStrategy
    self:Refresh()
end

function AP:Duration()
    ns.db.ahDuration = (ns.db.ahDuration or AP.DURATION) % 3 + 1
    AP.GameDuration(ns.db.ahDuration)
    ns.AuctionSales.Log("duration chosen: %d (%s)", ns.db.ahDuration, AP.DurationName(ns.db.ahDuration))
    self:Refresh()
end

-- What you keep: listed too, or left out (the default). The item you had chosen stays chosen when it is still
-- listed; otherwise the cursor stays where it was.
function AP:ShowKept()
    ns.db.ahShowKept = not ns.db.ahShowKept
    self:Refresh()
end

-- Mark the chosen item to sell here whatever the advice says (a pet you could learn, a potion you could drink),
-- or take the mark off (R3)
function AP:Mark()
    local e = self.chosen
    if not e then return end
    ns.db.ahSell = ns.db.ahSell or {}
    local name = ItemName(e)
    if ns.db.ahSell[e.id] then
        ns.db.ahSell[e.id] = nil
        ns.Say(L["%s: no longer marked for the auction house"]:format(name))
    else
        ns.db.ahSell[e.id] = true
        ns.Say(L["%s: marked to sell at the auction house"]:format(name))
    end
    self:Refresh()
end

-- How many of the chosen item to post: one fewer (way -1) or one more
function AP:Amounts(way)
    if not self.chosen then return end
    AP.Step(self.chosen, way)
    self:Refresh()
end

-- The pages there are: the Exchange's too, while it is switched on
function AP.Modes()
    if ns.db.ahExchange and ns.Exchange then return { "buy", "sell", "mine", "book", "exchange" } end
    return AP.MODES
end

-- The pages: the one `way` (1 or -1) from `mode`, round from the last to the first
function AP.Next(mode, way)
    local at, modes = 1, AP.Modes()
    for i, m in ipairs(modes) do if m == mode then at = i end end
    return modes[(at - 1 + way) % #modes + 1]
end

-- A trade on the Exchange ("Buy" or "Sell" a share of a house): what stops it is said along the top
-- The trade sheet of the Exchange: the trade the sheet holds (asked of Exchange.lua; what stops it is said along
-- the top), the next kind of trade, how many; and using a put
function AP:Trade()
    local t = AP.xsheet
    if not t then return end
    local ok, why = ns.Exchange.Trade(t.how, t.key, t.n)
    if ok then AP.xsheet = nil else AP.said = why end
    self:Refresh()
end

function AP:TradeKind()
    local t, X = AP.xsheet, ns.Exchange
    if not t then return end
    local h, at = X.BY[t.key], 1
    for i, how in ipairs(X.HOWS) do if how == t.how then at = i end end
    for step = 1, #X.HOWS do
        local how = X.HOWS[(at - 1 + step) % #X.HOWS + 1]
        local shown = (how == "buy") or (how == "sell" and X.Held(t.key) > 0) or (how == "cover" and X.Short(t.key) ~= nil)
            or (not h.coin and (how == "short" or how == "put" or how == "putlow"))
        if shown then t.how = how; break end
    end
    if t.how == X.HOWS[at] then AP.said = L["Buying is the only trade open here."] end
    t.n = math.min(t.n, X.Most(t.how, t.key) or t.n)
    self:Refresh()
end

-- Leave a lesson's level: back to the lessons, the cursor on the one you played
function AP:LeaveLevel()
    local X = ns.Exchange
    local level = X.Level()
    X.Leave()
    AP.lessons, AP.xsheet = true, nil
    self.index, self.selected = 1, level and ("l:" .. level.key) or nil
    self:Refresh()
end

function AP:UsePut(at)
    local ok, why = ns.Exchange.UsePut(at)
    if not ok then AP.said = why end
    self:Refresh()
end

AP.PAGE_NAMES = { buy = "Buy", sell = "Your bags", mine = "Your auctions", book = "Your sales", exchange = "Exchange" }
function AP.PageName(mode) return L[AP.PAGE_NAMES[mode] or "Your bags"] end

-- Along the top: every page by name, the one shown in gold
-- The pages' names along the top are buttons: one laid over each name, from the right edge (the line is
-- right-aligned), with a controller as much as with a mouse.
function AP.TabButtons(mode)
    AP.tabs = AP.tabs or {}
    for _, b in pairs(AP.tabs) do b:Hide() end
    local function Width(text)
        view.tabMeasure:SetText(text)
        local w = view.tabMeasure.GetStringWidth and tonumber(view.tabMeasure:GetStringWidth())
        return (w and w > 0) and w or 8 * #text
    end
    local modes, after, gap = AP.Modes(), 0, Width("  ·  ")
    for i = #modes, 1, -1 do
        local m = modes[i]
        local b = AP.tabs[m]
        if not b then
            b = CreateFrame("Button", nil, view)
            b.over = b:CreateTexture(nil, "BACKGROUND")      -- (a soft light behind the name under the cursor)
            b.over:SetAllPoints(b)
            b.over:SetColorTexture(BRASS[1], BRASS[2], BRASS[3], 0.2)
            b.over:Hide()
            b:SetScript("OnEnter", ns.Protect(function(self) self.over:Show() end))
            b:SetScript("OnLeave", ns.Protect(function(self) self.over:Hide() end))
            b:SetScript("OnClick", ns.Protect(function()
                if AP.mode == m then return end
                AP.sheet = nil
                AP:Page(1, m)
            end))
            AP.tabs[m] = b
        end
        local w = Width(AP.PageName(m))
        b:ClearAllPoints()
        b:SetPoint("TOPRIGHT", view.tabs, "TOPRIGHT", -after, 5)           -- (as tall as the words, and a little)
        b:SetPoint("BOTTOMRIGHT", view.tabs, "BOTTOMRIGHT", -after, -5)
        b:SetWidth(w)
        b:Show()
        after = after + w + gap
    end
end

function AP.TabsText(mode)
    local parts = {}
    for i, m in ipairs(AP.Modes()) do
        parts[i] = (m == mode and GOLD or GREY) .. AP.PageName(m) .. "|r"
    end
    return table.concat(parts, GREY .. "  ·  |r")
end

-- Go to a page (the triggers: the one before, the one after; or by its name). The cursor starts at its top;
-- your auctions and bids are asked of the house afresh.
function AP:Page(way, to)
    AP.mode = to or AP.Next(AP.mode or "sell", way or 1)
    AP.book = AP.mode == "book" or nil
    AP.lessons, AP.xsheet = nil, nil                         -- (the Exchange opens on its houses)
    if ns.Exchange then ns.Exchange.Leave() end              -- (and a lesson played is left)
    self.index, self.selected = 1, nil
    if AP.mode == "mine" then self:Reread() return end
    self:Refresh()
end

-- Your bags or your sales, from either (the older way in: kept for the key binding's sake)
function AP:Mode()
    self:Page(nil, AP.mode == "book" and "sell" or "book")
end

-- The price chart: a candle for each day you visited, or the line of a month's lowest prices
function AP:ChartKind()
    ns.db.ahCandles = not ns.db.ahCandles
    self:Refresh()
end

-- A controller button while the Market is up: true when it was ours
function AP:Pad(button)
    if not (view and view:IsShown()) then return false end
    if button == "ESCAPE" then button = "PAD2" end            -- (the keyboard's way back)
    ns.Note("market: button %s", tostring(button))
    local mode = AP.mode or "sell"
    if AP.xsheet and mode == "exchange" then                 -- the Exchange's trade sheet
        local t = AP.xsheet
        if button == "PAD1" then self:Trade()
        elseif button == "PAD4" then self:TradeKind()
        elseif button == "PADDLEFT" or button == "PADDRIGHT" then
            t.n = ns.Exchange.Step(t.n, button == "PADDRIGHT" and 1 or -1)
            t.n = math.min(t.n, ns.Exchange.Most(t.how, t.key) or t.n)   -- (never more than you hold or owe)
            self:Refresh()
        elseif button == "PAD2" then AP.xsheet = nil; self:Refresh()
        elseif button == "PADLTRIGGER" then AP.xsheet = nil; self:Page(-1)
        elseif button == "PADRTRIGGER" then AP.xsheet = nil; self:Page(1)
        elseif button == "PADDUP" or button == "PADDDOWN" then return true   -- (the sheet holds its house)
        else return false end
        return true
    end
    if AP.sheet then                                         -- the post sheet
        if button == "PADDLEFT" then self:Price(-1)
        elseif button == "PADDRIGHT" then self:Price(1)
        elseif button == "PADLSHOULDER" then self:Price(-1, true)
        elseif button == "PADRSHOULDER" then self:Price(1, true)
        elseif button == "PADDUP" then self:Amounts(1)
        elseif button == "PADDDOWN" then self:Amounts(-1)
        elseif button == "PAD1" then self:Post()
        elseif button == "PAD3" then self:Advised()
        elseif button == "PAD4" then self:Duration()
        elseif button == "PAD2" then self:CloseSheet()
        elseif button == "PADLTRIGGER" then AP.sheet = nil; self:Page(-1)
        elseif button == "PADRTRIGGER" then AP.sheet = nil; self:Page(1)
        else return false end
        return true
    end
    if button == "PADDUP" then self:Choose(self.index - 1)
    elseif button == "PADDDOWN" then self:Choose(self.index + 1)
    elseif button == "PADLTRIGGER" then self:Page(-1)
    elseif button == "PADRTRIGGER" then self:Page(1)
    elseif button == "PAD2" then
        if mode == "buy" and ns.AuctionShop.Up() then self:Fresh()
        elseif mode == "exchange" and ns.Exchange.Playing() then self:LeaveLevel()   -- (a lesson played: its list)
        elseif mode == "exchange" and AP.lessons then       -- (the lessons: back to the board)
            AP.lessons = nil
            self.index, self.selected = 1, nil
            self:Refresh()
        else self:HideView() end
    elseif button == "PADLSHOULDER" then ns.Market:Scan()
    elseif mode == "buy" then                                -- the house's goods
        local Shop, e = ns.AuctionShop, self.chosen
        if button == "PAD1" then
            local into = e and (e.shop == "cat" or e.shop == "result")
            if Shop.Act(e) and into then self:Fresh() end
        elseif button == "PAD3" then Shop.AskBid(e)
        elseif button == "PAD4" then Shop.Type()
        elseif button == "PADRSHOULDER" then if Shop.Favourite(e) then self:Refresh() end
        elseif button == "PADDLEFT" then if Shop.Amount(-1) then self:Refresh() end
        elseif button == "PADDRIGHT" then if Shop.Amount(1) then self:Refresh() end
        else return false end
    elseif mode == "exchange" then                           -- the Exchange: A trades (or uses a put), Y the lessons;
        local e, X = self.chosen, ns.Exchange                -- in the lessons A plays one; in one, X rings its bell
        local level = X.Level()
        if button == "PAD1" then
            if AP.lessons then
                if e and e.level and X.Play(e.lesson.key) then
                    AP.lessons = nil
                    self.index, self.selected = 1, nil
                    self:Refresh()
                end
            elseif level and level.done then                 -- (over: once more from its start)
                X.Play(level.key)
                self.index, self.selected = 1, nil
                self:Refresh()
            elseif e and e.put then self:UsePut(e.at)
            elseif e and e.x then
                AP.xsheet = { key = e.x.key, n = 1,
                              how = (e.holding == "shares" and "sell") or (e.holding == "short" and "cover") or "buy" }
                self:Refresh()
            end
        elseif button == "PAD3" and level then
            local ok, why = X.RingLevel()
            if not ok then AP.said = why end
            self:Refresh()
        elseif button == "PAD4" then
            if level then self:LeaveLevel()
            else
                AP.lessons = not AP.lessons or nil
                self.index, self.selected = 1, nil
                self:Refresh()
            end
        else return false end
    elseif mode == "mine" then                               -- your auctions: A cancels (asked first), X reads again
        if button == "PAD1" then self:AskCancel()
        elseif button == "PAD3" then self:Reread()
        else return false end
    elseif mode == "book" then                               -- your sales: A posts what you carry of one
        if button == "PAD1" then self:Sheet() else return false end
    elseif button == "PADDLEFT" then self:Amounts(-1)
    elseif button == "PADDRIGHT" then self:Amounts(1)
    elseif button == "PAD1" then self:Sheet()
    elseif button == "PAD3" then self:Strategy()
    elseif button == "PAD4" then self:Duration()
    elseif button == "PADRSHOULDER" then self:ShowKept()
    elseif button == "PADRSTICK" then self:Mark()
    else return false end
    return true
end

---------------------------------------------------------------------------
-- Posting (your press; the game requires one): every one you carry of the chosen item.
--   newer auction house: a commodity is one post of the whole quantity at a price each (the game gathers it
--   from all your stacks); any other item, one post of the quantity, priced each, the game making an auction
--   of each.
--   older one: one press posts `stacks` auctions of `size` (AP.Plan), the buyout per auction; the item in the
--   sell slot is its biggest stack, the game takes the rest from your bags.
---------------------------------------------------------------------------
local function Ledger(e, n, lots)
    local db = ns.db
    db.ahLedger = db.ahLedger or {}
    local rec = db.ahLedger[e.id]
    if not rec then
        local known = 0
        for _ in pairs(db.ahLedger) do known = known + 1 end
        if known >= MAX_LEDGER then return end
        rec = { posted = 0, sold = 0, back = 0, v = 2 }
        db.ahLedger[e.id] = rec
    end
    rec.v = 2
    rec.posted = (rec.posted or 0) + n
    rec.lots = (rec.lots or 0) + (lots or 1)
    rec.asked = (rec.asked or 0) + (e.price or 0) * n       -- (what a sale of it earns is reckoned from these)
    rec.al = (rec.al or 0) + (lots or 1)
    rec.name = ItemName(e)
    rec.t = time and time() or 0
end

function AP:Post()
    local e = self.chosen
    if not (e and e.price and e.count > 0 and e.bag) then return false end   -- (your sales: none on you to post)
    local dur = ns.db.ahDuration or AP.DURATION
    local AH = C_AuctionHouse
    local ok, err, n, lots
    if Newer() then
        local loc = ItemLocation:CreateFromBagAndSlot(e.bag, e.slot)
        local okS, status = pcall(AH.GetItemCommodityStatus, loc)
        local commodity = okS and Enum and Enum.ItemCommodityStatus and status == Enum.ItemCommodityStatus.Commodity
        n = AP.Amount(e)
        lots = commodity and 1 or n                          -- (any other item: an auction of each)
        if commodity then
            ok, err = pcall(AH.PostCommodity, loc, dur, n, e.price)
        else
            ok, err = pcall(AH.PostItem, loc, dur, n, nil, e.price)
        end
    elseif PostAuction and ClickAuctionSellItemButton then
        local size, stacks = AP.Plan(e)
        n, lots = size * stacks, stacks
        ClearCursor()
        local pickup = (C_Container and C_Container.PickupContainerItem) or PickupContainerItem
        pickup(e.bag, e.slot)
        ClickAuctionSellItemButton()
        ClearCursor()
        local buyout = e.price * size
        ok, err = pcall(PostAuction, math.floor(buyout * 0.9), buyout, dur, size, stacks)
    else
        ns.Say(L["This client's auction house cannot be posted to from here."])
        return false
    end
    -- what this post was, and why its price: proven against the house's own word on it (Sales.lua)
    local low, at = ns.Market.Auction(e.id)
    local rec = ns.db.auction and ns.db.auction[e.id]
    ns.AuctionSales.Log("post %s x%d in %d auctions at %s each, duration %d (%s), %s; cheapest other seller %s read %s, theirs up %s, yours %s%s; merchant %s, vendor %s; chance %s: %s",
        tostring(ItemName(e)), n or 0, lots or 0, ns.Money(e.price), dur, AP.DurationName(dur)
            .. ((e.advised and e.advised ~= e.price) and (", suggested " .. ns.Money(e.advised)) or ""),
        ok and "posted" or ("refused: " .. tostring(err)), low and ns.Money(low) or "-", at and ns.Market.Ago(at) or "-",
        tostring(rec and rec.n), tostring(rec and rec.mine), (rec and rec.own) and " (only yours)" or "",
        ns.Market.MerchantPrice(e.id) and ns.Money(ns.Market.MerchantPrice(e.id)) or "-",
        ns.Market.Vendor(e.id) and ns.Money(ns.Market.Vendor(e.id)) or "-", tostring(e.chance), tostring(e.why))
    if ok then
        ns.AuctionSales.Posted(e.id, ItemName(e), lots, lots == 1 and n or math.max(1, math.floor(n / math.max(1, lots))),
            e.price, dur)
        ns.Say(L["Posted %d for %s."]:format(n, ns.MoneyColored(e.price * n)))
        self.posted = (self.posted or 0) + 1
        AP.sheet = nil                                       -- (posted: the sheet closes)
        Ledger(e, n, lots)
        C_Timer.After(0.5, function() AP:Refresh() end)
    else
        ns.Error(err)
    end
    return ok
end

-- A sale or a return, as an older client says it in the chat (Sales.lua counts them now, by the auction)
function AP.Sold(msg) return ns.AuctionSales.Chat(msg) end
AP.Expired = AP.Sold

-- The game's own auction house remembers the length last chosen in it (a setting of the game's, where this
-- client has it): set to ours, so both windows agree
AP.DURATION_CVAR = "auctionHouseDurationDropdown"
function AP.GameDuration(d)
    local get = C_CVar and C_CVar.GetCVar or GetCVar
    local set = C_CVar and C_CVar.SetCVar or SetCVar
    if not (get and set) then return nil end
    local ok, was = pcall(get, AP.DURATION_CVAR)
    if not ok or was == nil then return nil end
    if tostring(was) ~= tostring(d) then pcall(set, AP.DURATION_CVAR, tostring(d)) end
    return was
end

---------------------------------------------------------------------------
-- The Broker's greeting: one short line of the game's own goblin voices when the Market opens (not again
-- within a minute). Nothing is shipped: the sound kits are the game's.
---------------------------------------------------------------------------
function AP:Greet()
    if not ns.db.ahVoice or not Voiced() or not PlaySound then return nil end      -- (quiet: the narrative is off)
    local now = (GetTime and GetTime()) or (time and time()) or 0
    if self.greetedAt and now - self.greetedAt < AP.GREET_AGAIN then return nil end
    for _, kit in ipairs(AP.VOICE) do
        local ok, willPlay = pcall(PlaySound, kit, "Dialog")
        if ok and willPlay ~= false then                     -- (a client without that kit says false)
            self.greetedAt = now
            return kit
        end
    end
    return nil
end

---------------------------------------------------------------------------
-- With the auction house
---------------------------------------------------------------------------
-- Where the Market goes: AP.WIDE by AP.TALL of the screen (at least LEAST_W by LEAST_H, never more than the
-- screen) in its middle; over the house, grown to cover the house and its tabs wherever they would show round it.
-- -> left, bottom, right, top, in UIParent's units
function AP.Place(house)
    local sw, sh = Measure(UIParent, "GetWidth", 1024), Measure(UIParent, "GetHeight", 768)
    if sw < 320 or sh < 240 then sw, sh = 1024, 768 end      -- (no screen worth the name: as the Field Guide does)
    local w = math.min(sw - 16, math.max(AP.LEAST_W, math.floor(sw * AP.WIDE)))
    local h = math.min(sh - 16, math.max(AP.LEAST_H, math.floor(sh * AP.TALL)))
    local l, b = math.floor((sw - w) / 2), math.floor((sh - h) / 2)
    local r, t = l + w, b + h
    if house then
        local k = Measure(house, "GetEffectiveScale", 1) / Measure(UIParent, "GetEffectiveScale", 1)
        local hl, hr = Measure(house, "GetLeft"), Measure(house, "GetRight")
        local hb, ht = Measure(house, "GetBottom"), Measure(house, "GetTop")
        if hl and hr and hb and ht then
            l, r = math.max(0, math.min(l, hl * k - 4)), math.min(sw, math.max(r, hr * k + 4))
            b, t = math.max(0, math.min(b, hb * k - 40)), math.min(sh, math.max(t, ht * k + 4))   -- (tabs under it)
        end
    end
    return l, b, r, t
end

-- The Market over the house (or by itself in the middle of the screen, away from one)
function AP:ShowView()
    if not ns.db.ahPanel then return end
    if not view then BuildView() end
    local house = HouseFrame()
    if not (house and house.IsShown and house:IsShown()) then house = nil end
    view:ClearAllPoints()
    view:SetParent(house or UIParent)                        -- (it closes with the house)
    AP.layer = nil                                           -- (a new parent: its layer said again)
    AP.SetLayer()
    local l, b, r, t = AP.Place(house)
    local k = Measure(view, "GetEffectiveScale", 1) / Measure(UIParent, "GetEffectiveScale", 1)
    view:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l / k, t / k)
    view:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", r / k, b / k)
    local width, height = (r - l) / k, (t - b) / k
    Layout(width)
    AP.viewHeight = height
    FitRows()
    local opening = not view:IsShown()
    if opening then self.voice = math.random(0, 59) end      -- the Broker's way of saying things, this visit
    if opening then                                          -- (a button already held is not a press)
        AP.press.claimed, AP.press.pending, AP.press.acted, AP.press.busy = {}, {}, {}, AP.Busy()
        for _, key in ipairs(AP.WATCH) do AP.press.held[key] = ns.KeyHeld(key) end
        if house then AP.BagsAway(true) end
    end
    view:Show()
    self.keys:Set(true)
    TabLook()
    AP.Portrait()
    if opening then self:Greet() end
    self:Refresh()
    ns.Note("market: shown, %d rows a page, %d items", self.perPage, #(self.list or {}))
end

function AP:HideView()
    if view then view:Hide() end
    if ns.Exchange then ns.Exchange.Leave() end              -- (a lesson played is left: your board is back)
    AP.lessons, AP.xsheet = nil, nil
    AP.AimBags()                                             -- (the d-pad aims at nothing again)
    AP.bagsState, AP.press.bagsPad = nil, false
    if self.keys then self.keys:Set(false) end
    if pane then pane:Hide() end
    AP.book, AP.mode = nil, "sell"                           -- (it opens on your bags)
    TabLook()
end

function AP:Toggle()
    if view and view:IsShown() then self:HideView() else self:ShowView() end
end

-- The house opened: our tab on it (point at it and press, or bind "Market" to a key of your own)
function AP:Open()
    if not ns.db.ahPanel then return end
    local house = HouseFrame()
    if house and house.CreateTexture and self.tabHouse ~= house then pcall(BuildTab, house) end
    if self.tab then self.tab:Show() end
    TabLook()
    if ns.Exchange then ns.Exchange.NoteHouse() end          -- (whose house you read today)
    -- the Market in front, the house's own window open under it (once the game has shown it)
    if ns.db.ahFirst then C_Timer.After(0, function() if HouseFrame() and HouseFrame():IsShown() then AP:ShowView() end end) end
end

function AP:Close()
    self:HideView()
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event, arg)
    if event == "AUCTION_HOUSE_SHOW" then AP:Open()
    elseif event == "AUCTION_HOUSE_CLOSED" then AP:Close()
    elseif event == "BAG_UPDATE_DELAYED" then
        AP.want = {}                                         -- what you carry changed: all of each again
        AP:Refresh()
    end
end))

function AP:Apply(run)
    if run and ns.db.ahPanel and not self.active then
        self.active = true
        if ns.db.ahDurationV ~= 2 then                    -- (once: 48 hours, see ahDurationV)
            ns.db.ahDuration, ns.db.ahDurationV = AP.DURATION, 2
        end
        for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "BAG_UPDATE_DELAYED" }) do
            pcall(events.RegisterEvent, events, e)
        end
        local house = HouseFrame()
        if house and house.IsShown and house:IsShown() then self:Open() end
    elseif not (run and ns.db.ahPanel) and self.active then
        self.active = false
        events:UnregisterAllEvents()
        self:Close()
        if self.tab then self.tab:Hide() end
    end
end

-- What we found of the auction house (for /cchud ahinfo and the debug reports)
function AP.Describe()
    local AH = C_AuctionHouse
    local house = HouseFrame()
    local rows = {}
    rows[#rows + 1] = ("newer auction house: %s, older: %s"):format(tostring(AH and AH.PostCommodity ~= nil),
        tostring(PostAuction ~= nil))
    local cvarOk, cvar = pcall(function() return (C_CVar and C_CVar.GetCVar or GetCVar)(AP.DURATION_CVAR) end)
    rows[#rows + 1] = ("duration: %s (%s); the game's names: %s / %s / %s; the game's own setting %s: %s"):format(
        tostring(ns.db.ahDuration), AP.DurationName(ns.db.ahDuration or AP.DURATION), AP.DurationName(1),
        AP.DurationName(2), AP.DurationName(3), AP.DURATION_CVAR, cvarOk and tostring(cvar) or "not on this client")
    rows[#rows + 1] = ("pricing: %s; marked to sell: %d"):format(ns.db.ahStrategy and "quick" or "patient",
        (function() local n = 0; for _ in pairs(ns.db.ahSell or {}) do n = n + 1 end; return n end)())
    for _, row in ipairs(ns.AuctionSales and ns.AuctionSales.Describe() or {}) do rows[#rows + 1] = row end
    for _, row in ipairs(ns.AuctionShop and ns.AuctionShop.Describe() or {}) do rows[#rows + 1] = row end
    rows[#rows + 1] = ("opens with the house: %s"):format(tostring(ns.db.ahFirst))
    if not house then
        rows[#rows + 1] = "frame: not loaded"
        return rows
    end
    local name = house.GetName and house:GetName() or "?"
    local w, h = 0, 0
    if house.GetSize then w, h = house:GetSize() end
    rows[#rows + 1] = ("frame %s, shown %s, size %sx%s, strata %s"):format(tostring(name),
        tostring(house.IsShown and house:IsShown() and true or false), tostring(w), tostring(h),
        tostring(house.GetFrameStrata and house:GetFrameStrata()))
    local tabs = {}
    for _, t in ipairs(type(rawget(house, "Tabs")) == "table" and house.Tabs or {}) do
        tabs[#tabs + 1] = tostring(type(t) == "table" and t.GetName and t:GetName() or "?")
    end
    for i = 1, 10 do
        if _G[tostring(name) .. "Tab" .. i] then tabs[#tabs + 1] = tostring(name) .. "Tab" .. i end
    end
    rows[#rows + 1] = "its tabs: " .. (#tabs > 0 and table.concat(tabs, " ") or "none found")
    rows[#rows + 1] = ("our tab: %s, its buttons bound: %s, view shown: %s, rows per page: %s"):format(tostring(AP.tab ~= nil),
        tostring(AP.keys and AP.keys.on or false), tostring(view ~= nil and view:IsShown() and true or false), tostring(AP.perPage))
    rows[#rows + 1] = ("presses: %d by the key binding, %d seen held, %d heard again and let be, %d left to the game's menus; the game's bags open under it %d times"):format(
        AP.heard.binding or 0, AP.heard.held or 0, AP.heard.again or 0, AP.heard.left or 0, AP.bagsUnder or 0)
    rows[#rows + 1] = ("the game's bags: %s, the pad on them: %s; presses left to them %d; put away by the d-pad %d times (switch %s, aimed: %s, secure d-pad: %s)"):format(
        AP.BagsOpen() and "open" or "closed", tostring(AP.BagsHavePad()), AP.heard.bags or 0, AP.bagsPut or 0,
        tostring(ns.db.ahBagsAway), tostring(AP.bagsAim ~= nil),
        tostring(AP.keys and AP.keys.secure and AP.keys.secure.PADDUP or false))
    local nav = rawget(_G, "SmartNavigation")
    local okAt, at = pcall(function() return nav and nav:GetCurrentButton() end)
    rows[#rows + 1] = ("A over the house: the game's cursor sent %d times; it is on %s; A heard from its press %d times; layer %s"):format(
        AP.aims or 0, (not (okAt and at) and "nothing read") or (rawequal(at, AP.AButton()) and "our A button") or "something else",
        AP.heard.cursor or 0, tostring(AP.layer))
    local level = ns.Exchange and ns.Exchange.Level()
    rows[#rows + 1] = ("the Exchange's chart: %s of a house's books drawn last"):format(tostring(pane and pane.chart
        and pane.chart.books or "none"))
    rows[#rows + 1] = ("the Exchange: lessons shown: %s; a lesson played: %s"):format(tostring(AP.lessons or false),
        level and ("%s, %d of %d bells rung%s"):format(level.key, level.rings, level.bells,
            level.done and (level.done.won and ", passed" or ", not passed") or "") or "none")
    rows[#rows + 1] = ("portrait: %s, greeting: %s (kits %s), kept left out: %s"):format(
        tostring(view and view.portrait and view.portrait.from or "none"), tostring(ns.db.ahVoice),
        table.concat(AP.VOICE, " "), tostring(AP.hidden or 0))
    return rows
end

function ControllerCamHUD_Market() ns.Protect(function() AP:Toggle() end)() end
BINDING_NAME_CCHUD_MARKET = L["Market at the auction house: open / close"]
ns.RegisterCommand("market", function() AP:Toggle() end, "/cchud market",
    "open or close the Market (a tab of the auction house)")
ns.RegisterCommand("ahinfo", function()
    for _, row in ipairs(AP.Describe()) do print("  " .. row) end
end, "/cchud ahinfo", "which auction house this client has (for troubleshooting)")

ns.RegisterModule("auctionpanel", AP)

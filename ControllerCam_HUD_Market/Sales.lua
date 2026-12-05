-- ControllerCam HUD: what became of your auctions. Each auction of yours is followed by its number (the house's
-- auctionID) from the moment it is up until it sold, came back or was cancelled, and the outcome is counted for
-- its item (ahLedger: sold, back). The Market's sell chance and "Your sales" go by these counts.
--
-- Where the outcomes come from, most certain first:
--   * the house's list of your auctions (OWNED_AUCTIONS_UPDATED): an auction marked Sold; one that is gone
--     after its time ran out came back; one gone before then (and not cancelled) sold while you were away;
--   * the game's notices while you play ("A buyer has been found for your auction of ...", "... has expired"),
--     which this client sends as AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION with the auction's number, and older
--     clients as a system line in the chat.
-- (Before 1.6.13 only the chat line was read, and this client never sends one: nothing sold or came back was
-- ever counted, so every item looked unsold. Those old counts are cleared once: see the ledger in
-- AuctionPanel.lua.)

local ADDON = ...
local ns = ControllerCamHUD.ns
local L = ns.L

local S = { log = {}, pending = {} }
ns.AuctionSales = S
S.LOG = 40                                        -- lines kept for the debug report
S.LATE = 120                                      -- an auction gone this close to its end ran out (seconds)

-- Your auctions up, as last seen: [auctionID] = { id = itemID, n = how many, each = asked each, at = posted,
-- ends = when its time runs out (nil: not known), name }
local MAX_OPEN = 500
ns.RegisterSaved("ahOpen", function(old)
    local out, n = {}, 0
    for aid, a in pairs(type(old) == "table" and old or {}) do
        if n >= MAX_OPEN then break end
        if type(aid) == "number" and type(a) == "table" and tonumber(a.id) then
            out[aid] = { id = tonumber(a.id), n = tonumber(a.n) or 1, each = tonumber(a.each), at = tonumber(a.at),
                         ends = tonumber(a.ends), name = type(a.name) == "string" and a.name or nil }
            n = n + 1
        end
    end
    return out
end)

-- Auctions whose outcome is counted: [auctionID] = when. A sold auction stays on the house's list for a while
-- (until its money is mailed), so it must not be counted again, nor taken for a new one.
ns.RegisterSaved("ahDone", function(old)
    local out, n, now = {}, 0, time and time() or 0
    for aid, t in pairs(type(old) == "table" and old or {}) do
        if n >= MAX_OPEN then break end
        if type(aid) == "number" and tonumber(t) and now - tonumber(t) < 3 * 86400 then out[aid] = tonumber(t); n = n + 1 end
    end
    return out
end)

local function Now() return time and time() or 0 end
local function Plain(v) if ns.IsSecret(v) then return nil end return v end

function S.Log(fmt, ...)
    local ok, line = pcall(string.format, fmt, ...)
    line = ok and line or tostring(fmt)
    local stamp = date and date("%H:%M:%S") or tostring(Now())
    S.log[#S.log + 1] = stamp .. " " .. line
    while #S.log > S.LOG do table.remove(S.log, 1) end
    ns.Note("market: %s", line)
end

-- The item's line in the ledger (made for an item first posted from the game's own window)
function S.Record(id, name)
    local db = ns.db
    db.ahLedger = db.ahLedger or {}
    local rec = db.ahLedger[id]
    if not rec then
        rec = { posted = 0, lots = 0, sold = 0, back = 0, t = 0, v = 2 }
        db.ahLedger[id] = rec
    end
    if name and not rec.name then rec.name = name end
    return rec
end

---------------------------------------------------------------------------
-- Posting: what was just posted waits for the house's numbers of its auctions
---------------------------------------------------------------------------
-- A post of `lots` auctions of `per` each, at `each` apiece, for `hours` (the duration asked), from the Market
function S.Posted(id, name, lots, per, each, duration)
    S.pending[#S.pending + 1] = { id = id, name = name, lots = lots or 1, per = per or 1, each = each,
                                  duration = duration, t = Now() }
    while #S.pending > 20 do table.remove(S.pending, 1) end
end

-- An auction of `id` on the house's list that a post from the Market is still waiting for: it is that post's
-- (counted in the ledger when it was posted)
function S.Claim(id)
    for i, p in ipairs(S.pending) do
        if p.id == id then
            p.lots = p.lots - 1
            if p.lots <= 0 then table.remove(S.pending, i) end
            return true
        end
    end
    return false
end

-- The house made an auction: its number goes with the oldest post still waiting for one
function S.Created(aid)
    aid = Plain(aid)
    if type(aid) ~= "number" then return end
    local p = S.pending[1]
    local open = ns.db.ahOpen
    if p then
        open[aid] = { id = p.id, n = p.per, each = p.each, at = Now(), name = p.name }
        p.lots = p.lots - 1
        if p.lots <= 0 then table.remove(S.pending, 1) end
        S.Log("auction %d made for %s x%d at %s each (duration %s asked)", aid, tostring(p.name), p.per,
            ns.Money(p.each or 0), tostring(p.duration))
    else
        open[aid] = open[aid] or { id = 0, n = 1, at = Now() }   -- (posted in the game's own window: read below)
        S.Log("auction %d made outside the Market", aid)
    end
    S.wantOwned = true
end

---------------------------------------------------------------------------
-- Outcomes
---------------------------------------------------------------------------
S.counted = { sold = 0, back = 0, cancelled = 0 }
function S.Outcome(aid, kind, why)
    local open = ns.db.ahOpen
    local a = open and open[aid]
    if not a then return nil end
    open[aid] = nil
    ns.db.ahDone = ns.db.ahDone or {}
    ns.db.ahDone[aid] = Now()
    if kind == "cancelled" or (a.id or 0) == 0 then
        S.counted.cancelled = S.counted.cancelled + (kind == "cancelled" and 1 or 0)
        local rec = kind == "cancelled" and (a.id or 0) ~= 0 and ns.db.ahLedger and ns.db.ahLedger[a.id]
        if rec then                                   -- (taken down: neither sold nor back, so not posted at all)
            rec.lots = math.max(0, (rec.lots or 0) - 1)
            rec.posted = math.max(0, (rec.posted or 0) - (a.n or 1))
        end
        S.Log("auction %d (%s): %s", aid, tostring(a.name), kind)
        return a
    end
    local rec = S.Record(a.id, a.name)
    if kind == "sold" then
        rec.sold = (rec.sold or 0) + 1
        rec.soldAt = Now()
    else
        rec.back = (rec.back or 0) + 1
    end
    S.counted[kind] = (S.counted[kind] or 0) + 1
    S.Log("auction %d (%s x%d): %s, %s; now %d sold, %d back", aid, tostring(a.name), a.n or 1, kind, why or "",
        rec.sold or 0, rec.back or 0)
    if ns.AuctionPanel and ns.AuctionPanel.Refresh then ns.AuctionPanel:Refresh() end
    return a
end

-- The game's notice of a sale or a return. With the auction's number (this client), it is certain; without
-- one, by the item's name: the oldest of your auctions of that name.
local function Kinds()
    local N = Enum and Enum.AuctionHouseNotification
    return (N and N.AuctionSold) or 4, (N and N.AuctionExpired) or 5
end

local function ByName(name, kind)
    if type(name) ~= "string" or name == "" then return nil end
    name = name:match("|h%[(.-)%]|h") or name
    local best, at
    for aid, a in pairs(ns.db.ahOpen or {}) do
        if a.name == name and (not at or (a.at or 0) < at) then best, at = aid, a.at or 0 end
    end
    if best then return S.Outcome(best, kind, "the game's notice") end
    -- not followed (posted before 1.6.13): counted for the item of that name all the same
    for id, rec in pairs(ns.db.ahLedger or {}) do
        if rec.name == name then
            if kind == "sold" then rec.sold = (rec.sold or 0) + 1; rec.soldAt = Now()
            else rec.back = (rec.back or 0) + 1 end
            S.counted[kind] = (S.counted[kind] or 0) + 1
            S.Log("%s: %s by its name (not followed)", name, kind)
            return id
        end
    end
    S.Log("a notice for %s (%s): not one of yours that is known", name, kind)
    return nil
end
S.ByName = ByName

function S.Notice(notification, text, aid)
    notification, text, aid = Plain(notification), Plain(text), Plain(aid)
    local soldKind, backKind = Kinds()
    local kind = (notification == soldKind and "sold") or (notification == backKind and "back") or nil
    S.Log("notice %s (%s) for %s, auction %s", tostring(notification), tostring(kind), tostring(text), tostring(aid))
    if not kind then return nil end
    if type(aid) == "number" and ns.db.ahOpen[aid] then return S.Outcome(aid, kind, "the game's notice") end
    return ByName(text, kind)
end

-- An older client's line in the chat: "A buyer has been found for your auction of %s." / "Your auction of %s has
-- expired."
local patterns = {}
local function Match(msg, format)
    if type(msg) ~= "string" or ns.IsSecret(msg) or type(format) ~= "string" then return nil end
    if not patterns[format] then
        patterns[format] = "^" .. format:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%s", "(.+)") .. "$"
    end
    return msg:match(patterns[format])
end

function S.Chat(msg)
    local name = Match(msg, ERR_AUCTION_SOLD_S)
    if name then return ByName(name, "sold") end
    name = Match(msg, ERR_AUCTION_EXPIRED_S)
    if name then return ByName(name, "back") end
    return nil
end

---------------------------------------------------------------------------
-- The house's list of your auctions
---------------------------------------------------------------------------
-- Your auctions as the house lists them: { { aid, id, n, each, left = seconds, sold, link, name, bid } }, or nil
function S.Owned()
    local AH = C_AuctionHouse
    if not AH then return nil end
    local list
    if AH.GetOwnedAuctions then
        local ok, all = pcall(AH.GetOwnedAuctions)
        if ok and type(all) == "table" then list = all end
    end
    if not list and AH.GetNumOwnedAuctions and AH.GetOwnedAuctionInfo then
        local ok, n = pcall(AH.GetNumOwnedAuctions)
        if not ok or type(Plain(n)) ~= "number" then return nil end
        list = {}
        for i = 1, n do
            local okI, info = pcall(AH.GetOwnedAuctionInfo, i)
            if okI and type(info) == "table" then list[#list + 1] = info end
        end
    end
    if not list then return nil end
    local sold = Enum and Enum.AuctionStatus and Enum.AuctionStatus.Sold or 1
    local out = {}
    for _, info in ipairs(list) do
        local aid, key = Plain(info.auctionID), info.itemKey
        local id = type(key) == "table" and Plain(key.itemID) or nil
        if type(aid) == "number" and type(id) == "number" then
            local n = tonumber(Plain(info.quantity)) or 1
            local buyout = tonumber(Plain(info.buyoutAmount))
            local link = Plain(info.itemLink)
            local name = type(link) == "string" and link:match("|h%[(.-)%]|h") or nil
            out[#out + 1] = { aid = aid, id = id, n = n, each = buyout and math.floor(buyout / math.max(1, n) + 0.5),
                              buyout = buyout, bid = tonumber(Plain(info.bidAmount)),
                              left = tonumber(Plain(info.timeLeftSeconds)), sold = Plain(info.status) == sold,
                              link = link, name = name, key = key, bidder = Plain(info.bidder) }
        end
    end
    return out
end

-- Read the list: outcomes for what sold or is gone, and every auction of yours followed from here on
function S.ReadOwned()
    local list = S.Owned()
    if not list then return nil end
    local open, now, seen = ns.db.ahOpen, Now(), {}
    local up, soldNow = 0, 0
    local done = ns.db.ahDone or {}
    for _, o in ipairs(list) do
        seen[o.aid] = true
        local a = open[o.aid]
        if done[o.aid] then
            a = nil                                       -- (counted already: a sold one waiting for its mail)
        elseif not a or (a.id or 0) == 0 then
            a = { id = o.id, n = o.n, each = o.each, at = now, name = o.name }
            open[o.aid] = a
            if not S.Claim(o.id) and not o.sold then      -- (one posted in the game's own window: counted here)
                local rec = S.Record(o.id, o.name)
                rec.lots = (rec.lots or 0) + 1
                rec.posted = (rec.posted or 0) + o.n
                rec.t = now
            end
        end
        if a then
            a.name = a.name or o.name
            if o.left and not o.sold then
                local ends = now + o.left
                if a.duration == nil and not a.ends then
                    S.Log("auction %d (%s): the house says %s left", o.aid, tostring(a.name), S.Left(o.left))
                end
                a.ends = ends
            end
            if o.sold then
                S.Outcome(o.aid, "sold", "the house's list says Sold")
                soldNow = soldNow + 1
            else
                up = up + 1
            end
        end
    end
    for aid, a in pairs(open) do
        if not seen[aid] then
            if a.ends and now >= a.ends - S.LATE then S.Outcome(aid, "back", "gone from the list after its time ran out")
            elseif a.ends then S.Outcome(aid, "sold", "gone from the list before its time ran out")
            elseif now - (a.at or now) > 172800 then S.Outcome(aid, "back", "gone, its end not known")
            end
        end
    end
    S.owned, S.ownedAt = list, now
    S.Log("your auctions read: %d up, %d sold", up, soldNow)
    return list
end

-- Time left in words: "47 h", "35 min"
function S.Left(seconds)
    seconds = tonumber(seconds) or 0
    if seconds >= 3600 then return L["%d h"]:format(math.floor(seconds / 3600 + 0.5)) end
    return L["%d min"]:format(math.max(1, math.floor(seconds / 60 + 0.5)))
end

---------------------------------------------------------------------------
-- Your bids
---------------------------------------------------------------------------
-- Is a bidder (a name or a player's GUID) you?
local function IsYou(who)
    who = Plain(who)
    if who == nil then return nil end
    local okG, guid = pcall(UnitGUID or function() end, "player")
    if okG and guid ~= nil and who == Plain(guid) then return true end
    return ns.Market.IsMine(who) and true or false
end
S.IsYou = IsYou

-- Your bids as the house lists them: { { aid, id, link, name, bid, min, buyout, band = time left (0 short to 3
-- very long), highest = true / false / nil (not known) } }, or nil
function S.Bids()
    local AH = C_AuctionHouse
    if not AH then return nil end
    local list
    if AH.GetBids then
        local ok, all = pcall(AH.GetBids)
        if ok and type(all) == "table" then list = all end
    end
    if not list and AH.GetNumBids and AH.GetBidInfo then
        local ok, n = pcall(AH.GetNumBids)
        if not ok or type(Plain(n)) ~= "number" then return nil end
        list = {}
        for i = 1, n do
            local okI, info = pcall(AH.GetBidInfo, i)
            if okI and type(info) == "table" then list[#list + 1] = info end
        end
    end
    if not list then return nil end
    local out = {}
    for _, info in ipairs(list) do
        local aid, key = Plain(info.auctionID), info.itemKey
        local id = type(key) == "table" and Plain(key.itemID) or nil
        if type(aid) == "number" and type(id) == "number" then
            local link = Plain(info.itemLink)
            out[#out + 1] = { aid = aid, id = id, link = link, name = type(link) == "string" and link:match("|h%[(.-)%]|h") or nil,
                              bid = tonumber(Plain(info.bidAmount)), min = tonumber(Plain(info.minBid)),
                              buyout = tonumber(Plain(info.buyoutAmount)), band = tonumber(Plain(info.timeLeft)),
                              highest = IsYou(info.bidder), key = key }
        end
    end
    return out
end

function S.AskBids()
    local AH = C_AuctionHouse
    if not (AH and AH.QueryBids) then return false end
    return pcall(AH.QueryBids, {}, {})
end

function S.ReadBids()
    local list = S.Bids()
    if list then
        S.bids, S.bidsAt = list, Now()
        S.Log("your bids read: %d", #list)
    end
    return list
end

-- Time left of an auction of yours now: what the house said, less what passed since it was read
function S.LeftNow(o)
    if not (o and o.left) then return nil end
    return math.max(0, o.left - (Now() - (S.ownedAt or Now())))
end

-- One of yours cancelled: counted, and off the list now (the house's own list follows when asked again)
function S.Cancelled(aid)
    S.Outcome(aid, "cancelled")
    for i, o in ipairs(S.owned or {}) do
        if o.aid == aid then table.remove(S.owned, i); break end
    end
end

function S.Ask()
    local AH = C_AuctionHouse
    if not (AH and AH.QueryOwnedAuctions) then return false end
    local sorts = { { sortOrder = (Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.TimeRemaining) or 5,
                      reverseSort = false } }
    return pcall(AH.QueryOwnedAuctions, sorts)
end

---------------------------------------------------------------------------
S.LISTS = { OWNED_AUCTIONS_UPDATED = true, BIDS_UPDATED = true, AUCTION_CANCELED = true }
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event, a1, a2, a3)
    if event == "AUCTION_HOUSE_AUCTION_CREATED" then S.Created(a1)
    elseif event == "AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION" then S.Notice(a1, a2, a3)
    elseif event == "AUCTION_HOUSE_SHOW_NOTIFICATION" then S.Notice(a1)
    elseif event == "CHAT_MSG_SYSTEM" then S.Chat(a1)
    elseif event == "AUCTION_CANCELED" then S.Cancelled(Plain(a1))
    elseif event == "OWNED_AUCTIONS_UPDATED" then S.ReadOwned()
    elseif event == "BIDS_UPDATED" then S.ReadBids()
    elseif event == "AUCTION_HOUSE_SHOW" then S.Ask(); S.AskBids()
    elseif event == "AUCTION_HOUSE_CLOSED" then S.owned, S.bids = nil, nil      -- (read again at the next visit)
    end
    local P = ns.AuctionPanel                         -- the Market's lists follow
    if P and P.view and P.view:IsShown() and S.LISTS[event] then P:Refresh() end
end))

local EVENTS = { "AUCTION_HOUSE_AUCTION_CREATED", "AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION",
                 "AUCTION_HOUSE_SHOW_NOTIFICATION", "CHAT_MSG_SYSTEM", "AUCTION_CANCELED", "OWNED_AUCTIONS_UPDATED",
                 "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "BIDS_UPDATED" }
function S:Apply(run)
    if run and ns.db.ahPanel and not self.active then
        self.active = true
        for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
    elseif not (run and ns.db.ahPanel) and self.active then
        self.active = false
        events:UnregisterAllEvents()
    end
end

-- For the debug report: what is followed, what was counted this session, and the last lines
function S.Describe()
    local rows, n, ends = {}, 0, 0
    for _, a in pairs(ns.db.ahOpen or {}) do
        n = n + 1
        if a.ends then ends = ends + 1 end
    end
    rows[#rows + 1] = ("followed: %d auctions up (%d with their end known); this session sold %d, came back %d, cancelled %d; waiting for numbers: %d posts")
        :format(n, ends, S.counted.sold, S.counted.back, S.counted.cancelled, #S.pending)
    for _, line in ipairs(S.log) do rows[#rows + 1] = line end
    return rows
end

ns.RegisterModule("auctionsales", S)

-- ControllerCam HUD: the field guide (what it knows).
-- Every fish, herb, ore and hide the HUD knows a gathering skill brings (RecipeData.lua), each with:
--   * where: the places it is said to be found (GuideData.lua, hearsay), and the places you took it yourself,
--     which come first once you have taken enough there to go by (ten). Your catches are the fish journal's
--     (FishLog.lua); herbs, ore and hides are counted here as you loot them, place by place.
--   * what it takes: the skill, against yours.
--   * what it pays: the auction house's price as you last saw it (Market.lua) and a vendor's, and what you hold.
-- And the Money page's picks: what to sell of what you hold, what to gather with the skills this character has,
-- and what to make with its recipes, each with its reasons. They go by the prices you have seen and nothing
-- else: a price for each one, never gold by the hour, and the guide says so.
-- Only read and counted: nothing is bought, sold, posted or made. The window is GuideWindow.lua.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local G = { active = false }
ns.Guide = G

G.KINDS = { "fishing", "herbalism", "mining", "skinning" }
G.ENOUGH = 10                -- taken at a place before your own share of it is gone by
G.TOP = 3                    -- places shown for an item
G.PICKS = 4                  -- picks of each sort on the Money page
G.WORTH = 100                -- a pick brings at least a silver
local CUT = 0.95             -- what the auction house leaves you of a sale

local GREY, RED = "|cff9aa3b5", "|cffff6060"

local function Plain(v) if ns.IsSecret(v) then return nil end return v end
local function Data() return ns.GuideData or { items = {}, ZONES = {}, FISHING = {}, HOW = {} } end
local function Gather() return (ns.RecipeData and ns.RecipeData.gather) or {} end

function G.Kind(id) return Gather()[id] end

---------------------------------------------------------------------------
-- What you took, and where (herbs, ore and hides; your catches are the fish journal's)
---------------------------------------------------------------------------
-- { items = { [item] = { [place] = n } }, zones = { [kind] = { [place] = n } }, names = { [place] = its name } }
-- A place is the game's map number, or the zone's name where the game gives no number.
local function Counts(old)
    local out = {}
    for key, n in pairs(type(old) == "table" and old or {}) do
        if (type(key) == "number" or type(key) == "string") and tonumber(n) then out[key] = math.max(0, tonumber(n)) end
    end
    return out
end
ns.RegisterSaved("guideSeen", function(old)
    local seen = { items = {}, zones = {}, names = {} }
    if type(old) ~= "table" then return seen end
    for id, places in pairs(type(old.items) == "table" and old.items or {}) do
        if type(id) == "number" and type(places) == "table" then seen.items[id] = Counts(places) end
    end
    for kind, places in pairs(type(old.zones) == "table" and old.zones or {}) do
        if type(kind) == "string" and type(places) == "table" then seen.zones[kind] = Counts(places) end
    end
    for key, name in pairs(type(old.names) == "table" and old.names or {}) do
        if type(key) == "number" and type(name) == "string" then seen.names[key] = name end
    end
    return seen
end)

local function Seen()
    local db = ns.db
    if type(db.guideSeen) ~= "table" then db.guideSeen = { items = {}, zones = {}, names = {} } end
    return db.guideSeen
end

-- Where you stand: the place's key and its name
function G.Here()
    local name = Plain(GetRealZoneText and GetRealZoneText()) or Plain(GetZoneText and GetZoneText())
    name = (type(name) == "string" and name ~= "") and name or nil
    local map
    if C_Map and C_Map.GetBestMapForUnit then
        local ok, id = pcall(C_Map.GetBestMapForUnit, "player")
        id = ok and Plain(id)
        if type(id) == "number" then map = id end
    end
    return map or name, name
end

function G.Note(id, count)
    local kind = G.Kind(id)
    local key, name = G.Here()
    if not (kind and key) then return false end
    count = math.max(1, tonumber(count) or 1)
    local seen = Seen()
    seen.items[id] = seen.items[id] or {}
    seen.items[id][key] = (seen.items[id][key] or 0) + count
    seen.zones[kind] = seen.zones[kind] or {}
    seen.zones[kind][key] = (seen.zones[kind][key] or 0) + count
    if type(key) == "number" and name then seen.names[key] = name end
    return true
end

-- What came up in the loot: a herb, an ore, a stone or a hide is counted where you stand. (Nothing off a
-- fishing line: the fish journal counts those.)
local read = false
function G:Read()
    if read or not self.active then return end
    if not (GetNumLootItems and GetLootSlotLink) then return end
    if IsFishingLoot then
        local ok, yes = pcall(IsFishingLoot)
        if ok and ns.Yes(yes) then return end
    end
    read = true
    local any = false
    local okN, n = pcall(GetNumLootItems)
    for i = 1, (okN and tonumber(Plain(n))) or 0 do
        local okL, link = pcall(GetLootSlotLink, i)
        link = okL and Plain(link)
        local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
        local kind = id and G.Kind(id)
        if kind and kind ~= "fishing" then
            local count
            if GetLootSlotInfo then
                local ok, _, _, c = pcall(GetLootSlotInfo, i)
                count = ok and tonumber(Plain(c))
            end
            any = G.Note(id, count) or any
        end
    end
    if any and ns.GuideWindow then ns.GuideWindow:Refresh() end
end

---------------------------------------------------------------------------
-- Names, skills, what you hold
---------------------------------------------------------------------------
function G.Name(id)
    local P = ns.Professions
    return P and P.ItemName(id) or ("item " .. tostring(id))
end

function G.ZoneName(map, known)
    if type(map) == "number" then
        if C_Map and C_Map.GetMapInfo then
            local ok, info = pcall(C_Map.GetMapInfo, map)
            local name = ok and type(info) == "table" and Plain(info.name)
            if type(name) == "string" and name ~= "" then return name end
        end
        return Data().ZONES[map] or Seen().names[map] or known or ("map " .. map)
    end
    return known or tostring(map)
end

local function Me() return ns.Inventory and ns.Inventory.Me and ns.Inventory.Me() end

local function Skill(kind)
    local me = Me()
    if not me then return nil end
    if kind == "mining" then
        local rec = ns.db.inventory and ns.db.inventory[me]
        return rec and type(rec.prof) == "table" and rec.prof.mining or nil
    end
    local mine = ns.db.gatherSkills and ns.db.gatherSkills[me]
    return mine and mine[kind] or nil
end

-- Your skill in it on this character (nil: not learned)
function G.MySkill(kind)
    local s = Skill(kind)
    return s and tonumber(s.rank) or nil
end

local KIND_SPELL = { mining = 2575, fishing = 7620, skinning = 8613 }
function G.KindName(kind)
    local s = Skill(kind)
    if s and type(s.name) == "string" then return s.name end
    local get = (C_Spell and C_Spell.GetSpellName) or GetSpellInfo
    if get and KIND_SPELL[kind] then
        local ok, name = pcall(get, KIND_SPELL[kind])
        name = ok and Plain(name)
        if type(name) == "string" and name ~= "" then return name end
    end
    return (kind == "mining" and L["Mining"]) or (kind == "herbalism" and L["Herbalism"])
        or (kind == "skinning" and L["Skinning"]) or L["Fishing"]
end

function G.Need(id)
    local d = Data().items[id]
    return d and d.skill or nil
end

-- How many you hold: all of them, in this character's bank, on your other characters of this realm
function G.Hold(id)
    local me = Me()
    local all = ns.db.inventory or {}
    local own = me and all[me]
    local bags = own and type(own.bags) == "table" and own.bags[id] or 0
    local bank = own and type(own.bank) == "table" and own.bank[id] or 0
    if GetItemCount then
        local ok, n = pcall(GetItemCount, id)
        n = ok and tonumber(Plain(n))
        if n and n > bags then bags = n end
    end
    local realm = me and me:match("%-(.*)$")
    local others = 0
    for who, rec in pairs(all) do
        if who ~= me and type(rec) == "table" and (not realm or who:match("%-(.*)$") == realm) then
            others = others + (type(rec.bags) == "table" and rec.bags[id] or 0)
                + (type(rec.bank) == "table" and rec.bank[id] or 0)
        end
    end
    return bags + bank + others, bank, others
end

---------------------------------------------------------------------------
-- Where
---------------------------------------------------------------------------
-- Your own takings of an item: [place] = { key, map, name, n = of it, total = of everything of its kind there }
function G.Taken(id)
    local out = {}
    local kind = G.Kind(id)
    if kind == "fishing" then
        local log = ns.db.fishLog
        for name, z in pairs(type(log) == "table" and type(log.zones) == "table" and log.zones or {}) do
            if type(z) == "table" then
                local key = tonumber(z.map) or name
                local e = out[key] or { key = key, map = tonumber(z.map), name = name, n = 0, total = 0 }
                e.n = e.n + (type(z.fish) == "table" and tonumber(z.fish[id]) or 0)
                e.total = e.total + (tonumber(z.n) or 0)
                out[key] = e
            end
        end
        return out
    end
    local seen = Seen()
    local totals = seen.zones[kind or ""] or {}
    for key, total in pairs(totals) do
        out[key] = { key = key, map = type(key) == "number" and key or nil, name = seen.names[key],
                     n = (seen.items[id] and seen.items[id][key]) or 0, total = total }
    end
    return out
end

-- The places for an item, the best first:
--   1. where you took enough to go by (G.ENOUGH) and it was among them: by its share of what you took there;
--   2. where it is said to be (hearsay), in the order given, with what little you took there so far;
--   3. where you took a few and nobody had said;
--   4. last, where it is said to be but was not in the many you took.
-- Each: { map, name, n, total, share (when there is enough to go by), repute (said to be there), low and sure
-- (fishing: the skill to cast there, and for none to get away), far (beyond your skill), slips (some get away) }
function G.Places(id)
    local D = Data()
    local d = D.items[id]
    local src = d and d.with and D.items[d.with] or d
    local kind = G.Kind(id)
    local taken = G.Taken(id)
    local my = G.MySkill(kind or "")
    local function Row(key, t, repute)
        local map = type(key) == "number" and key or nil
        local r = { key = key, map = map, name = G.ZoneName(key, t and t.name), n = t and t.n or 0,
                    total = t and t.total or 0, repute = repute or false }
        if r.total >= G.ENOUGH then r.share = r.n / r.total end
        local water = kind == "fishing" and map and D.FISHING[map]
        if water then
            r.low, r.sure = water[1], water[2]
            if my then
                r.far = my < r.low
                r.slips = not r.far and my < r.sure
            end
        end
        return r
    end
    local said = {}
    for _, map in ipairs(src and src.at or {}) do said[map] = true end
    local proven, few, empty, out = {}, {}, {}, {}
    for key, t in pairs(taken) do
        if t.n > 0 and t.total >= G.ENOUGH then proven[#proven + 1] = Row(key, t, said[key])
        elseif t.n > 0 and not said[key] then few[#few + 1] = Row(key, t, false) end
    end
    table.sort(proven, function(a, b)
        if a.share ~= b.share then return a.share > b.share end
        return a.name < b.name
    end)
    table.sort(few, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        return a.name < b.name
    end)
    for _, r in ipairs(proven) do out[#out + 1] = r end
    for _, map in ipairs(src and src.at or {}) do
        local t = taken[map]
        if not (t and t.n > 0 and t.total >= G.ENOUGH) then
            local r = Row(map, t, true)
            if r.share == 0 then empty[#empty + 1] = r else out[#out + 1] = r end
        end
    end
    for _, r in ipairs(few) do out[#out + 1] = r end
    for _, r in ipairs(empty) do out[#out + 1] = r end
    return out
end

-- Can this character gather it now? false with "skill" (not learned), "need" (too hard yet) or "far" (every
-- water it swims in is beyond your skill)
function G.Reach(id)
    local kind = G.Kind(id)
    local my = kind and G.MySkill(kind)
    if not my then return false, "skill" end
    local need = G.Need(id)
    if need and my < need then return false, "need" end
    if kind == "fishing" then
        local any, near = false, false
        for _, r in ipairs(G.Places(id)) do
            if r.low then
                any = true
                if not r.far then near = true end
            end
        end
        if any and not near then return false, "far" end
    end
    return true
end

-- The first place of an item that is not beyond your skill
function G.BestPlace(id)
    for _, r in ipairs(G.Places(id)) do
        if not r.far and r.share ~= 0 then return r end
    end
end

-- The places in words, and whether any of it is hearsay
function G.WhereLines(id)
    local D = Data()
    local kind = G.Kind(id)
    local lines, hearsay = {}, false
    local places = G.Places(id)
    for i = 1, math.min(G.TOP, #places) do
        local r = places[i]
        local note
        if r.share and r.share > 0 then
            note = L["%d%% of your %d here"]:format(math.floor(r.share * 100 + 0.5), r.total)
        elseif r.share then
            note = L["none in your %d here"]:format(r.total)
        elseif r.n > 0 then
            note = L["%d taken here so far"]:format(r.n)
        else
            note = L["by repute"]
            hearsay = true
        end
        local line = ("%d. %s  %s%s|r"):format(i, r.name, GREY, note)
        if r.far then
            line = line .. "  " .. RED .. L["needs %s %d"]:format(G.KindName("fishing"), r.low) .. "|r"
        elseif r.slips then
            line = line .. "  " .. GREY .. L["some get away below %d"]:format(r.sure) .. "|r"
        end
        lines[#lines + 1] = line
    end
    local d = D.items[id]
    local words = {}
    for _, how in ipairs(d and d.how or {}) do
        if D.HOW[how] then words[#words + 1] = D.HOW[how] end
    end
    if #words > 0 then lines[#lines + 1] = GREY .. table.concat(words, "; ") .. "|r" end
    if #places == 0 then
        lines[#lines + 1] = GREY .. (kind == "skinning" and L["Beasts are everywhere: no one place is best."]
            or L["Nobody has told the guide where. Take one, and it will remember the place."]) .. "|r"
    end
    return lines, hearsay
end

---------------------------------------------------------------------------
-- What it pays
---------------------------------------------------------------------------
local function Chance(id)
    local M = ns.Market
    return (M.SellChance and M.SellChance(id)) or M.CHANCE or 0.7
end

local function ChanceLine(id)
    local M = ns.Market
    local p, why = M.SellChance(id)
    if not p then return nil end
    local text = L["%d%% likely to sell"]:format(math.floor(p * 100 + 0.5))
    local words = {}
    for i = 1, math.min(2, #(why or {})) do words[#words + 1] = why[i].text end
    if #words > 0 then text = text .. ": " .. table.concat(words, ", ") end
    return GREY .. text .. "|r"
end

local function HoldLine(id)
    local total, bank, others = G.Hold(id)
    if total <= 0 then return nil end
    local parts = {}
    if bank > 0 then parts[#parts + 1] = L["%d in the bank"]:format(bank) end
    if others > 0 then parts[#parts + 1] = L["%d on your other characters"]:format(others) end
    local line = L["You hold %d"]:format(total)
    if #parts > 0 then line = line .. GREY .. "  (" .. table.concat(parts, ", ") .. ")|r" end
    return line
end

-- An item's facts, a line each: the skill it takes against yours, its prices, what you hold
function G.Facts(id)
    local M = ns.Market
    local lines = {}
    local kind = G.Kind(id)
    if kind then
        local my, need = G.MySkill(kind), G.Need(id)
        if not my then
            lines[#lines + 1] = RED .. L["%s: not learned on this character"]:format(G.KindName(kind)) .. "|r"
        elseif need then
            local text = L["Needs %s %d (yours: %d)"]:format(G.KindName(kind), need, my)
            lines[#lines + 1] = (my < need and RED or GREY) .. text .. "|r"
        end
    end
    local price, t = M.Auction(id)
    if price then
        local line = L["Auction"] .. ": " .. ns.MoneyColored(price) .. GREY .. "  (" .. M.Ago(t) .. ")|r"
        local usual = M.Usual(id, 7)
        if usual and math.abs(usual - price) > price * 0.1 then
            line = line .. GREY .. "  " .. L["usually %s"]:format(ns.Money(usual)) .. "|r"
        end
        lines[#lines + 1] = line
        lines[#lines + 1] = ChanceLine(id)
    else
        lines[#lines + 1] = L["Auction"] .. ": " .. GREY .. L["no price yet"] .. "|r"
    end
    local vendor = M.Vendor(id)
    if vendor then lines[#lines + 1] = L["Vendor"] .. ": " .. ns.MoneyColored(vendor) end
    lines[#lines + 1] = HoldLine(id)
    local out = {}
    for i = 1, table.maxn(lines) do if lines[i] then out[#out + 1] = lines[i] end end
    return out
end

-- A page's items: { id, name, price, need, out (not yours to gather yet) }, by name, or the dearest first
function G.List(kind, byPrice)
    local M = ns.Market
    local out = {}
    for id, k in pairs(Gather()) do
        if k == kind then
            out[#out + 1] = { id = id, name = G.Name(id), price = M.Auction(id), need = G.Need(id),
                              out = not G.Reach(id) }
        end
    end
    table.sort(out, function(a, b)
        if byPrice and (a.price or -1) ~= (b.price or -1) then return (a.price or -1) > (b.price or -1) end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return out
end

-- Which page an item is on, and where on it: the item by its number, its link or a piece of its name
function G.Find(what)
    if type(what) ~= "string" or what == "" then return nil end
    local id = tonumber(what) or tonumber(what:match("item:(%d+)"))
    local piece = what:lower()
    for _, kind in ipairs(G.KINDS) do
        for i, e in ipairs(G.List(kind)) do
            if e.id == id or (not id and e.name:lower():find(piece, 1, true)) then return kind, i, e.id end
        end
    end
end

---------------------------------------------------------------------------
-- The Money page: what is worth your time, by the prices you have seen
---------------------------------------------------------------------------
local function Top(list)
    table.sort(list, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return a.id < b.id
    end)
    while #list > G.PICKS do table.remove(list) end
    return list
end

-- What you hold (this character's bags and bank) that the auction house pays for
local function SellPicks()
    local M = ns.Market
    local out = {}
    local me = Me()
    local own = me and ns.db.inventory and ns.db.inventory[me]
    if type(own) ~= "table" then return out end
    local counts = {}
    for _, part in ipairs({ own.bags, own.bank }) do
        for id, n in pairs(type(part) == "table" and part or {}) do
            if type(id) == "number" and tonumber(n) then counts[id] = (counts[id] or 0) + n end
        end
    end
    for id, n in pairs(counts) do
        local price = M.Auction(id)
        if price and n > 0 then
            local ok, verdict, _, want = pcall(M.Verdict, id)
            local sells = ok and (verdict == "auction"
                or (verdict == "keep" and type(want) == "table" and want.unsure and want.fetch))
            if sells then
                local chance = (type(want) == "table" and want.chance) or Chance(id)
                local total = price * CUT * n
                if total * chance >= G.WORTH then
                    out[#out + 1] = { group = "sell", id = id, count = n, price = price, chance = chance,
                                      total = total, score = total * chance }
                end
            end
        end
    end
    return Top(out)
end

-- What this character's gathering skills can bring now, by what one of it sells for. Also how many of them
-- have no price to go by.
local function GatherPicks()
    local M = ns.Market
    local out, unpriced = {}, 0
    for id in pairs(Gather()) do
        if G.Reach(id) then
            local price = M.Auction(id)
            if not price then
                unpriced = unpriced + 1
            elseif price >= (M.MIN_PRICE or 25) then
                local chance = Chance(id)
                out[#out + 1] = { group = "gather", id = id, price = price, chance = chance,
                                  score = price * CUT * chance }
            end
        end
    end
    return Top(out), unpriced
end

-- What this character's recipes make for more than the materials cost (Professions.MakeCost)
local function CraftPicks()
    local P = ns.Professions
    local out, seen = {}, {}
    if not (P and P.MakeCost and P.Characters) then return out end
    local function Try(product, name)
        if type(product) ~= "number" or seen[product] then return end
        seen[product] = true
        local c = P.MakeCost(product)
        if c and c.profit and c.profit >= G.WORTH / 2 then
            local chance = Chance(product)
            out[#out + 1] = { group = "craft", id = product, price = c.price, cost = c.cost, profit = c.profit,
                              chance = chance, with = name, at = c.at, score = c.profit * chance }
        end
    end
    for c in P.Characters() do
        if c.mine then
            for _, p in pairs(c.rec.prof) do
                for _, list in pairs(type(p.crafts) == "table" and p.crafts or {}) do
                    for _, k in ipairs(type(list) == "table" and list or {}) do Try(k.p, p.name) end
                end
            end
            local mining = c.rec.prof.mining
            for _, s in pairs(mining and P.SMELT or {}) do Try(s[1], mining.name) end
        end
    end
    return Top(out)
end

-- The picks, in one list: what to sell, then what to gather, then what to make. And how many things you could
-- gather have no price yet.
function G.Picks()
    local out = {}
    local gather, unpriced = GatherPicks()
    for _, list in ipairs({ SellPicks(), gather, CraftPicks() }) do
        for _, row in ipairs(list) do
            row.name = G.Name(row.id)
            out[#out + 1] = row
        end
    end
    return out, unpriced
end

-- A pick in a few words, for its row
function G.PickWords(row)
    if row.group == "sell" then
        return L["Sell: %d to hand, about %s"]:format(row.count, ns.Money(math.floor(row.total + 0.5)))
    elseif row.group == "gather" then
        return L["Gather: %s each"]:format(ns.Money(row.price))
    end
    return L["Make: %s over its materials"]:format(ns.Money(math.floor(row.profit + 0.5)))
end

-- A pick's reasons, a line each
function G.PickLines(row)
    local M = ns.Market
    local lines = {}
    local function add(text) if text then lines[#lines + 1] = text end end
    if row.group == "sell" then
        add(HoldLine(row.id))
        add(L["They sell for %s each: about %s for the lot, after the house's cut."]:format(
            ns.MoneyColored(row.price), ns.MoneyColored(math.floor(row.total + 0.5))))
        add(ChanceLine(row.id))
    elseif row.group == "gather" then
        add(L["Sells for %s each at the auction house."]:format(ns.MoneyColored(row.price)))
        add(ChanceLine(row.id))
        add(HoldLine(row.id))
        add(GREY .. L["A price for each one, not gold by the hour: how fast they come is yours to find out."] .. "|r")
    else
        add(L["Materials"] .. ": " .. ns.MoneyColored(math.floor(row.cost + 0.5)))
        add(L["Auction"] .. ": " .. ns.MoneyColored(row.price))
        add(L["Profit"] .. ": |cff6fe06a+|r" .. ns.MoneyColored(math.floor(row.profit + 0.5))
            .. GREY .. "  " .. L["after the house's cut"] .. "|r")
        add(ChanceLine(row.id))
        if row.with then add(GREY .. L["Made with your %s."]:format(row.with) .. "|r") end
    end
    local _, t = M.Auction(row.id)
    local days = t and math.floor(((time and time() or 0) - t) / 86400) or 0
    if days >= 3 then add(GREY .. L["these prices are %d days old"]:format(days) .. "|r") end
    return lines
end

-- The Money page in a line: what it goes by
function G.MoneyWords(unpriced)
    local M = ns.Market
    if not M.HasData() then
        return L["Few prices to go by yet. Visit an auction house, and this page fills in."]
    end
    local text = L["What pays, by the prices you last saw at the auction house."]
    if (unpriced or 0) > 0 then text = text .. "  " .. L["%d things you could gather have no price yet."]:format(unpriced) end
    return text
end

---------------------------------------------------------------------------
-- Listening
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event)
    if event == "LOOT_CLOSED" then read = false else G:Read() end
end))

function G:Apply(run)
    local on = run and ns.db.fieldGuide and true or false
    if on == self.active then return end
    self.active = on
    if on then
        for _, e in ipairs({ "LOOT_READY", "LOOT_OPENED", "LOOT_CLOSED" }) do pcall(events.RegisterEvent, events, e) end
    else
        events:UnregisterAllEvents()
        read = false
        if ns.GuideWindow then ns.GuideWindow:Close() end
    end
end

function G.Describe()
    local seen = ns.db and ns.db.guideSeen or {}
    local items, places = 0, 0
    for _, list in pairs(seen.items or {}) do
        items = items + 1
        for _ in pairs(list) do places = places + 1 end
    end
    local skills = {}
    for _, kind in ipairs(G.KINDS) do skills[#skills + 1] = kind .. " " .. tostring(G.MySkill(kind)) end
    return ("on %s, %d kinds gathered at %d places, skills: %s"):format(tostring(G.active), items, places,
        table.concat(skills, ", "))
end

ns.RegisterModule("guide", G)

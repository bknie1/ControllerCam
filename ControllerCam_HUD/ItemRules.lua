-- ControllerCam HUD: your rules for an item, by its item ID, for the whole account. Set with the cursor on the item
-- (hold R3: Rules, ItemActions.lua), with the mark key, or by /cchud junk|keep|bank.
--   Favourite    kept, never sold or destroyed from our menu, starred on its slot (SlotMarks.lua)
--   Never junk   kept, never sold (the "kept" mark: ns.db.sell.keep)
--   Always junk  sold at the next merchant with the grey items (ns.db.sell.junk)
--   For the bank deposited when you ask, never sold (ns.db.sell.bank)
-- A favourite is kept as well (sell.fav and sell.keep both), so every check that keeps a kept item keeps it too.
-- One rule an item: setting one clears the others, and setting the one it has clears it.

local ADDON, ns = ...
local L = ns.L

local R = {}
ns.ItemRules = R

R.ORDER = { "fav", "keep", "junk", "bank" }

local function Sell()
    local sell = ns.db and ns.db.sell
    if type(sell) ~= "table" then return nil end
    sell.fav = sell.fav or {}
    return sell
end

-- "fav", "keep", "junk", "bank" or nil
function R.Of(id)
    local sell = Sell()
    if not (sell and type(id) == "number") then return nil end
    if sell.fav[id] then return "fav" end
    if sell.junk[id] then return "junk" end
    if sell.keep[id] then return "keep" end
    if sell.bank[id] then return "bank" end
end

function R.IsFavourite(id) local sell = Sell(); return sell and type(id) == "number" and sell.fav[id] == true or false end

-- Sets the rule (nil, or the rule it already has: cleared). Returns the rule it has now.
function R.Set(id, rule)
    local sell = Sell()
    if not (sell and type(id) == "number") then return nil end
    local had = R.Of(id)
    sell.fav[id], sell.keep[id], sell.junk[id], sell.bank[id] = nil, nil, nil, nil
    if rule == had then rule = nil end
    if rule == "fav" then
        sell.fav[id], sell.keep[id] = true, true
    elseif rule == "keep" or rule == "junk" or rule == "bank" then
        sell[rule][id] = true
    else
        rule = nil
    end
    if ns.SlotMarks and ns.SlotMarks.Queue then ns.SlotMarks:Queue() end
    return rule
end

-- Its name, as the menu and the item's details show it
function R.Word(rule)
    if rule == "fav" then return L["Favourite"] end
    if rule == "keep" then return L["Never junk"] end
    if rule == "junk" then return L["Always junk"] end
    if rule == "bank" then return L["For the bank"] end
    return L["no rule"]
end

-- What it does, said as it is set: "%s" is the item's name
function R.Told(rule)
    if rule == "fav" then return L["%s: favourite, kept and starred on its slot"] end
    if rule == "keep" then return L["%s: kept, never sold"] end
    if rule == "junk" then return L["%s: junk, sold with the rest"] end
    if rule == "bank" then return L["%s: bank, deposited when you ask (never sold)"] end
    return L["%s: no mark"]
end

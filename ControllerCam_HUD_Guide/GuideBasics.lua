-- ControllerCam HUD: the Field Guide's Basics page (ns.GuidePages.basics), the first run, and Select + Start.
--   * The Basics page: what the HUD adds to the controller, one row each (the Field Guide itself, bags, vendors,
--     quest talk, dungeons, fishing, the options), each with the buttons and why they are there. It is the Field
--     Guide's last tab, so LB from the Recent page reaches it. Y (on any row), or A on the options row, opens the
--     HUD's options, as the gear at the top of the Field Guide does with the mouse or the game's cursor.
--   * The first run: once on an account, a little after the HUD's first questions have been answered (Welcome.lua),
--     the Field Guide opens on this page. Never in a fight, never over a question of ours or one of the game's
--     own windows (it waits, and looks again a few seconds later), and never again after that: /cchud basics
--     opens it whenever you want it.
--   * Select + Start: holding the back button (Select) and pressing Start, or pressing them together, opens or
--     closes the Field Guide. Both buttons are only watched, never bound: the game keeps them, so pressed alone
--     each does what the game has it do (Start its menu, Select its interface focus). Watching is the game's
--     GAMEPAD_BUTTON_DOWN event once this client has sent it for one of the two, until then a look at them every
--     B.LOOK seconds (IsKeyDown: read only). Nothing of the game's is closed or written: if the game's menu wheel came up with
--     Start, the Field Guide opens over it, as it opens over the game's menu from its button there, and the wheel
--     is still there when the Field Guide closes. Not in a fight, and only in the Gamepad UI.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local S = ns.GuidePages

local B = { count = 0, route = nil }
ns.GuideBasics = B

B.WAIT = 8                  -- seconds after the Field Guide starts before the first-run look (the questions come first)
B.AGAIN = 5                 -- seconds to the next look, while something is in the way
B.LOOK = 0.05               -- seconds between looks at the two buttons, where the game sends no event for them
B.CHORD = { "PADBACK", "PADFORWARD" }
B.ICON = "Interface\\Icons\\INV_Scroll_03"
-- The game's own windows the first run never opens over: you are busy with one of them
B.BUSY = { "GameMenuFrame", "WorldMapFrame", "MerchantFrame", "BankFrame", "MailFrame", "QuestFrame", "GossipFrame",
           "SettingsPanel", "InterfaceOptionsFrame", "AuctionHouseFrame", "AuctionFrame", "TradeFrame", "LootFrame",
           "CinematicFrame", "MovieFrame", "SpellBookFrame", "CharacterFrame", "TalentFrame", "PlayerTalentFrame" }

ns.RegisterSetting({
    key = "guideChord", kind = "boolean", default = true, command = "guidechord", section = "Fishing",
    label = "Select + Start opens the Field Guide",
    tip = "hold the back button (Select) and press Start, or press both together, to open or close the Field Guide. The two buttons are only watched, never taken: pressed alone, each does what the game has it do",
})
ns.RegisterSaved("guideBasicsShown", function(old) return old == true or nil end)

local function Key(key) return ns.KeyText and ns.KeyText(key) or key end
local function Muted(text)
    local G = ns.Guide
    return ((G and G.Grey and G.Grey()) or "|cff9aa3b5") .. text .. "|r"
end
local function Bullets(lines)
    local out = {}
    for i, line in ipairs(lines) do out[i] = "- " .. line end
    return table.concat(out, "\n")
end
local function Off(switch) return switch ~= nil and ns.db ~= nil and ns.db[switch] == false end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
-- Each row: its key, icon, name, the line under its name, its points (each says why), a closing line, and the
-- switch it depends on (said when it is off, unless its closing line says so: offSaid)
function B.Rows()
    local back, start, r3, lb = Key("PADBACK"), Key("PADFORWARD"), Key("PADRSTICK"), Key("PADLSHOULDER")
    return {
        { key = "guide", icon = "Interface\\Icons\\INV_Misc_Book_09", name = L["The Field Guide"],
          sub = L["%s + %s opens it"]:format(back, start), switch = "guideChord",
          points = { L["Hold %s and press %s to open or close it. Both buttons stay the game's, so pressed alone they do what they always did."]:format(back, start),
                     L["The Field Guide button on your gamepad bar and the one under the game's menu open it too."],
                     L["LB and RB go along the pages, the d-pad up and down the list. B closes it."] },
          lore = L["It fills in as you play: the creatures you fight, the places you walk, what you gather and what it pays."] },
        { key = "bags", icon = "Interface\\Icons\\INV_Misc_Bag_08", name = L["Bags"],
          sub = L["%s sorts them and moves what you point at"]:format(r3), switch = "padSort",
          points = { L["With your bags open, %s sorts them. The game's own bags stay as they are; the HUD only adds the button."]:format(r3),
                     L["At a vendor, the bank, a trade or the mailbox, %s moves the item you point at. One press, so you need no menu to sell or bank it."]:format(r3),
                     L["Hold %s on an item to try it on, mark it, see its details or destroy it."]:format(r3) },
          lore = L["Outside those windows %s is the game's again."]:format(r3) },
        { key = "vendor", icon = "Interface\\Icons\\INV_Misc_Coin_01", name = L["Vendors and Smart sell"],
          sub = L["Sells what a vendor pays best for"], switch = "vendor",
          points = { L["Smart sell stands beside the vendor's tabs. It lists what it would sell and waits for your yes, so nothing goes by mistake."],
                     L["Once you have looked at the auction house, it keeps what sells better there and what your professions still need."],
                     L["What you mark to keep is never sold."] } },
        { key = "talk", icon = "Interface\\Icons\\INV_Misc_Note_01", name = L["Quest talk"],
          sub = L["Talking to someone becomes a scene"], switch = "questTalk", offSaid = true,
          points = { L["You and the NPC face each other, with their words, what the quest asks and its rewards on one screen."],
                     L["The right stick scrolls long words. The game's own window works underneath, so the controller does what it always does there."] },
          lore = L["It is off at first because it is still new. Switch it on in the HUD's options."] },
        { key = "dungeons", icon = "Interface\\Icons\\INV_Misc_Key_03", name = L["Dungeons on the map"],
          sub = L["%s on the world map"]:format(lb), switch = "dungeonMaps",
          points = { L["Open the world map and press %s: the dungeons of the zone you look at, each with its map and bosses."]:format(lb),
                     L["%s again, or B, closes it, and the game's map is as it was."]:format(lb),
                     L["Inside a dungeon, the world map opens on its map, at the floor you were on."] } },
        { key = "fishing", icon = "Interface\\Icons\\INV_Misc_Fish_02", name = L["Fishing with one button"],
          sub = L["With a pole in your hands, interact casts"], switch = "fishMode",
          points = { L["With a fishing pole in your hands, your interact button casts. When the float bobs, the same button hooks the fish."],
                     L["Press it twice quickly to put bait on the pole."],
                     L["B puts the pole away and gives you back your weapons."] },
          lore = L["It never acts in a fight, and /cchud fish pauses it when you want the button to yourself."] },
        { key = "options", icon = "Interface\\Icons\\INV_Misc_Gear_01", name = L["Options and modules"],
          sub = L["Options > AddOns > ControllerCam > HUD"],
          points = { L["Every part of the HUD has a switch there. A part you switch off is not loaded after the next reload, so it costs nothing."],
                     L["Where the game has a setting of its own, the HUD uses that one, so the game's menus and the HUD's always agree."],
                     L["The gear at the top of the Field Guide opens them, and so does /cchud config."] },
          verb = L["Open"] },
    }
end

S.basics = {
    List = function()
        local out = {}
        for _, row in ipairs(B.Rows()) do
            if Off(row.switch) then row.sub = row.sub .. "     " .. L["(off)"] end
            out[#out + 1] = row
        end
        return out
    end,
    Detail = function(row)
        local facts = Bullets(row.points)
        if Off(row.switch) and not row.offSaid then facts = facts .. "\n\n" .. Muted(L["Switched off in your options."]) end
        return { name = row.name, icon = row.icon, facts = facts, lore = row.lore }
    end,
    Summary = function()
        return L["What the HUD adds to the controller, and why. This page stays in the Field Guide, as its last tab."]
    end,
    Verb = function(row) return row.verb end,
    -- Y, on every row: the HUD's options, as the gear at the top does (the page orders nothing, so Y is free here)
    Extra = { words = L["Options"], Run = function(W) B.OpenOptions(W) end },
    Activate = function(row, W)
        if row.key ~= "options" then return false end
        return B.OpenOptions(W)
    end,
    empty = L["Nothing to show here."],
}

-- The HUD's options in the game's own settings (Options.lua). The Field Guide closes first: it is drawn over them.
function B.OpenOptions(W)
    W = W or ns.GuideWindow
    if InCombatLockdown() then ns.Say(L["Not in combat."]); return false end
    if not ns.OpenOptions then ns.Say(L["The options panel is not available in this client."]); return false end
    if W then W:Close() end
    ns.OpenOptions()
    return true
end

---------------------------------------------------------------------------
-- The first run
---------------------------------------------------------------------------
local function Shown(name)
    local f = rawget(_G, name)
    return type(f) == "table" and ns.ShownPlain and ns.ShownPlain(f) or false
end

-- What keeps the first run waiting, or nil
function B.InTheWay()
    if InCombatLockdown() then return "fight" end
    if ns.Dialog and ns.Dialog.visible then return "question" end
    local W = ns.GuideWindow
    if W and W.frame and W.frame:IsShown() then return "open" end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return "dead" end
    for _, name in ipairs(B.BUSY) do
        if Shown(name) then return name end
    end
    return nil
end

function B.Due()
    local G, db = ns.Guide, ns.db
    return db ~= nil and not db.guideBasicsShown and db.asked ~= false and G ~= nil and G.active == true
end

function B.Later(seconds)
    if B.waiting or not (C_Timer and C_Timer.After) then return end
    B.waiting = true
    C_Timer.After(seconds, ns.Protect(function()
        B.waiting = false
        B.Try()
    end))
end

-- Opens the Field Guide on this page, once: true when it did
function B.Try()
    if not B.Due() then return false end
    local why = B.InTheWay()
    if why then
        if why ~= B.lastWhy then ns.Note("basics wait: %s", why) end
        B.lastWhy = why
        B.Later(B.AGAIN)
        return false
    end
    ns.db.guideBasicsShown = true
    B.Open()
    ns.Note("basics shown on the first run")
    return true
end

-- The Field Guide started (Guide.lua's Apply): the first run's look, a while later
function B.Start()
    if B.Due() then B.Later(B.WAIT) end
end

-- The Field Guide at this page (/cchud basics)
function B.Open()
    local W = ns.GuideWindow
    if not W then return end
    W:Open()
    W:Page("basics")
end

ns.RegisterCommand("basics", function() B.Open() end, "/cchud basics",
    "open the Field Guide at its Basics page: what the HUD adds to the controller, and why")

---------------------------------------------------------------------------
-- Select + Start
---------------------------------------------------------------------------
function B.On()
    local G, db = ns.Guide, ns.db
    return db ~= nil and db.guideChord ~= false and G ~= nil and G.active == true and ns.IsGamepadUI() == true
end

local function Held(key) return ns.KeyHeld(key) end

-- Both down now? (from an event, the button it names is down whatever IsKeyDown says yet)
function B.Both(pressed)
    for _, key in ipairs(B.CHORD) do
        if key ~= pressed and not Held(key) then return false end
    end
    return true
end

-- Both down: once for each time they are pressed together
function B.Seen(pressed, route)
    local both = B.Both(pressed)
    if not both then B.down = false; return false end
    if B.down then return false end
    B.down = true
    B.route = route
    if not B.On() then return false end
    if InCombatLockdown() then ns.Say(L["Not in combat."]); return false end
    B.count = B.count + 1
    -- open or closed as the buttons went down decides it: should the game take Start for Escape, the Field Guide's
    -- own Escape closes it first, and the chord must not open it again
    local W = ns.GuideWindow
    local wasOpen = W and W.frame and W.frame:IsShown() and true or false
    -- (on the next frame: the game handles its own press first)
    local function Go()
        if W and not InCombatLockdown() then
            if wasOpen then W:Close() else W:Open() end
        end
        local radial = rawget(_G, "GamepadRadial")             -- (only looked at: did the game's wheel come up?)
        B.wheel = type(radial) == "table" and ns.ShownPlain and ns.ShownPlain(radial) or false
        ns.Note("Select + Start (%s): Field Guide %s, the game's wheel %s", route,
            W and W.frame and W.frame:IsShown() and "open" or "closed", B.wheel and "up" or "not up")
    end
    if C_Timer and C_Timer.After then C_Timer.After(0, ns.Protect(Go)) else Go() end
    return true
end

local watch = CreateFrame("Frame")
local since = 0
local function Look(_, dt)
    since = since + (dt or 0)
    if since < B.LOOK then return end
    since = 0
    if B.heard then watch:SetScript("OnUpdate", nil); return end
    if Held(B.CHORD[1]) or Held(B.CHORD[2]) then B.Seen(nil, "look") else B.down = false end
end
watch:SetScript("OnEvent", ns.Protect(function(_, event, button)
    if event == "GAMEPAD_BUTTON_UP" then
        for _, key in ipairs(B.CHORD) do if button == key then B.down = false end end
        return
    end
    for _, key in ipairs(B.CHORD) do
        if button == key then
            -- (the game sends it for these two: no need to look any more. Heard for another button only, it is
            -- not known to come for these, which the game keeps for itself)
            if not B.heard then
                B.heard = true
                watch:SetScript("OnUpdate", nil)
            end
            B.Seen(button, "event")
        end
    end
end))

-- Watching while the Field Guide runs and the chord is on; nothing at all otherwise
function B.Watch()
    local on = B.On()
    if on == B.watching then return end
    B.watching = on
    B.down = false
    if on then
        pcall(watch.RegisterEvent, watch, "GAMEPAD_BUTTON_DOWN")
        pcall(watch.RegisterEvent, watch, "GAMEPAD_BUTTON_UP")
        if not B.heard then since = 0; watch:SetScript("OnUpdate", ns.Protect(Look)) end
    else
        watch:UnregisterAllEvents()
        watch:SetScript("OnUpdate", nil)
    end
end

function B.Describe()
    return ("Select + Start %s, %s, heard by %s, used %d times (the game's wheel up at the last: %s); basics shown %s")
        :format(ns.db and ns.db.guideChord ~= false and "on" or "off", B.watching and "watched" or "not watched",
            B.heard and "the game's event" or "looking", B.count, tostring(B.wheel),
            tostring(ns.db and ns.db.guideBasicsShown or false))
end

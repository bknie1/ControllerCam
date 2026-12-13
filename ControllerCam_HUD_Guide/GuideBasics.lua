-- ControllerCam HUD: the Field Guide's Basics page (ns.GuidePages.basics), the first run, and Select held.
--   * The Basics page: what the HUD adds to the controller, one row each (the Field Guide itself, bags, vendors,
--     quest talk, dungeons, fishing, the options), each with the buttons and why they are there. It is the Field
--     Guide's last tab, so LB from the Recent page reaches it. Y (on any row) opens the HUD's options, as the gear
--     at the top of the Field Guide does with the mouse or the game's cursor.
--   * The first run: once on an account, a little after the HUD's first questions have been answered (Welcome.lua),
--     the Field Guide opens on this page. Never in a fight, never over a question of ours or one of the game's
--     own windows (it waits, and looks again a few seconds later), and never again after that: /cchud basics
--     opens it whenever you want it.
--   * Select held: holding the back button (Select) for B.HOLD seconds opens or closes the Field Guide, and so does
--     Select + Start (Select held and Start pressed, or both together). Both buttons are only watched, never
--     bound: the game keeps them, so a short press does what the game has it do (Start its menu, Select its
--     interface focus, whose "nothing to focus" line World.lua keeps off the screen). Watching is the game's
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
B.HOLD = 0.5                -- seconds Select is held for the long press
B.CHORD = { "PADBACK", "PADFORWARD" }
B.ICON = "Interface\\Icons\\INV_Scroll_03"
-- The game's own windows the first run never opens over: you are busy with one of them
B.BUSY = { "GameMenuFrame", "WorldMapFrame", "MerchantFrame", "BankFrame", "MailFrame", "QuestFrame", "GossipFrame",
           "SettingsPanel", "InterfaceOptionsFrame", "AuctionHouseFrame", "AuctionFrame", "TradeFrame", "LootFrame",
           "CinematicFrame", "MovieFrame", "SpellBookFrame", "CharacterFrame", "TalentFrame", "PlayerTalentFrame" }

ns.RegisterSetting({
    key = "guideChord", kind = "boolean", default = true, command = "guidechord", section = "Fishing",
    label = "Hold Select to open the Field Guide",
    tip = "hold the back button (Select) for half a second, or press it with Start, to open or close the Field Guide. The button keeps its game binding: a short press works as usual",
})
ns.RegisterSaved("guideBasicsShown", function(old) return old == true or nil end)

-- A button's icon in a line of text, a little under the line's own height (size: the font's, before the text
-- scale): left to fill the line, the icon makes it taller than the others, and the words around it shift
local function Key(key, size)
    local px = math.floor(size * 0.85 * ((ns.db and ns.db.textScale) or 1) + 0.5)
    return ns.KeyText and ns.KeyText(key, px) or key
end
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
    -- (the points are written at 10, the line under a row's name at 9: GuideWindow.lua)
    local back, start, r3, lb = Key("PADBACK", 10), Key("PADFORWARD", 10), Key("PADRSTICK", 10), Key("PADLSHOULDER", 10)
    local subBack, subR3, subLb = Key("PADBACK", 9), Key("PADRSTICK", 9), Key("PADLSHOULDER", 9)
    return {
        { key = "guide", icon = "Interface\\Icons\\INV_Misc_Book_09", name = L["The Field Guide"],
          sub = L["Hold %s to open it"]:format(subBack), switch = "guideChord",
          points = { L["Hold %s for half a second to open or close it. A short press works as usual."]:format(back),
                     L["%s + %s does the same."]:format(back, start),
                     L["You can also open it with the Field Guide buttons in the game's menu and on your gamepad bar."],
                     L["Use LB and RB to turn the pages and the d-pad to move up and down the list. Press B to close it."] },
          lore = L["It fills in as you play: the creatures you fight, the places you walk, what you gather and what it pays."] },
        { key = "bags", icon = "Interface\\Icons\\INV_Misc_Bag_08", name = L["Bags"],
          sub = L["Press %s to sort them and move what you point at"]:format(subR3), switch = "padSort",
          points = { L["With your bags open, press %s to sort them. The game's bags are unchanged; the HUD only adds the button."]:format(r3),
                     L["At a vendor, the bank, a trade or the mailbox, press %s to move the item you point at. One press sells or banks it, with no menu."]:format(r3),
                     L["Hold %s on an item to try it on, mark it, see its details or destroy it."]:format(r3) },
          lore = L["Outside those windows %s works as usual."]:format(r3) },
        { key = "vendor", icon = "Interface\\Icons\\INV_Misc_Coin_01", name = L["Vendors and Smart sell"],
          sub = L["Sells what a vendor pays best for"], switch = "vendor",
          points = { L["Smart sell is beside the vendor's tabs. It lists what it would sell and asks you to confirm, so nothing is sold by mistake."],
                     L["Once you have visited the auction house, items that sell better there and items your professions still need are kept."],
                     L["What you mark to keep is never sold."] } },
        { key = "talk", icon = "Interface\\Icons\\INV_Misc_Note_01", name = L["Quest talk"],
          sub = L["Talking to someone becomes a scene"], switch = "questTalk", offSaid = true,
          points = { L["You and the NPC face each other, with their words, what the quest asks and its rewards on one screen."],
                     L["Scroll long text with the right stick. The game's window still works underneath, so the controller works there as usual."] },
          lore = L["It is off at first because it is still new. Switch it on in the HUD's options."] },
        { key = "dungeons", icon = "Interface\\Icons\\INV_Misc_Key_03", name = L["Dungeons on the map"],
          sub = L["%s on the world map"]:format(subLb), switch = "dungeonMaps",
          points = { L["Open the world map and press %s: the dungeons of the zone you look at, each with its map and bosses."]:format(lb),
                     L["Press %s again, or B, to close it; the game's map is unchanged."]:format(lb),
                     L["Inside a dungeon, the world map opens on its map, at the floor you were on."] } },
        { key = "fishing", icon = "Interface\\Icons\\INV_Misc_Fish_02", name = L["Fishing with one button"],
          sub = L["With a pole in your hands, press interact to cast"], switch = "fishMode",
          points = { L["With a fishing pole in your hands, press your interact button to cast. When the float bobs, press it again to hook the fish."],
                     L["Press it twice quickly to put bait on the pole."],
                     L["Press B to put the pole away and take your weapons back."] },
          lore = L["It is never active in a fight, and /cchud fish pauses it when you want the button back."] },
        { key = "options", icon = "Interface\\Icons\\INV_Misc_Gear_01", name = L["Options and modules"],
          sub = L["Options > AddOns > ControllerCam > HUD"],
          points = { L["Every part of the HUD has a switch there. A part you switch off is not loaded after the next reload, so it costs nothing."],
                     L["Where the game has its own setting, the HUD uses it, so the game's menus and the HUD's always match."],
                     L["Open them with the gear at the top of the Field Guide, or with /cchud config."] } },
    }
end

-- With mouse and keyboard: the same parts, said as they are used there (no controller button is named)
local MOUSE = {
    guide = { sub = L["Type /cchud guide to open it"],
              points = { L["Type /cchud guide, or give Field Guide a key in the game's Options > Keybindings, under AddOns."],
                         L["Click a tab to turn to its page, and turn the mouse wheel to move down the list. Press Esc to close it."] } },
    bags = { sub = L["Sort them and move what you point at, with keys of your own"],
             points = { L["Give Sort your bags, Quick move and Item actions keys in Options > Keybindings, under AddOns."],
                        L["At a vendor, the bank, a trade or the mailbox, point at an item and press your Quick move key. One press sells or banks it, with no menu."],
                        L["With your Item actions key you can try an item on, mark it, see its details or destroy it."] },
             lore = false },
    talk = { points = { L["You and the NPC face each other, with their words, what the quest asks and its rewards on one screen."],
                        L["Scroll long text with the mouse wheel. The game's window still works underneath."] } },
    dungeons = { sub = L["A Dungeons button on the world map"],
                 points = { L["Open the world map and click Dungeons along the top: the dungeons of the zone you look at, each with its map and bosses."],
                            L["Click World map, or close the map, to go back; the game's map is unchanged."],
                            L["Inside a dungeon, the world map opens on its map, at the floor you were on."] } },
    fishing = { sub = L["With a pole in your hands, click the prompt to cast"],
                points = { L["With a fishing pole in your hands, click the prompt, or press your Interact key, to cast. To hook the fish, press Interact or right-click the float."],
                           L["With an Interact key, press it twice quickly to put bait on the pole."],
                           L["Click the line under the prompt to put the pole away and take your weapons back."] } },
}

local function ForInput(row)
    local mouse = not ns.IsGamepadUI() and MOUSE[row.key]
    if not mouse then return row end
    row.sub, row.points = mouse.sub or row.sub, mouse.points or row.points
    if mouse.lore == false then row.lore = nil end
    return row
end

S.basics = {
    List = function()
        local out = {}
        for _, row in ipairs(B.Rows()) do
            row = ForInput(row)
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
        return ns.ByInput(L["What the HUD adds to the controller, and why. This page is always the Field Guide's last tab."],
            L["What the HUD adds to the game, and why. This page is always the Field Guide's last tab."])
    end,
    -- Y, on every row: the HUD's options, as the gear at the top does (the page orders nothing, so Y is free here).
    -- A does nothing on this page: its rows only teach
    Extra = { words = L["Options"], Run = function(W) B.OpenOptions(W) end },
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
-- Select held, or Select + Start
---------------------------------------------------------------------------
function B.On()
    local G, db = ns.Guide, ns.db
    return db ~= nil and db.guideChord ~= false and G ~= nil and G.active == true and ns.IsGamepadUI() == true
end

local function Held(key) return ns.KeyHeld(key) end
local SELECT, START = B.CHORD[1], B.CHORD[2]

-- Opens or closes the Field Guide: once for each press (B.used). Open or closed as the press began decides it:
-- should the game take Start for Escape, the Field Guide's own Escape closes it first, and this must not open it
-- again
function B.Use(route, kind)
    B.used = true
    B.route, B.kind = route, kind
    if not B.On() then return false end
    if InCombatLockdown() then ns.Say(L["Not in combat."]); return false end
    B.count = B.count + 1
    local W = ns.GuideWindow
    local wasOpen = W and W.frame and W.frame:IsShown() and true or false
    -- (on the next frame: the game handles its own press first)
    local function Go()
        if W and not InCombatLockdown() then
            if wasOpen then W:Close() else W:Open() end
        end
        local radial = rawget(_G, "GamepadRadial")             -- (only looked at: did the game's wheel come up?)
        B.wheel = type(radial) == "table" and ns.ShownPlain and ns.ShownPlain(radial) or false
        ns.Note("Select %s (%s): Field Guide %s, the game's wheel %s", kind, route,
            W and W.frame and W.frame:IsShown() and "open" or "closed", B.wheel and "up" or "not up")
    end
    if C_Timer and C_Timer.After then C_Timer.After(0, ns.Protect(Go)) else Go() end
    return true
end

-- A button went down (from the game's event, or seen held): Select starts the clock for the long press; the two
-- of them down together are the chord
function B.Press(key, route)
    if key == SELECT then B.selectAt, B.used = GetTime(), false end
    local selectDown = key == SELECT or B.selectAt ~= nil or Held(SELECT)
    local startDown = key == START or Held(START)
    -- (once for each time the two are pressed together: Start pressed again with Select still held is another)
    if selectDown and startDown and not B.both then
        B.both = true
        return B.Use(route, "+ Start")
    end
    return false
end

function B.Release(key)
    B.both = false
    if key == SELECT then B.selectAt = nil end
end

-- Every B.LOOK seconds while watching: the buttons' state, where the game sends no event for them, and the long
-- press of Select
local watch = CreateFrame("Frame")
local since = 0
local was = {}
function B.Tick()
    if not B.heard then
        for _, key in ipairs(B.CHORD) do
            local down = Held(key) and true or false
            if down and not was[key] then B.Press(key, "look")
            elseif not down and was[key] then B.Release(key) end
            was[key] = down
        end
    end
    if B.selectAt and not B.used and GetTime() - B.selectAt >= B.HOLD then
        if Held(START) then B.used = true else B.Use(B.heard and "event" or "look", "held") end
    end
    -- (the game's events heard, and Select up: nothing to time, nothing to look at)
    if B.heard and not B.selectAt then watch:SetScript("OnUpdate", nil) end
end
local function Look(_, dt)
    since = since + (dt or 0)
    if since < B.LOOK then return end
    since = 0
    B.Tick()
end
local function Looking()
    if not watch:GetScript("OnUpdate") then since = 0; watch:SetScript("OnUpdate", ns.Protect(Look)) end
end
watch:SetScript("OnEvent", ns.Protect(function(_, event, button)
    if button ~= SELECT and button ~= START then return end
    -- (the game sends it for these two: the look at them every frame is no longer needed. Heard for another button
    -- only, it is not known to come for these, which the game keeps for itself)
    B.heard = true
    if event == "GAMEPAD_BUTTON_UP" then
        was[button] = false
        B.Release(button)
        return
    end
    was[button] = true
    if button == SELECT then Looking() end                       -- (the long press is timed)
    B.Press(button, "event")
end))

-- Watching while the Field Guide runs and this is on; nothing at all otherwise
function B.Watch()
    local on = B.On()
    if on == B.watching then return end
    B.watching = on
    B.selectAt, B.used, B.both = nil, false, false
    for k in pairs(was) do was[k] = nil end
    if on then
        pcall(watch.RegisterEvent, watch, "GAMEPAD_BUTTON_DOWN")
        pcall(watch.RegisterEvent, watch, "GAMEPAD_BUTTON_UP")
        if not B.heard then Looking() end
    else
        watch:UnregisterAllEvents()
        watch:SetScript("OnUpdate", nil)
    end
end

function B.Describe()
    return ("Select held / + Start %s, %s, heard by %s, used %d times (the last: %s; the game's wheel up: %s); basics shown %s")
        :format(ns.db and ns.db.guideChord ~= false and "on" or "off", B.watching and "watched" or "not watched",
            B.heard and "the game's event" or "looking", B.count, tostring(B.kind), tostring(B.wheel),
            tostring(ns.db and ns.db.guideBasicsShown or false))
end

-- ControllerCam HUD: one-button fishing.
-- With a fishing pole in your hands, your interact button is your fishing button. While no line is out and
-- there is nothing to interact with, it casts your line. While the float is out it is the game's own interact
-- button again, so the same press hooks the fish when the float bobs. The catch is taken for you. Nothing to
-- switch on: it is there while you hold a pole and gone when you put it away, and never in a fight.
-- /cchud fish (or its key binding) pauses it, for when you want the button to yourself with a pole in hand.
--
-- How: while the button should cast, it is bound to the Fishing spell (a binding override, as the game
-- provides for addons; set and cleared out of combat only). At every other moment there is no override at
-- all: the button is the game's. Nothing is pressed for you: each cast and each hook is your press.
--
-- Which button: the keys bound to the game's Interact, if any. The Gamepad UI keeps its interact button to
-- itself (it is not a key binding), so there it is PAD3 (Square, or X), the button the game starts with;
-- /cchud fishkey names another.
--
-- Another button, a trigger say: it is not the game's interact button, so there is nothing of the game's to
-- give it back to while the float is out. Then it is bound to the game's Interact command for that time, which
-- is what hooks the fish; and it casts whether or not something stands in front of you, since it was never
-- your way of interacting.
--
-- Bait: press the button twice quickly and the second press puts your best bait on the pole, when the pole has
-- none. From the moment your cast is sent (not when the game says it began, a moment later: a quick second press
-- came too soon for that) and for a little under a second, the button is bound to a button of the game's secure
-- kind that uses the bait; after that it is as described above. No fish bites that early, so no catch is lost.
--
-- Cast again (on unless you turn it off): while the float is out, your fishing button still hooks the fish (the
-- one button does the catching), and A (Cross) casts a fresh line in one press (a bad spot, a float out of
-- sight), bound to the Fishing spell for that time. With this off, or with A as your fishing button, A is yours.
--
-- Back (B, or Circle): while the button casts, it puts the pole away and takes back the weapons you held before
-- it (remembered for each character), as the game's equip command does; with none remembered it just ends
-- fishing mode for now. Not while a window of the game's is open: B closes it, as always.
--
-- With mouse and keyboard (the game's mouse and keyboard UI, with the HUD on there too): no controller button is
-- bound. The fishing button is your Interact key, when one is bound in the game's Key Bindings, and the rest is
-- clicked on the prompt: the prompt itself casts (a button of the game's secure kind lies over it), the line under
-- it puts the pole away, the quiet line under your bars brings fishing mode back. The float is hooked as the game
-- does it: your Interact key, or a right-click on the float. The gamepad bars are left alone.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local F = { active = false, paused = false, state = nil, keys = {} }
ns.Fishing = F


ns.RegisterSetting({
    key = "fishRecast", kind = "boolean", default = true, command = "fishrecast", section = "Fishing",
    label = "One press to cast again",
    tip = "while the float is out, press your fishing button to hook the fish and A to cast a fresh line in one press. Off: A works as usual",
})

ns.RegisterSetting({
    key = "fishBait", kind = "boolean", default = true, command = "fishbait", section = "Fishing",
    label = "Bait on a double press",
    tip = "press your fishing button twice quickly to put the best bait in your bags on your pole, when it has none",
})

ns.RegisterSetting({
    key = "fishHideBars", kind = "boolean", default = true, command = "fishhidebars", section = "Fishing",
    label = "Gamepad bars put away while fishing",
    tip = "with a fishing pole in your hands the gamepad bars are hidden, so you can see the water clearly; the fishing prompt gives the button to cast. The bars come back as soon as a fight starts or you put the pole away",
})

F.BARS = "GamepadMainActionBarFrame"
F.KEY = "PAD3"                -- the Gamepad UI's interact button to begin with
F.DOUBLE = 0.8                -- a second press this soon after your cast was sent is a double press
F.BACK = "PAD2"               -- B / Circle: the pole away, your weapons back
F.HOOK = "PAD1"               -- A / Cross: casts again while the float is out (the fishing button hooks)
-- Bait, best first: the item, and what it adds to your fishing
F.BAITS = { { 6533, 100 }, { 7307, 75 }, { 6532, 75 }, { 6811, 50 }, { 6530, 50 }, { 6529, 25 } }
local POLE_SUBCLASS = 20      -- the game's item sub-class of fishing poles (a weapon)

-- Is a controller in use (the Gamepad UI)? Else mouse and keyboard: see the top of this file.
function F.Pad() return ns.IsGamepadUI() end

ns.RegisterSaved("fishKey", function(old)
    return (type(old) == "string" and old:match("^PAD%w+$")) and old or nil
end)

local owner = CreateFrame("Frame", "ControllerCamHUD_FishingKeys", UIParent)

-- The weapons you held before the pole, for each character: { [16] = item, [17] = item }
ns.RegisterSaved("fishWeapons", function(old)
    local out = {}
    for who, rec in pairs(type(old) == "table" and old or {}) do
        if type(who) == "string" and type(rec) == "table" then
            out[who] = { [16] = tonumber(rec[16]), [17] = tonumber(rec[17]) }
        end
    end
    return out
end)

---------------------------------------------------------------------------
-- What the game knows
---------------------------------------------------------------------------
function F.HasPole()
    local id = GetInventoryItemID and GetInventoryItemID("player", 16)
    if not id or ns.IsSecret(id) then return false end
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not get then return false end
    local ok, _, _, _, _, _, classID, subID = pcall(get, id)
    return ok and classID == 2 and subID == POLE_SUBCLASS or false
end

-- The Fishing spell by its name in your language (every rank shares it)
function F.Spell()
    local get = (C_Spell and C_Spell.GetSpellName) or GetSpellInfo
    if not get then return nil end
    for id in pairs(ns.CastBar and ns.CastBar.FISHING or { [7620] = true }) do
        local ok, name = pcall(get, id)
        if ok and type(name) == "string" and not ns.IsSecret(name) and name ~= "" then return name end
    end
    return nil
end

-- Is your line out? (you are channelling a fishing spell)
function F.LineOut()
    if not UnitChannelInfo then return false end
    local ok, name, _, _, _, _, _, _, spellID = pcall(UnitChannelInfo, "player")
    if not ok or not name then return false end
    if ns.IsSecret(spellID) then return false end
    return (ns.CastBar and ns.CastBar.FISHING or {})[spellID or 0] and true or false
end

-- Are you casting something (not fishing: putting bait on, say)? The prompt to cast steps aside meanwhile.
function F.Casting()
    if not UnitCastingInfo then return false end
    local ok, name = pcall(UnitCastingInfo, "player")
    return ok and name ~= nil and true or false
end

-- Is there something to interact with (someone to talk to, a thing to open)? Then the button is needed for that.
function F.Busy()
    if not UnitExists then return false end
    local ok, there = pcall(UnitExists, "softinteract")
    return ok and ns.Yes(there)
end

-- Your Fishing skill: its level, what is added to it right now (bait, pole, anything else), and its cap
function F.Skill()
    local fishing = F.Spell()
    if GetProfessions and GetProfessionInfo then
        local ok, _, _, _, fish = pcall(GetProfessions)
        if ok and type(fish) == "number" then
            local ok2, _, _, rank, cap, _, _, _, bonus = pcall(GetProfessionInfo, fish)
            if ok2 and type(rank) == "number" and not ns.IsSecret(rank) then
                return rank, tonumber(bonus) or 0, tonumber(cap) or rank
            end
        end
    end
    if not (GetNumSkillLines and GetSkillLineInfo and fishing) then return nil end
    local ok, n = pcall(GetNumSkillLines)
    for i = 1, (ok and tonumber(n)) or 0 do
        local ok2, name, header, _, rank, _, bonus, cap = pcall(GetSkillLineInfo, i)
        if ok2 and name == fishing and not header and type(rank) == "number" then
            return rank, tonumber(bonus) or 0, tonumber(cap) or rank
        end
    end
    return nil
end

-- How long the bait on your pole still lasts, in seconds (nil without bait)
function F.BaitLeft()
    if not GetWeaponEnchantInfo then return nil end
    local ok, has, ms = pcall(GetWeaponEnchantInfo)
    if not ok or not ns.Yes(has) or type(ms) ~= "number" or ns.IsSecret(ms) then return nil end
    return ms / 1000
end

-- The best bait in your bags that you can use: its item, its name, and what it adds
function F.Bait()
    local count = (C_Item and C_Item.GetItemCount) or GetItemCount
    if not count then return nil end
    local usable = (C_Item and C_Item.IsUsableItem) or IsUsableItem
    for _, bait in ipairs(F.BAITS) do
        local ok, n = pcall(count, bait[1])
        if ok and type(n) == "number" and n > 0 then
            local can = true
            if usable then
                local ok2, yes = pcall(usable, bait[1])
                if ok2 and yes == false then can = false end
            end
            if can then
                local name
                local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
                if get then
                    local ok3, text = pcall(get, bait[1])
                    if ok3 and type(text) == "string" then name = text end
                end
                return bait[1], name or ("item:" .. bait[1]), bait[2]
            end
        end
    end
    return nil
end

-- Could a double press put bait on right now? (it is wanted, there is some, and the pole has none)
function F.BaitReady()
    if not (ns.db and ns.db.fishBait and SetOverrideBindingClick) then return false end
    if #F.Keys() == 0 then return false end                  -- (a double press needs a key: clicks cast)
    if F.BaitLeft() then return false end
    return F.Bait() ~= nil
end

-- The game's secure button that uses the bait (and, where the game asks what to put it on, names the pole)
local baitButton
local function BaitButton(id)
    if not id then return nil end
    if not baitButton then
        local ok, b = pcall(CreateFrame, "Button", "ControllerCamHUD_FishingBait", UIParent, "SecureActionButtonTemplate")
        if not ok or not b then return nil end
        baitButton = b
        if b.RegisterForClicks then pcall(b.RegisterForClicks, b, "AnyDown", "AnyUp") end
        F.baitButton = b
    end
    baitButton:SetAttribute("type", "item")
    baitButton:SetAttribute("item", "item:" .. id)
    baitButton:SetAttribute("target-slot", 16)
    return baitButton
end

local function Me()
    return ns.Inventory and ns.Inventory.Me and ns.Inventory.Me() or (UnitName and UnitName("player")) or "you"
end

-- What you hold now, while it is not the pole: remembered for B
function F.RememberWeapons()
    if F.HasPole() or not GetInventoryItemID then return end
    local main = GetInventoryItemID("player", 16)
    if not main or ns.IsSecret(main) then return end
    local off = GetInventoryItemID("player", 17)
    if ns.IsSecret(off) then off = nil end
    ns.db.fishWeapons = ns.db.fishWeapons or {}
    ns.db.fishWeapons[Me()] = { [16] = main, [17] = off }
end

-- B: the pole away and your weapons back (or, with none remembered, fishing mode off for now)
function F:Back()
    if InCombatLockdown() then return end
    local rec = ns.db.fishWeapons and ns.db.fishWeapons[Me()]
    if rec and rec[16] and EquipItemByName then
        pcall(EquipItemByName, rec[16], 16)
        if rec[17] then pcall(EquipItemByName, rec[17], 17) end
        ns.Note("fishing: B put the pole away")
        return
    end
    self.paused = true
    self:Bind()
    ns.Say(L["Fishing mode: off."])
end

-- Is a window of the game's open? (B is the game's then: it closes it)
local PANELS = { "left", "center", "right", "doublewide", "fullscreen" }
function F.WindowOpen()
    -- (the Field Guide is a window too, and the fish journal is a page of it: while it is open X casts nothing
    -- and B closes it, not the pole away)
    local guide = ns.GuideWindow and ns.GuideWindow.frame
    if guide and guide:IsShown() then return true end
    if GetUIPanel then
        for _, where in ipairs(PANELS) do
            local ok, panel = pcall(GetUIPanel, where)
            if ok and panel then return true end
        end
    end
    for _, name in ipairs({ "GameMenuFrame", "ContainerFrameCombinedBags", "ContainerFrame1", "SettingsPanel" }) do
        local f = _G[name]
        if type(f) == "table" and f.IsShown and f:IsShown() then return true end
    end
    -- the Gamepad UI's own windows (bags, character, a merchant) bring its cursor up: its buttons are the window's
    if ns.Rest and ns.Rest.CursorOut and ns.Rest.CursorOut() then return true end
    return false
end

local backButton
local function BackButton()
    if not backButton then
        backButton = CreateFrame("Button", "ControllerCamHUD_FishingBack", UIParent)
        backButton:SetScript("OnClick", ns.Protect(function() F:Back() end))
        F.backButton = backButton
    end
    return backButton
end

-- Never a trigger: in the Gamepad UI they are the game's Shift and Ctrl, which pick the gamepad bar in front, and
-- a binding of ours on one left the game refusing its own buttons until a /reload (see ns.PadKeys in Core.lua).
-- A trigger can't only be watched here either: a cast takes a press of a bound button.
function F.IsTrigger(key)
    if ns.IsPadModifier then return ns.IsPadModifier(key) end
    return key == "PADLTRIGGER" or key == "PADRTRIGGER"
end

-- The buttons that fish: your interact keys, or (the Gamepad UI has none) the one named for it
function F.Keys()
    local keys = {}
    if GetBindingKey then
        for _, key in ipairs({ GetBindingKey("INTERACTTARGET") }) do
            if type(key) == "string" and not F.IsTrigger(key) then keys[#keys + 1] = key end
        end
    end
    if #keys == 0 and F.Pad() then                            -- (none: the prompt is clicked)
        local chosen = ns.db and ns.db.fishKey
        keys[1] = (chosen and not F.IsTrigger(chosen)) and chosen or F.KEY
    end
    return keys
end

-- (why a trigger is not taken, and the button that fishes now)
function F.SayTriggers()
    ns.Say(L["The triggers can't be your fishing button. They switch between gamepad bars, and fishing on one stops the game's own buttons from working. Fishing is on %s."]:format(F.KeyName(F.Keys()[1] or F.KEY)))
end

-- A trigger kept as the fishing button from before: your interact button again, and said why, once
function F.LeaveTriggers()
    local chosen = ns.db and ns.db.fishKey
    if not (chosen and F.IsTrigger(chosen)) then return false end
    ns.db.fishKey = nil
    ns.Note("fishing: %s was the fishing button; the triggers stay the game's", chosen)
    F.SayTriggers()
    return true
end

-- Is this button the game's own interact button? (the hook is then the game's to do, with no binding of ours)
function F.IsInteract(key)
    local bound = false
    if GetBindingKey then
        for _, k in ipairs({ GetBindingKey("INTERACTTARGET") }) do
            if k == key then return true end
            bound = bound or type(k) == "string"
        end
    end
    -- (the Gamepad UI's own interact button, while no key binding of yours says otherwise: one on a trigger, left
    -- to the game, leaves X to be bound to Interact like any other button)
    return key ~= nil and key == F.KEY and F.Pad() and not bound
end

---------------------------------------------------------------------------
-- The hint on screen while the button casts
---------------------------------------------------------------------------
F.FLOAT = 40
local hint

-- Where the hint goes: where the game's cast bar sits. While the game's words are up (FishGame.lua, which can
-- land in the same place) it goes under them, so neither covers the other.
function F.PlaceHint()
    if not hint then return end
    local game = ns.FishGame and ns.FishGame.frame
    local under = (game and game:IsShown() and game.foot) or false     -- (the foot of its words)
    if under == hint.under then return end
    hint.under = under
    hint:ClearAllPoints()
    if under then hint:SetPoint("TOP", under, "BOTTOM", 0, -4)
    elseif _G.PlayerCastingBarFrame then hint:SetPoint("BOTTOM", _G.PlayerCastingBarFrame, "BOTTOM", 0, 0)
    else hint:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 294) end
end

local function Hint()
    if hint then return hint end
    hint = CreateFrame("Frame", "ControllerCamHUD_FishingHint", UIParent)
    hint:SetSize(260, 40)
    hint:SetFrameStrata("MEDIUM")
    F.PlaceHint()
    hint.icon = hint:CreateTexture(nil, "ARTWORK")
    hint.icon:SetTexture(ns.media.bobber)
    hint.icon:SetSize(F.FLOAT, F.FLOAT)                         -- large enough to be seen from the couch
    hint.text = ns.FontString(hint, 12, "CENTER")
    hint.text:SetPoint("CENTER", hint, "CENTER", F.FLOAT / 2, 0)
    hint.icon:SetPoint("RIGHT", hint.text, "LEFT", -6, 0)
    hint.sub = ns.FontString(hint, 10, "CENTER")                -- bait in the bags and none on the pole: how
    hint.sub:SetPoint("TOP", hint, "CENTER", 0, -16)
    hint.sub:SetTextColor(unpack(ns.colors.muted))
    hint.sub:Hide()
    hint.back = ns.FontString(hint, 10, "CENTER")               -- B: the pole away
    hint.back:SetPoint("TOP", hint.sub, "BOTTOM", 0, -3)
    hint.back:SetTextColor(unpack(ns.colors.muted))
    hint.back:Hide()
    hint:Hide()
    hint:SetScript("OnUpdate", function(self)
        F.PlaceHint()                                            -- (the game's words come and go)
        self.icon:ClearAllPoints()                              -- the float bobs while it waits (still, when asked)
        self.icon:SetPoint("RIGHT", self.text, "LEFT", -6, ns.Calm() and 0 or math.sin(GetTime() * 3) * 3)
    end)
    F.hint = hint
    return hint
end

local function KeyName(key)
    if ns.KeyText then return ns.KeyText(key) end                  -- (your controller's own icons: PadIcons.lua)
    local text = GetBindingText and GetBindingText(key) or key
    return (type(text) == "string" and text ~= "") and text or key
end
F.KeyName = KeyName

---------------------------------------------------------------------------
-- The button
---------------------------------------------------------------------------
-- What the button should do right now: "cast", "recast" (the float is out: it casts again and A hooks), "hook"
-- (a button that is not the game's interact button, while the float is out), or nil for the game's own
function F:Want()
    if not self.active or self.paused or InCombatLockdown() or not F.HasPole() then return nil end
    -- a window open (bags, the character window, a vendor) or the controller's cursor out: every button is the
    -- window's, X and B above all (taken while you equipped the pole, B put it away instead of closing the bags)
    if F.WindowOpen() then return nil end
    local own = F.IsInteract(F.Keys()[1])
    -- a second press soon after your cast was sent: the bait (whether or not the game has said the line is out)
    if self.baitUntil and GetTime() < self.baitUntil and F.BaitReady() then return "bait" end
    if F.LineOut() then
        if ns.db.fishRecast and F.Keys()[1] ~= F.HOOK and F.Spell() then return "recast" end
        return (not own) and "hook" or nil
    end
    if own and F.Busy() then return nil end
    return F.Spell() and "cast" or nil
end

-- What the prompt says while the button casts: which button, and (with bait in your bags and none on the pole)
-- that a second press puts the best of it on
function F:Prompt()
    local h = Hint()
    local key = F.Keys()[1]
    if F.Pad() then
        h.text:SetText(L["Fishing: %s to cast"]:format(KeyName(key)))
    elseif key then
        h.text:SetText(L["Fishing: %s or click here to cast"]:format(KeyName(key)))
    else
        h.text:SetText(L["Fishing: click here to cast"])
    end
    local _, name = F.Bait()
    if key and name and not F.BaitLeft() and F.BaitReady() then
        h.sub:SetText(L["No bait: press %s twice to use %s"]:format(KeyName(key), name))
        h.sub:Show()
    else
        h.sub:SetText("")
        h.sub:Hide()
    end
    -- the last lines: B puts the pole away; and, with a controller, the fishing game's button opens the Field
    -- Guide's Fish page between casts (FishGame.lua, G:Press), said by what is found there
    local last = {}
    if self.back then
        last[1] = F.Pad() and L["%s to put the pole away"]:format(KeyName(F.BACK)) or L["Click here to put the pole away"]
    end
    local G = ns.FishGame
    if F.Pad() and G and G.Opens and G:Opens() then
        last[#last + 1] = L["%s for your catches, lures and guild board"]:format(KeyName(G.StartKey()))
    end
    if #last > 0 then
        h.back:SetText(table.concat(last, "\n"))
        h.back:Show()
    else
        h.back:Hide()
    end
    return h
end

-- The gamepad bars: out of sight while you fish (never in a fight)
function F:Bars()
    if not (ns.Rest and ns.Rest.Mute) then return end
    local hide = self.active and ns.db.fishHideBars and F.Pad() and not self.paused and self.pole
        and not InCombatLockdown() and true or false
    if hide ~= (self.barsHidden or false) then
        self.barsHidden = hide
        ns.Rest.Mute(F.BARS, hide)
    end
end

-- Fishing mode off with the pole still in your hands (B with no weapons to take back, /cchud fish): one button
-- brings it back, Y or, where your fishing uses that, a shoulder button, and a quiet line under your bars says which
F.RESUMES = { "PAD4", "PADRSHOULDER", "PADLSHOULDER" }
local resumers = {}
local Again
function F.ResumeKey()
    local taken = {}
    for _, key in ipairs(F.Keys()) do taken[key] = true end
    for _, key in ipairs(F.RESUMES) do
        if not taken[key] then return key end
    end
    return F.RESUMES[1]
end

-- The line that says so: small and quiet, under your own bars, out of the way of the cast bar and all that
-- happens in the middle of the screen. Under the player bar (clear of the pet's, which hangs there), under the
-- vertical bars, or, with neither, under the game's own player frame.
F.AGAIN_GAP, F.AGAIN_ALPHA = 16, 0.75
local again
function F.PlaceAgain()
    if not again then return end
    local UF = ns.UnitFrames
    local v = UF and UF.frames and UF.frames.vertical
    local p = UF and UF.frames and UF.frames.player
    local where = (v and v.on and "vertical") or (p and p.on and "player") or (_G.PlayerFrame and "game") or "none"
    if where == again.where then return end
    again.where = where
    again:ClearAllPoints()
    again.text:ClearAllPoints()
    if where == "player" then
        again:SetPoint("TOPLEFT", p.mover, "BOTTOMLEFT", 0, -F.AGAIN_GAP)
        again.text:SetPoint("LEFT", again, "LEFT", 0, 0)
    else
        if where == "vertical" then again:SetPoint("TOP", v.mover, "BOTTOM", 0, -6)
        elseif where == "game" then again:SetPoint("TOP", _G.PlayerFrame, "BOTTOM", 0, 0)
        else again:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 44, -80) end
        again.text:SetPoint(where == "none" and "LEFT" or "CENTER", again, where == "none" and "LEFT" or "CENTER", 0, 0)
    end
end

function Again()
    if again then return again end
    again = CreateFrame("Frame", "ControllerCamHUD_FishingAgain", UIParent)
    again:SetSize(120, 14)
    again:SetFrameStrata("LOW")
    again:SetAlpha(F.AGAIN_ALPHA)
    again.text = ns.FontString(again, 10, "LEFT")
    again.text:SetTextColor(unpack(ns.colors.muted))
    again.click = CreateFrame("Button", "ControllerCamHUD_FishingAgainClick", again)    -- (mouse and keyboard)
    again.click:SetAllPoints(again)
    again.click:SetScript("OnClick", ns.Protect(function() F:Resume() end))
    again.click:Hide()
    again:Hide()
    F.again = again
    return again
end

function F:Resume()
    if not self.paused then return end
    self.paused = false
    self:Bind()
end

function F:OfferResume()
    local want = nil
    if self.active and self.paused and F.HasPole() and F.Spell() and not InCombatLockdown() and not ns.arranging
            and not F.WindowOpen() then
        want = F.Pad() and F.ResumeKey() or "click"           -- (mouse and keyboard: the line is clicked)
    end
    if want ~= self.resumeKey then
        if self.resumeKey and resumers[self.resumeKey] then resumers[self.resumeKey]:Set(false) end
        if want and want ~= "click" then
            if ns.FishGame then ns.FishGame:Follow(); ns.FishGame:Bind() end      -- (the game lets its button go first)
            if not resumers[want] then
                resumers[want] = ns.PadKeys("FishResume", { want }, function() F:Resume() end,
                    function() F.resumeKey = nil end)                             -- (a fight took it: asked for anew)
            end
            resumers[want]:Set(true)
        end
        if self.state == nil and hint then hint:Hide() end        -- (nothing to cast: the cast bar's place is free)
        self.resumeKey = want
    end
    if want then
        local a = Again()
        a.text:SetText(want == "click" and L["Fishing mode: click here"] or L["%s Fishing mode"]:format(KeyName(want)))
        F.PlaceAgain()                                             -- (your bars change with the camera)
        a:Show()
        if want == "click" then a.click:Show() else a.click:Hide() end
    elseif again then
        again:Hide()
    end
end

function F:Bind()
    self:BindState()
    self:OfferResume()
end

function F:BindState()
    self:Buttons()
    self:Clicks()
end

function F:Buttons()
    -- the pole looked at again each time: put away a moment after the game said the gear changed (B, a swap),
    -- an old answer kept the bars put away and the prompt up after you stopped fishing
    self.pole = self.active and F.HasPole() or false
    self:Bars()
    if InCombatLockdown() then return end
    local pad = F.Pad()
    if pad then F.LeaveTriggers() end
    if pad ~= self.padMode then                                  -- (the input mode changed: everything bound anew)
        self.padMode, self.state = pad, false
    end
    local state = self:Want()
    -- B puts the pole away while the button casts (not when B is the fishing button, nor over a window); with mouse
    -- and keyboard the line saying so is clicked instead. Only with weapons to take back: B is yours else.
    local rec = ns.db.fishWeapons and ns.db.fishWeapons[Me()]
    local back = state == "cast" and rec and rec[16] and not F.WindowOpen()
        and (not pad or (F.Keys()[1] ~= F.BACK and SetOverrideBindingClick)) and true or false
    if state == self.state and back == (self.back or false) then
        if state == "cast" then                                  -- (bait put on, or run out; bait going on now)
            if F.Casting() then
                if hint then hint:Hide() end
            else
                self:Prompt():Show()
            end
        elseif state == nil and hint and hint:IsShown() then    -- (nothing to prompt)
            hint:Hide()
        end
        return
    end
    self.state, self.back = state, back
    ClearOverrideBindings(owner)
    if back and pad then SetOverrideBindingClick(owner, true, F.BACK, BackButton():GetName(), "LeftButton") end
    if state == "cast" then
        self.keys, self.spell = F.Keys(), F.Spell()
        for _, key in ipairs(self.keys) do
            if SetOverrideBindingSpell then SetOverrideBindingSpell(owner, true, key, self.spell) end
        end
        local key = self.keys[1]
        ns.Note("fishing: %s to cast (the game now says: %s)", tostring(key),
            tostring(key and GetBindingAction and GetBindingAction(key, true)))
        if F.Casting() then self:Prompt():Hide() else self:Prompt():Show() end   -- (bait going on: out of the way)
        if not self.told and key then                           -- said once, the first time it happens
            self.told = true
            ns.Say(L["Fishing mode: %s to cast your line, and again to hook the fish when the float bobs."]:format(KeyName(key)))
        end
    elseif state == "bait" then
        local button = BaitButton((F.Bait()))
        if button then
            for _, key in ipairs(F.Keys()) do SetOverrideBindingClick(owner, true, key, button:GetName(), "LeftButton") end
            ns.Note("fishing: a second press now puts bait on")
        end
        if hint then hint:Hide() end
    elseif state == "recast" then
        -- the fishing button hooks (the game's own interact where it is that, else bound to Interact), A casts again
        self.keys, self.spell = F.Keys(), F.Spell()
        if not F.IsInteract(self.keys[1]) then
            for _, key in ipairs(self.keys) do SetOverrideBinding(owner, true, key, "INTERACTTARGET") end
        end
        if pad and SetOverrideBindingSpell then SetOverrideBindingSpell(owner, true, F.HOOK, self.spell) end
        ns.Note("fishing: %s hooks, %s casts again", tostring(self.keys[1]), pad and F.HOOK or "a click")
        local h = Hint()
        if pad then
            h.text:SetText(L["%s to hook, %s to cast again"]:format(KeyName(self.keys[1]), KeyName(F.HOOK)))
        elseif self.keys[1] then
            h.text:SetText(L["%s to hook, or click here to cast again"]:format(KeyName(self.keys[1])))
        else
            h.text:SetText(L["Right-click the float to hook, or click here to cast again"])
        end
        h.sub:Hide()
        h.back:Hide()
        h:Show()
    elseif state == "hook" then
        local keys = F.Keys()
        for _, key in ipairs(keys) do SetOverrideBinding(owner, true, key, "INTERACTTARGET") end
        ns.Note("fishing: %s hooks (the game now says: %s)", tostring(keys[1]),
            tostring(keys[1] and GetBindingAction and GetBindingAction(keys[1], true)))
        if hint then hint:Hide() end
    else
        ns.Note("fishing: the button is the game's again")
        if hint then hint:Hide() end
    end
end

-- Mouse and keyboard: the prompt is clicked. A button of the game's secure kind lies over its first line and casts
-- Fishing (a spell is only cast by a press: this one is yours, with the mouse); the line under it puts the pole
-- away. Both are set and shown out of combat only, and put away the moment a fight starts (Release). The cast
-- button is placed on the screen where the prompt is, never fastened to a frame of ours or the game's.
local castButton
local function CastButton()
    if castButton then return castButton end
    local ok, b = pcall(CreateFrame, "Button", "ControllerCamHUD_FishingCast", UIParent, "SecureActionButtonTemplate")
    if not ok or not b then return nil end
    if b.RegisterForClicks then pcall(b.RegisterForClicks, b, "AnyUp", "AnyDown") end
    b:SetSize(260, 24)
    b:SetFrameStrata("MEDIUM")
    b:SetAttribute("type", "spell")
    b:Hide()
    castButton, F.castButton = b, b
    return b
end

function F:Clicks()
    if InCombatLockdown() then return end
    local mouse = self.active                -- (the prompt is clicked with a controller too: a cursor may be on it)
    local shown = hint and hint:IsShown()
    local cast = mouse and shown and (self.state == "cast" or self.state == "recast") and self.spell
    local b = cast and CastButton() or castButton
    if b then
        if cast then
            if b:GetAttribute("spell") ~= self.spell then b:SetAttribute("spell", self.spell) end
            local okW, w = pcall(hint.text.GetStringWidth, hint.text)       -- as wide as the words and the float
            w = (okW and type(w) == "number" and not ns.IsSecret(w)) and w or 0
            b:SetSize(math.max(260, w + F.FLOAT + 24), 26)
            local x, y = hint:GetCenter()
            b:ClearAllPoints()
            if type(x) == "number" and type(y) == "number" and not ns.IsSecret(x) and not ns.IsSecret(y) then
                b:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
            else
                b:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 302)
            end
            b:Show()
        elseif b:IsShown() then
            b:Hide()
        end
    end
    if hint then
        if not hint.backClick and mouse then
            hint.backClick = CreateFrame("Button", "ControllerCamHUD_FishingBackClick", hint)
            hint.backClick:SetPoint("TOPLEFT", hint.back, "TOPLEFT", -4, 3)
            hint.backClick:SetPoint("BOTTOMRIGHT", hint.back, "BOTTOMRIGHT", 4, -3)
            hint.backClick:SetScript("OnClick", ns.Protect(function() F:Back() end))
        end
        if hint.backClick then
            if mouse and shown and self.back and hint.back:IsShown() then hint.backClick:Show()
            else hint.backClick:Hide() end
        end
    end
end

-- /cchud fish: the button to yourself for now, or fishing again
function F:Toggle()
    self.paused = not self.paused
    if self.paused then
        self:Bind()
        ns.Say(L["Fishing mode: off."])
        return
    end
    if not self.active then return end
    if not F.HasPole() then ns.Say(L["Fishing mode needs a fishing pole in your hands."]); return end
    if not F.Spell() then ns.Say(L["You do not know Fishing."]); return end
    self.told = false
    self:Bind()
end

---------------------------------------------------------------------------
-- Watching: your pole, your line, what is in front of you, the catch
---------------------------------------------------------------------------
-- The catch: taken for you (your auto loot setting is left as you have it)
local function TakeCatch()
    if not (GetNumLootItems and LootSlot) then return end
    if GetCVar and GetCVar("autoLootDefault") == "1" then return end        -- the game takes it already
    for i = GetNumLootItems(), 1, -1 do pcall(LootSlot, i) end
end

local function Release()
    F.state, F.baitUntil, F.back = nil, nil, false
    if F.barsHidden and ns.Rest and ns.Rest.Mute then      -- (a fight, or switched off: the bars are back at once)
        F.barsHidden = false
        ns.Rest.Mute(F.BARS, false)
    end
    ClearOverrideBindings(owner)
    if hint then hint:Hide() end
    if castButton then castButton:Hide() end                -- (a fight is starting: still allowed at this moment)
    if hint and hint.backClick then hint.backClick:Hide() end
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function(_, event, unit)
    if event == "PLAYER_REGEN_DISABLED" then
        Release()                                               -- (bindings can still be cleared at this moment)
    elseif event == "PLAYER_EQUIPMENT_CHANGED" or event == "UNIT_INVENTORY_CHANGED" then
        if unit and event == "UNIT_INVENTORY_CHANGED" and unit ~= "player" then return end
        F.RememberWeapons()
        F.pole = F.HasPole()
        if not F.pole then F.paused = false end                 -- (put away: next time it is on again)
        F:Bind()
    elseif event == "LOOT_OPENED" then
        if ns.FishLog then ns.FishLog:Read() end                -- written down before it leaves the line
        if F.pole and not F.paused then TakeCatch() end
    elseif event == "UNIT_SPELLCAST_SENT" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        if unit ~= "player" then return end
        -- your cast was sent (or, if that went unseen, began): for a moment a second press is for the bait
        local fishing = event == "UNIT_SPELLCAST_SENT" or F.LineOut()
        if (F.state == "cast" or F.state == "recast") and fishing and not F.baitUntil and F.BaitReady() then
            local untilT = GetTime() + F.DOUBLE
            F.baitUntil = untilT
            C_Timer.After(F.DOUBLE + 0.05, ns.Protect(function()
                if F.baitUntil == untilT then F.baitUntil = nil end
                F:Bind()
            end))
        end
        F:Bind()
    elseif event:sub(1, 5) ~= "UNIT_" or unit == "player" then  -- a fight ended, your line, what is in front of you
        F:Bind()
    end
end))

-- (what is in front of you can change without the game saying so: looked at a few times a second)
local since = 0
events:SetScript("OnUpdate", ns.Protect(function(_, dt)
    -- while you hold a pole, and until all of fishing is put away again (the bars, the prompt, the button)
    if not (F.active and (F.pole or F.state or F.barsHidden or (hint and hint:IsShown()))) then return end
    since = since + dt
    if since < 0.3 then return end
    since = 0
    F:Bind()
end))

local EVENTS = { "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_EQUIPMENT_CHANGED", "UNIT_INVENTORY_CHANGED",
                 "PLAYER_SOFT_INTERACT_CHANGED", "LOOT_OPENED", "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_CHANNEL_START",
                 "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP",
                 "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED" }

function F:Apply(run)
    local want = run and ns.db.fishMode and true or false
    if want and not self.active then
        self.active = true
        for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
    elseif not want and self.active then
        self.active = false
        events:UnregisterAllEvents()
        Release()
    end
    self.pole = want and F.HasPole() or false
    if want then F.RememberWeapons() end                       -- (what you hold now, for B later)
    self:Bind()
end

function F.Describe()
    local rank, bonus, cap = F.Skill()
    local bait, baitName = F.Bait()
    return ("on %s, %s, paused %s, button does %s, pole %s, spell %s, keys %s (the game's interact: %s), something to interact with %s, soft interact %s; skill %s +%s of %s; bait on the pole for %s s, best in the bags %s (%s), a double press can use it %s"):format(
        tostring(F.active), F.Pad() and "gamepad" or "mouse and keyboard", tostring(F.paused),
        tostring(F.state or "the game's"), tostring(F.HasPole()),
        tostring((F.Spell())), table.concat(F.Keys(), " "), tostring(F.IsInteract(F.Keys()[1])), tostring(F.Busy()),
        tostring((GetCVar and GetCVar("SoftTargetInteract")) or nil), tostring(rank), tostring(bonus), tostring(cap),
        tostring(F.BaitLeft()), tostring(bait), tostring(baitName), tostring(F.BaitReady()))
end

function ControllerCamHUD_Fishing() ns.Protect(function() F:Toggle() end)() end
BINDING_NAME_CCHUD_FISHING = L["Fishing mode: cast and hook with one button"]
ns.RegisterCommand("fish", function() F:Toggle() end, "/cchud fish",
    "one-button fishing off for now, or on again (it turns on automatically with a pole in your hands)")
-- The buttons by the names on them
F.NAMES = { a = "PAD1", b = "PAD2", x = "PAD3", y = "PAD4", cross = "PAD1", circle = "PAD2", square = "PAD3",
            triangle = "PAD4", lt = "PADLTRIGGER", rt = "PADRTRIGGER", l2 = "PADLTRIGGER", r2 = "PADRTRIGGER",
            lb = "PADLSHOULDER", rb = "PADRSHOULDER", l1 = "PADLSHOULDER", r1 = "PADRSHOULDER" }

ns.RegisterCommand("fishkey", function(arg)
    local key = F.NAMES[(arg or ""):lower()] or (arg or ""):upper()
    if not key:match("^PAD%w+$") then ns.Say(L["usage:"] .. " /cchud fishkey x | rb | lb | a | b | y"); return end
    if F.IsTrigger(key) then
        F.SayTriggers()
        return
    end
    if InCombatLockdown() then ns.Say(L["Not in combat."]); return end
    ns.db.fishKey = key
    Release()
    F:Bind()
    ns.Say(L["Fishing button: %s"]:format(KeyName(key)))
end, "/cchud fishkey <button>", "your fishing button: your interact button by default (Square or X), or any other except the triggers, which switch the game's bars")

ns.RegisterModule("fishing", F)

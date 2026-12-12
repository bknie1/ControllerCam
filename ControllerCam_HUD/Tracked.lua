-- ControllerCam HUD: buffs kept in sight.
-- Some buffs of yours are a cue to act while they last: a druid's Clearcasting (Omen of Clarity) makes the next
-- spell free, so that is the moment for Starfire. While one of the buffs listed here is on you it calls out with
-- your cooldowns, in gold at the top of their stack, the way a full Echo of Command does (Stacks.lua, in the
-- Numbers module, shows them both): in a fight it stays there until the buff is spent or fades; out of a fight
-- it holds its beat and fades.
--
-- Each class starts with a few (DEFAULTS). You can switch any of those off, and add your own by name or spell
-- number, should the game's buffs differ from what is listed here. The list is kept per class, for every
-- character of that class. "Reset to class defaults" puts the class's own back; your own go too, unless you
-- choose to keep them (it asks, when you have some). The list travels as one line of text (Export list,
-- Import list), like the HUD's whole setup does (Share.lua).
--
-- This file is the list and its page in the options; it is part of the core, so the list can be set up while
-- the Numbers module is switched off.

local ADDON, ns = ...
local L = ns.L

local T = {}
ns.Tracked = T

T.MAX = 16                        -- at most this many buffs of your own, per class
T.LINE = 1                        -- the version of the share line

-- Per class: each buff's name in English (should the game not tell it in your language), why it is worth
-- watching, and its spells (more than one where it has ranks, or another number in another version of the game).
-- A buff is also known by its name, and a spell number read on you under that name is learned (T.Seen).
T.DEFAULTS = {
    DRUID = {
        { name = "Clearcasting", ids = { 16870, 135700 },
          tip = "Your next spell costs no mana: make it Starfire, or another costly one." },
        { name = "Nature's Grace", ids = { 16886 }, tip = "Your next spell casts faster: a good moment for Starfire." },
        { name = "Eclipse (Solar)", ids = { 48517 }, tip = "Wrath hits harder for a while: cast Wrath." },
        { name = "Eclipse (Lunar)", ids = { 48518 }, tip = "Starfire crits more often for a while: cast Starfire." },
    },
    MAGE = {
        { name = "Clearcasting", ids = { 12536, 263725 },
          tip = "Your next spell costs no mana: make it your most costly one." },
        { name = "Hot Streak", ids = { 48108 }, tip = "Your next Pyroblast is instant." },
        { name = "Fingers of Frost", ids = { 44544, 112965 }, tip = "Ice Lance hits as if the target were frozen." },
        { name = "Missile Barrage", ids = { 44401 }, tip = "Arcane Missiles is quicker and costs no mana." },
    },
    PRIEST = {
        { name = "Surge of Light", ids = { 33151, 114255 }, tip = "Your next Smite or Flash Heal is instant and free." },
        { name = "Inner Focus", ids = { 14751 }, tip = "Your next spell costs no mana and is more likely to crit." },
        { name = "Borrowed Time", ids = { 59887, 59888, 59889, 59890, 59891 }, tip = "Your next spell casts faster." },
    },
    SHAMAN = {
        { name = "Clearcasting", ids = { 16246 }, tip = "Your next two damage spells cost less mana." },
        { name = "Elemental Mastery", ids = { 16166 },
          tip = "Your next damage spell is sure to crit and costs no mana." },
        { name = "Tidal Waves", ids = { 53390 }, tip = "Your next heals cast faster or crit more often." },
        { name = "Lava Surge", ids = { 77762 }, tip = "Lava Burst is ready, and instant." },
    },
    WARLOCK = {
        { name = "Shadow Trance", ids = { 17941 }, tip = "Your next Shadow Bolt is instant." },
        { name = "Backlash", ids = { 34936 }, tip = "Your next Shadow Bolt or Incinerate is instant." },
        { name = "Molten Core", ids = { 47383, 71162, 71165 },
          tip = "Incinerate and Soul Fire are stronger and quicker for a few casts." },
        { name = "Backdraft", ids = { 54274, 54276, 54277, 117828 }, tip = "Your next Destruction spells cast faster." },
    },
    PALADIN = {
        { name = "The Art of War", ids = { 53489, 59578 }, tip = "Your next Flash of Light or Exorcism is instant." },
        { name = "Infusion of Light", ids = { 53672, 54149 },
          tip = "Your next Holy Light or Flash of Light casts faster." },
    },
    HUNTER = {
        { name = "Lock and Load", ids = { 56453 },
          tip = "Your next Arcane or Explosive Shot costs nothing and has no cooldown." },
        { name = "Quick Shots", ids = { 6150 }, tip = "Your ranged attacks are quicker for a while." },
        { name = "Improved Steady Shot", ids = { 53220 }, tip = "Your next Aimed, Arcane or Chimera Shot hits harder." },
    },
    ROGUE = {
        { name = "Remorseless", ids = { 14143, 14149 },
          tip = "Your next Sinister Strike, Backstab, Ambush or Hemorrhage is more likely to crit." },
        { name = "Cold Blood", ids = { 14177 },
          tip = "Your next Sinister Strike, Backstab, Ambush or Eviscerate is sure to crit." },
    },
    WARRIOR = {
        { name = "Sudden Death", ids = { 52437 }, tip = "Execute can be used whatever the target's health." },
        { name = "Slam!", ids = { 46916 }, tip = "Your next Slam is instant." },
        { name = "Sword and Board", ids = { 50227 }, tip = "Shield Slam is ready and costs no rage." },
        { name = "Taste for Blood", ids = { 60503 }, tip = "Overpower can be used." },
    },
}

-- (its switch, "Buffs kept in sight", is in Modules.lua: it loads the Numbers module, which shows them)

---------------------------------------------------------------------------
-- The saved list: per class { off = { [default's name] = true }, own = { { name =, id = } }, seen = { [name] = id } }
---------------------------------------------------------------------------
local function Text(v, max)
    return type(v) == "string" and v ~= "" and #v <= (max or 60) and not v:find("[%c|]") and v or nil
end

ns.RegisterSaved("trackedBuffs", function(old)
    local out = {}
    for class, p in pairs(type(old) == "table" and old or {}) do
        if type(class) == "string" and class:match("^%u+$") and type(p) == "table" then
            local q = { off = {}, own = {}, seen = {} }
            for name, on in pairs(type(p.off) == "table" and p.off or {}) do
                if Text(name) and on == true then q.off[name] = true end
            end
            for _, o in ipairs(type(p.own) == "table" and p.own or {}) do
                if type(o) == "table" and Text(o.name) and #q.own < T.MAX then
                    q.own[#q.own + 1] = { name = o.name, id = type(o.id) == "number" and o.id > 0 and o.id or nil }
                end
            end
            for name, id in pairs(type(p.seen) == "table" and p.seen or {}) do
                if Text(name) and type(id) == "number" and id > 0 then q.seen[name] = id end
            end
            out[class] = q
        end
    end
    return out
end)

local function SpellName(id)
    local get = (C_Spell and C_Spell.GetSpellName) or GetSpellInfo
    if not (get and id) then return nil end
    local ok, n = pcall(get, id)
    return ok and type(n) == "string" and not ns.IsSecret(n) and n ~= "" and n or nil
end
T.SpellName = SpellName

-- The game's number for a spell of this name, where it tells one (a spell you know, mostly)
local function SpellId(name)
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, name)
        local id = ok and type(info) == "table" and ns.Plain(info.spellID)
        if type(id) == "number" then return id end
    elseif GetSpellInfo then
        local ok, _, _, _, _, _, _, id = pcall(GetSpellInfo, name)
        id = ok and ns.Plain(id)
        if type(id) == "number" then return id end
    end
end

-- Your class, as the game names it in code (DRUID), and in your language (Druid)
function T.Class()
    if not UnitClass then return nil end
    local ok, _, class = pcall(UnitClass, "player")
    class = ok and ns.Plain(class)
    return type(class) == "string" and class ~= "" and class or nil
end

function T.ClassName(class)
    local names = _G.LOCALIZED_CLASS_NAMES_MALE
    local n = type(names) == "table" and names[class]
    if type(n) == "string" and n ~= "" then return n end
    if UnitClass and class == T.Class() then
        local ok, mine = pcall(UnitClass, "player")
        if ok and type(mine) == "string" and not ns.IsSecret(mine) and mine ~= "" and mine ~= class then return mine end
    end
    return class and (class:sub(1, 1) .. class:sub(2):lower()) or "?"
end

function T.Profile(class)
    class = class or T.Class()
    if not (class and ns.db) then return { off = {}, own = {}, seen = {} } end
    ns.db.trackedBuffs = ns.db.trackedBuffs or {}
    local p = ns.db.trackedBuffs[class]
    if not p then
        p = { off = {}, own = {}, seen = {} }
        ns.db.trackedBuffs[class] = p
    end
    return p
end

-- What the list shows, in order: the class's defaults (off ones too), then your own.
-- Each: { name, ids = { ... }, tip (defaults), default = true | own = true, off = true }
function T.Entries(class)
    class = class or T.Class()
    local p, out = T.Profile(class), {}
    for _, d in ipairs(T.DEFAULTS[class] or {}) do
        local ids = {}
        for _, id in ipairs(d.ids) do ids[#ids + 1] = id end
        local seen = p.seen[d.name]
        if seen then
            local have = false
            for _, id in ipairs(ids) do have = have or id == seen end
            if not have then ids[#ids + 1] = seen end
        end
        out[#out + 1] = { name = d.name, ids = ids, tip = d.tip, default = true, off = p.off[d.name] or nil,
                          shown = SpellName(d.ids[1]) or d.name }
    end
    for _, o in ipairs(p.own) do
        local ids = {}
        if o.id then ids[1] = o.id end
        local seen = p.seen[o.name]
        if seen and seen ~= o.id then ids[#ids + 1] = seen end
        out[#out + 1] = { name = o.name, ids = ids, own = true, shown = o.name }
    end
    return out
end

-- The buffs watched now, for Stacks.lua: those switched on
function T.Watched(class)
    local out = {}
    for _, e in ipairs(T.Entries(class)) do
        if not e.off then out[#out + 1] = e end
    end
    return out
end

local function Same(a, b) return type(a) == "string" and type(b) == "string" and a:lower() == b:lower() end

-- The entry of the list this name or number is, or nil
function T.Find(what, class)
    local id = tonumber(what)
    for _, e in ipairs(T.Entries(class)) do
        if Same(e.name, what) or Same(e.shown, what) then return e end
        for _, i in ipairs(e.ids) do
            if id and i == id then return e end
        end
    end
end

-- The list changed: the callouts read it again, the page in the options shows it again
function T.Changed()
    if ns.Stacks and ns.Stacks.Relist then ns.Stacks.Relist() end
    if T.editor and T.editor.Refresh then T.editor:Refresh() end
end

-- A buff read on you under a listed name, with a spell number the list did not have: kept for good, since in a
-- fight only the number can pick the buff out
function T.Seen(name, id, class)
    if type(id) ~= "number" then return end
    local e = T.Find(name, class)
    if not e then return end
    for _, i in ipairs(e.ids) do
        if i == id then return end
    end
    T.Profile(class).seen[e.name] = id
    ns.Note("kept in sight: learned %s (%d)", e.name, id)
    T.Changed()
end

-- Adds a buff by its name or spell number. Returns true or false and what to say.
function T.Add(what, class)
    what = type(what) == "string" and what:gsub("^%s+", ""):gsub("%s+$", "") or ""
    if what == "" then return false end
    local p = T.Profile(class)
    local e = T.Find(what, class)
    if e and e.off then
        p.off[e.name] = nil
        T.Changed()
        return true, L["%s is kept in sight now."]:format(e.shown)
    elseif e then
        return false, L["%s is already kept in sight."]:format(e.shown)
    end
    if #p.own >= T.MAX then return false, L["At most %d buffs of your own: remove one first."]:format(T.MAX) end
    local id, name = tonumber(what), nil
    if id then
        id = math.floor(id)
        name = SpellName(id)
        if not name then return false, L["No spell %d in this game."]:format(id) end
        e = T.Find(name, class)                          -- (a listed buff, by another of its numbers)
        if e and not e.off then return false, L["%s is already kept in sight."]:format(e.shown) end
    else
        name = what:gsub("[%c|]", ""):sub(1, 60)
        id = SpellId(name)
        name = (id and SpellName(id)) or name             -- (written as the game writes it)
    end
    p.own[#p.own + 1] = { name = name, id = id }
    T.Changed()
    return true, L["%s is kept in sight now."]:format(name)
end

-- Removes one: a default is switched off (Bring back, or Reset, puts it back), one of yours is let go
function T.Remove(what, class)
    local e = T.Find(what, class)
    if not e or e.off then return false, L["That buff is not kept in sight."] end
    local p = T.Profile(class)
    if e.default then
        p.off[e.name] = true
    else
        for i = #p.own, 1, -1 do
            if p.own[i].name == e.name then table.remove(p.own, i) end
        end
        p.seen[e.name] = nil
    end
    T.Changed()
    return true, L["%s is no longer kept in sight."]:format(e.shown)
end

-- The class's defaults back; your own go too unless keepOwn
function T.Reset(class, keepOwn)
    class = class or T.Class()
    local p = T.Profile(class)
    p.off = {}
    if not keepOwn then
        for _, o in ipairs(p.own) do p.seen[o.name] = nil end
        p.own = {}
    end
    T.Changed()
    return L["The %s defaults are back."]:format(T.ClassName(class))
end

---------------------------------------------------------------------------
-- The list as one line:   CCBUFF1:<CLASS>:<checksum>:<item>;<item>...
--   o<spell number>=<name>   one of your own (number 0: known by its name only)
--   x<name>                  a default switched off
-- Names are written with every character but letters and digits as %XX, so no space or sign is lost on the way.
-- Importing replaces that class's list (it is the list as it was exported); nothing in it is ever run.
---------------------------------------------------------------------------
local function Esc(s) return (s:gsub("[^%w]", function(c) return ("%%%02X"):format(c:byte()) end)) end
local function Unesc(s) return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)) end

local function Sum(s)
    if ns.Share and ns.Share.Sum then return ns.Share.Sum(s) end
    local a, b = 1, 0
    for i = 1, #s do a = (a + s:byte(i)) % 65521; b = (b + a) % 65521 end
    return ("%08x"):format(b * 65536 + a)
end

function T.Export(class)
    class = class or T.Class() or "NONE"
    local p, items = T.Profile(class), {}
    for _, o in ipairs(p.own) do items[#items + 1] = ("o%d=%s"):format(o.id or 0, Esc(o.name)) end
    local off = {}
    for name in pairs(p.off) do off[#off + 1] = name end
    table.sort(off)
    for _, name in ipairs(off) do items[#items + 1] = "x" .. Esc(name) end
    local body = table.concat(items, ";")
    return ("CCBUFF%d:%s:%s:%s"):format(T.LINE, class, Sum(body), body)
end

-- Reads a line back. Returns the class, how many of your own, how many defaults off; or nil and why
-- ("damaged", "newer", or nothing: not such a line)
function T.Import(text)
    if type(text) ~= "string" then return nil end
    text = text:gsub("%s", "")
    local ver, class, sum, body = text:match("^CCBUFF(%d+):(%u+):(%x+):(.*)$")
    if not ver or #class > 16 then return nil end
    if tonumber(ver) > T.LINE then return nil, "newer" end
    if Sum(body) ~= sum:lower() then return nil, "damaged" end
    local own, off, defaults = {}, {}, {}
    for _, d in ipairs(T.DEFAULTS[class] or {}) do defaults[d.name] = true end
    for item in body:gmatch("[^;]+") do
        local id, name = item:match("^o(%d+)=(.+)$")
        if id then
            name = Text(Unesc(name))
            id = tonumber(id)
            if name and #own < T.MAX then own[#own + 1] = { name = name, id = id > 0 and id or nil } end
        else
            name = item:match("^x(.+)$")
            name = name and Unesc(name)
            if name and defaults[name] then off[name] = true end
        end
    end
    local p = T.Profile(class)
    p.own, p.off = own, off
    local nOff = 0
    for _ in pairs(off) do nOff = nOff + 1 end
    T.Changed()
    return class, #own, nOff
end

-- What to say after an import
function T.ImportWords(text)
    local class, own, off = T.Import(text)
    if class then return true, L["Buffs for %s imported: %d of your own, %d defaults off."]:format(T.ClassName(class), own, off) end
    local why = own
    return false, why == "damaged" and L["That line is damaged: copy it again, completely."]
        or why == "newer" and L["That line was made by a newer version: update the addon."]
        or L["That is not a list of buffs."]
end

---------------------------------------------------------------------------
-- Reset asks first when you have buffs of your own: A puts everything back, X keeps yours, B leaves it all
---------------------------------------------------------------------------
ns.Dialog.Define("CCHUD_TRACK_RESET", {
    text = L["Put the %s defaults back? Your own %d buffs are removed too, unless you keep them. Export the list first to keep a copy."],
    button1 = L["Reset all"], button3 = L["Keep mine"], button2 = CANCEL or "Cancel",
    OnAccept = function() ns.Say(T.Reset(T.asking, false)) end,
    OnAlt = function() ns.Say(T.Reset(T.asking, true)) end,
})

function T.AskReset(class)
    class = class or T.Class()
    local own = #T.Profile(class).own
    if own == 0 then
        ns.Say(T.Reset(class, false))
        return
    end
    T.asking = class
    ns.Dialog.Show("CCHUD_TRACK_RESET", T.ClassName(class), own)
end

---------------------------------------------------------------------------
-- Commands
---------------------------------------------------------------------------
-- What was typed after the command, as it was typed (the command line hands it on in small letters)
local function Typed(arg, msg)
    local raw = type(msg) == "string" and msg:match("^%s*%S+%s+(.-)%s*$")
    if raw and raw:lower() == (arg or ""):lower() then return raw end
    return (arg or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

ns.RegisterCommand("track", function(arg, msg)
    arg = Typed(arg, msg)
    if arg == "" then
        local names = {}
        for _, e in ipairs(T.Watched()) do names[#names + 1] = e.shown end
        ns.Say(#names > 0 and L["Kept in sight: %s"]:format(table.concat(names, ", ")) or L["Nothing is kept in sight."])
        return
    end
    local _, said = T.Add(arg)
    if said then ns.Say(said) end
end, "/cchud track <name or number>", "keep a buff in sight: it appears in gold while it is up (without a name: the list)")

ns.RegisterCommand("untrack", function(arg, msg)
    local _, said = T.Remove(Typed(arg, msg))
    if said then ns.Say(said) end
end, "/cchud untrack <name or number>", "stop keeping a buff in sight")

---------------------------------------------------------------------------
-- Its page in the options (Effects, under "Buffs kept in sight"): the list, each with Remove or Bring back; the
-- buffs on you now, one press to add one (made for the controller's cursor: nothing to type); a box for a name
-- or number; Reset, Export and Import. Options.lua puts it under the switch (ns.optionExtras).
---------------------------------------------------------------------------
local WIDE, LINE, ON_YOU = 540, 24, 8

local function Button(parent, label, onClick, tip, width)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetText(label)
    b:SetSize(width or 120, 22)
    b:SetScript("OnClick", ns.Protect(onClick))
    if tip then T.Tip(b, tip) end
    return b
end

function T.Tip(frame, text)
    frame:SetScript("OnEnter", function(self)
        local tip = ns.Tooltip and ns.Tooltip.Own and ns.Tooltip.Own()
        local words = type(text) == "function" and text() or text
        if not (tip and words) then return end
        tip:SetOwner(self, "ANCHOR_RIGHT")
        tip:SetText(words, 1, 1, 1, 1, true)
        tip:Show()
    end)
    frame:SetScript("OnLeave", function()
        local tip = ns.Tooltip and ns.Tooltip.Own and ns.Tooltip.Own()
        if tip then tip:Hide() end
    end)
end

-- The buffs on you now that can be added: names the game tells (out of a fight), not already in the list
function T.OnYou()
    local out, had = {}, {}
    local U = ns.Unit
    for i = 1, 40 do
        local a = U and U.Aura and U.Aura("player", i, "HELPFUL")
        if not a then break end
        local name, id = ns.Plain(a.name), ns.Plain(a.spellId)
        if type(name) == "string" and name ~= "" and not had[name] then
            had[name] = true
            local e = T.Find(name)
            if (not e or e.off) and #out < ON_YOU then out[#out + 1] = { name = name, id = type(id) == "number" and id or nil } end
        end
    end
    return out
end

local function Say(ok, words)
    if words then ns.Say(words) end
end

function T.BuildEditor(content)
    local E = CreateFrame("Frame", nil, content)
    E:SetSize(WIDE, 100)
    E.lines, E.adds = {}, {}
    local row = { widget = E, height = 100, basic = true }
    E.row = row
    T.editor = E

    E.head = E:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    E.head:SetPoint("TOPLEFT", E, "TOPLEFT", 6, -4)

    E.nowHead = E:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    E.nowHead:SetJustifyH("LEFT")
    E.nowHead:SetWidth(WIDE - 12)

    E.boxLabel = E:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    E.boxLabel:SetText(L["A buff's name or spell number"])
    E.box = CreateFrame("EditBox", nil, E, "InputBoxTemplate")
    E.box:SetSize(220, 20)
    if E.box.SetAutoFocus then E.box:SetAutoFocus(false) end
    E.box:SetScript("OnEnterPressed", ns.Protect(function(self)
        E.AddTyped()
        self:ClearFocus()
    end))
    E.box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    T.Tip(E.box, L["Type a buff's name as the game shows it, or its spell number, then press Add."])
    function E.AddTyped()
        local ok, words = T.Add(E.box:GetText() or "")
        Say(ok, words)
        if ok then E.box:SetText("") end
    end
    E.add = Button(E, L["Add"], E.AddTyped, nil, 80)

    E.reset = Button(E, L["Reset to class defaults"], function() T.AskReset() end,
        L["puts back the buffs your class starts with; your own are removed, unless you choose to keep them"], 170)
    E.export = Button(E, L["Export list"], function()
        E.share:SetText(T.Export())
        E.share:SetFocus()
        E.share:HighlightText()
        E.shareNote:SetText(L["Copy this line (Ctrl+C) to keep or share the list."])
    end, L["the list for your class as one line of text, to keep or share"], 130)
    E.import = Button(E, L["Import list"], function()
        local ok, words = T.ImportWords(E.share:GetText() or "")
        Say(ok, words)
        E.shareNote:SetText(words or "")
        if ok then E.share:SetText("") end
    end, L["import a list made with Export list; it replaces the list for the class it was made for"], 130)
    E.share = CreateFrame("EditBox", nil, E, "InputBoxTemplate")
    E.share:SetSize(WIDE - 20, 20)
    if E.share.SetAutoFocus then E.share:SetAutoFocus(false) end
    E.share:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    E.shareNote = E:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    E.shareNote:SetJustifyH("LEFT")
    E.shareNote:SetText(L["Paste a list line into the box, then press Import list."])

    local function Line(i)
        local l = E.lines[i]
        if l then return l end
        l = CreateFrame("Frame", nil, E)
        l:SetSize(WIDE - 12, LINE)
        l.button = Button(l, L["Remove"], function() Say(T.Remove(l.entry and l.entry.name or "")) end, nil, 100)
        l.button:SetPoint("LEFT", l, "LEFT", 0, 0)
        l.text = l:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        l.text:SetPoint("LEFT", l.button, "RIGHT", 10, 0)
        l.text:SetJustifyH("LEFT")
        T.Tip(l, function() return l.tip end)
        if l.EnableMouse then l:EnableMouse(true) end
        E.lines[i] = l
        return l
    end

    local function AddButton(i)
        local b = E.adds[i]
        if b then return b end
        b = Button(E, "", function() Say(T.Add(b.what or "")) end, L["On you now, press one to keep it in sight:"], 128)
        E.adds[i] = b
        return b
    end

    function E:Refresh()
        local class = T.Class()
        self.head:SetText(L["Kept in sight for %s"]:format(T.ClassName(class)))
        local y = -26
        local entries = T.Entries(class)
        for i, e in ipairs(entries) do
            local l = Line(i)
            l.entry = e
            l:ClearAllPoints()
            l:SetPoint("TOPLEFT", self, "TOPLEFT", 6, y)
            l.button:SetText(e.off and L["Bring back"] or L["Remove"])
            l.button:SetScript("OnClick", ns.Protect(function()
                if e.off then Say(T.Add(e.name)) else Say(T.Remove(e.name)) end
            end))
            local label = e.shown .. (e.own and ("  " .. L["(yours)"]) or "")
            l.text:SetText(label)
            if e.off then l.text:SetTextColor(0.5, 0.5, 0.5) elseif e.own then l.text:SetTextColor(1, 1, 1)
            else l.text:SetTextColor(1, 0.82, 0.3) end
            l.tip = e.tip and L[e.tip] or (e.own and L["Added by you. Reset to class defaults removes it."]) or nil
            l:Show()
            y = y - LINE
        end
        for i = #entries + 1, #self.lines do self.lines[i]:Hide() end
        -- the buffs on you now: one press each
        y = y - 8
        local fighting = ns.Yes(InCombatLockdown and InCombatLockdown())
        local now = fighting and {} or T.OnYou()
        self.nowHead:ClearAllPoints()
        self.nowHead:SetPoint("TOPLEFT", self, "TOPLEFT", 6, y)
        self.nowHead:SetText(#now > 0 and L["On you now, press one to keep it in sight:"]
            or L["Out of a fight, the buffs on you appear here; press one to add it."])
        y = y - 18
        for i, a in ipairs(now) do
            local b = AddButton(i)
            b.what = a.name
            b:SetText("+ " .. a.name)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", self, "TOPLEFT", 6 + ((i - 1) % 4) * 132, y - math.floor((i - 1) / 4) * 26)
            b:Show()
        end
        for i = #now + 1, #self.adds do self.adds[i]:Hide() end
        if #now > 0 then y = y - math.ceil(#now / 4) * 26 end
        -- typed
        y = y - 6
        self.boxLabel:ClearAllPoints()
        self.boxLabel:SetPoint("TOPLEFT", self, "TOPLEFT", 6, y - 4)
        self.box:ClearAllPoints()
        self.box:SetPoint("TOPLEFT", self, "TOPLEFT", 230, y)
        self.add:ClearAllPoints()
        self.add:SetPoint("LEFT", self.box, "RIGHT", 8, 0)
        y = y - 30
        -- reset and sharing
        self.reset:ClearAllPoints()
        self.reset:SetPoint("TOPLEFT", self, "TOPLEFT", 6, y)
        self.export:ClearAllPoints()
        self.export:SetPoint("LEFT", self.reset, "RIGHT", 8, 0)
        self.import:ClearAllPoints()
        self.import:SetPoint("LEFT", self.export, "RIGHT", 8, 0)
        y = y - 28
        self.share:ClearAllPoints()
        self.share:SetPoint("TOPLEFT", self, "TOPLEFT", 12, y)
        y = y - 22
        self.shareNote:ClearAllPoints()
        self.shareNote:SetPoint("TOPLEFT", self, "TOPLEFT", 6, y)
        y = y - 20
        local tall = -y
        self:SetHeight(tall)
        if row.height ~= tall then
            row.height = tall
            if ns.LayoutOptions then ns.LayoutOptions() end
        end
    end
    E:SetScript("OnShow", ns.Protect(function(self) self:Refresh() end))
    E:Refresh()
    return row
end

ns.optionExtras = ns.optionExtras or {}
ns.optionExtras.trackBuffs = T.BuildEditor

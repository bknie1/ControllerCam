-- ControllerCam HUD: the icons on your buttons.
-- The game shows your controller's buttons in one of its own styles: numbers (Generic), letters (A B X Y, as on
-- an Xbox pad or a Steam controller), letters the other way round (as on a Switch pad) or shapes (as on a
-- PlayStation pad). It keeps that style with its settings for each kind of controller, and starts every
-- controller on numbers. This sets the game's style for the controller in use: found by itself from what the
-- controller says it is, or the kind you choose. Nothing is drawn by us; it is the game's own setting, written
-- the way the game provides for (out of combat), and the game's bars, prompts and key names all follow it.
--
--   /cchud padicons auto | xbox | playstation | switch | steam | generic | game
--
-- "auto" only changes a controller that is still on the game's numbers (or that we changed before): a style
-- somebody set by hand is left alone, and so is a controller that is not recognised. "game" puts back what
-- the game had and leaves it alone from then on; switching the HUD off puts it back as well.

local ADDON, ns = ...
local L = ns.L

local I = { tried = {} }
ns.PadIcons = I

-- The game's name for each look
I.STYLE = { xbox = "Letters", steam = "Letters", playstation = "Shapes", switch = "Reverse", generic = "Generic" }
I.LABEL = { xbox = "Xbox", playstation = "PlayStation", switch = "Switch", steam = "Steam" }
I.ORDER = { "auto", "xbox", "playstation", "switch", "steam", "generic" }
local CHOICE = { auto = true, game = true }
for kind in pairs(I.STYLE) do CHOICE[kind] = true end
local ALIAS = { ps = "playstation", ps4 = "playstation", ps5 = "playstation", sony = "playstation", nintendo = "switch",
                deck = "steam", numbers = "generic", numbered = "generic", letters = "xbox", shapes = "playstation" }

-- Who made the controller (the number every USB device carries), and words to look for in its name
local MAKER = { [0x054C] = "playstation", [0x057E] = "switch", [0x045E] = "xbox", [0x28DE] = "steam" }
local WORDS = { { "dualsense", "playstation" }, { "dualshock", "playstation" }, { "playstation", "playstation" },
                { "ps[345] ", "playstation" }, { "steam", "steam" }, { "joy%-con", "switch" }, { "switch", "switch" },
                { "nintendo", "switch" }, { "xbox", "xbox" }, { "x%-box", "xbox" }, { "xinput", "xbox" } }

ns.RegisterSaved("padIcons", function(old) return CHOICE[old] and old or "auto" end)
-- The style the game had for a controller before we changed it ("maker:product" -> style)
ns.RegisterSaved("padIconsWas", function(old)
    local was = {}
    if type(old) == "table" then
        for key, style in pairs(old) do
            if type(key) == "string" and type(style) == "string" then was[key] = style end
        end
    end
    return was
end)

function I.Name(choice)
    if choice == "auto" then return L["Auto"] end
    if choice == "generic" then return L["Generic"] end
    if choice == "game" then return L["game default"] end
    return I.LABEL[choice] or tostring(choice)
end

---------------------------------------------------------------------------
-- What the game knows
---------------------------------------------------------------------------
function I:Supported()
    local G = C_GamePad
    return type(G) == "table" and G.GetConfig and G.SetConfig and G.ApplyConfigs and G.GetActiveDeviceID
        and G.GetDeviceRawState and true or false
end

-- The controller in use: { maker, product, name, how }, or nil. The game does not always name one in use (at
-- login, before a button is pressed, or with a controller that comes through Steam): then any controller that
-- is connected, and failing that the controller the game keeps settings of its own for (the one you play with).
local function Raw(id)
    if type(id) ~= "number" then return nil end
    local ok, state = pcall(C_GamePad.GetDeviceRawState, id)
    if not ok or type(state) ~= "table" or not (state.vendorID or state.name) then return nil end
    return { maker = tonumber(state.vendorID), product = tonumber(state.productID),
             name = type(state.name) == "string" and state.name or "" }
end
function I.Device()
    if not I:Supported() then return nil end
    local ok, id = pcall(C_GamePad.GetActiveDeviceID)
    local d = ok and Raw(id)
    if d then d.how = "in use"; return d end
    if C_GamePad.GetAllDeviceIDs then
        local okA, ids = pcall(C_GamePad.GetAllDeviceIDs)
        for _, i in ipairs(okA and type(ids) == "table" and ids or {}) do
            d = Raw(i)
            if d then d.how = "connected"; return d end
        end
    end
    if C_GamePad.GetAllConfigIDs then
        local okC, list = pcall(C_GamePad.GetAllConfigIDs)
        for _, c in ipairs(okC and type(list) == "table" and list or {}) do
            if type(c) == "table" and tonumber(c.vendorID) and tonumber(c.productID) then
                return { maker = tonumber(c.vendorID), product = tonumber(c.productID), name = "", how = "settings" }
            end
        end
    end
    return nil
end

-- What kind of controller that is, or nil when it does not say
function I.Detect(device)
    device = device or I.Device()
    if not device then return nil end
    local name = device.name:lower() .. " "
    for _, word in ipairs(WORDS) do
        if name:find(word[1]) then return word[2] end
    end
    return device.maker and MAKER[device.maker] or nil
end

-- The game's settings for the controller in use (its own, or the ones every controller shares)
function I.Config(device)
    device = device or I.Device()
    if not device then return nil end
    for _, id in ipairs({ { vendorID = device.maker, productID = device.product }, {} }) do
        if id.vendorID or not next(id) then
            local ok, config = pcall(C_GamePad.GetConfig, id)
            if ok and type(config) == "table" then
                return config, next(id) and ("%s:%s"):format(tostring(device.maker), tostring(device.product)) or "all"
            end
        end
    end
    return nil
end

-- The letters printed on a controller's buttons, for windows of ours that name a button: A B X Y on an Xbox pad
-- or a Steam controller (and on a pad that does not say what it is), B A Y X on a Switch pad
I.LETTERS = {
    letters = { PAD1 = "A", PAD2 = "B", PAD3 = "X", PAD4 = "Y", PADLSHOULDER = "LB", PADRSHOULDER = "RB",
                PADLTRIGGER = "LT", PADRTRIGGER = "RT", PADLSTICK = "L3", PADRSTICK = "R3" },
    switch = { PAD1 = "B", PAD2 = "A", PAD3 = "Y", PAD4 = "X", PADLSHOULDER = "L", PADRSHOULDER = "R",
               PADLTRIGGER = "ZL", PADRTRIGGER = "ZR", PADLSTICK = "L3", PADRSTICK = "R3" },
}
-- A button's letter by the kind of controller chosen (or found), or nil: a PlayStation pad's shapes and the
-- numbers are the game's own icons (GetBindingText)
function I.Letter(key)
    local choice = ns.db and ns.db.padIcons or "auto"
    local kind = (choice ~= "auto" and choice ~= "game") and choice or I.Detect()
    if kind == "playstation" or kind == "generic" then return nil end
    return (kind == "switch" and I.LETTERS.switch or I.LETTERS.letters)[key]
end

---------------------------------------------------------------------------
-- Our own icons for the four face buttons, for every prompt of ours that names a button ("X to cast"): white
-- letters on a black disc for a Steam controller, the coloured letters of an Xbox pad, the coloured shapes of a
-- PlayStation pad, a Switch pad's letters the other way round. The game's own icon (its numbers) for any other
-- button, any other pad, and where nothing says what the pad is. Drawn by docs/make_pad_art.py. The game's own
-- bars keep the game's icons: it has no setting of its own for every controller.
---------------------------------------------------------------------------
I.ART = "Interface\\AddOns\\ControllerCam_HUD\\Media\\pad_"
I.ICONS = {
    steam = { PAD1 = "steam_a", PAD2 = "steam_b", PAD3 = "steam_x", PAD4 = "steam_y" },
    xbox = { PAD1 = "xbox_a", PAD2 = "xbox_b", PAD3 = "xbox_x", PAD4 = "xbox_y" },
    playstation = { PAD1 = "ps_cross", PAD2 = "ps_circle", PAD3 = "ps_square", PAD4 = "ps_triangle" },
    switch = { PAD1 = "steam_b", PAD2 = "steam_a", PAD3 = "steam_y", PAD4 = "steam_x" },
}
function I.Kind()
    local choice = ns.db and ns.db.padIcons or "auto"
    if choice ~= "auto" and choice ~= "game" then return choice end
    return I.Detect()
end
-- The icon of a button as text (|T...|t), size in pixels (0: the height of the line), or nil
function I.Markup(key, size)
    local set = I.ICONS[I.Kind() or ""]
    local art = set and set[key]
    if not art then return nil end
    return ("|T%s%s:%d:%d|t"):format(I.ART, art, size or 0, size or 0)
end
-- What a prompt of ours writes for a button: our icon, else the game's own name for it (its icon), else the key
-- With mouse and keyboard: the key's name, never a pad's icon. B is Escape there: every window and question of
-- ours that closes on B closes on Escape too (ns.PadKeys lists both).
-- The game's own icon in a key's name (a texture |T...|t or an atlas |A...|a, at the game's size and offset) at
-- size pixels high instead: its width kept in the same proportion, and no shift up or down, so it sits in a line of
-- text that size without making the line taller (a button's icon in the Field Guide's rows ran into the next row).
-- Whatever else the markup carries (the part of a texture it shows, a colour) is kept.
local function Fields(rest)
    local f = {}
    for part in (rest .. ":"):gmatch("([^:]*):") do f[#f + 1] = part end
    return f
end
local function Fit(fields, first, size)
    local h, w = tonumber(fields[first]), tonumber(fields[first + 1])
    fields[first] = tostring(size)
    if fields[first + 1] ~= nil then
        fields[first + 1] = (h and w and h > 0 and w > 0) and tostring(math.floor(w * size / h + 0.5)) or tostring(w or 0)
    end
    if fields[first + 3] ~= nil then fields[first + 3] = "0" end                 -- (the offset up or down)
    return fields
end
function I.Fit(text, size)
    if type(text) ~= "string" or type(size) ~= "number" or size <= 0 then return text end
    text = text:gsub("|T([^|]*)|t", function(inner)
        local path, rest = inner:match("^([^:]*):?(.*)$")
        if rest == "" then return "|T" .. path .. ":" .. size .. ":" .. size .. "|t" end
        return "|T" .. path .. ":" .. table.concat(Fit(Fields(rest), 1, size), ":") .. "|t"
    end)
    text = text:gsub("|A:([^|]*)|a", function(inner)
        local f = Fields(inner)                                                   -- atlas, height, width, x, y
        if #f < 2 then f[2] = "0" end
        if #f < 3 then f[3] = "0" end
        return "|A:" .. table.concat(Fit(f, 2, size), ":") .. "|a"
    end)
    return text
end

function I.KeyText(key, size)
    local pad = not ns.IsGamepadUI or ns.IsGamepadUI()
    if not pad and key == "PAD2" then key = "ESCAPE" end
    local markup = pad and I.Markup(key, size)
    if markup then return markup end
    local text = GetBindingText and GetBindingText(key) or key
    if type(text) ~= "string" or ns.IsSecret(text) or text == "" then return tostring(key) end
    if pad and size and size > 0 then return I.Fit(text, size) end
    return text
end
function ns.KeyText(key, size) return I.KeyText(key, size) end

-- A window's line of key hints, from a list of { key, words } (words already translated). One line for both ways
-- of playing: everything that can be done is one of the game's buttons, which lights under the cursor and runs the
-- window's own handler for that key (press(key)). With a controller they wear no button art and each begins with
-- the controller's button; with mouse and keyboard they are the game's buttons, and B reads "Esc", which closes
-- too. An item with mouse = false is the d-pad's way of doing something the mouse does on the window itself: with
-- the controller it is words alone, and left out where buttons of its own do it (items with pad = false and the
-- same key: More, Fewer). One with no key is advice, words alone ("Click the page to turn it"; pad = false: not
-- said with a controller). No key of the keyboard is taken. fs: the window's hint line (its place, size and
-- colour); the buttons are laid along it, further rows growing into the window from the edge the line is anchored
-- to (fs.hintRows: how many). Returns the line as plain text (tests, the report).
I.CHIP_GAP, I.CHIP_HIGH, I.CHIP_PAD = 6, 22, 22
I.FLAT_GAP, I.FLAT_PAD = 10, 8                   -- (with a controller: words in a row, no art between them)

local function Chip(fs)
    local chip = CreateFrame("Button", nil, fs:GetParent(), "UIPanelButtonTemplate")
    chip.text = ns.FontString(chip, 9, "CENTER")
    chip.text:SetPoint("CENTER", chip, "CENTER", 0, 0)
    local ok, path, size, flags = pcall(chip.text.GetFont, chip.text)
    if ok then chip.own = { path, size, flags } end
    chip:SetScript("OnEnter", function(self) if self.live then self.text:SetTextColor(1, 1, 1) end end)
    chip:SetScript("OnLeave", function(self) self.text:SetTextColor(unpack(self.tone or ns.TONES.muted)) end)
    chip:SetScript("OnClick", ns.Protect(function(self) if self.press and self.live then self.press(self.key) end end))
    return chip
end

-- The hint line's own look, for a button that is to read as that line did
local function LineLook(fs)
    local okF, path, size, flags = pcall(fs.GetFont, fs)
    local okC, r, g, b = pcall(fs.GetTextColor, fs)
    local font = okF and type(path) == "string" and type(size) == "number" and { path, size, flags } or nil
    local tone = okC and type(r) == "number" and not ns.IsSecret(r) and { r, g, b } or ns.TONES.muted
    return font, tone
end

function ns.Hints(fs, items, press, sep)
    local pad = ns.IsGamepadUI()
    local parts, chips = {}, fs.hintChips or {}
    fs.hintChips = chips
    local n, x, row = 0, 0, 0
    local okW, wide = pcall(fs.GetWidth, fs)            -- a line of a set width wraps its words (0: one line)
    wide = (okW and type(wide) == "number" and not ns.IsSecret(wide)) and wide or 0
    local font, tone
    if pad then font, tone = LineLook(fs) end
    local twin = {}
    for _, item in ipairs(items or {}) do
        if item.pad == false and item[1] then twin[item[1]] = true end
    end
    for _, item in ipairs(items or {}) do
        local key, words = item[1], item[2]
        local shown = true
        if item.mouse == false then shown = pad and not twin[key]
        elseif item.pad == false and not key then shown = not pad end
        if shown then
            n = n + 1
            local live = key ~= nil and item.mouse ~= false
            local text = words
            if pad and key and key:sub(1, 3) == "PAD" then text = ns.KeyText(key) .. " " .. words
            elseif not pad and (key == "PAD2" or key == "ESCAPE") then text = ns.KeyText("PAD2") .. " " .. words end
            parts[#parts + 1] = text
            local chip = chips[n]
            if not chip then chip = Chip(fs); chips[n] = chip end
            chip.key, chip.press, chip.live = key, press, live
            chip.tone = pad and tone or (key and ns.TONES.gold or ns.TONES.muted)
            local look = pad and font or chip.own
            if look and look[1] then pcall(chip.text.SetFont, chip.text, look[1], look[2], look[3]) end
            chip.text:SetText(text)
            chip.text:SetTextColor(unpack(chip.tone))
            chip:EnableMouse(live)
            for _, part in ipairs({ "Left", "Middle", "Right" }) do      -- (advice and a controller's line wear no art)
                local art = chip[part]
                if type(art) == "table" and art.SetShown then art:SetShown(live and not pad) end
            end
            local okS, w = pcall(chip.text.GetStringWidth, chip.text)
            w = ((okS and type(w) == "number" and not ns.IsSecret(w) and w > 0) and w or #text * 6)
                + (pad and I.FLAT_PAD or (key and I.CHIP_PAD or 4))
            chip:SetSize(w, I.CHIP_HIGH)
            if wide > 0 and x > 0 and x + w > wide then x, row = 0, row + 1 end
            chip.x, chip.row = x, row                   -- (a window's footer grows by its rows: TableUI)
            x = x + w + (pad and I.FLAT_GAP or I.CHIP_GAP)
        end
    end
    fs.hintRows = n > 0 and row + 1 or 0
    local okP, point = pcall(fs.GetPoint, fs, 1)        -- a line at the foot of a window grows upward
    local up = okP and type(point) == "string" and point:find("^BOTTOM") ~= nil
    for i = 1, n do
        local chip = chips[i]
        chip:ClearAllPoints()
        if up then
            chip:SetPoint("BOTTOMLEFT", fs, "BOTTOMLEFT", chip.x, (row - chip.row) * I.CHIP_HIGH - 4)
        else
            chip:SetPoint("TOPLEFT", fs, "TOPLEFT", chip.x, 4 - chip.row * I.CHIP_HIGH)
        end
        chip:Show()
    end
    for i = n + 1, #chips do chips[i]:Hide() end
    local line = table.concat(parts, sep or "    ")
    -- (the buttons are the line: with a controller its words stay under them, unseen, and give it its height)
    fs:SetText(pad and line or " ")
    fs:SetAlpha(pad and 0 or 1)
    fs.hintLine = line
    return line
end

function I.Current()
    local config = I.Config()
    return config and (type(config.labelStyle) == "string" and config.labelStyle or "Generic") or nil
end

local function Write(config, style)
    config.labelStyle = style
    local ok = pcall(C_GamePad.SetConfig, config)
    if ok then ok = pcall(C_GamePad.ApplyConfigs) end
    return ok and I.Current() == style
end

---------------------------------------------------------------------------
-- Setting it
---------------------------------------------------------------------------
-- Puts the game's style where the choice wants it. Returns what was done: "set", "same", "left" (nothing to
-- do or not ours to change), "refused", or nil when the game has no such thing or there is no controller.
function I:Sync()
    if not self:Supported() or InCombatLockdown() then return nil end
    local db = ns.db
    local device = I.Device()
    local config, key = I.Config(device)
    if not config then return nil end
    local now = type(config.labelStyle) == "string" and config.labelStyle or "Generic"
    local choice, was = db.padIcons or "auto", db.padIconsWas
    local want
    if choice == "game" then
        want = was[key]                                   -- put back, then forgotten below
    elseif choice == "auto" then
        local kind = I.Detect(device)
        self.found = kind
        if kind and (now == "Generic" or was[key]) then want = I.STYLE[kind] end
    else
        want = I.STYLE[choice]
    end
    if not want then return "left" end
    if want == now then
        if choice == "game" then was[key] = nil end
        return "same"
    end
    local attempt = key .. ">" .. want
    if self.tried[attempt] then return "refused" end     -- asked once already: the game did not take it
    if Write(config, want) then
        if choice == "game" then was[key] = nil elseif not was[key] then was[key] = now end
        ns.Note("button icons: %s is now %s (it was %s)", key, want, now)
        return "set"
    end
    self.tried[attempt] = true
    ns.Note("button icons: the game did not take %s for %s", want, key)
    return "refused"
end

-- Everything we changed, back as the game had it (the HUD is being switched off)
function I:Restore()
    if not self:Supported() or InCombatLockdown() then return end
    local was = ns.db.padIconsWas
    local config, key = I.Config()
    if config and key and was[key] and config.labelStyle ~= was[key] then
        if Write(config, was[key]) then ns.Note("button icons: %s is the game's again (%s)", key, was[key]) end
    end
    if key then was[key] = nil end
end

function I:Use(choice)
    choice = ALIAS[choice] or choice
    if not CHOICE[choice] then return false end
    ns.db.padIcons = choice
    self.tried = {}
    local did = self:Sync()
    if did == nil then
        ns.Say(L["Button icons: %s."]:format(I.Name(choice)) .. " " .. L["No controller is in use right now, or the game has no icon styles. The icons are set once a controller is in use."])
    elseif did == "refused" then
        ns.Say(L["The button icons could not be set."])
    elseif choice == "auto" and not self.found then
        ns.Say(L["Button icons: %s."]:format(I.Name(choice)) .. " " .. L["The controller's type is unknown, so the icons are unchanged."])
    elseif choice == "auto" then
        ns.Say(L["Button icons: %s."]:format(I.Name(choice) .. " (" .. I.Name(self.found) .. ")"))
    else
        ns.Say(L["Button icons: %s."]:format(I.Name(choice)))
    end
    if ns.Fishing then ns.Fishing.state = false; ns.Fishing:Bind() end   -- prompts of ours that name a button
    return true
end

---------------------------------------------------------------------------
-- Watching for a controller
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
local waiting = false
events:SetScript("OnEvent", function()
    if waiting then return end
    waiting = true
    C_Timer.After(0.5, ns.Protect(function()
        waiting = false
        if I.active then I:Sync() end
    end))
end)
local EVENTS = { "GAME_PAD_ACTIVE_CHANGED", "GAME_PAD_CONNECTED", "GAME_PAD_CONFIGS_CHANGED", "PLAYER_REGEN_ENABLED" }

function I:Apply(run)
    local db = ns.db
    if not db.enabled then                                -- the HUD is off: the game's own style is back
        if self.active then
            self.active = false
            events:UnregisterAllEvents()
        end
        if next(db.padIconsWas) then self:Restore() end
        return
    end
    local want = run and self:Supported() and true or false
    if want ~= self.active then
        self.active = want
        if want then
            for _, e in ipairs(EVENTS) do pcall(events.RegisterEvent, events, e) end
        else
            events:UnregisterAllEvents()
        end
    end
    if want then self:Sync() end
end

function I.Describe()
    local device = I.Device()
    local config, key = I.Config(device)
    return ("the game has icon styles %s; chosen %s; controller %s (maker %s, product %s, %s), taken for %s; its settings %s, style now %s; changed by us: %s"):format(
        tostring(I:Supported()), tostring(ns.db and ns.db.padIcons), device and device.name or "none",
        tostring(device and device.maker), tostring(device and device.product), tostring(device and device.how),
        tostring(I.Detect(device)),
        tostring(key), tostring(config and config.labelStyle),
        (function()
            local out = {}
            for k, v in pairs(ns.db and ns.db.padIconsWas or {}) do out[#out + 1] = k .. " was " .. v end
            return #out > 0 and table.concat(out, ", ") or "nothing"
        end)())
end

ns.RegisterCommand("padicons", function(arg)
    arg = (arg or ""):lower():match("^%s*(%S*)")
    if arg == "" then
        local now = I.Current()
        ns.Say(L["Button icons: %s."]:format(I.Name(ns.db.padIcons or "auto")) .. (now and (" (" .. now .. ")") or ""))
        return
    end
    if InCombatLockdown() then ns.Say(L["Not in combat."]); return end
    if not I:Use(arg) then
        ns.Say(L["usage:"] .. " /cchud padicons auto | xbox | playstation | switch | steam | generic | game")
    end
end, "/cchud padicons <kind>", "the icons for your controller's buttons: auto (by the controller in use), xbox, playstation, switch, steam, generic (numbers), or game to keep the game's icons")

ns.RegisterModule("padicons", I)

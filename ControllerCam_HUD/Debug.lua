-- ControllerCam HUD: debug reports.
-- While "Debug reports" is on, the troubleshooting reports are gathered without being asked for:
--   * a few seconds after you log in (and the probe of this client's Gamepad UI once per game build),
--   * again at the moment you reload or log out, which is when the game writes the saved settings: the file
--     then holds the screen as it was just before,
--   * when the auction house opens, and whenever one of the gamepad wheels (stances, pet commands) is on screen.
-- Along the way the modules leave short notes (ns.Note) of what they did: the last 120 are kept too.
-- All of it goes to ControllerCamHUDDB.debugReport. Nothing leaves your computer.
--
-- On while the addon is being finished; D.DEFAULT goes to false before it is published (the tests refuse a
-- tagged build with it on).

local ADDON, ns = ...
local L = ns.L

local D = { DEFAULT = false, flyouts = {}, seen = {} }
ns.Debug = D

ns.RegisterSetting({
    key = "debug", kind = "boolean", default = D.DEFAULT, command = "debug", section = "General", share = false,
    label = "Debug reports",
    tip = "gather the troubleshooting reports by themselves: when you log in, and again when you reload or log out (they are kept in the saved settings)",
    onChange = function(on)
        ns.Debug.TaintLog()
        if on then ns.Debug.Collect("switched on") end
    end,
})

-- While the reports are on, the game keeps its own record of what it refused and why (Logs/taint.log in the
-- game's folder): its "taintLog" setting, switched on with the reports and put back with them.
ns.RegisterSaved("taintLogWas", function(old) return (old == "0" or old == "1" or old == "2") and old or nil end)
function D.TaintLog()
    if not (ns.db and GetCVar and SetCVar) then return end
    local ok, now = pcall(GetCVar, "taintLog")
    if not ok or now == nil then return end
    if ns.db.debug then
        if now == "0" then
            ns.db.taintLogWas = now
            pcall(SetCVar, "taintLog", "1")
        end
    elseif ns.db.taintLogWas then
        if now == "1" then pcall(SetCVar, "taintLog", ns.db.taintLogWas) end
        ns.db.taintLogWas = nil
    end
end

local function Stamp() return date and date("%Y-%m-%d %H:%M:%S") or tostring(time and time() or 0) end

local function Text(v)
    if ns.IsSecret(v) then return "(secret)" end
    return tostring(v)
end

---------------------------------------------------------------------------
-- The sections
---------------------------------------------------------------------------
local PAD_KEYS = { "PAD1", "PAD2", "PAD3", "PAD4", "PAD5", "PAD6", "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT",
                   "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER", "PADLSTICK", "PADRSTICK",
                   "PADBACK", "PADFORWARD", "PADSOCIAL", "PADSYSTEM" }
local ACTIONS = { "INTERACTTARGET", "INTERACTMOUSEOVER", "GAMEPADLEFTMOD", "GAMEPADRIGHTMOD", "JUMP", "TOGGLEAUTORUN",
                  "CCHUD_FISHING", "CCHUD_MARKET", "CCHUD_SORT", "CCHUD_QUICKMOVE" }

local function Screen()
    local out = {}
    local w, h = UIParent:GetSize()
    out[#out + 1] = ("UIParent %sx%s scale %s effective %s"):format(Text(w), Text(h), Text(UIParent:GetScale()),
        Text(UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()))
    if GetPhysicalScreenSize then
        local ok, pw, ph = pcall(GetPhysicalScreenSize)
        if ok then out[#out + 1] = ("screen %sx%s"):format(Text(pw), Text(ph)) end
    end
    for _, cvar in ipairs({ "uiScale", "useUiScale", ns.STYLE_CVAR, "SoftTargetInteract", "SoftTargetEnemy",
                            "autoLootDefault", "GamePadEnable" }) do
        out[#out + 1] = cvar .. " = " .. Text((GetCVar(cvar)))
    end
    if GetBuildInfo then
        local v, b, _, toc = GetBuildInfo()
        out[#out + 1] = ("build %s %s %s"):format(Text(v), Text(b), Text(toc))
    end
    return out
end

local function Bindings()
    local out = {}
    if not GetBindingKey then return out end
    for _, action in ipairs(ACTIONS) do
        local keys = { GetBindingKey(action) }
        out[#out + 1] = action .. " = " .. (#keys > 0 and table.concat(keys, " ") or "(none)")
    end
    if GetBindingAction then
        for _, key in ipairs(PAD_KEYS) do
            local ok, plain = pcall(GetBindingAction, key, false)
            local ok2, now = pcall(GetBindingAction, key, true)
            plain, now = ok and plain or "?", ok2 and now or "?"
            if plain ~= "" or now ~= "" then
                out[#out + 1] = key .. " -> " .. Text(plain) .. ((now ~= plain) and ("  (now: " .. Text(now) .. ")") or "")
            end
        end
    end
    return out
end

local function Resting()
    local R, out = ns.Rest, {}
    if not R then return out end
    out[#out + 1] = ("active %s, alpha %.2f, reason %s, trigger %s, minimap redrawn %d times"):format(tostring(R.active),
        R.alpha, tostring((R.Reason())), tostring(R.TriggerHeld()), R.redraws or 0)
    for f, base in pairs(R.frames) do
        out[#out + 1] = ("%s: alpha %.2f (its own %.2f), shown %s"):format(tostring(f.GetName and f:GetName() or "?"),
            f:GetAlpha() or 1, base, tostring(f.IsShown and f:IsShown() and true or false))
    end
    return out
end

local function Casting()
    local CB, out = ns.CastBar, {}
    if not CB then return out end
    out[#out + 1] = ("active %s, last cast: %s"):format(tostring(CB.active), tostring(D.lastCast))
    return out
end

local function Errors()
    local out = {}
    for i, e in ipairs(ns.errors) do out[i] = e end
    return out
end

-- Why the game refuses: its own code read a value that an addon wrote, and from then on it is not trusted
-- with what only the game may do. The game can say of any value who wrote it last (issecurevariable), so the
-- first time something is refused, everything of the gamepad interface is asked about once: its tables and
-- the frames' own fields, and every global of the game's that carries our name. Only looked at; nothing is
-- called and nothing is written.
D.SUSPECTS = { "Gamepad", "SmartNav", "FrameControls", "BindingSet", "InputPrompt", "ActionBar", "Tooltip", "Popup",
               "UISpecialFrames", "UIPanelWindows", "UIMenus", "Merchant" }
D.tainted, D.windows = {}, {}
local function OurName(name)
    return name:find("^ControllerCam") or name:find("^CCHUD") or name:find("^SLASH_CCHUD") or name:find("^SLASH_CONTROLLERCAM")
        or name:find("^BINDING_[%u]+_CCHUD") or name:find("^BINDING_[%u]+_CONTROLLERCAM")
end
function D.Tainted()
    local out = {}
    if type(issecurevariable) ~= "function" then return { "the game cannot say who wrote a value" } end
    local tables, checked = 0, 0
    local function Row(text)
        if #out < 80 then out[#out + 1] = text end
    end
    local function Look(t, label)
        tables = tables + 1
        for k in pairs(t) do
            if type(k) == "string" then
                checked = checked + 1
                local ok, secure, by = pcall(issecurevariable, t, k)
                if ok and not secure then Row(("%s.%s (written by %s)"):format(label, k, tostring(by))) end
            end
        end
    end
    for name, v in pairs(_G) do
        if type(name) == "string" then
            checked = checked + 1
            local ok, secure, by = pcall(issecurevariable, name)
            if ok and not secure and ns.IsOurAddon(by) and not OurName(name) then
                Row(("global %s (written by %s)"):format(name, tostring(by)))
            end
            if type(v) == "table" and tables < 4000 and not OurName(name) then
                for _, word in ipairs(D.SUSPECTS) do
                    if name:find(word, 1, true) then
                        pcall(Look, v, name)
                        break
                    end
                end
            end
        end
    end
    table.sort(out)
    table.insert(out, 1, ("%d values asked about in %d tables: %d not the game's own"):format(checked, tables, #out))
    return out
end

-- And then every other table the game keeps under a name, a few hundred a frame so the game does not stall:
-- what carries our name there is added to the list (D.tainted) as it is found.
D.CHUNK = 300
function D.TaintedEverywhere()
    if type(issecurevariable) ~= "function" or D.sweeping then return end
    D.sweeping = true
    local names = {}
    for name, v in pairs(_G) do
        if type(name) == "string" and type(v) == "table" and not OurName(name) then
            local suspect = false
            for _, word in ipairs(D.SUSPECTS) do
                if name:find(word, 1, true) then suspect = true; break end
            end
            if not suspect then names[#names + 1] = name end
        end
    end
    local at, found, checked = 0, 0, 0
    local function Step()
        for _ = 1, D.CHUNK do
            at = at + 1
            local name = names[at]
            if not name then
                D.sweeping = false
                D.tainted[#D.tainted + 1] = ("everywhere else: %d values asked about in %d tables: %d not the game's own"):format(
                    checked, #names, found)
                return
            end
            local t = _G[name]
            if type(t) == "table" then
                pcall(function()
                    for k in pairs(t) do
                        if type(k) == "string" or type(k) == "number" then
                            checked = checked + 1
                            local ok, secure, by = pcall(issecurevariable, t, k)
                            if ok and not secure and ns.IsOurAddon(by) then
                                found = found + 1
                                if found <= 40 then
                                    D.tainted[#D.tainted + 1] = ("%s[%s] (written by %s)"):format(name, tostring(k), tostring(by))
                                end
                            end
                        end
                    end
                end)
            end
        end
        C_Timer.After(0.02, Step)
    end
    Step()
end

-- What was open at that moment: the game's windows and ours, and what the pointer was on
function D.Windows()
    local out = {}
    for _, list in ipairs({ _G.UISpecialFrames or {}, _G.UIMenus or {} }) do
        for _, name in ipairs(list) do
            local f = _G[name]
            if type(f) == "table" and f.IsShown then
                local ok, shown = pcall(f.IsShown, f)
                if ok and shown == true then out[#out + 1] = name end
            end
        end
    end
    if type(_G.UIPanelWindows) == "table" then
        for name in pairs(_G.UIPanelWindows) do
            local f = _G[name]
            if type(f) == "table" and f.IsShown then
                local ok, shown = pcall(f.IsShown, f)
                if ok and shown == true then out[#out + 1] = name end
            end
        end
    end
    local focus = GetMouseFoci and select(2, pcall(GetMouseFoci)) or nil
    if type(focus) == "table" then
        for _, f in ipairs(focus) do
            local ok, name = pcall(function() return f.GetDebugName and f:GetDebugName() or f:GetName() end)
            if ok and type(name) == "string" then out[#out + 1] = "pointer on " .. name:sub(1, 80) end
        end
    end
    table.sort(out)
    return out
end

-- What the game refused us: an action only its own interface may take, or one that our code had touched.
-- The game names what was called; kept here so it can be read afterwards.
D.refused = {}

-- The path that led here, from a stack the game gives: our own files and lines (from), and every line with the
-- game's own (path: where it was when it refused or failed)
local function Trail(stack)
    local from, path = {}, {}
    if type(stack) ~= "string" or ns.IsSecret(stack) then return from, path end
    for file, n in stack:gmatch("ControllerCam_HUD[/\\]([%w_]+%.lua)[^:\n]*:(%d+)") do
        if file ~= "Debug.lua" then from[#from + 1] = file .. ":" .. n end
    end
    for row in stack:gmatch("[^\n]+") do
        if #path < 24 and not row:find("Debug%.lua") then
            path[#path + 1] = (row:gsub("^%s+", ""):gsub("Interface[/\\]", ""):gsub("AddOns/Blizzard_", "B_"):sub(1, 120))
        end
    end
    return from, path
end
D.Trail = Trail

-- Once: what was open, and whose values the game read (the first refusal, or the first battleground error)
function D.AskOnce()
    if D.asked or not (ns.db and ns.db.debug) then return end
    D.asked = true
    local ok, windows = pcall(D.Windows)
    D.windows = ok and windows or { tostring(windows) }
    local function Ask()
        local ok2, found = pcall(D.Tainted)
        D.tainted = ok2 and found or { tostring(found) }
        for i = 1, math.min(#D.tainted, 12) do ns.Note("not the game's own: %s", D.tainted[i]) end
        if C_Timer and C_Timer.After then pcall(D.TaintedEverywhere) end
    end
    if C_Timer and C_Timer.After then C_Timer.After(0, Ask) else Ask() end
end

local guard = CreateFrame("Frame")
pcall(guard.RegisterEvent, guard, "ADDON_ACTION_FORBIDDEN")
pcall(guard.RegisterEvent, guard, "ADDON_ACTION_BLOCKED")
guard:SetScript("OnEvent", function(_, event, addon, what)
    if not ns.IsOurAddon(addon) then return end          -- (the HUD or one of its modules)
    local line = ("%s %s: %s"):format(date and date("%H:%M:%S") or "", event == "ADDON_ACTION_FORBIDDEN" and "forbidden" or "blocked",
        tostring(what))
    if debugstack and (D.traced or 0) < 4 then              -- the first few: the path that led to it
        D.traced = (D.traced or 0) + 1
        local ok, stack = pcall(debugstack, 2, 30, 0)
        local from, path = Trail(ok and stack)
        if #from > 0 then line = line .. " from " .. table.concat(from, " < ") end
        if #path > 0 then line = line .. " | path: " .. table.concat(path, " < ") end
    end
    D.refused[#D.refused + 1] = line
    if #D.refused > 30 then table.remove(D.refused, 1) end
    ns.Note("refused: %s", line)
    D.AskOnce()
end)

---------------------------------------------------------------------------
-- Battlegrounds and arenas. The game's own code there goes through tables it keeps from addons, and when it
-- runs in our name it fails, every frame ("attempted to iterate a table that cannot be accessed while tainted";
-- its log names no line). So while the reports are on, what can be caught there is kept:
--   * the game's start countdowns (START_TIMER: which and how long) and where its timer bars are,
--   * its battleground lines ("Jory has joined the battle.") and how many times each came: the game sending one
--     again, or a chat window showing one again,
--   * the first few errors the game blames on us, with the path that led to each: its error window is listened
--     to (hooksecurefunc: only heard, never changed),
--   * which values of the chat windows and of the battleground's own frames carry an addon's name.
-- Looked at on the way in, at the first error and in every report. Nothing is called on the game's frames and
-- nothing is written to them.
---------------------------------------------------------------------------
D.BG_FRAMES = { "ChatFrame1", "TimerTracker", "TimerTrackerTimer1", "TimerTrackerTimer2", "UIErrorsFrame",
                "UIWidgetTopCenterContainerFrame", "UIWidgetBelowMinimapContainerFrame", "WorldStateScoreFrame",
                "PVPMatchScoreboard", "PVPMatchResults", "ArenaEnemyFramesContainer", "ArenaEnemyFrames",
                "CompactArenaFrame", "MiniMapBattlefieldFrame", "QueueStatusButton" }
D.BG_KEPT, D.BG_ERRORS_KEPT = 80, 3
D.bg = { looks = {}, said = {}, kinds = 0, timers = {}, errors = 0, first = {}, heard = nil }

local function InBattle()
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or ns.IsSecret(kind) then return nil end
    return (inside and (kind == "pvp" or kind == "arena")) and kind or nil
end
D.InBattle = InBattle

local function Keep(row)
    local looks = D.bg.looks
    looks[#looks + 1] = row
    while #looks > D.BG_KEPT do table.remove(looks, 1) end
end

-- The fields of one of the game's frames (or tables) that the game did not write itself, and who did
function D.WrittenBy(name)
    local t = rawget(_G, name)
    if type(t) ~= "table" then return nil end
    if type(issecurevariable) ~= "function" then return name .. ": the game cannot say who wrote a value" end
    local rows, n = {}, 0
    local ok, err = pcall(function()
        for k in pairs(t) do
            if type(k) == "string" then
                n = n + 1
                local okS, secure, by = pcall(issecurevariable, t, k)
                if okS and not secure and #rows < 12 then rows[#rows + 1] = ("%s (%s)"):format(k, tostring(by)) end
            end
        end
    end)
    if not ok then return ("%s: cannot be looked at here (%s)"):format(name, tostring(err):sub(1, 100)) end
    table.sort(rows)
    if #rows == 0 then return ("%s: all %d fields the game's own"):format(name, n) end
    return ("%s: not the game's own: %s"):format(name, table.concat(rows, ", "))
end

-- Which chat windows have a function of an addon's as their way in (AddMessage): then the game's chat code runs
-- in that addon's name, every line and every frame after
function D.ChatWindows()
    if type(issecurevariable) ~= "function" then return "chat windows: the game cannot say who wrote a value" end
    local whose = {}
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        local f = rawget(_G, "ChatFrame" .. i)
        if type(f) == "table" then
            local ok, secure, by = pcall(issecurevariable, f, "AddMessage")
            if ok and not secure then whose[#whose + 1] = ("%d (%s)"):format(i, tostring(by)) end
        end
    end
    return "chat windows whose way in is an addon's: " .. (#whose > 0 and table.concat(whose, ", ") or "none")
end

-- Where the game's timer bars are: shown, seen, and what they hang from
function D.TimerBars()
    local out = {}
    for i = 1, 4 do
        local t = rawget(_G, "TimerTrackerTimer" .. i)
        if type(t) == "table" and t.IsShown then
            local okP, point, rel, relPoint, x, y = pcall(t.GetPoint, t, 1)
            local relName = okP and type(rel) == "table" and rel.GetName and select(2, pcall(rel.GetName, rel)) or nil
            local okT, top = pcall(t.GetTop, t)
            local okV, seen = pcall(t.IsVisible, t)
            out[#out + 1] = ("timer bar %d: shown %s, seen %s, alpha %s, %s of %s %s %s,%s, top %s"):format(i,
                tostring(ns.ShownPlain(t)), Text(okV and seen), Text(ns.AlphaOf and ns.AlphaOf(t)),
                Text(okP and point), Text(relName or (okP and rel and "a frame without a name") or "the screen"),
                Text(okP and relPoint), Text(okP and x), Text(okP and y), Text(okT and top))
        end
    end
    if #out == 0 then out[1] = "no timer bars of the game's yet" end
    return out
end

-- Everything above, as it is now, kept under what asked for it
function D.LookAtBattle(why)
    Keep(("%s %s (%s)"):format(date and date("%H:%M:%S") or "", why, tostring(InBattle() or "not in a battleground")))
    Keep("  " .. D.ChatWindows())
    for _, row in ipairs(D.TimerBars()) do Keep("  " .. row) end
    for _, name in ipairs(D.BG_FRAMES) do
        local ok, row = pcall(D.WrittenBy, name)
        if ok and row then Keep("  " .. row) elseif not ok then Keep("  " .. name .. ": " .. tostring(row)) end
    end
end

-- The game's error window heard an error: one of ours (its message names us) is counted, and the first few kept
-- with the path that led to them. Called from inside the game's error handling: it never fails itself.
function D.HeardError(_, msg)
    if type(msg) ~= "string" or ns.IsSecret(msg) then return end
    local by = msg:match("tainted by '([^']+)'")
    if not ns.IsOurAddon(by) then return end
    local bg = D.bg
    bg.errors = bg.errors + 1
    if #bg.first >= D.BG_ERRORS_KEPT then return end
    for _, f in ipairs(bg.first) do
        if f.msg == msg then return end
    end
    local okS, stack = pcall(debugstack, 2, 30, 0)
    local from, path = Trail(okS and stack)
    local row = ("%s %s%s"):format(date and date("%H:%M:%S") or "", msg:sub(1, 160),
        (#from > 0 and " from " .. table.concat(from, " < ") or "") ..
        (#path > 0 and " | path: " .. table.concat(path, " < ") or ""))
    bg.first[#bg.first + 1] = { msg = msg, row = row }
    ns.Note("error in our name: %s", row:sub(1, 200))
    if #bg.first == 1 then
        pcall(D.LookAtBattle, "at the first error")
        D.AskOnce()
    end
end

-- The game's error window, listened to once it is there (only with the reports on)
function D.HearErrors()
    if D.bg.heard or not (ns.db and ns.db.debug) then return D.bg.heard end
    local f = rawget(_G, "ScriptErrorsFrame")
    if type(f) == "table" and type(f.OnError) == "function" and hooksecurefunc then
        local ok = pcall(hooksecurefunc, f, "OnError", function(...) pcall(D.HeardError, ...) end)
        D.bg.heard = ok or nil
    end
    return D.bg.heard
end

local battle = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ADDON_LOADED", "START_TIMER", "CHAT_MSG_BG_SYSTEM_NEUTRAL",
                     "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_HORDE" }) do
    pcall(battle.RegisterEvent, battle, e)
end
battle:SetScript("OnEvent", ns.Protect(function(_, event, a, b, c)
    if not (ns.db and ns.db.debug) then return end
    if event == "ADDON_LOADED" or event == "PLAYER_ENTERING_WORLD" then D.HearErrors() end
    if event == "PLAYER_ENTERING_WORLD" then
        if InBattle() and C_Timer and C_Timer.After then
            C_Timer.After(5, ns.Protect(function() if InBattle() then D.LookAtBattle("on the way in") end end))
        end
    elseif event == "START_TIMER" then
        local bg = D.bg
        bg.timers[#bg.timers + 1] = ("%s countdown %s: %s of %s seconds left"):format(date and date("%H:%M:%S") or "",
            Text(a), Text(b), Text(c))
        while #bg.timers > 10 do table.remove(bg.timers, 1) end
        if C_Timer and C_Timer.After then
            C_Timer.After(1, ns.Protect(function()
                for _, row in ipairs(D.TimerBars()) do Keep("  after the countdown came: " .. row) end
            end))
        end
    elseif event:find("^CHAT_MSG_BG_SYSTEM") and InBattle() then
        local key = ns.IsSecret(a) and "(a line the game keeps secret)" or tostring(a):sub(1, 100)
        local bg = D.bg
        if not bg.said[key] then
            if bg.kinds >= 40 then return end
            bg.kinds = bg.kinds + 1
            bg.said[key] = 0
        end
        bg.said[key] = bg.said[key] + 1
    end
end))

-- The report's section: what was caught, then how things stand now
function D.Battleground()
    local bg, out = D.bg, {}
    out[#out + 1] = ("errors in our name the game's error window heard: %d (%s)"):format(bg.errors,
        bg.heard and "listening" or "its error window could not be listened to")
    for _, f in ipairs(bg.first) do out[#out + 1] = "error: " .. f.row end
    for _, row in ipairs(bg.timers) do out[#out + 1] = row end
    local lines = {}
    for text, n in pairs(bg.said) do lines[#lines + 1] = ("the game said %d time%s: %s"):format(n, n == 1 and "" or "s", text) end
    table.sort(lines)
    for _, row in ipairs(lines) do out[#out + 1] = row end
    for _, row in ipairs(bg.looks) do out[#out + 1] = row end
    out[#out + 1] = "now: " .. D.ChatWindows()
    local ok, row = pcall(D.WrittenBy, "ChatFrame1")
    if ok and row then out[#out + 1] = "now: " .. row end
    return out
end

local function Layouts()
    local out, E = {}, _G.C_EditMode
    local have = {}
    for _, name in ipairs({ "GetLayouts", "SaveLayouts", "SetActiveLayout", "ConvertLayoutInfoToString",
                            "ConvertStringToLayoutInfo" }) do
        have[#have + 1] = name .. "=" .. ((type(E) == "table" and type(E[name]) == "function") and "yes" or "no")
    end
    out[1] = table.concat(have, " ")
    if type(E) == "table" and type(E.GetLayouts) == "function" then
        local ok, all = pcall(E.GetLayouts)
        if ok and type(all) == "table" then
            local names = {}
            for i, layout in ipairs(type(all.layouts) == "table" and all.layouts or {}) do
                names[i] = ("%s (kind %s, for %s)"):format(tostring(layout.layoutName), tostring(layout.layoutType),
                    tostring(ns.Share.LayoutKind(layout) or "?"))
            end
            out[#out + 1] = ("active number %s of %d built in + %d yours: %s"):format(tostring(all.activeLayout),
                ns.Share.BuiltinLayouts(), #names, table.concat(names, ", "))
        else
            out[#out + 1] = "GetLayouts failed: " .. tostring(all)
        end
    end
    local layout = ns.Share and ns.Share.Layout()
    if layout and layout.builtin then
        out[#out + 1] = "active: the game's " .. layout.builtin
    elseif layout then
        out[#out + 1] = ("active: '%s', its text:"):format(layout.name)
        out[#out + 1] = layout.text
    end
    out[#out + 1] = "screen offered: " .. tostring(ns.db.screenAsked) .. ", for mouse and keyboard: "
        .. tostring(ns.db.screenAskedMouse) .. "; where to choose it said: " .. tostring(ns.db.screenPointed)
        .. ", for mouse and keyboard: " .. tostring(ns.db.screenPointedMouse)
    -- (what marks a layout for the Gamepad UI or for mouse and keyboard: the fields the game's own differ in)
    out[#out + 1] = "the interfaces' layouts told apart by: " .. ns.Share.KindText()
    local active = ns.Share.ActiveInfo()
    if active then
        local fields = {}
        for k, v in pairs(active) do
            if type(v) ~= "table" and type(v) ~= "function" then fields[#fields + 1] = k .. "=" .. tostring(v) end
        end
        table.sort(fields)
        out[#out + 1] = ("the active layout is for %s; its fields: %s"):format(
            tostring(ns.Share.LayoutKind(active) or "?"), table.concat(fields, ", "))
    end
    -- the input mode, and what the mouse and keyboard layout is made from (SetActiveLayout is never called: the
    -- game refused it from a click; whether it has the function is listed above)
    out[#out + 1] = ("input mode %s (the game says %s, its setting %s), the HUD applied for %s; changes seen: %s"):format(
        ns.InputMode(), tostring(_G.C_InputInterfaceStyle and _G.C_InputInterfaceStyle.GetCurrentStyle
            and select(2, pcall(_G.C_InputInterfaceStyle.GetCurrentStyle))),
        Text((GetCVar(ns.STYLE_CVAR))), tostring(ns.modeApplied),
        #ns.modeChanges > 0 and table.concat(ns.modeChanges, ", ") or "none")
    out[#out + 1] = ("runs with mouse and keyboard too: %s; waiting for a fight to end: %s; the parts as last applied: %s"):format(
        tostring(ns.db.always), tostring(ns.modeWaiting or false), tostring(ns.modeParts or "not yet"))
    local M = _G.EditModePresetLayoutManager
    out[#out + 1] = ("the game's preset layouts can be copied: %s; CCHUD (Mouse/Keyboard) can be made: %s; ours "
        .. "there: CCHUD %s, CCHUD (Mouse/Keyboard) %s"):format(
        tostring(type(M) == "table" and type(M.GetCopyOfPresetLayouts) == "function"),
        tostring(ns.Presets and ns.Presets.MouseLayout() ~= nil),
        tostring(ns.Share.HasLayout(ns.Presets.SCREEN.name, "pad")),
        tostring(ns.Share.HasLayout(ns.Presets.SCREEN_MOUSE.name, "mouse")))
    return out
end

---------------------------------------------------------------------------
-- Where things are on the screen: the game's own frames and ours, each as the rectangle it takes up, in
-- UIParent's units from the screen's lower left. Only read (GetRect and the scales), never set. The layout
-- pictures of the tests (tests/layout.py --report) take the game's frames from here, so what they say about
-- our things beside the game's is measured on your screen, not guessed.
--   name: left bottom right top, scale s, shown or hidden, alpha a
-- The party's frames are only there in a party, so they are read again a moment after the group changes (out
-- of a fight) and the last reading with somebody in it is kept, with when it was taken.
---------------------------------------------------------------------------
D.GEOMETRY = { "PlayerFrame", "TargetFrame", "FocusFrame", "PetFrame", "PartyFrame", "CompactRaidFrameContainer",
               "CompactRaidFrameManager", "ChatFrame1", "MinimapCluster", "Minimap", "BuffFrame", "DebuffFrame",
               "ObjectiveTrackerFrame", "PlayerCastingBarFrame", "GamepadMainActionBarFrame",
               "GamepadMainActionBarFramePageUnit", "StatusTrackingBarManager", "EssentialCooldownViewer",
               "UtilityCooldownViewer", "BuffIconCooldownViewer", "BuffBarCooldownViewer", "ZoneTextFrame",
               "SubZoneTextFrame", "UIErrorsFrame" }
D.OURS = "^ControllerCamHUD_"
D.OURS_MOST = 80                    -- of our own frames, at most this many (the shown ones)

local function Number(v) return type(v) == "number" and not ns.IsSecret(v) end

-- A frame's rectangle in UIParent's units, and its scale against UIParent's; nil when the game does not say
function D.RectOf(f)
    if type(f) ~= "table" or type(f.GetRect) ~= "function" then return nil end
    local ok, left, bottom, w, h = pcall(f.GetRect, f)
    if not (ok and Number(left) and Number(bottom) and Number(w) and Number(h)) then return nil end
    local s, us = 1, 1
    if f.GetEffectiveScale then local okS, v = pcall(f.GetEffectiveScale, f); if okS and Number(v) and v > 0 then s = v end end
    if UIParent.GetEffectiveScale then
        local okS, v = pcall(UIParent.GetEffectiveScale, UIParent)
        if okS and Number(v) and v > 0 then us = v end
    end
    local k = s / us
    return left * k, bottom * k, (left + w) * k, (bottom + h) * k, k
end

local function GeometryLine(name, f)
    local l, b, r, t, k = D.RectOf(f)
    if not l then return nil end
    local alpha = ns.AlphaOf and ns.AlphaOf(f) or nil
    return ("%s: %.1f %.1f %.1f %.1f, scale %.3f, %s, alpha %s"):format(name, l, b, r, t, k,
        ns.ShownPlain(f) and "shown" or "hidden", Number(alpha) and ("%.2f"):format(alpha) or "?")
end

-- The party's own frames, by the names the layout pictures know them by
function D.PartyGeometry()
    local out = {}
    local party = _G.PartyFrame
    for i = 1, 4 do
        local f = type(party) == "table" and party["MemberFrame" .. i]
        local name = "PartyFrame.MemberFrame" .. i
        if not f then f, name = _G["PartyMemberFrame" .. i], "PartyMemberFrame" .. i end
        local line = f and GeometryLine(name, f)
        if line then out[#out + 1] = line end
    end
    for i = 1, 5 do
        local name = "CompactPartyFrameMember" .. i
        local line = _G[name] and GeometryLine(name, _G[name])
        if line then out[#out + 1] = line end
    end
    return out
end

-- Read the party's frames now and keep the reading (only with somebody in the party, and out of a fight)
function D.KeepParty()
    if not (ns.db and ns.db.debug) or InCombatLockdown() then return false end
    if not (IsInGroup and ns.Yes(IsInGroup())) then return false end
    local rows = D.PartyGeometry()
    local any = false
    for _, row in ipairs(rows) do if row:find(", shown,", 1, true) then any = true end end
    if not any then return false end
    local all = type(ns.db.debugReport) == "table" and ns.db.debugReport or {}
    all.party = { when = Stamp(), rows = rows }
    ns.db.debugReport = all
    return true
end

function D.Geometry()
    local out = {}
    local uw, uh = UIParent:GetSize()
    out[1] = ("in UIParent's units, %sx%s, from the lower left: left bottom right top"):format(
        Number(uw) and ("%.0f"):format(uw) or "?", Number(uh) and ("%.0f"):format(uh) or "?")
    for _, name in ipairs(D.GEOMETRY) do
        local line = GeometryLine(name, _G[name])
        if line then out[#out + 1] = line end
    end
    local now = D.PartyGeometry()
    local kept = type(ns.db.debugReport) == "table" and ns.db.debugReport.party or nil
    local live = false
    for _, row in ipairs(now) do if row:find(", shown,", 1, true) then live = true end end
    if live or type(kept) ~= "table" or type(kept.rows) ~= "table" then
        for _, row in ipairs(now) do out[#out + 1] = row end
    else
        out[#out + 1] = ("the party's frames as last seen in a party (%s):"):format(tostring(kept.when))
        for _, row in ipairs(kept.rows) do out[#out + 1] = row end
    end
    -- ours: the shown ones, by name (so the pictures' own reckoning can be checked against the game)
    local ours = {}
    for name, f in pairs(_G) do
        if type(name) == "string" and name:find(D.OURS) and type(f) == "table" and ns.ShownPlain(f) then
            ours[#ours + 1] = name
        end
    end
    table.sort(ours)
    for i = 1, math.min(#ours, D.OURS_MOST) do
        local line = GeometryLine(ours[i], _G[ours[i]])
        if line then out[#out + 1] = "ours " .. line end
    end
    return out
end

D.SECTIONS = {
    { "layout", Layouts },
    { "geometry", D.Geometry },
    { "chat", function() return ns.Chat and ns.Chat.Describe and { ns.Chat.Describe() } or {} end },
    { "chat links", function() return ns.ChatLinks and { ns.ChatLinks.Describe() } or {} end },
    { "refused", function() return D.refused end },
    { "enemy casts", function() return ns.CastRoutes and ns.CastRoutes() or {} end },
    { "cast targets", function() return ns.Nameplates and ns.Nameplates.DescribeAims and ns.Nameplates.DescribeAims() or {} end },
    { "readouts", function() return ns.Readout and ns.Readout.Describe() or {} end },
    { "big moments", function() return ns.Moments and ns.Moments.Describe and ns.Moments.Describe() or {} end },
    { "cooldown callouts", function() return ns.Numbers and ns.Numbers.Soon and ns.Numbers.Soon.Describe() or {} end },
    { "stacks at full", function() return ns.Stacks and ns.Stacks.Describe() or {} end },
    { "cast bar", function() return ns.CastBar and ns.CastBar.Describe and ns.CastBar.Describe() or {} end },
    { "execute", function() return ns.ExecuteSays and ns.ExecuteSays() or {} end },
    { "campfire", function() return ns.Campfire and ns.Campfire.Describe() or {} end },
    { "stepped aside", function()                -- handlers that kept failing and were set aside for a while (Core.lua)
        local out = {}
        for where, t in pairs(ns.BREAKER.trips) do out[#out + 1] = ("%s: %d times"):format(tostring(where), t.count) end
        table.sort(out)
        return out
    end },
    { "reticle", function() return ns.Reticle and ns.Reticle.Describe() or {} end },
    { "professions", function() return ns.Professions and ns.Professions.Describe() or {} end },
    { "field guide", function() return ns.Guide and { ns.Guide.Describe() } or {} end },
    { "menu wheel", function() return D.radial or { "not opened since the last reload" } end },
    { "specs", function() return ns.Vendor and ns.Vendor.DescribeSpecs and ns.Vendor.DescribeSpecs() or {} end },
    { "damage meter", function() return ns.Skin and ns.Skin.MeterDescribe and ns.Skin.MeterDescribe() or {} end },
    { "aura rows", function() return ns.AuraWidgets and ns.AuraWidgets.Describe and { ns.AuraWidgets.Describe() } or {} end },
    { "tainted", function() return D.tainted end },
    { "battleground", function() return D.Battleground() end },
    { "open when refused", function() return D.windows end },
    { "sizes", function() return ns.Sizes and ns.Sizes.Describe() or {} end },
    { "menus", function() return ns.MenuBacks and ns.MenuBacks.Describe() or {} end },
    { "screen", Screen },
    { "bindings", Bindings },
    { "pad", function() return ns.PadButtons and ns.PadButtons.Report() or {} end },
    { "form sets", function() return ns.FormSets and ns.FormSets.Describe() or {} end },
    { "spec bars", function() return ns.SpecBars and ns.SpecBars.Describe() or {} end },
    { "rest", Resting },
    { "fishing", function()
        local out = {}
        for _, part in ipairs({ ns.Fishing, ns.FishLog, ns.FishPanel, ns.FishGame, ns.FishShare }) do
            if part and part.Describe then out[#out + 1] = part.Describe() end
        end
        return out
    end },
    { "quests", function() return ns.Quests and ns.Quests.Describe and { ns.Quests.Describe() } or {} end },
    { "shared quests", function() return ns.QuestShared and { ns.QuestShared.Describe() } or {} end },
    { "messages", function() return ns.Comm and ns.Comm.Describe() or {} end },
    { "guild map", function() return ns.GuildPins and { ns.GuildPins.Describe() } or {} end },
    { "table games", function()
        local out = { ns.Table and ns.Table.Describe() or nil }
        if ns.Poker then out[#out + 1] = ns.Poker.Describe() end
        if ns.Blackjack then out[#out + 1] = ns.Blackjack.Describe() end
        if ns.BlackjackParty then out[#out + 1] = ns.BlackjackParty.Describe() end
        if ns.LiarsDice then out[#out + 1] = ns.LiarsDice.Describe() end
        if ns.Duel then
            out[#out + 1] = ns.Duel.Describe()
            for _, line in ipairs(ns.Duel.Record()) do out[#out + 1] = "  " .. line end
        end
        return out
    end },
    { "travel", function()
        local out = {}
        for _, part in ipairs({ ns.Flights, ns.FlightGame, ns.Ride, ns.Hydrate, ns.FlightShare }) do
            if part and part.Describe then out[#out + 1] = part.Describe() end
        end
        return out
    end },
    { "breath", function() return ns.Breath and { ns.Breath.Describe() } or {} end },
    { "swing", function() return ns.Swing and { ns.Swing.Describe() } or {} end },
    { "padicons", function() return ns.PadIcons and { ns.PadIcons.Describe() } or {} end },
    { "auction", function() return ns.AuctionPanel and ns.AuctionPanel.Describe() or {} end },
    { "narrative", function() return ns.Narrative and { ns.Narrative.Describe() } or {} end },
    { "transmog", function() return ns.TransmogSets and ns.TransmogSets.Describe() or {} end },
    { "cast", Casting },
    { "plates", function() return ns.Nameplates and ns.Nameplates.Report and ns.Nameplates.Report() or {} end },
    { "auras", function()
        if not (ns.Auras and ns.Auras.Report and UnitExists("target")) then return {} end
        return ns.Auras.Report("target")
    end },
    { "flyouts", function()
        local out = {}
        for name, text in pairs(D.flyouts) do out[#out + 1] = name .. ": " .. text end
        table.sort(out)
        local P = ns.PadButtons                           -- the gamepad wheels' layer, as each last opened
        for _, name in ipairs(P and P.opened and P.FLYOUTS or {}) do
            if P.opened[name] then out[#out + 1] = P.opened[name] end
        end
        return out
    end },
    { "item actions", function() return ns.ItemActions and ns.ItemActions.Describe() or {} end },
    { "slot marks", function() return ns.SlotMarks and ns.SlotMarks.Describe() or {} end },
    { "slow", function() return D.Slow() end },
    { "modules", function() return ns.ModuleList and ns.ModuleList.Describe() or {} end },
    { "errors", Errors },
}

-- Everything, now. why: what asked for it ("login", "logout"...). Kept under that name, so the report from
-- your login and the one from the moment you reloaded sit side by side.
function D.Collect(why)
    if not ns.db then return nil end
    local report = { when = Stamp(), why = why }
    for _, s in ipairs(D.SECTIONS) do
        local ok, rows = pcall(s[2])
        report[s[1]] = ok and rows or { "failed: " .. tostring(rows) }
    end
    pcall(ns.RunCheck, false, true)                          -- the self-check, quietly (kept as "check")
    local all = type(ns.db.debugReport) == "table" and ns.db.debugReport or {}
    local slot = (why == "login" or why == "logout") and why or "asked"
    all[slot] = report
    all.notes = ns.notes
    ns.db.debugReport = all
    return report
end

---------------------------------------------------------------------------
-- The gamepad wheels: where each one opened, and whether the screen cut it off
---------------------------------------------------------------------------
D.WHEELS = { "GamepadSpellFlyout", "GamepadPetActionFlyout", "GamepadPetSpellFlyout", "GamepadRadial" }

-- ... and whatever else the game calls a wheel or a flyout here (by the names the probe found)
local function WheelNames()
    if D.wheelNames then return D.wheelNames end
    local names, have = {}, {}
    for _, name in ipairs(D.WHEELS) do names[#names + 1], have[name] = name, true end
    local frames = ns.db and type(ns.db.probe) == "table" and ns.db.probe.frames
    for name in pairs(type(frames) == "table" and frames or {}) do
        if type(name) == "string" and not have[name] and #name < 40 and #names < 40 then
            local low = name:lower()
            if (low:find("radial") or low:find("flyout") or low:find("wheel")) and not low:find("button")
                and not low:find("anim") then
                names[#names + 1], have[name] = name, true
            end
        end
    end
    D.wheelNames = names
    return names
end

-- The game's menu wheel (the controller's Menu button), as it is made: what it keeps of its pages and segments,
-- read once as it first opens (only looked at, nothing written). For knowing whether its empty segments can
-- hold anything of an addon's.
D.RADIAL_LINES = 420
local function Brief(v)
    if ns.IsSecret(v) then return "(secret)" end
    local t = type(v)
    if t == "string" then return ("%q"):format(#v > 60 and v:sub(1, 60) .. "..." or v) end
    if t == "number" or t == "boolean" or t == "nil" then return tostring(v) end
    if t == "table" then
        if type(rawget(v, 0)) == "userdata" then
            local ok, name = pcall(function() return v.GetName and v:GetName() end)
            local okT, kind = pcall(function() return v.GetObjectType and v:GetObjectType() end)
            return ("<%s %s>"):format(okT and tostring(kind) or "frame", ok and tostring(name) or "?")
        end
        return "table"
    end
    return t
end
local function Walk(out, t, path, depth, seen)
    if seen[t] or #out >= D.RADIAL_LINES then return end
    seen[t] = true
    local keys = {}
    for k in pairs(t) do
        if not ns.IsSecret(k) and (type(k) == "string" or type(k) == "number") and k ~= 0 then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(keys) do
        if #out >= D.RADIAL_LINES then return end
        local v = rawget(t, k)
        local brief = Brief(v)
        if type(v) ~= "function" or depth > 0 then                 -- (its own methods are known: its entries' are not)
            out[#out + 1] = ("%s%s = %s"):format(path, tostring(k), brief)
        end
        if brief == "table" and depth < 4 and k ~= "inputBindings" then
            Walk(out, v, path .. tostring(k) .. ".", depth + 1, seen)
        end
    end
end
function D.ReadRadial(f)
    local out = {}
    local ok, err = pcall(Walk, out, f, "", 0, {})
    if not ok then out[#out + 1] = "stopped: " .. tostring(err) end
    for i = 1, 8 do                                                -- each segment as it shows now
        local seg = rawget(f, "Segment" .. i)
        if type(seg) == "table" and #out < D.RADIAL_LINES + 40 then
            local okS = pcall(Walk, out, seg, "Segment" .. i .. ".", 1, {})
            if not okS then out[#out + 1] = "Segment" .. i .. ": not read" end
        end
    end
    for _, name in ipairs({ "GamepadRadialMixin", "GamepadRadialData", "GAMEPAD_RADIAL_DATA", "GamepadRadialUtil",
                            "C_GamepadRadial" }) do
        out[#out + 1] = ("global %s: %s"):format(name, type(rawget(_G, name)))
    end
    D.radial = out
end

local function Wheels()
    local radial = rawget(_G, "GamepadRadial")
    if not D.radial and type(radial) == "table" and ns.ShownPlain(radial) then D.ReadRadial(radial) end
    for _, name in ipairs(WheelNames()) do
        local f = _G[name]
        -- (frames only: a wheel's flashing art has "Flyout" in its name too, and its blinking filled the notes)
        local okK, kind = false, nil
        if type(f) == "table" and f.GetObjectType then okK, kind = pcall(f.GetObjectType, f) end
        local shown = not (okK and (kind == "Texture" or kind == "FontString")) and ns.ShownPlain(f)
        if shown and not D.seen[name] then
            D.seen[name] = true
            local ok, left, bottom, w, h = pcall(f.GetRect, f)
            if ok and type(left) == "number" and type(bottom) == "number" then
                local s = (f.GetEffectiveScale and f:GetEffectiveScale()) or 1
                local us = (UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
                if type(s) ~= "number" then s = 1 end
                if type(us) ~= "number" then us = 1 end
                local uw, uh = UIParent:GetSize()
                local l, b, r, t = left * s / us, bottom * s / us, (left + (w or 0)) * s / us, (bottom + (h or 0)) * s / us
                local cut = b < 0 or l < 0 or r > (uw or r) or t > (uh or t)
                D.flyouts[name] = ("left %.0f bottom %.0f right %.0f top %.0f of %.0fx%.0f%s"):format(l, b, r, t,
                    uw or 0, uh or 0, cut and "  CUT OFF" or "")
                ns.Note("%s opened: %s", name, D.flyouts[name])
            else
                D.flyouts[name] = "shown, no place known"
            end
        elseif not shown and D.seen[name] then
            D.seen[name] = nil
        end
    end
end

---------------------------------------------------------------------------
-- When
---------------------------------------------------------------------------
local function Build()
    if not GetBuildInfo then return "?" end
    local v, b = GetBuildInfo()
    return tostring(v) .. " " .. tostring(b)
end

local function AtLogin()
    D.TaintLog()
    if not (ns.db and ns.db.debug) then return end
    -- the probe is heavy: once per game build (and again when what it looks for changed)
    local probe = ns.db.probe
    if ns.RunProbe and (type(probe) ~= "table" or probe.for_ ~= Build() or probe.v ~= ns.PROBE_VERSION) then
        pcall(ns.RunProbe, true)
        if type(ns.db.probe) == "table" then ns.db.probe.for_ = Build() end
    end
    D.Collect("login")
end

---------------------------------------------------------------------------
-- Long frames: a moment the game stood still (a frame that took D.HITCH or more), kept with how much of it was
-- the HUD's own work and which of its handlers took the most. Told by /cchud slow, and kept in the reports.
-- Always on: it only reads the game's clock.
---------------------------------------------------------------------------
D.HITCH = 0.4
D.hitches = {}
local hitch = CreateFrame("Frame")
local was, wasTop, wasWhere = 0, 0, nil
hitch:SetScript("OnUpdate", function(_, dt)
    local S = ns.spent
    if not S then return end
    if type(dt) == "number" and dt >= D.HITCH then
        local top, where = S.top, S.topWhere
        if wasTop > top then top, where = wasTop, wasWhere end
        local line = ("%.1f the game stood still %.0f ms; the HUD's part %.0f ms (most: %s, %.0f ms)%s"):format(
            GetTime and GetTime() or 0, dt * 1000, S.now + was, tostring(where or "-"), top,
            ns.MapOpen() and "; the map open" or "")
        D.hitches[#D.hitches + 1] = line
        if #D.hitches > 20 then table.remove(D.hitches, 1) end
        ns.Note("%s", line)
    end
    was, wasTop, wasWhere = S.now, S.top, S.topWhere
    S.now, S.top, S.topWhere = 0, 0, nil
end)

-- What the game's own addon profiler says of the camera, the HUD and each of the HUD's modules loaded, where it has one
function D.Profiler()
    local P = C_AddOnProfiler
    if type(P) ~= "table" or type(P.GetAddOnMetric) ~= "function" then return { "the game has no addon profiler" } end
    local metrics = Enum and Enum.AddOnProfilerMetric
    local out = {}
    local addons = { "ControllerCam", "ControllerCam_HUD" }
    for _, m in ipairs(ns.ModuleList and ns.ModuleList.list or {}) do
        if m.state == "loaded" then addons[#addons + 1] = m.addon end
    end
    for _, addon in ipairs(addons) do
        local parts = {}
        for name, id in pairs(type(metrics) == "table" and metrics or {}) do
            local ok, v = pcall(P.GetAddOnMetric, addon, id)
            if ok and type(v) == "number" and not ns.IsSecret(v) then parts[#parts + 1] = ("%s %.2f"):format(name, v) end
        end
        table.sort(parts)
        out[#out + 1] = addon .. ": " .. (#parts > 0 and table.concat(parts, ", ") or "nothing told")
    end
    return out
end

function D.Slow()
    local out = {}
    for _, line in ipairs(D.hitches) do out[#out + 1] = line end
    for _, line in ipairs(ns.spent and ns.spent.calls or {}) do out[#out + 1] = "slow call " .. line end
    for _, line in ipairs(D.Profiler()) do out[#out + 1] = "profiler " .. line end
    -- where the HUD's own time went since login, handler by handler
    for _, line in ipairs(ns.SpentMost and ns.SpentMost(25) or {}) do out[#out + 1] = "time " .. line end
    return out
end

ns.RegisterCommand("slow", function()
    if #D.hitches == 0 then
        ns.Say(L["The game has not stood still since you logged in."])
    else
        ns.Say(L["Moments the game stood still, and the HUD's part in each:"])
        for i = math.max(1, #D.hitches - 7), #D.hitches do print("  " .. D.hitches[i]) end
    end
    local calls = ns.spent and ns.spent.calls or {}
    if #calls > 0 then
        ns.Say(L["The HUD's slowest moments:"])
        for i = math.max(1, #calls - 7), #calls do print("  " .. calls[i]) end
    end
    for _, line in ipairs(D.Profiler()) do print("  " .. line) end
end, "/cchud slow", "the moments the game stood still since you logged in, and how much of each was the HUD's own work")

-- /cchud classprobe: what the game keeps secret about your target's class, and which of its own ways can still
-- show a class it keeps secret (a bar's colour, a name's colour, an icon). Each is tried once, by hand: a refused
-- try counts as an addon error, so this is never run by itself. The answers are kept (ns.db.classProbe).
ns.RegisterSaved("classProbe", function(old) return type(old) == "table" and old or nil end)
function D.ClassProbe(unit)
    unit = unit or "target"
    local out = {}
    local function say(k, v) out[#out + 1] = ("%s: %s"):format(k, tostring(v)) end
    local function kind(v) return ns.IsSecret(v) and "secret" or (v == nil and "nil" or type(v)) end
    local okP, isPlayer = pcall(UnitIsPlayer, unit)
    say("UnitIsPlayer", okP and kind(isPlayer) or "error")
    local okC, _, class = pcall(UnitClass, unit)
    say("UnitClass", okC and kind(class) or "error")
    local okG, guid = pcall(UnitGUID, unit)
    say("UnitGUID", okG and kind(guid) or "error")
    local okN, name = pcall(UnitName, unit)
    say("UnitName", okN and kind(name) or "error")
    if okC and class ~= nil then
        local getColor = C_ClassColor and C_ClassColor.GetClassColor
        local color
        if getColor then
            local ok, c = pcall(getColor, class)
            say("C_ClassColor.GetClassColor", ok and kind(c) or ("refused: " .. tostring(c)))
            color = ok and c or nil
        end
        local r, g, b
        if color and color.GetRGB then
            local ok, cr, cg, cb = pcall(color.GetRGB, color)
            say("color:GetRGB", ok and kind(cr) or "refused")
            if ok then r, g, b = cr, cg, cb end
        end
        if r ~= nil then
            local bar = CreateFrame("StatusBar")
            local okB = pcall(bar.SetStatusBarColor, bar, r, g, b)
            say("StatusBar:SetStatusBarColor(class)", okB and "works" or "refused")
            local fs = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            local okF = pcall(fs.SetTextColor, fs, r, g, b)
            say("FontString:SetTextColor(class)", okF and "works" or "refused")
        end
        local atlasFn = GetClassAtlas or (C_Texture and C_Texture.GetClassAtlas)
        if atlasFn then
            local ok, atlas = pcall(atlasFn, class)
            say("GetClassAtlas", ok and kind(atlas) or "refused")
            if ok and atlas ~= nil then
                local t = UIParent:CreateTexture()
                local okA = pcall(t.SetAtlas, t, atlas)
                say("Texture:SetAtlas(class atlas)", okA and "works" or "refused")
            end
        else
            say("GetClassAtlas", "missing")
        end
    end
    if ns.db then ns.db.classProbe = { when = date and date("%Y-%m-%d %H:%M") or "?", lines = out } end
    return out
end
ns.RegisterCommand("classprobe", function()
    if not UnitExists("target") then ns.Say(L["Target something first."]); return end
    for _, line in ipairs(D.ClassProbe("target")) do print("  " .. line) end
end, "/cchud classprobe", "what the game keeps secret about your target's class, and which ways can still show it (run once, on an enemy player in a battleground)")

local events = CreateFrame("Frame")
local since = 0
events:SetScript("OnUpdate", function(_, dt)
    if not (ns.db and ns.db.debug) then return end
    since = since + dt
    if since < 0.25 then return end
    since = 0
    local ok, err = pcall(Wheels)
    if not ok then ns.Error(err) end
    if ns.BagLayout then                                     -- the combined bags' layout, as they last opened
        ok, err = pcall(ns.BagLayout.Watch, ns.BagLayout)
        if not ok then ns.Error(err) end
    end
end)
events:SetScript("OnEvent", function(_, event)
    if not (ns.db and ns.db.debug) then return end
    if event == "PLAYER_LOGIN" then
        C_Timer.After(6, function() local ok, err = pcall(AtLogin); if not ok then ns.Error(err) end end)
    elseif event == "PLAYER_LOGOUT" then
        pcall(D.Collect, "logout")                           -- the game writes the saved settings right after
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_REGEN_ENABLED" then
        -- the party's frames: where they are, a moment after the game has laid them out
        C_Timer.After(1, function() local ok, err = pcall(D.KeepParty); if not ok then ns.Error(err) end end)
    elseif event == "AUCTION_HOUSE_SHOW" then
        C_Timer.After(1.5, function()
            local AP = ns.AuctionPanel
            if not AP then return end
            local ok, rows = pcall(AP.Describe)
            if ok then for _, row in ipairs(rows) do ns.Note("auction house: %s", row) end end
        end)
    end
end)
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_LOGOUT", "AUCTION_HOUSE_SHOW", "GROUP_ROSTER_UPDATE",
                     "PLAYER_REGEN_ENABLED" }) do
    pcall(events.RegisterEvent, events, e)
end

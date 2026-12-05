-- ControllerCam HUD: the game's menus as wide as their words, where the game draws them too narrow.
-- In the Gamepad UI the game opens a menu beside what it belongs to (a quest in the quest log, a unit frame, an
-- item). When that sits in the right half of the screen, the game hangs the menu by its right edge and then
-- measures the words before they have a place: it finds them 0 wide, so its dark box is only as wide as its own
-- margin and the words run out of it, over whatever lies beneath (seen on the windowed map's quest log). Menus
-- hung by their left edge (the full-screen map's path, anything in the left half) are measured right.
--
-- The game's menu is never touched: nothing is written into it, nothing is called on it but questions. The game
-- tells addons when one of its menus shows and hides (EventRegistry "MenuProxy.OnShow" / "MenuProxy.OnHide").
-- While one is shown and its words run past its box, a frame of ours wears a copy of the menu's own box art (read
-- from the menu: its atlas, alpha and colour, and how far it reaches past the box), as wide as the words. The game
-- draws a menu's box on the menu frame itself and its entries 20 levels higher, so ours, one level above the menu,
-- lies exactly over the narrow box and under every word, highlight and the gamepad's cursor: one box, as the game
-- draws a menu that fits. A menu that fits gets nothing.

local ADDON, ns = ...

local MB = { active = false, listening = false, seen = 0, backed = 0, open = {}, backs = {}, free = {} }
ns.MenuBacks = MB

-- Should a menu's own art not be readable: the game's usual menu art, as its menu style draws it
MB.ATLAS = "common-dropdown-bg"
MB.ALPHA = 0.925
MB.REACH_X, MB.REACH_Y = 10, 3       -- how far that art reaches past a menu's box
MB.PAD = 8                           -- the game's margin to the right of a menu's words
MB.SLACK = 2                         -- words this far past the box still count as inside it
MB.EVERY = 0.05                      -- how often an open menu is looked at again (it may grow, move or scroll)
MB.DEPTH = 4

---------------------------------------------------------------------------
-- Questions to the game's frames, asked quietly: nil when the call fails or the answer is a secret
---------------------------------------------------------------------------
local function Ask(f, method, ...)
    local fn = type(f) == "table" and f[method]
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, f, ...)
    if ok then return ns.Plain(v) end
end

-- All the answers of a question, plainly (nil where any is a secret)
local function AskAll(f, method)
    local fn = type(f) == "table" and f[method]
    if type(fn) ~= "function" then return nil end
    local res = { pcall(fn, f) }
    if not res[1] then return nil end
    table.remove(res, 1)
    for i = 1, #res do if ns.IsSecret(res[i]) then return nil end end
    return res
end

local function Rect(r)
    local v = AskAll(r, "GetRect")
    if not v then return nil end
    local l, b, w, h = v[1], v[2], v[3], v[4]
    if type(l) ~= "number" or type(b) ~= "number" or type(w) ~= "number" or type(h) ~= "number" then return nil end
    return l, b, w, h
end

local function List(f, method)
    local fn = type(f) == "table" and f[method]
    if type(fn) ~= "function" then return {} end
    local ok, list = pcall(function() return { fn(f) } end)
    return ok and list or {}
end

-- Where a menu's words are: every shown line of text in its entries (a few levels down: a long menu scrolls them
-- in a box of its own), as one box; the lowest level of the frames that hold them; and the first few words, to
-- name the menu in the reports. Only words level with the menu's box count: the gamepad's hints under it
-- (A Select, B Close) hang from the menu too.
function MB.Words(menu, low, high)
    local l, b, r, t, n, level = math.huge, math.huge, -math.huge, -math.huge, 0, nil
    local names = {}
    local function Take(fs)
        if Ask(fs, "IsShown") ~= true then return end
        local text = Ask(fs, "GetText")
        if type(text) ~= "string" or text == "" then return end
        local x, y, w, h = Rect(fs)
        if not x or w <= 0 then return end
        local mid = y + h / 2
        if (low and mid < low) or (high and mid > high) then return end
        l, b, r, t, n = math.min(l, x), math.min(b, y), math.max(r, x + w), math.max(t, y + h), n + 1
        if #names < 3 then names[#names + 1] = text end
        local at = Ask(Ask(fs, "GetParent"), "GetFrameLevel")
        if type(at) == "number" then level = level and math.min(level, at) or at end
    end
    local function Look(f, depth)
        for _, region in ipairs(List(f, "GetRegions")) do
            if Ask(region, "GetObjectType") == "FontString" then Take(region) end
        end
        if depth < MB.DEPTH then
            for _, child in ipairs(List(f, "GetChildren")) do
                if Ask(child, "IsShown") == true then Look(child, depth + 1) end
            end
        end
    end
    Look(menu, 0)
    if n == 0 then return nil end
    return { l = l, b = b, r = r, t = t, n = n, names = names, level = level }
end

-- The menu's own box art: its frame's own textures that cover the whole box (its backing; not a cursor or an
-- icon), each with its look and how far it reaches past the box on every side
function MB.Art(menu, x, y, w, h)
    local list = {}
    for _, r in ipairs(List(menu, "GetRegions")) do
        if Ask(r, "GetObjectType") == "Texture" and Ask(r, "IsShown") == true then
            local l, b, rw, rh = Rect(r)
            if l and l <= x + 1 and l + rw >= x + w - 1 and b <= y + 1 and b + rh >= y + h - 1 then
                local atlas = Ask(r, "GetAtlas")
                local file = (not atlas) and (Ask(r, "GetTextureFileID") or Ask(r, "GetTexture")) or nil
                if atlas or file then
                    local layer = AskAll(r, "GetDrawLayer") or {}
                    local color = AskAll(r, "GetVertexColor") or {}
                    list[#list + 1] = {
                        atlas = atlas, file = file, alpha = Ask(r, "GetAlpha") or 1,
                        color = { color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1 },
                        layer = type(layer[1]) == "string" and layer[1] or "BACKGROUND",
                        sub = type(layer[2]) == "number" and math.max(-8, math.min(7, layer[2])) or 0,
                        left = l - x, right = (l + rw) - (x + w), top = (b + rh) - (y + h), bottom = b - y,
                    }
                end
            end
        end
    end
    return list
end

local function ArtLine(art)
    if #art == 0 then return "none read: the game's usual menu art" end
    local parts = {}
    for _, a in ipairs(art) do
        parts[#parts + 1] = ("%s (reach %.0f/%.0f/%.0f/%.0f, alpha %.2f)"):format(tostring(a.atlas or a.file),
            -a.left, a.top, a.right, -a.bottom, a.alpha)
    end
    return table.concat(parts, ", ")
end

---------------------------------------------------------------------------
-- Our frames: one per open menu (a menu and its submenus each have one), reused
---------------------------------------------------------------------------
local function NewBack()
    local f = table.remove(MB.free)
    if f then return f end
    f = CreateFrame("Frame", nil, UIParent)
    f:EnableMouse(false)                                  -- (never in the way of a click on the menu)
    f.pieces = {}
    f:Hide()
    return f
end

local function Release(menu)
    local f = MB.backs[menu]
    if not f then return end
    MB.backs[menu] = nil
    f:Hide()
    MB.free[#MB.free + 1] = f
end

-- Our frame in the menu's art: a copy of each piece read from the menu, reaching past our box as far as the
-- game's reaches past its own; else the game's usual menu art; else dark glass (k: the menu's units in ours)
local function Dress(back, art, k)
    local list = art
    if #list == 0 then
        list = { { atlas = MB.ATLAS, alpha = MB.ALPHA, color = { 1, 1, 1, 1 }, layer = "BACKGROUND", sub = 0,
                   left = -MB.REACH_X, right = MB.REACH_X, top = MB.REACH_Y, bottom = -MB.REACH_Y, usual = true } }
    end
    local look
    for i, a in ipairs(list) do
        local t = back.pieces[i]
        if not t then
            t = back:CreateTexture(nil, "BACKGROUND")
            back.pieces[i] = t
        end
        pcall(t.SetDrawLayer, t, a.layer, a.sub)
        local ok = false
        if a.atlas and t.SetAtlas then
            ok = pcall(t.SetAtlas, t, a.atlas) and (not t.GetAtlas or t:GetAtlas() ~= nil)
        elseif a.file then
            ok = pcall(t.SetTexture, t, a.file)
        end
        if ok then
            t:SetVertexColor(a.color[1], a.color[2], a.color[3], a.color[4])
            t:SetAlpha(a.alpha)
            look = look or (a.usual and "the game's usual menu art" or "a copy of the menu's own art")
        else
            local g = ns.Skin and ns.Skin.GLASS or { 0.03, 0.04, 0.07, 0.82 }
            t:SetColorTexture(g[1], g[2], g[3], 0.95)
            t:SetAlpha(1)
            look = look or "dark glass"
        end
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", back, "TOPLEFT", a.left * k, a.top * k)
        t:SetPoint("BOTTOMRIGHT", back, "BOTTOMRIGHT", a.right * k, a.bottom * k)
        t:Show()
    end
    for i = #list + 1, #back.pieces do back.pieces[i]:Hide() end
    back.look = look
end

-- One open menu, looked at: is it too narrow for its words? If so, ours over its box; if not, none
function MB.Look(menu, rec)
    if Ask(menu, "IsShown") ~= true then return false end
    local x, y, w, h = Rect(menu)
    local words = x and MB.Words(menu, y, y + h)
    if not words then Release(menu); return true end
    rec.box, rec.words = w, words.r - words.l
    rec.names = rec.names or table.concat(words.names, ", ")
    local over = words.r > x + w + MB.SLACK or words.l < x - MB.SLACK
    rec.over = over
    if not over then Release(menu); return true end
    local back = MB.backs[menu]
    if not back then
        back = NewBack()
        MB.backs[menu] = back
    end
    local parent = back:GetParent() or UIParent
    local function Scale(f)
        local s = Ask(f, "GetEffectiveScale")
        return (type(s) == "number" and s > 0) and s or 1
    end
    local k = Scale(menu) / Scale(parent)
    local art = MB.Art(menu, x, y, w, h)
    Dress(back, art, k)
    -- the layer: one above the menu, over its narrow box and under its entries; where its entries sit right on
    -- the menu (no room between), just under the menu instead
    local level = Ask(menu, "GetFrameLevel") or 2
    local above = words.level and words.level > level + 1
    back:SetFrameStrata(Ask(menu, "GetFrameStrata") or "FULLSCREEN_DIALOG")
    back:SetFrameLevel(above and level + 1 or math.max(1, level - 1))
    -- the box: the menu's own, stretched to hold its words and the game's margin after them (in the menu's units,
    -- turned into ours)
    local left, bottom = math.min(x, words.l), math.min(y, words.b)
    local right, top = math.max(x + w, words.r + MB.PAD), math.max(y + h, words.t)
    back:ClearAllPoints()
    back:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", left * k, bottom * k)
    back:SetSize((right - left) * k, (top - bottom) * k)
    back:Show()
    rec.art = ArtLine(art)
    rec.layer = above and ("over its box (level %d), under its entries (%d)"):format(level + 1, words.level)
        or ("under the menu (level %d): no room between its box and its entries"):format(math.max(1, level - 1))
    if not rec.backed then
        rec.backed = true
        MB.backed = MB.backed + 1
        ns.Note("menus: the game's menu %q (by %s, hung by its %s) is %.0f wide, its words %.0f: %s, %.0f wide, %s; its art: %s",
            rec.names, rec.owner, rec.point, w, words.r - words.l, back.look, right - left, rec.layer, rec.art)
    end
    return true
end

---------------------------------------------------------------------------
-- Running: looked at while a menu is open, idle otherwise
---------------------------------------------------------------------------
local driver = CreateFrame("Frame")
local since = 0
local function Tick(_, dt)
    since = since + (dt or 0)
    if since < MB.EVERY then return end
    since = 0
    local any = false
    for menu, rec in pairs(MB.open) do
        if MB.active and MB.Look(menu, rec) then
            any = true
        else
            MB.open[menu] = nil
            Release(menu)
        end
    end
    if not any then driver:SetScript("OnUpdate", nil) end
end
Tick = ns.Protect(Tick)

-- The game says a menu of its own showed: noted, looked at from our own frame (nothing of ours runs inside the
-- game's showing of it; the game calls these through its secure caller besides)
local function Shown(a, b)
    local menu = (a ~= MB and type(a) == "table") and a or b
    if not MB.active or type(menu) ~= "table" then return end
    MB.seen = MB.seen + 1
    local owner = Ask(menu, "GetOwnerRegion")
    local point = Ask(menu, "GetPoint", 1)
    MB.open[menu] = { owner = tostring(owner and (Ask(owner, "GetName") or Ask(owner, "GetDebugName")) or "nothing named"),
                      point = tostring(point or "?") }
    MB.last = MB.open[menu]
    since = MB.EVERY
    driver:SetScript("OnUpdate", Tick)
end

local function Hidden(a, b)
    local menu = (a ~= MB and type(a) == "table") and a or b
    if type(menu) ~= "table" then return end
    MB.open[menu] = nil
    Release(menu)
end

function MB.Listen()
    if MB.listening then return MB.listening end
    local reg = rawget(_G, "EventRegistry")
    if type(reg) ~= "table" or type(reg.RegisterCallback) ~= "function" then return false end
    local a = pcall(reg.RegisterCallback, reg, "MenuProxy.OnShow", ns.Protect(Shown), MB)
    local b = pcall(reg.RegisterCallback, reg, "MenuProxy.OnHide", ns.Protect(Hidden), MB)
    MB.listening = (a and b) and true or false
    return MB.listening
end

function MB:Apply(run)
    self.active = run and true or false
    if self.active then
        self.Listen()
    else
        for menu in pairs(self.open) do Release(menu) end
        self.open = {}
        driver:SetScript("OnUpdate", nil)
    end
end

-- For the debug report: whether we hear the game's menus, what was seen and done, and the last one
function MB.Describe()
    local open, backed = 0, 0
    for _ in pairs(MB.open) do open = open + 1 end
    for _ in pairs(MB.backs) do backed = backed + 1 end
    local out = { ("on %s, the game's menus heard %s; since reload: %d shown, %d too narrow for their words (widened with a frame of ours); open now %d, widened now %d")
        :format(tostring(MB.active), MB.listening and "yes" or "no (this client does not tell)", MB.seen, MB.backed, open, backed) }
    local r = MB.last
    if r then
        out[#out + 1] = ("last: %q by %s, hung by its %s; its box %s wide, its words %s: %s"):format(
            tostring(r.names or "(no words read)"), r.owner, r.point,
            r.box and ("%.0f"):format(r.box) or "?", r.words and ("%.0f"):format(r.words) or "?",
            r.over == nil and "not looked at" or (r.over and "too narrow: widened with a frame of ours" or "fits: left as the game drew it"))
        if r.over then
            out[#out + 1] = ("  ours %s; its art: %s"):format(tostring(r.layer), tostring(r.art))
        end
    end
    return out
end

ns.RegisterModule("menubacks", MB)

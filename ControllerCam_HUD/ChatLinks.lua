-- ControllerCam HUD: web addresses in chat, clickable and ready to copy.
--   * A web address someone writes in chat (https://..., www.example.com, or a bare one like discord.gg/abc)
--     becomes a link in the chat line, in a link's colour. Every channel, whispers and Battle.net ones too.
--   * Clicking it opens a small box of ours with the address in a text field, already selected: Ctrl+C copies
--     it, and Escape, Enter, B or the Close button closes the box. The game cannot open a web browser for an
--     addon, so copying it out is the way.
-- Uses the game's message filters for addons and the game's own kind of link for addons ("addon:..."), whose
-- click the game hands to addons (EventRegistry "SetItemRef"). The game's own links (items, players, quests,
-- channels) are never changed: only the plain text between them is looked at, and only our own links are
-- answered when clicked.

local ADDON, ns = ...
local L, C = ns.L, ns.colors

local CL = { on = false, found = 0, opened = 0 }
ns.ChatLinks = CL

ns.RegisterSetting({
    key = "chatLinks", kind = "boolean", default = true, command = "chatlinks", section = "Quests, chat and map",
    label = "Clickable web links",
    tip = "web addresses in chat become links: click one to see it in a small box, ready to copy (Ctrl+C). This changes the game's chat lines, so if you get warnings about addon errors in a battleground or instance, turn it off",
})

CL.PREFIX = "addon:" .. ADDON .. ":url:"       -- what a link of ours carries, before the address
CL.COLOR = "71d5ff"                            -- the light blue of the game's own links
CL.LONGEST = 250                               -- (a chat message is never longer)

-- The chat a player writes in: every kind with someone's own words
CL.EVENTS = { "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
              "CHAT_MSG_EMOTE", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
              "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING", "CHAT_MSG_INSTANCE_CHAT",
              "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM",
              "CHAT_MSG_BN_INLINE_TOAST_BROADCAST", "CHAT_MSG_COMMUNITIES_CHANNEL", "CHAT_MSG_AFK", "CHAT_MSG_DND" }

-- The endings a bare address (no https://, no www.) may have: the usual ones, so "e.g." or "lvl.60" stay words
CL.TLDS = {}
for tld in ([[com net org gg io tv me co uk de fr ru eu es it nl pl br kr cn tw jp be ch at se no fi dk cz pt
              info xyz app dev ly gl cc us ca au nz link site online gov edu]]):gmatch("%a+") do
    CL.TLDS[tld] = true
end
-- ... and the ones that are also words ("ok.no", "do.it"): bare, only with a path after them ("bit.ly/..." style)
CL.WORDLIKE = { no = true, it = true, me = true, at = true, be = true, us = true, co = true }

---------------------------------------------------------------------------
-- Finding them
---------------------------------------------------------------------------
-- Where an escape code that starts at i ("|c...", "|H...|h...|h", "|T...|t") ends: everything up to there is the
-- game's, left as it is. A link is kept whole, its shown text too.
local CLOSE = { T = "|t", A = "|a", K = "|k" }
local function EscapeEnd(s, i)
    local kind = s:sub(i + 1, i + 1)
    if kind == "H" then
        local data = s:find("|h", i + 2, true)
        local shown = data and s:find("|h", data + 2, true)
        return shown and shown + 1 or #s
    elseif CLOSE[kind] then
        local stop = s:find(CLOSE[kind], i + 2, true)
        return stop and stop + 1 or #s
    elseif kind == "c" then
        if s:sub(i + 2, i + 2) == "n" then                     -- a named colour: "|cnIQ4:"
            return s:find(":", i + 3, true) or #s
        end
        return math.min(i + 9, #s)                            -- "|cffrrggbb"
    end
    return math.min(i + 1, #s)                                -- "|r", "||", "|n" and the rest
end

-- Is this the start of a web address? host: the part before any / : ? #
local function Host(s) return s:match("^([^/:%?#]+)") or "" end

local function WellFormed(host)
    return host:find("^[%w][%w%-]*%.[%w%-%.]*%w$") ~= nil and not host:find("..", 1, true)
end

-- The web address in a word: what comes before it, the address, and what comes after it (nil when none)
function CL.Find(word)
    if type(word) ~= "string" or #word < 4 then return nil end
    local lower = word:lower()
    local start = lower:find("https?://")
    local www = lower:find("www%.")
    if www and (not start or www < start) then start = www end
    local bare = false
    if not start then
        local lead = word:match("^[%(%[{<\"']*")
        start, bare = #lead + 1, true
    end
    local url = word:sub(start):match("^[\33-\126]*")         -- (up to any letter beyond plain ASCII: "，" ends it)
    -- the punctuation of the sentence around it is not the address's
    while #url > 0 do
        local last = url:sub(-1)
        local strip = last:find("[%.,;:!%?'\"}>]")
            or (last == ")" and select(2, url:gsub("%(", "")) < select(2, url:gsub("%)", "")))
            or (last == "]" and select(2, url:gsub("%[", "")) < select(2, url:gsub("%]", "")))
        if not strip then break end
        url = url:sub(1, -2)
    end
    if #url < 4 or #url > CL.LONGEST then return nil end
    local l = url:lower()
    if l:find("^https?://") then
        if not WellFormed(Host(url:gsub("^%a+://", ""):gsub("^[^@/]*@", ""))) then return nil end
    elseif l:find("^www%.") then
        if not WellFormed(Host(url)) then return nil end
    elseif bare then
        if word:find("@", 1, true) then return nil end        -- an e-mail address, not a web page
        local host = Host(url)
        if not WellFormed(host) then return nil end
        local rest = url:sub(#host + 1)
        if rest ~= "" and not rest:find("^[/:%?#]") then return nil end
        if rest:find("^:") and not rest:find("^:%d+") then return nil end   -- (a port, never "time:12.30")
        local tld = host:match("%.(%a+)$")
        tld = tld and tld:lower()
        if not (tld and CL.TLDS[tld]) then return nil end
        if CL.WORDLIKE[tld] and not rest:find("^/.") then return nil end
    else
        return nil
    end
    return word:sub(1, start - 1), url, word:sub(start + #url)
end

-- A link of ours for an address
function CL.Link(url)
    return ("|cff%s|H%s%s|h%s|h|r"):format(CL.COLOR, CL.PREFIX, url, url)
end

local function Plain(text)
    return (text:gsub("%S+", function(word)
        local before, url, after = CL.Find(word)
        if not url then return nil end
        CL.found = CL.found + 1
        return before .. CL.Link(url) .. after
    end))
end

-- A chat message with its web addresses made links. The game's escape codes (links, colours, icons) are kept as
-- they are, so a link already there (ours or anyone's) is never touched again.
function CL.Linkify(msg)
    if type(msg) ~= "string" or ns.IsSecret(msg) or msg == "" then return msg end
    local out, pos, n = {}, 1, #msg
    while pos <= n do
        local bar = msg:find("|", pos, true)
        local stop = (bar or n + 1) - 1
        if stop >= pos then out[#out + 1] = Plain(msg:sub(pos, stop)) end
        if not bar then break end
        local last = EscapeEnd(msg, bar)
        out[#out + 1] = msg:sub(bar, last)
        pos = last + 1
    end
    return table.concat(out)
end

-- The game's filter call: false and the message's arguments, with the message changed; the rest untouched
local function Filter(_, _, msg, ...)
    if not CL.on or type(msg) ~= "string" or ns.IsSecret(msg) then return false end
    if not msg:find(".", 1, true) then return false end      -- (no address without a dot: most lines end here)
    local ok, linked = pcall(CL.Linkify, msg)
    if not ok then ns.Error(linked); return false end
    if linked == msg then return false end
    return false, linked, ...
end

---------------------------------------------------------------------------
-- The box to copy from
---------------------------------------------------------------------------
local frame

local function Edge(f, side)
    local t = f:CreateTexture(nil, "BORDER")
    t:SetPoint(side .. "LEFT", f, side .. "LEFT")
    t:SetPoint(side .. "RIGHT", f, side .. "RIGHT")
    t:SetHeight(1)
    t:SetColorTexture(0.55, 0.62, 0.75, 0.6)
end

-- The words on the Close button: the key that closes it in front (B with a controller, Escape without)
local function CloseText()
    local key = ns.KeyText and ns.KeyText("PAD2") or "Esc"
    if type(key) ~= "string" or key == "" then return L["Close"] end
    return ("%s  %s"):format(key, L["Close"])
end

local function Build()
    local f = CreateFrame("Frame", "ControllerCamHUD_LinkCopy", UIParent)
    f:SetSize(480, 150)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 140)
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    f.back = f:CreateTexture(nil, "BACKGROUND")
    f.back:SetAllPoints(f)
    f.back:SetColorTexture(0.03, 0.04, 0.07, 0.94)
    Edge(f, "TOP")
    Edge(f, "BOTTOM")
    f.title = ns.FontString(f, 12, "LEFT")
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -14)
    f.title:SetText(L["Web link"])
    f.note = ns.FontString(f, 9, "LEFT")
    f.note:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -4)
    f.note:SetPoint("RIGHT", f, "RIGHT", -16, 0)
    f.note:SetTextColor(unpack(C.muted))
    f.note:SetText(L["Someone in chat wrote this: open it only if you trust them."])

    local box = CreateFrame("EditBox", "ControllerCamHUD_LinkCopyBox", f)
    box:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -56)
    box:SetPoint("TOPRIGHT", f, "TOPRIGHT", -16, -56)
    box:SetHeight(28)
    box:SetAutoFocus(false)
    box:SetMaxLetters(0)
    if ChatFontNormal then box:SetFontObject(ChatFontNormal) end
    box:SetTextInsets(8, 8, 0, 0)
    box.back = box:CreateTexture(nil, "BACKGROUND")
    box.back:SetAllPoints(box)
    box.back:SetColorTexture(0.11, 0.13, 0.19, 1)
    -- Only to copy from: typing puts the address back, and every way in selects all of it again
    box:SetScript("OnTextChanged", ns.Protect(function(self, byUser)
        if byUser and self:GetText() ~= CL.url then
            self:SetText(CL.url or "")
            self:HighlightText()
        end
    end))
    box:SetScript("OnEditFocusGained", ns.Protect(function(self) self:HighlightText() end))
    box:SetScript("OnMouseUp", ns.Protect(function(self) self:HighlightText() end))
    box:SetScript("OnEscapePressed", ns.Protect(function() CL.Close() end))
    box:SetScript("OnEnterPressed", ns.Protect(function() CL.Close() end))
    f.box = box

    f.hint = ns.FontString(f, 10, "LEFT")
    f.hint:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -8)
    f.hint:SetPoint("RIGHT", f, "RIGHT", -150, 0)
    f.hint:SetText(L["Ctrl+C copies it. Paste it into your web browser."])

    local close = CreateFrame("Button", nil, f)
    close:SetSize(130, 26)
    close:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 12)
    close.back = close:CreateTexture(nil, "BACKGROUND")
    close.back:SetAllPoints(close)
    close.back:SetColorTexture(0.16, 0.2, 0.3, 0.9)
    close.text = ns.FontString(close, 11, "CENTER")
    close.text:SetPoint("CENTER", close, "CENTER", 0, 0)
    close:SetScript("OnClick", ns.Protect(function() CL.Close() end))
    f.close = close

    f:Hide()
    -- B or Escape closes it: keys of its own while it is open (Core.lua); a fight takes them back, and the box
    -- with them
    CL.keys = ns.PadKeys("LinkCopy", { "PAD2", "ESCAPE" }, function() CL.Close() end, function() CL.Close() end)
    f:SetScript("OnHide", ns.Protect(function()
        CL.keys:Set(false)
        f.box:ClearFocus()
    end))
    frame = f
    CL.frame = f
end

-- Opens the box with an address, selected for Ctrl+C
function CL.Open(url)
    if type(url) ~= "string" or ns.IsSecret(url) or url == "" then return false end
    if not frame then Build() end
    CL.url = url
    CL.opened = CL.opened + 1
    frame.close.text:SetText(CloseText())
    frame.box:SetText(url)
    frame:Show()
    frame.box:SetFocus()
    frame.box:HighlightText()
    CL.keys:Set(true)
    return true
end

function CL.Close()
    if not frame then return end
    if frame:IsShown() then frame:Hide() end
    CL.keys:Set(false)                               -- (B and Escape are the game's again at once)
end

-- A click on a link: ours opens the box; any other is the game's alone and left be. One click may be heard both
-- ways (below): the same link again within CL.SAME seconds is that click, and opens nothing more.
CL.SAME = 0.1
CL.heard = { registry = 0, hook = 0, repeats = 0 }
function CL.OnLink(link, way)
    if type(link) ~= "string" or ns.IsSecret(link) then return false end
    if link:sub(1, #CL.PREFIX) ~= CL.PREFIX then return false end
    local now = GetTime()
    if CL.lastLink == link and CL.lastAt and now - CL.lastAt < CL.SAME then
        CL.heard.repeats = CL.heard.repeats + 1
        return false
    end
    CL.lastLink, CL.lastAt = link, now
    if way then
        CL.heard[way] = (CL.heard[way] or 0) + 1
        CL.lastWay = way
    end
    return CL.Open(link:sub(#CL.PREFIX + 1))
end

-- Clicks on links, heard both ways: the game's own call for addon links (EventRegistry "SetItemRef"), and after
-- the game's SetItemRef has run (in case this client never makes that call for addon links)
CL.ways = {}
local function Listen()
    if CL.listening then return end
    CL.listening = true
    if type(EventRegistry) == "table" and type(EventRegistry.RegisterCallback) == "function" then
        CL.ways.registry = pcall(EventRegistry.RegisterCallback, EventRegistry, "SetItemRef",
            ns.Protect(function(_, link) CL.OnLink(link, "registry") end), CL) and true or nil
    end
    if type(SetItemRef) == "function" and hooksecurefunc then
        CL.ways.hook = pcall(hooksecurefunc, "SetItemRef", ns.Protect(function(link) CL.OnLink(link, "hook") end))
            and true or nil
    end
end

---------------------------------------------------------------------------
-- On and off
---------------------------------------------------------------------------
local filtering = false
function CL:Apply(run)
    local want = (run and ns.db.chatLinks) and true or false
    if want then
        Listen()
        local add = ChatFrame_AddMessageEventFilter or (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter)
        if not filtering and add then
            filtering = true                         -- added once: the filter checks whether we are on
            for _, e in ipairs(CL.EVENTS) do pcall(add, e, Filter) end
        end
    end
    self.on = want
end

function CL.Describe()
    local ways = {}
    for _, way in ipairs({ "registry", "hook" }) do if CL.ways[way] then ways[#ways + 1] = way end end
    return ("on %s, listening by %s, addresses linked %d, box opened %d, clicks by registry %d, by hook %d (last %s), the same click heard twice %d"):format(
        tostring(CL.on), #ways > 0 and table.concat(ways, " and ") or "nothing", CL.found, CL.opened,
        CL.heard.registry, CL.heard.hook, tostring(CL.lastWay or "none"), CL.heard.repeats)
end

ns.RegisterModule("chatLinks", CL)

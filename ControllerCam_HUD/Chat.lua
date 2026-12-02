-- ControllerCam HUD: chat that is easier to read and quieter.
--   * Channel change notices ("Changed Channel: [1. General - Durotar]", a line for each channel as you travel):
--     gathered into one short line, hidden, or the game's own.
--   * Text you can read from the couch: the chat windows' text in points (20 to begin with, 0 the game's own).
--     Only the font the windows' text follows is set, while the HUD runs; the game's own chat setting is left as
--     it is and is what you get back when this is off.
--   * Spam: gold sellers and adverts with a web address are hidden, and so is the same message repeated by
--     the same player within a couple of minutes. Your group, guild and friends are never filtered.
--     /cchud spam lists what was hidden lately, so nothing disappears without a trace.
--   * Chat ads (guild recruitment; selling, buying and services): all shown, each shown the first time and not
--     again this login, or all hidden before they reach the chat. Counted in /cchud spam.
--   * The HUD's own short lines (CH.Line): "[Q] Bloody Bone Necklaces: 4/25", "[F] Booty Bay: about 2:10", a
--     short tag in front. Printed like any addon's line.
-- Uses the game's message filters for addons; the chat itself is the game's. No function of ours goes into a chat
-- window and none of its own is called (its AddMessage, SetFont, SetFading are the game's code, and run by us they
-- run in our name: in a battleground the game then fails every frame, docs/DESIGN.md). So a player's class icon
-- and level, short channel tags and short names, which could only be done by rewriting each line on its way into
-- the window, are gone.

local ADDON, ns = ...
local L = ns.L

local CHOICE_WORDS = { L["Hidden"], L["Game's own"], L["One line"], L["Show all"], L["Show once"], L["Hide all"] }

local CH = { active = false, hidden = 0, recent = {}, said = {} }
ns.Chat = CH

ns.RegisterSetting({
    key = "chatNotices", kind = "number", default = 2, min = 1, max = 3, command = "chatnotices",
    section = "Quests, chat and map", choices = { "Game's own", "One line", "Hidden" },
    label = "Channel change notices",
    tip = "the Changed, Joined and Left Channel lines the game writes as you travel: the game's own, gathered into one line (click a channel in it to talk there) or hidden. Warnings about a channel, such as a wrong password or a ban, always show",
})
ns.RegisterSetting({
    key = "chatSize", kind = "number", default = 20, min = 0, max = 28, command = "chatsize",
    section = "Quests, chat and map", label = "Chat text size",
    tip = "the size of the text in the chat windows, in points: 20 suits a TV across the room (22 works too with names shortened), 0 keeps the game's own size (the game's own setting is left as it is)",
})
ns.RegisterSetting({
    key = "chatSpam", kind = "boolean", default = true, command = "chatspam", section = "Quests, chat and map",
    label = "Hide gold sellers and repeated adverts",
    tip = "messages selling gold or services with a web address, and the same message repeated by one player, are hidden (never from your group, guild or friends)",
})
ns.RegisterSetting({
    key = "chatAds", kind = "number", default = 2, min = 1, max = 3, command = "chatads",
    section = "Quests, chat and map", choices = { "Show all", "Show once", "Hide all" },
    label = "Chat ads",
    tip = "guild recruitment and selling, buying and service ads in public channels. Show all leaves them be. Show once lets each through the first time, then hides it until you log in anew or reload; an ad nearly word for word counts as the same one. Hide all stops them before they reach the chat. Looking for a group is not an ad, and your group, guild and friends are never hidden",
})

local REPEAT = 120              -- seconds within which the same message from the same player is a repeat
local EVENTS = { "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_EMOTE",
                 "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID",
                 "CHAT_MSG_RAID_LEADER", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER" }
local PUBLIC = { CHAT_MSG_CHANNEL = true, CHAT_MSG_SAY = true, CHAT_MSG_YELL = true, CHAT_MSG_WHISPER = true,
                 CHAT_MSG_EMOTE = true }          -- where spam comes from

-- A name without its realm
local function Short(name)
    return (type(name) == "string" and not ns.IsSecret(name)) and name:match("^([^-]+)") or nil
end


---------------------------------------------------------------------------
-- Spam
---------------------------------------------------------------------------
local SELLING = { "gold", "wts", "cheap", "deliver", "price", "discount", "usd", "eur", "boost", "carry",
                  "powerlevel", "account", "coupon", "%$", "€" }
local ADDRESS = { "www", "%.com", "%.net", "%.org", "%.cc", "%.xyz", "%.ru", "c0m", "dotcom", "http" }

-- the message without colours, links' brackets, spaces and the usual disguises, in lower case
local function Squash(msg)
    local s = msg:lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|h", "")
    s = s:gsub("%s*[%(%[]?%s*dot%s*[%)%]]?%s*", "."):gsub("[%s%*_%-~|]", "")
    return s
end
CH.Squash = Squash

function CH.IsAdvert(msg)
    local s = Squash(msg)
    local address = false
    for _, p in ipairs(ADDRESS) do if s:find(p) then address = true; break end end
    if not address then return false end
    for _, p in ipairs(SELLING) do if s:find(p) then return true end end
    return false
end

-- Someone you know: never filtered
local function Known(author, guid)
    local name = author and author:match("^([^-]+)")
    if not name then return false end
    local me = UnitName("player")
    if not ns.IsSecret(me) and name == me then return true end
    local ok, inGroup = pcall(function() return UnitInParty(name) or UnitInRaid(name) end)
    if ok and inGroup then return true end
    if guid and C_FriendList and C_FriendList.IsFriend then
        local okF, friend = pcall(C_FriendList.IsFriend, guid)
        if okF and friend then return true end
    end
    if C_GuildInfo and C_GuildInfo.MemberExistsByName then
        local okG, guild = pcall(C_GuildInfo.MemberExistsByName, name)
        if okG and guild then return true end
    end
    return false
end

local function Hide(author, msg, why)
    CH.hidden = CH.hidden + 1
    table.insert(CH.recent, 1, { author = author, text = msg, why = why })
    if #CH.recent > 10 then table.remove(CH.recent) end
end

---------------------------------------------------------------------------
-- Chat ads (guild recruitment; selling, buying and services): each shown once, or never
---------------------------------------------------------------------------
CH.ADS_KEPT = 300               -- ads remembered this session, the oldest forgotten first
CH.recruitHidden = 0
local RECRUIT_EVENTS = { CHAT_MSG_CHANNEL = true, CHAT_MSG_SAY = true, CHAT_MSG_YELL = true }
-- Words that say "recruiting" by themselves, a guild, and what a guild that recruits asks for (a few languages)
local RECRUITING = { "recruit", "recrut", "rekrut", "reclut", "набор", "招募", "招人", "모집" }
local GUILD = { "guild", "gilde", "hermandad", "gilda", "гильди", "公会", "公會", "길드", "<[^>]+>" }
local ASKING = { "member", "join", "inv", "apply", "raiders", "all levels", "/w", "whisper", "social", "new players",
                 "mitglied", "membre", "miembro", "membri", "membro", "игрок", "成员", "成員", "길드원" }

-- The message in lower case, without colours and links' codes, its spaces run together
local function Words(msg)
    local s = msg:lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H[^|]*|h", ""):gsub("|h", "")
    return (s:gsub("%s+", " "))
end

local function AnyOf(s, list)
    for _, p in ipairs(list) do if s:find(p) then return true end end
    return false
end

function CH.IsRecruit(msg)
    local s = Words(msg)
    if AnyOf(s, RECRUITING) then return true end
    return AnyOf(s, GUILD) and AnyOf(s, ASKING)
end

-- The words of a message as a set (letters only: numbers, symbols and spacing do not make it new)
local function WordSet(msg)
    local set, n = {}, 0
    for w in Words(msg):gmatch("[^%s%p%d]+") do
        if not set[w] then set[w], n = true, n + 1 end
    end
    return set, n
end

-- Nearly the same: most of their words shared (or the very same words, for a short one)
local function Alike(a, an, b, bn)
    local both = 0
    for w in pairs(a) do if b[w] then both = both + 1 end end
    local either = an + bn - both
    if either == 0 then return true end
    if an < 4 or bn < 4 then return both == either end
    return both / either >= 0.75
end
CH.Alike = function(x, y)
    local a, an = WordSet(x)
    local b, bn = WordSet(y)
    return Alike(a, an, b, bn)
end

-- Words that say "I am selling, buying or offering a service" (looking for a group is not an ad)
local TRADING = { "%f[%a]wt[sbt]%f[%A]", "%f[%a]lfw%f[%A]", "%f[%a]selling%f[%A]", "%f[%a]buying%f[%A]",
                  "%f[%a]boosting%f[%A]", "your mats", "%f[%a]verkaufe%f[%A]", "%f[%a]vendo%f[%A]",
                  "%f[%a]compro%f[%A]", "%f[%a]vends%f[%A]", "продам", "куплю", "出售", "收购", "收購", "팝니다",
                  "삽니다" }

-- "recruit", "trade", or nil when the message is no ad
function CH.AdKind(msg)
    if CH.IsRecruit(msg) then return "recruit" end
    return AnyOf(Words(msg), TRADING) and "trade" or nil
end

CH.recruiters, CH.ads = {}, {}
-- Has this ad been said already this session? It counts as said now. A guild's recruiter is one ad however they
-- word it; a trader's other wares are another ad. The same words from anyone are the same ad.
local function SeenAd(author, msg, kind)
    local name = Short(author) or ""
    local recruit = kind == "recruit"
    local again = (recruit and CH.recruiters[name]) or false
    local set, n = WordSet(msg)
    local text = Squash(msg)
    local known = false
    for i = #CH.ads, 1, -1 do
        local ad = CH.ads[i]
        if ad.kind == kind and (ad.text == text or ((recruit or ad.name == name) and Alike(set, n, ad.set, ad.n))) then
            known = true
            break
        end
    end
    if recruit then CH.recruiters[name] = true end
    if not (again or known) then
        table.insert(CH.ads, { set = set, n = n, text = text, name = name, kind = kind })
        if #CH.ads > CH.ADS_KEPT then table.remove(CH.ads, 1) end
    end
    return again or known
end

-- A message is shown in every chat window that has its channel: decide once per message (by its line id)
local decided = {}
local function Spam(event, msg, author, guid, lineID)
    if lineID and decided[lineID] ~= nil then return decided[lineID] end
    local verdict = false
    if PUBLIC[event] and not Known(author, guid) then
        if ns.db.chatSpam and CH.IsAdvert(msg) then
            verdict = true
            Hide(author, msg, "advert")
        elseif ns.db.chatAds ~= 1 and RECRUIT_EVENTS[event] and CH.AdKind(msg) then
            local kind = CH.AdKind(msg)
            local again = SeenAd(author, msg, kind)
            if again or ns.db.chatAds == 3 then
                verdict = true
                if again and kind == "recruit" then CH.recruitHidden = CH.recruitHidden + 1 end
                Hide(author, msg, kind)
            end
        elseif ns.db.chatSpam then
            local key = (author or "") .. "\1" .. Squash(msg)
            local now = GetTime()
            local last = CH.said[key]
            CH.said[key] = now
            if last and now - last < REPEAT then
                verdict = true
                Hide(author, msg, "repeat")
            end
        end
    end
    if lineID then decided[lineID] = verdict end
    return verdict
end

-- A numbered channel's short name, for the notices' one line: its number and a letter or two ("[1.G]").
-- The public channels whose letters are not simply their first
CH.CHANNELS = { LocalDefense = "D", WorldDefense = "WD", LookingForGroup = "LFG", GuildRecruitment = "GR" }

-- "1. General - Durotar" -> "1.G"; nil when it is not a numbered channel
function CH.Numbered(name)
    local number, rest = name:match("^(%d+)%.%s*(.*)$")
    if not number then return nil end
    local called = rest:match("^(.-)%s+%-%s") or rest             -- (without the zone or city after the dash)
    local letters = CH.CHANNELS[called]
    if not letters then                                           -- its first letter, whole in any language
        letters = called:match("^[%z\1-\127\194-\244][\128-\191]*") or ""
        if letters:find("^%l$") then letters = letters:upper() end   -- (only a plain letter: others stay as they are)
    end
    return letters == "" and number or (number .. "." .. letters)
end

-- The chat windows' text, bigger. A window's text follows a font (the game gives each window one, sized by its
-- own Font Size setting): that font is sized, never the window, whose own SetFont is the game's code. What each
-- font had is remembered (and noticed again when the game sets it anew), so "off" gives back exactly that.
local sized = {}                                   -- font -> { own = size, set = size, file = its own typeface }
function CH.Fonts()
    local list, seenFont = {}, {}
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        local frame = rawget(_G, "ChatFrame" .. i)
        if type(frame) == "table" and type(frame.GetFontObject) == "function" then
            local ok, font = pcall(frame.GetFontObject, frame)
            if ok and type(font) == "table" and type(font.GetFont) == "function" and type(font.SetFont) == "function"
                and not seenFont[font] then
                seenFont[font] = true
                list[#list + 1] = font
            end
        end
    end
    return list
end

local function Size(on)
    local points = on and tonumber(ns.db.chatSize) or 0             -- 0: the game's own size
    for _, font in ipairs(CH.Fonts()) do
        local ok, file, size, flags = pcall(font.GetFont, font)
        if ok and type(file) == "string" and type(size) == "number" and not ns.IsSecret(size) then
            local rec = sized[font]
            local own = (rec and math.abs(size - rec.set) < 0.5) and rec.own or size   -- (else the game set it anew)
            local ownFile = (rec and rec.file) or file                                 -- the window's own typeface
            local want = points > 0 and math.max(8, math.floor(points + 0.5)) or own
            local useFile = (on and ns.ChosenFont()) or ownFile                        -- (your font, if you chose one)
            if math.abs(want - size) >= 0.5 or useFile ~= file then pcall(font.SetFont, font, useFile, want, flags) end
            sized[font] = (want ~= own or useFile ~= ownFile) and { own = own, set = want, file = ownFile } or nil
        end
    end
end
CH.sized = sized

-- The tables of what was decided and said stay small
local function Trim()
    local n = 0
    for _ in pairs(decided) do n = n + 1 end
    if n > 400 then decided = {} end
    local now = GetTime()
    for key, at in pairs(CH.said) do
        if now - at > REPEAT then CH.said[key] = nil end
    end
end

-- The game's filter call: true hides the message; false, then the message's arguments, changes it. Every
-- argument after the message is passed on untouched.
local filtered = 0
local function Filter(_, event, msg, author, ...)
    if not CH.active or type(msg) ~= "string" or ns.IsSecret(msg) or ns.IsSecret(author) then return false end
    local guid, lineID = select(10, ...), select(9, ...)
    if ns.IsSecret(guid) then guid = nil end
    if ns.IsSecret(lineID) then lineID = nil end
    if ns.db.chatSpam or ns.db.chatAds ~= 1 then
        local ok, spam = pcall(Spam, event, msg, author, guid, lineID)
        if not ok then ns.Error(spam) elseif spam then return true end
    end
    filtered = filtered + 1
    if filtered % 200 == 0 then Trim() end
    return false
end

---------------------------------------------------------------------------
-- Channel change notices: one short line for the lot, or none
---------------------------------------------------------------------------
CH.NOTICE_WAIT = 1               -- seconds the notices of one move are gathered for
-- Only the comings and goings: a warning (a wrong password, a ban, not so fast) is always the game's to show
local NOTICES = { YOU_CHANGED = "joined", YOU_JOINED = "joined", YOU_LEFT = "left", SUSPENDED = "left" }
local moved, waiting = {}, false          -- channel number -> { how, tag }: the latest word on each

local function SayMoves()
    waiting = false
    local numbers = {}
    for number in pairs(moved) do numbers[#numbers + 1] = number end
    table.sort(numbers)
    local joined, left = {}, {}
    for _, number in ipairs(numbers) do
        local m = moved[number]
        if m.how == "joined" then          -- click it to talk there (no brackets)
            joined[#joined + 1] = ("|Hchannel:channel:%d|h%s|h"):format(number, m.tag)
        else
            left[#left + 1] = m.tag
        end
    end
    moved = {}
    local parts = {}
    if #joined > 0 then parts[#parts + 1] = table.concat(joined, "  ") end
    if #left > 0 then parts[#parts + 1] = L["left %s"]:format(table.concat(left, "  ")) end
    CH.Line("channel", table.concat(parts, ",  "))
end

-- The game's filter call for a notice about a channel: msg is its kind; after the author come the language, the
-- channel's full name and, four on, its number. The same notice reaches every window that has the channel.
local function NoticeFilter(_, _, msg, _, ...)
    local style = ns.db.chatNotices
    if not CH.active or style == 1 or type(msg) ~= "string" or ns.IsSecret(msg) or not NOTICES[msg] then return false end
    local name, number = select(2, ...), select(6, ...)
    if ns.IsSecret(name) or ns.IsSecret(number) or type(name) ~= "string" then return false end
    local ok, tag = pcall(CH.Numbered, name)
    if not ok or not tag then return false end                  -- not a numbered channel: the game's own line
    if style == 2 then
        number = tonumber(tag:match("^%d+")) or tonumber(number)
        if not (number and C_Timer and C_Timer.After) then return false end
        moved[number] = { how = NOTICES[msg], tag = tag }
        if not waiting then
            waiting = true
            C_Timer.After(CH.NOTICE_WAIT, ns.Protect(SayMoves))
        end
    end
    return true
end

ns.RegisterCommand("spam", function()
    ns.Say(L["%d messages hidden as spam since you logged in."]:format(CH.hidden))
    if CH.recruitHidden > 0 or ns.db.chatAds ~= 1 then
        ns.Say(L["%d of them were repeated guild recruitment."]:format(CH.recruitHidden))
    end
    for _, r in ipairs(CH.recent) do
        print(("  [%s] %s: %s"):format(r.why, tostring(r.author), tostring(r.text):sub(1, 80)))
    end
end, "/cchud spam", "list the chat messages hidden as spam lately")

---------------------------------------------------------------------------
-- Listening
---------------------------------------------------------------------------
local seen = CreateFrame("Frame")
seen:SetScript("OnEvent", ns.Protect(function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then Trim()
    else Size(CH.sizing) end                         -- the game set its windows anew
end))
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "UPDATE_CHAT_WINDOWS", "UPDATE_FLOATING_CHAT_WINDOWS" }) do
    pcall(seen.RegisterEvent, seen, e)
end

local filtering = false
function CH:Apply(run)
    CH.sizing = run and true or false
    CH.running = run and true or false
    Size(CH.sizing)
    local want = run and (ns.db.chatSpam or ns.db.chatAds ~= 1 or ns.db.chatNotices ~= 1) and true or false
    local add = ChatFrame_AddMessageEventFilter or (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter)
    if want and not filtering and add then
        filtering = true                     -- added once: they check whether we are on
        for _, e in ipairs(EVENTS) do pcall(add, e, Filter) end
        pcall(add, "CHAT_MSG_CHANNEL_NOTICE", NoticeFilter)
    end
    self.active = want
end

function CH.Describe()
    local fonts, sizedN = #CH.Fonts(), 0
    for _ in pairs(sized) do sizedN = sizedN + 1 end
    return ("on %s, window fonts %d (sized %d), hidden %d (guild recruitment %d), HUD lines %d"):format(
        tostring(CH.active), fonts, sizedN, CH.hidden, CH.recruitHidden, CH.printed or 0)
end

---------------------------------------------------------------------------
-- The HUD's own short lines in chat, a short tag in front
---------------------------------------------------------------------------
CH.TAGS = { quest = { "Q", "ffd24a" }, flight = { "F", "8fd3ff" }, water = { "W", "7fc8ff" },
            channel = { "C", "c0b8a8" } }
function CH.Line(kind, text)
    if type(text) ~= "string" or ns.IsSecret(text) or text == "" then return false end
    local tag = CH.TAGS[kind] or { "HUD", "66ccff" }
    print(("|cff%s[%s]|r %s"):format(tag[2], tag[1], text))
    CH.printed = (CH.printed or 0) + 1
    if ns.World and ns.World.ChatWake then ns.World.ChatWake() end      -- (a faded chat shows it)
    return true
end

ns.RegisterModule("chat", CH)

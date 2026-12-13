-- ControllerCam HUD: the look every table game shares (ns.TableUI): the window and its title, the felt, the band of
-- chips or score above the foot, the line of buttons at the foot, the cards' sizes, the way a card is dealt and
-- turned over, dice and the cup they lie under, the banner at the end of a hand or a match, and the game's own
-- sounds.
--
-- THE RULE: Tinderbox, poker, Blackjack and Liar's Dice (and every table game to come) are drawn from here. Any change to
-- how one table game looks, moves or sounds is made here, so it lands on all of them at once. A window file only
-- says where its own things go and what they say; never its own colours, sizes, fonts, animations or sounds.
--
-- Animations are played by the window itself, every frame (no animation groups: the same on every client):
-- a card dealt drops in and fades up, a card turned over flashes, a banner fades in, holds and fades out; a cup
-- lifted rises and fades, a die lost reddens, drops and fades.
-- Sounds are the game's own sound kits (nothing shipped), as sound effects at the game's volume for those, and
-- only while "Card games: sounds" is on (ns.db.cardSound).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors
local K = ns.Cards

local U = {}
ns.TableUI = U

U.WIDTH, U.HEIGHT = 760, 480            -- a game's stage, as it is laid out (U.Stage): scaled up to the window
U.INSET = 14                             -- the felt and the bands, in from the window's edge
U.HEAD = 32                              -- the title band
U.FOOT = 26                              -- the band of buttons
U.BAND_Y = 34                            -- the chips or score, up from the foot of the window
U.GOLD = "|cffffd24d"
U.WARN = "|cffff8c66"                    -- (what is owed, what is short: U.COLOURS.warn in a line of text)
U.COLOURS = {
    back = { 0.04, 0.06, 0.08, 0.97 },
    head = { 0.08, 0.09, 0.11, 1 },
    foot = { 0.02, 0.03, 0.04, 1 },
    edge = { 0.95, 0.8, 0.4 },
    felt = { 0.05, 0.2, 0.12, 0.95 },
    title = { 1, 0.86, 0.45 },
    gold = { 1, 0.82, 0.3 },
    warn = { 1, 0.55, 0.4 },
    lost = { 0.85, 0.45, 0.4 },
}
-- Text sizes, by what the text is (heading to detail: the larger kinds of a table that fills the screen)
U.TEXT = { title = 15, sub = 9, head = 12, body = 11, note = 9, small = 8, banner = 22,
           heading = 20, call = 16, name = 14, label = 13, line = 12, detail = 10 }
-- The cards of the deck: width, height, the rank's size
U.CARD = { large = { 60, 86, 17 }, board = { 52, 74, 15 }, small = { 26, 36, 9 } }
-- The duel's cards: width, height
U.PLAY = { large = { 100, 136 }, small = { 82, 112 } }

U.DEAL = 0.22                            -- seconds a card takes to come down
U.DEAL_DROP = 16                         -- from how far above
U.FLY = 0.32                             -- seconds a card played takes to fly in from its side (c.from)
U.DEAL_STEP = 0.06                       -- one card after another
U.GLIDE = 13                             -- how fast a gliding card reaches its new place and size (ns.Approach)
U.FLIP = 0.3                             -- the flash of a card turned over
U.BANNER_IN, U.BANNER_HOLD, U.BANNER_OUT = 0.2, 2.2, 0.6
U.LIFT, U.LIFT_RISE = 0.4, 0.7           -- a cup lifted: seconds, and how far up (of its own height)
U.LOSE = 0.8                             -- seconds a die lost takes to leave
-- When the cups lift (Liar's Dice): one cup after another, then the dice that count light one by one, then a
-- breath before the verdict
U.REVEAL = { cup = 0.3, count = 0.28, pause = 0.6 }
U.UNLIT = 0.45                           -- a die that does not count, while the ones that do are lit

-- The game's own sounds: for each moment the first of these kits the client has (by name in SOUNDKIT, else
-- its number). The same sound no sooner again than U.SOUND_GAP (a deal of five cards is one rustle, not five).
U.SOUNDS = {
    open = { "IG_SPELLBOOK_OPEN", 829 },
    close = { "IG_SPELLBOOK_CLOSE", 830 },
    deal = { "IG_ABILITY_PAGE_TURN", 836 },                 -- a card down on the felt
    chips = { "LOOT_WINDOW_COIN_SOUND", 120 },              -- a bet, a call, a raise
    turn = { "IG_CHARACTER_INFO_TAB", 841 },                -- your turn, at a party's table
    win = { "IG_QUEST_LIST_COMPLETE", 878 },
    lose = { "IG_QUEST_LOG_ABANDON_QUEST", 846 },
    roll = { "IG_BACKPACK_OPEN", 862 },                     -- dice under a cup
    bid = { "IG_MAINMENU_OPTION_CHECKBOX_ON", 856 },        -- a bid; a die that counts
    call = { "MAP_PING", 3175 },                            -- "Fibber!": every cup lifts
}
U.SOUND_GAP = 0.12

local function Now() return GetTime and GetTime() or 0 end

---------------------------------------------------------------------------
-- Sounds
---------------------------------------------------------------------------
U.heard = {}
function U.Sound(moment)
    if not (ns.db and ns.db.cardSound ~= false) or type(PlaySound) ~= "function" then return nil end
    local now = Now()
    if U.heard[moment] and now - U.heard[moment] < U.SOUND_GAP then return nil end
    for _, kit in ipairs(U.SOUNDS[moment] or {}) do
        local id = kit
        if type(kit) == "string" then id = type(SOUNDKIT) == "table" and SOUNDKIT[kit] or nil end
        if type(id) == "number" then
            local ok, willPlay = pcall(PlaySound, id, "SFX")
            if ok and willPlay ~= false then                -- (a client without that kit says false)
                U.heard[moment] = now
                return id
            end
        end
    end
    return nil
end

-- Something a window watches (whose turn, how a hand ended): true when it has changed since the last look,
-- and was seen before (a window opened on a hand already over does not cheer it again)
function U.Changed(W, key, value)
    W.seen = W.seen or {}
    local before, known = W.seen[key], W.seen[key] ~= nil
    if value == nil then value = false end
    W.seen[key] = value
    return known and before ~= value and value ~= false
end

---------------------------------------------------------------------------
-- Text
---------------------------------------------------------------------------
function U.Text(parent, kind, justify)
    local fs = ns.FontString(parent, U.TEXT[kind] or U.TEXT.body, justify or "LEFT")
    if kind == "sub" or kind == "note" or kind == "small" then fs:SetTextColor(unpack(C.muted)) end
    if kind == "title" then fs:SetTextColor(unpack(U.COLOURS.title)) end
    return fs
end

local function Line(frame, layer, a, b, wide, colour, alpha)
    local t = frame:CreateTexture(nil, layer)
    t:SetPoint(a[1], frame, a[2], a[3] or 0, a[4] or 0)
    t:SetPoint(b[1], frame, b[2], b[3] or 0, b[4] or 0)
    if wide.w then t:SetWidth(wide.w) else t:SetHeight(wide.h) end
    t:SetColorTexture(colour[1], colour[2], colour[3], alpha)
    return t
end

---------------------------------------------------------------------------
-- The window: its back and gold edge, the title band, the foot with the buttons' line, the band of chips or
-- score (frame.score.left, .right and .note above it) and the banner. U.Window(name, title, W, clock): clock
-- runs every half second while it is open (a turn's seconds). Every table fills the screen beside the chat, in
-- bands (U.Bands). A game lays itself out in the body (Tinderbox: frame.bodyW, frame.bodyH), or puts its things on
-- a stage (U.Stage: poker, Blackjack) that is laid out once at U.WIDTH by U.HEIGHT and scaled to the body. Either
-- way a change to the window's size or scale here reaches every game without touching it.
---------------------------------------------------------------------------
-- Every game's window sits on the DIALOG layer. While you type in chat, each open one drops a layer below the
-- chat's, so the chat and what you are writing stay in sight over the table; when you stop, the window goes back.
-- Nothing of the chat's is changed or called: only its layer is read (the HUD never runs chat's own functions,
-- Chat.lua).
U.STRATA = "DIALOG"
U.LAYERS = { "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP" }
U.windows = {}

-- The box you are typing in, or nil when you are not typing
function U.Typing()
    if type(ChatEdit_GetActiveWindow) ~= "function" then return nil end
    local ok, box = pcall(ChatEdit_GetActiveWindow)
    if ok and type(box) == "table" then return box end
    return nil
end

-- The layer to drop to while you type (nil: not typing, or the chat already shows over the table)
function U.TypingLayer()
    local box = U.Typing()
    if not box then return nil end
    local low
    for _, f in ipairs({ box, box.chatFrame or DEFAULT_CHAT_FRAME }) do
        local okS, layer = pcall(f.GetFrameStrata, f)
        layer = okS and type(layer) == "string" and layer or nil
        for i, name in ipairs(U.LAYERS) do
            if name == layer and (not low or i < low) then low = i end
        end
    end
    if not low then return nil end
    local mine = 5                                         -- (DIALOG's place in U.LAYERS)
    if low > mine then return nil end
    return U.LAYERS[math.max(1, low - 1)]
end

do
    local watch, wait = CreateFrame("Frame"), 0
    watch:SetScript("OnUpdate", ns.Protect(function(_, elapsed)
        wait = wait - (elapsed or 0)
        if wait > 0 then return end
        wait = 0.1
        local layer, typing
        for _, f in ipairs(U.windows) do
            if f:IsShown() then
                if typing == nil then typing = U.Typing() ~= nil end
                if typing then U.ChatOff(f) end                -- (the chat is in sight now: no line of it here)
                layer = layer or U.TypingLayer() or U.STRATA
                if f.layer ~= layer then
                    f.layer = layer
                    f:SetFrameStrata(layer)
                end
            elseif f.layer and f.layer ~= U.STRATA then
                f.layer = U.STRATA
                f:SetFrameStrata(U.STRATA)
            end
        end
    end))
end

---------------------------------------------------------------------------
-- The newest party chat line: what was last said in your party (or raid, or instance group), in one line at the
-- top of the footer, over the buttons' line: "[Party] Name: message", in that chat's colour. A table hides the
-- chat under it (Tinderbox takes the whole screen), so a word from the party still reaches you at the table.
-- Heard from the game's chat events on a frame of our own: nothing of the chat's is called (Chat.lua) and no
-- message filter is added. The channel's words are the game's own (its "[Party] %s:", else its word for the
-- channel), so they need no translation. The name is without its realm; your own lines show too.
-- It fades U.CHAT_HOLD seconds after it came (with animations reduced it goes then, at once); the next one takes
-- its place. Nothing shows while you type (the chat is in sight then) or with no table open.
-- Its room is kept while you are in a group, so the table does not move when a line comes.
-- What was said, and even who said it, may be secret on this client. A secret is never compared, joined or
-- measured: it goes as it is to a font string of its own (who and what in separate ones, cut with "..." by the
-- game at their width). Where even that fails, "[Party] ..." shows that something was said.
---------------------------------------------------------------------------
U.CHAT_HOLD, U.CHAT_OUT = 8, 1          -- seconds a line stays, then fades over
U.CHAT_GAP = 6                          -- between it and the buttons' line
U.CHAT_WHO = 140                        -- the room for a name the game keeps secret (it cannot be measured)
U.PARTY = { 0.67, 0.67, 1 }             -- party chat's colour, where the game's (ChatTypeInfo) cannot be read
-- Each event heard: its chat type (its colour, its CHAT_<type>_GET), then the game's words for the channel, the
-- first one the client has
U.CHATS = {
    CHAT_MSG_PARTY = { "PARTY", "CHAT_MSG_PARTY", "PARTY" },
    CHAT_MSG_PARTY_LEADER = { "PARTY_LEADER", "CHAT_MSG_PARTY_LEADER", "PARTY_LEADER", "CHAT_MSG_PARTY", "PARTY" },
    CHAT_MSG_RAID = { "RAID", "CHAT_MSG_RAID", "RAID" },
    CHAT_MSG_RAID_LEADER = { "RAID_LEADER", "CHAT_MSG_RAID_LEADER", "RAID_LEADER", "CHAT_MSG_RAID", "RAID" },
    CHAT_MSG_INSTANCE_CHAT = { "INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT", "INSTANCE_CHAT", "CHAT_MSG_PARTY", "PARTY" },
    CHAT_MSG_INSTANCE_CHAT_LEADER = { "INSTANCE_CHAT_LEADER", "CHAT_MSG_INSTANCE_CHAT_LEADER", "INSTANCE_CHAT_LEADER",
                                      "CHAT_MSG_INSTANCE_CHAT", "INSTANCE_CHAT", "CHAT_MSG_PARTY", "PARTY" },
}

local function Game(name)                -- one of the game's own strings, or nil
    local v = rawget(_G, name)
    if type(v) ~= "string" or ns.IsSecret(v) or v == "" then return nil end
    return v
end

-- "[Party] Name:" in the game's own words: its chat's own "[Party] %s:" (without the link on the channel's name),
-- else "[Party]" and the name; with no name (none, or secret), "[Party]" alone. nil: the game has no word for it
function U.ChatHead(event, name)
    local kind = U.CHATS[event]
    if not kind then return nil end
    local fmt = name and Game("CHAT_" .. kind[1] .. "_GET")
    if fmt then
        local ok, s = pcall(string.format, fmt, name)
        if ok and type(s) == "string" and s:find(name, 1, true) then
            s = s:gsub("|H.-|h(.-)|h", "%1")
            s = s:gsub("%s+$", "")
            return s
        end
    end
    local word
    for i = 2, #kind do word = word or Game(kind[i]) end
    if not name then return word and ("[" .. word .. "]") or nil end
    return word and ("[%s] %s:"):format(word, name) or (name .. ":")
end

function U.ChatColour(event)
    local kind = U.CHATS[event]
    local info = type(ChatTypeInfo) == "table" and kind and ChatTypeInfo[kind[1]]
    if type(info) == "table" and type(info.r) == "number" and type(info.g) == "number" and type(info.b) == "number"
        and not ns.IsSecret(info.r) then
        return info.r, info.g, info.b
    end
    return U.PARTY[1], U.PARTY[2], U.PARTY[3]
end

-- In a group of any kind (party, raid, or one the game made for an instance)
function U.InGroup()
    if type(IsInGroup) ~= "function" then return false end
    local ok, home = pcall(IsInGroup)
    if ok and ns.Yes(home) then return true end
    local okI, inst = pcall(IsInGroup, LE_PARTY_CATEGORY_INSTANCE or 2)
    return okI and ns.Yes(inst) or false
end

function U.ChatOff(frame)
    local line = frame and frame.chatLine
    if not line then return end
    line.at = nil
    line:Hide()
end

-- One line heard, on one open window (heard: event, text, secret: the text is; name: the short name, nil when
-- there is none or it is secret; hidden: the sender is secret, and sender as the game gave it)
function U.ChatLine(frame, heard)
    local line = frame.chatLine
    if not line then return end
    if not frame.chatRoom then                           -- (a group just formed: room made, and the game laid out)
        U.Footer(frame)
        local W = frame.owner
        if frame.chatRoom and W and W.Refresh then W:Refresh() end
        if not frame.chatRoom then return end
    end
    local total = (frame.w or U.WIDTH) - U.PAD * 2
    local r, g, b = U.ChatColour(heard.event)
    for _, fs in ipairs({ line.head, line.who, line.text }) do fs:SetTextColor(r, g, b) end
    local head = U.ChatHead(heard.event, heard.name)
    local headW = head and K.Measure(frame, head, U.TEXT.body) or 0
    headW = head and math.min(math.ceil(headW) + 2, math.floor(total / 2)) or 0
    line.head:SetText(head or "")
    line.head:SetWidth(headW)
    local after, used = line.head, headW
    line.who:Hide()
    if heard.hidden then                                 -- (a name kept secret: as it is, in its own font string)
        if pcall(line.who.SetText, line.who, heard.sender) then
            line.who:Show()
            after, used = line.who, used + 4 + U.CHAT_WHO
        end
    end
    line.text:ClearAllPoints()
    line.text:SetPoint("BOTTOMLEFT", after, "BOTTOMRIGHT", used > 0 and 5 or 0, 0)
    line.text:SetWidth(math.max(20, total - used - 5))
    if pcall(line.text.SetText, line.text, heard.text) then
        line.path = heard.secret and "secret" or "plain"
    else
        line.text:SetText("...")                         -- (something was said: the game would not let it show)
        line.path = "marker"
    end
    line:SetAlpha(1)
    line:Show()
    line.at = Now()
end

-- A line of party chat as it comes, onto every open table
function U.Heard(event, text, sender)
    if not U.CHATS[event] then return end
    local secret = ns.IsSecret(text)
    if not secret and (type(text) ~= "string" or text == "") then return end
    if U.Typing() then return end
    local hidden = ns.IsSecret(sender)
    local name = (not hidden and type(sender) == "string") and (ns.Comm and ns.Comm.Name(sender) or sender) or nil
    local heard = { event = event, text = text, secret = secret, name = name, hidden = hidden, sender = sender }
    for _, f in ipairs(U.windows) do
        if f:IsShown() then U.ChatLine(f, heard) end
    end
end

do
    local ear = CreateFrame("Frame")
    for event in pairs(U.CHATS) do pcall(ear.RegisterEvent, ear, event) end
    ear:SetScript("OnEvent", ns.Protect(function(_, event, text, sender) U.Heard(event, text, sender) end))
end

function U.Window(name, title, W, clock)
    local frame = CreateFrame("Frame", name, UIParent)
    local col = U.COLOURS
    frame:SetSize(U.WIDTH, U.HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetFrameStrata(U.STRATA)
    U.windows[#U.windows + 1] = frame
    frame:EnableMouse(true)
    frame.back = frame:CreateTexture(nil, "BACKGROUND")
    frame.back:SetAllPoints(frame)
    frame.back:SetColorTexture(unpack(col.back))
    frame.head = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.head:SetPoint("TOPLEFT", frame, "TOPLEFT")
    frame.head:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    frame.head:SetHeight(U.HEAD)
    frame.head:SetColorTexture(unpack(col.head))
    frame.foot = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.foot:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT")
    frame.foot:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
    frame.foot:SetHeight(U.FOOT)
    frame.foot:SetColorTexture(unpack(col.foot))
    -- the gold edge all round, and fainter under the title and over the foot
    Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT" }, { "TOPRIGHT", "TOPRIGHT" }, { h = 1 }, col.edge, 0.6)
    Line(frame, "BORDER", { "BOTTOMLEFT", "BOTTOMLEFT" }, { "BOTTOMRIGHT", "BOTTOMRIGHT" }, { h = 1 }, col.edge, 0.6)
    Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT" }, { "BOTTOMLEFT", "BOTTOMLEFT" }, { w = 1 }, col.edge, 0.6)
    Line(frame, "BORDER", { "TOPRIGHT", "TOPRIGHT" }, { "BOTTOMRIGHT", "BOTTOMRIGHT" }, { w = 1 }, col.edge, 0.6)
    frame.headLine = Line(frame, "BORDER", { "TOPLEFT", "TOPLEFT", 0, -U.HEAD }, { "TOPRIGHT", "TOPRIGHT", 0, -U.HEAD },
        { h = 1 }, col.edge, 0.3)
    frame.footLine = Line(frame, "BORDER", { "BOTTOMLEFT", "BOTTOMLEFT", 0, U.FOOT },
        { "BOTTOMRIGHT", "BOTTOMRIGHT", 0, U.FOOT }, { h = 1 }, col.edge, 0.3)

    frame.title = U.Text(frame, "title")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -9)
    frame.title:SetText(title)
    frame.sub = U.Text(frame, "sub")
    frame.sub:SetPoint("LEFT", frame.title, "RIGHT", 10, -1)
    frame.hint = U.Text(frame, "note")
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", U.INSET, 8)

    local score = {}
    score.left = U.Text(frame, "head")
    score.left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", U.INSET + 4, U.BAND_Y)
    score.left:SetWidth(U.WIDTH / 2 - U.INSET)
    score.right = U.Text(frame, "head", "RIGHT")
    score.right:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -U.INSET - 4, U.BAND_Y)
    score.right:SetWidth(U.WIDTH / 2 - U.INSET)
    score.note = U.Text(frame, "note", "RIGHT")
    score.note:SetPoint("BOTTOMRIGHT", score.right, "TOPRIGHT", 0, 4)
    score.note:SetWidth(U.WIDTH - 2 * U.INSET)
    frame.score = score

    frame.banner = U.Text(frame, "banner", "CENTER")
    frame.banner:SetWidth(U.WIDTH - 80)
    frame.banner:Hide()
    frame.bannerBack = frame:CreateTexture(nil, "ARTWORK")
    frame.bannerBack:SetPoint("LEFT", frame, "LEFT", U.INSET, 0)
    frame.bannerBack:SetPoint("RIGHT", frame, "RIGHT", -U.INSET, 0)
    frame.bannerBack:SetPoint("CENTER", frame.banner, "CENTER")
    frame.bannerBack:SetHeight(42)
    frame.bannerBack:SetColorTexture(0, 0, 0, 0.7)
    frame.bannerBack:Hide()

    frame.moving = {}                                     -- the cards dealt or turned over, still moving
    frame.gliding = {}                                    -- the cards on their way to a new place or size (U.Glide)
    local wait = 0
    frame:SetScript("OnUpdate", ns.Protect(function(_, dt)
        dt = tonumber(dt) or 0
        U.Step(frame, dt)
        if W.Step then W:Step(dt) end                     -- (a window's own every-frame work: Tinderbox's callouts)
        wait = wait - dt
        if wait > 0 then return end
        wait = 0.5
        if clock then clock() end
    end))
    local line = CreateFrame("Frame", nil, frame)       -- the newest party chat line (U.ChatLine): placed by U.Footer
    line.head, line.who, line.text = U.Text(line, "body"), U.Text(line, "body"), U.Text(line, "body")
    for _, fs in ipairs({ line.head, line.who, line.text }) do
        if fs.SetWordWrap then fs:SetWordWrap(false) end  -- (one line: the game cuts it with "..." at its width)
        if fs.SetMaxLines then fs:SetMaxLines(1) end
    end
    line.head:SetPoint("BOTTOMLEFT", line, "BOTTOMLEFT", 0, 0)
    line.who:SetPoint("BOTTOMLEFT", line.head, "BOTTOMRIGHT", 4, 0)
    line.who:SetWidth(U.CHAT_WHO)
    line:Hide()
    frame.chatLine, frame.owner = line, W
    W.frame = frame
    U.Bands(frame)
    return frame
end

---------------------------------------------------------------------------
-- A table that fills the screen (as the world map does), in three bands with room round each:
--   header: the game's name, large, and a short line beside it; a gold rule under it
--   body:   the game's own; frame.body is the space between the two rules, less U.GAP each side. A game lays
--           everything out inside it (frame.bodyW, frame.bodyH), and nothing it draws reaches past it
--   footer: a gold rule, then the line of what the buttons do. It grows with that line (a second row of words to
--           click, larger text), and the body ends above it: a game's cards never run into it
-- The window takes the screen, less U.EDGE at each edge, but never the game's chat: it goes beside, above or below
-- the chat window (its tabs and the box you type in too), whichever leaves it more room, so chat can still be read
-- and typed into (Enter) while it is open. Never less than U.MIN (on a small screen it then covers the chat) nor
-- more than U.MAX. U.Fit(frame) sizes it (when it opens); U.Footer(frame) after the buttons' line is written.
---------------------------------------------------------------------------
U.PAD, U.GAP, U.EDGE = 22, 12, 12
U.SCORE_H = 40          -- the band of chips or score, at the foot of the body (a stage stays above it)
U.STAGE_SCALE = { 0.5, 2 }   -- how far a stage is scaled, at least and at most
U.MIN, U.MAX = { w = 760, h = 520 }, { w = 1800, h = 1100 }
U.CHAT_TABS = 26        -- the chat's tabs, above its window

local function Plain(v) return type(v) == "number" and not (ns.IsSecret and ns.IsSecret(v)) and v or nil end

function U.Bands(frame)
    local col = U.COLOURS
    frame.wide = true
    frame.head:Hide(); frame.headLine:Hide()
    frame.foot:Hide(); frame.footLine:Hide()
    K.Size(frame.title, U.TEXT.heading)
    frame.title:ClearAllPoints()
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", U.PAD, -U.PAD * 0.7)
    K.Size(frame.sub, U.TEXT.body)
    frame.sub:ClearAllPoints()
    frame.sub:SetPoint("BOTTOMLEFT", frame.title, "BOTTOMRIGHT", 14, 2)
    K.Size(frame.hint, U.TEXT.body)
    frame.hint:ClearAllPoints()
    frame.hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", U.PAD, U.PAD * 0.6)
    local function Rule()
        local t = frame:CreateTexture(nil, "BORDER")
        t:SetHeight(1)
        t:SetColorTexture(col.edge[1], col.edge[2], col.edge[3], 0.55)
        return t
    end
    frame.headRule, frame.footRule = Rule(), Rule()
    frame.body = CreateFrame("Frame", nil, frame)
    frame.body:SetPoint("TOPLEFT", frame.headRule, "BOTTOMLEFT", 0, -U.GAP)
    frame.body:SetPoint("BOTTOMRIGHT", frame.footRule, "TOPRIGHT", 0, U.GAP)
    local score = frame.score                            -- (the band of chips or score: at the body's foot)
    score.left:ClearAllPoints()
    score.left:SetPoint("BOTTOMLEFT", frame.body, "BOTTOMLEFT", 4, 0)
    score.right:ClearAllPoints()
    score.right:SetPoint("BOTTOMRIGHT", frame.body, "BOTTOMRIGHT", -4, 0)
    U.Fit(frame)
end

-- A stage: where a game puts its things at fixed places, as on a U.WIDTH by U.HEIGHT table (from its top), of which
-- the rows top to bottom are shown. It is scaled as one to fill the body above the score band, and centred there.
function U.Stage(frame, top, bottom)
    local stage = CreateFrame("Frame", nil, frame)
    stage:SetSize(U.WIDTH, U.HEIGHT)
    frame.stage, frame.stageRows = stage, { top or 0, bottom or U.HEIGHT }
    U.PlaceStage(frame)
    return stage
end

function U.PlaceStage(frame)
    local stage = frame.stage
    if not (stage and frame.bodyW) then return end
    local top, bottom = frame.stageRows[1], frame.stageRows[2]
    local w, h = frame.bodyW, frame.bodyH - U.SCORE_H
    local sc = math.max(U.STAGE_SCALE[1], math.min(U.STAGE_SCALE[2], w / U.WIDTH, h / (bottom - top)))
    stage:SetScale(sc)
    local extra = math.max(0, (h - (bottom - top) * sc) / 2)  -- (centred, in the body's units)
    stage:ClearAllPoints()
    stage:SetPoint("TOP", frame.body, "TOP", 0, top - extra / sc)   -- (offsets in the stage's own units)
    frame.stageScale = sc
end

-- Where the game's chat is, in the screen's units: left, bottom, right, top of the chat window with its tabs above
-- it and the box you type in; nil when it is hidden or cannot be read
function U.ChatRect()
    local chat = DEFAULT_CHAT_FRAME or ChatFrame1
    if not (chat and chat.IsShown and chat:IsShown()) then return nil end
    local l, b, r, t
    local function Add(f, above)
        if not (f and f.GetLeft) then return end
        local ok, fl, fb, fr, ft = pcall(function() return f:GetLeft(), f:GetBottom(), f:GetRight(), f:GetTop() end)
        if not ok then return end
        fl, fb, fr, ft = Plain(fl), Plain(fb), Plain(fr), Plain(ft)
        if not (fl and fb and fr and ft) then return end
        local okS, sc = pcall(function() return f:GetEffectiveScale() / UIParent:GetEffectiveScale() end)
        sc = okS and Plain(sc) or 1
        fl, fb, fr, ft = fl * sc, fb * sc, fr * sc, (ft + (above or 0)) * sc
        l, b = l and math.min(l, fl) or fl, b and math.min(b, fb) or fb
        r, t = r and math.max(r, fr) or fr, t and math.max(t, ft) or ft
    end
    Add(chat, U.CHAT_TABS)
    Add(chat.editBox or _G.ChatFrame1EditBox)
    if not l then return nil end
    return l, b, r, t
end

function U.Fit(frame)
    local okW, sw = pcall(UIParent.GetWidth, UIParent)
    local okH, sh = pcall(UIParent.GetHeight, UIParent)
    sw = okW and Plain(sw) or 1366
    sh = okH and Plain(sh) or 768
    local E = U.EDGE
    local room = { E, E, sw - E, sh - E }               -- (left, bottom, right, top: where the window may go)
    local cl, cb, cr, ct = U.ChatRect()
    if frame.full then cl = nil end                     -- (a game that takes the whole screen: Tinderbox)
    local most = frame.full and { w = sw, h = sh } or U.MAX
    if cl then                                          -- (beside the chat, or above or below it: the most room)
        local best, most = nil, 0
        for _, r in ipairs({ { cr + E, E, sw - E, sh - E }, { E, E, cl - E, sh - E },
                             { E, ct + E, sw - E, sh - E }, { E, E, sw - E, cb - E } }) do
            local w, h = r[3] - r[1], r[4] - r[2]
            local area = math.min(w, U.MAX.w) * math.min(h, U.MAX.h)
            if w >= U.MIN.w and h >= U.MIN.h and area > most then best, most = r, area end
        end
        room = best or room                             -- (no room beside it: over it)
    end
    local w = math.floor(math.max(U.MIN.w, math.min(most.w, room[3] - room[1])))
    local h = math.floor(math.max(U.MIN.h, math.min(most.h, room[4] - room[2])))
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", math.floor((room[1] + room[3]) / 2),
        math.floor((room[2] + room[4]) / 2))
    frame:SetSize(w, h)
    frame.w, frame.h = w, h
    frame.headH = U.PAD * 0.7 + K.Height(frame.title, 22) + 10
    frame.headRule:ClearAllPoints()
    frame.headRule:SetPoint("TOPLEFT", frame, "TOPLEFT", U.PAD, -frame.headH)
    frame.headRule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -U.PAD, -frame.headH)
    frame.hint:SetWidth(w - U.PAD * 2)
    frame.banner:SetWidth(w - 80)
    U.Footer(frame)
    return w, h
end

-- The footer, as tall as the buttons' line is now; the body's size follows from it
function U.Footer(frame)
    local hint = frame.hint
    local lineH = K.Height(hint, 14)
    local rows = 0
    for _, chip in ipairs(hint.hintChips or {}) do       -- (with the mouse: the rows of buttons)
        if chip:IsShown() and chip.row then rows = math.max(rows, chip.row + 1) end
    end
    local hintH = rows > 0 and math.max(lineH, rows * 22) or lineH
    frame.footH = U.PAD * 0.6 + hintH + 10
    local line = frame.chatLine                           -- (in a group: room over the buttons' line for party chat)
    frame.chatRoom = line and U.InGroup() or false
    if frame.chatRoom then
        local _, chatH = K.Measure(frame, "Xg", U.TEXT.body)
        local y = U.PAD * 0.6 + hintH + U.CHAT_GAP
        line:ClearAllPoints()
        line:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", U.PAD, y)
        line:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -U.PAD, y)
        line:SetHeight(chatH)
        frame.footH = frame.footH + chatH + U.CHAT_GAP
    else
        U.ChatOff(frame)
    end
    frame.footRule:ClearAllPoints()
    frame.footRule:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", U.PAD, frame.footH)
    frame.footRule:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -U.PAD, frame.footH)
    frame.bodyW = frame.w - U.PAD * 2
    frame.bodyH = frame.h - frame.headH - frame.footH - U.GAP * 2
    frame.score.left:SetWidth(frame.bodyW / 2)
    frame.score.right:SetWidth(frame.bodyW / 2)
    frame.score.note:SetWidth(frame.bodyW)
    U.PlaceStage(frame)
    return frame.bodyW, frame.bodyH
end

-- The felt the cards lie on, from top down to bottom (both measured from the stage's top), with a faint gold edge
function U.Felt(frame, top, bottom)
    local col = U.COLOURS
    local on = frame.stage or frame
    local f = on:CreateTexture(nil, "BACKGROUND", nil, 2)
    f:SetPoint("TOPLEFT", on, "TOPLEFT", U.INSET, -top)
    f:SetPoint("TOPRIGHT", on, "TOPRIGHT", -U.INSET, -top)
    f:SetHeight(bottom - top)
    f:SetTexture(K.ART.felt)                                -- (baize under a lamp, a gilt line near its edge)
    Line(on, "BORDER", { "TOPLEFT", "TOPLEFT", U.INSET, -top }, { "TOPRIGHT", "TOPRIGHT", -U.INSET, -top },
        { h = 1 }, col.edge, 0.25)
    Line(on, "BORDER", { "TOPLEFT", "TOPLEFT", U.INSET, -bottom }, { "TOPRIGHT", "TOPRIGHT", -U.INSET, -bottom },
        { h = 1 }, col.edge, 0.25)
    frame.felt = f
    return f
end

-- A leather table on a wooden window, for a game that lays itself out in the body (Tinderbox): the leather takes
-- the whole body and a little more, so its stitched seam frames everything the game draws
function U.Leather(frame)
    frame.back:SetTexture(K.ART.wood)
    frame.back:SetVertexColor(1, 1, 1, 1)
    local t = frame.body:CreateTexture(nil, "BACKGROUND", nil, 1)
    t:SetTexture(K.ART.leather)
    t:SetPoint("TOPLEFT", frame.body, "TOPLEFT", -U.LEATHER, U.LEATHER)
    t:SetPoint("BOTTOMRIGHT", frame.body, "BOTTOMRIGHT", U.LEATHER, -U.LEATHER)
    frame.felt = t
    frame.headRule:SetAlpha(0)                            -- (the seam is the edge now: no rules across it)
    frame.footRule:SetAlpha(0)
    return t
end
U.LEATHER = 10          -- how far the leather reaches past the body
U.SEAM = 16             -- its stitched seam, in from the body's edge: a game keeps its things inside it

-- A panel on the felt (a seat): darker, with a gold line along its foot that lights while it is that seat's turn.
-- On a leather table (leather: true) it is a darker patch of the leather
function U.Panel(parent, w, h, leather)
    local s = CreateFrame("Frame", nil, parent)
    s:SetSize(w, h)
    s.bg = s:CreateTexture(nil, "BACKGROUND")
    s.bg:SetAllPoints(s)
    if leather then s.bg:SetColorTexture(0.08, 0.04, 0.02, 0.5) else s.bg:SetColorTexture(0.02, 0.08, 0.05, 0.9) end
    s.turn = s:CreateTexture(nil, "BORDER")
    s.turn:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT")
    s.turn:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT")
    s.turn:SetHeight(3)
    s.turn:SetColorTexture(unpack(U.COLOURS.gold))
    s.turn:Hide()
    return s
end

---------------------------------------------------------------------------
-- The buttons: the d-pad and B bound while the window is open, A, X and Y only while they have a use
---------------------------------------------------------------------------
function U.Keys(W, name, keys, frame)
    W.keys = ns.PadKeys(name, keys, function(key) W:Pad(key) end, function() frame:Hide() end)
    W.act = {}
    for which, key in pairs(W.ACT) do
        W.act[which] = ns.PadKeys(name .. which:upper(), { key }, function(k) W:Pad(k) end)
    end
    frame:SetScript("OnHide", ns.Protect(function()
        W.keys:Set(false)
        for _, k in pairs(W.act) do k:Set(false) end
        U.Settle(frame)
        if W.Hidden then W.Hidden() end                  -- (a game's own word when its window closes, however it closed)
    end))
end

-- The line at the foot: what each button does (hints, { key, words }), with A, X and Y bound by choices
function U.Hints(W, hints, choices)
    hints[#hints + 1] = { "PAD2", L["Close"] }
    ns.Hints(W.frame.hint, hints, W.Press)
    for which, k in pairs(W.act) do k:Set(choices[which] ~= nil) end
    if W.frame.wide then U.Footer(W.frame) end
end

function U.Open(W)
    U.ChatOff(W.frame)                                    -- (a line from before it was closed is old news)
    if W.frame.wide then U.Fit(W.frame) end
    W.frame:Show()
    W.keys:Set(true)
    U.Sound("open")
end

function U.Close(W)
    local shown = W.frame and W.frame:IsShown()
    if W.frame then W.frame:Hide(); U.ChatOff(W.frame) end
    if W.keys then W.keys:Set(false) end
    for _, k in pairs(W.act or {}) do k:Set(false) end
    if shown then U.Sound("close") end
end

---------------------------------------------------------------------------
-- Cards: made in the shared sizes, placed (the place they rest at), lifted (a picked card stands up), dimmed
-- (a card that cannot be played), and painted: a card painted where there was none is dealt (it drops in and
-- fades up, after delay seconds), a card turned from its back to its face flashes.
---------------------------------------------------------------------------
function U.Card(parent, size)
    local s = U.CARD[size] or U.CARD.large
    return K.NewFace(parent, s[1], s[2], s[3])
end

function U.PlayCard(parent, size)
    local s = U.PLAY[size] or U.PLAY.large
    return K.NewPlayCard(parent, s[1], s[2])
end

-- (a scaled card's offsets are in its own units: divided by its scale, so its place is in the table's)
local function Apply(c, drop, dx)
    local b = c.base
    if not b then return end
    local x, y = b[4], b[5]
    if c.at then x, y = c.at[1], c.at[2] end
    local k = c.sc or 1
    c:ClearAllPoints()
    c:SetPoint(b[1], b[2], b[3], (x + (dx or 0)) / k, (y + (c.lift or 0) + (drop or 0)) / k)
end

-- Whether a card put somewhere new, or given a new size, travels there now (its table is open, it is in sight,
-- and animations are not reduced)
local function Travels(c)
    local frame = c.table
    return c.glide and frame and frame.gliding and frame:IsShown() and c:IsShown() and not ns.Calm()
end

function U.Place(c, point, rel, relPoint, x, y)
    local was = c.base
    c.base = { point, rel, relPoint, x, y }
    if was and was[1] == point and rawequal(was[2], rel) and was[3] == relPoint and Travels(c) then
        c.at = c.at or { was[4], was[5] }
        if c.at[1] ~= x or c.at[2] ~= y then c.table.gliding[c] = true else c.at = nil end
    else
        c.at = nil
    end
    Apply(c, c.move and c.move.drop or 0, c.move and c.move.dx or 0)
end

-- A card that glides (a hand held as a fan): U.Place and U.Scale take it to its new place and size over a
-- moment, where other cards jump. U.Scale(c, k): the card drawn at k times its size, from the point it is placed by
function U.Glide(c, on) c.glide = on and true or nil end

function U.Scale(c, k)
    c.scaleGoal = k
    c.sc = c.sc or 1
    if c.sc == k then return end
    if Travels(c) then
        c.table.gliding[c] = true
    else
        c.sc = k
        c:SetScale(k)
        Apply(c, c.move and c.move.drop or 0, c.move and c.move.dx or 0)
    end
end

-- A card over its neighbours (the picked card of a fan), or back among them: n levels over the table's cards
function U.Raise(c, n)
    local parent = c:GetParent()
    local base = parent and parent.GetFrameLevel and parent:GetFrameLevel() or 1
    c:SetFrameLevel((tonumber(base) or 1) + 1 + (n or 0))
end

function U.Lift(c, dy)
    if c.lift == dy then return end
    c.lift = dy
    Apply(c, c.move and c.move.drop or 0, c.move and c.move.dx or 0)
end

function U.Dim(c, alpha)
    c.rest = alpha or 1
    if not c.move then c:SetAlpha(c.rest) end
end

local function Flash(c)
    if not c.flash then
        c.flash = c:CreateTexture(nil, "OVERLAY", nil, 7)
        c.flash:SetAllPoints(c)
        c.flash:SetColorTexture(1, 0.95, 0.75, 1)
        if c.flash.SetBlendMode then c.flash:SetBlendMode("ADD") end
    end
    c.flash:SetAlpha(0)
    c.flash:Show()
end

local function Moved(c, ident, delay, sound)
    local was = c.was
    c.was = ident
    local frame = c.table
    if not (frame and frame:IsShown()) then return end
    if ident and not was then                          -- (dealt: down from above; or, c.from, flown in from there)
        local from = c.from or { 0, U.DEAL_DROP }
        c.move = { kind = "deal", t = -(delay or 0), drop = from[2], dx = from[1], from = from,
                   time = c.from and U.FLY or U.DEAL }
        c:SetAlpha(0)
        Apply(c, from[2], from[1])
        frame.moving[c] = true
        U.Sound(sound or "deal")
    elseif was == "back" and ident and ident ~= "back" then
        c.move = { kind = "flip", t = 0, drop = 0 }
        Flash(c)
        frame.moving[c] = true
        U.Sound("deal")
    end
end

-- frame: the window the card is on (for its animations); a card of the deck: its two letters, or its back
function U.Paint(frame, c, card, back, delay)
    c.table = frame
    K.Paint(c, card, back)
    Moved(c, (card and K.Valid(card) and card) or (back and "back") or nil, delay)
end

-- A card of the duel: info for its face (name, cost, text, icon, colour), or its back
function U.PaintPlay(frame, c, info, back, delay)
    c.table = frame
    K.PaintPlay(c, info, back)
    Moved(c, (info and ((info.name or "?") .. "/" .. tostring(info.cost))) or (back and "back") or nil, delay)
end

---------------------------------------------------------------------------
-- Dice, and the cup they lie under (Liar's Dice). A die is a bone die seen from above (K.ART.die1 to die6: the one
-- is the wild face, a single red pip in a gilt ring), with a soft shadow under it. U.Die(parent, size), placed by
-- U.Place, then U.PaintDie(frame, die, face, lit, lost): its face (nil: none); lit, with a gold light round it (a
-- die that counts, as the cups lift); lost, it reddens, drops and fades (once, as it is first painted so).
-- A die painted where there was none drops in, as a card dealt does.
-- A cup hides a player's dice: U.Cup(parent, size), then U.PaintCup(frame, cup, count, lifted): how many dice are
-- under it, written on it (nil: no cup); lifted, it rises and fades (once), and set down again it drops back in.
---------------------------------------------------------------------------
function U.Die(parent, size)
    local d = CreateFrame("Frame", nil, parent)
    d.glow = d:CreateTexture(nil, "BACKGROUND", nil, -2)
    d.glow:SetTexture(ns.media.soft)
    d.glow:SetVertexColor(U.COLOURS.gold[1], U.COLOURS.gold[2], U.COLOURS.gold[3], 0.95)
    d.glow:Hide()
    d.shade = d:CreateTexture(nil, "BACKGROUND", nil, -1)
    d.shade:SetTexture(ns.media.soft)
    d.shade:SetVertexColor(0, 0, 0, 0.5)
    d.face = d:CreateTexture(nil, "ARTWORK")
    d.face:SetAllPoints(d)
    U.SizeDie(d, size)
    d:Hide()
    return d
end

function U.SizeDie(d, size)
    size = math.floor(size)
    d:SetSize(size, size)
    d.w, d.h = size, size
    local s, g = math.max(2, math.floor(size * 0.08)), math.max(4, math.floor(size * 0.3))
    d.shade:ClearAllPoints()
    d.shade:SetPoint("TOPLEFT", d, "TOPLEFT", -s, s * 0.5)
    d.shade:SetPoint("BOTTOMRIGHT", d, "BOTTOMRIGHT", s * 1.5, -s * 1.5)
    d.glow:ClearAllPoints()
    d.glow:SetPoint("TOPLEFT", d, "TOPLEFT", -g, g)
    d.glow:SetPoint("BOTTOMRIGHT", d, "BOTTOMRIGHT", g, -g)
end

-- Something leaving the table by itself (a cup lifted, a die lost): moving, or gone at once where it cannot move
local function Leave(c, kind)
    local frame = c.table
    c.was = nil
    if frame and frame:IsShown() and c:IsShown() and not ns.Calm() then
        c.move = { kind = kind, t = 0, drop = 0 }
        frame.moving[c] = true
    else
        c.move = nil
        c:Hide()
    end
end

function U.PaintDie(frame, d, face, lit, lost, delay)
    d.table = frame
    face = tonumber(face)
    local art = face and K.ART["die" .. face]
    if not art then
        if d.move then d.move = nil; d:SetAlpha(d.rest or 1); Apply(d, 0, 0) end
        d.pips, d.lost = nil, nil
        d.glow:Hide()
        d:Hide()
        return Moved(d, nil)
    end
    if d.pips ~= face then
        d.face:SetTexture(art)
        d.pips = face
    end
    if lit then d.glow:Show() else d.glow:Hide() end
    if lost then
        if not d.lost then
            d.lost = true
            d.face:SetVertexColor(1, 0.5, 0.45)
            Leave(d, "lose")
        end
        return
    end
    d.lost = nil
    d.face:SetVertexColor(1, 1, 1)
    d:Show()
    Moved(d, "die", delay, "roll")
end

function U.Cup(parent, size)
    local c = CreateFrame("Frame", nil, parent)
    c.shade = c:CreateTexture(nil, "BACKGROUND", nil, -1)
    c.shade:SetTexture(ns.media.soft)
    c.shade:SetVertexColor(0, 0, 0, 0.55)
    c.art = c:CreateTexture(nil, "ARTWORK")
    c.art:SetAllPoints(c)
    c.art:SetTexture(K.ART.cup)
    c.count = U.Text(c, "name", "CENTER")
    c.count:SetPoint("CENTER", c, "CENTER", 0, 0)
    U.SizeCup(c, size)
    c:Hide()
    return c
end

function U.SizeCup(c, size)
    size = math.floor(size)
    c:SetSize(size, size)
    c.w, c.h = size, size
    c.shade:ClearAllPoints()
    c.shade:SetPoint("TOPLEFT", c, "BOTTOMLEFT", size * 0.02, size * 0.22)
    c.shade:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -size * 0.02, -size * 0.06)
end

function U.PaintCup(frame, c, count, lifted, delay)
    c.table = frame
    if not count then
        if c.move then c.move = nil; c:SetAlpha(c.rest or 1); Apply(c, 0, 0) end
        c.lifted = nil
        c:Hide()
        return Moved(c, nil)
    end
    c.count:SetText(count > 0 and tostring(count) or "")
    if lifted then
        if not c.lifted then
            c.lifted = true
            Leave(c, "lift")
        end
        return
    end
    c.lifted = nil
    c:Show()
    Moved(c, "cup", delay, "roll")
end

-- One frame of every card still moving, of the banner, and of the party chat line fading
function U.Step(frame, dt)
    local line = frame.chatLine
    if line and line.at then
        local t = Now() - line.at - U.CHAT_HOLD
        if t >= U.CHAT_OUT or (t >= 0 and ns.Calm()) then
            U.ChatOff(frame)
        elseif t > 0 then
            line:SetAlpha(1 - t / U.CHAT_OUT)
        end
    end
    for c in pairs(frame.moving) do
        local m = c.move
        if not m then
            frame.moving[c] = nil
        else
            m.t = m.t + dt
            if m.kind == "deal" then
                local p = math.max(0, math.min(1, m.t / (m.time or U.DEAL)))
                local ease = 1 - (1 - p) * (1 - p)
                m.drop, m.dx = m.from[2] * (1 - ease), m.from[1] * (1 - ease)
                c:SetAlpha((c.rest or 1) * math.min(1, ease * 1.5))
                Apply(c, m.drop, m.dx)
                if p >= 1 then c.move = nil; frame.moving[c] = nil end
            elseif m.kind == "flip" then
                local p = math.max(0, math.min(1, m.t / U.FLIP))
                if c.flash then c.flash:SetAlpha(0.65 * (1 - p)) end
                if p >= 1 then
                    if c.flash then c.flash:Hide() end
                    c.move = nil
                    frame.moving[c] = nil
                end
            elseif m.kind == "lift" or m.kind == "lose" then        -- (a cup lifted rises; a die lost drops)
                local lift = m.kind == "lift"
                local p = math.max(0, math.min(1, m.t / (lift and U.LIFT or U.LOSE)))
                m.drop = lift and (U.LIFT_RISE * (c.h or 0) * (1 - (1 - p) * (1 - p))) or (-U.DEAL_DROP * p * p)
                c:SetAlpha((c.rest or 1) * (1 - p))
                Apply(c, m.drop, 0)
                if p >= 1 then
                    c.move = nil
                    frame.moving[c] = nil
                    c:Hide()
                    c:SetAlpha(c.rest or 1)
                    Apply(c, 0, 0)
                end
            end
        end
    end
    for c in pairs(frame.gliding) do
        local b, done = c.base, true
        if c.at and b then
            c.at[1] = ns.Approach(c.at[1], b[4], dt, U.GLIDE, 0.5)
            c.at[2] = ns.Approach(c.at[2], b[5], dt, U.GLIDE, 0.5)
            if c.at[1] == b[4] and c.at[2] == b[5] then c.at = nil else done = false end
        end
        if c.scaleGoal and c.sc ~= c.scaleGoal then
            c.sc = ns.Approach(c.sc, c.scaleGoal, dt, U.GLIDE, 0.004)
            c:SetScale(c.sc)
            if c.sc ~= c.scaleGoal then done = false end
        end
        Apply(c, c.move and c.move.drop or 0, c.move and c.move.dx or 0)
        if done then frame.gliding[c] = nil end
    end
    local b = frame.bannerAt
    if b then
        local t = Now() - b
        local a
        if t < U.BANNER_IN then a = t / U.BANNER_IN
        elseif t < U.BANNER_IN + U.BANNER_HOLD then a = 1
        else a = 1 - (t - U.BANNER_IN - U.BANNER_HOLD) / U.BANNER_OUT end
        if a <= 0 and t > U.BANNER_IN then                -- (faded out; not at its very start)
            frame.banner:Hide(); frame.bannerBack:Hide()
            frame.bannerAt = nil
        else
            frame.banner:SetAlpha(a); frame.bannerBack:SetAlpha(a)
        end
    end
end

-- Everything at rest at once (the window closed while cards were moving)
function U.Settle(frame)
    for c in pairs(frame.moving or {}) do
        if c.move and (c.move.kind == "lift" or c.move.kind == "lose") then c:Hide() end
        c.move = nil
        if c.flash then c.flash:Hide() end
        c:SetAlpha(c.rest or 1)
        Apply(c, 0, 0)
    end
    frame.moving = {}
    for c in pairs(frame.gliding or {}) do
        c.at = nil
        if c.scaleGoal then c.sc = c.scaleGoal; c:SetScale(c.sc) end
        Apply(c, 0, 0)
    end
    frame.gliding = {}
end

-- The end of a hand or a match, across the felt: gold when it is yours, with the sound of a win or a loss
-- (good: true a win, false a loss, nil neither; y: from the stage's top, when the game has one)
function U.Banner(frame, text, good, y)
    frame.banner:ClearAllPoints()
    if y and frame.stage then
        frame.banner:SetPoint("CENTER", frame.stage, "TOP", 0, -y * (frame.stageScale or 1))
    else
        frame.banner:SetPoint("CENTER", frame, "TOP", 0, -(y or (frame.h or U.HEIGHT) / 2))
    end
    local col = good == false and U.COLOURS.lost or U.COLOURS.gold
    frame.banner:SetTextColor(col[1], col[2], col[3])
    frame.banner:SetText(text)
    frame.banner:SetAlpha(0); frame.bannerBack:SetAlpha(0)
    frame.banner:Show(); frame.bannerBack:Show()
    frame.bannerAt = Now()
    if good == true then U.Sound("win") elseif good == false then U.Sound("lose") end
end

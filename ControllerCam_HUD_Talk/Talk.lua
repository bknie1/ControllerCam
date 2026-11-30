-- ControllerCam HUD: quest talk. Talking to an NPC becomes a conversation, low on the screen as in a film:
--   * the NPC's face (the game's own 3D model of them, their lips moving as they speak), their name in gold and
--     the quest's title beside it;
--   * their words a few sentences at a time, each held as long as it takes to read, then the next. With Spoken
--     voicing the NPC, the words follow the voice instead, and Spoken's own buttons stand in for ours;
--   * what the quest asks of you, once the NPC has said their piece; the rewards (a choice among them is picked
--     with the controller's cursor or a click); and your answers under it all, beside your own portrait;
--   * Back, Pause, Next and Show all, to read at your own pace.
-- For the game's quest window (greeting, offer, progress, reward) and its gossip window.
--
-- How it stays out of the game's way (native is law; this window of ours is opt-in and experimental):
--   * the game's window keeps running, only made invisible under ours (ns.SetBlizzardFaded: never hidden,
--     moved or written to; Spoken and the game still see it open). A cover of ours over it takes the mouse,
--     so nothing invisible is clicked.
--   * the controller stays the game's: its cursor moves over the game's own buttons as always, and A, B and
--     the d-pad do what they always do there. Ours shows which answer that cursor is on (read from
--     SmartNavigation, never set), so you see what A will do.
--   * our reading buttons sit inside the game's window (a child of it that ignores its fading), so the game's
--     own cursor can reach them like any of its buttons (as the Transmog Sets tab's rows are reached), and no
--     key of the game's is taken.
--   * a click on an answer answers through the game's quest and gossip API (AcceptQuest, GetQuestReward,
--     C_GossipInfo.SelectOption...); the game then changes or closes its own window from its own events.
--   * anything that goes wrong gives the game's window back at once, as it was.
-- Cost: nothing while no NPC is talked to; while one is, a look a frame at where the words are.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local T = { running = false, rows = {}, items = {}, seen = {}, seenCount = 0, reached = false, opened = 0 }
ns.Talk = T

T.WIDTH = 600                  -- the window's width
T.PAD = 16                     -- room inside its edges
T.FACE = 76                    -- the NPC's face
T.YOU = 30                     -- your portrait, beside your answers
T.BOTTOM = 190                 -- its foot, this high over the bottom of the screen (over the action bars)
T.NAME, T.WORDS, T.SMALL = 16, 15, 12   -- text sizes
T.ROW = 24                     -- an answer's height
T.ITEM = 30                    -- a reward's side
T.PER_ROW = 8                  -- rewards in a row, at most
T.BUTTON_W, T.BUTTON_H = 64, 20
T.BEAT = 220                   -- a few sentences at a time: at most this many letters
T.PACE, T.BREATH = 17, 1.8     -- reading: letters a second, and this long besides,
T.MIN, T.MAX = 3, 14           -- within these (times your reading time: ns.ReadingTime)
T.FADE = 0.35                  -- the words fading in
T.LOOK = 0.1                   -- where the game's cursor is: looked at this often
T.TALK_ANIM, T.REST_ANIM = 60, 0
T.SEEN = 12                    -- buttons the game's cursor was seen on, kept for the debug report
T.WINDOWS = { gossip = "GossipFrame", quest = "QuestFrame" }
T.EVENTS = { "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_GREETING", "GOSSIP_SHOW",
             "QUEST_FINISHED", "GOSSIP_CLOSED", "QUEST_ITEM_UPDATE" }

T.GOLD = { 1, 0.82, 0.32 }
T.SAYS = { 0.93, 0.89, 0.78 }  -- what the NPC says: warm parchment, as the narrative's speakers
T.GREY = { 0.66, 0.66, 0.66 }
T.LIT = { 0.55, 0.82, 1 }      -- the answer the game's cursor (or the mouse) is on
T.OFF = { 0.45, 0.45, 0.45 }   -- an answer that cannot be given yet
T.ICON = {
    available = "Interface\\GossipFrame\\AvailableQuestIcon",
    active = "Interface\\GossipFrame\\ActiveQuestIcon",
    incomplete = "Interface\\GossipFrame\\IncompleteQuestIcon",
    gossip = "Interface\\GossipFrame\\GossipGossipIcon",
    npc = "Interface\\Icons\\INV_Misc_QuestionMark",
}

---------------------------------------------------------------------------
-- Small helpers
---------------------------------------------------------------------------
local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f = pcall(fn, ...)
    if ok then return a, b, c, d, e, f end
end
local function Num(v) v = ns.Plain(v); return type(v) == "number" and v or nil end
local function Str(v) v = ns.Plain(v); return (type(v) == "string" and v ~= "") and v or nil end
local function Call(name, ...) return Try(rawget(_G, name), ...) end
local function Game(name) return rawget(_G, name) end
local function Shown(f, on) if on then f:Show() else f:Hide() end end
-- The game's own word for something (in your language), else ours
local function Word(global, english) return Str(rawget(_G, global)) or english end
T.Word = Word

-- Text without the game's colour codes and textures, its spaces tidied: for comparing two texts
local function Clean(text)
    text = Str(text)
    if not text then return nil end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("[ \t\r\n]+", " ")
    text = text:gsub("^ ", ""):gsub(" $", "")
    return text ~= "" and text or nil
end
T.Clean = Clean

-- How many letters a text has (a letter of another script is several bytes)
local function Letters(text)
    return #(tostring(text or ""):gsub("[\128-\191]", ""))
end

---------------------------------------------------------------------------
-- The words, a few sentences at a time ("beats"), each held as long as it takes to read
---------------------------------------------------------------------------
-- The text's sentences: after . ! ? (and a closing quote) and a space, or after a full stop of Chinese or
-- Korean punctuation; a paragraph always ends one
local function Sentences(para)
    para = para:gsub("([%.!%?]+[\"')]*)[ \t\r\n]+", "%1\001")
    para = para:gsub("(\227\128\130)", "%1\001"):gsub("(\239\188\129)", "%1\001"):gsub("(\239\188\159)", "%1\001")
    local out = {}
    for s in (para .. "\001"):gmatch("(.-)\001") do
        s = s:gsub("^[ \t\r\n]+", ""):gsub("[ \t\r\n]+$", "")
        if s ~= "" then out[#out + 1] = s end
    end
    return out
end

-- A sentence too long for one beat, cut at a space before the limit (or, with no space, where a letter ends)
local function Cut(s, max)
    local out = {}
    while #s > max do
        local at = s:sub(1, max):match("^.*() ")
        if not at or at < max / 3 then
            at = max
            while at > 1 and s:byte(at + 1) and s:byte(at + 1) >= 128 and s:byte(at + 1) < 192 do at = at - 1 end
        end
        out[#out + 1] = s:sub(1, at):gsub("[ \t\r\n]+$", "")
        s = s:sub(at + 1):gsub("^[ \t\r\n]+", "")
    end
    if s ~= "" then out[#out + 1] = s end
    return out
end

function T.Beats(text, max)
    max = max or T.BEAT
    text = Str(text)
    if not text then return {} end
    text = text:gsub("\r", "")
    local beats = {}
    for para in (text .. "\n\n"):gmatch("(.-)\n[ \t\r\n]*\n") do
        para = para:gsub("[ \t\r\n]+", " "):gsub("^ ", ""):gsub(" $", "")
        if para ~= "" then
            local cur = nil
            for _, sentence in ipairs(Sentences(para)) do
                for _, piece in ipairs(Cut(sentence, max)) do
                    if cur and #cur + 1 + #piece <= max then
                        cur = cur .. " " .. piece
                    else
                        if cur then beats[#beats + 1] = cur end
                        cur = piece
                    end
                end
            end
            if cur then beats[#beats + 1] = cur end
        end
    end
    return beats
end

function T.Hold(beat)
    return ns.Clamp(T.BREATH + Letters(beat) / T.PACE, T.MIN, T.MAX) * (ns.ReadingTime and ns.ReadingTime() or 1)
end

---------------------------------------------------------------------------
-- What the game's window shows, read from the game's API: the page
--   { kind, window, name, title, text, objectives, rewards = { {name, icon, count, kind, index, choice} },
--     money, xp, rewardsHead, answers = { {text, icon, run, frame, leave, off, why} } }
---------------------------------------------------------------------------
local function GossipInfo() local g = Game("C_GossipInfo"); return type(g) == "table" and g or nil end

-- Which of the game's windows is open, and its page: "gossip", "greeting", "detail", "progress" or "reward"
function T.Which()
    if ns.ShownPlain(Game("GossipFrame")) then return "gossip", Game("GossipFrame") end
    local quest = Game("QuestFrame")
    if ns.ShownPlain(quest) then
        if ns.ShownPlain(Game("QuestFrameDetailPanel")) then return "detail", quest end
        if ns.ShownPlain(Game("QuestFrameProgressPanel")) then return "progress", quest end
        if ns.ShownPlain(Game("QuestFrameRewardPanel")) then return "reward", quest end
        if ns.ShownPlain(Game("QuestFrameGreetingPanel")) then return "greeting", quest end
    end
    return nil
end

local function Items(list, kind, count, choice)
    for i = 1, Num(count) or 0 do
        local name, icon, n, quality, usable = Call("GetQuestItemInfo", kind, i)
        list[#list + 1] = { name = Str(name), icon = Str(icon) or Num(icon) or T.ICON.npc, count = Num(n) or 1,
                            quality = Num(quality), usable = usable ~= false, kind = kind, index = i,
                            choice = choice or nil }
    end
end

local function Rewards(page)
    local list = {}
    local choices = Num(Call("GetNumQuestChoices")) or 0
    Items(list, "choice", choices, true)
    Items(list, "reward", Call("GetNumQuestRewards"))
    page.rewards, page.choices = list, choices
    page.money = Num(Call("GetRewardMoney"))
    page.xp = Num(Call("GetRewardXP"))
    if page.money == 0 then page.money = nil end
    if page.xp == 0 then page.xp = nil end
    page.rewardsHead = choices > 1 and Word("REWARD_CHOICES", L["Choose one of these rewards:"]) or Word("REWARDS", L["Rewards"])
end

-- The goodbye answer of each page: the game's button for it, and what it does
local function Goodbye(page, frame, run)
    page.answers[#page.answers + 1] = { text = Word("GOODBYE", L["Goodbye"]), run = run, frame = frame, leave = true }
end

local READ = {}

function READ.gossip(page)
    local GI = GossipInfo()
    page.text = GI and Str(Try(GI.GetText))
    for _, q in ipairs(GI and Try(GI.GetAvailableQuests) or {}) do
        local id = q.questID
        page.answers[#page.answers + 1] = { text = Str(q.title), icon = T.ICON.available,
                                            run = function() Try(GI.SelectAvailableQuest, id) end }
    end
    for _, q in ipairs(GI and Try(GI.GetActiveQuests) or {}) do
        local id = q.questID
        page.answers[#page.answers + 1] = { text = Str(q.title), icon = q.isComplete and T.ICON.active or T.ICON.incomplete,
                                            run = function() Try(GI.SelectActiveQuest, id) end }
    end
    for _, o in ipairs(GI and Try(GI.GetOptions) or {}) do
        local id, order = o.gossipOptionID, o.orderIndex
        page.answers[#page.answers + 1] = { text = Str(o.name), icon = Str(o.icon) or Num(o.icon) or T.ICON.gossip,
            run = function()
                if id and GI.SelectOption then Try(GI.SelectOption, id)
                elseif order and GI.SelectOptionByIndex then Try(GI.SelectOptionByIndex, order) end
            end }
    end
    local panel = Game("GossipFrame") and Game("GossipFrame").GreetingPanel
    Goodbye(page, panel and panel.GoodbyeButton or Game("GossipFrameGreetingGoodbyeButton"), function()
        if GI and GI.CloseGossip then Try(GI.CloseGossip) else Call("CloseGossip") end
    end)
end

function READ.greeting(page)
    page.text = Str(Call("GetGreetingText"))
    for i = 1, Num(Call("GetNumActiveQuests")) or 0 do
        page.answers[#page.answers + 1] = { text = Str(Call("GetActiveTitle", i)), icon = T.ICON.incomplete,
                                            run = function() Call("SelectActiveQuest", i) end }
    end
    for i = 1, Num(Call("GetNumAvailableQuests")) or 0 do
        page.answers[#page.answers + 1] = { text = Str(Call("GetAvailableTitle", i)), icon = T.ICON.available,
                                            run = function() Call("SelectAvailableQuest", i) end }
    end
    Goodbye(page, Game("QuestFrameGreetingGoodbyeButton"), function() Call("CloseQuest") end)
end

function READ.detail(page)
    page.title = Str(Call("GetTitleText"))
    page.text = Str(Call("GetQuestText"))
    page.objectives = Str(Call("GetObjectiveText"))
    Rewards(page)
    if ns.Yes(Call("QuestGetAutoAccept")) then
        page.answers[#page.answers + 1] = { text = Word("OKAY", L["Okay"]), frame = Game("QuestFrameAcceptButton"),
                                            run = function() Call("AcknowledgeAutoAcceptQuest") end }
        return
    end
    page.answers[#page.answers + 1] = { text = Word("ACCEPT", L["Accept"]), frame = Game("QuestFrameAcceptButton"),
                                        run = function() Call("AcceptQuest") end }
    page.answers[#page.answers + 1] = { text = Word("DECLINE", L["Decline"]), frame = Game("QuestFrameDeclineButton"),
                                        run = function() Call("DeclineQuest") end, leave = true }
end

function READ.progress(page)
    page.title = Str(Call("GetTitleText"))
    page.text = Str(Call("GetProgressText"))
    local list = {}
    Items(list, "required", Call("GetNumQuestItems"))
    page.rewards = list
    page.rewardsHead = #list > 0 and Word("TURN_IN_ITEMS", L["Required items:"]) or nil
    local ready = ns.Yes(Call("IsQuestCompletable"))
    page.answers[#page.answers + 1] = { text = Word("CONTINUE", L["Continue"]), frame = Game("QuestFrameCompleteButton"),
                                        run = function() Call("CompleteQuest") end, off = not ready }
    Goodbye(page, Game("QuestFrameGoodbyeButton"), function() Call("CloseQuest") end)
end

function READ.reward(page)
    page.title = Str(Call("GetTitleText"))
    page.text = Str(Call("GetRewardText"))
    Rewards(page)
    page.answers[#page.answers + 1] = { text = Word("COMPLETE_QUEST", L["Complete quest"]),
                                        frame = Game("QuestFrameCompleteQuestButton"), complete = true,
                                        run = function() T.Complete() end }
end

function T.Read(kind, window)
    local fill = READ[kind]
    if not fill then return nil end
    local page = { kind = kind, window = window, answers = {}, rewards = {} }
    page.name = Str(Try(UnitName, "npc"))
    fill(page)
    -- an answer the game gave no words for is left out (it could not be told from the others)
    local kept = {}
    for _, a in ipairs(page.answers) do
        if a.text then kept[#kept + 1] = a end
    end
    page.answers = kept
    return page
end

-- The reward you take: yours (a click), else the one the game's cursor picked in its window, else the only one
function T.Choice()
    local page = T.page
    if not page or (page.choices or 0) == 0 then return 0 end
    if T.choice then return T.choice end
    local info = Game("QuestInfoFrame")
    local game = info and Num(info.itemChoice)
    if game and game > 0 and game <= page.choices then return game end
    if page.choices == 1 then return 1 end
    return nil
end

function T.Complete()
    local choice = T.Choice()
    if not choice then
        T.Warn(L["Choose your reward first."])
        return false
    end
    Call("GetQuestReward", choice)
    return true
end

---------------------------------------------------------------------------
-- The frames: our window (under the screen, the mouse's), a cover over the game's invisible window, and the
-- reading buttons (inside the game's window, for its cursor)
---------------------------------------------------------------------------
local band, cover, dock, holder, driver
local measure                                        -- a hidden font string, to know how tall words will be

local function Paint(t, r, g, b, a) t:SetColorTexture(r, g, b, a); return t end

local function Height(fs, size, width, text)
    if text ~= nil then fs:SetText(text) end
    local h = Num(Try(fs.GetStringHeight, fs))
    if h and h > 0 then return math.ceil(h) end
    local plain = Clean(Try(fs.GetText, fs)) or ""
    local per = math.max(10, math.floor((width or 300) / (size * 0.55)))
    return math.max(1, math.ceil(Letters(plain) / per)) * (size + 4)
end
T.Height = Height

local function Portrait(parent, size)
    local p = CreateFrame("Frame", nil, parent)
    p:SetSize(size, size)
    Paint(p:CreateTexture(nil, "BACKGROUND"), 0, 0, 0, 0.8):SetAllPoints(p)
    p.tex = p:CreateTexture(nil, "ARTWORK")
    p.tex:SetPoint("TOPLEFT", p, "TOPLEFT", 1, -1)
    p.tex:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -1, 1)
    local ok, model = pcall(CreateFrame, "PlayerModel", nil, p)
    if ok and type(model) == "table" then
        model:SetPoint("TOPLEFT", p, "TOPLEFT", 1, -1)
        model:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -1, 1)
        model:Hide()
        p.model = model
    end
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                            { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = Paint(p:CreateTexture(nil, "OVERLAY"), T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.7)
        t:SetPoint(side[1], p, side[1])
        t:SetPoint(side[2], p, side[2])
        if side[3] then t:SetHeight(1) else t:SetWidth(1) end
    end
    return p
end

-- Draw a unit in a portrait: its 3D model where the game gives one (with model = true), else its flat portrait,
-- else an icon. Returns how it was drawn.
local function Draw(p, unit, model)
    local here = ns.Yes(Try(UnitExists, unit))
    if model and here and p.model and pcall(p.model.SetUnit, p.model, unit) then
        Try(p.model.SetPortraitZoom, p.model, 1)
        Try(p.model.SetCamDistanceScale, p.model, 1)
        p.model:Show()
        p.tex:Hide()
        p.from = "model"
        return p.from
    end
    if p.model then p.model:Hide() end
    p.tex:Show()
    if here and SetPortraitTexture and pcall(SetPortraitTexture, p.tex, unit) then
        p.tex:SetTexCoord(0, 1, 0, 1)
        p.from = "portrait"
        return p.from
    end
    p.tex:SetTexture(T.ICON.npc)
    p.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    p.from = "icon"
    return p.from
end

-- The NPC's lips move while their words come, and they stand at rest after
function T.Lips(talking)
    local p = band and band.face
    if not (p and p.from == "model" and p.model) or T.talking == talking then return end
    T.talking = talking
    Try(p.model.SetAnimation, p.model, talking and T.TALK_ANIM or T.REST_ANIM)
end

local function MakeButton(parent, text, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(T.BUTTON_W, T.BUTTON_H)
    Paint(b:CreateTexture(nil, "BACKGROUND"), 0.07, 0.06, 0.05, 0.9):SetAllPoints(b)
    local line = Paint(b:CreateTexture(nil, "BORDER"), 0.86, 0.7, 0.42, 0.7)
    line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    line:SetHeight(1)
    Paint(b:CreateTexture(nil, "HIGHLIGHT"), 1, 0.85, 0.5, 0.18):SetAllPoints(b)
    b.label = ns.FontString(b, 10, "CENTER")
    b.label:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.label:SetText(text)
    b:SetScript("OnClick", ns.Protect(onClick))
    return b
end

-- An answer: its icon and words, lit while the game's cursor (or the mouse) is on it; a click gives it
local function Row(i)
    local r = T.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, band)
    r:SetSize(10, T.ROW)
    r:EnableMouse(true)
    r.lit = Paint(r:CreateTexture(nil, "BACKGROUND"), T.LIT[1], T.LIT[2], T.LIT[3], 0.14)
    r.lit:SetAllPoints(r)
    r.lit:Hide()
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(16, 16)
    r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.text = ns.FontString(r, 14, "LEFT")
    r.text:SetPoint("LEFT", r, "LEFT", 28, 0)
    r.key = ns.FontString(r, 14, "RIGHT")
    r.key:SetPoint("RIGHT", r, "LEFT", -4, 0)
    r:SetScript("OnEnter", ns.Protect(function() T.hover = i; T.Mirror(true) end))
    r:SetScript("OnLeave", ns.Protect(function() if T.hover == i then T.hover = nil end; T.Mirror(true) end))
    r:SetScript("OnMouseUp", ns.Protect(function(_, button)
        if button == "RightButton" then return end
        T.Answer(i)
    end))
    T.rows[i] = r
    return r
end

-- A reward: its icon and how many; a choice among them is picked with a click (or the game's cursor)
local function Item(i)
    local it = T.items[i]
    if it then return it end
    it = CreateFrame("Frame", nil, band)
    it:SetSize(T.ITEM, T.ITEM)
    it:EnableMouse(true)
    Paint(it:CreateTexture(nil, "BACKGROUND"), 0, 0, 0, 0.8):SetAllPoints(it)
    it.icon = it:CreateTexture(nil, "ARTWORK")
    it.icon:SetPoint("TOPLEFT", it, "TOPLEFT", 1, -1)
    it.icon:SetPoint("BOTTOMRIGHT", it, "BOTTOMRIGHT", -1, 1)
    it.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    it.lit = Paint(it:CreateTexture(nil, "OVERLAY"), T.LIT[1], T.LIT[2], T.LIT[3], 0.35)
    it.lit:SetAllPoints(it)
    it.lit:Hide()
    it.count = ns.FontString(it, 10, "RIGHT")
    it.count:SetPoint("BOTTOMRIGHT", it, "BOTTOMRIGHT", -2, 2)
    it:SetScript("OnEnter", ns.Protect(function(self)
        local r = self.reward
        if not r or not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        if not Try(GameTooltip.SetQuestItem, GameTooltip, r.kind, r.index) then
            GameTooltip:SetText(r.name or "")
        end
        GameTooltip:Show()
    end))
    it:SetScript("OnLeave", ns.Protect(function() if GameTooltip then GameTooltip:Hide() end end))
    it:SetScript("OnMouseUp", ns.Protect(function(self)
        local r = self.reward
        if r and r.choice then T.choice = r.index; T.Mirror(true) end
    end))
    T.items[i] = it
    return it
end

local function Build()
    if band then return end
    holder = CreateFrame("Frame")                     -- (where the reading buttons wait between talks)
    holder:Hide()
    band = CreateFrame("Frame", "ControllerCamHUD_Talk", UIParent)
    band:SetFrameStrata("DIALOG")
    band:SetFrameLevel(20)
    band:SetSize(T.WIDTH, 200)
    band:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, T.BOTTOM)
    band:EnableMouse(true)
    band:Hide()
    local shade = band:CreateTexture(nil, "BACKGROUND")
    shade:SetTexture(ns.media.soft)
    shade:SetVertexColor(0, 0, 0, 1)
    shade:SetAlpha(0.78)
    shade:SetPoint("TOPLEFT", band, "TOPLEFT", -60, 30)
    shade:SetPoint("BOTTOMRIGHT", band, "BOTTOMRIGHT", 60, -30)
    band.face = Portrait(band, T.FACE)
    band.face:SetPoint("TOPLEFT", band, "TOPLEFT", T.PAD, -T.PAD)
    band.name = ns.FontString(band, T.NAME, "LEFT")
    band.name:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    band.title = ns.FontString(band, T.SMALL, "LEFT")
    band.title:SetTextColor(T.GREY[1], T.GREY[2], T.GREY[3])
    band.title:SetPoint("LEFT", band.name, "RIGHT", 10, 0)
    band.words = ns.FontString(band, T.WORDS, "LEFT")
    band.words:SetTextColor(T.SAYS[1], T.SAYS[2], T.SAYS[3])
    if band.words.SetWordWrap then band.words:SetWordWrap(true) end
    if band.words.SetSpacing then band.words:SetSpacing(3) end
    if band.words.SetJustifyV then band.words:SetJustifyV("TOP") end
    band.dots = ns.FontString(band, 10, "LEFT")
    band.taskHead = ns.FontString(band, T.SMALL, "LEFT")
    band.taskHead:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    band.task = ns.FontString(band, 13, "LEFT")
    if band.task.SetWordWrap then band.task:SetWordWrap(true) end
    band.rewardsHead = ns.FontString(band, T.SMALL, "LEFT")
    band.rewardsHead:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    band.coin = ns.FontString(band, T.SMALL, "LEFT")
    band.line = Paint(band:CreateTexture(nil, "BORDER"), T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.25)
    band.line:SetHeight(1)
    band.you = Portrait(band, T.YOU)
    band.warn = ns.FontString(band, T.SMALL, "LEFT")
    band.warn:SetTextColor(1, 0.45, 0.3)
    measure = ns.FontString(band, T.WORDS, "LEFT")
    if measure.SetWordWrap then measure:SetWordWrap(true) end
    if measure.SetSpacing then measure:SetSpacing(3) end
    measure:SetAlpha(0)
    measure:Hide()

    -- the mouse's cover over the game's invisible window (its size is the window's, while it is open)
    cover = CreateFrame("Frame", nil, UIParent)
    cover:SetFrameStrata("DIALOG")
    cover:SetFrameLevel(5)
    cover:EnableMouse(true)
    if cover.EnableMouseWheel then cover:EnableMouseWheel(true) end
    cover:Hide()

    -- the reading buttons: ours, and Spoken's where it voices the NPC (TalkSpoken.lua). Inside the game's window
    -- while it is open, so its cursor reaches them; they ignore the window's fading.
    dock = CreateFrame("Frame", nil, holder)
    dock:SetSize(4 * T.BUTTON_W + 3 * 4, T.BUTTON_H)
    Try(dock.SetIgnoreParentAlpha, dock, true)
    dock.ours = {
        MakeButton(dock, L["Back"], function() T.Back() end),
        MakeButton(dock, L["Pause"], function() T.Pause() end),
        MakeButton(dock, L["Next"], function() T.Next() end),
        MakeButton(dock, L["Show all"], function() T.All() end),
    }
    for i, b in ipairs(dock.ours) do
        b:SetPoint("LEFT", dock, "LEFT", (i - 1) * (T.BUTTON_W + 4), 0)
    end
    T.band, T.cover, T.dock = band, cover, dock          -- (for the self-check and the tests)
end

---------------------------------------------------------------------------
-- Laying the page out: top to bottom, the face and name, the words (as tall as the longest beat, so nothing
-- moves as they change), what the quest asks, the rewards, and your answers
---------------------------------------------------------------------------
local function Glyph(key) return ns.KeyText and ns.KeyText(key, 14) or "" end

function T.Layout()
    local page = T.page
    local left = T.PAD + T.FACE + 14
    local wide = T.WIDTH - left - T.PAD
    local y = -T.PAD

    band.name:ClearAllPoints()
    band.name:SetPoint("TOPLEFT", band, "TOPLEFT", left, y)
    band.name:SetText(page.name or "")
    band.title:SetText(page.title or "")
    y = y - (T.NAME + 10)

    -- the words: as tall as the tallest beat (all of it once Show all is pressed)
    band.words:ClearAllPoints()
    band.words:SetPoint("TOPLEFT", band, "TOPLEFT", left, y)
    band.words:SetWidth(wide)
    measure:SetWidth(wide)
    local tall = 0
    if T.all then
        tall = Height(measure, T.WORDS, wide, table.concat(T.beats, "\n\n"))
    else
        for _, beat in ipairs(T.beats) do tall = math.max(tall, Height(measure, T.WORDS, wide, beat)) end
    end
    tall = math.max(tall, T.WORDS + 4)
    band.words:SetHeight(tall)
    y = y - tall - 6
    band.dots:ClearAllPoints()
    band.dots:SetPoint("TOPLEFT", band, "TOPLEFT", left, y)
    y = y - 14

    -- what the quest asks of you (kept room for, shown once the NPC has said their piece)
    if page.objectives then
        y = y - 6
        band.taskHead:ClearAllPoints()
        band.taskHead:SetPoint("TOPLEFT", band, "TOPLEFT", left, y)
        band.taskHead:SetText(Word("QUEST_OBJECTIVES", L["Quest Objectives"]))
        band.taskHead:Show()
        y = y - (T.SMALL + 6)
        band.task:ClearAllPoints()
        band.task:SetPoint("TOPLEFT", band, "TOPLEFT", left, y)
        band.task:SetWidth(wide)
        local h = Height(band.task, 13, wide, page.objectives)
        band.task:SetHeight(h)
        band.task:Show()
        y = y - h - 4
    else
        band.taskHead:Hide()
        band.task:Hide()
    end

    -- the rewards (or what the NPC wants handed over)
    local shown = 0
    if page.rewardsHead and (#page.rewards > 0 or page.money or page.xp) then
        y = y - 8
        band.rewardsHead:ClearAllPoints()
        band.rewardsHead:SetPoint("TOPLEFT", band, "TOPLEFT", left, y)
        band.rewardsHead:SetText(page.rewardsHead)
        band.rewardsHead:Show()
        y = y - (T.SMALL + 6)
        for i, r in ipairs(page.rewards) do
            local it = Item(i)
            it.reward = r
            local col, line = (i - 1) % T.PER_ROW, math.floor((i - 1) / T.PER_ROW)
            it:ClearAllPoints()
            it:SetPoint("TOPLEFT", band, "TOPLEFT", left + col * (T.ITEM + 6), y - line * (T.ITEM + 6))
            it.icon:SetTexture(r.icon)
            if r.usable then it.icon:SetVertexColor(1, 1, 1) else it.icon:SetVertexColor(1, 0.3, 0.3) end
            it.count:SetText(r.count > 1 and tostring(r.count) or "")
            it:Show()
            shown = i
        end
        if shown > 0 then y = y - (math.floor((shown - 1) / T.PER_ROW) + 1) * (T.ITEM + 6) end
        local coin = {}
        if page.money and ns.Money then coin[#coin + 1] = ns.Money(page.money) end
        if page.xp then coin[#coin + 1] = L["%d experience"]:format(page.xp) end
        if #coin > 0 then
            band.coin:ClearAllPoints()
            band.coin:SetPoint("TOPLEFT", band, "TOPLEFT", left, y)
            band.coin:SetText(table.concat(coin, "   "))
            band.coin:Show()
            y = y - (T.SMALL + 6)
        else
            band.coin:Hide()
        end
    else
        band.rewardsHead:Hide()
        band.coin:Hide()
    end
    for i = shown + 1, #T.items do T.items[i]:Hide(); T.items[i].reward = nil end

    -- your answers, beside your portrait
    y = math.min(y, -(T.PAD + T.FACE)) - 10
    band.line:ClearAllPoints()
    band.line:SetPoint("TOPLEFT", band, "TOPLEFT", T.PAD, y)
    band.line:SetPoint("TOPRIGHT", band, "TOPRIGHT", -T.PAD, y)
    y = y - 8
    band.you:ClearAllPoints()
    band.you:SetPoint("TOPRIGHT", band, "TOPLEFT", left - 30, y)
    Draw(band.you, "player", false)
    for i, a in ipairs(page.answers) do
        local r = Row(i)
        r.answer = a
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", band, "TOPLEFT", left - 6, y)
        r:SetWidth(wide + 6)
        r.icon:SetTexture(a.icon or nil)
        if a.icon then r.icon:Show() else r.icon:Hide() end
        r.text:SetText(a.text)
        r:Show()
        y = y - T.ROW
    end
    for i = #page.answers + 1, #T.rows do T.rows[i]:Hide(); T.rows[i].answer = nil end
    band.warn:ClearAllPoints()
    band.warn:SetPoint("TOPLEFT", band, "TOPLEFT", left, y - 2)
    band.warn:SetText("")
    y = y - (T.SMALL + 4)
    band:SetHeight(-y + T.PAD - 4)
    T.Mirror(true)
end

function T.Warn(text)
    if band then band.warn:SetText(text or "") end
end

---------------------------------------------------------------------------
-- Pacing: a beat fades in, is held as long as it takes to read, and the next follows. With Spoken voicing the
-- NPC (TalkSpoken.lua) the beat is where the voice is.
---------------------------------------------------------------------------
local function Dots()
    local n = #T.beats
    if n <= 1 or T.all then return "" end
    local out = {}
    for i = 1, n do out[i] = i == T.beat and "|cffffd152o|r" or (i < T.beat and "|cff9a8f78o|r" or "|cff555555o|r") end
    return table.concat(out, " ")
end

function T.ShowBeat(fade)
    if not band then return end
    local text = T.all and table.concat(T.beats, "\n\n") or (T.beats[T.beat] or "")
    band.words:SetText(text)
    band.words:SetAlpha(fade and not ns.Calm() and 0 or 1)
    band.dots:SetText(Dots())
    T.fading = fade and not ns.Calm() and 0 or nil
    -- what the quest asks shows once the NPC has said their piece
    local said = T.all or T.beat >= #T.beats
    if T.page and T.page.objectives then
        band.taskHead:SetAlpha(said and 1 or 0)
        band.task:SetAlpha(said and 1 or 0)
    end
    if fade then T.Lips(true) end
end

function T.Go(beat)
    beat = ns.Clamp(beat, 1, math.max(1, #T.beats))
    local changed = beat ~= T.beat
    T.beat, T.t = beat, 0
    T.ShowBeat(changed)
end

function T.Back()
    local S = ns.TalkSpoken
    if T.voiced and S then return S.Previous() end
    if T.all then T.all = false; T.Layout() end
    T.Go(T.beat - 1)
end

function T.Next()
    local S = ns.TalkSpoken
    if T.voiced and S then return S.Skip() end
    if T.beat < #T.beats then T.Go(T.beat + 1) else T.All() end
end

function T.Pause()
    local S = ns.TalkSpoken
    if T.voiced and S then return S.Pause() end
    T.paused = not T.paused
    T.Buttons()
end

function T.All()
    if T.all then return end
    T.all, T.paused = true, false
    T.Layout()
    T.ShowBeat(false)
    T.Buttons()
end

-- Our reading buttons, or Spoken's where it voices the NPC; each greyed while it can do nothing
function T.Buttons()
    if not dock then return end
    local S = ns.TalkSpoken
    local spoken = T.voiced and S and S.Controls(dock)
    for _, b in ipairs(dock.ours) do Shown(b, not spoken) end
    if S and S.ShowControls then S.ShowControls(spoken and true or false) end
    if spoken then return end
    local back, pause, nextB, all = unpack(dock.ours)
    back:SetEnabled(T.beat > 1 or T.all)
    back:SetAlpha((T.beat > 1 or T.all) and 1 or 0.45)
    pause.label:SetText(T.paused and L["Resume"] or L["Pause"])
    pause:SetEnabled(not T.all and #T.beats > 1)
    pause:SetAlpha((not T.all and #T.beats > 1) and 1 or 0.45)
    nextB:SetEnabled(not T.all)
    nextB:SetAlpha(not T.all and 1 or 0.45)
    all:SetEnabled(not T.all and #T.beats > 1)
    all:SetAlpha((not T.all and #T.beats > 1) and 1 or 0.45)
end

-- Each frame while a window is open: the words' pace (or the voice's), and where the game's cursor is
function T.Tick(dt)
    if not T.page then return end
    if T.fading then
        T.fading = T.fading + dt
        local k = math.min(1, T.fading / T.FADE)
        band.words:SetAlpha(k)
        if k >= 1 then T.fading = nil end
    end
    local S = ns.TalkSpoken
    local clip, progress = nil, nil
    if S and S.Voice then clip, progress = S.Voice() end
    local voiced = clip ~= nil
    if voiced ~= T.voiced then
        T.voiced = voiced
        T.Buttons()
    end
    if voiced then
        T.heard = true
        if progress and not T.all and #T.beats > 1 then
            -- the beat the voice is in: by how far through the words it is
            local total, at = 0, 0
            for _, b in ipairs(T.beats) do total = total + Letters(b) end
            local want = progress * total
            local beat = #T.beats
            for i, b in ipairs(T.beats) do
                at = at + Letters(b)
                if want < at then beat = i; break end
            end
            if beat ~= T.beat then T.Go(beat) end
        end
        T.Lips(Try(S.Speaking) and true or false)
    elseif not T.all then
        T.t = (T.t or 0) + dt
        local hold = T.Hold(T.beats[T.beat] or "")
        T.Lips(T.t < math.min(hold, 2.4))
        if T.heard then
            -- the voice is done: everything it said stays to be read
            T.heard = false
            if T.beat < #T.beats then T.Go(#T.beats) end
        elseif not T.paused and T.t >= hold and T.beat < #T.beats then
            T.Go(T.beat + 1)
        end
    end
    T.since = (T.since or 0) + dt
    if T.since >= T.LOOK then
        T.since = 0
        T.Mirror()
    end
end

---------------------------------------------------------------------------
-- The game's cursor: the answer (or reward) it is on is lit in ours, with the controller's A beside it
---------------------------------------------------------------------------
local function CursorButton()
    local nav = Game("SmartNavigation")
    if type(nav) ~= "table" or type(nav.GetCurrentButton) ~= "function" then return nil end
    if type(nav.IsCursorHidden) == "function" then
        local ok, hidden = pcall(nav.IsCursorHidden, nav)
        if not ok or ns.IsSecret(hidden) or hidden then return nil end
    end
    local ok, button = pcall(nav.GetCurrentButton, nav)
    if ok and type(button) == "table" then return button end
end
T.CursorButton = CursorButton

-- A button's words, as its own text or its Name's (a reward's)
local function ButtonWords(b)
    if type(b) ~= "table" then return nil end
    local t = Try(b.GetText, b)
    if type(t) ~= "string" and type(b.Name) == "table" then t = Try(b.Name.GetText, b.Name) end
    return Clean(t)
end

local function Note(b)
    local key = Str(Try(b.GetName, b)) or ButtonWords(b) or "a button"
    if not T.seen[key] and T.seenCount < T.SEEN then
        T.seen[key], T.seenCount = true, T.seenCount + 1
    end
end

function T.Mirror(now)
    local page = T.page
    if not (page and band) then return end
    local cursor = CursorButton()
    local words = cursor and ButtonWords(cursor)
    if cursor then
        Note(cursor)
        local f = cursor                                -- one of our reading buttons (or Spoken's, in our dock)
        for _ = 1, 4 do
            if type(f) ~= "table" then break end
            if rawequal(f, dock) then T.reached = true; break end
            f = Try(f.GetParent, f)
        end
    end
    local pad = ns.IsGamepadUI and ns.IsGamepadUI()
    for i, r in ipairs(T.rows) do
        local a = r.answer
        if a then
            local on = T.hover == i or (cursor ~= nil and (rawequal(cursor, a.frame) or (words ~= nil and words == Clean(a.text))))
            local color = a.off and T.OFF or (on and T.LIT or (a.leave and T.GREY or T.SAYS))
            r.text:SetTextColor(color[1], color[2], color[3])
            Shown(r.lit, on and true or false)
            r.key:SetText(pad and (on and Glyph("PAD1") or (a.leave and Glyph("PAD2")) or "") or "")
        end
    end
    local choice = T.Choice()
    for _, it in ipairs(T.items) do
        local rw = it.reward
        if rw then
            local on = rw.choice and choice == rw.index
            if cursor and not on then
                on = rawequal(cursor, Game("QuestInfoRewardsFrameQuestInfoItem" .. rw.index))
                    or (words ~= nil and rw.name ~= nil and words == Clean(rw.name))
            end
            Shown(it.lit, on and true or false)
        end
    end
end

-- An answer given with the mouse: through the game's API, as its own button would
function T.Answer(i)
    local a = T.page and T.page.answers[i]
    if not a then return false end
    if a.off then
        T.Warn(a.why or "")
        return false
    end
    T.answered = (T.answered or 0) + 1
    a.run()
    return true
end

---------------------------------------------------------------------------
-- Opening and closing with the game's window
---------------------------------------------------------------------------
-- Give the game's window back as it was, and put ours away
function T.GiveBack()
    for _, name in pairs(T.WINDOWS) do
        if ns.IsBlizzardFaded(name) then ns.SetBlizzardFaded(name, false) end
    end
    if band then band:Hide() end
    if cover then cover:Hide() end
    if dock then
        dock:SetParent(holder)
        dock:ClearAllPoints()
        dock:Hide()
    end
    T.Lips(false)
    T.page, T.window, T.hover, T.voiced = nil, nil, nil, false
    local S = ns.TalkSpoken
    if S and S.ShowControls then S.ShowControls(false) end
end

function T.Open(kind, window)
    Build()
    local page = T.Read(kind, window)
    if not page or (not page.text and #page.answers <= 1) then       -- nothing to talk about: the game's own
        T.GiveBack()
        return false
    end
    local same = T.page and T.page.kind == page.kind and T.page.text == page.text and T.page.name == page.name
    T.page, T.window = page, window
    if not same then
        T.beats = T.Beats(page.text)
        if #T.beats == 0 then T.beats = { "" } end
        T.beat, T.t, T.all, T.paused, T.choice, T.heard = 1, 0, false, false, nil, false
        T.talking = nil
        T.opened = T.opened + 1
    end
    -- the game's window: invisible, the mouse kept off it; ours over it
    for k, name in pairs(T.WINDOWS) do
        ns.SetBlizzardFaded(name, rawequal(Game(name), window))
    end
    cover:ClearAllPoints()
    cover:SetAllPoints(window)
    cover:Show()
    Draw(band.face, "npc", true)
    band:Show()
    dock:SetParent(window)
    dock:SetFrameStrata("DIALOG")
    dock:SetFrameLevel(40)
    dock:ClearAllPoints()
    dock:SetPoint("TOPRIGHT", band, "TOPRIGHT", -T.PAD, -T.PAD + 2)
    dock:Show()
    T.Layout()
    T.ShowBeat(not same)
    T.Buttons()
    T.Warn("")
    return true
end

-- What the driver does: follow the game's window, page by page, until it closes
local function Follow(dt)
    local kind, window = T.Which()
    if not T.running or not kind then
        if T.page then T.GiveBack() end
        if not kind then T.left = nil end
        driver:Hide()
        return
    end
    if T.left == kind and not T.want then driver:Hide(); return end
    if T.want or not T.page or T.page.kind ~= kind or not rawequal(T.window, window) then
        T.want = nil
        if not T.Open(kind, window) then
            T.left = kind                       -- left to the game; the next page or window asks again
            driver:Hide()
            return
        end
        T.left = nil
    end
    T.Tick(dt)
end

local function OnUpdate(_, dt)
    local ok, err = pcall(Follow, dt)
    if not ok then
        ns.Error("quest talk: " .. tostring(err))
        T.broken = (T.broken or 0) + 1
        T.left, T.want = T.Which(), nil                -- (not tried again on this page: it is the game's now)
        pcall(T.GiveBack)
        driver:Hide()
    end
end

local function OnEvent(_, event)
    if not T.running then return end
    if event == "QUEST_FINISHED" or event == "GOSSIP_CLOSED" then
        driver:Show()                            -- (it gives the window back once the game's is gone)
        return
    end
    T.want = event
    driver:Show()
end

function T.Describe()
    local seen = {}
    for k in pairs(T.seen) do seen[#seen + 1] = k end
    table.sort(seen)
    local S = ns.TalkSpoken
    return ("on %s; talked %d times, %d answers clicked, %d failures; open %s (%s), beat %s of %s%s; reading buttons %s, the game's cursor reached them %s; cursor seen on: %s; spoken: %s"):format(
        tostring(T.running), T.opened, T.answered or 0, T.broken or 0, T.page and T.page.kind or "no",
        T.window and (Str(Try(T.window.GetName, T.window)) or "?") or "-", tostring(T.beat or "-"),
        tostring(T.beats and #T.beats or "-"), T.voiced and ", voiced" or "",
        (dock and dock.SetIgnoreParentAlpha) and "inside the window" or "missing", tostring(T.reached),
        #seen > 0 and table.concat(seen, ", ") or "nothing yet", S and S.Describe and S.Describe() or "-")
end

function T:Apply(run)
    local want = run and ns.db.questTalk and true or false
    if not driver then
        driver = CreateFrame("Frame")
        driver:Hide()
        driver:SetScript("OnUpdate", OnUpdate)
        driver:SetScript("OnEvent", ns.Protect(OnEvent))
    end
    if want and not self.running then
        self.running = true
        for _, e in ipairs(T.EVENTS) do pcall(driver.RegisterEvent, driver, e) end
        if T.Which() then driver:Show() end
    elseif not want and self.running then
        self.running = false
        driver:UnregisterAllEvents()
        driver:Hide()
        T.GiveBack()
    end
    local S = ns.TalkSpoken
    if S and S.Apply then S.Apply(want) end
    if not self.listed and ns.Debug and type(ns.Debug.SECTIONS) == "table" then      -- (in the debug reports)
        self.listed = true
        table.insert(ns.Debug.SECTIONS, { "quest talk", function() return { T.Describe() } end })
    end
end

ns.RegisterCheck(function(row, run, db)
    if run and db.questTalk then
        row("quest talk follows the quest and gossip windows", T.running)
        row("quest talk leaves the game's windows as they were while none is open",
            T.page ~= nil or (not ns.IsBlizzardFaded("QuestFrame") and not ns.IsBlizzardFaded("GossipFrame")))
    else
        row("quest talk is off", not T.running and T.page == nil)
    end
end)

ns.RegisterModule("questTalk", T)

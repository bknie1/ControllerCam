-- ControllerCam HUD: quest talk. Talking to an NPC becomes a scene, as in a film:
--   * you stand on the left, with your party behind you (those near enough to be seen), and the NPC stands on
--     the right: the game's own 3D models of you all, turned to face each other. The NPC's lips move while
--     they speak, and yours move as you answer;
--   * between you, what they say, a few sentences at a time, each held as long as it takes to read. With
--     Spoken voicing them, the words follow the voice instead. What the quest asks of you and what it pays
--     show once they have said their piece; a choice of rewards is picked with the controller's cursor or a
--     click;
--   * under that, your answers, as your own thoughts, trailing back to you. The one the controller's cursor
--     is on is lit, with the A button beside it;
--   * Back, Pause, Next and Show all, to read at your own pace. While Spoken speaks the NPC's words they
--     drive Spoken's voice: Back plays the line before, Pause pauses it, Next skips it.
-- For the game's quest window (greeting, offer, progress, reward) and its gossip window. Spoken's own words on
-- screen are Spoken's to show or not: with its "Voice only" style it draws nothing, and the scene is ours.
--
-- How it stays out of the game's way (native is law; this window of ours is opt-in and experimental):
--   * the game's window keeps running, only made invisible under ours (ns.SetBlizzardFaded: never hidden,
--     moved or written to; Spoken and the game still see it open). A cover of ours over it takes the mouse,
--     so nothing invisible is clicked.
--   * the controller stays the game's: its cursor moves over the game's own buttons as always, and A, B and
--     the d-pad do what they always do there. Ours shows which answer that cursor is on (read from
--     SmartNavigation, never set), so you see what A will do, and the game's arrow fades while ours shows it.
--     Should the game let an A or B on one of our answers fall (nothing happens at all), that answer is given
--     through the game's API, as a click would give it; the buttons are only watched, never bound.
--   * mouse and keyboard: a click on an answer or a reward works as on the game's window; the keyboard is the
--     game's (Escape closes its window, and the scene with it).
--   * our reading buttons sit inside the game's window (a child of it that ignores its fading), so the game's
--     own cursor can reach them like any of its buttons, and no key of the game's is taken.
--   * a click on an answer answers through the game's quest and gossip API (AcceptQuest, GetQuestReward,
--     C_GossipInfo.SelectOption...); the game then changes or closes its own window from its own events.
--   * anything that goes wrong gives the game's window back at once, as it was.
-- Cost: nothing while no NPC is talked to; while one is, a look a frame at where the words are.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local T = { running = false, rows = {}, items = {}, seen = {}, seenCount = 0, reached = false, opened = 0,
            events = 0, held = {}, log = {} }
ns.Talk = T

T.COL = 560                    -- the conversation's width, between you and the NPC
T.THINK = 470                  -- your answers' width (under the NPC's words, nearer you)
T.PAD = 16                     -- room inside a panel's edges
T.BOTTOM = 120                 -- the conversation's foot, this high over the bottom of the screen
T.GAP = 30                     -- between the NPC's words and your answers (the reading buttons sit there)
T.FIGURE_W, T.FIGURE_H = 300, 440   -- you and the NPC, full length
T.PARTY_W, T.PARTY_H = 220, 330     -- your party, smaller, behind you
T.PARTY_STEP = 120             -- each one further back
T.FEET = 24                    -- where everyone stands, over the bottom of the screen
T.OVERLAP = 60                 -- how far the figures stand in behind the conversation
T.FACING = 0.55                -- how far you and the NPC turn to each other (radians)
T.SHADE = 0.62                 -- the dark under the scene: this much of the screen's height
T.ENTER = 0.3                  -- the scene fading in
T.YOU_SAY = 1.4                -- your lips move this long when you answer
T.NAME, T.WORDS, T.SMALL = 17, 15, 12   -- text sizes
T.ROW = 24                     -- an answer's height
T.ITEM = 30                    -- a reward's side
T.PER_ROW = 2                  -- rewards in a row, as the game's window has them (T.Grid reads its own)
T.TIP_ROOM = 300               -- the room a reward's preview needs beside the panel
T.BUTTON_W, T.BUTTON_H = 64, 20
T.BEAT = 220                   -- a few sentences at a time: at most this many letters
T.PACE, T.BREATH = 17, 1.8     -- reading: letters a second, and this long besides,
T.MIN, T.MAX = 3, 14           -- within these (times your reading time: ns.ReadingTime)
T.FADE = 0.35                  -- the words fading in
T.LOOK = 0.1                   -- where the game's cursor is: looked at this often
T.TALK_ANIM, T.REST_ANIM = 60, 0
T.SEEN = 12                    -- buttons the game's cursor was seen on, kept for the debug report
T.PARTY = 4
T.WINDOWS = { gossip = "GossipFrame", quest = "QuestFrame" }
T.EVENTS = { "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_GREETING", "GOSSIP_SHOW",
             "QUEST_FINISHED", "GOSSIP_CLOSED", "QUEST_ITEM_UPDATE", "QUEST_ACCEPTED" }

T.GOLD = { 1, 0.82, 0.32 }
T.SAYS = { 0.93, 0.89, 0.78 }  -- what the NPC says: warm parchment, as the narrative's speakers
T.THINKS = { 0.84, 0.89, 0.96 }-- what you might say: cool, your own thoughts
T.YOURS = { 0.55, 0.7, 0.9 }   -- your panel's edge and your name
T.GREY = { 0.66, 0.66, 0.66 }
T.LIT = { 0.55, 0.82, 1 }      -- the answer the game's cursor (or the mouse) is on
T.OFF = { 0.45, 0.45, 0.45 }   -- an answer that cannot be given yet
T.SAY_FILL = { 0.08, 0.06, 0.04, 0.9 }
T.THINK_FILL = { 0.04, 0.05, 0.08, 0.88 }
T.DISC = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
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
                            choice = choice or nil, key = kind .. ":" .. i, item = true }
    end
end

-- The currencies a quest pays (the game's own call for them, where this client has it)
local function Currencies(list)
    for i = 1, Num(Call("GetNumRewardCurrencies")) or 0 do
        local name, icon, n = Call("GetQuestCurrencyInfo", "reward", i)
        local offer = Game("C_QuestOffer")
        if not name and type(offer) == "table" then
            local info = Try(offer.GetQuestRewardCurrencyInfo, "reward", i)
            if type(info) == "table" then name, icon, n = info.name, info.texture, info.totalRewardAmount end
        end
        if Str(name) then
            list[#list + 1] = { name = Str(name), icon = Str(icon) or Num(icon) or T.ICON.npc, count = Num(n) or 1,
                                usable = true, kind = "currency", index = i, key = "currency:" .. i }
        end
    end
end

-- The spells a quest teaches: by the newer call (spell ids for the quest) or the older one (one at a time)
local function Spells(list)
    local QI, quest = Game("C_QuestInfoSystem"), Num(Call("GetQuestID"))
    if type(QI) == "table" and quest and type(QI.GetQuestRewardSpells) == "function" then
        for _, id in ipairs(Try(QI.GetQuestRewardSpells, quest) or {}) do
            local info = Try(QI.GetQuestRewardSpellInfo, quest, id)
            info = type(info) == "table" and info or {}
            local name = Str(info.name) or Str(Call("GetSpellInfo", id))
            if name then
                list[#list + 1] = { name = name, icon = Str(info.texture) or Num(info.texture) or T.ICON.npc, count = 1,
                                    usable = true, kind = "spell", spellID = Num(id), key = "spell:" .. tostring(id) }
            end
        end
        return
    end
    local n = Num(Call("GetNumRewardSpells"))
    for i = 1, n or 1 do
        local icon, name, _, _, _, _, _, _, id = Call("GetRewardSpell", n and i or nil)
        if Str(name) then
            list[#list + 1] = { name = Str(name), icon = Str(icon) or Num(icon) or T.ICON.npc, count = 1, usable = true,
                                kind = "spell", index = i, spellID = Num(id), key = "spell:" .. i }
        end
    end
end

-- A profession's skill points, and honor
local function Points(list)
    local name, icon, points = Call("GetRewardSkillPoints")
    if Str(name) and (Num(points) or 0) > 0 then
        list[#list + 1] = { name = Str(name), icon = Str(icon) or Num(icon) or T.ICON.npc, count = 1, usable = true,
                            kind = "skill", key = "skill", lines = { ("+%d %s"):format(Num(points), Str(name)) } }
    end
    local honor = Num(Call("GetRewardHonor")) or 0
    if honor > 0 then
        local side = Str(Call("UnitFactionGroup", "player")) == "Horde" and "Horde" or "Alliance"
        local word = Word("HONOR", L["Honor"])
        list[#list + 1] = { name = word, icon = "Interface\\PVPFrame\\PVP-Currency-" .. side, count = honor,
                            usable = true, kind = "honor", key = "honor", lines = { ("%d %s"):format(honor, word) } }
    end
end

local function Rewards(page)
    local list = {}
    local choices = Num(Call("GetNumQuestChoices")) or 0
    Items(list, "choice", choices, true)
    Items(list, "reward", Call("GetNumQuestRewards"))
    Spells(list)
    Currencies(list)
    Points(list)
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
        page.answers[#page.answers + 1] = { text = Str(q.title), icon = T.ICON.available, key = "avail:" .. tostring(id),
                                            run = function() Try(GI.SelectAvailableQuest, id) end }
    end
    for _, q in ipairs(GI and Try(GI.GetActiveQuests) or {}) do
        local id = q.questID
        page.answers[#page.answers + 1] = { text = Str(q.title), icon = q.isComplete and T.ICON.active or T.ICON.incomplete,
                                            key = "active:" .. tostring(id),
                                            run = function() Try(GI.SelectActiveQuest, id) end }
    end
    -- the options as the game's window sorts them (by their order index), whatever order the server sent
    local options = {}
    for _, o in ipairs(GI and Try(GI.GetOptions) or {}) do options[#options + 1] = o end
    local sent = {}
    for _, o in ipairs(options) do sent[#sent + 1] = "option:" .. tostring(o.orderIndex) end
    table.sort(options, function(a, b) return (Num(a.orderIndex) or 0) < (Num(b.orderIndex) or 0) end)
    local sorted = {}
    for _, o in ipairs(options) do sorted[#sorted + 1] = "option:" .. tostring(o.orderIndex) end
    if table.concat(sent, " ") ~= table.concat(sorted, " ") then page.sent = table.concat(sent, " ") end
    for _, o in ipairs(options) do
        local id, order = o.gossipOptionID, o.orderIndex
        page.answers[#page.answers + 1] = { text = Str(o.name), icon = Str(o.icon) or Num(o.icon) or T.ICON.gossip,
            key = "option:" .. tostring(order), key2 = "optionid:" .. tostring(id),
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
                                            key = "qactive:" .. i, run = function() Call("SelectActiveQuest", i) end }
    end
    for i = 1, Num(Call("GetNumAvailableQuests")) or 0 do
        page.answers[#page.answers + 1] = { text = Str(Call("GetAvailableTitle", i)), icon = T.ICON.available,
                                            key = "qavail:" .. i, run = function() Call("SelectAvailableQuest", i) end }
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
    T.InGameOrder(page, kind, window)
    return page
end

-- Our answers in the order of the game's own list, top to bottom, so the d-pad moves the game's cursor and our
-- light the same way: the gossip window's list (its data: every row, scrolled into sight or not), or the greeting
-- page's quest buttons by where they stand. An answer the game's list doesn't have keeps its place after them
-- (the goodbye last).
function T.InGameOrder(page, kind, window)
    local game, from = T.GameKeys(kind, window)
    local rank = {}
    for i, row in ipairs(game) do
        for _, k in ipairs(row) do if rank[k] == nil then rank[k] = i end end
    end
    local ranked, rest = {}, {}
    for i, a in ipairs(page.answers) do
        local words = T.WordsKey(a.text)
        local r = (a.key and rank[a.key]) or (a.key2 and rank[a.key2]) or (words and rank[words])
        if r then ranked[#ranked + 1] = { a = a, r = r, i = i } else rest[#rest + 1] = a end
    end
    table.sort(ranked, function(x, y) if x.r ~= y.r then return x.r < y.r end return x.i < y.i end)
    local function Keys(list)
        local out = {}
        for _, a in ipairs(list) do out[#out + 1] = tostring(a.key or (a.leave and "goodbye") or "?") end
        return table.concat(out, " ")
    end
    local before = Keys(page.answers)
    local out = {}
    for _, x in ipairs(ranked) do out[#out + 1] = x.a end
    for _, a in ipairs(rest) do out[#out + 1] = a end
    page.answers = out
    local after = Keys(out)
    if before ~= after and T.Log then T.Log("answers put in the game's order (" .. from .. "): " .. after) end
    local shown = {}
    for i = 1, math.min(#game, 16) do shown[i] = game[i][1] end
    T.order = ("answers top to bottom: ours %s%s%s; the game's list (%s) %s"):format(after,
        page.sent and (" (the options as the API sent them: " .. page.sent .. ")") or "",
        before ~= after and (" (before the game's list put them in order: " .. before .. ")") or "",
        from, #game > 0 and table.concat(shown, " ") or "none read")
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

-- The reward picked by you or in the game's window (not the only one, taken without a pick): a second press on
-- it completes the quest, as the game's window does
function T.Picked()
    local page = T.page
    if not page or (page.choices or 0) == 0 then return nil end
    if T.choice then return T.choice end
    local info = Game("QuestInfoFrame")
    local game = info and Num(info.itemChoice)
    if game and game > 0 and game <= page.choices then return game end
    return nil
end

-- The page's "Complete quest" answer (where rewards are chosen), by its number
function T.CompleteAt()
    for i, a in ipairs(T.page and T.page.answers or {}) do
        if a.complete then return i end
    end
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
-- The frames: the scene (you, your party and the NPC, and between you the NPC's words and your answers), a
-- cover over the game's invisible window, and the reading buttons (inside the game's window, for its cursor)
---------------------------------------------------------------------------
local stage, say, think, cover, dock, holder, driver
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

-- Dark at the foot of the screen, clear at the top of the scene
local function Fade(t, a)
    t:SetColorTexture(1, 1, 1, 1)
    local Color = rawget(_G, "CreateColor")
    if Color and t.SetGradient and pcall(t.SetGradient, t, "VERTICAL", Color(0, 0, 0, a), Color(0, 0, 0, 0)) then return end
    if t.SetGradientAlpha and pcall(t.SetGradientAlpha, t, "VERTICAL", 0, 0, 0, a, 0, 0, 0, 0) then return end
    t:SetColorTexture(0, 0, 0, a * 0.5)
end

-- A panel of the conversation: a dark fill with a soft shadow, a fine line along its top and foot
local function Panel(parent, fill, edge)
    local p = CreateFrame("Frame", nil, parent)
    p:SetSize(T.COL, 60)
    p:SetFrameLevel(20)
    p:EnableMouse(true)
    local glow = p:CreateTexture(nil, "BACKGROUND", nil, -2)
    glow:SetTexture(ns.media.soft)
    glow:SetVertexColor(0, 0, 0, 1)
    glow:SetAlpha(0.6)
    glow:SetPoint("TOPLEFT", p, "TOPLEFT", -40, 24)
    glow:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 40, -24)
    p.fill = Paint(p:CreateTexture(nil, "BACKGROUND", nil, 0), fill[1], fill[2], fill[3], fill[4])
    p.fill:SetAllPoints(p)
    for _, side in ipairs({ "TOP", "BOTTOM" }) do
        local t = Paint(p:CreateTexture(nil, "BORDER"), edge[1], edge[2], edge[3], 0.55)
        t:SetPoint(side .. "LEFT", p, side .. "LEFT", 0, 0)
        t:SetPoint(side .. "RIGHT", p, side .. "RIGHT", 0, 0)
        t:SetHeight(1)
    end
    return p
end

-- A figure: a unit's whole 3D model, standing (the game's own model of it; nothing where the game has none)
local function Figure(parent, w, h)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(w, h)
    f:SetFrameLevel(5)
    local ok, model = pcall(CreateFrame, "PlayerModel", nil, f)
    if ok and type(model) == "table" then
        model:SetAllPoints(f)
        model:Hide()
        f.model = model
        -- the game sets a model's pose afresh once it has loaded it: ours is put back then
        pcall(model.SetScript, model, "OnModelLoaded", function() T.Pose(f) end)
    end
    f:Hide()
    return f
end

function T.Pose(f)
    local m = f and f.model
    if not m or f.from ~= "model" then return end
    Try(m.SetPortraitZoom, m, 0)
    Try(m.SetCamDistanceScale, m, 1)
    Try(m.SetFacing, m, f.facing or 0)
    Try(m.SetAnimation, m, f.talking and T.TALK_ANIM or T.REST_ANIM)
end

-- Put a unit in a figure, turned by `facing`; returns how it was drawn ("model", or nil for nothing)
local function Cast(f, unit, facing)
    f.facing, f.talking, f.from = facing, false, nil
    local here = ns.Yes(Try(UnitExists, unit))
    if not (here and f.model) then
        f:Hide()
        return nil
    end
    f:Show()
    f.model:Show()
    if not pcall(f.model.SetUnit, f.model, unit) then
        f.model:Hide()
        f:Hide()
        return nil
    end
    f.from = "model"
    T.Pose(f)
    return f.from
end

local function Talking(f, on)
    if not (f and f.from == "model") or f.talking == on then return end
    f.talking = on
    Try(f.model.SetAnimation, f.model, on and T.TALK_ANIM or T.REST_ANIM)
end

-- The NPC's lips move while their words come, and they stand at rest after
function T.Lips(talking)
    T.talking = talking
    Talking(stage and stage.npc, talking)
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
    r = CreateFrame("Frame", nil, think)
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
    r.key:SetPoint("RIGHT", r, "RIGHT", -6, 0)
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
    it = CreateFrame("Frame", nil, say)              -- (a cell: the icon, its name beside it, as the game's)
    it:SetSize(T.ITEM, T.ITEM)
    it:EnableMouse(true)
    it.box = Paint(it:CreateTexture(nil, "BACKGROUND"), 0, 0, 0, 0.8)
    it.box:SetPoint("TOPLEFT", it, "TOPLEFT", 0, 0)
    it.box:SetSize(T.ITEM, T.ITEM)
    it.icon = it:CreateTexture(nil, "ARTWORK")
    it.icon:SetPoint("TOPLEFT", it.box, "TOPLEFT", 1, -1)
    it.icon:SetPoint("BOTTOMRIGHT", it.box, "BOTTOMRIGHT", -1, 1)
    it.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    it.lit = Paint(it:CreateTexture(nil, "OVERLAY"), T.LIT[1], T.LIT[2], T.LIT[3], 0.25)
    it.lit:SetAllPoints(it)
    it.lit:Hide()
    -- picked: a gold ring round the icon and a gold wash over the cell (the cursor's light is blue: both can show)
    it.ring = Paint(it:CreateTexture(nil, "BACKGROUND", nil, -1), T.GOLD[1], T.GOLD[2], T.GOLD[3], 1)
    it.ring:SetPoint("TOPLEFT", it.box, "TOPLEFT", -2, 2)
    it.ring:SetPoint("BOTTOMRIGHT", it.box, "BOTTOMRIGHT", 2, -2)
    it.ring:Hide()
    it.pick = Paint(it:CreateTexture(nil, "BORDER"), T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.18)
    it.pick:SetAllPoints(it)
    it.pick:Hide()
    it.count = ns.FontString(it, 10, "RIGHT")
    it.count:SetPoint("BOTTOMRIGHT", it.box, "BOTTOMRIGHT", -2, 2)
    it.name = ns.FontString(it, T.SMALL, "LEFT")
    it.name:SetPoint("LEFT", it.box, "RIGHT", 6, 0)
    it.name:SetPoint("RIGHT", it, "RIGHT", -2, 0)
    it.name:SetHeight(T.ITEM)
    if it.name.SetWordWrap then it.name:SetWordWrap(true) end
    it:SetFrameLevel((Num(Try(say.GetFrameLevel, say)) or 20) + 4)      -- (over everything else of the panel)
    it:SetScript("OnEnter", ns.Protect(function(self)
        T.mouseItem = self
        if self.reward then T.Preview(self, self.reward, "mouse") end
        T.Mirror(true)
    end))
    it:SetScript("OnLeave", ns.Protect(function(self)
        if rawequal(T.mouseItem, self) then T.mouseItem = nil end
        T.Preview(nil, nil, "mouse")
        T.Mirror(true)
    end))
    -- a click picks the reward; a click on the one picked completes the quest (as the game's window: twice)
    it:SetScript("OnMouseUp", ns.Protect(function(self)
        local r = self.reward
        if not (r and r.choice) then return end
        local complete = T.CompleteAt()
        if complete and T.Picked() == r.index then
            T.Log("clicked the reward picked: " .. tostring(r.key) .. ", the quest completed")   -- (Log: further down)
            T.Answer(complete)
            return
        end
        T.choice = r.index
        T.Mirror(true)
    end))
    T.items[i] = it
    return it
end

---------------------------------------------------------------------------
-- A reward's preview: what it is, in a tooltip of the HUD's own (ns.Tooltip.Own, the game's tooltip template)
-- filled by the game's own calls (SetQuestItem, SetQuestCurrency, SetSpellByID), so it reads as the game's;
-- beside it, what you wear in the slot an item would take, as the game compares (with "always compare items"
-- on, the compare key held, or on the controller, which has no such key). Shown while the mouse is over a
-- reward, or the game's cursor is on it. The game's own tooltip is never opened, filled or closed by us
-- (docs/DESIGN.md rule 11).
---------------------------------------------------------------------------
T.SLOTS = {
    INVTYPE_HEAD = { "HeadSlot" }, INVTYPE_NECK = { "NeckSlot" }, INVTYPE_SHOULDER = { "ShoulderSlot" },
    INVTYPE_BODY = { "ShirtSlot" }, INVTYPE_CHEST = { "ChestSlot" }, INVTYPE_ROBE = { "ChestSlot" },
    INVTYPE_WAIST = { "WaistSlot" }, INVTYPE_LEGS = { "LegsSlot" }, INVTYPE_FEET = { "FeetSlot" },
    INVTYPE_WRIST = { "WristSlot" }, INVTYPE_HAND = { "HandsSlot" }, INVTYPE_FINGER = { "Finger0Slot", "Finger1Slot" },
    INVTYPE_TRINKET = { "Trinket0Slot", "Trinket1Slot" }, INVTYPE_CLOAK = { "BackSlot" },
    INVTYPE_WEAPON = { "MainHandSlot", "SecondaryHandSlot" }, INVTYPE_SHIELD = { "SecondaryHandSlot" },
    INVTYPE_2HWEAPON = { "MainHandSlot" }, INVTYPE_WEAPONMAINHAND = { "MainHandSlot" },
    INVTYPE_WEAPONOFFHAND = { "SecondaryHandSlot" }, INVTYPE_HOLDABLE = { "SecondaryHandSlot" },
    INVTYPE_RANGED = { "RangedSlot", "MainHandSlot" }, INVTYPE_RANGEDRIGHT = { "RangedSlot", "MainHandSlot" },
    INVTYPE_THROWN = { "RangedSlot", "MainHandSlot" }, INVTYPE_RELIC = { "RangedSlot" }, INVTYPE_TABARD = { "TabardSlot" },
}

local compares = {}

local function Tip() return ns.Tooltip and ns.Tooltip.Own and ns.Tooltip.Own() or nil end

local function CompareTip(i)
    if compares[i] == nil then
        local ok, tip = pcall(CreateFrame, "GameTooltip", "ControllerCamHUD_TipCompare" .. i, UIParent, "GameTooltipTemplate")
        if ok and type(tip) == "table" then
            tip.head = ns.FontString(tip, T.SMALL, "LEFT")
            tip.head:SetPoint("BOTTOMLEFT", tip, "TOPLEFT", 4, 2)
            tip.head:SetTextColor(T.GREY[1], T.GREY[2], T.GREY[3])
            tip.head:SetText(Word("CURRENTLY_EQUIPPED", L["Currently equipped"]))
        end
        compares[i] = (ok and tip) or false
    end
    return compares[i] or nil
end
T.CompareTip = CompareTip

-- Where the game would compare: its setting, its compare key held, or the controller (which has no key for it)
function T.WantCompare()
    if Call("GetCVar", "alwaysCompareItems") == "1" then return true end
    if ns.Yes(Call("IsModifiedClick", "COMPAREITEMS")) then return true end
    return ns.IsGamepadUI and ns.IsGamepadUI() or false
end

-- The slots a quest item would go in, holding something now (their ids)
function T.WornFor(r)
    local link = Str(Call("GetQuestItemLink", r.kind, r.index))
    if not link then return {} end
    local item = Game("C_Item")
    local instant = type(item) == "table" and item.GetItemInfoInstant or rawget(_G, "GetItemInfoInstant")
    local _, _, _, loc = Try(instant, link)
    local out = {}
    for _, slot in ipairs(T.SLOTS[Str(loc) or ""] or {}) do
        local id = Num(Call("GetInventorySlotInfo", slot))
        if id and Str(Call("GetInventoryItemLink", "player", id)) then out[#out + 1] = id end
    end
    return out
end

-- Which side of our panel a preview goes: the right where the screen has room for it, else the left
function T.TipSide()
    local edge, screen = Num(Try(say.GetRight, say)), Num(Try(UIParent.GetWidth, UIParent))
    if edge and screen and screen - edge < T.TIP_ROOM then return "left" end
    return "right"
end

local function Fill(tip, r)
    if r.item then return pcall(tip.SetQuestItem, tip, r.kind, r.index) end
    if r.kind == "currency" then return pcall(tip.SetQuestCurrency, tip, "reward", r.index) end
    if r.kind == "spell" then
        if r.spellID and pcall(tip.SetSpellByID, tip, r.spellID) then return true end
        return pcall(tip.SetQuestRewardSpell, tip, r.index)
    end
    return false
end

local function HideCompares()
    for _, c in pairs(compares) do if c then c:Hide() end end
end

-- Show r's preview beside owner (by "mouse" or "cursor"); with no r, put away the one shown by that means
function T.Preview(owner, r, by)
    local tip = Tip()
    local now = T.preview
    if not r then
        if now and (by == nil or now.by == by) then
            T.preview = nil
            if tip then tip:Hide() end
            HideCompares()
        end
        return
    end
    if now and rawequal(now.r, r) and rawequal(now.owner, owner) then return end
    T.preview = { r = r, owner = owner, by = by }
    T.previews = (T.previews or 0) + 1
    if not tip then
        if T.Log then T.Log(("%s over %s: no tooltip of ours to show it in"):format(by, tostring(r.key))) end
        return
    end
    -- beside our panel, never over it: the rewards next to this one and the HUD's notes under the tooltip stay clear
    local right = T.TipSide() == "right"
    tip:SetOwner(owner, "ANCHOR_NONE")
    tip:ClearAllPoints()
    if right then tip:SetPoint("TOPLEFT", say, "TOPRIGHT", 8, 0) else tip:SetPoint("TOPRIGHT", say, "TOPLEFT", -8, 0) end
    local filled = Fill(tip, r)
    local lines = Num(Try(tip.NumLines, tip)) or 0
    if lines == 0 then
        tip:SetText(r.name or "", 1, 1, 1)
        for _, line in ipairs(r.lines or {}) do tip:AddLine(line, 1, 1, 1, true) end
        if r.money then tip:AddLine(r.money, 1, 1, 1) end
        if r.xp then tip:AddLine(r.xp, 1, 1, 1) end
    end
    tip:Show()
    HideCompares()
    local compared = 0
    if r.item and T.WantCompare() then
        local prev = tip
        for i, slot in ipairs(T.WornFor(r)) do
            local c = CompareTip(i)
            if c then
                c:SetOwner(owner, "ANCHOR_NONE")
                c:ClearAllPoints()
                if right then c:SetPoint("TOPLEFT", prev, "TOPRIGHT", 4, 0) else c:SetPoint("TOPRIGHT", prev, "TOPLEFT", -4, 0) end
                if pcall(c.SetInventoryItem, c, "player", slot) then
                    c:Show()
                    prev, compared = c, compared + 1
                end
            end
        end
    end
    T.shownPreviews = (T.shownPreviews or 0) + ((Try(tip.IsShown, tip) and true) and 1 or 0)
    if T.Log then
        local game = Game("GameTooltip")
        local gameOwner = game and Try(game.GetOwner, game)
        T.Log(("%s over %s (%s): tooltip asked, filled by the game %s, shown %s, %d lines, %d worn compared; the game's own tooltip %s"):format(
            by, tostring(r.key), tostring(r.name), tostring(filled and lines > 0), tostring(Try(tip.IsShown, tip) == true),
            Num(Try(tip.NumLines, tip)) or 0, compared,
            (game and Try(game.IsShown, game)) and ("shown, owned by " .. tostring(gameOwner and (Str(Try(gameOwner.GetName, gameOwner)) or "(unnamed)"))) or "not shown"))
    end
end

local function Build()
    if stage then return end
    holder = CreateFrame("Frame")                     -- (where the reading buttons wait between talks)
    holder:Hide()
    stage = CreateFrame("Frame", "ControllerCamHUD_Talk", UIParent)
    stage:SetFrameStrata("DIALOG")
    stage:SetFrameLevel(2)
    stage:SetAllPoints(UIParent)
    stage:Hide()
    stage.shade = stage:CreateTexture(nil, "BACKGROUND")
    stage.shade:SetPoint("BOTTOMLEFT", stage, "BOTTOMLEFT", 0, 0)
    stage.shade:SetPoint("BOTTOMRIGHT", stage, "BOTTOMRIGHT", 0, 0)
    Fade(stage.shade, 0.85)

    -- who is there: you and your party on the left, the NPC on the right
    stage.you = Figure(stage, T.FIGURE_W, T.FIGURE_H)
    stage.npc = Figure(stage, T.FIGURE_W, T.FIGURE_H)
    stage.party = {}
    for i = 1, T.PARTY do
        local f = Figure(stage, T.PARTY_W, T.PARTY_H)
        f:SetFrameLevel(4 - math.min(3, i))
        f:SetAlpha(0.85)
        stage.party[i] = f
    end

    -- what the NPC says, with a point toward them
    say = Panel(stage, T.SAY_FILL, T.GOLD)
    say.tail = Paint(say:CreateTexture(nil, "BACKGROUND", nil, -1), T.SAY_FILL[1], T.SAY_FILL[2], T.SAY_FILL[3], T.SAY_FILL[4])
    say.tail:SetSize(20, 20)
    say.tail:SetPoint("CENTER", say, "BOTTOMRIGHT", 0, 34)
    Try(say.tail.SetRotation, say.tail, math.pi / 4)
    say.name = ns.FontString(say, T.NAME, "RIGHT")
    say.name:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    say.title = ns.FontString(say, T.SMALL, "LEFT")
    say.title:SetTextColor(T.GREY[1], T.GREY[2], T.GREY[3])
    say.words = ns.FontString(say, T.WORDS, "LEFT")
    say.words:SetTextColor(T.SAYS[1], T.SAYS[2], T.SAYS[3])
    if say.words.SetWordWrap then say.words:SetWordWrap(true) end
    if say.words.SetSpacing then say.words:SetSpacing(3) end
    if say.words.SetJustifyV then say.words:SetJustifyV("TOP") end
    say.dots = ns.FontString(say, 10, "LEFT")
    say.taskHead = ns.FontString(say, T.SMALL, "LEFT")
    say.taskHead:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    say.task = ns.FontString(say, 13, "LEFT")
    if say.task.SetWordWrap then say.task:SetWordWrap(true) end
    say.rewardsHead = ns.FontString(say, T.SMALL, "LEFT")
    say.rewardsHead:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    say.coin = ns.FontString(say, T.SMALL, "LEFT")
    say.coinHit = CreateFrame("Frame", nil, say)            -- (the money and experience, previewed as the rest)
    say.coinHit:EnableMouse(true)
    say.coinHit:SetScript("OnEnter", ns.Protect(function(self)
        if self.reward then T.Preview(self, self.reward, "mouse") end
    end))
    say.coinHit:SetScript("OnLeave", ns.Protect(function() T.Preview(nil, nil, "mouse") end))
    say.coinHit:Hide()
    measure = ns.FontString(say, T.WORDS, "LEFT")
    if measure.SetWordWrap then measure:SetWordWrap(true) end
    if measure.SetSpacing then measure:SetSpacing(3) end
    measure:SetAlpha(0)
    measure:Hide()

    -- what you might say: your thoughts, trailing back to you
    think = Panel(stage, T.THINK_FILL, T.YOURS)
    think:SetWidth(T.THINK)
    think.trail = {}
    for i, d in ipairs({ { 12, -12, 8 }, { 8, -30, -4 }, { 5, -44, -14 } }) do
        local t = think:CreateTexture(nil, "BACKGROUND", nil, -1)
        t:SetTexture(T.DISC)
        t:SetVertexColor(T.THINK_FILL[1] * 2, T.THINK_FILL[2] * 2, T.THINK_FILL[3] * 2, 0.9)
        t:SetSize(d[1], d[1])
        t:SetPoint("CENTER", think, "BOTTOMLEFT", d[2], d[3])
        think.trail[i] = t
    end
    think.who = ns.FontString(think, T.SMALL, "LEFT")
    think.who:SetTextColor(T.YOURS[1], T.YOURS[2], T.YOURS[3])
    think.warn = ns.FontString(think, T.SMALL, "LEFT")
    think.warn:SetTextColor(1, 0.45, 0.3)

    -- the mouse's cover over the game's invisible window (where the window is, while it is open: T.Cover)
    cover = CreateFrame("Frame", nil, UIParent)
    cover:EnableMouse(true)
    if cover.EnableMouseWheel then cover:EnableMouseWheel(true) end
    cover:Hide()

    -- the reading buttons. Inside the game's window while it is open, so its cursor reaches them; they ignore
    -- the window's fading. While Spoken voices the NPC they drive its voice (TalkSpoken.lua).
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
    T.stage, T.say, T.think, T.cover, T.dock = stage, say, think, cover, dock   -- (for the self-check and the tests)
end

---------------------------------------------------------------------------
-- Laying the page out. The NPC's panel, top to bottom: their name and the quest's title, the words (as tall
-- as the longest beat, so nothing moves as they change), what the quest asks, the rewards. Yours: your name
-- and your answers. Then where everything stands on the screen.
---------------------------------------------------------------------------
local function Glyph(key) return ns.KeyText and ns.KeyText(key, 14) or "" end

local function Screen()
    local w = Num(Try(UIParent.GetWidth, UIParent))
    local h = Num(Try(UIParent.GetHeight, UIParent))
    return (w and w >= 600) and w or 1366, (h and h >= 400) and h or 768
end

-- Where the panels and the figures stand: the conversation in the middle, you to its left, the NPC to its
-- right, your party behind you as far as the screen has room
function T.Place()
    local w, h = Screen()
    local half, col = w / 2, T.COL
    local side = math.max(140, math.min(T.FIGURE_W, half - col / 2 + T.OVERLAP - 8))
    stage.shade:SetHeight(h * T.SHADE)
    think:ClearAllPoints()
    think:SetPoint("BOTTOMLEFT", UIParent, "BOTTOM", -col / 2, T.BOTTOM)
    say:ClearAllPoints()
    say:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOM", col / 2, T.BOTTOM + (T.thinkH or 60) + T.GAP)
    local you, npc = stage.you, stage.npc
    you:SetSize(side, T.FIGURE_H)
    you:ClearAllPoints()
    you:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOM", -col / 2 + T.OVERLAP, T.FEET)
    npc:SetSize(side, T.FIGURE_H)
    npc:ClearAllPoints()
    npc:SetPoint("BOTTOMLEFT", UIParent, "BOTTOM", col / 2 - T.OVERLAP, T.FEET)
    local right = -col / 2 + T.OVERLAP - side * 0.45
    for i, f in ipairs(stage.party) do
        f:ClearAllPoints()
        f:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOM", right - (i - 1) * T.PARTY_STEP, T.FEET + 30)
        f.room = right - (i - 1) * T.PARTY_STEP - T.PARTY_W * 0.7 >= -half
    end
end

function T.Layout()
    local page = T.page
    local left = T.PAD
    local wide = T.COL - 2 * T.PAD
    local y = -T.PAD

    say.title:ClearAllPoints()
    say.title:SetPoint("TOPLEFT", say, "TOPLEFT", left, y - 3)
    say.title:SetText(page.title or "")
    say.name:ClearAllPoints()
    say.name:SetPoint("TOPRIGHT", say, "TOPRIGHT", -T.PAD, y)
    say.name:SetText(page.name or "")
    y = y - (T.NAME + 10)

    -- the words: as tall as the tallest beat (all of it once Show all is pressed)
    say.words:ClearAllPoints()
    say.words:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
    say.words:SetWidth(wide)
    measure:SetWidth(wide)
    local tall = 0
    if T.all then
        tall = Height(measure, T.WORDS, wide, table.concat(T.beats, "\n\n"))
    else
        for _, beat in ipairs(T.beats) do tall = math.max(tall, Height(measure, T.WORDS, wide, beat)) end
    end
    tall = math.max(tall, T.WORDS + 4)
    say.words:SetHeight(tall)
    y = y - tall - 6
    say.dots:ClearAllPoints()
    say.dots:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
    y = y - 14

    -- what the quest asks of you (kept room for, shown once the NPC has said their piece)
    if page.objectives then
        y = y - 6
        say.taskHead:ClearAllPoints()
        say.taskHead:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
        say.taskHead:SetText(Word("QUEST_OBJECTIVES", L["Quest Objectives"]))
        say.taskHead:Show()
        y = y - (T.SMALL + 6)
        say.task:ClearAllPoints()
        say.task:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
        say.task:SetWidth(wide)
        local h = Height(say.task, 13, wide, page.objectives)
        say.task:SetHeight(h)
        say.task:Show()
        y = y - h - 4
    else
        say.taskHead:Hide()
        say.task:Hide()
    end

    -- the rewards (or what the NPC wants handed over)
    local shown = 0
    if page.rewardsHead and (#page.rewards > 0 or page.money or page.xp) then
        y = y - 8
        say.rewardsHead:ClearAllPoints()
        say.rewardsHead:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
        say.rewardsHead:SetText(page.rewardsHead)
        say.rewardsHead:Show()
        y = y - (T.SMALL + 6)
        -- laid out as the game's own buttons are, so its cursor's up, down, left and right go where they look to
        local at, cols = T.Places(page.rewards)
        local cell = math.floor((wide - (cols - 1) * 6) / cols)
        local lines = 0
        for i, r in ipairs(page.rewards) do
            local it = Item(i)
            it.reward = r
            local col, line = at[i][1], at[i][2]
            lines = math.max(lines, line + 1)
            it:ClearAllPoints()
            it:SetPoint("TOPLEFT", say, "TOPLEFT", left + col * (cell + 6), y - line * (T.ITEM + 6))
            it:SetWidth(cell)
            it.icon:SetTexture(r.icon)
            if r.usable then it.icon:SetVertexColor(1, 1, 1) else it.icon:SetVertexColor(1, 0.3, 0.3) end
            it.count:SetText(r.count > 1 and tostring(r.count) or "")
            it.name:SetText(r.name or "")
            local q = r.quality and type(Game("ITEM_QUALITY_COLORS")) == "table" and ITEM_QUALITY_COLORS[r.quality]
            if type(q) == "table" and Num(q.r) then it.name:SetTextColor(q.r, q.g, q.b)
            else it.name:SetTextColor(T.SAYS[1], T.SAYS[2], T.SAYS[3]) end
            it:Show()
            shown = i
        end
        y = y - lines * (T.ITEM + 6)
        local coin = {}
        if page.money and ns.Money then coin[#coin + 1] = ns.Money(page.money) end
        if page.xp then coin[#coin + 1] = L["%d experience"]:format(page.xp) end
        if #coin > 0 then
            say.coin:ClearAllPoints()
            say.coin:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
            say.coin:SetText(table.concat(coin, "   "))
            say.coin:Show()
            say.coinHit:ClearAllPoints()
            say.coinHit:SetPoint("TOPLEFT", say.coin, "TOPLEFT", -2, 2)
            say.coinHit:SetSize(math.max(40, Num(Try(say.coin.GetStringWidth, say.coin)) or 120) + 4, T.SMALL + 6)
            say.coinHit:SetFrameLevel((Num(Try(say.GetFrameLevel, say)) or 20) + 4)
            say.coinHit.reward = { key = "money and experience", name = page.rewardsHead, lines = coin }
            say.coinHit:Show()
            y = y - (T.SMALL + 6)
        else
            say.coin:Hide()
            say.coinHit:Hide()
        end
    else
        say.rewardsHead:Hide()
        say.coin:Hide()
        say.coinHit:Hide()
    end
    for i = shown + 1, #T.items do T.items[i]:Hide(); T.items[i].reward = nil end
    say:SetHeight(-y + T.PAD - 6)

    -- your answers, under your name
    local tw = T.THINK - 2 * T.PAD
    local ty = -T.PAD + 4
    think.who:ClearAllPoints()
    think.who:SetPoint("TOPLEFT", think, "TOPLEFT", T.PAD, ty)
    think.who:SetText(Str(Try(UnitName, "player")) or "")
    ty = ty - (T.SMALL + 8)
    for i, a in ipairs(page.answers) do
        local r = Row(i)
        r.answer = a
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", think, "TOPLEFT", T.PAD - 6, ty)
        r:SetWidth(tw + 12)
        r.icon:SetTexture(a.icon or nil)
        if a.icon then r.icon:Show() else r.icon:Hide() end
        r.text:SetText(a.text)
        r:Show()
        ty = ty - T.ROW
    end
    for i = #page.answers + 1, #T.rows do T.rows[i]:Hide(); T.rows[i].answer = nil end
    think.warn:ClearAllPoints()
    think.warn:SetPoint("TOPLEFT", think, "TOPLEFT", T.PAD, ty - 2)
    think.warn:SetText("")
    ty = ty - (T.SMALL + 4)
    T.thinkH = -ty + T.PAD - 8
    think:SetHeight(T.thinkH)
    T.Place()
    T.Mirror(true)
end

function T.Warn(text)
    T.warnText = text
    if think then think.warn:SetText(text or "") end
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
    if not say then return end
    local text = T.all and table.concat(T.beats, "\n\n") or (T.beats[T.beat] or "")
    say.words:SetText(text)
    say.words:SetAlpha(fade and not ns.Calm() and 0 or 1)
    say.dots:SetText(Dots())
    T.fading = fade and not ns.Calm() and 0 or nil
    -- what the quest asks shows once the NPC has said their piece
    local said = T.all or T.beat >= #T.beats
    if T.page and T.page.objectives then
        say.taskHead:SetAlpha(said and 1 or 0)
        say.task:SetAlpha(said and 1 or 0)
    end
    if fade then T.Lips(true) end
end

function T.Go(beat)
    beat = ns.Clamp(beat, 1, math.max(1, #T.beats))
    local changed = beat ~= T.beat
    T.beat, T.t = beat, 0
    T.ShowBeat(changed)
end

-- The reading buttons: ours to page the words, or Spoken's voice while it speaks them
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
    if T.voiced and S then S.Pause(); return T.Buttons() end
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

local function Able(b, on)
    b:SetEnabled(on and true or false)
    b:SetAlpha(on and 1 or 0.45)
end

-- Each greyed while it can do nothing; Pause says Resume while paused (ours, or Spoken's voice)
function T.Buttons()
    if not dock or not T.beats then return end
    local S = ns.TalkSpoken
    local back, pause, nextB, all = unpack(dock.ours)
    -- the d-pad's key beside each while the d-pad is theirs (with the controller); only their names otherwise
    local keyed = T.dpadOwner == "ours"
    local function Label(b, key, text)
        local glyph = keyed and Glyph(key) or ""
        b.label:SetText(glyph ~= "" and (glyph .. " " .. text) or text)
    end
    local paused
    if T.voiced and S then paused = S.Paused() else paused = T.paused end
    Label(back, "PADDLEFT", L["Back"])
    Label(pause, "PADDDOWN", paused and L["Resume"] or L["Pause"])
    Label(nextB, "PADDRIGHT", L["Next"])
    Label(all, "PADDUP", L["Show all"])
    if T.voiced and S then
        Able(back, true)
        Able(pause, true)
        Able(nextB, true)
        Able(all, not T.all and #T.beats > 1)
        return
    end
    Able(back, T.beat > 1 or T.all)
    Able(pause, not T.all and #T.beats > 1)
    Able(nextB, not T.all)
    Able(all, not T.all and #T.beats > 1)
end

-- Each frame while a window is open: the scene fading in, the words' pace (or the voice's), your lips after
-- you answer, and where the game's cursor is
function T.Tick(dt)
    if not T.page then return end
    if T.entering then
        T.entering = T.entering + dt
        local k = math.min(1, T.entering / T.ENTER)
        stage:SetAlpha(k)
        if k >= 1 then T.entering = nil end
    end
    if T.fading then
        T.fading = T.fading + dt
        local k = math.min(1, T.fading / T.FADE)
        say.words:SetAlpha(k)
        if k >= 1 then T.fading = nil end
    end
    if T.youSay then
        T.youSay = T.youSay - dt
        if T.youSay <= 0 then T.youSay = nil end
        Talking(stage.you, T.youSay ~= nil)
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
    else
        T.Lips(false)
    end
    T.Watch(dt)
    T.since = (T.since or 0) + dt
    if T.since >= T.LOOK then
        T.since = 0
        T.Cover(T.window)
        T.Mirror()
        T.MouseLook()
        T.DPadLook()
        if T.voiced then T.Buttons() end         -- (Spoken's pause can change from its own keys)
    end
end

---------------------------------------------------------------------------
-- The game's cursor. The controller stays the game's: its d-pad moves the game's cursor over the game's own
-- (unseen) buttons, and its A and B press them. Ours lights what that cursor is on (an answer, a reward), with
-- A beside it, and fades the game's own arrow while it points at something lit in ours (on one of our reading
-- buttons the arrow stays: they are seen where it points). Matched by what the game's button stands for (a
-- gossip row's quest or option, a greeting's quest, a reward's kind and slot), else by being the button an
-- answer names, else by its words.
-- A safety net: an A or B pressed while the game's cursor is on one of our answers, after which the game does
-- nothing at all (no event, the same page still open), is given through the game's API as a click would be.
-- The buttons are only watched (IsKeyDown), never bound: they stay the game's.
---------------------------------------------------------------------------
T.PRESS_WAIT = 0.4             -- after an A or B, the game has this long to answer it
T.LOG = 24                     -- lines kept for the debug report
T.PRESSES = { "PAD1", "PAD2" }

local function Nav()
    local nav = Game("SmartNavigation")
    return type(nav) == "table" and nav or nil
end

local function CursorButton()
    local nav = Nav()
    if not nav or type(nav.GetCurrentButton) ~= "function" then return nil end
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

-- What a button of the game's stands for, in the keys our answers and rewards carry
local function KeyOfData(data)
    local info = type(data) == "table" and data.info
    if type(info) ~= "table" then return nil end
    if data.availableQuestButton then return "avail:" .. tostring(info.questID) end
    if data.activeQuestButton then return "active:" .. tostring(info.questID) end
    if data.titleOptionButton then
        return "option:" .. tostring(info.orderIndex), "optionid:" .. tostring(info.gossipOptionID)
    end
end

local function KeyOf(b)
    if type(b) ~= "table" then return nil end
    if type(b.GetElementData) == "function" then
        local key, key2 = KeyOfData(Try(b.GetElementData, b))
        if key then return key, key2 end
    end
    local id = Num(Try(b.GetID, b))
    if b.isActive ~= nil and id then
        return ((b.isActive == 1 or b.isActive == true) and "qactive:" or "qavail:") .. id
    end
    if b.objectType == "currency" and id then return "currency:" .. id end
    if (b.type == "choice" or b.type == "reward" or b.type == "required") and id then return b.type .. ":" .. id end
end
T.KeyOf = KeyOf

-- The game's own list of what can be said, top to bottom: each row's keys (what it stands for, and its words, for
-- a row whose data this client shapes otherwise); and where it was read from. The gossip window's list data first
-- (every row, scrolled into sight or not); else its buttons as they stand on screen, top to bottom.
local function WordsKey(text)
    local w = Clean(text)
    return w and ("words:" .. w) or nil
end
T.WordsKey = WordsKey

local function ByPlace(buttons)
    local found = {}
    for i, b in ipairs(buttons) do
        if type(b) == "table" and Try(b.IsShown, b) then
            local key, key2 = KeyOf(b)
            local row = { key, key2, WordsKey(ButtonWords(b)) }
            if next(row) then found[#found + 1] = { row = row, top = Num(Try(b.GetTop, b)), i = i } end
        end
    end
    table.sort(found, function(x, y)
        if x.top and y.top and x.top ~= y.top then return x.top > y.top end
        return x.i < y.i
    end)
    local rows = {}
    for _, f in ipairs(found) do
        local row = {}
        for k = 1, 3 do if f.row[k] then row[#row + 1] = f.row[k] end end
        rows[#rows + 1] = row
    end
    return rows
end

local function Numbered(prefix)
    local out = {}
    for i = 1, 32 do
        local b = Game(prefix .. i)
        if type(b) ~= "table" then break end
        out[#out + 1] = b
    end
    return out
end

function T.GameKeys(kind, window)
    if kind == "gossip" then
        local panel = type(window) == "table" and window.GreetingPanel
        local box = type(panel) == "table" and panel.ScrollBox
        local list = type(box) == "table" and Try(box.GetDataProvider, box)
        if type(list) == "table" then
            local n = Num(Try(list.GetSize, list)) or (type(list.collection) == "table" and #list.collection) or 0
            local rows = {}
            for i = 1, n do
                local data = Try(list.Find, list, i)
                if data == nil and type(list.collection) == "table" then data = list.collection[i] end
                local info = type(data) == "table" and type(data.info) == "table" and data.info or {}
                local key, key2 = KeyOfData(data)
                local row = {}
                for _, k in ipairs({ key or false, key2 or false, WordsKey(info.name or info.title) or false }) do
                    if k then row[#row + 1] = k end
                end
                if #row > 0 then rows[#rows + 1] = row end
            end
            if #rows > 0 then return rows, "its gossip list, " .. n .. " rows" end
        end
        local frames = type(box) == "table" and Try(box.GetFrames, box)
        if type(frames) == "table" and #frames > 0 then
            return ByPlace(frames), "its gossip rows on screen"
        end
        return ByPlace(Numbered("GossipTitleButton")), "its gossip buttons on screen"
    end
    if kind == "greeting" then
        return ByPlace(Numbered("QuestTitleButton")), "its quest buttons"
    end
    return {}, "not a list page"
end

-- Where each reward goes, as the game's own reward buttons stand in its (invisible) window: their rows and
-- columns read from where they are, so the game's cursor moves over ours the way it moves over its own. A reward
-- with no button of the game's found goes after them, T.PER_ROW a row.
T.GAME_REWARDS = { "QuestInfoRewardsFrameQuestInfoItem", "QuestProgressItem" }
local function Bands(values, desc)
    table.sort(values, function(a, b) if desc then return a > b end return a < b end)
    local bands = {}
    for _, v in ipairs(values) do
        if #bands == 0 or math.abs(v - bands[#bands]) > 4 then bands[#bands + 1] = v end
    end
    return bands
end
local function Band(bands, v)
    local best, gap = 0, math.huge
    for i, b in ipairs(bands) do
        if math.abs(v - b) < gap then best, gap = i - 1, math.abs(v - b) end
    end
    return best
end
function T.Places(rewards)
    local found = {}
    for _, prefix in ipairs(T.GAME_REWARDS) do
        for i = 1, 20 do
            local b = Game(prefix .. i)
            if type(b) == "table" and Try(b.IsVisible, b) then
                local key = KeyOf(b)
                local top, l = Num(Try(b.GetTop, b)), Num(Try(b.GetLeft, b))
                if key and top and l then found[key] = { top, l } end
            end
        end
    end
    local tops, lefts = {}, {}
    for _, r in ipairs(rewards) do
        local f = found[r.key]
        if f then tops[#tops + 1], lefts[#lefts + 1] = f[1], f[2] end
    end
    local rows, columns = Bands(tops, true), Bands(lefts, false)
    local cols = math.max(1, math.min(#columns > 0 and #columns or T.PER_ROW, 3))
    local at, rest = {}, 0
    for i, r in ipairs(rewards) do
        local f = found[r.key]
        local col = f and Band(columns, f[2])
        if f and col < cols then
            at[i] = { col, Band(rows, f[1]) }
        else
            at[i] = { rest % cols, #rows + math.floor(rest / cols) }
            rest = rest + 1
        end
    end
    T.grid = #columns > 0 and ("the game's: %d rows, %d columns"):format(#rows, #columns) or ("%d a row"):format(cols)
    return at, cols
end

-- Another button in the game's window, the cursor on it: not an answer or a reward of ours (another addon's,
-- as Spoken Quests' "Open in Azeroth's Compendium", or the window's own close button). Shown in our scene over
-- the panel's corner, its words and picture, so you see where the cursor is; A presses it, as the game does.
local function InWindow(b)
    local f = b
    for _ = 1, 8 do
        f = type(f) == "table" and Try(f.GetParent, f) or nil
        if not f then return false end
        if rawequal(f, T.window) then return true end
    end
    return false
end
T.InWindow = InWindow

function T.WordsOf(b)
    local words = ButtonWords(b)
    if words then return words end
    local tip = Game("GameTooltip")                          -- (what it says of itself in the game's tooltip: read only)
    if tip and Try(tip.IsShown, tip) and rawequal(Try(tip.GetOwner, tip), b) then
        local line = Game("GameTooltipTextLeft1")
        words = line and Clean(Try(line.GetText, line))
    end
    return words or Clean(b.tooltipText)
end

function T.PictureOf(b)
    for _, key in ipairs({ "icon", "Icon", "glyph", "picture" }) do
        local t = type(b[key]) == "table" and Try(b[key].GetTexture, b[key])
        if Str(t) or Num(t) then return t end
    end
    for _, region in ipairs({ Try(b.GetRegions, b) }) do
        if type(region) == "table" and Try(region.GetObjectType, region) == "Texture" then
            local layer = Try(region.GetDrawLayer, region)
            local t = Try(region.GetTexture, region)
            if layer ~= "BACKGROUND" and layer ~= "HIGHLIGHT" and (Str(t) or Num(t)) then return t end
        end
    end
end

function T.ShowOther(b)
    local chip = say and say.other
    if not b then
        if chip then chip:Hide(); chip.button = nil end
        return
    end
    if not say then return end
    if not chip then
        chip = CreateFrame("Frame", nil, say)
        chip:EnableMouse(true)
        Paint(chip:CreateTexture(nil, "BACKGROUND"), T.SAY_FILL[1], T.SAY_FILL[2], T.SAY_FILL[3], T.SAY_FILL[4]):SetAllPoints(chip)
        Paint(chip:CreateTexture(nil, "BORDER"), T.LIT[1], T.LIT[2], T.LIT[3], 0.25):SetAllPoints(chip)
        chip.icon = chip:CreateTexture(nil, "ARTWORK")
        chip.icon:SetSize(T.ITEM - 6, T.ITEM - 6)
        chip.icon:SetPoint("LEFT", chip, "LEFT", 3, 0)
        chip.text = ns.FontString(chip, T.SMALL, "LEFT")
        chip.text:SetPoint("LEFT", chip.icon, "RIGHT", 6, 0)
        chip.text:SetTextColor(T.LIT[1], T.LIT[2], T.LIT[3])
        chip:SetPoint("BOTTOMRIGHT", say, "TOPRIGHT", 0, 4)
        chip:SetScript("OnMouseUp", ns.Protect(function(self)
            local button = self.button
            if button and Try(button.IsEnabled, button) ~= false then Try(button.Click, button) end
        end))
        say.other = chip
    end
    chip.button = b
    local picture = T.PictureOf(b)
    chip.icon:SetTexture(picture)
    Shown(chip.icon, picture ~= nil)
    chip.text:SetText(T.WordsOf(b) or "")
    chip:SetSize((Num(Try(chip.text.GetStringWidth, chip.text)) or 120) + T.ITEM + 12, T.ITEM)
    chip:SetFrameLevel((Num(Try(say.GetFrameLevel, say)) or 20) + 4)
    chip:Show()
end

local function Log(line)
    T.log = T.log or {}
    T.log[#T.log + 1] = ("%.1f %s"):format(Num(Try(GetTime)) or 0, line)
    if #T.log > T.LOG then table.remove(T.log, 1) end
end
T.Log = Log

-- One line about a button of the game's, for the debug report
local function About(b)
    local nav = Nav()
    local parent = Try(b.GetParent, b)
    local valid = nav and type(nav.IsButtonValid) == "function" and Try(nav.IsButtonValid, nav, b)
    return ("%s type=%s id=%s parent=%s words=%s valid=%s alpha=%s"):format(
        Str(Try(b.GetName, b)) or "(unnamed)", tostring(Str(b.type)), tostring(Num(Try(b.GetID, b))),
        parent and (Str(Try(parent.GetName, parent)) or "(unnamed)") or "-", tostring(ButtonWords(b)),
        tostring(ns.Plain(valid)), tostring(Num(Try(b.GetEffectiveAlpha, b))))
end

local function Note(b)
    local key = Str(Try(b.GetName, b)) or ButtonWords(b) or "a button"
    if not T.seen[key] and T.seenCount < T.SEEN then
        T.seen[key], T.seenCount = true, T.seenCount + 1
    end
end

-- What of ours the game's cursor is on: "answer" and its number, "reward" and the reward, "dock", or nil
function T.Match(cursor)
    local page = T.page
    if type(cursor) ~= "table" or not page then return nil end
    local f = cursor
    for _ = 1, 4 do
        if type(f) ~= "table" then break end
        if dock and rawequal(f, dock) then return "dock" end
        f = Try(f.GetParent, f)
    end
    local key, key2 = KeyOf(cursor)
    for i, a in ipairs(page.answers) do
        if rawequal(cursor, a.frame) or (key and (key == a.key or key == a.key2)) or (key2 and key2 == a.key2) then
            return "answer", i
        end
    end
    for _, rw in ipairs(page.rewards) do
        if key and key == rw.key then return "reward", rw end
    end
    local words = ButtonWords(cursor)
    if words then
        for i, a in ipairs(page.answers) do
            if words == Clean(a.text) then return "answer", i end
        end
        for _, rw in ipairs(page.rewards) do
            if rw.name and words == Clean(rw.name) then return "reward", rw end
        end
    end
end

-- The game's arrow: faded while ours shows what it points at, as it was again after
local pointer, pointerWas
local function HidePointer(hide)
    local nav = Nav()
    local p = hide and nav and type(nav.Pointer) == "table" and nav.Pointer or nil
    if pointer and not rawequal(pointer, p) then
        ns.KeepAlphaFast(pointer, nil)
        pcall(pointer.SetAlpha, pointer, pointerWas or 1)
        pointer, pointerWas = nil, nil
    end
    if p and not pointer then
        pointer, pointerWas = p, ns.AlphaOf(p) or 1
        ns.KeepAlphaFast(p, 0)
    end
end
T.HidePointer = HidePointer
function T.PointerHidden() return pointer ~= nil end

local function Said(what, which)
    if what == "answer" then
        local a = T.page and T.page.answers[which]
        return "answer " .. tostring(which) .. (a and (" (" .. tostring(a.text) .. ")") or "")
    end
    if what == "reward" then return "reward " .. tostring(which.key) end
    if what == "other" then
        local ok, words = pcall(T.WordsOf, which)
        return "another button in the window, shown over our panel (" .. tostring(ok and words or "?") .. ")"
    end
    return what or "none of ours"
end

function T.Mirror(now)
    local page = T.page
    if not (page and think) then return end
    local cursor = CursorButton()
    local what, which = T.Match(cursor)
    if cursor and not what and InWindow(cursor) then what, which = "other", cursor end
    if cursor and not rawequal(cursor, T.cursor) then
        Note(cursor)
        local ok, line = pcall(About, cursor)
        Log("cursor on " .. (ok and line or "?") .. ": " .. Said(what, which))
    end
    T.cursor, T.onWhat, T.onWhich = cursor, what, which
    if what == "dock" then T.reached = true end
    HidePointer(what == "answer" or what == "reward" or what == "other")
    T.ShowOther(what == "other" and which or nil)
    local pad = ns.IsGamepadUI and ns.IsGamepadUI()
    for i, r in ipairs(T.rows) do
        local a = r.answer
        if a then
            local on = T.hover == i or (what == "answer" and which == i)
            local color = a.off and T.OFF or (on and T.LIT or (a.leave and T.GREY or T.THINKS))
            r.text:SetTextColor(color[1], color[2], color[3])
            Shown(r.lit, on and true or false)
            r.key:SetText(pad and (on and Glyph("PAD1") or (a.leave and Glyph("PAD2")) or "") or "")
        end
    end
    local picked, complete = T.Picked(), T.CompleteAt()
    local under, hint
    for _, it in ipairs(T.items) do
        local rw = it.reward
        if rw then
            local cursorOn = what == "reward" and rawequal(which, rw)
            local on = cursorOn or (rawequal(T.mouseItem, it) and it:IsShown())
            local mine = (rw.choice and picked == rw.index) and true or false
            Shown(it.lit, on and true or false)
            Shown(it.ring, mine)
            Shown(it.pick, mine)
            if cursorOn then under = it end
            -- where a reward is chosen: what this press does, the first time and the second
            if on and rw.choice and complete then
                local a = Glyph("PAD1")
                if a == "" then a = "A" end
                if mine then
                    hint = cursorOn and L["Press %s again to complete the quest."]:format(a) or L["Click again to complete the quest."]
                else
                    hint = cursorOn and L["Press %s to choose this reward."]:format(a) or L["Click to choose this reward."]
                end
            end
        end
    end
    if picked and T.warnText == L["Choose your reward first."] then T.warnText = nil end
    think.warn:SetText(hint or T.warnText or "")
    -- the reward under the game's cursor: its preview beside it, as the mouse's
    if under then T.Preview(under, which, "cursor") else T.Preview(nil, nil, "cursor") end
end

-- What the mouse is over, for the debug report: one line each time it changes
function T.MouseLook()
    local foci = Call("GetMouseFoci")
    local f = type(foci) == "table" and foci[1] or Call("GetMouseFocus")
    if rawequal(f, T.mouseOn) then return end
    T.mouseOn = f
    if type(f) ~= "table" then return end
    local what
    for _, it in ipairs(T.items) do
        if rawequal(f, it) and it.reward then what = "reward " .. tostring(it.reward.key) end
    end
    if say and rawequal(f, say.coinHit) then what = "the money and experience" end
    local ok, name = pcall(f.GetName, f)
    Log("mouse over " .. (what or (ok and Str(name)) or "a frame without a name"))
end

-- An answer given with the mouse (or for the controller, below): through the game's API, as its own button would
function T.Answer(i)
    local a = T.page and T.page.answers[i]
    if not a then return false end
    if a.off then
        T.Warn(a.why or "")
        return false
    end
    T.answered = (T.answered or 0) + 1
    T.youSay = T.YOU_SAY
    a.run()
    return true
end

-- The controller's A and B, watched each frame while a window is open (never bound). A press the game answers
-- (an event, or another page) is left to it; one it lets fall is given as the click it stood for.
function T.Watch(dt)
    T.held = T.held or {}
    for _, key in ipairs(T.PRESSES) do
        local down = ns.KeyHeld(key)
        if down and not T.held[key] then
            T.heardPresses = (T.heardPresses or 0) + 1
            T.press = { key = key, t = 0, events = T.events, page = T.page, what = T.onWhat, which = T.onWhich,
                        picked = T.Picked() }
            Log(key .. " pressed on " .. Said(T.onWhat, T.onWhich))
        end
        T.held[key] = down
    end
    T.DPadWatch()
    local p = T.press
    if not p then return end
    if T.events ~= p.events or not rawequal(T.page, p.page) then
        T.press = nil
        T.gameAnswered = (T.gameAnswered or 0) + 1
        Log(p.key .. ": the game answered it")
        return
    end
    p.t = p.t + dt
    if p.t < T.PRESS_WAIT then return end
    T.press = nil
    if p.key == "PAD1" and p.what == "answer" then
        T.rescued = (T.rescued or 0) + 1
        Log("PAD1: the game did nothing; given through the API: " .. Said("answer", p.which))
        T.Answer(p.which)
    elseif p.key == "PAD1" and p.what == "reward" and p.which.choice and p.picked == p.which.index and T.CompleteAt() then
        T.rescued = (T.rescued or 0) + 1                  -- (pressed on the reward already picked: the second press)
        Log("PAD1: the game did nothing; reward " .. tostring(p.which.index) .. " was picked, the quest completed")
        T.Answer(T.CompleteAt())
    elseif p.key == "PAD1" and p.what == "reward" and p.which.choice then
        T.rescued = (T.rescued or 0) + 1
        T.choice = p.which.index
        Log("PAD1: the game did nothing; reward " .. tostring(p.which.index) .. " chosen")
        T.Mirror(true)
    elseif p.key == "PAD2" then
        local leave
        for i, a in ipairs(T.page and T.page.answers or {}) do
            if a.leave then leave = i end
        end
        if leave then
            T.rescued = (T.rescued or 0) + 1
            Log("PAD2: the game did nothing; given through the API: " .. Said("answer", leave))
            T.Answer(leave)
        else
            Log("PAD2: the game did nothing, and this page has no goodbye")
        end
    else
        Log(p.key .. ": the game did nothing (the cursor was on " .. Said(p.what, p.which) .. ")")
    end
end

-- The mouse's cover over the game's unseen window: placed where the window is (never anchored to it), in its
-- strata over its buttons, so a click there reaches nothing unseen; windows opened over it still get the mouse
function T.Cover(window)
    if not cover then return end
    local l, b, w, h = Try(window.GetRect, window)
    l, b, w, h = Num(l), Num(b), Num(w), Num(h)
    if not (l and b and w and h) then cover:Hide(); return end
    local k = (Num(Try(window.GetEffectiveScale, window)) or 1) / (Num(Try(UIParent.GetEffectiveScale, UIParent)) or 1)
    cover:ClearAllPoints()
    cover:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l * k, b * k)
    cover:SetSize(w * k, h * k)
    local strata, level = Str(Try(window.GetFrameStrata, window)) or "MEDIUM", Num(Try(window.GetFrameLevel, window)) or 1
    cover:SetFrameStrata(strata)
    cover:SetFrameLevel(level + 20)
    cover:Show()
    -- ours above the cover: where the game's window shares our strata (or is above it), the cover at its level
    -- would sit over the rewards and answers drawn where the window was, and the mouse could not reach them
    local ours = (T.STRATA[strata] or 3) >= T.STRATA.DIALOG and T.ABOVE[strata] or "DIALOG"
    if stage and Str(Try(stage.GetFrameStrata, stage)) ~= ours then stage:SetFrameStrata(ours) end
    if dock and Str(Try(dock.GetFrameStrata, dock)) ~= ours then dock:SetFrameStrata(ours) end
    T.layers = ("the game's window in %s (level %d), its cover at %d, ours in %s"):format(strata, level, level + 20, ours)
end
T.STRATA = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
T.ABOVE = { DIALOG = "FULLSCREEN", FULLSCREEN = "FULLSCREEN_DIALOG", FULLSCREEN_DIALOG = "FULLSCREEN_DIALOG",
            TOOLTIP = "FULLSCREEN_DIALOG" }

---------------------------------------------------------------------------
-- Opening and closing with the game's window
---------------------------------------------------------------------------
local function Unload(f)
    if not f then return end
    if f.model then
        Try(f.model.ClearModel, f.model)
        f.model:Hide()
    end
    f.from, f.talking = nil, nil
    f:Hide()
end

-- Give the game's window back as it was, and put ours away
---------------------------------------------------------------------------
-- The d-pad while the NPC is still speaking: left Back, right Next, up Show all, down Pause (Resume); with
-- Spoken voicing them, its voice (as our buttons). Once the words are all there (and Spoken is quiet) the d-pad
-- is the game's cursor's again, over the answers; a fight, the window closing, or mouse and keyboard give it
-- back at once.
-- Taken by key bindings of our own while it is ours (ns.PadKeys), and watched besides (ns.KeyHeld): the game's
-- own window navigation may come before an addon's bindings, and the debug report says which of the two heard
-- each press. The left stick is watched too, to learn whether it moves the game's cursor over the answers on
-- this client (then the d-pad could stay ours all through).
---------------------------------------------------------------------------
T.DPAD = { PADDLEFT = "back", PADDRIGHT = "next", PADDUP = "all", PADDDOWN = "pause" }
T.DPAD_KEYS = { "PADDLEFT", "PADDRIGHT", "PADDUP", "PADDDOWN" }
T.DPAD_ECHO = 0.25             -- a press the binding took is not taken again as seen held this soon after

-- Whether the NPC is still speaking: words still to come (paused or not), the last ones still being read (their
-- reading time not yet over), or Spoken's voice still on them
function T.Speaking()
    if not T.page then return false end
    local S = ns.TalkSpoken
    if T.voiced and S then
        if Try(S.Speaking) or Try(S.Paused) then return true end
    end
    if T.all or not T.beats or #T.beats == 0 then return false end
    if (T.beat or 1) < #T.beats then return true end
    return (T.t or 0) < T.Hold(T.beats[#T.beats] or "")
end

-- Who has the d-pad: "ours" (the voice controls) or "the game's" (its cursor, over the answers)
function T.DPadOwner()
    if not T.page or not (ns.IsGamepadUI and ns.IsGamepadUI()) or ns.Yes(Call("InCombatLockdown")) then
        return "the game's"
    end
    return T.Speaking() and "ours" or "the game's"
end

function T.DPad(key, how)
    local what = T.DPAD[key]
    if not what then return end
    T.dpadHeard = T.dpadHeard or { binding = 0, held = 0 }
    if how == "binding" then
        T.dpadBoundAt = T.dpadBoundAt or {}
        T.dpadBoundAt[key] = Num(Try(GetTime)) or 0
    end
    T.dpadHeard[how] = (T.dpadHeard[how] or 0) + 1
    T.Log(("d-pad %s (%s): %s"):format(key, how == "binding" and "by our binding" or "seen held", what))
    if what == "back" then T.Back()
    elseif what == "next" then T.Next()
    elseif what == "all" then T.All()
    else T.Pause() end
    T.Buttons()
end

-- Each look: the bindings set or cleared as the owner changes, the buttons' keys shown with it
function T.DPadLook(off)
    local owner = off and "the game's" or T.DPadOwner()
    if owner ~= T.dpadOwner then
        T.dpadOwner = owner
        T.Log(owner == "ours" and "the d-pad: ours (Back, Next, Show all, Pause) while the NPC speaks"
              or "the d-pad: the game's cursor's, over the answers")
        T.Buttons()
    end
    if owner == "ours" and not T.dpadKeys and ns.PadKeys then
        T.dpadKeys = ns.PadKeys("Talk", T.DPAD_KEYS, function(key) T.DPad(key, "binding") end, function()
            T.dpadOwner = "the game's"                  -- (a fight: the bindings are already cleared)
            T.Buttons()
        end)
    end
    if T.dpadKeys then T.dpadKeys:Set(owner == "ours") end
end

-- Each frame: the d-pad watched while it is ours (a press the game's navigation kept from our binding), and the
-- left stick against the game's cursor
function T.DPadWatch()
    T.dpadHeld = T.dpadHeld or {}
    local ours = T.dpadOwner == "ours"
    local now = Num(Try(GetTime)) or 0
    for _, key in ipairs(T.DPAD_KEYS) do
        local down = ns.KeyHeld(key) and true or false
        if ours and down and not T.dpadHeld[key] then
            local bound = T.dpadBoundAt and T.dpadBoundAt[key]
            if not (bound and now - bound < T.DPAD_ECHO) then T.DPad(key, "held") end
        end
        T.dpadHeld[key] = down
    end
    local G = Game("C_GamePad")
    if type(G) ~= "table" or type(G.GetDeviceMappedState) ~= "function" then return end
    local state = Try(G.GetDeviceMappedState, Try(G.GetActiveDeviceID))
    local stick = type(state) == "table" and type(state.sticks) == "table" and state.sticks[1]
    local x = type(stick) == "table" and Num(stick.x)
    local y = type(stick) == "table" and Num(stick.y)
    local pushed = x and y and (x * x + y * y) > 0.36
    if pushed and not T.stickAt then
        T.stickAt = { cursor = CursorButton() }
        T.stickPushed = (T.stickPushed or 0) + 1
    elseif pushed and T.stickAt and not T.stickAt.moved and not rawequal(CursorButton(), T.stickAt.cursor) then
        T.stickAt.moved = true
        T.stickMoved = (T.stickMoved or 0) + 1
        T.Log("the left stick moved the game's cursor")
    elseif not pushed then
        T.stickAt = nil
    end
end

function T.DescribeDPad()
    local h = T.dpadHeard or {}
    local stick = (T.stickPushed or 0) == 0 and "not pushed yet"
        or ("pushed %d times, the game's cursor moved with it %d"):format(T.stickPushed, T.stickMoved or 0)
    return ("the d-pad: %s; its presses heard %d by our binding, %d seen held; left stick %s"):format(
        T.dpadOwner == "ours" and "ours (Back, Next, Show all, Pause) while the NPC speaks"
            or "the game's cursor's, over the answers", h.binding or 0, h.held or 0, stick)
end

function T.GiveBack()
    for _, name in pairs(T.WINDOWS) do
        if ns.IsBlizzardFaded(name) then ns.SetBlizzardFaded(name, false) end
    end
    if stage then
        stage:Hide()
        Unload(stage.you)
        Unload(stage.npc)
        for _, f in ipairs(stage.party) do Unload(f) end
    end
    if cover then cover:Hide() end
    T.HidePointer(false)
    T.Preview(nil)
    T.ShowOther(nil)
    T.mouseItem = nil
    T.DPadLook(true)
    T.press, T.cursor, T.onWhat, T.onWhich = nil, nil, nil, nil
    T.held = {}
    if dock then
        dock:SetParent(holder)
        dock:ClearAllPoints()
        dock:Hide()
    end
    T.talking, T.youSay, T.entering = nil, nil, nil
    T.page, T.window, T.hover, T.voiced = nil, nil, nil, false
end

-- Who is in the scene: you, the NPC, and your party where they are near enough to be seen
local function Gather()
    T.cast = { you = Cast(stage.you, "player", T.FACING), npc = Cast(stage.npc, "npc", -T.FACING), party = 0 }
    for i, f in ipairs(stage.party) do
        local unit = "party" .. i
        if f.room and ns.Yes(Try(UnitIsVisible, unit)) and Cast(f, unit, T.FACING * 0.7) then
            T.cast.party = T.cast.party + 1
        else
            Unload(f)
        end
    end
end

function T.Open(kind, window)
    Build()
    local page = T.Read(kind, window)
    if not page or (not page.text and #page.answers <= 1) then       -- nothing to talk about: the game's own
        T.GiveBack()
        return false
    end
    local before = T.page
    local same = before and before.kind == page.kind and before.text == page.text and before.name == page.name
    T.Preview(nil)                                      -- (the rewards are read anew: a preview shown is of the old)
    T.page, T.window = page, window
    if not same then
        T.beats = T.Beats(page.text)
        if #T.beats == 0 then T.beats = { "" } end
        T.beat, T.t, T.all, T.paused, T.choice, T.heard = 1, 0, false, false, nil, false
        T.opened = T.opened + 1
    end
    -- the game's window: invisible, the mouse kept off it; ours over it
    for _, name in pairs(T.WINDOWS) do
        ns.SetBlizzardFaded(name, rawequal(Game(name), window))
    end
    T.Cover(window)
    if not stage:IsShown() then
        stage:SetAlpha(ns.Calm() and 1 or 0)
        T.entering = not ns.Calm() and 0 or nil
    end
    stage:Show()
    T.Layout()                                     -- (places the figures too)
    if not before or before.name ~= page.name then
        Gather()
    elseif not same and before.name == page.name then
        T.youSay = T.youSay or T.YOU_SAY             -- the talk goes on: you said something to get here
    end
    dock:SetParent(window)
    dock:SetFrameStrata(Str(Try(stage.GetFrameStrata, stage)) or "DIALOG")   -- (as ours is: T.Cover)
    dock:SetFrameLevel(40)
    dock:ClearAllPoints()
    dock:SetPoint("TOPRIGHT", say, "BOTTOMRIGHT", 0, -5)
    dock:Show()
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
    T.events = T.events + 1                      -- (the game answered something: Watch leaves the press to it)
    if event == "QUEST_ACCEPTED" then return end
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
    local cast = T.cast or {}
    return ("on %s; talked %d times, %d answers clicked, %d failures; open %s (%s), beat %s of %s%s; figures: you %s, NPC %s, party %d; reading buttons %s, the game's cursor reached them %s; cursor seen on: %s; spoken: %s"):format(
        tostring(T.running), T.opened, T.answered or 0, T.broken or 0, T.page and T.page.kind or "no",
        T.window and (Str(Try(T.window.GetName, T.window)) or "?") or "-", tostring(T.beat or "-"),
        tostring(T.beats and #T.beats or "-"), T.voiced and ", voiced" or "",
        cast.you or "none", cast.npc or "none", cast.party or 0,
        (dock and dock.SetIgnoreParentAlpha) and "inside the window" or "missing", tostring(T.reached),
        #seen > 0 and table.concat(seen, ", ") or "nothing yet", S and S.Describe and S.Describe() or "-")
        .. ("; controller: %s; A/B heard %d, the game answered %d, given for it %d; its arrow %s; reward previews asked %d, shown %d%s"):format(
            T.Focus(), T.heardPresses or 0, T.gameAnswered or 0, T.rescued or 0,
            T.PointerHidden() and "faded" or "as the game has it", T.previews or 0, T.shownPreviews or 0,
            T.preview and (", showing " .. tostring(T.preview.r.key) .. " by " .. tostring(T.preview.by)) or "")
        .. (T.layers and ("; " .. T.layers) or "") .. (T.grid and ("; rewards laid out " .. T.grid) or "")
        .. (T.order and ("; " .. T.order) or "") .. "; " .. T.DescribeDPad()
end

-- Which window the game gives the controller to (its frame manager, only read)
function T.Focus()
    local mode = Game("GamepadMode")
    local m = type(mode) == "table" and mode.FrameControlsManager
    if type(m) ~= "table" then return "no frame manager" end
    local f = m.focusedFrame
    local name = type(f) == "table" and (Str(Try(f.GetName, f)) or "(unnamed)") or "none"
    return ("focused %s, on the interface %s"):format(name, tostring(ns.Plain(m.isUIFocused)))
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
    if not self.listed and ns.Debug and type(ns.Debug.SECTIONS) == "table" then      -- (in the debug reports)
        self.listed = true
        table.insert(ns.Debug.SECTIONS, { "quest talk", function()
            local out = { T.Describe() }
            for _, line in ipairs(T.log) do out[#out + 1] = line end
            return out
        end })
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

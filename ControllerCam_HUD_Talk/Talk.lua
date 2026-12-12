-- ControllerCam HUD: quest talk. Talking to an NPC becomes a scene, as in a film:
--   * you stand on the left, with your party behind you (those near enough to be seen), and the NPC stands on
--     the right: the game's own 3D models of you all, turned to face each other. The NPC acts out a few of the
--     game's own gestures as a page begins (a wave or a bow the first time, then talk, a shrug now and then, a
--     cheer at the end sometimes), standing still a moment between two, and then rests; you talk as you
--     answer. Whoever speaks steps slowly toward the camera; once the NPC is done the camera turns to you and
--     your party;
--   * between you, all they say at once, as the game's own window has it. Words too long for the screen
--     scroll (the right stick or the mouse wheel), with a sign that more is below. With Spoken voicing them,
--     the words not yet spoken are dimmed a little and the scroll follows the voice. What the quest asks of you
--     and what it pays are under the words; a choice of rewards is picked with the controller's cursor or a
--     click;
--   * under that, your answers, as your own thoughts, trailing back to you. The one the controller's cursor
--     (or the mouse) is on stands out by more than its colour: a lit band behind it in the game's own quest
--     highlight, a bright edge and a pointer that slide to it, its words brighter and set in a little, the
--     others a little dimmer, and the A button beside it. Rewards and buttons light the same way;
--   * Pause and Skip, only while Spoken speaks the NPC's words: they drive Spoken's voice. With the controller,
--     holding right on the d-pad skips it too; a tap of the d-pad is always the game's cursor's, so an answer
--     can be chosen while the voice still speaks.
-- For the game's quest window (greeting, offer, progress, reward) and its gossip window. Spoken's own words on
-- screen are Spoken's to show or not: with its "Voice only" style it draws nothing, and the scene is ours.
--
-- How it stays out of the game's way (native is law; this window of ours is opt-in and experimental):
--   * the game's window keeps running, only made invisible under ours (ns.SetBlizzardFaded: never hidden,
--     moved or written to; Spoken and the game still see it open). A cover of ours over it takes the mouse,
--     so nothing invisible is clicked.
--   * the controller stays the game's: its cursor moves over the game's own buttons as always, and A, B and
--     the d-pad do what they always do there; no key of the controller is ever bound. Ours shows which answer
--     that cursor is on (read from SmartNavigation; set only once a page, onto the first answer, when it is on
--     nothing of ours, and back onto the answer it left should the d-pad walk it out of the game's window, as
--     onto the party's raid tab at the screen's edge), so you see what A will do, and the game's arrow fades
--     while ours shows it. With the controller the mouse lights an answer only while it moved last: a pointer
--     left resting on an answer never pins it.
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

T.COL = 520                    -- the conversation's width, between you and the NPC (narrow enough to leave the
                               -- faces beside it in sight; long words grow it taller instead)
T.THINK = 520                  -- your answers' width (under the NPC's words): as wide as theirs; its own colour
                               -- and the gap between keep it apart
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
T.LEAVE = 0.18                 -- and its panels fading out once the talk is over
T.YOU_SAY = 1.4                -- your lips move this long when you answer
-- text sizes, before the HUD's text size setting (ns.FontString scales them by it: 1.5 on a TV by default)
T.NAME, T.WORDS, T.SMALL, T.TASK, T.ANSWER = 15, 13, 11, 12, 13
T.ROW_ROOM = 12                -- an answer's height: its words' height and this much (T.RowH)
T.ROW_GAP = 3                  -- between two answers
T.ITEM = 32                    -- a reward's side
T.PER_ROW = 2                  -- rewards in a row, as the game's window has them (T.Grid reads its own)
T.TIP_ROOM = 300               -- the room a reward's preview needs beside the panel
T.BUTTON_W, T.BUTTON_H = 76, 22
T.TOP = 36                     -- room kept over the NPC's panel, at the top of the screen
T.MIN_LINES = 4                -- the words get at least this many lines' room before they scroll
T.SCROLL = 520                 -- the right stick's scroll at full push, a second
T.WHEEL = 3                    -- the mouse wheel's scroll, in lines a notch
T.STICK = 0.25                 -- the right stick counts as pushed past this
T.FOLLOW = 4                   -- after you scroll, the voice leaves the scroll to you this long
T.FADE = 0.35                  -- the words fading in
T.LIPS = 2.4                   -- a page's words take at least this long to say,
T.LIPS_MAX = 12                -- ...and at most this long,
T.SPEAK_RATE = 15              -- ...at this many letters a second: the NPC's gestures are as many as fit in it
T.TALK_LOOP = 2.2              -- your talk animation started again this often while you answer, where the game
                               -- does not say when it ends (OnAnimFinished)
-- The NPC's gestures, the game's own emote animations (AnimationData) as /wave, /bow, /talk, /talkex, /talkq (its
-- palms-up shrug) and /cheer play them: a few as a page begins, never the whole of a long voice
T.ANIMS = { greet = 67, bow = 66, talk = 60, exclaim = 64, shrug = 65, cheer = 68 }
T.BEAT_TIME = { greet = 2.4, bow = 2.4, talk = 2.2, exclaim = 2.2, shrug = 2.2, cheer = 3.0 }
                               -- a gesture lasts this long, where the game does not say when it ends
T.BEAT_MIN = 0.3               -- (an end the game reports sooner than this is the last gesture's, not this one's)
T.BEAT_GAP = 0.5               -- standing still this long between two gestures
T.BEATS = 3                    -- talk gestures in a page at most
T.BOW = 0.3                    -- the first greeting is a bow this often, else a wave
T.SHRUG = 0.25                 -- a talk gesture after the first is a shrug this often,
T.EXCLAIM = 0.35               -- ...else, with a "!" in their words, an exclamation this often
T.CHEER = 0.2                  -- a cheer to end the page this often,
T.CHEER_DONE = 0.6             -- ...and this often as you hand a quest in
T.LISTEN = 0.15                -- once the NPC is done: the camera on you and your party, stepped in this far
T.GLIDE = 18                   -- the selection's move to another answer: this quick (a share a second)
T.DIM = 0.68                   -- the answers and rewards not chosen, while one is
T.UNSPOKEN = 0.55              -- the words Spoken has not reached yet: this bright
T.LOOK = 0.1                   -- where the game's cursor is: looked at this often
T.TALK_ANIM, T.REST_ANIM = 60, 0
T.PUSH = 0.33                  -- the one speaking steps this share of the way to the camera (0.33: a third bigger
                               -- than half again), and down as far as keeps their head in sight. Their model is
                               -- moved, never its frame or camera: the game redraws a model afresh when those
                               -- change, and a push-in that changed them each frame flashed (seen, 2026-12-05)
T.DEPTH, T.MIDDLE = 4, 1       -- where the game does not say: its camera this far off, the model's middle this high
T.RELOADS = 3                  -- a model loaded more often than this while pushed in is left full length
T.PUSH_IN = 1.4                -- ...slowly (seconds: a time constant, most of the way in after three of them)
T.PUSH_OUT = 0.6               -- ...and back out to full length a little quicker once they are quiet
T.SETTLE = 0.002               -- a change smaller than this is not drawn
T.FIT_ROOM = 1.1               -- an NPC may stand this much taller in its frame than you in yours before it is
                               -- shrunk to fit (T.Fit: a dryad's head was lost over the scene, 2026-12-09)
T.FIT_MIN = 0.4                -- ...to no less than this share of its size
T.FIT_WAIT = 3                 -- seconds the game has to say how tall a model is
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
T.LIT = { 0.55, 0.82, 1 }      -- the answer the game's cursor (or the mouse) is on: its band and edge
T.CHOSEN = { 1, 0.98, 0.92 }   -- its words: near white, brighter than any other text of the panel
T.OFF = { 0.45, 0.45, 0.45 }   -- an answer that cannot be given yet
T.SAY_FILL = { 0.08, 0.06, 0.04, 0.9 }
T.THINK_FILL = { 0.04, 0.05, 0.08, 0.88 }
T.DISC = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
-- the game's own art for a chosen line: the quest and gossip windows' title highlight, the menus' arrow, the
-- ready check's tick (a reward picked), the chat's scroll-down arrow (more words below)
T.BAND = "Interface\\QuestFrame\\UI-QuestTitleHighlight"
T.ARROW = "Interface\\ChatFrame\\ChatFrameExpandArrow"
T.TICK = "Interface\\RaidFrame\\ReadyCheck-Ready"
T.MORE = "Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up"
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
-- The words: all of them at once, in their paragraphs. Split into sentences only so that, while Spoken voices
-- them, the ones it has not reached yet can be dimmed a little.
---------------------------------------------------------------------------
-- The text's sentences: after . ! ? (and a closing quote) and a space, or after a full stop of Chinese or
-- Korean punctuation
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

-- The text's paragraphs, each a list of its sentences: { { "You there!", "The wolves..." }, { "Bring me..." } }
function T.Parts(text)
    text = Str(text)
    if not text then return {} end
    text = text:gsub("\r", "")
    local parts = {}
    for para in (text .. "\n\n"):gmatch("(.-)\n[ \t\r\n]*\n") do
        para = para:gsub("[ \t\r\n]+", " "):gsub("^ ", ""):gsub(" $", "")
        if para ~= "" then parts[#parts + 1] = Sentences(para) end
    end
    return parts
end

-- How many sentences the parts have, and how many letters
function T.Count(parts)
    local n, letters = 0, 0
    for _, para in ipairs(parts or {}) do
        for _, s in ipairs(para) do n, letters = n + 1, letters + Letters(s) end
    end
    return n, letters
end

-- The sentence a voice is in, by how far through the words it is (0 to 1)
function T.SentenceAt(parts, progress)
    local n, total = T.Count(parts)
    if n == 0 then return 0 end
    local want, at, i = (progress or 0) * total, 0, 0
    for _, para in ipairs(parts) do
        for _, s in ipairs(para) do
            i, at = i + 1, at + Letters(s)
            if want < at then return i end
        end
    end
    return n
end

-- The words to show: every paragraph, a blank line between. With `upto`, the sentences after that one (those
-- a voice has not reached yet) are dimmed: a colour code of the words' own colour, less bright.
function T.Prose(parts, upto)
    local dim = upto and ("|cff%02x%02x%02x"):format(T.SAYS[1] * T.UNSPOKEN * 255, T.SAYS[2] * T.UNSPOKEN * 255,
                                                     T.SAYS[3] * T.UNSPOKEN * 255)
    local out, i = {}, 0
    for _, para in ipairs(parts or {}) do
        local line = {}
        for _, s in ipairs(para) do
            i = i + 1
            line[#line + 1] = (dim and i > upto) and (dim .. s .. "|r") or s
        end
        out[#out + 1] = table.concat(line, " ")
    end
    return table.concat(out, "\n\n")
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

-- Whether a quest of yours is ready to hand in (the gold question mark, as the game's window has it; the grey one
-- while it is not): as the game's list says, else as your quest log has it (this client's list may not say)
function T.Done(said, id)
    if ns.Yes(said) and said ~= 0 then return true end
    id = Num(id)
    local QL = Game("C_QuestLog")
    if not id or type(QL) ~= "table" then return false end
    return Try(QL.ReadyForTurnIn, id) == true or Try(QL.IsComplete, id) == true
end

-- A quest of yours marked by the game's own hand, as its gossip window marks it (gold or grey, a daily's blue,
-- an important quest's): true when the game drew it, else ours draws the plain mark
function T.Mark(texture, mark)
    local QU = Game("QuestUtil")
    if not (mark and mark.id and type(QU) == "table" and type(QU.ApplyQuestIconActiveToTextureForQuestID) == "function") then
        return false
    end
    local q = mark.q or {}
    return pcall(QU.ApplyQuestIconActiveToTextureForQuestID, texture, mark.id, mark.done, q.isLegendary, q.frequency,
        q.isRepeatable, q.isImportant, q.isMeta) and true or false
end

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
        local done = T.Done(q.isComplete, id)
        page.marks = (page.marks and (page.marks .. ", ") or "") .. ("%s %s (the list said %s)"):format(
            tostring(Str(q.title)), done and "ready to hand in" or "not done", tostring(ns.Plain(q.isComplete)))
        page.answers[#page.answers + 1] = { text = Str(q.title), icon = done and T.ICON.active or T.ICON.incomplete,
                                            mark = { id = Num(id), done = done, q = q },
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
        local title, done = Call("GetActiveTitle", i)
        page.answers[#page.answers + 1] = { text = Str(title), icon = T.Done(done, Call("GetActiveQuestID", i)) and T.ICON.active or T.ICON.incomplete,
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

-- The party member the game says shared a quest (as the one giving it, or by name), else nil
function T.Sharer(name)
    local mine = Str(Try(UnitName, "player"))
    for i = 1, T.PARTY do
        local unit = "party" .. i
        if ns.Yes(Try(UnitIsUnit, "npc", unit)) then return unit end
        if name and name ~= mine and Str(Try(UnitName, unit)) == name then return unit end
    end
end

function T.Read(kind, window)
    local fill = READ[kind]
    if not fill then return nil end
    local page = { kind = kind, window = window, answers = {}, rewards = {} }
    page.name = Str(Try(UnitName, "npc"))
    -- a quest shared by your party, or one an item of yours starts: the game names you as the one giving it.
    -- Then the one who shared it stands across from you (the game rarely says who: your party does), or no one
    page.shared = ns.Yes(Try(UnitIsUnit, "npc", "player")) and (T.itemStart and "item" or "party") or nil
    if page.shared then
        page.sharer = page.shared == "party" and T.Sharer(page.name) or nil
        page.name = page.sharer and Str(Try(UnitName, page.sharer))
            or (page.shared == "party" and Word("PARTY", "Party")) or nil
    end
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
        .. (page.marks and ("; quests marked: " .. page.marks) or "")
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

-- The HUD's text size setting: every size here is multiplied by it (ns.FontString does so for the fonts)
local function K() return Num(ns.db and ns.db.textScale) or 1 end
T.K = K

-- A text's height in a font string of `size` (before the text size setting), as the game measures it, else
-- guessed from its letters
local function Height(fs, size, width, text)
    if text ~= nil then fs:SetText(text) end
    local h = Num(Try(fs.GetStringHeight, fs))
    if h and h > 0 then return math.ceil(h) end
    local px = size * K()
    local plain = tostring(Str(Try(fs.GetText, fs)) or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    local lines = 0
    for para in (plain .. "\n"):gmatch("(.-)\n") do
        local per = math.max(10, math.floor((width or 300) / (px * 0.5)))
        lines = lines + math.max(1, math.ceil(Letters(para) / per))
    end
    return math.max(1, lines) * (px + 4)
end
T.Height = Height

-- One line of words of `size`, with its spacing: how tall
function T.Line(size) return math.ceil(size * K() + 4) end
-- An answer's height
function T.RowH() return math.ceil(T.ANSWER * K() + T.ROW_ROOM) end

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
        -- an animation plays once: the NPC's gesture is over as it ends, your talk started again
        pcall(model.SetScript, model, "OnAnimFinished", function()
            f.ends = (f.ends or 0) + 1
            local a = T.act
            if stage and rawequal(f, stage.npc) and a and not a.done then
                if a.phase == "beat" and a.t >= T.BEAT_MIN then a.ended = true end
            elseif f.talking and f.from == "model" then
                f.talkFor = 0
                Try(model.SetAnimation, model, T.TALK_ANIM)
            end
        end)
        pcall(model.SetScript, model, "OnModelLoaded", function()
            f.loads = (f.loads or 0) + 1                -- (counted: a push-in that reloads the model would flash)
            if (f.zoom or 0) > 0 and f.loads > T.RELOADS and not f.still then
                f.still, f.zoom = true, 0               -- moving it reloads it here: this one is not pushed in
                T.Log("a model reloaded as it was pushed in: the push-in stopped for it")
            end
            T.Pose(f)
        end)
    end
    f:Hide()
    return f
end

function T.Pose(f)
    local m = f and f.model
    if not m or f.from ~= "model" then return end
    Try(m.SetPortraitZoom, m, 0)
    Try(m.SetCamDistanceScale, m, 1)
    Try(m.SetModelScale, m, f.scale or 1)
    Try(m.SetFacing, m, f.facing or 0)
    Try(m.SetAnimation, m, T.Gesture(f) or (f.talking and T.TALK_ANIM) or T.REST_ANIM)
    T.Measure(f)
    T.Step(f)
end

-- How far a figure's camera stands from what it looks at, and how high that is (the middle of the model, its
-- feet at 0): the game's own full-length framing, read once the model is loaded. A grown man's otherwise.
function T.Measure(f)
    local m = f and f.model
    if not m then return end
    local cx, cy, cz = Try(m.GetCameraPosition, m)
    local tx, ty, tz = Try(m.GetCameraTarget, m)
    cx, cy, cz, tx, ty, tz = Num(cx), Num(cy), Num(cz), Num(tx), Num(ty), Num(tz)
    local d = (cx and cy and cz and tx and ty and tz)
        and math.sqrt((cx - tx) ^ 2 + (cy - ty) ^ 2 + (cz - tz) ^ 2) or nil
    f.depth = (d and d > 0.1 and d < 100) and d or T.DEPTH
    f.middle = (tz and tz > 0.05 and tz < 50) and tz or T.MIDDLE
    f.measured = d ~= nil
end

-- A figure's model put where its push-in (f.zoom) has it: toward its camera by that share of the way, and down
-- by as much of its middle's height, so its head stays in sight as it grows
function T.Step(f)
    local m = f and f.model
    if not m then return end
    local z = f.zoom or 0
    Try(m.SetPosition, m, z * (f.depth or T.DEPTH), 0, -z * (f.middle or T.MIDDLE))
    f.sent = z
end

-- Put a unit in a figure, turned by `facing`; returns how it was drawn ("model", or nil for nothing)
local function Cast(f, unit, facing)
    f.facing, f.talking, f.from, f.unit = facing, false, nil, unit
    f.zoom, f.depth, f.middle, f.measured = 0, nil, nil, nil   -- someone new: seen full length first
    f.loads, f.still = 0, nil
    f.scale, f.top, f.tall = nil, nil, nil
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
    if stage and (rawequal(f, stage.you) or rawequal(f, stage.npc)) then T.Gauge(f, unit) end
    return f.from
end

-- How tall a figure's model is: the game's camera on a model is the model's own, and some (a dryad, a keeper of
-- the grove) are framed closer than their height allows, their heads lost over the scene. The game says how tall
-- a unit's model is only through an actor of its ModelScene (its bounding box): one hidden actor each for you
-- and the NPC, read once loaded. An NPC that stands taller in its frame than you in yours is shrunk to fit as you
-- do (T.Fit); with no ModelScene, or no height said, they stand as the game frames them.
function T.Probe()
    if T.probe ~= nil then return T.probe or nil end
    T.probe = false
    local ok, scene = pcall(CreateFrame, "ModelScene", nil, UIParent)
    if not ok or type(scene) ~= "table" or type(scene.CreateActor) ~= "function" then return nil end
    Try(scene.SetSize, scene, 8, 8)
    Try(scene.SetPoint, scene, "TOPRIGHT", UIParent, "BOTTOMLEFT", 0, 0)    -- (off the screen)
    T.probe = { scene = scene, actors = {} }
    return T.probe
end

function T.Gauge(f, unit)
    local probe = T.Probe()
    if not probe then return end
    local key = rawequal(f, stage.you) and "you" or "npc"
    local actor = probe.actors[key]
    if not actor then
        actor = Try(probe.scene.CreateActor, probe.scene)
        if type(actor) ~= "table" then return end
        probe.actors[key] = actor
        Try(actor.SetAlpha, actor, 0)
    end
    local ok, set = pcall(actor.SetModelByUnit, actor, unit)
    if not ok or set == false then return end
    f.tall = { actor = actor, waited = 0 }
end

-- The bottom and top of an actor's model (its bounding box: two vectors, or six numbers), once loaded
local function Box(actor)
    local a, b, c, d, e, g = Try(actor.GetActiveBoundingBox, actor)
    local lo, hi
    if type(a) == "table" then
        lo, hi = Num(a.z), type(b) == "table" and Num(b.z) or nil
    else
        lo, hi = Num(c), Num(g)
    end
    if lo and hi and hi - lo > 0.1 then return lo, hi end
end

-- Each frame, until both are measured: how tall you and the NPC are, then the NPC shrunk to fit if need be
function T.Fit(dt)
    if not stage then return end
    local npc, you = stage.npc, stage.you
    for _, f in ipairs({ you, npc }) do
        local t = f.tall
        if t and not t.done then
            t.waited = t.waited + (dt or 0)
            local lo, hi = Box(t.actor)
            if hi then
                f.top, t.done = hi - lo, true
            elseif t.waited >= T.FIT_WAIT then
                t.done = true
            end
        end
    end
    if npc.scale or not (npc.tall and npc.tall.done and you.tall and you.tall.done) then return end
    npc.scale = 1
    if not (npc.top and you.top and npc.measured and you.measured) then return end
    -- how far over its camera's aim the head stands, for its camera's distance: you as the measure
    local room = (you.top - you.middle) / you.depth * T.FIT_ROOM
    local reach = (npc.top - npc.middle) / npc.depth
    if reach <= room then return end
    local k = math.max(T.FIT_MIN, math.min(1, (room * npc.depth + npc.middle) / npc.top))
    npc.scale = k
    if npc.model and npc.from == "model" then Try(npc.model.SetModelScale, npc.model, k) end
    T.Log(("a tall NPC (%s, %.1f high): shrunk to %.2f to stand in the scene"):format(
        tostring(T.page and T.page.name or "?"), npc.top, k))
end


local function Talking(f, on)
    if not (f and f.from == "model") or f.talking == on then return end
    f.talking = on
    f.talkFor = 0
    Try(f.model.SetAnimation, f.model, on and T.TALK_ANIM or T.REST_ANIM)
end

-- Each frame: you, answering, with a model that never says its animation ended (OnAnimFinished), have it
-- started again every T.TALK_LOOP, so your lips keep moving for as long as you talk
function T.KeepTalking(dt)
    for _, f in ipairs(stage and { stage.you } or {}) do
        if f.talking and f.from == "model" and (f.ends or 0) == 0 then
            f.talkFor = (f.talkFor or 0) + (dt or 0)
            if f.talkFor >= T.TALK_LOOP then
                f.talkFor = 0
                f.again = (f.again or 0) + 1
                Try(f.model.SetAnimation, f.model, T.TALK_ANIM)
            end
        end
    end
end

-- The NPC acting out a page: a few gestures, each followed by a moment standing still, then at rest. Which ones
-- vary: a wave or a bow to greet you the first time, talk, now and then a shrug (or, with a "!" in the words, an
-- exclamation), and sometimes a cheer to end on, more often as you hand a quest in.
T.Roll = function() return math.random() end

function T.ActScript(page, first)
    local Roll = T.Roll
    local beats = {}
    if first then beats[1] = Roll() < T.BOW and "bow" or "greet" end
    local loud = tostring(page and page.text or ""):find("!", 1, true) ~= nil
    local each = (T.BEAT_TIME.talk or 2.2) + T.BEAT_GAP
    local n = math.max(1, math.min(T.BEATS, math.floor((T.lipsFor or T.LIPS) / each + 0.5)))
    local last
    for i = 1, n do
        local b = "talk"
        if i > 1 and last == "talk" then                -- (never two shrugs in a row)
            if Roll() < T.SHRUG then
                b = "shrug"
            elseif loud and Roll() < T.EXCLAIM then
                b = "exclaim"
            end
        end
        beats[#beats + 1], last = b, b
    end
    if Roll() < ((page and page.kind == "reward") and T.CHEER_DONE or T.CHEER) then beats[#beats + 1] = "cheer" end
    return beats
end

-- A new page: the NPC acts it out from the start (greeting you first when `first`)
function T.Act(first)
    T.act = { beats = T.ActScript(T.page, first), i = 0, phase = "gap", t = T.BEAT_GAP }
end

-- Whether the NPC is still acting
function T.Acting()
    return T.act ~= nil and not T.act.done
end

-- The animation of the gesture a figure is in, or nil (only the NPC, mid-gesture)
function T.Gesture(f)
    local a = T.act
    if not (a and not a.done and a.phase == "beat" and stage and rawequal(f, stage.npc)) then return nil end
    return T.ANIMS[a.beats[a.i]]
end

-- Each frame: the NPC's next gesture, or the moment's stillness between two. They wait while you speak.
function T.Perform(dt)
    local a = T.act
    if not a or a.done or T.youSay then return end
    local f = stage and stage.npc
    local model = f and f.from == "model" and f.model or nil
    a.t = a.t + (dt or 0)
    for _ = 1, #a.beats * 2 + 2 do
        if a.phase == "beat" then
            local long = T.BEAT_TIME[a.beats[a.i]] or T.TALK_LOOP
            if not a.ended and a.t < long then return end
            a.t = a.ended and 0 or (a.t - long)
            a.phase, a.ended = "gap", nil
            if model then Try(model.SetAnimation, model, T.REST_ANIM) end
        else
            if a.t < T.BEAT_GAP then return end
            a.t = a.t - T.BEAT_GAP
            a.i = a.i + 1
            local beat = a.beats[a.i]
            if not beat then
                a.done = true                           -- at rest: the camera turns to you
                return
            end
            a.phase = "beat"
            if model then Try(model.SetAnimation, model, T.ANIMS[beat] or T.TALK_ANIM) end
        end
    end
end

function T.DescribeFit()
    if not stage then return "" end
    local you, npc = stage.you, stage.npc
    if T.probe == false then return "heights: no ModelScene" end
    local function H(f) return f.top and ("%.1f"):format(f.top) or (f.tall and not f.tall.done and "waiting" or "not told") end
    local id = npc.model and Num(Try(npc.model.GetModelFileID, npc.model))
    return ("heights: you %s, NPC %s%s, model file %s"):format(H(you), H(npc),
        (npc.scale and npc.scale < 1) and (", shrunk to %.2f"):format(npc.scale) or "", id and tostring(id) or "?")
end

function T.DescribeAct()
    local a = T.act
    if not a then return "" end
    return ("; the NPC's gestures: %s (%s)"):format(table.concat(a.beats, ", "),
        a.done and "done, the camera on you" or ("on %d of %d"):format(math.max(a.i, 0), #a.beats))
end

-- The camera on the one speaking, as a film cuts between two people talking: it pushes in slowly from full
-- length toward their chest while they talk (the NPC while it acts, you while you answer), and eases back out
-- to full length once they are quiet. Once the NPC is done it turns to you and your party (the side across from
-- the NPC: you alone with a quest your party shares), stepped in a little (T.LISTEN). Done by
-- stepping the model toward its camera (T.Step): its frame and camera never change, as the game redraws a model
-- afresh when they do (both flashed, eased each frame). None with the game's reduced motion.

-- A figure's frame where T.Place stood it (f.base)
function T.Frame(f)
    local b = f and f.base
    if not b then return end
    f:SetSize(b.w, b.h)
    f:ClearAllPoints()
    f:SetPoint(b.point, UIParent, "BOTTOM", b.x, b.y)
end

function T.Camera(dt)
    if not stage or (T.PUSH or 0) <= 0 then return end
    local speaker = (T.youSay and stage.you) or (T.Acting() and stage.npc) or nil
    local listen = not speaker and T.act ~= nil and T.act.done
    local shared = T.page and T.page.shared
    local calm = ns.Calm()
    local figures = { stage.you, stage.npc }
    for _, f in ipairs(stage.party) do figures[#figures + 1] = f end
    for _, f in ipairs(figures) do
        if f.from == "model" and f.model then
            local ours = rawequal(f, stage.you) or (not shared and not rawequal(f, stage.npc))
            local goal = (not calm and not f.still)
                and ((rawequal(f, speaker) and T.PUSH) or (listen and ours and T.LISTEN)) or 0
            local z = f.zoom or 0
            if calm then
                z = 0
            else
                local tau = goal > z and T.PUSH_IN or T.PUSH_OUT
                z = z + (goal - z) * math.min(1, (dt or 0) / tau)
                if math.abs(goal - z) < T.SETTLE then z = goal end
            end
            f.zoom = z
            if f.sent == nil or math.abs(z - f.sent) >= T.SETTLE or (z == goal and f.sent ~= z) then
                T.Step(f)
            end
        end
    end
end

-- The light of the one chosen (an answer, a reward, a button), the same wherever it is: a faint fill of the
-- light's colour, and over it the game's own quest highlight, tinted. Drawn on `f` itself, under its words.
-- Returns the band (shown or hidden with the fill: Lit below).
local function LightBand(f)
    local fill = Paint(f:CreateTexture(nil, "BACKGROUND", nil, 1), T.LIT[1], T.LIT[2], T.LIT[3], 0.13)
    fill:SetAllPoints(f)
    local band = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    band:SetTexture(T.BAND)
    Try(band.SetBlendMode, band, "ADD")
    band:SetVertexColor(T.LIT[1], T.LIT[2], T.LIT[3], 0.85)
    band:SetAllPoints(f)
    band.with = { fill }
    band:Hide()
    fill:Hide()
    return band
end

-- Show or hide a light and what goes with it
local function Lit(t, on)
    on = on and true or false
    Shown(t, on)
    for _, other in ipairs(t.with or {}) do Shown(other, on) end
end
T.Lit = Lit

-- A bright line along one side of `f` (the chosen one's edge)
local function Edge(f, side, thick, layer)
    local t = Paint(f:CreateTexture(nil, layer or "OVERLAY"), T.LIT[1], T.LIT[2], T.LIT[3], 1)
    if side == "LEFT" or side == "RIGHT" then
        t:SetPoint("TOP" .. side, f, "TOP" .. side, 0, 0)
        t:SetPoint("BOTTOM" .. side, f, "BOTTOM" .. side, 0, 0)
        t:SetWidth(thick)
    else
        t:SetPoint(side .. "LEFT", f, side .. "LEFT", 0, 0)
        t:SetPoint(side .. "RIGHT", f, side .. "RIGHT", 0, 0)
        t:SetHeight(thick)
    end
    return t
end

local function MakeButton(parent, text, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(T.BUTTON_W, T.BUTTON_H)
    Paint(b:CreateTexture(nil, "BACKGROUND"), 0.07, 0.06, 0.05, 0.9):SetAllPoints(b)
    local line = Paint(b:CreateTexture(nil, "BORDER"), 0.86, 0.7, 0.42, 0.7)
    line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
    line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    line:SetHeight(1)
    -- lit while the game's cursor or the mouse is on it: the band, and a bright line under it (T.Mirror)
    b.lit = LightBand(b)
    b.lit.with[#b.lit.with + 1] = Edge(b, "BOTTOM", 2)
    Lit(b.lit, false)
    b.label = ns.FontString(b, T.SMALL, "CENTER")
    b.label:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.label:SetText(text)
    b:SetScript("OnClick", ns.Protect(onClick))
    b:SetScript("OnEnter", ns.Protect(function(self) T.mouseButton = self; T.Mirror(true) end))
    b:SetScript("OnLeave", ns.Protect(function(self)
        if rawequal(T.mouseButton, self) then T.mouseButton = nil end
        T.Mirror(true)
    end))
    return b
end

-- An answer: its icon and words, lit while the game's cursor (or the mouse) is on it; a click gives it. The lit
-- one: its band (r.lit), its words brighter and set in a little (r.k, eased: T.Glide); the edge and pointer
-- beside it slide from the one lit before (think.sel)
local function Row(i)
    local r = T.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, think)
    r:SetSize(10, T.RowH())
    r:SetFrameLevel((Num(Try(think.GetFrameLevel, think)) or 20) + 2)
    r:EnableMouse(true)
    r.lit = LightBand(r)
    r.k = 0
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(16, 16)
    r.icon:SetPoint("LEFT", r, "LEFT", 10, 0)
    r.text = ns.FontString(r, T.ANSWER, "LEFT")
    r.text:SetPoint("LEFT", r, "LEFT", 32, 0)
    if r.text.SetWordWrap then r.text:SetWordWrap(true) end
    r.key = ns.FontString(r, T.ANSWER, "RIGHT")
    r.key:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    r:SetScript("OnEnter", ns.Protect(function() T.hover, T.hoverAt = i, Num(Try(GetTime)) or 0; T.Mirror(true) end))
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
    -- the cursor (or the mouse) on it: the band behind the cell, as an answer's, and a bright frame round the
    -- icon, a step out from the picked one's ring (both can show)
    it.lit = LightBand(it)
    local frame = it.lit.with
    for _, side in ipairs({ { "TOPLEFT", -4, 4, "TOPRIGHT", 4, 2 }, { "BOTTOMLEFT", -4, -2, "BOTTOMRIGHT", 4, -4 },
                            { "TOPLEFT", -4, 4, "BOTTOMLEFT", -2, -4 }, { "TOPRIGHT", 2, 4, "BOTTOMRIGHT", 4, -4 } }) do
        local t = Paint(it:CreateTexture(nil, "OVERLAY"), T.LIT[1], T.LIT[2], T.LIT[3], 1)
        t:SetPoint("TOPLEFT", it.box, side[1], side[2], side[3])
        t:SetPoint("BOTTOMRIGHT", it.box, side[4], side[5], side[6])
        frame[#frame + 1] = t
    end
    Lit(it.lit, false)
    -- picked: a gold ring round the icon, a gold wash over the cell and the game's tick on the icon's corner (a
    -- shape as well as a colour: the cursor's light is blue, and both can show)
    it.ring = Paint(it:CreateTexture(nil, "BACKGROUND", nil, -1), T.GOLD[1], T.GOLD[2], T.GOLD[3], 1)
    it.ring:SetPoint("TOPLEFT", it.box, "TOPLEFT", -2, 2)
    it.ring:SetPoint("BOTTOMRIGHT", it.box, "BOTTOMRIGHT", 2, -2)
    it.ring:Hide()
    it.pick = Paint(it:CreateTexture(nil, "BORDER"), T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.18)
    it.pick:SetAllPoints(it)
    it.pick:Hide()
    it.tick = it:CreateTexture(nil, "OVERLAY", nil, 2)
    it.tick:SetTexture(T.TICK)
    it.tick:SetSize(16, 16)
    it.tick:SetPoint("CENTER", it.box, "TOPRIGHT", -2, -2)
    it.tick:Hide()
    it.count = ns.FontString(it, 10, "RIGHT")
    it.count:SetPoint("BOTTOMRIGHT", it.box, "BOTTOMRIGHT", -2, 2)
    it.name = ns.FontString(it, T.SMALL, "LEFT")
    it.name:SetPoint("LEFT", it.box, "RIGHT", 8, 0)
    it.name:SetPoint("RIGHT", it, "RIGHT", -4, 0)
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
    -- the words, all of them, in a view that shows as many as the screen has room for; more scroll (T.Scroll),
    -- with a sign at the view's foot while more is below
    say.view = CreateFrame("Frame", nil, say)
    Try(say.view.SetClipsChildren, say.view, true)
    say.page = CreateFrame("Frame", nil, say.view)       -- (the words' page, moved up and down in the view)
    say.words = ns.FontString(say.page, T.WORDS, "LEFT")
    say.words:SetPoint("TOPLEFT", say.page, "TOPLEFT", 0, 0)
    say.words:SetTextColor(T.SAYS[1], T.SAYS[2], T.SAYS[3])
    if say.words.SetWordWrap then say.words:SetWordWrap(true) end
    if say.words.SetSpacing then say.words:SetSpacing(3) end
    if say.words.SetJustifyV then say.words:SetJustifyV("TOP") end
    say.more = CreateFrame("Frame", nil, say)
    say.more:SetHeight(30)
    say.more:SetFrameLevel((Num(Try(say.GetFrameLevel, say)) or 20) + 3)
    say.more:SetPoint("BOTTOMLEFT", say.view, "BOTTOMLEFT", 0, 0)
    say.more:SetPoint("BOTTOMRIGHT", say.view, "BOTTOMRIGHT", 0, 0)
    say.more.shade = say.more:CreateTexture(nil, "BACKGROUND")   -- (the last line fades into the panel)
    say.more.shade:SetAllPoints(say.more)
    say.more.shade:SetColorTexture(1, 1, 1, 1)
    local Color = rawget(_G, "CreateColor")
    local f = T.SAY_FILL
    if not (Color and say.more.shade.SetGradient and pcall(say.more.shade.SetGradient, say.more.shade, "VERTICAL",
            Color(f[1], f[2], f[3], 1), Color(f[1], f[2], f[3], 0))) then
        say.more.shade:SetColorTexture(f[1], f[2], f[3], 0.6)
    end
    say.more.arrow = say.more:CreateTexture(nil, "ARTWORK")
    say.more.arrow:SetTexture(T.MORE)
    say.more.arrow:SetSize(22, 22)
    say.more.arrow:SetPoint("BOTTOMRIGHT", say.more, "BOTTOMRIGHT", 0, -4)
    say.more.text = ns.FontString(say.more, T.SMALL, "RIGHT")
    say.more.text:SetPoint("RIGHT", say.more.arrow, "LEFT", -2, 2)
    say.more.text:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    say.more:Hide()
    if say.EnableMouseWheel then say:EnableMouseWheel(true) end
    say:SetScript("OnMouseWheel", ns.Protect(function(_, delta) T.Wheel(delta) end))
    say.taskHead = ns.FontString(say, T.SMALL, "LEFT")
    say.taskHead:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    say.task = ns.FontString(say, T.TASK, "LEFT")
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
    measure = ns.FontString(say.view, T.WORDS, "LEFT")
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
    -- the chosen answer's edge and the pointer at it, over the rows: they slide from one answer to the next
    think.sel = CreateFrame("Frame", nil, think)
    think.sel:SetFrameLevel((Num(Try(think.GetFrameLevel, think)) or 20) + 6)
    think.sel:SetSize(3, T.RowH())
    think.sel.edge = Paint(think.sel:CreateTexture(nil, "OVERLAY"), T.LIT[1], T.LIT[2], T.LIT[3], 1)
    think.sel.edge:SetAllPoints(think.sel)
    think.sel.arrow = think.sel:CreateTexture(nil, "OVERLAY")
    think.sel.arrow:SetTexture(T.ARROW)
    think.sel.arrow:SetVertexColor(T.LIT[1], T.LIT[2], T.LIT[3])
    think.sel.arrow:SetSize(16, 16)
    think.sel.arrow:SetPoint("RIGHT", think.sel, "LEFT", -1, 0)
    think.sel:Hide()
    think.who = ns.FontString(think, T.SMALL, "LEFT")
    think.who:SetTextColor(T.YOURS[1], T.YOURS[2], T.YOURS[3])
    think.warn = ns.FontString(think, T.SMALL, "LEFT")
    think.warn:SetTextColor(1, 0.45, 0.3)

    -- the mouse's cover over the game's invisible window (where the window is, while it is open: T.Cover)
    cover = CreateFrame("Frame", nil, UIParent)
    cover:EnableMouse(true)
    if cover.EnableMouseWheel then cover:EnableMouseWheel(true) end
    cover:Hide()

    -- the voice's buttons, shown only while Spoken voices the NPC (they drive its voice: TalkSpoken.lua). Inside
    -- the game's window while it is open, so its cursor reaches them; they ignore the window's fading.
    dock = CreateFrame("Frame", nil, holder)
    dock:SetSize(2 * T.BUTTON_W + 4, T.BUTTON_H)
    Try(dock.SetIgnoreParentAlpha, dock, true)
    dock.ours = {
        MakeButton(dock, L["Pause"], function() T.Pause() end),
        MakeButton(dock, L["Skip"], function() T.Skip() end),
    }
    for i, b in ipairs(dock.ours) do
        b:SetPoint("LEFT", dock, "LEFT", (i - 1) * (T.BUTTON_W + 4), 0)
    end
    -- Skip fills from the left while right is held on the d-pad, so the hold is seen before it acts (T.HoldWatch)
    local skip = dock.ours[2]
    skip.fill = Paint(skip:CreateTexture(nil, "ARTWORK"), 1, 0.82, 0.3, 0.4)
    skip.fill:SetPoint("TOPLEFT", skip, "TOPLEFT", 0, 0)
    skip.fill:SetPoint("BOTTOMLEFT", skip, "BOTTOMLEFT", 0, 0)
    skip.fill:SetWidth(1)
    skip.fill:Hide()
    T.stage, T.say, T.think, T.cover, T.dock = stage, say, think, cover, dock   -- (for the self-check and the tests)
end

---------------------------------------------------------------------------
-- Laying the page out. Yours: your name and your answers. The NPC's panel over it, top to bottom: their name
-- and the quest's title, the words (all of them, or as many as the screen has room for, the rest a scroll
-- away), what the quest asks, the rewards. Then where everything stands on the screen.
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
    you.base = { w = side, h = T.FIGURE_H, point = "BOTTOMRIGHT", x = -col / 2 + T.OVERLAP, y = T.FEET, dir = 1 }
    npc.base = { w = side, h = T.FIGURE_H, point = "BOTTOMLEFT", x = col / 2 - T.OVERLAP, y = T.FEET, dir = -1 }
    T.Frame(you)
    T.Frame(npc)
    local right = -col / 2 + T.OVERLAP - side * 0.45
    local left = col / 2 - T.OVERLAP + side * 0.45
    local across = T.page and T.page.shared == "party"     -- (a quest your party shares: they stand across)
    for i, f in ipairs(stage.party) do
        f:ClearAllPoints()
        if across then
            f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOM", left + (i - 1) * T.PARTY_STEP, T.FEET + 30)
            f.room = left + (i - 1) * T.PARTY_STEP + T.PARTY_W * 0.7 <= half
        else
            f:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOM", right - (i - 1) * T.PARTY_STEP, T.FEET + 30)
            f.room = right - (i - 1) * T.PARTY_STEP - T.PARTY_W * 0.7 >= -half
        end
    end
end

-- An answer's words: as wide as the row leaves them (room for the pointer's set-in and the A beside them)
local function AnswerWidth(rowW) return rowW - 32 - 40 end

function T.Layout()
    local page = T.page
    local left = T.PAD
    local wide = T.COL - 2 * T.PAD
    local _, screenH = Screen()

    -- your answers first (the NPC's panel stands on them), under your name. An answer too long for one line
    -- takes two, and its row grows with it.
    local rowH = T.RowH()
    local rowW = T.THINK - 2 * T.PAD + 16
    local ty = -T.PAD + 4
    think.who:ClearAllPoints()
    think.who:SetPoint("TOPLEFT", think, "TOPLEFT", T.PAD, ty)
    think.who:SetText(Str(Try(UnitName, "player")) or "")
    ty = ty - (T.Line(T.SMALL) + 6)
    for i, a in ipairs(page.answers) do
        local r = Row(i)
        r.answer = a
        r.text:SetWidth(AnswerWidth(rowW))
        local h = math.max(rowH, Height(r.text, T.ANSWER, AnswerWidth(rowW), a.text) + T.ROW_ROOM)
        r.top, r.h = ty, h
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", think, "TOPLEFT", T.PAD - 8, ty)
        r:SetSize(rowW, h)
        if not T.Mark(r.icon, a.mark) then r.icon:SetTexture(a.icon or nil) end
        Shown(r.icon, a.icon ~= nil)
        r:Show()
        ty = ty - h - T.ROW_GAP
    end
    for i = #page.answers + 1, #T.rows do T.rows[i]:Hide(); T.rows[i].answer = nil end
    think.warn:ClearAllPoints()
    think.warn:SetPoint("TOPLEFT", think, "TOPLEFT", T.PAD, ty - 2)
    think.warn:SetText("")
    ty = ty - T.Line(T.SMALL)
    T.thinkH = -ty + T.PAD - 8
    think:SetHeight(T.thinkH)

    -- the NPC's panel: their name and the quest's title
    local y = -T.PAD
    say.title:ClearAllPoints()
    say.title:SetPoint("TOPLEFT", say, "TOPLEFT", left, y - 3)
    say.title:SetText(page.title or "")
    say.name:ClearAllPoints()
    say.name:SetPoint("TOPRIGHT", say, "TOPRIGHT", -T.PAD, y)
    say.name:SetText(page.name or "")
    y = y - (T.Line(T.NAME) + 6)

    -- what goes under the words (what the quest asks, the rewards): how tall, so the words know their room
    local taskH, at, cols, lines, coin = 0, nil, 1, 0, {}
    if page.objectives then
        say.task:SetWidth(wide)
        T.taskTall = Height(say.task, T.TASK, wide, page.objectives)
        taskH = 8 + T.Line(T.SMALL) + 2 + T.taskTall + 4
    end
    local rewards = page.rewardsHead and (#page.rewards > 0 or page.money or page.xp) and true or false
    local rewardsH = 0
    if rewards then
        at, cols = T.Places(page.rewards)          -- (as the game's own buttons stand: its cursor goes where it looks to)
        for i = 1, #page.rewards do lines = math.max(lines, at[i][2] + 1) end
        if page.money and ns.Money then coin[#coin + 1] = ns.Money(page.money) end
        if page.xp then coin[#coin + 1] = L["%d experience"]:format(page.xp) end
        rewardsH = 10 + T.Line(T.SMALL) + 4 + lines * (T.ITEM + 6) + (#coin > 0 and (T.Line(T.SMALL) + 4) or 0)
    end

    -- the words: all of them; where they are taller than the screen has room for, a view of them that scrolls
    local prose = T.Prose(T.parts)
    measure:SetWidth(wide)
    local full = math.max(Height(measure, T.WORDS, wide, prose ~= "" and prose or " "), T.Line(T.WORDS))
    local below = -y + 6 + taskH + rewardsH + T.PAD - 6
    local room = screenH - T.TOP - (T.BOTTOM + T.thinkH + T.GAP) - below
    local viewH = math.min(full, math.max(T.MIN_LINES * T.Line(T.WORDS), room))
    T.wordsTall, T.viewTall = full, viewH
    T.scrollMax = math.max(0, full - viewH)
    say.view:ClearAllPoints()
    say.view:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
    say.view:SetSize(wide, viewH)
    say.page:SetSize(wide, full)
    say.words:SetWidth(wide)
    say.words:SetHeight(full)
    T.ScrollTo(T.scroll or 0)
    y = y - viewH - 6

    -- what the quest asks of you
    if page.objectives then
        y = y - 8
        say.taskHead:ClearAllPoints()
        say.taskHead:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
        say.taskHead:SetText(Word("QUEST_OBJECTIVES", L["Quest Objectives"]))
        say.taskHead:Show()
        y = y - (T.Line(T.SMALL) + 2)
        say.task:ClearAllPoints()
        say.task:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
        say.task:SetHeight(T.taskTall)
        say.task:Show()
        y = y - T.taskTall - 4
    else
        say.taskHead:Hide()
        say.task:Hide()
    end

    -- the rewards (or what the NPC wants handed over)
    local shown = 0
    if rewards then
        y = y - 10
        say.rewardsHead:ClearAllPoints()
        say.rewardsHead:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
        say.rewardsHead:SetText(page.rewardsHead)
        say.rewardsHead:Show()
        y = y - (T.Line(T.SMALL) + 4)
        local cell = math.floor((wide - (cols - 1) * 6) / cols)
        for i, r in ipairs(page.rewards) do
            local it = Item(i)
            it.reward = r
            local col, line = at[i][1], at[i][2]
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
        if #coin > 0 then
            say.coin:ClearAllPoints()
            say.coin:SetPoint("TOPLEFT", say, "TOPLEFT", left, y)
            say.coin:SetText(table.concat(coin, "   "))
            say.coin:Show()
            say.coinHit:ClearAllPoints()
            say.coinHit:SetPoint("TOPLEFT", say.coin, "TOPLEFT", -2, 2)
            say.coinHit:SetSize(math.max(40, Num(Try(say.coin.GetStringWidth, say.coin)) or 120) + 4, T.Line(T.SMALL) + 2)
            say.coinHit:SetFrameLevel((Num(Try(say.GetFrameLevel, say)) or 20) + 4)
            say.coinHit.reward = { key = "money and experience", name = page.rewardsHead, lines = coin }
            say.coinHit:Show()
            y = y - (T.Line(T.SMALL) + 4)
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
    T.Place()
    T.Mirror(true)
end

function T.Warn(text)
    T.warnText = text
    if think then think.warn:SetText(text or "") end
end

---------------------------------------------------------------------------
-- The words: all at once, fading in with a new page. With Spoken voicing them, those it has not reached yet are
-- dimmed a little, and where they scroll the scroll follows the voice (unless you scrolled a moment ago).
---------------------------------------------------------------------------
function T.ShowWords(fade)
    if not say then return end
    say.words:SetText(T.Prose(T.parts, T.upto))
    say.words:SetAlpha(fade and not ns.Calm() and 0 or 1)
    T.fading = fade and not ns.Calm() and 0 or nil
    for _, r in ipairs(T.rows) do r:SetAlpha(T.fading and 0 or 1) end
end

-- Scroll the words to `v` (from their top); `by` says who did ("mouse", "stick"): the voice leaves it to them
function T.ScrollTo(v, by)
    v = ns.Clamp(v or 0, 0, T.scrollMax or 0)
    T.scroll = v
    if by then
        T.scrolledAt = Num(Try(GetTime)) or 0
        T.scrolled = T.scrolled or {}
        T.scrolled[by] = (T.scrolled[by] or 0) + 1
    end
    if not say then return end
    say.page:ClearAllPoints()
    say.page:SetPoint("TOPLEFT", say.view, "TOPLEFT", 0, math.floor(v + 0.5))
    T.MoreSign()
end

-- The mouse wheel over the NPC's panel: a few lines a notch
function T.Wheel(delta)
    if (T.scrollMax or 0) <= 0 then return end
    T.ScrollTo((T.scroll or 0) - (Num(delta) or 0) * T.WHEEL * T.Line(T.WORDS), "mouse")
end

-- The sign at the foot of the words while more of them is below: the last line fading, an arrow, and how to
-- read on (the right stick, or the mouse wheel)
function T.MoreSign()
    local more = (T.scrollMax or 0) > 0 and (T.scroll or 0) < T.scrollMax - 2
    Shown(say.more, more)
    if more then
        local pad = ns.IsGamepadUI and ns.IsGamepadUI()
        say.more.text:SetText(pad and L["More below: right stick"] or L["More below: mouse wheel"])
    end
end

-- The right stick, read (never bound): up and down scroll the words while they do not all fit
function T.Stick(dt)
    if (T.scrollMax or 0) <= 0 then return end
    local G = Game("C_GamePad")
    if type(G) ~= "table" or type(G.GetDeviceMappedState) ~= "function" then return end
    local state = Try(G.GetDeviceMappedState, Try(G.GetActiveDeviceID))
    local stick = type(state) == "table" and type(state.sticks) == "table" and state.sticks[2]
    local y = type(stick) == "table" and Num(stick.y)
    if not y or math.abs(y) <= T.STICK then
        T.stickScrolling = nil
        return
    end
    if not T.stickScrolling then
        T.stickScrolling = true
        T.Log(("the right stick scrolls the words (%s)"):format(y > 0 and "up" or "down"))
    end
    T.ScrollTo((T.scroll or 0) - y * T.SCROLL * dt, "stick")
end

-- The voice's place: the words it has not reached dimmed, and the scroll after it
local function FollowVoice(progress, dt)
    local upto = progress and T.SentenceAt(T.parts, progress) or nil
    if upto ~= T.upto then
        T.upto = upto
        T.ShowWords(false)
    end
    local now = Num(Try(GetTime)) or 0
    if progress and (T.scrollMax or 0) > 0 and now - (T.scrolledAt or -100) > T.FOLLOW then
        local goal = progress * T.scrollMax
        T.ScrollTo((T.scroll or 0) + (goal - (T.scroll or 0)) * math.min(1, dt * 3))
    end
end

-- The voice's buttons: shown only while Spoken voices the NPC, as they drive its voice. (Spoken has no "the line
-- before": its Pause stops the line and Resume plays it again from its start; Skip ends it, so all the words
-- stand bright.)
function T.Skip()
    local S = ns.TalkSpoken
    if T.voiced and S then S.Skip() end
end

function T.Pause()
    local S = ns.TalkSpoken
    if T.voiced and S then S.Pause() end
    T.Buttons()
end

-- Shown while the voice speaks; Pause says Resume while it is paused. With the controller Skip says how the
-- d-pad gives it ("Hold [right] to skip"); with the mouse, only its name. Each as wide as its words, from the
-- right (the dock stands at the words' right edge).
function T.Buttons()
    if not dock then return end
    local S = ns.TalkSpoken
    local voiced = (T.voiced and S and T.page) and true or false
    Shown(dock, voiced)
    if not voiced then return end
    local pause, skip = unpack(dock.ours)
    pause.label:SetText(S.Paused() and L["Resume"] or L["Pause"])
    local glyph = T.Pad() and Glyph(T.HOLD_KEY) or ""
    skip.label:SetText(glyph ~= "" and L["Hold %s to skip"]:format(glyph) or L["Skip"])
    local x = 0
    for i = #dock.ours, 1, -1 do
        local b = dock.ours[i]
        local w = math.max(T.BUTTON_W, math.ceil((Num(Try(b.label.GetStringWidth, b.label)) or 0) + 16))
        b:SetWidth(w)
        b:ClearAllPoints()
        b:SetPoint("RIGHT", dock, "RIGHT", -x, 0)
        x = x + w + 4
    end
    dock:SetWidth(math.max(1, x - 4))
end

-- The chosen answer's light, eased: its edge and pointer slide to it from the one before, its band fades in and
-- its words are set in; with reduced motion, all at once
function T.Glide(dt)
    if not think then return end
    local k = ns.Calm() and 1 or math.min(1, dt * T.GLIDE)
    local sel, goal = think.sel, T.selGoal
    if goal then
        if not sel.y or not sel:IsShown() then sel.y = goal.y end            -- (from nothing: straight there)
        sel.y = sel.y + (goal.y - sel.y) * k
        if math.abs(goal.y - sel.y) < 0.5 then sel.y = goal.y end
        sel:ClearAllPoints()
        sel:SetPoint("TOPLEFT", think, "TOPLEFT", T.PAD - 8, sel.y)
        sel:SetHeight(goal.h)
        sel:Show()
    else
        sel:Hide()
    end
    for _, r in ipairs(T.rows) do
        local want = (r.on and r.answer) and 1 or 0
        if r.k ~= want then
            r.k = r.k + (want - r.k) * k
            if math.abs(want - r.k) < 0.03 then r.k = want end
            r.text:SetPoint("LEFT", r, "LEFT", 32 + 6 * r.k, 0)
            r.lit:SetAlpha(r.k)
            for _, t in ipairs(r.lit.with or {}) do t:SetAlpha(r.k) end
        end
    end
end

-- Each frame while a window is open: the scene fading in, the words fading in, the voice, the lips, the
-- selection's glide, the right stick's scroll, and where the game's cursor is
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
        for _, r in ipairs(T.rows) do r:SetAlpha(k) end              -- (your answers with them, not before them)
        if k >= 1 then T.fading = nil end
    end
    if T.youSay then
        T.youSay = T.youSay - dt
        if T.youSay <= 0 then T.youSay = nil end
        Talking(stage.you, T.youSay ~= nil)
    end
    T.t = (T.t or 0) + dt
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
        FollowVoice(progress, dt)
    elseif T.heard then
        T.heard = false                         -- the voice is done: everything it said stays, all bright
        FollowVoice(nil, dt)
    end
    T.KeepTalking(dt)
    T.Perform(dt)
    T.Fit(dt)
    T.Camera(dt)
    T.Glide(dt)
    T.Stick(dt)
    T.Watch(dt)
    T.since = (T.since or 0) + dt
    if T.since >= T.LOOK then
        T.since = 0
        T.Cover(T.window)
        T.Mirror()
        T.MouseLook()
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
    local kind = data.buttonType                       -- (the newer windows' shape: a type, the game's constants)
    local function Is(name) return kind ~= nil and kind == Game(name) end
    if data.availableQuestButton or Is("GOSSIP_BUTTON_TYPE_AVAILABLE_QUEST") then
        return "avail:" .. tostring(info.questID)
    end
    if data.activeQuestButton or Is("GOSSIP_BUTTON_TYPE_ACTIVE_QUEST") then
        return "active:" .. tostring(info.questID)
    end
    if data.titleOptionButton or Is("GOSSIP_BUTTON_TYPE_OPTION") or info.gossipOptionID ~= nil then
        return "option:" .. tostring(info.orderIndex), "optionid:" .. tostring(info.gossipOptionID)
    end
    if info.questID ~= nil then                        -- a quest, not said which: either of its keys
        return "active:" .. tostring(info.questID), "avail:" .. tostring(info.questID)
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
    local shape = "-"                                  -- (what its list data holds: the names, for a shape not known)
    local data = type(b.GetElementData) == "function" and Try(b.GetElementData, b)
    if type(data) == "table" then
        local names = {}
        for k, v in pairs(data) do
            if #names < 8 and type(k) == "string" then
                names[#names + 1] = k .. (type(v) == "table" and "{}" or "=" .. tostring(ns.Plain(v)))
            end
        end
        table.sort(names)
        shape = table.concat(names, ",")
    end
    return ("%s type=%s id=%s parent=%s words=%s valid=%s alpha=%s data=%s"):format(
        Str(Try(b.GetName, b)) or "(unnamed)", tostring(Str(b.type)), tostring(Num(Try(b.GetID, b))),
        parent and (Str(Try(parent.GetName, parent)) or "(unnamed)") or "-", tostring(ButtonWords(b)),
        tostring(ns.Plain(valid)), tostring(Num(Try(b.GetEffectiveAlpha, b))), shape)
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
        if dock and rawequal(f, dock) then
            for _, b in ipairs(dock.ours) do
                if rawequal(b, cursor) then return "dock", b end
            end
            return "dock"
        end
        f = Try(f.GetParent, f)
    end
    local key, key2 = KeyOf(cursor)
    local function Keyed(k) return k ~= nil and (key == k or key2 == k) end
    for i, a in ipairs(page.answers) do
        if rawequal(cursor, a.frame) or Keyed(a.key) or Keyed(a.key2) then return "answer", i end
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
        -- words with more round them (a level, "(Complete)", a mark of the game's): an answer's whole words in them
        if #words >= T.LOOSE then
            for i, a in ipairs(page.answers) do
                local mine = Clean(a.text)
                if mine and #mine >= T.LOOSE and words:find(mine, 1, true) then return "answer", i end
            end
        end
    end
end
T.LOOSE = 4                    -- words this long at least are found inside a button's longer words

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

-- The game's buttons for a list page's answers (its gossip rows, its greeting's quests), wherever they stand
function T.GameButtons(kind, window)
    local out = {}
    if kind == "gossip" then
        local panel = type(window) == "table" and window.GreetingPanel
        local box = type(panel) == "table" and panel.ScrollBox
        local frames = type(box) == "table" and Try(box.GetFrames, box)
        if type(frames) == "table" then
            for _, b in ipairs(frames) do out[#out + 1] = b end
        end
        for _, b in ipairs(Numbered("GossipTitleButton")) do out[#out + 1] = b end
    elseif kind == "greeting" then
        out = Numbered("QuestTitleButton")
    end
    return out
end

-- Where the game's cursor starts on a page: the first answer that goes on (Accept, a quest, an option), else
-- the first that can be given at all
function T.Start()
    local answers = T.page and T.page.answers or {}
    for i, a in ipairs(answers) do
        if not a.off and not a.leave then return i end
    end
    for i, a in ipairs(answers) do
        if not a.off then return i end
    end
end

-- The game's cursor onto the starting answer's button (T.Start), with its own call made for addons, when the
-- cursor is on nothing we show (where it starts on a new page, or a button of the window we don't draw): so what
-- A does is what ours lights. Once a page; never in a fight. Given an answer (the one the cursor left), onto it.
function T.Aim(back)
    local page, window = T.page, T.window
    if not (page and window) or ns.Yes(Call("InCombatLockdown")) then return false end
    local nav = Nav()
    if not nav or type(nav.SetTargetButtonForFrame) ~= "function" then return false end
    local at = (back and page.answers[back]) and back or T.Start() or 1
    local first = page.answers[at]
    if not first then return false end
    local target = type(first.frame) == "table" and first.frame or nil
    if not target then
        for _, b in ipairs(T.GameButtons(page.kind, window)) do
            if type(b) == "table" and Try(b.IsShown, b) then
                local what, which = T.Match(b)
                if what == "answer" and which == at then target = b; break end
            end
        end
    end
    if not target then
        Log("the game's cursor is on nothing of ours, and no button of the game's for the first answer was found")
        return false
    end
    local ok = pcall(nav.SetTargetButtonForFrame, nav, window, target)
    Log("the game's cursor sent " .. (back and "back to the answer it left" or "to the first answer")
        .. " (" .. tostring(first.text) .. "): " .. tostring(ok))
    return ok
end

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

-- The game's controller on another of its windows (the chat, say): the d-pad and A act there, not on the answers.
-- The game's focus is never handed over by an addon (its Focus calls taint the window's closing), so the trigger
-- that brings it back is said: the game passes it along its row of windows, LT the one before, RT the one after.
-- Nil while it is on the game's window, out in the world, or on a menu or pop-up of the game's.
function T.FocusAway()
    local window = T.window
    local mode = Game("GamepadMode")
    local m = type(mode) == "table" and mode.FrameControlsManager
    if not window or type(m) ~= "table" or not ns.Yes(m.isUIFocused) then return nil end
    local f = m.focusedFrame
    if type(f) ~= "table" or rawequal(f, window) or InWindow(f) then return nil end
    local up = window
    for _ = 1, 8 do                                    -- (focused on something holding the window: here too)
        up = Try(up.GetParent, up)
        if not up then break end
        if rawequal(up, f) then return nil end
    end
    if T.GameBusy() then return nil end
    local at, here
    for i, g in ipairs(type(m.shownFrames) == "table" and m.shownFrames or {}) do
        if rawequal(g, f) then at = i end
        if rawequal(g, window) then here = i end
    end
    return f, (at and here) and (here < at and "PADLTRIGGER" or "PADRTRIGGER") or nil
end

-- What the answers' warning line says while the controller is away: which trigger brings it back
function T.AwayHint()
    local f, key = T.FocusAway()
    local name = f and (Str(Try(f.GetName, f)) or "(unnamed)") or nil
    if name ~= T.awayFrom then
        T.awayFrom = name
        if name then
            T.aways = (T.aways or 0) + 1
            Log("the controller is on " .. name .. ", not the game's window: "
                .. (key and (key .. " brings it back") or "which trigger brings it back is not known"))
        end
    end
    if not f then return nil end
    local function G(k)
        local g = Glyph(k)
        return g ~= "" and g or (k == "PADLTRIGGER" and "LT" or "RT")
    end
    return L["The controller is on another window, so you can't pick an answer with the d-pad. Press %s to bring it here."]
        :format(key and G(key) or (G("PADLTRIGGER") .. " " .. G("PADRTRIGGER")))
end

function T.Mirror(now)
    local page = T.page
    if not (page and think) then return end
    local cursor = CursorButton()
    local what, which = T.Match(cursor)
    if what == "dock" and not (dock and Try(dock.IsVisible, dock)) then what, which = nil, nil end  -- (put away)
    if cursor and not what and InWindow(cursor) and Try(cursor.IsVisible, cursor) ~= false then
        what, which = "other", cursor
    end
    local t = Num(Try(GetTime)) or 0
    if cursor and not rawequal(cursor, T.cursor) then
        T.cursorAt = t
        Note(cursor)
        local ok, line = pcall(About, cursor)
        Log("cursor on " .. (ok and line or "?") .. ": " .. Said(what, which))
    end
    local wasOurs = T.onWhat ~= nil and rawequal(T.onPage, page)
    T.cursor, T.onWhat, T.onWhich, T.onPage = cursor, what, which, page
    if not rawequal(T.lastPage, page) then T.lastPage, T.lastAnswer = page, nil end
    if what == "answer" then T.lastAnswer = which end
    if what == "dock" then T.reached = true end
    -- the game's arrow never shows over our scene: ours lights what it is on (an answer, a reward, a voice
    -- button, another button of the window); on nothing of ours it is sent to the first answer
    local inScene = cursor and (what ~= nil or InWindow(cursor)) and true or false
    HidePointer(inScene)
    local pad = ns.IsGamepadUI and ns.IsGamepadUI()
    if pad and not what and not rawequal(T.aimedPage, page) then
        T.aimedPage = page
        T.Aim()
    elseif pad and cursor and not what and wasOurs and not InWindow(cursor) and not T.GameBusy() then
        -- walked out of the game's window by the d-pad (onto the party's raid tab, say), where up and down reach
        -- no answer and nothing of it shows over our scene: back onto the answer it left
        T.strays = (T.strays or 0) + 1
        T.Aim(T.lastAnswer)
    end
    T.ShowOther(what == "other" and which or nil)
    -- the answer chosen (the game's cursor's, or the mouse's): lit, its words near white; the others a little
    -- dimmer while one is
    -- with the game's cursor on nothing (hidden until the d-pad first moves it, as on a new page), the answer it
    -- was sent to is lit as where it stands, A beside it: never a window that looks as if it waits. An A pressed
    -- then that the game lets fall gives that answer (T.Watch).
    -- with the controller, the mouse over an answer counts only while it moved after the game's cursor did: a
    -- pointer left resting on one would hold it lit, whatever the d-pad chose
    local hover = T.hover
    if hover and pad and (T.cursorAt or -1) > (T.hoverAt or -1) then hover = nil end
    T.started = (pad and not cursor and not hover) and T.Start() or nil
    local chosen = hover or (what == "answer" and which) or T.started
    if chosen and not (T.rows[chosen] and T.rows[chosen].answer) then chosen = nil end
    T.selGoal = nil
    for i, r in ipairs(T.rows) do
        local a = r.answer
        r.on = (a and i == chosen) and true or false
        if a then
            local color = a.off and T.OFF or (r.on and T.CHOSEN or (a.leave and T.GREY or T.THINKS))
            r.text:SetTextColor(color[1], color[2], color[3], (chosen and not r.on) and T.DIM or 1)
            r.icon:SetAlpha((chosen and not r.on) and T.DIM or 1)
            Lit(r.lit, r.on)
            if r.on then T.selGoal = { y = r.top or 0, h = r.h or T.RowH() } end
            r.key:SetText(pad and (r.on and Glyph("PAD1") or (a.leave and Glyph("PAD2")) or "") or "")
        end
    end
    if now then T.Glide(0) end
    -- the voice's buttons: lit the same way while the game's cursor or the mouse is on one
    for _, b in ipairs(dock and dock.ours or {}) do
        local on = (what == "dock" and rawequal(which, b)) or rawequal(T.mouseButton, b)
        Lit(b.lit, on)
        local c = on and T.CHOSEN or T.SAYS
        b.label:SetTextColor(c[1], c[2], c[3])
    end
    local picked, complete = T.Picked(), T.CompleteAt()
    local under, hint
    local anyOn = false
    for _, it in ipairs(T.items) do
        local rw = it.reward
        it.on = rw and ((what == "reward" and rawequal(which, rw)) or (rawequal(T.mouseItem, it) and it:IsShown())) or false
        if it.on then anyOn = true end
    end
    for _, it in ipairs(T.items) do
        local rw = it.reward
        if rw then
            local cursorOn = what == "reward" and rawequal(which, rw)
            local on = it.on
            local mine = (rw.choice and picked == rw.index) and true or false
            Lit(it.lit, on)
            Shown(it.ring, mine)
            Shown(it.pick, mine)
            Shown(it.tick, mine)
            it:SetAlpha((anyOn and not on and not mine) and T.DIM or 1)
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
    think.warn:SetText((pad and T.AwayHint()) or hint or T.warnText or "")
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
                        picked = T.Picked(), start = T.started }
            Log(key .. " pressed on " .. Said(T.onWhat, T.onWhich))
        end
        T.held[key] = down
    end
    T.HoldWatch(dt)
    T.StickWatch()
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
    elseif p.key == "PAD1" and p.what == nil and p.start then
        T.rescued = (T.rescued or 0) + 1                  -- (its cursor hidden: the answer lit where it starts)
        Log("PAD1: the game's cursor hidden, and the game did nothing; given through the API: " .. Said("answer", p.start))
        T.Answer(p.start)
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
    f.from, f.talking, f.zoom = nil, nil, 0
    f.scale, f.top, f.tall = nil, nil, nil
    f:Hide()
end

-- Give the game's window back as it was, and put ours away
---------------------------------------------------------------------------
-- The d-pad is the game's cursor's all through: up and down over the answers, left and right over the rewards,
-- whether or not a voice speaks, so an answer can be chosen while the NPC still talks. None of its keys is ever
-- bound. While Spoken voices the NPC, holding right (T.HOLD seconds) skips the rest of the voice: the press is
-- only watched (ns.KeyHeld), so a tap still moves the game's cursor, and Skip fills as it is held. A menu or
-- pop-up of the game's (or a question of ours) being open leaves the hold alone. The left stick is watched too,
-- to learn whether it moves the game's cursor over the answers on this client.
---------------------------------------------------------------------------
T.HOLD_KEY = "PADDRIGHT"
T.HOLD = 0.6                   -- seconds right is held before the voice is skipped
T.GAME_POPUPS = { "DropDownList1", "DropDownList2", "StaticPopup1", "StaticPopup2", "StaticPopup3", "StaticPopup4",
                  "GameMenuFrame" }

-- With the controller (its glyphs shown, its hold watched)
function T.Pad()
    return ns.IsGamepadUI and ns.IsGamepadUI() and true or false
end

-- Whether Spoken's voice is on the NPC's words (speaking them, or paused in them)
function T.Speaking()
    if not T.page then return false end
    local S = ns.TalkSpoken
    if T.voiced and S then
        if Try(S.Speaking) or Try(S.Paused) then return true end
    end
    return false
end

-- A menu or pop-up of the game's open (or a question of ours): what it is, or nil
function T.GameBusy()
    local menu = Game("Menu")
    local man = type(menu) == "table" and type(menu.GetManager) == "function" and Try(menu.GetManager) or nil
    if type(man) == "table" then
        if ns.Yes(Try(man.IsAnyMenuOpen, man)) or type(Try(man.GetOpenMenu, man)) == "table" then return "a menu" end
    end
    for _, name in ipairs(T.GAME_POPUPS) do
        if ns.ShownPlain(Game(name)) then return name end
    end
    if ns.Dialog and ns.Dialog.visible then return "a question of ours" end
    return nil
end

-- Whether a hold of right would skip the voice now
function T.HoldReady()
    if not (T.page and T.Pad() and T.Speaking()) then return false end
    local busy = T.GameBusy()
    if busy ~= T.busy and busy then T.Log("holding right left alone: " .. busy .. " is open") end
    T.busy = busy
    return busy == nil
end

-- Skip's fill, 0 to 1
function T.HoldShow(k)
    local skip = dock and dock.ours and dock.ours[2]
    local fill = skip and skip.fill
    if not fill then return end
    if not k or k <= 0 then fill:Hide(); return end
    local w = Num(Try(skip.GetWidth, skip)) or T.BUTTON_W
    fill:SetWidth(math.max(1, w * math.min(1, k)))
    fill:Show()
end

-- Each frame: right held while the voice speaks fills Skip, then skips; once a hold (let go to skip again)
function T.HoldWatch(dt)
    local down = ns.KeyHeld(T.HOLD_KEY) and true or false
    if not down then
        if T.holding then T.HoldShow(0) end
        T.holding, T.holdDone = nil, nil
        return
    end
    if T.holdDone or not T.HoldReady() then
        if T.holding then T.HoldShow(0) end
        T.holding = nil
        return
    end
    T.holding = (T.holding or 0) + (dt or 0)
    if T.holding < T.HOLD then
        T.HoldShow(T.holding / T.HOLD)
        return
    end
    T.holding, T.holdDone = nil, true
    T.HoldShow(0)
    T.skips = (T.skips or 0) + 1
    T.Log("right held: the voice skipped, all the words shown")
    T.Skip()
    T.Buttons()
end

-- Each frame: the left stick against the game's cursor
function T.StickWatch()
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
    local stick = (T.stickPushed or 0) == 0 and "not pushed yet"
        or ("pushed %d times, the game's cursor moved with it %d"):format(T.stickPushed, T.stickMoved or 0)
    return ("the d-pad: the game's cursor's, never bound; right held to skip the voice %d times; the cursor walked out of the window and sent back %d times; left stick %s")
        :format(T.skips or 0, T.strays or 0, stick)
end

-- soft: the game's window has closed and nothing takes its place, so our panels fade out (T.LEAVE) instead of
-- vanishing in one frame. Everything else is given back at once all the same: the game's windows, the buttons,
-- the figures (a 3D model does not fade with its frame). Not with Reduce animations, as the way in is not.
function T.GiveBack(soft)
    for _, name in pairs(T.WINDOWS) do
        if ns.IsBlizzardFaded(name) then ns.SetBlizzardFaded(name, false) end
    end
    if stage then
        if soft and T.page and not ns.Calm() and stage:IsShown() then
            ns.FadeOut(stage, T.LEAVE)
        else
            ns.FadeStop(stage, true)
            stage:Hide()
        end
        Unload(stage.you)
        Unload(stage.npc)
        for _, f in ipairs(stage.party) do Unload(f) end
    end
    if cover then cover:Hide() end
    T.HidePointer(false)
    T.Preview(nil)
    T.ShowOther(nil)
    T.mouseItem, T.mouseButton, T.selGoal, T.started = nil, nil, nil, nil
    if think then think.sel:Hide() end
    if say then say.more:Hide() end
    T.holding, T.holdDone, T.busy = nil, nil, nil
    T.HoldShow(0)
    T.press, T.cursor, T.onWhat, T.onWhich = nil, nil, nil, nil
    T.held = {}
    if dock then
        dock:SetParent(holder)
        dock:ClearAllPoints()
        dock:Hide()
    end
    T.act, T.youSay, T.entering = nil, nil, nil
    T.page, T.window, T.hover, T.voiced = nil, nil, nil, false
    T.hoverAt, T.cursorAt, T.lastAnswer, T.lastPage, T.onPage, T.awayFrom = nil, nil, nil, nil, nil, nil
end

-- Who is in the scene: you, the NPC, and your party where they are near enough to be seen
local function Gather()
    local page = T.page or {}
    if page.shared then
        -- you across from your party: the one who shared it in front (else the first of them in sight), the
        -- rest behind them; a quest from an item has no one across
        T.cast = { you = Cast(stage.you, "player", T.FACING), party = 0, shared = page.shared }
        local units, lead, rest = {}, nil, {}
        if page.shared == "party" then
            if page.sharer then units[1] = page.sharer end
            for i = 1, T.PARTY do
                if "party" .. i ~= page.sharer then units[#units + 1] = "party" .. i end
            end
        end
        for _, unit in ipairs(units) do
            if ns.Yes(Try(UnitExists, unit)) and ns.Yes(Try(UnitIsVisible, unit)) then
                if lead then rest[#rest + 1] = unit else lead = unit end
            end
        end
        T.cast.npc = lead and Cast(stage.npc, lead, -T.FACING) or nil
        if not T.cast.npc then Unload(stage.npc) end
        T.cast.by = lead and (lead .. (rawequal(lead, page.sharer) and ", who shared it" or ", the first in sight"))
            or "no one"
        for i, f in ipairs(stage.party) do
            if rest[i] and f.room and Cast(f, rest[i], -T.FACING * 0.7) then
                T.cast.party = T.cast.party + 1
            else
                Unload(f)
            end
        end
        return
    end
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
        T.parts = T.Parts(page.text)
        local _, letters = T.Count(T.parts)
        T.lipsFor = math.max(T.LIPS, math.min(T.LIPS_MAX, letters / T.SPEAK_RATE))
        T.t, T.choice, T.heard, T.upto, T.scroll, T.scrolledAt = 0, nil, false, nil, 0, nil
        T.opened = T.opened + 1
    end
    -- the game's window: invisible, the mouse kept off it; ours over it
    for _, name in pairs(T.WINDOWS) do
        ns.SetBlizzardFaded(name, rawequal(Game(name), window))
    end
    T.Cover(window)
    if ns.Fading(stage) == "out" then                   -- (the next talk as the last one's panels fade: on from there)
        ns.FadeStop(stage)
        T.entering = not ns.Calm() and (ns.AlphaOf(stage) or 0) * T.ENTER or nil
        if not T.entering then stage:SetAlpha(1) end
    elseif not stage:IsShown() then
        stage:SetAlpha(ns.Calm() and 1 or 0)
        T.entering = not ns.Calm() and 0 or nil
    end
    stage:Show()
    T.Layout()                                     -- (places the figures too)
    local first = not before or before.name ~= page.name
    if first then
        Gather()
    elseif not same and before.name == page.name then
        T.youSay = T.youSay or T.YOU_SAY             -- the talk goes on: you said something to get here
    end
    if not same then T.Act(first) end                -- (the NPC acts it out once you are done)
    dock:SetParent(window)
    dock:SetFrameStrata(Str(Try(stage.GetFrameStrata, stage)) or "DIALOG")   -- (as ours is: T.Cover)
    dock:SetFrameLevel(40)
    dock:ClearAllPoints()
    dock:SetPoint("TOPRIGHT", say, "BOTTOMRIGHT", 0, -5)
    T.ShowWords(not same)
    T.Buttons()
    T.Warn("")
    return true
end

-- What the driver does: follow the game's window, page by page, until it closes
local function Follow(dt)
    local kind, window = T.Which()
    if not T.running or not kind then
        if T.page then T.GiveBack(T.running and true or false) end   -- (the talk is over: our panels fade out)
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

local function OnEvent(_, event, arg)
    if not T.running then return end
    T.events = T.events + 1                      -- (the game answered something: Watch leaves the press to it)
    if event == "QUEST_DETAIL" then T.itemStart = (Num(arg) or 0) ~= 0 or nil end   -- (a quest an item starts)
    if event == "QUEST_ACCEPTED" then return end
    if event == "QUEST_FINISHED" or event == "GOSSIP_CLOSED" then
        driver:Show()                            -- (it gives the window back once the game's is gone)
        return
    end
    T.want = event
    driver:Show()
end

-- The words, for the debug report: how many sentences, whether they all fit, and who scrolled them
function T.WordsReport()
    if not T.page then return "no words" end
    local n = T.Count(T.parts)
    local sc = T.scrolled or {}
    if (T.scrollMax or 0) <= 0 then return ("%d sentences, all in sight"):format(n) end
    return ("%d sentences, %d tall in a view of %d, scrolled %d (by the mouse %d, the right stick %d)"):format(
        n, T.wordsTall or 0, T.viewTall or 0, T.scroll or 0, sc.mouse or 0, sc.stick or 0)
end

function T.Describe()
    local seen = {}
    for k in pairs(T.seen) do seen[#seen + 1] = k end
    table.sort(seen)
    local S = ns.TalkSpoken
    local cast = T.cast or {}
    return ("on %s; talked %d times, %d answers clicked, %d failures; open %s (%s), %s%s; figures: you %s, NPC %s, party %d%s%s; reading buttons %s, the game's cursor reached them %s; cursor seen on: %s; spoken: %s"):format(
        tostring(T.running), T.opened, T.answered or 0, T.broken or 0, T.page and T.page.kind or "no",
        T.window and (Str(Try(T.window.GetName, T.window)) or "?") or "-", T.WordsReport(),
        T.voiced and ", voiced" or "",
        cast.you or "none", (cast.npc or "none") .. (cast.shared and (" (a quest " .. (cast.shared == "item" and "an item starts" or "your party shares") .. ": across from you " .. tostring(cast.by) .. ")") or ""), cast.party or 0,
        stage and (" (pushed in: you %.2f, NPC %.2f; NPC's camera %.1f away, its middle %.1f high%s; %s; models loaded: you %d, NPC %d)"):format(
            stage.you.zoom or 0, stage.npc.zoom or 0, stage.npc.depth or T.DEPTH, stage.npc.middle or T.MIDDLE,
            stage.npc.measured and "" or ", not told: guessed", T.DescribeFit(), stage.you.loads or 0, stage.npc.loads or 0) or "",
        T.DescribeAct(),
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
    local row = {}
    for _, g in ipairs(type(m.shownFrames) == "table" and m.shownFrames or {}) do
        row[#row + 1] = type(g) == "table" and (Str(Try(g.GetName, g)) or "(unnamed)") or "?"
    end
    return ("focused %s, on the interface %s, its windows left to right: %s; away from ours %d times"):format(name,
        tostring(ns.Plain(m.isUIFocused)), #row > 0 and table.concat(row, ", ") or "none", T.aways or 0)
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

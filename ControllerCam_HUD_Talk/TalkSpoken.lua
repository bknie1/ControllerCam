-- ControllerCam HUD: quest talk with Spoken (an addon that voices the NPCs), when it is installed. Nothing here
-- needs it: without Spoken, quest talk reads at its own pace and this file does nothing.
-- Only Spoken's public API is used (Spoken.API_VERSION 1, `Spoken:IsCompatible(1)`); nothing of Spoken's is
-- written to or hooked.
--   * Spoken's narrator styles: quest talk is one of them (Spoken:RegisterNarrator), offered to you once by
--     Spoken itself (SuggestNarrator). While it is your style, Spoken draws none of its own windows and tells us
--     each line instead: the NPC you talk to is voiced in our conversation; any other line it reads (a place's
--     story, a book, a boss) shows low on the screen with Spoken's own parts (its portrait, captions, buttons and
--     Report). Pick another style in Spoken's settings and its own windows are back; with our module off Spoken
--     goes back to its own by itself.
--   * the voice: while Spoken speaks the NPC's words, the conversation's words follow it (Spoken:GetCaption's
--     progress), and Spoken's own buttons (Previous, Pause, Stop or Replay, Skip) and its Report stand where ours
--     are, inside the game's window, so the controller's cursor reaches them too.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local T = ns.Talk

local S = { connected = false, registered = false, offered = false, wanted = false, lines = 0 }
ns.TalkSpoken = S

S.ID = "controllercam_talk"
S.ADDON = "ControllerCam_HUD_Talk"
S.API = 1
S.CONTROLS = { "previous", "pause", "stop", "skip" }
S.CARD_W = 520
S.FACE = 44
S.GAP = 4

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
end

local function Shown(f, on) if on then f:Show() else f:Hide() end end

-- Spoken, where it is installed and keeps the contract we were written for
function S.Here()
    local sp = rawget(_G, "Spoken")
    if type(sp) ~= "table" or type(sp.IsCompatible) ~= "function" then return nil end
    local ok, yes = pcall(sp.IsCompatible, sp, S.API)
    if ok and yes == true then return sp end
end

-- Spoken:<method>(...), where it has it
local function Ask(method, ...)
    local sp = S.Here()
    if not sp or type(sp[method]) ~= "function" then return nil end
    local ok, a, b = pcall(sp[method], sp, ...)
    if ok then return a, b end
end
S.Ask = Ask

---------------------------------------------------------------------------
-- Joining Spoken: our narrator style, offered once
---------------------------------------------------------------------------
function S.Connect()
    if S.connected then return true end
    local sp = S.Here()
    if not sp then return false end
    S.connected = true
    if type(sp.RegisterNarrator) == "function" then
        local ok, err = pcall(sp.RegisterNarrator, sp, S.ID, {
            addon = S.ADDON,
            title = L["ControllerCam: quest talk"],
            description = L["Talk with an NPC as a conversation, their face and their words paced as they say them, your answers under them, with Spoken's own buttons. Other lines show low on the screen with their portrait and captions."],
            Update = ns.Protect(function(clip) S.Update(clip) end),
        })
        S.registered = ok and true or false
        if not ok then S.why = tostring(err) end
    end
    return true
end

-- Our style is the one chosen in Spoken's settings
function S.Ours()
    return S.registered and Ask("GetPlayerStyle") == S.ID
end

function S.Apply(want)
    S.wanted = want
    if not want then return end
    S.Connect()
    if S.registered and not S.offered then
        S.offered = true
        Ask("SuggestNarrator", S.ID)                -- (Spoken asks once ever, and never where it is yours already)
    end
end

-- Spoken loads after the HUD (its folder's name comes later): we join it once it has
local waiter = CreateFrame("Frame")
waiter:RegisterEvent("ADDON_LOADED")
waiter:RegisterEvent("PLAYER_LOGIN")
waiter:SetScript("OnEvent", ns.Protect(function(_, event, name)
    if event == "ADDON_LOADED" and name ~= "Spoken" then return end
    if S.wanted and S.Here() then
        S.Apply(true)
        waiter:UnregisterAllEvents()
    end
end))

---------------------------------------------------------------------------
-- The NPC's voice, for the conversation (Talk.lua asks each frame)
---------------------------------------------------------------------------
local function Plain(text) return T.Clean(text) end

-- A line of the NPC you are talking to: Spoken's quest or gossip line, said by them
function S.ForTalk(clip)
    if type(clip) ~= "table" or not T.page then return false end
    local source = type(clip.source) == "table" and clip.source.key
    if source ~= "quests" and source ~= "gossip" then return false end
    local said, npc = Plain(clip.name), Plain(T.page.name)
    return said == nil or npc == nil or said == npc
end

-- The line Spoken speaks (or has paused) for the conversation, and how far through it the voice is (0 to 1)
function S.Voice()
    if not S.Here() then return nil end
    local clip = Ask("GetNowPlaying")
    if not S.ForTalk(clip) then return nil end
    local caption = Ask("GetCaption")
    local progress = type(caption) == "table" and rawequal(caption.clip, clip) and tonumber(caption.progress) or nil
    S.clip = clip
    return clip, progress
end

function S.Speaking()
    return Ask("IsPlaying") == true and Ask("IsPaused") ~= true
end

-- Our reading buttons do Spoken's work while it voices the NPC (where Spoken's own buttons could not be had)
function S.Previous() Ask("Previous") end
function S.Skip() Ask("Skip") end
function S.Pause()
    if Ask("IsPaused") then Ask("Resume") else Ask("Pause") end
end

-- Spoken's own buttons in the conversation's dock (once): its controls, and the line's Report row beside them
function S.Controls(dock)
    if not S.Here() then return false end
    if S.controls then return #S.controls > 0 end
    S.controls = {}
    local x = 0
    for _, kind in ipairs(S.CONTROLS) do               -- (left to right: previous, pause, stop, skip)
        local b = Ask("CreateControl", dock, kind)
        if type(b) == "table" then
            b:ClearAllPoints()
            b:SetPoint("LEFT", dock, "LEFT", x, 0)
            x = x + (tonumber(Try(b.GetWidth, b)) or 24) + S.GAP
            b:Hide()
            S.controls[#S.controls + 1] = b
        end
    end
    local row = Ask("CreateActions", dock)
    if type(row) == "table" then
        row:ClearAllPoints()
        row:SetPoint("RIGHT", dock, "LEFT", -8, 0)
        row:Hide()
        S.actions = row
    end
    return #S.controls > 0
end

function S.ShowControls(on)
    for _, b in ipairs(S.controls or {}) do Shown(b, on) end
    if S.actions then
        Try(S.actions.SetClip, S.actions, on and S.clip or nil)
        Shown(S.actions, on)
    end
end

---------------------------------------------------------------------------
-- The other lines, while quest talk is your style in Spoken: low on the screen, with Spoken's parts
---------------------------------------------------------------------------
local card

local function Card()
    if card then return card end
    card = CreateFrame("Frame", "ControllerCamHUD_TalkCaption", UIParent)
    card:SetFrameStrata("MEDIUM")
    card:SetSize(S.CARD_W, 80)
    card:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, T.BOTTOM)
    card:Hide()
    local shade = card:CreateTexture(nil, "BACKGROUND")
    shade:SetTexture(ns.media.soft)
    shade:SetVertexColor(0, 0, 0, 1)
    shade:SetAlpha(0.7)
    shade:SetPoint("TOPLEFT", card, "TOPLEFT", -50, 24)
    shade:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 50, -24)
    card.face = Ask("CreatePortrait", card, S.FACE)
    if type(card.face) == "table" then card.face:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -12) else card.face = nil end
    local left = 12 + S.FACE + 12
    card.header = ns.FontString(card, 14, "LEFT")
    card.header:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
    card.header:SetPoint("TOPLEFT", card, "TOPLEFT", left, -12)
    card.label = ns.FontString(card, 11, "LEFT")
    card.label:SetTextColor(T.GREY[1], T.GREY[2], T.GREY[3])
    card.label:SetPoint("LEFT", card.header, "RIGHT", 8, 0)
    card.body = CreateFrame("Frame", nil, card)
    card.body:SetPoint("TOPLEFT", card, "TOPLEFT", left, -34)
    card.body:SetSize(S.CARD_W - left - 12, 20)
    card.controls = {}
    local x = 0
    for i = #S.CONTROLS, 1, -1 do
        local b = Ask("CreateControl", card, S.CONTROLS[i])
        if type(b) == "table" then
            b:ClearAllPoints()
            b:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12 - x, -8)
            x = x + (tonumber(Try(b.GetWidth, b)) or 24) + S.GAP
            card.controls[#card.controls + 1] = b
        end
    end
    card.actions = Ask("CreateActions", card)
    if type(card.actions) == "table" then
        card.actions:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12 - x - 4, -8)
    else
        card.actions = nil
    end
    S.card = card
    return card
end

function S.ShowCard(clip)
    local c = Card()
    if not clip then c:Hide(); return end
    local present = type(clip.present) == "table" and clip.present or {}
    if c.face then Try(c.face.SetClip, c.face, clip) end
    c.header:SetText(type(present.header) == "string" and present.header or "")
    c.label:SetText(type(present.label) == "string" and present.label or "")
    if c.actions then Try(c.actions.SetClip, c.actions, clip) end
    local wide = S.CARD_W - (12 + S.FACE + 12) - 12
    local h = tonumber(Ask("ShowCaptions", c.body, wide)) or 0
    c.body:SetHeight(math.max(1, h))
    c:SetHeight(math.max(12 + S.FACE + 12, 34 + h + 12))
    c:Show()
end

-- What Spoken tells its narrator: the line to show now, or nil for none
function S.Update(clip)
    S.lines = S.lines + 1
    if clip ~= nil and S.ForTalk(clip) then        -- the NPC you talk to: told in the conversation (Talk.lua)
        S.clip = clip
        S.ShowCard(nil)
        return
    end
    S.ShowCard(clip)
end

function S.Describe()
    local sp = S.Here()
    if not sp then
        local any = rawget(_G, "Spoken")
        return any and "installed, but not the version we know (API " .. tostring(type(any) == "table" and any.API_VERSION) .. ")" or "not installed"
    end
    return ("API %s, version %s; our narrator style %s%s, %s; %d lines told us; Spoken's buttons in the conversation %s"):format(
        tostring(sp.API_VERSION), tostring(sp.ADDON_VERSION), S.registered and "registered" or "not registered",
        S.why and (" (" .. S.why .. ")") or "", S.Ours() and "chosen" or ("not chosen (style " .. tostring(Ask("GetPlayerStyle")) .. ")"),
        S.lines, S.controls and tostring(#S.controls) or "not made yet")
end

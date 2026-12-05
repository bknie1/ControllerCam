-- ControllerCam HUD: quest talk with Spoken (an addon that voices the NPCs), when it is installed. Nothing here
-- needs it: without Spoken, quest talk reads at its own pace and this file does nothing.
-- Only Spoken's public API is used (Spoken.API_VERSION 1, `Spoken:IsCompatible(1)`); nothing of Spoken's is
-- written to, hooked or drawn:
--   * the voice: while Spoken speaks the NPC's words, the conversation's words follow it (Spoken:GetCaption's
--     progress), and the NPC's lips move while it speaks;
--   * its playback: the conversation's reading buttons drive Spoken's voice while it speaks (Pause stops it,
--     Resume plays the line again from its start, Skip ends it; Spoken has no "the line before"), and holding
--     right on the d-pad skips it too.
-- What Spoken shows on screen is Spoken's own choice: with its "Voice only" style it shows nothing, and the
-- scene is quest talk's alone (the debug report says which style is chosen).

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local T = ns.Talk

local S = {}
ns.TalkSpoken = S

S.API = 1
S.QUIET = "none"                          -- Spoken's "Voice only" style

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

-- A line of the NPC you are talking to: Spoken's quest or gossip line, said by them
function S.ForTalk(clip)
    if type(clip) ~= "table" or not T.page then return false end
    local source = type(clip.source) == "table" and clip.source.key
    if source ~= "quests" and source ~= "gossip" then return false end
    local said, npc = T.Clean(clip.name), T.Clean(T.page.name)
    return said == nil or npc == nil or said == npc
end

-- The line Spoken speaks (or has paused) for the conversation, and how far through it the voice is (0 to 1)
function S.Voice()
    if not S.Here() then return nil end
    local clip = Ask("GetNowPlaying")
    if not S.ForTalk(clip) then return nil end
    local caption = Ask("GetCaption")
    local progress = type(caption) == "table" and rawequal(caption.clip, clip) and tonumber(caption.progress) or nil
    return clip, progress
end

function S.Speaking()
    return Ask("IsPlaying") == true and Ask("IsPaused") ~= true
end

function S.Paused() return Ask("IsPaused") == true end

-- The reading buttons, while Spoken voices the NPC
function S.Skip() Ask("Skip") end
function S.Pause()
    if S.Paused() then Ask("Resume") else Ask("Pause") end
end

function S.Describe()
    local sp = S.Here()
    if not sp then
        local any = rawget(_G, "Spoken")
        return any and "installed, but not the version we know (API " .. tostring(type(any) == "table" and any.API_VERSION) .. ")" or "not installed"
    end
    local style = Ask("GetPlayerStyle")
    return ("API %s, version %s; style %s%s"):format(tostring(sp.API_VERSION), tostring(sp.ADDON_VERSION),
        tostring(style), style == S.QUIET and " (voice only)" or " (Spoken shows its own words too)")
end

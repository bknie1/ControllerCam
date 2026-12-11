-- ControllerCam HUD: the fishing interface.
-- With a fishing pole in your hands, in two places:
--   * The water, where your target frame sits (nobody fishes and fights at once, so the place is free; a target
--     has it back at once): the water's name, your Fishing skill as a small bar with what bait and pole add to
--     it, the water's fish (one not landed here yet is a "?", where the whole water is known; under each landed
--     one a line that fills with the stars you have earned of it), and how you stand on your guild's board here
--     (FishShare.lua).
--   * This session, at the bottom of the screen, where the gamepad bars are while you are not fishing (they are
--     put away meanwhile; if you keep them, it sits under the water instead): how many you caught, the bait on
--     your pole and how long it lasts, your latest catch with its weight and stars and, where a guildmate has
--     landed the same kind here, your guild's heaviest to compare; beside it the tally, kind by kind, and under
--     it how many got away. The tally and the counts start again when you move on to another zone.
-- Neither has a box: the text has its shadow and a soft shade lies under it. They are plain while your line is
-- out and a touch fainter between casts; they are gone in a fight and when the pole is put away. They only show:
-- nothing in them takes a press. Your catches, lures and the board itself are a page of the Field Guide
-- (FishJournal.lua), which the cast prompt names the button for.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local C = ns.colors

local P = { active = false, slots = {}, rows = {} }
ns.FishPanel = P

P.LINGER = 12                 -- seconds after your line came in that it stays plain
P.IDLE = 0.9                  -- how visible it is between casts
P.LATEST = 14                 -- seconds your latest catch is spelled out
P.ROWS = 5                    -- kinds listed in the tally
local SLOT, GAP = 30, 4
P.PER = 6                     -- of the water's fish, this many in a row
P.STAR = 3                    -- the height of the line under a fish that fills with its stars
P.BOTTOM = 40                 -- how far above the bottom of the screen the session sits
P.CARD_W = 300                -- the water's width
P.FISH_TOP = 46               -- the water's fish begin this far under its top (its name, the skill and its bar)
local BAR_W, BAR_H, WIDTH, ROW = 180, 4, 200, 20
local QUIET = "|cff9aa3b5"

local frame, card

local function Clock(seconds)
    seconds = math.max(0, math.floor(seconds + 0.5))
    return ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end
P.Clock = Clock

-- Where the water goes: the target frame's place (wherever you have put that), or the top of the screen
function P.PlaceCard(c)
    c:ClearAllPoints()
    local target = ns.UnitFrames and ns.UnitFrames.frames and ns.UnitFrames.frames.target
    if target and target.mover then
        c:SetPoint("TOP", target.mover, "TOP", 0, 0)
    else
        c:SetPoint("TOP", UIParent, "TOP", 0, -78)
    end
end

-- Where the session goes: the bottom of the screen while the gamepad bars are put away; with the bars kept,
-- under the water
function P.Bottom() return ns.Fishing and ns.Fishing.barsHidden and true or false end
function P.Place(f)
    f:ClearAllPoints()
    if P.Bottom() then
        P.at = "bottom"
        f:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, P.BOTTOM)
        return
    end
    P.at = "top"
    f:SetPoint("TOP", card, "BOTTOM", 0, -8)
end

local function Shade(owner)
    local t = owner:CreateTexture(nil, "BACKGROUND", nil, -2)     -- a soft shade, no box: nothing to spill out of
    t:SetTexture(ns.media.soft)
    return t
end

local function Build()
    -- the water
    card = CreateFrame("Frame", "ControllerCamHUD_FishWater", UIParent)
    card:SetSize(P.CARD_W, 100)
    card:SetFrameStrata("MEDIUM")
    P.PlaceCard(card)
    card.shade = Shade(card)
    card.shade:SetVertexColor(0, 0, 0, 0.5)
    card.shade:SetPoint("TOPLEFT", card, "TOPLEFT", -50, 24)
    card.shade:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 50, -20)
    card.name = ns.FontString(card, 11, "CENTER")
    card.name:SetPoint("TOP", card, "TOP", 0, -4)
    -- your skill: a small bar, its level and what is added to it
    card.skill = ns.FontString(card, 10, "CENTER")
    card.skill:SetPoint("TOP", card, "TOP", 0, -21)
    card.skill:SetTextColor(unpack(C.muted))
    card.track = card:CreateTexture(nil, "BACKGROUND")
    card.track:SetSize(BAR_W, BAR_H)
    card.track:SetPoint("TOP", card, "TOP", 0, -36)
    card.track:SetColorTexture(0.03, 0.05, 0.09, 0.75)
    card.fill = card:CreateTexture(nil, "ARTWORK")
    card.fill:SetHeight(BAR_H)
    card.fill:SetPoint("LEFT", card.track, "LEFT", 0, 0)
    card.fill:SetColorTexture(0.6, 0.84, 1, 0.95)
    for i = 1, ns.FishLog.SLOTS do
        local s = { back = card:CreateTexture(nil, "BACKGROUND"), icon = card:CreateTexture(nil, "ARTWORK"),
                    q = ns.FontString(card, 12, "CENTER"), track = card:CreateTexture(nil, "BACKGROUND"),
                    stars = card:CreateTexture(nil, "ARTWORK") }
        s.back:SetSize(SLOT, SLOT)
        s.back:SetColorTexture(0.03, 0.05, 0.09, 0.6)
        s.icon:SetSize(SLOT - 2, SLOT - 2)
        s.icon:SetPoint("CENTER", s.back, "CENTER", 0, 0)
        s.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        s.q:SetPoint("CENTER", s.back, "CENTER", 0, 0)
        s.q:SetText("?")
        s.q:SetTextColor(unpack(C.muted))
        s.track:SetSize(SLOT, P.STAR)                          -- its stars so far, of the twelve
        s.track:SetPoint("TOPLEFT", s.back, "BOTTOMLEFT", 0, -1)
        s.track:SetColorTexture(0.03, 0.05, 0.09, 0.75)
        s.stars:SetHeight(P.STAR)
        s.stars:SetPoint("LEFT", s.track, "LEFT", 0, 0)
        s.stars:SetColorTexture(1, 0.82, 0.3, 0.95)
        P.slots[i] = s
    end
    card.guild = ns.FontString(card, 9, "CENTER")              -- how you stand on your guild's board here
    card.guild:SetTextColor(unpack(C.muted))
    card:Hide()
    P.card = card

    -- this session
    frame = CreateFrame("Frame", "ControllerCamHUD_FishPanel", UIParent)
    frame:SetSize(WIDTH, 84)
    frame:SetFrameStrata("MEDIUM")
    P.Place(frame)
    frame.shade = Shade(frame)
    frame.shade:SetVertexColor(0, 0, 0, 0.5)
    frame.shade:SetPoint("TOPLEFT", frame, "TOPLEFT", -70, 26)
    frame.shade:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 70, -22)
    frame.tallyShade = Shade(frame)
    frame.tallyShade:SetVertexColor(0, 0, 0, 0.45)
    frame.tallyShade:SetPoint("TOPLEFT", frame, "TOPRIGHT", -20, 22)
    frame.tallyShade:Hide()
    frame.stats = ns.FontString(frame, 10, "CENTER")
    frame.stats:SetPoint("TOP", frame, "TOP", 0, -8)
    frame.stats:SetTextColor(unpack(C.muted))
    frame.bait = ns.FontString(frame, 10, "CENTER")
    frame.bait:SetPoint("TOP", frame.stats, "BOTTOM", 0, -3)
    -- your latest catch, spelled out for a moment; beside it all, what you have landed here this session
    frame.latest = ns.FontString(frame, 10, "CENTER")
    frame.latest:SetPoint("TOP", frame.bait, "BOTTOM", 0, -6)
    frame.latest:SetTextColor(unpack(C.cast))
    local function Row()
        local r = { text = ns.FontString(frame, 10, "LEFT"), icon = frame:CreateTexture(nil, "ARTWORK"),
                    count = ns.FontString(frame, 10, "RIGHT") }
        r.icon:SetSize(16, 16)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
        r.count:SetPoint("RIGHT", r.icon, "LEFT", -6, 0)
        r.count:SetTextColor(unpack(C.muted))
        return r
    end
    for i = 1, P.ROWS do
        local r = Row()
        r.icon:SetPoint("TOPLEFT", frame, "TOPRIGHT", 44, -((i - 1) * ROW + 4))
        P.rows[i] = r
    end
    local lost = Row()                                     -- the last line of the tally: the ones that got away
    lost.icon:SetColorTexture(0.03, 0.05, 0.09, 0.6)       -- a "?" for its picture: nobody saw what it was
    lost.q = ns.FontString(frame, 11, "CENTER")
    lost.q:SetPoint("CENTER", lost.icon, "CENTER", 0, 0)
    lost.q:SetText("?")
    lost.q:SetTextColor(unpack(C.muted))
    lost.text:SetText(L["Got away"])
    lost.text:SetTextColor(unpack(C.muted))
    P.lost = lost
    frame:Hide()
    P.frame = frame
end

local function Icon(id, icon)
    if icon then return icon end
    if id and C_Item and C_Item.GetItemIconByID then
        local ok, found = pcall(C_Item.GetItemIconByID, id)
        if ok and (type(found) == "number" or type(found) == "string") then return found end
    end
    return nil
end

-- The parts that change with the clock: the bait, and the latest catch fading
function P:Tick(now)
    local F = ns.Fishing
    local left = F.BaitLeft()
    if left then
        frame.bait:SetText(L["Bait %s"]:format(Clock(left)))
        if left < 60 then frame.bait:SetTextColor(unpack(C.caution)) else frame.bait:SetTextColor(unpack(C.health)) end
    else
        frame.bait:SetText(L["No bait"])                  -- (how to put some on is said by the cast prompt)
        frame.bait:SetTextColor(unpack(C.muted))
    end
    local c = ns.FishLog.feed[1]
    local age = c and (now - c.at) or P.LATEST
    frame.latest:SetAlpha(c and ns.Clamp((P.LATEST - age) / 4, 0, 1) or 0)
end

-- A kind's stars so far, as a share of the twelve
local function Stars(id)
    local J = ns.FishLog
    local e = J.Log().fish[id]
    if not (e and e.fish) then return nil end
    local n = 0
    for _, k in ipairs(J.QUALITIES) do n = n + (e.q and e.q[k] or 0) end
    return ns.Clamp(n / (#J.QUALITIES * J.FULL), 0, 1)
end

-- The water: its name, your skill, its fish in rows under the bar (each row in the middle), your guild's board
function P:Water()
    local J, F = ns.FishLog, ns.Fishing
    local where, map = J.Where()
    card.name:SetText(where or "")
    local rank, bonus, cap = F.Skill()
    if rank then
        local text = ("%s %d"):format(F.Spell() or "", rank)
        if bonus and bonus > 0 then text = text .. (" |cff7dd68f(+%d)|r"):format(bonus) end
        if cap and cap > 0 then text = text .. (" / %d"):format(cap) end
        card.skill:SetText(text)
        card.fill:SetWidth(math.max(0.01, BAR_W * ns.Clamp(rank / math.max(1, cap or rank), 0, 1)))
        card.skill:Show(); card.track:Show(); card.fill:Show()
    else
        card.skill:SetText("")
        card.track:Hide(); card.fill:Hide()
    end
    P.share = rank and ns.Clamp(rank / math.max(1, cap or rank), 0, 1) or nil
    local waters = J.Waters()
    local n = math.min(#waters, #P.slots)
    local step, tall = SLOT + GAP, SLOT + P.STAR + 6
    for i, s in ipairs(P.slots) do
        local w = waters[i]
        if w and i <= n then
            local row, col = math.floor((i - 1) / P.PER), (i - 1) % P.PER
            local inRow = math.min(P.PER, n - row * P.PER)
            s.back:ClearAllPoints()
            s.back:SetPoint("TOP", card, "TOP", (col - (inRow - 1) / 2) * step, -(P.FISH_TOP + row * tall))
            s.back:Show()
            local icon = w.known and Icon(w.id, w.icon)
            if icon then
                s.icon:SetTexture(icon)
                s.icon:Show()
                s.q:Hide()
            else
                s.icon:Hide()
                s.q:Show()
            end
            local share = w.known and Stars(w.id) or nil
            if share then
                s.stars:SetWidth(math.max(0.01, SLOT * share))
                s.track:Show(); s.stars:Show()
            else
                s.track:Hide(); s.stars:Hide()
            end
            s.share = share
        else
            s.back:Hide(); s.icon:Hide(); s.q:Hide(); s.track:Hide(); s.stars:Hide()
            s.share = nil
        end
        s.known = w and i <= n and w.known or false
    end
    local rows = math.ceil(n / P.PER)
    local under = P.FISH_TOP + rows * tall
    local S = ns.FishShare
    local standing = map and S and S.StandingWords and S.StandingWords(map) or nil
    card.guild:ClearAllPoints()
    card.guild:SetPoint("TOP", card, "TOP", 0, -under)
    card.guild:SetText(standing or "")
    card:SetHeight(under + (standing and 16 or 0))
    if ns.db.textShade ~= false then card.shade:Show() else card.shade:Hide() end
end

function P:Refresh()
    if not frame then return end
    local J = ns.FishLog
    J:Water()                                              -- (moved on to another water: the tally starts again)
    if card:IsShown() then self:Water() end
    if not frame:IsShown() then return end
    frame.stats:SetText(L["Caught %d"]:format(J.session.caught))
    local c = J.feed[1]
    if c then
        local text = c.name or ("item:" .. c.id)
        if c.weight then text = text .. "  " .. J.Pounds(c.weight) end
        if c.new then text = text .. "  |cffffd24a" .. L["new!"] .. "|r"
        elseif c.best then text = text .. "  |cffffd24a" .. L["best!"] .. "|r" end
        local stars = c.stars and J.StarWords(c.stars) or ""           -- (what it earned more than one star in)
        if stars ~= "" then text = text .. "\n" .. stars end
        local _, map = J.Where()                                       -- (against your guild's heaviest here)
        local against = ns.FishShare and ns.FishShare.Compare and ns.FishShare.Compare(c.id, map)
        if against then text = text .. "\n" .. QUIET .. against .. "|r" end
        frame.latest:SetText(text)
    else
        frame.latest:SetText("")
    end
    local tally = J.Tally()
    local shown = 0
    for i, r in ipairs(P.rows) do
        local t = tally[i]
        if t then
            shown = i
            r.text:SetText(t.name or ("item:" .. t.id))
            r.count:SetText(("x%d"):format(t.n))
            local icon = Icon(t.id, t.icon)
            if icon then r.icon:SetTexture(icon); r.icon:Show() else r.icon:Hide() end
            r.text:Show(); r.count:Show()
        else
            r.text:Hide(); r.count:Hide(); r.icon:Hide()
        end
    end
    P.tallied = shown
    local lost, away = P.lost, J.session.away
    local lines = shown + (away > 0 and 1 or 0)
    if away > 0 then
        lost.icon:ClearAllPoints()
        lost.icon:SetPoint("TOPLEFT", frame, "TOPRIGHT", 44, -(shown * ROW + 4))
        lost.count:SetText(("x%d"):format(away))
        lost.icon:Show(); lost.q:Show(); lost.text:Show(); lost.count:Show()
    else
        lost.icon:Hide(); lost.q:Hide(); lost.text:Hide(); lost.count:Hide()
    end
    if ns.Narrative then ns.Narrative.Fishing() end               -- (you, at the water)
    local shade = ns.db.textShade ~= false
    if shade then frame.shade:Show() else frame.shade:Hide() end
    if shade and lines > 0 then
        frame.tallyShade:SetSize(250, lines * ROW + 48)
        frame.tallyShade:Show()
    else
        frame.tallyShade:Hide()
    end
    self:Tick(GetTime())
end

-- Is there a target? (the water sits where its frame does, and steps aside for it)
local function Target()
    local ok, target = pcall(UnitExists, "target")
    return ok and ns.Yes(target) or false
end

-- The session: with a pole in your hands, out of a fight. Under the water (the bars kept) it steps aside with it
function P:Want()
    if not (self.active and not ns.arranging and not InCombatLockdown() and ns.Fishing.HasPole()) then return false end
    if P.Bottom() then return true end
    return not Target()
end

-- The water: the same, and never over a target
function P:WantWater()
    if not (self.active and not ns.arranging and not InCombatLockdown() and ns.Fishing.HasPole()) then return false end
    return not Target()
end

local driver = CreateFrame("Frame")
local since, slow = 1, 0
driver:SetScript("OnUpdate", ns.Protect(function(_, dt)
    if not P.active then return end
    since = since + dt
    if since < 0.25 then return end
    slow = slow + since
    since = 0
    local want, water = P:Want(), P:WantWater()
    if (want or water) and not frame then Build() end
    if not frame then return end
    local changed = false
    if water ~= card:IsShown() then
        if water then
            P.PlaceCard(card)
            card:Show()
        else
            card:Hide()
        end
        changed = true
    end
    if want ~= frame:IsShown() then
        if want then
            P.Place(frame)
            frame:Show()
        else
            frame:Hide()
        end
        changed = true
    end
    if changed then P:Refresh() end
    if not (want or water) then return end
    if want and (P.Bottom() and "bottom" or "top") ~= P.at then P.Place(frame) end   -- (the bars were put away, or kept)
    local now, J = GetTime(), ns.FishLog
    local lively = J.cast or (J.lineAt and now - J.lineAt < P.LINGER)
    frame:SetAlpha(lively and 1 or P.IDLE)
    card:SetAlpha(lively and 1 or P.IDLE)
    if slow >= 2 then                                    -- the water, the skill: looked at again now and then
        slow = 0
        P:Refresh()
    elseif want then
        P:Tick(now)
    end
end))

function P:Apply(run)
    self.active = run and ns.db.fishPanel and true or false
    if frame and not self:Want() then frame:Hide() end
    if card and not self:WantWater() then card:Hide() end
    since = 1
end

ns.RegisterCheck(function(row, run, db)
    if not (run and db.fishPanel) then
        row("the fishing interface is put away", not (frame and frame:IsShown()) and not (card and card:IsShown()))
    end
end)

function P.Describe()
    return ("on %s, session shown %s at the %s, water shown %s, slots known %s, kinds in the tally %s"):format(
        tostring(P.active), tostring(frame and frame:IsShown() or false), tostring(P.at),
        tostring(card and card:IsShown() or false),
        (function()
            local n = 0
            for _, s in ipairs(P.slots) do if s.known then n = n + 1 end end
            return n
        end)(), tostring(P.tallied or 0))
end

ns.RegisterModule("fishpanel", P)

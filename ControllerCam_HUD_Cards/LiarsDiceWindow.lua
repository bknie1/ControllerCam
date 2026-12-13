-- ControllerCam HUD: the Fibber's Bones table (the window; Liar's Dice, as it was called). /cchud bones, or its key binding.
-- A leather table. Across the top, the other players: each one's name, their cup with how many dice lie under it,
-- and their last bid this round. In the middle, the standing bid, large, with who made it, and a line about what
-- is happening. Along the bottom, your own dice, large (only you see them), and beside them the bid you are
-- setting and your chips.
-- When someone calls, the moment is played out (W:Step): the cups lift one after another, the dice that count for
-- the bid light up one by one while the count runs in the middle, then the verdict comes across the table and the
-- loser's die leaves. With animations reduced it is all shown at once.
-- With the controller: on your turn up and down set how many dice you bid, left and right (or LB and RB) the
-- face; A bids, X calls "Liar!", Y calls it spot on. Between turns A, X and Y do what the line at the bottom says
-- (open a table, sit down, roll, the next round, leave: in a game, leaving asks for a second press). Alone, A (Y in
-- a party) sits you down against goblins, and before that left and right choose how many (1 to 4); that game waits
-- for you while the window is closed. B closes the window (at a party's table the game goes on: a turn you do not
-- take is taken for you). With the mouse: click the words at the bottom. The d-pad, LB, RB and B are bound to the
-- window while it is open, and A, X and Y only while they have a use (ns.PadKeys); a fight closes it and gives
-- every button back. The triggers are never bound.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, T, D, U = ns.Cards, ns.Table, ns.LiarsDice, ns.TableUI   -- (the look every table game shares: TableUI.lua)

local W = { seats = {}, dice = {}, shown = 0 }
ns.LiarsDiceWindow = W

W.KEYS = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER", "PADRSHOULDER", "PAD2", "ESCAPE" }
W.ACT = { a = "PAD1", x = "PAD3", y = "PAD4" }
-- Your dice: their side as a share of the table's height (at least, at most), the room between two as a share
-- of a die
W.MINE = { share = 0.17, min = 44, max = 80, gap = 0.14 }
-- A seat: its width at most, the room between two, the room inside it
W.SEAT = { most = 210, gap = 8, pad = 6 }
-- Their dice, once the cup is lifted: a die's side at most and at least, the room between two; and the cup, as
-- so many dice high
W.THEIRS = { most = 36, least = 14, gap = 3, cup = 1.9 }
W.ROOM = 12             -- between the seats, the middle and your dice
W.ASIDE = 24            -- between your dice and what is written beside them
-- The table everything is laid out for; on a larger screen it is all drawn larger, as one (dice, cups and words)
W.TABLE = { w = 760, h = 430 }

local frame

local function Now() return GetTime and GetTime() or 0 end
local function Gold(text) return U.GOLD .. text .. "|r" end
local function Lost(text)
    local c = U.COLOURS.lost
    return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) .. text .. "|r"
end

function W.Press(key) W:Pad(key) end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------
local function Build()
    frame = U.Window("ControllerCamHUD_LiarsDiceWindow", L["Fibber's Bones"], W, function() W:Clock() end)
    local body = CreateFrame("Frame", nil, frame.body)      -- (the table's own space: scaled as one, W:Layout)
    frame.table = body
    U.Leather(frame)                                        -- (a leather table on a wooden window)

    -- the other players, across the top
    for i = 1, D.SEATS do
        local s = U.Panel(body, 100, 100, true)
        s.name = U.Text(s, "line", "CENTER")
        if s.name.SetWordWrap then s.name:SetWordWrap(false) end
        s.cup = U.Cup(s, 40)
        s.dice = {}
        for k = 1, D.DICE do s.dice[k] = U.Die(s, 20) end
        s.said = U.Text(s, "detail", "CENTER")
        if s.said.SetWordWrap then s.said:SetWordWrap(false) end
        s.have = 0
        s:Hide()
        W.seats[i] = s
    end

    -- the middle: who bid, the bid, a line about the table
    frame.who = U.Text(body, "label", "CENTER")
    frame.bid = U.Text(body, "heading", "CENTER")
    frame.status = U.Text(body, "label", "CENTER")
    if frame.status.SetWordWrap then frame.status:SetWordWrap(true) end

    -- yours: your dice and a line over them; beside them the bid you are setting, how to set it, your chips
    frame.mine = U.Text(body, "label", "LEFT")
    for k = 1, D.DICE do W.dice[k] = U.Die(body, 56) end
    frame.fair = U.Text(body, "note", "LEFT")
    frame.pick = U.Text(body, "call", "LEFT")
    frame.how = U.Text(body, "note", "LEFT")
    if frame.how.SetWordWrap then frame.how:SetWordWrap(true) end
    frame.chips = U.Text(body, "head", "LEFT")            -- (the table's own, so it is scaled with the rest)

    -- whose turn (in the header, at the right)
    frame.turn = U.Text(frame, "name", "RIGHT")
    frame.turn:SetPoint("RIGHT", frame, "TOPRIGHT", -U.PAD, -U.PAD - 12)

    U.Keys(W, "LiarsDice", W.KEYS, frame)                  -- (A, X and Y bound only while they have a use)
    frame:Hide()
end

---------------------------------------------------------------------------
-- Laying out, in the table's own space (frame.table): the seats across the top, your dice along the bottom with
-- the bid you are setting beside them, and the standing bid in the middle of what is left. Everything is sized
-- from the table's size and the height its words have now, so it holds at any size of screen and of text.
---------------------------------------------------------------------------
local function Tall(fs) return K.Height(fs, (fs.baseSize or 12) * 1.25) end
local function Said(fs) return (fs:GetText() or "") ~= "" end

function W:Layout()
    local k = math.max(1, math.min(U.STAGE_SCALE[2], frame.bodyW / W.TABLE.w, frame.bodyH / W.TABLE.h))
    local body, bw, bh = frame.table, frame.bodyW / k, frame.bodyH / k
    body:SetScale(k)
    body:ClearAllPoints()
    body:SetPoint("TOPLEFT", frame.body, "TOPLEFT", 0, 0)
    body:SetSize(bw, bh)
    local S = U.SEAM
    local x0, room = S, bw - 2 * S

    -- the seats
    local n = math.max(1, W.shown)
    local pad, gap = W.SEAT.pad, W.SEAT.gap
    local pw = math.floor(math.min(W.SEAT.most, (room - (n - 1) * gap) / n))
    local dg = W.THEIRS.gap
    local ds = math.floor(math.max(W.THEIRS.least, math.min(W.THEIRS.most, (pw - 2 * pad - (D.DICE - 1) * dg) / D.DICE)))
    local cup = math.floor(ds * W.THEIRS.cup)
    local nameH, saidH = 0, 0
    for i = 1, W.shown do
        nameH = math.max(nameH, Tall(W.seats[i].name))
        saidH = math.max(saidH, Tall(W.seats[i].said))
    end
    local ph = math.floor(pad + nameH + 3 + cup + 3 + saidH + pad)
    local sx = x0 + (room - (W.shown * pw + (W.shown - 1) * gap)) / 2
    for i = 1, W.shown do
        local s = W.seats[i]
        s:SetSize(pw, ph)
        s:ClearAllPoints()
        s:SetPoint("TOPLEFT", body, "TOPLEFT", sx + (i - 1) * (pw + gap), -S)
        s.name:SetWidth(pw - 2 * pad)
        s.name:ClearAllPoints()
        s.name:SetPoint("TOP", s, "TOP", 0, -pad)
        U.SizeCup(s.cup, cup)
        U.Place(s.cup, "TOP", s, "TOP", 0, -(pad + nameH + 3))
        local across = s.have * ds + math.max(0, s.have - 1) * dg
        for k, d in ipairs(s.dice) do
            U.SizeDie(d, ds)
            U.Place(d, "BOTTOMLEFT", s, "TOPLEFT", (pw - across) / 2 + (k - 1) * (ds + dg), -(pad + nameH + 3 + cup))
        end
        s.said:SetWidth(pw - 2 * pad)
        s.said:ClearAllPoints()
        s.said:SetPoint("BOTTOM", s, "BOTTOM", 0, pad)
    end

    -- yours, along the bottom
    local my = math.floor(math.max(W.MINE.min, math.min(W.MINE.max, bh * W.MINE.share)))
    local mg = math.floor(my * W.MINE.gap)
    local rowW = D.DICE * my + (D.DICE - 1) * mg
    for k, d in ipairs(W.dice) do
        U.SizeDie(d, my)
        U.Place(d, "BOTTOMLEFT", body, "BOTTOMLEFT", x0 + (k - 1) * (my + mg), S)
    end
    frame.mine:SetWidth(rowW)
    frame.mine:ClearAllPoints()
    frame.mine:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", x0, S + my + 6)
    local leftH = my + 6 + Tall(frame.mine)
    local px, y = x0 + rowW + W.ASIDE, S
    for _, fs in ipairs({ frame.chips, frame.how, frame.pick, frame.fair }) do   -- (beside them, from the bottom up)
        fs:SetWidth(room - rowW - W.ASIDE)
        fs:ClearAllPoints()
        fs:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", px, y)
        if Said(fs) then y = y + Tall(fs) + 4 end
    end
    local bottomH = S + math.max(leftH, y - S - 4)

    -- the middle
    local top, bottom = S + ph + W.ROOM, bh - bottomH - W.ROOM
    frame.status:SetWidth(room - 40)
    local parts, high = { frame.who, frame.bid, frame.status }, 0
    for _, fs in ipairs(parts) do
        if Said(fs) then high = high + Tall(fs) + 4 end
    end
    y = top + math.max(0, (bottom - top - high) / 2)
    for _, fs in ipairs(parts) do
        fs:ClearAllPoints()
        fs:SetPoint("TOP", body, "TOPLEFT", bw / 2, -y)
        if Said(fs) then y = y + Tall(fs) + 4 end
    end
    W.bannerY = (frame.headH or 0) + U.GAP + k * (top + bottom) / 2      -- (a banner: over the middle)
end

---------------------------------------------------------------------------
-- When the cups lift: how far the moment has come. r = { deal, at, n (cups), hits (the dice that count for the
-- bid, in the order they light: [seat .. ":" .. k] = place), count (how many), cups (lifted so far), lit (lit so
-- far), verdict (reached), told (its banner shown) }. With animations reduced the end is shown at once, with its
-- banner; a window opened on cups already lifted shows the end too, without one.
---------------------------------------------------------------------------
local function NewReveal(v, done, seen)
    local r = { deal = v.deal, at = Now(), n = #v.ring, hits = {}, count = 0, cups = 0, lit = 0, verdict = false }
    for _, seat in ipairs(v.ring) do
        local s = v.seats[seat]
        for k, die in ipairs(s and s.dice or {}) do
            if die == v.bid[2] or die == D.WILD then
                r.count = r.count + 1
                r.hits[seat .. ":" .. k] = r.count
            end
        end
    end
    r.counting = r.n * U.REVEAL.cup + U.LIFT
    r.telling = r.counting + r.count * U.REVEAL.count + U.REVEAL.pause
    if done then r.cups, r.lit, r.verdict, r.done, r.heard = r.n, r.count, true, true, r.count end
    if seen then r.told = true end                        -- (cups already up as the window opened: no banner for it)
    return r
end

-- true when it has come further since the last look
local function Advance(r)
    local t = Now() - r.at
    local cups = math.min(r.n, math.floor(t / U.REVEAL.cup) + 1)
    local lit = t >= r.counting and math.min(r.count, math.floor((t - r.counting) / U.REVEAL.count) + 1) or 0
    local verdict = t >= r.telling
    local changed = cups ~= r.cups or lit ~= r.lit or verdict ~= r.verdict
    r.cups, r.lit, r.verdict, r.done = cups, lit, verdict, verdict
    return changed
end

local function Lit(r, seat, k)
    local at = r and seat and r.hits[seat .. ":" .. k]
    return at ~= nil and at <= r.lit
end

-- Every frame: the moment moves on
function W:Step(dt)
    local r = W.reveal
    if r and not r.done and frame and frame:IsShown() and Advance(r) then self:Refresh() end
end

---------------------------------------------------------------------------
-- Showing
---------------------------------------------------------------------------
-- The seats across the top: every seat but yours, from the one after you on (the order of play)
local function Others(names, me)
    local out, n = {}, #names
    for step = 1, n do
        local i = me and ((me - 1 + step) % n + 1) or step
        if i ~= me and #out < D.SEATS then out[#out + 1] = i end
    end
    return out
end

-- How a call came out, in words
function W.Verdict(v, names)
    local call = v.call
    local said = D.Say(call.count, v.bid[2])
    local loser = names[call.losers[1]] or "?"
    if call.kind == "l" then
        return (call.count >= v.bid[1] and L["%s under the cups: the bid stands. %s loses a bone."]
            or L["%s under the cups: a fib. %s loses a bone."]):format(said, loser)
    elseif call.count == v.bid[1] then
        return L["%s under the cups: spot on. Everyone else loses a bone."]:format(said)
    end
    return L["%s under the cups: not spot on. %s loses a bone."]:format(said, loser)
end

-- Whose turn, in the header: with its seconds at a party's table
function W:Clock()
    if not (frame and frame:IsShown()) then return end
    if D.leaveAsk and Now() - D.leaveAsk >= D.LEAVE_ASK then    -- (not pressed again: the question is withdrawn)
        D.leaveAsk = nil
        return self:Refresh()
    end
    local v = D.view
    local text = ""
    if v and v.phase == "bid" then
        local who = v.seats[v.toAct]
        local left = not D.practice and math.max(0, math.floor(v.left - (Now() - v.at) + 0.5)) or nil
        if D.MyTurn() then
            text = Gold(left and L["Your turn: %d s"]:format(left) or L["Your turn"])
        elseif who then
            text = left and L["%s to act, %d s"]:format(who.name, left) or L["%s to act"]:format(who.name)
        end
    end
    frame.turn:SetText(text)
end

function W:Refresh()
    if not (frame and frame:IsShown()) then return end
    local t, v = D.Table(), D.view
    local names = t and t.seats or {}
    if v and t and v.host ~= t.host then v = nil end
    if not t then v = nil end
    local me = D.MySeat()
    local grouped = ns.Table.Reach()
    local seated = t ~= nil and D.AtTable(t)

    -- the cups lifting, as far as that has come
    if v and v.phase == "show" and v.call and v.bid then
        if not (W.reveal and W.reveal.deal == v.deal) then
            local fresh = U.Changed(W, "show", v.deal)
            W.reveal = NewReveal(v, not fresh or ns.Calm(), not fresh)
            if fresh then U.Sound("call") end
        end
    else
        U.Changed(W, "show", false)
        W.reveal = nil
    end
    local r = W.reveal
    local playing = v ~= nil and (v.phase == "seal" or v.phase == "bid" or v.phase == "show")

    -- the header, and the middle: who bid, the bid, a line about the table
    local round = v and v.round > 0 and playing and (", " .. L["round %d"]:format(v.round)) or ""
    if D.practice then
        frame.sub:SetText(L["Against goblins"] .. round)
    else
        frame.sub:SetText(t and (L["%s's table"]:format(t.host) .. round) or "")
    end
    local who, bid, status = "", "", ""
    if not t and not grouped then
        status = ns.ByInput(L["Bid on the bones under every cup, or call the last bid a fib. Ones are wild. Press left and right to choose how many goblins play. Join a party or a guild to play with your friends."],
            L["Bid on the bones under every cup, or call the last bid a fib. Ones are wild. Choose below how many goblins play. Join a party or a guild to play with your friends."])
    elseif not t then
        status = ns.ByInput(L["No table is open. Press A to open one for your party, or for your guild when you are in no party. Each player sits down with a press."],
            L["No table is open. Open one below for your party, or for your guild when you are in no party. Each player sits down with a click."])
    elseif not seated then
        status = ns.ByInput(L["%s's table: %s. Press A to sit down."],
            L["%s's table: %s. Click below to sit down."]):format(t.host, table.concat(names, ", "))
    elseif not v or v.phase == "wait" then
        if D.Hosting() then
            status = #names >= 2 and ns.ByInput(L["Everyone sitting down plays. Press A to roll the first round."],
            L["Everyone sitting down plays. Roll the first round when you are ready."])
                or L["Waiting for players to sit down."]
        else
            status = L["Waiting for %s to roll."]:format(t.host)
        end
    elseif v.phase == "seal" then
        status = L["Rolling with every seat's sealed number."]
    elseif v.phase == "bid" then
        if v.bid then
            who = v.bid.seat == me and L["Your bid"] or L["%s bids"]:format(names[v.bid.seat] or "?")
            bid = D.Say(v.bid[1], v.bid[2])
            status = D.MyTurn() and L["Bid higher, or call it. Ones are wild."] or ""
        elseif D.MyTurn() then
            status = L["Open the bidding: how many bones of a face lie under all the cups? Ones are wild."]
        else
            status = L["%s opens the bidding."]:format(names[v.toAct] or "?")
        end
    elseif v.phase == "show" and r then
        local caller, bidder = names[v.call.by] or "?", names[v.bid.seat] or "?"
        who = v.call.kind == "l" and L["%s calls %s a fibber"]:format(caller, bidder) or L["%s calls it spot on"]:format(caller)
        bid = D.Say(v.bid[1], v.bid[2])
        if r.verdict then
            status = W.Verdict(v, names)
        elseif r.lit > 0 then
            status = L["Under the cups: %s"]:format(D.Say(r.lit, v.bid[2]))
        end
    elseif v.phase == "over" then
        status = names[v.winner] and L["%s wins the game and the stash of %d tokens."]:format(names[v.winner], v.pot) or ""
    end
    frame.who:SetText(who)
    frame.bid:SetText(bid)
    frame.status:SetText(status)

    -- the other players: names and what they said (their cups and dice below, once everything has its place)
    local others = seated and Others(names, me) or Others(names, nil)
    if not t then others = {} end
    W.shown = #others
    for i, s in ipairs(W.seats) do
        local seat = others[i]
        local info = v and seat and v.seats[seat]
        s.seat = seat
        if seat then
            local inRound = playing and info and v.inRing[seat] ~= nil
            local lifted = r ~= nil and inRound and v.inRing[seat] <= r.cups
            s.name:SetText(names[seat] or "?")
            local said = " "
            if not info then said = " "
            elseif info.flag == "g" then said = L["Left the table"]
            elseif v.phase == "over" then said = v.winner == seat and Gold(L["Wins %d"]:format(v.pot)) or " "
            elseif info.flag == "w" then said = v.phase == "wait" and " " or L["Plays the next game"]
            elseif info.flag == "o" then said = L["Out"]
            elseif r and r.verdict and v.call.lost[seat] then said = Lost(L["Loses a bone"])
            elseif r and v.call.by == seat then said = Gold(v.call.kind == "l" and L["Fibber!"] or L["Spot on"])
            elseif info.said then said = D.Say(info.said[1], info.said[2]) end
            s.said:SetText(said)
            s.have = lifted and #info.dice or 0
            s:SetAlpha((info and (info.flag == "o" or info.flag == "g")) and 0.55 or 1)
            if v and v.phase == "bid" and v.toAct == seat then s.turn:Show() else s.turn:Hide() end
            s:Show()
        else
            s.have = 0
            s:Hide()
        end
    end

    -- yours: a line over your dice, the bid you are setting, your chips
    local mine = D.MyDice()
    local mineIn = playing and me ~= nil and v.inRing[me] ~= nil
    local myTurn = D.MyTurn()
    local label = ""
    if mineIn then label = myTurn and Gold(L["Your bones"]) or L["Your bones"]
    elseif seated and v and me and v.seats[me] and v.game > 0 then
        label = v.seats[me].flag == "w" and L["You play the next game"] or (v.phase ~= "over" and L["You are out"] or "")
    elseif t and not seated then label = L["Watching"] end
    frame.mine:SetText(label)
    local pad = ns.IsGamepadUI()
    if myTurn then
        frame.pick:SetText(D.CanBid() and L["Your bid: %s"]:format(D.Say(D.pick[1], D.pick[2]))
            or L["No higher bid on %s"]:format(D.Face(D.pick[2])))
        frame.how:SetText(pad and L["Up and down: how many. Left and right: the face."] or "")
    else
        frame.pick:SetText("")
        frame.how:SetText("")
    end
    local pot = v and v.game > 0 and v.pot > 0 and ("     " .. L["Stash %d"]:format(v.pot)) or ""
    frame.chips:SetText(ns.db and (L["%d tokens"]:format(D.Mine().chips) .. pot) or "")
    local fair = D.fair
    frame.fair:SetText(fair and t and not D.practice
        and (fair.ok and L["Round %d: the bones matched the sealed numbers"]:format(fair.round)
            or Lost(L["Round %d: the bones did not match the sealed numbers"]:format(fair.round))) or "")

    -- what the buttons do
    local choices = D.Choices()
    local hints = {}
    if choices.a then hints[#hints + 1] = { "PAD1", choices.a[1] } end
    if choices.x then hints[#hints + 1] = { "PAD3", choices.x[1] } end
    if choices.y then hints[#hints + 1] = { "PAD4", choices.y[1] } end
    if myTurn then
        hints[#hints + 1] = { "PADDUP", L["How many"], mouse = false }
        hints[#hints + 1] = { "PADDLEFT", L["Face"], mouse = false }
        hints[#hints + 1] = { "PADDUP", L["More"], pad = false }
        hints[#hints + 1] = { "PADDDOWN", L["Fewer"], pad = false }
        hints[#hints + 1] = { "PADDRIGHT", L["Higher face"], pad = false }
        hints[#hints + 1] = { "PADDLEFT", L["Lower face"], pad = false }
    elseif D.ChoosingBots() then
        hints[#hints + 1] = { "PADDLEFT", L["How many goblins"], mouse = false }
        hints[#hints + 1] = { "PADDRIGHT", L["More goblins"], pad = false }
        hints[#hints + 1] = { "PADDLEFT", L["Fewer goblins"], pad = false }
    end
    U.Hints(W, hints, choices)
    self:Layout()

    -- the cups, and the dice under them once they are lifted
    for i, s in ipairs(W.seats) do
        local seat = s.seat
        local info = v and seat and v.seats[seat]
        local inRound = playing and info and v.inRing[seat] ~= nil
        local lifted = r ~= nil and inRound and v.inRing[seat] <= r.cups
        local lost = r ~= nil and r.verdict and v.call.lost[seat] or false
        local count = info and info.count or 0
        if r and v.call.lost[seat] and not r.verdict then count = count + 1 end   -- (until the verdict: as it was)
        U.PaintCup(frame, s.cup, inRound and count or nil, lifted, (i - 1) * U.DEAL_STEP)
        for k, d in ipairs(s.dice) do
            local face = lifted and info.dice[k] or nil
            local hit = face and Lit(r, seat, k)
            U.PaintDie(frame, d, face, hit, lost and k == #info.dice, (k - 1) * U.DEAL_STEP)
            U.Dim(d, (face and r.lit > 0 and not hit) and U.UNLIT or 1)
        end
    end
    local lostMine = r ~= nil and r.verdict and me ~= nil and v.call.lost[me] or false
    for k, d in ipairs(W.dice) do
        local face = mineIn and mine and mine[k] or nil
        local hit = face and Lit(r, me, k)
        U.PaintDie(frame, d, face, hit, lostMine and k == #mine, (k - 1) * U.DEAL_STEP)
        U.Dim(d, (face and r and r.lit > 0 and not hit) and U.UNLIT or 1)
    end
    self:Clock()

    -- a bid made; your turn (at a party's table); a die that counts; the verdict, and the game's end, across the table
    if U.Changed(W, "bid", v and v.bid and v.phase == "bid" and (v.deal .. ":" .. v.bid[1] .. "." .. v.bid[2])) then
        U.Sound("bid")
    end
    if U.Changed(W, "turn", not D.practice and myTurn and (v.deal .. ":" .. (v.bid and (v.bid[1] .. "." .. v.bid[2]) or ""))) then
        U.Sound("turn")
    end
    if r and r.lit > (r.heard or 0) then
        r.heard = r.lit
        U.Sound("bid")
    end
    if r and r.verdict and not r.told then
        r.told = true
        local losers = v.call.losers
        local iWon = me ~= nil and not v.call.lost[me] and (v.call.by == me or v.bid.seat == me)
        if me and v.call.lost[me] then
            U.Banner(frame, L["You lose a bone"], false, W.bannerY)
        else
            U.Banner(frame, #losers > 1 and L["Everyone else loses a bone"] or L["%s loses a bone"]:format(names[losers[1]] or "?"),
                iWon and true or nil, W.bannerY)
        end
    end
    if U.Changed(W, "over", v and v.phase == "over" and v.game) then
        local played = me ~= nil and v.seats[me] ~= nil and v.seats[me].flag ~= "w"
        if v.winner == me then
            U.Banner(frame, L["You win %d"]:format(v.pot), true, W.bannerY)
        else
            U.Banner(frame, L["%s wins the game"]:format(names[v.winner] or "?"), played and false or nil, W.bannerY)
        end
    end
end

---------------------------------------------------------------------------
-- The buttons
---------------------------------------------------------------------------
function W:Pad(key)
    if not (frame and frame:IsShown()) then return false end
    local asked = D.leaveAsk
    if key ~= "PAD4" then D.leaveAsk = nil end            -- (anything else pressed: not leaving after all)
    local choices = D.Choices()
    local pick = (key == "PAD1" and choices.a) or (key == "PAD3" and choices.x) or (key == "PAD4" and choices.y)
    local more = key == "PADDRIGHT" or key == "PADRSHOULDER"
    local less = key == "PADDLEFT" or key == "PADLSHOULDER"
    if pick then
        pick[2]()
    elseif key == "PAD2" or key == "ESCAPE" then
        self:Close()
        return true
    elseif D.MyTurn() and (more or less) then D.SetPick(nil, D.pick[2] + (more and 1 or -1))
    elseif D.MyTurn() and key == "PADDUP" then D.SetPick(D.pick[1] + 1)
    elseif D.MyTurn() and key == "PADDDOWN" then D.SetPick(D.pick[1] - 1)
    elseif D.ChoosingBots() and (more or less) then D.SetBots(D.Bots() + (more and 1 or -1))
    else
        if asked and not D.leaveAsk then self:Refresh() end
        return false
    end
    self:Refresh()
    return true
end

function W:Close() U.Close(self) end

function W:Toggle()
    if not frame then Build() end
    if frame:IsShown() then self:Close(); return false end
    U.Open(self)
    T.Ask()                                               -- (a table opened before you came)
    self:Refresh()
    return true
end

D.Refresh = function() W:Refresh() end
D.Shown = function() return frame ~= nil and frame:IsShown() end
local before = T.onChange                                 -- (the other tables' windows listen too)
T.onChange = function()
    if before then before() end
    W:Refresh()
end

function ControllerCamHUD_LiarsDice() ns.Protect(function() W:Toggle() end)() end
BINDING_NAME_CCHUD_DICE = L["Fibber's Bones"]
ns.RegisterCommand("dice", function() W:Toggle() end)   -- (its old name, understood too; not in the help)
ns.RegisterCommand("bones", function() W:Toggle() end, "/cchud bones",
    "open or close Fibber's Bones, for tokens (never gold): everyone rolls five bones under a cup and bids on all of them together, ones are wild, and a bid can be called a fib. Play against 1 to 4 goblins, or open a table for your party or guild; each player sits down with a press")
ns.RegisterCommand("liarsdice", function() W:Toggle() end)   -- (its old whole name, understood too; not in the help)

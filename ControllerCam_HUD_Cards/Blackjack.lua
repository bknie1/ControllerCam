-- ControllerCam HUD: Blackjack against the house (ns.Blackjack), for chips, never gold. A goblin of the
-- Steamwheedle Cartel deals, and the house is always the dealer. On your HUD alone: no party, no table to open.
-- The cards come from a shoe of B.DECKS poker decks (Cards.lua: four factions), dealt hand after hand and shuffled
-- again when fewer than B.CUT are left, before a deal. So what has been dealt tells what is left: card counting
-- works here, and a lesson teaches it (the user counts, 2026-12-11: "it would be fun if the game kind of taught
-- you"). The count is Hi-Lo: a 2 to 6 dealt counts +1, a 7 to 9 0, a ten, a face or an Ace -1; the house's hidden
-- card counts once it is shown. Per deck left (the true count), a high count means tens and Aces are left: more
-- blackjacks (paid 3 to 2) and better doubles, a time to bet more; a low one, a time to bet small. The coach
-- shows the count, what it means, and on your turn what this house's book says: B.BOOK, worked out for this
-- house's rule (it draws until it beats you), not the casino book. It speaks only in a lesson, never in a real
-- match (the user, 2026-12-12: "The Blackjack game can't tell people how to play, what to play. Remove that
-- unless they're playing a tutorial game on purpose.").
-- A lesson (Y between hands, solo only) is a match of its own on a table of its own: B.lesson holds its match,
-- shoe and hand, and what the real table had is put aside in B.lesson.kept, to come back as it was when the lesson
-- ends (Y again, closing the window, sitting at a party's table). It keeps nothing: no chips, hands, debt or
-- achievements, nothing on the Games page or in MyPlace, nothing saved.
--
-- A match: the house sits down with a bank (B.BANK for each seat at the table) and you with B.STACK chips. Now and
-- then one or two of the poker table's NPC players (PokerBot.lua: the same names) take a seat beside you, with a
-- stack of their own (B.SEATS: the odds). Nobody plays against anybody but the house: what a hand loses goes into
-- the house's bank, and what a hand wins is paid out of it. A player out of chips leaves the table. The match ends
-- when the house cannot pay (its bank under B.MIN): whoever holds the most chips then wins it. Alone, you win by
-- breaking the house. Out of chips yourself, the match is lost. (The user chose this end, 2026-12-11.)
--
-- The rules: you bet (B.MIN to B.MOST chips, in steps of B.STEP), then everyone and the house get two cards each,
-- one of the house's face down. Cards count their number, faces 10, an Ace 11 or 1 (whichever keeps the hand at 21
-- or under). Two cards that make 21 are a blackjack: it pays 3 to 2, unless the house has one too (then the bet
-- comes back). The house looks at its hidden card first: with a blackjack it shows it at once and the hand is over.
-- Otherwise you hit (one more card) or stand, as often as you like; over 21 you bust and lose the bet. On your first
-- two cards you may double: twice the bet, one card more, and you stand. Then each NPC player plays (B.WAIT apart),
-- and then the house shows its hidden card and draws, one card about every B.WAIT so you can follow.
-- The house plays to win (the user, 2026-12-11: "they can't stand on a 17 if the player has 19"): it draws until it
-- has at least 17 and at least the best hand still standing at the table (a blackjack aside, which it cannot
-- beat), or it busts. Level with that hand it stands: a push. Over 21 it busts and every hand still standing wins;
-- else the higher hand wins (even money), and equal hands are a push.
--
-- A pair splits (RB): two cards of one rank become two hands side by side, each with its own bet (the second bet
-- is put in then) and a second card dealt to each at once. You play the first, then the second: hit, stand, or
-- double on its two cards. Split Aces get one card each and stand. A 21 on a split hand is a 21, not a blackjack.
-- One split a hand. The house then draws to beat the better of the two.
-- The house rules, of Azeroth (the user asked for fun ones, 2026-12-11; the ones that only cost money are left
-- out: no insurance, no surrender):
--   Kodo's Charge: B.CHARGE cards without a bust win the hand at once, at even money, whatever the house holds.
--     For you and the NPC players, not the house: it draws until it beats you, which is edge enough.
--   The Lucky Coin: a blackjack of one faction (both cards) earns it, on top of its 3 to 2. In your pocket (kept
--     with your chips) it takes back the next card that busts you, and another comes from the shoe; that one may
--     bust you still. One coin at a time: a blackjack of one faction while you hold it pays 2 to 1 instead.
-- What they are worth (tests/blackjack_edge.py, this house's rule, the best play, 4 to 8 million hands): the table
-- with none of it -6.1% for the player; with the split -5.2%; with Kodo's Charge and the Lucky Coin too -3.0%
-- (a coin about every 94 hands). Give the house the Charge as well and the player loses 2.5 points of that.
-- At a party's table (BlackjackParty.lua) none of this plays yet: one hand each there, no Charge, no coin.
--
-- Achievements (B.FEATS; the user, 2026-12-11: "the first one would be for earning 2000 chips against the house"):
-- each earned once, said across the felt and in chat with a fanfare, and listed on the Field Guide's Games page.
-- One unlocks something: High Roller opens the high-stakes limit, bets up to B.HIGH.
-- Kept between sessions (ns.db.blackjack): your chips, the house's bank, who sits with you and their chips, how many
-- hands you played and won, the most chips you ever held, the matches you played and won, and the Lucky Coin.
--
-- Your debt to the house is your record, in place of hands won and lost (the user, 2026-12-11: "If they're that
-- good, they won't be in debt, right?"). Every stack you sit down with is the house's (m.lent: B.STACK a match,
-- less what you carried away from the last one); what you owe is those chips less the ones you hold and have on
-- the table, never under nothing. So it is what you are down against the house over all your matches: a match
-- won pays for a match lost. The table shows it beside your chips, the Field Guide's Games page on Blackjack's
-- line, and your MyPlace profile tells it to the players who see that (MyPlace.lua: P.HouseDebt works it out, so
-- it is right while this module is not loaded).
-- The way out without winning: your faction pays it off while you stay away from the table. For each whole day
-- since your last hand a thirtieth of the debt, so a month away (P.DEBT_DAYS) clears it; a player who plays every
-- day gets nothing paid. B.Relief writes down what was paid when you come back (the window says it once).
-- (The other way thought of, not built: the faction clears all of it once a week, a season. It would be a change
-- to P.HouseDebt alone: nothing else knows how the debt goes down.)
-- Your moves go through B.Send to B.OnMove, as a guest's would at a table, so the house plays them by the same
-- rules whatever sent them.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L
local K, T = ns.Cards, ns.Table

local B = { token = 0 }
ns.Blackjack = B

B.STACK = 1000          -- chips each player starts a match with
B.BANK = 1000           -- the house's bank: this much for each seat at the table (you, and each NPC player)
B.SEATS = { 0.5, 0.3, 0.2 }   -- the odds of none, one or two NPC players sitting down for a match
B.MIN, B.MOST, B.STEP = 10, 500, 10
B.HIGH = 1000           -- the most you may bet once High Roller is earned
B.BET = 50              -- the first bet offered
B.WAIT = 1.0            -- seconds between the house's cards, and between the NPC players' moves
B.DECKS = 4             -- decks in the shoe
B.CUT = 52              -- fewer cards than this left before a deal: a fresh shoe
B.CHARGE = 5            -- Kodo's Charge: this many cards without a bust win the hand (yours, an NPC player's)

-- This house's book (docs/card-game.md, worked out for its rule: it draws until it has 17 and at least your total):
-- for each total, against the house's up card 2, 3, ..., 10, Ace: H hit, S stand, D double (else hit), d double
-- (else stand). A hard total under 9 always hits; 17 and up (hard) or 19 and up (soft) always stands.
B.BOOK = {
    hard = { [9] = "HHDDDHHHHH", [10] = "DDDDDDDHHH", [11] = "DDDDDDDDDH", [12] = "HSSSSHHHHH",
             [13] = "SSSSSHHHHH", [14] = "SSSSSHHHHH", [15] = "SSSSSHHHHH", [16] = "SSSSSHHHSH" },
    soft = { [13] = "HHHHHHHHHH", [14] = "HHHHDHHHHH", [15] = "HHHDDHHHHH", [16] = "HHHDDHHHHH",
             [17] = "HDDDDHHHHH", [18] = "SddddSSHHH" },
}
-- The book of the table with Kodo's Charge and the split (yours alone): a card more is worth more there, the
-- more cards you hold. Its rows for two cards; the ones that differ with three; with four (a soft hand of four
-- always hits: the fifth cannot bust it); and a pair: P split (else as its total says).
B.BOOK.charge = {
    hard = { [9] = "HHHDDHHHHH", [10] = "DDDDDDDHHH", [11] = "DDDDDDDDDH", [12] = "HSSSSHHHHH",
             [13] = "SSSSSHHHHH", [14] = "SSSSSHHHHH", [15] = "SSSSSHHHHH", [16] = "SSSSSHHHSH" },
    soft = { [13] = "HHHHHHHHHH", [14] = "HHHHHHHHHH", [15] = "HHHHHHHHHH", [16] = "HHHHDHHHHH",
             [17] = "HHDDDHHHHH", [18] = "SddddSSHHH" },
    three = { hard = { [12] = "HHHHHHHHHH", [13] = "HSSSSHHHHH" },
              soft = { [18] = "HHHHHHHHHH", [19] = "SSSSSSSSHH" } },
    four = { hard = { [12] = "HHHHHHHHHH", [13] = "HHHHHHHHHH", [14] = "HHHHHHHHHH", [15] = "HHHHHHHHHH",
                      [16] = "HHSSSHHHHH", [17] = "SSSSSSSHHH" } },
    pair = { [2] = "---PP-----", [3] = "--PPP-----", [4] = "----P-----", [6] = "PPPPP-----", [7] = "PPPPPP----",
             [8] = "PPPPPPPP--", [9] = "PPPPP--P--", [11] = "PPPPPP----" },
}

local function R(a, b) return (B.random or T.random or math.random)(a, b) end

---------------------------------------------------------------------------
-- The count
---------------------------------------------------------------------------
function B.Value(card)
    local r = K.Rank(card)
    if r == 14 then return 11 end
    return math.min(r, 10)
end

-- A hand's total, and whether an Ace in it still counts 11 (a soft hand)
function B.Total(cards)
    local total, aces = 0, 0
    for _, c in ipairs(cards) do
        total = total + B.Value(c)
        if K.Rank(c) == 14 then aces = aces + 1 end
    end
    while total > 21 and aces > 0 do total, aces = total - 10, aces - 1 end
    return total, aces > 0
end

function B.Blackjack(cards) return #cards == 2 and B.Total(cards) == 21 end

---------------------------------------------------------------------------
-- The match (kept)
---------------------------------------------------------------------------
-- The NPC players who may sit down: the poker table's
local function Names()
    local Bot = ns.Poker and ns.Poker.Bot
    local me = UnitName and ns.Plain(UnitName("player"))
    local out = {}
    for _, name in ipairs(Bot and Bot.NAMES or { "Brannoc", "Tilda", "Grukk", "Sefa" }) do
        if name ~= me then out[#out + 1] = name end
    end
    return out
end

-- A new match: fresh stacks, who sits down, the house's bank
function B.NewMatch(keepChips)
    local m = B.lesson and B.lesson.m or ns.db.blackjack
    local before = tonumber(m.chips)
    m.chips = keepChips and before and before >= B.MIN and before or B.STACK
    -- (the house's chips: what it adds to yours for this match is owed; what you carried away over a stack pays)
    m.lent = (tonumber(m.lent) or ns.MyPlace.HOUSE_STACK) + (before and (m.chips - before) or 0)
    local roll, n, sum = R(1, 100) / 100, 0, 0
    for i, odds in ipairs(B.SEATS) do
        sum = sum + odds
        if roll <= sum then n = i - 1 break end
    end
    if B.lesson then n = 0 end                                -- (a lesson is you and the goblin)
    local names = Names()
    m.seats = {}
    for _ = 1, n do
        if #names == 0 then break end
        local name = table.remove(names, R(1, #names))
        m.seats[#m.seats + 1] = { name = name, chips = B.STACK, bold = R(0, 10) / 100, loose = R(0, 20) / 100 }
    end
    m.bank = B.BANK * (1 + #m.seats)
    m.over, m.winner = nil, nil
    B.hand = nil
    return m
end

function B.Mine()
    if B.party and B.party.m then return B.party.m end                -- (at a party's table: its match, BlackjackParty.lua)
    if B.lesson then return B.lesson.m end                            -- (in a lesson: its own, never kept)
    local db = ns.db
    if type(db.blackjack) ~= "table" then db.blackjack = {} end
    local m = db.blackjack
    m.hands, m.won = tonumber(m.hands) or 0, tonumber(m.won) or 0
    m.matches, m.matchesWon = tonumber(m.matches) or 0, tonumber(m.matchesWon) or 0
    if tonumber(m.bank) == nil or type(m.seats) ~= "table" then B.NewMatch(true) end   -- (the first, or from before matches)
    m.chips = tonumber(m.chips) or B.STACK
    m.most = tonumber(m.most) or m.chips
    m.lent = tonumber(m.lent) or ns.MyPlace.HOUSE_STACK      -- (the house's chips: every stack you sat down with)
    m.playedAt = tonumber(m.playedAt)
    if not (B.hand and B.hand.phase ~= "done") then m.staked = nil end   -- (chips on the table, while a hand is on)
    return m
end

local function Now() return time and time() or 0 end

-- What you owe the house now (MyPlace.lua: P.HouseDebt)
function B.Debt()
    if B.lesson then return 0 end                                      -- (a lesson owes nothing)
    return ns.MyPlace.HouseDebt(B.Mine(), Now())
end

-- Back at the table: what your faction paid off while you stayed away is written down. B.relief: how much, to
-- be said once (the window does, until the next deal)
function B.Relief()
    if B.lesson then return 0 end
    local m = B.Mine()
    if B.hand and B.hand.phase ~= "done" then return 0 end
    local paid = ns.MyPlace.HouseDebt(m, m.playedAt) - ns.MyPlace.HouseDebt(m, Now())
    if paid > 0 then
        m.lent = m.lent - paid
        m.playedAt = Now()
        B.relief = paid
    end
    return paid
end

-- Who paid: "Horde", "Alliance", or nil (neither)
function B.Faction()
    local f = UnitFactionGroup and ns.Plain((UnitFactionGroup("player")))
    return (f == "Horde" or f == "Alliance") and f or nil
end

function B.ReliefSaid()
    if not B.relief then return nil end
    local f = B.Faction()
    return (f == "Horde" and L["The Horde paid %d of your debt to the goblin."]
        or f == "Alliance" and L["The Alliance paid %d of your debt to the goblin."]
        or L["Your friends paid %d of your debt to the goblin."]):format(B.relief)
end

function B.Chips() return B.Mine().chips end
function B.Bank() return B.Mine().bank end
function B.Seats() return B.Mine().seats end
function B.Over() return B.Mine().over end

---------------------------------------------------------------------------
-- Achievements: { key, name, says, test(m, h) }, tried at the end of every hand
---------------------------------------------------------------------------
B.FEATS = {
    { key = "lucky", name = L["Lucky Hand"], says = L["Hold 2000 tokens at the table."],
      test = function(m) return m.chips >= 2000 end },
    { key = "broke", name = L["Emptied the Purse"], says = L["Win a match: empty the goblin's purse."],
      test = function(m) return m.over == "won" end },
    { key = "charlie", name = L["Five-Card Hand"], says = L["Win a hand holding five cards or more."],
      test = function(m, h)
          for _, x in ipairs(B.Hands(h)) do
              if #x.cards >= 5 and (x.paid or 0) > x.bet then return true end
          end
          return false
      end },
    { key = "counted", name = L["Tallied Right"], says = L["Win a toss-in of 200 or more while the tally per pack is +2 or better."],
      test = function(m, h) return h.bet >= 200 and (h.trueAt or 0) >= 2 and (h.paid or 0) > h.bet end },
    { key = "table", name = L["Last at the Table"], says = L["Win a match with NPC players sitting with you."],
      test = function(m, h) return m.over == "won" and (h.company or 0) > 0 end },
    { key = "high", name = L["High Roller"], says = L["Hold 3000 tokens at the table. Unlocks toss-ins up to 1000."],
      test = function(m) return m.chips >= 3000 end },
}

function B.Earned(key)
    local m = ns.db and ns.db.blackjack
    return type(m) == "table" and type(m.feats) == "table" and m.feats[key] ~= nil or false
end

-- What this hand earned: kept, and listed on the hand (h.feats) for the window to say
local function Earn(m, h)
    if type(m.feats) ~= "table" then m.feats = {} end
    for _, f in ipairs(B.FEATS) do
        if not m.feats[f.key] and f.test(m, h) then
            m.feats[f.key] = time and time() or 0
            h.feats = h.feats or {}
            h.feats[#h.feats + 1] = f
            ns.Say(L["Achievement: %s. %s"]:format(f.name, f.says))
        end
    end
end

-- The most you may bet: B.MOST, or B.HIGH with High Roller
function B.Most()
    if B.party and B.party.Active() then return B.MOST end            -- (a party's table: the table's limit)
    if B.lesson then return B.MOST end
    return B.Earned("high") and B.HIGH or B.MOST
end

-- The bet: kept within what you hold and the table's limits
function B.Bet()
    local most = math.min(B.Most(), B.Chips())
    local bet = math.floor((B.bet or B.BET) / B.STEP) * B.STEP
    return math.max(B.MIN, math.min(most, bet))
end

function B.SetBet(bet)
    B.bet = math.max(B.MIN, math.min(B.Most(), math.floor((bet or B.BET) / B.STEP) * B.STEP))
    return B.Bet()
end

---------------------------------------------------------------------------
-- A hand. B.hand = { phase, bet, you = { cards }, house = { cards }, deck, at, doubled, result, paid,
--   hands = { { cards, bet, doubled, split, aces, done, charged, result, paid } }, turn,
--   seats = { { name, bet, cards, result, paid, done, charged } } }
-- phase: "play" (your turn), "seats" (the NPC players play), "house" (the house draws), "done"
-- hands: yours, one, or two after a split; turn: the one you are playing; you: its cards. bet and paid: of both
-- together; result: of the one, or "split". coin: { card, hand, at } once the Lucky Coin took a card back;
-- coinWon: this hand earned the coin. (A party's table makes a hand without hands: one each there.)
---------------------------------------------------------------------------
B.hand = nil

-- Your hands in a hand: one, or two after a split
function B.Hands(h)
    if not h then return {} end
    return h.hands or { { cards = h.you, bet = h.bet, result = h.result, paid = h.paid } }
end

-- Both cards of one faction
function B.OneFaction(cards)
    return #cards == 2 and K.Suit(cards[1]) == K.Suit(cards[2])
end

-- The Lucky Coin in your pocket
function B.Coin()
    if B.party and B.party.Active() then return false end
    return B.Mine().coin == true
end

local function Changed()
    if B.Refresh then B.Refresh() end
end

---------------------------------------------------------------------------
-- The shoe, and the count
---------------------------------------------------------------------------
-- A fresh shoe: B.DECKS decks, shuffled together
function B.NewShoe()
    local cards = {}
    for d = 1, B.DECKS do
        for _, c in ipairs(K.Deck(T.NewSeed() .. "," .. d)) do cards[#cards + 1] = c end
    end
    for i = #cards, 2, -1 do
        local j = R(1, i)
        cards[i], cards[j] = cards[j], cards[i]
    end
    B.shoe = { cards = cards, at = 0 }
    return B.shoe
end

function B.Left()
    if B.party and B.party.Active() then return B.party.Left() end
    return B.shoe and (#B.shoe.cards - B.shoe.at) or B.DECKS * 52
end

-- Hi-Lo: what one card dealt adds to the count
function B.HiLo(card)
    local r = K.Rank(card)
    if r <= 6 then return 1 end
    if r <= 9 then return 0 end
    return -1
end

-- The running count: every card dealt from this shoe that you have seen (the house's hidden card once shown)
function B.Count()
    if B.party and B.party.Active() then return B.party.Count() end
    local shoe = B.shoe
    if not shoe then return 0 end
    local h = B.hand
    local hole = h and not h.shown and h.hole or nil
    local n = 0
    for i = 1, shoe.at do
        if i ~= hole then n = n + B.HiLo(shoe.cards[i]) end
    end
    return n
end

-- The true count: the running count for each deck left, to the half
function B.TrueCount()
    local decks = math.max(0.5, B.Left() / 52)
    return math.floor(B.Count() / decks * 2 + 0.5) / 2
end

-- What the book says for your hand now: "h", "s" or "d", or nil
function B.Book()
    local h = B.hand
    if not (h and h.phase == "play") then return nil end
    local total, soft = B.Total(h.you)
    local up = math.min(B.Value(h.house[1]), 11)
    local book, n = h.hands and B.BOOK.charge or B.BOOK, #h.you        -- (a party's table: the plain book)
    local more = book.four and n >= 4 and book.four or (book.three and n == 3 and book.three) or nil
    local kind = soft and "soft" or "hard"
    local row
    if book.pair and B.CanSplit() then
        row = book.pair[B.Value(h.you[1])]
        if row and row:sub(up - 1, up - 1) == "P" then return "p" end
    end
    row = more and more[kind] and more[kind][total]
    if not row then
        if soft then
            if more == book.four and more and total <= 20 then return "h" end   -- (the fifth card cannot bust it)
            if total >= 19 then return "s" end
        else
            if total >= 17 then return "s" end
            if total <= 8 then return "h" end
        end
        row = book[kind][total]
    end
    if not row then return "h" end
    local pick = row:sub(up - 1, up - 1)
    if pick == "D" then return B.CanDouble() and "d" or "h" end
    if pick == "d" then return B.CanDouble() and "d" or "s" end
    return pick == "S" and "s" or "h"
end

-- A lesson: the coach's words, on a match that is not kept. The real table is put aside as it is (its hand
-- over or not yet dealt, its shoe, its bet) and comes back as it was.
function B.InLesson() return B.lesson ~= nil end

function B.StartLesson()
    if B.lesson or (B.party and B.party.Active()) then return false end
    local h = B.hand
    if h and h.phase ~= "done" then return false end
    B.lesson = { m = { hands = 0, won = 0, matches = 0, matchesWon = 0, feats = {} },
                 kept = { hand = B.hand, shoe = B.shoe, shuffled = B.shuffled, bet = B.bet, relief = B.relief } }
    B.hand, B.shoe, B.shuffled, B.bet, B.relief = nil, nil, false, nil, nil
    B.NewMatch(false)
    B.lesson.m.most = B.lesson.m.chips
    B.token = B.token + 1
    Changed()
    return true
end

function B.EndLesson()
    local l = B.lesson
    if not l then return false end
    B.lesson = nil
    B.hand, B.shoe, B.shuffled, B.bet, B.relief = l.kept.hand, l.kept.shoe, l.kept.shuffled, l.kept.bet, l.kept.relief
    B.token = B.token + 1                                     -- (nothing of the lesson's goes on)
    Changed()
    return true
end

local function Draw(h)
    local shoe = B.shoe
    shoe.at = shoe.at + 1
    return shoe.cards[shoe.at]
end

-- How one hand ends against the house's: "blackjack", "win", "push", "lose", "bust", "houseBust", "houseBlackjack",
-- "charge" (Kodo's Charge: x.charged). x: the hand, when it has more to say than its cards (x.split: its 21 on
-- two cards is no blackjack)
local function Result(cards, house, x)
    local houseBJ = B.Blackjack(house)
    local natural = B.Blackjack(cards) and not (x and x.split)
    if houseBJ then return natural and "push" or "houseBlackjack" end
    if natural then return "blackjack" end
    if x and x.charged then return "charge" end
    local you, theirs = B.Total(cards), B.Total(house)
    if you > 21 then return "bust" end
    if theirs > 21 then return "houseBust" end
    if you > theirs then return "win" end
    if you == theirs then return "push" end
    return "lose"
end
B.Result = Result

local function Back(result, bet)
    if result == "blackjack" then return math.floor(bet + bet * 3 / 2) end
    if result == "lucky" then return 3 * bet end              -- (a blackjack of one faction, the coin held: 2 to 1)
    if result == "win" or result == "houseBust" or result == "charge" then return 2 * bet end
    if result == "push" then return bet end
    return 0
end
B.Back = Back

-- The hand is over: every hand against the house's. What a hand loses goes into the bank first; then the winners
-- are paid from it, you first, as far as it goes. Then who is out, and whether the match is over.
local function Settle(h)
    local m = B.Mine()
    local hands = {}
    for _, x in ipairs(h.hands) do hands[#hands + 1] = { who = x, mine = true, cards = x.cards, bet = x.bet } end
    local yours = #hands
    for _, s in ipairs(h.seats) do hands[#hands + 1] = { who = s, cards = s.cards, bet = s.bet } end
    for _, x in ipairs(hands) do
        x.result = Result(x.cards, h.house, x.who)
        if x.mine and x.result == "blackjack" and B.OneFaction(x.cards) then   -- the Lucky Coin: earned, or 2 to 1
            if m.coin then x.result = "lucky" else m.coin, h.coinWon = true, true end
        end
        x.back = Back(x.result, x.bet)
        if x.back == 0 then m.bank = m.bank + x.bet end
    end
    for _, x in ipairs(hands) do
        if x.back > 0 then
            local owed = x.back - x.bet                       -- (the bet comes back off the table; the rest is the bank's)
            local paid = math.min(owed, m.bank)
            m.bank = m.bank - paid
            x.back = x.bet + paid
            x.short = paid < owed
        end
    end
    local back, short = 0, nil
    for i = 1, yours do
        local x = hands[i]
        x.who.result, x.who.paid = x.result, x.back
        back, short = back + x.back, short or x.short
    end
    m.chips = m.chips + back
    m.hands = m.hands + 1
    if back > h.bet then m.won = m.won + 1 end
    m.most = math.max(m.most, m.chips)
    m.staked, m.playedAt = nil, Now()
    h.result, h.paid, h.short = yours > 1 and "split" or hands[1].result, back, short
    for i = yours + 1, #hands do
        local s, x = hands[i].who, hands[i]
        s.result, s.paid = x.result, x.back
        for _, seat in ipairs(m.seats) do
            if seat.name == s.name then seat.chips = seat.chips + x.back end
        end
    end
    -- who is out, and the match's end
    for i = #m.seats, 1, -1 do
        if m.seats[i].chips < B.MIN then
            h.left = h.left or {}
            table.insert(h.left, 1, m.seats[i].name)
            table.remove(m.seats, i)
        end
    end
    if m.bank < B.MIN then
        local best, winner = m.chips, nil
        for _, seat in ipairs(m.seats) do
            if seat.chips > best then best, winner = seat.chips, seat.name end
        end
        m.over, m.winner = winner and "richer" or "won", winner
    elseif m.chips < B.MIN then
        m.over = "lost"
    end
    if m.over then
        m.matches = m.matches + 1
        if m.over == "won" then m.matchesWon = m.matchesWon + 1 end
        h.over = m.over
    end
    if not B.lesson then Earn(m, h) end                       -- (a lesson earns nothing)
    h.phase, h.shown = "done", true
    B.token = B.token + 1
    Changed()
end

-- The best hand still standing at the table, that the house must beat (a blackjack aside: it cannot), or nil
function B.ToBeat(h)
    local best
    local function Look(cards, x)
        if x.charged or (B.Blackjack(cards) and not x.split) then return end   -- (won already; cannot be beaten)
        local t = B.Total(cards)
        if t <= 21 and (not best or t > best) then best = t end
    end
    for _, x in ipairs(B.Hands(h)) do Look(x.cards, x) end
    for _, s in ipairs(h.seats) do Look(s.cards, s) end
    return best
end

-- The house plays to win: it draws while it has under 17, or less than the best hand standing
function B.HouseDraws(h)
    local total = B.Total(h.house)
    if total > 21 then return false end
    local best = B.ToBeat(h)
    if not best then return false end                         -- (nothing left standing to beat)
    return total < 17 or total < best
end

local function HouseStep(h, token)
    if B.hand ~= h or B.token ~= token or h.phase ~= "house" then return end
    if B.HouseDraws(h) then
        h.house[#h.house + 1] = Draw(h)
        Changed()
        C_Timer.After(B.WAIT, function() HouseStep(h, token) end)
        return
    end
    Settle(h)
end

local function HouseTurn(h)
    if not B.ToBeat(h) then return Settle(h) end              -- (nothing standing: it shows its card, done)
    h.phase, h.shown = "house", true
    B.token = B.token + 1
    local token = B.token
    Changed()
    C_Timer.After(B.WAIT, function() HouseStep(h, token) end)
end

---------------------------------------------------------------------------
-- The NPC players: plain, like the poker table's. A hard 11 or under always takes a card; against the house's
-- 7 or better (it likely makes 17) one draws to 17; against its 2 to 6 it stands on 12 or more, unless it is
-- loose (seat.loose) and the total is 12. A soft hand draws to 18. Five cards: Kodo's Charge, theirs too.
---------------------------------------------------------------------------
function B.SeatDraws(seat, cards, up)
    local total, soft = B.Total(cards)
    if total >= 21 or #cards >= B.CHARGE then return false end
    if soft then return total < 18 end
    if total <= 11 then return true end
    local upValue = B.Value(up)
    if upValue >= 7 then return total < 17 end
    return total == 12 and R(1, 100) <= math.floor((seat.loose or 0) * 100)
end

function B.SeatBet(seat)
    local share = 0.05 + (seat.bold or 0)
    local bet = math.floor(seat.chips * share / B.STEP + 0.5) * B.STEP
    return math.max(B.MIN, math.min(B.MOST, seat.chips, bet))
end

local function SeatsStep(h, token)
    if B.hand ~= h or B.token ~= token or h.phase ~= "seats" then return end
    local up = h.house[1]
    for _, s in ipairs(h.seats) do
        if not s.done then
            if B.SeatDraws(s, s.cards, up) then
                s.cards[#s.cards + 1] = Draw(h)
            else
                s.done = true
            end
            if B.Total(s.cards) > 21 then s.done = true
            elseif #s.cards >= B.CHARGE then s.done, s.charged = true, true end
            Changed()
            C_Timer.After(B.WAIT, function() SeatsStep(h, token) end)
            return
        end
    end
    HouseTurn(h)
end

-- Your hand is played: the NPC players, then the house
local function YoursDone(h)
    for _, s in ipairs(h.seats) do
        if not s.done then
            h.phase = "seats"
            B.token = B.token + 1
            local token = B.token
            Changed()
            C_Timer.After(B.WAIT, function() SeatsStep(h, token) end)
            return
        end
    end
    HouseTurn(h)
end

-- The hand you are playing is played out, or there is none yet to play: the next of yours (the other one of a
-- split), or the NPC players and the house
local function Next(h)
    for i, x in ipairs(h.hands) do
        if not x.done then
            h.turn, h.you = i, x.cards
            return Changed()
        end
    end
    YoursDone(h)
end

-- One more card for a hand of yours. Over 21 with the Lucky Coin in your pocket: the coin is spent, the card goes
-- back (h.coin: which, for the window) and another comes
local function Card(h, x)
    local m = B.Mine()
    x.cards[#x.cards + 1] = Draw(h)
    if B.Total(x.cards) > 21 and m.coin then
        m.coin = nil
        h.coin = { card = x.cards[#x.cards], hand = h.turn, at = #x.cards }
        x.cards[#x.cards] = Draw(h)
    end
end

-- Whether a hand of yours is played out by its last card: over 21, five cards (Kodo's Charge), or 21
local function Ended(x)
    local total = B.Total(x.cards)
    if total > 21 then return true end
    if #x.cards >= B.CHARGE then
        x.charged = true
        return true
    end
    return total == 21
end

-- Deal a hand: the bets go in, two cards each (round the table, the house last)
function B.Deal()
    if B.party and B.party.Active() then return false end
    local h = B.hand
    if h and h.phase ~= "done" then return false end
    local m = B.Mine()
    if m.over or m.chips < B.MIN then return false end
    B.Relief()
    B.relief = nil
    local bet = B.Bet()
    m.chips, m.staked = m.chips - bet, bet
    B.token = B.token + 1
    if not B.shoe or B.Left() < B.CUT then B.NewShoe(); B.shuffled = true else B.shuffled = false end
    h = { phase = "play", bet = bet, you = {}, house = {}, seats = {}, trueAt = B.TrueCount(), company = #m.seats,
          turn = 1 }
    h.hands = { { cards = h.you, bet = bet } }
    for _, seat in ipairs(m.seats) do
        local b = B.SeatBet(seat)
        seat.chips = seat.chips - b
        h.seats[#h.seats + 1] = { name = seat.name, bet = b, cards = {} }
    end
    B.hand = h
    for round = 1, 2 do
        h.you[round] = Draw(h)
        for _, s in ipairs(h.seats) do s.cards[round] = Draw(h) end
        h.house[round] = Draw(h)
    end
    h.hole = B.shoe.at                                                     -- (its hidden card: not counted yet)
    for _, s in ipairs(h.seats) do
        if B.Blackjack(s.cards) then s.done = true end
    end
    if B.Blackjack(h.house) then return Settle(h) or true end              -- (the house looks: it shows at once)
    if B.Blackjack(h.you) then h.hands[1].done = true end                  -- (yours stands: paid at the end)
    Next(h)
    return true
end

-- A new match, once one is over
function B.Again()
    local m = B.Mine()
    if not m.over or (B.hand and B.hand.phase ~= "done") then return false end
    B.Relief()
    B.NewMatch(false)
    m.most = math.max(m.most, m.chips)
    Changed()
    return true
end

function B.CanDouble()
    if B.party and B.party.Active() then return B.party.CanDouble() end
    local h = B.hand
    local x = h and h.hands and h.hands[h.turn]
    return x ~= nil and h.phase == "play" and #x.cards == 2 and B.Chips() >= x.bet
end

-- A pair, not split yet this hand, and the chips for a second bet
function B.CanSplit()
    if B.party and B.party.Active() then return false end
    local h = B.hand
    if not (h and h.phase == "play" and h.hands and #h.hands == 1) then return false end
    local c = h.hands[1].cards
    return #c == 2 and K.Rank(c[1]) == K.Rank(c[2]) and B.Chips() >= h.hands[1].bet
end

-- A move: "h" hit, "s" stand, "d" double, "p" split. true if the house took it
function B.OnMove(payload)
    local h = B.hand
    if not (h and h.phase == "play" and h.hands) then return false end
    local m, x = B.Mine(), h.hands[h.turn]
    if payload == "h" then
        Card(h, x)
        if Ended(x) then x.done = true; Next(h)                            -- (over, 21 or five cards: no more to ask)
        else Changed() end
    elseif payload == "s" then
        x.done = true
        Next(h)
    elseif payload == "d" and B.CanDouble() then
        m.chips, h.bet = m.chips - x.bet, h.bet + x.bet
        m.staked = h.bet
        x.bet, x.doubled, h.doubled = 2 * x.bet, true, true
        Card(h, x)
        x.done = true
        Next(h)
    elseif payload == "p" and B.CanSplit() then
        local aces = K.Rank(x.cards[1]) == 14
        local y = { cards = { table.remove(x.cards) }, bet = x.bet, split = true, aces = aces }
        x.split, x.aces = true, aces
        m.chips, h.bet = m.chips - y.bet, h.bet + y.bet
        m.staked = h.bet
        h.hands[2] = y
        x.cards[2], y.cards[2] = Draw(h), Draw(h)                          -- (a second card to each, at once)
        for _, hand in ipairs(h.hands) do
            if aces or B.Total(hand.cards) == 21 then hand.done = true end -- (split Aces: one card each)
        end
        Next(h)
    else
        return false
    end
    return true
end

-- A move of yours, to the house
function B.Send(payload) return B.OnMove(payload) end

---------------------------------------------------------------------------
-- What A, X, Y and RB do now: { a = { text, fn }, x = ..., y = ..., r = ... }; and whether the d-pad sets the bet
---------------------------------------------------------------------------
function B.Betting()
    if B.party and B.party.Active() then return B.party.Betting() end
    local h = B.hand
    return (not h or h.phase == "done") and not B.Over() and B.Chips() >= B.MIN
end

function B.Choices()
    if B.party and B.party.Active() then return B.party.Choices() end
    local out = {}
    local h = B.hand
    if h and h.phase == "play" then
        out.a = { L["Hit"], function() return B.Send("h") end }
        out.x = { L["Stand"], function() return B.Send("s") end }
        local bet = h.hands[h.turn].bet
        if B.CanDouble() then
            out.y = { L["Double: %d more"]:format(bet), function() return B.Send("d") end }
        end
        if B.CanSplit() then
            out.r = { L["Split: %d more"]:format(bet), function() return B.Send("p") end }
        end
    elseif h and h.phase ~= "done" then
        return out
    elseif B.Over() then
        out.a = { L["A new match"], function() return B.Again() end }
    else
        out.a = { L["Deal: toss-in %d"]:format(B.Bet()), function() return B.Deal() end }
    end
    if not (h and h.phase ~= "done") then
        if B.lesson then
            out.y = { L["Leave the lesson"], function() return B.EndLesson() end }
        else
            out.y = { L["Take a lesson"], function() return B.StartLesson() end }
            out.x = B.party and B.party.Offer()                         -- (your party: a table to open, or to sit at)
        end
    end
    return out
end

-- Your hand's end, in words
function B.Said(h)
    local r = h and h.result
    if not r then return "" end
    local net = (h.paid or 0) - h.bet
    local line
    if r == "split" then                                       -- (two hands: what both come to)
        if net > 0 then
            line = (B.Total(h.house) > 21 and L["The goblin busts. You win %d."] or L["You win %d."]):format(net)
        elseif net < 0 then line = L["You lose %d."]:format(-net)
        else line = L["Even: you get your toss-ins back."] end
    elseif r == "blackjack" then
        line = (h.coinWon and L["A natural of one faction! You win %d and the Lucky Coin."] or L["A natural! You win %d."]):format(net)
    elseif r == "lucky" then line = L["A natural of one faction pays 2 to 1! You win %d."]:format(net)
    elseif r == "charge" then line = L["Kodo's Charge! Five cards: you win %d."]:format(net)
    elseif r == "win" then line = L["You win %d."]:format(net)
    elseif r == "houseBust" then line = L["The goblin busts. You win %d."]:format(net)
    elseif r == "push" then line = L["A tie: you get your toss-in back."]
    elseif r == "bust" then line = L["Over 21: you lose %d."]:format(h.bet)
    elseif r == "houseBlackjack" then line = L["The goblin has a natural. You lose %d."]:format(h.bet)
    else line = L["The goblin wins. You lose %d."]:format(h.bet) end
    if h.short then line = line .. " " .. L["The goblin could not pay it all."] end
    if h.coin then line = L["The Lucky Coin took a card back."] .. " " .. line end
    return line
end

-- One of your two hands after a split, in a word or two: its total, and how it went once that is known
function B.HandSaid(x)
    local total = B.Total(x.cards)
    if x.result == "charge" then return L["Kodo's Charge"] end
    if x.result then return ("%d: %s"):format(total, B.SeatSaid(x)) end
    if x.charged then return L["Kodo's Charge"] end
    return L["You: %d"]:format(total)
end

-- The house rules, for whoever sits down
function B.Rules()
    return L["Kodo's Charge: five cards without a bust win the hand. The Lucky Coin: earn it with a natural of one faction; it takes back your next bust."]
end

-- The match's end, in words (or nil while it goes on)
function B.MatchSaid()
    local m = B.Mine()
    if m.over == "won" then return L["You emptied the goblin's purse! The match is yours."] end
    if m.over == "richer" then return L["The goblin's purse is empty, but %s holds more tokens than you: the match is theirs."]:format(m.winner or "?") end
    if m.over == "lost" then return L["You are out of tokens: the goblin wins the match."] end
    return nil
end

-- The coach's words: the count and what it means (between hands), what the book says (on your turn); nil
-- outside a lesson: a real match is never told how to play
local BOOK_SAID = { h = L["hit"], s = L["stand"], d = L["double"], p = L["split"] }
function B.CoachSaid()
    if not B.lesson then return nil end
    local h = B.hand
    local lines = {}
    if B.shuffled and h and h.phase ~= "done" then lines[#lines + 1] = L["A fresh sack: the tally starts again at 0."] end
    local tc = B.TrueCount()
    lines[#lines + 1] = L["The tally: %+d, per pack %+.1f, %d cards left."]:format(B.Count(), tc, B.Left())
    if h and h.phase == "play" then
        local book = B.Book()
        if book then lines[#lines + 1] = L["The old hands say: %s."]:format(BOOK_SAID[book]) end
    elseif not h or h.phase == "done" then
        if tc >= 2 then
            lines[#lines + 1] = L["Tens and Aces are left over: naturals and good doubles come more often. A time to toss in more."]
        elseif tc <= -1 then
            lines[#lines + 1] = L["Small cards are left over: the goblin busts less. A time to toss in small."]
        else
            lines[#lines + 1] = L["About even: an ordinary toss-in."]
        end
    end
    return table.concat(lines, "\n")
end

-- An NPC player's hand, in a word
local SEAT_SAID = { blackjack = L["Natural!"], lucky = L["Natural!"], win = L["Wins"], houseBust = L["Wins"],
                    charge = L["Wins"], push = L["Tie"],
                    lose = L["Loses"], bust = L["Bust"], houseBlackjack = L["Loses"] }
function B.SeatSaid(s)
    if s.result then return SEAT_SAID[s.result] or SEAT_SAID.lose end
    local total = B.Total(s.cards)
    if total > 21 then return L["Bust"] end
    return tostring(total)
end

function B.Describe()
    if B.lesson then return "blackjack: in a lesson (nothing kept)" end
    local m = type(ns.db and ns.db.blackjack) == "table" and B.Mine()
        or { chips = B.STACK, most = B.STACK, hands = 0, won = 0, bank = 0, seats = {}, matches = 0, matchesWon = 0 }
    local h = B.hand
    local seats = {}
    for _, s in ipairs(m.seats or {}) do seats[#seats + 1] = ("%s %d"):format(s.name, s.chips) end
    return ("blackjack: %d chips (most %d), hands %d, won %d, debt " .. ns.MyPlace.HouseDebt(m) .. "; the house's bank %d, seats: %s; matches %d, won %d%s; shoe %d left, count %d; %s"):format(
        m.chips, m.most, m.hands, m.won, m.bank or 0, #seats > 0 and table.concat(seats, ", ") or "none",
        m.matches or 0, m.matchesWon or 0, (m.over and (", over: " .. m.over) or "") .. (m.coin and ", the Lucky Coin" or ""),
        B.Left(), B.Count(),
        h and ("hand %s, bet %d, you %d%s, house %d%s"):format(h.phase, h.bet, B.Total(h.you),
            h.hands and h.hands[2] and (" (hand %d of 2)"):format(h.turn) or "", B.Total(h.house),
            h.result and (", " .. h.result) or "") or "no hand")
end

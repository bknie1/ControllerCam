-- ControllerCam HUD: the card duel's cards (ns.Duel: D.CARDS), and the cards you earn in the world (your collection).
-- Three kinds of card:
--   * the starter cards every deck holds (Strike, Guard) and two of your class's: never lost, never traded;
--   * creature cards, in nine themed sets of three, earned by defeating those creatures: beasts (the pack),
--     dragonkin, demons, elementals, giants, the undead (the Scourge), humanoids (bandits), murlocs, and mechanical
--     foes (goblin works). Each set's first card at D.COMMON defeats, its second at D.UNCOMMON, its third (the rare)
--     for an elite, a rare or a boss of the set, or D.RARE defeats. An elite counts for more than one (as the Field
--     Guide counts it). The defeats are the ones the Field Guide's bestiary counted for this character (its
--     journal): with the Field Guide switched off nothing new is counted, and no card is earned.
--   * cards you earned stay yours, whatever the journal forgets later (ns.db.cardCollection, per character). You
--     bring up to D.BRING of them to each match's draft; they go home with you after it.
-- Some cards are silly on purpose: dice that decide the damage, a pickpocket that plays a random card of the other
-- player's deck for you. Tribes play off each other: a Murloc does more for each other Murloc played before it in
-- the same turn, and the Murloc Warleader makes every Murloc hit harder.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)
local L = ns.L

local D = { checked = 0, caught = 0, said = {}, pick = 1 }
ns.Duel = D

D.BRING = 5             -- cards each player brings to the draft at most
D.COMMON, D.UNCOMMON, D.RARE = 5, 25, 100   -- defeats (by what each counts for) that earn a set's cards

local ICONS = [[Interface\Icons\]]
-- The cards. cost; attack, block; tribe. banner (stays in play) with sharpen (+attack on each attack card), harden
-- (+block on each block card), heal (mends your Stronghold at the start of your turns), each (attacks then), ward
-- (block then), keep (your block no longer falls away) or kinSharpen (+attack on each card of its tribe). exhaust
-- (once a match). finish (Execute). pierce (through that much block); burn (through all of it); shatter (their
-- block gone first). opener (only as your turn's first card). chill (their next attack does that much less). hurt
-- and energy (Life Tap). both (the next card gives its attack as block and its block as attack too). pack (more
-- after another attack card this turn); kin (more for each card of its tribe played before it this turn). venom
-- (their Stronghold loses that much at the start of each of their next `turns` turns). daze (they start their next
-- turn with that much less energy); surge (you start yours with that much more). hold (your block stays through
-- your next turn's start). draw (cards drawn), kinDraw (more after a card of its tribe this turn). raise (the last
-- card of your discards back into your hand). leech (your Stronghold mends what it dealt). roll (that many dice of
-- six, added to its attack). steal (a random card of the other player's deck, played for you, free).
-- Attacks are swings: they land at the end of the other player's turn, after they have had their turn to meet
-- them. magic (a spell: a counter stops it, a dodge does not); holy (a spell; Sanctity Aura and the like add to it).
-- The Paladin's: seal (one Seal in play at a time; judged: what a Judgement makes it do), aura (one Aura at a time),
-- judge (Judgement; bare: its attack with no Seal), cheap (+attack on attack cards of cost 0-1), lightMend (your
-- hits mend you), firstDraw (your first attack each turn draws), chillOn (your attacks weaken their next one), echo
-- (your 2+ cost attacks swing again), thorns (an attacker loses that much per hit), steady (you cannot be dazed or
-- chilled), holyUp, dull (attacks on you do less), mana (+energy each turn), dodge / counter / evade (the next melee
-- / spell / any swings miss), immune (every swing misses this turn), saves (your Stronghold stays at 1, once), spikes
-- (thorns this turn), mend, free (your weakened attack mended), cleanse (your poison ended), fury (your next attack
-- does more), reckon (attack for each hit you took last time), bane / baneUp (more against that class), redeem (the
-- last once-a-match card back in hand).
-- Class cards take the game's own spell name and icon (spell); the name after it is for a client without it.
D.CARDS = {
    strike       = { cost = 1, attack = 5, icon = ICONS .. "INV_Sword_04" },
    guard        = { cost = 1, block = 4, icon = ICONS .. "INV_Shield_06" },
    -- the classes'
    shieldwall   = { cost = 2, hold = true, block = 12, spell = 871, name = "Shield Wall", icon = ICONS .. "Ability_Warrior_ShieldWall" },
    execute      = { cost = 1, attack = 6, finish = 12, spell = 5308, name = "Execute", icon = ICONS .. "INV_Sword_48" },
    aimedshot    = { cost = 2, attack = 12, pierce = 3, spell = 19434, name = "Aimed Shot", icon = ICONS .. "INV_Spear_07" },
    pet          = { cost = 2, banner = true, pet = true, each = 4, spell = 883, name = "Call Pet",
                     icon = ICONS .. "Ability_Hunter_BeastCall" },
    backstab     = { cost = 0, attack = 4, opener = true, cp = 1, spell = 53, name = "Backstab", icon = ICONS .. "Ability_BackStab" },
    -- the Rogue's Stealth and the cards that need it (the start of the Rogue's forty)
    stealth      = { cost = 0, stealth = true, spell = 1784, name = "Stealth", icon = ICONS .. "Ability_Stealth" },
    ambush       = { cost = 2, attack = 10, needsStealth = true, cp = 2, spell = 8676, name = "Ambush",
                     icon = ICONS .. "Ability_Rogue_Ambush" },
    cheapshot    = { cost = 0, attack = 1, daze = 1, needsStealth = true, cp = 2, spell = 1833, name = "Cheap Shot",
                     icon = ICONS .. "Ability_CheapShot" },
    vanish       = { cost = 2, stealth = true, evade = 1, exhaust = true, spell = 1856, name = "Vanish",
                     icon = ICONS .. "Ability_Vanish" },
    evasion      = { cost = 1, block = 6, spell = 5277, name = "Evasion", icon = ICONS .. "Spell_Shadow_ShadowWard" },
    shield       = { cost = 1, block = 7, exhaust = true, spell = 17, name = "Power Word: Shield",
                     icon = ICONS .. "Spell_Holy_PowerWordShield" },
    renew        = { cost = 1, banner = true, lasts = 3, heal = 3, spell = 139, name = "Renew", icon = ICONS .. "Spell_Holy_Renew" },
    bolt         = { cost = 1, attack = 6, magic = true, element = "air", elementUp = 1, spell = 403, name = "Lightning Bolt", icon = ICONS .. "Spell_Nature_Lightning" },
    stoneskin    = { cost = 1, banner = true, lasts = 5, totem = "earth", harden = 3, spell = 8071, name = "Stoneskin Totem",
                     icon = ICONS .. "Spell_Nature_StoneSkinTotem" },
    fireball     = { cost = 2, attack = 12, magic = true, school = "fire", spell = 133, name = "Fireball", icon = ICONS .. "Spell_Fire_FlameBolt" },
    frostnova    = { cost = 1, block = 4, chill = 3, school = "frost", spell = 122, name = "Frost Nova", icon = ICONS .. "Spell_Frost_FrostNova" },
    lifetap      = { cost = 0, draw = 1, hurt = 2, energy = 1, spell = 1454, name = "Life Tap",
                     icon = ICONS .. "Spell_Shadow_BurningSpirit" },
    shadowbolt   = { cost = 2, attack = 12, magic = true, spell = 686, name = "Shadow Bolt", icon = ICONS .. "Spell_Shadow_ShadowBolt" },
    bearform     = { cost = 1, banner = true, aura = true, form = true, harden = 1, attackBlock = 1, spell = 5487, name = "Bear Form", icon = ICONS .. "Ability_Racial_BearForm" },
    rejuv        = { cost = 2, banner = true, lasts = 3, heal = 3, spell = 774, name = "Rejuvenation",
                     icon = ICONS .. "Spell_Nature_Rejuvenation" },
    -- the Druid's forty (Bear Form and Rejuvenation above): forms, and cards stronger in them
    innervate        = { cost = 0, surge = 2, exhaust = true, spell = 29166, name = "Innervate", icon = ICONS .. "Spell_Nature_Lightning" },
    tigersfury       = { cost = 0, mark = 3, spell = 5217, name = "Tiger's Fury", icon = ICONS .. "Ability_Mount_JungleTiger" },
    prowl            = { cost = 0, stealth = true, spell = 5215, name = "Prowl", icon = ICONS .. "Ability_Ambush" },
    dash             = { cost = 0, draw = 1, spell = 1850, name = "Dash", icon = ICONS .. "Ability_Druid_Dash" },
    growl            = { cost = 0, chill = 2, spell = 6795, name = "Growl", icon = ICONS .. "Ability_Physical_Taunt" },
    wrath            = { cost = 1, attack = 5, magic = true, spell = 5176, name = "Wrath", icon = ICONS .. "Spell_Nature_AbolishMagic" },
    moonfire         = { cost = 1, attack = 3, magic = true, sting = 1, stingTurns = 2, spell = 8921, name = "Moonfire", icon = ICONS .. "Spell_Nature_StarFall" },
    claw             = { cost = 1, attack = 4, formUp = { form = "catform", attack = 2 }, spell = 1082, name = "Claw", icon = ICONS .. "Ability_Druid_Rake" },
    rake             = { cost = 1, attack = 2, sting = 2, stingTurns = 3, formUp = { form = "catform", attack = 1 }, spell = 1822, name = "Rake", icon = ICONS .. "Ability_Druid_Disembowel" },
    maul             = { cost = 1, attack = 4, formUp = { form = "bearform", attack = 3 }, spell = 6807, name = "Maul", icon = ICONS .. "Ability_Druid_Maul" },
    bash             = { cost = 1, attack = 2, daze = 1, spell = 5211, name = "Bash", icon = ICONS .. "Ability_Druid_Bash" },
    demoroar         = { cost = 1, block = 2, chill = 3, spell = 99, name = "Demoralizing Roar", icon = ICONS .. "Ability_Druid_DemoralizingRoar" },
    barkskin         = { cost = 1, dullTurn = 3, spell = 22812, name = "Barkskin", icon = ICONS .. "Spell_Nature_StoneClawTotem" },
    thorns           = { cost = 1, banner = true, thorns = 2, spell = 467, name = "Thorns", icon = ICONS .. "Spell_Nature_Thorns" },
    catform          = { cost = 1, banner = true, aura = true, form = true, cheap = 1, spell = 768, name = "Cat Form", icon = ICONS .. "Ability_Druid_CatForm" },
    regrowth         = { cost = 1, mend = 4, spell = 8936, name = "Regrowth", icon = ICONS .. "Spell_Nature_ResistNature" },
    feralcharge      = { cost = 1, attack = 3, daze = 1, opener = true, spell = 16979, name = "Feral Charge", icon = ICONS .. "Ability_Hunter_Pet_Bear" },
    insectswarm      = { cost = 2, venom = 2, turns = 3, chill = 1, spell = 5570, name = "Insect Swarm", icon = ICONS .. "Spell_Nature_InsectSwarm" },
    entangling       = { cost = 2, daze = 1, chill = 3, spell = 339, name = "Entangling Roots", icon = ICONS .. "Spell_Nature_StrangleVines" },
    swipe            = { cost = 2, attack = 3, multi = 2, formUp = { form = "bearform", attack = 1 }, spell = 779, name = "Swipe", icon = ICONS .. "INV_Misc_MonsterClaw_03" },
    shred            = { cost = 2, attack = 6, opener = true, formUp = { form = "catform", attack = 3 }, spell = 5221, name = "Shred", icon = ICONS .. "Spell_Shadow_VampiricAura" },
    ferociousbite    = { cost = 2, attack = 3, combo = 2, formUp = { form = "catform", attack = 2 }, spell = 22568, name = "Ferocious Bite", icon = ICONS .. "Ability_Druid_FerociousBite" },
    frenzied         = { cost = 2, mend = 5, formUp = { form = "bearform", mend = 4 }, spell = 22842, name = "Frenzied Regeneration", icon = ICONS .. "Ability_BullRush" },
    markwild         = { cost = 2, banner = true, harden = 1, heal = 1, spell = 1126, name = "Mark of the Wild", icon = ICONS .. "Spell_Nature_Regeneration" },
    swiftmend        = { cost = 2, mend = 7, spell = 18562, name = "Swiftmend", icon = ICONS .. "INV_Relics_IdolofRejuvenation" },
    moonkin          = { cost = 2, banner = true, aura = true, form = true, magicUp = 2, dull = 1, spell = 24858, name = "Moonkin Form", icon = ICONS .. "Spell_Nature_ForceOfNature" },
    faeriefire       = { cost = 2, attack = 1, magic = true, pierceTurn = 3, spell = 770, name = "Faerie Fire", icon = ICONS .. "Spell_Nature_FaerieFire" },
    starfire         = { cost = 3, attack = 9, magic = true, spell = 2912, name = "Starfire", icon = ICONS .. "Spell_Arcane_StarFire" },
    healingtouch     = { cost = 3, mend = 11, spell = 5185, name = "Healing Touch", icon = ICONS .. "Spell_Nature_HealingTouch" },
    rip              = { cost = 3, venom = 4, turns = 3, spell = 1079, name = "Rip", icon = ICONS .. "Ability_GhoulFrenzy" },
    ravage           = { cost = 2, attack = 9, needsStealth = true, formUp = { form = "catform", attack = 3 }, spell = 6785, name = "Ravage", icon = ICONS .. "Ability_Druid_Ravage" },
    naturesgrasp     = { cost = 3, trap = "root", block = 4, spell = 16689, name = "Nature's Grasp", icon = ICONS .. "Spell_Nature_NaturesWrath" },
    pounce           = { cost = 2, attack = 3, daze = 2, needsStealth = true, spell = 9005, name = "Pounce", icon = ICONS .. "Ability_Druid_SupriseAttack" },
    hibernate        = { cost = 3, chill = 6, spell = 2637, name = "Hibernate", icon = ICONS .. "Spell_Nature_Sleep" },
    tranquility      = { cost = 4, banner = true, lasts = 3, heal = 3, mend = 6, spell = 740, name = "Tranquility", icon = ICONS .. "Spell_Nature_Tranquility" },
    rebirth          = { cost = 4, saves = true, exhaust = true, spell = 20484, name = "Rebirth", icon = ICONS .. "Spell_Nature_Reincarnation" },
    giftwild         = { cost = 4, banner = true, harden = 2, heal = 1, thorns = 1, spell = 21849, name = "Gift of the Wild", icon = ICONS .. "Spell_Nature_GiftoftheWild" },
    hurricane        = { cost = 5, attack = 4, multi = 3, magic = true, spell = 16914, name = "Hurricane", icon = ICONS .. "Spell_Nature_Cyclone" },
    -- the Mage's forty (Fireball and Frost Nova above): schools; the same school twice in a row does more
    presence         = { cost = 0, focus = 1, exhaust = true, spell = 12043, name = "Presence of Mind", icon = ICONS .. "Spell_Nature_EnchantArmor" },
    evocation        = { cost = 0, surge = 3, exhaust = true, spell = 12051, name = "Evocation", icon = ICONS .. "Spell_Nature_Purge" },
    arcaneint        = { cost = 0, draw = 1, school = "arcane", spell = 1459, name = "Arcane Intellect", icon = ICONS .. "Spell_Holy_MagicalSentry" },
    blink            = { cost = 0, evade = 1, school = "arcane", spell = 1953, name = "Blink", icon = ICONS .. "Spell_Arcane_Blink" },
    managem          = { cost = 0, energy = 2, exhaust = true, spell = 759, name = "Conjure Mana Agate", icon = ICONS .. "INV_Misc_Gem_Emerald_01" },
    frostbolt        = { cost = 1, attack = 4, magic = true, chill = 1, school = "frost", spell = 116, name = "Frostbolt", icon = ICONS .. "Spell_Frost_FrostBolt02" },
    fireblast        = { cost = 1, attack = 4, magic = true, school = "fire", spell = 2136, name = "Fire Blast", icon = ICONS .. "Spell_Fire_Fireball" },
    scorch           = { cost = 1, attack = 3, magic = true, pierce = 2, school = "fire", spell = 2948, name = "Scorch", icon = ICONS .. "Spell_Fire_SoulBurn" },
    slowfall         = { cost = 1, evade = 1, draw = 1, school = "arcane", spell = 130, name = "Slow Fall", icon = ICONS .. "Spell_Magic_FeatherFall" },
    counterspell     = { cost = 1, counter = 2, school = "arcane", spell = 2139, name = "Counterspell", icon = ICONS .. "Spell_Frost_IceShock" },
    frostarmor       = { cost = 1, banner = true, aura = true, armor = true, harden = 1, chillOn = 1, spell = 168, name = "Frost Armor", icon = ICONS .. "Spell_Frost_FrostArmor02" },
    magearmor        = { cost = 1, banner = true, aura = true, armor = true, heal = 1, spell = 6117, name = "Mage Armor", icon = ICONS .. "Spell_MageArmor" },
    amplify          = { cost = 1, banner = true, magicUp = 1, spell = 1008, name = "Amplify Magic", icon = ICONS .. "Spell_Holy_FlashHeal" },
    dampen           = { cost = 1, banner = true, dull = 1, spell = 604, name = "Dampen Magic", icon = ICONS .. "Spell_Nature_AbolishMagic" },
    manashield       = { cost = 1, block = 5, school = "arcane", spell = 1463, name = "Mana Shield", icon = ICONS .. "Spell_Shadow_DetectLesserInvisibility" },
    fireward         = { cost = 1, counter = 1, block = 2, school = "fire", spell = 543, name = "Fire Ward", icon = ICONS .. "Spell_Fire_FireArmor" },
    coldsnap         = { cost = 1, redeem = true, exhaust = true, school = "frost", spell = 12472, name = "Cold Snap", icon = ICONS .. "Spell_Frost_WizardMark" },
    conecold         = { cost = 2, attack = 4, magic = true, chill = 3, school = "frost", spell = 120, name = "Cone of Cold", icon = ICONS .. "Spell_Frost_Glacier" },
    arcaneexplosion  = { cost = 2, attack = 3, magic = true, multi = 2, school = "arcane", spell = 1449, name = "Arcane Explosion", icon = ICONS .. "Spell_Nature_WispSplode" },
    icearmor         = { cost = 2, banner = true, aura = true, armor = true, harden = 2, dull = 1, spell = 7302, name = "Ice Armor", icon = ICONS .. "Spell_Frost_FrostArmor02" },
    arcanepower      = { cost = 2, mark = 3, school = "arcane", spell = 12042, name = "Arcane Power", icon = ICONS .. "Spell_Nature_Lightning" },
    removecurse      = { cost = 2, cleanse = true, draw = 1, school = "arcane", spell = 475, name = "Remove Lesser Curse", icon = ICONS .. "Spell_Nature_RemoveCurse" },
    frostward        = { cost = 2, counter = 1, block = 3, school = "frost", spell = 6143, name = "Frost Ward", icon = ICONS .. "Spell_Frost_FrostWard" },
    shoot            = { cost = 2, attack = 5, magic = true, spell = 5019, name = "Shoot", icon = ICONS .. "Ability_ShootWand" },
    polymorph        = { cost = 2, chill = 99, school = "arcane", spell = 118, name = "Polymorph", icon = ICONS .. "Spell_Nature_Polymorph" },
    detectmagic      = { cost = 2, sure = true, draw = 1, school = "arcane", spell = 2855, name = "Detect Magic", icon = ICONS .. "Spell_Holy_Dizzy" },
    frostbite        = { cost = 2, attack = 2, magic = true, daze = 1, school = "frost", spell = 12494, name = "Frostbite", icon = ICONS .. "Spell_Frost_FrostArmor" },
    flamestrike      = { cost = 3, attack = 5, magic = true, sting = 2, stingTurns = 2, school = "fire", spell = 2120, name = "Flamestrike", icon = ICONS .. "Spell_Fire_SelfDestruct" },
    iceblock         = { cost = 3, immune = true, exhaust = true, school = "frost", spell = 11958, name = "Ice Block", icon = ICONS .. "Spell_Frost_Frost" },
    winterschill     = { cost = 3, banner = true, chillOn = 2, spell = 11180, name = "Winter's Chill", icon = ICONS .. "Spell_Frost_ChillingBlast" },
    blizzard         = { cost = 3, attack = 3, magic = true, multi = 3, school = "frost", spell = 10, name = "Blizzard", icon = ICONS .. "Spell_Frost_IceStorm" },
    conjurefood      = { cost = 3, mend = 7, spell = 587, name = "Conjure Food", icon = ICONS .. "INV_Misc_Food_10" },
    blastwave        = { cost = 3, attack = 6, magic = true, daze = 1, school = "fire", spell = 11113, name = "Blast Wave", icon = ICONS .. "Spell_Holy_Excorcism_02" },
    missiles         = { cost = 3, attack = 3, magic = true, multi = 3, school = "arcane", spell = 5143, name = "Arcane Missiles", icon = ICONS .. "Spell_Nature_StarFall" },
    arcanebrill      = { cost = 4, banner = true, firstDraw = 1, magicUp = 1, spell = 23028, name = "Arcane Brilliance", icon = ICONS .. "Spell_Holy_ArcaneIntellect" },
    combustion       = { cost = 4, banner = true, magicUp = 2, spell = 11129, name = "Combustion", icon = ICONS .. "Spell_Fire_SealOfFire" },
    icebarrier       = { cost = 4, block = 12, hold = true, school = "frost", spell = 11426, name = "Ice Barrier", icon = ICONS .. "Spell_Ice_Lament" },
    pyroblast        = { cost = 5, attack = 15, magic = true, school = "fire", spell = 11366, name = "Pyroblast", icon = ICONS .. "Spell_Fire_Fireball02" },
    -- the Priest's forty (Power Word: Shield and Renew above): Light, and Shadow (Shadowform)
    innerfocus       = { cost = 0, focus = 1, spell = 14751, name = "Inner Focus", icon = ICONS .. "Spell_Frost_WindWalkOn" },
    powerinfusion    = { cost = 0, surge = 2, exhaust = true, spell = 10060, name = "Power Infusion", icon = ICONS .. "Spell_Holy_PowerInfusion" },
    fade             = { cost = 0, evade = 1, spell = 586, name = "Fade", icon = ICONS .. "Spell_Magic_LesserInvisibilty" },
    desperateprayer  = { cost = 0, mend = 8, exhaust = true, holy = true, spell = 13908, name = "Desperate Prayer", icon = ICONS .. "Spell_Holy_Restoration" },
    elunesgrace      = { cost = 0, dodge = 1, spell = 2651, name = "Elune's Grace", icon = ICONS .. "Spell_Holy_ElunesGrace" },
    smite            = { cost = 1, attack = 5, holy = true, spell = 585, name = "Smite", icon = ICONS .. "Spell_Holy_HolySmite" },
    swpain           = { cost = 1, venom = 3, turns = 3, shadow = true, spell = 589, name = "Shadow Word: Pain", icon = ICONS .. "Spell_Shadow_ShadowWordPain" },
    mindflay         = { cost = 1, attack = 3, shadow = true, chill = 2, spell = 15407, name = "Mind Flay", icon = ICONS .. "Spell_Shadow_SiphonMana" },
    flashheal        = { cost = 1, mend = 5, holy = true, spell = 2061, name = "Flash Heal", icon = ICONS .. "Spell_Holy_FlashHeal" },
    fortitude        = { cost = 1, banner = true, heal = 1, harden = 1, spell = 1243, name = "Power Word: Fortitude", icon = ICONS .. "Spell_Holy_WordFortitude" },
    curedisease      = { cost = 1, cleanse = true, mend = 2, holy = true, spell = 528, name = "Cure Disease", icon = ICONS .. "Spell_Holy_NullifyDisease" },
    fearward         = { cost = 1, counter = 2, spell = 6346, name = "Fear Ward", icon = ICONS .. "Spell_Holy_Excorcism" },
    touchweak        = { cost = 1, spikes = 2, chill = 1, shadow = true, spell = 2652, name = "Touch of Weakness", icon = ICONS .. "Spell_Shadow_DeadofNight" },
    silence          = { cost = 1, counter = 1, daze = 1, shadow = true, spell = 15487, name = "Silence", icon = ICONS .. "Spell_Shadow_ImpPhaseShift" },
    mindsoothe       = { cost = 1, chill = 3, spell = 453, name = "Mind Soothe", icon = ICONS .. "Spell_Holy_MindSooth" },
    shadowguard      = { cost = 1, spikes = 3, shadow = true, spell = 18137, name = "Shadowguard", icon = ICONS .. "Spell_Nature_LightningShield" },
    mindblast        = { cost = 2, attack = 7, shadow = true, spell = 8092, name = "Mind Blast", icon = ICONS .. "Spell_Shadow_UnholyFrenzy" },
    holyfire         = { cost = 2, attack = 5, holy = true, sting = 2, stingTurns = 2, spell = 14914, name = "Holy Fire", icon = ICONS .. "Spell_Holy_SearingLight" },
    heal             = { cost = 2, mend = 8, holy = true, spell = 2054, name = "Heal", icon = ICONS .. "Spell_Holy_Heal" },
    innerfire        = { cost = 2, banner = true, harden = 1, sharpen = 1, spell = 588, name = "Inner Fire", icon = ICONS .. "Spell_Holy_InnerFire" },
    dispel           = { cost = 2, strip = true, draw = 1, spell = 527, name = "Dispel Magic", icon = ICONS .. "Spell_Holy_DispelMagic" },
    psychicscream    = { cost = 2, daze = 1, chill = 3, shadow = true, spell = 8122, name = "Psychic Scream", icon = ICONS .. "Spell_Shadow_PsychicScream" },
    holynova         = { cost = 2, attack = 3, holy = true, mend = 3, spell = 15237, name = "Holy Nova", icon = ICONS .. "Spell_Holy_HolyNova" },
    manaburn         = { cost = 2, daze = 2, spell = 8129, name = "Mana Burn", icon = ICONS .. "Spell_Shadow_ManaBurn" },
    vampiric         = { cost = 2, banner = true, lightMend = 1, shadow = true, spell = 15286, name = "Vampiric Embrace", icon = ICONS .. "Spell_Shadow_UnsummonBuilding" },
    shadowprot       = { cost = 2, banner = true, dull = 1, spell = 976, name = "Shadow Protection", icon = ICONS .. "Spell_Shadow_AntiShadow" },
    prayerhealing    = { cost = 2, mend = 5, draw = 1, holy = true, spell = 596, name = "Prayer of Healing", icon = ICONS .. "Spell_Holy_PrayerOfHealing02" },
    greaterheal      = { cost = 3, mend = 12, holy = true, spell = 2060, name = "Greater Heal", icon = ICONS .. "Spell_Holy_GreaterHeal" },
    devouring        = { cost = 3, attack = 3, shadow = true, leech = true, venom = 3, turns = 3, spell = 2944, name = "Devouring Plague", icon = ICONS .. "Spell_Shadow_BlackPlague" },
    shadowform       = { cost = 3, banner = true, aura = true, form = true, shadowUp = 3, holyTax = 1, spell = 15473, name = "Shadowform", icon = ICONS .. "Spell_Shadow_Shadowform" },
    lightwell        = { cost = 3, banner = true, lasts = 4, heal = 3, spell = 724, name = "Lightwell", icon = ICONS .. "Spell_Holy_SummonLightwell" },
    starshards       = { cost = 3, attack = 9, magic = true, spell = 10797, name = "Starshards", icon = ICONS .. "Spell_Arcane_StarFire" },
    spiritredemption = { cost = 3, saves = true, exhaust = true, spell = 20711, name = "Spirit of Redemption", icon = ICONS .. "INV_Enchant_EssenceEternalLarge" },
    hexweakness      = { cost = 3, chill = 4, dullTurn = 2, shadow = true, spell = 9035, name = "Hex of Weakness", icon = ICONS .. "Spell_Shadow_FingerOfDeath" },
    prayerfort       = { cost = 4, banner = true, heal = 2, harden = 1, spell = 21562, name = "Prayer of Fortitude", icon = ICONS .. "Spell_Holy_PrayerOfFortitude" },
    divinespirit     = { cost = 4, banner = true, mana = 1, spell = 14752, name = "Divine Spirit", icon = ICONS .. "Spell_Holy_DivineSpirit" },
    shackle          = { cost = 4, chill = 99, draw = 1, spell = 9484, name = "Shackle Undead", icon = ICONS .. "Spell_Nature_Slow" },
    mindcontrol      = { cost = 5, steal = true, daze = 1, exhaust = true, shadow = true, spell = 605, name = "Mind Control", icon = ICONS .. "Spell_Shadow_ShadowWordDominate" },
    -- the Rogue's forty (Backstab, Evasion, Stealth, Ambush, Cheap Shot and Vanish above): combo points and
    -- finishers, Stealth, poisons on the blade
    coldblood        = { cost = 0, fury = 4, spell = 14177, name = "Cold Blood", icon = ICONS .. "Spell_Ice_Lament" },
    preparation      = { cost = 0, redeem = true, exhaust = true, spell = 14185, name = "Preparation", icon = ICONS .. "Spell_Shadow_AntiShadow" },
    sinister         = { cost = 1, attack = 5, cp = 1, spell = 1752, name = "Sinister Strike", icon = ICONS .. "Spell_Shadow_RitualOfSacrifice" },
    gouge            = { cost = 1, attack = 2, daze = 1, cp = 1, spell = 1776, name = "Gouge", icon = ICONS .. "Ability_Gouge" },
    kick             = { cost = 1, attack = 1, counter = 1, cp = 1, spell = 1766, name = "Kick", icon = ICONS .. "Ability_Kick" },
    feint            = { cost = 1, evade = 1, draw = 1, spell = 1966, name = "Feint", icon = ICONS .. "Ability_Rogue_Feint" },
    sprint           = { cost = 1, draw = 2, spell = 2983, name = "Sprint", icon = ICONS .. "Ability_Rogue_Sprint" },
    distract         = { cost = 1, chill = 4, spell = 1725, name = "Distract", icon = ICONS .. "Ability_Rogue_Distract" },
    instantpoison    = { cost = 1, banner = true, coat = 1, spell = 8679, name = "Instant Poison", icon = ICONS .. "Ability_Poisons" },
    cripplingpoison  = { cost = 1, banner = true, chillOn = 1, spell = 3408, name = "Crippling Poison", icon = ICONS .. "Ability_PoisonSting" },
    sliceanddice     = { cost = 1, banner = true, finisher = true, sharpen = 2, pointLasts = 1, spell = 5171, name = "Slice and Dice", icon = ICONS .. "Ability_Rogue_SliceDice" },
    eviscerate       = { cost = 1, attack = 2, finisher = true, perPoint = 3, spell = 2098, name = "Eviscerate", icon = ICONS .. "Ability_Rogue_Eviscerate" },
    garrote          = { cost = 1, attack = 1, needsStealth = true, venom = 2, turns = 3, cp = 1, spell = 703, name = "Garrote", icon = ICONS .. "Ability_Rogue_Garrote" },
    sap              = { cost = 1, needsStealth = true, chill = 99, cp = 1, spell = 6770, name = "Sap", icon = ICONS .. "Ability_Sap" },
    hemorrhage       = { cost = 2, attack = 5, sting = 1, stingTurns = 3, cp = 1, spell = 16511, name = "Hemorrhage", icon = ICONS .. "Spell_Shadow_LifeDrain" },
    ghostly          = { cost = 2, attack = 4, evade = 1, cp = 1, spell = 14278, name = "Ghostly Strike", icon = ICONS .. "Spell_Shadow_Curse" },
    riposte          = { cost = 2, attack = 4, dodge = 1, cp = 1, spell = 14251, name = "Riposte", icon = ICONS .. "Ability_Warrior_Challange" },
    rupture          = { cost = 2, finisher = true, venom = 1, pointVenom = 1, turns = 3, spell = 1943, name = "Rupture", icon = ICONS .. "Ability_Rogue_Rupture" },
    kidney           = { cost = 2, finisher = true, daze = 1, pointChill = 2, spell = 408, name = "Kidney Shot", icon = ICONS .. "Ability_Rogue_KidneyShot" },
    exposearmor      = { cost = 2, finisher = true, attack = 2, pointPierce = 2, spell = 8647, name = "Expose Armor", icon = ICONS .. "Ability_Warrior_Riposte" },
    deadlypoison     = { cost = 2, banner = true, coat = 2, spell = 2823, name = "Deadly Poison", icon = ICONS .. "Ability_Rogue_DualWeild" },
    blind            = { cost = 2, chill = 99, draw = 1, spell = 2094, name = "Blind", icon = ICONS .. "Spell_Shadow_MindSteal" },
    premeditation    = { cost = 2, needsStealth = true, cp = 3, spell = 14183, name = "Premeditation", icon = ICONS .. "Spell_Shadow_Possession" },
    bladeflurry      = { cost = 3, banner = true, lasts = 2, flurry = 3, spell = 13877, name = "Blade Flurry", icon = ICONS .. "Ability_Warrior_PunishingBlow" },
    sealfate         = { cost = 3, banner = true, cpUp = 1, spell = 14186, name = "Seal Fate", icon = ICONS .. "Spell_Shadow_ChillTouch" },
    relentless       = { cost = 3, banner = true, finEnergy = 1, spell = 14179, name = "Relentless Strikes", icon = ICONS .. "Ability_Warrior_DecisiveStrike" },
    adrenaline       = { cost = 3, surge = 3, energy = 1, exhaust = true, spell = 13750, name = "Adrenaline Rush", icon = ICONS .. "Spell_Shadow_ShadowWordDominate" },
    ruthlessness     = { cost = 3, banner = true, finKeep = 1, spell = 14156, name = "Ruthlessness", icon = ICONS .. "Ability_Druid_Disembowel" },
    opportunity      = { cost = 3, banner = true, stealthUp = 3, spell = 14057, name = "Opportunity", icon = ICONS .. "Ability_Warrior_WarriorScream" },
    elusiveness      = { cost = 3, banner = true, evadeEach = 1, spell = 13981, name = "Elusiveness", icon = ICONS .. "Spell_Magic_LesserInvisibilty" },
    vilepoisons      = { cost = 4, banner = true, poisonUp = 1, coat = 1, spell = 16513, name = "Vile Poisons", icon = ICONS .. "Ability_Rogue_FeignDeath" },
    murder           = { cost = 4, banner = true, sharpen = 2, spell = 14158, name = "Murder", icon = ICONS .. "Spell_Shadow_DeathScream" },
    lethality        = { cost = 4, banner = true, finUp = 3, spell = 14128, name = "Lethality", icon = ICONS .. "Ability_CriticalStrike" },
    masterdeception  = { cost = 5, immune = true, stealth = true, exhaust = true, spell = 13958, name = "Master of Deception", icon = ICONS .. "Spell_Shadow_Charm" },
    -- the Hunter's forty (Aimed Shot and Call Pet above): one pet in play, traps set face down, aspects, shots
    huntersmark    = { cost = 0, mark = 2, spell = 1130, name = "Hunter's Mark", icon = ICONS .. "Ability_Hunter_SniperShot" },
    disengage      = { cost = 0, evade = 1, spell = 781, name = "Disengage", icon = ICONS .. "Ability_Rogue_Feint" },
    flare          = { cost = 0, sure = true, draw = 1, spell = 1543, name = "Flare", icon = ICONS .. "Spell_Fire_Flare" },
    feedpet        = { cost = 0, petUp = 1, spell = 6991, name = "Feed Pet", icon = ICONS .. "Ability_Hunter_BeastTraining" },
    scorpid        = { cost = 0, chill = 3, spell = 3043, name = "Scorpid Sting", icon = ICONS .. "Ability_Hunter_CriticalShot" },
    arcaneshot     = { cost = 1, attack = 4, magic = true, spell = 3044, name = "Arcane Shot", icon = ICONS .. "Ability_ImpalingBolt" },
    raptorstrike   = { cost = 1, attack = 6, spell = 2973, name = "Raptor Strike", icon = ICONS .. "Ability_MeleeDamage" },
    serpentsting   = { cost = 1, attack = 1, sting = 2, stingTurns = 3, spell = 1978, name = "Serpent Sting", icon = ICONS .. "Ability_Hunter_Quickshot" },
    concussive     = { cost = 1, attack = 2, daze = 1, spell = 5116, name = "Concussive Shot", icon = ICONS .. "Spell_Frost_Stun" },
    wingclip       = { cost = 1, attack = 3, chill = 2, spell = 2974, name = "Wing Clip", icon = ICONS .. "Ability_Rogue_Trip" },
    freezingtrap   = { cost = 1, trap = "freeze", spell = 1499, name = "Freezing Trap", icon = ICONS .. "Spell_Frost_ChainsOfIce" },
    explosivetrap  = { cost = 2, trap = "explode", spell = 13813, name = "Explosive Trap", icon = ICONS .. "Spell_Fire_SelfDestruct" },
    immolationtrap = { cost = 1, trap = "immolate", spell = 13795, name = "Immolation Trap", icon = ICONS .. "Spell_Fire_FlameShock" },
    frosttrap      = { cost = 1, trap = "frost", spell = 13809, name = "Frost Trap", icon = ICONS .. "Spell_Frost_FreezingBreath" },
    aspecthawk     = { cost = 1, banner = true, aura = true, aspect = true, sharpen = 1, spell = 13165, name = "Aspect of the Hawk", icon = ICONS .. "Spell_Nature_RavenForm" },
    aspectmonkey   = { cost = 1, banner = true, aura = true, aspect = true, evadeEach = 1, spell = 13163, name = "Aspect of the Monkey", icon = ICONS .. "Ability_Hunter_AspectOfTheMonkey" },
    aspectcheetah  = { cost = 1, banner = true, aura = true, aspect = true, firstDraw = 1, spell = 5118, name = "Aspect of the Cheetah", icon = ICONS .. "Ability_Mount_JungleTiger" },
    rapidfire      = { cost = 1, rapid = 2, spell = 3045, name = "Rapid Fire", icon = ICONS .. "Ability_Hunter_RunningShot" },
    multishot      = { cost = 2, attack = 3, multi = 2, spell = 2643, name = "Multi-Shot", icon = ICONS .. "Ability_UpgradeMoonGlaive" },
    petwolf        = { cost = 2, banner = true, pet = true, each = 2, bleed = 1, icon = ICONS .. "Ability_Hunter_Pet_Wolf" },
    petboar        = { cost = 2, banner = true, pet = true, each = 2, ward = 2, icon = ICONS .. "Ability_Hunter_Pet_Boar" },
    mongoose       = { cost = 2, attack = 6, spell = 1495, name = "Mongoose Bite", icon = ICONS .. "Ability_Hunter_SwiftStrike" },
    scattershot    = { cost = 2, daze = 1, chill = 3, spell = 19503, name = "Scatter Shot", icon = ICONS .. "Ability_GolemStormBolt" },
    tranq          = { cost = 2, attack = 2, strip = true, spell = 19801, name = "Tranquilizing Shot", icon = ICONS .. "Spell_Nature_Drowsy" },
    viper          = { cost = 2, attack = 1, daze = 2, spell = 3034, name = "Viper Sting", icon = ICONS .. "Ability_Hunter_AimedShot" },
    deterrence     = { cost = 2, dodge = 2, counter = 1, spell = 19263, name = "Deterrence", icon = ICONS .. "Ability_Whirlwind" },
    mendpet        = { cost = 2, mend = 3, petUp = 1, spell = 136, name = "Mend Pet", icon = ICONS .. "Ability_Hunter_MendPet" },
    petcat         = { cost = 3, banner = true, pet = true, each = 4, icon = ICONS .. "Ability_Hunter_Pet_Cat" },
    intimidation   = { cost = 3, command = 2, daze = 1, spell = 19577, name = "Intimidation", icon = ICONS .. "Ability_Devour" },
    entrapment     = { cost = 3, trap = "snare", draw = 1, spell = 19184, name = "Entrapment", icon = ICONS .. "Spell_Nature_StrangleVines" },
    aspectwild     = { cost = 3, banner = true, aura = true, aspect = true, dull = 2, spell = 20043, name = "Aspect of the Wild", icon = ICONS .. "Spell_Nature_ProtectionformNature" },
    feigndeath     = { cost = 3, immune = true, exhaust = true, spell = 5384, name = "Feign Death", icon = ICONS .. "Ability_Rogue_FeignDeath" },
    trueshot       = { cost = 3, banner = true, sharpen = 2, spell = 19506, name = "Trueshot Aura", icon = ICONS .. "Ability_TrueShot" },
    counterattack  = { cost = 3, attack = 4, block = 4, spikes = 2, spell = 19306, name = "Counterattack", icon = ICONS .. "Ability_Warrior_Challange" },
    wyvern         = { cost = 4, daze = 2, venom = 3, turns = 2, spell = 19386, name = "Wyvern Sting", icon = ICONS .. "INV_Spear_02" },
    spiritbond     = { cost = 4, banner = true, heal = 2, petSharpen = 1, spell = 19578, name = "Spirit Bond", icon = ICONS .. "Ability_Druid_DemoralizingRoar" },
    bestialwrath   = { cost = 4, command = 0, commandX = 2, exhaust = true, spell = 19574, name = "Bestial Wrath", icon = ICONS .. "Ability_Druid_FerociousBite" },
    volley         = { cost = 5, attack = 5, multi = 3, pierce = 2, spell = 1510, name = "Volley", icon = ICONS .. "Ability_MarkedForDeath" },
    -- the Shaman's forty (Lightning Bolt and Stoneskin Totem above): totems, one of each element in play; shocks, one a turn
    ghostwolf        = { cost = 0, evade = 1, spell = 2645, name = "Ghost Wolf", icon = ICONS .. "Spell_Nature_SpiritWolf" },
    naturesswift     = { cost = 0, focus = true, exhaust = true, spell = 16188, name = "Nature's Swiftness", icon = ICONS .. "Spell_Nature_RavenForm" },
    totemicrecall    = { cost = 0, recall = true, recallMend = 2, recallEnergy = 1, name = "Totemic Recall", icon = ICONS .. "Spell_Nature_AstralRecal" },
    earthbind        = { cost = 0, banner = true, lasts = 5, totem = "earth", chill = 2, spell = 2484, name = "Earthbind Totem", icon = ICONS .. "Spell_Nature_StrengthOfEarthTotem02" },
    sentry           = { cost = 0, banner = true, lasts = 5, totem = "air", draw = 1, spell = 6495, name = "Sentry Totem", icon = ICONS .. "Spell_Nature_RemoveCurse" },
    searing          = { cost = 1, banner = true, lasts = 5, totem = "fire", each = 2, magic = true, spell = 3599, name = "Searing Totem", icon = ICONS .. "Spell_Fire_SearingTotem" },
    healingstream    = { cost = 1, banner = true, lasts = 5, totem = "water", heal = 2, spell = 5394, name = "Healing Stream Totem", icon = ICONS .. "INV_Spear_04" },
    earthshock       = { cost = 1, attack = 2, magic = true, shock = true, element = "earth", elementUp = 1, spell = 8042, name = "Earth Shock", icon = ICONS .. "Spell_Nature_EarthShock" },
    flameshock       = { cost = 1, attack = 2, magic = true, shock = true, element = "fire", elementUp = 1, venom = 1, turns = 3, spell = 8050, name = "Flame Shock", icon = ICONS .. "Spell_Fire_FlameShock" },
    frostshock       = { cost = 1, attack = 2, magic = true, shock = true, element = "water", elementUp = 1, chill = 2, spell = 8056, name = "Frost Shock", icon = ICONS .. "Spell_Frost_FrostShock" },
    lightningshield  = { cost = 1, banner = true, lasts = 3, thorns = 2, spell = 324, name = "Lightning Shield", icon = ICONS .. "Spell_Nature_LightningShield" },
    rockbiter        = { cost = 1, banner = true, aura = true, weapon = true, sharpen = 1, spell = 8017, name = "Rockbiter Weapon", icon = ICONS .. "Spell_Nature_RockBiter" },
    lesserwave       = { cost = 1, mend = 5, spell = 8004, name = "Lesser Healing Wave", icon = ICONS .. "Spell_Nature_HealingWaveLesser" },
    grounding        = { cost = 1, banner = true, lasts = 5, totem = "air", counterEach = 1, spell = 8177, name = "Grounding Totem", icon = ICONS .. "Spell_Nature_GroundingTotem" },
    stoneclaw        = { cost = 1, banner = true, lasts = 5, totem = "earth", ward = 3, spell = 5730, name = "Stoneclaw Totem", icon = ICONS .. "Spell_Nature_StoneClawTotem" },
    elementalmastery = { cost = 1, focus = true, fury = 4, exhaust = true, spell = 16166, name = "Elemental Mastery", icon = ICONS .. "Spell_Nature_WispHeal" },
    frostbrand       = { cost = 2, banner = true, aura = true, weapon = true, chillOn = 1, spell = 8033, name = "Frostbrand Weapon", icon = ICONS .. "Spell_Frost_FrostBrand" },
    flametongue      = { cost = 2, banner = true, aura = true, weapon = true, magicUp = 2, spell = 8024, name = "Flametongue Weapon", icon = ICONS .. "Spell_Fire_FlameTounge" },
    windfuryweapon   = { cost = 2, banner = true, aura = true, weapon = true, flurry = 1, spell = 8232, name = "Windfury Weapon", icon = ICONS .. "Spell_Nature_Cyclone" },
    healingwave      = { cost = 2, mend = 9, spell = 331, name = "Healing Wave", icon = ICONS .. "Spell_Nature_MagicImmunity" },
    chainlightning   = { cost = 2, attack = 3, magic = true, perTotem = 2, spell = 421, name = "Chain Lightning", icon = ICONS .. "Spell_Nature_ChainLightning" },
    chainheal        = { cost = 2, mend = 3, perTotemMend = 2, spell = 1064, name = "Chain Heal", icon = ICONS .. "Spell_Nature_HealingWaveGreater" },
    firenova         = { cost = 2, attack = 6, magic = true, element = "fire", elementUp = 3, spell = 1535, name = "Fire Nova Totem", icon = ICONS .. "Spell_Fire_SealOfFire" },
    magma            = { cost = 2, banner = true, lasts = 5, totem = "fire", each = 3, magic = true, spell = 8190, name = "Magma Totem", icon = ICONS .. "Spell_Fire_SelfDestruct" },
    windfurytotem    = { cost = 2, banner = true, lasts = 5, totem = "air", flurry = 1, spell = 8512, name = "Windfury Totem", icon = ICONS .. "Spell_Nature_Windfury" },
    purge            = { cost = 2, attack = 2, magic = true, strip = true, spell = 370, name = "Purge", icon = ICONS .. "Spell_Nature_Purge" },
    strengthearth    = { cost = 2, banner = true, lasts = 5, totem = "earth", sharpen = 1, spell = 8075, name = "Strength of Earth Totem", icon = ICONS .. "Spell_Nature_EarthBindTotem" },
    manaspring       = { cost = 3, banner = true, lasts = 5, totem = "water", mana = 1, spell = 5675, name = "Mana Spring Totem", icon = ICONS .. "Spell_Nature_ManaRegenTotem" },
    totemicfocus     = { cost = 3, banner = true, totemCheap = 1, spell = 16173, name = "Totemic Focus", icon = ICONS .. "Spell_Nature_MoonGlow" },
    totemicmastery   = { cost = 3, banner = true, totemUp = 1, spell = 16189, name = "Totemic Mastery", icon = ICONS .. "Spell_Nature_NullWard" },
    reincarnation    = { cost = 3, saves = true, exhaust = true, spell = 20608, name = "Reincarnation", icon = ICONS .. "Spell_Nature_Reincarnation" },
    stormstrike      = { cost = 3, attack = 6, mark = 2, spell = 17364, name = "Stormstrike", icon = ICONS .. "Spell_Holy_SealOfMight" },
    ancestralspirit  = { cost = 3, raise = true, mend = 4, spell = 2008, name = "Ancestral Spirit", icon = ICONS .. "Spell_Nature_Regenerate" },
    graceofair       = { cost = 3, banner = true, lasts = 5, totem = "air", evadeEach = 1, spell = 8835, name = "Grace of Air Totem", icon = ICONS .. "Spell_Nature_InvisibilityTotem" },
    bloodlust        = { cost = 4, rapid = 3, mark = 2, exhaust = true, spell = 6742, name = "Bloodlust", icon = ICONS .. "Spell_Nature_BloodLust" },
    earthelemental   = { cost = 4, banner = true, totem = "earth", lasts = 3, ward = 6, thorns = 2, name = "Earth Elemental Totem", icon = ICONS .. "Spell_Nature_StoneClawTotem" },
    manatide         = { cost = 4, banner = true, totem = "water", lasts = 3, mana = 2, spell = 16190, name = "Mana Tide Totem", icon = ICONS .. "Spell_Frost_SummonWaterElemental" },
    fireelemental    = { cost = 5, banner = true, totem = "fire", lasts = 3, each = 6, magic = true, name = "Fire Elemental Totem", icon = ICONS .. "Spell_Fire_Volcano" },
    -- the Paladin's forty (docs/tinderbox/cards.md): Seals and Judgement, Auras, Blessings, and the Divine cards
    seal         = { cost = 1, banner = true, seal = true, sharpen = 1, judged = { attack = 6 }, spell = 21084, name = "Seal of Righteousness", icon = ICONS .. "Ability_ThunderBolt" },
    crusader     = { cost = 1, banner = true, seal = true, cheap = 1, judged = { attack = 4, crusade = 3 }, spell = 21082, name = "Seal of the Crusader", icon = ICONS .. "Spell_Holy_HolySmite" },
    seallight    = { cost = 1, banner = true, seal = true, lightMend = 1, judged = { mend = 6 }, spell = 20165, name = "Seal of Light", icon = ICONS .. "Spell_Holy_HealingAura" },
    sealwisdom   = { cost = 1, banner = true, seal = true, firstDraw = 1, judged = { energy = 1, draw = 1 }, spell = 20166, name = "Seal of Wisdom", icon = ICONS .. "Spell_Holy_RighteousnessAura" },
    sealjustice  = { cost = 2, banner = true, seal = true, chillOn = 1, judged = { attack = 3, daze = 1 }, spell = 20164, name = "Seal of Justice", icon = ICONS .. "Spell_Holy_SealOfWrath" },
    sealcommand  = { cost = 2, banner = true, seal = true, echo = 2, judged = { attack = 8 }, spell = 20375, name = "Seal of Command", icon = ICONS .. "Ability_Warrior_InnerRage" },
    judgement    = { cost = 1, judge = true, bare = 3, spell = 20271, name = "Judgement", icon = ICONS .. "Spell_Holy_RighteousFury" },
    devotion     = { cost = 1, banner = true, aura = true, harden = 1, spell = 465, name = "Devotion Aura", icon = ICONS .. "Spell_Holy_DevotionAura" },
    retribution  = { cost = 1, banner = true, aura = true, thorns = 1, spell = 7294, name = "Retribution Aura", icon = ICONS .. "Spell_Holy_AuraOfLight" },
    concentration= { cost = 1, banner = true, aura = true, steady = 1, draw = 1, spell = 19746, name = "Concentration Aura", icon = ICONS .. "Spell_Holy_MindSooth" },
    sanctity     = { cost = 2, banner = true, aura = true, holyUp = 2, spell = 20218, name = "Sanctity Aura", icon = ICONS .. "Spell_Holy_MindVision" },
    might        = { cost = 2, banner = true, sharpen = 2, spell = 19740, name = "Blessing of Might", icon = ICONS .. "Spell_Holy_FistOfJustice" },
    sanctuary    = { cost = 2, banner = true, dull = 1, thorns = 1, spell = 20911, name = "Blessing of Sanctuary", icon = ICONS .. "Spell_Nature_LightningShield" },
    blessinglight= { cost = 2, banner = true, lasts = 4, heal = 3, spell = 19977, name = "Blessing of Light", icon = ICONS .. "Spell_Holy_PrayerOfHealing02" },
    wisdom       = { cost = 3, banner = true, mana = 1, spell = 19742, name = "Blessing of Wisdom", icon = ICONS .. "Spell_Holy_SealOfWisdom" },
    kings        = { cost = 4, banner = true, sharpen = 1, harden = 2, heal = 1, spell = 20217, name = "Blessing of Kings", icon = ICONS .. "Spell_Magic_MageArmor" },
    protection   = { cost = 2, dodge = 4, spell = 1022, name = "Blessing of Protection", icon = ICONS .. "Spell_Holy_SealOfProtection" },
    sacrifice    = { cost = 2, block = 6, spikes = 1, spell = 6940, name = "Blessing of Sacrifice", icon = ICONS .. "Spell_Holy_SealOfSacrifice" },
    salvation    = { cost = 2, block = 5, draw = 1, spell = 1038, name = "Blessing of Salvation", icon = ICONS .. "Spell_Holy_SealOfSalvation" },
    holyshield   = { cost = 3, block = 7, spikes = 2, spell = 20925, name = "Holy Shield", icon = ICONS .. "Spell_Holy_BlessingOfProtection" },
    divineprot   = { cost = 1, evade = 1, spell = 498, name = "Divine Protection", icon = ICONS .. "Spell_Holy_Restoration" },
    divineshield = { cost = 2, immune = true, exhaust = true, spell = 642, name = "Divine Shield", icon = ICONS .. "Spell_Holy_DivineIntervention" },
    intervention = { cost = 3, saves = true, exhaust = true, spell = 19752, name = "Divine Intervention", icon = ICONS .. "Spell_Nature_TimeStop" },
    freedom      = { cost = 0, free = true, draw = 1, spell = 1044, name = "Blessing of Freedom", icon = ICONS .. "Spell_Holy_SealOfValor" },
    purify       = { cost = 0, cleanse = true, mend = 2, spell = 1152, name = "Purify", icon = ICONS .. "Spell_Holy_Purify" },
    flash        = { cost = 1, mend = 4, spell = 19750, name = "Flash of Light", icon = ICONS .. "Spell_Holy_FlashHeal" },
    holylight    = { cost = 2, mend = 8, spell = 635, name = "Holy Light", icon = ICONS .. "Spell_Holy_HolyBolt" },
    layonhands   = { cost = 5, mend = 40, block = 10, exhaust = true, spell = 633, name = "Lay on Hands", icon = ICONS .. "Spell_Holy_LayOnHands" },
    holyshock    = { cost = 1, attack = 4, mend = 2, holy = true, spell = 20473, name = "Holy Shock", icon = ICONS .. "Spell_Holy_SearingLight" },
    hoj          = { cost = 2, attack = 4, daze = 1, spell = 853, name = "Hammer of Justice", icon = ICONS .. "Spell_Holy_SealOfMight" },
    reckoning    = { cost = 1, attack = 3, reckon = 3, spell = 20177, name = "Reckoning", icon = ICONS .. "Spell_Holy_BlessingOfStrength" },
    fury         = { cost = 0, fury = 3, spell = 25780, name = "Righteous Fury", icon = ICONS .. "Spell_Holy_SealOfFury" },
    favor        = { cost = 0, surge = 2, exhaust = true, spell = 20216, name = "Divine Favor", icon = ICONS .. "Spell_Holy_Heal" },
    turnundead   = { cost = 0, chill = 3, spell = 2878, name = "Turn Undead", icon = ICONS .. "Spell_Holy_TurnUndead" },
    hammerwrath  = { cost = 3, attack = 5, finish = 15, holy = true, spell = 24275, name = "Hammer of Wrath", icon = ICONS .. "Ability_ThunderClap" },
    consecration = { cost = 3, attack = 4, holy = true, venom = 2, turns = 2, spell = 26573, name = "Consecration", icon = ICONS .. "Spell_Holy_InnerFire" },
    repentance   = { cost = 3, daze = 2, chill = 3, spell = 20066, name = "Repentance", icon = ICONS .. "Spell_Holy_PrayerOfHealing" },
    exorcism     = { cost = 3, attack = 9, holy = true, bane = "WARLOCK", baneUp = 5, spell = 879, name = "Exorcism", icon = ICONS .. "Spell_Holy_Excorcism_02" },
    redemption   = { cost = 4, redeem = true, mend = 10, exhaust = true, spell = 7328, name = "Redemption", icon = ICONS .. "Spell_Holy_Resurrection" },
    holywrath    = { cost = 4, attack = 11, burn = true, holy = true, spell = 2812, name = "Holy Wrath", icon = ICONS .. "Spell_Holy_Excorcism" },
    -- the pack (beasts)
    wolfpack     = { cost = 1, attack = 4, pack = 3, icon = ICONS .. "Ability_Hunter_Pet_Wolf" },
    spider       = { cost = 1, attack = 2, venom = 2, turns = 3, icon = ICONS .. "Ability_Hunter_Pet_Spider" },
    raptor       = { cost = 2, attack = 7, draw = 1, icon = ICONS .. "Ability_Hunter_Pet_Raptor" },
    -- dragonkin
    whelps       = { cost = 1, attack = 3, burn = true, magic = true, icon = ICONS .. "INV_Misc_Head_Dragon_01" },
    scales       = { cost = 2, block = 8, hold = true, icon = ICONS .. "INV_Shield_05" },
    drake        = { cost = 3, attack = 12, burn = true, magic = true, icon = ICONS .. "INV_Misc_Head_Dragon_Black" },
    -- demons
    imp          = { cost = 0, attack = 3, hurt = 1, icon = ICONS .. "Spell_Shadow_SummonImp" },
    voidwalker   = { cost = 2, banner = true, ward = 3, icon = ICONS .. "Spell_Shadow_SummonVoidWalker" },
    infernal     = { cost = 3, attack = 9, daze = 1, icon = ICONS .. "Spell_Shadow_SummonInfernal" },
    -- elementals
    spark        = { cost = 1, roll = 1, attack = 1, magic = true, icon = ICONS .. "Spell_Fire_SealOfFire" },
    waterspirit  = { cost = 2, block = 5, daze = 1, icon = ICONS .. "Spell_Frost_SummonWaterElemental" },
    storm        = { cost = 1, surge = 2, draw = 1, icon = ICONS .. "Spell_Nature_Cyclone" },
    -- giants
    stomp        = { cost = 2, attack = 6, shatter = true, icon = ICONS .. "Ability_ThunderClap" },
    bulk         = { cost = 3, block = 15, icon = ICONS .. "Spell_Nature_Earthquake" },
    colossus     = { cost = 3, banner = true, keep = true, icon = ICONS .. "INV_Stone_15" },
    -- the Scourge (undead)
    ghoul        = { cost = 1, attack = 3, raise = true, tribe = "scourge", icon = ICONS .. "Spell_Shadow_RaiseDead" },
    plague       = { cost = 1, venom = 3, turns = 2, tribe = "scourge", icon = ICONS .. "Spell_Shadow_PlagueCloud" },
    souldrain    = { cost = 2, attack = 7, leech = true, magic = true, tribe = "scourge", icon = ICONS .. "Spell_Shadow_LifeDrain02" },
    -- bandits (humanoids)
    blade        = { cost = 1, attack = 4, pierce = 4, icon = ICONS .. "INV_Misc_Bandana_03" },
    pickpocket   = { cost = 2, steal = true, icon = ICONS .. "INV_Misc_Bag_11" },
    warbanner    = { cost = 3, banner = true, sharpen = 2, icon = ICONS .. "INV_Misc_Head_Orc_01" },
    -- murlocs
    tidehunter   = { cost = 0, attack = 2, kin = 1, tribe = "murloc", icon = ICONS .. "INV_Misc_Head_Murloc_01" },
    oracle       = { cost = 1, draw = 1, kinDraw = 1, block = 2, tribe = "murloc", icon = ICONS .. "INV_Misc_Fish_02" },
    warleader    = { cost = 2, banner = true, kinSharpen = 2, tribe = "murloc",
                     icon = ICONS .. "INV_Misc_MonsterScales_07" },
    -- goblin works (mechanical)
    rocket       = { cost = 2, roll = 2, icon = ICONS .. "INV_Misc_Bomb_05" },
    shredder     = { cost = 2, attack = 5, block = 5, icon = ICONS .. "INV_Misc_Gear_01" },
    sapper       = { cost = 2, attack = 15, hurt = 5, icon = ICONS .. "Spell_Fire_SelfDestruct" },
    -- the Goblin suit's commerce (docs/tinderbox/mercenaries.md): coin, income, the Market. coinDie (a die of that
    -- many sides: its number in coin, a 1 costs one), income (Lasting: coin at your turn's start, at the Market's
    -- rate), market (both players' income that many times over, for D.MARKET_TURNS turns; 0: none), plunder (their
    -- coin, up to that much, yours), ruin (they lose up to that much coin), buy (a random card off the market, into
    -- your hand), hireAll (your coin spent that many at a time: a card off the market for each). Coin never pays
    -- for energy or attack: it hires, buys, bribes and takes
    mrglcoin     = { cost = 1, coinDie = 3, gain = { coin = 1 }, draw = 1, tribe = "goblin", icon = ICONS .. "INV_Misc_Coin_01" },
    caravan      = { cost = 1, gain = { coin = 2 }, draw = 1, tribe = "goblin", icon = ICONS .. "INV_Misc_Bag_10" },
    charter      = { cost = 2, banner = true, income = 2, tribe = "goblin", icon = ICONS .. "INV_Scroll_03" },
    boom         = { cost = 1, market = 2, gain = { coin = 1 }, draw = 1, tribe = "goblin", icon = ICONS .. "INV_Misc_Coin_02" },
    crash        = { cost = 1, market = 0, ruin = 3, draw = 1, tribe = "goblin", icon = ICONS .. "INV_Misc_Coin_03" },
    bribe        = { cost = 0, pay = { coin = 2 }, strip = true, tribe = "goblin", icon = ICONS .. "INV_Misc_Coin_04" },
    blackmarket  = { cost = 0, pay = { coin = 3 }, buy = true, tribe = "goblin", icon = ICONS .. "INV_Misc_Bag_09" },
    plunder      = { cost = 1, attack = 3, plunder = 2, tribe = "goblin", icon = ICONS .. "INV_Misc_Coin_05" },
    bruiser      = { cost = 2, attack = 7, plunder = 1, tribe = "goblin", icon = ICONS .. "INV_Gauntlets_04" },
    payday       = { cost = 1, hireAll = 3, exhaust = true, tribe = "goblin",
                     icon = ICONS .. "INV_Misc_Coin_06" },
    -- Mercenary bands (D.BANDS): cards for your own deck, of one band at most. Kin: kin (+attack), kinBlock (+block),
    -- kinFind (+finds) for each other card of its band played before it this turn; kinMatch, kinMatchBlock: for each
    -- one played before it this match; orders (your attacks this turn, for each one before it); kinHarden (Lasting:
    -- its band's block cards give more). Finds (a store): findsEach (Lasting: at your turn's start), findRoll (a
    -- find spent, if you hold one: each die rolled twice, the best kept). hurl: all your block thrown as attack
    tunneler     = { cost = 1, attack = 2, gain = { finds = 1 }, kinFind = 1, tribe = "kobold", icon = ICONS .. "INV_Pick_02" },
    miner        = { cost = 1, block = 5, gain = { finds = 1 }, tribe = "kobold", icon = ICONS .. "INV_Ore_Copper_01" },
    geomancer    = { cost = 1, attack = 4, kin = 1, tribe = "kobold", icon = ICONS .. "Spell_Fire_FlameBolt" },
    candletrade  = { cost = 0, pay = { finds = 1 }, draw = 2, tribe = "kobold",
                     icon = ICONS .. "INV_Torch_Lit" },
    prospector   = { cost = 1, roll = 1, attack = 2, findRoll = true, tribe = "kobold",
                     icon = ICONS .. "INV_Misc_Gem_Emerald_01" },
    candle       = { cost = 2, banner = true, findsEach = 1, kinSharpen = 1, tribe = "kobold",
                     icon = ICONS .. "Spell_Fire_SealOfFire" },
    runt         = { cost = 0, attack = 1, kin = 1, tribe = "gnoll", icon = ICONS .. "Ability_Hunter_Pet_Hyena" },
    gnollbrute   = { cost = 1, attack = 4, kin = 1, tribe = "gnoll", icon = ICONS .. "Ability_MeleeDamage" },
    packleader   = { cost = 2, attack = 6, kin = 2, tribe = "gnoll", icon = ICONS .. "Ability_Warrior_DecisiveStrike" },
    rally        = { cost = 0, orders = 1, tribe = "gnoll", icon = ICONS .. "Ability_Warrior_WarriorScream" },
    mauler       = { cost = 2, attack = 4, multi = 2, tribe = "gnoll", icon = ICONS .. "Ability_Whirlwind" },
    hoggercharge = { cost = 3, attack = 4, kinMatch = 2, exhaust = true, tribe = "gnoll", icon = ICONS .. "Ability_BullRush" },
    splinter     = { cost = 0, attack = 1, block = 1, tribe = "trogg", icon = ICONS .. "INV_Stone_15" },
    troggdigger  = { cost = 1, block = 4, kinBlock = 1, tribe = "trogg", icon = ICONS .. "Spell_Nature_StoneSkinTotem" },
    throwrock    = { cost = 1, attack = 1, hurl = true, tribe = "trogg", icon = ICONS .. "Ability_GolemStormBolt" },
    troggbrute   = { cost = 2, attack = 6, block = 3, tribe = "trogg", icon = ICONS .. "Spell_Nature_StoneClawTotem" },
    earthcaller  = { cost = 2, banner = true, ward = 2, kinHarden = 1, tribe = "trogg",
                     icon = ICONS .. "Spell_Nature_Earthquake" },
    stonevault   = { cost = 3, block = 4, kinMatchBlock = 3, hold = true, exhaust = true, tribe = "trogg",
                     icon = ICONS .. "Ability_Warrior_ShieldWall" },
    -- Borrowed skills: another class's effect, smaller and once, learned by a band or a creature set
    -- (docs/tinderbox/mercenaries.md). Never a Seal, combo points, a pet, a form, a totem or Stealth. tax: their
    -- next card costs that much more
    gnollshout   = { cost = 0, mark = 1, tribe = "gnoll", spell = 6673, name = "Battle Shout",
                     icon = ICONS .. "Ability_Warrior_BattleShout" },
    troggwall    = { cost = 1, block = 6, exhaust = true, tribe = "trogg", spell = 871, name = "Shield Wall",
                     icon = ICONS .. "Ability_Warrior_ShieldWall" },
    net          = { cost = 0, chill = 3, tribe = "kobold", icon = ICONS .. "Ability_Ensnare" },
    tunnelcurse  = { cost = 0, tax = 1, tribe = "kobold", icon = ICONS .. "Spell_Shadow_Curse" },
    tiderenew    = { cost = 1, banner = true, lasts = 3, heal = 2, tribe = "murloc", spell = 139, name = "Renew",
                     icon = ICONS .. "Spell_Holy_Renew" },
    tidestream   = { cost = 1, mend = 3, banner = true, lasts = 3, heal = 1, tribe = "murloc",
                     icon = ICONS .. "INV_Spear_04" },
    shank        = { cost = 1, attack = 4, pack = 2, icon = ICONS .. "Spell_Shadow_RitualOfSacrifice" },
    firebomb     = { cost = 1, attack = 3, venom = 1, turns = 2, tribe = "goblin", icon = ICONS .. "INV_Misc_Bomb_05" },
    -- Goods (docs/tinderbox/items.md): what the world's creatures carry. The everyday ones are common cards for your
    -- own deck (D.GOODS); the odd ones are brought to the draft. rollTable: a die of six picks what the card does,
    -- one effect for each face
    murloceye    = { cost = 0, draw = 1, tribe = "murloc", icon = ICONS .. "INV_Misc_Eye_01" },
    gnollpaw     = { cost = 1, attack = 4, gain = { coin = 1 }, icon = ICONS .. "INV_Misc_MonsterClaw_04" },
    largecandle  = { cost = 1, block = 2, draw = 1, gain = { finds = 1 }, icon = ICONS .. "INV_Misc_Candle_01" },
    worgheart    = { cost = 1, mend = 6, cleanse = true, icon = ICONS .. "INV_Misc_Organ_02" },
    bloodtusk    = { cost = 1, attack = 3, venom = 1, turns = 2, icon = ICONS .. "INV_Misc_Bone_06" },
    ogretannin   = { cost = 1, evade = 1, block = 2, icon = ICONS .. "INV_Potion_08" },
    marbles      = { cost = 1, chill = 4, draw = 1, icon = ICONS .. "INV_Misc_Ammo_Bullet_01" },
    bigmojo      = { cost = 2, venom = 2, turns = 3, draw = 1, icon = ICONS .. "INV_Potion_12" },
    jujupower    = { cost = 1, fury = 6, icon = ICONS .. "INV_Misc_MonsterScales_11" },
    trollsweat   = { cost = 1, icon = ICONS .. "INV_Potion_15", rollTable = {
        { hurt = 2, draw = 1 }, { mend = 5 }, { mend = 5 }, { block = 6 }, { block = 6 }, { attack = 9 } } },
}
-- A class's two cards in the deck you start with (with four Strikes and four Guards: attack, block, ability)
D.CLASS = {
    WARRIOR = { "shieldwall", "execute" }, PALADIN = { "seal", "judgement" }, HUNTER = { "aimedshot", "pet" },
    ROGUE = { "backstab", "evasion" }, PRIEST = { "shield", "renew" }, SHAMAN = { "bolt", "stoneskin" },
    MAGE = { "fireball", "frostnova" }, WARLOCK = { "lifetap", "shadowbolt" }, DRUID = { "bearform", "rejuv" },
}
D.STARTER = { "strike", "strike", "strike", "strike", "guard", "guard", "guard", "guard" }

-- The creature sets: the creatures that earn them (tid: the game's creature type; murlocs by their name), and their
-- three cards, common to rare
D.SETS = {
    { key = "pack", tid = 1, cards = { "wolfpack", "spider", "raptor" } },
    { key = "dragon", tid = 2, cards = { "whelps", "scales", "drake" } },
    { key = "demon", tid = 3, cards = { "imp", "voidwalker", "infernal" } },
    { key = "elemental", tid = 4, cards = { "spark", "waterspirit", "storm" } },
    { key = "giant", tid = 5, cards = { "stomp", "bulk", "colossus" } },
    { key = "scourge", tid = 6, cards = { "ghoul", "plague", "souldrain" } },
    { key = "bandit", tid = 7, cards = { "blade", "pickpocket", "warbanner", "shank" }, ranks = { 1, 2, 3, 2 } },
    { key = "murloc", tid = 7, murloc = true, cards = { "tidehunter", "oracle", "warleader", "tiderenew", "tidestream" },
      ranks = { 1, 2, 3, 2, 2 } },
    { key = "goblin", tid = 9, cards = { "rocket", "shredder", "sapper", "firebomb" }, ranks = { 1, 2, 3, 2 } },
    -- the Goblin suit's commerce: for now earned as the goblin set is, by defeating mechanical foes (ranks: 1 at
    -- D.COMMON defeats, 2 at D.UNCOMMON, 3 at D.RARE or an elite); docs/tinderbox/mercenaries.md gives each its own
    -- source later (the goblin towns' standing, the Exchange)
    { key = "trade", tid = 9, words = "goblin", cards = { "mrglcoin", "caravan", "bribe", "plunder", "bruiser",
        "charter", "boom", "crash", "blackmarket", "payday" }, ranks = { 1, 1, 1, 1, 1, 2, 2, 2, 2, 3 } },
    -- odd goods, each earned by defeating its own kind (D.KILL_CARDS)
    { key = "goods", tid = 7, cards = { "trollsweat" } },
}
D.SET_OF = {}
D.CREATURE = {}            -- every creature card, in set order (the cards brought to the draft)
for _, set in ipairs(D.SETS) do
    for i, key in ipairs(set.cards) do
        D.SET_OF[key] = set
        D.CARDS[key].rank = set.ranks and set.ranks[i] or i
        D.CREATURE[#D.CREATURE + 1] = key
    end
end
D.MARKET_CARDS = D.CREATURE   -- (what a Black Market can sell: every card brought to a draft)

-- Mercenary bands: kinds of lesser creatures, each a few cards for your own deck (docs/tinderbox/mercenaries.md).
-- Common cards (the bands, and more later) are half a deck at most (D.CleanCore); bands may mix, but Kin only
-- counts a card's own band, so one band does more. A band's cards are earned by defeating its kind, as the
-- Field Guide counts them (need: defeats for each card in turn); its kind is told by name (D.KIN_WORDS)
D.BANDS = {
    { key = "kobold", cards = { "tunneler", "miner", "geomancer", "candletrade", "prospector", "candle", "net",
      "tunnelcurse" }, need = { 3, 3, 5, 10, 15, 25, 10, 10 } },
    { key = "gnoll", cards = { "runt", "gnollbrute", "rally", "packleader", "mauler", "hoggercharge", "gnollshout" },
      need = { 3, 3, 5, 10, 15, 25, 10 } },
    { key = "trogg", cards = { "splinter", "troggdigger", "throwrock", "troggbrute", "earthcaller", "stonevault",
      "troggwall" }, need = { 3, 3, 5, 10, 15, 25, 10 } },
}
D.BAND_OF, D.BAND_CARDS = {}, {}
for _, band in ipairs(D.BANDS) do
    for i, key in ipairs(band.cards) do
        D.BAND_OF[key] = band
        D.CARDS[key].need = band.need[i]
        D.BAND_CARDS[#D.BAND_CARDS + 1] = key
    end
end
-- Everyday goods: common cards as the bands' are (in their list, after them: a deck's code stays as it was), each
-- earned by defeating so many of the kind that carries it
D.GOODS = {
    { key = "murloceye", kind = "murloc", need = 10 }, { key = "gnollpaw", kind = "gnoll", need = 10 },
    { key = "largecandle", kind = "kobold", need = 10 }, { key = "worgheart", kind = "worg", need = 15 },
    { key = "bloodtusk", kind = "troll", need = 15 }, { key = "marbles", kind = "kobold", need = 15 },
    { key = "jujupower", kind = "furbolg", need = 15 }, { key = "bigmojo", kind = "troll", need = 25 },
    { key = "ogretannin", kind = "ogre", need = 25 },   -- (2026-12-16, the user: any of the people, never one clan)
}
for _, good in ipairs(D.GOODS) do
    D.BAND_OF[good.key] = { key = good.kind, goods = true }
    D.CARDS[good.key].need = good.need
    D.BAND_CARDS[#D.BAND_CARDS + 1] = good.key
end
-- What a murloc is called, in the game's languages (a murloc is a humanoid: its name tells it from the rest)
D.MURLOC_WORDS = { "murloc", "múrloc", "мурлок", "멀록", "鱼人", "魚人" }
-- A kind's name in the game's languages, as a creature's name holds it (lower case)
D.KIN_WORDS = {
    murloc = D.MURLOC_WORDS,
    kobold = { "kobold", "kóbold", "кобольд", "코볼트", "狗头人", "狗頭人" },
    gnoll = { "gnoll", "гнолл", "놀 ", "豺狼人" },
    trogg = { "trogg", "трогг", "트로그", "穴居人" },
    troll = { "troll ", "тролль", "트롤", "食人妖",
              (GetLocale and GetLocale() ~= "zhTW") and "巨魔" or nil },   -- (in zhTW 巨魔 is an ogre)
    worg = { "worg ", "ворг ", "워그", "座狼" },
    ogre = { "ogre", "oger", "ogro", "огр", "오우거", "食人魔", (GetLocale and GetLocale() == "zhTW") and "巨魔" or nil },
    furbolg = { "furbolg", "fúrbolg", "фурболг", "퍼볼그", "熊怪" },
}
-- Kinds whose names don't say what they are, hand-gathered (the game's English names: clans and places)
D.KIN_NAMES = {
    gnoll = { "riverpaw ", "mosshide ", "shadowhide ", "redridge mongrel", "redridge poacher", "redridge brute",
              "redridge mystic", "redridge basher", "redridge alpha", "redridge thrasher", "hogger" },
    kobold = { "tunnel rat " },
    trogg = { "rockjaw ", "stonesplinter ", "stonevault " },
    troll = { "bloodscalp ", "skullsplitter ", "witherbark ", "vilebranch ", "frostmane ", "sandfury ", "atal'ai ",
              "smolderthorn ", "mossflayer ", "gurubashi ", "hakkari ", "darkspear " },
    ogre = { "gordok ", "gordunni ", "dunemaul ", "crushridge ", "boulderfist ", "dustbelcher ", "firegut ",
             "dreadmaul ", "mo'grosh ", "stonemaul ", "splinter fist ", "krol'dok ", "mok'nathal " },
    furbolg = { "winterfall ", "timbermaw ", "thistlefur ", "foulweald ", "gnarlpine ", "blackwood ", "deadwood " },
}
-- Where a card comes from (docs/tinderbox/mercenaries.md, Sources): only the game's own record of you (defeats,
-- reputation, quests, level), never another HUD game's. KILL_CARDS: defeats of a kind (told by name, as a band's
-- are), so many for the card. Standing: the goblin towns' (Booty Bay, Gadgetzan, Ratchet, Everlook), the card's
-- rank reached at Friendly, Honored or Revered with any of them, read from the game's own reputation
D.KILL_CARDS = { mrglcoin = { kind = "murloc", need = 5 }, trollsweat = { kind = "troll", need = 10 } }
D.GOBLIN_TOWNS = { 21, 369, 470, 577 }
D.STANDING_FOR = { 5, 6, 7 }           -- (Friendly, Honored, Revered: a rank 1, 2, 3 card)

---------------------------------------------------------------------------
-- The class road: a class's forty cards, earned in this order by playing (Embers), the first ones from the start.
-- Only the Paladin's so far; the other classes keep their two.
---------------------------------------------------------------------------
D.ROAD = {
    ROGUE = { "backstab", "evasion", "sinister", "eviscerate", "stealth", "ambush", "gouge", "sliceanddice",
              "instantpoison", "kick", "sprint", "cheapshot", "feint", "garrote", "rupture", "distract", "sap",
              "cripplingpoison", "hemorrhage", "coldblood", "vanish", "kidney", "ghostly", "riposte", "deadlypoison",
              "exposearmor", "blind", "premeditation", "preparation", "relentless", "elusiveness", "bladeflurry",
              "opportunity", "sealfate", "ruthlessness", "adrenaline", "lethality", "murder", "vilepoisons",
              "masterdeception" },
    DRUID = { "bearform", "rejuv", "wrath", "maul", "regrowth", "catform", "claw", "moonfire", "growl", "rake",
              "demoroar", "thorns", "dash", "bash", "insectswarm", "markwild", "ferociousbite", "barkskin", "prowl",
              "entangling", "swipe", "faeriefire", "tigersfury", "feralcharge", "shred", "frenzied", "swiftmend",
              "innervate", "starfire", "healingtouch", "rip", "moonkin", "pounce", "naturesgrasp", "hibernate",
              "ravage", "tranquility", "giftwild", "rebirth", "hurricane" },
    MAGE = { "fireball", "frostnova", "frostbolt", "fireblast", "arcaneint", "frostarmor", "counterspell", "scorch",
             "blink", "manashield", "conecold", "arcaneexplosion", "slowfall", "magearmor", "polymorph", "fireward",
             "frostward", "amplify", "dampen", "shoot", "removecurse", "managem", "frostbite", "icearmor",
             "detectmagic", "flamestrike", "arcanepower", "blizzard", "coldsnap", "conjurefood", "evocation",
             "missiles", "blastwave", "winterschill", "presence", "iceblock", "icebarrier", "arcanebrill",
             "combustion", "pyroblast" },
    PRIEST = { "shield", "renew", "smite", "flashheal", "swpain", "fortitude", "fade", "mindflay", "curedisease",
               "mindblast", "heal", "innerfire", "fearward", "holyfire", "mindsoothe", "touchweak", "dispel",
               "psychicscream", "elunesgrace", "prayerhealing", "holynova", "shadowguard", "silence", "innerfocus",
               "manaburn", "shadowprot", "vampiric", "desperateprayer", "greaterheal", "lightwell", "starshards",
               "devouring", "hexweakness", "powerinfusion", "shadowform", "spiritredemption", "prayerfort",
               "divinespirit", "shackle", "mindcontrol" },
    HUNTER = { "pet", "aimedshot", "freezingtrap", "arcaneshot", "serpentsting", "aspecthawk", "disengage",
               "raptorstrike", "huntersmark", "concussive", "explosivetrap", "multishot", "petwolf", "feedpet",
               "wingclip", "aspectmonkey", "mendpet", "scorpid", "immolationtrap", "petboar", "rapidfire", "flare",
               "tranq", "frosttrap", "scattershot", "aspectcheetah", "mongoose", "deterrence", "intimidation", "viper",
               "petcat", "counterattack", "entrapment", "aspectwild", "trueshot", "feigndeath", "bestialwrath",
               "spiritbond", "wyvern", "volley" },
    SHAMAN = { "bolt", "stoneskin", "searing", "healingstream", "earthshock", "ghostwolf", "lightningshield",
               "rockbiter", "frostshock", "sentry", "lesserwave", "flameshock", "earthbind", "grounding",
               "stoneclaw", "purge", "healingwave", "strengthearth", "magma", "frostbrand", "totemicrecall",
               "chainlightning", "windfurytotem", "flametongue", "naturesswift", "ancestralspirit", "chainheal",
               "manaspring", "firenova", "elementalmastery", "totemicfocus", "windfuryweapon", "reincarnation",
               "graceofair", "stormstrike", "totemicmastery", "manatide", "bloodlust", "earthelemental",
               "fireelemental" },
    PALADIN = { "seal", "judgement", "divineshield", "flash", "devotion", "hoj", "divineprot", "crusader",
                "holyshock", "purify", "retribution", "sacrifice", "seallight", "fury", "holylight", "might",
                "turnundead", "salvation", "concentration", "reckoning", "sealwisdom", "blessinglight", "freedom",
                "consecration", "protection", "sealjustice", "hammerwrath", "sanctuary", "favor", "exorcism",
                "holyshield", "sanctity", "repentance", "sealcommand", "intervention", "wisdom", "redemption",
                "holywrath", "kings", "layonhands" },
}
D.FREE = 3              -- road cards yours from the start
D.CORE_MIN = 10         -- cards in your own deck at least (the core of it; the draft's cards come on top)
D.CORE_MAX = 20         -- and at most
D.CORE = D.CORE_MIN     -- (the old name)
D.COPIES = { common = 4, rare = 2, once = 1 }   -- copies of a class card in it at most: by its rarity

-- How many copies of a card a deck may hold: a common card (cost 0-2) four, a rare one (cost 3 and more) two, a
-- once-a-match card one; Strikes and Guards as many as the deck holds
function D.MostCopies(key)
    local c = D.CARDS[key]
    if not c then return 0 end
    if key == "strike" or key == "guard" then return D.CORE_MAX end
    if c.exhaust then return D.COPIES.once end
    return c.cost >= 3 and D.COPIES.rare or D.COPIES.common
end

-- The Embers a card of the road takes, after the free ones: the first few come quickly
function D.RoadCost(n)
    if n <= D.FREE then return 0 end
    local i = n - D.FREE
    return math.min(i, 5) * 2 + math.max(0, i - 5) * 3
end

-- A card's role in a deck: "attack", "block" (any defence) or "ability"
function D.Role(key)
    local c = D.CARDS[key]
    if not c then return "ability" end
    if (c.attack or 0) > 0 or c.roll or c.reckon or c.judge then return "attack" end
    if (c.block or 0) > 0 or c.evade or c.dodge or c.counter or c.immune or c.spikes then return "block" end
    return "ability"
end

-- The cards a deck can hold: Strike, Guard, the class's road, then every band's cards. A deck travels as one
-- character a card: its class cards first, then "_" and its band cards, each counted in its own list (62 at most)
local CODE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
local function ClassCodes(class)
    local list = { "strike", "guard" }
    for _, key in ipairs(D.ROAD[class or ""] or D.CLASS[class or ""] or {}) do list[#list + 1] = key end
    return list
end
function D.Codes(class)
    local list = ClassCodes(class)
    for _, key in ipairs(D.BAND_CARDS) do list[#list + 1] = key end
    return list
end

function D.CoreCode(class, core)
    local codes, out, band = ClassCodes(class), {}, {}
    for _, key in ipairs(core or {}) do
        local list, into = codes, out
        if D.BAND_OF[key] then list, into = D.BAND_CARDS, band end
        for i, k in ipairs(list) do
            if k == key then into[#into + 1] = CODE:sub(i, i); break end
        end
    end
    return table.concat(out) .. (#band > 0 and ("_" .. table.concat(band)) or "")
end

function D.DecodeCore(class, text)
    local codes, out = ClassCodes(class), {}
    local mine, band = (text or ""):match("^([^_]*)_?(.*)$")
    for _, part in ipairs({ { mine or "", codes }, { band or "", D.BAND_CARDS } }) do
        for ch in part[1]:gmatch("%w") do
            local i = CODE:find(ch, 1, true)
            if i and part[2][i] then out[#out + 1] = part[2][i] end
        end
    end
    return out
end

-- A core as the rules take it: cards of that class (or Strikes and Guards), no more copies than allowed, at most
-- D.CORE_MAX; short of D.CORE_MIN, Strikes and Guards fill it
function D.CleanCore(class, core)
    local allowed, out, n = {}, {}, {}
    for _, key in ipairs(D.Codes(class)) do allowed[key] = true end
    for _, key in ipairs(core or {}) do
        local c = D.CARDS[key]
        if allowed[key] and c and (n[key] or 0) < D.MostCopies(key) and #out < D.CORE_MAX then
            out[#out + 1] = key
            n[key] = (n[key] or 0) + 1
        end
    end
    local fill = 0
    while #out < D.CORE_MIN do
        out[#out + 1] = fill % 2 == 0 and "strike" or "guard"
        fill = fill + 1
    end
    -- common cards: half the deck at most (the last ones over it become Strikes and Guards). The class cards come
    -- first, then the common ones, as a deck travels (D.CoreCode)
    local class, common = {}, {}
    for _, key in ipairs(out) do
        if D.Group(key) == "common" and #common < math.floor(#out / 2) then common[#common + 1] = key
        elseif D.Group(key) == "common" then
            class[#class + 1] = fill % 2 == 0 and "strike" or "guard"
            fill = fill + 1
        else class[#class + 1] = key end
    end
    for _, key in ipairs(common) do class[#class + 1] = key end
    return class
end

---------------------------------------------------------------------------
-- The three kinds of card, by where they go (docs/tinderbox/deck.md): "class" (Strike, Guard, your class's road:
-- your own deck, your class only), "common" (the mercenary bands: your own deck, any class), "draft" (the creature
-- sets and the Goblin trade: brought to each match's draft)
---------------------------------------------------------------------------
D.GROUPS = { "class", "common", "draft" }
function D.Group(key)
    if D.SET_OF[key] then return "draft" end
    if D.BAND_OF[key] then return "common" end
    return "class"
end

-- A deck's kinds: { class = n, common = n, draft = n, all = n }
function D.Shares(list)
    local n = { class = 0, common = 0, draft = 0, all = 0 }
    for _, key in ipairs(list or {}) do
        local g = D.Group(key)
        n[g], n.all = n[g] + 1, n.all + 1
    end
    return n
end

-- How many of the draft's cards a deck can take: a quarter of the match deck at most, the class cards still half of
-- it, D.BRING at most
function D.DraftRoom(core)
    local n = D.Shares(core)
    return math.max(0, math.min(D.BRING, math.floor(n.all / 3), 2 * n.class - n.all))
end

-- The core you start with: four Strikes, four Guards and the class's two
function D.StartCore(class)
    local out = {}
    for i, key in ipairs(D.STARTER) do out[i] = key end
    for _, key in ipairs(D.CLASS[class or ""] or { "strike", "guard" }) do out[#out + 1] = key end
    return out
end

-- A player's deck: their core (D.StartCore's without one), and the cards they took in the draft
function D.Deck(class, drafted, core)
    local deck = {}
    local list = (core and core ~= "") and D.CleanCore(class, D.DecodeCore(class, core)) or D.StartCore(class)
    for i, key in ipairs(list) do deck[i] = key end
    for _, key in ipairs(drafted or {}) do
        if D.CARDS[key] then deck[#deck + 1] = key end
    end
    return deck
end

---------------------------------------------------------------------------
-- Names and words
---------------------------------------------------------------------------
local NAMES = {
    strike = "Strike", guard = "Guard",
    wolfpack = "Wolf Pack", spider = "Venom Spider", raptor = "Raptor Rush", whelps = "Whelp Swarm",
    scales = "Dragon Scales", drake = "Black Drake", imp = "Imp", voidwalker = "Voidwalker", infernal = "Infernal",
    spark = "Wild Spark", waterspirit = "Water Spirit", storm = "Living Storm", stomp = "Giant's Stomp",
    bulk = "Mountain's Bulk", colossus = "Stone Colossus", ghoul = "Risen Ghoul", plague = "Plague Cloud",
    souldrain = "Soul Drain", blade = "Bandit's Blade", pickpocket = "Pickpocket", warbanner = "Warlord's Banner",
    tidehunter = "Murloc Tidehunter", oracle = "Murloc Oracle", warleader = "Murloc Warleader",
    rocket = "Goblin Rocket", shredder = "Shredder", sapper = "Sapper Charge",
    petwolf = "Wolf Companion", petboar = "Boar Companion", petcat = "Cat Companion",
    mrglcoin = "Mrglcoin", caravan = "Caravan", charter = "Trade Charter", boom = "Gadgetzan Boom",
    crash = "Market Crash", bribe = "Bribe", blackmarket = "Black Market", plunder = "Plunder",
    bruiser = "Goblin Bruiser", payday = "Pay Day",
    tunneler = "Kobold Tunneler", miner = "Kobold Miner", geomancer = "Kobold Geomancer", candletrade = "Candle Trade",
    prospector = "Kobold Prospector", candle = "You No Take Candle!", runt = "Gnoll Runt", gnollbrute = "Gnoll Brute",
    packleader = "Gnoll Packleader", rally = "Rally the Pack", mauler = "Gnoll Mauler", hoggercharge = "Hogger's Charge",
    splinter = "Stonesplinter Trogg", troggdigger = "Trogg Tunneler", throwrock = "Throw Rock", troggbrute = "Trogg Brute",
    earthcaller = "Trogg Earthcaller", stonevault = "Stonevault Rush",
    net = "Net", tunnelcurse = "Curse of the Tunnel", tidestream = "Healing Stream", shank = "Sinister Shank",
    firebomb = "Firebomb",
    murloceye = "Murloc Eye", gnollpaw = "Gnoll Paw", largecandle = "Large Candle", worgheart = "Discolored Worg Heart",
    bloodtusk = "Bloodscalp Tusk", ogretannin = "Ogre Tannin", marbles = "Bag of Marbles", bigmojo = "Flask of Big Mojo",
    jujupower = "Juju Power", trollsweat = "Troll Sweat",
}
D.NAMES = NAMES
-- (the names through L, so each is translated: the list in one place)
local SAID = {
    L["Strike"], L["Guard"], L["Wolf Pack"], L["Venom Spider"], L["Raptor Rush"], L["Whelp Swarm"], L["Dragon Scales"],
    L["Black Drake"], L["Imp"], L["Voidwalker"], L["Infernal"], L["Wild Spark"], L["Water Spirit"], L["Living Storm"],
    L["Giant's Stomp"], L["Mountain's Bulk"], L["Stone Colossus"], L["Risen Ghoul"], L["Plague Cloud"], L["Soul Drain"],
    L["Bandit's Blade"], L["Pickpocket"], L["Warlord's Banner"], L["Murloc Tidehunter"], L["Murloc Oracle"],
    L["Murloc Warleader"], L["Goblin Rocket"], L["Shredder"], L["Sapper Charge"], L["Wolf Companion"],
    L["Boar Companion"], L["Cat Companion"], L["Mrglcoin"], L["Caravan"], L["Trade Charter"], L["Gadgetzan Boom"],
    L["Market Crash"], L["Bribe"], L["Black Market"], L["Plunder"], L["Goblin Bruiser"], L["Pay Day"],
    L["Kobold Tunneler"], L["Kobold Miner"], L["Kobold Geomancer"], L["Candle Trade"], L["Kobold Prospector"],
    L["You No Take Candle!"], L["Gnoll Runt"], L["Gnoll Brute"], L["Gnoll Packleader"], L["Rally the Pack"],
    L["Gnoll Mauler"], L["Hogger's Charge"], L["Stonesplinter Trogg"], L["Trogg Tunneler"], L["Throw Rock"],
    L["Trogg Brute"], L["Trogg Earthcaller"], L["Stonevault Rush"], L["Net"], L["Curse of the Tunnel"],
    L["Healing Stream"], L["Sinister Shank"], L["Firebomb"], L["Murloc Eye"], L["Gnoll Paw"], L["Large Candle"],
    L["Discolored Worg Heart"], L["Bloodscalp Tusk"], L["Ogre Tannin"], L["Bag of Marbles"], L["Flask of Big Mojo"],
    L["Juju Power"], L["Troll Sweat"],
}
local SAID_OF = {}
do
    local order = { "strike", "guard", "wolfpack", "spider", "raptor", "whelps", "scales", "drake", "imp", "voidwalker",
        "infernal", "spark", "waterspirit", "storm", "stomp", "bulk", "colossus", "ghoul", "plague", "souldrain", "blade",
        "pickpocket", "warbanner", "tidehunter", "oracle", "warleader", "rocket", "shredder", "sapper", "petwolf",
        "petboar", "petcat", "mrglcoin", "caravan", "charter", "boom", "crash", "bribe", "blackmarket", "plunder",
        "bruiser", "payday", "tunneler", "miner", "geomancer", "candletrade", "prospector", "candle", "runt",
        "gnollbrute", "packleader", "rally", "mauler", "hoggercharge", "splinter", "troggdigger", "throwrock",
        "troggbrute", "earthcaller", "stonevault", "net", "tunnelcurse", "tidestream", "shank", "firebomb",
        "murloceye", "gnollpaw", "largecandle", "worgheart", "bloodtusk", "ogretannin", "marbles", "bigmojo",
        "jujupower", "trollsweat" }
    for i, key in ipairs(order) do SAID_OF[key] = SAID[i] end
end

-- A card's name: the game's own for a class card
function D.Name(key)
    local c = D.CARDS[key]
    if not c then return "?" end
    if c.spell then
        local name
        if C_Spell and C_Spell.GetSpellName then
            local ok, n = pcall(C_Spell.GetSpellName, c.spell)
            if ok and type(n) == "string" then name = n end
        end
        if not name and GetSpellInfo then
            local ok, n = pcall(GetSpellInfo, c.spell)
            if ok and type(n) == "string" then name = n end
        end
        return name or c.name
    end
    return SAID_OF[key] or NAMES[key] or key
end

function D.Icon(key)
    local c = D.CARDS[key]
    if not c then return nil end
    if c.spell and GetSpellTexture then
        local ok, icon = pcall(GetSpellTexture, c.spell)
        if ok and icon then return icon end
    end
    return c.icon
end

-- What a card does, in words: a keyword line first (Seal, Aura, Lasting; Holy, Spell), then what it does
local JUDGED = {
    seal = function(j) return L["Judged: %d attack"]:format(j.attack) end,
    crusader = function(j) return L["Judged: %d attack; your attacks do %d more this turn"]:format(j.attack, j.crusade) end,
    seallight = function(j) return L["Judged: mend %d"]:format(j.mend) end,
    sealwisdom = function(j) return L["Judged: +%d energy, draw %d"]:format(j.energy, j.draw) end,
    sealjustice = function(j) return L["Judged: %d attack; they lose %d energy next turn"]:format(j.attack, j.daze) end,
    sealcommand = function(j) return L["Judged: %d attack"]:format(j.attack) end,
}

-- now: { attack, block } as the card would do if played this moment (D.Preview). Where that is not what is printed
-- on it, the number is written as it stands now, in green when it is more and in red when it is less
D.MORE, D.LESS = "|cff0f7a1e", "|cffb3171c"       -- (on a card's parchment)
local function Now(line, printed, now)
    if not (now and printed and now ~= printed) then return line end
    local shown = (now > printed and D.MORE or D.LESS) .. now .. "|r"
    local out, n = line:gsub("%f[%d]" .. printed .. "%f[%D]", function() return shown end, 1)
    return n > 0 and out or line
end

function D.Text(key, now)
    local c = type(key) == "table" and key or D.CARDS[key]      -- (or a card's own fields: a die face's)
    if not c then return "" end
    local parts = {}
    local function Add(s) parts[#parts + 1] = s end
    if c.rollTable then                                   -- (a die picks: each face's effect, faces alike together)
        Add(L["Roll a die:"])
        local i = 1
        while i <= 6 do
            local words = D.Text(c.rollTable[i]):gsub("\n", ", ")
            local j = i
            while j < 6 and D.Text(c.rollTable[j + 1]):gsub("\n", ", ") == words do j = j + 1 end
            Add(("%s: %s"):format(i == j and tostring(i) or (i .. "-" .. j), words))
            i = j + 1
        end
    end
    local TOTEM = { earth = L["Earth Totem"], fire = L["Fire Totem"], water = L["Water Totem"], air = L["Air Totem"] }
    if c.seal then Add(L["Seal"]) elseif c.aspect then Add(L["Aspect"]) elseif c.form then Add(L["Form"])
    elseif c.totem then Add(TOTEM[c.totem]) elseif c.weapon then Add(L["Weapon"])
    elseif c.armor then Add(L["Armor"]) elseif c.aura then Add(L["Aura"])
    elseif c.pet then Add(L["Pet"]) elseif c.trap then Add(L["Trap"]) elseif c.coat then Add(L["Poison"])
    elseif c.banner then Add(L["Lasting"]) end
    if c.finisher then Add(L["Finisher: spends your combo points"]) end
    if c.shock then Add(L["Shock: one a turn"]) end
    if c.holy then Add(L["Holy"]) elseif c.shadow then Add(L["Shadow"])
    elseif c.school == "fire" then Add(L["Fire"]) elseif c.school == "frost" then Add(L["Frost"])
    elseif c.school == "arcane" then Add(L["Arcane"]) elseif c.magic then Add(L["Spell"]) end
    if c.pay and c.pay.coin then Add(L["Pay %d coin"]:format(c.pay.coin)) end   -- (what it takes, before what it does)
    if c.pay and c.pay.finds then Add(L["Pay %d find"]:format(c.pay.finds)) end
    local before = #parts
    if c.finish then Add(L["%d attack, or %d against a Stronghold at %d or less"]:format(c.attack, c.finish, c.finish))
    elseif c.reckon then Add(L["%d attack for each hit you took last time"]:format(c.reckon))
    elseif c.multi then Add(L["%d swings of %d"]:format(c.multi, c.attack))
    elseif c.command then
        Add(c.commandX and L["Your pet swings now, double"] or L["Your pet swings now, %d more"]:format(c.command))
    elseif c.roll then
        Add(c.roll == 1 and L["Roll a die: %d attack and what it shows"]:format(c.attack or 0)
            or L["Roll %d dice: their total in attack"]:format(c.roll))
    elseif c.perTotem then Add(L["%d attack, +%d for each of your totems"]:format(c.attack, c.perTotem))
    elseif c.pierce then Add(L["%d attack, through %d of their block"]:format(c.attack, c.pierce))
    elseif c.burn then Add(L["%d attack that goes through all block"]:format(c.attack))
    elseif c.opener then Add(L["%d attack; only as the first card of your turn"]:format(c.attack))
    elseif c.perPoint then Add(L["%d attack, +%d for each combo point"]:format(c.attack or 0, c.perPoint))
    elseif c.needsStealth and (c.attack or 0) > 0 then Add(L["%d attack; only from Stealth"]:format(c.attack))
    elseif c.pack then Add(L["%d attack, %d more after another attack card this turn"]:format(c.attack, c.pack))
    elseif c.kin then
        local kin = { kobold = L["%d attack, %d more for each other Kobold played before it this turn"],
                      gnoll = L["%d attack, %d more for each other Gnoll played before it this turn"] }
        Add((kin[c.tribe] or L["%d attack, %d more for each other Murloc played before it this turn"]):format(c.attack, c.kin))
    elseif c.kinMatch then
        Add(L["%d attack, %d more for each Gnoll you played before it this match"]:format(c.attack, c.kinMatch))
    elseif c.attack and c.attack > 0 then Add(L["%d attack"]:format(c.attack)) end
    if #parts > before and now and not c.roll and not c.multi and not c.reckon and not c.command then
        parts[#parts] = Now(parts[#parts], c.attack, now.attack)
    end
    if c.element and c.elementUp then
        local with = { earth = L["With an Earth totem out: %d more"], fire = L["With a Fire totem out: %d more"],
                       water = L["With a Water totem out: %d more"], air = L["With an Air totem out: %d more"] }
        Add(with[c.element]:format(c.elementUp))
    end
    if c.cp then Add(c.cp == 1 and L["+1 combo point"] or L["+%d combo points"]:format(c.cp)) end
    if c.pointVenom then
        Add(L["Poison %d, +%d for each combo point, for %d turns"]:format(c.venom or 0, c.pointVenom, c.turns or 1))
    end
    if c.pointChill then Add(L["Their next attack does %d less for each combo point"]:format(c.pointChill)) end
    if c.pointPierce then Add(L["Your swings this turn go through %d block for each combo point"]:format(c.pointPierce)) end
    if c.pointLasts then Add(L["For 1 turn, +1 for each combo point"]) end
    if c.coat then Add(L["Your attack cards' hits poison %d for 2 turns"]:format(c.coat)) end
    if c.poisonUp then Add(L["Your poisons do %d more"]:format(c.poisonUp)) end
    if c.flurry then Add(L["Your attack cards swing again for %d"]:format(c.flurry)) end
    if c.cpUp then Add(L["Your attack cards give %d more combo point"]:format(c.cpUp)) end
    if c.finUp then Add(L["Your finishers do %d more"]:format(c.finUp)) end
    if c.finKeep then Add(L["Your finishers keep %d combo point"]:format(c.finKeep)) end
    if c.finEnergy then Add(L["Your finishers give %d energy"]:format(c.finEnergy)) end
    if c.stealthUp then Add(L["Your Stealth attacks do %d more"]:format(c.stealthUp)) end
    if c.combo then Add(L["%d more for each attack card before it this turn"]:format(c.combo)) end
    if c.formUp then
        local up = c.formUp
        local form = D.Name(up.form)
        if up.attack then Add(L["In %s: %d more"]:format(form, up.attack)) end
        if up.mend then Add(L["In %s: mend %d more"]:format(form, up.mend)) end
    end
    if c.school and not c.form then
        local again = { fire = L["After a Fire card: %d more"]:format(1),
                        frost = L["After a Frost card: their next attack does %d less"]:format(2),
                        arcane = L["After an Arcane card: draw %d"]:format(1) }
        if again[c.school] then Add(again[c.school]) end
    end
    if c.multi and c.pierce then Add(L["Each through %d of their block"]:format(c.pierce)) end
    if c.sting then Add(L["Poisons %d for %d turns when it hits"]:format(c.sting, c.stingTurns or 3)) end
    if c.bane == "WARLOCK" then Add(L["%d more against a Warlock"]:format(c.baneUp)) end
    if c.judge then
        Add(L["Judge your Seal: it acts, and stays"])
        Add(L["No Seal: %d attack"]:format(c.bare or 3))
    end
    if c.chill and c.chill >= 99 then Add(L["Their next attack does nothing"])
    elseif c.chill and c.block then
        Add(Now(L["%d block, and their next attack does %d less"]:format(c.block, c.chill), c.block, now and now.block))
    elseif c.kinBlock then
        Add(Now(L["%d block, %d more for each other Trogg played before it this turn"]:format(c.block, c.kinBlock),
            c.block, now and now.block))
    elseif c.kinMatchBlock then
        Add(Now(L["%d block, %d more for each Trogg you played before it this match"]:format(c.block, c.kinMatchBlock),
            c.block, now and now.block))
    elseif c.block then Add(Now(L["%d block"]:format(c.block), c.block, now and now.block))
    elseif c.chill then Add(L["Their next attack does %d less"]:format(c.chill)) end
    if c.perTotemMend then Add(L["Mend %d, +%d for each of your totems"]:format(c.mend or 0, c.perTotemMend))
    elseif c.mend then Add(L["Mend %d"]:format(c.mend)) end
    if c.recall then
        Add(L["Your totems leave play: mend %d and %d energy for each"]:format(c.recallMend or 0, c.recallEnergy or 0))
    end
    if c.totemCheap then Add(L["Your totems cost %d less"]:format(c.totemCheap)) end
    if c.totemUp then Add(L["Your totems do %d more each turn"]:format(c.totemUp)) end
    if c.counterEach then Add(L["The next spell on you misses, each turn"]) end
    if c.sharpen then Add(L["Your attacks do %d more"]:format(c.sharpen)) end
    if c.harden then Add(L["Your block cards give %d more"]:format(c.harden)) end
    if c.heal then Add(L["Mend %d at your turn's start"]:format(c.heal)) end
    if c.lasts then Add(L["For %d turns"]:format(c.lasts)) end
    if c.each then Add(L["%d attack at your turn's start"]:format(c.each)) end
    if c.bleed then Add(L["Its swings poison %d for 2 turns"]:format(c.bleed)) end
    if c.trap == "freeze" then Add(L["Their next attack does nothing"])
    elseif c.trap == "explode" then Add(L["Their next attack: they lose %d"]:format(4))
    elseif c.trap == "immolate" then Add(L["Their next attack: they burn %d for %d turns"]:format(3, 2))
    elseif c.trap == "frost" then Add(L["Their next attack: %d less, and %d energy less next turn"]:format(2, 1))
    elseif c.trap == "snare" then Add(L["Their next attack: %d energy less next turn"]:format(2))
    elseif c.trap == "root" then Add(L["Their next attack: %d less, and %d energy less next turn"]:format(3, 1)) end
    if c.attackBlock then Add(L["Your attack cards also give %d block"]:format(c.attackBlock)) end
    if c.magicUp then Add(L["Your spells do %d more"]:format(c.magicUp)) end
    if c.shadowUp then Add(L["Your Shadow cards do %d more"]:format(c.shadowUp)) end
    if c.holyTax then Add(L["Your Holy cards cost %d more"]:format(c.holyTax)) end
    if c.focus then Add(L["Your next card costs 0"]) end
    if c.dullTurn then Add(L["Attacks on you do %d less this turn"]:format(c.dullTurn)) end
    if c.pierceTurn then Add(L["Your swings this turn go through %d block"]:format(c.pierceTurn)) end
    if c.mark then Add(L["Your attacks do %d more this turn"]:format(c.mark)) end
    if c.stealth then Add(L["Stealth: until you attack or are hit"]) end
    if c.sure then Add(L["Your swings can't miss this turn"]) end
    if c.rapid then Add(L["Your next %d attack cards this turn cost 0"]:format(c.rapid)) end
    if c.petUp then Add(L["Your pet swings %d harder"]:format(c.petUp)) end
    if c.petSharpen then Add(L["Your pet swings %d harder"]:format(c.petSharpen)) end
    if c.evadeEach then Add(L["Evade %d at your turn's start"]:format(c.evadeEach)) end
    if c.strip then Add(L["Removes their newest card in play"]) end
    if c.ward then Add(L["%d block at your turn's start"]:format(c.ward)) end
    if c.keep then Add(L["Your block no longer falls away"]) end
    if c.kinSharpen then
        Add((c.tribe == "kobold" and L["Your Kobolds do %d more"] or L["Your Murlocs do %d more"]):format(c.kinSharpen))
    end
    if c.kinHarden then Add(L["Your Troggs give %d more block"]:format(c.kinHarden)) end
    if c.findsEach then Add(L["Gain %d find at your turn's start"]:format(c.findsEach)) end
    if c.orders then Add(L["Your attacks this turn do %d more for each Gnoll played before it"]:format(c.orders)) end
    if c.hurl then Add(L["Turn all your block into attack"]) end
    if c.tax then Add(L["Their next card costs %d more"]:format(c.tax)) end
    if c.findRoll then Add(L["If you hold a find, spend it: roll each die twice and keep the best"]) end
    if c.cheap then Add(L["Your 0-1 cost attacks do %d more"]:format(c.cheap)) end
    if c.lightMend then Add(L["Your hits mend you %d"]:format(c.lightMend)) end
    if c.firstDraw then Add(L["Your first attack each turn draws %d"]:format(c.firstDraw)) end
    if c.chillOn then Add(L["Your attacks weaken their next attack by %d"]:format(c.chillOn)) end
    if c.echo then Add(L["Your 2+ cost attacks swing again for %d"]:format(c.echo)) end
    if c.holyUp then Add(L["Holy cards and Judgements do %d more"]:format(c.holyUp)) end
    if c.dull then Add(L["Attacks on you do %d less"]:format(c.dull)) end
    if c.thorns then Add(L["Attackers take %d per hit"]:format(c.thorns)) end
    if c.spikes then Add(L["Attackers take %d per hit this turn"]:format(c.spikes)) end
    if c.steady then Add(L["You can't be dazed or chilled"]) end
    if c.mana then Add(L["+%d energy each turn"]:format(c.mana)) end
    if c.seal and c.judged and JUDGED[key] then Add(JUDGED[key](c.judged)) end
    if c.evade then Add(L["The next attack on you misses"]) end
    if c.dodge then Add(L["The next %d melee attacks on you miss"]:format(c.dodge)) end
    if c.counter then Add(L["The next spell on you misses"]) end
    if c.immune then Add(L["Every attack on you misses this turn"]) end
    if c.saves then Add(L["If your Stronghold falls, it stays at 1"]) end
    if c.fury then Add(L["Your next attack does %d more"]:format(c.fury)) end
    if c.free then Add(L["Your next attack is full strength again"]) end
    if c.cleanse then Add(L["Ends your poison"]) end
    if c.redeem then Add(L["Your last once-a-match card back to your hand"]) end
    if c.hurt and c.energy then Add(L["Your Stronghold loses %d; you gain %d energy"]:format(c.hurt, c.energy))
    elseif c.hurt then Add(L["Your Stronghold loses %d"]:format(c.hurt)) end
    if c.both then Add(L["The next card you play this turn gives its attack as block and its block as attack too"]) end
    if c.shatter then Add(L["Smashes all their block first"]) end
    if c.venom and not c.pointVenom then
        Add(L["Their Stronghold loses %d at the start of each of their next %d turns"]:format(c.venom, c.turns))
    end
    if c.daze then Add(L["They start their next turn with %d energy less"]:format(c.daze)) end
    if c.surge then Add(L["You start your next turn with %d energy more"]:format(c.surge)) end
    if c.hold then Add(L["This block stays through the start of your next turn"]) end
    if c.gain and c.gain.coin then Add(L["Gain %d coin"]:format(c.gain.coin)) end
    if c.kinFind then
        Add(L["Gain %d find, %d more for each other Kobold played before it this turn"]:format(c.gain and c.gain.finds or 0,
            c.kinFind))
    elseif c.gain and c.gain.finds then Add(L["Gain %d find"]:format(c.gain.finds)) end
    if c.coinDie then Add(L["Roll a die of %d: gain that much coin, or lose 1 on a 1"]:format(c.coinDie)) end
    if c.income then Add(L["Gain %d coin at your turn's start"]:format(c.income)) end
    if c.market == 0 then Add(L["Market crash: no income for anyone for %d turns"]:format(c.marketTurns or D.MARKET_TURNS))
    elseif c.market then
        Add(L["Market boom: both players' income x%d for %d turns"]:format(c.market, c.marketTurns or D.MARKET_TURNS))
    end
    if c.plunder then Add(L["Take up to %d of their coin"]:format(c.plunder)) end
    if c.ruin then Add(L["They lose up to %d coin"]:format(c.ruin)) end
    if c.buy then Add(L["Take a random card from the market into your hand"]) end
    if c.hireAll then
        Add(L["For every %d coin you hold, pay them: take a random card from the market into your hand"]:format(c.hireAll))
    end
    if c.kinDraw then Add(L["Draw %d card, %d more after another Murloc this turn"]:format(c.draw, c.kinDraw))
    elseif c.draw then Add(L["Draw %d card"]:format(c.draw)) end
    if c.raise then Add(L["Your last discarded card comes back to your hand"]) end
    if c.leech then Add(L["Your Stronghold mends what it deals"]) end
    if c.steal then Add(L["Plays a random card of their deck for you, free"]) end
    if c.exhaust then Add(L["Once a match"]) end
    if type(key) == "string" and D.BAND_OF[key] and D.BAND_OF[key].goods and c.tribe == "murloc" then
        Add(L["Counts as a Murloc"])
    end
    if type(key) == "string" and D.Kept(key) then Add(L["Kept between turns"]) end
    return table.concat(parts, "\n")
end

-- Does it stay in your hand when your turn ends? A card says so (kept = true, or false), and without a word the ones
-- that wait for something else do: Stealth, combo points, your pet, their Stronghold low enough
function D.Kept(key)
    local c = D.CARDS[key]
    if not c then return false end
    if c.kept ~= nil then return c.kept end
    return (c.needsStealth or c.finisher or c.command or c.finish) and true or false
end

---------------------------------------------------------------------------
-- Your collection: the creature cards you earned
---------------------------------------------------------------------------
local WORTH = { elite = 3, rare = 5, rareelite = 5, worldboss = 10, boss = 10 }   -- (as the Field Guide counts)
local function Worth(e)
    if e.boss then return WORTH.boss end
    return WORTH[e.class or ""] or 1
end
local function Ranked(e)
    return e.boss or (e.class and e.class ~= "normal" and e.class ~= "trivial" and e.class ~= "minus")
end

local function Kin(name, kind)
    if type(name) ~= "string" then return false end
    local low = name:lower() .. " "
    for _, w in ipairs(D.KIN_WORDS[kind] or {}) do
        if low:find(w, 1, true) then return true end
    end
    for _, w in ipairs(D.KIN_NAMES[kind] or {}) do
        if low:sub(1, #w) == w then return true end
    end
    return false
end

-- Your best standing with the goblin towns, as the game keeps it (1 Hated to 8 Exalted; 0 when it can't say)
function D.GoblinStanding()
    local best = 0
    for _, id in ipairs(D.GOBLIN_TOWNS) do
        local at
        if C_Reputation and C_Reputation.GetFactionDataByID then
            local ok, data = pcall(C_Reputation.GetFactionDataByID, id)
            if ok and type(data) == "table" then at = tonumber(data.reaction) end
        end
        if not at and GetFactionInfoByID then
            local ok, _, _, standing = pcall(GetFactionInfoByID, id)
            if ok then at = tonumber(standing) end
        end
        if at and at > best then best = at end
    end
    return best
end


local function Murloc(name) return Kin(name, "murloc") end
D.IsMurloc, D.IsKin = Murloc, Kin

function D.Who()
    return (ns.Inventory and ns.Inventory.Me and ns.Inventory.Me()) or "?"
end

local function CleanCollection(old)
    local out = {}
    for who, c in pairs(type(old) == "table" and old or {}) do
        if type(who) == "string" and type(c) == "table" then
            local owned, bring = {}, {}
            for key, at in pairs(type(c.owned) == "table" and c.owned or {}) do
                if (D.SET_OF[key] or D.BAND_OF[key]) and tonumber(at) then owned[key] = tonumber(at) end
            end
            for _, key in ipairs(type(c.bring) == "table" and c.bring or {}) do
                if owned[key] and #bring < D.BRING then bring[#bring + 1] = key end
            end
            local core
            if type(c.core) == "table" then
                core = {}
                for _, key in ipairs(c.core) do
                    if type(key) == "string" and D.CARDS[key] and #core < D.CORE_MAX then core[#core + 1] = key end
                end
            end
            out[who] = { owned = owned, bring = bring, embers = math.max(0, math.floor(tonumber(c.embers) or 0)),
                         core = core, day = type(c.day) == "string" and c.day or nil }
        end
    end
    return out
end
ns.RegisterSaved("cardCollection", CleanCollection)

function D.Mine()
    local db = ns.db
    if type(db.cardCollection) ~= "table" then db.cardCollection = {} end
    local me = D.Who()
    local c = db.cardCollection[me]
    if not c then c = { owned = {}, bring = {}, embers = 0 }; db.cardCollection[me] = c end
    c.embers = c.embers or 0
    return c
end

---------------------------------------------------------------------------
-- Embers: what every match gives, and the class cards they earn
---------------------------------------------------------------------------
D.EMBERS = { dummy = 1, dummyWin = 2, player = 2, playerWin = 3, firstWin = 2 }

function D.Embers() return D.Mine().embers or 0 end

-- A road card is yours at its Embers, or at its Embers plus D.ROAD_LEVEL in levels (level 11 for 2 Embers, 60 for
-- 51), read from the game: so time in the world earns the road too, and a lost save loses none of it. Nil past
-- level 60 (those cards take Embers)
D.ROAD_LEVEL = 9
function D.RoadLevel(i)
    local need = D.RoadCost(i)
    if need == 0 or need + D.ROAD_LEVEL > 60 then return nil end
    return need + D.ROAD_LEVEL
end
local function MyLevel()
    local ok, level = pcall(UnitLevel, "player")
    return ok and tonumber(level) or 0
end

-- How many of the class's road cards are yours (all of a class without a road)
function D.Unlocked(class, embers)
    local road = D.ROAD[class or ""]
    if not road then return #(D.CLASS[class or ""] or {}) end
    embers = embers or D.Embers()
    local level, n = MyLevel(), 0
    for i = 1, #road do
        if D.RoadCost(i) <= embers or (D.RoadLevel(i) or 99) <= level then n = i end
    end
    return n
end

-- Is this class card yours? (Strikes and Guards always are)
function D.OwnsClassCard(class, key)
    if key == "strike" or key == "guard" then return true end
    if D.BAND_OF[key] then return D.Owns(key) end                -- (a band's card: earned by defeating its kind)
    local road = D.ROAD[class or ""]
    if not road then
        for _, k in ipairs(D.CLASS[class or ""] or {}) do if k == key then return true end end
        return false
    end
    local n = D.Unlocked(class)
    for i = 1, n do if road[i] == key then return true end end
    return false
end

-- Your core for this class: the one you built (cards still yours), or the one you start with
function D.MyCore(class)
    local saved = D.Mine().core
    if type(saved) ~= "table" or #saved == 0 then return D.StartCore(class) end
    local list = {}
    for _, key in ipairs(saved) do
        if D.OwnsClassCard(class, key) then list[#list + 1] = key end
    end
    return D.CleanCore(class, list)
end

function D.SetCore(list)
    local c = D.Mine()
    c.core = {}
    for i, key in ipairs(list or {}) do if i <= D.CORE_MAX then c.core[i] = key end end
end

-- How a core splits: attack, block, ability
function D.Shape(list)
    local n = { attack = 0, block = 0, ability = 0 }
    for _, key in ipairs(list or {}) do
        local role = D.Role(key)
        n[role] = n[role] + 1
    end
    return n
end

-- A match played to its end: the Embers it gives (none for a match given up), and the cards they earn.
-- Returns the Embers and the new cards' keys
function D.Award(class, won, bot, gaveUp)
    local c = D.Mine()
    if gaveUp then return 0, {} end
    local gain = bot and (won and D.EMBERS.dummyWin or D.EMBERS.dummy) or (won and D.EMBERS.playerWin or D.EMBERS.player)
    local today = date and date("%Y-%m-%d") or nil
    if won and today and c.day ~= today then
        c.day = today
        gain = gain + D.EMBERS.firstWin
    end
    local before = D.Unlocked(class, c.embers)
    c.embers = c.embers + gain
    local after = D.Unlocked(class, c.embers)
    local new = {}
    local road = D.ROAD[class or ""]
    if road then
        for i = before + 1, after do
            new[#new + 1] = road[i]
            ns.Say(L["New Tinderbox card: %s."]:format(D.Name(road[i])))
        end
    end
    return gain, new
end

-- A road card not yours yet: the goal, never the card ("Earn 12 Embers", "7 / 12")
function D.RoadGoal(class, key)
    local road = D.ROAD[class or ""] or {}
    for i, k in ipairs(road) do
        if k == key then
            local need, level = D.RoadCost(i), D.RoadLevel(i)
            local goal = level and L["Earn %d Embers, or reach level %d"]:format(need, level) or L["Earn %d Embers"]:format(need)
            return goal, ("%d / %d"):format(math.min(D.Embers(), need), need)
        end
    end
    return "", ""
end

-- Embers to the next road card (nil: all of them are yours)
function D.NextCard(class)
    local road = D.ROAD[class or ""]
    if not road then return nil end
    local n = D.Unlocked(class)
    if n >= #road then return nil end
    return D.RoadCost(n + 1) - D.Embers(), road[n + 1]
end

-- What this character did to a set's creatures: the defeats (by what each counts for), and whether an elite, a
-- rare or a boss was among them
function D.Progress(set)
    local journal = ns.db and ns.db.journal
    local beasts = type(journal) == "table" and type(journal.beasts) == "table" and journal.beasts or {}
    local char = type(journal) == "table" and type(journal.chars) == "table" and journal.chars[D.Who()]
    local kills = type(char) == "table" and type(char.kills) == "table" and char.kills or {}
    local worth, ranked = 0, false
    for key, n in pairs(kills) do
        local e = beasts[key]
        n = tonumber(n) or 0
        if type(e) == "table" and n > 0 and e.tid == set.tid
            and (set.tid ~= 7 or Murloc(e.name) == (set.murloc == true)) then
            worth = worth + n * Worth(e)
            if Ranked(e) then ranked = true end
        end
    end
    return worth, ranked
end

-- What this character did to a band's kind: its defeats, whatever the creature's type (a gnoll is a humanoid)
function D.BandProgress(band)
    local journal = ns.db and ns.db.journal
    local beasts = type(journal) == "table" and type(journal.beasts) == "table" and journal.beasts or {}
    local char = type(journal) == "table" and type(journal.chars) == "table" and journal.chars[D.Who()]
    local kills = type(char) == "table" and type(char.kills) == "table" and char.kills or {}
    local n = 0
    for key, k in pairs(kills) do
        local e = beasts[key]
        if type(e) == "table" and (tonumber(k) or 0) > 0 and Kin(e.name, band.key) then n = n + tonumber(k) end
    end
    return n
end

-- Has this card been earned by now? (true, or false and how far: defeats so far, defeats it takes)
function D.Earns(key)
    local kill = D.KILL_CARDS[key]
    if kill then
        local n = D.BandProgress({ key = kill.kind })
        if n >= kill.need then return true end
        return false, n, kill.need
    end
    if D.SET_OF[key] and D.SET_OF[key].key == "trade"
        and D.GoblinStanding() >= D.STANDING_FOR[D.CARDS[key].rank or 1] then
        return true
    end
    local band = D.BAND_OF[key]
    if band then
        local n = D.BandProgress(band)
        if n >= D.CARDS[key].need then return true end
        return false, n, D.CARDS[key].need
    end
    local set, c = D.SET_OF[key], D.CARDS[key]
    if not set then return false end
    local worth, ranked = D.Progress(set)
    local need = c.rank == 1 and D.COMMON or (c.rank == 2 and D.UNCOMMON or D.RARE)
    if worth >= need or (c.rank == 3 and ranked) then return true end
    return false, worth, need
end

-- Cards earned since the last look: kept, and told in chat. The new ones
function D.Collect(quiet)
    local mine = D.Mine()
    local new = {}
    local all = {}
    for _, key in ipairs(D.CREATURE) do all[#all + 1] = key end
    for _, key in ipairs(D.BAND_CARDS) do all[#all + 1] = key end
    for _, key in ipairs(all) do
        if not mine.owned[key] and D.Earns(key) then
            mine.owned[key] = time and time() or 0
            new[#new + 1] = key
        end
    end
    if not quiet then
        for _, key in ipairs(new) do
            ns.Say(L["New Tinderbox card: %s."]:format(D.Name(key)))
        end
    end
    return new
end

function D.Owns(key) return D.Mine().owned[key] ~= nil end

function D.Bringing() return D.Mine().bring end

-- Bring a card to the draft, or leave it at home. true when it is brought now
function D.Bring(key)
    local mine = D.Mine()
    for i, k in ipairs(mine.bring) do
        if k == key then table.remove(mine.bring, i); return false end
    end
    if not D.Owns(key) or #mine.bring >= D.BRING then return false end
    mine.bring[#mine.bring + 1] = key
    return true
end

-- What earns a card, in words
local SET_WORDS = {
    pack = L["beasts"], dragon = L["dragonkin"], demon = L["demons"], elemental = L["elementals"], giant = L["giants"],
    scourge = L["undead"], bandit = L["humanoids"], murloc = L["murlocs"], goblin = L["mechanical foes"],
}
D.SET_WORDS = SET_WORDS

function D.HowToEarn(key)
    local set, c = D.SET_OF[key], D.CARDS[key]
    if not set then return "" end
    if D.KILL_CARDS[key] then return (D.Goal(key)) end
    local worth = D.Progress(set)
    local words = SET_WORDS[set.words or set.key] or set.key
    if c.rank == 3 then
        return L["Earned by defeating an elite, a rare or a boss among the %s, or %d of them (%d so far)"]:format(
            words, D.RARE, worth)
    end
    return L["Earned by defeating %d %s (%d so far)"]:format(c.rank == 1 and D.COMMON or D.UNCOMMON, words, worth)
end

-- A card not earned yet, as its face shows it: the goal that earns it and how far along you are ("Defeat 25
-- beasts", "12 / 25"), and nothing of the card itself
local BAND_WORDS = { kobold = L["kobolds"], gnoll = L["gnolls"], trogg = L["troggs"], murloc = L["murlocs"],
    troll = L["trolls"], worg = L["worgs"], ogre = L["ogres"], furbolg = L["furbolgs"] }
local function StandingName(id)
    local name = _G and _G["FACTION_STANDING_LABEL" .. id]
    return type(name) == "string" and name ~= "" and name or ({ [5] = "Friendly", [6] = "Honored", [7] = "Revered" })[id]
end
local Goal
function D.Goal(key)
    local kill = D.KILL_CARDS[key]
    if kill then
        local n = D.BandProgress({ key = kill.kind })
        return L["Defeat %d %s"]:format(kill.need, SET_WORDS[kill.kind] or BAND_WORDS[kill.kind] or kill.kind),
            ("%d / %d"):format(math.min(n, kill.need), kill.need)
    end
    local goal, progress = Goal(key)
    local set = D.SET_OF[key]
    if set and set.key == "trade" then                       -- (or the goblin towns' standing)
        goal = goal .. "\n" .. L["Or: %s with a goblin town"]:format(StandingName(D.STANDING_FOR[D.CARDS[key].rank or 1]))
    end
    return goal, progress
end
function Goal(key)
    local band = D.BAND_OF[key]
    if band then
        local n, need = D.BandProgress(band), D.CARDS[key].need
        return L["Defeat %d %s"]:format(need, BAND_WORDS[band.key] or band.key), ("%d / %d"):format(math.min(n, need), need)
    end
    local set, c = D.SET_OF[key], D.CARDS[key]
    if not set then return "", nil end
    local worth = D.Progress(set)
    local words = SET_WORDS[set.words or set.key] or set.key
    if c.rank == 3 then
        return L["Defeat an elite, rare or boss among the %s, or %d of them"]:format(words, D.RARE),
            ("%d / %d"):format(math.min(worth, D.RARE), D.RARE)
    end
    local need = c.rank == 1 and D.COMMON or D.UNCOMMON
    return L["Defeat %d %s"]:format(need, words), ("%d / %d"):format(math.min(worth, need), need)
end

-- (the defeats come in as the Field Guide counts them: look again after each fight)
local events = CreateFrame("Frame")
events:SetScript("OnEvent", ns.Protect(function()
    C_Timer.After(2, function()
        if ns.db then D.Collect() end
    end)
end))
pcall(events.RegisterEvent, events, "PLAYER_REGEN_ENABLED")
pcall(events.RegisterEvent, events, "UPDATE_FACTION")            -- (a goblin town's standing reached)

-- ControllerCam HUD: the steps the well-known profession levelling guides take, for The Mentor (Levelling.lua).
-- Made by docs/levelling/make_guides.py from docs/levelling/<profession>.json; change those, not this file.
-- For each profession, by skill: the recipe the guides use (p: what it makes, s: its spell), how many crafts
-- (n), how many one makes (m), the skill it needs (at), where it is learned when not at a trainer, its
-- reagents (r: item, count, ...), and the guides' alternatives, each with why you might pick it. Where the
-- guides level by gathering: { from, to, gather = what to gather }.

local ADDON = ...
local ns = ControllerCamHUD.ns            -- the HUD's own namespace: this file is one of its modules (Modules.lua)

ns.LevelGuides = {
    alchemy = {
        { 1, 15, p = 5997, n = 17, at = 1, r = { 765, 2, 8925, 1 }, name = "Elixir of Minor Defense" },
        { 15, 60, p = 2454, n = 45, at = 15, r = { 2449, 1, 765, 1, 8925, 1 }, name = "Elixir of Minor Strength", alts = {
            { p = 3382, n = 45, at = 15, r = { 2447, 1, 2449, 2, 8925, 1 }, name = "Minor Troll's Blood Elixir", lo = 15, hi = 60, why = { "useful" } } } },
        { 60, 90, p = 2458, n = 32, at = 50, r = { 2449, 2, 2447, 1, 8925, 1 }, name = "Elixir of Minor Fortitude", alts = {
            { p = 2456, n = 38, at = 40, r = { 785, 2, 2447, 1, 8925, 1 }, name = "Minor Rejuvenation Potion", lo = 60, hi = 90, why = { "useful" } } } },
        { 90, 120, p = 3383, n = 30, at = 90, r = { 785, 1, 2450, 2, 8925, 1 }, name = "Elixir of Wisdom" },
        { 120, 140, p = 3385, s = 3173, n = 20, at = 120, r = { 785, 1, 3820, 1, 8925, 1 }, name = "Lesser Mana Potion" },
        { 140, 160, p = 3389, n = 21, at = 130, r = { 3355, 1, 3820, 1, 8925, 1 }, name = "Elixir of Lesser Defense" },
        { 160, 185, p = 3827, n = 25, at = 160, r = { 3820, 1, 3356, 1, 3372, 1 }, name = "Mana Potion", alts = {
            { p = 3825, n = 20, at = 165, r = { 3355, 1, 3821, 1, 3372, 1 }, name = "Elixir of Lesser Fortitude", lo = 165, hi = 185, why = { "useful" } } } },
        { 185, 205, p = 8949, s = 11449, n = 20, at = 185, r = { 3820, 1, 3821, 1, 8925, 1 }, name = "Elixir of Agility", alts = {
            { p = 8951, s = 11450, n = 10, at = 195, r = { 3355, 1, 3821, 1, 3372, 1 }, name = "Elixir of Defense", lo = 195, hi = 205, why = { "other" } } } },
        { 205, 230, p = 8956, n = 25, at = 205, r = { 4625, 1, 3821, 1, 8925, 1 }, name = "Oil of Immolation", alts = {
            { p = 6149, n = 21, at = 205, r = { 3358, 1, 3821, 1, 8925, 1 }, name = "Greater Mana Potion", lo = 205, hi = 225, why = { "sells" } } } },
        { 230, 235, p = 9154, s = 11460, n = 5, at = 230, r = { 8831, 1, 8925, 1 }, name = "Draught of Detect Undead", alts = {
            { p = 12190, n = 5, at = 230, r = { 8831, 3, 8925, 1 }, name = "Dreamless Sleep Potion", lo = 230, hi = 235, why = { "useful" } } } },
        { 235, 245, p = 9179, n = 10, at = 235, r = { 8839, 1, 3358, 1, 8925, 1 }, name = "Elixir of Greater Intellect", alts = {
            { p = 9155, n = 10, at = 235, r = { 8839, 1, 3821, 1, 8925, 1 }, name = "Arcane Elixir", lo = 235, hi = 245, why = { "useful" } } } },
        { 245, 260, p = 9187, s = 11467, n = 16, at = 240, r = { 8838, 1, 3821, 1, 8925, 1 }, name = "Elixir of Greater Agility" },
        { 260, 275, p = 13443, s = 17553, n = 15, at = 260, learn = "vendor", r = { 8838, 2, 8839, 2, 8925, 1 }, name = "Superior Mana Potion" },
        { 275, 300, p = 20002, n = 45, at = 275, learn = "vendor", r = { 13463, 2, 13464, 1, 8925, 1 }, name = "Greater Dreamless Sleep Potion", alts = {
            { p = 20007, n = 45, at = 275, learn = "vendor", r = { 13463, 1, 13466, 2, 8925, 1 }, name = "Mageblood Elixir", lo = 275, hi = 300, why = { "useful" } } } },
    },
    blacksmithing = {
        { 1, 25, p = 2862, s = 2660, n = 30, at = 1, r = { 2835, 1 }, name = "Rough Sharpening Stone" },
        { 25, 45, p = 3470, s = 3320, n = 22, at = 25, r = { 2835, 2 }, name = "Rough Grinding Stone" },
        { 45, 50, p = 2863, s = 2665, n = 8, at = 40, r = { 2836, 1 }, name = "Coarse Sharpening Stone", alts = {
            { p = 2857, s = 2666, n = 5, at = 45, r = { 2840, 10 }, name = "Runed Copper Belt", why = { "other" } } } },
        { 50, 65, p = 3478, s = 3326, n = 25, at = 50, r = { 2836, 2 }, name = "Coarse Grinding Stone" },
        { 65, 80, p = 2854, n = 15, at = 65, r = { 2840, 10, 3470, 3 }, name = "Runed Copper Bracers", alts = {
            { p = 6338, s = 7818, n = 5, at = 75, r = { 2842, 1, 3470, 2 }, name = "Silver Rod", lo = 75, hi = 80, why = { "cheap" } } } },
        { 80, 95, p = 2865, s = 2668, n = 15, at = 80, r = { 2841, 6 }, name = "Rough Bronze Leggings" },
        { 95, 100, p = 2868, s = 2672, n = 5, at = 95, r = { 2841, 5, 3478, 2 }, name = "Patterned Bronze Bracers" },
        { 100, 115, p = 3486, s = 3337, n = 22, at = 100, r = { 2838, 3 }, name = "Heavy Grinding Stone" },
        { 115, 125, p = 2868, s = 2672, n = 14, at = 95, r = { 2841, 5, 3478, 2 }, name = "Patterned Bronze Bracers" },
        { 125, 130, p = 11128, s = 14379, n = 5, at = 125, r = { 3577, 1, 3478, 2 }, name = "Golden Rod" },
        { 130, 140, p = 3842, s = 3506, n = 10, at = 130, r = { 3575, 8, 3486, 1, 2605, 1 }, name = "Green Iron Leggings" },
        { 140, 160, p = 3835, s = 3501, n = 22, at = 140, r = { 3575, 6, 2605, 1 }, name = "Green Iron Bracers" },
        { 160, 175, p = 6040, s = 7223, n = 16, at = 160, r = { 3859, 5, 3486, 2 }, name = "Golden Scale Bracers" },
        { 175, 180, p = 7966, s = 9920, n = 8, at = 175, r = { 7912, 4 }, name = "Solid Grinding Stone" },
        { 180, 190, p = 7919, s = 9928, n = 10, at = 180, r = { 3860, 6, 4338, 4 }, name = "Heavy Mithril Gauntlet" },
        { 190, 205, p = 7922, s = 9935, n = 15, at = 190, r = { 3859, 14, 3864, 1, 7966, 1 }, name = "Steel Plate Helm", alts = {
            { p = 7919, s = 9928, n = 18, at = 180, r = { 3860, 6, 4338, 4 }, name = "Heavy Mithril Gauntlet", why = { "other" } } } },
        { 205, 225, p = 7931, s = 9961, n = 22, at = 205, r = { 3860, 10, 4338, 6 }, name = "Mithril Coif" },
        { 225, 250, p = 12644, n = 35, at = 225, r = { 12365, 4 }, name = "Dense Grinding Stone", alts = {
            { p = 12404, s = 16641, n = 9, at = 225, r = { 12365, 1 }, name = "Dense Sharpening Stone", lo = 225, hi = 232, why = { "cheap" } } } },
        { 250, 270, p = 12406, s = 16643, n = 20, at = 250, learn = "drop", r = { 12359, 12, 11186, 4 }, name = "Thorium Belt", alts = {
            { p = 12408, s = 16644, n = 15, at = 255, learn = "drop", r = { 12359, 12, 11184, 4 }, name = "Thorium Bracers", lo = 255, hi = 270, why = { "recipe" } } } },
        { 270, 290, p = 12425, s = 16649, n = 22, at = 270, learn = "quest", r = { 12359, 12 }, name = "Imperial Plate Bracers", alts = {
            { p = 12408, s = 16644, n = 18, at = 255, learn = "drop", r = { 12359, 12, 11184, 4 }, name = "Thorium Bracers", lo = 270, hi = 285, why = { "recipe" } } } },
        { 290, 300, p = 12409, s = 16652, n = 12, at = 280, learn = "drop", r = { 12359, 20, 8170, 8, 11185, 4 }, name = "Thorium Boots", alts = {
            { p = 12425, s = 16649, n = 20, at = 270, learn = "quest", r = { 12359, 12 }, name = "Imperial Plate Bracers", lo = 290, hi = 300, why = { "recipe" } } } },
    },
    enchanting = {
        { 1, 10, p = 6218, s = 7421, n = 9, at = 1, r = { 6217, 1, 10940, 1, 10938, 1 }, name = "Runed Copper Rod" },
        { 10, 15, p = 11287, n = 5, at = 10, r = { 4470, 1, 10938, 1 }, name = "Lesser Magic Wand" },
        { 15, 50, s = 7420, n = 38, at = 15, r = { 10940, 1 }, name = "Enchant Chest - Inferior Stamina", alts = {
            { s = 7418, n = 31, at = 20, r = { 10940, 1 }, name = "Enchant Bracer - Inferior Stamina", lo = 20, hi = 50, why = { "other" } } } },
        { 50, 80, s = 7457, n = 31, at = 50, r = { 10940, 3 }, name = "Enchant Bracer - Minor Stamina" },
        { 80, 100, s = 7779, n = 20, at = 80, r = { 10940, 2, 10939, 1 }, name = "Enchant Bracer - Minor Agility" },
        { 100, 101, p = 6339, s = 7795, n = 1, at = 100, r = { 6338, 1, 10940, 6, 10939, 3, 6218, 1 }, name = "Runed Silver Rod" },
        { 101, 115, s = 7779, n = 17, at = 80, r = { 10940, 2, 10939, 1 }, name = "Enchant Bracer - Minor Agility" },
        { 115, 130, s = 13421, n = 15, at = 115, name = "Enchant Cloak - Lesser Protection" },
        { 130, 150, s = 13501, n = 20, at = 130, name = "Enchant Bracer - Lesser Stamina" },
        { 150, 151, p = 11130, s = 13628, n = 1, at = 150, r = { 11128, 1, 5500, 1, 11082, 2, 11083, 2, 6339, 1 }, name = "Runed Golden Rod" },
        { 151, 160, s = 13501, n = 10, at = 130, name = "Enchant Bracer - Lesser Stamina" },
        { 160, 180, s = 13640, n = 20, at = 160, name = "Enchant Chest - Greater Stamina" },
        { 180, 200, s = 13661, n = 20, at = 180, name = "Enchant Bracer - Strength" },
        { 200, 201, p = 11145, s = 13702, n = 1, at = 200, r = { 11144, 1, 7971, 1, 11135, 2, 11137, 2, 11130, 1 }, name = "Runed Truesilver Rod" },
        { 201, 205, s = 13661, n = 4, at = 180, name = "Enchant Bracer - Strength" },
        { 205, 220, s = 13746, n = 15, at = 205, name = "Enchant Cloak - Greater Defense" },
        { 220, 245, s = 13858, n = 25, at = 220, name = "Enchant Chest - Superior Stamina" },
        { 245, 265, s = 13939, n = 20, at = 240, name = "Enchant Bracer - Greater Strength", alts = {
            { p = 20747, s = 25127, n = 15, at = 250, learn = "vendor", r = { 11176, 3, 8831, 2, 8925, 1 }, name = "Lesser Mana Oil", lo = 250, hi = 265, why = { "sells" } } } },
        { 265, 285, s = 20017, n = 20, at = 265, learn = "vendor", name = "Enchant Shield - Greater Stamina" },
        { 285, 300, s = 20015, n = 15, at = 285, learn = "vendor", name = "Enchant Cloak - Superior Defense" },
    },
    engineering = {
        { 1, 30, p = 4357, s = 3918, n = 60, at = 1, r = { 2835, 1 }, name = "Rough Blasting Powder" },
        { 30, 50, p = 4359, s = 3922, n = 30, at = 30, r = { 2840, 1 }, name = "Handful of Copper Bolts" },
        { 50, 51, p = 6219, s = 7430, n = 1, at = 50, r = { 2840, 6 }, name = "Arclight Spanner" },
        { 51, 75, p = 4360, s = 3923, n = 30, at = 30, r = { 4357, 2, 4359, 1 }, name = "Rough Copper Bomb" },
        { 75, 90, p = 4364, s = 3929, n = 20, at = 75, r = { 2836, 1 }, name = "Coarse Blasting Powder" },
        { 90, 100, p = 4365, s = 3931, n = 12, at = 75, r = { 4364, 1, 2589, 1 }, name = "Coarse Dynamite" },
        { 100, 110, p = 4404, s = 3973, n = 10, at = 90, r = { 2842, 1 }, name = "Silver Contact" },
        { 110, 125, p = 4371, s = 3938, n = 15, at = 105, r = { 2841, 2 }, name = "Bronze Tube" },
        { 125, 135, p = 4377, s = 3945, n = 50, at = 125, r = { 2838, 1 }, name = "Heavy Blasting Powder" },
        { 135, 145, p = 4406, s = 3978, n = 13, at = 110, r = { 4371, 1, 1206, 1 }, name = "Standard Scope" },
        { 145, 150, p = 4375, s = 3942, n = 17, at = 125, r = { 2841, 2, 2592, 1 }, name = "Whirring Bronze Gizmo" },
        { 150, 160, p = 4382, s = 3953, n = 17, at = 145, r = { 2841, 2, 2319, 1, 2592, 1 }, name = "Bronze Framework" },
        { 160, 175, p = 4384, s = 3955, n = 15, at = 150, r = { 4382, 1, 4375, 1, 4377, 2, 2592, 2 }, name = "Explosive Sheep" },
        { 175, 176, p = 10498, s = 12590, n = 1, at = 175, r = { 3859, 4 }, name = "Gyromatic Micro-Adjustor" },
        { 176, 185, p = 10505, s = 12585, n = 60, at = 175, r = { 7912, 2 }, name = "Solid Blasting Powder" },
        { 185, 195, p = 4390, n = 16, at = 175, r = { 3575, 1, 4377, 1, 4306, 1 }, name = "Iron Grenade" },
        { 195, 200, p = 10559, s = 12589, n = 5, at = 195, r = { 3860, 3 }, name = "Mithril Tube" },
        { 200, 215, p = 10560, s = 12591, n = 20, at = 200, r = { 3860, 1, 4338, 1, 10505, 1 }, name = "Unstable Trigger" },
        { 215, 235, p = 10561, s = 12599, n = 40, at = 215, r = { 3860, 3 }, name = "Mithril Casing", alts = {
            { p = 10514, n = 28, m = 3, at = 215, r = { 10561, 1, 10560, 1, 10505, 1 }, name = "Mithril Frag Bomb", lo = 215, hi = 235, why = { "other" } } } },
        { 235, 250, p = 10562, s = 12619, n = 15, m = 4, at = 235, r = { 10561, 2, 10560, 1, 10505, 2 }, name = "Hi-Explosive Bomb" },
        { 250, 255, p = 15992, s = 19788, n = 20, at = 250, r = { 12365, 2 }, name = "Dense Blasting Powder" },
        { 255, 260, p = 10562, s = 12619, n = 5, m = 4, at = 235, r = { 10561, 2, 10560, 1, 10505, 2 }, name = "Hi-Explosive Bomb" },
        { 260, 285, p = 15994, s = 19791, n = 25, at = 260, learn = "vendor", r = { 12359, 3, 14047, 1 }, name = "Thorium Widget", alts = {
            { p = 15993, n = 20, m = 3, at = 260, learn = "vendor", r = { 15994, 1, 12359, 3, 15992, 3, 14047, 3 }, name = "Thorium Grenade", lo = 260, hi = 280, why = { "recipe" } } } },
        { 285, 300, p = 15997, s = 19800, n = 15, at = 285, learn = "drop", r = { 12359, 2, 15992, 1 }, name = "Thorium Shells", alts = {
            { p = 16000, s = 19795, n = 15, at = 275, learn = "vendor", r = { 12359, 6 }, name = "Thorium Tube", lo = 285, hi = 300, why = { "recipe" } } } },
    },
    leatherworking = {
        { 1, 40, p = 2304, n = 41, at = 1, r = { 2318, 1 }, name = "Light Armor Kit", alts = {
            { p = 2318, n = 19, at = 1, r = { 2934, 3 }, name = "Light Leather", lo = 1, hi = 20, why = { "cheap" } } } },
        { 40, 55, p = 4239, n = 15, at = 40, r = { 2318, 3, 2320, 2 }, name = "Embossed Leather Gloves" },
        { 55, 75, p = 4246, n = 25, at = 55, r = { 2318, 6, 2320, 2 }, name = "Fine Leather Belt" },
        { 75, 85, p = 4233, n = 25, at = 75, r = { 4232, 1, 4289, 1 }, name = "Cured Medium Hide" },
        { 85, 100, p = 2313, n = 15, at = 75, r = { 2319, 4, 2320, 1 }, name = "Medium Armor Kit" },
        { 100, 125, p = 4249, n = 25, at = 100, r = { 4246, 1, 4233, 1, 2321, 2, 4340, 1 }, name = "Dark Leather Belt" },
        { 125, 135, p = 4236, n = 22, at = 125, r = { 4235, 1, 4289, 3 }, name = "Cured Heavy Hide" },
        { 135, 150, p = 4265, n = 15, at = 125, r = { 4234, 5, 2321, 1 }, name = "Heavy Armor Kit" },
        { 150, 165, p = 5964, n = 15, at = 150, r = { 4234, 8, 4236, 1, 2321, 2 }, name = "Barbaric Shoulders" },
        { 165, 175, p = 5966, n = 10, at = 165, r = { 4234, 4, 4236, 1, 4291, 1 }, name = "Guardian Gloves" },
        { 175, 190, p = 8173, n = 15, at = 175, r = { 4304, 5, 4291, 1 }, name = "Thick Armor Kit" },
        { 190, 205, p = 8176, n = 16, at = 180, r = { 4304, 5, 4291, 2 }, name = "Nightscape Headband" },
        { 205, 225, p = 8193, n = 20, at = 205, r = { 4304, 12, 4291, 4 }, name = "Nightscape Pants" },
        { 225, 235, p = 15564, n = 10, at = 225, r = { 8170, 5 }, name = "Rugged Armor Kit" },
        { 235, 255, p = 15083, n = 20, at = 235, learn = "vendor", r = { 8170, 8, 2325, 1, 14341, 1 }, name = "Wicked Leather Gauntlets", alts = {
            { p = 15564, n = 15, at = 225, r = { 8170, 5 }, name = "Rugged Armor Kit", lo = 235, hi = 250, why = { "recipe", "cheap" } } } },
        { 255, 275, p = 15086, n = 20, at = 255, learn = "drop", r = { 8170, 12, 2325, 1, 14341, 1 }, name = "Wicked Leather Headband", alts = {
            { p = 15084, n = 19, at = 240, learn = "drop", r = { 8170, 8, 2325, 1, 14341, 1 }, name = "Wicked Leather Bracers", lo = 255, hi = 270, why = { "recipe", "cheap" } },
            { p = 15083, n = 14, at = 235, learn = "vendor", r = { 8170, 8, 2325, 1, 14341, 1 }, name = "Wicked Leather Gauntlets", lo = 255, hi = 265, why = { "recipe" } } } },
        { 275, 300, p = 15088, n = 25, at = 275, learn = "drop", r = { 8170, 14, 2325, 2, 14341, 2 }, name = "Wicked Leather Belt", alts = {
            { p = 15086, n = 27, at = 255, learn = "drop", r = { 8170, 12, 2325, 1, 14341, 1 }, name = "Wicked Leather Headband", lo = 275, hi = 290, why = { "recipe", "cheap" } } } },
    },
    tailoring = {
        { 1, 25, p = 2996, s = 2963, n = 40, at = 1, r = { 2589, 2 }, name = "Bolt of Linen Cloth" },
        { 25, 45, p = 7026, s = 8776, n = 20, at = 15, r = { 2996, 1, 2320, 1 }, name = "Linen Belt" },
        { 45, 55, p = 2580, s = 2397, n = 10, at = 35, r = { 2996, 2, 2320, 3 }, name = "Reinforced Linen Cape" },
        { 55, 70, p = 2997, s = 2964, n = 130, at = 55, r = { 2592, 3 }, name = "Bolt of Woolen Cloth" },
        { 70, 85, p = 4310, n = 15, at = 60, r = { 2997, 3, 2321, 1 }, name = "Heavy Woolen Gloves" },
        { 85, 100, p = 4314, s = 3848, n = 15, at = 85, r = { 2997, 3, 2321, 2 }, name = "Double-stitched Woolen Shoulders", alts = {
            { p = 4310, n = 20, at = 60, r = { 2997, 3, 2321, 1 }, name = "Heavy Woolen Gloves", lo = 85, hi = 100, why = { "other" } } } },
        { 100, 110, p = 4305, s = 3839, n = 160, at = 100, r = { 4306, 4 }, name = "Bolt of Silk Cloth" },
        { 110, 120, p = 4314, s = 3848, n = 12, at = 85, r = { 2997, 3, 2321, 2 }, name = "Double-stitched Woolen Shoulders" },
        { 120, 125, p = 7048, s = 8760, n = 5, at = 120, r = { 4305, 2, 6260, 2, 2321, 1 }, name = "Azure Silk Hood" },
        { 125, 135, p = 7050, s = 8762, n = 10, at = 125, r = { 4305, 3, 2321, 2 }, name = "Silk Headband" },
        { 135, 140, p = 4334, s = 3871, n = 5, at = 135, r = { 4305, 3, 2324, 2, 2321, 1 }, name = "Formal White Shirt" },
        { 140, 145, p = 4339, s = 3865, n = 80, at = 140, r = { 4338, 4 }, name = "Bolt of Mageweave" },
        { 145, 150, p = 4334, s = 3871, n = 7, at = 135, r = { 4305, 3, 2324, 2, 2321, 1 }, name = "Formal White Shirt" },
        { 150, 170, p = 7058, s = 8791, n = 20, at = 150, r = { 4305, 4, 2604, 2, 2321, 2 }, name = "Crimson Silk Vest", alts = {
            { p = 7062, s = 8799, n = 10, at = 160, r = { 4305, 4, 2604, 2, 4291, 2 }, name = "Crimson Silk Pantaloons", lo = 160, hi = 170, why = { "other" } } } },
        { 170, 180, p = 9999, s = 12049, n = 10, at = 170, r = { 4339, 2, 4291, 3 }, name = "Black Mageweave Leggings", alts = {
            { p = 7062, s = 8799, n = 10, at = 160, r = { 4305, 4, 2604, 2, 4291, 2 }, name = "Crimson Silk Pantaloons", lo = 170, hi = 180, why = { "other" } } } },
        { 180, 195, p = 10003, s = 12053, n = 15, at = 180, r = { 4339, 2, 8343, 2 }, name = "Black Mageweave Gloves" },
        { 195, 205, p = 10024, s = 12072, n = 10, at = 190, r = { 4339, 3, 8343, 2 }, name = "Black Mageweave Headband" },
        { 205, 210, p = 14048, s = 18401, n = 190, at = 205, r = { 14047, 4 }, name = "Bolt of Runecloth" },
        { 210, 225, p = 13856, s = 18402, n = 15, at = 210, r = { 14048, 3, 14341, 1 }, name = "Runecloth Belt" },
        { 225, 230, p = 14046, s = 18405, n = 5, at = 215, learn = "vendor", r = { 14048, 5, 8170, 2, 14341, 1 }, name = "Runecloth Bag", alts = {
            { p = 13856, s = 18402, n = 6, at = 210, r = { 14048, 3, 14341, 1 }, name = "Runecloth Belt", lo = 225, hi = 230, why = { "cheap" } } } },
        { 230, 245, p = 13863, s = 18417, n = 15, at = 230, learn = "vendor", r = { 8170, 4, 14048, 4, 14341, 1 }, name = "Runecloth Gloves" },
        { 245, 260, p = 13864, n = 15, at = 235, learn = "vendor", r = { 14048, 4, 8170, 2, 14341, 1 }, name = "Runecloth Boots" },
    },
    cooking = {
        { 1, 50, p = 6290, s = 7751, n = 50, at = 1, learn = "vendor", r = { 6291, 1 }, name = "Brilliant Smallfish", alts = {
            { p = 2679, s = 2538, n = 50, at = 1, r = { 2672, 1 }, name = "Charred Wolf Meat", lo = 1, hi = 50, why = { "other" } },
            { p = 2681, s = 2540, n = 50, at = 1, r = { 769, 1 }, name = "Roasted Boar Meat", lo = 1, hi = 50, why = { "other" } } } },
        { 50, 100, p = 4592, s = 7753, n = 52, at = 50, learn = "vendor", r = { 6289, 1 }, name = "Longjaw Mud Snapper", alts = {
            { p = 2684, s = 2541, n = 52, at = 50, r = { 2673, 1 }, name = "Coyote Steak", lo = 50, hi = 100, why = { "other" } },
            { p = 5525, s = 6499, n = 52, at = 50, r = { 5503, 1, 159, 1 }, name = "Boiled Clams", lo = 50, hi = 100, why = { "other" } },
            { p = 5477, s = 6416, n = 52, at = 50, learn = "quest", r = { 5469, 1, 4536, 1 }, name = "Strider Stew", lo = 50, hi = 100, why = { "other" } },
            { p = 7676, s = 9513, n = 40, at = 60, learn = "quest", r = { 2452, 1, 159, 1 }, name = "Thistle Tea", lo = 60, hi = 100, why = { "useful", "recipe" } } } },
        { 100, 150, p = 4593, s = 7755, n = 52, at = 100, learn = "vendor", r = { 6308, 1 }, name = "Bristle Whisker Catfish", alts = {
            { p = 2687, s = 2546, n = 32, at = 80, r = { 2677, 1, 2678, 1 }, name = "Dry Pork Ribs", lo = 100, hi = 130, why = { "other" } },
            { p = 3665, s = 3376, n = 20, at = 130, learn = "quest", r = { 3685, 1, 2692, 1 }, name = "Curiously Tasty Omelet", lo = 130, hi = 150, why = { "other" } } } },
        { 150, 175, p = 5527, s = 6500, n = 27, at = 150, r = { 5504, 1, 2692, 1 }, name = "Goblin Deviled Clams", alts = {
            { p = 3665, s = 3376, n = 26, at = 130, learn = "quest", r = { 3685, 1, 2692, 1 }, name = "Curiously Tasty Omelet", lo = 150, hi = 175, why = { "other" } } } },
        { 175, 225, p = 8364, s = 20916, n = 52, at = 175, learn = "vendor", r = { 8365, 1 }, name = "Mithril Headed Trout", alts = {
            { p = 4594, s = 7828, n = 27, at = 175, learn = "vendor", r = { 6362, 1 }, name = "Rockscale Cod", lo = 175, hi = 200, why = { "other" } } } },
        { 225, 250, p = 6887, s = 18238, n = 25, at = 225, learn = "vendor", r = { 4603, 1 }, name = "Spotted Yellowtail", alts = {
            { p = 13930, s = 18241, n = 25, at = 225, learn = "vendor", r = { 13758, 1 }, name = "Filet of Redgill", lo = 225, hi = 250, why = { "other" } },
            { p = 18045, s = 22480, n = 25, at = 225, learn = "vendor", r = { 12208, 1, 3713, 1 }, name = "Tender Wolf Steak", lo = 225, hi = 250, why = { "other" } } } },
        { 250, 275, p = 13931, s = 18243, n = 25, at = 250, learn = "vendor", r = { 13759, 1, 159, 1 }, name = "Nightfin Soup", alts = {
            { p = 13932, s = 18244, n = 25, at = 250, learn = "vendor", r = { 13760, 1 }, name = "Poached Sunscale Salmon", lo = 250, hi = 275, why = { "other" } } } },
        { 275, 300, p = 13934, s = 18246, n = 25, at = 275, learn = "vendor", r = { 13893, 1, 2692, 1, 3713, 1 }, name = "Mightfish Steak", alts = {
            { p = 13933, s = 18245, n = 25, at = 275, learn = "vendor", r = { 13888, 1, 159, 1 }, name = "Lobster Stew", lo = 275, hi = 300, why = { "other" } },
            { p = 13935, s = 18247, n = 25, at = 275, learn = "vendor", r = { 13889, 1, 3713, 1 }, name = "Baked Salmon", lo = 275, hi = 300, why = { "other" } } } },
    },
    firstaid = {
        { 1, 40, p = 1251, s = 3275, n = 39, at = 1, r = { 2589, 1 }, name = "Linen Bandage" },
        { 40, 80, p = 2581, s = 3276, n = 40, at = 40, r = { 2589, 2 }, name = "Heavy Linen Bandage" },
        { 80, 115, p = 3530, s = 3277, n = 35, at = 80, r = { 2592, 1 }, name = "Wool Bandage" },
        { 115, 150, p = 3531, s = 3278, n = 35, at = 115, r = { 2592, 2 }, name = "Heavy Wool Bandage" },
        { 150, 180, p = 6450, s = 7928, n = 30, at = 150, r = { 4306, 1 }, name = "Silk Bandage" },
        { 180, 210, p = 6451, s = 7929, n = 30, at = 180, learn = "vendor", r = { 4306, 2 }, name = "Heavy Silk Bandage" },
        { 210, 240, p = 8544, s = 10840, n = 30, at = 210, learn = "vendor", r = { 4338, 1 }, name = "Mageweave Bandage" },
        { 240, 260, p = 8545, s = 10841, n = 20, at = 240, learn = "quest", r = { 4338, 2 }, name = "Heavy Mageweave Bandage" },
        { 260, 290, p = 14529, s = 18629, n = 30, at = 260, learn = "quest", r = { 14047, 1 }, name = "Runecloth Bandage" },
        { 290, 300, p = 14530, s = 18630, n = 10, at = 290, learn = "quest", r = { 14047, 2 }, name = "Heavy Runecloth Bandage" },
    },
    mining = {
        { 1, 65, gather = 2770, name = "Copper Vein", alts = {
            { p = 2840, s = 2657, at = 1, r = { 2770, 1 }, name = "Smelt Copper", why = { "gathered" } } } },
        { 65, 125, gather = 2771, name = "Tin Vein", alts = {
            { gather = 2775, name = "Silver Vein" },
            { p = 3576, s = 3304, at = 65, r = { 2771, 1 }, name = "Smelt Tin", why = { "gathered" } },
            { p = 2841, s = 2659, m = 2, at = 65, r = { 2840, 1, 3576, 1 }, name = "Smelt Bronze", why = { "gathered" } },
            { p = 2842, s = 2658, at = 75, r = { 2775, 1 }, name = "Smelt Silver", why = { "gathered" } } } },
        { 125, 175, gather = 2772, name = "Iron Deposit", alts = {
            { gather = 2776, name = "Gold Vein" },
            { p = 3575, s = 3307, at = 125, r = { 2772, 1 }, name = "Smelt Iron", why = { "gathered" } },
            { p = 3577, s = 3308, at = 155, r = { 2776, 1 }, name = "Smelt Gold", why = { "gathered" } } } },
        { 175, 245, gather = 3858, name = "Mithril Deposit", alts = {
            { gather = 7911, name = "Truesilver Deposit" } } },
        { 245, 300, gather = 10620, name = "Small Thorium Vein", alts = {
            { gather = 10620, name = "Rich Thorium Vein" } } },
    },
}

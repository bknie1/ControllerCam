"""The moments the layout pictures are taken at (tests/layout.py draws them, tests/test_hud_layout.py checks
them), and the pairs of our own elements that are meant to lie over each other.

A scenario is a name, a title, the saved settings it starts from and a function that brings the session to
the moment. To add one, write its function and put a line in SCENARIOS.
"""
from collections import namedtuple

import layout

Scenario = namedtuple("Scenario", "name title profile setup")

# Saved settings a session starts from.
#   yours    the settings the layout was complained about with (read from the saved settings on 2026-11-27):
#            the vertical bars beside the character in place of the player bar, text at 150%, the cast bar at
#            135%, slim gamepad bars, the bars placed for a camera distance of 12.
#   fresh    a new install that said yes to the HUD: the player bar top left, nothing moved.
BASE = "v = 16, enabled = true, asked = true, screenAsked = true, debug = false"
PROFILES = {
    "yours": "{ %s, units = { player = true, target = true, pet = true, focus = true, vertical = true }, "
             "textScale = 1.5, followRef = 12, followZoom = true, castScale = 1.35, bars = true, "
             "barScale = 0.85, healerFrames = 2, padIcons = \"steam\" }" % BASE,
    "fresh": "{ %s }" % BASE,
#   mouse    a fresh install that runs the HUD with mouse and keyboard too (Options: "always")
    "mouse": "{ %s, always = true }" % BASE,
}

# Pairs of OUR elements that are meant to lie over each other, or right beside each other, each with why:
# (one, the other, why).
# Names are as the report prints them; * stands for anything. Nothing goes on this list to make a test pass:
# only what was looked at in the picture and is wanted.
MEANT_TO_OVERLAP = [
    ("vertical", "vpet",
     "the pet's bar is put 5 units beside the vertical bars on purpose (UnitFrames.lua, Place)"),
    ("player", "pet",
     "the pet's bar is hung 7 units under the player bar on purpose (UnitFrames.lua, Place)"),
]

# Overlaps between two of OUR elements that were there when the layout tests were first written
# (2026-11-28), waiting for someone to look at the picture and decide: (scenario, one, the other, what was
# seen). They are not on the list above because nobody has said they are meant. When one is settled (the
# spacing changed, or the pair put on the list above with why) take its line out of here; the test
# test_nothing_waits_for_a_decision tells you when a line has gone stale.
WAITING = [
    ("fishing", "CastBar", "FishGame",
     "the fishing game's fish (48 x 46, FishGame.lua:198) swims over the cast bar's own line and the place "
     "name under it: 48 x 24 units of it. Probably how the game is meant to look (the cast bar is the line "
     "the lure runs along), but nobody has said so"),
    ("flight", "FlightGameLane", "vertical",
     "the flight game's lane takes the middle of the screen (x 363..1173, y 150..528) and the vertical bars "
     "rest inside it (x 453..495, y 351..450) at their idle alpha: a cloud of the lane's scenery drifts over "
     "the whole of them"),
]

SETTLE = 4.0         # seconds: the vertical bars glide to their place (UnitFrames.lua, FOLLOW.rate = 2.5 a second)


# ---------------------------------------------------------------------------
# Pieces of a moment
# ---------------------------------------------------------------------------
def settle(e, seconds=SETTLE):
    e.update(seconds, 0.05)


def zoom(e, distance):
    """The camera at this distance (0: first person), and long enough for what follows it to arrive."""
    e.mock.state.zoom = distance
    settle(e)


def party(e, size=5, own=True):
    """A party of this many, you included. own: the game keeps its party frames hidden (as some clients do in
    the Gamepad UI), so the HUD shows its own; otherwise the HUD's look lies over the game's frames."""
    e.mock.partyHidden = own
    names = ["Taric Lumenshield", "Mirelle", "Brannoch Stonefist", "Ysolde Ashborne"]
    classes = ["MAGE", "HUNTER", "MAGE", "HUNTER"]
    for i in range(1, size):
        e.mock.setUnit("party%d" % i, e.lua.table(
            name=names[i - 1], health=700 + 40 * i, healthMax=1000, power=300, powerMax=500, powerToken="MANA",
            level=40, isPlayer=True, **{"class": classes[i - 1]}))
    e.update(0.6)


def fight(e, hurt=0.6):
    """In a fight and hurt, so your own bars are in full view."""
    e.mock.state.combat = True
    e.mock.fire("PLAYER_REGEN_DISABLED")
    player = e.mock.units.player
    player.health = int(player.healthMax * hurt)
    e.mock.fire("UNIT_HEALTH", "player")
    e.update(0.6)


def target(e):
    e.target(name="Defias Pillager", level=41, combat=True, threat=3, threatPct=100,
             power=200, powerMax=400, powerToken="MANA")
    e.mock.setUnit("targettarget", e.mock.units.player)
    e.update(0.6)


def cast(e, name="Aimed Shot", seconds=3.0):
    now = e.mock.time
    e.mock.units.player.cast = e.lua.table(name=name, start=now * 1000, stop=(now + seconds) * 1000)
    e.mock.fire("UNIT_SPELLCAST_START", "player")
    e.update(1.0)


def pet(e):
    e.mock.setUnit("pet", e.lua.table(name="Humar", health=500, healthMax=800, level=40))
    e.update(0.3)


# ---------------------------------------------------------------------------
# The moments
# ---------------------------------------------------------------------------
def at_rest(e):
    zoom(e, 12)


def at_rest_hurt(e):
    zoom(e, 12)
    pet(e)
    fight(e)


def first_person_solo(e):
    zoom(e, 0)
    pet(e)
    fight(e)


def first_person_party(e, own=True):
    party(e, 5, own)
    zoom(e, 0)
    pet(e)
    fight(e)
    target(e)
    cast(e)


def first_person_party_game_frames(e):
    first_person_party(e, own=False)


def far_party(e, own=True):
    party(e, 5, own)
    zoom(e, 30)
    pet(e)
    fight(e)
    target(e)
    cast(e)


def fishing(e):
    e.mock["items"][6256] = e.lua.table(name="Fishing Pole", **{"class": 2, "sub": 20})
    e.mock["items"][6291] = e.lua.table(name="Raw Brilliant Smallfish", **{"class": 7})
    e.mock.state.mainHand = 6256
    e.mock.spellNames = e.lua.table_from({7620: "Fishing"})
    e.mock.fire("PLAYER_EQUIPMENT_CHANGED", 16)
    e.ns.FishGame.random = lambda: 0.5
    e.ns.FishLog.random = lambda: 0.5
    zoom(e, 12)
    now = e.mock.time                                           # the line is out,
    e.mock.units.player.cast = e.lua.table(name="Fishing", start=now * 1000, stop=(now + 30) * 1000,
                                           channel=True, spellId=7620)
    e.mock.fire("UNIT_SPELLCAST_CHANNEL_START", "player")
    e.update(1.0)
    start = e.g["ControllerCamHUD_Key_FishStart_PAD4"]          # and its game is being played
    if start and start.scripts.OnClick:
        start.scripts.OnClick()
    e.update(1.0)


def mouse_fishing(e):
    """Switched to mouse and keyboard in the game's settings (no reload), fishing: the prompt is clicked."""
    e.mock.setMode("0")
    e.update(1.2)
    e.mock["items"][6256] = e.lua.table(name="Fishing Pole", **{"class": 2, "sub": 20})
    e.mock.state.mainHand = 6256
    e.mock.spellNames = e.lua.table_from({7620: "Fishing"})
    e.mock.fire("PLAYER_EQUIPMENT_CHANGED", 16)
    zoom(e, 12)
    now = e.mock.time                                           # the line is out: hook, or click to cast again
    e.mock.units.player.cast = e.lua.table(name="Fishing", start=now * 1000, stop=(now + 30) * 1000,
                                           channel=True, spellId=7620)
    e.mock.fire("UNIT_SPELLCAST_CHANNEL_START", "player")
    e.update(1.0)


def flight(e):
    e.ns.FlightGame.random = lambda: 0.5
    zoom(e, 12)
    e.mock.takeFlight(e.lua.table_from(["Stormwind, Elwynn", "Booty Bay, Stranglethorn", "Ironforge, Dun Morogh"]),
                      1, 2)
    e.mock.advance(0.6)
    e.update(0.1)
    start = e.g["ControllerCamHUD_Key_FlightStart_PAD4"]        # Y: the flight game
    if start and start.scripts.OnClick:
        start.scripts.OnClick()
    e.update(e.ns.FlightGame.INTRO + 1.5)


SCENARIOS = [
    Scenario("at_rest", "At rest, third person (camera at 12)", "yours", at_rest),
    Scenario("at_rest_hurt", "Third person, in a fight and hurt, with a pet", "yours", at_rest_hurt),
    Scenario("first_person_solo", "First person, solo, in a fight", "yours", first_person_solo),
    Scenario("first_person_party", "First person, party of 5 (the HUD's own party frames), target, casting",
             "yours", first_person_party),
    Scenario("first_person_party_game_frames",
             "First person, party of 5 (our look over the game's party frames), target, casting",
             "yours", first_person_party_game_frames),
    Scenario("far_party", "Camera far out (30), party of 5, target, casting", "yours", far_party),
    Scenario("fishing", "Fishing with a pole, the line out, its game playing", "yours", fishing),
    Scenario("flight", "On a flight, the flight game playing", "yours", flight),
    Scenario("mouse_fishing", "Mouse and keyboard, switched to in play: fishing, the line out", "mouse",
             mouse_fishing),
    Scenario("fresh_first_person_party", "A fresh install: first person, party of 5, target, casting",
             "fresh", first_person_party),
]


def session(scenario, screen=None, game_frames=None):
    """A session brought to the scenario's moment."""
    def setup(e):
        # The game writes a controller's button as a picture, not as its name ("PADLTRIGGER"), in every prompt
        # of ours that names one: a picture is as wide as the text is high, the name eleven letters.
        e.lua.execute("""
            function GetBindingText(key)
                if type(key) == "string" and key:match("^PAD") then return "|A:Gamepad_" .. key .. ":0:0|a" end
                return key
            end""")

    e = layout.new_env(db=PROFILES[scenario.profile], screen=screen, game_frames=game_frames, setup=setup)
    e.update(1.0)
    scenario.setup(e)
    e.update(0.5)
    return e

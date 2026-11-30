-- ControllerCam localization.
--
-- The English text is the lookup key (L["Some text"]). Translations are listed in the SAME ORDER as the
-- ENGLISH list below, one table per game locale. Anything missing falls back to English, so a new text can be
-- added at the end of ENGLISH before it is translated. Keep %s / %d / %.1f placeholders in the same order when
-- adding or fixing a language.

local ADDON, ns = ...

local ENGLISH = {
    "In a vehicle",  -- 1
    "Flying",  -- 2
    "Swimming",  -- 3
    "Mounted",  -- 4
    "In combat",  -- 5
    "In a raid",  -- 6
    "In a dungeon",  -- 7
    "In a city or inn",  -- 8
    "Everywhere else (default)",  -- 9
    "Action",  -- 10
    "Hybrid",  -- 11
    "Classic",  -- 12
    "Shooter",  -- 13
    "Tactical",  -- 14
    "Cinematic",  -- 15
    "Target focus",  -- 16
    "Raid view",  -- 17
    "Mounted cruise",  -- 18
    "Town stroll",  -- 19
    "Zoom",  -- 20
    "Controller",  -- 21
    "Facing",  -- 22
    "Shoulder",  -- 23
    "Head tracking",  -- 24
    "Targets",  -- 25
    "Smoothing",  -- 26
    "Camera distance (yards)",  -- 27
    "Stick turn speed (left/right)",  -- 28
    "Stick look speed (up/down)",  -- 29
    "Camera follows the way you move",  -- 30
    "Follow speed (left/right)",  -- 31
    "Follow speed (up/down)",  -- 32
    "Delay before follow resumes",  -- 33
    "Face movement direction (max angle)",  -- 34
    "Face movement direction in combat (max angle)",  -- 35
    "Turn character with camera",  -- 36
    "Face movement direction on a mount",  -- 37
    "Face movement direction when swimming",  -- 38
    "Face movement direction when flying",  -- 39
    "Over-the-shoulder offset",  -- 40
    "Over-the-shoulder offset by zoom",  -- 41
    "Dynamic pitch (cinematic tilt)",  -- 42
    "Head tracking strength",  -- 43
    "Head tracking while standing",  -- 44
    "Head tracking while moving",  -- 45
    "Head tracking range",  -- 46
    "Look toward your target",  -- 47
    "Target focus strength (left/right)",  -- 48
    "Target focus strength (up/down)",  -- 49
    "Look toward NPCs you talk to",  -- 50
    "Interaction focus strength (left/right)",  -- 51
    "Interaction focus strength (up/down)",  -- 52
    "Camera auto-follow (mouse and keyboard)",  -- 53
    "never",  -- 54
    "in combat",  -- 55
    "always",  -- 56
    "in combat or casting",  -- 57
    "only when moving",  -- 58
    "on",  -- 59
    "off",  -- 60
    "Profiles",  -- 61
    "Enable ControllerCam",  -- 62
    "Recommended setup",  -- 63
    "(no change)",  -- 64
    "Use everywhere",  -- 65
    "Make a copy",  -- 66
    "Save my current camera",  -- 67
    "Export",  -- 68
    "Import",  -- 69
    "Close",  -- 70
    "Delete",  -- 71
    "game default",  -- 72
    "Default",  -- 73
    "My profile",  -- 74
    "copy",  -- 75
    "forced",  -- 76
    "custom",  -- 77
    "no change",  -- 78
    "current",  -- 79
    "nothing applied yet",  -- 80
    "Now: %s (%s)",  -- 81
    "Now: nothing applied yet",  -- 82
    "Mirror the shoulder offset (other shoulder)",  -- 83
    "Keep a situation for %.1f s after it ends",  -- 84
    "Slash commands: /ccam help",  -- 85
    "Profile for each situation (the first one that applies wins, from the top):",  -- 86
    "Done.",  -- 87
    "Using '%s' everywhere.",  -- 88
    "Recommended setup applied.",  -- 89
    "Saved as '%s'.",  -- 90
    "Deleted '%s'.",  -- 91
    "enabled",  -- 92
    "disabled. Your original camera settings were restored.",  -- 93
    "Imported '%s'. /ccam use \"%s\" to try it.",  -- 94
    "That is not a ControllerCam profile string.",  -- 95
    "Nothing to import.",  -- 96
    "The string is too long to be a profile.",  -- 97
    "This profile was made with a newer version of ControllerCam. Please update the addon.",  -- 98
    "The string is damaged (checksum mismatch). Copy it again, completely.",  -- 99
    "The profile has no valid name.",  -- 100
    "Cannot import: %s (%s).",  -- 101
    "a value is outside its allowed range",  -- 102
    "a value is not valid",  -- 103
    "a curve is not valid",  -- 104
    "it contains a setting this version does not know",  -- 105
    "Installed. The Action camera is on. Try /ccam use hybrid or /ccam use classic, /ccam help lists everything.",  -- 106
    "%s is also loaded. Both change the camera and will fight each other. Disable one of them.",  -- 107
    "Camera follows terrain",  -- 108
    "your setting",  -- 109
    "Reset to original",  -- 110
    "(edited)",  -- 111
    "Everything not listed uses the game default.",  -- 112
    "Between Classic and Action: a medium distance, a light over-the-shoulder offset and gentle head tracking. The camera follows your movement, but you still get a wide view.",  -- 113
    "The game's own camera: every setting ControllerCam manages goes back to its default. Your camera distance and your terrain-following setting are left as they are.",  -- 114
    "A third-person shooter feel: tight camera, a strong shoulder offset, fast stick aim. You run facing your movement outside combat and strafe facing the camera in combat.",  -- 115
    "Even closer and steadier, for cover-shooter play: your character always turns with the camera, the shoulder offset is large and the camera does not drift on its own.",  -- 116
    "Slow, wide and moody, for questing and screenshots: dynamic pitch, strong head tracking and a camera that turns toward whoever you talk to.",  -- 117
    "The camera leans toward your current target and the NPCs you talk to. Good for single-target fights.",  -- 118
    "A far, steady camera for dungeons and raids: no offset, no head tracking, no camera drift and fast stick turning so you can see the whole fight.",  -- 119
    "For riding: a far camera that swings behind you as you steer. The offset is off, because mounts of different sizes make it unreliable.",  -- 120
    "For flying: a far camera that follows your climb and dive.",  -- 121
    "A relaxed, slower camera for cities: closer, calm and with head tracking.",  -- 122
    "Custom profile. Duplicate or edit it in the profile editor.",  -- 123
    "show status",  -- 124
    "list the profiles",  -- 125
    "what a profile feels like and every setting it changes",  -- 126
    "the recommended setup: Action camera with calmer profiles for cities, mounts, flying, raids",  -- 127
    "use a profile now, whatever the situation",  -- 128
    "stop forcing a profile",  -- 129
    "save your current camera settings as a new profile",  -- 130
    "make an editable copy of a profile",  -- 131
    "change a setting of a custom profile (/ccam settings lists them)",  -- 132
    "shoulder offset by camera distance, e.g. /ccam curve mine 0:2 8:2 20:0",  -- 133
    "allow editing the built-in profiles too (/ccam reset <profile> brings the original back)",  -- 134
    "put an edited built-in profile back to its original settings",  -- 135
    "delete a custom profile",  -- 136
    "show a string you can share",  -- 137
    "add a profile from a shared string",  -- 138
    "switch the shoulder offset to the other shoulder",  -- 139
    "how long a situation is kept after it ends (default 1.5)",  -- 140
    "turn on, or turn off and restore your original camera settings",  -- 141
    "show the zoom, shoulder offset and motion settings right now (for troubleshooting)",  -- 142
    "open the options panel (Options > AddOns > ControllerCam)",  -- 143
    "show this list",  -- 144
    "'%s' matches more than one profile. Type more of the name.",  -- 145
    "No profile called '%s'. /ccam list shows them.",  -- 146
    "Camera profiles for controller play. Out of the box you get an Action camera; Hybrid and Classic are one command away.",  -- 147
    "Built-in profiles are locked. Turn on advanced editing (/ccam advanced on) or make a copy: /ccam copy <profile>",  -- 148
    "Unknown setting. /ccam settings lists them.",  -- 149
    "That value is outside the allowed range.",  -- 150
    "That value is not valid.",  -- 151
    "usage: /ccam set <situation> <profile|none>",  -- 152
    "%s: no change",  -- 153
    "Forcing '%s'. /ccam auto goes back to the situations.",  -- 154
    "The camera follows your situations again.",  -- 155
    "usage: /ccam edit <profile> <setting> <value|default>",  -- 156
    "Use /ccam curve for the offset by zoom.",  -- 157
    "usage: /ccam advanced [on|off]",  -- 158
    "Advanced editing is %s.",  -- 159
    "'%s' is back to its original settings.",  -- 160
    "Nothing to reset: '%s' has not been edited.",  -- 161
    "Built-in profiles cannot be deleted.",  -- 162
    "Shoulder offset mirrored.",  -- 163
    "Shoulder offset back to normal.",  -- 164
    "Situations are kept for %.1f seconds after they end.",  -- 165
    "usage: /ccam delay <seconds>",  -- 166
    "options panel is not available in this client",  -- 167
    "unknown command '%s'. Type /ccam help",  -- 168
    "Left-click: next profile. Right-click: previous profile. The first entry, no change, leaves the camera alone.",  -- 169
    "Left-click: next profile. Right-click: previous profile.",  -- 170
    "Press Ctrl+C to copy, then Esc.",  -- 171
    "Paste a ControllerCam string here (Ctrl+V), then press Import.",  -- 172
    "Camera profiles for controller play. Pick what the camera feels like in each situation. Left-click a profile to go to the next one, right-click for the previous one.",  -- 173
    "Turn the camera control on or off. When off, your original camera settings are put back.",  -- 174
    "Action camera with calmer profiles for cities, mounts, flying and raids.",  -- 175
    "Stops the camera from flickering between profiles when a situation switches on and off quickly.",  -- 176
    "Swaps which shoulder the camera looks over.",  -- 177
    "Use this profile in every situation.",  -- 178
    "Makes an editable copy of this profile.",  -- 179
    "Saves the camera settings you have right now as a new profile.",  -- 180
    "Shows a string you can share.",  -- 181
    "Add a profile from a shared string.",  -- 182
    "Deletes this custom profile.",  -- 183
    "Puts this built-in profile back to its original settings.",  -- 184
    "Use the game's default for this setting.",  -- 185
    "Advanced editing is on. Changes to a built-in profile are kept; Reset to original brings it back.",  -- 186
    "Fishing",  -- 187
    "Indoors",  -- 188
    "Unknown situation. Use one of:",  -- 189
    "choose the profile for one situation (/ccam shows the list)",  -- 190
    "the shoulder offset in the form you are in (druid forms, ghost wolf), in percent of normal",  -- 191
    "You are not in a form.",  -- 192
    "Shoulder offset in this form: %d%%",  -- 193
    "usage: /ccam formoffset <percent> (or reset)",  -- 194
    "The game will ask about its experimental camera settings again at the next login.",  -- 195
    "The game will not ask about the experimental camera settings again (you accepted them). /ccam notice brings the question back.",  -- 196
    "let the game ask about its experimental camera settings again at the next login",  -- 197
    "On an enemy target the camera comes in to %.1f yards.",  -- 198
    "The camera keeps its distance on an enemy target.",  -- 199
    "usage: /ccam targetzoom <yards> (0 or off: off)",  -- 200
    "on an enemy target the camera comes in this close, and goes back out after (0: off)",  -- 201
    "Closer on an enemy target: %.1f yards",  -- 202
    "Closer on an enemy target: off",  -- 203
    "Target an enemy and the camera comes in to this distance; let it go and it goes back to where you had it (not while mounted). Roam far out, fight up close.",  -- 204
    "ControllerCam: how you move",  -- 205
    "The camera profiles can also set how your character faces and turns as you move, and how fast the stick turns the camera. Let them, or keep your own settings?",  -- 206
    "The profiles now set how you move and the stick's speeds (/ccam movement to change it).",  -- 207
    "Your own movement and stick settings are kept (/ccam movement to change it).",  -- 208
    "Let the profiles set them",  -- 209
    "Keep mine",  -- 210
    "Profiles also set how you move and the stick's speeds",  -- 211
    "Facing and turning as you move, and the stick's camera speeds, set by each profile. Off: your own settings, as you had them.",  -- 212
    "Field of view by zoom",  -- 213
    "Target focus by zoom",  -- 214
    "The out-of-the-box feel: over your shoulder up close, easing to the middle as you zoom out, turning toward your target most when you are near. Head tracking, and the camera follows where you run.",  -- 215
    "use one profile everywhere (try: recommended, action, classic)",  -- 216
    "the strength of the shoulder offset in every profile, in percent of normal",  -- 217
    "usage: /ccam offset <percent> (0 to 200)",  -- 218
    "Shoulder offset strength: %d%%",  -- 219
    "Quick pick:",  -- 220
    "Moves the over-the-shoulder camera further out or back toward the middle, in every profile. Handy if your character's size makes it sit differently.",  -- 221
    "Advanced: show and edit every setting",  -- 222
    "Shows every setting, in groups, and lets you change the built-in profiles too. Your changes are kept, and Reset to original brings the original back.",  -- 223
    "Change the offset with zoom",  -- 224
    "How far to the side at each distance. The camera eases from one to the next.",  -- 225
    "Change the target focus with zoom",  -- 226
    "How much of your target focus strength at each distance. Off: all of it everywhere.",  -- 227
    "Change the field of view with zoom",  -- 228
    "The field of view at each distance, as a share of your own. Off: yours is left alone.",  -- 229
    "%s (%s to %s yards)",  -- 230
    "You are at %.1f yards now: %s.",  -- 231
    "Distance and value pairs, for example 0:2 8:2 20:0. Empty: not by zoom. Press Enter to apply.",  -- 232
    "by zoom",  -- 233
    "This game has no field of view setting that add-ons can change.",  -- 234
    "Settings not listed use the game default. Pick a group below to see its settings.",  -- 235
    "The presets are all most people need. To change one, make a copy, or tick Advanced to see every setting.",  -- 236
    "Only used once you let the profiles set how you move (ControllerCam's first page).",  -- 237
    "How far away the camera sits when this profile takes over.",  -- 238
    "Exact points behind the table above, as distance:share. 1 is your own.",  -- 239
    "How fast the right stick turns the camera.",  -- 240
    "How fast the right stick looks up and down.",  -- 241
    "The camera swings round behind you as you run.",  -- 242
    "How quickly the camera swings round behind you.",  -- 243
    "How quickly the camera levels out again.",  -- 244
    "How long the camera waits after you move it yourself.",  -- 245
    "0: your character faces wherever it runs. 180: it keeps facing forward and strafes.",  -- 246
    "The same choice, while you are in a fight.",  -- 247
    "When your character turns as you turn the camera.",  -- 248
    "Your mount turns to face the way you push the stick.",  -- 249
    "While swimming, your character turns to face the way you push the stick.",  -- 250
    "While flying, you turn to face the way you push the stick.",  -- 251
    "One offset at every distance. 0 keeps your character in the middle.",  -- 252
    "Exact points behind the table above, as distance:offset.",  -- 253
    "Tilts the view as you zoom, for a lower, cinematic angle.",  -- 254
    "How much the camera moves with your character's head. 0 is off.",  -- 255
    "How much of that movement while you stand still.",  -- 256
    "How much of that movement while you run.",  -- 257
    "How far out the camera can be and still move with your character's head.",  -- 258
    "The camera turns toward the enemy you have targeted.",  -- 259
    "How hard it turns left and right. 1 is the strongest.",  -- 260
    "How hard it tilts up and down. 1 is the strongest.",  -- 261
    "Exact points behind the table above, as distance:share. 1 is full strength.",  -- 262
    "The camera turns toward the person you are talking to.",  -- 263
    "How hard it turns left and right toward them.",  -- 264
    "How hard it tilts up and down toward them.",  -- 265
    "With mouse and keyboard: when the camera swings back behind you.",  -- 266
    "Tilts the camera with hills and slopes. Yours is kept unless set here.",  -- 267
    "How far away the camera starts in a situation. From there, zoom in or out as you like.",  -- 268
    "How far to the side the camera sits, so your character is not in the middle of the screen.",  -- 269
    "How much the camera turns to look at your target, or at the person you talk to.",  -- 270
    "How much the camera moves along with your character's head.",  -- 271
    "Small movements the camera makes on its own.",  -- 272
    "How fast the stick moves the camera, and whether the camera follows where you run.",  -- 273
    "Which way your character faces as you move.",  -- 274
    "First person",  -- 275
    "Over the shoulder",  -- 276
    "Upper body",  -- 277
    "Whole body",  -- 278
    "Mid range",  -- 279
    "Zoomed out",  -- 280
    "Dynamic pitch: room below your character",  -- 281
    "Lower: the view tilts further and you sit lower on screen. Needs dynamic pitch.",  -- 282
}

local TRANSLATIONS = {
    deDE = {
        "In einem Fahrzeug",  -- 1
        "Fliegen",  -- 2
        "Schwimmen",  -- 3
        "Auf Reittier",  -- 4
        "Im Kampf",  -- 5
        "Im Schlachtzug",  -- 6
        "In einem Dungeon",  -- 7
        "In einer Stadt oder Taverne",  -- 8
        "Überall sonst (Standard)",  -- 9
        "Action",  -- 10
        "Hybrid",  -- 11
        "Klassisch",  -- 12
        "Shooter",  -- 13
        "Taktisch",  -- 14
        "Filmisch",  -- 15
        "Zielfokus",  -- 16
        "Schlachtzugsansicht",  -- 17
        "Reittier-Reise",  -- 18
        "Stadtspaziergang",  -- 19
        "Zoom",  -- 20
        "Controller",  -- 21
        "Ausrichtung",  -- 22
        "Schulter",  -- 23
        "Kopfbewegung",  -- 24
        "Ziele",  -- 25
        "Glättung",  -- 26
        "Kameraabstand (Meter)",  -- 27
        "Stick-Drehgeschwindigkeit (links/rechts)",  -- 28
        "Stick-Blickgeschwindigkeit (oben/unten)",  -- 29
        "Kamera folgt deiner Bewegungsrichtung",  -- 30
        "Folgegeschwindigkeit (links/rechts)",  -- 31
        "Folgegeschwindigkeit (oben/unten)",  -- 32
        "Verzögerung bis das Folgen fortgesetzt wird",  -- 33
        "Bewegungsrichtung ansehen (max. Winkel)",  -- 34
        "Bewegungsrichtung im Kampf ansehen (max. Winkel)",  -- 35
        "Charakter mit der Kamera drehen",  -- 36
        "Auf Reittier in Bewegungsrichtung blicken",  -- 37
        "Beim Schwimmen in Bewegungsrichtung blicken",  -- 38
        "Beim Fliegen in Bewegungsrichtung blicken",  -- 39
        "Schulterversatz",  -- 40
        "Schulterversatz nach Zoom",  -- 41
        "Dynamische Neigung (filmisch)",  -- 42
        "Stärke der Kopfbewegung",  -- 43
        "Kopfbewegung im Stehen",  -- 44
        "Kopfbewegung in Bewegung",  -- 45
        "Reichweite der Kopfbewegung",  -- 46
        "Zum Ziel blicken",  -- 47
        "Zielfokus-Stärke (links/rechts)",  -- 48
        "Zielfokus-Stärke (oben/unten)",  -- 49
        "Zu NPCs blicken, mit denen du sprichst",  -- 50
        "Interaktionsfokus-Stärke (links/rechts)",  -- 51
        "Interaktionsfokus-Stärke (oben/unten)",  -- 52
        "Kamera-Nachführung (Maus und Tastatur)",  -- 53
        "nie",  -- 54
        "im Kampf",  -- 55
        "immer",  -- 56
        "im Kampf oder beim Zaubern",  -- 57
        "nur in Bewegung",  -- 58
        "an",  -- 59
        "aus",  -- 60
        "Profile",  -- 61
        "ControllerCam aktivieren",  -- 62
        "Empfohlene Einrichtung",  -- 63
        "(keine Änderung)",  -- 64
        "Überall verwenden",  -- 65
        "Kopie erstellen",  -- 66
        "Meine aktuelle Kamera speichern",  -- 67
        "Exportieren",  -- 68
        "Importieren",  -- 69
        "Schließen",  -- 70
        "Löschen",  -- 71
        "Spielstandard",  -- 72
        "Standard",  -- 73
        "Mein Profil",  -- 74
        "Kopie",  -- 75
        "erzwungen",  -- 76
        "eigenes",  -- 77
        "keine Änderung",  -- 78
        "aktuell",  -- 79
        "noch nichts angewendet",  -- 80
        "Jetzt: %s (%s)",  -- 81
        "Jetzt: noch nichts angewendet",  -- 82
        "Schulterversatz spiegeln (andere Schulter)",  -- 83
        "Situation nach Ende noch %.1f s halten",  -- 84
        "Chat-Befehle: /ccam help",  -- 85
        "Profil für jede Situation (die erste zutreffende von oben gewinnt):",  -- 86
        "Erledigt.",  -- 87
        "'%s' wird überall verwendet.",  -- 88
        "Empfohlene Einrichtung angewendet.",  -- 89
        "Gespeichert als '%s'.",  -- 90
        "'%s' gelöscht.",  -- 91
        "aktiviert",  -- 92
        "deaktiviert. Deine ursprünglichen Kameraeinstellungen wurden wiederhergestellt.",  -- 93
        "'%s' importiert. Mit /ccam use \"%s\" ausprobieren.",  -- 94
        "Das ist keine ControllerCam-Profilzeichenfolge.",  -- 95
        "Nichts zu importieren.",  -- 96
        "Die Zeichenfolge ist zu lang für ein Profil.",  -- 97
        "Dieses Profil stammt von einer neueren ControllerCam-Version. Bitte aktualisiere das Addon.",  -- 98
        "Die Zeichenfolge ist beschädigt (Prüfsumme stimmt nicht). Kopiere sie erneut, vollständig.",  -- 99
        "Das Profil hat keinen gültigen Namen.",  -- 100
        "Import nicht möglich: %s (%s).",  -- 101
        "ein Wert liegt außerhalb des erlaubten Bereichs",  -- 102
        "ein Wert ist ungültig",  -- 103
        "eine Kurve ist ungültig",  -- 104
        "sie enthält eine Einstellung, die diese Version nicht kennt",  -- 105
        "Installiert. Die Action-Kamera ist aktiv. Probiere /ccam use hybrid oder /ccam use classic, /ccam help zeigt alles.",  -- 106
        "%s ist ebenfalls geladen. Beide ändern die Kamera und stören sich gegenseitig. Deaktiviere eines davon.",  -- 107
        "Kamera folgt dem Gelände",  -- 108
        "deine Einstellung",  -- 109
        "Auf Original zurücksetzen",  -- 110
        "(bearbeitet)",  -- 111
        "Alles, was nicht aufgeführt ist, verwendet den Spielstandard.",  -- 112
        "Zwischen Klassisch und Action: mittlerer Abstand, leichter Schulterversatz und sanfte Kopfbewegung. Die Kamera folgt deiner Bewegung, du behältst aber einen weiten Blick.",  -- 113
        "Die Kamera des Spiels: Jede von ControllerCam verwaltete Einstellung geht auf ihren Standard zurück. Dein Kameraabstand und deine Einstellung zum Geländefolgen bleiben unverändert.",  -- 114
        "Third-Person-Shooter-Gefühl: enge Kamera, starker Schulterversatz, schnelles Zielen mit dem Stick. Außerhalb des Kampfs läufst du in Bewegungsrichtung, im Kampf strafst du mit Blick in Kamerarichtung.",  -- 115
        "Noch näher und ruhiger, für Deckungs-Shooter-Spiel: Dein Charakter dreht sich immer mit der Kamera, der Schulterversatz ist groß und die Kamera driftet nicht von selbst.",  -- 116
        "Langsam, weit und stimmungsvoll, für Quests und Screenshots: dynamische Neigung, starke Kopfbewegung und eine Kamera, die sich zu deinem Gesprächspartner dreht.",  -- 117
        "Die Kamera neigt sich zu deinem aktuellen Ziel und zu NPCs, mit denen du sprichst. Gut für Kämpfe gegen einzelne Ziele.",  -- 118
        "Eine weite, ruhige Kamera für Dungeons und Schlachtzüge: kein Versatz, keine Kopfbewegung, kein Kameradrift und schnelles Drehen mit dem Stick, damit du den ganzen Kampf überblickst.",  -- 119
        "Fürs Reiten: eine weite Kamera, die beim Lenken hinter dich schwenkt. Der Versatz ist aus, weil Reittiere unterschiedlicher Größe ihn unzuverlässig machen.",  -- 120
        "Fürs Fliegen: eine weite Kamera, die deinem Steig- und Sinkflug folgt.",  -- 121
        "Eine entspannte, langsamere Kamera für Städte: näher, ruhig und mit Kopfbewegung.",  -- 122
        "Eigenes Profil. Im Profil-Editor duplizieren oder bearbeiten.",  -- 123
        "Status anzeigen",  -- 124
        "Profile auflisten",  -- 125
        "wie sich ein Profil anfühlt und jede Einstellung, die es ändert",  -- 126
        "die empfohlene Einrichtung: Action-Kamera mit ruhigeren Profilen für Städte, Reittiere, Fliegen und Schlachtzüge",  -- 127
        "ein Profil jetzt verwenden, egal in welcher Situation",  -- 128
        "Erzwingen eines Profils beenden",  -- 129
        "deine aktuellen Kameraeinstellungen als neues Profil speichern",  -- 130
        "eine bearbeitbare Kopie eines Profils erstellen",  -- 131
        "eine Einstellung eines eigenen Profils ändern (/ccam settings listet sie auf)",  -- 132
        "Schulterversatz nach Kameraabstand, z. B. /ccam curve mine 0:2 8:2 20:0",  -- 133
        "auch die integrierten Profile bearbeitbar machen (/ccam reset <profile> stellt das Original wieder her)",  -- 134
        "ein bearbeitetes integriertes Profil auf seine Originaleinstellungen zurücksetzen",  -- 135
        "ein eigenes Profil löschen",  -- 136
        "eine Zeichenfolge zum Teilen anzeigen",  -- 137
        "ein Profil aus einer geteilten Zeichenfolge hinzufügen",  -- 138
        "den Schulterversatz auf die andere Schulter wechseln",  -- 139
        "wie lange eine Situation nach ihrem Ende gehalten wird (Standard 1,5)",  -- 140
        "einschalten, oder ausschalten und deine ursprünglichen Kameraeinstellungen wiederherstellen",  -- 141
        "Zoom, Schulterversatz und Bewegungseinstellungen jetzt anzeigen (zur Fehlersuche)",  -- 142
        "das Optionsfenster öffnen (Optionen > AddOns > ControllerCam)",  -- 143
        "diese Liste anzeigen",  -- 144
        "'%s' passt auf mehr als ein Profil. Gib mehr vom Namen ein.",  -- 145
        "Kein Profil namens '%s'. /ccam list zeigt sie an.",  -- 146
        "Kameraprofile für das Spielen mit Controller. Sofort gibt es eine Action-Kamera; Hybrid und Klassisch sind einen Befehl entfernt.",  -- 147
        "Integrierte Profile sind gesperrt. Aktiviere die erweiterte Bearbeitung (/ccam advanced on) oder erstelle eine Kopie: /ccam copy <profile>",  -- 148
        "Unbekannte Einstellung. /ccam settings listet sie auf.",  -- 149
        "Dieser Wert liegt außerhalb des erlaubten Bereichs.",  -- 150
        "Dieser Wert ist ungültig.",  -- 151
        "Verwendung: /ccam set <situation> <profile|none>",  -- 152
        "%s: keine Änderung",  -- 153
        "'%s' wird erzwungen. /ccam auto kehrt zu den Situationen zurück.",  -- 154
        "Die Kamera folgt wieder deinen Situationen.",  -- 155
        "Verwendung: /ccam edit <profile> <setting> <value|default>",  -- 156
        "Verwende /ccam curve für den Versatz nach Zoom.",  -- 157
        "Verwendung: /ccam advanced [on|off]",  -- 158
        "Erweiterte Bearbeitung ist %s.",  -- 159
        "'%s' hat wieder seine Originaleinstellungen.",  -- 160
        "Nichts zurückzusetzen: '%s' wurde nicht bearbeitet.",  -- 161
        "Integrierte Profile können nicht gelöscht werden.",  -- 162
        "Schulterversatz gespiegelt.",  -- 163
        "Schulterversatz wieder normal.",  -- 164
        "Situationen werden nach ihrem Ende noch %.1f Sekunden gehalten.",  -- 165
        "Verwendung: /ccam delay <seconds>",  -- 166
        "Das Optionsfenster ist in diesem Client nicht verfügbar",  -- 167
        "unbekannter Befehl '%s'. Gib /ccam help ein",  -- 168
        "Linksklick: nächstes Profil. Rechtsklick: vorheriges Profil. Der erste Eintrag, keine Änderung, lässt die Kamera unberührt.",  -- 169
        "Linksklick: nächstes Profil. Rechtsklick: vorheriges Profil.",  -- 170
        "Strg+C zum Kopieren drücken, dann Esc.",  -- 171
        "Füge hier eine ControllerCam-Zeichenfolge ein (Strg+V) und drücke dann auf Importieren.",  -- 172
        "Kameraprofile für das Spielen mit Controller. Wähle, wie sich die Kamera in jeder Situation anfühlt. Linksklick auf ein Profil wechselt zum nächsten, Rechtsklick zum vorherigen.",  -- 173
        "Kamerasteuerung ein- oder ausschalten. Im ausgeschalteten Zustand werden deine ursprünglichen Kameraeinstellungen wiederhergestellt.",  -- 174
        "Action-Kamera mit ruhigeren Profilen für Städte, Reittiere, Fliegen und Schlachtzüge.",  -- 175
        "Verhindert, dass die Kamera zwischen Profilen flackert, wenn eine Situation schnell an- und ausgeht.",  -- 176
        "Wechselt, über welche Schulter die Kamera blickt.",  -- 177
        "Dieses Profil in jeder Situation verwenden.",  -- 178
        "Erstellt eine bearbeitbare Kopie dieses Profils.",  -- 179
        "Speichert deine aktuellen Kameraeinstellungen als neues Profil.",  -- 180
        "Zeigt eine Zeichenfolge zum Teilen an.",  -- 181
        "Fügt ein Profil aus einer geteilten Zeichenfolge hinzu.",  -- 182
        "Löscht dieses eigene Profil.",  -- 183
        "Setzt dieses integrierte Profil auf seine Originaleinstellungen zurück.",  -- 184
        "Den Spielstandard für diese Einstellung verwenden.",  -- 185
        "Erweiterte Bearbeitung ist aktiv. Änderungen an einem integrierten Profil bleiben erhalten; „Auf Original zurücksetzen“ stellt es wieder her.",  -- 186
        "Angeln",  -- 187
        "In Innenräumen",  -- 188
        "Unbekannte Situation. Möglich sind:",  -- 189
        "das Profil für eine Situation wählen (/ccam zeigt die Liste)",  -- 190
        "der Schulterversatz in deiner aktuellen Gestalt (Druidengestalten, Geisterwolf), in Prozent des normalen",  -- 191
        "Du bist in keiner Gestalt.",  -- 192
        "Schulterversatz in dieser Gestalt: %d%%",  -- 193
        "Verwendung: /ccam formoffset <Prozent> (oder reset)",  -- 194
        "Das Spiel fragt beim nächsten Einloggen wieder nach seinen experimentellen Kameraeinstellungen.",  -- 195
        "Das Spiel fragt nicht mehr nach den experimentellen Kameraeinstellungen (du hast sie akzeptiert). /ccam notice holt die Frage zurück.",  -- 196
        "das Spiel beim nächsten Einloggen wieder nach seinen experimentellen Kameraeinstellungen fragen lassen",  -- 197
        "Bei einem feindlichen Ziel kommt die Kamera auf %.1f Meter heran.",  -- 198
        "Die Kamera behält bei einem feindlichen Ziel ihren Abstand.",  -- 199
        "Verwendung: /ccam targetzoom <Meter> (0 oder off: aus)",  -- 200
        "bei einem feindlichen Ziel kommt die Kamera so nah heran und geht danach wieder zurück (0: aus)",  -- 201
        "Näher bei feindlichem Ziel: %.1f Meter",  -- 202
        "Näher bei feindlichem Ziel: aus",  -- 203
        "Ziele auf einen Feind und die Kamera kommt auf diesen Abstand heran; lässt du ihn los, geht sie zurück, wo du sie hattest (nicht auf dem Reittier). Weit draußen unterwegs, nah dran im Kampf.",  -- 204
        "ControllerCam: wie Ihr Euch bewegt",  -- 205
        "Die Kameraprofile können auch festlegen, wie sich Eure Figur beim Laufen ausrichtet und dreht und wie schnell der Stick die Kamera dreht. Sollen sie das, oder behaltet Ihr Eure eigenen Einstellungen?",  -- 206
        "Die Profile legen jetzt fest, wie Ihr Euch bewegt und wie schnell der Stick ist (/ccam movement zum Ändern).",  -- 207
        "Eure eigenen Bewegungs- und Stick-Einstellungen bleiben erhalten (/ccam movement zum Ändern).",  -- 208
        "Die Profile machen lassen",  -- 209
        "Meine behalten",  -- 210
        "Profile legen auch Bewegung und Stick-Geschwindigkeit fest",  -- 211
        "Ausrichtung und Drehen beim Laufen sowie die Kamerageschwindigkeit des Sticks, von jedem Profil festgelegt. Aus: Eure eigenen Einstellungen, wie Ihr sie hattet.",  -- 212
        "Sichtfeld nach Zoom",  -- 213
        "Zielfokus nach Zoom",  -- 214
        "Das Gefühl direkt nach der Installation: nah über der Schulter, beim Herauszoomen sanft zur Mitte, und aus der Nähe am stärksten zum Ziel gedreht. Mit Kopfbewegung, und die Kamera folgt deiner Laufrichtung.",  -- 215
        "ein Profil überall verwenden (z. B. recommended, action, classic)",  -- 216
        "die Stärke des Schulterversatzes in jedem Profil, in Prozent vom Normalwert",  -- 217
        "Verwendung: /ccam offset <Prozent> (0 bis 200)",  -- 218
        "Stärke des Schulterversatzes: %d%%",  -- 219
        "Schnellwahl:",  -- 220
        "Verschiebt die Schulterkamera in jedem Profil weiter nach außen oder zurück zur Mitte. Praktisch, wenn die Größe deiner Figur das Bild anders wirken lässt.",  -- 221
        "Erweitert: alle Einstellungen zeigen und ändern",  -- 222
        "Zeigt alle Einstellungen in Gruppen und lässt dich auch die integrierten Profile ändern. Deine Änderungen bleiben erhalten, und „Auf Original zurücksetzen“ stellt das Original wieder her.",  -- 223
        "Versatz mit dem Zoom ändern",  -- 224
        "Wie weit zur Seite bei jedem Abstand. Die Kamera gleitet von einem Wert zum nächsten.",  -- 225
        "Zielfokus mit dem Zoom ändern",  -- 226
        "Wie viel deiner Zielfokus-Stärke bei jedem Abstand wirkt. Aus: überall die volle Stärke.",  -- 227
        "Sichtfeld mit dem Zoom ändern",  -- 228
        "Das Sichtfeld bei jedem Abstand, als Anteil deines eigenen. Aus: deines bleibt unverändert.",  -- 229
        "%s (%s bis %s Meter)",  -- 230
        "Du bist gerade bei %.1f Metern: %s.",  -- 231
        "Paare aus Abstand und Wert, zum Beispiel 0:2 8:2 20:0. Leer: nicht nach Zoom. Zum Anwenden Enter drücken.",  -- 232
        "nach Zoom",  -- 233
        "Dieses Spiel hat keine Sichtfeld-Einstellung, die Addons ändern können.",  -- 234
        "Nicht aufgeführte Einstellungen verwenden den Spielstandard. Wähle unten eine Gruppe, um ihre Einstellungen zu sehen.",  -- 235
        "Den meisten reichen die Voreinstellungen. Um eine zu ändern, erstelle eine Kopie oder aktiviere „Erweitert“, um alle Einstellungen zu sehen.",  -- 236
        "Gilt nur, wenn die Profile festlegen dürfen, wie du dich bewegst (erste Seite von ControllerCam).",  -- 237
        "Wie weit die Kamera entfernt ist, wenn dieses Profil übernimmt.",  -- 238
        "Die genauen Punkte hinter der Tabelle oben, als Abstand:Anteil. 1 ist dein eigenes.",  -- 239
        "Wie schnell der rechte Stick die Kamera dreht.",  -- 240
        "Wie schnell der rechte Stick hoch und runter blickt.",  -- 241
        "Die Kamera schwenkt beim Laufen hinter dich.",  -- 242
        "Wie schnell die Kamera hinter dich schwenkt.",  -- 243
        "Wie schnell sich die Kamera wieder ausrichtet.",  -- 244
        "Wie lange die Kamera wartet, nachdem du sie selbst bewegt hast.",  -- 245
        "0: Deine Figur blickt dorthin, wohin sie läuft. 180: Sie blickt weiter nach vorn und strafet.",  -- 246
        "Dieselbe Wahl, während du kämpfst.",  -- 247
        "Wann sich deine Figur mitdreht, wenn du die Kamera drehst.",  -- 248
        "Dein Reittier dreht sich in die Richtung, in die du den Stick drückst.",  -- 249
        "Beim Schwimmen dreht sich deine Figur in die Richtung, in die du den Stick drückst.",  -- 250
        "Beim Fliegen drehst du dich in die Richtung, in die du den Stick drückst.",  -- 251
        "Ein Versatz für jeden Abstand. 0 hält deine Figur in der Mitte.",  -- 252
        "Die genauen Punkte hinter der Tabelle oben, als Abstand:Versatz.",  -- 253
        "Neigt die Ansicht beim Zoomen für einen flacheren, filmischen Winkel.",  -- 254
        "Wie stark sich die Kamera mit dem Kopf deiner Figur bewegt. 0 ist aus.",  -- 255
        "Wie viel dieser Bewegung im Stehen.",  -- 256
        "Wie viel dieser Bewegung beim Laufen.",  -- 257
        "Bis zu welchem Abstand sich die Kamera noch mit dem Kopf deiner Figur bewegt.",  -- 258
        "Die Kamera dreht sich zu dem Feind, den du anvisierst.",  -- 259
        "Wie stark sie sich nach links und rechts dreht. 1 ist am stärksten.",  -- 260
        "Wie stark sie sich nach oben und unten neigt. 1 ist am stärksten.",  -- 261
        "Die genauen Punkte hinter der Tabelle oben, als Abstand:Anteil. 1 ist die volle Stärke.",  -- 262
        "Die Kamera dreht sich zu der Person, mit der du sprichst.",  -- 263
        "Wie stark sie sich nach links und rechts zu ihr dreht.",  -- 264
        "Wie stark sie sich nach oben und unten zu ihr neigt.",  -- 265
        "Mit Maus und Tastatur: wann die Kamera wieder hinter dich schwenkt.",  -- 266
        "Neigt die Kamera mit Hügeln und Hängen. Deine Einstellung bleibt, wenn hier nichts gesetzt ist.",  -- 267
        "Wie weit die Kamera in einer Situation anfangs entfernt ist. Von dort aus zoomst du, wie du willst.",  -- 268
        "Wie weit die Kamera zur Seite versetzt ist, damit deine Figur nicht mitten im Bild steht.",  -- 269
        "Wie stark sich die Kamera zu deinem Ziel oder deinem Gesprächspartner dreht.",  -- 270
        "Wie stark sich die Kamera mit dem Kopf deiner Figur mitbewegt.",  -- 271
        "Kleine Bewegungen, die die Kamera von selbst macht.",  -- 272
        "Wie schnell der Stick die Kamera bewegt und ob die Kamera deiner Laufrichtung folgt.",  -- 273
        "In welche Richtung deine Figur beim Laufen blickt.",  -- 274
        "Ego-Perspektive",  -- 275
        "Über der Schulter",  -- 276
        "Oberkörper",  -- 277
        "Ganzer Körper",  -- 278
        "Mittlere Entfernung",  -- 279
        "Weit herausgezoomt",  -- 280
        "Dynamische Neigung: Platz unter deinem Charakter",  -- 281
        "Niedriger: stärkere Neigung, du stehst tiefer im Bild. Braucht dynamische Neigung.",  -- 282
    },
    esES = {
        "En un vehículo",  -- 1
        "Volando",  -- 2
        "Nadando",  -- 3
        "Montado",  -- 4
        "En combate",  -- 5
        "En una banda",  -- 6
        "En una mazmorra",  -- 7
        "En una ciudad o posada",  -- 8
        "En cualquier otro lugar (predeterminado)",  -- 9
        "Acción",  -- 10
        "Híbrido",  -- 11
        "Clásico",  -- 12
        "Shooter",  -- 13
        "Táctico",  -- 14
        "Cinemático",  -- 15
        "Enfoque en el objetivo",  -- 16
        "Vista de banda",  -- 17
        "Viaje montado",  -- 18
        "Paseo por la ciudad",  -- 19
        "Zoom",  -- 20
        "Mando",  -- 21
        "Orientación",  -- 22
        "Hombro",  -- 23
        "Seguimiento de cabeza",  -- 24
        "Objetivos",  -- 25
        "Suavizado",  -- 26
        "Distancia de la cámara (yardas)",  -- 27
        "Velocidad de giro del stick (izquierda/derecha)",  -- 28
        "Velocidad de mirada del stick (arriba/abajo)",  -- 29
        "La cámara sigue tu dirección de movimiento",  -- 30
        "Velocidad de seguimiento (izquierda/derecha)",  -- 31
        "Velocidad de seguimiento (arriba/abajo)",  -- 32
        "Retraso antes de reanudar el seguimiento",  -- 33
        "Mirar en la dirección de movimiento (ángulo máx.)",  -- 34
        "Mirar en la dirección de movimiento en combate (ángulo máx.)",  -- 35
        "Girar al personaje con la cámara",  -- 36
        "Mirar en la dirección de movimiento al montar",  -- 37
        "Mirar en la dirección de movimiento al nadar",  -- 38
        "Mirar en la dirección de movimiento al volar",  -- 39
        "Desplazamiento sobre el hombro",  -- 40
        "Desplazamiento sobre el hombro según el zoom",  -- 41
        "Inclinación dinámica (cinemática)",  -- 42
        "Intensidad del seguimiento de cabeza",  -- 43
        "Seguimiento de cabeza parado",  -- 44
        "Seguimiento de cabeza en movimiento",  -- 45
        "Rango del seguimiento de cabeza",  -- 46
        "Mirar hacia tu objetivo",  -- 47
        "Intensidad de enfoque al objetivo (izquierda/derecha)",  -- 48
        "Intensidad de enfoque al objetivo (arriba/abajo)",  -- 49
        "Mirar hacia los PNJ con los que hablas",  -- 50
        "Intensidad de enfoque de interacción (izquierda/derecha)",  -- 51
        "Intensidad de enfoque de interacción (arriba/abajo)",  -- 52
        "Seguimiento automático de cámara (ratón y teclado)",  -- 53
        "nunca",  -- 54
        "en combate",  -- 55
        "siempre",  -- 56
        "en combate o al lanzar",  -- 57
        "solo al moverte",  -- 58
        "activado",  -- 59
        "desactivado",  -- 60
        "Perfiles",  -- 61
        "Activar ControllerCam",  -- 62
        "Configuración recomendada",  -- 63
        "(sin cambios)",  -- 64
        "Usar en todas partes",  -- 65
        "Hacer una copia",  -- 66
        "Guardar mi cámara actual",  -- 67
        "Exportar",  -- 68
        "Importar",  -- 69
        "Cerrar",  -- 70
        "Eliminar",  -- 71
        "predeterminado del juego",  -- 72
        "Predet.",  -- 73
        "Mi perfil",  -- 74
        "copia",  -- 75
        "forzado",  -- 76
        "personalizado",  -- 77
        "sin cambios",  -- 78
        "actual",  -- 79
        "nada aplicado todavía",  -- 80
        "Ahora: %s (%s)",  -- 81
        "Ahora: nada aplicado todavía",  -- 82
        "Reflejar el desplazamiento (otro hombro)",  -- 83
        "Mantener una situación %.1f s tras terminar",  -- 84
        "Comandos: /ccam help",  -- 85
        "Perfil para cada situación (gana la primera que se cumple, de arriba abajo):",  -- 86
        "Hecho.",  -- 87
        "Usando '%s' en todas partes.",  -- 88
        "Configuración recomendada aplicada.",  -- 89
        "Guardado como '%s'.",  -- 90
        "'%s' eliminado.",  -- 91
        "activado",  -- 92
        "desactivado. Se restauraron tus ajustes de cámara originales.",  -- 93
        "'%s' importado. Pruébalo con /ccam use \"%s\".",  -- 94
        "Eso no es una cadena de perfil de ControllerCam.",  -- 95
        "No hay nada que importar.",  -- 96
        "La cadena es demasiado larga para ser un perfil.",  -- 97
        "Este perfil se creó con una versión más reciente de ControllerCam. Actualiza el addon.",  -- 98
        "La cadena está dañada (la suma de comprobación no coincide). Cópiala de nuevo, completa.",  -- 99
        "El perfil no tiene un nombre válido.",  -- 100
        "No se puede importar: %s (%s).",  -- 101
        "un valor está fuera del rango permitido",  -- 102
        "un valor no es válido",  -- 103
        "una curva no es válida",  -- 104
        "contiene un ajuste que esta versión no conoce",  -- 105
        "Instalado. La cámara de Acción está activa. Prueba /ccam use hybrid o /ccam use classic; /ccam help lo lista todo.",  -- 106
        "%s también está cargado. Ambos cambian la cámara y chocarán. Desactiva uno de ellos.",  -- 107
        "La cámara sigue el terreno",  -- 108
        "tu ajuste",  -- 109
        "Restablecer el original",  -- 110
        "(editado)",  -- 111
        "Todo lo que no aparece usa el valor predeterminado del juego.",  -- 112
        "Entre Clásico y Acción: distancia media, un ligero desplazamiento sobre el hombro y un seguimiento de cabeza suave. La cámara sigue tu movimiento, pero conservas una vista amplia.",  -- 113
        "La cámara del propio juego: todos los ajustes que gestiona ControllerCam vuelven a su valor predeterminado. Tu distancia de cámara y tu ajuste de seguir el terreno no se tocan.",  -- 114
        "Sensación de shooter en tercera persona: cámara ajustada, fuerte desplazamiento sobre el hombro y apuntado rápido con el stick. Fuera de combate corres mirando hacia donde te mueves; en combate te desplazas lateralmente mirando a la cámara.",  -- 115
        "Aún más cerca y más estable, para juego tipo cover shooter: tu personaje siempre gira con la cámara, el desplazamiento sobre el hombro es grande y la cámara no se mueve sola.",  -- 116
        "Lenta, amplia y atmosférica, para misiones y capturas: inclinación dinámica, seguimiento de cabeza intenso y una cámara que se vuelve hacia quien hablas.",  -- 117
        "La cámara se inclina hacia tu objetivo actual y los PNJ con los que hablas. Buena para combates contra un solo objetivo.",  -- 118
        "Una cámara lejana y estable para mazmorras y bandas: sin desplazamiento, sin seguimiento de cabeza, sin deriva y con giro rápido del stick para ver todo el combate.",  -- 119
        "Para cabalgar: una cámara lejana que gira tras de ti al dirigir. El desplazamiento está desactivado porque las monturas de distintos tamaños lo hacen poco fiable.",  -- 120
        "Para volar: una cámara lejana que sigue tus ascensos y descensos.",  -- 121
        "Una cámara relajada y más lenta para ciudades: más cercana, tranquila y con seguimiento de cabeza.",  -- 122
        "Perfil personalizado. Duplícalo o edítalo en el editor de perfiles.",  -- 123
        "mostrar el estado",  -- 124
        "listar los perfiles",  -- 125
        "cómo se siente un perfil y todos los ajustes que cambia",  -- 126
        "la configuración recomendada: cámara de Acción con perfiles más calmados para ciudades, monturas, vuelo y bandas",  -- 127
        "usar un perfil ahora, sea cual sea la situación",  -- 128
        "dejar de forzar un perfil",  -- 129
        "guardar tus ajustes de cámara actuales como un perfil nuevo",  -- 130
        "hacer una copia editable de un perfil",  -- 131
        "cambiar un ajuste de un perfil personalizado (/ccam settings los lista)",  -- 132
        "desplazamiento sobre el hombro según la distancia de la cámara, p. ej. /ccam curve mine 0:2 8:2 20:0",  -- 133
        "permitir editar también los perfiles integrados (/ccam reset <profile> restaura el original)",  -- 134
        "devolver un perfil integrado editado a sus ajustes originales",  -- 135
        "eliminar un perfil personalizado",  -- 136
        "mostrar una cadena que puedes compartir",  -- 137
        "añadir un perfil desde una cadena compartida",  -- 138
        "cambiar el desplazamiento al otro hombro",  -- 139
        "cuánto se mantiene una situación tras terminar (predeterminado 1,5)",  -- 140
        "activar, o desactivar y restaurar tus ajustes de cámara originales",  -- 141
        "mostrar ahora el zoom, el desplazamiento y los ajustes de movimiento (para diagnosticar)",  -- 142
        "abrir el panel de opciones (Opciones > AddOns > ControllerCam)",  -- 143
        "mostrar esta lista",  -- 144
        "'%s' coincide con más de un perfil. Escribe más del nombre.",  -- 145
        "No hay ningún perfil llamado '%s'. /ccam list los muestra.",  -- 146
        "Perfiles de cámara para jugar con mando. Nada más instalar tienes una cámara de Acción; Híbrido y Clásico están a un comando.",  -- 147
        "Los perfiles integrados están bloqueados. Activa la edición avanzada (/ccam advanced on) o haz una copia: /ccam copy <profile>",  -- 148
        "Ajuste desconocido. /ccam settings los lista.",  -- 149
        "Ese valor está fuera del rango permitido.",  -- 150
        "Ese valor no es válido.",  -- 151
        "uso: /ccam set <situation> <profile|none>",  -- 152
        "%s: sin cambios",  -- 153
        "Forzando '%s'. /ccam auto vuelve a las situaciones.",  -- 154
        "La cámara vuelve a seguir tus situaciones.",  -- 155
        "uso: /ccam edit <profile> <setting> <value|default>",  -- 156
        "Usa /ccam curve para el desplazamiento según el zoom.",  -- 157
        "uso: /ccam advanced [on|off]",  -- 158
        "La edición avanzada está %s.",  -- 159
        "'%s' vuelve a sus ajustes originales.",  -- 160
        "Nada que restablecer: '%s' no se ha editado.",  -- 161
        "Los perfiles integrados no se pueden eliminar.",  -- 162
        "Desplazamiento sobre el hombro reflejado.",  -- 163
        "Desplazamiento sobre el hombro de nuevo normal.",  -- 164
        "Las situaciones se mantienen %.1f segundos tras terminar.",  -- 165
        "uso: /ccam delay <seconds>",  -- 166
        "el panel de opciones no está disponible en este cliente",  -- 167
        "comando desconocido '%s'. Escribe /ccam help",  -- 168
        "Clic izquierdo: siguiente perfil. Clic derecho: perfil anterior. La primera entrada, sin cambios, deja la cámara como está.",  -- 169
        "Clic izquierdo: siguiente perfil. Clic derecho: perfil anterior.",  -- 170
        "Pulsa Ctrl+C para copiar y luego Esc.",  -- 171
        "Pega aquí una cadena de ControllerCam (Ctrl+V) y pulsa Importar.",  -- 172
        "Perfiles de cámara para jugar con mando. Elige cómo se siente la cámara en cada situación. Clic izquierdo en un perfil pasa al siguiente; clic derecho, al anterior.",  -- 173
        "Activa o desactiva el control de la cámara. Al desactivarlo se restauran tus ajustes de cámara originales.",  -- 174
        "Cámara de Acción con perfiles más calmados para ciudades, monturas, vuelo y bandas.",  -- 175
        "Evita que la cámara parpadee entre perfiles cuando una situación se activa y desactiva rápidamente.",  -- 176
        "Cambia el hombro sobre el que mira la cámara.",  -- 177
        "Usa este perfil en todas las situaciones.",  -- 178
        "Crea una copia editable de este perfil.",  -- 179
        "Guarda los ajustes de cámara actuales como un perfil nuevo.",  -- 180
        "Muestra una cadena que puedes compartir.",  -- 181
        "Añade un perfil desde una cadena compartida.",  -- 182
        "Elimina este perfil personalizado.",  -- 183
        "Devuelve este perfil integrado a sus ajustes originales.",  -- 184
        "Usar el valor predeterminado del juego para este ajuste.",  -- 185
        "La edición avanzada está activada. Los cambios en un perfil integrado se conservan; «Restablecer el original» lo recupera.",  -- 186
        "Pescando",  -- 187
        "En interiores",  -- 188
        "Situación desconocida. Usa una de:",  -- 189
        "elegir el perfil para una situación (/ccam muestra la lista)",  -- 190
        "el desplazamiento de hombro en la forma en la que estás (formas de druida, lobo fantasmal), en porcentaje del normal",  -- 191
        "No estás en ninguna forma.",  -- 192
        "Desplazamiento de hombro en esta forma: %d%%",  -- 193
        "uso: /ccam formoffset <porcentaje> (o reset)",  -- 194
        "El juego volverá a preguntar por sus ajustes de cámara experimentales al iniciar sesión la próxima vez.",  -- 195
        "El juego no volverá a preguntar por los ajustes de cámara experimentales (los aceptaste). /ccam notice recupera la pregunta.",  -- 196
        "hacer que el juego vuelva a preguntar por sus ajustes de cámara experimentales al iniciar sesión",  -- 197
        "Con un enemigo como objetivo, la cámara se acerca a %.1f yardas.",  -- 198
        "La cámara mantiene su distancia con un enemigo como objetivo.",  -- 199
        "uso: /ccam targetzoom <yardas> (0 u off: desactivado)",  -- 200
        "con un enemigo como objetivo, la cámara se acerca a esta distancia y luego vuelve (0: desactivado)",  -- 201
        "Más cerca con un enemigo como objetivo: %.1f yardas",  -- 202
        "Más cerca con un enemigo como objetivo: desactivado",  -- 203
        "Al fijar un enemigo, la cámara se acerca a esta distancia; al soltarlo vuelve a donde la tenías (no montado). Explora de lejos, lucha de cerca.",  -- 204
        "ControllerCam: cómo te mueves",  -- 205
        "Los perfiles de cámara también pueden ajustar cómo se orienta y gira tu personaje al moverse, y lo rápido que el stick gira la cámara. ¿Dejar que lo hagan, o mantener tus propios ajustes?",  -- 206
        "Los perfiles ahora ajustan cómo te mueves y la velocidad del stick (/ccam movement para cambiarlo).",  -- 207
        "Se mantienen tus propios ajustes de movimiento y del stick (/ccam movement para cambiarlo).",  -- 208
        "Que los perfiles los ajusten",  -- 209
        "Mantener los míos",  -- 210
        "Los perfiles también ajustan el movimiento y la velocidad del stick",  -- 211
        "La orientación y el giro al moverte, y las velocidades de cámara del stick, los ajusta cada perfil. Desactivado: tus propios ajustes, tal como los tenías.",  -- 212
        "Campo de visión según el zoom",  -- 213
        "Enfoque en el objetivo según el zoom",  -- 214
        "La sensación lista para usar: de cerca, sobre el hombro; al alejar el zoom vuelve suavemente al centro, y de cerca es cuando más gira hacia tu objetivo. Con seguimiento de cabeza, y la cámara sigue hacia dónde corres.",  -- 215
        "usar un perfil en todas partes (prueba: recommended, action, classic)",  -- 216
        "la intensidad del desplazamiento del hombro en todos los perfiles, en porcentaje de lo normal",  -- 217
        "uso: /ccam offset <porcentaje> (de 0 a 200)",  -- 218
        "Intensidad del desplazamiento del hombro: %d%%",  -- 219
        "Selección rápida:",  -- 220
        "Aleja la cámara sobre el hombro o la devuelve hacia el centro, en todos los perfiles. Útil si el tamaño de tu personaje hace que quede distinto.",  -- 221
        "Avanzado: ver y editar todos los ajustes",  -- 222
        "Muestra todos los ajustes, por grupos, y permite cambiar también los perfiles integrados. Tus cambios se conservan y «Restablecer el original» recupera el original.",  -- 223
        "Cambiar el desplazamiento con el zoom",  -- 224
        "Cuánto hacia un lado a cada distancia. La cámara pasa suavemente de un valor al siguiente.",  -- 225
        "Cambiar el enfoque en el objetivo con el zoom",  -- 226
        "Qué parte de la intensidad del enfoque en el objetivo se usa a cada distancia. Desactivado: toda, en todas partes.",  -- 227
        "Cambiar el campo de visión con el zoom",  -- 228
        "El campo de visión a cada distancia, como parte del tuyo. Desactivado: el tuyo no se toca.",  -- 229
        "%s (de %s a %s yardas)",  -- 230
        "Ahora estás a %.1f yardas: %s.",  -- 231
        "Pares de distancia y valor, por ejemplo 0:2 8:2 20:0. Vacío: sin variar con el zoom. Pulsa Intro para aplicar.",  -- 232
        "según zoom",  -- 233
        "Este juego no tiene un ajuste de campo de visión que los addons puedan cambiar.",  -- 234
        "Los ajustes que no aparecen usan el valor predeterminado del juego. Elige un grupo abajo para ver sus ajustes.",  -- 235
        "Para la mayoría bastan los perfiles ya hechos. Para cambiar uno, haz una copia o marca Avanzado para ver todos los ajustes.",  -- 236
        "Solo se usa si dejas que los perfiles ajusten cómo te mueves (primera página de ControllerCam).",  -- 237
        "A qué distancia se coloca la cámara cuando entra este perfil.",  -- 238
        "Los puntos exactos de la tabla de arriba, como distancia:parte. 1 es el tuyo.",  -- 239
        "Lo rápido que el stick derecho gira la cámara.",  -- 240
        "Lo rápido que el stick derecho mira arriba y abajo.",  -- 241
        "La cámara se coloca detrás de ti mientras corres.",  -- 242
        "Lo rápido que la cámara se coloca detrás de ti.",  -- 243
        "Lo rápido que la cámara vuelve a nivelarse.",  -- 244
        "Cuánto espera la cámara después de que la muevas tú.",  -- 245
        "0: tu personaje mira hacia donde corre. 180: sigue mirando al frente y se desplaza de lado.",  -- 246
        "La misma elección, mientras estás en combate.",  -- 247
        "Cuándo gira tu personaje al girar la cámara.",  -- 248
        "Tu montura se orienta hacia donde empujas el stick.",  -- 249
        "Al nadar, tu personaje se orienta hacia donde empujas el stick.",  -- 250
        "Al volar, te orientas hacia donde empujas el stick.",  -- 251
        "Un solo desplazamiento a cualquier distancia. 0 deja a tu personaje en el centro.",  -- 252
        "Los puntos exactos de la tabla de arriba, como distancia:desplazamiento.",  -- 253
        "Inclina la vista al hacer zoom para un ángulo más bajo y cinematográfico.",  -- 254
        "Cuánto se mueve la cámara con la cabeza de tu personaje. 0 es desactivado.",  -- 255
        "Cuánto de ese movimiento cuando estás parado.",  -- 256
        "Cuánto de ese movimiento mientras corres.",  -- 257
        "Hasta qué distancia la cámara sigue moviéndose con la cabeza de tu personaje.",  -- 258
        "La cámara gira hacia el enemigo que tienes como objetivo.",  -- 259
        "Con cuánta fuerza gira a izquierda y derecha. 1 es lo más fuerte.",  -- 260
        "Con cuánta fuerza se inclina arriba y abajo. 1 es lo más fuerte.",  -- 261
        "Los puntos exactos de la tabla de arriba, como distancia:parte. 1 es toda la intensidad.",  -- 262
        "La cámara gira hacia la persona con quien hablas.",  -- 263
        "Con cuánta fuerza gira a izquierda y derecha hacia esa persona.",  -- 264
        "Con cuánta fuerza se inclina arriba y abajo hacia esa persona.",  -- 265
        "Con ratón y teclado: cuándo la cámara vuelve detrás de ti.",  -- 266
        "Inclina la cámara con colinas y pendientes. Se mantiene tu ajuste si no lo cambias aquí.",  -- 267
        "A qué distancia empieza la cámara en cada situación. A partir de ahí, acércala o aléjala como quieras.",  -- 268
        "Cuánto se coloca la cámara hacia un lado, para que tu personaje no quede en el centro de la pantalla.",  -- 269
        "Cuánto gira la cámara para mirar a tu objetivo o a la persona con quien hablas.",  -- 270
        "Cuánto acompaña la cámara el movimiento de la cabeza de tu personaje.",  -- 271
        "Pequeños movimientos que la cámara hace por sí sola.",  -- 272
        "Lo rápido que el stick mueve la cámara y si la cámara sigue hacia dónde corres.",  -- 273
        "Hacia dónde mira tu personaje al moverse.",  -- 274
        "Primera persona",  -- 275
        "Sobre el hombro",  -- 276
        "Torso",  -- 277
        "Cuerpo entero",  -- 278
        "Distancia media",  -- 279
        "Alejado",  -- 280
        "Inclinación dinámica: espacio bajo tu personaje",  -- 281
        "Más bajo: la vista se inclina más y quedas más abajo. Requiere inclinación dinámica.",  -- 282
    },
    frFR = {
        "Dans un véhicule",  -- 1
        "En vol",  -- 2
        "À la nage",  -- 3
        "Monté",  -- 4
        "En combat",  -- 5
        "En raid",  -- 6
        "Dans un donjon",  -- 7
        "Dans une ville ou une auberge",  -- 8
        "Partout ailleurs (par défaut)",  -- 9
        "Action",  -- 10
        "Hybride",  -- 11
        "Classique",  -- 12
        "Tir",  -- 13
        "Tactique",  -- 14
        "Cinématique",  -- 15
        "Focus sur la cible",  -- 16
        "Vue raid",  -- 17
        "Voyage monté",  -- 18
        "Balade en ville",  -- 19
        "Zoom",  -- 20
        "Manette",  -- 21
        "Orientation",  -- 22
        "Épaule",  -- 23
        "Suivi de la tête",  -- 24
        "Cibles",  -- 25
        "Lissage",  -- 26
        "Distance de la caméra (mètres)",  -- 27
        "Vitesse de rotation du stick (gauche/droite)",  -- 28
        "Vitesse de regard du stick (haut/bas)",  -- 29
        "La caméra suit votre direction de déplacement",  -- 30
        "Vitesse de suivi (gauche/droite)",  -- 31
        "Vitesse de suivi (haut/bas)",  -- 32
        "Délai avant la reprise du suivi",  -- 33
        "Faire face à la direction du déplacement (angle max.)",  -- 34
        "Faire face à la direction du déplacement en combat (angle max.)",  -- 35
        "Tourner le personnage avec la caméra",  -- 36
        "Faire face à la direction du déplacement en monture",  -- 37
        "Faire face à la direction du déplacement en nageant",  -- 38
        "Faire face à la direction du déplacement en vol",  -- 39
        "Décalage par-dessus l'épaule",  -- 40
        "Décalage par-dessus l'épaule selon le zoom",  -- 41
        "Inclinaison dynamique (cinématique)",  -- 42
        "Intensité du suivi de la tête",  -- 43
        "Suivi de la tête à l'arrêt",  -- 44
        "Suivi de la tête en mouvement",  -- 45
        "Amplitude du suivi de la tête",  -- 46
        "Regarder vers votre cible",  -- 47
        "Force du focus sur la cible (gauche/droite)",  -- 48
        "Force du focus sur la cible (haut/bas)",  -- 49
        "Regarder les PNJ à qui vous parlez",  -- 50
        "Force du focus d'interaction (gauche/droite)",  -- 51
        "Force du focus d'interaction (haut/bas)",  -- 52
        "Suivi automatique de la caméra (souris et clavier)",  -- 53
        "jamais",  -- 54
        "en combat",  -- 55
        "toujours",  -- 56
        "en combat ou en lançant un sort",  -- 57
        "uniquement en mouvement",  -- 58
        "activé",  -- 59
        "désactivé",  -- 60
        "Profils",  -- 61
        "Activer ControllerCam",  -- 62
        "Configuration recommandée",  -- 63
        "(aucun changement)",  -- 64
        "Utiliser partout",  -- 65
        "Faire une copie",  -- 66
        "Enregistrer ma caméra actuelle",  -- 67
        "Exporter",  -- 68
        "Importer",  -- 69
        "Fermer",  -- 70
        "Supprimer",  -- 71
        "défaut du jeu",  -- 72
        "Défaut",  -- 73
        "Mon profil",  -- 74
        "copie",  -- 75
        "forcé",  -- 76
        "personnalisé",  -- 77
        "aucun changement",  -- 78
        "actuel",  -- 79
        "rien d'appliqué pour l'instant",  -- 80
        "Maintenant : %s (%s)",  -- 81
        "Maintenant : rien d'appliqué pour l'instant",  -- 82
        "Inverser le décalage (autre épaule)",  -- 83
        "Garder une situation %.1f s après sa fin",  -- 84
        "Commandes : /ccam help",  -- 85
        "Profil pour chaque situation (la première qui s'applique l'emporte, en partant du haut) :",  -- 86
        "Terminé.",  -- 87
        "'%s' est utilisé partout.",  -- 88
        "Configuration recommandée appliquée.",  -- 89
        "Enregistré sous '%s'.",  -- 90
        "'%s' supprimé.",  -- 91
        "activé",  -- 92
        "désactivé. Vos réglages de caméra d'origine ont été restaurés.",  -- 93
        "'%s' importé. Essayez-le avec /ccam use \"%s\".",  -- 94
        "Ce n'est pas une chaîne de profil ControllerCam.",  -- 95
        "Rien à importer.",  -- 96
        "La chaîne est trop longue pour être un profil.",  -- 97
        "Ce profil a été créé avec une version plus récente de ControllerCam. Mettez l'addon à jour.",  -- 98
        "La chaîne est endommagée (somme de contrôle incorrecte). Copiez-la à nouveau, en entier.",  -- 99
        "Le profil n'a pas de nom valide.",  -- 100
        "Import impossible : %s (%s).",  -- 101
        "une valeur est hors de la plage autorisée",  -- 102
        "une valeur n'est pas valide",  -- 103
        "une courbe n'est pas valide",  -- 104
        "elle contient un réglage inconnu de cette version",  -- 105
        "Installé. La caméra Action est active. Essayez /ccam use hybrid ou /ccam use classic ; /ccam help liste tout.",  -- 106
        "%s est également chargé. Les deux modifient la caméra et se gênent. Désactivez-en un.",  -- 107
        "La caméra suit le terrain",  -- 108
        "votre réglage",  -- 109
        "Rétablir l'original",  -- 110
        "(modifié)",  -- 111
        "Tout ce qui n'est pas listé utilise la valeur par défaut du jeu.",  -- 112
        "Entre Classique et Action : distance moyenne, léger décalage par-dessus l'épaule et suivi de la tête discret. La caméra suit votre déplacement, mais vous gardez une vue large.",  -- 113
        "La caméra d'origine du jeu : tous les réglages gérés par ControllerCam reviennent à leur valeur par défaut. Votre distance de caméra et votre réglage de suivi du terrain ne sont pas modifiés.",  -- 114
        "Ambiance shooter à la troisième personne : caméra serrée, fort décalage par-dessus l'épaule, visée rapide au stick. Hors combat vous courez face à votre direction, en combat vous vous déplacez latéralement face à la caméra.",  -- 115
        "Encore plus proche et plus stable, pour le jeu de tir à couvert : votre personnage tourne toujours avec la caméra, le décalage par-dessus l'épaule est important et la caméra ne dérive pas toute seule.",  -- 116
        "Lente, large et d'ambiance, pour les quêtes et les captures d'écran : inclinaison dynamique, fort suivi de la tête et une caméra qui se tourne vers votre interlocuteur.",  -- 117
        "La caméra se penche vers votre cible actuelle et les PNJ à qui vous parlez. Idéal pour les combats contre une seule cible.",  -- 118
        "Une caméra éloignée et stable pour les donjons et les raids : aucun décalage, aucun suivi de la tête, aucune dérive et une rotation rapide au stick pour voir tout le combat.",  -- 119
        "Pour la monture : une caméra éloignée qui se place derrière vous quand vous dirigez. Le décalage est désactivé, car les montures de tailles différentes le rendent peu fiable.",  -- 120
        "Pour le vol : une caméra éloignée qui suit vos montées et vos piqués.",  -- 121
        "Une caméra détendue et plus lente pour les villes : plus proche, calme et avec suivi de la tête.",  -- 122
        "Profil personnalisé. Dupliquez-le ou modifiez-le dans l'éditeur de profils.",  -- 123
        "afficher l'état",  -- 124
        "lister les profils",  -- 125
        "le ressenti d'un profil et tous les réglages qu'il modifie",  -- 126
        "la configuration recommandée : caméra Action avec des profils plus calmes pour les villes, montures, le vol et les raids",  -- 127
        "utiliser un profil maintenant, quelle que soit la situation",  -- 128
        "arrêter de forcer un profil",  -- 129
        "enregistrer vos réglages de caméra actuels comme nouveau profil",  -- 130
        "faire une copie modifiable d'un profil",  -- 131
        "modifier un réglage d'un profil personnalisé (/ccam settings les liste)",  -- 132
        "décalage par-dessus l'épaule selon la distance de la caméra, p. ex. /ccam curve mine 0:2 8:2 20:0",  -- 133
        "autoriser aussi la modification des profils intégrés (/ccam reset <profile> rétablit l'original)",  -- 134
        "remettre un profil intégré modifié à ses réglages d'origine",  -- 135
        "supprimer un profil personnalisé",  -- 136
        "afficher une chaîne à partager",  -- 137
        "ajouter un profil depuis une chaîne partagée",  -- 138
        "passer le décalage sur l'autre épaule",  -- 139
        "combien de temps une situation est conservée après sa fin (par défaut 1,5)",  -- 140
        "activer, ou désactiver et restaurer vos réglages de caméra d'origine",  -- 141
        "afficher maintenant le zoom, le décalage et les réglages de mouvement (pour le dépannage)",  -- 142
        "ouvrir le panneau d'options (Options > AddOns > ControllerCam)",  -- 143
        "afficher cette liste",  -- 144
        "'%s' correspond à plusieurs profils. Tapez davantage du nom.",  -- 145
        "Aucun profil nommé '%s'. /ccam list les affiche.",  -- 146
        "Profils de caméra pour jouer à la manette. Vous avez d'emblée une caméra Action ; Hybride et Classique sont à une commande.",  -- 147
        "Les profils intégrés sont verrouillés. Activez la modification avancée (/ccam advanced on) ou faites une copie : /ccam copy <profile>",  -- 148
        "Réglage inconnu. /ccam settings les liste.",  -- 149
        "Cette valeur est hors de la plage autorisée.",  -- 150
        "Cette valeur n'est pas valide.",  -- 151
        "utilisation : /ccam set <situation> <profile|none>",  -- 152
        "%s : aucun changement",  -- 153
        "'%s' est forcé. /ccam auto revient aux situations.",  -- 154
        "La caméra suit de nouveau vos situations.",  -- 155
        "utilisation : /ccam edit <profile> <setting> <value|default>",  -- 156
        "Utilisez /ccam curve pour le décalage selon le zoom.",  -- 157
        "utilisation : /ccam advanced [on|off]",  -- 158
        "La modification avancée est %s.",  -- 159
        "'%s' est revenu à ses réglages d'origine.",  -- 160
        "Rien à rétablir : '%s' n'a pas été modifié.",  -- 161
        "Les profils intégrés ne peuvent pas être supprimés.",  -- 162
        "Décalage par-dessus l'épaule inversé.",  -- 163
        "Décalage par-dessus l'épaule revenu à la normale.",  -- 164
        "Les situations sont conservées %.1f secondes après leur fin.",  -- 165
        "utilisation : /ccam delay <seconds>",  -- 166
        "le panneau d'options n'est pas disponible dans ce client",  -- 167
        "commande inconnue '%s'. Tapez /ccam help",  -- 168
        "Clic gauche : profil suivant. Clic droit : profil précédent. La première entrée, aucun changement, laisse la caméra telle quelle.",  -- 169
        "Clic gauche : profil suivant. Clic droit : profil précédent.",  -- 170
        "Appuyez sur Ctrl+C pour copier, puis sur Échap.",  -- 171
        "Collez ici une chaîne ControllerCam (Ctrl+V), puis appuyez sur Importer.",  -- 172
        "Profils de caméra pour jouer à la manette. Choisissez le ressenti de la caméra dans chaque situation. Clic gauche sur un profil pour passer au suivant, clic droit pour le précédent.",  -- 173
        "Active ou désactive le contrôle de la caméra. Une fois désactivé, vos réglages de caméra d'origine sont rétablis.",  -- 174
        "Caméra Action avec des profils plus calmes pour les villes, montures, le vol et les raids.",  -- 175
        "Empêche la caméra de basculer entre les profils lorsqu'une situation s'active et se désactive rapidement.",  -- 176
        "Change l'épaule par-dessus laquelle la caméra regarde.",  -- 177
        "Utiliser ce profil dans toutes les situations.",  -- 178
        "Crée une copie modifiable de ce profil.",  -- 179
        "Enregistre vos réglages de caméra actuels comme nouveau profil.",  -- 180
        "Affiche une chaîne à partager.",  -- 181
        "Ajoute un profil depuis une chaîne partagée.",  -- 182
        "Supprime ce profil personnalisé.",  -- 183
        "Remet ce profil intégré à ses réglages d'origine.",  -- 184
        "Utiliser la valeur par défaut du jeu pour ce réglage.",  -- 185
        "La modification avancée est activée. Les modifications d'un profil intégré sont conservées ; « Rétablir l'original » le restaure.",  -- 186
        "À la pêche",  -- 187
        "En intérieur",  -- 188
        "Situation inconnue. Utilisez l'une de :",  -- 189
        "choisir le profil pour une situation (/ccam affiche la liste)",  -- 190
        "le décalage d'épaule dans votre forme actuelle (formes de druide, loup fantôme), en pourcentage de la normale",  -- 191
        "Vous n'êtes sous aucune forme.",  -- 192
        "Décalage d'épaule dans cette forme : %d%%",  -- 193
        "utilisation : /ccam formoffset <pourcentage> (ou reset)",  -- 194
        "Le jeu redemandera pour ses réglages de caméra expérimentaux à la prochaine connexion.",  -- 195
        "Le jeu ne demandera plus pour les réglages de caméra expérimentaux (vous les avez acceptés). /ccam notice fait revenir la question.",  -- 196
        "laisser le jeu redemander pour ses réglages de caméra expérimentaux à la prochaine connexion",  -- 197
        "Sur une cible ennemie, la caméra se rapproche à %.1f mètres.",  -- 198
        "La caméra garde sa distance sur une cible ennemie.",  -- 199
        "utilisation : /ccam targetzoom <mètres> (0 ou off : désactivé)",  -- 200
        "sur une cible ennemie, la caméra se rapproche à cette distance puis revient (0 : désactivé)",  -- 201
        "Plus près sur une cible ennemie : %.1f mètres",  -- 202
        "Plus près sur une cible ennemie : désactivé",  -- 203
        "Ciblez un ennemi et la caméra se rapproche à cette distance ; relâchez-le et elle revient où vous l'aviez (pas sur une monture). Explorez de loin, combattez de près.",  -- 204
        "ControllerCam : vos déplacements",  -- 205
        "Les profils de caméra peuvent aussi régler l'orientation et la rotation de votre personnage quand il se déplace, et la vitesse à laquelle le stick tourne la caméra. Les laisser faire, ou garder vos propres réglages ?",  -- 206
        "Les profils règlent désormais vos déplacements et la vitesse du stick (/ccam movement pour changer).",  -- 207
        "Vos propres réglages de déplacement et de stick sont conservés (/ccam movement pour changer).",  -- 208
        "Laisser les profils régler",  -- 209
        "Garder les miens",  -- 210
        "Les profils règlent aussi les déplacements et la vitesse du stick",  -- 211
        "L'orientation et la rotation en déplacement, et les vitesses de caméra du stick, réglées par chaque profil. Désactivé : vos propres réglages, tels que vous les aviez.",  -- 212
        "Champ de vision selon le zoom",  -- 213
        "Focus sur la cible selon le zoom",  -- 214
        "Le ressenti prêt à l'emploi : de près, par-dessus l'épaule ; en dézoomant, la caméra revient doucement au centre, et c'est de près qu'elle se tourne le plus vers votre cible. Suivi de la tête, et la caméra suit votre course.",  -- 215
        "utiliser un profil partout (essayez : recommended, action, classic)",  -- 216
        "la force du décalage d'épaule dans tous les profils, en pourcentage de la normale",  -- 217
        "utilisation : /ccam offset <pourcentage> (0 à 200)",  -- 218
        "Force du décalage d'épaule : %d%%",  -- 219
        "Choix rapide :",  -- 220
        "Éloigne la caméra par-dessus l'épaule ou la ramène vers le centre, dans tous les profils. Pratique si la taille de votre personnage change son placement.",  -- 221
        "Avancé : afficher et modifier tous les réglages",  -- 222
        "Affiche tous les réglages, par groupes, et permet de modifier aussi les profils intégrés. Vos modifications sont conservées et « Rétablir l'original » rétablit l'original.",  -- 223
        "Faire varier le décalage avec le zoom",  -- 224
        "De combien sur le côté à chaque distance. La caméra passe en douceur d'une valeur à l'autre.",  -- 225
        "Faire varier le focus sur la cible avec le zoom",  -- 226
        "Quelle part de la force du focus sur la cible à chaque distance. Désactivé : toute la force, partout.",  -- 227
        "Faire varier le champ de vision avec le zoom",  -- 228
        "Le champ de vision à chaque distance, en proportion du vôtre. Désactivé : le vôtre n'est pas modifié.",  -- 229
        "%s (de %s à %s mètres)",  -- 230
        "Vous êtes à %.1f mètres : %s.",  -- 231
        "Paires distance et valeur, par exemple 0:2 8:2 20:0. Vide : pas de variation avec le zoom. Appuyez sur Entrée pour appliquer.",  -- 232
        "selon le zoom",  -- 233
        "Ce jeu n'a pas de réglage de champ de vision que les addons puissent modifier.",  -- 234
        "Les réglages non listés utilisent la valeur par défaut du jeu. Choisissez un groupe ci-dessous pour voir ses réglages.",  -- 235
        "Les préréglages suffisent à la plupart. Pour en modifier un, faites une copie ou cochez Avancé pour voir tous les réglages.",  -- 236
        "Utilisé seulement si vous laissez les profils régler vos déplacements (première page de ControllerCam).",  -- 237
        "À quelle distance se place la caméra quand ce profil prend le relais.",  -- 238
        "Les points exacts derrière le tableau ci-dessus, en distance:proportion. 1 correspond au vôtre.",  -- 239
        "La vitesse à laquelle le stick droit tourne la caméra.",  -- 240
        "La vitesse à laquelle le stick droit regarde en haut et en bas.",  -- 241
        "La caméra revient derrière vous quand vous courez.",  -- 242
        "La vitesse à laquelle la caméra revient derrière vous.",  -- 243
        "La vitesse à laquelle la caméra se remet à niveau.",  -- 244
        "Combien de temps la caméra attend après que vous l'avez bougée.",  -- 245
        "0 : votre personnage fait face à sa direction de course. 180 : il reste tourné vers l'avant et se déplace latéralement.",  -- 246
        "Le même choix, pendant un combat.",  -- 247
        "Quand votre personnage tourne avec la caméra.",  -- 248
        "Votre monture se tourne dans la direction où vous poussez le stick.",  -- 249
        "En nageant, votre personnage se tourne dans la direction où vous poussez le stick.",  -- 250
        "En vol, vous vous tournez dans la direction où vous poussez le stick.",  -- 251
        "Un seul décalage à toutes les distances. 0 garde votre personnage au centre.",  -- 252
        "Les points exacts derrière le tableau ci-dessus, en distance:décalage.",  -- 253
        "Incline la vue pendant le zoom pour un angle plus bas, plus cinématique.",  -- 254
        "À quel point la caméra suit la tête de votre personnage. 0 désactive.",  -- 255
        "La part de ce mouvement à l'arrêt.",  -- 256
        "La part de ce mouvement en courant.",  -- 257
        "Jusqu'à quelle distance la caméra bouge encore avec la tête de votre personnage.",  -- 258
        "La caméra se tourne vers l'ennemi que vous ciblez.",  -- 259
        "Avec quelle force elle tourne à gauche et à droite. 1 est le maximum.",  -- 260
        "Avec quelle force elle s'incline de haut en bas. 1 est le maximum.",  -- 261
        "Les points exacts derrière le tableau ci-dessus, en distance:proportion. 1 correspond à la pleine force.",  -- 262
        "La caméra se tourne vers la personne à qui vous parlez.",  -- 263
        "Avec quelle force elle tourne à gauche et à droite vers elle.",  -- 264
        "Avec quelle force elle s'incline de haut en bas vers elle.",  -- 265
        "À la souris et au clavier : quand la caméra revient derrière vous.",  -- 266
        "Incline la caméra avec les collines et les pentes. Votre réglage est conservé sauf s'il est défini ici.",  -- 267
        "La distance à laquelle la caméra se place au début d'une situation. Ensuite, zoomez comme vous voulez.",  -- 268
        "De combien la caméra est décalée sur le côté, pour que votre personnage ne soit pas au centre de l'écran.",  -- 269
        "À quel point la caméra se tourne vers votre cible ou la personne à qui vous parlez.",  -- 270
        "À quel point la caméra accompagne la tête de votre personnage.",  -- 271
        "Les petits mouvements que la caméra fait d'elle-même.",  -- 272
        "La vitesse de la caméra au stick, et si elle suit votre course.",  -- 273
        "La direction à laquelle votre personnage fait face en se déplaçant.",  -- 274
        "Vue à la première personne",  -- 275
        "Par-dessus l'épaule",  -- 276
        "Haut du corps",  -- 277
        "Corps entier",  -- 278
        "Mi-distance",  -- 279
        "Dézoomé",  -- 280
        "Inclinaison dynamique : espace sous le personnage",  -- 281
        "Plus bas : la vue s'incline plus, le personnage descend. Avec l'inclinaison dynamique.",  -- 282
    },
    itIT = {
        "In un veicolo",  -- 1
        "In volo",  -- 2
        "A nuoto",  -- 3
        "In sella",  -- 4
        "In combattimento",  -- 5
        "In un raid",  -- 6
        "In un dungeon",  -- 7
        "In una città o locanda",  -- 8
        "Ovunque altrove (predefinito)",  -- 9
        "Azione",  -- 10
        "Ibrido",  -- 11
        "Classico",  -- 12
        "Sparatutto",  -- 13
        "Tattico",  -- 14
        "Cinematografico",  -- 15
        "Focus sul bersaglio",  -- 16
        "Vista raid",  -- 17
        "Viaggio in sella",  -- 18
        "Passeggiata in città",  -- 19
        "Zoom",  -- 20
        "Controller",  -- 21
        "Orientamento",  -- 22
        "Spalla",  -- 23
        "Movimento della testa",  -- 24
        "Bersagli",  -- 25
        "Fluidità",  -- 26
        "Distanza della telecamera (iarde)",  -- 27
        "Velocità di rotazione dello stick (sinistra/destra)",  -- 28
        "Velocità di sguardo dello stick (su/giù)",  -- 29
        "La telecamera segue la direzione del movimento",  -- 30
        "Velocità di inseguimento (sinistra/destra)",  -- 31
        "Velocità di inseguimento (su/giù)",  -- 32
        "Ritardo prima della ripresa dell'inseguimento",  -- 33
        "Rivolgiti nella direzione del movimento (angolo max.)",  -- 34
        "Rivolgiti nella direzione del movimento in combattimento (angolo max.)",  -- 35
        "Ruota il personaggio con la telecamera",  -- 36
        "Rivolgiti nella direzione del movimento in sella",  -- 37
        "Rivolgiti nella direzione del movimento mentre nuoti",  -- 38
        "Rivolgiti nella direzione del movimento in volo",  -- 39
        "Scostamento sopra la spalla",  -- 40
        "Scostamento sopra la spalla in base allo zoom",  -- 41
        "Inclinazione dinamica (cinematografica)",  -- 42
        "Intensità del movimento della testa",  -- 43
        "Movimento della testa da fermo",  -- 44
        "Movimento della testa in movimento",  -- 45
        "Raggio del movimento della testa",  -- 46
        "Guarda verso il bersaglio",  -- 47
        "Intensità del focus sul bersaglio (sinistra/destra)",  -- 48
        "Intensità del focus sul bersaglio (su/giù)",  -- 49
        "Guarda verso gli NPC con cui parli",  -- 50
        "Intensità del focus di interazione (sinistra/destra)",  -- 51
        "Intensità del focus di interazione (su/giù)",  -- 52
        "Inseguimento automatico della telecamera (mouse e tastiera)",  -- 53
        "mai",  -- 54
        "in combattimento",  -- 55
        "sempre",  -- 56
        "in combattimento o durante il lancio",  -- 57
        "solo in movimento",  -- 58
        "attivo",  -- 59
        "disattivo",  -- 60
        "Profili",  -- 61
        "Attiva ControllerCam",  -- 62
        "Configurazione consigliata",  -- 63
        "(nessuna modifica)",  -- 64
        "Usa ovunque",  -- 65
        "Crea una copia",  -- 66
        "Salva la mia telecamera attuale",  -- 67
        "Esporta",  -- 68
        "Importa",  -- 69
        "Chiudi",  -- 70
        "Elimina",  -- 71
        "predefinito del gioco",  -- 72
        "Predef.",  -- 73
        "Il mio profilo",  -- 74
        "copia",  -- 75
        "forzato",  -- 76
        "personalizzato",  -- 77
        "nessuna modifica",  -- 78
        "attuale",  -- 79
        "ancora nulla applicato",  -- 80
        "Ora: %s (%s)",  -- 81
        "Ora: ancora nulla applicato",  -- 82
        "Specchia lo scostamento (altra spalla)",  -- 83
        "Mantieni una situazione per %.1f s dopo la fine",  -- 84
        "Comandi: /ccam help",  -- 85
        "Profilo per ogni situazione (vince la prima che si applica, dall'alto):",  -- 86
        "Fatto.",  -- 87
        "'%s' viene usato ovunque.",  -- 88
        "Configurazione consigliata applicata.",  -- 89
        "Salvato come '%s'.",  -- 90
        "'%s' eliminato.",  -- 91
        "attivato",  -- 92
        "disattivato. Le tue impostazioni originali della telecamera sono state ripristinate.",  -- 93
        "'%s' importato. Provalo con /ccam use \"%s\".",  -- 94
        "Questa non è una stringa di profilo ControllerCam.",  -- 95
        "Niente da importare.",  -- 96
        "La stringa è troppo lunga per essere un profilo.",  -- 97
        "Questo profilo è stato creato con una versione più recente di ControllerCam. Aggiorna l'addon.",  -- 98
        "La stringa è danneggiata (checksum non corrispondente). Copiala di nuovo, per intero.",  -- 99
        "Il profilo non ha un nome valido.",  -- 100
        "Impossibile importare: %s (%s).",  -- 101
        "un valore è fuori dall'intervallo consentito",  -- 102
        "un valore non è valido",  -- 103
        "una curva non è valida",  -- 104
        "contiene un'impostazione sconosciuta a questa versione",  -- 105
        "Installato. La telecamera Azione è attiva. Prova /ccam use hybrid o /ccam use classic; /ccam help mostra tutto.",  -- 106
        "Anche %s è caricato. Entrambi modificano la telecamera e interferiranno. Disattiva uno dei due.",  -- 107
        "La telecamera segue il terreno",  -- 108
        "la tua impostazione",  -- 109
        "Ripristina l'originale",  -- 110
        "(modificato)",  -- 111
        "Tutto ciò che non è elencato usa il valore predefinito del gioco.",  -- 112
        "A metà tra Classico e Azione: distanza media, un leggero scostamento sopra la spalla e un movimento della testa delicato. La telecamera segue il tuo movimento, ma mantieni una visuale ampia.",  -- 113
        "La telecamera originale del gioco: ogni impostazione gestita da ControllerCam torna al valore predefinito. La distanza della telecamera e l'impostazione di inseguimento del terreno restano invariate.",  -- 114
        "Sensazione da sparatutto in terza persona: telecamera stretta, forte scostamento sopra la spalla, mira rapida con lo stick. Fuori dal combattimento corri nella direzione del movimento, in combattimento ti sposti lateralmente guardando la telecamera.",  -- 115
        "Ancora più vicina e stabile, per il gioco da cover shooter: il personaggio ruota sempre con la telecamera, lo scostamento sopra la spalla è ampio e la telecamera non si sposta da sola.",  -- 116
        "Lenta, ampia e suggestiva, per le missioni e gli screenshot: inclinazione dinamica, forte movimento della testa e una telecamera che si volge verso chi parli.",  -- 117
        "La telecamera si inclina verso il bersaglio attuale e gli NPC con cui parli. Ottima per gli scontri contro un singolo bersaglio.",  -- 118
        "Una telecamera lontana e stabile per dungeon e raid: nessuno scostamento, nessun movimento della testa, nessuna deriva e rotazione rapida con lo stick per vedere tutto lo scontro.",  -- 119
        "Per la cavalcatura: una telecamera lontana che si porta dietro di te mentre sterzi. Lo scostamento è disattivato, perché le cavalcature di dimensioni diverse lo rendono inaffidabile.",  -- 120
        "Per il volo: una telecamera lontana che segue le tue salite e picchiate.",  -- 121
        "Una telecamera rilassata e più lenta per le città: più vicina, calma e con movimento della testa.",  -- 122
        "Profilo personalizzato. Duplicalo o modificalo nell'editor dei profili.",  -- 123
        "mostra lo stato",  -- 124
        "elenca i profili",  -- 125
        "come si comporta un profilo e ogni impostazione che modifica",  -- 126
        "la configurazione consigliata: telecamera Azione con profili più calmi per città, cavalcature, volo e raid",  -- 127
        "usa un profilo adesso, qualunque sia la situazione",  -- 128
        "smetti di forzare un profilo",  -- 129
        "salva le impostazioni attuali della telecamera come nuovo profilo",  -- 130
        "crea una copia modificabile di un profilo",  -- 131
        "cambia un'impostazione di un profilo personalizzato (/ccam settings le elenca)",  -- 132
        "scostamento sopra la spalla in base alla distanza della telecamera, es. /ccam curve mine 0:2 8:2 20:0",  -- 133
        "consenti di modificare anche i profili integrati (/ccam reset <profile> ripristina l'originale)",  -- 134
        "riporta un profilo integrato modificato alle impostazioni originali",  -- 135
        "elimina un profilo personalizzato",  -- 136
        "mostra una stringa da condividere",  -- 137
        "aggiungi un profilo da una stringa condivisa",  -- 138
        "sposta lo scostamento sull'altra spalla",  -- 139
        "per quanto una situazione viene mantenuta dopo la fine (predefinito 1,5)",  -- 140
        "attiva, oppure disattiva e ripristina le impostazioni originali della telecamera",  -- 141
        "mostra ora zoom, scostamento e impostazioni di movimento (per la diagnosi)",  -- 142
        "apri il pannello delle opzioni (Opzioni > AddOn > ControllerCam)",  -- 143
        "mostra questo elenco",  -- 144
        "'%s' corrisponde a più profili. Scrivi più parte del nome.",  -- 145
        "Nessun profilo chiamato '%s'. /ccam list li mostra.",  -- 146
        "Profili della telecamera per giocare con il controller. Subito hai una telecamera Azione; Ibrido e Classico sono a un comando di distanza.",  -- 147
        "I profili integrati sono bloccati. Attiva la modifica avanzata (/ccam advanced on) o crea una copia: /ccam copy <profile>",  -- 148
        "Impostazione sconosciuta. /ccam settings le elenca.",  -- 149
        "Quel valore è fuori dall'intervallo consentito.",  -- 150
        "Quel valore non è valido.",  -- 151
        "uso: /ccam set <situation> <profile|none>",  -- 152
        "%s: nessuna modifica",  -- 153
        "'%s' forzato. /ccam auto torna alle situazioni.",  -- 154
        "La telecamera segue di nuovo le tue situazioni.",  -- 155
        "uso: /ccam edit <profile> <setting> <value|default>",  -- 156
        "Usa /ccam curve per lo scostamento in base allo zoom.",  -- 157
        "uso: /ccam advanced [on|off]",  -- 158
        "La modifica avanzata è %s.",  -- 159
        "'%s' è tornato alle impostazioni originali.",  -- 160
        "Niente da ripristinare: '%s' non è stato modificato.",  -- 161
        "I profili integrati non possono essere eliminati.",  -- 162
        "Scostamento sopra la spalla specchiato.",  -- 163
        "Scostamento sopra la spalla tornato normale.",  -- 164
        "Le situazioni vengono mantenute per %.1f secondi dopo la fine.",  -- 165
        "uso: /ccam delay <seconds>",  -- 166
        "il pannello delle opzioni non è disponibile in questo client",  -- 167
        "comando sconosciuto '%s'. Digita /ccam help",  -- 168
        "Clic sinistro: profilo successivo. Clic destro: profilo precedente. La prima voce, nessuna modifica, lascia la telecamera com'è.",  -- 169
        "Clic sinistro: profilo successivo. Clic destro: profilo precedente.",  -- 170
        "Premi Ctrl+C per copiare, poi Esc.",  -- 171
        "Incolla qui una stringa ControllerCam (Ctrl+V), poi premi Importa.",  -- 172
        "Profili della telecamera per giocare con il controller. Scegli come si comporta la telecamera in ogni situazione. Clic sinistro su un profilo per il successivo, clic destro per il precedente.",  -- 173
        "Attiva o disattiva il controllo della telecamera. Quando è disattivato, le impostazioni originali della telecamera vengono ripristinate.",  -- 174
        "Telecamera Azione con profili più calmi per città, cavalcature, volo e raid.",  -- 175
        "Evita che la telecamera sfarfalli tra i profili quando una situazione si attiva e disattiva rapidamente.",  -- 176
        "Cambia la spalla sopra la quale guarda la telecamera.",  -- 177
        "Usa questo profilo in ogni situazione.",  -- 178
        "Crea una copia modificabile di questo profilo.",  -- 179
        "Salva le impostazioni attuali della telecamera come nuovo profilo.",  -- 180
        "Mostra una stringa da condividere.",  -- 181
        "Aggiunge un profilo da una stringa condivisa.",  -- 182
        "Elimina questo profilo personalizzato.",  -- 183
        "Riporta questo profilo integrato alle impostazioni originali.",  -- 184
        "Usa il valore predefinito del gioco per questa impostazione.",  -- 185
        "La modifica avanzata è attiva. Le modifiche a un profilo integrato vengono conservate; «Ripristina l'originale» lo riporta com'era.",  -- 186
        "A pesca",  -- 187
        "Al chiuso",  -- 188
        "Situazione sconosciuta. Usa una di:",  -- 189
        "scegliere il profilo per una situazione (/ccam mostra l'elenco)",  -- 190
        "lo spostamento sulla spalla nella forma attuale (forme del druido, lupo spettrale), in percentuale del normale",  -- 191
        "Non sei in nessuna forma.",  -- 192
        "Spostamento sulla spalla in questa forma: %d%%",  -- 193
        "uso: /ccam formoffset <percentuale> (o reset)",  -- 194
        "Il gioco chiederà di nuovo delle sue impostazioni sperimentali della telecamera al prossimo accesso.",  -- 195
        "Il gioco non chiederà più delle impostazioni sperimentali della telecamera (le hai accettate). /ccam notice riporta la domanda.",  -- 196
        "far chiedere di nuovo al gioco delle sue impostazioni sperimentali della telecamera al prossimo accesso",  -- 197
        "Con un nemico come bersaglio, la telecamera si avvicina a %.1f iarde.",  -- 198
        "La telecamera mantiene la distanza con un nemico come bersaglio.",  -- 199
        "uso: /ccam targetzoom <iarde> (0 o off: disattivo)",  -- 200
        "con un nemico come bersaglio, la telecamera si avvicina a questa distanza e poi torna indietro (0: disattivo)",  -- 201
        "Più vicino con un nemico come bersaglio: %.1f iarde",  -- 202
        "Più vicino con un nemico come bersaglio: disattivo",  -- 203
        "Prendi di mira un nemico e la telecamera si avvicina a questa distanza; lascialo e torna dov'era (non in sella). Esplora da lontano, combatti da vicino.",  -- 204
        "ControllerCam: come ti muovi",  -- 205
        "I profili della visuale possono anche impostare come il personaggio si orienta e si gira mentre si muove, e quanto velocemente lo stick gira la visuale. Lasciarli fare o tenere le tue impostazioni?",  -- 206
        "Ora i profili impostano come ti muovi e la velocità dello stick (/ccam movement per cambiarlo).",  -- 207
        "Le tue impostazioni di movimento e dello stick restano invariate (/ccam movement per cambiarlo).",  -- 208
        "Lascia fare ai profili",  -- 209
        "Tieni i miei",  -- 210
        "I profili impostano anche movimento e velocità dello stick",  -- 211
        "Orientamento e rotazione mentre ti muovi, e le velocità della visuale dello stick, impostati da ogni profilo. Disattivato: le tue impostazioni, come le avevi.",  -- 212
        "Campo visivo in base allo zoom",  -- 213
        "Focus sul bersaglio in base allo zoom",  -- 214
        "La sensazione pronta all'uso: da vicino sopra la spalla, allontanando lo zoom torna dolcemente al centro, e da vicino si gira di più verso il bersaglio. Movimento della testa, e la telecamera segue dove corri.",  -- 215
        "usa un profilo ovunque (prova: recommended, action, classic)",  -- 216
        "l'intensità dello scostamento sulla spalla in ogni profilo, in percentuale del normale",  -- 217
        "uso: /ccam offset <percentuale> (da 0 a 200)",  -- 218
        "Intensità dello scostamento sulla spalla: %d%%",  -- 219
        "Selezione rapida:",  -- 220
        "Sposta la telecamera sopra la spalla più all'esterno o di nuovo verso il centro, in ogni profilo. Utile se la taglia del personaggio la fa apparire diversa.",  -- 221
        "Avanzate: mostra e modifica ogni impostazione",  -- 222
        "Mostra tutte le impostazioni, a gruppi, e permette di modificare anche i profili integrati. Le modifiche vengono conservate e «Ripristina l'originale» riporta l'originale.",  -- 223
        "Cambia lo scostamento con lo zoom",  -- 224
        "Quanto di lato a ogni distanza. La telecamera passa dolcemente da un valore al successivo.",  -- 225
        "Cambia il focus sul bersaglio con lo zoom",  -- 226
        "Quanta parte dell'intensità del focus sul bersaglio a ogni distanza. Disattivato: tutta, ovunque.",  -- 227
        "Cambia il campo visivo con lo zoom",  -- 228
        "Il campo visivo a ogni distanza, come parte del tuo. Disattivato: il tuo non viene toccato.",  -- 229
        "%s (da %s a %s iarde)",  -- 230
        "Ora sei a %.1f iarde: %s.",  -- 231
        "Coppie di distanza e valore, per esempio 0:2 8:2 20:0. Vuoto: non cambia con lo zoom. Premi Invio per applicare.",  -- 232
        "in base allo zoom",  -- 233
        "Questo gioco non ha un'impostazione del campo visivo modificabile dagli addon.",  -- 234
        "Le impostazioni non elencate usano il valore predefinito del gioco. Scegli un gruppo qui sotto per vederne le impostazioni.",  -- 235
        "Ai più bastano i profili pronti. Per modificarne uno, crea una copia o seleziona Avanzate per vedere ogni impostazione.",  -- 236
        "Si usa solo se lasci che i profili impostino come ti muovi (prima pagina di ControllerCam).",  -- 237
        "A che distanza si mette la telecamera quando subentra questo profilo.",  -- 238
        "I punti esatti dietro la tabella qui sopra, come distanza:parte. 1 è il tuo.",  -- 239
        "Quanto velocemente lo stick destro gira la telecamera.",  -- 240
        "Quanto velocemente lo stick destro guarda su e giù.",  -- 241
        "La telecamera si porta dietro di te mentre corri.",  -- 242
        "Quanto velocemente la telecamera si porta dietro di te.",  -- 243
        "Quanto velocemente la telecamera torna in piano.",  -- 244
        "Quanto aspetta la telecamera dopo che l'hai mossa tu.",  -- 245
        "0: il personaggio guarda dove corre. 180: resta rivolto in avanti e si sposta di lato.",  -- 246
        "La stessa scelta, mentre combatti.",  -- 247
        "Quando il personaggio si gira mentre giri la telecamera.",  -- 248
        "La cavalcatura si gira dove spingi lo stick.",  -- 249
        "Mentre nuoti, il personaggio si gira dove spingi lo stick.",  -- 250
        "Mentre voli, ti giri dove spingi lo stick.",  -- 251
        "Un solo scostamento a ogni distanza. 0 tiene il personaggio al centro.",  -- 252
        "I punti esatti dietro la tabella qui sopra, come distanza:scostamento.",  -- 253
        "Inclina la visuale con lo zoom per un'angolazione più bassa e cinematografica.",  -- 254
        "Quanto la telecamera si muove con la testa del personaggio. 0 lo disattiva.",  -- 255
        "Quanto di quel movimento quando sei fermo.",  -- 256
        "Quanto di quel movimento mentre corri.",  -- 257
        "Fino a che distanza la telecamera si muove ancora con la testa del personaggio.",  -- 258
        "La telecamera si gira verso il nemico che hai come bersaglio.",  -- 259
        "Con quanta forza gira a sinistra e a destra. 1 è il massimo.",  -- 260
        "Con quanta forza si inclina su e giù. 1 è il massimo.",  -- 261
        "I punti esatti dietro la tabella qui sopra, come distanza:parte. 1 è l'intensità piena.",  -- 262
        "La telecamera si gira verso chi stai parlando.",  -- 263
        "Con quanta forza gira a sinistra e a destra verso quella persona.",  -- 264
        "Con quanta forza si inclina su e giù verso quella persona.",  -- 265
        "Con mouse e tastiera: quando la telecamera torna dietro di te.",  -- 266
        "Inclina la telecamera con colline e pendii. La tua impostazione resta se qui non è definita.",  -- 267
        "A che distanza parte la telecamera in una situazione. Da lì, avvicinala o allontanala come vuoi.",  -- 268
        "Quanto la telecamera sta di lato, perché il personaggio non sia al centro dello schermo.",  -- 269
        "Quanto la telecamera si gira per guardare il bersaglio o chi stai parlando.",  -- 270
        "Quanto la telecamera accompagna la testa del personaggio.",  -- 271
        "Piccoli movimenti che la telecamera fa da sola.",  -- 272
        "Quanto velocemente lo stick muove la telecamera e se la telecamera segue dove corri.",  -- 273
        "Dove guarda il personaggio mentre si muove.",  -- 274
        "Prima persona",  -- 275
        "Sopra la spalla",  -- 276
        "Busto",  -- 277
        "Corpo intero",  -- 278
        "Media distanza",  -- 279
        "Zoom lontano",  -- 280
        "Inclinazione dinamica: spazio sotto il personaggio",  -- 281
        "Più basso: la vista si inclina di più e stai più in basso. Serve l'inclinazione dinamica.",  -- 282
    },
    koKR = {
        "탈것 이용 중",  -- 1
        "비행 중",  -- 2
        "수영 중",  -- 3
        "탈것 탑승 중",  -- 4
        "전투 중",  -- 5
        "공격대 안",  -- 6
        "던전 안",  -- 7
        "도시 또는 여관",  -- 8
        "그 외 모든 곳 (기본)",  -- 9
        "액션",  -- 10
        "하이브리드",  -- 11
        "클래식",  -- 12
        "슈터",  -- 13
        "전술",  -- 14
        "시네마틱",  -- 15
        "대상 집중",  -- 16
        "공격대 시점",  -- 17
        "탈것 순항",  -- 18
        "도시 산책",  -- 19
        "확대/축소",  -- 20
        "컨트롤러",  -- 21
        "방향",  -- 22
        "어깨",  -- 23
        "머리 추적",  -- 24
        "대상",  -- 25
        "부드러움",  -- 26
        "카메라 거리 (야드)",  -- 27
        "스틱 회전 속도 (좌/우)",  -- 28
        "스틱 시선 속도 (상/하)",  -- 29
        "카메라가 이동 방향을 따라감",  -- 30
        "따라가기 속도 (좌/우)",  -- 31
        "따라가기 속도 (상/하)",  -- 32
        "따라가기 재개 전 지연",  -- 33
        "이동 방향 바라보기 (최대 각도)",  -- 34
        "전투 중 이동 방향 바라보기 (최대 각도)",  -- 35
        "카메라와 함께 캐릭터 회전",  -- 36
        "탈것에서 이동 방향 바라보기",  -- 37
        "수영 중 이동 방향 바라보기",  -- 38
        "비행 중 이동 방향 바라보기",  -- 39
        "어깨 너머 오프셋",  -- 40
        "줌에 따른 어깨 너머 오프셋",  -- 41
        "동적 피치 (시네마틱 기울기)",  -- 42
        "머리 추적 강도",  -- 43
        "정지 중 머리 추적",  -- 44
        "이동 중 머리 추적",  -- 45
        "머리 추적 범위",  -- 46
        "대상 쪽 바라보기",  -- 47
        "대상 집중 강도 (좌/우)",  -- 48
        "대상 집중 강도 (상/하)",  -- 49
        "대화 중인 NPC 쪽 바라보기",  -- 50
        "상호작용 집중 강도 (좌/우)",  -- 51
        "상호작용 집중 강도 (상/하)",  -- 52
        "카메라 자동 따라가기 (마우스와 키보드)",  -- 53
        "안 함",  -- 54
        "전투 중",  -- 55
        "항상",  -- 56
        "전투 중 또는 시전 중",  -- 57
        "이동 중에만",  -- 58
        "켜짐",  -- 59
        "꺼짐",  -- 60
        "프로필",  -- 61
        "ControllerCam 사용",  -- 62
        "권장 설정",  -- 63
        "(변경 없음)",  -- 64
        "모든 곳에 사용",  -- 65
        "복사본 만들기",  -- 66
        "현재 카메라 저장",  -- 67
        "내보내기",  -- 68
        "가져오기",  -- 69
        "닫기",  -- 70
        "삭제",  -- 71
        "게임 기본값",  -- 72
        "기본값",  -- 73
        "내 프로필",  -- 74
        "복사본",  -- 75
        "강제",  -- 76
        "사용자 지정",  -- 77
        "변경 없음",  -- 78
        "현재",  -- 79
        "아직 적용 안 됨",  -- 80
        "현재: %s (%s)",  -- 81
        "현재: 아직 적용 안 됨",  -- 82
        "어깨 오프셋 반전 (반대쪽 어깨)",  -- 83
        "상황 종료 후 %.1f초 유지",  -- 84
        "명령어: /ccam help",  -- 85
        "상황별 프로필 (위에서부터 처음 해당하는 것이 적용됨):",  -- 86
        "완료.",  -- 87
        "어디서나 '%s'을(를) 사용합니다.",  -- 88
        "권장 설정을 적용했습니다.",  -- 89
        "'%s'(으)로 저장했습니다.",  -- 90
        "'%s'을(를) 삭제했습니다.",  -- 91
        "사용함",  -- 92
        "사용 안 함. 원래 카메라 설정을 복원했습니다.",  -- 93
        "'%s'을(를) 가져왔습니다. /ccam use \"%s\" 로 사용해 보세요.",  -- 94
        "ControllerCam 프로필 문자열이 아닙니다.",  -- 95
        "가져올 내용이 없습니다.",  -- 96
        "문자열이 너무 길어 프로필이 될 수 없습니다.",  -- 97
        "이 프로필은 더 최신 버전의 ControllerCam으로 만들어졌습니다. 애드온을 업데이트하세요.",  -- 98
        "문자열이 손상되었습니다(체크섬 불일치). 전체를 다시 복사하세요.",  -- 99
        "프로필 이름이 올바르지 않습니다.",  -- 100
        "가져올 수 없음: %s (%s).",  -- 101
        "값이 허용 범위를 벗어났습니다",  -- 102
        "값이 올바르지 않습니다",  -- 103
        "곡선이 올바르지 않습니다",  -- 104
        "이 버전이 모르는 설정이 있습니다",  -- 105
        "설치되었습니다. 액션 카메라가 켜져 있습니다. /ccam use hybrid 또는 /ccam use classic 을 시도해 보세요. /ccam help 로 전체 명령을 볼 수 있습니다.",  -- 106
        "%s도 로드되어 있습니다. 둘 다 카메라를 바꾸므로 서로 충돌합니다. 하나를 비활성화하세요.",  -- 107
        "카메라가 지형을 따라감",  -- 108
        "내 설정",  -- 109
        "원래대로 되돌리기",  -- 110
        "(편집됨)",  -- 111
        "나열되지 않은 모든 항목은 게임 기본값을 사용합니다.",  -- 112
        "클래식과 액션의 중간: 중간 거리, 약한 어깨 너머 오프셋, 부드러운 머리 추적. 카메라가 이동을 따라가면서도 넓은 시야를 유지합니다.",  -- 113
        "게임 기본 카메라: ControllerCam이 관리하는 모든 설정이 기본값으로 돌아갑니다. 카메라 거리와 지형 따라가기 설정은 그대로 둡니다.",  -- 114
        "3인칭 슈터 느낌: 가까운 카메라, 강한 어깨 너머 오프셋, 빠른 스틱 조준. 전투 밖에서는 이동 방향을 보고 달리고, 전투 중에는 카메라 방향을 보며 게걸음으로 움직입니다.",  -- 115
        "더 가깝고 안정적인 엄폐 슈터용 설정: 캐릭터가 항상 카메라와 함께 회전하고, 어깨 너머 오프셋이 크며, 카메라가 저절로 움직이지 않습니다.",  -- 116
        "느리고 넓고 분위기 있는 설정, 퀘스트와 스크린샷용: 동적 피치, 강한 머리 추적, 대화 상대 쪽으로 향하는 카메라.",  -- 117
        "카메라가 현재 대상과 대화 중인 NPC 쪽으로 기울어집니다. 단일 대상 전투에 좋습니다.",  -- 118
        "던전과 공격대용 먼 거리의 안정적인 카메라: 오프셋 없음, 머리 추적 없음, 카메라 흔들림 없음, 빠른 스틱 회전으로 전투 전체를 볼 수 있습니다.",  -- 119
        "탈것용: 방향을 틀 때 뒤로 따라 돌아오는 먼 카메라. 크기가 다른 탈것에서는 오프셋이 불안정해 꺼져 있습니다.",  -- 120
        "비행용: 상승과 하강을 따라가는 먼 카메라.",  -- 121
        "도시용 여유롭고 느린 카메라: 더 가깝고 차분하며 머리 추적이 있습니다.",  -- 122
        "사용자 지정 프로필. 프로필 편집기에서 복제하거나 편집하세요.",  -- 123
        "상태 표시",  -- 124
        "프로필 목록",  -- 125
        "프로필의 느낌과 바꾸는 모든 설정",  -- 126
        "권장 설정: 도시, 탈것, 비행, 공격대에는 더 차분한 프로필을 쓰는 액션 카메라",  -- 127
        "상황과 관계없이 지금 프로필 사용",  -- 128
        "프로필 강제 사용 해제",  -- 129
        "현재 카메라 설정을 새 프로필로 저장",  -- 130
        "프로필의 편집 가능한 복사본 만들기",  -- 131
        "사용자 지정 프로필의 설정 변경 (/ccam settings 로 목록 확인)",  -- 132
        "카메라 거리에 따른 어깨 너머 오프셋, 예: /ccam curve mine 0:2 8:2 20:0",  -- 133
        "기본 제공 프로필도 편집 허용 (/ccam reset <profile> 로 원래대로 복원)",  -- 134
        "편집한 기본 제공 프로필을 원래 설정으로 되돌리기",  -- 135
        "사용자 지정 프로필 삭제",  -- 136
        "공유할 수 있는 문자열 표시",  -- 137
        "공유된 문자열에서 프로필 추가",  -- 138
        "어깨 오프셋을 반대쪽 어깨로 전환",  -- 139
        "상황이 끝난 뒤 유지되는 시간 (기본 1.5)",  -- 140
        "켜기, 또는 끄고 원래 카메라 설정 복원",  -- 141
        "현재 줌, 어깨 오프셋, 모션 설정 표시 (문제 해결용)",  -- 142
        "설정 창 열기 (설정 > 애드온 > ControllerCam)",  -- 143
        "이 목록 표시",  -- 144
        "'%s'은(는) 여러 프로필과 일치합니다. 이름을 더 입력하세요.",  -- 145
        "'%s'(이)라는 프로필이 없습니다. /ccam list 로 확인하세요.",  -- 146
        "컨트롤러 플레이를 위한 카메라 프로필. 설치하면 바로 액션 카메라를 쓰고, 하이브리드와 클래식은 명령어 한 번이면 됩니다.",  -- 147
        "기본 제공 프로필은 잠겨 있습니다. 고급 편집을 켜거나(/ccam advanced on) 복사본을 만드세요: /ccam copy <profile>",  -- 148
        "알 수 없는 설정입니다. /ccam settings 로 목록을 확인하세요.",  -- 149
        "그 값은 허용 범위를 벗어났습니다.",  -- 150
        "그 값이 올바르지 않습니다.",  -- 151
        "사용법: /ccam set <situation> <profile|none>",  -- 152
        "%s: 변경 없음",  -- 153
        "'%s'을(를) 강제 사용합니다. /ccam auto 로 상황별 설정으로 돌아갑니다.",  -- 154
        "카메라가 다시 상황에 따라 바뀝니다.",  -- 155
        "사용법: /ccam edit <profile> <setting> <value|default>",  -- 156
        "줌에 따른 오프셋은 /ccam curve 를 사용하세요.",  -- 157
        "사용법: /ccam advanced [on|off]",  -- 158
        "고급 편집: %s.",  -- 159
        "'%s'이(가) 원래 설정으로 돌아갔습니다.",  -- 160
        "되돌릴 내용 없음: '%s'은(는) 편집되지 않았습니다.",  -- 161
        "기본 제공 프로필은 삭제할 수 없습니다.",  -- 162
        "어깨 오프셋이 반전되었습니다.",  -- 163
        "어깨 오프셋이 원래대로 돌아왔습니다.",  -- 164
        "상황은 종료 후 %.1f초 동안 유지됩니다.",  -- 165
        "사용법: /ccam delay <seconds>",  -- 166
        "이 클라이언트에서는 설정 창을 사용할 수 없습니다",  -- 167
        "알 수 없는 명령어 '%s'. /ccam help 를 입력하세요",  -- 168
        "좌클릭: 다음 프로필. 우클릭: 이전 프로필. 첫 항목인 변경 없음은 카메라를 그대로 둡니다.",  -- 169
        "좌클릭: 다음 프로필. 우클릭: 이전 프로필.",  -- 170
        "Ctrl+C로 복사한 뒤 Esc를 누르세요.",  -- 171
        "여기에 ControllerCam 문자열을 붙여넣고(Ctrl+V) 가져오기를 누르세요.",  -- 172
        "컨트롤러 플레이를 위한 카메라 프로필. 각 상황에서 카메라가 어떤 느낌일지 고르세요. 프로필을 좌클릭하면 다음, 우클릭하면 이전 프로필로 바뀝니다.",  -- 173
        "카메라 제어를 켜거나 끕니다. 끄면 원래 카메라 설정이 복원됩니다.",  -- 174
        "도시, 탈것, 비행, 공격대에는 더 차분한 프로필을 쓰는 액션 카메라.",  -- 175
        "상황이 빠르게 켜지고 꺼질 때 카메라가 프로필 사이를 깜빡이며 오가는 것을 막습니다.",  -- 176
        "카메라가 넘겨다보는 어깨를 바꿉니다.",  -- 177
        "모든 상황에서 이 프로필을 사용합니다.",  -- 178
        "이 프로필의 편집 가능한 복사본을 만듭니다.",  -- 179
        "현재 카메라 설정을 새 프로필로 저장합니다.",  -- 180
        "공유할 수 있는 문자열을 표시합니다.",  -- 181
        "공유된 문자열에서 프로필을 추가합니다.",  -- 182
        "이 사용자 지정 프로필을 삭제합니다.",  -- 183
        "이 기본 제공 프로필을 원래 설정으로 되돌립니다.",  -- 184
        "이 설정에 게임 기본값을 사용합니다.",  -- 185
        "고급 편집이 켜져 있습니다. 기본 제공 프로필의 변경 사항은 유지되며 \"원래대로 되돌리기\"로 복원할 수 있습니다.",  -- 186
        "낚시 중",  -- 187
        "실내",  -- 188
        "알 수 없는 상황입니다. 다음 중 하나를 사용하세요:",  -- 189
        "한 상황에 사용할 프로필 선택 (/ccam 으로 목록 표시)",  -- 190
        "현재 변신 상태(드루이드 변신, 늑대 정령)의 어깨 시점 이동, 기본값 대비 퍼센트",  -- 191
        "변신 상태가 아닙니다.",  -- 192
        "이 변신 상태의 어깨 시점 이동: %d%%",  -- 193
        "사용법: /ccam formoffset <퍼센트> (또는 reset)",  -- 194
        "다음 접속 시 게임이 실험적 카메라 설정에 대해 다시 묻습니다.",  -- 195
        "게임이 더 이상 실험적 카메라 설정에 대해 묻지 않습니다 (수락했습니다). /ccam notice 로 질문을 다시 받을 수 있습니다.",  -- 196
        "다음 접속 시 게임이 실험적 카메라 설정에 대해 다시 묻게 합니다",  -- 197
        "적을 대상으로 잡으면 카메라가 %.1f야드까지 다가옵니다.",  -- 198
        "적을 대상으로 잡아도 카메라 거리가 그대로입니다.",  -- 199
        "사용법: /ccam targetzoom <야드> (0 또는 off: 끔)",  -- 200
        "적을 대상으로 잡으면 카메라가 이만큼 다가왔다가 다시 물러납니다 (0: 끔)",  -- 201
        "적 대상 시 가까이: %.1f야드",  -- 202
        "적 대상 시 가까이: 끔",  -- 203
        "적을 대상으로 잡으면 카메라가 이 거리까지 다가오고, 놓으면 원래 위치로 돌아갑니다 (탈것 탑승 중 제외). 멀리서 둘러보고, 가까이서 싸우세요.",  -- 204
        "ControllerCam: 이동 방식",  -- 205
        "카메라 프로필은 이동할 때 캐릭터가 바라보고 회전하는 방식과 스틱이 카메라를 돌리는 속도도 설정할 수 있습니다. 프로필에 맡길까요, 아니면 지금 설정을 유지할까요?",  -- 206
        "이제 프로필이 이동 방식과 스틱 속도를 설정합니다 (/ccam movement로 변경).",  -- 207
        "이동 및 스틱 설정은 지금 그대로 유지됩니다 (/ccam movement로 변경).",  -- 208
        "프로필에 맡기기",  -- 209
        "내 설정 유지",  -- 210
        "프로필이 이동 방식과 스틱 속도도 설정",  -- 211
        "이동할 때의 방향과 회전, 스틱의 카메라 속도를 각 프로필이 설정합니다. 끄면: 원래 쓰던 내 설정 그대로.",  -- 212
        "확대/축소별 시야각",  -- 213
        "확대/축소별 대상 집중",  -- 214
        "설치 즉시 쓰는 느낌: 가까이에서는 어깨 너머로, 멀어질수록 부드럽게 가운데로 돌아오며, 가까울 때 대상 쪽으로 가장 많이 돌아갑니다. 머리 추적이 켜지고 카메라가 달리는 방향을 따라갑니다.",  -- 215
        "모든 곳에 프로필 하나 사용 (예: recommended, action, classic)",  -- 216
        "모든 프로필의 어깨 오프셋 강도 (기본의 백분율)",  -- 217
        "사용법: /ccam offset <퍼센트> (0~200)",  -- 218
        "어깨 오프셋 강도: %d%%",  -- 219
        "빠른 선택:",  -- 220
        "모든 프로필에서 어깨 너머 카메라를 더 바깥으로 보내거나 가운데로 되돌립니다. 캐릭터 크기 때문에 위치가 다르게 보일 때 유용합니다.",  -- 221
        "고급: 모든 설정 보기 및 편집",  -- 222
        "모든 설정을 묶음별로 보여 주고 기본 제공 프로필도 변경할 수 있게 합니다. 변경 사항은 유지되며 \"원래대로 되돌리기\"로 원본을 복원할 수 있습니다.",  -- 223
        "확대/축소에 따라 오프셋 바꾸기",  -- 224
        "거리별로 옆으로 치우치는 정도입니다. 카메라는 한 값에서 다음 값으로 부드럽게 넘어갑니다.",  -- 225
        "확대/축소에 따라 대상 집중 바꾸기",  -- 226
        "거리별로 대상 집중 강도를 얼마나 쓸지 정합니다. 끄면 어디서나 전부 씁니다.",  -- 227
        "확대/축소에 따라 시야각 바꾸기",  -- 228
        "거리별 시야각을 내 시야각에 대한 비율로 정합니다. 끄면 내 설정을 그대로 둡니다.",  -- 229
        "%s (%s~%s야드)",  -- 230
        "지금 거리는 %.1f야드입니다: %s.",  -- 231
        "거리와 값의 쌍, 예: 0:2 8:2 20:0. 비워 두면 확대/축소를 따르지 않습니다. Enter를 눌러 적용하세요.",  -- 232
        "확대/축소별",  -- 233
        "이 게임에는 애드온이 바꿀 수 있는 시야각 설정이 없습니다.",  -- 234
        "나열되지 않은 설정은 게임 기본값을 사용합니다. 아래에서 묶음을 고르면 해당 설정이 보입니다.",  -- 235
        "대부분은 기본 프로필이면 충분합니다. 바꾸려면 복사본을 만들거나 고급을 체크해 모든 설정을 확인하세요.",  -- 236
        "프로필이 이동 방식을 설정하도록 허용해야 적용됩니다 (ControllerCam 첫 페이지).",  -- 237
        "이 프로필이 적용될 때 카메라가 놓이는 거리입니다.",  -- 238
        "위 표의 정확한 값입니다 (거리:비율). 1은 내 시야각입니다.",  -- 239
        "오른쪽 스틱이 카메라를 돌리는 속도입니다.",  -- 240
        "오른쪽 스틱으로 위아래를 보는 속도입니다.",  -- 241
        "달리면 카메라가 뒤로 돌아옵니다.",  -- 242
        "카메라가 뒤로 돌아오는 속도입니다.",  -- 243
        "카메라가 다시 수평으로 돌아오는 속도입니다.",  -- 244
        "직접 카메라를 움직인 뒤 카메라가 기다리는 시간입니다.",  -- 245
        "0: 캐릭터가 달리는 방향을 바라봅니다. 180: 계속 앞을 보며 옆걸음으로 움직입니다.",  -- 246
        "전투 중에 적용되는 같은 설정입니다.",  -- 247
        "카메라를 돌릴 때 캐릭터가 함께 도는 조건입니다.",  -- 248
        "탈것이 스틱을 미는 방향을 바라봅니다.",  -- 249
        "수영할 때 캐릭터가 스틱을 미는 방향을 바라봅니다.",  -- 250
        "비행할 때 스틱을 미는 방향을 바라봅니다.",  -- 251
        "모든 거리에 같은 오프셋을 씁니다. 0이면 캐릭터가 가운데에 있습니다.",  -- 252
        "위 표의 정확한 값입니다 (거리:오프셋).",  -- 253
        "확대/축소에 따라 시점을 기울여 낮고 영화 같은 각도를 만듭니다.",  -- 254
        "카메라가 캐릭터의 머리를 따라 움직이는 정도입니다. 0은 끔입니다.",  -- 255
        "가만히 서 있을 때 그 움직임의 크기입니다.",  -- 256
        "달릴 때 그 움직임의 크기입니다.",  -- 257
        "카메라가 캐릭터의 머리를 따라 움직이는 최대 거리 범위입니다.",  -- 258
        "대상으로 잡은 적 쪽으로 카메라가 돌아갑니다.",  -- 259
        "좌우로 돌아가는 힘입니다. 1이 가장 강합니다.",  -- 260
        "위아래로 기울어지는 힘입니다. 1이 가장 강합니다.",  -- 261
        "위 표의 정확한 값입니다 (거리:비율). 1은 최대 강도입니다.",  -- 262
        "대화 중인 상대 쪽으로 카메라가 돌아갑니다.",  -- 263
        "상대를 향해 좌우로 돌아가는 힘입니다.",  -- 264
        "상대를 향해 위아래로 기울어지는 힘입니다.",  -- 265
        "마우스와 키보드 사용 시: 카메라가 뒤로 돌아오는 때입니다.",  -- 266
        "언덕과 경사에 따라 카메라를 기울입니다. 여기서 정하지 않으면 내 설정이 유지됩니다.",  -- 267
        "상황이 시작될 때의 카메라 거리입니다. 그 뒤로는 원하는 대로 확대하거나 축소할 수 있습니다.",  -- 268
        "캐릭터가 화면 가운데에 오지 않도록 카메라를 옆으로 두는 정도입니다.",  -- 269
        "카메라가 대상이나 대화 상대를 보려고 돌아가는 정도입니다.",  -- 270
        "카메라가 캐릭터의 머리를 따라 움직이는 정도입니다.",  -- 271
        "카메라가 스스로 하는 작은 움직임입니다.",  -- 272
        "스틱이 카메라를 움직이는 속도와 카메라가 달리는 방향을 따라갈지 정합니다.",  -- 273
        "이동할 때 캐릭터가 바라보는 방향입니다.",  -- 274
        "1인칭",  -- 275
        "어깨 너머",  -- 276
        "상반신",  -- 277
        "전신",  -- 278
        "중거리",  -- 279
        "최대한 멀리",  -- 280
        "동적 기울기: 캐릭터 아래 여백",  -- 281
        "낮을수록 더 기울고 캐릭터가 화면 아래쪽에 놓입니다. 동적 기울기가 필요합니다.",  -- 282
    },
    ptBR = {
        "Em um veículo",  -- 1
        "Voando",  -- 2
        "Nadando",  -- 3
        "Montado",  -- 4
        "Em combate",  -- 5
        "Em uma raide",  -- 6
        "Em uma masmorra",  -- 7
        "Em uma cidade ou estalagem",  -- 8
        "Em qualquer outro lugar (padrão)",  -- 9
        "Ação",  -- 10
        "Híbrido",  -- 11
        "Clássico",  -- 12
        "Tiro",  -- 13
        "Tático",  -- 14
        "Cinematográfico",  -- 15
        "Foco no alvo",  -- 16
        "Visão de raide",  -- 17
        "Cruzeiro montado",  -- 18
        "Passeio pela cidade",  -- 19
        "Zoom",  -- 20
        "Controle",  -- 21
        "Direção",  -- 22
        "Ombro",  -- 23
        "Rastreamento da cabeça",  -- 24
        "Alvos",  -- 25
        "Suavização",  -- 26
        "Distância da câmera (jardas)",  -- 27
        "Velocidade de giro do analógico (esquerda/direita)",  -- 28
        "Velocidade de olhar do analógico (cima/baixo)",  -- 29
        "A câmera segue a direção do movimento",  -- 30
        "Velocidade de acompanhamento (esquerda/direita)",  -- 31
        "Velocidade de acompanhamento (cima/baixo)",  -- 32
        "Atraso antes de retomar o acompanhamento",  -- 33
        "Olhar na direção do movimento (ângulo máx.)",  -- 34
        "Olhar na direção do movimento em combate (ângulo máx.)",  -- 35
        "Girar o personagem com a câmera",  -- 36
        "Olhar na direção do movimento na montaria",  -- 37
        "Olhar na direção do movimento ao nadar",  -- 38
        "Olhar na direção do movimento ao voar",  -- 39
        "Deslocamento sobre o ombro",  -- 40
        "Deslocamento sobre o ombro por zoom",  -- 41
        "Inclinação dinâmica (cinematográfica)",  -- 42
        "Intensidade do rastreamento da cabeça",  -- 43
        "Rastreamento da cabeça parado",  -- 44
        "Rastreamento da cabeça em movimento",  -- 45
        "Alcance do rastreamento da cabeça",  -- 46
        "Olhar para o alvo",  -- 47
        "Intensidade do foco no alvo (esquerda/direita)",  -- 48
        "Intensidade do foco no alvo (cima/baixo)",  -- 49
        "Olhar para os NPCs com quem você fala",  -- 50
        "Intensidade do foco de interação (esquerda/direita)",  -- 51
        "Intensidade do foco de interação (cima/baixo)",  -- 52
        "Acompanhamento automático da câmera (mouse e teclado)",  -- 53
        "nunca",  -- 54
        "em combate",  -- 55
        "sempre",  -- 56
        "em combate ou ao conjurar",  -- 57
        "apenas ao se mover",  -- 58
        "ligado",  -- 59
        "desligado",  -- 60
        "Perfis",  -- 61
        "Ativar ControllerCam",  -- 62
        "Configuração recomendada",  -- 63
        "(sem alteração)",  -- 64
        "Usar em todo lugar",  -- 65
        "Fazer uma cópia",  -- 66
        "Salvar minha câmera atual",  -- 67
        "Exportar",  -- 68
        "Importar",  -- 69
        "Fechar",  -- 70
        "Excluir",  -- 71
        "padrão do jogo",  -- 72
        "Padrão",  -- 73
        "Meu perfil",  -- 74
        "cópia",  -- 75
        "forçado",  -- 76
        "personalizado",  -- 77
        "sem alteração",  -- 78
        "atual",  -- 79
        "nada aplicado ainda",  -- 80
        "Agora: %s (%s)",  -- 81
        "Agora: nada aplicado ainda",  -- 82
        "Espelhar o deslocamento (outro ombro)",  -- 83
        "Manter uma situação por %.1f s após o fim",  -- 84
        "Comandos: /ccam help",  -- 85
        "Perfil para cada situação (vale a primeira que se aplica, de cima para baixo):",  -- 86
        "Pronto.",  -- 87
        "Usando '%s' em todo lugar.",  -- 88
        "Configuração recomendada aplicada.",  -- 89
        "Salvo como '%s'.",  -- 90
        "'%s' excluído.",  -- 91
        "ativado",  -- 92
        "desativado. Suas configurações originais de câmera foram restauradas.",  -- 93
        "'%s' importado. Experimente com /ccam use \"%s\".",  -- 94
        "Isso não é uma sequência de perfil do ControllerCam.",  -- 95
        "Nada para importar.",  -- 96
        "A sequência é longa demais para ser um perfil.",  -- 97
        "Este perfil foi criado com uma versão mais nova do ControllerCam. Atualize o addon.",  -- 98
        "A sequência está danificada (checksum não confere). Copie-a novamente, por completo.",  -- 99
        "O perfil não tem um nome válido.",  -- 100
        "Não é possível importar: %s (%s).",  -- 101
        "um valor está fora do intervalo permitido",  -- 102
        "um valor não é válido",  -- 103
        "uma curva não é válida",  -- 104
        "contém uma configuração que esta versão não conhece",  -- 105
        "Instalado. A câmera Ação está ativa. Experimente /ccam use hybrid ou /ccam use classic; /ccam help lista tudo.",  -- 106
        "%s também está carregado. Os dois alteram a câmera e vão conflitar. Desative um deles.",  -- 107
        "A câmera segue o terreno",  -- 108
        "sua configuração",  -- 109
        "Restaurar o original",  -- 110
        "(editado)",  -- 111
        "Tudo que não está listado usa o padrão do jogo.",  -- 112
        "Entre Clássico e Ação: distância média, um leve deslocamento sobre o ombro e rastreamento suave da cabeça. A câmera segue seu movimento, mas você mantém uma visão ampla.",  -- 113
        "A câmera original do jogo: todas as configurações gerenciadas pelo ControllerCam voltam ao padrão. Sua distância de câmera e sua configuração de seguir o terreno não são alteradas.",  -- 114
        "Sensação de tiro em terceira pessoa: câmera fechada, forte deslocamento sobre o ombro, mira rápida com o analógico. Fora de combate você corre olhando na direção do movimento; em combate você se desloca lateralmente olhando para a câmera.",  -- 115
        "Ainda mais perto e estável, para jogo de tiro com cobertura: seu personagem sempre gira com a câmera, o deslocamento sobre o ombro é grande e a câmera não se move sozinha.",  -- 116
        "Lenta, ampla e atmosférica, para missões e capturas de tela: inclinação dinâmica, forte rastreamento da cabeça e uma câmera que se vira para quem você conversa.",  -- 117
        "A câmera se inclina para o alvo atual e para os NPCs com quem você fala. Boa para lutas contra um único alvo.",  -- 118
        "Uma câmera distante e estável para masmorras e raides: sem deslocamento, sem rastreamento da cabeça, sem deriva e com giro rápido do analógico para ver toda a luta.",  -- 119
        "Para cavalgar: uma câmera distante que gira atrás de você ao conduzir. O deslocamento fica desligado porque montarias de tamanhos diferentes o tornam pouco confiável.",  -- 120
        "Para voar: uma câmera distante que acompanha suas subidas e mergulhos.",  -- 121
        "Uma câmera relaxada e mais lenta para cidades: mais próxima, calma e com rastreamento da cabeça.",  -- 122
        "Perfil personalizado. Duplique ou edite no editor de perfis.",  -- 123
        "mostrar o status",  -- 124
        "listar os perfis",  -- 125
        "como um perfil se comporta e todas as configurações que ele altera",  -- 126
        "a configuração recomendada: câmera de Ação com perfis mais calmos para cidades, montarias, voo e raides",  -- 127
        "usar um perfil agora, qualquer que seja a situação",  -- 128
        "parar de forçar um perfil",  -- 129
        "salvar suas configurações atuais de câmera como um novo perfil",  -- 130
        "fazer uma cópia editável de um perfil",  -- 131
        "alterar uma configuração de um perfil personalizado (/ccam settings lista todas)",  -- 132
        "deslocamento sobre o ombro por distância da câmera, ex.: /ccam curve mine 0:2 8:2 20:0",  -- 133
        "permitir editar também os perfis integrados (/ccam reset <profile> restaura o original)",  -- 134
        "devolver um perfil integrado editado às configurações originais",  -- 135
        "excluir um perfil personalizado",  -- 136
        "mostrar uma sequência que você pode compartilhar",  -- 137
        "adicionar um perfil a partir de uma sequência compartilhada",  -- 138
        "trocar o deslocamento para o outro ombro",  -- 139
        "por quanto tempo uma situação é mantida após o fim (padrão 1,5)",  -- 140
        "ligar, ou desligar e restaurar suas configurações originais de câmera",  -- 141
        "mostrar agora o zoom, o deslocamento e as configurações de movimento (para diagnóstico)",  -- 142
        "abrir o painel de opções (Opções > AddOns > ControllerCam)",  -- 143
        "mostrar esta lista",  -- 144
        "'%s' corresponde a mais de um perfil. Digite mais do nome.",  -- 145
        "Não há perfil chamado '%s'. /ccam list mostra todos.",  -- 146
        "Perfis de câmera para jogar com controle. Logo de início você tem uma câmera de Ação; Híbrido e Clássico estão a um comando.",  -- 147
        "Os perfis integrados estão bloqueados. Ative a edição avançada (/ccam advanced on) ou faça uma cópia: /ccam copy <profile>",  -- 148
        "Configuração desconhecida. /ccam settings lista todas.",  -- 149
        "Esse valor está fora do intervalo permitido.",  -- 150
        "Esse valor não é válido.",  -- 151
        "uso: /ccam set <situation> <profile|none>",  -- 152
        "%s: sem alteração",  -- 153
        "Forçando '%s'. /ccam auto volta às situações.",  -- 154
        "A câmera volta a seguir suas situações.",  -- 155
        "uso: /ccam edit <profile> <setting> <value|default>",  -- 156
        "Use /ccam curve para o deslocamento por zoom.",  -- 157
        "uso: /ccam advanced [on|off]",  -- 158
        "A edição avançada está %s.",  -- 159
        "'%s' voltou às configurações originais.",  -- 160
        "Nada para restaurar: '%s' não foi editado.",  -- 161
        "Os perfis integrados não podem ser excluídos.",  -- 162
        "Deslocamento sobre o ombro espelhado.",  -- 163
        "Deslocamento sobre o ombro de volta ao normal.",  -- 164
        "As situações são mantidas por %.1f segundos após o fim.",  -- 165
        "uso: /ccam delay <seconds>",  -- 166
        "o painel de opções não está disponível neste cliente",  -- 167
        "comando desconhecido '%s'. Digite /ccam help",  -- 168
        "Clique esquerdo: próximo perfil. Clique direito: perfil anterior. A primeira entrada, sem alteração, deixa a câmera como está.",  -- 169
        "Clique esquerdo: próximo perfil. Clique direito: perfil anterior.",  -- 170
        "Pressione Ctrl+C para copiar e depois Esc.",  -- 171
        "Cole aqui uma sequência do ControllerCam (Ctrl+V) e pressione Importar.",  -- 172
        "Perfis de câmera para jogar com controle. Escolha como a câmera se comporta em cada situação. Clique esquerdo em um perfil vai para o próximo; clique direito, para o anterior.",  -- 173
        "Liga ou desliga o controle da câmera. Desligado, suas configurações originais de câmera são restauradas.",  -- 174
        "Câmera de Ação com perfis mais calmos para cidades, montarias, voo e raides.",  -- 175
        "Evita que a câmera fique alternando entre perfis quando uma situação liga e desliga rapidamente.",  -- 176
        "Troca o ombro sobre o qual a câmera olha.",  -- 177
        "Usa este perfil em todas as situações.",  -- 178
        "Cria uma cópia editável deste perfil.",  -- 179
        "Salva as configurações atuais de câmera como um novo perfil.",  -- 180
        "Mostra uma sequência que você pode compartilhar.",  -- 181
        "Adiciona um perfil a partir de uma sequência compartilhada.",  -- 182
        "Exclui este perfil personalizado.",  -- 183
        "Devolve este perfil integrado às configurações originais.",  -- 184
        "Usar o padrão do jogo para esta configuração.",  -- 185
        "A edição avançada está ativada. As alterações em um perfil integrado são mantidas; «Restaurar o original» o recupera.",  -- 186
        "Pescando",  -- 187
        "Em ambientes internos",  -- 188
        "Situação desconhecida. Use uma destas:",  -- 189
        "escolher o perfil para uma situação (/ccam mostra a lista)",  -- 190
        "o deslocamento de ombro na forma em que você está (formas de druida, lobo fantasma), em porcentagem do normal",  -- 191
        "Você não está em nenhuma forma.",  -- 192
        "Deslocamento de ombro nesta forma: %d%%",  -- 193
        "uso: /ccam formoffset <porcentagem> (ou reset)",  -- 194
        "O jogo perguntará novamente sobre suas configurações experimentais de câmera no próximo login.",  -- 195
        "O jogo não perguntará mais sobre as configurações experimentais de câmera (você as aceitou). /ccam notice traz a pergunta de volta.",  -- 196
        "fazer o jogo perguntar novamente sobre suas configurações experimentais de câmera no próximo login",  -- 197
        "Com um inimigo como alvo, a câmera se aproxima a %.1f jardas.",  -- 198
        "A câmera mantém a distância com um inimigo como alvo.",  -- 199
        "uso: /ccam targetzoom <jardas> (0 ou off: desligado)",  -- 200
        "com um inimigo como alvo, a câmera se aproxima a esta distância e depois volta (0: desligado)",  -- 201
        "Mais perto com um inimigo como alvo: %.1f jardas",  -- 202
        "Mais perto com um inimigo como alvo: desligado",  -- 203
        "Mire um inimigo e a câmera se aproxima a esta distância; solte-o e ela volta para onde estava (não montado). Explore de longe, lute de perto.",  -- 204
        "ControllerCam: como você se move",  -- 205
        "Os perfis de câmera também podem definir como seu personagem se vira e gira ao se mover, e a velocidade com que o analógico gira a câmera. Deixar que façam isso, ou manter suas próprias configurações?",  -- 206
        "Agora os perfis definem como você se move e a velocidade do analógico (/ccam movement para mudar).",  -- 207
        "Suas próprias configurações de movimento e do analógico são mantidas (/ccam movement para mudar).",  -- 208
        "Deixar os perfis definirem",  -- 209
        "Manter os meus",  -- 210
        "Os perfis também definem o movimento e a velocidade do analógico",  -- 211
        "A orientação e o giro ao se mover, e as velocidades de câmera do analógico, definidos por cada perfil. Desligado: suas próprias configurações, como você as tinha.",  -- 212
        "Campo de visão por zoom",  -- 213
        "Foco no alvo por zoom",  -- 214
        "A sensação pronta para usar: de perto, sobre o ombro; ao afastar o zoom, volta suavemente ao centro, e é de perto que mais se vira para o seu alvo. Com rastreamento da cabeça, e a câmera segue para onde você corre.",  -- 215
        "usar um perfil em todo lugar (experimente: recommended, action, classic)",  -- 216
        "a intensidade do deslocamento do ombro em todos os perfis, em porcentagem do normal",  -- 217
        "uso: /ccam offset <porcentagem> (0 a 200)",  -- 218
        "Intensidade do deslocamento do ombro: %d%%",  -- 219
        "Escolha rápida:",  -- 220
        "Afasta a câmera sobre o ombro ou a traz de volta ao centro, em todos os perfis. Útil se o tamanho do seu personagem a deixa diferente.",  -- 221
        "Avançado: ver e editar todas as configurações",  -- 222
        "Mostra todas as configurações, em grupos, e permite alterar também os perfis integrados. Suas alterações são mantidas e «Restaurar o original» traz o original de volta.",  -- 223
        "Mudar o deslocamento com o zoom",  -- 224
        "Quanto para o lado em cada distância. A câmera passa suavemente de um valor ao outro.",  -- 225
        "Mudar o foco no alvo com o zoom",  -- 226
        "Quanto da força do foco no alvo é usado em cada distância. Desligado: toda ela, em qualquer distância.",  -- 227
        "Mudar o campo de visão com o zoom",  -- 228
        "O campo de visão em cada distância, como parte do seu. Desligado: o seu não é alterado.",  -- 229
        "%s (de %s a %s jardas)",  -- 230
        "Você está a %.1f jardas agora: %s.",  -- 231
        "Pares de distância e valor, por exemplo 0:2 8:2 20:0. Vazio: não varia com o zoom. Pressione Enter para aplicar.",  -- 232
        "por zoom",  -- 233
        "Este jogo não tem uma configuração de campo de visão que os addons possam mudar.",  -- 234
        "As configurações não listadas usam o padrão do jogo. Escolha um grupo abaixo para ver as configurações dele.",  -- 235
        "Para a maioria, os perfis prontos bastam. Para mudar um, faça uma cópia ou marque Avançado para ver todas as configurações.",  -- 236
        "Só vale se você deixar os perfis definirem como você se move (primeira página do ControllerCam).",  -- 237
        "A que distância a câmera fica quando este perfil entra.",  -- 238
        "Os pontos exatos da tabela acima, como distância:parte. 1 é o seu.",  -- 239
        "A velocidade com que o analógico direito gira a câmera.",  -- 240
        "A velocidade com que o analógico direito olha para cima e para baixo.",  -- 241
        "A câmera vai para trás de você enquanto corre.",  -- 242
        "A rapidez com que a câmera vai para trás de você.",  -- 243
        "A rapidez com que a câmera volta a se nivelar.",  -- 244
        "Quanto a câmera espera depois que você mesmo a move.",  -- 245
        "0: seu personagem olha para onde corre. 180: continua olhando para a frente e anda de lado.",  -- 246
        "A mesma escolha, enquanto você está em combate.",  -- 247
        "Quando seu personagem gira junto ao girar a câmera.",  -- 248
        "Sua montaria se vira para onde você empurra o analógico.",  -- 249
        "Ao nadar, seu personagem se vira para onde você empurra o analógico.",  -- 250
        "Ao voar, você se vira para onde empurra o analógico.",  -- 251
        "Um só deslocamento em qualquer distância. 0 mantém seu personagem no centro.",  -- 252
        "Os pontos exatos da tabela acima, como distância:deslocamento.",  -- 253
        "Inclina a visão com o zoom, para um ângulo mais baixo e cinematográfico.",  -- 254
        "O quanto a câmera se move com a cabeça do personagem. 0 desliga.",  -- 255
        "Quanto desse movimento quando você está parado.",  -- 256
        "Quanto desse movimento enquanto você corre.",  -- 257
        "Até que distância a câmera ainda se move com a cabeça do personagem.",  -- 258
        "A câmera se vira para o inimigo que você tem como alvo.",  -- 259
        "Com quanta força ela gira para os lados. 1 é o mais forte.",  -- 260
        "Com quanta força ela se inclina para cima e para baixo. 1 é o mais forte.",  -- 261
        "Os pontos exatos da tabela acima, como distância:parte. 1 é a força total.",  -- 262
        "A câmera se vira para a pessoa com quem você está falando.",  -- 263
        "Com quanta força ela gira para os lados na direção dela.",  -- 264
        "Com quanta força ela se inclina para cima e para baixo na direção dela.",  -- 265
        "Com mouse e teclado: quando a câmera volta para trás de você.",  -- 266
        "Inclina a câmera com morros e ladeiras. A sua configuração é mantida se não for definida aqui.",  -- 267
        "A que distância a câmera começa em cada situação. A partir daí, aproxime ou afaste como quiser.",  -- 268
        "O quanto a câmera fica para o lado, para o personagem não ficar no meio da tela.",  -- 269
        "O quanto a câmera se vira para olhar o seu alvo ou a pessoa com quem você fala.",  -- 270
        "O quanto a câmera acompanha a cabeça do personagem.",  -- 271
        "Pequenos movimentos que a câmera faz sozinha.",  -- 272
        "A velocidade com que o analógico move a câmera e se ela segue para onde você corre.",  -- 273
        "Para onde seu personagem olha ao se mover.",  -- 274
        "Primeira pessoa",  -- 275
        "Sobre o ombro",  -- 276
        "Tronco",  -- 277
        "Corpo inteiro",  -- 278
        "Distância média",  -- 279
        "Afastado",  -- 280
        "Inclinação dinâmica: espaço sob o personagem",  -- 281
        "Menor: a visão inclina mais e você fica mais abaixo na tela. Requer inclinação dinâmica.",  -- 282
    },
    ruRU = {
        "В транспорте",  -- 1
        "Полет",  -- 2
        "Плавание",  -- 3
        "Верхом",  -- 4
        "В бою",  -- 5
        "В рейде",  -- 6
        "В подземелье",  -- 7
        "В городе или таверне",  -- 8
        "Во всех остальных случаях (по умолчанию)",  -- 9
        "Экшен",  -- 10
        "Гибрид",  -- 11
        "Классика",  -- 12
        "Шутер",  -- 13
        "Тактика",  -- 14
        "Кинематограф",  -- 15
        "Фокус на цели",  -- 16
        "Обзор рейда",  -- 17
        "Поездка верхом",  -- 18
        "Прогулка по городу",  -- 19
        "Масштаб",  -- 20
        "Контроллер",  -- 21
        "Направление",  -- 22
        "Плечо",  -- 23
        "Движение головы",  -- 24
        "Цели",  -- 25
        "Сглаживание",  -- 26
        "Расстояние камеры (ярды)",  -- 27
        "Скорость поворота стиком (влево/вправо)",  -- 28
        "Скорость наклона стиком (вверх/вниз)",  -- 29
        "Камера следует за направлением движения",  -- 30
        "Скорость слежения (влево/вправо)",  -- 31
        "Скорость слежения (вверх/вниз)",  -- 32
        "Задержка перед возобновлением слежения",  -- 33
        "Смотреть по направлению движения (макс. угол)",  -- 34
        "Смотреть по направлению движения в бою (макс. угол)",  -- 35
        "Поворачивать персонажа вместе с камерой",  -- 36
        "Смотреть по направлению движения верхом",  -- 37
        "Смотреть по направлению движения при плавании",  -- 38
        "Смотреть по направлению движения в полете",  -- 39
        "Смещение за плечо",  -- 40
        "Смещение за плечо по масштабу",  -- 41
        "Динамический наклон (кинематографический)",  -- 42
        "Сила движения головы",  -- 43
        "Движение головы на месте",  -- 44
        "Движение головы в движении",  -- 45
        "Диапазон движения головы",  -- 46
        "Смотреть на цель",  -- 47
        "Сила фокуса на цели (влево/вправо)",  -- 48
        "Сила фокуса на цели (вверх/вниз)",  -- 49
        "Смотреть на NPC, с которым вы говорите",  -- 50
        "Сила фокуса при взаимодействии (влево/вправо)",  -- 51
        "Сила фокуса при взаимодействии (вверх/вниз)",  -- 52
        "Автоследование камеры (мышь и клавиатура)",  -- 53
        "никогда",  -- 54
        "в бою",  -- 55
        "всегда",  -- 56
        "в бою или при сотворении",  -- 57
        "только в движении",  -- 58
        "вкл",  -- 59
        "выкл",  -- 60
        "Профили",  -- 61
        "Включить ControllerCam",  -- 62
        "Рекомендуемая настройка",  -- 63
        "(без изменений)",  -- 64
        "Использовать везде",  -- 65
        "Создать копию",  -- 66
        "Сохранить текущую камеру",  -- 67
        "Экспорт",  -- 68
        "Импорт",  -- 69
        "Закрыть",  -- 70
        "Удалить",  -- 71
        "по умолчанию",  -- 72
        "По умолч.",  -- 73
        "Мой профиль",  -- 74
        "копия",  -- 75
        "принудительно",  -- 76
        "свой",  -- 77
        "без изменений",  -- 78
        "сейчас",  -- 79
        "пока ничего не применено",  -- 80
        "Сейчас: %s (%s)",  -- 81
        "Сейчас: пока ничего не применено",  -- 82
        "Отразить смещение (другое плечо)",  -- 83
        "Удерживать ситуацию %.1f с после окончания",  -- 84
        "Команды: /ccam help",  -- 85
        "Профиль для каждой ситуации (применяется первая подходящая сверху):",  -- 86
        "Готово.",  -- 87
        "'%s' используется везде.",  -- 88
        "Рекомендуемая настройка применена.",  -- 89
        "Сохранено как '%s'.",  -- 90
        "'%s' удалён.",  -- 91
        "включено",  -- 92
        "отключено. Ваши исходные настройки камеры восстановлены.",  -- 93
        "'%s' импортирован. Попробуйте: /ccam use \"%s\".",  -- 94
        "Это не строка профиля ControllerCam.",  -- 95
        "Нечего импортировать.",  -- 96
        "Строка слишком длинная для профиля.",  -- 97
        "Этот профиль создан в более новой версии ControllerCam. Обновите аддон.",  -- 98
        "Строка повреждена (контрольная сумма не совпадает). Скопируйте её снова целиком.",  -- 99
        "У профиля нет допустимого имени.",  -- 100
        "Невозможно импортировать: %s (%s).",  -- 101
        "значение вне допустимого диапазона",  -- 102
        "недопустимое значение",  -- 103
        "недопустимая кривая",  -- 104
        "содержит неизвестную этой версии настройку",  -- 105
        "Установлено. Включена камера «Экшен». Попробуйте /ccam use hybrid или /ccam use classic; /ccam help покажет все команды.",  -- 106
        "%s тоже загружен. Оба меняют камеру и будут мешать друг другу. Отключите один из них.",  -- 107
        "Камера следует за рельефом",  -- 108
        "ваша настройка",  -- 109
        "Вернуть исходный",  -- 110
        "(изменён)",  -- 111
        "Все, что не указано, использует значения игры по умолчанию.",  -- 112
        "Золотая середина между «Классикой» и «Экшеном»: средняя дистанция, небольшое смещение за плечо и мягкое движение головы. Камера следует за движением, но обзор остаётся широким.",  -- 113
        "Родная камера игры: все настройки, которыми управляет ControllerCam, возвращаются к значениям по умолчанию. Дистанция камеры и ваша настройка слежения за рельефом не меняются.",  -- 114
        "Ощущения от шутера от третьего лица: тесная камера, сильное смещение за плечо, быстрое прицеливание стиком. Вне боя вы бежите лицом по ходу движения, в бою — перемещаетесь боком, глядя в сторону камеры.",  -- 115
        "Ещё ближе и стабильнее, для игры в стиле шутера с укрытиями: персонаж всегда поворачивается вместе с камерой, смещение за плечо большое, а камера не уплывает сама.",  -- 116
        "Медленная, широкая и атмосферная, для заданий и скриншотов: динамический наклон, сильное движение головы и камера, поворачивающаяся к собеседнику.",  -- 117
        "Камера наклоняется к текущей цели и к NPC, с которыми вы говорите. Хороша для боёв с одной целью.",  -- 118
        "Дальняя устойчивая камера для подземелий и рейдов: без смещения, без движения головы, без дрейфа и с быстрым поворотом стиком, чтобы видеть весь бой.",  -- 119
        "Для езды верхом: дальняя камера, которая разворачивается за вами при повороте. Смещение отключено, потому что у ездовых животных разный размер и оно работает ненадёжно.",  -- 120
        "Для полёта: дальняя камера, следующая за набором высоты и снижением.",  -- 121
        "Спокойная, более медленная камера для городов: ближе, плавная, с движением головы.",  -- 122
        "Пользовательский профиль. Дублируйте или изменяйте его в редакторе профилей.",  -- 123
        "показать состояние",  -- 124
        "список профилей",  -- 125
        "как ощущается профиль и все настройки, которые он меняет",  -- 126
        "рекомендуемая настройка: камера «Экшен» со спокойными профилями для городов, езды верхом, полёта и рейдов",  -- 127
        "использовать профиль сейчас, независимо от ситуации",  -- 128
        "прекратить принудительное использование профиля",  -- 129
        "сохранить текущие настройки камеры как новый профиль",  -- 130
        "создать редактируемую копию профиля",  -- 131
        "изменить настройку пользовательского профиля (/ccam settings покажет список)",  -- 132
        "смещение за плечо в зависимости от дистанции камеры, например /ccam curve mine 0:2 8:2 20:0",  -- 133
        "разрешить изменять и встроенные профили (/ccam reset <profile> вернёт исходный)",  -- 134
        "вернуть изменённый встроенный профиль к исходным настройкам",  -- 135
        "удалить пользовательский профиль",  -- 136
        "показать строку для обмена",  -- 137
        "добавить профиль из полученной строки",  -- 138
        "переключить смещение на другое плечо",  -- 139
        "как долго ситуация сохраняется после окончания (по умолчанию 1,5)",  -- 140
        "включить, либо выключить и восстановить исходные настройки камеры",  -- 141
        "показать текущий масштаб, смещение и настройки движения (для диагностики)",  -- 142
        "открыть окно настроек (Настройки > Модификации > ControllerCam)",  -- 143
        "показать этот список",  -- 144
        "'%s' подходит к нескольким профилям. Введите больше букв названия.",  -- 145
        "Профиль «%s» не найден. /ccam list покажет все профили.",  -- 146
        "Профили камеры для игры с геймпадом. Сразу доступна камера «Экшен»; «Гибрид» и «Классика» включаются одной командой.",  -- 147
        "Встроенные профили заблокированы. Включите расширенное редактирование (/ccam advanced on) или сделайте копию: /ccam copy <profile>",  -- 148
        "Неизвестная настройка. /ccam settings покажет список.",  -- 149
        "Значение вне допустимого диапазона.",  -- 150
        "Недопустимое значение.",  -- 151
        "использование: /ccam set <situation> <profile|none>",  -- 152
        "%s: без изменений",  -- 153
        "Принудительно используется «%s». /ccam auto возвращает ситуации.",  -- 154
        "Камера снова следует вашим ситуациям.",  -- 155
        "использование: /ccam edit <profile> <setting> <value|default>",  -- 156
        "Для смещения по масштабу используйте /ccam curve.",  -- 157
        "использование: /ccam advanced [on|off]",  -- 158
        "Расширенное редактирование: %s.",  -- 159
        "«%s» возвращён к исходным настройкам.",  -- 160
        "Нечего возвращать: «%s» не изменялся.",  -- 161
        "Встроенные профили нельзя удалить.",  -- 162
        "Смещение за плечо отражено.",  -- 163
        "Смещение за плечо снова обычное.",  -- 164
        "Ситуации сохраняются %.1f с после окончания.",  -- 165
        "использование: /ccam delay <seconds>",  -- 166
        "окно настроек недоступно в этом клиенте",  -- 167
        "неизвестная команда «%s». Введите /ccam help",  -- 168
        "ЛКМ: следующий профиль. ПКМ: предыдущий профиль. Первый пункт, без изменений, оставляет камеру как есть.",  -- 169
        "ЛКМ: следующий профиль. ПКМ: предыдущий профиль.",  -- 170
        "Нажмите Ctrl+C, чтобы скопировать, затем Esc.",  -- 171
        "Вставьте сюда строку ControllerCam (Ctrl+V) и нажмите «Импорт».",  -- 172
        "Профили камеры для игры с геймпадом. Выберите, как должна ощущаться камера в каждой ситуации. ЛКМ по профилю — следующий, ПКМ — предыдущий.",  -- 173
        "Включает и выключает управление камерой. При выключении исходные настройки камеры восстанавливаются.",  -- 174
        "Камера «Экшен» со спокойными профилями для городов, езды верхом, полёта и рейдов.",  -- 175
        "Не даёт камере метаться между профилями, когда ситуация быстро включается и выключается.",  -- 176
        "Меняет плечо, через которое смотрит камера.",  -- 177
        "Использовать этот профиль во всех ситуациях.",  -- 178
        "Создаёт редактируемую копию этого профиля.",  -- 179
        "Сохраняет текущие настройки камеры как новый профиль.",  -- 180
        "Показывает строку, которой можно поделиться.",  -- 181
        "Добавляет профиль из полученной строки.",  -- 182
        "Удаляет этот пользовательский профиль.",  -- 183
        "Возвращает этот встроенный профиль к исходным настройкам.",  -- 184
        "Использовать значение игры по умолчанию для этой настройки.",  -- 185
        "Расширенное редактирование включено. Изменения встроенного профиля сохраняются; «Вернуть исходный» восстанавливает оригинал.",  -- 186
        "Рыбалка",  -- 187
        "В помещении",  -- 188
        "Неизвестная ситуация. Используйте одну из:",  -- 189
        "выбрать профиль для одной ситуации (/ccam показывает список)",  -- 190
        "смещение камеры к плечу в текущем облике (облики друида, призрачный волк), в процентах от обычного",  -- 191
        "Вы не в облике.",  -- 192
        "Смещение к плечу в этом облике: %d%%",  -- 193
        "использование: /ccam formoffset <процент> (или reset)",  -- 194
        "При следующем входе игра снова спросит об экспериментальных настройках камеры.",  -- 195
        "Игра больше не будет спрашивать об экспериментальных настройках камеры (вы их приняли). /ccam notice возвращает вопрос.",  -- 196
        "игра снова спросит об экспериментальных настройках камеры при следующем входе",  -- 197
        "При враждебной цели камера приближается до %.1f ярдов.",  -- 198
        "При враждебной цели камера сохраняет расстояние.",  -- 199
        "использование: /ccam targetzoom <ярды> (0 или off: выкл.)",  -- 200
        "при враждебной цели камера приближается на это расстояние, а потом отходит обратно (0: выкл.)",  -- 201
        "Ближе при враждебной цели: %.1f ярда",  -- 202
        "Ближе при враждебной цели: выкл.",  -- 203
        "Возьмите врага в цель — камера приблизится на это расстояние; отпустите — вернётся туда, где была (не верхом). Исследуйте издалека, сражайтесь вблизи.",  -- 204
        "ControllerCam: как вы двигаетесь",  -- 205
        "Профили камеры также могут задавать, как персонаж поворачивается и разворачивается при движении и как быстро стик вращает камеру. Доверить это им или оставить ваши настройки?",  -- 206
        "Теперь профили задают, как вы двигаетесь, и скорость стика (/ccam movement, чтобы изменить).",  -- 207
        "Ваши настройки движения и стика сохранены (/ccam movement, чтобы изменить).",  -- 208
        "Пусть задают профили",  -- 209
        "Оставить мои",  -- 210
        "Профили задают также движение и скорость стика",  -- 211
        "Направление и повороты при движении, а также скорость камеры на стике задаются каждым профилем. Выкл.: ваши собственные настройки, как были.",  -- 212
        "Угол обзора по масштабу",  -- 213
        "Фокус на цели по масштабу",  -- 214
        "Ощущения «из коробки»: вблизи камера смотрит из-за плеча, при отдалении плавно возвращается к центру, а сильнее всего поворачивается к цели, когда вы рядом. Движение головы, и камера следует за вашим бегом.",  -- 215
        "один профиль везде (например: recommended, action, classic)",  -- 216
        "сила смещения за плечо во всех профилях, в процентах от обычной",  -- 217
        "использование: /ccam offset <проценты> (от 0 до 200)",  -- 218
        "Сила смещения за плечо: %d%%",  -- 219
        "Быстрый выбор:",  -- 220
        "Отодвигает камеру из-за плеча дальше или возвращает к центру во всех профилях. Удобно, если из-за размера персонажа она стоит иначе.",  -- 221
        "Дополнительно: показать и менять все настройки",  -- 222
        "Показывает все настройки по группам и позволяет изменять встроенные профили. Ваши изменения сохраняются, а «Вернуть исходный» восстанавливает оригинал.",  -- 223
        "Менять смещение вместе с масштабом",  -- 224
        "Насколько в сторону на каждом расстоянии. Камера плавно переходит от одного значения к другому.",  -- 225
        "Менять фокус на цели вместе с масштабом",  -- 226
        "Какая доля силы фокуса на цели действует на каждом расстоянии. Выкл.: везде полная сила.",  -- 227
        "Менять угол обзора вместе с масштабом",  -- 228
        "Угол обзора на каждом расстоянии как доля вашего. Выкл.: ваш не меняется.",  -- 229
        "%s (от %s до %s ярдов)",  -- 230
        "Сейчас вы на расстоянии %.1f ярда: %s.",  -- 231
        "Пары «расстояние : значение», например 0:2 8:2 20:0. Пусто — не зависит от масштаба. Нажмите Enter, чтобы применить.",  -- 232
        "по масштабу",  -- 233
        "В этой игре нет настройки угла обзора, которую могли бы менять модификации.",  -- 234
        "Не указанные настройки используют значения игры по умолчанию. Выберите группу ниже, чтобы увидеть её настройки.",  -- 235
        "Большинству хватает готовых профилей. Чтобы изменить один из них, сделайте копию или отметьте «Дополнительно», чтобы увидеть все настройки.",  -- 236
        "Действует только если вы разрешили профилям задавать, как вы двигаетесь (первая страница ControllerCam).",  -- 237
        "На каком расстоянии оказывается камера, когда включается этот профиль.",  -- 238
        "Точные точки таблицы выше в виде «расстояние:доля». 1 — ваш собственный.",  -- 239
        "Как быстро правый стик поворачивает камеру.",  -- 240
        "Как быстро правый стик смотрит вверх и вниз.",  -- 241
        "Когда вы бежите, камера заходит вам за спину.",  -- 242
        "Как быстро камера заходит вам за спину.",  -- 243
        "Как быстро камера снова выравнивается.",  -- 244
        "Сколько камера ждёт после того, как вы сами её повернули.",  -- 245
        "0: персонаж смотрит туда, куда бежит. 180: смотрит вперёд и перемещается боком.",  -- 246
        "То же самое, пока вы в бою.",  -- 247
        "Когда персонаж поворачивается вместе с камерой.",  -- 248
        "Ездовое животное поворачивается туда, куда вы наклоняете стик.",  -- 249
        "Во время плавания персонаж поворачивается туда, куда вы наклоняете стик.",  -- 250
        "В полёте вы поворачиваетесь туда, куда наклоняете стик.",  -- 251
        "Одно смещение на всех расстояниях. 0 — персонаж по центру.",  -- 252
        "Точные точки таблицы выше в виде «расстояние:смещение».",  -- 253
        "Наклоняет вид при изменении масштаба — более низкий, кинематографичный ракурс.",  -- 254
        "Насколько камера движется вместе с головой персонажа. 0 — выкл.",  -- 255
        "Сколько этого движения, пока вы стоите.",  -- 256
        "Сколько этого движения на бегу.",  -- 257
        "До какого расстояния камера ещё движется вместе с головой персонажа.",  -- 258
        "Камера поворачивается к врагу, выбранному целью.",  -- 259
        "Насколько сильно она поворачивается влево и вправо. 1 — сильнее всего.",  -- 260
        "Насколько сильно она наклоняется вверх и вниз. 1 — сильнее всего.",  -- 261
        "Точные точки таблицы выше в виде «расстояние:доля». 1 — полная сила.",  -- 262
        "Камера поворачивается к тому, с кем вы говорите.",  -- 263
        "Насколько сильно она поворачивается к собеседнику влево и вправо.",  -- 264
        "Насколько сильно она наклоняется к собеседнику вверх и вниз.",  -- 265
        "С мышью и клавиатурой: когда камера возвращается вам за спину.",  -- 266
        "Наклоняет камеру на холмах и склонах. Если здесь не задано, остаётся ваша настройка.",  -- 267
        "На каком расстоянии камера оказывается в начале ситуации. Дальше приближайте и отдаляйте как хотите.",  -- 268
        "Насколько камера смещена в сторону, чтобы персонаж не был в центре экрана.",  -- 269
        "Насколько камера поворачивается к вашей цели или собеседнику.",  -- 270
        "Насколько камера следует за головой персонажа.",  -- 271
        "Небольшие движения, которые камера делает сама.",  -- 272
        "Как быстро стик двигает камеру и следует ли она за вашим бегом.",  -- 273
        "Куда смотрит персонаж при движении.",  -- 274
        "Вид от первого лица",  -- 275
        "Из-за плеча",  -- 276
        "По пояс",  -- 277
        "В полный рост",  -- 278
        "Средняя дистанция",  -- 279
        "Издалека",  -- 280
        "Динамический наклон: место под персонажем",  -- 281
        "Меньше: наклон сильнее, а вы ниже на экране. Нужен динамический наклон.",  -- 282
    },
    zhCN = {
        "载具中",  -- 1
        "飞行中",  -- 2
        "游泳中",  -- 3
        "骑乘中",  -- 4
        "战斗中",  -- 5
        "在团队副本中",  -- 6
        "在地下城中",  -- 7
        "在城市或旅店中",  -- 8
        "其他所有情况（默认）",  -- 9
        "动作",  -- 10
        "混合",  -- 11
        "经典",  -- 12
        "射击",  -- 13
        "战术",  -- 14
        "电影",  -- 15
        "目标聚焦",  -- 16
        "团队视角",  -- 17
        "骑乘巡航",  -- 18
        "城镇漫步",  -- 19
        "缩放",  -- 20
        "手柄",  -- 21
        "朝向",  -- 22
        "肩部",  -- 23
        "头部追踪",  -- 24
        "目标",  -- 25
        "平滑",  -- 26
        "镜头距离（码）",  -- 27
        "摇杆转向速度（左/右）",  -- 28
        "摇杆俯仰速度（上/下）",  -- 29
        "镜头跟随移动方向",  -- 30
        "跟随速度（左/右）",  -- 31
        "跟随速度（上/下）",  -- 32
        "恢复跟随前的延迟",  -- 33
        "面向移动方向（最大角度）",  -- 34
        "战斗中面向移动方向（最大角度）",  -- 35
        "角色随镜头转动",  -- 36
        "骑乘时面向移动方向",  -- 37
        "游泳时面向移动方向",  -- 38
        "飞行时面向移动方向",  -- 39
        "越肩偏移",  -- 40
        "按缩放的越肩偏移",  -- 41
        "动态俯仰（电影式倾斜）",  -- 42
        "头部追踪强度",  -- 43
        "站立时头部追踪",  -- 44
        "移动时头部追踪",  -- 45
        "头部追踪范围",  -- 46
        "朝向你的目标",  -- 47
        "目标聚焦强度（左/右）",  -- 48
        "目标聚焦强度（上/下）",  -- 49
        "朝向对话的NPC",  -- 50
        "交互聚焦强度（左/右）",  -- 51
        "交互聚焦强度（上/下）",  -- 52
        "镜头自动跟随（鼠标和键盘）",  -- 53
        "从不",  -- 54
        "战斗中",  -- 55
        "总是",  -- 56
        "战斗中或施法时",  -- 57
        "仅移动时",  -- 58
        "开",  -- 59
        "关",  -- 60
        "配置",  -- 61
        "启用 ControllerCam",  -- 62
        "推荐设置",  -- 63
        "（不更改）",  -- 64
        "全部使用",  -- 65
        "创建副本",  -- 66
        "保存当前镜头",  -- 67
        "导出",  -- 68
        "导入",  -- 69
        "关闭",  -- 70
        "删除",  -- 71
        "游戏默认",  -- 72
        "默认",  -- 73
        "我的配置",  -- 74
        "副本",  -- 75
        "强制",  -- 76
        "自定义",  -- 77
        "不更改",  -- 78
        "当前",  -- 79
        "尚未应用",  -- 80
        "当前：%s（%s）",  -- 81
        "当前：尚未应用",  -- 82
        "镜像越肩偏移（另一侧肩膀）",  -- 83
        "情境结束后保持 %.1f 秒",  -- 84
        "命令：/ccam help",  -- 85
        "每种情境使用的配置（从上往下，第一个符合的生效）：",  -- 86
        "完成。",  -- 87
        "已在所有情境使用“%s”。",  -- 88
        "已应用推荐设置。",  -- 89
        "已保存为“%s”。",  -- 90
        "已删除“%s”。",  -- 91
        "已启用",  -- 92
        "已禁用。已还原你原来的镜头设置。",  -- 93
        "已导入“%s”。用 /ccam use \"%s\" 试试。",  -- 94
        "这不是 ControllerCam 配置字符串。",  -- 95
        "没有可导入的内容。",  -- 96
        "字符串太长，不是有效的配置。",  -- 97
        "此配置由更新版本的 ControllerCam 创建。请更新插件。",  -- 98
        "字符串已损坏（校验和不匹配）。请重新完整复制。",  -- 99
        "该配置没有有效的名称。",  -- 100
        "无法导入：%s（%s）。",  -- 101
        "有数值超出允许范围",  -- 102
        "有数值无效",  -- 103
        "有曲线无效",  -- 104
        "包含此版本不认识的设置",  -- 105
        "已安装。动作镜头已开启。试试 /ccam use hybrid 或 /ccam use classic，/ccam help 列出所有命令。",  -- 106
        "%s 也已加载。两者都会修改镜头，会互相冲突。请禁用其中一个。",  -- 107
        "镜头跟随地形",  -- 108
        "你的设置",  -- 109
        "恢复原始设置",  -- 110
        "（已编辑）",  -- 111
        "未列出的所有设置均使用游戏默认值。",  -- 112
        "介于经典和动作之间：中等距离、轻微的越肩偏移和柔和的头部追踪。镜头跟随你的移动，同时保持开阔的视野。",  -- 113
        "游戏自带镜头：ControllerCam 管理的所有设置恢复为默认值。镜头距离和你的地形跟随设置保持不变。",  -- 114
        "第三人称射击手感：紧凑的镜头、较大的越肩偏移、快速的摇杆瞄准。非战斗时面向移动方向奔跑，战斗中面向镜头方向横向移动。",  -- 115
        "更近更稳，适合掩体射击玩法：角色始终随镜头转动，越肩偏移较大，镜头不会自行漂移。",  -- 116
        "缓慢、开阔、富有氛围，适合做任务和截图：动态俯仰、强烈的头部追踪，镜头会转向你正在交谈的对象。",  -- 117
        "镜头会偏向你当前的目标和对话的NPC。适合单目标战斗。",  -- 118
        "适合地下城和团队副本的远距离稳定镜头：无偏移、无头部追踪、无镜头漂移，摇杆转向迅速，让你看清整场战斗。",  -- 119
        "骑乘专用：转向时镜头会摆到你身后的远距离镜头。越肩偏移已关闭，因为不同体型的坐骑会让它不可靠。",  -- 120
        "飞行专用：跟随你爬升和俯冲的远距离镜头。",  -- 121
        "适合城市的悠闲慢速镜头：更近、更平稳，并带有头部追踪。",  -- 122
        "自定义配置。可在配置编辑器中复制或编辑。",  -- 123
        "显示状态",  -- 124
        "列出配置",  -- 125
        "配置的手感及其更改的所有设置",  -- 126
        "推荐设置：动作镜头，城市、骑乘、飞行和团队副本使用更平稳的配置",  -- 127
        "立即使用某个配置，不论情境",  -- 128
        "停止强制使用配置",  -- 129
        "将当前镜头设置保存为新配置",  -- 130
        "创建配置的可编辑副本",  -- 131
        "更改自定义配置的某项设置（/ccam settings 列出所有设置）",  -- 132
        "按镜头距离设置越肩偏移，例如 /ccam curve mine 0:2 8:2 20:0",  -- 133
        "同时允许编辑内置配置（/ccam reset <profile> 可恢复原始设置）",  -- 134
        "将已编辑的内置配置恢复为原始设置",  -- 135
        "删除自定义配置",  -- 136
        "显示可分享的字符串",  -- 137
        "从分享的字符串添加配置",  -- 138
        "将越肩偏移切换到另一侧肩膀",  -- 139
        "情境结束后保持多久（默认 1.5）",  -- 140
        "开启，或关闭并还原原来的镜头设置",  -- 141
        "显示当前缩放、越肩偏移和动态设置（用于排查问题）",  -- 142
        "打开选项面板（选项 > 插件 > ControllerCam）",  -- 143
        "显示此列表",  -- 144
        "“%s”匹配多个配置。请输入更多名称。",  -- 145
        "没有名为“%s”的配置。/ccam list 可查看所有配置。",  -- 146
        "手柄玩家的镜头配置。开箱即用动作镜头；混合和经典只需一条命令。",  -- 147
        "内置配置已锁定。请开启高级编辑（/ccam advanced on）或创建副本：/ccam copy <profile>",  -- 148
        "未知设置。/ccam settings 可列出所有设置。",  -- 149
        "该数值超出允许范围。",  -- 150
        "该数值无效。",  -- 151
        "用法：/ccam set <situation> <profile|none>",  -- 152
        "%s：不更改",  -- 153
        "正在强制使用“%s”。/ccam auto 可返回按情境切换。",  -- 154
        "镜头恢复按情境切换。",  -- 155
        "用法：/ccam edit <profile> <setting> <value|default>",  -- 156
        "按缩放的偏移请使用 /ccam curve。",  -- 157
        "用法：/ccam advanced [on|off]",  -- 158
        "高级编辑：%s。",  -- 159
        "“%s”已恢复为原始设置。",  -- 160
        "无需还原：“%s”尚未被编辑。",  -- 161
        "内置配置无法删除。",  -- 162
        "越肩偏移已镜像。",  -- 163
        "越肩偏移已恢复正常。",  -- 164
        "情境结束后会保持 %.1f 秒。",  -- 165
        "用法：/ccam delay <seconds>",  -- 166
        "此客户端不支持选项面板",  -- 167
        "未知命令“%s”。请输入 /ccam help",  -- 168
        "左键：下一个配置。右键：上一个配置。第一项“不更改”会保持镜头不变。",  -- 169
        "左键：下一个配置。右键：上一个配置。",  -- 170
        "按 Ctrl+C 复制，然后按 Esc。",  -- 171
        "在此粘贴 ControllerCam 字符串（Ctrl+V），然后点击导入。",  -- 172
        "手柄玩家的镜头配置。为每种情境选择镜头的手感。左键点击配置切换到下一个，右键切换到上一个。",  -- 173
        "开启或关闭镜头控制。关闭后会还原你原来的镜头设置。",  -- 174
        "动作镜头，城市、骑乘、飞行和团队副本使用更平稳的配置。",  -- 175
        "防止情境快速开关时镜头在配置之间来回闪烁。",  -- 176
        "切换镜头越过的肩膀。",  -- 177
        "在所有情境中使用此配置。",  -- 178
        "创建此配置的可编辑副本。",  -- 179
        "将当前镜头设置保存为新配置。",  -- 180
        "显示可分享的字符串。",  -- 181
        "从分享的字符串添加配置。",  -- 182
        "删除此自定义配置。",  -- 183
        "将此内置配置恢复为原始设置。",  -- 184
        "此设置使用游戏默认值。",  -- 185
        "高级编辑已开启。对内置配置的更改会被保留；“恢复原始设置”可还原。",  -- 186
        "钓鱼中",  -- 187
        "室内",  -- 188
        "未知的情境。请使用以下之一：",  -- 189
        "为一种情境选择配置（/ccam 显示列表）",  -- 190
        "当前形态下的越肩偏移（德鲁伊形态、幽魂之狼），为正常值的百分比",  -- 191
        "你当前不在任何形态中。",  -- 192
        "此形态下的越肩偏移：%d%%",  -- 193
        "用法：/ccam formoffset <百分比>（或 reset）",  -- 194
        "下次登录时，游戏会再次询问其实验性镜头设置。",  -- 195
        "游戏不会再询问实验性镜头设置（你已接受）。/ccam notice 可恢复询问。",  -- 196
        "下次登录时让游戏再次询问其实验性镜头设置",  -- 197
        "选中敌人时，镜头拉近到 %.1f 码。",  -- 198
        "选中敌人时镜头保持距离。",  -- 199
        "用法：/ccam targetzoom <码>（0 或 off：关闭）",  -- 200
        "选中敌人时镜头拉近到这个距离，之后再拉回（0：关闭）",  -- 201
        "选中敌人时拉近：%.1f 码",  -- 202
        "选中敌人时拉近：关闭",  -- 203
        "选中敌人时镜头拉近到这个距离；放开后回到原来的位置（骑乘时除外）。远处漫游，近身战斗。",  -- 204
        "ControllerCam：移动方式",  -- 205
        "镜头配置也可以设置移动时角色的朝向和转身方式，以及摇杆转动镜头的速度。交给配置，还是保留你自己的设置？",  -- 206
        "现在由配置设置移动方式和摇杆速度（/ccam movement 可更改）。",  -- 207
        "保留你自己的移动和摇杆设置（/ccam movement 可更改）。",  -- 208
        "交给配置",  -- 209
        "保留我的",  -- 210
        "配置也设置移动方式和摇杆速度",  -- 211
        "移动时的朝向和转身，以及摇杆的镜头速度，由每个配置设置。关闭：使用你原来的设置。",  -- 212
        "随缩放变化的视野",  -- 213
        "随缩放变化的目标聚焦",  -- 214
        "开箱即用的手感：拉近时越过肩膀，拉远时平缓回到中央，距离越近越朝目标转动。带头部追踪，镜头跟随你的奔跑方向。",  -- 215
        "所有情境使用同一配置（例如：recommended、action、classic）",  -- 216
        "所有配置的越肩偏移强度（正常值的百分比）",  -- 217
        "用法：/ccam offset <百分比>（0 到 200）",  -- 218
        "越肩偏移强度：%d%%",  -- 219
        "快速选择：",  -- 220
        "在所有配置中让越肩镜头更偏向一侧，或移回中央。当角色体型让画面位置不同时很有用。",  -- 221
        "高级：显示并编辑所有设置",  -- 222
        "分组显示所有设置，并允许修改内置配置。你的更改会被保留，“恢复原始设置”可还原原始版本。",  -- 223
        "偏移随缩放变化",  -- 224
        "各个距离下向侧面偏移多少。镜头会平缓过渡到下一个数值。",  -- 225
        "目标聚焦随缩放变化",  -- 226
        "各个距离下使用多少目标聚焦强度。关闭：任何距离都用全部强度。",  -- 227
        "视野随缩放变化",  -- 228
        "各个距离下的视野，按你自己视野的比例。关闭：保持你的视野不变。",  -- 229
        "%s（%s 到 %s 码）",  -- 230
        "你现在在 %.1f 码：%s。",  -- 231
        "距离与数值的组合，例如 0:2 8:2 20:0。留空表示不随缩放变化。按 Enter 应用。",  -- 232
        "随缩放",  -- 233
        "本游戏没有可供插件修改的视野设置。",  -- 234
        "未列出的设置使用游戏默认值。在下方选择一个分组查看其设置。",  -- 235
        "大多数人用预设就够了。要修改某个配置，请创建副本，或勾选“高级”查看所有设置。",  -- 236
        "仅在允许配置设置移动方式后生效（ControllerCam 第一页）。",  -- 237
        "切换到此配置时镜头所在的距离。",  -- 238
        "上表背后的精确数据点，格式为 距离:比例。1 表示你自己的视野。",  -- 239
        "右摇杆转动镜头的速度。",  -- 240
        "右摇杆上下看的速度。",  -- 241
        "奔跑时镜头会转到你身后。",  -- 242
        "镜头转到你身后的速度。",  -- 243
        "镜头恢复水平的速度。",  -- 244
        "你手动移动镜头后，它等待多久。",  -- 245
        "0：角色朝向奔跑方向。180：始终朝前，横向移动。",  -- 246
        "战斗中的同一项选择。",  -- 247
        "转动镜头时，角色何时跟着转身。",  -- 248
        "坐骑会转向你推动摇杆的方向。",  -- 249
        "游泳时，角色会转向你推动摇杆的方向。",  -- 250
        "飞行时，你会转向推动摇杆的方向。",  -- 251
        "所有距离使用同一偏移。0 让角色保持在中央。",  -- 252
        "上表背后的精确数据点，格式为 距离:偏移。",  -- 253
        "缩放时让视角倾斜，形成更低、更有电影感的角度。",  -- 254
        "镜头随角色头部移动的幅度。0 为关闭。",  -- 255
        "站立不动时的移动幅度。",  -- 256
        "奔跑时的移动幅度。",  -- 257
        "镜头距离多远时仍会随角色头部移动。",  -- 258
        "镜头转向你选中的敌人。",  -- 259
        "左右转动的力度。1 为最强。",  -- 260
        "上下倾斜的力度。1 为最强。",  -- 261
        "上表背后的精确数据点，格式为 距离:比例。1 表示全部强度。",  -- 262
        "镜头转向正在与你对话的人。",  -- 263
        "朝对方左右转动的力度。",  -- 264
        "朝对方上下倾斜的力度。",  -- 265
        "使用键鼠时：镜头何时转回你身后。",  -- 266
        "镜头随山坡起伏倾斜。此处未设置时保留你的设置。",  -- 267
        "进入某个情境时镜头的起始距离。之后可以随意拉近或拉远。",  -- 268
        "镜头向侧面偏移多少，让角色不在屏幕正中。",  -- 269
        "镜头为看向目标或对话对象而转动的幅度。",  -- 270
        "镜头跟随角色头部移动的幅度。",  -- 271
        "镜头自行做出的细微动作。",  -- 272
        "摇杆移动镜头的速度，以及镜头是否跟随你的奔跑方向。",  -- 273
        "移动时角色朝向哪里。",  -- 274
        "第一人称",  -- 275
        "越肩",  -- 276
        "上半身",  -- 277
        "全身",  -- 278
        "中距离",  -- 279
        "拉远",  -- 280
        "动态俯仰：角色下方的空间",  -- 281
        "数值越低，视角倾斜越大，角色在画面中越靠下。需开启动态俯仰。",  -- 282
    },
    zhTW = {
        "載具中",  -- 1
        "飛行中",  -- 2
        "游泳中",  -- 3
        "騎乘中",  -- 4
        "戰鬥中",  -- 5
        "在團隊副本中",  -- 6
        "在地城中",  -- 7
        "在城市或旅店中",  -- 8
        "其他所有情況（預設）",  -- 9
        "動作",  -- 10
        "混合",  -- 11
        "經典",  -- 12
        "射擊",  -- 13
        "戰術",  -- 14
        "電影",  -- 15
        "目標聚焦",  -- 16
        "團隊視角",  -- 17
        "騎乘巡航",  -- 18
        "城鎮漫步",  -- 19
        "縮放",  -- 20
        "手把",  -- 21
        "朝向",  -- 22
        "肩部",  -- 23
        "頭部追蹤",  -- 24
        "目標",  -- 25
        "平滑",  -- 26
        "鏡頭距離（碼）",  -- 27
        "搖桿轉向速度（左/右）",  -- 28
        "搖桿俯仰速度（上/下）",  -- 29
        "鏡頭跟隨移動方向",  -- 30
        "跟隨速度（左/右）",  -- 31
        "跟隨速度（上/下）",  -- 32
        "恢復跟隨前的延遲",  -- 33
        "面向移動方向（最大角度）",  -- 34
        "戰鬥中面向移動方向（最大角度）",  -- 35
        "角色隨鏡頭轉動",  -- 36
        "騎乘時面向移動方向",  -- 37
        "游泳時面向移動方向",  -- 38
        "飛行時面向移動方向",  -- 39
        "越肩偏移",  -- 40
        "按縮放的越肩偏移",  -- 41
        "動態俯仰（電影式傾斜）",  -- 42
        "頭部追蹤強度",  -- 43
        "站立時頭部追蹤",  -- 44
        "移動時頭部追蹤",  -- 45
        "頭部追蹤範圍",  -- 46
        "朝向你的目標",  -- 47
        "目標聚焦強度（左/右）",  -- 48
        "目標聚焦強度（上/下）",  -- 49
        "朝向對話的NPC",  -- 50
        "互動聚焦強度（左/右）",  -- 51
        "互動聚焦強度（上/下）",  -- 52
        "鏡頭自動跟隨（滑鼠和鍵盤）",  -- 53
        "從不",  -- 54
        "戰鬥中",  -- 55
        "總是",  -- 56
        "戰鬥中或施法時",  -- 57
        "僅移動時",  -- 58
        "開",  -- 59
        "關",  -- 60
        "設定檔",  -- 61
        "啟用 ControllerCam",  -- 62
        "建議設定",  -- 63
        "（不變更）",  -- 64
        "全部使用",  -- 65
        "建立副本",  -- 66
        "儲存目前鏡頭",  -- 67
        "匯出",  -- 68
        "匯入",  -- 69
        "關閉",  -- 70
        "刪除",  -- 71
        "遊戲預設",  -- 72
        "預設",  -- 73
        "我的設定檔",  -- 74
        "副本",  -- 75
        "強制",  -- 76
        "自訂",  -- 77
        "不變更",  -- 78
        "目前",  -- 79
        "尚未套用",  -- 80
        "目前：%s（%s）",  -- 81
        "目前：尚未套用",  -- 82
        "鏡像越肩偏移（另一側肩膀）",  -- 83
        "情境結束後保持 %.1f 秒",  -- 84
        "指令：/ccam help",  -- 85
        "每種情境使用的設定檔（由上往下，第一個符合的生效）：",  -- 86
        "完成。",  -- 87
        "已在所有情境使用「%s」。",  -- 88
        "已套用建議設定。",  -- 89
        "已儲存為「%s」。",  -- 90
        "已刪除「%s」。",  -- 91
        "已啟用",  -- 92
        "已停用。已還原你原本的鏡頭設定。",  -- 93
        "已匯入「%s」。用 /ccam use \"%s\" 試試。",  -- 94
        "這不是 ControllerCam 設定檔字串。",  -- 95
        "沒有可匯入的內容。",  -- 96
        "字串太長，不是有效的設定檔。",  -- 97
        "此設定檔由較新版本的 ControllerCam 建立。請更新插件。",  -- 98
        "字串已損壞（檢查碼不符）。請重新完整複製。",  -- 99
        "該設定檔沒有有效的名稱。",  -- 100
        "無法匯入：%s（%s）。",  -- 101
        "有數值超出允許範圍",  -- 102
        "有數值無效",  -- 103
        "有曲線無效",  -- 104
        "包含此版本不認得的設定",  -- 105
        "已安裝。動作鏡頭已開啟。試試 /ccam use hybrid 或 /ccam use classic，/ccam help 列出所有指令。",  -- 106
        "%s 也已載入。兩者都會修改鏡頭，會互相衝突。請停用其中一個。",  -- 107
        "鏡頭跟隨地形",  -- 108
        "你的設定",  -- 109
        "還原為原始設定",  -- 110
        "（已編輯）",  -- 111
        "未列出的所有設定皆使用遊戲預設值。",  -- 112
        "介於經典和動作之間：中等距離、輕微的越肩偏移和柔和的頭部追蹤。鏡頭跟隨你的移動，同時保持開闊的視野。",  -- 113
        "遊戲內建鏡頭：ControllerCam 管理的所有設定恢復為預設值。鏡頭距離和你的地形跟隨設定保持不變。",  -- 114
        "第三人稱射擊手感：緊湊的鏡頭、較大的越肩偏移、快速的搖桿瞄準。非戰鬥時面向移動方向奔跑，戰鬥中面向鏡頭方向橫向移動。",  -- 115
        "更近更穩，適合掩體射擊玩法：角色始終隨鏡頭轉動，越肩偏移較大，鏡頭不會自行漂移。",  -- 116
        "緩慢、開闊、富有氣氛，適合做任務和截圖：動態俯仰、強烈的頭部追蹤，鏡頭會轉向你正在交談的對象。",  -- 117
        "鏡頭會偏向你目前的目標和對話的NPC。適合單目標戰鬥。",  -- 118
        "適合地城和團隊副本的遠距離穩定鏡頭：無偏移、無頭部追蹤、無鏡頭漂移，搖桿轉向迅速，讓你看清整場戰鬥。",  -- 119
        "騎乘專用：轉向時鏡頭會擺到你身後的遠距離鏡頭。越肩偏移已關閉，因為不同體型的坐騎會讓它不可靠。",  -- 120
        "飛行專用：跟隨你爬升和俯衝的遠距離鏡頭。",  -- 121
        "適合城市的悠閒慢速鏡頭：更近、更平穩，並帶有頭部追蹤。",  -- 122
        "自訂設定檔。可在設定檔編輯器中複製或編輯。",  -- 123
        "顯示狀態",  -- 124
        "列出設定檔",  -- 125
        "設定檔的手感及其更改的所有設定",  -- 126
        "建議設定：動作鏡頭，城市、騎乘、飛行和團隊副本使用更平穩的設定檔",  -- 127
        "立即使用某個設定檔，不論情境",  -- 128
        "停止強制使用設定檔",  -- 129
        "將目前鏡頭設定儲存為新設定檔",  -- 130
        "建立設定檔的可編輯副本",  -- 131
        "更改自訂設定檔的某項設定（/ccam settings 列出所有設定）",  -- 132
        "依鏡頭距離設定越肩偏移，例如 /ccam curve mine 0:2 8:2 20:0",  -- 133
        "同時允許編輯內建設定檔（/ccam reset <profile> 可還原為原始設定）",  -- 134
        "將已編輯的內建設定檔還原為原始設定",  -- 135
        "刪除自訂設定檔",  -- 136
        "顯示可分享的字串",  -- 137
        "從分享的字串新增設定檔",  -- 138
        "將越肩偏移切換到另一側肩膀",  -- 139
        "情境結束後保持多久（預設 1.5）",  -- 140
        "開啟，或關閉並還原原本的鏡頭設定",  -- 141
        "顯示目前縮放、越肩偏移和動態設定（用於排查問題）",  -- 142
        "開啟選項面板（選項 > 插件 > ControllerCam）",  -- 143
        "顯示此列表",  -- 144
        "「%s」符合多個設定檔。請輸入更多名稱。",  -- 145
        "沒有名為「%s」的設定檔。/ccam list 可查看所有設定檔。",  -- 146
        "手把玩家的鏡頭設定檔。開箱即用動作鏡頭；混合和經典只需一條指令。",  -- 147
        "內建設定檔已鎖定。請開啟進階編輯（/ccam advanced on）或建立副本：/ccam copy <profile>",  -- 148
        "未知設定。/ccam settings 可列出所有設定。",  -- 149
        "該數值超出允許範圍。",  -- 150
        "該數值無效。",  -- 151
        "用法：/ccam set <situation> <profile|none>",  -- 152
        "%s：不變更",  -- 153
        "正在強制使用「%s」。/ccam auto 可返回依情境切換。",  -- 154
        "鏡頭恢復依情境切換。",  -- 155
        "用法：/ccam edit <profile> <setting> <value|default>",  -- 156
        "依縮放的偏移請使用 /ccam curve。",  -- 157
        "用法：/ccam advanced [on|off]",  -- 158
        "進階編輯：%s。",  -- 159
        "「%s」已還原為原始設定。",  -- 160
        "無需還原：「%s」尚未被編輯。",  -- 161
        "內建設定檔無法刪除。",  -- 162
        "越肩偏移已鏡像。",  -- 163
        "越肩偏移已恢復正常。",  -- 164
        "情境結束後會保持 %.1f 秒。",  -- 165
        "用法：/ccam delay <seconds>",  -- 166
        "此用戶端不支援選項面板",  -- 167
        "未知指令「%s」。請輸入 /ccam help",  -- 168
        "左鍵：下一個設定檔。右鍵：上一個設定檔。第一項「不變更」會保持鏡頭不變。",  -- 169
        "左鍵：下一個設定檔。右鍵：上一個設定檔。",  -- 170
        "按 Ctrl+C 複製，然後按 Esc。",  -- 171
        "在此貼上 ControllerCam 字串（Ctrl+V），然後點擊匯入。",  -- 172
        "手把玩家的鏡頭設定檔。為每種情境選擇鏡頭的手感。左鍵點擊設定檔切換到下一個，右鍵切換到上一個。",  -- 173
        "開啟或關閉鏡頭控制。關閉後會還原你原本的鏡頭設定。",  -- 174
        "動作鏡頭，城市、騎乘、飛行和團隊副本使用更平穩的設定檔。",  -- 175
        "防止情境快速開關時鏡頭在設定檔之間來回閃爍。",  -- 176
        "切換鏡頭越過的肩膀。",  -- 177
        "在所有情境中使用此設定檔。",  -- 178
        "建立此設定檔的可編輯副本。",  -- 179
        "將目前鏡頭設定儲存為新設定檔。",  -- 180
        "顯示可分享的字串。",  -- 181
        "從分享的字串新增設定檔。",  -- 182
        "刪除此自訂設定檔。",  -- 183
        "將此內建設定檔還原為原始設定。",  -- 184
        "此設定使用遊戲預設值。",  -- 185
        "進階編輯已開啟。對內建設定檔的變更會被保留；「還原為原始設定」可還原。",  -- 186
        "釣魚中",  -- 187
        "室內",  -- 188
        "未知的情境。請使用以下之一：",  -- 189
        "為一種情境選擇設定檔（/ccam 顯示列表）",  -- 190
        "目前形態下的越肩偏移（德魯伊形態、鬼魂之狼），為正常值的百分比",  -- 191
        "你目前不在任何形態中。",  -- 192
        "此形態下的越肩偏移：%d%%",  -- 193
        "用法：/ccam formoffset <百分比>（或 reset）",  -- 194
        "下次登入時，遊戲會再次詢問其實驗性鏡頭設定。",  -- 195
        "遊戲不會再詢問實驗性鏡頭設定（你已接受）。/ccam notice 可恢復詢問。",  -- 196
        "下次登入時讓遊戲再次詢問其實驗性鏡頭設定",  -- 197
        "選中敵人時，鏡頭拉近到 %.1f 碼。",  -- 198
        "選中敵人時鏡頭保持距離。",  -- 199
        "用法：/ccam targetzoom <碼>（0 或 off：關閉）",  -- 200
        "選中敵人時鏡頭拉近到這個距離，之後再拉回（0：關閉）",  -- 201
        "選中敵人時拉近：%.1f 碼",  -- 202
        "選中敵人時拉近：關閉",  -- 203
        "選中敵人時鏡頭拉近到這個距離；放開後回到原來的位置（騎乘時除外）。遠處漫遊，近身戰鬥。",  -- 204
        "ControllerCam：移動方式",  -- 205
        "鏡頭設定檔也可以設定移動時角色的朝向和轉身方式，以及搖桿轉動鏡頭的速度。交給設定檔，還是保留你自己的設定？",  -- 206
        "現在由設定檔設定移動方式和搖桿速度（/ccam movement 可更改）。",  -- 207
        "保留你自己的移動和搖桿設定（/ccam movement 可更改）。",  -- 208
        "交給設定檔",  -- 209
        "保留我的",  -- 210
        "設定檔也設定移動方式和搖桿速度",  -- 211
        "移動時的朝向和轉身，以及搖桿的鏡頭速度，由每個設定檔設定。關閉：使用你原來的設定。",  -- 212
        "隨縮放變化的視野",  -- 213
        "隨縮放變化的目標聚焦",  -- 214
        "開箱即用的手感：拉近時越過肩膀，拉遠時平緩回到中央，距離越近越朝目標轉動。帶頭部追蹤，鏡頭跟隨你的奔跑方向。",  -- 215
        "所有情境使用同一設定檔（例如：recommended、action、classic）",  -- 216
        "所有設定檔的越肩偏移強度（正常值的百分比）",  -- 217
        "用法：/ccam offset <百分比>（0 到 200）",  -- 218
        "越肩偏移強度：%d%%",  -- 219
        "快速選擇：",  -- 220
        "在所有設定檔中讓越肩鏡頭更偏向一側，或移回中央。當角色體型讓畫面位置不同時很有用。",  -- 221
        "進階：顯示並編輯所有設定",  -- 222
        "分組顯示所有設定，並允許修改內建設定檔。你的變更會被保留，「還原為原始設定」可還原原始版本。",  -- 223
        "偏移隨縮放變化",  -- 224
        "各個距離下向側面偏移多少。鏡頭會平緩過渡到下一個數值。",  -- 225
        "目標聚焦隨縮放變化",  -- 226
        "各個距離下使用多少目標聚焦強度。關閉：任何距離都用全部強度。",  -- 227
        "視野隨縮放變化",  -- 228
        "各個距離下的視野，按你自己視野的比例。關閉：保持你的視野不變。",  -- 229
        "%s（%s 到 %s 碼）",  -- 230
        "你現在在 %.1f 碼：%s。",  -- 231
        "距離與數值的組合，例如 0:2 8:2 20:0。留空表示不隨縮放變化。按 Enter 套用。",  -- 232
        "隨縮放",  -- 233
        "本遊戲沒有可供插件修改的視野設定。",  -- 234
        "未列出的設定使用遊戲預設值。在下方選擇一個分組查看其設定。",  -- 235
        "大多數人用預設就夠了。要修改某個設定檔，請建立副本，或勾選「進階」查看所有設定。",  -- 236
        "僅在允許設定檔設定移動方式後生效（ControllerCam 第一頁）。",  -- 237
        "切換到此設定檔時鏡頭所在的距離。",  -- 238
        "上表背後的精確資料點，格式為 距離:比例。1 表示你自己的視野。",  -- 239
        "右搖桿轉動鏡頭的速度。",  -- 240
        "右搖桿上下看的速度。",  -- 241
        "奔跑時鏡頭會轉到你身後。",  -- 242
        "鏡頭轉到你身後的速度。",  -- 243
        "鏡頭恢復水平的速度。",  -- 244
        "你手動移動鏡頭後，它等待多久。",  -- 245
        "0：角色朝向奔跑方向。180：始終朝前，橫向移動。",  -- 246
        "戰鬥中的同一項選擇。",  -- 247
        "轉動鏡頭時，角色何時跟著轉身。",  -- 248
        "坐騎會轉向你推動搖桿的方向。",  -- 249
        "游泳時，角色會轉向你推動搖桿的方向。",  -- 250
        "飛行時，你會轉向推動搖桿的方向。",  -- 251
        "所有距離使用同一偏移。0 讓角色保持在中央。",  -- 252
        "上表背後的精確資料點，格式為 距離:偏移。",  -- 253
        "縮放時讓視角傾斜，形成更低、更有電影感的角度。",  -- 254
        "鏡頭隨角色頭部移動的幅度。0 為關閉。",  -- 255
        "站立不動時的移動幅度。",  -- 256
        "奔跑時的移動幅度。",  -- 257
        "鏡頭距離多遠時仍會隨角色頭部移動。",  -- 258
        "鏡頭轉向你選中的敵人。",  -- 259
        "左右轉動的力度。1 為最強。",  -- 260
        "上下傾斜的力度。1 為最強。",  -- 261
        "上表背後的精確資料點，格式為 距離:比例。1 表示全部強度。",  -- 262
        "鏡頭轉向正在與你對話的人。",  -- 263
        "朝對方左右轉動的力度。",  -- 264
        "朝對方上下傾斜的力度。",  -- 265
        "使用鍵鼠時：鏡頭何時轉回你身後。",  -- 266
        "鏡頭隨山坡起伏傾斜。此處未設定時保留你的設定。",  -- 267
        "進入某個情境時鏡頭的起始距離。之後可以隨意拉近或拉遠。",  -- 268
        "鏡頭向側面偏移多少，讓角色不在畫面正中。",  -- 269
        "鏡頭為看向目標或對話對象而轉動的幅度。",  -- 270
        "鏡頭跟隨角色頭部移動的幅度。",  -- 271
        "鏡頭自行做出的細微動作。",  -- 272
        "搖桿移動鏡頭的速度，以及鏡頭是否跟隨你的奔跑方向。",  -- 273
        "移動時角色朝向哪裡。",  -- 274
        "第一人稱",  -- 275
        "越肩",  -- 276
        "上半身",  -- 277
        "全身",  -- 278
        "中距離",  -- 279
        "拉遠",  -- 280
        "動態俯仰：角色下方的空間",  -- 281
        "數值越低，視角傾斜越大，角色在畫面中越靠下。需開啟動態俯仰。",  -- 282
    },
}
TRANSLATIONS.esMX = TRANSLATIONS.esES      -- Latin American Spanish uses the same text

-- Lookup table: L["English text"] -> translated text, or the English text itself when there is none.
local L = setmetatable({}, { __index = function(_, key) return key end })

local translated = TRANSLATIONS[GetLocale()]
if translated then
    for i, english in ipairs(ENGLISH) do
        if translated[i] then L[english] = translated[i] end
    end
end

ns.L = L
ns.localeData = { english = ENGLISH, translations = TRANSLATIONS }   -- used by the automated tests

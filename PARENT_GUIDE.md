# KI-Script: Hero Worlds — Parent Guide

## What the child sees

A small 3D island to explore as **KIKO**, an original young hero in an orange gi with a red scarf and spiky hair. Walking over golden Ki orbs collects them; pressing **F** sends out a short Ki Burst that pulls in nearby orbs. Five landmarks each have a glowing station: step up and press **E** to start a short lesson round.

| Landmark | Focus | Five-question round |
| --- | --- | --- |
| **Ki Dojo** (home base) | Warm-up mix | match a letter, count stones, add, find a letter in a written word, compare two piles |
| **Pyramids of Letters** | Spot Arabic letters and their dots | match letters and find them inside a word |
| **Great Chinese Bridge** | Bridge of Numbers | count stones, add, share into equal groups, take away |
| **Big Ben Square** | Clocktower of patterns | compare, take away, continue a pattern, doubles |
| **Eiffel Tower Park** | Tower of Words | build a word from letter tiles (right to left) and recall a word from memory |

Every round has five questions. There is no countdown, no lives and no failure screen: a wrong tap gives a gentle clue and the child simply tries again. Only a first-try correct answer earns a gold star on the round. At the end of a round the child sees stars (5 first-try answers = 3 stars, 3–4 = 2 stars, otherwise 1 star) and can keep exploring or play again. The first completed round at a zone earns its seal and lights that landmark's beacon. When all five beacons shine, free play opens and the whole island is unlocked.

The child can leave a round at any moment (Leave button, Esc or walking away is never punished). Progress is saved at every answer, so a half-finished round can be resumed later with the **Continue** button or by returning to the same station.

A map (**M**) shows the island. Places already visited can be tapped to travel there right away; unvisited places show a question mark. The hero's place on the island is restored when the game opens again.

## How the learning adapts

- Each zone keeps its own learning band (L0, L1 or L2) and moves it up after a strong round (4–5 first-try answers) and down after a shaky one (0–2). Number size grows with the band: up to 10, then 20, then 50.
- **Spaced review** brings facts back after 30 seconds, 2 minutes, the next visit, 3 days and 7 days. Due facts are scheduled into the next round at the zone where they belong, so old slips get practised without extra screens.
- In the parent area, **Support level** can give every zone one band easier (Extra help) or harder (More challenge); the child's own band still adapts underneath.
- A missed answer is logged as a confusion pair (correct answer → what was picked) so the parent can see which letters or facts are being mixed up.

## Arabic content

The five letter families use the project's original order, with nine words:

1. **ب ت ث** — ثَبَتَ (stood firm)
2. **ج ح خ** — بَحَثَ (searched)
3. **د ذ** — جَدٌّ (grandfather)
4. **ر ز** — دَرَجَ (climbed), جَزَرٌ (carrots)
5. **ا و** — بَابٌ (door), تَاجٌ (crown), دَارٌ (home), وَرَدَ (arrived)

Arabic is shown with Godot's normal shaping using the bundled Noto Naskh Arabic font. Letter-match choices come from the same letter family, and word-build tiles include an extra piece as a gentle decoy at higher bands. Words rotate through the group's list from round to round.

The worksheets-print-A4.pdf was not available in the local workspace, so the sequence has not been checked against its pages. Re-attach the PDF if exact worksheet order and vocabulary need to be matched.

## Maths content

Number work is a general second-year primary foundation, not a country-specific syllabus, and is not matched to the missing worksheets: counting and comparing with stone counters, adding and taking away with visible groups, doubles, repeating patterns, and equal groups shown as arrays (multiplication as repeated addition). Numbers stay within the child's current band.

## Controls

| Action | Input |
| --- | --- |
| Move | WASD or arrow keys, or click/tap the ground |
| Dash | hold Shift while moving |
| Jump | Space |
| Ki Burst (pull nearby orbs) | F |
| Challenge / Continue at a station | E |
| Turn camera | Z / C, or right-drag, mouse wheel zooms |
| Island map | M |
| Close a screen / leave a round | Esc (or its Leave / Close button) |
| Parent area | hold the **Parent** button for 3 seconds |

A control reminder strip sits at the bottom of the screen during exploration and hides whenever a lesson, map or parent screen is open.

## Parent area

Hold **Parent** for three seconds (release early and nothing opens). The page shows:

- **Overview**: orbs collected, visits, practice minutes, questions answered, first-try accuracy, beacons sealed.
- **Zones**: stars, rounds, first-try accuracy, best round, current band and effective band (with Support level applied), seal.
- **Needs practice**: the most frequent mixed-up answers (gold = correct, coral = what was picked, × how often).
- **Spaced review**: how many facts are due now, waiting for the next visit, or scheduled later.
- **Settings**: support level, sound volume (40 / 70 / 100 %), sound effects, gentle hints after a wrong tap, calm camera (less motion), camera turn speed, and a Preview switch that lights all beacons and unlocks travel for checking the whole island.
- **Reset all progress**: tap once, then tap again to confirm. It clears stars, seals, orbs, reviews and the saved place, but keeps every family setting.

## Privacy and files

Progress is stored locally in `user://kiscript_progress.json` (on Windows: `%APPDATA%\Godot\app_userdata\Ki-Script- Hero Worlds\`), written atomically with one backup copy `kiscript_progress.bak`. No accounts, analytics, network calls, microphone input, speech recognition, voice recordings or synthetic speech are used. The only audio is the set of original, nonverbal sound effects generated locally by `tools/build_sfx.py` (asset source: `assets/sfx/`). The hero, landmarks, props and interface art are original and built in code; the supplied sprite sheet in `assets/characters/` is from the earlier 2D prototype and is excluded from the game export.

## Run and export

Open `project.godot` in Godot 4 (tested with 4.8) and run the main scene, or use `build/KiScript.exe`, the Windows Desktop build with an embedded PCK (fullscreen, 1920×1080 layout scaled from a 1366×768 window override). For a fresh export, install matching Godot export templates and use the included Windows Desktop preset (`build/KiScript.exe`).

Tests live in `tests/` and are excluded from the export: `challenges_test.gd` (question generation for every zone, band and seed), `progression_test.gd` (stars, bands, seals) and `world_flow_test.gd` (boots the real game, plays rounds, collects orbs, resumes, travels and resets). Dev-only screenshot tools live in `tools/`.

The game is designed as supportive practice and confidence-building. It is not a treatment or a promise to cure a learning difficulty. Try short sessions with a parent nearby and adjust the pace to what feels comfortable.

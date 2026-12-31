# Round 2 Overhaul Plan — Dragon Ball Ki-Script Hero Worlds (Godot 4.8)

## Skills Applied (`addyosmani/agent-skills`)
- `planning-and-task-breakdown`: Dependency-ordered vertical slices tracked in `tasks/plan.md` and `tasks/todo.md`.
- `test-driven-development`: Prove-It regression & feature tests written in `tests/hero_mechanics_test.gd` (RED → GREEN → refactor) before editing implementation.
- `incremental-implementation`: Thin verifiable slices with Godot 4.8 headless test checkpoints after every slice.
- `code-review-and-quality`: Modular architecture (`texture_kit.gd`, `hero_vfx.gd`, `world_landmarks_extra.gd`, `world_entities.gd`, `wish_overlay.gd`), strict GDScript 4.8 types, visual screenshot QA, and five-axis code review.

## Slices & Verification Gates
0. **Task Tracking** — `tasks/plan.md` + `tasks/todo.md`.
1. **TDD RED** — `tests/hero_mechanics_test.gd` covering flight pitch, camera-relative `W` movement, combat moves, 3D Shenron on 7 Dragon Balls, 9 zones/entities, and Grade 2 curriculum. Verify RED failure.
2. **Seamless 512×512 Anime Textures** — `tools/build_textures.py` (9 seamless PNGs), `scripts/texture_kit.gd`, `scripts/shaders_kit.gd` (`TOON_CODE`, `TERRAIN_CODE`, `AURA_CODE`). Gate: `--import` + `progression_test.gd` + `challenges_test.gd`.
3. **Goku Overhaul & Open-World Mouse-Look** — `scripts/mesh_kit.gd` (`hair_lock`, `fluted_aura_shell`, `zigzag_bolt`, `textured_toon`), `scripts/hero_vfx.gd`, `scripts/hero.gd`, `scripts/camera_rig.gd`. Gate: `hero_mechanics_test.gd` (hero/camera/combat) + `world_flow_test.gd`.
4. **Extended 9-Landmark World, NPCs, Enemies & 3D Shenron** — `scripts/world_layout.gd`, `scripts/landmarks.gd`, `scripts/world_landmarks_extra.gd`, `scripts/world_entities.gd`, `scripts/wish_overlay.gd`, `scripts/world.gd`. Gate: `hero_mechanics_test.gd` + `world_flow_test.gd`.
5. **Upgraded 2nd-Grade Arabic & Math Curriculum** — `data/arabic_world.json`, `data/math_world.json`, `scripts/challenges.gd`, `scripts/quiz_visual.gd`, `scripts/challenge_ui.gd`, `tests/challenges_test.gd`. Gate: `challenges_test.gd`.
6. **HUD, 9-Zone Dragon Radar, SFX & Controller Wiring** — `tools/build_sfx.py`, `scripts/hud.gd`, `scripts/map_overlay.gd`, `scripts/parent_panel.gd`, `scripts/goku_forms.gd`, `scripts/game.gd`. Gate: All 4 headless test suites exit 0.
7. **Visual Screenshot QA & Five-Axis Code Review** — Capture & inspect `artifacts/r2_*.png` via `read_file`, fix any visual issues, perform five-axis code review, update `walkthrough.md`.

## Constraints
- Renderer: Godot 4.8 `gl_compatibility` (OpenGL 3.3 safe; NO `glow_bloom > 0.0`).
- Exposure: `tonemap_exposure = 0.68`, `sun.light_energy = 0.72`, `ambient_light_energy = 0.24`, toon `DIFFUSE_LIGHT * 0.44`.
- Language: 100% Arabic UI, zero ASCII `?` in Arabic prose (use `؟`), LTR on math equations.
- Child-safe: 2nd grade with minor learning/processing differences; zero timers, zero failure screens, non-violent cartoon combat pops.

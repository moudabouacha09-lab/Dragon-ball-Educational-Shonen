# Round 2 Task Checklist

- [x] Slice 0: Create `tasks/plan.md` and `tasks/todo.md`
- [x] Slice 1: Write `tests/hero_mechanics_test.gd` and confirm RED failure
- [x] Slice 2: Generate 9 seamless 512×512 PNG textures (`tools/build_textures.py`), create `scripts/texture_kit.gd`, update `scripts/shaders_kit.gd`, import & verify shaders
- [x] Slice 3: Add `MeshKit.hair_lock` / `fluted_aura_shell` / `zigzag_bolt` / `textured_toon`, extract `scripts/hero_vfx.gd`, rebuild Goku hair/flight/combat in `scripts/hero.gd`, upgrade mouse-look in `scripts/camera_rig.gd`
- [x] Slice 4: Expand `scripts/world_layout.gd` to 9 zones (`560m`), texture `scripts/landmarks.gd`, add `scripts/world_landmarks_extra.gd`, `scripts/world_entities.gd` (NPCs, enemies, 3D Shenron), `scripts/wish_overlay.gd`, wire `scripts/world.gd`
- [x] Slice 5: Upgrade `data/arabic_world.json`, `data/math_world.json`, `scripts/challenges.gd` (`BAND_CAPS = [30, 60, 100]`, 4 new exercise types), `scripts/quiz_visual.gd`, `scripts/challenge_ui.gd`, `tests/challenges_test.gd`
- [x] Slice 6: Add 5 new SFX (`tools/build_sfx.py`), upgrade `scripts/hud.gd`, `scripts/map_overlay.gd`, `scripts/parent_panel.gd`, `scripts/goku_forms.gd`, `scripts/game.gd` — verify all 4 test suites GREEN
- [x] Slice 7: Render & visually inspect all `artifacts/r2_*.png` screenshots, fix any flaws, run five-axis code review, update `walkthrough.md`

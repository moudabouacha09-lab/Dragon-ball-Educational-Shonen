# Dragon Ball: Ki-Script Hero Worlds

Educational Dragon Ball-inspired Godot game (Arabic, maths).

## ⬇️ Download (Windows)

1. Go to the **[Releases page](../../releases/latest)**.
2. Download **`KiScript-Windows.zip`**.
3. Unzip it anywhere and run **`KiScript.exe`** — no installer needed.

> If Windows SmartScreen warns about an unknown publisher, click **More info → Run anyway** (the build is unsigned).

## Run from source

Open the project in **Godot 4.3** and press Play. Main scene: `scenes/main.tscn`.

## Build a release

One-time setup: copy `docs/RELEASE-WORKFLOW.yml` to `.github/workflows/release.yml` (GitHub web: Add file → Create new file, paste its contents). Then push a tag like `v1.0.0`, or run the **Release Windows build** workflow manually from the Actions tab — it exports the Windows build and publishes it to Releases automatically.

See `PARENT_GUIDE.md` for the parent/teacher guide.

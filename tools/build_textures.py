"""Generate 9 seamless 512x512 stylized anime PNG textures for Dragon Ball Ki-Script Hero Worlds.

Uses periodic trigonometric fields and toroidal drawing modulo 512 so every texture
tiles cleanly with zero visible seams in Godot 4.8 GL Compatibility.
"""

from __future__ import annotations

import math
import os
import random
from pathlib import Path
from typing import Callable

from PIL import Image, ImageDraw, ImageFilter

SIZE = 512
OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "textures"


def _fbm_periodic(x: float, y: float, seed: int, octaves: int = 4) -> float:
    """Fast smooth periodic noise in [0, 1] defined on [0, 1)^2."""
    val = 0.0
    amp = 0.5
    norm = 0.0
    tau = math.tau
    for o in range(octaves):
        freq = 1 << (o + 1)
        ph1 = (seed * 1.618 + o * 2.13) % tau
        ph2 = (seed * 2.718 + o * 1.47) % tau
        n = (
            math.sin(x * tau * freq + ph1 + math.cos(y * tau * freq + ph2) * 0.65)
            * math.cos(y * tau * freq - ph2 + math.sin(x * tau * freq * 1.0 - ph1) * 0.55)
        )
        val += (0.5 + 0.5 * n) * amp
        norm += amp
        amp *= 0.52
    return val / max(norm, 1e-6)


def _clamp_u8(v: float) -> int:
    return 0 if v < 0 else (255 if v > 255 else int(v))


def _make_field_image(pixel_fn: Callable[[float, float, int, int], tuple[int, int, int]]) -> Image.Image:
    img = Image.new("RGB", (SIZE, SIZE))
    px = img.load()
    inv = 1.0 / SIZE
    for y in range(SIZE):
        v = y * inv
        for x in range(SIZE):
            u = x * inv
            px[x, y] = pixel_fn(u, v, x, y)
    return img


def _tile_draw(draw: ImageDraw.ImageDraw, x: float, y: float, fn: Callable[[float, float], None]) -> None:
    """Draw a primitive wrapped across all 9 toroidal copies for seamless tiling."""
    for oy in (-SIZE, 0, SIZE):
        for ox in (-SIZE, 0, SIZE):
            fn(x + ox, y + oy)


def build_grass_meadow(rng: random.Random) -> Image.Image:
    def pix(u: float, v: float, _x: int, _y: int) -> tuple[int, int, int]:
        n1 = _fbm_periodic(u, v, 11, 4)
        n2 = _fbm_periodic(u * 2.0, v * 2.0, 29, 3)
        shade = 0.78 + 0.24 * n1 + 0.12 * n2
        return (
            _clamp_u8(122 * shade + n2 * 18),
            _clamp_u8(186 * shade + n1 * 16),
            _clamp_u8(94 * shade),
        )

    img = _make_field_image(pix)
    draw = ImageDraw.Draw(img, "RGBA")
    # Stylized anime grass blades
    for _ in range(950):
        bx = rng.uniform(0, SIZE)
        by = rng.uniform(0, SIZE)
        h = rng.uniform(8, 22)
        tilt = rng.uniform(-7, 7)
        tone = rng.choice([
            (84, 152, 68, 120),
            (108, 178, 82, 115),
            (156, 214, 108, 105),
            (74, 134, 62, 110),
        ])
        _tile_draw(draw, bx, by, lambda tx, ty, h=h, t=tilt, c=tone: draw.line((tx, ty, tx + t, ty - h), fill=c, width=2))
    # Subtle tiny wildflowers
    for _ in range(55):
        fx = rng.uniform(0, SIZE)
        fy = rng.uniform(0, SIZE)
        r = rng.uniform(2.0, 3.8)
        col = rng.choice([(252, 240, 148, 165), (255, 255, 245, 160), (255, 198, 214, 135)])
        _tile_draw(draw, fx, fy, lambda tx, ty, r=r, c=col: draw.ellipse((tx - r, ty - r, tx + r, ty + r), fill=c))
    return img.filter(ImageFilter.GaussianBlur(radius=0.35))


def build_sand_desert(rng: random.Random) -> Image.Image:
    tau = math.tau

    def pix(u: float, v: float, _x: int, _y: int) -> tuple[int, int, int]:
        warp = _fbm_periodic(u, v, 37, 3) * 0.35
        ripple = 0.5 + 0.5 * math.sin((v * 8.0 + u * 2.0 + warp) * tau)
        grain = _fbm_periodic(u * 4.0, v * 4.0, 53, 2)
        shade = 0.84 + 0.14 * ripple + 0.08 * grain
        return (
            _clamp_u8(232 * shade),
            _clamp_u8(198 * shade - (1.0 - ripple) * 8),
            _clamp_u8(130 * shade - (1.0 - ripple) * 10),
        )

    img = _make_field_image(pix)
    draw = ImageDraw.Draw(img, "RGBA")
    for _ in range(1800):
        sx = rng.uniform(0, SIZE)
        sy = rng.uniform(0, SIZE)
        col = (255, 242, 200, 75) if rng.random() > 0.45 else (168, 128, 72, 65)
        draw.point((int(sx), int(sy)), fill=col)
    return img


def build_cliff_rock(rng: random.Random) -> Image.Image:
    tau = math.tau

    def pix(u: float, v: float, _x: int, _y: int) -> tuple[int, int, int]:
        w = _fbm_periodic(u, v, 71, 3) * 0.45
        strata = 0.5 + 0.5 * math.sin((v * 6.0 + w) * tau)
        cracks = _fbm_periodic(u * 2.0, v * 2.0, 89, 4)
        shade = 0.68 + 0.24 * strata + 0.20 * cracks
        if cracks < 0.27:
            shade *= 0.68
        return (
            _clamp_u8(152 * shade),
            _clamp_u8(136 * shade),
            _clamp_u8(120 * shade),
        )

    img = _make_field_image(pix)
    draw = ImageDraw.Draw(img, "RGBA")
    for _ in range(160):
        rx = rng.uniform(0, SIZE)
        ry = rng.uniform(0, SIZE)
        rw = rng.uniform(18, 64)
        rh = rng.uniform(6, 18)
        c = (96, 84, 74, 85) if rng.random() > 0.5 else (184, 168, 148, 70)
        _tile_draw(draw, rx, ry, lambda tx, ty, w=rw, h=rh, col=c: draw.rounded_rectangle((tx, ty, tx + w, ty + h), radius=4, fill=col))
    return img.filter(ImageFilter.GaussianBlur(radius=0.5))


def build_stone_brick(rng: random.Random) -> Image.Image:
    img = Image.new("RGB", (SIZE, SIZE), (154, 142, 126))
    draw = ImageDraw.Draw(img)
    rows = 8
    cols = 4
    bh = SIZE // rows
    bw = SIZE // cols
    mortar = 6
    for r in range(rows):
        offset = (bw // 2) if (r % 2 == 1) else 0
        for c in range(-1, cols + 1):
            x0 = c * bw + offset + mortar // 2
            y0 = r * bh + mortar // 2
            x1 = x0 + bw - mortar
            y1 = y0 + bh - mortar
            jitter = rng.randint(-18, 18)
            base = (
                _clamp_u8(216 + jitter),
                _clamp_u8(204 + jitter - rng.randint(0, 6)),
                _clamp_u8(182 + jitter - rng.randint(0, 10)),
            )
            hi = tuple(_clamp_u8(ch + 16) for ch in base)
            lo = tuple(_clamp_u8(ch - 20) for ch in base)
            draw.rounded_rectangle((x0, y0, x1, y1), radius=6, fill=base, outline=lo, width=2)
            draw.line((x0 + 8, y0 + 4, x1 - 8, y0 + 4), fill=hi, width=3)
            # Subtle chiselled weathering specks
            for _ in range(18):
                px = rng.randint(x0 + 4, x1 - 4)
                py = rng.randint(y0 + 4, y1 - 4)
                sc = tuple(_clamp_u8(ch + rng.randint(-16, 12)) for ch in base)
                draw.ellipse((px, py, px + 3, py + 2), fill=sc)
    return img.filter(ImageFilter.GaussianBlur(radius=0.3))


def build_cobble_plaza(rng: random.Random) -> Image.Image:
    img = Image.new("RGB", (SIZE, SIZE), (130, 122, 112))
    draw = ImageDraw.Draw(img)
    rows = 10
    cols = 8
    rh = SIZE / rows
    cw = SIZE / cols
    for r in range(rows):
        off = (cw * 0.5) if (r % 2 == 1) else 0.0
        for c in range(cols):
            cx = (c * cw + off + rng.uniform(-3.0, 3.0)) % SIZE
            cy = (r * rh + rh * 0.5 + rng.uniform(-2.0, 2.0)) % SIZE
            hw = cw * rng.uniform(0.41, 0.45)
            hh = rh * rng.uniform(0.39, 0.44)
            j = rng.randint(-20, 22)
            col = (_clamp_u8(198 + j), _clamp_u8(188 + j), _clamp_u8(170 + j))
            edge = (_clamp_u8(148 + j), _clamp_u8(138 + j), _clamp_u8(126 + j))
            hi = (_clamp_u8(224 + j), _clamp_u8(216 + j), _clamp_u8(200 + j))
            _tile_draw(
                draw,
                cx,
                cy,
                lambda tx, ty, hw=hw, hh=hh, col=col, edge=edge, hi=hi: (
                    draw.rounded_rectangle((tx - hw, ty - hh, tx + hw, ty + hh), radius=9, fill=col, outline=edge, width=2),
                    draw.arc((tx - hw + 4, ty - hh + 4, tx + hw - 4, ty + hh), start=200, end=330, fill=hi, width=2),
                ),
            )
    return img.filter(ImageFilter.GaussianBlur(radius=0.35))


def build_wood_planks(rng: random.Random) -> Image.Image:
    tau = math.tau
    planks = 8
    ph = SIZE // planks

    def pix(u: float, v: float, _x: int, y: int) -> tuple[int, int, int]:
        plank_id = y // ph
        local_y = (y % ph) / float(ph)
        tone = 0.88 + ((plank_id * 37) % 11) * 0.024
        grain = 0.5 + 0.5 * math.sin((local_y * 9.0 + math.sin(u * tau * 2.0 + plank_id) * 0.35) * tau)
        fine = _fbm_periodic(u * 2.0, v, 101 + plank_id * 5, 2)
        shade = tone * (0.86 + 0.14 * grain + 0.08 * fine)
        if local_y < 0.06 or local_y > 0.94:
            shade *= 0.52
        return (
            _clamp_u8(188 * shade),
            _clamp_u8(136 * shade),
            _clamp_u8(88 * shade),
        )

    img = _make_field_image(pix)
    draw = ImageDraw.Draw(img, "RGBA")
    for p in range(planks):
        y_mid = p * ph + ph // 2
        seam_x = int(((p * 173 + 90) % SIZE))
        draw.line((seam_x, p * ph, seam_x, (p + 1) * ph), fill=(86, 56, 32, 220), width=3)
        for dx in (-14, 14):
            for dy in (-14, 14):
                nx = (seam_x + dx) % SIZE
                ny = y_mid + dy
                draw.ellipse((nx - 3, ny - 3, nx + 3, ny + 3), fill=(92, 62, 38, 200))
    return img


def build_roof_tiles(rng: random.Random) -> Image.Image:
    img = Image.new("RGB", (SIZE, SIZE), (148, 58, 44))
    draw = ImageDraw.Draw(img)
    rows = 10
    cols = 8
    rh = SIZE // rows
    cw = SIZE // cols
    for r in range(rows):
        off = (cw // 2) if (r % 2 == 1) else 0
        for c in range(-1, cols + 1):
            x0 = c * cw + off
            y0 = r * rh
            j = rng.randint(-14, 16)
            col = (_clamp_u8(198 + j), _clamp_u8(86 + j // 2), _clamp_u8(62 + j // 2))
            hi = (_clamp_u8(228 + j), _clamp_u8(116 + j // 2), _clamp_u8(88 + j // 2))
            lo = (_clamp_u8(122 + j // 2), _clamp_u8(44), _clamp_u8(34))
            draw.rounded_rectangle((x0 + 2, y0 - 8, x0 + cw - 2, y0 + rh + 4), radius=18, fill=col, outline=lo, width=3)
            draw.line((x0 + 14, y0 + 10, x0 + 14, y0 + rh - 10), fill=hi, width=5)
            draw.arc((x0 + 6, y0 + rh - 24, x0 + cw - 6, y0 + rh + 4), start=15, end=165, fill=lo, width=3)
    return img.filter(ImageFilter.GaussianBlur(radius=0.3))


def build_marble_white(_rng: random.Random) -> Image.Image:
    tau = math.tau

    def pix(u: float, v: float, _x: int, _y: int) -> tuple[int, int, int]:
        n1 = _fbm_periodic(u, v, 131, 4)
        n2 = _fbm_periodic(u * 2.0, v * 2.0, 149, 3)
        vein = abs(math.sin((u * 2.0 + v * 1.0 + n1 * 0.85) * tau))
        vein_mask = max(0.0, 1.0 - vein * 5.2) ** 2
        vein2 = abs(math.sin((u * 1.0 - v * 3.0 + n2 * 0.6) * tau))
        vein_mask2 = max(0.0, 1.0 - vein2 * 7.5) ** 2
        r = 244 - vein_mask * 26 - vein_mask2 * 14
        g = 241 - vein_mask * 28 - vein_mask2 * 16
        b = 235 - vein_mask * 24 - vein_mask2 * 12
        # Subtle tile grid seams
        gx = min((u * 4.0) % 1.0, 1.0 - (u * 4.0) % 1.0)
        gy = min((v * 4.0) % 1.0, 1.0 - (v * 4.0) % 1.0)
        if gx < 0.012 or gy < 0.012:
            r -= 20
            g -= 20
            b -= 18
        return (_clamp_u8(r), _clamp_u8(g), _clamp_u8(b))

    return _make_field_image(pix)


def build_gi_fabric(_rng: random.Random) -> Image.Image:
    tau = math.tau

    def pix(u: float, v: float, _x: int, _y: int) -> tuple[int, int, int]:
        wx = math.sin(u * 96.0 * tau)
        wy = math.sin(v * 96.0 * tau)
        weave = 0.5 + 0.5 * (wx * wy)
        soft = _fbm_periodic(u, v, 173, 3)
        shade = 0.88 + 0.11 * weave + 0.08 * soft
        return (
            _clamp_u8(242 * shade),
            _clamp_u8(236 * shade),
            _clamp_u8(226 * shade),
        )

    return _make_field_image(pix)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    builders = {
        "grass_meadow.png": build_grass_meadow,
        "sand_desert.png": build_sand_desert,
        "cliff_rock.png": build_cliff_rock,
        "stone_brick.png": build_stone_brick,
        "cobble_plaza.png": build_cobble_plaza,
        "wood_planks.png": build_wood_planks,
        "roof_tiles.png": build_roof_tiles,
        "marble_white.png": build_marble_white,
        "gi_fabric.png": build_gi_fabric,
    }
    for idx, (filename, fn) in enumerate(builders.items()):
        rng = random.Random(2026 + idx * 97)
        img = fn(rng)
        path = OUT_DIR / filename
        img.save(path, format="PNG", optimize=True)
        print(f"Generated {path.name} ({img.size[0]}x{img.size[1]})")


if __name__ == "__main__":
    main()

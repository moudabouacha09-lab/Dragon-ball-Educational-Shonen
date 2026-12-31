"""Generate the 14-sound Dragon Ball arcade SFX library and gentle loopable BGM."""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "assets" / "sfx"
OUT.mkdir(parents=True, exist_ok=True)
rng = random.Random(42)


def write_samples(name: str, samples: list[float], gain: float = 0.78) -> None:
    peak = max(1e-6, max(abs(value) for value in samples))
    pcm = b"".join(
        struct.pack("<h", int(max(-1.0, min(1.0, value / peak * gain)) * 32767))
        for value in samples
    )
    with wave.open(str(OUT / f"{name}.wav"), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(pcm)


def chime(notes: list[tuple[float, float]], length: float, decay: float = 7.5, harmonic: float = 0.25) -> list[float]:
    total = int(RATE * length)
    out = [0.0] * total
    for start, frequency in notes:
        offset = int(start * RATE)
        duration = min(int(0.45 * RATE), total - offset)
        for sample in range(max(0, duration)):
            t = sample / RATE
            env = min(1.0, t / 0.01) * math.exp(-t * decay)
            w = math.sin(2.0 * math.pi * frequency * t) + harmonic * math.sin(4.0 * math.pi * frequency * t)
            out[offset + sample] += w * env
    return out


def sweep(f0: float, f1: float, length: float, noise_mix: float = 0.0, decay: float = 3.0) -> list[float]:
    total = int(RATE * length)
    out = [0.0] * total
    phase = 0.0
    for i in range(total):
        t = i / RATE
        u = i / max(1, total - 1)
        freq = f0 + (f1 - f0) * u
        phase += 2.0 * math.pi * freq / RATE
        env = min(1.0, u / 0.08) * math.exp(-u * decay)
        tone = math.sin(phase)
        noise = rng.uniform(-1.0, 1.0)
        out[i] = (tone * (1.0 - noise_mix) + noise * noise_mix) * env
    return out


# Existing 5 (enriched)
write_samples("soft_click", sweep(820.0, 520.0, 0.065, 0.08, 6.0), 0.55)
write_samples("gentle_correct", chime([(0.0, 587.3), (0.08, 784.0), (0.16, 1046.5), (0.24, 1318.5)], 0.62, 6.5, 0.28), 0.72)
write_samples("world_whoosh", sweep(240.0, 960.0, 0.42, 0.28, 3.2), 0.62)
write_samples("letter_spark", chime([(0.0, 880.0), (0.06, 1175.0), (0.12, 1568.0)], 0.45, 9.0, 0.35), 0.68)
write_samples("seal_reward", chime([(0.0, 523.2), (0.12, 659.2), (0.24, 784.0), (0.36, 1046.5), (0.50, 1318.5)], 1.05, 5.2, 0.32), 0.80)

# New anime/arcade SFX
write_samples("jump_whoosh", sweep(220.0, 620.0, 0.18, 0.12, 3.8), 0.52)
write_samples("land_thud", sweep(140.0, 52.0, 0.14, 0.30, 5.5), 0.55)
write_samples("dash_burst", sweep(460.0, 120.0, 0.22, 0.48, 4.0), 0.60)
write_samples("tile_snap", chime([(0.0, 690.0), (0.04, 1040.0)], 0.16, 14.0, 0.2), 0.60)
write_samples("oops_boing", sweep(320.0, 180.0, 0.26, 0.06, 4.2), 0.52)

# Kamehameha (charging shimmer -> roaring beam)
kame = []
ktotal = int(RATE * 0.92)
kp = 0.0
for i in range(ktotal):
    t = i / RATE
    u = i / ktotal
    if u < 0.32:
        k = u / 0.32
        f = 220.0 + 780.0 * k
        kp += 2.0 * math.pi * f / RATE
        kame.append((math.sin(kp) * 0.7 + rng.uniform(-1, 1) * 0.18) * (0.25 + 0.75 * k))
    else:
        k2 = (u - 0.32) / 0.68
        f = 620.0 - 380.0 * k2 + math.sin(t * 95.0) * 60.0
        kp += 2.0 * math.pi * f / RATE
        env = math.exp(-k2 * 2.2)
        kame.append((math.sin(kp) * 0.55 + math.sin(kp * 0.5) * 0.3 + rng.uniform(-1, 1) * 0.48) * env)
write_samples("kamehameha_fire", kame, 0.78)

# Super Saiyan / Transformation power-up burst
tp = []
ttot = int(RATE * 0.85)
tph = 0.0
for i in range(ttot):
    u = i / ttot
    f = 180.0 + 980.0 * (u ** 0.7)
    tph += 2.0 * math.pi * f / RATE
    env = min(1.0, u / 0.06) * math.exp(-u * 2.1)
    tp.append((math.sin(tph) * 0.5 + math.sin(tph * 1.5) * 0.3 + rng.uniform(-1, 1) * 0.32) * env)
write_samples("transform_powerup", tp, 0.80)

# Dragon Ball found magical chime
write_samples("dragon_ball_found", chime([
    (0.0, 523.2), (0.09, 659.2), (0.18, 784.0), (0.27, 987.8), (0.36, 1046.5), (0.48, 1318.5), (0.60, 1568.0)
], 1.25, 4.5, 0.35), 0.82)

# Shenron 7 Dragon Balls epic fanfare
write_samples("shenron_fanfare", chime([
    (0.0, 261.6), (0.0, 392.0), (0.22, 329.6), (0.44, 392.0), (0.66, 523.2),
    (0.88, 659.2), (1.10, 784.0), (1.35, 1046.5), (1.35, 523.2)
], 2.2, 3.0, 0.35), 0.85)

# Round 2 combat & Shenron SFX
write_samples("ki_blast", sweep(1180.0, 280.0, 0.14, 0.22, 6.2), 0.65)
write_samples("instant_tx", chime([(0.0, 1480.0), (0.03, 987.8), (0.07, 1760.0)], 0.24, 11.0, 0.3), 0.68)
write_samples("enemy_pop", chime([(0.0, 440.0), (0.05, 659.2), (0.10, 880.0)], 0.26, 10.0, 0.28), 0.72)

sb = []
sb_tot = int(RATE * 1.15)
sb_p = 0.0
for i in range(sb_tot):
    t = i / RATE
    u = i / sb_tot
    f = 120.0 + 360.0 * u + math.sin(t * 28.0) * 18.0
    sb_p += 2.0 * math.pi * f / RATE
    env = math.sin(math.pi * min(1.0, u * 1.05))
    sb.append((math.sin(sb_p) * 0.55 + math.sin(sb_p * 1.5) * 0.25 + rng.uniform(-1, 1) * 0.16) * env)
write_samples("spirit_bomb", sb, 0.74)

sr = []
sr_tot = int(RATE * 1.45)
sr_p = 0.0
for i in range(sr_tot):
    t = i / RATE
    u = i / sr_tot
    f = 105.0 - 42.0 * u + math.sin(t * 19.0) * 11.0
    sr_p += 2.0 * math.pi * f / RATE
    env = min(1.0, u / 0.08) * math.exp(-u * 1.65)
    sr.append((math.sin(sr_p) * 0.5 + math.sin(sr_p * 2.0) * 0.22 + rng.uniform(-1, 1) * 0.34) * env)
write_samples("shenron_roar", sr, 0.80)

# Gentle cheerful pentatonic loopable island BGM (8 seconds seamless loop)
bgm_len = 8.0
bgm_total = int(RATE * bgm_len)
bgm = [0.0] * bgm_total
melody = [
    (0.0, 392.0), (0.5, 440.0), (1.0, 523.2), (1.5, 587.3),
    (2.0, 659.2), (2.5, 587.3), (3.0, 523.2), (3.5, 440.0),
    (4.0, 392.0), (4.5, 523.2), (5.0, 659.2), (5.5, 784.0),
    (6.0, 659.2), (6.5, 587.3), (7.0, 523.2), (7.5, 440.0),
]
chords = [(0.0, 196.0), (2.0, 261.6), (4.0, 220.0), (6.0, 196.0)]
for start, freq in melody:
    off = int(start * RATE)
    dur = int(0.62 * RATE)
    for j in range(dur):
        idx = (off + j) % bgm_total
        t = j / RATE
        env = min(1.0, t / 0.04) * math.exp(-t * 3.8)
        bgm[idx] += 0.38 * (math.sin(2.0 * math.pi * freq * t) + 0.18 * math.sin(4.0 * math.pi * freq * t)) * env
for start, bass in chords:
    off = int(start * RATE)
    dur = int(2.0 * RATE)
    for j in range(dur):
        idx = (off + j) % bgm_total
        t = j / RATE
        env = math.sin(math.pi * (j / dur))
        bgm[idx] += 0.22 * (math.sin(2.0 * math.pi * bass * t) + 0.45 * math.sin(2.0 * math.pi * bass * 1.5 * t)) * env
write_samples("island_bgm", bgm, 0.34)

print("Generated 14 SFX WAVs + island_bgm.wav.")

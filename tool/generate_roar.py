#!/usr/bin/env python3
"""Renders assets/audio/roar.wav — the Suii celebration sound.

Every component is synthesised here from noise and oscillators, so the
shipped audio is an original work with no sample or licence attached.
Re-run after changing any constant:  python3 tool/generate_roar.py
"""
import array
import math
import random
import wave
from pathlib import Path

SR = 44100
DURATION = 1.7
N = int(SR * DURATION)
random.seed(7)  # deterministic output, so the asset is reproducible


class StateVariable:
    """Chamberlin state-variable filter — cheap, and stable while swept."""

    def __init__(self, resonance):
        self.low = 0.0
        self.band = 0.0
        self.damping = 1.0 / resonance

    def band_pass(self, sample, cutoff):
        f = 2.0 * math.sin(math.pi * min(cutoff, SR * 0.45) / SR)
        high = sample - self.low - self.damping * self.band
        self.band += f * high
        self.low += f * self.band
        return self.band


def ramp(t, points):
    """Piecewise-linear envelope from (time, value) points."""
    for (t0, v0), (t1, v1) in zip(points, points[1:]):
        if t <= t1:
            if t < t0:
                return v0
            span = t1 - t0
            return v0 + (v1 - v0) * ((t - t0) / span if span else 1.0)
    return points[-1][1]


crowd_filter = StateVariable(0.9)
shout_filter = StateVariable(5.0)
samples = array.array('h')
phase = 0.0

for i in range(N):
    t = i / SR

    # Crowd: noise through a band-pass that opens as the stadium rises.
    noise = random.uniform(-1.0, 1.0)
    crowd_cut = ramp(t, [(0, 420), (0.5, 1500), (1.5, 700), (DURATION, 600)])
    crowd_env = ramp(t, [(0, 0.0), (0.42, 0.26), (1.0, 0.2), (1.62, 0.0), (DURATION, 0.0)])
    crowd = crowd_filter.band_pass(noise, crowd_cut) * crowd_env

    # The shout: a sawtooth swept through a vowel-shaped band-pass.
    shout = 0.0
    if 0.26 <= t <= 1.12:
        freq = ramp(t, [(0.26, 190), (0.5, 330), (1.0, 150), (1.12, 140)])
        phase = (phase + freq / SR) % 1.0
        saw = 2.0 * phase - 1.0
        vowel = ramp(t, [(0.26, 700), (0.62, 1150), (1.12, 900)])
        env = ramp(t, [(0.26, 0.0), (0.46, 0.42), (0.9, 0.28), (1.12, 0.0)])
        shout = shout_filter.band_pass(saw, vowel) * env

    # Landing thump, timed to the boots hitting the turf.
    thump = 0.0
    if 0.6 <= t <= 0.92:
        u = (t - 0.6) / 0.32
        thump = math.sin(2 * math.pi * (120 * (1 - u) + 42 * u) * (t - 0.6)) * (1 - u) ** 2 * 0.55

    value = math.tanh((crowd + shout + thump) * 1.25)  # soft clip keeps peaks musical
    samples.append(int(max(-1.0, min(1.0, value)) * 32000))

out = Path(__file__).resolve().parent.parent / 'assets' / 'audio' / 'roar.wav'
out.parent.mkdir(parents=True, exist_ok=True)
with wave.open(str(out), 'wb') as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(SR)
    f.writeframes(samples.tobytes())
print(f'wrote {out} ({out.stat().st_size / 1024:.0f} KB)')

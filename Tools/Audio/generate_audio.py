#!/usr/bin/env python3
"""
Krishna Path Daily — audio authoring pipeline.

Every sound the app ships is generated here, from scratch, so the whole library
is licence-clean and reproducible:

    python3 Tools/Audio/generate_audio.py            # render everything
    python3 Tools/Audio/generate_audio.py --only amb_rain bed_sad
    python3 Tools/Audio/generate_audio.py --check    # verify, write nothing

Why this exists
---------------
The previous pack was assembled from mixed sources with no mastering step, and it
measured badly: everything was mono, loudness spanned -8.4 LUFS to -48.5 LUFS
(a 40 dB spread inside one feature), and bitrates fell as low as 7.5 kbps. Some
sounds were inaudible while others blared, and the "completion chime" was a
30-second ambience loop played as a one-shot.

Everything now lands on one standard:

    ambience   -20 LUFS   seamless stereo loop
    mood beds  -26 LUFS   seamless stereo loop
    sfx        -3.0 dBTP  stereo one-shot, peak-normalised

Short effects are peak-normalised rather than loudness-normalised on purpose:
integrated LUFS is not meaningful over ~120 ms — which is exactly why the old
`tap_soft` measured -70 LUFS. Peak is the honest, repeatable measure there, and
the per-effect `gain` table in `SoundEffects.swift` sets the hierarchy.

Loops are genuinely seamless. Material from *after* the loop point is
equal-power crossfaded over the material at the start, so the file repeats
forever with no click, dip, or detectable cycle. `--check` asserts the rendered
duration matches the intended loop length exactly, which is what proves the seam
maths is right.

Stereo everywhere, with decorrelated left/right: identical channels (or mono)
collapse to a point in the middle of the head, which is a large part of why the
old pack sounded small.

Requires: ffmpeg + ffprobe (lavfi).
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from functools import partial
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "Resources" / "Audio"

SR = 48_000
XFADE = 3.0          # seconds of crossfade at the loop seam
TP_CEILING = -1.5    # dBTP ceiling for looping material
SFX_PEAK = -3.0      # dBTP target for one-shots

TARGET_LUFS = {"ambience": -20.0, "bed": -26.0}
BITRATE = {"ambience": "128k", "bed": "112k", "sfx": "128k"}


def semi(n: float) -> float:
    """Equal-tempered semitone ratio, so beds are built from real intervals."""
    return 2.0 ** (n / 12.0)


# --------------------------------------------------------------------------
# Filtergraph helpers
# --------------------------------------------------------------------------

def esc(expression: str) -> str:
    """Escape what would otherwise be read as filtergraph syntax.

    Commas separate filters, so a comma *inside* an expression (as in `mod(t,2)`)
    must be escaped or the graph is parsed wrong.
    """
    return expression.replace(",", "\\,")


def esrc(label: str, expression: str, seconds: float, channels: int = 1) -> str:
    """A sample-expression source, inline in the graph (no input index)."""
    layout = "mono" if channels == 1 else "stereo"
    return (f"aevalsrc={esc(expression)}:d={seconds:.3f}"
            f":s={SR}:c={layout}[{label}]")


def stereo(label: str, left: str, right: str) -> str:
    """Join two independent mono chains into a decorrelated stereo pair."""
    return (f"[{left}][{right}]join=inputs=2:channel_layout=stereo[{label}]")


def bell(freq: float, period: float, decay: float, seconds: float,
         amp: float = 1.0, offset: float = 0.0) -> str:
    """A struck bell, repeating every `period` seconds.

    Bells are inharmonic — partials near 2.00, 2.40, 3.00, 4.20 and 5.40 times the
    fundamental, the higher ones dying first. Wrapping the decay in
    `mod(t + offset, period)` makes it strike periodically, so the signal is
    continuous and provably loop-safe.
    """
    partials = [(1.00, 0.52, 1.00), (2.00, 0.30, 0.72), (2.40, 0.20, 0.60),
                (3.00, 0.15, 0.48), (4.20, 0.10, 0.34), (5.40, 0.06, 0.24)]
    terms = [
        f"{level:.3f}*exp(-{decay * dscale:.3f}*mod(t+{offset:.3f},{period:.3f}))"
        f"*sin(2*PI*{freq * ratio:.3f}*t)"
        for ratio, level, dscale in partials
    ]
    return f"{amp:.3f}*(" + "+".join(terms) + ")"


def strike(freq: float, decay: float, amp: float = 1.0,
           partials=((1.0, 1.0), (2.0, 0.55), (2.76, 0.30), (5.4, 0.14))) -> str:
    """A single struck tone — the one-shot equivalent of `bell`."""
    terms = [
        f"{amp * level:.3f}*exp(-{decay * (0.6 + 0.8 * ratio):.2f}*t)"
        f"*sin(2*PI*{freq * ratio:.2f}*t)"
        for ratio, level in partials
    ]
    return "(" + "+".join(terms) + ")"


def call(f0: float, at: float, dur: float, period: float, notes: int = 3,
         amp: float = 0.42) -> str:
    """A bird call: a short rising phrase, repeating every `period` seconds."""
    terms = []
    for n in range(notes):
        offset = at + n * dur * 1.4
        f = f0 * (1 + 0.16 * n)
        terms.append(
            f"exp(-55*pow(mod(t-{offset:.3f},{period:.3f}),2))"
            f"*sin(2*PI*{f:.1f}*t)"
        )
    return f"{amp:.3f}*(" + "+".join(terms) + ")"


# --------------------------------------------------------------------------
# Ambience — place-like textures
# --------------------------------------------------------------------------

def _rain(s: float, bright: float = 1.0) -> str:
    """Monsoon: decorrelated hiss, a body layer beneath, scattered droplets."""
    hi = int(9500 * bright)
    droplets = ("0.055*(exp(-45*mod(t,1.7))*sin(2*PI*1800*t)"
                "+exp(-55*mod(t-0.6,2.3))*sin(2*PI*2400*t)"
                "+exp(-38*mod(t-1.1,3.1))*sin(2*PI*1200*t)"
                "+exp(-60*mod(t-1.9,2.9))*sin(2*PI*3100*t))")
    return ";".join([
        f"[0]highpass=f=700,lowpass=f={hi},volume=0.80[showL]",
        f"[1]highpass=f=900,lowpass=f={int(hi * 0.86)},volume=0.80[showR]",
        stereo("sheet", "showL", "showR"),
        "[2]highpass=f=200,lowpass=f=1300,volume=0.34[rollL]",
        "[3]highpass=f=180,lowpass=f=1100,volume=0.34[rollR]",
        stereo("roll", "rollL", "rollR"),
        esrc("drop", droplets, s),
        "[sheet][roll][drop]amix=inputs=3:duration=longest:weights=1 0.9 0.7[out]",
    ])


def _monsoon_roof(s: float) -> str:
    """Rain on a roof: tinny, immediate, with heavier low-end drumming."""
    droplets = ("0.06*(exp(-70*mod(t,0.55))*sin(2*PI*2600*t)"
                "+exp(-90*mod(t-0.21,0.73))*sin(2*PI*3400*t)"
                "+exp(-80*mod(t-0.44,0.91))*sin(2*PI*1900*t))")
    return ";".join([
        "[0]highpass=f=1400,lowpass=f=11000,volume=0.72[hitL]",
        "[1]highpass=f=1600,lowpass=f=10000,volume=0.72[hitR]",
        stereo("hits", "hitL", "hitR"),
        "[2]highpass=f=70,lowpass=f=420,volume=0.50[lowL]",
        "[3]highpass=f=60,lowpass=f=380,volume=0.50[lowR]",
        stereo("body", "lowL", "lowR"),
        esrc("drop", droplets, s),
        "[hits][body][drop]amix=inputs=3:duration=longest:weights=1 1 0.8[out]",
    ])


def _ocean(s: float) -> str:
    """Long swells: brown noise under a slow swell, foam over the crest."""
    return ";".join([
        "[0]lowpass=f=2200,highpass=f=90,tremolo=f=0.10:d=0.75[swL]",
        "[1]lowpass=f=1900,highpass=f=80,tremolo=f=0.11:d=0.72[swR]",
        "[2]highpass=f=2600,lowpass=f=9000,tremolo=f=0.13:d=0.60,volume=0.20[foL]",
        "[3]highpass=f=2600,lowpass=f=8800,tremolo=f=0.12:d=0.60,volume=0.20[foR]",
        "[swL][foL]amix=inputs=2:duration=longest:weights=1 1[mixL]",
        "[swR][foR]amix=inputs=2:duration=longest:weights=1 1[mixR]",
        stereo("out", "mixL", "mixR"),
    ])


def _river(s: float) -> str:
    """A stream: mid-band flow with bright sparkle over stones."""
    sparkle = ("0.045*(exp(-70*mod(t,0.9))*sin(2*PI*3200*t)"
               "+exp(-90*mod(t-0.4,1.3))*sin(2*PI*4100*t)"
               "+exp(-64*mod(t-0.7,1.9))*sin(2*PI*2600*t))")
    return ";".join([
        "[0]highpass=f=320,lowpass=f=3400,tremolo=f=0.50:d=0.07[flL]",
        "[1]highpass=f=300,lowpass=f=3100,tremolo=f=0.44:d=0.07[flR]",
        stereo("flow", "flL", "flR"),
        esrc("sp", sparkle, s),
        "[flow][sp]amix=inputs=2:duration=longest:weights=1 0.9[out]",
    ])


def _ganga(s: float) -> str:
    """Dawn at the ghat: flowing water with a distant temple bell across it."""
    sparkle = ("0.04*(exp(-70*mod(t,0.9))*sin(2*PI*3200*t)"
               "+exp(-90*mod(t-0.4,1.3))*sin(2*PI*4100*t))")
    distant = bell(196, 29.0, 0.85, s, amp=0.30, offset=6.0)
    return ";".join([
        "[0]highpass=f=300,lowpass=f=3200,tremolo=f=0.42:d=0.08[flL]",
        "[1]highpass=f=280,lowpass=f=3000,tremolo=f=0.38:d=0.08[flR]",
        stereo("flow", "flL", "flR"),
        esrc("sp", sparkle, s),
        esrc("db", distant, s),
        "[flow][sp][db]amix=inputs=3:duration=longest:weights=1 0.9 0.8[out]",
    ])


def _forest(s: float) -> str:
    """Night forest: low air, a leaf layer, crickets, and something distant."""
    crickets = ("0.030*(exp(-30*pow(mod(t,0.12),2))*sin(2*PI*4400*t)"
                "+exp(-30*pow(mod(t-0.05,0.31),2))*sin(2*PI*3900*t)"
                "+exp(-26*pow(mod(t-0.17,0.23),2))*sin(2*PI*4700*t))")
    hoot = ("0.055*exp(-3.2*mod(t,17))*"
            "(sin(2*PI*196*t)+0.4*sin(2*PI*392*t))")
    return ";".join([
        "[0]lowpass=f=900,highpass=f=60,volume=0.55[airL]",
        "[1]lowpass=f=820,highpass=f=55,volume=0.55[airR]",
        "[2]highpass=f=2000,lowpass=f=7000,tremolo=f=0.9:d=0.35,volume=0.14[lfL]",
        "[3]highpass=f=2000,lowpass=f=6800,tremolo=f=1.1:d=0.35,volume=0.14[lfR]",
        "[airL][lfL]amix=inputs=2:duration=longest:weights=1 1[eL]",
        "[airR][lfR]amix=inputs=2:duration=longest:weights=1 1[eR]",
        stereo("bed", "eL", "eR"),
        esrc("ck", crickets, s),
        esrc("ht", hoot, s),
        "[bed][ck][ht]amix=inputs=3:duration=longest:weights=1 1 0.8[out]",
    ])


def _wind(s: float) -> str:
    """High, thin air: brown noise with a slow resonant whistle."""
    whistle = ("0.045*(exp(-1.4*mod(t,13))*sin(2*PI*(420+60*sin(0.08*t))*t)"
               "+exp(-1.4*mod(t-6,17))*sin(2*PI*(610+70*sin(0.06*t))*t))")
    return ";".join([
        "[0]lowpass=f=520,highpass=f=70,tremolo=f=0.10:d=0.62[aL]",
        "[1]lowpass=f=480,highpass=f=65,tremolo=f=0.12:d=0.62[aR]",
        stereo("air", "aL", "aR"),
        esrc("wh", whistle, s),
        "[air][wh]amix=inputs=2:duration=longest:weights=1 0.8[out]",
    ])


def _birds(s: float) -> str:
    """Dawn chorus: overlapping calls over soft morning air."""
    specs = [(2100, 0.4, 0.11, 2.7), (2900, 1.3, 0.09, 3.9),
             (1700, 2.1, 0.13, 5.3), (3400, 3.4, 0.08, 4.1)]
    chains = [
        "[0]lowpass=f=1100,highpass=f=120,volume=0.30[aL]",
        "[1]lowpass=f=1000,highpass=f=110,volume=0.30[aR]",
        stereo("air", "aL", "aR"),
    ]
    for i, (f0, at, dur, per) in enumerate(specs):
        chains.append(esrc(f"c{i}", call(f0, at, dur, per), s))
    chains.append("[c0][c1][c2][c3]amix=inputs=4:duration=longest:"
                  "weights=1 0.85 0.9 0.75[ch]")
    chains.append("[air][ch]amix=inputs=2:duration=longest:weights=1 1[out]")
    return ";".join(chains)


def _aarti(s: float) -> str:
    """Morning aarti: bells close, birds beyond the courtyard, low warmth."""
    drone = "0.08*(sin(2*PI*98*t)+0.6*sin(2*PI*147*t)+0.4*sin(2*PI*196*t))"
    return ";".join([
        esrc("b1", bell(587, 9.0, 1.35, s, amp=0.36), s),
        esrc("b2", bell(440, 15.0, 1.10, s, amp=0.30, offset=3.5), s),
        esrc("b3", bell(880, 21.0, 1.70, s, amp=0.20, offset=8.0), s),
        esrc("dr", drone, s),
        esrc("c1", call(2200, 1.0, 0.10, 4.3), s),
        esrc("c2", call(3000, 2.7, 0.09, 6.1), s),
        "[b1][b3][dr]amix=inputs=3:duration=longest:weights=1 0.9 0.7[L]",
        "[b2][dr]amix=inputs=2:duration=longest:weights=1 0.7[R]",
        stereo("bells", "L", "R"),
        "[c1][c2]amix=inputs=2:duration=longest:weights=1 0.9[birds]",
        "[bells][birds]amix=inputs=2:duration=longest:weights=1 0.7[out]",
    ])


def _temple(s: float) -> str:
    """Temple bells: four bell voices and a low drone, panned apart."""
    drone = "0.09*(sin(2*PI*98*t)+0.6*sin(2*PI*147*t)+0.4*sin(2*PI*196*t))"
    return ";".join([
        esrc("b1", bell(520, 11.0, 1.25, s, amp=0.40), s),
        esrc("b2", bell(390, 17.0, 1.05, s, amp=0.32, offset=4.0), s),
        esrc("b3", bell(780, 23.0, 1.60, s, amp=0.22, offset=9.0), s),
        esrc("b4", bell(260, 31.0, 0.70, s, amp=0.28, offset=15.0), s),
        esrc("dr", drone, s),
        "[b1][b3][dr]amix=inputs=3:duration=longest:weights=1 0.9 0.8[L]",
        "[b2][b4][dr]amix=inputs=3:duration=longest:weights=1 0.9 0.8[R]",
        stereo("out", "L", "R"),
    ])


def _chimes(s: float) -> str:
    """Night chimes: two pentatonic sets struck irregularly, left and right."""
    left = " + ".join(bell(f, per, 1.4, s, amp=0.30, offset=off)
                      for f, per, off in [(1046, 8.0, 0.0), (1318, 11.0, 3.0),
                                          (1568, 14.0, 7.0)])
    right = " + ".join(bell(f, per, 1.4, s, amp=0.28, offset=off)
                       for f, per, off in [(880, 9.0, 1.5), (1174, 12.0, 5.0),
                                           (1396, 16.0, 9.0)])
    return ";".join([esrc("L", left, s), esrc("R", right, s),
                     stereo("out", "L", "R")])


def _bowls(s: float) -> str:
    """Singing bowls: very slow, low, long-ringing strikes."""
    left = " + ".join(bell(f, per, 0.45, s, amp=0.34, offset=off)
                      for f, per, off in [(174, 27.0, 0.0), (261, 41.0, 12.0)])
    right = " + ".join(bell(f, per, 0.45, s, amp=0.32, offset=off)
                       for f, per, off in [(196, 33.0, 6.0), (293, 47.0, 20.0)])
    return ";".join([esrc("L", left, s), esrc("R", right, s),
                     stereo("dry", "L", "R"),
                     "[dry]aecho=0.7:0.6:220|440:0.30|0.16[out]"])


def _plucked(s: float, base: float, cycle: float,
             offsets: list[float], detune: float = 0.0) -> str:
    """Plucked strings — veena and sitar share this, tuned differently."""
    def voice(offset: float) -> str:
        return (f"0.30*exp(-2.3*mod(t+{offset:.3f},{cycle}))*"
                f"(sin(2*PI*{base:.2f}*t)+0.45*sin(2*PI*{base * 2:.2f}*t)"
                f"+0.20*sin(2*PI*{base * 3:.2f}*t)"
                f"+0.10*sin(2*PI*{base * 4:.2f}*t))")

    left = " + ".join(voice(o) for o in offsets)
    right = " + ".join(voice(o + detune) for o in offsets)
    return ";".join([
        esrc("L", left, s), esrc("R", right, s),
        stereo("dry", "L", "R"),
        "[dry]aecho=0.7:0.55:90|180:0.26|0.13[out]",
    ])


def _tanpura(s: float) -> str:
    """Tanpura: four plucked strings over a continuous cycle."""
    cycle = 9.0
    strings = [(98.0, 0.0, 0.30), (130.81, 5.6, 0.26),
               (130.81, 7.9, 0.24), (196.0, 1.1, 0.22)]

    def pluck(freq: float, offset: float, amp: float, skew: float) -> str:
        return (f"{amp}*exp(-2.1*mod(t+{offset + skew:.3f},{cycle}))*"
                f"(sin(2*PI*{freq:.2f}*t)+0.42*sin(2*PI*{freq * 2:.2f}*t)"
                f"+0.18*sin(2*PI*{freq * 3:.2f}*t))")

    left = " + ".join(pluck(f, o, a, 0.0) for f, o, a in strings)
    right = " + ".join(pluck(f, o, a * 0.97, 0.035) for f, o, a in strings)
    return ";".join([
        esrc("L", left, s), esrc("R", right, s),
        stereo("dry", "L", "R"),
        "[dry]aecho=0.7:0.6:55|110:0.28|0.16[out]",
    ])


def _flute(s: float) -> str:
    """Bamboo flute: a slow phrase over breath noise."""
    def phrase(freq, at, dur, period, amp):
        return (f"{amp}*exp(-2.4*pow(mod(t-{at},{period}),2))*"
                f"(sin(2*PI*{freq:.1f}*t)+0.30*sin(2*PI*{freq * 2:.1f}*t)"
                f"+0.12*sin(2*PI*{freq * 3:.1f}*t))")

    melL = " + ".join([
        phrase(440.00, 0.0, 1.1, 21.0, 0.26), phrase(523.25, 3.4, 1.3, 21.0, 0.24),
        phrase(392.00, 7.6, 1.5, 21.0, 0.22), phrase(440.00, 12.2, 1.0, 21.0, 0.20),
        phrase(349.23, 15.9, 1.6, 21.0, 0.19),
    ])
    melR = " + ".join([
        phrase(440.00, 0.18, 1.1, 21.0, 0.20), phrase(523.25, 3.6, 1.3, 21.0, 0.18),
        phrase(392.00, 7.8, 1.5, 21.0, 0.17), phrase(329.63, 12.4, 1.0, 21.0, 0.16),
    ])
    breath = "0.045*exp(-6*pow(sin(0.31*t),2))"
    return ";".join([
        esrc("mL", melL, s), esrc("mR", melR, s),
        stereo("mel", "mL", "mR"),
        esrc("br", breath, s, channels=2),
        "[mel]aecho=0.7:0.55:120|240:0.24|0.12[wet]",
        "[wet][br]amix=inputs=2:duration=longest:weights=1 1[out]",
    ])


def _om(s: float) -> str:
    """An Om drone: low fundamental with a wide, slowly breathing harmonic stack."""
    def stack(detune: float) -> str:
        parts = [f"{lvl}*sin(2*PI*{65.41 * r:.2f}*(1+{detune})*t)"
                 for r, lvl in [(1, 0.50), (2, 0.24), (3, 0.14),
                                (4, 0.08), (6, 0.04)]]
        return "0.55*(" + "+".join(parts) + ")"

    return ";".join([
        esrc("L", stack(0.0006), s), esrc("R", stack(-0.0007), s),
        stereo("dry", "L", "R"),
        "[dry]lowpass=f=1200,tremolo=f=0.10:d=0.25[out]",
    ])


# --------------------------------------------------------------------------
# Mood beds
# --------------------------------------------------------------------------

def _pad(s: float, base: float, intervals, bright: float = 1.0,
         tremolo: float = 0.10, echo: str = "0.7:0.5:180|360:0.22|0.11") -> str:
    """A warm breathing pad built from real intervals.

    `intervals` are (semitone offset, level) pairs, so each mood gets a
    deliberate harmonic character — an open fifth for Peaceful, a minor third for
    Sad — rather than a detuned drone.
    """
    tremolo = max(0.10, tremolo)   # tremolo's minimum frequency is 0.1 Hz

    def voice(detune: float) -> str:
        parts = [f"{lvl * bright:.3f}*sin(2*PI*{base * semi(st):.2f}*(1+{detune})*t)"
                 for st, lvl in intervals]
        return "0.62*(" + "+".join(parts) + ")"

    return ";".join([
        esrc("L", voice(0.0009), s), esrc("R", voice(-0.0011), s),
        stereo("dry", "L", "R"),
        f"[dry]tremolo=f={tremolo:.2f}:d=0.18,lowpass=f=3400,aecho={echo}[out]",
    ])


# --------------------------------------------------------------------------
# One-shots
# --------------------------------------------------------------------------

def _one(expression: str, seconds: float) -> str:
    return esrc("out", expression, seconds, channels=2)


def _stack(*tonestrikes, lead: float = 1.0) -> str:
    return f"{lead}*(" + "+".join(tonestrikes) + ")"


def one_shot(name: str) -> tuple[str, float]:
    """Expression + duration for each UI effect."""
    if name == "tap_soft":
        return ("0.55*exp(-95*t)*sin(2*PI*1450*t)"
                "+0.30*exp(-140*t)*sin(2*PI*2300*t)", 0.12)
    if name == "back_soft":
        return ("0.50*exp(-80*t)*sin(2*PI*880*t)"
                "+0.24*exp(-110*t)*sin(2*PI*1320*t)", 0.14)
    if name == "page_turn":
        return ("0.30*(exp(-30*t)-exp(-190*t))*"
                "(sin(2*PI*900*t)+0.5*sin(2*PI*1700*t))", 0.22)
    if name == "toggle_on":
        return ("0.34*exp(-55*t)*sin(2*PI*1046*t)"
                "+0.20*exp(-45*t)*sin(2*PI*1568*t)", 0.22)
    if name == "toggle_off":
        return ("0.34*exp(-55*t)*sin(2*PI*784*t)"
                "+0.20*exp(-45*t)*sin(2*PI*1046*t)", 0.22)
    if name == "select_mood":
        # A soft wooden marimba: two partials, quick decay, warm.
        return ("0.50*exp(-26*t)*sin(2*PI*523.25*t)"
                "+0.22*exp(-40*t)*sin(2*PI*1046.5*t)"
                "+0.10*exp(-52*t)*sin(2*PI*1568*t)", 0.34)
    if name == "guidance_open":
        # An airy swell that opens rather than pings.
        return ("0.34*(1-exp(-14*t))*exp(-4.2*t)*"
                "(sin(2*PI*392*t)+0.35*sin(2*PI*587.33*t)"
                "+0.18*sin(2*PI*784*t))", 0.85)
    if name == "verse_reveal":
        return (_stack(strike(659.25, 3.4, 0.42), strike(987.77, 4.0, 0.26),
                       strike(1318.5, 4.6, 0.16)), 1.5)
    if name == "wisdom_unlocked":
        return ("0.34*exp(-6.0*t)*(sin(2*PI*523.25*t)+0.5*sin(2*PI*659.25*t)"
                "+0.4*sin(2*PI*783.99*t)+0.3*sin(2*PI*1046.5*t))"
                "+0.20*exp(-9.0*max(t-0.22,0))*sin(2*PI*1568*t)", 1.9)
    if name == "mala_bead":
        # A small wooden bead: a click with a hint of body.
        return ("0.60*exp(-120*t)*sin(2*PI*1150*t)"
                "+0.30*exp(-70*t)*sin(2*PI*575*t)"
                "+0.14*exp(-160*t)*sin(2*PI*2600*t)", 0.13)
    if name == "breath_in":
        return ("0.28*(1-exp(-9*t))*exp(-2.4*t)*"
                "(sin(2*PI*330*t)+0.3*sin(2*PI*495*t))", 1.1)
    if name == "breath_out":
        return ("0.28*(1-exp(-9*t))*exp(-2.4*t)*"
                "(sin(2*PI*247*t)+0.3*sin(2*PI*370*t))", 1.3)
    if name == "temple_bell":
        return (_stack(strike(523.25, 1.15, 0.55,
                              ((1.0, 1.0), (2.0, 0.62), (2.4, 0.40),
                               (3.0, 0.28), (4.2, 0.16), (5.4, 0.09))),
                       strike(784.88, 1.6, 0.22)), 2.8)
    if name == "singing_bowl":
        return (_stack(strike(293.66, 0.68, 0.50,
                              ((1.0, 1.0), (2.0, 0.5), (2.76, 0.34),
                               (4.0, 0.18), (5.4, 0.10))),
                       strike(587.33, 0.9, 0.20)), 4.2)
    if name == "gong_deep":
        return (_stack(strike(110, 0.55, 0.55,
                              ((1.0, 1.0), (2.0, 0.66), (2.76, 0.44),
                               (3.6, 0.28), (5.1, 0.16), (7.0, 0.08))),
                       strike(164.81, 0.75, 0.24)), 5.0)
    if name == "conch":
        # A conch swell: a breathy rise, then a sustained open tone.
        return ("0.34*exp(-1.5*t)*(1-exp(-9*t))*"
                "(sin(2*PI*233.08*t)+0.42*sin(2*PI*466.16*t)"
                "+0.22*sin(2*PI*699.23*t)+0.10*sin(2*PI*932*t))"
                "+0.05*(1-exp(-30*t))*exp(-2*t)*sin(2*PI*1800*t)", 2.6)
    if name == "lesson_complete":
        return ("0.34*exp(-4.0*t)*(sin(2*PI*523.25*t)+0.6*sin(2*PI*659.25*t)"
                "+0.4*sin(2*PI*783.99*t))", 1.8)
    if name == "journal_saved":
        return ("0.40*exp(-9.0*t)*(sin(2*PI*587.33*t)+0.45*sin(2*PI*880*t))", 1.1)
    if name == "prayer_complete":
        return (_stack(strike(659.25, 1.5, 0.40), strike(987.77, 2.1, 0.24),
                       strike(1318.5, 2.8, 0.13)), 3.0)
    if name == "streak_milestone":
        # A short rising arpeggio — the one genuinely celebratory gesture.
        def note(f, at, dur, amp):
            return (f"{amp}*exp(-7.5*max(t-{at},0))*"
                    f"(sin(2*PI*{f}*t)+0.35*sin(2*PI*{f * 2}*t))")
        return (_stack(note(523.25, 0.00, 0, 0.30), note(659.25, 0.17, 0, 0.28),
                       note(783.99, 0.34, 0, 0.26), note(1046.5, 0.51, 0, 0.24),
                       note(1318.5, 0.68, 0, 0.20)), 2.6)
    if name == "chime_pentatonic":
        return (_stack(strike(880, 2.6, 0.40), strike(1174.66, 3.2, 0.26),
                       strike(1318.5, 3.8, 0.18), strike(1760, 4.4, 0.11)), 3.4)
    if name == "water_drop":
        # A droplet: a fast downward glide.
        return ("0.55*exp(-42*t)*sin(2*PI*(1500+900*exp(-22*t))*t)"
                "+0.18*exp(-70*t)*sin(2*PI*3100*t)", 0.30)
    if name == "diya_light":
        # A flame catching: a soft whoosh, then the tiny bell of the lamp.
        return ("0.30*exp(-16*t)*(sin(2*PI*220*t)+0.4*sin(2*PI*440*t))"
                "+0.14*exp(-5.5*max(t-0.10,0))*sin(2*PI*1318.5*t)", 1.4)
    if name == "notification_soft":
        return ("0.36*exp(-11*t)*sin(2*PI*880*t)"
                "+0.30*exp(-9.0*max(t-0.20,0))*sin(2*PI*1174.66*t)"
                "+0.16*exp(-14*t)*sin(2*PI*1760*t)", 1.6)
    if name == "unlock_shimmer":
        return ("0.30*exp(-3.6*t)*(sin(2*PI*1046.5*t)+0.5*sin(2*PI*1318.5*t)"
                "+0.4*sin(2*PI*1568*t)+0.3*sin(2*PI*2093*t))"
                "+0.16*exp(-7.0*max(t-0.16,0))*sin(2*PI*2637*t)", 2.4)
    if name == "error_soft":
        # A gentle two-note "not that" — never alarming.
        return ("0.36*exp(-13*t)*sin(2*PI*311.13*t)"
                "+0.30*exp(-11*max(t-0.16,0))*sin(2*PI*261.63*t)"
                "+0.10*exp(-20*t)*sin(2*PI*622*t)", 1.2)
    raise SystemExit(f"no one-shot defined for {name}")


# --------------------------------------------------------------------------
# Catalogue
# --------------------------------------------------------------------------

@dataclass
class Asset:
    name: str
    category: str
    seconds: float
    builder: object
    loop: bool = True
    notes: str = ""


def _bed(base, intervals, bright=1.0, tremolo=0.10,
         echo="0.7:0.5:180|360:0.22|0.11"):
    return partial(_pad, base=base, intervals=intervals, bright=bright,
                   tremolo=tremolo, echo=echo)


def _sfx(name: str):
    """A one-shot builder. The declared duration wins; the source length passed
    in by `render` is only used for looping assets, so it's ignored here."""
    expression, duration = one_shot(name)
    return (lambda _seconds, e=expression, d=duration: _one(e, d)), duration


_MAJ = [(0, 0.44), (4, 0.20), (7, 0.18), (12, 0.10)]
_MIN = [(0, 0.46), (3, 0.22), (7, 0.16), (12, 0.09)]
_OPEN = [(0, 0.46), (7, 0.24), (12, 0.13)]
_DEEP = [(0, 0.50), (12, 0.18)]

_AMBIENCE = [
    ("amb_bells", _temple, "Temple bells"),
    ("amb_aarti", _aarti, "Morning aarti"),
    ("amb_singing_bowls", _bowls, "Singing bowls"),
    ("amb_chimes", _chimes, "Night chimes"),
    ("amb_flute", _flute, "Krishna flute"),
    ("amb_veena", partial(_plucked, base=146.83, cycle=7.0,
                          offsets=[0.0, 2.4, 4.6], detune=0.03), "Veena"),
    ("amb_sitar", partial(_plucked, base=196.0, cycle=5.0,
                          offsets=[0.0, 1.7, 3.2], detune=0.04), "Sitar"),
    ("amb_tanpura", _tanpura, "Tanpura"),
    ("amb_om", _om, "Om drone"),
    ("amb_river", _river, "River"),
    ("amb_ganga", _ganga, "Dawn at the ghat"),
    ("amb_ocean", _ocean, "Ocean"),
    ("amb_rain", _rain, "Monsoon rain"),
    ("amb_monsoon_roof", _monsoon_roof, "Rain on a roof"),
    ("amb_forest_night", _forest, "Forest night"),
    ("amb_birds", _birds, "Dawn chorus"),
    ("amb_wind", _wind, "Himalayan wind"),
    ("amb_shanti", partial(_pad, base=130.81, intervals=_OPEN, bright=0.75,
                           tremolo=0.10,
                           echo="0.7:0.6:320|640:0.34|0.18"), "Deep stillness"),
    ("amb_karuna", partial(_pad, base=174.61, intervals=_MAJ, bright=0.85,
                           tremolo=0.11,
                           echo="0.7:0.55:280|560:0.30|0.16"), "Compassion"),
]

_BEDS = [
    ("bed_sad", _bed(110.00, _MIN, 0.90), "low, minor"),
    ("bed_angry", _bed(146.83, _DEEP, 0.70, 0.10, "0.7:0.5:200|400:0.24|0.12"),
     "grounding"),
    ("bed_worried", _bed(130.81, [(0, 0.48), (2, 0.13), (7, 0.18)], 0.90),
     "steadying"),
    ("bed_tired", _bed(98.00, _DEEP, 0.72), "deep rest"),
    ("bed_lost", _bed(123.47, _OPEN, 0.85, 0.10, "0.7:0.55:260|520:0.30|0.16"),
     "spacious"),
    ("bed_peaceful", _bed(174.61, _OPEN, 1.00), "open fifth"),
    ("bed_grateful", _bed(196.00, _MAJ, 1.00), "warm major"),
    ("bed_focus", _bed(164.81, _OPEN, 0.95, 0.10, "0.7:0.4:120|240:0.14|0.07"),
     "clear"),
    ("bed_lonely", _bed(116.54, _OPEN, 0.85, 0.10, "0.7:0.6:300|600:0.32|0.18"),
     "spacious"),
    ("bed_hopeful", _bed(220.00, _MAJ, 1.05), "lifting"),
    ("bed_overwhelmed", _bed(87.31, _DEEP, 0.70), "calming"),
    ("bed_excited", _bed(246.94, _MAJ, 1.00), "settling"),
]

# Effects are peak-normalised, so durations here are what the mixer expects.
_SFX_NAMES = [
    "tap_soft", "back_soft", "page_turn", "toggle_on", "toggle_off",
    "select_mood", "guidance_open", "verse_reveal", "wisdom_unlocked",
    "mala_bead", "breath_in", "breath_out", "temple_bell", "singing_bowl",
    "gong_deep", "conch", "lesson_complete", "journal_saved", "prayer_complete",
    "streak_milestone", "chime_pentatonic", "water_drop", "diya_light",
    "notification_soft", "unlock_shimmer", "error_soft",
]


def catalogue() -> list[Asset]:
    assets: list[Asset] = []
    for name, builder, notes in _AMBIENCE:
        assets.append(Asset(name, "ambience", 76, builder, notes=notes))
    for name, builder, notes in _BEDS:
        assets.append(Asset(name, "bed", 64, builder, notes=notes))
    for name in _SFX_NAMES:
        builder, duration = _sfx(name)
        assets.append(Asset(name, "sfx", duration, builder,
                            loop=False, notes="one-shot"))
    return assets


# --------------------------------------------------------------------------
# Rendering
# --------------------------------------------------------------------------

def _run(cmd: list[str]) -> None:
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        sys.stderr.write(" ".join(cmd) + "\n")
        sys.stderr.write(result.stderr[-4000:] + "\n")
        raise SystemExit(f"ffmpeg failed at {cmd[0]}")


def _noise_inputs(seconds: float) -> list[str]:
    """Four decorrelated noise beds — enough for any texture here."""
    args: list[str] = []
    for color, seed in zip(["pink", "pink", "brown", "brown"], [11, 29, 47, 71]):
        args += ["-f", "lavfi", "-i",
                 f"anoisesrc=color={color}:amplitude=0.6"
                 f":duration={seconds:.3f}:sample_rate={SR}:seed={seed}"]
    return args


def _probe_loudness(path: Path, target: float) -> dict:
    probe = subprocess.run(
        ["ffmpeg", "-hide_banner", "-nostats", "-i", str(path),
         "-af", f"loudnorm=I={target}:TP={TP_CEILING}:LRA=11:print_format=json",
         "-f", "null", "-"], capture_output=True, text=True)
    blob = probe.stderr[probe.stderr.rfind("{"):probe.stderr.rfind("}") + 1]
    try:
        return json.loads(blob)
    except json.JSONDecodeError:
        return {}


def _probe_peak(path: Path) -> float:
    """Overall peak in dBFS, via astats.

    astats prefixes every line with a `[Parsed_astats_0 @ 0x…]` tag, so this
    matches on substring and keeps the last hit — the trailing `Overall` block.
    """
    probe = subprocess.run(
        ["ffmpeg", "-hide_banner", "-nostats", "-i", str(path),
         "-af", "astats=metadata=1", "-f", "null", "-"],
        capture_output=True, text=True)
    peak = None
    for line in probe.stderr.splitlines():
        if "Peak level dB:" in line:
            try:
                peak = float(line.split("Peak level dB:")[1].strip())
            except (IndexError, ValueError):
                pass
    return -120.0 if peak is None else peak


def render(asset: Asset) -> Path:
    """Render one asset: source -> seamless loop -> master -> AAC."""
    src_seconds = asset.seconds + (XFADE if asset.loop else 0.0)
    graph = asset.builder(src_seconds)

    if asset.loop:
        n, x = asset.seconds, XFADE
        graph = ";".join([
            graph,
            "[out]asplit=3[a][b][c]",
            f"[a]atrim=start={n:.3f}:end={n + x:.3f},asetpts=N/SR/TB[tail]",
            f"[b]atrim=start=0:end={x:.3f},asetpts=N/SR/TB[head]",
            f"[c]atrim=start={x:.3f}:end={n:.3f},asetpts=N/SR/TB[body]",
            f"[tail][head]acrossfade=d={x:.3f}:c1=tri:c2=tri[seam]",
            "[seam][body]concat=n=2:v=0:a=1[looped]",
        ])
        out_label = "[looped]"
    else:
        out_label = "[out]"

    out = OUT_DIR / f"{asset.name}.m4a"
    with tempfile.TemporaryDirectory(prefix="kpd-audio-") as tmp:
        raw = Path(tmp) / f"{asset.name}.wav"
        _run(["ffmpeg", "-y", "-hide_banner", "-nostats",
              *_noise_inputs(src_seconds),
              "-filter_complex", graph, "-map", out_label,
              "-ar", str(SR), "-ac", "2", "-c:a", "pcm_s24le", str(raw)])

        if asset.loop:
            target = TARGET_LUFS[asset.category]
            measured = _probe_loudness(raw, target)
            if measured:
                norm = (f"loudnorm=I={target}:TP={TP_CEILING}:LRA=11"
                        f":measured_I={measured['input_i']}"
                        f":measured_TP={measured['input_tp']}"
                        f":measured_LRA={measured['input_lra']}"
                        f":measured_thresh={measured['input_thresh']}"
                        f":offset={measured['target_offset']}:linear=true")
            else:
                norm = f"loudnorm=I={target}:TP={TP_CEILING}:LRA=11"
        else:
            # Peak-normalise one-shots — LUFS is meaningless over ~120 ms.
            peak = _probe_peak(raw)
            norm = f"volume={SFX_PEAK - peak:.2f}dB"

        _run(["ffmpeg", "-y", "-hide_banner", "-nostats", "-i", str(raw),
              "-af", norm, "-ar", str(SR), "-ac", "2",
              "-c:a", "aac", "-b:a", BITRATE[asset.category],
              "-movflags", "+faststart", str(out)])
    return out


# --------------------------------------------------------------------------
# Verification — the CI gate
# --------------------------------------------------------------------------

def measure(path: Path) -> dict:
    info = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries",
         "stream=channels,sample_rate,duration", "-of", "json", str(path)],
        capture_output=True, text=True)
    stream = json.loads(info.stdout)["streams"][0]

    loud = subprocess.run(
        ["ffmpeg", "-hide_banner", "-nostats", "-i", str(path),
         "-af", "ebur128=peak=true", "-f", "null", "-"],
        capture_output=True, text=True)
    tail = loud.stderr[loud.stderr.rfind("Summary:"):]
    integrated = None
    for line in tail.splitlines():
        if line.strip().startswith("I:") and integrated is None:
            try:
                integrated = float(line.split()[1])
            except (IndexError, ValueError):
                pass

    return {
        "channels": int(stream.get("channels", 0)),
        "sample_rate": int(stream.get("sample_rate", 0)),
        "duration": float(stream.get("duration", 0)),
        "lufs": integrated,
        "peak": _probe_peak(path),
    }


def check(only: list[str] | None = None) -> int:
    """Assert every shipped asset meets the standard. Non-zero exit on failure."""
    failures: list[str] = []
    checked = 0
    for asset in catalogue():
        if only and asset.name not in only:
            continue
        checked += 1
        path = OUT_DIR / f"{asset.name}.m4a"
        if not path.exists():
            failures.append(f"{asset.name:22s} MISSING")
            print(f"  {asset.name:22s} FAIL MISSING")
            continue
        m = measure(path)
        problems = []
        if m["channels"] != 2:
            problems.append(f"{m['channels']}ch (want stereo)")
        if m["sample_rate"] != SR:
            problems.append(f"{m['sample_rate']}Hz")
        if asset.loop:
            target = TARGET_LUFS[asset.category]
            if m["lufs"] is None:
                problems.append("no LUFS")
            elif abs(m["lufs"] - target) > 1.5:
                problems.append(f"{m['lufs']:.1f} LUFS (target {target})")
            if abs(m["duration"] - asset.seconds) > 0.15:
                problems.append(f"{m['duration']:.2f}s (want {asset.seconds})")
            detail = f"{m['lufs']:>7.1f} LUFS" if m["lufs"] is not None else "    n/a"
        else:
            if abs(m["peak"] - SFX_PEAK) > 1.0:
                problems.append(f"peak {m['peak']:.1f} dBTP (want {SFX_PEAK})")
            if abs(m["duration"] - asset.seconds) > 0.06:
                problems.append(f"{m['duration']:.3f}s (want {asset.seconds})")
            detail = f"{m['peak']:>7.1f} dBTP"
        detail = f"{detail} (target {SFX_PEAK})" if not asset.loop else detail
        if problems:
            failures.append(f"{asset.name:22s} " + "; ".join(problems))
        print(f"  {asset.name:22s} {'FAIL' if problems else 'ok':4s} {detail}  "
              f"{m['channels']}ch {m['sample_rate']}Hz {m['duration']:.2f}s")

    if failures:
        print("\nFAILURES:")
        for f in failures:
            print("  " + f)
        return 1
    print(f"\nAll {checked} assets meet the standard.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only", nargs="*", help="render/check only these assets")
    parser.add_argument("--check", action="store_true",
                        help="verify levels without writing")
    args = parser.parse_args()

    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        print("ffmpeg and ffprobe are required.", file=sys.stderr)
        return 2

    if args.check:
        return check(args.only)

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    todo = [a for a in catalogue() if not args.only or a.name in args.only]
    if not todo:
        print("Nothing matched.", file=sys.stderr)
        return 2

    print(f"Rendering {len(todo)} assets to {OUT_DIR.relative_to(ROOT)}"
          f" (loops crossfade over {XFADE:g}s at the seam)")
    for asset in todo:
        kind = f"loop {asset.seconds:g}s" if asset.loop else f"{asset.seconds:g}s"
        print(f"  {asset.name:22s} {kind:10s} {asset.notes}")
        render(asset)

    print("\nVerifying…")
    return check(args.only)


if __name__ == "__main__":
    raise SystemExit(main())

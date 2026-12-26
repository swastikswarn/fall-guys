"""
Generates crisp, upbeat arcade/toy sound effects (.wav) for the Fall Guys Godot game
using pure Python standard library (wave, struct, math).
"""

import math
import os
import random
import struct
import wave

SFX_DIR = "/Users/swastik/Documents/fall guys/godot_project/assets/sfx"
os.makedirs(SFX_DIR, exist_ok=True)
SAMPLE_RATE = 44100


def write_wav(filename, samples):
    path = os.path.join(SFX_DIR, filename)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            clamped = max(-0.98, min(0.98, s))
            frames.extend(struct.pack("<h", int(clamped * 32767)))
        wf.writeframes(bytes(frames))


def synth_sweep(duration, f0, f1, amp=0.45, waveform="sine", decay=3.0):
    n = int(SAMPLE_RATE * duration)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        frac = i / max(1, n - 1)
        freq = f0 + (f1 - f0) * frac
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        env = math.exp(-decay * frac) * min(1.0, i / (SAMPLE_RATE * 0.008))
        if waveform == "sine":
            val = math.sin(phase)
        elif waveform == "tri":
            val = 2.0 * abs(2.0 * ((phase / (2.0 * math.pi)) % 1.0) - 1.0) - 1.0
        else:
            val = 0.6 * math.sin(phase) + 0.3 * math.sin(2.0 * phase)
        out.append(val * amp * env)
    return out


def synth_notes(notes, note_dur=0.11, amp=0.42):
    out = []
    for freq in notes:
        n = int(SAMPLE_RATE * note_dur)
        for i in range(n):
            t = i / SAMPLE_RATE
            frac = i / max(1, n - 1)
            env = math.exp(-3.2 * frac) * min(1.0, i / (SAMPLE_RATE * 0.006))
            val = 0.7 * math.sin(2 * math.pi * freq * t) + 0.25 * math.sin(4 * math.pi * freq * t)
            out.append(val * amp * env)
    return out


def main():
    # 1. Jump ("boop-up")
    write_wav("jump.wav", synth_sweep(0.16, 280, 680, amp=0.42, waveform="sine", decay=2.8))
    # 2. Dive ("whoosh-pop")
    write_wav("dive.wav", synth_sweep(0.20, 520, 190, amp=0.42, waveform="tri", decay=3.2))
    # 3. Bonk / Hammer Hit
    rng = random.Random(7)
    bonk = synth_sweep(0.22, 220, 75, amp=0.55, waveform="tri", decay=4.5)
    bonk = [b + (rng.uniform(-0.18, 0.18) * math.exp(-16.0 * (i / SAMPLE_RATE))) for i, b in enumerate(bonk)]
    write_wav("bonk.wav", bonk)
    # 4. Bounce Drum ("boing!")
    n = int(SAMPLE_RATE * 0.32)
    bounce = []
    ph = 0.0
    for i in range(n):
        frac = i / n
        f = 240 + 260 * math.sin(frac * math.pi * 2.5) + 180 * frac
        ph += 2 * math.pi * f / SAMPLE_RATE
        bounce.append(math.sin(ph) * 0.45 * math.exp(-3.0 * frac))
    write_wav("bounce.wav", bounce)
    # 5. Door Break
    door = synth_sweep(0.24, 340, 90, amp=0.50, waveform="tri", decay=4.0)
    door = [d + rng.uniform(-0.25, 0.25) * math.exp(-12.0 * (i / SAMPLE_RATE)) for i, d in enumerate(door)]
    write_wav("door_break.wav", door)
    # 6. Slime Splash
    splash = [rng.uniform(-0.35, 0.35) * math.exp(-5.0 * (i / SAMPLE_RATE)) + 0.25 * math.sin(2 * math.pi * (380 - 240 * (i / (SAMPLE_RATE * 0.3))) * (i / SAMPLE_RATE)) * math.exp(-4.0 * (i / SAMPLE_RATE)) for i in range(int(SAMPLE_RATE * 0.30))]
    write_wav("slime_splash.wav", splash)
    # 7. UI Click
    write_wav("ui_click.wav", synth_sweep(0.06, 620, 880, amp=0.30, waveform="sine", decay=4.5))
    # 8. Countdown Beep & Go Horn
    write_wav("countdown_beep.wav", synth_sweep(0.14, 523.25, 523.25, amp=0.40, waveform="sine", decay=2.5))
    write_wav("go_horn.wav", synth_notes([523.25, 659.25, 783.99, 1046.5], note_dur=0.09, amp=0.45))
    # 9. Win Fanfare
    write_wav("win_fanfare.wav", synth_notes([523.25, 659.25, 783.99, 1046.5, 783.99, 1046.5], note_dur=0.13, amp=0.48))

    # 10. Upbeat Lobby & Race Synth Music Loops (4 bars @ 128 BPM)
    beat = 60.0 / 128.0 / 2.0  # eighth note (~0.234s)
    lobby_mel = [523.25, 659.25, 783.99, 659.25, 587.33, 698.46, 880.00, 698.46,
                 523.25, 659.25, 783.99, 1046.5, 987.77, 880.00, 783.99, 659.25]
    lobby_bass = [130.81, 130.81, 174.61, 174.61, 146.83, 146.83, 196.00, 196.00] * 2
    write_wav("bgm_lobby.wav", synth_loop(lobby_mel, lobby_bass, beat, amp=0.16))

    race_mel = [523.25, 523.25, 659.25, 783.99, 880.00, 783.99, 659.25, 587.33,
                698.46, 698.46, 880.00, 987.77, 1046.5, 880.00, 783.99, 659.25]
    race_bass = [130.81, 261.63, 146.83, 293.66, 174.61, 349.23, 196.00, 392.00] * 2
    write_wav("bgm_race.wav", synth_loop(race_mel, race_bass, beat * 0.85, amp=0.16))
    print("Generated all .wav SFX + BGM in", SFX_DIR)


def synth_loop(melody, bass, step_dur, amp=0.16):
    out = []
    for idx, f_mel in enumerate(melody):
        f_bass = bass[idx % len(bass)]
        n = int(SAMPLE_RATE * step_dur)
        for i in range(n):
            t = i / SAMPLE_RATE
            frac = i / max(1, n - 1)
            env_m = math.exp(-3.4 * frac) * min(1.0, i / (SAMPLE_RATE * 0.008))
            env_b = math.exp(-2.2 * frac) * min(1.0, i / (SAMPLE_RATE * 0.008))
            lead = (0.65 * math.sin(2 * math.pi * f_mel * t) + 0.25 * math.sin(4 * math.pi * f_mel * t)) * env_m
            sub = math.sin(2 * math.pi * f_bass * t) * env_b
            out.append((lead * 0.6 + sub * 0.7) * amp)
    return out


if __name__ == "__main__":
    main()

"""Makes the sound effects of Dominion: one WAV file for each member of the DominionCue enum (44.1 kHz, 16 bit, mono), into
src/ProGriddle/Games/Dominion/Sounds. Standard library only. Every sound has its own seeded noise, so a run makes the same files again:
change a sound here and run it, never edit the files. From the repository root:

    python tools/gen-dominion-sounds.py

A file may be replaced by a recording of the same name and format (mono, 16 bit, 44.1 kHz), but then take it out of SOUNDS below, or the
next run writes over it."""
import math
import os
import random
import struct
import wave

RATE = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "src", "ProGriddle", "Games", "Dominion", "Sounds")
rnd = random.Random(0)


# ---------------------------------------------------------------- the pieces

def mix(into, part, at=0.0, gain=1.0):
    start = int(RATE * at)
    if len(into) < start + len(part):
        into.extend([0.0] * (start + len(part) - len(into)))
    for i, v in enumerate(part):
        into[start + i] += v * gain
    return into


def noise(seconds, attack, decay):
    return [rnd.uniform(-1, 1) * min(1.0, i / (RATE * attack + 1)) * math.exp(-i / (RATE * decay)) for i in range(int(RATE * seconds))]


def bandpass(data, centre_from, centre_to, q):
    """A state variable filter whose centre slides over the sound."""
    low = band = 0.0
    out = []
    for i, v in enumerate(data):
        centre = centre_from + (centre_to - centre_from) * i / max(len(data) - 1, 1)
        f = 2 * math.sin(math.pi * min(centre, RATE / 6) / RATE)
        low += f * band
        high = v - low - band / q
        band += f * high
        out.append(band / q)
    return out


def partials(seconds, parts, attack=0.001):
    """parts: (frequency, loudness, decay in seconds)."""
    n = int(RATE * seconds)
    out = [0.0] * n
    for freq, loud, decay in parts:
        phase = rnd.uniform(0, 2 * math.pi)
        for i in range(n):
            out[i] += loud * math.sin(phase + 2 * math.pi * freq * i / RATE) * math.exp(-i / (RATE * decay))
    ramp = max(int(RATE * attack), 1)
    for i in range(min(ramp, n)):
        out[i] *= i / ramp
    return out


def bell(freq, seconds=1.0, ring=0.34):
    return partials(seconds, [(freq, 1.0, ring), (freq * 2.0, 0.35, ring * 0.6), (freq * 3.01, 0.18, ring * 0.3),
                              (freq * 4.2, 0.08, ring * 0.15)], attack=0.004)


def horn(freq, seconds, swell=0.025):
    """A short brassy note: the harmonics of a saw wave, fewer of them the higher they are."""
    n = int(RATE * seconds)
    out = [0.0] * n
    for h in range(1, 9):
        for i in range(n):
            out[i] += math.sin(2 * math.pi * freq * h * i / RATE) / (h ** 1.25) * math.exp(-i / (RATE * seconds / (1 + 0.35 * h)))
    ramp = int(RATE * swell)
    for i in range(min(ramp, n)):
        out[i] *= i / ramp
    return out


def drum(freq, seconds=0.35):
    out = []
    n = int(RATE * seconds)
    phase = 0.0
    for i in range(n):
        phase += 2 * math.pi * freq * (1 + 0.8 * math.exp(-i / (RATE * 0.02))) / RATE
        out.append(math.sin(phase) * math.exp(-i / (RATE * 0.09)) * min(1.0, i / 60))
    return mix(out, bandpass(noise(0.05, 0.001, 0.012), 500, 300, 1.0), 0.0, 0.5)


def thump(at, into, gain=1.0):
    return mix(into, partials(0.09, [(145, 0.5, 0.018), (232, 0.25, 0.012)]), at, gain)


def strike(shift, seconds=0.45):
    """One coin ringing."""
    out = partials(seconds, [(2217 * shift, 1.0, 0.10), (3524 * shift, 0.6, 0.07), (3561 * shift, 0.4, 0.08),
                             (5395 * shift, 0.45, 0.045), (7480 * shift, 0.25, 0.025)])
    return mix(out, bandpass(noise(0.012, 0.0005, 0.002), 6500, 6500, 1.0), 0.0, 1.5)


def room(dry, wet):
    """A small room: a few damped echoes."""
    out = dry + [0.0] * int(RATE * 0.2)
    wetted = list(out)
    for delay, feedback in ((0.0297, 0.55), (0.0371, 0.5), (0.0411, 0.45), (0.0437, 0.4)):
        step = int(RATE * delay)
        line = [0.0] * len(out)
        damp = 0.0
        for i in range(step, len(out)):
            damp = 0.5 * damp + 0.5 * line[i - step]
            line[i] = out[i - step] + feedback * damp
        for i in range(len(out)):
            wetted[i] += wet * line[i] / 2
    return wetted


def finish(data, peak, wet):
    """Into the room, to the loudness asked for, with the quiet tail cut off and faded."""
    data = room(data, wet)
    top = max(abs(v) for v in data) or 1.0
    data = [v * peak / top for v in data]
    last = len(data) - 1
    while last > 0 and abs(data[last]) < 0.002:
        last -= 1
    data = data[:last + 1]
    fade = min(len(data), int(RATE * 0.008))
    for i in range(fade):
        data[-1 - i] *= i / fade
    return data


# ---------------------------------------------------------------- the sounds

def card_play(pitch):
    def make():
        out = mix([], bandpass(noise(0.11, 0.030, 0.045), 1800 * pitch, 4800 * pitch, 1.1), 0.0, 0.8)
        mix(out, bandpass(noise(0.05, 0.001, 0.007), 2600 * pitch, 2200 * pitch, 1.4), 0.085)
        return finish(thump(0.086, out), 0.55, 0.08)
    return make


def draw(pitch):
    def make():
        out = mix([], bandpass(noise(0.085, 0.018, 0.030), 2200 * pitch, 5200 * pitch, 1.2))
        mix(out, bandpass(noise(0.025, 0.001, 0.004), 3000 * pitch, 2600 * pitch, 1.4), 0.055, 0.6)
        return finish(out, 0.30, 0.06)
    return make


def coin(pitch):
    def make():
        out = mix([], strike(pitch))
        mix(out, strike(pitch * 1.057), 0.062, 0.7)
        return finish(out, 0.38, 0.12)
    return make


def discard():
    out = []
    for k, at in enumerate((0.0, 0.045, 0.085)):
        mix(out, bandpass(noise(0.09, 0.012, 0.028), 3200 - 500 * k, 1500, 1.0), at, 1.0 - 0.2 * k)
    return finish(thump(0.13, out, 0.5), 0.34, 0.08)


def shuffle():
    out = []
    at = 0.0
    for k in range(34):
        mix(out, bandpass(noise(0.030, 0.001, 0.0045), rnd.uniform(1700, 3600), 2400, 1.3), at, rnd.uniform(0.45, 1.0))
        at += 0.021 - 0.010 * math.sin(math.pi * k / 33) + rnd.uniform(-0.002, 0.002)
    mix(out, bandpass(noise(0.16, 0.05, 0.06), 1200, 3200, 0.9), at + 0.05, 0.45)
    thump(at + 0.21, out)
    mix(out, bandpass(noise(0.04, 0.001, 0.006), 2000, 1800, 1.3), at + 0.21, 0.8)
    return finish(out, 0.50, 0.08)


def trash():
    """Paper torn in two."""
    out = []
    at = 0.0
    while at < 0.28:
        mix(out, bandpass(noise(0.022, 0.001, 0.006), 4200 - 9000 * at, 1500, 0.9), at, rnd.uniform(0.35, 1.0))
        at += rnd.uniform(0.004, 0.012)
    mix(out, bandpass(noise(0.20, 0.004, 0.07), 1400, 500, 0.9), 0.27, 0.5)
    return finish(out, 0.48, 0.10)


def buy():
    out = []
    for at, pitch, loud in ((0.0, 0.92, 0.8), (0.055, 1.08, 0.7), (0.105, 0.99, 0.9)):
        mix(out, strike(pitch, 0.35), at, loud)
    mix(out, bell(1318.5, 0.5, 0.14), 0.14, 0.8)
    mix(out, bell(1975.5, 0.7, 0.18), 0.22, 0.7)
    return finish(out, 0.45, 0.16)


def gain():
    out = mix([], bandpass(noise(0.14, 0.060, 0.050), 1200, 3600, 1.1), 0.0, 0.8)
    thump(0.11, out, 0.8)
    mix(out, bell(880.0, 0.45, 0.13), 0.11, 0.25)
    return finish(out, 0.40, 0.12)


def curse():
    """A sour sinking pair of notes."""
    out = []
    for at, freq in ((0.0, 233.1), (0.2, 207.7)):
        mix(out, horn(freq, 0.55, 0.05), at, 0.7)
        mix(out, horn(freq * 1.028, 0.55, 0.05), at, 0.6)
    return finish(out, 0.40, 0.24)


def attack():
    """Two drums and a horn call."""
    out = mix([], drum(86))
    mix(out, drum(92), 0.13, 0.85)
    for freq, loud in ((220.0, 0.5), (261.6, 0.35), (329.6, 0.3)):
        mix(out, horn(freq, 0.5), 0.14, loud)
    return finish(out, 0.52, 0.18)


def blocked():
    """A blow on a shield."""
    out = partials(0.7, [(412, 1.0, 0.16), (637, 0.8, 0.12), (1093, 0.55, 0.09), (1741, 0.4, 0.06), (2689, 0.25, 0.035)])
    mix(out, bandpass(noise(0.03, 0.0005, 0.006), 3000, 1500, 1.0), 0.0, 1.8)
    thump(0.0, out, 1.4)
    return finish(out, 0.50, 0.16)


def pile_out():
    out = mix([], bell(392.0, 1.4, 0.45))
    mix(out, bell(293.7, 1.2, 0.40), 0.18, 0.7)
    return finish(out, 0.34, 0.24)


def your_turn():
    out = mix([], bell(659.26, 1.1, 0.34))
    mix(out, bell(987.77, 1.1, 0.34), 0.14)
    return finish(out, 0.36, 0.18)


def refused():
    """Two soft knocks on wood."""
    out = []
    for at, freq in ((0.0, 196), (0.095, 165)):
        mix(out, partials(0.09, [(freq, 1.0, 0.025), (freq * 2.76, 0.35, 0.012)]), at)
        mix(out, bandpass(noise(0.015, 0.0005, 0.003), 900, 700, 1.2), at, 0.7)
    return finish(out, 0.40, 0.06)


def click():
    out = partials(0.035, [(1250, 1.0, 0.006), (2900, 0.4, 0.003)])
    mix(out, bandpass(noise(0.008, 0.0003, 0.0015), 3500, 3500, 1.2), 0.0, 0.8)
    return finish(out, 0.22, 0.03)


def win():
    out = []
    for at, freq, loud in ((0.0, 523.25, 0.8), (0.12, 659.26, 0.8), (0.24, 783.99, 0.85), (0.40, 1046.5, 1.0)):
        mix(out, bell(freq, 1.5, 0.42), at, loud)
    for freq, loud in ((261.6, 0.35), (329.6, 0.25), (392.0, 0.25)):
        mix(out, horn(freq, 1.0, 0.04), 0.40, loud)
    return finish(out, 0.52, 0.22)


def lose():
    out = []
    for at, freq in ((0.0, 392.0), (0.22, 311.1), (0.46, 261.6)):
        mix(out, bell(freq, 1.2, 0.34), at)
    mix(out, horn(130.8, 0.9, 0.08), 0.46, 0.35)
    return finish(out, 0.40, 0.24)


# the names are the members of the DominionCue enum
SOUNDS = {
    "CardPlayA": card_play(1.0), "CardPlayB": card_play(0.9), "CardPlayC": card_play(1.12),
    "DrawA": draw(1.0), "DrawB": draw(0.9), "DrawC": draw(1.1),
    "CoinA": coin(1.0), "CoinB": coin(1.12),
    "Discard": discard, "Shuffle": shuffle, "Trash": trash, "Buy": buy, "Gain": gain, "Curse": curse, "Attack": attack,
    "Blocked": blocked, "PileOut": pile_out, "YourTurn": your_turn, "Refused": refused, "Click": click, "Win": win, "Lose": lose,
}


def save(path, data):
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32767)) for v in data))


def main():
    os.makedirs(OUT, exist_ok=True)
    total = 0
    for name, make in SOUNDS.items():
        rnd.seed(name)
        sound = make()
        save(os.path.join(OUT, name + ".wav"), sound)
        total += 44 + 2 * len(sound)
        print(f"{name:10} {len(sound) / RATE:5.2f} s")
    print(f"{len(SOUNDS)} sounds, {total // 1024} KB")


if __name__ == "__main__":
    main()

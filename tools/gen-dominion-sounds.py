"""Makes the sound effects of Dominion: one WAV file for each member of the DominionCue enum (44.1 kHz, 16 bit, mono), into
src/ProGriddle/Games/Dominion/Sounds. Standard library only. Every sound has its own seeded noise, so a run makes the same files again:
change a sound here and run it, never edit the files. From the repository root:

    python tools/gen-dominion-sounds.py

Rising Sun has its own set, in Sounds/Rising: the same moments played on Japanese-inspired instruments (a koto, taiko drums, wooden
clappers and blocks, a singing bowl, a temple bell, little jingle bells and a bamboo flute, all made here), and the moments only that
game has.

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


# ---------------------------------------------------------------- the instruments of Rising Sun

# the notes of a pentatonic scale of the koto (D, E flat, G, A, B flat)
D3, G3, A3 = 146.83, 196.00, 220.00
D4, EB4, G4, A4, BB4 = 293.66, 311.13, 392.00, 440.00, 466.16
D5, EB5, G5, A5, D6 = 587.33, 622.25, 783.99, 880.00, 1174.66


def koto(freq, seconds=0.8, bright=0.55, damp=0.996, bend=0.0):
    """A plucked string (a delay line fed with noise), plucked hard enough to bite. bend slides the pitch by that share over the note."""
    n = int(RATE * seconds)
    size = max(int(RATE / freq), 2)
    line = [rnd.uniform(-1, 1) for _ in range(size)]
    # the pick takes the soft edge off the noise
    for i in range(1, size):
        line[i] = bright * line[i] + (1 - bright) * line[i - 1]
    out = []
    at = 0.0
    for i in range(n):
        k = int(at)
        frac = at - k
        a = line[k % size]
        b = line[(k + 1) % size]
        v = a + (b - a) * frac
        out.append(v)
        line[k % size] = damp * (0.5 * a + 0.5 * b)
        # the line is a whole number of samples long, so it is read a little faster or slower to be in tune
        at += freq * size / RATE * (1 + bend * i / n)
        if at >= size:
            at -= size
    return out


def taiko(freq=68, seconds=0.9, ring=0.22):
    """A big drum: a skin that sags in pitch after the blow, and the thud of the stick."""
    n = int(RATE * seconds)
    out = [0.0] * n
    for ratio, loud, decay in ((1.0, 1.0, ring), (1.59, 0.45, ring * 0.5), (2.14, 0.25, ring * 0.3)):
        phase = 0.0
        for i in range(n):
            phase += 2 * math.pi * freq * ratio * (1 + 0.35 * math.exp(-i / (RATE * 0.03))) / RATE
            out[i] += loud * math.sin(phase) * math.exp(-i / (RATE * decay)) * min(1.0, i / 40)
    mix(out, bandpass(noise(0.06, 0.0005, 0.012), 900, 400, 0.8), 0.0, 1.1)
    return out


def clapper():
    """Two blocks of hard wood struck together (hyoshigi)."""
    out = partials(0.16, [(1180, 1.0, 0.020), (2760, 0.8, 0.012), (4350, 0.35, 0.007)], attack=0.0003)
    return mix(out, bandpass(noise(0.01, 0.0002, 0.0018), 4200, 3000, 0.9), 0.0, 1.6)


def block(freq, seconds=0.14):
    """A hollow wooden block."""
    out = partials(seconds, [(freq, 1.0, 0.035), (freq * 1.51, 0.4, 0.020), (freq * 3.2, 0.15, 0.008)], attack=0.0006)
    return mix(out, bandpass(noise(0.01, 0.0003, 0.002), freq * 3, freq * 2, 1.2), 0.0, 0.7)


def bowl(freq, seconds=1.6, ring=0.55):
    """A singing bowl: partials that are not harmonics, in pairs that beat against each other."""
    return partials(seconds, [(freq, 1.0, ring), (freq * 1.004, 0.8, ring), (freq * 2.76, 0.45, ring * 0.55),
                              (freq * 2.775, 0.3, ring * 0.55), (freq * 5.4, 0.18, ring * 0.28)], attack=0.002)


def temple_bell(freq=104, seconds=2.6):
    out = partials(seconds, [(freq, 1.0, 1.1), (freq * 1.006, 0.8, 1.1), (freq * 2.03, 0.65, 0.75), (freq * 2.74, 0.4, 0.55),
                             (freq * 3.9, 0.25, 0.35), (freq * 5.8, 0.12, 0.20)], attack=0.006)
    return mix(out, bandpass(noise(0.08, 0.002, 0.020), 600, 300, 0.8), 0.0, 0.9)


def jingle(seconds=0.35, shakes=7):
    """A cluster of little bells shaken."""
    out = []
    for k in range(shakes):
        at = seconds * k / shakes + rnd.uniform(0, 0.012)
        mix(out, partials(0.16, [(rnd.uniform(3900, 4400), 1.0, 0.035), (rnd.uniform(5600, 6300), 0.7, 0.028),
                                 (rnd.uniform(7400, 8200), 0.4, 0.018)], attack=0.0005), at, 1.0 - 0.6 * k / shakes)
    return out


def flute(freq_from, freq_to, seconds, breath=0.30, swell=0.09):
    """A bamboo flute: a soft tone with breath in it, sliding from one pitch to another, the vibrato coming in late."""
    n = int(RATE * seconds)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / max(n - 1, 1)
        slide = min(1.0, t * 2.2)
        freq = freq_from + (freq_to - freq_from) * slide * slide
        freq *= 1 + 0.012 * t * math.sin(2 * math.pi * 5.2 * i / RATE)
        phase += 2 * math.pi * freq / RATE
        envelope = min(1.0, i / (RATE * swell)) * min(1.0, (n - i) / (RATE * seconds * 0.35))
        out.append((math.sin(phase) + 0.28 * math.sin(2 * phase) + 0.14 * math.sin(3 * phase)) * envelope)
    air = bandpass(noise(seconds, swell, seconds * 0.8), freq_from * 2, freq_to * 2, 3.0)
    return mix(out, air, 0.0, breath * 2.5)


def swish(seconds, low, high, attack, decay):
    return bandpass(noise(seconds, attack, decay), low, high, 1.2)


# ---------------------------------------------------------------- the sounds of Rising Sun

def r_card_play(note):
    def make():
        out = mix([], swish(0.12, 1500, 4300, 0.035, 0.045), 0.0, 0.7)
        mix(out, block(920, 0.09), 0.088, 0.55)
        mix(out, koto(note, 0.5, 0.45, 0.994), 0.09, 0.30)
        return finish(out, 0.50, 0.12)
    return make


def r_draw(pitch):
    def make():
        out = mix([], swish(0.095, 1900 * pitch, 4600 * pitch, 0.022, 0.032))
        mix(out, swish(0.02, 2700 * pitch, 2400 * pitch, 0.001, 0.004), 0.06, 0.5)
        return finish(out, 0.28, 0.08)
    return make


def r_coin(pitch):
    """Old coins with a hole, strung on a cord: duller than gold, and they knock together."""
    def make():
        out = []
        for at, shift, loud in ((0.0, 0.72, 1.0), (0.045, 0.81, 0.7), (0.095, 0.69, 0.5)):
            mix(out, strike(pitch * shift, 0.22), at, loud)
        mix(out, block(1400, 0.05), 0.0, 0.25)
        return finish(out, 0.34, 0.10)
    return make


def r_discard():
    out = []
    for k, at in enumerate((0.0, 0.05, 0.095)):
        mix(out, swish(0.09, 3000 - 450 * k, 1500, 0.012, 0.028), at, 1.0 - 0.2 * k)
    mix(out, block(430), 0.14, 0.7)
    return finish(out, 0.34, 0.10)


def r_shuffle():
    out = []
    at = 0.0
    for k in range(26):
        mix(out, swish(0.032, rnd.uniform(1500, 3200), 2200, 0.001, 0.005), at, rnd.uniform(0.45, 1.0))
        at += 0.027 - 0.012 * math.sin(math.pi * k / 25) + rnd.uniform(-0.002, 0.002)
    mix(out, clapper(), at + 0.06, 0.55)
    return finish(out, 0.48, 0.12)


def r_trash():
    """Paper torn, and a string let down."""
    out = []
    at = 0.0
    while at < 0.22:
        mix(out, swish(0.022, 4000 - 9000 * at, 1500, 0.001, 0.006), at, rnd.uniform(0.35, 1.0))
        at += rnd.uniform(0.004, 0.012)
    mix(out, koto(A3, 0.8, 0.5, 0.996, -0.16), 0.18, 0.8)
    return finish(out, 0.46, 0.16)


def r_buy():
    out = []
    for at, shift, loud in ((0.0, 0.72, 0.6), (0.05, 0.80, 0.5)):
        mix(out, strike(shift, 0.25), at, loud)
    mix(out, koto(A4, 0.7), 0.09, 0.9)
    mix(out, koto(D5, 0.9), 0.19, 0.9)
    return finish(out, 0.46, 0.18)


def r_gain():
    out = mix([], swish(0.14, 1200, 3400, 0.060, 0.050), 0.0, 0.8)
    mix(out, koto(G4, 0.7), 0.11, 0.55)
    mix(out, taiko(120, 0.3, 0.06), 0.11, 0.20)
    return finish(out, 0.40, 0.16)


def r_curse():
    """The flute sags a half step, with a second one sour beside it."""
    out = mix([], flute(EB4, D4 * 0.94, 0.9, 0.45), 0.0, 0.8)
    mix(out, flute(EB4 * 1.045, D4 * 0.99, 0.8, 0.2), 0.08, 0.5)
    mix(out, temple_bell(73, 1.2), 0.0, 0.25)
    return finish(out, 0.42, 0.28)


def r_attack():
    """Two blows of the great drum, a quick run on the small one and a cry of the flute."""
    out = mix([], taiko(66))
    mix(out, taiko(72), 0.17, 0.9)
    for k in range(4):
        mix(out, taiko(185, 0.2, 0.045), 0.30 + 0.045 * k, 0.28 + 0.07 * k)
    mix(out, taiko(60, 1.0, 0.28), 0.49, 1.0)
    mix(out, flute(A5 * 0.9, A5, 0.55, 0.55, 0.04), 0.20, 0.30)
    return finish(out, 0.58, 0.20)


def r_blocked():
    """A blade turned aside."""
    out = partials(0.9, [(1870, 1.0, 0.22), (1882, 0.7, 0.22), (3150, 0.6, 0.14), (4720, 0.4, 0.08), (6900, 0.2, 0.04)],
                   attack=0.0004)
    mix(out, clapper(), 0.0, 1.6)
    mix(out, swish(0.09, 6000, 2500, 0.01, 0.03), 0.0, 1.0)
    return finish(out, 0.46, 0.18)


def r_pile_out():
    return finish(temple_bell(117, 1.9), 0.38, 0.24)


def r_your_turn():
    """Two claps and the bowl: the stage is yours."""
    out = mix([], clapper(), 0.0, 0.55)
    mix(out, clapper(), 0.14, 0.75)
    mix(out, bowl(D5, 1.5, 0.45), 0.16, 0.55)
    return finish(out, 0.40, 0.18)


def r_refused():
    """Two dull knocks on a wooden block."""
    out = mix([], block(330))
    mix(out, block(262), 0.11)
    return finish(out, 0.40, 0.08)


def r_click():
    return finish(block(1150, 0.05), 0.22, 0.03)


def r_win():
    out = []
    for k, note in enumerate((D4, G4, A4, D5, G5, A5, D6)):
        mix(out, koto(note, 1.4, 0.6, 0.997), 0.065 * k, 0.6 + 0.05 * k)
    mix(out, taiko(66, 1.2, 0.30), 0.46, 1.1)
    mix(out, bowl(D5, 2.0, 0.7), 0.48, 0.55)
    mix(out, jingle(0.5, 10), 0.50, 0.20)
    return finish(out, 0.54, 0.22)


def r_lose():
    out = []
    for at, freq_from, freq_to, seconds in ((0.0, A4, A4, 0.45), (0.36, G4, G4, 0.45), (0.74, EB4, D4, 1.2)):
        mix(out, flute(freq_from, freq_to, seconds, 0.35), at, 0.8)
    mix(out, temple_bell(73, 2.2), 0.74, 0.5)
    return finish(out, 0.44, 0.28)


def r_sun_taken():
    """A bright little chime and two notes climbing: one Sun fewer."""
    out = mix([], koto(A5, 0.5, 0.7), 0.0, 0.5)
    mix(out, koto(D6, 0.6, 0.7), 0.07, 0.55)
    mix(out, bowl(D6, 1.1, 0.30), 0.09, 0.45)
    return finish(out, 0.38, 0.22)


def r_prophecy_wakes():
    """A drum roll that gathers, the temple bell, and the koto swept from end to end."""
    out = []
    at = 0.0
    gap = 0.14
    while at < 0.75:
        mix(out, taiko(92, 0.35, 0.07), at, 0.20 + at * 0.8)
        at += gap
        gap = max(0.045, gap * 0.82)
    mix(out, taiko(58, 1.4, 0.36), 0.82, 1.4)
    mix(out, temple_bell(98, 2.6), 0.82, 0.9)
    for k, note in enumerate((D4, EB4, G4, A4, BB4, D5, EB5, G5, A5, D6)):
        mix(out, koto(note, 1.1, 0.65, 0.997), 0.84 + 0.032 * k, 0.35)
    return finish(out, 0.58, 0.26)


def r_debt_taken():
    """Something heavy set down on you."""
    out = mix([], strike(0.46, 0.2), 0.0, 0.5)
    mix(out, koto(D3, 0.9, 0.35, 0.996, -0.05), 0.04, 1.0)
    mix(out, block(220, 0.18), 0.04, 0.9)
    mix(out, taiko(55, 0.6, 0.12), 0.04, 0.6)
    return finish(out, 0.46, 0.14)


def r_debt_paid():
    """Coins counted out, and the bowl rings clear."""
    out = []
    for k in range(4):
        mix(out, strike(0.74 + 0.07 * k, 0.2), 0.055 * k, 0.55)
    mix(out, bowl(A5, 1.1, 0.30), 0.24, 0.7)
    return finish(out, 0.40, 0.18)


def r_event_bought():
    out = mix([], clapper(), 0.0, 0.8)
    mix(out, jingle(0.32, 8), 0.06, 0.35)
    for k, note in enumerate((G4, BB4, D5, G5)):
        mix(out, koto(note, 0.9, 0.6), 0.09 + 0.06 * k, 0.65)
    return finish(out, 0.46, 0.20)


def r_divine_wind():
    """The typhoon: wind rising and falling, the flute high over it, the great drum."""
    n = 2.4
    gust = bandpass(noise(n, 0.8, 1.6), 250, 1500, 2.2)
    mix(gust, bandpass(noise(1.6, 0.7, 0.8), 1800, 600, 3.0), 0.5, 0.7)
    for i in range(len(gust)):
        gust[i] *= min(1.0, (len(gust) - i) / (RATE * 0.6))
    out = mix([], gust, 0.0, 2.0)
    mix(out, flute(D5, A5, 1.4, 0.6, 0.35), 0.35, 0.28)
    mix(out, taiko(54, 1.2, 0.32), 0.05, 0.9)
    mix(out, taiko(54, 1.2, 0.32), 1.25, 1.1)
    return finish(out, 0.54, 0.24)


def r_shadow_play():
    """Quick and nearly silent: cloth through the air and one high string."""
    out = mix([], swish(0.16, 700, 5200, 0.07, 0.05))
    mix(out, koto(D6, 0.35, 0.8, 0.990), 0.12, 0.30)
    return finish(out, 0.34, 0.14)


# the names are the members of the DominionCue enum, with the moments only Rising Sun has at the end
RISING_SOUNDS = {
    "CardPlayA": r_card_play(D5), "CardPlayB": r_card_play(G4), "CardPlayC": r_card_play(A4),
    "DrawA": r_draw(1.0), "DrawB": r_draw(0.9), "DrawC": r_draw(1.1),
    "CoinA": r_coin(1.0), "CoinB": r_coin(1.12),
    "Discard": r_discard, "Shuffle": r_shuffle, "Trash": r_trash, "Buy": r_buy, "Gain": r_gain, "Curse": r_curse,
    "Attack": r_attack, "Blocked": r_blocked, "PileOut": r_pile_out, "YourTurn": r_your_turn, "Refused": r_refused,
    "Click": r_click, "Win": r_win, "Lose": r_lose,
    "SunTaken": r_sun_taken, "ProphecyWakes": r_prophecy_wakes, "DebtTaken": r_debt_taken, "DebtPaid": r_debt_paid,
    "EventBought": r_event_bought, "DivineWind": r_divine_wind, "ShadowPlay": r_shadow_play,
}


def save(path, data):
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32767)) for v in data))


def main():
    for folder, sounds, prefix in ((OUT, SOUNDS, ""), (os.path.join(OUT, "Rising"), RISING_SOUNDS, "Rising/")):
        os.makedirs(folder, exist_ok=True)
        total = 0
        for name, make in sounds.items():
            rnd.seed(prefix + name)
            sound = make()
            save(os.path.join(folder, name + ".wav"), sound)
            total += 44 + 2 * len(sound)
            print(f"{prefix + name:22} {len(sound) / RATE:5.2f} s")
        print(f"{len(sounds)} sounds, {total // 1024} KB")


if __name__ == "__main__":
    main()

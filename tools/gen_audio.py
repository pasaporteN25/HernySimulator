#!/usr/bin/env python3
"""Sintetiza efectos y música chiptune en assets/gen/audio/ (solo librería estándar)."""
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "gen" / "audio"
RATE = 22050
rng = random.Random(3)


def save(name, samples):
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32000)) for s in samples))


def tone(f0, f1, dur, shape="square", vol=0.4, duty=0.5, decay=1.0):
    out, phase, held = [], 0.0, 0.0
    n = int(dur * RATE)
    for i in range(n):
        t = i / n
        f = f0 + (f1 - f0) * t
        prev = phase
        phase = (phase + f / RATE) % 1.0
        if shape == "square":
            s = 1.0 if phase < duty else -1.0
        elif shape == "tri":
            s = 4 * abs(phase - 0.5) - 1
        else:  # ruido con "tono"
            if phase < prev:
                held = rng.uniform(-1, 1)
            s = held
        out.append(s * vol * (1 - t) ** decay)
    return out


def mix(*parts):
    n = max(len(p) for p in parts)
    return [sum(p[i] for p in parts if i < len(p)) for i in range(n)]


def seq(*parts):
    return [s for p in parts for s in p]


def sfx():
    save("shoot", mix(tone(900, 200, .09, vol=.25), tone(6000, 1500, .05, "noise", .3)))
    save("hmg", mix(tone(500, 150, .06, vol=.25), tone(9000, 2000, .06, "noise", .35)))
    save("shotgun", mix(tone(220, 50, .22, vol=.3), tone(7000, 800, .22, "noise", .5, decay=2)))
    save("rocket", tone(2000, 5000, .3, "noise", .35, decay=.5))
    save("explosion", mix(tone(2500, 100, .55, "noise", .7, decay=2), tone(110, 30, .45, "tri", .6)))
    save("hit", tone(3000, 900, .05, "noise", .35))
    save("die", tone(600, 90, .3, vol=.3, duty=.25))
    save("hurt", seq(tone(330, 160, .12, vol=.4), tone(200, 80, .18, vol=.35)))
    save("jump", tone(220, 520, .12, vol=.2, duty=.25))
    save("melee", tone(4000, 600, .1, "noise", .5))
    save("throw", tone(300, 700, .1, "tri", .4))
    save("pickup", seq(tone(660, 660, .06, vol=.25, decay=0), tone(990, 990, .12, vol=.25)))
    save("rescue", seq(*[tone(f, f, .07, vol=.25, decay=.3) for f in (523, 659, 784, 1046)]))
    save("life", seq(*[tone(f, f, .09, vol=.25, decay=.3) for f in (784, 988, 1175, 1568, 1976)]))
    save("honk", mix(tone(311, 311, .6, vol=.3, decay=.2), tone(392, 392, .6, vol=.3, decay=.2)))
    save("warning", seq(*[tone(740, 740, .14, vol=.25, decay=0) + tone(494, 494, .14, vol=.25, decay=0) for _ in range(3)]))
    save("select", tone(880, 1320, .09, vol=.25))
    save("blip", tone(1200, 1200, .025, vol=.15))
    save("clear", seq(*[tone(f, f, d, vol=.25, decay=.4) for f, d in ((523, .1), (523, .1), (784, .15), (659, .1), (1046, .35))]))
    ring = mix(tone(440, 440, .24, "tri", .24, decay=.15), tone(480, 480, .24, "tri", .24, decay=.15))
    silence = [0.0] * int(.16 * RATE)
    save("phone_ring", seq(ring, silence, ring, silence, ring))


def note(n):
    return 440 * 2 ** ((n - 69) / 12)


def track(melody, bass, step, drums=True):
    """melody/bass: listas de (nota_midi | None, pasos)."""
    total = int(sum(s for _, s in melody) * step * RATE)
    buf = [0.0] * total

    def add(at, data):
        for i, s in enumerate(data):
            if at + i < total:
                buf[at + i] += s

    for line, shape, vol, duty, decay in ((melody, "square", .17, .25, .6), (bass, "tri", .3, .5, .4)):
        pos = 0.0
        while int(pos * step * RATE) < total:
            for n, steps in line:
                at = int(pos * step * RATE)
                if n is not None and at < total:
                    add(at, tone(note(n), note(n), steps * step * .95, shape, vol, duty, decay))
                pos += steps
    if drums:
        for k in range(int(total / (step * RATE))):
            at = int(k * step * RATE)
            if k % 4 == 0:
                add(at, tone(160, 40, .1, "tri", .45))
            elif k % 4 == 2:
                add(at, tone(5000, 2000, .09, "noise", .2, decay=2))
            else:
                add(at, tone(11000, 9000, .025, "noise", .08))
    return buf


def riff(root, pattern):
    return [(None if p is None else root + p, 1) for p in pattern]


def music():
    # Nivel: la menor, 8 compases
    mel = []
    for root, pat in ((69, [0, None, 0, 3, 5, None, 7, 5]), (69, [3, 0, None, 0, -2, 0, 3, None]),
                      (65, [0, None, 4, 7, 12, None, 7, 4]), (67, [0, 4, 7, None, 5, 4, 2, None])) * 2:
        mel += riff(root, pat)
    bass = []
    for root in (45, 45, 41, 43) * 2:
        bass += riff(root, [0, 0, 12, 0, 7, 0, 12, 7])
    save("level", track(mel, bass, .13))
    # Tema de acción del HernanSlug: melodía de dos registros, bajo sincopado
    # y percusión más marcada. Se usa solo en las primeras dos zonas.
    action_melody = []
    for root, pattern in ((74, [0, None, 7, 12, 10, 7, 3, None]),
                          (70, [3, None, 7, 10, 14, 10, 7, 3]),
                          (65, [0, None, 7, 12, 10, 7, 4, None]),
                          (67, [0, 5, 7, None, 10, 7, 5, 3]),
                          (74, [0, None, 7, 12, 14, 12, 10, 7]),
                          (70, [3, None, 7, 10, 12, 10, 7, 3]),
                          (65, [0, 4, 7, 12, 10, 7, 4, None]),
                          (67, [0, 5, 7, 10, 12, 10, 7, 3])):
        action_melody += riff(root, pattern)
    action_bass = []
    for root in (38, 34, 41, 36, 38, 34, 41, 36):
        action_bass += riff(root, [0, None, 0, 7, 0, None, 12, 7])
    counterline = []
    for root, pattern in ((62, [None, 7, None, 10, 12, None, 10, 7]),
                          (58, [None, 7, 10, None, 14, 10, None, 7]),
                          (53, [None, 7, None, 12, 14, None, 12, 7]),
                          (55, [None, 5, 10, None, 12, 10, 7, None])) * 2:
        counterline += riff(root, pattern)
    main_track = track(action_melody, action_bass, .105)
    high_track = track(counterline, [(None, 64)], .105, drums=False)
    save("level_action", [sample * 0.78 for sample in mix(main_track, high_track)])
    boss = []
    for root, pat in ((64, [0, 1, 0, None, 0, 1, 3, 1]), (64, [0, 1, 0, None, 7, 6, 3, 1])) * 2:
        boss += riff(root, pat)
    save("boss", track(boss, riff(40, [0, 0, 1, 0, 0, 0, 6, 5]), .115))
    title = [(69, 2), (72, 2), (76, 4), (74, 2), (72, 2), (71, 4), (67, 2), (71, 2), (74, 4), (72, 2), (71, 2), (69, 4)]
    save("title", track(title, [(45, 4), (52, 4), (43, 4), (50, 4), (41, 4), (48, 4)], .17, drums=False))
    # Feliz cumpleaños (dominio público), 3/4
    happy = [(67, 3), (67, 1), (69, 4), (67, 4), (72, 4), (71, 8),
             (67, 3), (67, 1), (69, 4), (67, 4), (74, 4), (72, 8),
             (67, 3), (67, 1), (79, 4), (76, 4), (72, 4), (71, 4), (69, 4),
             (77, 3), (77, 1), (76, 4), (72, 4), (74, 4), (72, 8), (None, 8)]
    low = [(None, 4), (48, 12), (55, 12), (55, 12), (48, 12), (48, 12), (53, 12), (48, 4), (55, 4), (48, 12)]
    save("party", track(happy, low, .13, drums=False))


def room():
    """Sonidos y música del cuarto. Semilla propia: no altera el resto de los archivos."""
    rng.seed(11)
    quiet = lambda d: tone(100, 100, d, vol=0.0)
    save("lighter", mix(tone(3000, 1200, .04, "noise", .5), seq(quiet(.05), tone(2000, 500, .5, "noise", .12, decay=.5))))
    save("inhale", seq(tone(1500, 3200, .3, "noise", .05, decay=0), tone(2000, 3600, .3, "noise", .1, decay=0),
                       tone(2500, 3800, .3, "noise", .16, decay=0)))
    save("exhale", seq(tone(2800, 1400, .5, "noise", .16, decay=.4), tone(1800, 900, .6, "noise", .1, decay=1)))
    save("sip", seq(*[tone(260, 110, .1, "tri", .45) + quiet(.07) for _ in range(3)]))
    save("key", tone(2600, 900, .02, "noise", .2))
    save("room_tick", tone(1500, 1500, .01, vol=.1, decay=0))
    mel = []
    for root, pat in ((57, [0, None, None, 7, None, 5, None, None]), (53, [0, None, 4, None, None, 7, None, None]),
                      (60, [0, None, None, 4, None, 2, None, None]), (55, [2, None, None, 0, None, -2, None, None])) * 2:
        mel += riff(root, pat)
    bass = []
    for root in (45, 41, 48, 43) * 2:
        bass += riff(root, [0, None, None, None, 7, None, None, None])
    save("room", track(mel, bass, .22, drums=False))


if __name__ == "__main__":
    sfx()
    music()
    room()
    print("audio generado en", OUT)

# Melodía original (marimba, pizzicato) y caja china de la cuenta regresiva, para FluidR3 GM (MIT).
import json, struct
T = json.load(open("timing.json"))
dur, segs = T["dur"], T["segs"]
TPB, BPM = 480, 112
BEAT = 60 / BPM

def vl(n):
    b = [n & 127]
    n >>= 7
    while n:
        b.insert(0, (n & 127) | 128)
        n >>= 7
    return bytes(b)

ev = []
def note(beat, d, ch, n, v):
    ev.append((int(beat * TPB), bytes([0x90 | ch, n, v])))
    ev.append((int((beat + d) * TPB), bytes([0x80 | ch, n, 0])))

ev += [(0, bytes([0xC0, 12])), (0, bytes([0xC1, 45]))]
chords = [(45, [69, 72, 76]), (41, [69, 72, 77]), (48, [72, 76, 79]), (43, [71, 74, 79])]
pat = [0, 1, 2, 1, 0, 2, 1, 2]
for bar in range(int(dur / (4 * BEAT))):
    root, tri = chords[bar % 4]
    t = bar * 4
    for i, p in enumerate(pat):
        note(t + i * 0.5, 0.4, 0, tri[p], 58 if i % 2 == 0 else 44)
    for i, n in enumerate([root, root + 7, root + 12, root + 7]):
        note(t + i, 0.5, 1, n, 70)
    for i in range(8):
        note(t + i * 0.5, 0.2, 9, 70, 28 if i % 2 else 16)
for s in segs:
    if s["k"].startswith("q"):  # tres golpes, uno por número del reloj
        for i in range(3):
            note((s["e"] + i * s["gap"] / 3) / BEAT, 0.2, 9, 76, 105)
    if s["k"].startswith("a"):  # campanada al revelar
        note(s["s"] / BEAT, 0.8, 9, 81, 90)
ev.sort(key=lambda e: (e[0], (e[1][0] & 0xF0) != 0x80))
trk = vl(0) + b"\xff\x51\x03" + int(60e6 / BPM).to_bytes(3, "big")
last = 0
for t, m in ev:
    trk += vl(t - last) + m
    last = t
trk += vl(0) + b"\xff\x2f\x00"
open("musica.mid", "wb").write(b"MThd" + struct.pack(">IHHH", 6, 0, 1, TPB) + b"MTrk" + struct.pack(">I", len(trk)) + trk)

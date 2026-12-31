# Música original tocada con muestras de instrumentos reales (FluidR3 GM, MIT). Sin efectos sintetizados ni audio generado por IA.
import json, math, struct
T = json.load(open("timing.json"))
dur, segs = T["dur"], T["segs"]
TPB, BPM = 480, 118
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

ev += [(0, bytes([0xC0, 45])), (0, bytes([0xC1, 43])), (0, bytes([0xC2, 47])), (0, bytes([0xC3, 46]))]  # pizzicato, contrabajo, timbal, arpa
chords = [(38, [62, 65, 69]), (34, [62, 65, 70]), (41, [60, 65, 69]), (36, [60, 64, 67])]
for bar in range(math.ceil(dur / (4 * BEAT))):
    root, tri = chords[bar % 4]
    t = bar * 4
    for i, p in enumerate([0, 1, 2, 1, 0, 2, 1, 2]):
        note(t + i * 0.5, 0.35, 0, tri[p], 74 if i % 2 == 0 else 56)
    for i in (0, 1.5, 2, 3):
        note(t + i, 0.6, 1, root, 84)
    for i in range(8):
        note(t + i * 0.5, 0.2, 9, 70, 34 if i % 2 else 20)
for s in segs:
    b = s["s"] / BEAT
    if s["k"] == "cavar":  # redoble de timbal que crece mientras perfora
        n = int((s["e"] - s["s"]) / BEAT * 4)
        for i in range(n):
            note(b + i * 0.25, 0.2, 2, 38, 30 + int(80 * i / n))
    if s["k"] in ("mar", "cordoba", "litoral", "comodoro", "ushuaia"):  # golpe al llegar
        hit = (s["s"] + {"mar": 0.7, "litoral": 0.8, "comodoro": 0.8}.get(s["k"], 0.9) * 1.35) / BEAT
        note(hit, 2, 9, 49, 92)
        note(hit, 1, 2, 38, 120)
        for i, n in enumerate([62, 65, 69, 74, 77]):
            note(hit + i * 0.12, 1.2, 3, n, 80)
ev.sort(key=lambda e: (e[0], (e[1][0] & 0xF0) != 0x80))
trk = vl(0) + b"\xff\x51\x03" + int(60e6 / BPM).to_bytes(3, "big")
last = 0
for t, m in ev:
    trk += vl(t - last) + m
    last = t
trk += vl(0) + b"\xff\x2f\x00"
open("musica.mid", "wb").write(b"MThd" + struct.pack(">IHHH", 6, 0, 1, TPB) + b"MTrk" + struct.pack(">I", len(trk)) + trk)

# Usa TU grabación (sin IA en la voz): limpia el audio, ubica cada línea del guion y arma voz.wav + timing.json.
#   python mi_voz.py guion.json grabacion.ogg     (cualquier formato que lea ffmpeg)
#   Agregar "suave" si el audio ya viene limpio (p. ej. exportado de VoiceStudio): no aplica reducción de ruido.
# Grabá el guion de corrido, en un lugar sin eco. Si te trabás, repetí la línea entera.
import json, sys, subprocess, difflib
import numpy as np, soundfile as sf
from faster_whisper import WhisperModel
from tiempos import norm, guardar

SR = 48000
LIMPIEZA = ("highpass=f=75,afftdn=nr=14:nf=-35,equalizer=f=220:t=q:w=1:g=-2,equalizer=f=3400:t=q:w=1:g=3,"
            "deesser,acompressor=threshold=-20dB:ratio=3:attack=8:release=140:makeup=3,loudnorm=I=-16:TP=-1.5")
if "suave" in sys.argv[3:]:
    LIMPIEZA = "highpass=f=60,acompressor=threshold=-18dB:ratio=2:attack=10:release=160:makeup=2,loudnorm=I=-16:TP=-1.5"
lineas = json.load(open(sys.argv[1]))
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", sys.argv[2], "-af", LIMPIEZA, "-ac", "1", "-ar", str(SR), "limpia.wav"], check=True)
audio, _ = sf.read("limpia.wav", dtype="float32")
w = WhisperModel("small", device="cpu", compute_type="int8")
# a Whisper se le pasa el audio ya decodificado a 16 kHz
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", "limpia.wav", "-ar", "16000", "limpia16.wav"], check=True)
got, _ = w.transcribe(sf.read("limpia16.wav", dtype="float32")[0], language="es", word_timestamps=True, condition_on_previous_text=False)
oido = [(x.word.strip(), x.start, x.end) for sg in got for x in sg.words]

t, p, out, segs, words, flojas = 0.12, 0, [np.zeros(int(0.12 * SR), np.float32)], [], [], []
for k, texto, gap, _ in lineas:
    mias = texto.split()
    meta = "".join(map(norm, mias))
    parec = lambda x, y: difflib.SequenceMatcher(None, x, y, autojunk=False).ratio()
    mejor = (0, 0, 0, 0)  # (puntaje, inicio, fin, parecido)
    for i in range(p, len(oido)):
        for n in range(max(1, len(mias) - 3), len(mias) + 5):
            j = min(i + n, len(oido))
            r = parec(meta, "".join(norm(h[0]) for h in oido[i:j]))
            # que empiece y termine con las mismas palabras que la línea
            pts = r + 0.15 * parec(norm(mias[0]), norm(oido[i][0])) + 0.15 * parec(norm(mias[-1]), norm(oido[j - 1][0]))
            repetida = i >= mejor[2] and pts >= mejor[0] - 0.03  # la repetiste: gana la toma nueva
            if pts > mejor[0] or repetida:
                mejor = (pts, i, j, r)
    _, i, j, r = mejor
    if r < 0.6:
        flojas.append(f"{k} ({r:.2f})")
    trozo, p = oido[i:j], j
    a0, a1 = max(trozo[0][1] - 0.07, 0), trozo[-1][2] + 0.14
    a = audio[int(a0 * SR):int(a1 * SR)].copy()
    f = min(int(0.015 * SR), len(a) // 2)
    a[:f] *= np.linspace(0, 1, f)
    a[-f:] *= np.linspace(1, 0, f)
    dur = len(a) / SR
    sm = difflib.SequenceMatcher(None, [norm(m) for m in mias], [norm(h[0]) for h in trozo], autojunk=False)
    st = [None] * len(mias)
    for x, y, size in sm.get_matching_blocks():
        for d in range(size):
            st[x + d] = trozo[y + d][1] - a0
    st[0] = 0.0
    for x in range(len(mias)):
        if st[x] is None:
            y = x
            while y < len(mias) and st[y] is None:
                y += 1
            fin = st[y] if y < len(mias) else dur
            for q in range(x, y):
                st[q] = st[x - 1] + (fin - st[x - 1]) * (q - x + 1) / (y - x + 1)
    for x, m in enumerate(mias):
        words.append({"w": m, "k": k, "s": round(t + st[x], 3), "e": round(t + (st[x + 1] if x + 1 < len(mias) else dur), 3)})
    segs.append({"k": k, "text": texto, "s": t, "e": t + dur, "gap": gap})
    out += [a, np.zeros(int(gap * SR), np.float32)]
    print(k, f"parecido {r:.2f}", f"desde {a0:.1f}s", "| oído:", " ".join(h[0] for h in trozo))
    t += dur + gap
sf.write("voz.wav", np.concatenate(out), SR)
guardar(lineas, segs, words, t + 0.05)
if flojas:
    print("REVISAR, no coincide bien con el guion:", ", ".join(flojas))
if t < 35:
    print(f"AVISO: dura {t:.1f} s, menos de 35. Hablá un poco más pausado.")

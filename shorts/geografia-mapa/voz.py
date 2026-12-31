# Voz (Kokoro ef_dora, Apache 2.0) y tiempos por palabra (faster-whisper).
# Se ejecuta desde una carpeta de trabajo: python voz.py guion.json
import json, re, sys, difflib
import numpy as np, soundfile as sf, onnxruntime as ort
from huggingface_hub import hf_hub_download
from kokoro_onnx.tokenizer import Tokenizer
from faster_whisper import WhisperModel

R = "onnx-community/Kokoro-82M-v1.0-ONNX"
sess = ort.InferenceSession(hf_hub_download(R, "onnx/model.onnx"))
voice = np.fromfile(hf_hub_download(R, "voices/ef_dora.bin"), dtype=np.float32).reshape(-1, 1, 256)
vocab = json.load(open(hf_hub_download(R, "tokenizer.json")))["model"]["vocab"]
tok = Tokenizer()
SR = 24000
lines = json.load(open(sys.argv[1]))
t = 0.12
out = [np.zeros(int(t * SR), np.float32)]
segs = []
for k, text, gap in lines:
    ids = [vocab[c] for c in tok.phonemize(text, "es-419") if c in vocab]
    a = sess.run(None, {"input_ids": np.array([[0, *ids, 0]], np.int64), "style": voice[len(ids)],
                        "speed": np.array([1.14], np.float32)})[0].squeeze()
    nz = np.where(np.abs(a) > 0.008)[0]
    a = a[max(nz[0] - 400, 0):nz[-1] + 1200]
    segs.append({"k": k, "text": text, "s": t, "e": t + len(a) / SR, "gap": gap})
    out += [a, np.zeros(int(gap * SR), np.float32)]
    t += len(a) / SR + gap
full = np.concatenate(out)
sf.write("voz.wav", full, SR)

w = WhisperModel("small", device="cpu", compute_type="int8")
norm = lambda x: re.sub(r"\W", "", x.lower())
words = []
for s in segs:
    a = full[int(s["s"] * SR):int(s["e"] * SR)]
    a16 = np.interp(np.arange(0, len(a), 1.5), np.arange(len(a)), a).astype(np.float32)
    got, _ = w.transcribe(a16, language="es", word_timestamps=True)
    heard = [(x.word.strip(), x.start, x.end) for sg in got for x in sg.words]
    mine = s["text"].split()
    sm = difflib.SequenceMatcher(None, [norm(m) for m in mine], [norm(h[0]) for h in heard], autojunk=False)
    st = [None] * len(mine)
    for i, j, size in sm.get_matching_blocks():
        for d in range(size):
            st[i + d] = heard[j + d][1]
    st[0] = 0.0
    dur = len(a) / SR
    for i in range(len(mine)):
        if st[i] is None:
            j = i
            while j < len(mine) and st[j] is None:
                j += 1
            end = st[j] if j < len(mine) else dur
            for q in range(i, j):
                st[q] = st[i - 1] + (end - st[i - 1]) * (q - i + 1) / (j - i + 1)
    for i, m in enumerate(mine):
        words.append({"w": m, "k": s["k"], "s": round(s["s"] + st[i], 3),
                      "e": round(s["s"] + (st[i + 1] if i + 1 < len(mine) else dur), 3)})
    print(s["k"], round(s["s"], 2), round(s["e"], 2), "| oído:", " ".join(h[0] for h in heard))
json.dump({"segs": segs, "words": words, "dur": round(t + 0.05, 3)}, open("timing.json", "w"), ensure_ascii=False, indent=1)
print("total", round(t + 0.05, 2))

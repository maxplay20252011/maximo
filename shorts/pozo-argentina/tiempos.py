# Utilidades de tiempos compartidas por voz.py (voz sintética) y mi_voz.py (grabación propia).
import json, re, unicodedata

def norm(x):
    x = unicodedata.normalize("NFD", x.lower())
    return re.sub(r"\W", "", "".join(c for c in x if unicodedata.category(c) != "Mn"))

def guardar(lineas, segs, words, dur):
    # "golpe": momento en que se dice la palabra clave de cada línea (sello en pantalla + timbal).
    for s, (k, texto, gap, clave) in zip(segs, lineas):
        hit = [w for w in words if w["k"] == k and norm(w["w"]) == norm(clave)]
        s["golpe"] = hit[-1]["s"] if hit else round((s["s"] + s["e"]) / 2, 3)
    json.dump({"segs": segs, "words": words, "dur": round(dur, 3)}, open("timing.json", "w"), ensure_ascii=False, indent=1)
    print("total", round(dur, 2), "s")

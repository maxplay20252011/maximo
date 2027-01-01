#!/usr/bin/env python3
"""Narra el Short del pozo con TU voz usando el VoiceStudio de esta PC.

Correr en la PC donde está VoiceStudio, con la app abierta (solo Python, sin instalar nada):
    python narrar_voicestudio.py
    python narrar_voicestudio.py --usar 7=2,10=3   # rearma con otras tomas, sin regenerar

Deja voz_pozo.wav y la carpeta tomas_pozo en el Escritorio. No sube nada a internet.
"""
import argparse, array, difflib, io, json, os, re, statistics, sys, time, unicodedata, uuid, wave
import urllib.error, urllib.request
from pathlib import Path

BASE = os.environ.get("VOICESTUDIO_URL", "http://localhost:3900").rstrip("/")
PAUSA, MINIMO, TOMAS = 0.3, 33.0, 3
LINEAS = [
    "Te mintieron: si cavás un pozo en Buenos Aires, no salís en China.",
    "Atravesás la corteza, el manto, y un núcleo a más de cinco mil grados.",
    "Y cuando salís... ¡te ahogás! Estás en pleno mar.",
    "¿Por qué? Cambiás sur por norte, das media vuelta al planeta, y Argentina queda así: patas para arriba.",
    "Córdoba, Rosario y Mendoza caen en China.",
    "Posadas, Corrientes y Formosa: al agua.",
    "En Comodoro Rivadavia, Mongolia.",
    "Y Río Gallegos y Ushuaia... ¡Siberia! Abrigate.",
    "Y ojo: apenas el quince por ciento de la tierra firme tiene tierra del otro lado. Tuviste que nacer con suerte.",
    "¿Y vos? Comentá tu ciudad y te digo si nadás o caminás. Porque a vos también",
]
CLAVES = {7: "comodoro rivadavia", 8: "ushuaia", 10: "nadas o caminas"}
# ignora el proxy del sistema: todo es local
HTTP = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def pedir(ruta, cuerpo=None, tipo="application/json", espera=600):
    req = urllib.request.Request(BASE + ruta, data=cuerpo, headers={"Content-Type": tipo} if cuerpo else {})
    try:
        with HTTP.open(req, timeout=espera) as r:
            return r.read()
    except urllib.error.HTTPError as e:
        sys.exit(f"VoiceStudio respondió {e.code} en {ruta}:\n{e.read().decode(errors='replace')[:800]}")
    except (urllib.error.URLError, OSError) as e:
        sys.exit(f"No pude hablar con VoiceStudio en {BASE}{ruta} ({e}). Abrí la app y reintentá.")


def leer(ruta):
    return json.loads(pedir(ruta))


def escritorio():
    if os.name == "nt":  # respeta OneDrive y Windows en español
        import winreg
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER,
                            r"Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders") as k:
            return Path(os.path.expandvars(winreg.QueryValueEx(k, "Desktop")[0]))
    return next((p for p in (Path.home() / "Escritorio", Path.home() / "Desktop") if p.is_dir()), Path.home())


def elegir_voz(pedida):
    voces = [v for v in leer("/v1/audio/voices")["voices"] if v.get("type") == "profile"]
    perfiles = {p["id"]: p for p in leer("/profiles")}
    clones = [v for v in voces
              if perfiles.get(v["voice_id"], {}).get("kind", "clone") == "clone"
              and not perfiles.get(v["voice_id"], {}).get("is_demo")]
    if pedida:
        clones = [v for v in voces if pedida in (v["voice_id"], v["name"])]
    if not clones:
        sys.exit("No encontré ninguna voz clonada. Creala en VoiceStudio o pasá --voz ID.")
    if len(clones) > 1:
        print("Hay más de una voz clonada. ¿Cuál es la tuya?")
        for i, v in enumerate(clones, 1):
            print(f"  {i}. {v['name']}  ({v['voice_id']})")
        n = input("Número: ").strip()
        if not n.isdigit() or not 1 <= int(n) <= len(clones):
            sys.exit("Número inválido.")
        clones = [clones[int(n) - 1]]
    v = clones[0]
    print("Voz:", v["name"])
    return v["voice_id"], perfiles.get(v["voice_id"], {}).get("seed")


def motor():
    e = leer("/engines/tts")
    activo, modelo = e.get("active"), e.get("active_model")
    local = any(
        m.get("installed") and str(m.get("role", "")).upper() == "TTS"
        and (activo in (m.get("engines") or []) or (modelo and modelo in (m.get("repo_id"), m.get("hf_repo"))))
        for m in leer("/models")["models"])
    print("Motor:", activo, modelo or "")
    if not local:
        r = input("No puedo confirmar que ese motor sea local y esté instalado (podría descargar "
                  "un modelo o usar la nube). ¿Seguir? [s/N] ")
        if r.strip().lower() != "s":
            sys.exit("Cancelado.")
    return activo


def hablar(texto, voz, semilla, velocidad, activo):
    d = {"model": "tts-1", "voice": voz, "input": texto, "response_format": "wav",
         "language": "es", "speed": velocidad, "seed": semilla}
    if str(activo).startswith("omnivoice") and activo != "omnivoice-gguf":
        d["num_step"] = 32  # preset de calidad
    return pedir("/v1/audio/speech", json.dumps(d).encode())


def transcribir(wav):
    b = uuid.uuid4().hex
    campos = {"model": "whisper-1", "language": "es", "response_format": "json"}
    cuerpo = "".join(f'--{b}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n' for k, v in campos.items())
    cuerpo = (cuerpo + f'--{b}\r\nContent-Disposition: form-data; name="file"; filename="t.wav"\r\n'
              "Content-Type: audio/wav\r\n\r\n").encode() + wav + f"\r\n--{b}--\r\n".encode()
    return json.loads(pedir("/v1/audio/transcriptions", cuerpo, f"multipart/form-data; boundary={b}"))["text"]


def palabras(t):
    t = re.sub(r"\b15\s*(%|por ciento)", "quince por ciento", t.lower())
    t = re.sub(r"\b5[.\s]?000\b", "cinco mil", t)
    t = unicodedata.normalize("NFD", t)
    return re.findall(r"\w+", "".join(c for c in t if unicodedata.category(c) != "Mn"))


def fidelidad(n, texto, oido):
    a, b = palabras(texto), palabras(oido)
    p = difflib.SequenceMatcher(None, a, b, autojunk=False).ratio()
    if n in CLAVES and CLAVES[n] not in " ".join(b):
        p -= 0.2
    return p


def recortar(wav):
    """Devuelve (frecuencia, muestras) sin el silencio de los bordes."""
    with wave.open(io.BytesIO(wav)) as w:
        if (w.getnchannels(), w.getsampwidth()) != (1, 2):
            sys.exit("Esperaba WAV mono de 16 bits y VoiceStudio devolvió otro formato.")
        sr, x = w.getframerate(), array.array("h", w.readframes(w.getnframes()))
    paso = sr // 100
    picos = [max(map(abs, x[i:i + paso])) for i in range(0, len(x), paso)]
    umbral = max(150, max(picos, default=0) * 0.015)
    con_voz = [i for i, p in enumerate(picos) if p > umbral]
    if not con_voz:
        sys.exit("Una toma salió en silencio. Revisá la voz en VoiceStudio.")
    return sr, x[max(con_voz[0] * paso - sr // 33, 0): (con_voz[-1] + 1) * paso + sr // 8]


def unir(archivos, salida):
    trozos = [recortar(a.read_bytes()) for a in archivos]
    sr = trozos[0][0]
    if any(t[0] != sr for t in trozos):
        sys.exit("Las tomas tienen frecuencias distintas (¿cambiaste de motor?). Corré de nuevo sin --usar.")
    total = array.array("h")
    for i, (_, x) in enumerate(trozos):
        if i:
            total.extend([0] * int(sr * PAUSA))
        total.extend(x)
    with wave.open(str(salida), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(total.tobytes())
    return len(total) / sr


def generar(carpeta, voz, semilla, activo, velocidad):
    elegidas = {}
    for n, texto in enumerate(LINEAS, 1):
        tomas = []
        for t in range(1, TOMAS + 1):
            # semilla distinta por toma: con la misma, las tomas salen idénticas
            wav = hablar(texto, voz, semilla + t - 1, velocidad, activo)
            sr, x = recortar(wav)
            (carpeta / f"L{n:02}_t{t}.wav").write_bytes(wav)
            oido = transcribir(wav)
            tomas.append((t, fidelidad(n, texto, oido), len(x) / sr, oido))
        media = statistics.median(d for _, _, d, _ in tomas)
        mejor = max(tomas, key=lambda k: (round(k[1], 2), -abs(k[2] - media)))
        elegidas[str(n)] = mejor[0]
        print(f"L{n:02} toma {mejor[0]}  fidelidad {max(mejor[1], 0):.2f}  {mejor[2]:.1f}s  | {mejor[3]}")
        if mejor[1] < 0.85:
            print("     ^ REVISAR esta línea a oído")
    return elegidas


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--voz", help="ID o nombre del perfil")
    ap.add_argument("--usar", help="cambiar tomas elegidas, ej. 7=2,10=3")
    op = ap.parse_args()
    base = escritorio()
    carpeta, salida, memo = base / "tomas_pozo", base / "voz_pozo.wav", base / "tomas_pozo" / "elegidas.json"

    if op.usar:
        if not memo.is_file():
            sys.exit("Primero corré el script sin --usar.")
        elegidas = json.loads(memo.read_text())
        for par in op.usar.split(","):
            n, _, t = par.strip().partition("=")
            if n not in elegidas or not (carpeta / f"L{int(n):02}_t{t}.wav").is_file():
                sys.exit(f"No existe la toma '{par}'.")
            elegidas[n] = int(t)
    else:
        for _ in range(60):  # /health da error mientras arranca
            try:
                HTTP.open(BASE + "/health", timeout=5).close()
                break
            except OSError:
                print("Esperando a VoiceStudio (abrí la app)...")
                time.sleep(3)
        else:
            sys.exit(f"VoiceStudio no responde en {BASE}.")
        voz, semilla = elegir_voz(op.voz)
        activo = motor()
        carpeta.mkdir(exist_ok=True)

    for velocidad in (1.0, 0.94, 0.88):
        if not op.usar:
            print(f"\nGenerando {len(LINEAS)} líneas x {TOMAS} tomas, velocidad {velocidad}")
            elegidas = generar(carpeta, voz, 42 if semilla is None else int(semilla), activo, velocidad)
        memo.write_text(json.dumps(elegidas))
        dur = unir([carpeta / f"L{n:02}_t{elegidas[str(n)]}.wav" for n in range(1, len(LINEAS) + 1)], salida)
        if dur >= MINIMO or op.usar:
            break

    print(f"\nListo: {salida}  ({dur:.1f} s)")
    if dur < MINIMO:
        print(f"OJO: dura menos de {MINIMO:.0f} s.")
    print("ESCUCHALO: la transcripción no detecta acentos mal puestos (nadás/nadas) ni si suena robótico.")


if __name__ == "__main__":
    main()

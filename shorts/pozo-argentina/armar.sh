#!/bin/sh
# Arma el Short completo. Ejecutar desde la carpeta de trabajo (ver render.mjs):
#   armar.sh              -> voz sintética (Dora)
#   armar.sh audio.ogg    -> tu propia voz grabada
#   armar.sh audio.wav suave -> audio ya limpio (VoiceStudio)
set -e
D=$(dirname "$(readlink -f "$0")")
if [ -n "$1" ]; then python "$D/mi_voz.py" "$D/guion.json" "$1" $2; else python "$D/voz.py" "$D/guion.json"; fi
python "$D/musica.py"
fluidsynth -ni -F musica.wav -r 48000 /usr/share/sounds/sf2/FluidR3_GM.sf2 musica.mid >/dev/null
DUR=$(python -c "import json;print(json.load(open('timing.json'))['dur'])")
FUERA=$(python -c "print($DUR-0.25)")
ffmpeg -y -loglevel error -i voz.wav -i musica.wav -filter_complex "[0:a]aresample=48000,volume=1.3,aformat=channel_layouts=stereo[v];[1:a]volume=0.34[m];[v][m]amix=inputs=2:duration=longest:normalize=0,loudnorm=I=-14:TP=-1.5,atrim=0:$DUR,afade=t=out:st=$FUERA:d=0.25" -ar 48000 -ac 2 mix.wav
ffmpeg -y -loglevel error -i musica.wav -af "loudnorm=I=-14:TP=-1.5,atrim=0:$DUR,afade=t=out:st=$FUERA:d=0.25" -ar 48000 -ac 2 mix_sin_voz.wav
node "$D/render.mjs" .
ffmpeg -y -loglevel error -i video.mp4 -i mix_sin_voz.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart video_sin_voz.mp4

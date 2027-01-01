# Te mintieron: el pozo no sale en China (Short, 36 s)

## Narración
Te mintieron: si cavás un pozo en Buenos Aires, no salís en China. Atravesás la corteza, el manto, y un núcleo a más de cinco mil grados. Y cuando salís... ¡te ahogás! Estás en pleno mar. ¿Por qué? Cambiás sur por norte, das media vuelta al planeta, y Argentina queda así: patas para arriba. Córdoba, Rosario y Mendoza caen en China. Posadas, Corrientes y Formosa: al agua. En Comodoro Rivadavia, Mongolia. Y Río Gallegos y Ushuaia... ¡Siberia! Abrigate. Y ojo: apenas el quince por ciento de la tierra firme tiene tierra del otro lado. Tuviste que nacer con suerte. ¿Y vos? Comentá tu ciudad y te digo si nadás o caminás. Porque a vos también *(enlaza con el principio)*

## Título y descripción
**Título:** ¿Cavás un pozo y salís en China? En Buenos Aires, NO 🕳️🇦🇷

**Descripción:**
Mar, China, Mongolia o Siberia: depende de dónde caves. Comentá tu ciudad y te digo si nadás o caminás.
Imágenes: NASA Blue Marble. Fronteras: Natural Earth. Dato del 15 %: https://en.wikipedia.org/wiki/Antipodes
#geografia #mapas #argentina #shorts

## Para grabar con tu voz
Leé de corrido, sin eco y sin música, a unos 15 cm del micrófono. Con ganas, como contándoselo a un amigo. Si te trabás, repetí la línea entera y seguí.

1. Te mintieron: si cavás un pozo en Buenos Aires, no salís en China.
2. Atravesás la corteza, el manto, y un núcleo a más de cinco mil grados.
3. Y cuando salís... ¡te ahogás! Estás en pleno mar.
4. ¿Por qué? Cambiás sur por norte, das media vuelta al planeta, y Argentina queda así: patas para arriba.
5. Córdoba, Rosario y Mendoza caen en China.
6. Posadas, Corrientes y Formosa: al agua.
7. En Comodoro Rivadavia, Mongolia.
8. Y Río Gallegos y Ushuaia... ¡Siberia! Abrigate.
9. Y ojo: apenas el quince por ciento de la tierra firme tiene tierra del otro lado. Tuviste que nacer con suerte.
10. ¿Y vos? Comentá tu ciudad y te digo si nadás o caminás. Porque a vos también

La última frase queda abierta a propósito: engancha con el principio.

## Para contestar comentarios: dónde sale cada ciudad
Punto opuesto exacto (antípoda), calculado sobre el mapa Natural Earth 1:10M.

| Ciudad | Sale en |
|---|---|
| Buenos Aires | En el mar |
| La Plata | En el mar |
| Mar del Plata | En el mar |
| Bahía Blanca | En el mar |
| Córdoba | China |
| Rosario | China |
| Santa Fe | China |
| Paraná | China |
| Mendoza | China |
| San Juan | China |
| San Luis | China |
| Tucumán | China |
| Salta | China |
| Jujuy | China |
| Santiago del Estero | China |
| Catamarca | China |
| La Rioja | China |
| Resistencia | En el mar |
| Corrientes | En el mar |
| Posadas | En el mar |
| Formosa | En el mar |
| Santa Rosa | China |
| Neuquén | China |
| Viedma | China |
| Bariloche | China |
| Rawson | China |
| Comodoro Rivadavia | Mongolia |
| Río Gallegos | Rusia |
| Ushuaia | Rusia |

## Re-render
Carpeta de trabajo con `node_modules` (world-atlas, topojson-client, d3-geo, d3-array, @fontsource/montserrat), `mundo4k.jpg`, `mundo8k.jpg`, `nubes.jpg` (de `three-globe/example`) y `creditos.json` con `{}`. Con un Python que tenga numpy, soundfile, onnxruntime, huggingface_hub, kokoro-onnx y faster-whisper:

- `sh armar.sh` → voz sintética (Kokoro ef_dora, Apache 2.0)
- `sh armar.sh grabacion.ogg` → tu propia voz (limpieza + alineado automático)

Sale `video.mp4` y `video_sin_voz.mp4`. Música: FluidR3 GM (MIT).

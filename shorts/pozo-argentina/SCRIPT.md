# Cavás un pozo desde Argentina: ¿dónde salís? (Short, 22 s)

## Narración
Cavás un pozo derecho desde tu casa. ¿Dónde salís? Desde Buenos Aires atravesás la corteza, el manto y el núcleo de la Tierra. Y al salir... ¡te ahogás! Aparecés en medio del mar, frente a China. ¿Por qué justo ahí? Porque el punto opuesto cambia sur por norte, y además te corre media vuelta al planeta. Ahora probá desde Córdoba: salís en tierra firme. ¡En plena China! ¿Desde Posadas o Corrientes? Mala suerte: otra vez al agua. En Comodoro Rivadavia ni siquiera es China: salís en Mongolia. ¿Y desde Ushuaia? Más lejos todavía: aparecés en Siberia, cerca del lago Baikal. Comentá tu ciudad y te digo dónde salís. Porque cuando vos… *(enlaza con el principio)*

## Título y descripción
**Título:** ¿Cavás un pozo y salís en China? Depende de tu ciudad 🕳️🇦🇷

**Descripción:**
Del mar a China, Mongolia y Siberia: depende de dónde caves. Comentá tu ciudad y te digo dónde salís.
Imágenes: NASA Blue Marble. Fronteras: Natural Earth.
#geografia #mapas #argentina #shorts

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
Carpeta de trabajo con `node_modules` (world-atlas, topojson-client, d3-geo, d3-array, @fontsource/montserrat), `mundo4k.jpg`, `mundo8k.jpg`, `nubes.jpg` (sacadas de `three-globe/example`), `creditos.json` (`{}` si no hay fotos).

1. `python voz.py guion.json` (Kokoro ef_dora, Apache 2.0)
2. `python musica.py` y `fluidsynth` con FluidR3 GM (MIT)
3. Mezclar en `mix.wav` con ffmpeg
4. `node render.mjs <carpeta>`

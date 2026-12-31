---
name: yt-completo
description: Use when the user wants to take a YouTube video or Short through the whole process, wants help with their channel without naming a specific yt-* skill, or says "todo", "de principio a fin", "full pipeline", "preparame el video", "qué hago ahora con mi canal".
---

# yt-completo

Coordina las 11 skills `yt-*`. No repite sus reglas: en cada paso, **carga la skill con la herramienta Skill y seguila**. Respondé en el idioma del usuario.

## 1. Elegí el recorrido

Deducilo del pedido. Si no se puede, preguntá una sola vez cuál de los cuatro.

| El usuario tiene | Recorrido | Skills, en orden |
|---|---|---|
| Una idea o tema para un Short | **Short** | `yt-script` → `yt-package` → `yt-seo` |
| Una idea o tema para un video largo | **Largo** | `yt-script` → `yt-package` → `yt-edit` → `yt-chapters` → `yt-seo` → `yt-shorts` |
| Un video ya publicado | **Después de publicar** | `yt-comment` → `yt-retention` → `yt-package` (solo si la retención está bien) |
| Un canal, sin tema decidido | **Estrategia** | `yt-audit` (si ya publicó) → `yt-viral` → `yt-plan` |

Si pide una sola cosa (por ejemplo, solo el título), usá solo esa skill.

## 2. Antes de empezar

- **Voz:** si existe `~/.claude/youtube/voice.md`, leelo. Si no, pedí una vez guiones o videos propios. Si el canal es nuevo, preguntá idioma, tono y público, y escribí el archivo.
- **Preferencias:** respetá lo que el creador ya pidió sobre formato y herramientas.
- **Datos:** no inventes cifras ni resultados. Verificá los hechos antes de ponerlos en el guion.

## 3. Ajustes por formato e idioma

**Short desde cero.** `yt-script` está pensada para videos largos. Para un Short: gancho en los primeros 2 segundos, texto en pantalla con palabras distintas a las habladas, y un final que enganche con el principio. No lleva capítulos.

**Sin grabación propia** (voz sintética o animación). Salteá `yt-edit`.

**Contenido que no está en inglés.** Los scripts buscan palabras en inglés:

| Script | Qué hacer |
|---|---|
| `../yt-script/hookscore.py` | No uses el puntaje. Evaluá a mano: dato concreto, le habla al espectador, qué se arriesga, pregunta abierta, 9 a 24 palabras |
| `../yt-package/title.py` | Sirve el largo y la repetición con la miniatura. Revisá a mano las palabras vagas |
| `../yt-edit/deadair.py` | Sirven los silencios y repeticiones. Marcá a mano las muletillas |
| `../yt-chapters/chapters.py` | Usá los cortes de tiempo y reescribí todos los títulos |
| `../yt-viral/swipe.py` | Sirve el múltiplo sobre la mediana. Ignorá la fórmula detectada |

Las rutas son relativas a la carpeta de esta skill.

## 4. Cuando falta un dato

| Skill | Necesita | Si no está |
|---|---|---|
| `yt-viral` | Al menos 4 videos por canal con sus vistas | Decilo y seguí sin ese paso |
| `yt-retention` | CSV de retención de YouTube Studio | Explicá cómo exportarlo |
| `yt-edit`, `yt-chapters`, `yt-shorts` | Transcripción con tiempos | Dejá el paso pendiente hasta tener la grabación |

## 5. Puntos de aprobación

No preguntes "ship it, or change it?" después de cada skill. Frená solo dos veces:

1. **Antes del guion completo:** idea y gancho elegidos.
2. **Al final:** un único paquete para copiar (guion, título, texto de miniatura, descripción, etiquetas, capítulos si hay), más la lista de pasos salteados y por qué.

Esta skill no genera el archivo de video ni publica nada.

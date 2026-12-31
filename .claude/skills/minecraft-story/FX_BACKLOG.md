# FX_BACKLOG: renderer features keyers needed and did not have

Renderer work (`src/minecraft/`) is done ONLY by `mc-builder fx` and ONLY when the director asks: when a short's
SHOTLIST `build` column needs an item below, or the user says "kerjakan backlog FX". Keyers never patch src/.
Adding a line: the director, from a keyer report ("NEW features needed") or STATUS.txt. Check the list first: if
the need is already here, add the sid to "Seen in" instead of a new line. When mc-builder builds one: delete the
line, document it in that project's FX.md, run `catalog.py`.

| id | Need | Seen in | What the keyer did instead | Size |
|---|---|---|---|---|
| B1 | `blink` act: eyes shut 2-3 f (once, or `every` n f), for a beat of realisation or a deadpan | _sbtest 30 | nothing (no blink) | S: face texture swap in the head |
| B2 | Villager arm stretch: `armsUp` / `stretch` that unfolds the villager's crossed arms (they stay folded now) | _sbtest 39 | armsUp left the arms folded; the beat was cut | M: villager model has one folded-arms mesh |
| B3 | First-person `place` moves the POV arm (a forward push and back on f, like the game), not only the third-person figure | _sbtest 32 | `present` (raise to centre) | S |
| B4 | First-person held item scale near the lens: a long item (lightning rod) reads huge when the camera is close | _sbtest 32 (@put) | camera moved back, fov 62 | S: a per-item POV scale |
| B5 | Bolt that leaves the scene dark: today `flash: 0` + `glow: 0` is needed; a `dark: true` preset would be clearer | _sbtest 23, 29 | flash 0.3 / glow 0 | XS (or keep the gotcha) |

Not renderer work (already fixed in scripts, 2026-12-02): `@word-N` frame offsets (mcshort core.F), sub-fields of
booms / bolts / waves / chickHud labels / reach in `mcq keys`.

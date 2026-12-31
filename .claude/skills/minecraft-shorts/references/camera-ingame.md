# In-game camera guide (cam_fb.py presets, Flashback render)

Goal: the viewer never sees a still picture. Every shot moves, cuts come every 1.5-2.5 s, neighbours differ in size
(wide ↔ close) or angle (eye ↔ top-down). Proven on a camera showcase 2026-12-05 (8 shots, 23.6 s). Needs the mcbot toolkit (`references/mode-ingame.md`).

## Presets → beats
| Beat | Preset (cam_fb) | Typical numbers |
|---|---|---|
| Hook / reveal the stage | `reveal(P, yaw, d=(4,16), h=(1.5,10))` + `rumble` | FOV 60→75, 3-4 s max |
| Explain a layout, map, plan | `topdown(P, h=14-18, slide=(dx,dz), spin=20-40)` | arrows/dashes read best here |
| A build happening | `orbit(P, yaw=(165,225), d=(12,9), h=(8,6))` or `crane` | follow the build front, never ahead of it |
| Chase / speed | `S.track(name, r0, r1, uuid, keys)` (Track Entity) | FOV 70→90-100 as it speeds up |
| Stop / impact / "but..." | `flyby` + `ramp(t0, t1, slow=3-5)` + `hit(t)` | camera above walls (G+3.5) |
| Number, comparison, result | `push(P, yaw, d=(13,10), h=(1.5,1))` + `punch(k of the word)` | `at` = (word s − r0)/(r1 − r0), amt 0.25-0.3 |
| The twist / big reveal (once per video) | `dolly_zoom(P, yaw, d=(7,16), fov0=75)` | only once, it wears out |
| Fast change of subject | `whip(eye, P0, P1, roll=8)` | 0.2 s whip, cut inside it |
| Last word / loop back | slow `orbit(..., fn=lin)` + `ramp(slow=2)` | keep numbers in frame |

## Visible amounts (smaller is invisible on a phone)
- Push ≥ 20 % of the distance per shot; punch-in FOV 0.25-0.3 on the word; roll 8-12° easing to 0.
- Shake: `hit` amp 0.5-0.7 for 0.35 s on a boom; `rumble` amp 0.1-0.2 under a build. Never constant shake.
- FOV: 70 normal, 90-100 for speed, 35-50 for a tele look at far things. Change FOV with motion, not alone.
- Speed ramps: `ramp(slow=2)` = smooth slow-mo, `slow=5` = bullet time. Ramps make the shot longer: plan VO room
  or keep them ≤ 1 s of take time. Video times always from the measured shots.json.

## Framing
- 9:16 width at distance d ≈ 0.8·d blocks (FOV 70). Subject + numbers inside the safe zone (top 8, right 16,
  bottom 25, left 4 %): numbers above the middle, nothing important in the bottom quarter.
- Frame only what exists at that moment (a build front, not the empty road ahead of it).
- Camera out of fly-in paths (`buildSeq h` blocks above each target) and never inside leaves, walls or water.
- Each word's picture = what is said (the word clock = take clock: `await at(word time)` in take.js).

## Don'ts (learned)
- No `freeze=` (texts vanish, displays stale). Bullet time = ramp.
- Never hand-write jobs.json: cam_fb adds the warm-up + pre-rolls that keep displays correct.
- `/particle` and real explosions are not recorded: use `fx.burst` (fireworks).
- Glow outlines (`glow:`) do not show in the render; use bright block colours instead.
- `sheet.py --first` shows each later shot's frame 0, which the draft drops (pre-roll leftover): ignore that frame.

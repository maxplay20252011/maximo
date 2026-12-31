# ENGINE_API — Minecraft mode (McShort), generated 2026-12-02 by scripts/mcshort/catalog.py
Read this, not src/. One field's full type: `python scripts/mccheck/mcq.py keys <field>`; one act kind's fields:
`mcq.py acts <kind>`. A feature that is not here is NEW: ask the director (mc-builder fx builds it once, for every
later short), never patch src/ from a keying agent.

## Shot dict (direction.json `shots[sid]`)
`cam` [{f, pos, look, fov, ease, cut?}] · `mobs`/`cast` {id: [PathKey {f, at, facing, look?, hidden?, scale?, ease}]} · `acts` {id: [Act]} · `dissolve` · `dof` 0 always. Facing yaw: 0 = +z, -90 = +x, 90 = -x, 180 = -z.

### ShotDirection (57)
- `cam` CamKey[]
- `shake` Shake[]
- `dissolve` number — this shot's dissolve IN length in frames (overrides the default 12 when the plan dissolves into it); the shot…
- `dream` [number, number][] — an imagined / hypothetical picture: keys [frame, 0..1] (eased) of a warm soft vignette, slight desaturation a…
- `mobs` Record<string, PathKey[]>
- `cast` Record<string, PathKey[]>
- `props` Record<string, PathKey[]>
- `dark` { min: V3; max: V3; opacity: number; ke… — keys: [frame, opacity] pairs (eased) that override opacity, e.g. the pit sinking into darkness
- `dig` { blocks: [number, number, number, numb… — blocks still standing at the start that are broken one by one: each block [x,y,z] (block coords) breaks on fr…
- `rim` { from: V3; color?: string; i: number } — a cool back light that rims silhouettes against the dark (direction it shines FROM)
- `veil` [number, number][] — a dark veil over the lens ([frame, opacity] keys): everything darkens except glowing eyes (drawn after it)
- `sky` { moon?: V3; stars?: number } — night sky dressing: a square moon in direction `moon`, n stars
- `mist` { y: number; pitY?: number; n?: number;… — low ground mist: soft drifting sheets over the grass (y) and in the pit (pitY), n puffs
- `trails` { prop: string; color?: string; len?: n… — a glowing streak behind a flying prop (the last `len` frames of its path)
- `cycle` [number, number][] — G3 time-lapse: [frame, days elapsed] keys (linear between keys, so days pass at a steady rate); sun arcs, nig…
- `dof` number — depth of field strength: blur (px at 1080x1920) of things at infinity; 0 = all sharp (default 9). Only used w…
- `eyes` { mob: string; open: number; tease?: nu… — glowing eyes: tease = half-lit slit before they snap open on `open`
- `bursts` { f: number; at: V3; colors: string[]; … — block-break debris: n cubes thrown up from `at` on frame f, falling under gravity
- `acts` Record<string, Act[]> — acting beats per mob id (mobs/acts.ts). Player: tap, wave, talk, point, headDrop, nod, doubleTake, shrug, lif…
- `held` Record<string, HeldKey[]> — the held item per mob id over time: [{f: 0, item: "dirt"}, {f: 40, item: null}, {f: 52, item: "pick"}]; witho…
- `tip` Record<string, [number, number][]> — a held item's tip angle per mob id: [frame, degrees] keys (eased), + = the top tips forward (a bucket pouring)
- `blockfx` BlockFxSpec[]
- `waves` WaveSpec[] — N1 build waves: cells that change from one block to another (pop in, break into motes, lava fizzing to obsidi…
- `pours` PourSpec[] — N7 water poured from a bucket point onto cells (a film spreads; pair with a fizz wave)
- `doors` DoorSpec[] — N2 doors on hinges (hits, cracks, break, pop, open/close keys)
- `buttons` ButtonSpec[] — N2 buttons (pop, press, selection outline)
- `outlines` OutlineSpec[] — glowing ownership outlines around boxes of blocks
- `events` DirEvent[] — replaces the plan's events for this shot
- `shatter` ShatterSpec[] — blocks that break apart with physics on frame f (Shatter.tsx)
- `rumble` [number, number][] — wind buffeting: [frame, amplitude in blocks] keys (linear); a fast jitter added after the smoothing
- `speedlines` SpeedLinesSpec — speed streaks over the picture (Overlays.tsx): [frame, 0..1] keys, "up" = the world rushing up past a fall
- `hud` HudSpec[] — an on-screen counter (altitude, speed ...): value keys counted linearly between
- `fires` FireSpec[] — N3 fire on blocks (Fire.tsx): cells ignite in order (spread), flames on their open faces, light, embers, smok…
- `embers` EmberSpec[] — N3 lava embers: one bright drop popping out of the lava on f and arcing to `to` (a pop splash, sparks on land…
- `lavapops` LavaPopSpec[] — N3 random small lava pops over a lake rectangle
- `storm` StormSpec — N4 storm (Weather.tsx): [frame, 0..1] keys (eased) blend the sky to overcast, low light, a grey grade and 3D …
- `bolts` BoltSpec[] — N4 lightning: a jagged bolt to `to` on f, then a 2 f white flash, ~6 f of flicker light and a damped shake
- `booms` BoomSpec[] — N5 explosions (Boom.tsx): a creeper fuse (swell, white flashes), then flash, puffs, debris from `cells`, shak…
- `cracks` CrackSpec[] — black jagged staircase cracks across a block face (one block step per `rate` f), chips, glassy crack faces, z…
- `drips` DripSpec[] — water drops swelling on a face and sliding down it, then falling
- `trickles` TrickleSpec[] — a thin meandering trickle down a face, with a splash
- `sprays` SpraySpec[] — spray arcs (mist, rainbow without red) or a hard jet, strength keyed (shrink to a drip, then nothing)
- `texts` TextSpec[] — pixel-font words on a block face (carved lintel / painted / chalk), lit word by word, palm flashes
- `signs` SignSpec[] — a wooden sign on a post (hammered on, lights up)
- `books` BookSpec[] — Ruby's chalk book: tick boxes filling, page flips, empty boxes lighting
- `glints` GlintSpec[] — a 4-point star glint on an actor (gem head / badge): joy, hurt, realise, tink
- `crowds` CrowdSpec[] — 60+ cheap extras from template mobs: beats (cheer, clap, press ...), surge, caps tossed
- `beams` BeamSpec[] — light shafts (a chink of daylight) that can follow `cycle`
- `sunDisc` { size?: number } — a square sun / moon riding `cycle`
- `curtains` CurtainSpec[] — a vine curtain over a gap that parts on f
- `fishLines` FishLineSpec[] — a fishing line from a rod tip (or a mob) to a bobbing bobber
- `ripples` RippleSpec[] — a ring of SOLID tap flashes running out from a point through a box of blocks (adds taps to blockfx)
- `fxProps` TapperFxDir["fxProps"] — own pixel-art items placed in the world (rest at `at`, fly with `props` paths); hold them with held "fx:<name…
- `sizes` Record<string, number> — actor size per mob id (Young Ruby 0.75)
- `flashback` [number, number][] — warm faded flashback grade: [frame, 0..1] keys (eased), no card
- `whip` WhipSpec[] — whip-pan directional blur (8 f)
- `memories` MemorySpec[] — a soft double-exposed sign over a close-up (a memory)

### RaidFxDir (13)
- `raidBar` RaidBarSpec
- `omens` OmenSpec[]
- `raidLinks` RaidLinkSpec[]
- `raidSky` [number, number][] — the red-violet raid sky: [frame, 0..1] keys (eased); 1 = raid on, 0.5 = between waves
- `bells` BellSpec[]
- `arrows` ArrowSpec[]
- `shocks` ShockSpec[]
- `bounds` BoundsSpec[]
- `imagine` ImagineSpec
- `flows` Record<string, FlowKey[]>
- `faceRings` FaceRingSpec[]
- `banners` BannerSpec[]
- `pov` PovSpec[] — first person (FirstPerson.ts): from f0 the actor's own body is hidden (the lens sits at its eyes, a camera ke…

### MountainFxDir (16)
- `atmo` AtmoSpec | false — McPost fog for this shot (see AtmoSpec); false = no atmosphere pass
- `imagineKeep` string[] — itw-02 imagined look (R11 `imagine`): texture names kept in full colour like a kept actor (substring of the t…
- `mines` MineSpec[]
- `steams` SteamSpec[]
- `lavaColumns` LavaColumnSpec[]
- `melts` MeltSpec[]
- `lids` LidSpec[]
- `shimmers` ShimmerSpec[]
- `heaves` HeaveSpec[]
- `treadTexts` TreadTextSpec[]
- `treadLines` TreadLinesSpec[]
- `traces` TraceSpec[]
- `heatTints` HeatTintSpec[]
- `cellOutlines` CellOutlineSpec[]
- `gravels` GravelSpec[]
- `dusts` DustSpec[]

### ChickFxDir (15)
- `gameTime` [number, number][] — N11 game time keys [frame, ticks] (linear; 2000 = 08:00, 10400 = 16:24); drives the sun, sky, shadows, cloud …
- `clouds` CloudSpec | false
- `knockRings` KnockRingSpec[]
- `reach` ReachSpec[]
- `dots` DotsSpec[]
- `markers` MarkerSpec[]
- `pointers` PointerSpec[]
- `crosses` CrossSpec[]
- `cellGlints` CellGlintSpec[]
- `shakes` CellShakeSpec[]
- `impacts` ImpactSpec[]
- `hurtFlash` HurtFlashSpec[]
- `sun` ChickSunSpec | boolean
- `clip` [number, number] — camera clip [near, far] (default automatic: far grows with the camera height above 60)
- `altFog` boolean | { near?: number; far?: number… — fog that opens up with the camera height; default on (false = off)

### JoaquinFxDir (11)
- `armor` Record<string, JqTier | "none" | ArmorK… — R1 armor per mob id: a tier for the whole shot, or keys (swap on a cut)
- `armorGlint` ArmorGlintSpec[]
- `itemFrames` ItemFrameSpec[]
- `beacons` BeaconSpec[]
- `haste` HasteSpec[]
- `flood` FloodSpec[]
- `underwater` UnderwaterSpec
- `bubbles` BubbleSpec[]
- `slabGrow` SlabGrowSpec[]
- `rimBoxes` RimBoxSpec[]
- `noClouds` boolean — hide the backdrop cloud layer in this shot (Backdrop.tsx)

### Itw03FxDir (2)
- `backHouses` Record<string, BackHouseSpec>
- `houseProps` Record<string, HousePropSpec>

### Itw03MudDir (1)
- `mud` MudSpec

### Itw04FxDir (8)
- `eggs` EggSpec[]
- `volley` VolleySpec[]
- `snowfall` SnowfallSpec
- `slumps` SlumpSpec[]
- `snifferEggs` SnifferEggSpec[]
- `boots` Record<string, BootSpec>
- `bootProps` BootPropSpec[]
- `blockProps` BlockPropSpec[] — R8 small textured box props (snowman, folded blanket, open gate leaves), moved by path keys

### ThunderFxDir (3)
- `craftGrid` CraftGridSpec — R11 the game's 3x3 crafting grid as a pixel UI screen overlay (no words): slots fill on their frames with ite…
- `gaitSync` boolean — mc-thunder gait fix (opt-in, old shorts unchanged): mob path legs never drop to idle on a key frame (dense 2-…
- `motion` "vanilla" — vanilla motion (opt-in, old shorts unchanged; new projects set it in anim/project.json): humanoid legs and ar…

### TintedFxDir (3)
- `unlit` UnlitSpec — B2 a box no sky light reaches: faces looking into it lose the sun and keep `level` of the sky light; torches …
- `actionBar` ActionBarSpec — B8 the game's action-bar line (DOM, vanilla font + drop shadow, no box), centred lines on f0
- `sunAim` SunAim — per-shot sun direction (moves the sun light, its shadows and the backdrop sun disc): `az` compass bearing the…

### VillagerFxDir (2)
- `tradeGui` TradeGuiSpec — R3 the trade GUI (DOM panel, own layout, y 10-55 %): portrait flip, rows, price chip strike, cursor, item fly…
- `difficulty` DifficultySpec — R3 the "Difficulty: Normal" -> "Hard" button: a 6 f roll + red pulse (VillagerHud.tsx)

## Act kinds (`acts[id]` = [{f, kind, len, target?, ...}])
tap wave talk point headDrop nod doubleTake shrug lift reach pose punch place knock press idea frame hipsHands armsCrossed headGrab panicJump wipeBrow brushShoulder thumbsUp lookCam sit sigh fallBack hit bump giveUp spawn hurt poof glowing tag captain phase aim charge fire swing cast cross bite stun roar hold drink block clank bell totem throw bed sitUp jumpOut wool curl kick wriggle fists sneeze scream armsUp carry careTap stomp tumble peek mine windup rise windmill fall tuck lean snap far ghost strobe flap wings peck peckLunge land patChest lookHands footTest shuffle twitch pump palms bounce sitTap lookUp fist attack fpDown drag climb scramble hang balance crouchRun backWalk kneel sniff brushSand ride charged swordUp potion potionThrow present headShake handsBehindBack

Act fields: f, kind, len, side, target, amt, joints, ein, eout, n, every, crouch, dist, hop, drop, text, item, from, to, height, color, size, px, carry, baby, baby2, skid, path, fs, slam, f2, block, spin, gap, rate, keep, skip, last, minPx, tagPx, screen, sat, quick, on, turn, turnAt, turnLen

## FX already built (reuse: copy the example from that FX.md section, do not rebuild)
- **itw-01** (projects/itw-01/FX.md): cracks (Crack.tsx); drips / trickles / sprays (Water.tsx); texts / signs (BlockText.tsx); books (Book.tsx) + set `tapper-book`; glints (Glint.tsx); crowds (Crowd.tsx); beams, sunDisc, curtains, fishLines, ripples (TapperFx.tsx); fxProps, held fx items, sizes (props/FxItems.ts, TapperFx.t…; flashback, whip, memories (screen effects)
- **itw-02** (projects/itw-02/FX.md): R1 `mines`: a mined cell; R4 `steams`: steam, hot wind, flue run, jet, wisp; R5 `lavaColumns`: a rising lava column; R6 `melts`: a gold cap melting; R6 `lids`: an iron lid in two hinged halves; R6 `shimmers`: heat shimmer; R7 `heaves`: a pile heaving; R8 `treadTexts`: carved words on a tread; R8 `treadLines`: carving on the other treads; R9 `traces`: a route drawn on; R9 `heatTints`: heat spreading through rock; `cellOutlines`: a white outline per cell; `gravels`: gravel trickling down a face; `dusts`: dust from the ceiling; Slot cut: hide cells for a camera; `atmo`: height fog underground and in cutaways (McPost); `texts[].onSign`: text flush on a wall-sign board (BlockTex…; `imagineKeep` and wave `style: "ghost"`: colour in the imag…; Notes and limits; R2 ore baby; R3 baby acting (mobs flagged `"baby": true`, half size); Carry (Actors.tsx moves the baby onto the carrier's hands); R10 tumble (Tobin with the lantern); Small acts; POV pickaxe (FirstPerson.ts; the `pov` shot mob's acts); R12 crowds (Crowd.tsx; new `crowds[]` fields); Limits
- **itw-03** (projects/itw-03/FX.md): Examples (copy per wearer); Hooks for R1b (shutters / hide / unstrap / shove / growth); Known limits; houseProps ghost (added in Wave B for shots 40-41)
- **itw-04** (projects/itw-04/FX.md): Skins; R2 snow; R3 eggs; R4 powder; R5 giant sniffer egg; R6 boots; R7 acts; Fix pass 2026-11-29 (Wave A open list); Open / known limits
- **mc-chickenfall** (projects/mc-chickenfall/FX.md): Wave A: fx-hud; Wave A: fx-world; Wave A: mobs; Wave A: sets
- **mc-cobblegen** (projects/mc-cobblegen/FX.md): Witch model (`"mob": "witch"`); Life acts (every mob: witch, zombie, creeper, animals, play…; Drop hook for the items agent (C4); Test (2026-11-23); `fluids` (C1); `pours` lava (C2); `contacts` (C3); `cutaway` and `softOutlines` (C8); Example (the trench, shot 13-ish); `items` (C4); `pistons` (C5); `redstone` (C6); `ghostPistons` (C10); `chests` (request: set__chest.md); `light` and `rims` (request: set__farm-dark.md); Test outputs (`out/mc-cobblegen/fxtestB/`)
- **mc-joaquin** (projects/mc-joaquin/FX.md): underwater diagram: see-through sea (shot 23 SEA_WIDE / 23_…; slabGrow (shot 23 slab racing out); rimBoxes (shot 24 HOOK_S4: black core on a black pit); beacons: `block: false`
- **mc-raid** (projects/mc-raid/FX.md): R4 Raid HUD (DOM over the picture: never greyed, never fogg…; R7 Bell; R8 Arrows; R10 Crash / roar shockwave; R11 Village boundary, imagined freeze; R13 Farm flow; Vex through a block; Standing ominous banner; First person (`pov`, shots 01/02); Beds; Files; Backdrop: the sea (`backdropLand.ts`, drawn by `Backdrop.ts…; What fx / mobs draw on these sets (cells left empty or kept…; Any mob; Illagers (R1); Ravager (R2); Vex (R3); Player (R9, Ruby); Villager in bed (R14); Sheep (R15); Textures
- **mc-thunder** (projects/mc-thunder/FX.md): R3 zombified piglin (`"mob": "zombified_piglin"`); R4 charged creeper (act `charged`); R11 first-person hand items + crafting grid; Limits; F1 storm far view (`storm.far`) + F2 copper colour (`storm.…; F1 (round 3) witch splash potion (acts `potion`, `potionThr…; F2 (round 3) charged aura tone-down; F3 (round 3) bolts `from` + `glow` (+ seed, flash, shake)
- **mc-tinted** (projects/mc-tinted/FX.md): Block `tinted_glass` (sets); POV item `block/tinted_glass`; B1b `present` (FP show-item: raise to centre, turn once); B2 `unlit` (the dark interior); B8 `actionBar`; `sunAim` (per-shot sun direction)
- **mc-villager** (projects/mc-villager/FX.md): R0 / R10 texture check; R1 zombie villager (`"mob": "zombie_villager"`); R2 happy ghast (`ghasts`); R3 trade GUI (`tradeGui`) + difficulty button (`difficulty`); R4 minecart (`carts`) + rails (`railStrips`); R5 `headShake` act + `silhouettes`; R6 portal plane (`portals`), R7 throw (`throws`), R11 sun e…; `dream` grade; Pass 3 (keyer asks; proof `sheet_fx3.png`, shots `lead`, `h…; Open / known limits; B1 splash potion of Weakness in the hand (`hold` "item/spla…; R5 review 1 (orchestrator, 2026-12-01); R13 TOP-DOWN MAP hook (01a-01b): camera `up`, set `vl-map`,…; R13b — chickHud anchors that move (orchestrator, 2026-12-01)

## mcshort (scripts/mcshort): the project library, never copy it into a project
- `core`: the shared keying library for Minecraft-mode shorts (Jalur R of the minecraft-story skill).
- `motion`: figure-key helpers every section used to re-write (still, ease_keys, route, roster masks).
- `waves`: set copies with a cast, block waves (generic version of every project's anim/waves.py).
- `autokey`: first-pass keys for every shot from a compact spec, so keying agents only fix what is left.
- `build`: the one build command for a Minecraft-mode short.
- `keys`: which frames to look at; ONE contact sheet per batch, or the story-order storyboard board (S5).
- `check_shotlist`: mechanical check of SHOTLIST.md at S3 of minecraft-story (content only, no taste).
- `new_project`: the per-project infra in one command (no Wave A agent writes infra any more).
- `token_report`: what a short (or a phase) cost, in weighted units and in % of the weekly limit.
- `render_key.mjs`: key stills of any project from one bundle, base by inputProps (no per-key compositions)

core (import `from mcshort.core import *` after `core.init(slug)`, or set MC_PROJECT): N(sid), G(word), F(sid, 5 | "@word" | "@word+3" | "@word#2" | "mid" | "end-6"), words_in, cam, hold, key, fwd, face, orbit, eye, PLAYER(id, skin, at, facing), spot(name), named_cam(sid), Short().shot(sid, env, d, figs=)/fill()/write(), check.
motion: still(at, facing, n), ease_keys, route(pts, f0, speed, n_end) (faces its path), mask, look_keys.
waves: world_cells, diff, order, ripple, cast_set(src, out_id, mobs, props) (FAST=1 re-uses a staged copy).

## autokey.json (one entry per shot; build.py keys every shot no section module keyed)
`{"cast": {id: {skin, h, scale, baby}}, "shots": {sid: {"set": id, "cam": {"from": cam|anchor, "move": <move>, "amt", "start", "end", "ease", "fov", "fov2", "eye": figid, "moves": [{move, amt, start, end, ease}, ...], "shake": [{f, amp, len}]}, "figs": {id: {"at": anchor|[x,y,z] | "walk": {"via": [...], "start", "speed"}, "facing": "cam"|deg|figid, "look": "cam"|figid|null}}, "acts": {id: [{kind, f: 5|"@word", len, target: "cam"|figid|[x,y,z]}]}, "frame": [ids], "fit": true, "raw": {extra direction fields}}}}`
fit re-aims at the figures and dollies back (never into a block) when a figure leaves the safe zone.
Camera moves (`amt` default in brackets): hold; drift (0.04 of the distance, slow and alive); push / pull (0.22); orbit (14 deg about the look point, + = left); arc (30 deg orbit + push in 0.2: a spiral onto the subject); pan (10 deg, the head turns); whip (70 deg pan in 8 f: a fast swing to the next subject, motion-smoothed); tilt (12 deg, + = up: a reveal of something tall or a look down); truck (1.5 blocks sideways, + = right); rise / drop (1 block, the look follows 0.3); crane (1.5 blocks up + push 0.2, looking down at the subject); reveal (pull 0.35 + up 1.2: the subject shrinks into its world); zoom (fov narrows 0.25, - widens); crash (fov punch 0.45 in 6 f, expoOut: a shock beat, stays in); punch (fov 0.3 in over `in` 4 f, holds `hold` 6, springs back past its start over `out` 12 f with backOut and settles: a beat, a joke, a hit; put `start` on the word); dolly_zoom (pull 0.6 while the fov narrows: the subject stays, the world stretches: dread, realisation); handheld (0.05 block wobble: tension, a POV); track (follows the framed figures, alone only). `moves` chains them, each from where the last ended (e.g. push to `@word`, whip on it). Ease: linear | inOut | cubicOut | expoOut | expoIn | backOut. The move never checks blocks: the gate does (CAM_SOLID / WALL), so a big orbit, arc or pull in a tight set needs `amt` cut down.
Figure motion: new projects get `"motion": "vanilla", "gaitSync": true` in anim/project.json (every shot gets them; old shorts have neither and keep the old cartoon gait). Vanilla = Minecraft's own player animation: straight legs and arms (no knee / elbow bends), walk legs ~50 deg, run ~65 deg, no run lean, bob or arm pump; idle = the arm bob + a head that turns now and then and holds (only with no `look`; a `look` target stares). A walk `via` starts at its first point (`at` is ignored); speed > 0.17 blocks / f runs.
`"compose": {"see": [{"id": figid, "min": 0.25, "f": ["@word", "end"]}, {"name": "egg", "at": anchor|[x,y,z], "f": [a, b]}], "count": {"min": 4, "f": [a, b]}, "open": true}` = what the SHOTLIST row says the frame shows; gate.py FAILs SEE / SEE_SMALL / COUNT / OPEN.

## mcq questions (one per call; cheaper than reading JSON or rendering)
- python scripts/mccheck/mcq.py words  <base> <sid>               the shot's words at shot-local frames (+ length, range)
- python scripts/mccheck/mcq.py shot   <base> <sid>               set, frames, transition, fields, every figure's keys in brief
- python scripts/mccheck/mcq.py at     <base> <sid> <f>[,f...]    camera + every figure on that frame: feet, ground under
- python scripts/mccheck/mcq.py set    <set>                      bounds, cameras, placed mobs / cast, block ids by count
- python scripts/mccheck/mcq.py probe  <set> x y z                the column at a point: cell codes, block ids, boxes, tops
- python scripts/mccheck/mcq.py ground <set> x z [y]              the solid top a figure at x z stands on (below y)
- python scripts/mccheck/mcq.py keys   [name]                     direction.json fields (from src/minecraft types): names,
- python scripts/mccheck/mcq.py acts   [kind]                     act kinds, or the Act fields that mention one kind
- python scripts/mccheck/mcq.py gate   <base> [26,27 | 26-30] [-v]  the staging gate (gate.py); an unknown sid = FAIL

## Gotchas (hand-kept in scripts/mcshort/GOTCHAS.md; catalog.py appends it; keep it under 30 lines)
Each line cost a redo in a real short. Add a line when a keyer or builder loses time on something; delete one when the code fixes it.
- Figure ids: use hyphens (`kid-1`), never spaces or dots.
- Valid eases only: linear, inOut, cubicOut, expoOut, backOut, expoIn. Anything else fails the gate.
- Kid size goes in `sizes` (or autokey cast `h` / `baby`), not `scale`; the gate measures babies as 1.8 m tall unless `baby` is set.
- A camera left as `_todo` in autokey.json is a placeholder: the shot is not keyed until you replace it.
- One layer of snow raises the ground: feet stand at y + 0.125 there (`mcq ground` gives the real top).
- A `hold` act with `item` hides the held prop for its length; held props are right hand only.
- A POV (first-person) item needs its texture in PLAYER_ITEM_TEX or it renders as a blank hand.
- Cutaway shots (underground, inside walls) need per-shot `atmo {"under":0,"density":0.012}` or the fog washes them out.
- Read FX.md by heading (`grep -n '^#'`, then `sed -n`); never the whole file.
- 2K final renders lose the WebGL context at a set switch: render in chunks that start at shot boundaries
  (`render_final.mjs` does it; never one 2K pass).
- Do not render key stills while captions.py runs: both together run out of memory.
- Acts that hide the face: `fists`, `hold` of an upright long item (sword), `drink` (arm over the mouth). On a line
  where the face must read, use `pose` / `potion` (a shake at the hip) or turn the figure (proof run _sbtest).
- Bolt `flash: 0` drops only the white frames; the flicker light (`glow`, default 6 f) still lifts the scene: add
  `glow: 0` for a dark strike, `flash` 0.3-0.45 for a soft one. Bolt fields: f, to, from, seed, flash, glow, shake.
- Wave `style: "fizz"` leaves the new block glowing orange (lava cooling): for a colour change (copper ageing, paint)
  use "cut" or "pop".
- Camera keys are smoothed between keys: a long move with few keys drifts off its path and misses a mid key. Key
  every 4-6 f where the camera must thread a gap or land on a key exactly.
- FX fields (booms, bolts, waves, chickHud, reach ...): `mcq keys <field>` lists every sub-field with its doc (fixed
  2026-12-02; before, .tsx specs showed none). Frame offsets: `"@hole-4"` = 4 f before "hole".
- Extras that a pull back passes behind walls: tag `occluded:<id>@a-b` (no BLOCKED WARN). The gate already skips
  figures mostly off frame, far specks and extras > 20 m behind blocks; what WARNs is left is worth a look.

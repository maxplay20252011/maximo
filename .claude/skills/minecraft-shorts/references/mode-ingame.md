# Mode: in-game footage (Claude records + renders, no clicks)

Use when the user asks Claude to MAKE the footage ("bikin footage-nya", "mode in-game", "render pakai flashback",
in-world graphics like floating blocks, number boards, boat chases). Bot acts → server records → camera in code →
Flashback renders. Proven 2026-12-04/05 (fx tests, camera showcase).

**Needs the mcbot toolkit, which is NOT in this repo** (Mineflayer bot, a Fabric 1.21.4 server with ServerReplay, a
client with Flashback + an auto-render mod, and the Python/JS helpers below). `$MCBOT_DIR` = that toolkit's folder.
Without it, use the script-only mode, or build one with the map in `docs/mcbot-setup.md`
(repo root). Project folder: `stories/minecraft-ingame/<slug>/` in your own project.
Camera: `references/camera-ingame.md`. Critic: agent `mc-script-critic`. Shot plan template:
`$MCBOT_DIR/ingame/templates/SHOTPLAN.md`.

## Pipeline S0-S7 (one gate per step; the user approves at S2, S3, S6, S7)
**S0 intake.** Topic or reference video, formula (what-if / ladder / stop-X), length (30-60 s), language (EN + ID),
resolution (default 1080p60). Gold loop first (`gold_check.py due`, LESSONS + ANTI).

**S1 script.** Two ways in:
- *From someone's video:* ask before downloading; captions only (`yt-dlp --write-auto-subs --skip-download
  --sub-langs en --sub-format vtt`). Write a beat map (second → beat type: hook, question, test, fail, fix, number,
  twist) and the formula it uses. Keep the FORMULA, never the topic, lines or jokes. Own topic + own twist.
- *Own idea:* agent `mc-idea-scout` for candidates, pick the formula, write the beat map first, then lines.
- Both: novelty check on YouTube (crowded topic is OK with an own spin), `FACTS.md` (each claim + source + version),
  and test every mechanic with the bot on the server BEFORE the line is final (a line follows what the game does).
  Output `SCRIPT.md` from `templates/SCRIPT.md`.

**S2 critic.** Agent `mc-script-critic` with SCRIPT.md + FACTS.md. Revise and re-run until it passes (max 3 rounds;
then show the user the gaps). Then the user reads it: their edits win.

**S3 voice-over.** Write the ElevenLabs request (voice, model, text, est. characters) → wait for the user's OK →
`eleven_voice.py` (cartoon-3d-short `templates/scripts/`) → tighten pauses → `words_from_voice.py` →
`audio/vo.wav` + `audio/words.json`. The VO clock is the master clock from here on. (User records the VO themselves?
Same files, from their wav.)

For tutorials and builds, apply [Visual storytelling](visual-storytelling.md) at S4 through final delivery. Add starting state, visible action, outcome and evidence to each card. Check the board with the user before the full take when requested. Verify the chosen skin, UI readability and camera continuity in preview. Review the draft muted before the sound pass and repeat on the final export.

**S4 shot plan.** `SHOTPLAN.md` from the template, one row per line: word (time from words.json) → picture → take
beat (`at(s)`) → camera preset + numbers → fx → sound. Rules: the picture on each word shows what is said; cut every
1.5-2.5 s; size contrast between neighbours (wide ↔ close); one "hero" camera move per 10 s; no shot still > 1.5 s.

**S5 set build + preview.** `python $MCBOT_DIR/ingame/new_ingame.py stories/minecraft-ingame/<slug>` → edit
`ingame/take.js` (stage, `setup`, `rec`, `forceload`, beats on the VO clock: `await at(words time)`). Build the
stage once, then a fast preview: `node take.js` → `python cam.py` → render 1-2 key shots only → look at stills.

**S6 take + draft + review.** Full `node take.js` (~25 s, retakes are cheap: fix the take, never patch frames) →
`python cam.py` (chunk check: every camera's view must stay inside `rec`; on CHUNK FAIL re-record the take with the
printed `rec`, or move/tilt the camera, never render with holes) → `render_fb.py` in the background → `ingame/sheet.py <render>` AND `--first` → look at both. Sound-off
review (agent `animation-reviewer` style, with the checks below): each word's picture, safe zone (top 8, right 16,
bottom 25, left 4 %), no clipping, no shot still > 1.5 s, camera never inside blocks/plants, nothing shown before it
exists. Fix, re-render, then `mix.py --vo audio/vo.wav --mux render/draft.mp4` and send the draft with sound.

**S7 sound, captions, final.** `python $MCBOT_DIR/ingame/mix.py <dir> --vo audio/vo.wav [--map sfx.json]
[--cues cues.json] --final --mux render/draft.mp4` (game sounds from fx events, one licensed music bed of your own,
-14 LUFS). List the SFX map to the user before the final (recorded game sounds only). Captions skill `--fps 60`
(1080p: `--w 1080 --h 1920`), 10 s test first. Final mp4 named by the upload title + the green-screen captions clip +
PUBLISH.md (EN + ID titles). Commit only when the user asks.

## Setup (once per machine)
- Server `$MCBOT_DIR/server-1214/` (MC 1.21.4, Fabric, ServerReplay 2.1.0, `replay encoding set flashback`).
  Background: `java -Xmx4G -jar fabric-server-launch.jar nogui` in that folder. RCON on 25575 with a local-only
  password from your own server.properties. Only ONE server at a time.
- Client `$MCBOT_DIR/client-1214/` (portablemc, Flashback 0.39.10, an auto-render mod, fabric-api), git-ignored.
  No Sodium (no speed gain).

## Files
- `take.js` (`stage.js` `take(opt, beats)`): `at(s)`, `mark(name)`, `fx.*`, `ride(z1)`, `extra` → `take.json` + `take.zip`.
- `cam.py` (`cam_fb.py`): presets (`push`, `orbit`, `reveal`, `topdown`, `flyby`, `whip`, `dolly_zoom`, `track`...),
  `fov=`, `shake=`, `speed=`, `roll` → `render/jobs.json` + `render/shots.json` (measured lengths after the render).
- `render_fb.py <take.zip> <jobs.json> <draft.mp4> [--assemble]`: one export per shot + skipped warm-up/pre-rolls (~2 s
  per shot), then the cut (stale first frames replaced, see Rules). `--assemble` = no game, re-cut existing exports.
- `sheet.py`, `mix.py` (above). `cam_fb.to_video(rows, take_s)` maps take time → video time (ramps included).

## fx.js graphics (vanilla display entities over RCON; every action logged for mix.py)
`pop` · `fly` · `buildSeq` (fast builds) · `vanish` · `spin` · `ghost` · `boxPop` (panels / bars) · `textPop` + `count`
(number boards, `billboard:'center'`) · `bar`/`barGrow` · `arrow` · `dashes` · `outline` (glowing box edges) · `itemPop`
(item icon) · `burst` (explosion / small / splash / smoke / sparkle / lava) · `particle` · `killAsync(group)`.

Smooth options (all opt-in; without them the old motion is unchanged):
- `pop(..., {curve, twist})`: eased scale-in (`CURVE`: `lin in out inOut outBack outElastic`), `twist` = degrees of turn.
- `fly(..., {curve, tumble, axis, squash, trail})`: eased path, `tumble` = turns in flight, `squash` ≈ 0.15-0.25 on the
  landing, `trail` = shrinking copies behind it. `buildSeq` passes the same options to every block.
- `tween(tag, path, n, {curve, steps})` (any eased path), `squash(tag, amt)`.
- `shatter(tag, p, block, {k, power, up, n, real, display, ground})`: the block breaks into k³ cubes that tumble, land and
  shrink away. `real:false, display:'tag'` breaks a floating display; `ground` = floor y for it.
- `sparkle(tag, c, {r, count, size, block, n})`: yellow diamonds twinkle round a finished build / reveal.
- `ragdoll(tag, p, {impulse, spin, hit, yaw, ground, skin, keep})`: a blocky 6-part doll (yellow/black crash-test dummy
  by default) thrown by a push and simulated in fx.js (joints, gravity, floor bounce + friction; flat floor only, no
  walls). `hit: {part:'head', v:[x,y,z]}` = knocked on one part; `keep:false` shrinks it away after `n` ticks.
- `seed(n)`: shatter, sparkle and ragdoll are seeded, so a retake looks the same.
- mix.py has no default sound for `shatter` / `sparkle` / `ragdoll` / `thud` yet: map them with `--map`.

## Rules learned (keep)
- Displays are lit from their entity position: `fx.setLight(15,0)` is on in stage.js.
- Clear the stage on the CAMERA sides too (air + flat floor). Everything a shot sees inside `rec`; every fx spot in `forceload`.
- Boats: the bot drives; follow them with Track Entity (`S.track`), never with the sent path.
- 9:16 frame width at distance d ≈ 0.8·d blocks (FOV 70): keep a group ≤ ~0.6·d wide, numbers inside the safe zone.
- An export that starts near where the previous one stopped shows displays stale (texts gone, blocks at spawn size):
  cam_fb adds a skipped 1 s pre-roll at the replay start before every later shot. Never hand-write jobs.json without them.
- Stale first frames (shot 1 dark ~6 frames; 1-3 frames of the pre-roll's world after a pre-roll) are REPLACED, never
  dropped: render_fb finds k per render (frame jumps + look-alikes of the pre-roll's last frame; it varies per
  render) and clones frame k over them (-> `render/clean_k.json`). Draft frames = sum of export frames = the VO clock;
  dropping frames drifts the picture ahead of the words. Check: render_fb prints `frames: draft N, exports N OK`;
  `sheet.py --first` (repeated frames = the clone, fine). Re-cut only: `--assemble`.
- Freeze keyframes break displays (texts vanish): never use `freeze=`; bullet time = `ramp(..., slow=2..5)`.
- Speed ramps lengthen a shot: video times come from the measured shots.json, never from tick math.
- Keep the camera out of fly-in paths (buildSeq `h` above the target) and frame only what exists at that moment.
- Keys per tick (20/s), render 60 fps, no DOF. Original content only.
- Vanilla RCON drops a command over ~1446 bytes and never answers (the take hangs): `spawnCluster` splits its summons;
  keep any hand-written command short too.
- Sparkle centre in front of the build (towards the camera): pieces inside a solid block are hidden. White sparkles
  vanish on quartz/snow.

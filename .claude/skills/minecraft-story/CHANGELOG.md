# Perubahan 2026-12-01 (malam): rombak — satu sutradara + storyboard bergambar

- **Alur baru S0–S8**, dipimpin satu sutradara (sesi utama). Hanya dua gate, disebut dengan kata: **GATE STORYBOARD** (S5) dan **GATE DRAFT** (S7). Sesi pre / build / finish + STATE.md + OWNER tetap.
- **Script dari user dikunci** apa adanya (boleh menambah `Bxx |`). Tidak ada analisa formula, originality loop, skor, cek VOICE, atau jendela kata. Script tulisan Claude: `script-writer` sekali jalan.
- **Dihapus sebagai aturan**: jendela 347–368 kata, 2:15 / 4050 frame (durasi = durasi VO), RULES §B, kuota VOICE §2, GATE 1/2a/3, skor script dan shotlist, FAIL anti-template, "shot tiap 2–4 s", rem token keras (token_report jadi ukuran).
- **Jadi prinsip**: kamera, ukuran shot, transisi, komposisi 9:16 → `CINEMATOGRAPHY.md` (baru, ≤ 60 baris). HARD LIMITS ditulis sekali di RULES.md (1–17).
- **Storyboard (S5)**: sekuens + busur kamera, kartu per shot di `STORYBOARD.md`, blocking semua shot sekaligus di `anim/autokey.json` (base `storyboard`), board bergambar `out/<slug>/storyboard/board_*.png`. Engine: `keys.py board` / `boardsheet` (baru), `check_shotlist.py` (baru, cek mekanis S3). Dibuktikan pada `projects/_sbtest` (salinan mc-thunder, shot 01–06): gate 0 FAIL, board dirender.
- **Agent**: mc-builder (opus), mc-keyer (opus, menjalankan kartu storyboard), **sound-designer** (sonnet, baru, hanya `audio/`), script-writer (opus, hanya tanpa script), formula-analyst (opsional), packager-qa (haiku, tanpa cek P1). Diarsipkan ke `legacy/agents/`: storyboard-director, set-builder, visual-director, camera-director, continuity-checker, originality-checker, paper-reviewer (salinan terpasang dipindah ke `~/.claude/skill-backups/minecraft-story-agents-installed-2026-12-01/`).
- **Suara**: `audio/SOUND_PLAN.md`, sumber rekaman / CC0 saja, -14 LUFS, true peak ≤ -1 dBTP, stems; persetujuan SFX dilipat ke GATE DRAFT.
- **Bersih-bersih**: P1.md, PIPELINE.md, TOOLS.md, RULES §F–I, skrip dan tes P1 → `legacy/p1/`. ownership.json + hook hanya untuk agent yang dipakai (+ `readonly_after_storyboard`). doctor tanpa RCON, + cek agent arsip yang masih terpasang + cek engine repo. Tes ditulis ulang (54 lolos). SKILL.md 23,4 KB → 12,3 KB.
- Backup sebelum rombak: `~/.claude/skill-backups/minecraft-story-backup-2026-12-01-pre-director.zip`.

# Perubahan 2026-12-01: optimasi batch 1 (dari hasil Phase 4)

- `gate.py` mengukur figur sebesar yang digambar renderer: bayi × 0,5, `sizes[id]` × skala key, kotak kepala ikut skala, bayi di act `carry` duduk di tangan pembawa. Dulu bayi dan anak diukur 1,8 m (keyer itw-04 melaporkan ini). Dicek pada 9 short: 6 sama persis, itw-04 0 FAIL (WARN palsu 217 → 200), itw-03 +1 FAIL (Ruby tertutup di shot 28, kemungkinan nyata), itw-02 +1 FAIL (bayi bc0 di-key di dalam sel yang dunia gate anggap padat; render menunjukkan ceruk).
- `mc-keyer`: maxTurns 70 → 55 sebagai rem keras, dan `out/<slug>/key-<n>/STATUS.txt` ditulis ulang setelah tiap gate supaya agent yang terpotong tetap meninggalkan laporan. Lewat ± 35 call: tidak ada still pass baru.

# Perubahan 2026-11-29: audit fase 3

- **Gate komposisi** (`scripts/mccheck/gate.py`): field `compose` per shot (ditulis autokey dari baris SHOTLIST: `see`, `count`, `open`). FAIL baru: SEE (figur/titik tak terlihat > 25 % frame), SEE_SMALL (median tinggi < min), COUNT, OPEN (frame 0 tanpa figur/titik: FAIL bila ada compose, WARN bila tidak; pesan memberi persen langit + dinding < 4 m). WARN COMPOSE_MISSING bila sebagian shot belum punya compose. Jumlah FAIL lama tidak berubah (mc-joaquin 3, itw-04 key-1 0). mc-keyer langkah 3 + R4 langkah 3 Komposisi.
- **Gold loop**: `scripts/gold/gold_check.py` (register / due / ingest / show) → `gold/videos/<slug>/perf.json`, lalu baris di `gold/LESSONS.md` / `gold/ANTI.md`. Statistik dari vidIQ (5 kredit) atau CSV YouTube Studio (gratis). Registry masih kosong.
- Script repo: `scripts/README.md` (indeks + panduan potong suara), one-off ke `scripts/archive/`, `scripts/sync_public_skills.py` (salin ke repo publik dengan scrub + scan bocor, dry run default, tidak pernah commit/push).

# Perubahan 2026-11-29: audit fase 2

- Agent baru bertool sempit (± 11k token konteks awal, bukan 62k seperti general-purpose): `mc-keyer` (R4, satu section, maxTurns 70, berhenti ± 45 panggilan), `mc-builder` (R3 Wave A, role world/fx, maxTurns 90), `paper-reviewer` (Fable, skor script ≥ 8.5 / shotlist ≥ 8.0 + edit). Dipasang dengan install.mjs; doctor 0 FAIL.
- Section keying ≤ 5 shot (`new_project.py --per 5`); KEYING_BRIEF.md hanya bagian cerita, tugas + aturan pindah ke agent mc-keyer. Proyek lama (itw-04) tetap pakai section-nya.
- `ENGINE_API.md` sekarang diakhiri **Gotchas** (sumber tangan: `scripts/mcshort/GOTCHAS.md`, ditempel oleh catalog.py).
- `scripts/mcshort/render_final.mjs`: final 2K dalam chunk yang mulai di batas shot, belah + ulang chunk gagal, lanjut dari chunk yang sudah jadi, concat + mux. Dites skala kecil di mc-joaquin (4620 f cocok).
- Formula ladder: satu pemilik (`cartoon-3d-short/references/formula-evolution-ladder.md`); `minecraft-shorts/references/formula-ladder.md` hanya berisi perubahan Minecraft (gambar = Remotion, bukan Replay Mod).

# Perubahan 2026-11-29: audit fase 1

- Bagian khusus P1 (prinsip lapisan, struktur project lapisan, Step 0.5 P1, Step 5–9) dipindah apa adanya ke `P1.md`. SKILL.md 29.6k → ±20k karakter; jalur R tidak berubah.
- Keying = Opus (tes Sonnet itw-04 sec 1 di bawah standar); render/captions = Bash background. Tabel model tunggal: memory `agent-models`.
- RULES.md §A: 4050 frame hanya untuk P1; jalur R = durasi VO terkunci.
- Backup zip dipindah ke `~/.claude/skill-backups/`. Tes: 53 lolos, 2 gagal (sama seperti sebelum perubahan, tes P1 `shot.mjs`). Doctor: 0 FAIL.

# Perubahan 2026-11-27: jalur R hemat token (target ≤ 3 % weekly per short)

- Infra bersama `scripts/mcshort/` (di repo animated-shorts) menggantikan infra per project: `core` (timing, kata, kamera, Short), `motion`, `waves`, **auto-keyer** (`autokey.py`: kamera dari 9 gerak baku, figur, act, re-aim/mundur otomatis ke zona aman), `build.py` (section → autokey → placeholder → gate, satu pemilik per shot), `keys.py` + `render_key.mjs` (frame kunci melewati dissolve, contact sheet 6 shot), `new_project.py` (scaffold infra + brief pendek + baris Root.tsx), `catalog.py` (→ `ENGINE_API.md`), `token_report.py` (biaya per fase dalam % weekly).
- `ENGINE_API.md` (± 3.9k token, dibuat dari kode): agent membacanya, bukan grep `src/`.
- SKILL.md jalur R: anggaran per fase, 9 aturan hemat untuk semua agent, tiga sesi orchestrator + STATE.md + OWNER, Wave A hanya item BUILD (maks 2 agent Opus, infra tanpa agent), section ≤ 7 shot dengan agent Sonnet baru (tes Sonnet vs standar lama di short pertama), maks 2 putaran still, review Sonnet dari contact sheet, render lewat Bash background.
- Diuji pada data itw-02 dan mc-chickenfall tanpa render final: parity timing (81 shot, 4599 f, 0 cue meleset), auto-key 3 shot PASS gate, build section 5–6 itw-02 PASS, sheet dirender (± 3.5 s per still).
- Belum terbukti: angka 3 % (ukur di short berikutnya dengan `token_report.py`), kualitas keying Sonnet.
- Backup: `~/.claude/skill-backups/minecraft-story-backup-2026-11-27-pre-thrift.zip`.

# Perubahan 2026-11-26 (2): engine Minecraft ikut di repo publik

- Engine render jalur R sekarang ada di repo shorts-studio-skills, folder `engines/minecraft/`: renderer (`src/minecraft/`), validator + stager set voxel (`npm run mc`), `scripts/mccheck`, ekstraktor tekstur, dan demo. **Tanpa tekstur Mojang**: user mengekstrak sendiri dari `.jar` Minecraft Java miliknya.
- R0: kalau engine tidak ada di project, salin dari `engines/minecraft/`, ekstrak tekstur, render demo. Berhenti dan tawarkan P1 hanya kalau user tidak punya Minecraft Java atau tes engine gagal.
- Diuji di salinan bersih: `npm install`, ekstrak dari jar 1.21.5, demo, gate 0 FAIL, plant test lolos, render mp4 1080×1920 210 frame dalam 15 s.

# Perubahan 2026-11-26: jalur R (Remotion) jadi default

- SKILL.md punya bagian baru **"Jalur R — Render Remotion tanpa game"** (R0–R7). Ini jalur yang sebenarnya dipakai untuk "The Tapper" (remake) dan "Mined, Not Born": VO dikunci dulu → SHOTLIST satu dunia (W0) → BUILD_PLAN + Wave A (world, fx, actors, infra) → Wave B keying per section dengan gate `scripts/mccheck` → draft + review → suara → final 2K 60 fps + stems + captions.
- Step 0 menanyakan jalur; P1 (Scarpet + BBS + ReplayMod) tetap ada sebagai opsi. Step 5–9 hanya untuk P1.
- R0 menghentikan pekerjaan kalau engine Minecraft (`src/minecraft/`, `scripts/mccheck/`, tekstur, render GPU) tidak ada di repo, supaya Claude tidak membangun renderer pengganti seadanya.
- Backup versi sebelumnya: `~/.claude/skill-backups/minecraft-story-backup-2026-11-26-pre-remotion-path.zip`.
- Tes: 55 lolos, 0 gagal. Doctor: 0 FAIL.

# Perubahan (audit 2026-11-24)

Tes: `node <skill>/tests/run_tests.mjs` → 54 lolos, 0 gagal. Tes ini tidak menjalankan Minecraft.

## Wajib kamu kerjakan setelah memasang versi ini
1. `node <skill>/scripts/install.mjs`, mulai sesi Claude Code baru, lalu `node <skill>/scripts/doctor.mjs` → 0 FAIL.
2. Copy ulang `scripts/mc/scarpet/*.sc` ke `<server>/config/carpet/scripts/`.
3. Di server: cek `/tick freeze status`, `/tick freeze on`, `/tick freeze off`. Tulis yang berfungsi ke `.rcon.json` (`tick_freeze`, `tick_unfreeze`).
4. Tes tiap app scarpet di game (SKILL.md Step 0.5 langkah 6).
5. Project lama: `off` yang merujuk **anchor** harus dikurangi 0.5 di x dan z (anchor sekarang = tengah blok), lalu compile ulang.

## Uji di game 2026-11-24 (setelah pasang)
- App scarpet diuji lewat RCON di `<mc-server>`: 14/14 lolos (detail di `scripts/mc/README.md`). Freeze = `tick freeze on|off` (sudah di `.rcon.json` root repo).
- `rcon.mjs`: "Too many blocks in the specified area" (fill > 32.768) sekarang dihitung gagal. Tes: 55 lolos.
- Server diubah dari peaceful ke **easy** (mob hostile hilang saat di-spawn di peaceful). `doMobSpawning` tetap false.

## Belum teruji di game
- `crowd.sc`, `actor.sc`, `env.sc`, `wall.sc` ditulis ulang/diperbaiki tanpa server untuk mengetesnya. Lihat `scripts/mc/README.md` bagian "Status uji app scarpet".
- Command freeze eksplisit (`tick freeze on|off`) belum dipastikan ada di versi Carpet-mu; karena itu dibuat bisa diatur lewat `.rcon.json`.
- Path hook berkutip (folder skill dengan spasi) teruji lewat `doctor.mjs`, belum di dalam Claude Code.

## Scarpet
- Trigonometri memakai derajat: sudut emas 137.5° (`crowd.wander`, `env.ignite`), `360 * i / n` (`wall`), `atan2` tanpa × 57.29, dan tanda yaw dibetulkan (`atan2(-dx, dz)`).
- `crowd.sc`: append `+=`, hapus entity `modify(e, 'remove')`, mob diberi tag `mcs_actor` + `PersistenceRequired` lewat NBT `spawn`, `wander`/`march` menghapus kerumunan lama dulu.
- `actor.sc`: beberapa aktor sekaligus (satu `follow` per aktor), punya `reset()`/`clear()`.
- `wall.sc`: `ring_now` tidak lagi mengubah kecepatan build secara permanen; ada `clear()`.

## shot.mjs / rcon.mjs
- Balasan error dari server (teks) sekarang dihitung gagal; shot berhenti dan exit 1.
- `kill @e[tag=mcs_actor]`, `player <nama> kill`, `forceload` boleh "gagal" (tidak ada yang perlu dikerjakan).
- Semua fake player project dikeluarkan sebelum spawn (`fakes_all` dari compile).
- Mob aktor default `NoAI:1b, Silent:1b, Invulnerable:1b`; `"ai": true` di visual.json untuk AI asli.
- Command freeze/unfreeze dari `.rcon.json`.
- Catatan kamera memuat yaw/pitch dan perintah `/tp @s …` untuk inspeksi framing.
- RCON tidak lagi menunggu 60 ms per command (hanya untuk balasan multi-paket).

## compile_shots.mjs
- Anchor = tengah blok (x+0.5, z+0.5).
- `pre` dibuka dengan `forceload add <bbox set>`.
- Key kamera punya `yaw` dan `pitch`.
- WARN kalau `fov` berubah di dalam satu shot (engine replaymod).

## Baru
- `scripts/assemble.mjs`: cek jumlah frame + resolusi tiap render, concat dengan potong tepat per shot, buat `audio/mix.wav` kalau belum ada, mux → `final.mp4` tepat 4050 frame.
- `scripts/install.mjs`: pasang agent ke `~/.claude/agents` dengan path hook sesuai lokasi skill.
- `scripts/doctor.mjs`: cek Node, ffmpeg, agent terpasang, dan hook benar-benar menolak (exit 2).

## Angka dan dokumen
- Target kata 347–368 (= VO 2:10–2:14 pada 160–165 wpm), satu sumber di `word_count.mjs`. Cek `--audio` sekarang 2:10–2:14 (dulu 2:12–2:15).
- Node 18+ di semua dokumen.
- Dihapus: `word_timing.py`, `overlap_check.py`, `check_skin.py` (duplikat versi `.mjs`).
- Step 8 tidak lagi membangun set terpisah (prep sudah membangun). Step 9: assembly = orchestrator, `packager-qa` hanya PUBLISH/captions/QA.
- Path lama di TOOLS §2, `build_schem.py`, komentar `rcon.mjs` dibetulkan.

## Belum dikerjakan
- Script alignment VO → `TIMING.md` + `words.json` (Step 7 masih manual).
- Generate camera path ReplayMod dari `camera.keys` (masih input manual per shot).
- Pemasangan skin ke client (manual, Step 4).
- Cek subject tertutup blok dan jarak kamera vs `size` di compile.
- Hook Bash untuk agent selain set-builder; pemisahan wilayah antar set-builder.

## Perubahan 2026-12-01: optimasi batch 2 (cek set)

- Baru `scripts/mccheck/sets.py <slug>`: FAIL kalau set yang di-stage (`public/<stage>/<id>/world.json`) beda dari
  sumbernya (STALE), varian belum di-stage (UNSTAGED), set tanpa file sumber (NOSET), atau kamera ber-backtick di SHOTLIST
  tidak ada di anchors.json (NOCAM). `build.py` menjalankannya tiap build (satu baris, tidak memblokir keyer).
- mc-builder (world): sets.py 0 FAIL sebelum lapor; tiap varian wajib punya >= 1 kamera (`"cameras": []` ditolak
  mc-stage dan menghentikan skrip stills). SKILL.md R3 langkah 4: sets.py 0 FAIL sebelum keying.
- Temuan itw-04: 12 varian bersih basi (di-stage sebelum bukit + desa ditambahkan; 4 varian tanpa kamera gagal di-stage).
  `mcq set/probe/ground` memberi blok lama (keyer mengira "set late tidak punya bukit"), dan shot 12, 38, 39, 58 di final
  memakai set basi (58: tanpa bukit). Set sudah di-stage ulang (backup world.json lama di
  ~/.claude/skill-backups/phase3-2026-11-29/itw04-stale-stage/); shot di final BELUM di-render ulang.
- render_final.mjs 2K: sudah terbukti di produksi (mc-thunder 4200 f, itw-04 7824 f; semua chunk lolos percobaan pertama).


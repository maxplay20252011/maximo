# Install (Windows)

1. Folder skill: `~\.claude\skills\minecraft-story` (disebut `SKILL/` di dokumen lain). Skrip skill
   dipanggil dengan path absolut; skrip engine (`scripts/mcshort`, `scripts/mccheck`) ada di repo animated-shorts.
2. **Pasang agent**: `node .claude/skills/minecraft-story/scripts/install.mjs`, lalu mulai sesi
   Claude Code baru.
   - Agent: `script-writer`, `formula-analyst` (opsional), `mc-builder`, `mc-keyer`, `sound-designer`, `packager-qa`.
   - Agent dengan hook kepemilikan (`scripts/guard_paths.mjs`, wilayah di `ownership.json`): script-writer,
     formula-analyst, sound-designer, packager-qa. mc-builder dan mc-keyer dijaga `build.py` (satu pemilik per shot).
   - Cek: `node .claude/skills/minecraft-story/scripts/doctor.mjs` → harus `0 FAIL`. Path hook yang
     salah tidak memblokir apa pun (kode keluar 1, bukan 2), jadi cek ini wajib.
   - Setelah mengubah `agents\*.md` atau memindah folder skill, jalankan `install.mjs` lagi.
3. Node 18+, Python 3 + Pillow, `ffmpeg/ffprobe` di PATH.
4. Engine Minecraft Remotion di repo (SKILL.md R0) dan tekstur dari `.jar` Minecraft Java milikmu sendiri.

**Tes:** `node .claude/skills/minecraft-story/tests/run_tests.mjs` → `0 gagal`.

# Prompt pembuka

```
/minecraft-story
Project baru: <slug>.
Script: sudah ada, saya tempel di bawah. Pakai apa adanya, jangan diubah atau dinilai.
VO: <suara saya, file vo.wav di projects/<slug>/audio/  |  ElevenLabs, tanya dulu sebelum pakai kredit>.
Skin: projects/<slug>/assets/skins/.
Jalan terus sampai GATE STORYBOARD, tunjukkan board-nya.

<script>
```
Tanpa script: ganti baris Script dengan `Script: tulis dari ide ini: <ide>` (+ script referensi di `refs/` kalau ada).
Lanjut di tiap gate cukup: `lanjut` / `revisi: ...`.

# File penting

| File | Isi |
|---|---|
| `SKILL.md` | alur S0–S8, dua gate (STORYBOARD, DRAFT) |
| `RULES.md` | HARD LIMITS (satu-satunya daftar), format SCRIPT.md, originality sebagai info |
| `CINEMATOGRAPHY.md` | prinsip kamera, ukuran shot, transisi, komposisi 9:16, kapan tiap gerak autokey |
| `VOICE.md` | suara script yang diinginkan (hanya untuk script tulisan Claude) |
| `ENGINE_API.md` | field, act, FX, alat engine (dibuat `scripts/mcshort/catalog.py` di repo) |
| `SERIES_LOG.md` | satu baris per short (cek kemiripan, info) |
| `gold/` | pelajaran dari short yang performanya top / bawah |
| `ownership.json` | wilayah tulis agent ber-hook |
| `scripts/word_count.mjs` | jumlah kata + estimasi durasi (info) |
| `scripts/check_skin.mjs` | validasi PNG skin |
| `scripts/overlap_check.mjs` | kemiripan teks vs referensi (info, saat Claude menulis dari referensi) |
| `scripts/install.mjs` / `doctor.mjs` | pasang agent / cek instalasi + hook |
| `legacy/` | jalur P1 dan agent lama, diarsipkan 2026-12-01 (tidak dipasang) |

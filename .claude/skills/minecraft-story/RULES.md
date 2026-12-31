# RULES

## HARD LIMITS (satu-satunya daftar; file lain merujuk ke sini, tidak mengulang)
Batas ini tidak dilanggar demi selera. Semua hal lain (gerak, ukuran shot, panjang shot, transisi) adalah prinsip di
`CINEMATOGRAPHY.md` dan boleh dilanggar kalau beat-nya menuntut.

**Teknis**
1. Kaki di atas blok padat (bunga, rumput, karpet, slab di titik kaki = menembus). `mcq ground` memberi tinggi asli.
2. Tidak ada yang tembus blok, tidak ada z-fighting.
3. Kamera tidak pernah di dalam blok.
4. Figur dan subjek di zona aman Shorts: x 4–84 %, y 8–75 % (bawah 25 % = tanah, atap, atau langit).
5. Entri `compose` (see / min / count / open) tidak boleh dilemahkan supaya gate lolos: perbaiki kamera atau staging.
6. Satu pemilik per shot (`build.py` berhenti kalau section menyentuh shot section lain).
7. Keyer tidak menyentuh `src/`. Builder hanya MENAMBAH ke file renderer bersama (short lama harus render sama).
8. Jangan membangun renderer pengganti seadanya kalau engine tidak ada (lihat R0 di SKILL.md): berhenti dan lapor.
9. Tekstur Mojang tidak di-commit dan tidak dibagikan.
10. Final 2K di-render per chunk (`render_final.mjs`), tidak pernah satu kali jalan.

**Keputusan user**
11. Gambar jatuh tepat pada katanya (`@word` = frame kata di `words.json`).
12. Tidak ada figur yang beku: semua figur idle, termasuk figuran.
13. Tanpa kartu judul, tanggal, atau tempat.
14. Tanpa depth of field (lens McPost mati).
15. Botak, kecuali cerita butuh rambut.
16. Suara: VO mengalir tanpa jeda panjang; SFX dari sound Minecraft atau rekaman CC0, bukan sintetis; mix -14 LUFS,
    true peak ≤ -1 dBTP, musik di-duck di bawah VO; stems `vo / sfx / music / mix_no_music / mix`.
17. Kirim: keys 30 fps, final 60 fps; nama file final = judul upload (aman untuk Windows); caption green-screen
    (skill `captions`, `--fps 60`) selalu ikut. ElevenLabs atau layanan berbayar lain: minta OK dulu.

**Kebiasaan kerja (hemat, berlaku untuk sutradara dan semua agent)**
- Jangan grep/baca `src/`: baca `ENGINE_API.md`; satu field `mcq.py keys <field>`, satu act `mcq.py acts <kind>`.
- Tanya `mcq` (`shot | at | words | set | probe | ground | gate`), jangan buka JSON besar (direction, world, plan).
- Gate dulu, gambar belakangan. Baca contact sheet (`sheet_*.png`, `board_*.png`), bukan still satu-satu.
- Render panjang (draft, final, captions) = Bash `run_in_background`, bukan agent. Sutradara tidak memantau agent
  background; ia membaca laporan akhirnya.
- Output pendek (`tail`/`grep`), Edit bukan Write seluruh file, jangan Read ulang file yang baru diedit.
- Agent yang konteksnya sudah besar: tulis `STATUS.txt`, lalu agent BARU melanjutkan (lebih murah daripada terus tumbuh).
- Biaya diukur, bukan dipakai sebagai rem: `python scripts/mcshort/token_report.py since <mulai fase>` → `STATE.md`.

## Format SCRIPT.md
```
# <Judul kerja>
WORLD RULE: <1 kalimat>            (opsional untuk script dari user)
## VOICEOVER
B01 | In this town, EVERYONE is born with a timer above their head.
B02 | ...
## TRANSLATION (ID)                 (opsional)
## TITLES                           (opsional)
```
- Script dari user: disalin apa adanya. Yang boleh ditambah hanya id beat `Bxx | ` di depan baris dan judul bagian
  di atas. Kata-katanya tidak diubah satu huruf pun, juga tidak dinilai.
- Script tulisan Claude (`script-writer`): gaya di `VOICE.md`; ditulis sekali, user membaca, lanjut.
- Jumlah kata + estimasi durasi (`scripts/word_count.mjs`) hanya dilaporkan satu baris, tidak pernah memblokir.
  Durasi video = durasi VO terkunci.

## Originality (info, bukan gate)
- `SERIES_LOG.md`: satu baris per short saat script dipakai. Kalau situasi + hasil mirip salah satu dari 3 short
  terakhir format yang sama, tulis satu baris peringatan ke user. Tidak ada FAIL.
- Saat Claude menulis dari script referensi: `node SKILL/scripts/overlap_check.mjs SCRIPT.md refs/` sebagai info.
  Yang tidak boleh: menyalin kalimat, twist, nama karakter, atau kalimat tanda tangan creator lain.

## Visual
- Tiap karakter utama memakai skin dari `CAST.md`; ciri skin terbaca di close-up pertamanya.
- 9:16 (1080×1920) untuk Shorts. Tanpa logo Mojang/Minecraft, brand asli, atau karakter/IP milik orang lain.

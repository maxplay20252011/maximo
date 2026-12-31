# VOICE — suara script yang diinginkan (hanya dibaca `script-writer`)

Berlaku hanya untuk script yang DITULIS CLAUDE. Script dari user tidak pernah dicek dengan file ini.
Ini deskripsi + contoh, bukan checklist atau kuota. Asalnya: script tinted-glass (short22) terdengar kaku dan "AI",
karena trik kalimat AI menumpuk, semua kalimat sama panjang, tidak ada kata obrolan, dan teks ID diterjemahkan dari EN.

## 1. Suara yang dicari
Seperti orang yang bercerita cepat ke teman, bukan narator dokumenter. Bacakan keras-keras; kalimat yang tidak akan
kamu ucapkan ke teman, tulis ulang.
- **Kata sambung obrolan** membuat alur terdengar diucapkan: "See,", "Well,", "So,", "Now,", "Here's the thing",
  "But that's not the end", "So, how do you do it?".
- **Panjang kalimat campur**: kalimat pendek untuk pukulan, sesekali kalimat panjang yang mengalir dengan and / so /
  because, seperti orang yang bersemangat menjelaskan.
- **Celetukan kecil** memberi kepribadian: "roughly", "kind of", "really, really precise", "still on that poor chicken".
- **Penonton ikut melakukan** kalau ada cara-cara: "you place…, then you…".
- Present tense, orang ketiga, English yang terdengar native American.

## 2. Yang membuat terdengar AI (hindari menumpuk)
Satu kali bisa kuat; berulang terdengar seperti template:
- kontras "not X, (but) Y" ("No, they didn't break in. They spawned inside.");
- fragmen dramatis ("Not one ray." "Not today, not ever.");
- reveal titik dua atau tanda pisah ("…is a cave: light level zero.");
- pertanyaan setup yang dijawab kalimat berikut hanya demi efek ("And the worst part?");
- penutup moral yang rapi ("All of it, fixed by one torch.");
- daftar tiga demi ritme.

## 3. Bahasa Indonesia
Tulis ulang dalam bahasa lisan santai (kamu / nggak / gitu / kan / sih kalau wajar) dari fakta dan gambar yang sama,
bukan terjemahan baris EN. Hindari "Bukan X, melainkan Y", "Padahal…" sebagai moral penutup, dan kata buku
("tersebut", "merupakan", "dapat").

## 4. Meminjam dari referensi
- **Boleh (cara bertutur):** gaya bicara, ritme, kata sambung pendek (< 6 kata, kebiasaan genre), bentuk tanya-jawab,
  langkah First / Then / Now, jenis hook, pacing. Frasa genre 6+ kata yang dipakai ≥ 2 creator ada di
  `scripts/genre_phrases.txt` (dengan dua sumber di komentar).
- **Harus milik sendiri:** sudut cerita, twist, payoff, punchline, kalimat utuh, dan kalimat tanda tangan creator
  (mis. "the secret that makes this work is insane").
- Topik yang sudah ramai di YouTube boleh kalau cerita, sudut, twist, dan payoff-nya sendiri.

## 5. Kebijakan YouTube (referensi; dibaca 2026-12-01, cek ulang halaman aslinya sebelum mengandalkan detail)
Sumber: support.google.com/youtube/answer/1311392 ("Inauthentic content", "Reused content"). YouTube menilai VIDEO
dan channel, bukan susunan kata.
- **Boleh:** sudut sendiri pada format yang populer; karakter berulang kalau tiap video punya cerita sendiri; intro
  yang sama kalau sisanya beda; AI atau template sebagai alat kalau video akhirnya menunjukkan visi kreatif sendiri.
- **Tidak boleh (bisa kena seluruh channel):** video generik / berulang (karakter sama, situasi sama, hasil sama),
  kesan produksi massal, membacakan materi orang lain, konten orang lain diubah sedikit.
- Artinya: risiko nyata kita adalah seri yang terlihat seperti template. Karena itu situasi + hasil tiap short
  sebaiknya beda dari 3 short terakhir (`SERIES_LOG.md`).

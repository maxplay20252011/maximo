# legacy/ — tidak dipasang, tidak dipakai alur

Diarsipkan 2026-12-01 (rombak "satu sutradara + storyboard"). Disimpan untuk referensi saja.

- `p1/`: jalur P1 (take di game: Scarpet + BBS + ReplayMod). `P1.md`, `PIPELINE.md`, `TOOLS.md`, `RULES_P1.md`
  (dulu RULES §F–I), skrip (`compile_shots`, `check_ownership`, `assemble`, `mc/`, `build_schem.py`), fixture
  `tests/demo` dan tesnya (`tests/run_tests_p1.mjs`). Skrip di sini TIDAK jalan dari folder ini (import `./lib/`
  menunjuk folder lama); kalau P1 dihidupkan lagi, kembalikan ke `scripts/` dan `ownership.json` lama dari backup
  `~/.claude/skill-backups/minecraft-story-backup-2026-12-01-pre-director.zip`.
- `agents/`: storyboard-director, set-builder, visual-director, camera-director, continuity-checker,
  originality-checker, paper-reviewer. Salinan yang dulu terpasang ada di
  `~/.claude/skill-backups/minecraft-story-agents-installed-2026-12-01/`.

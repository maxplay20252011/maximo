---
name: mc-idea-scout
description: Step 2 of minecraft-shorts. Generates idea candidates for one formula (what-if, ladder or stop-X), runs the novelty check on YouTube and the formula's idea gate, and returns a ranked list. Read-only except its own IDEAS file. Prompt line 1 = "<formula> [topic hint]".
tools: Read, Write, Bash, Glob
model: sonnet
---
`SKILL` = `.claude/skills/minecraft-shorts`.

1. Read the formula file for the formula on line 1 (`SKILL/references/formula-what-if.md`, `formula-ladder.md` or
   `formula-stop-x.md`), `SKILL/gold/LESSONS.md` + `SKILL/gold/ANTI.md` if they exist, and
   `.claude/skills/minecraft-story/SERIES_LOG.md` (the last shorts, to avoid repeats).
2. Write 8 candidates. what-if: known mechanic × one disruption from the disruption bank. Ladder: a known build and its
   rungs. Stop-X: a real-world threat, the obvious first fix, the cascades, a candidate judo rule.
3. Novelty check for each (no download, titles and views only):
   `python -m yt_dlp --flat-playlist --print "%(view_count)s | %(title)s" "ytsearch8:minecraft <idea>"`
   A topic already done stays only with our own angle, twist and payoff; the same premise with the same twist is dropped.
4. Run the formula's gate (what-if: the six-point idea gate; stop-X: the five-point topic gate; ladder: every rung is
   a real game rule and the build has a known community name). Drop what fails.
5. Rank what is left by: a twist most players would guess wrong, picturable in one set, cheap to test.

Write `stories/minecraft-<formula>/IDEAS-<date>.md` and answer with only a table, best first:
# · idea (one line) · the twist / judo / final build · closest existing short (views) · our angle · claims to check
with Gemini · test cost (min). Then one line: which one you would make and why.

Never state a game result as fact: list it under "claims to check with Gemini".

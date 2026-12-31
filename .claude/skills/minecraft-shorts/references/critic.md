# Script critic rubric (used by agent `mc-script-critic`, both modes, every formula)

Input: SCRIPT.md + FACTS.md (+ the reference beat map if there is one). The critic answers with the table, the total,
and the 3 most valuable fixes as rewritten lines. It never rewrites the whole script.

Score each 0-10, total = weighted mean. Gate: total ≥ 8.0, Substance ≥ 8, and no other line below 6.

| # | Criterion (weight) | 10 looks like |
|---|---|---|
| 1 | Hook (×2) | first 2 s: a concrete question or claim a player can't ignore; no "in this video"; shows, doesn't answer |
| 2 | Substance (×2) | every beat = a real mechanic + its result; no filler jokes, no similes; numbers checked in FACTS.md; no slop (SKILL.md *Shared rules*): nothing every player knows, no repeats, no size word without its number, no hype without a fact |
| 3 | Curiosity chain (×1.5) | each answer opens the next "but/except"; a number is answered one line later; a false relief |
| 4 | Ending (×1.5) | what-if: twist as the last words; ladder: names the build; stop-X: judo payoff. Unexpected but fair, set up earlier, last line ≤ 8 words, loops to the hook if possible |
| 5 | Picturable (×1) | each line has one clear in-game picture on its key word (build, number board, arrow, chase) |
| 6 | Voice (×1) | minecraft-story VOICE.md: spoken, short words, no AI tells (no "delve", "game-changer", lists of three) |
| 7 | Originality (×1) | own topic/spin vs the reference and YouTube; formula borrowed, lines and jokes not |
| 8 | Length + ID (×0.5) | word count fits the formula's pace (SKILL.md *Pace* table); `scripts/syllables.py` shows ID ≤ 1.3× EN syllables per beat; casual gamer Indonesian |

Also flag: any claim without a FACTS.md row (Gemini answer + version, or an in-game test), any [T] line without a
fallback line, any line whose picture would need a mod or a non-vanilla look, and every slop line (quote it, then
give the fact that replaces it or say to cut it).

# Formula C for Minecraft: "How you built X" (the evolution ladder)

**The formula itself lives in one file:** `.claude/skills/cartoon-3d-short/references/formula-evolution-ladder.md`
(the measurements, beat table, rules, picture rules). Read it first. This file holds ONLY what changes for Minecraft.
The "How to stop X" variant has its own file: `formula-stop-x.md`.

Gap check 2026-11-12: no Minecraft short found using this ladder; long-form "dirt to diamond" upgrade videos show
the upgrade ladder already pulls Minecraft viewers.

## Why this one is steadier than the what-if formula
The what-if formula lives or dies on ONE surprising answer: the same format can land anywhere from a few hundred views to millions.
The ladder doesn't need a surprise. Retention comes from **the build changing every 4-6 s**, and every viewer has
lived the struggle (mobs at night, zombies at the door, empty farms). Even a weak ladder is a satisfying build timelapse.

## Minecraft changes to the core formula
- **The thing = a known Minecraft build**; the last line names it ("Congratulations, you have built a [build].").
- **Length:** start with the 30-40 s version (Pace table in SKILL.md): the what-if hit proved ~30 s works in this
  niche. The 55-65 s version is allowed.
- **Every rung is a real game rule, tested in-game** before the script is final (edition + version noted; Java and
  Bedrock differ). The comments will correct a wrong rung, and that kills trust.
- **Jokes = real Minecraft facts** instead of real history (the creeper started as a pig model with its size numbers
  mixed up; cats scare creepers; phantoms come after 3 nights without sleep). Check each with Gemini and write the
  answer + the Minecraft Wiki page in FACTS.md.
  The cosy tag's third item is such a fact.
- **Failures are mob or game-rule events** (a mob walks in, a door is broken, a farm stays empty, a creeper blows a hole);
  **fixes are a block + a place** ("an iron door with a button", "slabs on the roof").
- Use the community's real names for stages (spawning floor, drop chute, AFK spot, kill chamber).
- **The antagonist is one recognisable mob with a name tag** shown above its head (a zombie called "Gerald").
- The twist rung answers "why is the build shaped like that?" with the real game rule.

## Picture (both modes)
- ONE world that grows: the build's stages are stages of one set, recorded (script-only) or taken by the bot
  (in-game) in order. Never a new location per rung.
- Failure shot: the mob acts on its word; build shot: blocks appear timed to the noun (fast-forward build in
  script-only, `fx.buildSeq` in in-game mode).
- Cutaways for anything underground (a glass side wall or spectator through the ground). Final shot: big pull-back to
  the finished build working, every past rung visible.

## Title + metadata
- "How you invented the [build] in Minecraft" / "How a [primitive] becomes a [build]".
- Description: one sentence + edition/version. Tags: minecraft, minecraft tips, minecraft farm/build.

## Topics that fit (each rung is a real mechanic)
| Ladder | Rungs (real rules) | Antagonist |
|---|---|---|
| Dark pit → **mob farm** | dark floor (light 0) → water streams → caves steal the spawns (mob cap) → build in the sky → nothing spawns within 24 blocks → 22-block drop = half a heart | zombie "Gerald" |
| 3 villagers → **iron farm** | villagers + beds → zombie scares them → golems spawn → golems wander off → drop + lava/kill blade | the zombie in the box |
| Dirt hut → **mob-proof base** | dirt hole → wooden door (zombies break it on Hard) → iron door + button → creeper wall hole → cat (creepers avoid cats) → torches (spawn at light 0) → slabs on the roof | creeper |
| Walking in the Nether → **ice highway** | lava + ghasts → cobble tunnel → piglins (wear gold) → rails → boat on blue ice | ghast |
| Chests on the floor → **item sorter** | one chest full → many chests → hoppers → hopper + comparator filter | your own mess |
| Wheat by hand → **auto farm** | trampled by jumping → fence → villager farmer + composter → hopper minecart | rabbit / chicken |
Done already (don't repeat): raid farm, cobblestone generator.

## Checklist before you call a script done
- [ ] Hook = primitive version + the threat in the first ~3 s
- [ ] One named antagonist mob for the whole ladder; every attack cleverer than the last
- [ ] Every rung = a visible failure + a fix (block + place); connectors So / But / Except, never "and then"
- [ ] Every rung rule has a FACTS.md row (Gemini answer + version) and was tested in-game
- [ ] About every second rung named with the community's real stage name
- [ ] Twist rung answers "why is the build shaped like that?"
- [ ] Last line: "Congratulations, you have built a [build]." Nothing after it
- [ ] Word count inside the Pace table; `scripts/syllables.py` passes; `mc-script-critic` passed
- [ ] Title = start state → end state; EN + ID titles

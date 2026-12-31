#!/usr/bin/env node
// Regresi skill minecraft-story (alur sutradara + storyboard, sejak 2026-12-01):
//   node ~/.claude/skills/minecraft-story/tests/run_tests.mjs
// Tes lama jalur P1 (compile_shots, check_ownership, shot.mjs, rcon) ada di legacy/p1/tests/.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const SKILL = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const node = (args, input) => spawnSync(process.execPath, args, { encoding: "utf8", input });
let pass = 0, failN = 0;
const ok = (name, cond, out = "") => {
  if (cond) { pass++; console.log(`  ✓ ${name}`); }
  else { failN++; console.log(`  ✗ ${name}\n${String(out).split("\n").map((l) => "      " + l).join("\n")}`); }
};
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "mcs-test-"));

console.log("guard_paths (hook)");
const guard = (agent, input) => node([path.join(SKILL, "scripts/guard_paths.mjs"), agent], JSON.stringify(input));
const fp = (rel) => ({ tool_name: "Write", tool_input: { file_path: `E:\\animated-shorts\\projects\\demo\\${rel.replace(/\//g, "\\")}` } });
const st = (agent, rel) => guard(agent, fp(rel)).status;
ok("sound-designer → audio/SOUND_PLAN.md boleh", st("sound-designer", "audio/SOUND_PLAN.md") === 0);
ok("sound-designer → audio/sfx_raw/door.wav boleh", st("sound-designer", "audio/sfx_raw/door.wav") === 0);
ok("sound-designer → audio/music/bgm.wav boleh", st("sound-designer", "audio/music/bgm.wav") === 0);
ok("sound-designer → audio/vo.wav ditolak", st("sound-designer", "audio/vo.wav") === 2);
{
  const r = guard("sound-designer", fp("audio/words.json"));
  ok("sound-designer → audio/words.json ditolak + pesan BACA SAJA", r.status === 2 && /BACA SAJA setelah GATE STORYBOARD/.test(r.stderr), r.stderr);
}
ok("sound-designer → REQUESTS/sound-designer__x.md boleh", st("sound-designer", "REQUESTS/sound-designer__x.md") === 0);
ok("script-writer → SCRIPT.md boleh", st("script-writer", "SCRIPT.md") === 0);
ok("script-writer → SHOTLIST.md ditolak", st("script-writer", "SHOTLIST.md") === 2);
ok("script-writer → STORYBOARD.md ditolak", st("script-writer", "STORYBOARD.md") === 2);
ok("formula-analyst → FORMULA.md boleh", st("formula-analyst", "FORMULA.md") === 0);
ok("formula-analyst → SCRIPT.md ditolak", st("formula-analyst", "SCRIPT.md") === 2);
ok("packager-qa → PUBLISH.md boleh", st("packager-qa", "PUBLISH.md") === 0);
ok("packager-qa → captions.srt boleh", st("packager-qa", "captions.srt") === 0);
ok("packager-qa → anim/autokey.json ditolak", st("packager-qa", "anim/autokey.json") === 2);
ok("tulis di luar projects/ ditolak", guard("sound-designer", { tool_name: "Write", tool_input: { file_path: "C:\\tmp\\x.md" } }).status === 2);
ok("agent arsip (camera-director) tidak dikenal → ditolak", st("camera-director", "SCRIPT.md") === 2);
ok("tool tanpa path → lolos", guard("sound-designer", { tool_name: "Write", tool_input: {} }).status === 0);
ok("input bukan JSON → ditolak", node([path.join(SKILL, "scripts/guard_paths.mjs"), "sound-designer"], "{rusak").status === 2);

console.log("ownership.json");
{
  const o = JSON.parse(fs.readFileSync(path.join(SKILL, "ownership.json"), "utf8"));
  ok("agent ber-hook = formula-analyst, script-writer, sound-designer, packager-qa",
    JSON.stringify(Object.keys(o.agents).sort()) === JSON.stringify(["formula-analyst", "packager-qa", "script-writer", "sound-designer"]), Object.keys(o.agents));
  ok("tidak ada sisa P1 (wave / bash_forbidden / compile_shots)", !o.wave && !o.bash_forbidden && !o.compile_shots);
  ok("readonly_after_storyboard memuat STORYBOARD.md dan audio/vo.wav", o.readonly_after_storyboard.includes("STORYBOARD.md") && o.readonly_after_storyboard.includes("audio/vo.wav"));
}

console.log("agents/");
{
  const LEGACY = ["storyboard-director", "set-builder", "visual-director", "camera-director", "continuity-checker", "originality-checker", "paper-reviewer"];
  const files = fs.readdirSync(path.join(SKILL, "agents")).filter((f) => f.endsWith(".md"));
  ok("6 agent aktif", JSON.stringify(files.map((f) => f.replace(/\.md$/, "")).sort()) ===
    JSON.stringify(["formula-analyst", "mc-builder", "mc-keyer", "packager-qa", "script-writer", "sound-designer"]), files);
  for (const f of files) {
    const t = fs.readFileSync(path.join(SKILL, "agents", f), "utf8").split(String.fromCharCode(13)).join("");
    const fm = t.match(/^---\n([\s\S]*?)\n---/);
    ok(`${f}: frontmatter name/description/model`, fm && new RegExp(`^name: ${f.replace(/\.md$/, "")}$`, "m").test(fm[1]) && /^description: /m.test(fm[1]) && /^model: (opus|sonnet|haiku)$/m.test(fm[1]), fm?.[1]);
    ok(`${f}: tidak menyebut agent arsip`, !LEGACY.some((n) => t.includes(n)));
  }
  const model = (n) => fs.readFileSync(path.join(SKILL, "agents", `${n}.md`), "utf8").match(/^model: (\w+)$/m)?.[1];
  ok("model: builder/keyer/script-writer opus, sound-designer sonnet, packager-qa haiku",
    model("mc-builder") === "opus" && model("mc-keyer") === "opus" && model("script-writer") === "opus" && model("sound-designer") === "sonnet" && model("packager-qa") === "haiku");
  for (const n of LEGACY) ok(`legacy/agents/${n}.md diarsipkan`, fs.existsSync(path.join(SKILL, "legacy", "agents", `${n}.md`)));
}

console.log("dokumen skill");
{
  const read = (f) => fs.readFileSync(path.join(SKILL, f), "utf8");
  const skill = read("SKILL.md"), rules = read("RULES.md"), cine = read("CINEMATOGRAPHY.md");
  ok("SKILL.md tanpa 2:15 / 4050 / GATE 1", !/2:15|4050|GATE 1\b|GATE 2a|GATE 3\b/.test(skill));
  ok("SKILL.md punya GATE STORYBOARD dan GATE DRAFT", /GATE STORYBOARD/.test(skill) && /GATE DRAFT/.test(skill));
  ok("RULES.md tanpa jendela kata 347–368", !/347|368 kata|368 words/.test(rules));
  ok("HARD LIMITS ditulis sekali", (rules.match(/^#+ .*HARD LIMITS/gm) ?? []).length === 1 && !/^#+ .*HARD LIMITS/m.test(skill));
  ok("CINEMATOGRAPHY.md ≤ 60 baris + kalimat penutup", cine.trimEnd().split("\n").length <= 60 && /boleh dilanggar kalau beat-nya menuntut/.test(cine));
  for (const f of ["P1.md", "PIPELINE.md", "TOOLS.md"]) ok(`${f} pindah ke legacy/p1/`, !fs.existsSync(path.join(SKILL, f)) && fs.existsSync(path.join(SKILL, "legacy", "p1", f)));
}

console.log("word_count (info)");
{
  const s = path.join(tmp, "SCRIPT.md");
  fs.writeFileSync(s, "# T\n\n## VOICEOVER\nB01 | In this world, babies hatch from eggs.\nB02 | Nobody asks why.\n\n## TRANSLATION (ID)\nx\n");
  const r = node([path.join(SKILL, "scripts/word_count.mjs"), s]);
  ok("script pendek tetap exit 0 (tidak ada target kata)", r.status === 0 && /kata\s*: 10/.test(r.stdout), r.stdout + r.stderr);
  ok("file tidak ada → exit 1", node([path.join(SKILL, "scripts/word_count.mjs"), path.join(tmp, "nope.md")]).status === 1);
}

console.log("check_skin / overlap_check");
{
  const skins = path.join(tmp, "skins"); fs.mkdirSync(skins);
  fs.writeFileSync(path.join(skins, "bad.png"), "bukan png");
  const r = node([path.join(SKILL, "scripts/check_skin.mjs"), skins]);
  ok("check_skin jalan dan menolak file bukan PNG", r.status !== 0 && /bukan PNG/.test(r.stdout + r.stderr), r.stdout + r.stderr);
  const refs = path.join(tmp, "refs"); fs.mkdirSync(refs);
  fs.writeFileSync(path.join(refs, "ref.md"), "In this town, people float when they sleep and nobody knows why.");
  const o = node([path.join(SKILL, "scripts/overlap_check.mjs"), path.join(tmp, "SCRIPT.md"), refs]);
  ok("overlap_check jalan tanpa error", !/Error|at file:/.test(o.stderr), o.stdout + o.stderr);
}

fs.rmSync(tmp, { recursive: true, force: true });
console.log(`\n${pass} lolos, ${failN} gagal`);
process.exit(failN ? 1 : 0);

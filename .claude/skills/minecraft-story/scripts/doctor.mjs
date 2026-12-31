#!/usr/bin/env node
// Cek instalasi sebelum mulai project. Exit 1 kalau ada FAIL.
//   node <skill>/scripts/doctor.mjs            cek lokal (Node, ffmpeg, agent terpasang, hook kepemilikan, engine repo)
//   node <skill>/scripts/doctor.mjs --agents-dir <folder>
// Yang paling penting: hook kepemilikan. Kalau path guard_paths.mjs di agent salah, hook keluar dengan kode 1
// (bukan 2) dan Claude Code TIDAK memblokir apa pun — kunci terbuka tanpa peringatan. Cek ini menangkapnya.
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { SKILL_DIR, defaultAgentsDir, sourceAgents, renderAgent, hookPaths } from "./lib/agents.mjs";

const argv = process.argv.slice(2);
const ai = argv.indexOf("--agents-dir");
const agentsDir = ai >= 0 ? path.resolve(argv[ai + 1]) : defaultAgentsDir();
let fails = 0, warns = 0;
const ok = (m) => console.log(`  OK    ${m}`);
const warn = (m) => { warns++; console.log(`  WARN  ${m}`); };
const fail = (m) => { fails++; console.log(`  FAIL  ${m}`); };
const same = (a, b) => path.resolve(a).replace(/\\/g, "/").toLowerCase() === path.resolve(b).replace(/\\/g, "/").toLowerCase();

console.log("Lingkungan");
const major = +process.versions.node.split(".")[0];
major >= 18 ? ok(`Node ${process.versions.node}`) : fail(`Node ${process.versions.node} — butuh 18+`);
for (const bin of ["ffmpeg", "ffprobe"]) {
  const r = spawnSync(bin, ["-version"], { encoding: "utf8" });
  r.status === 0 ? ok(`${bin} ada di PATH`) : fail(`${bin} tidak ada di PATH (dipakai word_count --audio, render, mix)`);
}
path.basename(SKILL_DIR) === "minecraft-story" ? ok(`folder skill: ${SKILL_DIR}`) : warn(`folder skill bernama "${path.basename(SKILL_DIR)}", bukan "minecraft-story" — /minecraft-story mungkin tidak dikenali`);

console.log(`Agent terpasang (${agentsDir})`);
for (const a of sourceAgents()) {
  const inst = path.join(agentsDir, a.name);
  if (!fs.existsSync(inst)) { fail(`${a.name} belum terpasang → node ${SKILL_DIR}/scripts/install.mjs`); continue; }
  const text = fs.readFileSync(inst, "utf8");
  const agent = a.name.replace(/\.md$/, "");
  let bad = false;
  for (const h of hookPaths(text)) {
    if (!h.file) { fail(`${a.name}: hook tidak memanggil guard_paths.mjs (${h.cmd})`); bad = true; continue; }
    if (!fs.existsSync(h.file)) { fail(`${a.name}: hook menunjuk file yang tidak ada: ${h.file} — kunci kepemilikan TIDAK aktif → jalankan install.mjs`); bad = true; continue; }
    if (!same(h.file, path.join(SKILL_DIR, "scripts/guard_paths.mjs"))) { warn(`${a.name}: hook memakai skill lain: ${h.file}`); }
    // hook harus benar-benar menolak (exit 2) tulisan di luar wilayah
    const input = { tool_name: "Write", tool_input: { file_path: path.join(SKILL_DIR, "_doctor_di_luar_projects.md") } };
    const r = spawnSync(process.execPath, [h.file, agent], { encoding: "utf8", input: JSON.stringify(input) });
    if (r.status !== 2) { fail(`${a.name}: hook Write tidak menolak (exit ${r.status}, seharusnya 2)`); bad = true; }
  }
  if (bad) continue;
  if (text !== renderAgent(a.src)) warn(`${a.name}: beda dari agents/${a.name} di skill → jalankan install.mjs lagi`);
  else ok(`${a.name}${hookPaths(text).length ? " (hook aktif)" : " (tanpa hook)"}`);
}
const LEGACY = ["storyboard-director", "set-builder", "visual-director", "camera-director", "continuity-checker", "originality-checker", "paper-reviewer"];
for (const n of LEGACY) if (fs.existsSync(path.join(agentsDir, `${n}.md`)))
  warn(`${n}.md masih terpasang padahal sudah diarsipkan (legacy/agents/) — pindahkan ke ~/.claude/skill-backups/`);

console.log("Engine (folder kerja sekarang = root repo)");
fs.existsSync(path.resolve("projects")) ? ok("folder projects/ ada") : warn("folder projects/ belum ada di sini — jalankan dari root repo");
for (const f of ["scripts/mcshort/autokey.py", "scripts/mcshort/keys.py", "scripts/mcshort/check_shotlist.py", "scripts/mccheck/gate.py"])
  fs.existsSync(path.resolve(f)) ? ok(f) : warn(`${f} tidak ada di sini (engine repo, SKILL.md R0)`);

console.log(`\n${fails} FAIL, ${warns} WARN`);
process.exit(fails ? 1 : 0);

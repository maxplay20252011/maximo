// Drop-in for `bundle` from "@remotion/bundler" that cleans up after itself.
// Every bundle() call copies the whole project (~290 MB) into a new remotion-webpack-bundle-* folder in the temp
// directory and Remotion never deletes it, so a day of draft renders filled drive C with 36 GB of leftovers.
// This wrapper deletes the folders it made when the process exits (also on Ctrl+C), and on its first call sweeps
// leftovers older than a day from runs that were killed hard. Same signature and return value as the original.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const STALE_MS = 24 * 3600 * 1000; // a final 2K render can run for hours: only older folders count as leftovers
const made = new Set();
let hooked = false;

const remove = (dir) => { try { fs.rmSync(dir, { recursive: true, force: true }); } catch { /* in use or gone */ } };

const sweep = () => {
  const tmp = os.tmpdir(); // read at call time, so a script that sets TEMP first is honoured
  let names = [];
  try { names = fs.readdirSync(tmp); } catch { return; }
  const cutoff = Date.now() - STALE_MS;
  for (const name of names) {
    if (!name.startsWith("remotion-webpack-bundle-")) continue;
    const dir = path.join(tmp, name);
    try { if (fs.statSync(dir).mtimeMs < cutoff) remove(dir); } catch { /* raced with another run */ }
  }
};

const hook = () => {
  if (hooked) return;
  hooked = true;
  sweep();
  process.on("exit", () => { for (const dir of made) remove(dir); });
  for (const sig of ["SIGINT", "SIGTERM", "SIGBREAK", "SIGHUP"]) {
    try { process.once(sig, () => process.exit(130)); } catch { /* signal not supported here */ }
  }
};

export const bundle = async (options) => {
  hook();
  const { bundle: realBundle } = await import("@remotion/bundler");
  const dir = await realBundle(options);
  made.add(dir);
  return dir;
};

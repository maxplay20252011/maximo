// usage: node scripts/<name>-stills.mjs <outDir> [scale=0.5] [frames=9,62,82,105] [propsJSON]
// Renders test stills of the Diorama sandbox (src/sandboxes/<name>; change the entry path) with Chrome + ANGLE, like the other render scripts.
import fs from "node:fs";
import path from "node:path";
import { bundle } from "./lib/bundle.mjs"; // self-cleaning wrapper of @remotion/bundler
import { renderStill, selectComposition } from "@remotion/renderer";
import { browserExecutable, chromiumOptions } from "./lib/chrome.mjs";
const [out = "out/<name>/t1", scale = "0.5", frames = "9,62,82,105", props = "{}"] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
const inputProps = JSON.parse(props);
const serveUrl = await bundle({ entryPoint: path.resolve("src/sandboxes/<name>/index.tsx"), publicDir: path.resolve("public") });
const composition = await selectComposition({ serveUrl, id: "Diorama", browserExecutable, chromiumOptions, inputProps, timeoutInMilliseconds: 180000 });
const onBrowserLog = (l) => { if (l.type === "error" || /error|warn/i.test(l.text)) console.log("[browser]", l.type, l.text.slice(0, 300)); };
for (const f of frames.split(",").map(Number)) {
  const t0 = Date.now();
  const file = path.join(out, `f${String(f).padStart(3, "0")}.png`);
  await renderStill({ composition, serveUrl, frame: f, output: file, imageFormat: "png", scale: Number(scale), browserExecutable, chromiumOptions, inputProps, onBrowserLog, timeoutInMilliseconds: 240000 });
  console.log(`frame ${f} -> ${file} (${((Date.now() - t0) / 1000).toFixed(1)} s)`);
}

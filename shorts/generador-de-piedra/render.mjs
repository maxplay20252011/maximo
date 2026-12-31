import { bundle } from "@remotion/bundler";
import { selectComposition, renderStill, renderMedia } from "@remotion/renderer";
import path from "node:path";
const browserExecutable = "/opt/pw-browsers/chromium_headless_shell-1243/chrome-headless-shell-linux64/chrome-headless-shell";
const chromiumOptions = { gl: "swangle" };
const serveUrl = await bundle({ entryPoint: path.resolve("src/index.ts"), publicDir: path.resolve("public") });
const composition = await selectComposition({ serveUrl, id: "Short", browserExecutable, chromiumOptions });
const onBrowserLog = (l) => { if (l.type === "error") console.log("[err]", l.text.slice(0, 300)); };
if (process.argv[2] === "stills") {
  for (const s of process.argv[3].split(",").map(Number)) {
    const t0 = Date.now();
    await renderStill({ composition, serveUrl, frame: Math.min(composition.durationInFrames - 1, Math.round(s * 30)), output: `out/s${s}.jpg`, imageFormat: "jpeg", scale: 0.35, browserExecutable, chromiumOptions, onBrowserLog });
    console.log("still", s, ((Date.now() - t0) / 1000).toFixed(1));
  }
} else {
  let last = 0;
  await renderMedia({ composition, serveUrl, codec: "h264", crf: 18, outputLocation: "out/short.mp4", concurrency: 4, imageFormat: "jpeg", jpegQuality: 92, browserExecutable, chromiumOptions, onBrowserLog,
    onProgress: ({ progress }) => { if (progress - last >= 0.2) { last = progress; console.log(Math.round(progress * 100) + "%"); } } });
  console.log("listo");
}

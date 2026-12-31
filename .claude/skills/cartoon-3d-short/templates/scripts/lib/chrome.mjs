// Shared browser setup for the Remotion render scripts.
// Chrome to render with: CHROME_PATH if set, else the usual Windows/macOS/Linux install, else null (Remotion uses its own browser)
import fs from "node:fs";

const CHROME_CANDIDATES = [
  "C:/Program Files/Google/Chrome/Application/chrome.exe",
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
  "/usr/bin/google-chrome",
  "/usr/bin/google-chrome-stable",
  "/usr/bin/chromium",
];

export const browserExecutable = process.env.CHROME_PATH || CHROME_CANDIDATES.find((p) => fs.existsSync(p)) || null;
export const chromiumOptions = { gl: process.env.REMOTION_GL || "angle" };

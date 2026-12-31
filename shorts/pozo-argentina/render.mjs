// node render.mjs <carpeta de trabajo> [t1,t2,...]   Con tiempos: solo guarda esas capturas.
// La carpeta necesita: node_modules, timing.json, mix.wav, mundo4k.jpg, mundo8k.jpg, nubes.jpg, f_<nombre>.jpg y creditos.json
import { createRequire } from 'module';
import { readFileSync, writeFileSync, existsSync } from 'fs';
import { spawn } from 'child_process';
import { createServer } from 'http';
import path from 'path';
const dir = path.resolve(process.argv[2] || '.'), here = import.meta.dirname;
const { chromium } = createRequire('/opt/node22/lib/node_modules/x.js')('playwright');
const nm = p => path.join(dir, 'node_modules', p);
const read = p => readFileSync(p, 'utf8');
const creditos = JSON.parse(read(path.join(dir, 'creditos.json')));
const imgs = { mundo4k: 'mundo4k.jpg', mundo8k: 'mundo8k.jpg', nubes: 'nubes.jpg' };
for (const k of Object.keys(creditos)) imgs['f_' + k] = `f_${k}.jpg`;
// servidor local: las texturas grandes no entran como data URL y WebGL exige mismo origen
const srv = createServer((q, r) => {
  if (q.url === '/') return r.writeHead(200, { 'content-type': 'text/html; charset=utf-8' }).end('<meta charset="utf-8"><canvas id="c" width="1080" height="1920"></canvas>');
  const f = path.join(dir, path.basename(q.url));
  existsSync(f) ? r.writeHead(200, { 'content-type': 'image/jpeg' }).end(readFileSync(f)) : r.writeHead(404).end();
});
await new Promise(ok => srv.listen(0, '127.0.0.1', ok));
const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--no-proxy-server'] });
const page = await browser.newPage();
const errors = [];
page.on('pageerror', e => errors.push(e.message));
await page.goto(`http://127.0.0.1:${srv.address().port}/`);
for (const f of ['d3-array/dist/d3-array.min.js', 'd3-geo/dist/d3-geo.min.js', 'topojson-client/dist/topojson-client.min.js']) await page.addScriptTag({ content: read(nm(f)) });
const font = readFileSync(nm('@fontsource/montserrat/files/montserrat-latin-900-normal.woff2')).toString('base64');
await page.evaluate(async b => { const f = new FontFace('Mont', `url(data:font/woff2;base64,${b})`); await f.load(); document.fonts.add(f); }, font);
await page.addScriptTag({ content: `const WORLD=${read(nm('world-atlas/countries-50m.json'))},TIMING=${read(path.join(dir, 'timing.json'))},CREDITOS=${JSON.stringify(creditos)};` });
await page.addScriptTag({ content: read(path.join(here, 'escena.js')) });
if (errors.length) throw new Error(errors.join('\n'));
await page.evaluate(o => window.cargarImagenes(o), Object.fromEntries(Object.entries(imgs).map(([k, v]) => [k, '/' + v])));
const { dur } = JSON.parse(read(path.join(dir, 'timing.json')));
const frame = async t => Buffer.from((await page.evaluate(t => window.draw(t), t)).split(',')[1], 'base64');
if (process.argv[3]) {
  for (const t of process.argv[3].split(',')) writeFileSync(path.join(dir, `cap_${t}.jpg`), await frame(+t));
} else {
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', '30', '-i', '-', '-i', path.join(dir, 'mix.wav'),
    '-c:v', 'libx264', '-crf', '20', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', path.join(dir, 'video.mp4')], { stdio: ['pipe', 'inherit', 'inherit'] });
  for (let n = 0; n < Math.round(dur * 30); n++) if (!ff.stdin.write(await frame(n / 30))) await new Promise(r => ff.stdin.once('drain', r));
  ff.stdin.end();
  await new Promise((r, j) => ff.on('close', c => c ? j(new Error('ffmpeg ' + c)) : r()));
}
await browser.close();
srv.close();

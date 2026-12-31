import * as THREE from "three";
// Texturas 16x16 propias, generadas por código (ningún archivo del juego).
const rnd = (s: number) => () => ((s = (s * 16807) % 2147483647) / 2147483647);
const make = (seed: number, paint: (x: number, y: number, r: () => number) => string) => {
  const c = document.createElement("canvas"); c.width = c.height = 16;
  const g = c.getContext("2d")!; const r = rnd(seed);
  for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) { g.fillStyle = paint(x, y, r); g.fillRect(x, y, 1, 1); }
  const t = new THREE.CanvasTexture(c);
  t.magFilter = THREE.NearestFilter; t.minFilter = THREE.NearestFilter; t.generateMipmaps = false;
  t.colorSpace = THREE.SRGBColorSpace; t.wrapS = t.wrapT = THREE.RepeatWrapping;
  return t;
};
const pick = (a: string[], r: () => number) => a[Math.floor(r() * a.length)];
// piedras: celdas tipo Voronoi con borde oscuro
const cobble = (seed: number) => {
  const r0 = rnd(seed); const pts = Array.from({ length: 9 }, (_, i) => [((i % 3) * 5.3 + r0() * 4) % 16, (Math.floor(i / 3) * 5.3 + r0() * 4) % 16, r0()]);
  return make(seed + 1, (x, y, r) => {
    const d = pts.map(([px, py, s]) => { const dx = Math.min(Math.abs(x - px), 16 - Math.abs(x - px)), dy = Math.min(Math.abs(y - py), 16 - Math.abs(y - py)); return [Math.hypot(dx, dy), s]; }).sort((a, b) => a[0] - b[0]);
    if (d[1][0] - d[0][0] < 0.9) return "#4c4c50";
    const v = Math.floor(115 + d[0][1] * 55 + r() * 14 - 7); return `rgb(${v},${v},${v + 3})`;
  });
};
let cache: ReturnType<typeof build> | null = null;
const build = () => ({
  grassTop: make(3, (_x, _y, r) => pick(["#5fa83a", "#6cb944", "#55992f", "#73c24b"], r)),
  grassSide: make(4, (x, y, r) => (y < 3 + ((x * 7) % 3 === 0 ? 2 : (x * 5) % 2) ? pick(["#5fa83a", "#6cb944", "#55992f"], r) : pick(["#8a5a36", "#7a4e2e", "#9a6840", "#6e4527"], r))),
  dirt: make(5, (_x, _y, r) => pick(["#8a5a36", "#7a4e2e", "#9a6840", "#6e4527", "#8a5a36"], r)),
  cobble: cobble(11),
  stone: make(9, (_x, y, r) => pick(y % 5 === 0 ? ["#7d7d80", "#87878a"] : ["#8e8e91", "#96969a", "#86868a"], r)),
  obsidian: make(13, (_x, _y, r) => pick(["#171024", "#1f1433", "#0f0a18", "#171024", "#3b2466"], r)),
  water: make(17, (x, y, r) => ((x + y * 3 + Math.floor(r() * 3)) % 11 < 2 ? "#8ec6ff" : pick(["#2f6fe0", "#3a7eea", "#2862cc"], r))),
  lava: make(19, (x, y) => { const v = Math.sin(x * 0.8 + Math.sin(y * 0.8) * 1.7) + Math.sin(y * 0.55 + x * 0.3); return v > 1 ? "#ffe14a" : v > 0.2 ? "#ff9a1f" : v > -0.8 ? "#ee6110" : "#c23c08"; }),
});
export const textures = () => (cache ??= build());

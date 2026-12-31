// Dibujo de cada cuadro (1080x1920). Mapas: Natural Earth (dominio público) vía world-atlas.
const W = 1080, H = 1920;
const cv = document.getElementById('c'), g = cv.getContext('2d');
const C = { navy: '#0f1b33', navy2: '#1b2c52', amber: '#ffb020', cream: '#fff3d6', coral: '#ff5d5d', teal: '#35c2a1', sea: '#2a6fb0', land: '#e9d9ae', ink: '#0a1122' };
const countries = topojson.feature(WORLD, WORLD.objects.countries).features;
const land = topojson.feature(LAND, LAND.objects.land);
const byId = id => countries.find(f => f.id === id);
const border = (x, y) => topojson.mesh(WORLD, WORLD.objects.countries, (a, b) => (a.id === x && b.id === y) || (a.id === y && b.id === x));
const clamp = v => Math.max(0, Math.min(1, v));
const ease = v => 1 - Math.pow(1 - clamp(v), 3);
const back = v => { v = clamp(v) - 1; return 1 + 2.7 * v * v * v + 1.7 * v * v; };

function rr(x, y, w, h, r, fill, stroke, lw) {
  g.beginPath(); g.roundRect(x, y, w, h, r);
  if (fill) { g.fillStyle = fill; g.fill(); }
  if (stroke) { g.strokeStyle = stroke; g.lineWidth = lw; g.stroke(); }
}
function text(s, x, y, size, color = C.cream, align = 'center', stroke = 0) {
  g.font = `900 ${size}px Mont`; g.textAlign = align; g.textBaseline = 'middle';
  if (stroke) { g.lineJoin = 'round'; g.lineWidth = stroke; g.strokeStyle = C.ink; g.strokeText(s, x, y); }
  g.fillStyle = color; g.fillText(s, x, y);
}
function pop(x, y, k, fn) { if (k <= 0) return; g.save(); g.translate(x, y); g.scale(back(k), back(k)); fn(); g.restore(); }

// Mascota: un globo con cara, que gira.
function globo(x, y, r, t, mood) {
  g.save(); g.translate(x, y + Math.sin(t * 5) * 8);
  g.beginPath(); g.arc(0, 0, r, 0, 7); g.fillStyle = C.sea; g.fill();
  const p = d3.geoOrthographic().scale(r).translate([0, 0]).rotate([t * 25 + 60, -10]);
  g.beginPath(); d3.geoPath(p, g)(land); g.fillStyle = C.teal; g.fill();
  g.beginPath(); g.arc(0, 0, r, 0, 7); g.lineWidth = r * 0.08; g.strokeStyle = C.ink; g.stroke();
  const big = mood === 'shock' ? 1.3 : 1;
  for (const s of [-1, 1]) {
    const ex = s * r * 0.34, ey = -r * 0.14;
    if (mood === 'wink' && s === 1) {
      g.beginPath(); g.arc(ex, ey + 8, r * 0.17, Math.PI * 1.15, Math.PI * 1.85); g.lineWidth = r * 0.08; g.lineCap = 'round'; g.stroke(); continue;
    }
    g.beginPath(); g.ellipse(ex, ey, r * 0.2 * big, r * 0.24 * big, 0, 0, 7); g.fillStyle = '#fff'; g.fill(); g.lineWidth = r * 0.05; g.stroke();
    const look = mood === 'think' ? Math.sin(t * 4) * r * 0.08 : 0;
    g.beginPath(); g.arc(ex + look, ey + (mood === 'think' ? -r * 0.07 : 0), r * 0.09, 0, 7); g.fillStyle = C.ink; g.fill();
  }
  g.strokeStyle = C.ink; g.fillStyle = C.ink; g.lineWidth = r * 0.08; g.lineCap = 'round'; g.beginPath();
  if (mood === 'shock') { g.ellipse(0, r * 0.42, r * 0.15, r * 0.2, 0, 0, 7); g.fill(); }
  else if (mood === 'think') { g.moveTo(-r * 0.2, r * 0.43); g.lineTo(r * 0.2, r * 0.36); g.stroke(); }
  else { g.arc(0, r * 0.2, r * 0.34, 0.15 * Math.PI, 0.85 * Math.PI); g.closePath(); g.fill(); }
  g.restore();
}

function fondo(t) {
  const gr = g.createLinearGradient(0, 0, 0, H); gr.addColorStop(0, C.navy2); gr.addColorStop(1, C.navy);
  g.fillStyle = gr; g.fillRect(0, 0, W, H);
  g.strokeStyle = 'rgba(255,243,214,.06)'; g.lineWidth = 3;
  const o = (t * 30) % 135;
  for (let x = -135 + o; x < W + 135; x += 135) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, H); g.stroke(); }
  for (let y = -135 + o; y < H + 135; y += 135) { g.beginPath(); g.moveTo(0, y); g.lineTo(W, y); g.stroke(); }
}

function silueta(feature, cx, cy, size, color) {
  const p = d3.geoMercator().fitExtent([[cx - size / 2, cy - size / 2], [cx + size / 2, cy + size / 2]], feature);
  g.beginPath(); d3.geoPath(p, g)(feature); g.fillStyle = color; g.fill();
}
// Recortes para que las siluetas muestren el territorio principal.
function principal(id, box) {
  const f = byId(id);
  const polys = f.geometry.type === 'Polygon' ? [f.geometry.coordinates] : f.geometry.coordinates;
  const keep = polys.filter(c => { const [x, y] = d3.geoCentroid({ type: 'Polygon', coordinates: c }); return x > box[0] && x < box[2] && y > box[1] && y < box[3]; });
  return { type: 'Feature', geometry: { type: 'MultiPolygon', coordinates: keep } };
}
const SH = {
  chile: principal('152', [-80, -60, -60, -15]), usa: principal('840', [-130, 20, -60, 52]),
  italia: principal('380', [5, 35, 20, 48]), espana: principal('724', [-11, 35, 5, 45]), brasil: byId('076')
};

const PREG = {
  q1: { n: 1, t: '¿MÁS AL OESTE?', a: ['SANTIAGO', 'de Chile', SH.chile], b: ['MIAMI', 'Estados Unidos', SH.usa] },
  q2: { n: 2, t: '¿MÁS AL NORTE?', a: ['ROMA', 'Italia', SH.italia], b: ['NUEVA YORK', 'Estados Unidos', SH.usa] },
  q3: { n: 3, t: '¿FRONTERA MÁS LARGA?', sub: 'con Francia', a: ['ESPAÑA', 'Europa', SH.espana], b: ['BRASIL', 'Sudamérica', SH.brasil] }
};

function cabecera(n, titulo, sub, t) {
  pop(W / 2, 190, t / 0.25, () => { rr(-90, -55, 180, 110, 55, C.amber); text(`${n} / 3`, 0, 4, 58, C.ink); });
  text(titulo, W / 2, 330, titulo.length > 16 ? 70 : 92);
  if (sub) text(sub, W / 2, 415, 50, C.amber);
}

function pregunta(k, u, t, seg) {
  const q = PREG[k];
  cabecera(q.n, q.t, q.sub, u);
  [q.a, q.b].forEach((o, i) => {
    const y = 620 + i * 340, k2 = (u - 0.3 - i * 0.55) / 0.35;
    pop(W / 2, y, k2, () => {
      rr(-470, -145, 940, 290, 40, C.cream, i ? C.teal : C.coral, 14);
      rr(-440, -55, 110, 110, 55, i ? C.teal : C.coral); text(i ? 'B' : 'A', -385, 4, 66, '#fff');
      text(o[0], -300, -28, o[0].length > 8 ? 62 : 80, C.ink, 'left');
      text(o[1], -300, 55, 40, '#5a6a8c', 'left');
      silueta(o[2], 340, 0, 210, i ? C.teal : C.coral);
    });
  });
  const left = t - seg.e;
  if (left > 0) {
    const step = seg.gap / 3, num = Math.max(1, 3 - Math.floor(left / step)), f = (left % step) / step;
    pop(540, 1190, 1, () => {
      g.scale(1 + 0.15 * (1 - ease(f * 2)), 1 + 0.15 * (1 - ease(f * 2)));
      g.beginPath(); g.arc(0, 0, 92, 0, 7); g.fillStyle = C.ink; g.fill();
      g.beginPath(); g.arc(0, 0, 80, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * (1 - f)); g.lineWidth = 18; g.strokeStyle = C.amber; g.stroke();
      text(String(num), 0, 6, 100);
    });
  }
  globo(540, 1680, 130, t, 'think');
}

function marcoMapa(x, y, w, h, fn) {
  g.save(); g.beginPath(); g.roundRect(x, y, w, h, 36); g.fillStyle = C.sea; g.fill(); g.clip(); fn(); g.restore();
  rr(x, y, w, h, 36, null, C.ink, 12);
}
function paises(p, resalta = {}) {
  const path = d3.geoPath(p, g);
  for (const f of countries) {
    g.beginPath(); path(f); g.fillStyle = resalta[f.id] || C.land; g.fill(); g.lineWidth = 2; g.strokeStyle = 'rgba(10,17,34,.45)'; g.stroke();
  }
}
function punto(x, y, color) { g.beginPath(); g.arc(x, y, 20, 0, 7); g.fillStyle = color; g.fill(); g.lineWidth = 7; g.strokeStyle = '#fff'; g.stroke(); }
function linea(x1, y1, x2, y2, k, color) {
  g.save(); g.setLineDash([22, 14]); g.lineWidth = 9; g.strokeStyle = color; g.beginPath(); g.moveTo(x1, y1);
  g.lineTo(x1 + (x2 - x1) * ease(k), y1 + (y2 - y1) * ease(k)); g.stroke(); g.restore();
}
function respuesta(nombre, u) {
  pop(W / 2, 300, u / 0.3, () => {
    g.font = '900 92px Mont'; const w = g.measureText(nombre).width + 180;
    rr(-w / 2, -80, w, 160, 80, C.teal, C.ink, 10); text(nombre, 0, 8, 92, '#fff', 'center', 12);
  });
}

function a1(u, t) {
  respuesta('¡MIAMI!', u);
  const MI = [-80.19, 25.76], SA = [-70.65, -33.45];
  marcoMapa(40, 430, 1000, 830, () => {
    const s = 610 + 50 * ease(u / 2.5);
    const p = d3.geoMercator().center([-75, -5]).scale(s).translate([540, 845]);
    paises(p, { '152': C.coral, '840': '#8fd9c6' });
    const [mx, my] = p(MI), [sx, sy] = p(SA);
    linea(mx, my, mx, 1260, (u - 0.25) / 0.6, C.ink);
    linea(sx, sy, sx, 430, (u - 0.55) / 0.6, C.coral);
    punto(mx, my, C.teal); punto(sx, sy, C.coral);
    text('MIAMI', mx - 34, my - 6, 46, '#fff', 'right', 12);
    text('SANTIAGO', sx + 34, sy, 46, '#fff', 'left', 12);
    const k = ease((u - 1.1) / 0.5);
    if (k > 0) {
      const y = 760, x2 = mx + (sx - mx) * k;
      g.strokeStyle = C.amber; g.fillStyle = C.amber; g.lineWidth = 16; g.beginPath(); g.moveTo(mx, y); g.lineTo(x2 - 20, y); g.stroke();
      g.beginPath(); g.moveTo(x2, y); g.lineTo(x2 - 36, y - 28); g.lineTo(x2 - 36, y + 28); g.fill();
      text('9,5° al este', sx + 34, y, 56, C.amber, 'left', 14);
    }
  });
  globo(540, 1680, 130, t, 'shock');
}

function a2(u, t) {
  respuesta('¡ROMA!', u);
  const NY = [-74.01, 40.71], RM = [12.5, 41.9];
  const mk = (cx, lon) => d3.geoMercator().rotate([-lon, 0]).center([0, 40.8]).scale(2400).translate([cx, 845]);
  const pl = mk(290, -74), pr = mk(790, 12.5);
  marcoMapa(40, 430, 490, 830, () => paises(pl, { '840': '#8fd9c6' }));
  marcoMapa(550, 430, 490, 830, () => paises(pr, { '380': '#ffc9a3' }));
  const [nx, ny] = pl(NY), [rx, ry] = pr(RM);
  linea(40, ry, 1040, ry, (u - 0.3) / 0.7, C.coral);
  linea(40, ny, 1040, ny, (u - 0.8) / 0.7, C.ink);
  punto(rx, ry, C.coral); punto(nx, ny, C.teal);
  pop(rx, ry - 90, (u - 0.5) / 0.3, () => { text('ROMA', 0, -55, 54, '#fff', 'center', 14); text('41,9° N', 0, 12, 54, C.amber, 'center', 14); });
  pop(nx, ny + 110, (u - 1.0) / 0.3, () => { text('NUEVA YORK', 0, -35, 48, '#fff', 'center', 14); text('40,7° N', 0, 32, 54, C.amber, 'center', 14); });
  pop(540, 1180, (u - 1.6) / 0.3, () => { rr(-270, -42, 540, 84, 42, C.ink); text('MADRID: 40,4° N', 0, 4, 46); });
  globo(540, 1680, 130, t, 'shock');
}

const BFB = border('250', '076'), BFE = border('250', '724');
function trazo(p, geom, k, color) {
  const path = d3.geoPath(p, g);
  g.save(); g.lineCap = 'round'; g.lineJoin = 'round';
  for (const [w, c] of [[34, C.ink], [20, color]]) { g.setLineDash([2000 * ease(k), 4000]); g.lineWidth = w; g.strokeStyle = c; g.beginPath(); path(geom); g.stroke(); }
  g.restore();
}
function a3(u, t, seg) {
  respuesta('¡BRASIL!', u);
  const zoom = ease((u - 0.9) / 1.1);
  marcoMapa(40, 430, 1000, 560, () => {
    // Del mapa de Francia en Europa a la Guayana Francesa.
    const p = d3.geoOrthographic()
      .rotate([-(2 + (-53 - 2) * zoom), -(46 + (4 - 46) * zoom)])
      .scale(1500 + 2100 * zoom - 900 * Math.sin(Math.PI * zoom)).translate([540, 710]).clipAngle(90);
    paises(p, { '250': C.coral, '076': '#8fd9c6' });
    trazo(p, BFB, (u - 2.0) / 1.0, C.amber);
    if (zoom > 0.95) {
      const [gx, gy] = p([-53.1, 4.2]); text('GUAYANA', gx, gy - 40, 46, '#fff', 'center', 12); text('FRANCESA', gx, gy + 14, 46, '#fff', 'center', 12);
      const [bx, by] = p([-53.0, 0.6]); text('BRASIL', bx, by + 20, 62, '#fff', 'center', 14);
    } else if (zoom < 0.05) {
      const [fx, fy] = p([2.4, 46.8]); text('FRANCIA', fx, fy, 62, '#fff', 'center', 14);
    }
  });
  [['BRASIL', 'más de 670 km', 670, C.teal, 2.6], ['ESPAÑA', '623 km', 623, C.coral, 3.2]].forEach(([n, lab, km, col, at], i) => {
    const y = 1060 + i * 130, k = ease((u - at) / 0.7);
    if (u < at) return;
    text(n, 60, y, 48, C.cream, 'left');
    rr(320, y - 38, 340 * km / 670 * k + 20, 76, 24, col);
    text(lab, 1035, y, lab.length > 8 ? 36 : 44, C.amber, 'right');
  });
  globo(540, 1700, 120, t, u > 2 ? 'shock' : 'happy');
}

function gancho(u, t) {
  marcoMapa(40, 620, 1000, 620, () => {
    const p = d3.geoNaturalEarth1().rotate([30 - u * 12, 0]).scale(290).translate([540, 930]);
    paises(p, { '152': C.coral, '380': C.coral, '250': C.coral });
  });
  pop(W / 2, 300, 1, () => text('TU MAPA', 0, 0, 150));
  pop(W / 2, 470, (u - 0.25) / 0.3, () => { rr(-450, -95, 900, 190, 30, C.coral); text('TE MIENTE', 0, 8, 130, '#fff'); });
  ['?', '?', '?'].forEach((q, i) => pop(230 + i * 310, 720 + (i % 2) * 320, (u - 1.4 - i * 0.35) / 0.3, () => text(q, 0, 0, 230, C.amber, 'center', 26)));
  globo(540, 1680, 140, t, u > 1.4 ? 'think' : 'happy');
}

function fin(u, t) {
  pop(W / 2, 320, u / 0.3, () => { text('¿CUÁNTAS', 0, -70, 118); text('ACERTASTE?', 0, 70, 118, C.amber); });
  ['0', '1', '2', '3'].forEach((n, i) => pop(165 + i * 250, 660, (u - 0.25 - i * 0.14) / 0.3, () => {
    rr(-105, -105, 210, 210, 48, [C.coral, C.amber, C.sea, C.teal][i], C.ink, 10); text(n, 0, 8, 130, '#fff', 'center', 14);
  }));
  globo(540, 1040, 210, t, 'wink');
}

function subtitulos(t) {
  const w = TIMING.words, grupos = [];
  let cur = [];
  w.forEach((x, i) => {
    cur.push(x);
    const n = w[i + 1];
    if (!n || n.k !== x.k || cur.length === 3 || /[.?!:,]$/.test(x.w) || cur.map(y => y.w).join(' ').length > 14) { grupos.push(cur); cur = []; }
  });
  const gr = grupos.find(q => t >= q[0].s && t < q[q.length - 1].e + 0.08);
  if (!gr) return;
  const words = gr.map(x => x.w.toUpperCase());
  let size = 84; g.font = `900 ${size}px Mont`;
  while (g.measureText(words.join(' ')).width > 960) { size -= 4; g.font = `900 ${size}px Mont`; }
  const sp = g.measureText(' ').width, ws = words.map(s => g.measureText(s).width);
  let x = W / 2 - (ws.reduce((a, b) => a + b, 0) + sp * (words.length - 1)) / 2;
  gr.forEach((o, i) => {
    text(words[i], x, 1420, size, t >= o.s && t < o.e ? C.amber : '#fff', 'left', 22);
    x += ws[i] + sp;
  });
}

window.draw = t => {
  const S = TIMING.segs;
  let i = 0; while (i + 1 < S.length && t >= S[i + 1].s - 0.05) i++;
  const seg = S[i], u = Math.max(0, t - (i ? seg.s - 0.05 : 0));
  g.setTransform(1, 0, 0, 1, 0, 0); fondo(t);
  const z = i ? 1 + 0.07 * (1 - ease(u / 0.22)) : 1;
  g.translate(W / 2, H / 2); g.scale(z, z); g.translate(-W / 2, -H / 2);
  if (seg.k === 'hook') gancho(u, t);
  else if (seg.k[0] === 'q') pregunta(seg.k, u, t, seg);
  else if (seg.k === 'a1') a1(u, t);
  else if (seg.k === 'a2') a2(u, t);
  else if (seg.k === 'a3') a3(u, t, seg);
  else fin(u, t);
  g.setTransform(1, 0, 0, 1, 0, 0);
  subtitulos(t);
  return cv.toDataURL('image/jpeg', 0.92);
};

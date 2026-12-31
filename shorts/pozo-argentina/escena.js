// Globo con imagen satelital (NASA Blue Marble, dominio público) proyectada en WebGL; el resto en canvas 2D.
const W = 1080, H = 1920;
const cv = document.getElementById('c'), g = cv.getContext('2d');
const glc = document.createElement('canvas'); glc.width = W; glc.height = H;
const gl = glc.getContext('webgl', { premultipliedAlpha: false, preserveDrawingBuffer: true });
const C = { amber: '#ffb020', cream: '#fff3d6', coral: '#ff5d5d', teal: '#35c2a1', ink: '#06101f' };
const clamp = v => Math.max(0, Math.min(1, v));
const ease = v => 1 - Math.pow(1 - clamp(v), 3);
const io = v => { v = clamp(v); return v < .5 ? 4 * v * v * v : 1 - Math.pow(-2 * v + 2, 3) / 2; };
const back = v => { v = clamp(v) - 1; return 1 + 2.7 * v * v * v + 1.7 * v * v; };
const lerp = (a, b, k) => a + (b - a) * k;
const lonlerp = (a, b, k) => a + ((((b - a) % 360) + 540) % 360 - 180) * k;
const borders = topojson.mesh(WORLD, WORLD.objects.countries);
const IMG = {};

// ---------- globo ----------
const VS = 'attribute vec2 p; void main(){ gl_Position = vec4(p,0.,1.); }';
const FS = `precision highp float; uniform sampler2D tex, nubes; uniform float giro; uniform vec2 c; uniform float R, lon0, lat0;
void main(){
  vec2 q = vec2(gl_FragCoord.x - c.x, gl_FragCoord.y - (1920. - c.y)) / R;
  float r = length(q);
  if (r > 1.0) { float a = exp(-(r - 1.0) * 26.0); gl_FragColor = vec4(0.35, 0.66, 1.0, a * 0.9); return; }
  float z = sqrt(1.0 - r * r);
  float lat = asin(clamp(q.y * cos(lat0) + z * sin(lat0), -1.0, 1.0));
  float lon = lon0 + atan(q.x, z * cos(lat0) - q.y * sin(lat0));
  vec2 uv = vec2(fract(lon / 6.2831853 + 0.5), 0.5 - lat / 3.14159265);
  vec3 col = texture2D(tex, uv).rgb;
  float nube = texture2D(nubes, vec2(fract(uv.x + giro), uv.y)).r * 0.75;
  float sombraNube = texture2D(nubes, vec2(fract(uv.x + giro + 0.0022), uv.y - 0.0022)).r;
  col *= 1.0 - 0.28 * sombraNube * (1.0 - nube);
  vec3 n = vec3(q, z); vec3 L = normalize(vec3(-0.45, 0.5, 0.75));
  float d = max(dot(n, L), 0.0);
  col = pow(col, vec3(0.82)) * (0.42 + 0.78 * d);
  float sea = step(col.r * 1.25, col.b);
  col += sea * pow(max(dot(reflect(-L, n), vec3(0,0,1)), 0.0), 30.0) * 0.28;
  col = mix(col, vec3(0.35 + 0.75 * d), nube);
  col = mix(col, vec3(0.42, 0.70, 1.0), pow(1.0 - z, 2.6) * 0.75);
  gl_FragColor = vec4(col, 1.0);
}`;
const sh = (t, s) => { const o = gl.createShader(t); gl.shaderSource(o, s); gl.compileShader(o); if (!gl.getShaderParameter(o, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(o)); return o; };
const prog = gl.createProgram(); gl.attachShader(prog, sh(gl.VERTEX_SHADER, VS)); gl.attachShader(prog, sh(gl.FRAGMENT_SHADER, FS)); gl.linkProgram(prog); gl.useProgram(prog);
gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
const TEX = {};
const textura = img => { const t = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, t); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, img);
  for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v); return t; };
const cargar = src => new Promise((ok, ko) => { const i = new Image(); i.onload = () => ok(i); i.onerror = ko; i.src = src; });
window.cargarImagenes = async o => {
  for (const [k, v] of Object.entries(o)) IMG[k] = await cargar(v);
  TEX.chica = textura(IMG.mundo4k); TEX.grande = textura(IMG.mundo8k); TEX.nubes = textura(IMG.nubes);
  gl.activeTexture(gl.TEXTURE1); gl.bindTexture(gl.TEXTURE_2D, TEX.nubes); gl.activeTexture(gl.TEXTURE0);
  gl.uniform1i(gl.getUniformLocation(prog, 'nubes'), 1);
};

let VP = null, GIRO = 0; // vista actual del globo y deriva de las nubes
function globo(lon, lat, R, cx, cy) {
  gl.bindTexture(gl.TEXTURE_2D, R > 700 ? TEX.grande : TEX.chica);
  const u = n => gl.getUniformLocation(prog, n);
  gl.uniform2f(u('c'), cx, cy); gl.uniform1f(u('R'), R); gl.uniform1f(u('lon0'), lon * Math.PI / 180); gl.uniform1f(u('lat0'), lat * Math.PI / 180);
  gl.uniform1f(u('giro'), GIRO); gl.viewport(0, 0, W, H); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT); gl.drawArrays(gl.TRIANGLES, 0, 3);
  g.drawImage(glc, 0, 0);
  const p = d3.geoOrthographic().rotate([-lon, -lat]).scale(R).translate([cx, cy]).clipAngle(90);
  g.beginPath(); d3.geoPath(p, g)(borders); g.lineWidth = 2; g.strokeStyle = 'rgba(255,255,255,.55)'; g.stroke();
  VP = { p, lon, lat };
}
const ver = ll => d3.geoDistance(ll, [VP.lon, VP.lat]) < 1.5 ? VP.p(ll) : null;

// ---------- utilidades ----------
function rr(x, y, w, h, r, fill, stroke, lw) { g.beginPath(); g.roundRect(x, y, w, h, r); if (fill) { g.fillStyle = fill; g.fill(); } if (stroke) { g.strokeStyle = stroke; g.lineWidth = lw; g.stroke(); } }
function text(s, x, y, size, color = C.cream, align = 'center', stroke = 0) {
  g.font = `900 ${size}px Mont`; g.textAlign = align; g.textBaseline = 'middle';
  if (stroke) { g.lineJoin = 'round'; g.lineWidth = stroke; g.strokeStyle = C.ink; g.strokeText(s, x, y); }
  g.fillStyle = color; g.fillText(s, x, y);
}
function pop(x, y, k, fn) { if (k <= 0) return; g.save(); g.translate(x, y); g.scale(back(k), back(k)); fn(); g.restore(); }
function sombra(fn) { g.save(); g.shadowColor = 'rgba(0,0,0,.55)'; g.shadowBlur = 34; g.shadowOffsetY = 16; fn(); g.restore(); }
const azar = i => { const s = Math.sin(i * 127.1) * 43758.5453; return s - Math.floor(s); };
function cielo(t) {
  const gr = g.createRadialGradient(540, 800, 100, 540, 800, 1400); gr.addColorStop(0, '#0d2044'); gr.addColorStop(1, '#02050d');
  g.fillStyle = gr; g.fillRect(0, 0, W, H);
  for (let i = 0; i < 260; i++) { g.globalAlpha = .25 + .75 * azar(i + 9) * (.7 + .3 * Math.sin(t * 3 + i)); g.fillStyle = '#fff';
    g.beginPath(); g.arc(azar(i) * W, azar(i + 500) * H, .8 + 2.2 * azar(i + 77) ** 3, 0, 7); g.fill(); }
  g.globalAlpha = 1;
}

// Personaje: una esfera con la bandera argentina y ojos.
function pelota(x, y, r, t, mood, taladro) {
  g.save(); g.translate(x, y + Math.sin(t * 7) * r * .05);
  if (taladro) {
    const gm = g.createLinearGradient(-r * .5, 0, r * .5, 0); gm.addColorStop(0, '#f4f6fa'); gm.addColorStop(.5, '#8d97a8'); gm.addColorStop(1, '#444d5e');
    rr(-r * .55, r * .8, r * 1.1, r * .3, r * .08, '#ffb020', C.ink, r * .06);
    g.beginPath(); g.moveTo(-r * .48, r * 1.1); g.lineTo(r * .48, r * 1.1); g.lineTo(0, r * 2.1); g.closePath(); g.fillStyle = gm; g.fill(); g.lineWidth = r * .06; g.strokeStyle = C.ink; g.stroke();
    for (let k = 0; k < 3; k++) { const f = ((t * 5 + k / 3) % 1), yy = r * (1.15 + f * .75), w = r * .46 * (1 - (yy / r - 1.1)); g.beginPath(); g.moveTo(-w, yy); g.lineTo(w, yy + r * .1); g.stroke(); }
  }
  sombra(() => { g.beginPath(); g.arc(0, 0, r, 0, 7); g.fillStyle = '#fff'; g.fill(); });
  g.save(); g.beginPath(); g.arc(0, 0, r, 0, 7); g.clip();
  g.fillStyle = '#75aadb'; g.fillRect(-r, -r, r * 2, r * .66); g.fillRect(-r, r * .34, r * 2, r * .7);
  g.fillStyle = '#f6b40e'; for (let i = 0; i < 16; i++) { g.save(); g.rotate(i * Math.PI / 8); g.beginPath(); g.moveTo(-r * .05, 0); g.lineTo(0, -r * .3); g.lineTo(r * .05, 0); g.fill(); g.restore(); }
  g.beginPath(); g.arc(0, 0, r * .14, 0, 7); g.fill();
  const vol = g.createRadialGradient(-r * .4, -r * .45, r * .05, 0, 0, r * 1.15);
  vol.addColorStop(0, 'rgba(255,255,255,.55)'); vol.addColorStop(.35, 'rgba(255,255,255,0)'); vol.addColorStop(1, 'rgba(0,10,30,.55)');
  g.fillStyle = vol; g.fillRect(-r, -r, r * 2, r * 2); g.restore();
  g.beginPath(); g.arc(0, 0, r, 0, 7); g.lineWidth = r * .08; g.strokeStyle = C.ink; g.stroke();
  const big = mood === 'susto' ? 1.3 : 1;
  for (const s of [-1, 1]) {
    g.beginPath(); g.ellipse(s * r * .34, -r * .18, r * .2 * big, r * .25 * big, 0, 0, 7); g.fillStyle = '#fff'; g.fill(); g.lineWidth = r * .06; g.stroke();
    g.beginPath(); g.arc(s * r * .34, -r * (mood === 'mira' ? .08 : .18), r * (mood === 'susto' ? .06 : .09), 0, 7); g.fillStyle = C.ink; g.fill();
    if (mood === 'esfuerzo') { g.beginPath(); g.moveTo(s * r * .58, -r * .56); g.lineTo(s * r * .14, -r * .4); g.lineWidth = r * .09; g.lineCap = 'round'; g.stroke(); }
  }
  g.restore();
}
function pin(x, y, color, k = 1) {
  pop(x, y, k, () => sombra(() => { g.beginPath(); g.moveTo(0, 0); g.bezierCurveTo(-14, -34, -34, -48, -34, -72); g.arc(0, -72, 34, Math.PI, 0); g.bezierCurveTo(34, -48, 14, -34, 0, 0);
    g.fillStyle = color; g.fill(); g.lineWidth = 6; g.strokeStyle = '#fff'; g.stroke(); g.beginPath(); g.arc(0, -72, 12, 0, 7); g.fillStyle = '#fff'; g.fill(); }));
}
function etiqueta(s, x, y, size, color, k) {
  pop(x, y, k, () => { g.font = `900 ${size}px Mont`; const w = g.measureText(s).width + size * 1.1;
    sombra(() => rr(-w / 2, -size * .8, w, size * 1.6, size * .8, color)); text(s, 0, size * .06, size, '#fff', 'center', size * .14); });
}
function foto(k, x, y, giro, avance) {
  const f = IMG['f_' + k]; if (!f || avance <= 0) return;
  g.save(); g.translate(x, y + (1 - ease(avance)) * 500); g.rotate(giro);
  sombra(() => rr(-215, -160, 430, 330, 14, '#fbfaf6'));
  const s = Math.max(406 / f.width, 268 / f.height) * (1 + .06 * clamp(avance / 6)), sw = 406 / s, sh2 = 268 / s;
  g.drawImage(f, (f.width - sw) / 2, (f.height - sh2) / 2, sw, sh2, -203, -148, 406, 268);
  g.font = '900 17px Mont'; g.textAlign = 'right'; g.textBaseline = 'middle'; g.fillStyle = '#555'; g.fillText('Foto: ' + CREDITOS[k], 200, 146);
  g.restore();
}

// ---------- ciudades y antípodas ----------
const BA = [-58.38, -34.60], CBA = [-64.18, -31.42], USH = [-68.30, -54.80], POS = [-55.90, -27.37], COM = [-67.48, -45.86];
const anti = ([x, y]) => [x + 180 > 180 ? x - 180 : x + 180, -y];

function gancho(u, t) {
  const k = io(u / 2.0);
  globo(lonlerp(20, -63, k), lerp(5, -36, k), lerp(380, 820, k), 540, 900);
  const p = ver(BA); if (p) { pin(p[0], p[1], C.coral, (u - 1.6) / .3); etiqueta('TU CASA', p[0], p[1] + 62, 44, C.coral, (u - 1.9) / .3); }
  pelota(lerp(900, 790, ease(u / 1)), 1190, 95, t, 'mira', true);
  pop(540, 190, 1, () => text('¿SEGURO QUE', 0, 0, 100, C.cream, 'center', 16));
  pop(540, 310, (u - .15) / .3, () => text('ES CHINA?', 0, 0, 130, C.amber, 'center', 20));
}

const CAPAS = [[35, 'CORTEZA'], [2891, 'MANTO'], [5150, 'NÚCLEO EXTERNO'], [7592, 'NÚCLEO INTERNO'], [9851, 'NÚCLEO EXTERNO'], [12707, 'MANTO'], [12742, 'CORTEZA']];
let GRANO;
function grano() {
  const c = document.createElement('canvas'); c.width = c.height = 960; const x = c.getContext('2d');
  for (let i = 0; i < 9000; i++) { x.fillStyle = azar(i) > .5 ? 'rgba(255,230,170,.09)' : 'rgba(40,5,0,.12)';
    x.beginPath(); x.ellipse(azar(i + 1) * 960, azar(i + 2) * 960, 2 + azar(i + 3) * 14, 2 + azar(i + 4) * 7, azar(i + 5) * 3, 0, 7); x.fill(); }
  return c;
}
function corte(u, t, seg) {
  const cx = 540, cy = 860, R = 440;
  const d = clamp((u - .15) / (seg.dur - .35)) * 12742;
  const halo = g.createRadialGradient(cx, cy, R, cx, cy, R * 1.14); halo.addColorStop(0, 'rgba(90,170,255,.8)'); halo.addColorStop(1, 'rgba(90,170,255,0)');
  g.fillStyle = halo; g.beginPath(); g.arc(cx, cy, R * 1.14, 0, 7); g.fill();
  const capa = (r, a, b) => { const gr = g.createRadialGradient(cx, cy, 0, cx, cy, r); gr.addColorStop(0, a); gr.addColorStop(1, b); g.beginPath(); g.arc(cx, cy, r, 0, 7); g.fillStyle = gr; g.fill(); };
  capa(R, '#2b5d86', '#3f8a5a');
  capa(R - 14, '#b7391b', '#6d1f16');
  capa(R * 3481 / 6371, '#ffb627', '#e0560f');
  capa(R * 1221 / 6371, '#fffbe6', '#ffd257');
  g.save(); g.beginPath(); g.arc(cx, cy, R - 14, 0, 7); g.clip(); g.drawImage(GRANO || (GRANO = grano()), cx - 480, cy - 480); g.restore();
  g.beginPath(); g.arc(cx, cy, R, 0, 7); g.lineWidth = 5; g.strokeStyle = 'rgba(255,255,255,.5)'; g.stroke();
  const y = cy - R + 2 * R * d / 12742;
  rr(cx - 46, cy - R - 4, 92, Math.max(8, y - (cy - R)), 20, '#1a0d08', '#000', 4);
  pelota(cx + Math.sin(t * 40) * 3, y - 60, 60, t, 'esfuerzo', true);
  for (let i = 0; i < 14; i++) { const f = (t * 2.3 + azar(i)) % 1; g.fillStyle = i % 2 ? '#ffd257' : '#c4501c';
    g.beginPath(); g.arc(cx + (azar(i + 30) - .5) * 260 * f, y + 70 - f * 150, 9 * (1 - f), 0, 7); g.fill(); }
  const nombre = CAPAS.find(c => d <= c[0])[1];
  sombra(() => rr(150, 120, 780, 250, 40, 'rgba(255,243,214,.97)'));
  text(nombre, 540, 180, 52, '#c0391b');
  text(Math.round(d).toLocaleString('de-DE') + ' km', 540, 290, 124, C.ink);
}

function llegada(u, t, ciudad, nombre, o) {
  const A = anti(ciudad), T = o.viaje, k = io((u - T * .35) / T);
  const lon = lonlerp(ciudad[0], A[0], k), lat = lerp(ciudad[1], A[1], k);
  const R = k < .5 ? lerp(760, 420, k * 2) : lerp(420, o.zoom, (k - .5) * 2) + 40 * clamp((u - T * 1.35) / 3);
  globo(lon, lat, R, 540, 800);
  if (k < .5) { const p = ver(ciudad); if (p) pin(p[0], p[1], C.coral); }
  if (k > .05 && k < .95) { g.strokeStyle = 'rgba(255,255,255,.55)'; g.lineWidth = 5;
    for (let i = 0; i < 40; i++) { const a = azar(i) * 6.283, r0 = 430 + ((t * 2200 + azar(i + 3) * 700) % 700); g.beginPath(); g.moveTo(540 + Math.cos(a) * r0, 800 + Math.sin(a) * r0); g.lineTo(540 + Math.cos(a) * (r0 + 90), 800 + Math.sin(a) * (r0 + 90)); g.stroke(); } }
  const after = u - T * 1.35;
  etiqueta(`${nombre} →`, 540, 175, 62, 'rgba(6,16,31,.85)', 1);
  if (after < 0) return;
  etiqueta(o.titulo, 540, 320, o.titulo.length > 12 ? 74 : 96, o.color, after / .3);
  for (const [s, ll, size] of o.nombres) { const p = ver(ll); if (p) pop(p[0], p[1], (after - .25) / .3, () => text(s, 0, 0, size, '#fff', 'center', 12)); }
  const p = ver(A);
  if (p) {
    if (o.agua) for (let i = 0; i < 3; i++) { const f = (after * .9 + i / 3) % 1; g.beginPath(); g.ellipse(p[0], p[1], 150 * f, 70 * f, 0, 0, 7); g.lineWidth = 9 * (1 - f); g.strokeStyle = '#fff'; g.stroke(); }
    else pin(p[0], p[1], C.teal, after / .3);
    const salto = o.agua ? -Math.abs(Math.sin(after * 4)) * 26 * Math.max(0, 1 - after) : 0;
    pelota(p[0] + (o.agua ? 0 : 105), p[1] + (o.agua ? salto : -70), 74, t, o.agua ? 'susto' : 'mira', false);
    if (o.agua) { g.fillStyle = 'rgba(40,130,190,.88)'; g.beginPath(); g.moveTo(p[0] - 105, p[1] + 22);
      for (let x = -105; x <= 105; x += 15) g.lineTo(p[0] + x, p[1] + 22 + Math.sin(x / 22 + t * 8) * 8); g.lineTo(p[0] + 80, p[1] + 95); g.lineTo(p[0] - 80, p[1] + 95); g.fill(); }
  }
  foto(o.foto, o.fx || 790, 1140, .05, (after - .5) / .5);
}

function regla(u, t, seg) {
  const k = io((u - 1.2) / (seg.dur - 2));
  globo(lonlerp(-58.38, 121.62, k), lerp(-34.6, 34.6, k), 440, 540, 1000);
  for (const [ll, col] of [[BA, C.coral], [anti(BA), C.teal]]) { const p = ver(ll); if (p) pin(p[0], p[1], col); }
  pop(540, 150, u / .3, () => text('PUNTO OPUESTO', 0, 0, 82, C.cream, 'center', 16));
  [['34° SUR', '34° NORTE', 'LATITUD: SE DA VUELTA', 1.0], ['58° OESTE', '122° ESTE', 'LONGITUD: MEDIA VUELTA', 3.0]].forEach(([a, b, titulo, at], i) => {
    pop(540, 300 + i * 210, (u - at) / .3, () => { sombra(() => rr(-490, -90, 980, 180, 36, '#fff3d6'));
      text(titulo, 0, -48, 36, '#c0391b'); text(a, -255, 30, 62, C.ink); text('→', 0, 26, 62, C.ink); text(b, 255, 30, 62, C.ink); });
  });
}

function fin(u, t, seg) {
  const k = io((u - (seg.dur - 1.1)) / 1.1); // vuelve al encuadre inicial para el bucle
  globo(lonlerp(-63 + u * 6, 20, k), lerp(-25, 5, k), lerp(430, 380, k), 540, 900);
  pop(540, 210, u / .3, () => text('¿DESDE DÓNDE', 0, 0, 98, C.cream, 'center', 18));
  pop(540, 325, (u - .15) / .3, () => text('CAVÁS VOS?', 0, 0, 116, C.amber, 'center', 20));
  ['Rosario', 'Mendoza', 'Salta', 'Bariloche'].forEach((n, i) => {
    const a = (u - .5 - i * .35) / .3;
    pop(i % 2 ? 760 : 320, 560 + i * 170, a, () => { sombra(() => rr(-230, -60, 460, 120, 60, '#fff')); rr(-212, -42, 84, 84, 42, ['#ff5d5d', '#35c2a1', '#ffb020', '#2a6fb0'][i]); text(n[0], -170, 3, 46, '#fff'); text(n, -105, 4, 52, C.ink, 'left'); });
  });
  pelota(540, 1220, 100, t, 'mira', true);
}

function subtitulos(t) {
  const w = TIMING.words, grupos = []; let cur = [];
  w.forEach((x, i) => { cur.push(x); const n = w[i + 1];
    if (!n || n.k !== x.k || cur.length === 3 || /[.?!:,]$/.test(x.w) || cur.map(y => y.w).join(' ').length > 14) { grupos.push(cur); cur = []; } });
  const gr = grupos.find(q => t >= q[0].s && t < q[q.length - 1].e + .08); if (!gr) return;
  const words = gr.map(x => x.w.toUpperCase());
  let size = 84; g.font = `900 ${size}px Mont`;
  while (g.measureText(words.join(' ')).width > 960) { size -= 4; g.font = `900 ${size}px Mont`; }
  const sp = g.measureText(' ').width, ws = words.map(s => g.measureText(s).width);
  let x = W / 2 - (ws.reduce((a, b) => a + b, 0) + sp * (words.length - 1)) / 2;
  gr.forEach((o, i) => { text(words[i], x, 1450, size, t >= o.s && t < o.e ? C.amber : '#fff', 'left', 22); x += ws[i] + sp; });
}

window.draw = t => {
  const S = TIMING.segs; let i = 0; while (i + 1 < S.length && t >= S[i + 1].s - .05) i++;
  const s0 = i ? S[i].s - .05 : 0, s1 = i + 1 < S.length ? S[i + 1].s - .05 : TIMING.dur;
  const seg = { ...S[i], dur: s1 - s0 }, u = t - s0;
  g.setTransform(1, 0, 0, 1, 0, 0); GIRO = t * .0012; cielo(t);
  if (seg.k === 'hook') gancho(u, t);
  else if (seg.k === 'cavar') corte(u, t, seg);
  else if (seg.k === 'mar') llegada(u, t, BA, 'BUENOS AIRES', { viaje: .7, zoom: 1150, titulo: '¡AL AGUA!', color: C.coral, agua: true, foto: 'mar', nombres: [['CHINA', [106, 34], 70], ['MAR AMARILLO', [125, 41.5], 42]] });
  else if (seg.k === 'cordoba') llegada(u, t, CBA, 'CÓRDOBA', { viaje: .9, zoom: 1000, titulo: 'TIERRA FIRME', color: C.teal, foto: 'china', fx: 300, nombres: [['CHINA', [103, 36], 76]] });
  else if (seg.k === 'regla') regla(u, t, seg);
  else if (seg.k === 'litoral') llegada(u, t, POS, 'POSADAS', { viaje: .8, zoom: 1100, titulo: '¡MÁS AGUA!', color: C.coral, agua: true, foto: 'mar', nombres: [['CHINA', [106, 31], 70], ['MAR DE CHINA', [131, 21], 42]] });
  else if (seg.k === 'comodoro') llegada(u, t, COM, 'C. RIVADAVIA', { viaje: .8, zoom: 1100, titulo: 'MONGOLIA', color: '#c9861a', foto: 'mongolia', nombres: [['MONGOLIA', [93, 49], 60], ['CHINA', [104, 33], 70]] });
  else if (seg.k === 'ushuaia') llegada(u, t, USH, 'USHUAIA', { viaje: .9, zoom: 1050, titulo: 'SIBERIA', color: '#2a6fb0', foto: 'baikal', nombres: [['RUSIA', [96, 63], 76], ['LAGO BAIKAL', [99, 50], 40]] });
  else fin(u, t, seg);
  subtitulos(t);
  return cv.toDataURL('image/jpeg', .92);
};

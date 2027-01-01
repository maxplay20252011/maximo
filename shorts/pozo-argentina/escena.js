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
  const calor = clamp(1 - Math.abs(d - 6371) / 5200);
  pelota(cx + Math.sin(t * 40) * (3 + 7 * calor), y - 60, 60, t, calor > .6 ? 'susto' : 'esfuerzo', true);
  g.beginPath(); g.arc(cx, y - 60, 62, 0, 7); g.fillStyle = `rgba(255,50,20,${calor * .55})`; g.fill();
  for (let i = 0; i < 14; i++) { const f = (t * 2.3 + azar(i)) % 1; g.fillStyle = i % 2 ? '#ffd257' : '#c4501c';
    g.beginPath(); g.arc(cx + (azar(i + 30) - .5) * 260 * f, y + 70 - f * 150, 9 * (1 - f), 0, 7); g.fill(); }
  const nombre = CAPAS.find(c => d <= c[0])[1];
  sombra(() => rr(150, 120, 780, 250, 40, 'rgba(255,243,214,.97)'));
  text(nombre, 540, 180, 52, '#c0391b');
  text(Math.round(d).toLocaleString('de-DE') + ' km', 540, 290, 124, C.ink);
  if (nombre.startsWith('NÚCLEO')) etiqueta('+5.000 °C', 540, 1345, 60, C.coral, 1);
}


// ---------- ciudades y antípodas ----------
const BA = [-58.38, -34.60];
const anti = ([x, y]) => [x + 180 > 180 ? x - 180 : x + 180, -y];
const CIUDADES = {
  'Córdoba': [-64.18, -31.42], 'Rosario': [-60.65, -32.95], 'Mendoza': [-68.83, -32.89],
  'Posadas': [-55.90, -27.37], 'Corrientes': [-58.83, -27.47], 'Formosa': [-58.17, -26.18],
  'Comodoro': [-67.48, -45.86], 'Gallegos': [-69.22, -51.62], 'Ushuaia': [-68.30, -54.80]
};

// Silueta de Argentina que viaja hasta su antípoda: k=0 en su lugar, k=1 del otro lado (espejada norte-sur).
const ARG = topojson.feature(WORLD, WORLD.objects.countries).features.filter(f => f.id === '032' || f.id === '238')
  .flatMap(f => f.geometry.type === 'Polygon' ? [f.geometry.coordinates] : f.geometry.coordinates);
function silueta(k, alfa = .62) {
  if (Math.abs(1 - 2 * k) < .02) return;
  const coords = ARG.map(poly => poly.map(anillo => { const r = anillo.map(([x, y]) => [x + 180 * k, y * (1 - 2 * k)]); return k > .5 ? r.reverse() : r; }));
  g.beginPath(); d3.geoPath(VP.p, g)({ type: 'MultiPolygon', coordinates: coords });
  g.fillStyle = `rgba(117,170,219,${alfa})`; g.fill(); g.lineWidth = 6; g.lineJoin = 'round'; g.strokeStyle = '#fff'; g.stroke();
}
function sello(s, x, y, size, color, k) {
  if (k <= 0) return;
  const z = k < 1 ? lerp(2.4, 1, ease(k)) : 1;
  g.save(); g.translate(x, y); g.rotate(-.07); g.scale(z, z); g.globalAlpha = clamp(k * 2);
  g.font = `900 ${size}px Mont`; const w = g.measureText(s).width + size * .9;
  sombra(() => rr(-w / 2, -size * .78, w, size * 1.56, 26, color));
  rr(-w / 2 + 12, -size * .78 + 12, w - 24, size * 1.56 - 24, 18, null, '#fff', 7);
  text(s, 0, size * .05, size, '#fff'); g.restore();
}
function cruz(x, y, r, k) {
  if (k <= 0) return;
  const z = lerp(2, 1, ease(k)); g.save(); g.translate(x, y); g.scale(z, z); g.lineCap = 'round';
  for (const [col, w] of [['#fff', 58], ['#e8262c', 38]]) { g.strokeStyle = col; g.lineWidth = w; g.beginPath(); g.moveTo(-r, -r * .75); g.lineTo(r, r * .75); g.moveTo(r, -r * .75); g.lineTo(-r, r * .75); g.stroke(); }
  g.restore();
}
function velocidad(t, cy) {
  g.strokeStyle = 'rgba(255,255,255,.55)'; g.lineWidth = 5;
  for (let i = 0; i < 40; i++) { const a = azar(i) * 6.283, r0 = 430 + ((t * 2200 + azar(i + 3) * 700) % 700); g.beginPath(); g.moveTo(540 + Math.cos(a) * r0, cy + Math.sin(a) * r0); g.lineTo(540 + Math.cos(a) * (r0 + 90), cy + Math.sin(a) * (r0 + 90)); g.stroke(); }
}
function olas(x, y, ancho, t) {
  g.fillStyle = 'rgba(40,130,190,.92)'; g.beginPath(); g.moveTo(x - ancho, y);
  for (let i = -ancho; i <= ancho; i += 15) g.lineTo(x + i, y + Math.sin(i / 26 + t * 8) * 11);
  g.lineTo(x + ancho * .75, y + 95); g.lineTo(x - ancho * .75, y + 95); g.fill();
  g.strokeStyle = '#fff'; g.lineWidth = 6; g.beginPath(); for (let i = -ancho; i <= ancho; i += 15) g[i === -ancho ? 'moveTo' : 'lineTo'](x + i, y + Math.sin(i / 26 + t * 8) * 11); g.stroke();
}
// cuándo se dice una palabra dentro del segmento (segundos desde su inicio)
const dicho = (seg, pal) => { const w = TIMING.words.find(w => w.k === seg.k && w.w.toLowerCase().includes(pal.toLowerCase())); return w ? w.s - seg.t0 : seg.dur / 2; };

const INICIO = [108, 30, 760]; // encuadre inicial (China); el final vuelve acá para el bucle
function gancho(u, t, seg) {
  const tb = Math.max(1.0, dicho(seg, 'Buenos') - .45), k = io((u - tb) / .7), G = seg.g;
  globo(lonlerp(INICIO[0] - u * 3, -62, k), lerp(INICIO[1], -36, k), lerp(INICIO[2], 900, k) + 25 * u, 540, 900);
  if (k > .05 && k < .95) velocidad(t, 900);
  if (k < .35) { const p = ver([104, 35]); if (p) { text('CHINA', p[0], p[1], 130, '#fff', 'center', 22); cruz(p[0], p[1], 210, (u - .3) / .18); } }
  const q = ver(BA);
  if (q && k > .9) { pin(q[0], q[1], C.coral, (u - tb - .6) / .25); etiqueta('BUENOS AIRES', q[0], q[1] + 62, 40, C.coral, (u - tb - .75) / .25); }
  pelota(lerp(880, 790, ease(u / .8)), 1190, 95, t, k < .5 ? 'susto' : 'mira', true);
  text(k < .5 ? '¿CHINA?' : 'SI CAVÁS ACÁ…', 540, 175, k < .5 ? 124 : 92, C.cream, 'center', 20);
  text('TE MINTIERON', 540, 300, 108, C.amber, 'center', 20);
  sello('NO SALÍS EN CHINA', 540, 470, 68, '#d7261e', (u - G) / .16);
}

function mar(u, t, seg) {
  const A = anti(BA), T = Math.max(.6, seg.g - .15), k = io(u / T), G = u - seg.g;
  globo(lonlerp(BA[0], A[0], k), lerp(BA[1], A[1], k), k < .5 ? lerp(760, 430, k * 2) : lerp(430, 1200, (k - .5) * 2) + 45 * Math.max(0, u - T), 540, 800);
  if (k > .05 && k < .95) velocidad(t, 800);
  etiqueta('BUENOS AIRES → ?', 540, 175, 58, 'rgba(6,16,31,.88)', 1);
  const c = ver([106, 34]); if (c && k > .9) text('CHINA', c[0], c[1], 70, '#fff', 'center', 12);
  const p = ver(A);
  if (p && k > .9) {
    for (let i = 0; i < 3; i++) { const f = (u * .9 + i / 3) % 1; g.beginPath(); g.ellipse(p[0], p[1] + 20, 210 * f, 95 * f, 0, 0, 7); g.lineWidth = 10 * (1 - f); g.strokeStyle = '#fff'; g.stroke(); }
    const y = p[1] - 30 + Math.sin(u * 7) * 16 + Math.max(0, G) * 16;
    pelota(p[0], y, 104, t, 'susto', false); olas(p[0], p[1] + 30, 150, t);
    for (let i = 0; i < 9; i++) { const f = (t * .9 + azar(i)) % 1; g.beginPath(); g.arc(p[0] + (azar(i + 4) - .5) * 240, p[1] + 20 - f * 210, 5 + 9 * azar(i + 8), 0, 7); g.lineWidth = 3; g.strokeStyle = `rgba(255,255,255,${1 - f})`; g.stroke(); }
  }
  sello('¡TE AHOGÁS!', 540, 340, 104, '#d7261e', G / .16);
}

function sombraEsc(u, t, seg) {
  const a = Math.max(.45, dicho(seg, 'Cambiás')), b = Math.max(a + 1.6, seg.g);
  const k = io((u - a) / (b - a));
  const R = k < .5 ? lerp(720, 450, ease(k * 2)) : lerp(450, 1180, io((k - .5) * 2));
  globo(lerp(-64, 114, k) + Math.max(0, u - b) * .8, lerp(-40, 38, k), R + 40 * Math.max(0, u - b), 540, 880);
  silueta(k);
  etiqueta('PUNTO OPUESTO', 540, 170, 60, 'rgba(6,16,31,.88)', 1);
  const s1 = dicho(seg, 'Cambiás'), s2 = dicho(seg, 'media');
  if (u < b) {
    pop(540, 300, (u - s1) / .25, () => { sombra(() => rr(-420, -62, 840, 124, 30, C.cream)); text('SUR → NORTE', 0, 4, 66, C.ink); });
    pop(540, 445, (u - s2) / .25, () => { sombra(() => rr(-420, -62, 840, 124, 30, C.cream)); text('+ MEDIA VUELTA', 0, 4, 66, C.ink); });
  }
  sello('PATAS PARA ARRIBA', 540, 340, 70, '#1c64a8', (u - b) / .16);
}

// Escenas de ciudades sobre la silueta ya dada vuelta.
const VISTAS = { sombra: [117, 38, 1300], china: [114.5, 31.5, 1500], litoral: [122, 28.5, 1750], mongolia: [111, 44.5, 1400], siberia: [108, 52, 1400] };
const ANTES = { china: 'sombra', litoral: 'china', mongolia: 'litoral', siberia: 'mongolia' };
const FICHAS = {
  china: { titulo: 'CHINA', color: '#d7261e', clave: 'China', pins: [['Córdoba', 'CÓRDOBA', 0, 66], ['Rosario', 'ROSARIO', 120, -118], ['Mendoza', 'MENDOZA', -170, -118]] },
  litoral: { titulo: '¡AL AGUA!', color: '#1c64a8', clave: 'agua', pins: [['Posadas', 'POSADAS', 150, -110], ['Corrientes', 'CORRIENTES', -230, -110], ['Formosa', 'FORMOSA', -120, 95]] },
  mongolia: { titulo: 'MONGOLIA', color: '#b87612', clave: 'Mongolia', pins: [['Comodoro', 'COMODORO RIVADAVIA', 0, 66]] },
  siberia: { titulo: 'SIBERIA', color: '#3b4fb0', clave: 'Siberia', pins: [['Gallegos', 'RÍO GALLEGOS', -200, 60], ['Ushuaia', 'USHUAIA', 150, -125]] }
};
function ciudades(u, t, seg) {
  const f = FICHAS[seg.k], A = VISTAS[ANTES[seg.k]], B = VISTAS[seg.k], k = io(u / .55), G = u - seg.g;
  const R = lerp(A[2], B[2], k) * (1 - .16 * Math.sin(Math.PI * k)) + 30 * u;
  globo(lonlerp(A[0], B[0], k), lerp(A[1], B[1], k), R, 540, 880);
  silueta(1, .5);
  f.pins.forEach(([clave, rotulo, dx, dy], i) => {
    const en = Math.max(.1, dicho(seg, clave === 'Gallegos' ? 'Gallegos' : clave)), p = ver(anti(CIUDADES[clave]));
    if (!p || u < en) return;
    const kk = (u - en) / .22;
    if (seg.k === 'litoral') for (let j = 0; j < 2; j++) { const q = ((u - en) * .9 + j / 2) % 1; g.beginPath(); g.ellipse(p[0], p[1], 95 * q, 45 * q, 0, 0, 7); g.lineWidth = 7 * (1 - q); g.strokeStyle = '#fff'; g.stroke(); }
    if (dx) { g.strokeStyle = 'rgba(255,255,255,.9)'; g.lineWidth = 4; g.beginPath(); g.moveTo(p[0], p[1]); g.lineTo(p[0] + dx, p[1] + dy); g.stroke(); }
    pin(p[0], p[1], f.color, kk);
    etiqueta(rotulo, p[0] + dx, p[1] + dy, 38, 'rgba(6,16,31,.92)', kk);
  });
  if (seg.k === 'siberia') {
    g.fillStyle = `rgba(150,200,255,${.2 * clamp(G / .3)})`; g.fillRect(0, 0, W, H);
    g.fillStyle = '#fff'; for (let i = 0; i < 170; i++) { g.globalAlpha = .5 + .5 * azar(i); g.beginPath(); g.arc((azar(i) * 1300 + t * 160 * (.5 + azar(i + 2))) % 1200 - 60, (azar(i + 50) * H + t * 340 * (.5 + azar(i + 9))) % H, 3 + 6 * azar(i + 7), 0, 7); g.fill(); } g.globalAlpha = 1;
  }
  // el personaje reacciona según dónde cayó
  const x = 870, y = 1230, entra = ease((u - seg.g + .3) / .3);
  g.save(); g.translate((1 - entra) * 320, 0);
  if (seg.k === 'litoral') { pelota(x, y + Math.sin(u * 7) * 12, 92, t, 'susto', false); olas(x, y + 35, 140, t); }
  else if (seg.k === 'siberia') {
    const tx = x + Math.sin(t * 55) * 5; pelota(tx, y, 92, t, 'susto', false);
    rr(tx - 96, y + 40, 192, 46, 22, '#d7261e', C.ink, 6); rr(tx + 34, y + 70, 44, 90, 16, '#d7261e', C.ink, 6);
    g.beginPath(); g.arc(tx, y - 62, 68, Math.PI, 0); g.fillStyle = '#d7261e'; g.fill(); g.lineWidth = 6; g.strokeStyle = C.ink; g.stroke(); g.beginPath(); g.arc(tx, y - 134, 22, 0, 7); g.fillStyle = '#fff'; g.fill(); g.stroke();
  } else pelota(x, y - Math.abs(Math.sin(u * 5)) * 26, 92, t, 'mira', false);
  g.restore();
  sello(f.titulo, 540, 250, f.titulo.length > 7 ? 112 : 128, f.color, G / .16);
}

// Toda la tierra firme proyectada en su antípoda: solo donde se pisan hay "tierra del otro lado".
const TIERRA = topojson.feature(WORLD, WORLD.objects.land).features.flatMap(f => f.geometry.type === 'Polygon' ? [f.geometry.coordinates] : f.geometry.coordinates);
const ESPEJO = { type: 'MultiPolygon', coordinates: TIERRA.map(p => p.map(a => a.map(([x, y]) => [x + 180, -y]).reverse())) };
function dato(u, t, seg) {
  const a = clamp((u - .3) / .5);
  globo(-40 + u * 24, 8, 500 + 8 * u, 540, 900);
  g.save(); g.globalAlpha = a; g.beginPath(); d3.geoPath(VP.p, g)(ESPEJO); g.fillStyle = 'rgba(255,93,93,.55)'; g.fill(); g.lineWidth = 3; g.strokeStyle = '#ffd0d0'; g.stroke(); g.restore();
  etiqueta('ROJO: LO QUE HAY ABAJO', 540, 230, 50, 'rgba(6,16,31,.9)', 1);
  sello('SOLO 15%', 540, 390, 132, '#d7261e', (u - seg.g) / .16);
  pop(540, 1240, (u - seg.g - .5) / .25, () => text('de la tierra firme', 0, 0, 58, C.cream, 'center', 14));
}

function fin(u, t, seg) {
  const k = io((u - (seg.dur - .9)) / .9); // vuelve al encuadre inicial para el bucle
  globo(lonlerp(-63 + u * 5, INICIO[0], k), lerp(-28, INICIO[1], k), lerp(440, INICIO[2], k), 540, 900);
  const out = 1 - clamp((u - (seg.dur - .9)) / .3);
  if (out > 0) {
    g.save(); g.globalAlpha = out;
    const nad = dicho(seg, 'nadás'), cam = dicho(seg, 'caminás');
    pop(540, 180, u / .25, () => text('¿DESDE DÓNDE CAVÁS?', 0, 0, 76, C.cream, 'center', 16));
    sello('¿NADÁS', 330, 330, 82, '#1c64a8', (u - nad) / .16);
    sello('O CAMINÁS?', 640, 465, 82, '#1d8a6c', (u - cam) / .16);
    [['La Plata', 'NADÁS', '#1c64a8'], ['Neuquén', 'CAMINÁS', '#1d8a6c'], ['Mar del Plata', 'NADÁS', '#1c64a8'], ['Salta', 'CAMINÁS', '#1d8a6c']].forEach(([n, r, col], i) => {
      pop(i % 2 ? 690 : 390, 660 + i * 150, (u - .6 - i * .55) / .22, () => { sombra(() => rr(-330, -58, 660, 116, 58, '#fff'));
        text(n, -290, 3, 44, C.ink, 'left'); rr(60, -40, 246, 80, 40, col); text(r, 183, 3, 38, '#fff'); });
    });
    g.restore();
  }
  pelota(lerp(540, 880, k), lerp(1240, 1190, k), lerp(100, 95, k), t, 'mira', true);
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
  const seg = { ...S[i], t0: s0, dur: s1 - s0, g: S[i].golpe - s0 }, u = t - s0;
  g.setTransform(1, 0, 0, 1, 0, 0); GIRO = t * .0012; cielo(t);
  // empujón al entrar en cada escena y sacudida en el golpe
  const z = 1 + (i ? .07 * (1 - ease(u / .22)) : 0), G = u - seg.g;
  const sh = G >= 0 && G < .25 && seg.k !== 'fin' ? 16 * (1 - G / .25) : 0;
  g.setTransform(z, 0, 0, z, 540 * (1 - z) + Math.sin(t * 91) * sh, 960 * (1 - z) + Math.cos(t * 77) * sh);
  if (seg.k === 'hook') gancho(u, t, seg);
  else if (seg.k === 'cavar') corte(u, t, seg);
  else if (seg.k === 'mar') mar(u, t, seg);
  else if (seg.k === 'sombra') sombraEsc(u, t, seg);
  else if (seg.k === 'dato') dato(u, t, seg);
  else if (seg.k === 'fin') fin(u, t, seg);
  else ciudades(u, t, seg);
  g.setTransform(1, 0, 0, 1, 0, 0);
  subtitulos(t);
  return cv.toDataURL('image/jpeg', .92);
};

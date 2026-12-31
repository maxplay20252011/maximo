import React, { useEffect, useMemo, useState } from "react";
import * as THREE from "three";
import { AbsoluteFill, Audio, continueRender, delayRender, interpolate, staticFile, useCurrentFrame } from "remotion";
import { ThreeCanvas } from "@remotion/three";
import { useThree } from "@react-three/fiber";
import { textures } from "./tex";
import T from "./timing.json";

export const FPS = 30;
export const TOTAL = Math.round(T.dur * FPS);
const seg = (k: string) => T.segs.find((s) => s.k === k)!;
const word = (k: string, n: string) => (T.words.find((w) => w.k === k && w.w.toLowerCase().startsWith(n)) ?? seg(k)).s;
const clamp = (x: number) => Math.max(0, Math.min(1, x));
const ease = (x: number) => { const u = clamp(x); return u * u * (3 - 2 * u); };
const pop = (t: number, t0: number) => { const u = clamp((t - t0) / 0.28); return u === 0 ? 0 : 1 + Math.sin(u * Math.PI) * 0.35 - (1 - ease(u * 1.6)); };

// ---------- momentos (segundos), atados a las palabras ----------
const M = {
  bAgua: word("isla", "balde"), bLava: word("isla", "uno"), sinPiedra: word("isla", "ni"),
  tira: word("mal", "tirás"), obsi: seg("mal").e - 0.25,
  rebob: seg("rebob").s, cava: word("rebob", "cavás"), hondo: word("hondo", "segundo"),
  agua: seg("agua").s, corre: word("agua", "corre"), cae: word("agua", "cae"),
  lava: seg("lava").s, avanza: word("lava", "avanza"), toca: word("lava", "toca"),
  sale: word("sale", "piedra"), pica: seg("pica").s, fin: seg("fin").s,
};
const PICKS = [M.pica + 0.25, word("pica", "aparece") + 0.6, word("pica", "picás") + 0.55, word("pica", "otra.") + 0.35, word("pica", "no"), word("pica", "termina"), word("pica", "nunca")];
const REBOB_END = M.rebob + 0.75;

// ---------- piezas ----------
const geo = new THREE.BoxGeometry(1, 1, 1);
type V3 = [number, number, number];
const Box: React.FC<{ p: V3; s?: V3; c: string; r?: V3 }> = ({ p, s = [1, 1, 1], c, r }) => (
  <mesh geometry={geo} position={p} scale={s} rotation={r}><meshLambertMaterial color={c} /></mesh>
);
type Kind = "grass" | "dirt" | "cobble" | "stone" | "obsidian";
const useMats = () => useMemo(() => {
  const t = textures();
  const m = (map: THREE.Texture) => new THREE.MeshLambertMaterial({ map });
  return { grass: [m(t.grassSide), m(t.grassSide), m(t.grassTop), m(t.dirt), m(t.grassSide), m(t.grassSide)], dirt: m(t.dirt), cobble: m(t.cobble), stone: m(t.stone), obsidian: m(t.obsidian), t };
}, []);
const Block: React.FC<{ k: Kind; p: V3; s?: number }> = ({ k, p, s = 1 }) => {
  const m = useMats();
  return <mesh geometry={geo} material={m[k]} position={p} scale={s} />;
};
/** celda de fluido: caja apoyada en el fondo de la celda, con altura h */
const Fluid: React.FC<{ kind: "water" | "lava"; cell: V3; h: number; t: number }> = ({ kind, cell, h, t }) => {
  const tex = useMemo(() => { const c = textures()[kind].clone(); c.needsUpdate = true; return c; }, [kind]);
  tex.offset.set(kind === "water" ? t * 0.55 : t * 0.12, kind === "water" ? 0 : t * 0.07);
  if (h <= 0.001) return null;
  return (
    <mesh geometry={geo} position={[cell[0], cell[1] - 0.5 + h / 2, cell[2]]} scale={[0.999, h, 0.999]}>
      {kind === "water" ? <meshBasicMaterial map={tex} transparent opacity={0.82} /> : <meshBasicMaterial map={tex} />}
    </mesh>
  );
};
const Bucket: React.FC<{ p: V3; fill: "water" | "lava"; s: number; spin?: number; tilt?: number }> = ({ p, fill, s, spin = 0, tilt = 0 }) => {
  if (s <= 0) return null;
  const t = textures();
  return (
    <group position={p} scale={s} rotation={[0.35, spin, tilt]}>
      <mesh><cylinderGeometry args={[0.55, 0.4, 0.8, 8, 1, true]} /><meshLambertMaterial color="#c9ced6" side={THREE.DoubleSide} flatShading /></mesh>
      <mesh position={[0, -0.4, 0]}><cylinderGeometry args={[0.4, 0.4, 0.04, 8]} /><meshLambertMaterial color="#9aa0aa" /></mesh>
      <mesh position={[0, 0.3, 0]}><cylinderGeometry args={[0.51, 0.51, 0.06, 8]} /><meshBasicMaterial map={t[fill]} /></mesh>
      <mesh position={[0, 0.4, 0]} rotation={[Math.PI / 2, 0, 0]}><torusGeometry args={[0.56, 0.06, 4, 8]} /><meshLambertMaterial color="#e8ecf2" /></mesh>
      <mesh position={[0, 0.42, 0]}><torusGeometry args={[0.56, 0.035, 4, 10, Math.PI]} /><meshLambertMaterial color="#6b7079" /></mesh>
    </group>
  );
};
type Mood = "normal" | "happy" | "shock";
/** personaje original: gorro naranja, buzo turquesa */
const Guy: React.FC<{ p: V3; yaw: number; mood: Mood; arm: number; tool: "pick" | "water" | "lava" | "none"; t: number }> = ({ p, yaw, mood, arm, tool, t }) => {
  const bob = Math.sin(t * 3.2) * 0.02;
  const blink = ((t + 1.3) % 2.7) < 0.1 ? 0.15 : 1;
  const eye = mood === "shock" ? 1.45 : 1;
  return (
    <group position={p} rotation={[0, yaw, 0]} scale={0.95}>
      {[-0.17, 0.17].map((x) => <Box key={x} p={[x, 0.32, 0]} s={[0.3, 0.64, 0.32]} c="#2e3150" />)}
      <Box p={[0, 0.98 + bob, 0]} s={[0.72, 0.7, 0.4]} c="#17a398" />
      <Box p={[0, 1.02 + bob, 0.21]} s={[0.3, 0.16, 0.02]} c="#0f7d74" />
      <Box p={[-0.47, 0.98 + bob, 0]} s={[0.2, 0.68, 0.24]} c="#12897f" r={[0, 0, mood === "shock" ? -0.9 : -0.08]} />
      <group position={[0.47, 1.26 + bob, 0]} rotation={[-arm, 0, 0.05]}>
        <Box p={[0, -0.3, 0]} s={[0.2, 0.68, 0.24]} c="#12897f" />
        <Box p={[0, -0.68, 0]} s={[0.2, 0.14, 0.22]} c="#f2b98a" />
        {tool === "pick" && <group position={[0, -0.7, 0.3]} rotation={[0.5, 0, 0]}><Box p={[0, 0, 0.1]} s={[0.09, 0.09, 0.75]} c="#8a5a2b" /><Box p={[0, 0, 0.5]} s={[0.11, 0.66, 0.11]} c="#c89456" /></group>}
        {(tool === "water" || tool === "lava") && <Bucket p={[0, -0.82, 0.14]} fill={tool} s={0.42} />}
      </group>
      <group position={[0, 1.68 + bob * 1.6, 0]} rotation={[mood === "shock" ? -0.12 : 0.06, 0, Math.sin(t * 1.7) * 0.04]}>
        <Box p={[0, 0, 0]} s={[0.72, 0.66, 0.66]} c="#f2b98a" />
        <Box p={[0, 0.36, -0.01]} s={[0.78, 0.2, 0.72]} c="#f28c28" />
        <Box p={[0, 0.5, -0.02]} s={[0.5, 0.12, 0.46]} c="#f28c28" />
        <Box p={[0, 0.27, 0.355]} s={[0.78, 0.07, 0.03]} c="#d9731a" />
        {[-0.16, 0.16].map((x) => (
          <group key={x} position={[x, 0.04, 0.34]}>
            <Box p={[0, 0, 0]} s={[0.17 * eye, 0.17 * eye * blink, 0.02]} c="#ffffff" />
            <Box p={[0.01, -0.01, 0.015]} s={[0.08, 0.09 * blink * (mood === "shock" ? 0.7 : 1), 0.02]} c="#1b1b24" />
          </group>
        ))}
        {mood === "shock" && <Box p={[0, -0.19, 0.34]} s={[0.17, 0.17, 0.02]} c="#5a2230" />}
        {mood === "happy" && <><Box p={[0, -0.19, 0.34]} s={[0.3, 0.09, 0.02]} c="#5a2230" /><Box p={[0, -0.165, 0.35]} s={[0.26, 0.035, 0.02]} c="#ffffff" /></>}
        {mood === "normal" && <Box p={[0, -0.18, 0.34]} s={[0.2, 0.045, 0.02]} c="#5a2230" />}
      </group>
    </group>
  );
};
/** partículas al romper / formar un bloque */
const Burst: React.FC<{ p: V3; t: number; t0: number; c: string }> = ({ p, t, t0, c }) => {
  const u = t - t0;
  if (u < 0 || u > 0.55) return null;
  return <>{Array.from({ length: 14 }, (_, i) => {
    const a = i * 2.4, sp = 1.3 + (i % 4) * 0.45;
    return <Box key={i} p={[p[0] + Math.cos(a) * sp * u, p[1] + (1.5 + (i % 3)) * u - 6 * u * u, p[2] + 0.55 + Math.sin(a) * 0.4 * u]} s={[0.13 * (1 - u), 0.13 * (1 - u), 0.13 * (1 - u)]} c={c} />;
  })}</>;
};

// ---------- mundo ----------
const ISLAND: { p: V3; k: Kind }[] = [];
for (let x = -4; x <= 5; x++) for (let z = -5; z <= 0; z++) for (let y = -1; y >= -6; y--) {
  const d = Math.hypot((x - 0.5) / 5.2, (z + 1.5) / 4.6);
  if (d > 1.12 - (-y - 1) * 0.14) continue;
  ISLAND.push({ p: [x, y, z], k: y === -1 ? "grass" : "dirt" });
}
const key = (p: V3) => p.join(",");
const DIG: { c: V3; t: number }[] = [
  { c: [-1, -1, 0], t: M.cava }, { c: [0, -1, 0], t: M.cava + 0.28 }, { c: [1, -1, 0], t: M.cava + 0.56 }, { c: [2, -1, 0], t: M.cava + 0.84 }, { c: [0, -2, 0], t: M.hondo },
];
const W: V3 = [-1, -1, 0], H: V3 = [0, -1, 0], H2: V3 = [0, -2, 0], C: V3 = [1, -1, 0], L: V3 = [2, -1, 0];

const World: React.FC<{ t: number }> = ({ t }) => {
  const wrong = t < REBOB_END;
  // ensayo fallido: un pozo de lava; al rebobinar vuelve a ser lava
  const obs = t >= M.obsi && t < M.rebob + 0.35;
  const trap = seg("mal").s - 0.05;
  const holes = new Map<string, number>(wrong ? [[key(C), trap]] : DIG.map((d) => [key(d.c), d.t]));
  const built = t >= REBOB_END;
  const picked = PICKS.filter((p) => t >= p);
  const last = picked.length ? picked[picked.length - 1] : -9;
  const cobbleOn = t >= M.toca + 0.3 && (t - last > 0.22);
  const flow = (t0: number, d: number) => ease((t - t0) / d);
  return (
    <group>
      {ISLAND.map((b, i) => {
        const h = holes.get(key(b.p));
        if (h !== undefined && t >= h) return null;
        return <Block key={i} k={b.k} p={b.p} />;
      })}
      {built && DIG.map((d, i) => t >= d.t && <mesh key={"s" + i} position={[d.c[0], d.c[1], -0.49]}><planeGeometry args={[1, 1]} /><meshBasicMaterial color="#000000" transparent opacity={0.5} /></mesh>)}
      {built && DIG.map((d, i) => <Burst key={i} p={d.c} t={t} t0={d.t} c="#7a4e2e" />)}
      {wrong && t >= trap && (obs ? <Block k="obsidian" p={C} /> : <Fluid kind="lava" cell={C} h={0.86} t={t} />)}
      {wrong && <Burst p={[1, -0.4, 0]} t={t} t0={M.obsi} c="#d8d8e0" />}
      {wrong && t > M.tira + 0.55 && t < M.obsi + 0.15 && <mesh geometry={geo} position={[1, 0.55, 0]} scale={[0.34, 1.3 * flow(M.tira + 0.55, 0.3), 0.34]}><meshBasicMaterial color="#3a7eea" transparent opacity={0.85} /></mesh>}
      {wrong && t > M.tira + 0.3 && t < M.obsi + 0.15 && <Bucket p={[1.42, 1.5, 0]} fill="water" s={0.85} tilt={1.9} />}
      {built && t >= M.agua + 0.3 && <>
        <Fluid kind="water" cell={W} h={0.86 * flow(M.agua + 0.3, 0.25)} t={t} />
        <Fluid kind="water" cell={H} h={0.62 * flow(M.corre, 0.5)} t={t} />
        <Fluid kind="water" cell={H2} h={0.95 * flow(M.cae, 0.45)} t={t} />
      </>}
      {built && t >= M.lava + 0.3 && <>
        <Fluid kind="lava" cell={L} h={0.86 * flow(M.lava + 0.3, 0.25)} t={t} />
        {!(t >= M.toca + 0.3 && t - last > 0.22) && <Fluid kind="lava" cell={C} h={0.6 * (picked.length ? flow(last, 0.22) : flow(M.avanza, M.toca + 0.3 - M.avanza))} t={t} />}
      </>}
      {built && cobbleOn && <Block k="cobble" p={C} />}
      <Burst p={[1, -0.6, 0]} t={t} t0={M.toca + 0.3} c="#d8d8e0" />
      {PICKS.map((p, i) => <Burst key={i} p={C} t={t} t0={p} c="#8e8e91" />)}
      {/* piedras juntadas, se apilan atrás */}
      {picked.map((p, i) => <Block key={i} k="cobble" p={[3.15 + (i % 3) * 0.52, 0.25 + Math.floor(i / 3) * 0.52, -1.5]} s={0.5 * pop(t, p + 0.1)} />)}
      {/* árbol */}
      {[0, 1, 2].map((y) => <Box key={y} p={[-3, y, -3]} c="#6e4a2a" />)}
      {[[0, 3, 0, 2.6, 1], [0, 3.9, 0, 1.6, 0.85]].map(([x, y, z, w, h], i) => <Box key={i} p={[-3 + x, y, -3 + z]} s={[w, h, w]} c={i ? "#4f9a34" : "#428a2c"} />)}
      {/* nubes */}
      {[[-12, 5, -22, 7], [9, 9, -30, 9], [-6, -9, -16, 6], [11, -5, -24, 8], [2, 13, -34, 10]].map(([x, y, z, w], i) => (
        <group key={i} position={[x + t * 0.22, y, z]}><mesh geometry={geo} scale={[w, 1, 3]}><meshBasicMaterial color="#ffffff" /></mesh><mesh geometry={geo} position={[1, 0.8, 0]} scale={[w * 0.5, 0.9, 2.4]}><meshBasicMaterial color="#ffffff" /></mesh></group>
      ))}
    </group>
  );
};

const Actors: React.FC<{ t: number }> = ({ t }) => {
  const swing = (t0: number) => { const u = (t - t0) / 0.3; return u > -0.5 && u < 0.6 ? Math.sin((u + 0.5) * Math.PI) : 0; };
  let p: V3 = [-1.3, -0.5, -1.45], yaw = 0.25, mood: Mood = "normal", arm = 0.25, tool: "pick" | "water" | "lava" | "none" = "none";
  if (t < seg("mal").s) { mood = t > M.sinPiedra ? "shock" : "normal"; p = [0.3, -0.5, -1.5]; yaw = 0; }
  else if (t < M.rebob) { p = [2.05, -0.5, -1.25]; yaw = -0.75; tool = "none"; arm = 1.35 * ease((t - M.tira) / 0.35); if (t >= M.obsi) { mood = "shock"; tool = "none"; yaw = -0.25; p = [1.6, -0.5, -1.4]; } }
  else if (t < M.agua) { tool = "pick"; p = [-0.6, -0.5, -1.45]; arm = 0.4 + 1.1 * Math.max(...DIG.map((d) => swing(d.t))); }
  else if (t < M.lava) { tool = t < M.corre ? "water" : "none"; arm = t < M.corre ? 1.25 : 0.2; p = [-1.6, -0.5, -1.35]; yaw = 0.45; }
  else if (t < M.sale) { tool = t < M.avanza ? "lava" : "none"; arm = t < M.avanza ? 1.25 : 0.2; p = [2.15, -0.5, -1.4]; yaw = -0.55; }
  else if (t < M.fin) { tool = "pick"; p = [1.45, -0.5, -1.15]; yaw = -0.3; mood = "happy"; arm = 0.5 + 1.2 * Math.max(0, ...PICKS.map(swing)); }
  else { mood = "happy"; p = [0.2, -0.5, -1.45]; yaw = 0; arm = 2.7 + Math.sin(t * 9) * 0.25; }
  const jump = t >= M.fin ? Math.abs(Math.sin((t - M.fin) * 6)) * 0.3 : 0;
  const s1 = 1 + 0.3 * Math.sin(clamp((t - M.bAgua) / 0.3) * Math.PI), s2 = 1 + 0.3 * Math.sin(clamp((t - M.bLava) / 0.3) * Math.PI), s3 = pop(t, M.sinPiedra);
  return (
    <group>
      <Guy p={[p[0], p[1] + jump, p[2]]} yaw={yaw} mood={mood} arm={arm} tool={tool} t={t} />
      {t < seg("mal").s && <>
        <Bucket p={[-1.25, 2.6 + Math.sin(t * 3) * 0.08, -0.6]} fill="water" s={1.15 * s1} spin={t * 0.9} />
        <Bucket p={[1.85, 2.6 + Math.cos(t * 3) * 0.08, -0.6]} fill="lava" s={1.15 * s2} spin={-t * 0.9} />
        {s3 > 0 && <group position={[0.3, 3.75, -1]} scale={s3}>
          <group rotation={[0.45, 0.7 + t, 0]}><Block k="stone" p={[0, 0, 0]} s={0.85} /></group>
          {[0.785, -0.785].map((r) => <mesh key={r} geometry={geo} position={[0, 0, 1]} rotation={[0, 0, r]} scale={[1.7, 0.22, 0.05]}><meshBasicMaterial color="#ff2d2d" /></mesh>)}
        </group>}
      </>}
    </group>
  );
};

// ---------- cámara: cortes por frase, con empuje suave ----------
type Shot = { a: number; from: [V3, V3]; to: [V3, V3] };
const SHOTS: Shot[] = [
  { a: 0, from: [[2.5, 3.4, 13.5], [0.3, 1.9, -1]], to: [[0.6, 3, 15], [0.3, 1.65, -1]] },
  { a: seg("mal").s, from: [[5.5, 4.2, 11.5], [1.3, 0.35, -0.3]], to: [[4.2, 3.6, 9.8], [1.2, 0.25, -0.3]] },
  { a: M.obsi + 0.1, from: [[2.3, 2.6, 8.6], [1.15, -0.05, -0.2]], to: [[1.8, 2.2, 7.4], [1.1, -0.15, -0.2]] },
  { a: M.rebob, from: [[-3, 6, 15], [0.5, -0.2, -0.8]], to: [[0.5, 5.2, 14], [0.5, -0.5, -0.5]] },
  { a: seg("hondo").s, from: [[0.3, 2.4, 9.5], [0.2, -0.9, 0]], to: [[0.1, 1.9, 8.2], [0.1, -1.1, 0]] },
  { a: M.agua, from: [[-3.6, 3.6, 12], [-0.4, -0.35, -0.3]], to: [[-1.6, 2.5, 11], [-0.2, -0.75, -0.2]] },
  { a: M.lava, from: [[5, 3.6, 12], [1.2, -0.3, -0.3]], to: [[2.8, 2.5, 10.5], [1.0, -0.55, -0.2]] },
  { a: M.sale - 0.15, from: [[2.1, 2.2, 8], [1, 0, 0]], to: [[1.6, 1.8, 7.1], [1, -0.1, 0]] },
  { a: M.pica, from: [[3.6, 4, 13], [1.3, 0.05, -0.5]], to: [[0.2, 3.4, 11.5], [1.3, 0.05, -0.5]] },
  { a: M.fin, from: [[1, 2.6, 10], [0.35, 0.15, -0.5]], to: [[-6, 7, 22], [0.4, 0.2, -1.2]] },
];
const Cam: React.FC<{ t: number }> = ({ t }) => {
  const camera = useThree((s) => s.camera);
  let i = 0; while (i + 1 < SHOTS.length && t >= SHOTS[i + 1].a) i++;
  const s = SHOTS[i], end = SHOTS[i + 1]?.a ?? T.dur;
  const u = i === SHOTS.length - 1 ? ease((t - s.a) / (end - s.a)) : 0.15 * clamp((t - s.a) / (end - s.a)) + 0.85 * ease((t - s.a) / (end - s.a));
  const l = (a: V3, b: V3) => a.map((v, k) => v + (b[k] - v) * u) as V3;
  const punch = i > 0 ? 1 + 0.07 * (1 - clamp((t - s.a) / 0.22)) : 1;
  const look = l(s.from[1], s.to[1]), pos = l(s.from[0], s.to[0]);
  camera.position.set(...(pos.map((v, k) => look[k] + (v - look[k]) * punch) as V3));
  camera.lookAt(...look);
  camera.updateMatrixWorld();
  return null;
};

// ---------- subtítulos palabra por palabra ----------
const GROUPS = (() => {
  const g: (typeof T.words)[] = [];
  for (const w of T.words) {
    const cur = g[g.length - 1];
    if (cur && cur[0].k === w.k && cur.length < 3 && !/[.,!?]$/.test(cur[cur.length - 1].w) && cur.map((x) => x.w).join(" ").length + w.w.length <= 16) cur.push(w);
    else g.push([w]);
  }
  return g;
})();
const Captions: React.FC<{ t: number }> = ({ t }) => {
  let i = -1; while (i + 1 < GROUPS.length && t >= GROUPS[i + 1][0].s - 0.03) i++;
  if (i < 0) return null;
  const g = GROUPS[i];
  if (t > g[g.length - 1].e + 0.3) return null;
  const k = interpolate(t - g[0].s, [0, 0.12], [0.78, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  return (
    <div style={{ position: "absolute", top: 1330, left: 60, right: 150, display: "flex", justifyContent: "center", flexWrap: "wrap", gap: "0 22px", transform: `scale(${k})`, fontFamily: "Cap", fontSize: 86, lineHeight: 1.12, textTransform: "uppercase" }}>
      {g.map((w, n) => {
        const on = t >= w.s - 0.03 && (n === g.length - 1 || t < g[n + 1].s - 0.03);
        return <span key={n} style={{ color: on ? "#ffe234" : "#fff", WebkitTextStroke: "16px #10131f", paintOrder: "stroke fill", textShadow: "0 10px 0 rgba(0,0,0,.35)" }}>{w.w.replace(/[.,]$/, "")}</span>;
      })}
    </div>
  );
};

export const Short: React.FC = () => {
  const f = useCurrentFrame(), t = f / FPS;
  const [h] = useState(() => delayRender("font"));
  useEffect(() => { new FontFace("Cap", `url(${staticFile("font.woff2")})`).load().then((x) => { (document.fonts as any).add(x); continueRender(h); }); }, [h]);
  const rew = t >= M.rebob && t < REBOB_END;
  const flash = Math.max(0, 1 - Math.abs(t - M.obsi) / 0.1) * 0.7 + Math.max(0, 1 - Math.abs(t - M.toca - 0.3) / 0.1) * 0.5;
  const count = PICKS.filter((p) => t >= p).length;
  const shown = count < 4 ? count : [8, 16, 32, 64][Math.min(3, count - 4)];
  return (
    <AbsoluteFill style={{ background: "linear-gradient(#4f97ee 0%, #9fd0ff 55%, #dff1ff 100%)" }}>
      <ThreeCanvas width={1080} height={1920} camera={{ fov: 34, near: 0.3, far: 200 }} gl={{ antialias: true }} flat>
        <Cam t={t} />
        <hemisphereLight args={["#ffffff", "#8a7a6a", 2.1]} />
        <directionalLight position={[4, 8, 6]} intensity={1.5} />
        <World t={t} />
        <Actors t={t} />
      </ThreeCanvas>
      {count > 0 && t < M.fin && (
        <div style={{ position: "absolute", top: 230, left: 0, right: 0, textAlign: "center", fontFamily: "Cap", fontSize: 150, color: "#fff", WebkitTextStroke: "22px #10131f", paintOrder: "stroke fill" }}>×{shown}</div>
      )}
      {rew && <AbsoluteFill style={{ background: "repeating-linear-gradient(rgba(20,20,40,.35) 0 6px, rgba(120,120,160,.12) 6px 14px)", backgroundPositionY: f * 23 }} />}
      {rew && <div style={{ position: "absolute", top: 340, width: "100%", textAlign: "center", fontSize: 210, color: "#fff", fontFamily: "Cap" }}>◀◀</div>}
      {flash > 0 && <AbsoluteFill style={{ background: "#fff", opacity: flash }} />}
      <Captions t={t} />
      <Audio src={staticFile("mix.wav")} />
    </AbsoluteFill>
  );
};

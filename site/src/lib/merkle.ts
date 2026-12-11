// The home-page Merkle hero: SHRINCS's unbalanced stateful tree as a comb of 8 leaves (7 spine nodes).
// Spine node s_j has leaf l_j and the rest of the spine as children; s6 has leaves l6 and l7. Later counters
// sit deeper, which is why stateful signatures grow with the counter (AGENTS.md section 2.7).
// public/js/merkle-hero.js animates the same model in the browser; keep frame() in step with it
// (site/test/merkle.test.ts checks both against each other).
export interface MNode { id: string; x: number; y: number; level: number; parent: string | null; leaf: boolean; k?: number }

export const LEAVES = 8;
export const TICK_MS = 700;
export const BUILD = 9;
/** The static frame: counter 2 verified (root ok), counters 0 and 1 spent. */
export const STATIC_TICK = 28;

export function nodes(): MNode[] {
  const S = (j: number) => ({ x: 160 + j * 48, y: 40 + j * 50 });
  const out: MNode[] = [];
  for (let j = 0; j < 7; j++) out.push({ id: `s${j}`, ...S(j), level: j, parent: j ? `s${j - 1}` : null, leaf: false });
  for (let k = 0; k < LEAVES; k++) {
    const p = S(Math.min(k, 6));
    out.push({ id: `l${k}`, x: k < 7 ? p.x - 72 : p.x + 48, y: p.y + 50, level: k < 7 ? k + 1 : 7, parent: `s${Math.min(k, 6)}`, leaf: true, k });
  }
  return out;
}

export const path = (k: number) => { const a = [`l${k}`]; for (let j = Math.min(k, 6); j >= 0; j--) a.push(`s${j}`); return a; };
export const auth = (k: number) => {
  const a = [k < 6 ? `s${k + 1}` : k === 6 ? "l7" : "l6"];
  for (let j = Math.min(k, 6) - 1; j >= 0; j--) a.push(`l${j}`);
  return a;
};

export interface Frame { cls: Record<string, string[]>; edgeOn: string[]; leafText: Record<string, string>; r1: string; r2: string; phase: string }

export function cycleLength() { let c = BUILD; for (let k = 0; k < LEAVES; k++) c += 4 + path(k).length; return c + 3; }

export function frame(tick: number): Frame {
  const all = nodes();
  const D = Array.from({ length: LEAVES }, (_, k) => 4 + path(k).length);
  const t = tick % cycleLength();
  let reveal = 99, cur = -1, sub = 0, phase = "done";
  const spent: Record<string, boolean> = {};
  if (t < BUILD) { phase = "build"; reveal = t; }
  else {
    let t2 = t - BUILD;
    for (let k = 0; k < LEAVES; k++) { if (t2 < D[k]) { cur = k; sub = t2; phase = "sign"; break; } t2 -= D[k]; spent[`l${k}`] = true; }
  }
  const lit: Record<string, boolean> = {}, au: Record<string, boolean> = {};
  const P = cur >= 0 ? path(cur) : [];
  let rootOk = false;
  if (cur >= 0) {
    if (sub >= 1) for (const id of auth(cur)) au[id] = true;
    const n = Math.max(0, Math.min(P.length, sub - 1));
    for (let i = 0; i < n; i++) lit[P[i]] = true;
    rootOk = sub >= 2 + P.length;
  }
  const cls: Record<string, string[]> = {}, leafText: Record<string, string> = {}, edgeOn: string[] = [];
  for (const n of all) {
    const c: string[] = [];
    if (n.level > reveal) c.push("is-hidden");
    if (spent[n.id]) c.push("is-spent");
    if (au[n.id] && !lit[n.id]) c.push("is-auth");
    if (lit[n.id]) c.push("is-lit");
    if (cur >= 0 && n.id === `l${cur}`) c.push("is-cur");
    if (n.id === "s0" && rootOk) c.push("is-ok");
    cls[n.id] = c;
    if (n.parent && lit[n.id] && lit[n.parent]) edgeOn.push(n.id);
    if (n.leaf) leafText[n.id] = spent[n.id] ? `#${n.k} spent` : `#${n.k}`;
  }
  let r1: string, r2: string;
  if (phase === "build") { r1 = `BUILD · level ${Math.min(reveal, 7)} of 7`; r2 = "Unbalanced tree: each level adds one leaf, so later counters sit deeper."; }
  else if (phase === "sign") {
    const d = P.length - 1;
    if (rootOk) { r1 = `VERIFY · counter ${cur} · VALID`; r2 = `The recomputed root matches sf_root in the public key. Counter ${cur} is now spent.`; }
    else if (sub === 0) { r1 = `SIGN · counter ${cur} · one-time key #${cur}`; r2 = "Next unused leaf. Its counter is recorded before signing."; }
    else { r1 = `AUTH PATH · depth ${d} · ${d} sibling hash${d === 1 ? "" : "es"}`; r2 = `Hashing up from leaf #${cur} to the root.`; }
  } else { r1 = `ALL ${LEAVES} LEAVES SPENT`; r2 = "This key can only sign statelessly now (SLH-DSA path, 5,777 bytes)."; }
  return { cls, edgeOn, leafText, r1, r2, phase };
}

// The server-rendered frame (site/src/lib/merkle.ts) and the browser animation (public/js/merkle-hero.js) share one model.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { runInNewContext } from "node:vm";
import { describe, expect, it } from "vitest";
import { STATIC_TICK, auth, cycleLength, frame, path } from "../src/lib/merkle.ts";

const sandbox: Record<string, unknown> = {};
runInNewContext(readFileSync(join(__dirname, "../public/js/merkle-hero.js"), "utf8"), { globalThis: sandbox, window: undefined });
const jsFrame = (sandbox as { MerkleHeroFrame: (t: number) => unknown }).MerkleHeroFrame;

describe("merkle hero model", () => {
  it("is an unbalanced comb: leaf k's path has min(k,6)+2 nodes and as many sibling hashes as edges", () => {
    for (let k = 0; k < 8; k++) { expect(path(k)).toHaveLength(Math.min(k, 6) + 2); expect(auth(k)).toHaveLength(path(k).length - 1); }
  });
  it("static frame: counter 2 verified, 0 and 1 spent", () => {
    const f = frame(STATIC_TICK);
    expect(f.r1).toBe("VERIFY · counter 2 · VALID");
    expect(f.cls.s0).toContain("is-ok");
    expect(f.cls.l0).toContain("is-spent");
    expect(f.cls.l1).toContain("is-spent");
    expect(f.cls.l2).toContain("is-cur");
  });
  it("ends with all leaves spent and the stateless note, then resets", () => {
    const end = frame(cycleLength() - 1);
    expect(end.r1).toBe("ALL 8 LEAVES SPENT");
    expect(end.r2).toContain("5,777 bytes");
    expect(frame(cycleLength()).phase).toBe("build");
  });
  it("browser script matches the server model on every tick", () => {
    for (let t = 0; t < cycleLength(); t++) expect(JSON.parse(JSON.stringify(jsFrame(t)))).toEqual(frame(t));
  });
});

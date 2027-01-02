// The live views /viz/swarm/live/, /viz/api/live/ and /viz/mcp/live/: their hooks exist, they stay inside the site's CSP, and
// the public site never asks for the operator feed.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { entryFor } from "../src/lib/nav.ts";
import { vizScripts } from "../src/lib/viz-scripts.ts";

const read = (f: string) => readFileSync(join(__dirname, "..", f), "utf8");
const common = read("public/js/viz-common.js");
const swarm = read("public/js/viz-swarm.js");
const telemetry = read("public/js/viz-telemetry.js");
const pages = Object.fromEntries(["swarm", "api", "mcp"].map((v) => [v, read(`src/pages/viz/${v}/live.astro`)])) as Record<"swarm" | "api" | "mcp", string>;
const head = read("src/components/VizHead.astro");

describe("live views", () => {
  it("has a page for each view, under About", () => {
    for (const [view, page] of Object.entries(pages)) {
      expect(page).toContain(`data-viz="${view}"`);
      expect(entryFor(`/viz/${view}/live/`)?.id).toBe("about");
    }
  });

  it("only writes to panels that the page has", () => {
    const ids = (src: string, call: string) => [...src.matchAll(new RegExp(`\\b${call}\\("([\\w-]+)"`, "g"))].map((m) => m[1]!);
    for (const id of ids(swarm, "fill")) expect(pages.swarm, id).toContain(`data-vz-body="${id}"`);
    for (const id of ids(swarm, "tag")) expect(pages.swarm, id).toContain(`data-vz-tag="${id}"`);
    for (const view of ["api", "mcp"] as const) {
      for (const id of ids(telemetry, "fill").filter((i) => i !== "limits" || view === "api")) expect(pages[view], id).toContain(`data-vz-body="${id}"`);
      for (const id of ids(telemetry, "tag").filter((i) => i !== "limits" || view === "api")) expect(pages[view], id).toContain(`data-vz-tag="${id}"`);
    }
    for (const id of ["dot", "conn"]) expect(head).toContain(`data-vz="${id}"`);
  });

  it("keeps text from the API out of markup and styles out of attributes", () => {
    for (const src of [common, swarm, telemetry]) {
      expect(src).not.toMatch(/innerHTML|outerHTML|insertAdjacentHTML|document\.write|\beval\(|new Function/);
      expect(src).not.toMatch(/setAttribute\("style"|\.cssText/);
    }
  });

  it("asks for the operator feed only on the local cockpit, and for profile pictures only on its own origin", () => {
    for (const src of [swarm, telemetry]) {
      for (const line of src.split("\n").filter((l) => l.includes("/ops.json"))) expect(line).toMatch(/^\s*if \(V\.isLocal\)/);
    }
    expect(common).toContain('base: isLocal ? "/avatar/" : "/api/v1/avatars/"');
    expect(common).toContain("if (!Number.isInteger(id)) return;");
    for (const src of [common, swarm, telemetry]) expect(src).not.toMatch(/githubusercontent|\.src = [`"']https?:/);
    for (const m of pages.swarm.matchAll(/<article[^>]*data-ops-only[^>]*>/g)) expect(m[0]).toContain("hidden");
  });

  it("keeps account and resource ids out of the cockpit server", () => {
    const server = readFileSync(join(__dirname, "../../scripts/ops/cockpit.ts"), "utf8");
    expect(server).not.toMatch(/\bi-[0-9a-f]{8,}\b|"E[A-Z0-9]{12,}"|\b\d{12}\b/);
    expect(server).toContain('.listen(PORT, "127.0.0.1"');
  });

  it("stays within the public limit of an address with three visible tabs (policy/protocol.yaml)", () => {
    const ms = (name: string, src: string) => Number(new RegExp(`${name} = ([\\d_]+)`).exec(src)![1]!.replace("_", ""));
    const perMinute = 60_000 / ms("EVENTS_MS", swarm) + 60_000 / ms("STATUS_MS", swarm) + 60 / 20 + 60 / 90;
    expect(perMinute * 3).toBeLessThanOrEqual(120);
    expect((60_000 / ms("POLL_MS", telemetry) + 6) * 3).toBeLessThanOrEqual(120);
  });

  it("measures the page only after it changed, never for each frame", () => {
    for (const src of [swarm, telemetry]) {
      const draw = src.slice(src.indexOf("V.stage("), src.indexOf("\n  });\n", src.indexOf("V.stage(")));
      expect(draw.length).toBeGreaterThan(500);
      expect(draw).not.toMatch(/getBoundingClientRect|offset(Left|Top|Width|Height)|scroll(Left|Width|Height)|getComputedStyle/);
    }
  });

  it("says that the dots are real events and honours reduced motion", () => {
    expect(pages.swarm).toContain("Each moving dot is one event of the public audit feed, or one merge.");
    expect(common).toContain("prefers-reduced-motion: reduce");
  });

  it("loads the shared script and the script of the view with one mark, so that a browser never mixes two releases", () => {
    for (const view of ["swarm", "telemetry"] as const) {
      const [shared, own] = vizScripts(view).map((s) => s.split("?v="));
      expect([shared![0], own![0]]).toEqual(["/js/viz-common.js", `/js/viz-${view}.js`]);
      expect(shared![1]).toMatch(/^[0-9a-f]{10}$/);
      expect(own![1]).toBe(shared![1]);
    }
    for (const page of Object.values(pages)) expect(page).toContain("scripts={vizScripts(");
  });

  it("moves cards and rows, and never builds a whole list again", () => {
    for (const src of [swarm, telemetry]) {
      expect(src).toContain("V.arrange(");
      expect(src).not.toMatch(/replaceChildren\(\.\.\./);
    }
  });
});

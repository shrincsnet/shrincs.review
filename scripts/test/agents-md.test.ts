// Root AGENTS.md: SHRINCSNET context for agents, marked as context and never protocol.
import { existsSync, readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { describe, expect, it } from "vitest";

const ROOT = resolve(import.meta.dirname, "..", "..");
const read = (f: string) => readFileSync(join(ROOT, f), "utf8");

const FETCHED_AT = "2026-12-10T22:30:26Z";
const SOURCES = [
  "https://shrincsnet.com/llms.txt",
  "https://shrincsnet.com/llms-full.txt",
  "https://shrincsnet.com",
  "https://github.com/shrincsnet/bitcoin-dev/blob/26-12-08-p2mr-shrincs-p521/doc/p2mr-pqc.md",
];
const LINK_LINE = "Context on SHRINCSNET for agents: [AGENTS.md](AGENTS.md) (context, not protocol)";

describe("AGENTS.md", () => {
  it("exists at the repository root", () => {
    expect(existsSync(join(ROOT, "AGENTS.md"))).toBe(true);
  });

  const text = existsSync(join(ROOT, "AGENTS.md")) ? read("AGENTS.md") : "";
  // The top: everything before section 1 (the Hard rules box, ADR 0018, then the context notes).
  const head = text.slice(0, text.indexOf("\n## 1."));

  it("is marked context, not protocol, at the top, deferring to protocol/protocol.txt", () => {
    expect(head).toMatch(/CONTEXT, NOT PROTOCOL/);
    expect(head).toContain("protocol/protocol.txt");
  });

  it("warns that the consensus code is unreviewed and the rules may change", () => {
    expect(head).toMatch(/consensus code is unreviewed and the rules may change/i);
  });

  it("cites the four sources by URL with the fetch date", () => {
    const sources = text.slice(text.indexOf("## Sources"));
    expect(sources).toContain(FETCHED_AT);
    for (const url of SOURCES) expect(sources, url).toContain(url);
    expect(sources.match(/`[0-9a-f]{64}`/g)?.length ?? 0).toBeGreaterThanOrEqual(4);
  });
});

describe("AGENTS.md is linked", () => {
  for (const f of ["README.md", "CONTRIBUTING.md"]) {
    it(`from ${f}`, () => {
      expect(read(f)).toContain(LINK_LINE);
    });
  }
});

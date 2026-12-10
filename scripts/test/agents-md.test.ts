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

describe("AGENTS.md section 7: the SHRINCS BIP", () => {
  const text = read("AGENTS.md");
  const sec = text.slice(text.indexOf("## 7. The SHRINCS BIP"), text.indexOf("## Sources"));
  it("names the PR, pinned head, version, status and what it specifies", () => {
    for (const s of ["`bitcoin/bips` PR 2407", "7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de", "`Version: 0.2.0`", "`Status: Draft`", "stateful", "stateless", "SHA-256", "NIST security category 1", "shrincs.py"]) expect(sec, s).toContain(s);
  });
  it("says plainly that R0 does not match, and names the R0 pins and SHRINCSNET's commit", () => {
    expect(sec).toContain("The R0 pins **do not match this BIP version**");
    for (const s of ["PIN-R0-bip", "PIN-R0-bip-impl", "PIN-R0-bip-snapshot", "5a6878a03bb9e7be713b310f3d7ca31d8a05ec14", "f6ec72bce483"]) expect(sec, s).toContain(s);
  });
  it("links nothing upstream as a clickable PR link and mentions nobody (protocol F5)", () => {
    expect(sec).not.toMatch(/https:\/\/github\.com\/bitcoin\/bips\/pull/);
    expect(sec).not.toMatch(/(^|\s)@[A-Za-z0-9-]+/);
    expect(sec).not.toMatch(/[A-Za-z0-9-]+\/[A-Za-z0-9._-]+#\d+/);
  });
});

describe("AGENTS.md is linked", () => {
  for (const f of ["README.md", "CONTRIBUTING.md"]) {
    it(`from ${f}`, () => {
      expect(read(f)).toContain(LINK_LINE);
    });
  }
});

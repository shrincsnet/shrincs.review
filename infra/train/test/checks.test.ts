import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import * as Effect from "effect/Effect";
import { describe, expect, it } from "vitest";
import { failingRecordPaths, failureLine, recordGroupSteps, runStep } from "../src/checks.ts";

describe("failingRecordPaths", () => {
  const added = ["graveyard/GRV-000001.md", "graveyard/GRV-000002.md", "graveyard/GRV-000003.md", "findings/FND-000001/finding.md"];

  it("blames the path of a validate error, not records its message or a warning names", () => {
    const tail = [
      "error graveyard/GRV-000002.md: [prior-work.citation-required] already has prior swarm records (GRV-000001); a finding's sections",
      "flag  graveyard/GRV-000003.md: [content.imperative] follow_ups[0]",
      "FAIL: 1 error(s), 1 flag(s)",
    ].join("\n");
    const named = failingRecordPaths({ name: "validate", tail }, added);
    expect([...named.keys()]).toEqual(["graveyard/GRV-000002.md"]);
    expect(named.get("graveyard/GRV-000002.md")).toContain("[prior-work.citation-required]");
    expect(failureLine({ tail })).toMatch(/^error graveyard\/GRV-000002\.md: /);
  });

  it("names nothing when the error is on a record the batch did not add", () => {
    expect(failingRecordPaths({ name: "validate", tail: "error graveyard/GRV-000009.md: bad" }, added).size).toBe(0);
  });

  it("takes a full path from the output of a step without error lines", () => {
    const named = failingRecordPaths({ name: "seed-baseline", tail: "FAIL findings/FND-000001/finding.md\na finding" }, added);
    expect([...named.keys()]).toEqual(["findings/FND-000001/finding.md"]);
  });

  it("runs validate without its warnings and loads vitest config natively for read-only worktrees", () => {
    const steps = recordGroupSteps("/w/ic.json");
    expect(steps[0]!.argv).toEqual(["bun", "run", "validate", "--quiet-flags", "--implementer-context=/w/ic.json"]);
    expect(steps[1]!.argv).toEqual([
      "bun", "x", "vitest", "run", "--configLoader", "native",
      "scripts/test/seed.test.ts", "scripts/test/baseline-r1.test.ts",
      "scripts/test/baseline-r3.test.ts", "scripts/test/baseline-r4.test.ts",
    ]);
  });
});

describe("runStep process group cleanup", () => {
  it("kills the entire detached process group (including grandchildren) on timeout", async () => {
    const dir = mkdtempSync(join(tmpdir(), "train-checks-pg-"));
    const pidFile = join(dir, "grandchild.pid");
    try {
      const res = await Effect.runPromise(
        runStep(
          {
            name: "validate",
            argv: ["sh", "-c", `sleep 30 & echo $! > ${JSON.stringify(pidFile)}; wait`],
          },
          dir,
          { PATH: process.env.PATH ?? "/usr/bin:/bin" },
          300,
        ),
      );
      expect(res.ok).toBe(false);
      expect(res.tail).toBe("step timed out");

      const grandchildPid = Number(readFileSync(pidFile, "utf8").trim());
      expect(Number.isInteger(grandchildPid) && grandchildPid > 1).toBe(true);
      // Give the OS a moment to reap the SIGKILLed grandchild, then verify ESRCH.
      let alive = true;
      for (let i = 0; i < 20; i++) {
        try {
          process.kill(grandchildPid, 0);
          await new Promise((r) => setTimeout(r, 25));
        } catch (err) {
          if ((err as NodeJS.ErrnoException).code === "ESRCH") {
            alive = false;
            break;
          }
        }
      }
      expect(alive).toBe(false);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });
});

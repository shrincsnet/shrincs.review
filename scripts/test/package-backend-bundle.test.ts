import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { packageBackendBundle } from "../package/backend-bundle.ts";
import { readTar } from "../package/tar.ts";
import { HEX64, sha256B64, sha256Hex } from "../package/util.ts";

describe("packageBackendBundle", () => {
  it("packs lambda zips, api-host, and merge-train into backend-release.tgz while skipping edge-not-found", () => {
    const tmp = mkdtempSync(join(tmpdir(), "shrincs-backend-bundle-"));
    try {
      const distDir = join(tmp, "dist");
      mkdirSync(join(distDir, "lambda"), { recursive: true });
      mkdirSync(join(distDir, "api-host"), { recursive: true });
      mkdirSync(join(distDir, "merge-train"), { recursive: true });

      const version = "3e6e3227b098";
      const gitCommit = "3e6e3227b098f02bb6ebd55256e8938ed679592c";

      const hygieneZip = Buffer.from("hygiene-zip-payload", "utf8");
      const edgeZip = Buffer.from("edge-zip-payload", "utf8");
      writeFileSync(join(distDir, "lambda", "hygiene.zip"), hygieneZip);
      writeFileSync(join(distDir, "lambda", "edge-not-found.zip"), edgeZip);
      writeFileSync(
        join(distDir, "lambda", "manifest.json"),
        JSON.stringify({
          version,
          functions: [
            {
              name: "hygiene",
              zip: "hygiene.zip",
              sha256: sha256Hex(hygieneZip),
              base64_sha256: sha256B64(hygieneZip),
              bytes: hygieneZip.byteLength,
            },
            {
              name: "edge-not-found",
              zip: "edge-not-found.zip",
              sha256: sha256Hex(edgeZip),
              base64_sha256: sha256B64(edgeZip),
              bytes: edgeZip.byteLength,
            },
          ],
        }),
      );

      const apiTar = Buffer.from("api-host-tar-payload", "utf8");
      writeFileSync(join(distDir, "api-host", `api-host-${version}.tar.gz`), apiTar);
      writeFileSync(
        join(distDir, "api-host", "manifest.json"),
        JSON.stringify({
          version,
          git_commit: gitCommit,
          artifact: `api-host-${version}.tar.gz`,
          sha256: sha256Hex(apiTar),
          bytes: apiTar.byteLength,
        }),
      );

      const trainTar = Buffer.from("merge-train-tar-payload", "utf8");
      writeFileSync(join(distDir, "merge-train", `merge-train-${version}.tar.gz`), trainTar);
      writeFileSync(
        join(distDir, "merge-train", "manifest.json"),
        JSON.stringify({
          version,
          git_commit: gitCommit,
          artifact: `merge-train-${version}.tar.gz`,
          sha256: sha256Hex(trainTar),
          bytes: trainTar.byteLength,
        }),
      );

      const res = packageBackendBundle({ distDir });
      expect(HEX64.test(res.sha256)).toBe(true);
      expect(res.manifest.git_commit).toBe(gitCommit);
      expect(Object.keys(res.manifest.lambdas)).toEqual(["hygiene"]);

      const entries = readTar(readFileSync(res.outPath));
      expect(entries.map((e) => e.name).sort()).toEqual([
        `api-host/api-host-${version}.tar.gz`,
        "bundle-manifest.json",
        "lambda/hygiene.zip",
        `merge-train/merge-train-${version}.tar.gz`,
      ]);
    } finally {
      rmSync(tmp, { recursive: true, force: true });
    }
  });
});

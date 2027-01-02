// The scripts of the live views. Their addresses carry a mark of their contents: a browser keeps a script for five minutes, and
// without the mark a page could run a new script with the old shared one just after a release.
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { REPO_ROOT } from "./config.ts";

export function vizScripts(view: "swarm" | "telemetry"): string[] {
  const files = ["viz-common.js", `viz-${view}.js`];
  const mark = createHash("sha256");
  for (const f of files) mark.update(readFileSync(join(REPO_ROOT, "site/public/js", f)));
  const v = mark.digest("hex").slice(0, 10);
  return files.map((f) => `/js/${f}?v=${v}`);
}

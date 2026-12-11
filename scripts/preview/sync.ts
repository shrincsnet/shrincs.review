// Upload a built site to s3://<bucket>/<slug>/ with production's Content-Type and Cache-Control (the site-deployer
// Lambda's contentType()/cacheControl(), imported, not copied), then delete stale keys (ADR 5097).
// CLI: `bun scripts/preview/sync.ts <dir> <bucket> <slug>`; needs the aws CLI and credentials in the environment.
import { spawnSync } from "node:child_process";
import { readdirSync, statSync } from "node:fs";
import { join, relative } from "node:path";
import { cacheControl, contentType } from "../../infra/lambdas/site-deployer/handler.ts";
import { SLUG_RE } from "./slug.ts";

export interface UploadGroup {
  contentType: string;
  cacheControl: string;
  files: string[];
}

/** Group relative paths (with `/`) by their production headers. aws CLI filters are globs, so glob characters are refused. */
export function uploadGroups(files: string[]): UploadGroup[] {
  const groups = new Map<string, UploadGroup>();
  for (const f of [...files].sort()) {
    if (/[*?[\]\\]/.test(f)) throw new Error(`file name with glob characters: ${JSON.stringify(f)}`);
    const ct = contentType(f);
    const cc = cacheControl(f);
    const key = `${ct}\n${cc}`;
    if (!groups.has(key)) groups.set(key, { contentType: ct, cacheControl: cc, files: [] });
    groups.get(key)!.files.push(f);
  }
  return [...groups.values()];
}

/** The aws CLI argument lists: one `s3 cp` per header group, then a `sync --delete` that only removes stale keys. */
export function awsCommands(dir: string, bucket: string, slug: string, files: string[]): string[][] {
  if (!SLUG_RE.test(slug)) throw new Error(`invalid slug ${JSON.stringify(slug)}`);
  const dest = `s3://${bucket}/${slug}/`;
  const cmds = uploadGroups(files).map((g) => ["s3", "cp", dir, dest, "--recursive", "--only-show-errors", "--exclude", "*", ...g.files.flatMap((f) => ["--include", f]), "--content-type", g.contentType, "--cache-control", g.cacheControl]);
  // Every local file was just uploaded, so --size-only makes this pass delete only.
  cmds.push(["s3", "sync", dir, dest, "--delete", "--size-only", "--only-show-errors"]);
  return cmds;
}

function walk(dir: string, root = dir): string[] {
  return readdirSync(dir).flatMap((n) => {
    const p = join(dir, n);
    return statSync(p).isDirectory() ? walk(p, root) : [relative(root, p).split("\\").join("/")];
  });
}

if (import.meta.main) {
  const [dir, bucket, slug] = process.argv.slice(2);
  if (!dir || !bucket || !slug) {
    process.stderr.write("usage: bun scripts/preview/sync.ts <dir> <bucket> <slug>\n");
    process.exit(2);
  }
  for (const args of awsCommands(dir, bucket, slug, walk(dir))) {
    const r = spawnSync("aws", args, { stdio: "inherit" });
    if (r.status !== 0) process.exit(r.status ?? 1);
  }
}

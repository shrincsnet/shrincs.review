// Preview slug rule (ADR 5097). Branch `preview/<name>` -> one DNS label for https://<slug>.preview.shrincs.review/.
// Must stay consistent with infra/envs/preview/viewer-request.js, which accepts exactly the labels this returns
// (scripts/test/preview.test.ts checks both). CLI: `bun scripts/preview/slug.ts <branch>` prints the slug or exits 1.

export const PREVIEW_BRANCH_PREFIX = "preview/";
export const SLUG_RE = /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/;

/** `preview/Foo_Bar` or `refs/heads/preview/Foo_Bar` -> `foo-bar`. Throws on non-preview refs and empty slugs. */
export function previewSlug(ref: string): string {
  const branch = ref.startsWith("refs/heads/") ? ref.slice("refs/heads/".length) : ref;
  if (!branch.startsWith(PREVIEW_BRANCH_PREFIX)) throw new Error(`not a preview branch: ${JSON.stringify(ref)}`);
  const slug = branch
    .slice(PREVIEW_BRANCH_PREFIX.length)
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 63)
    .replace(/-+$/, "");
  if (!SLUG_RE.test(slug)) throw new Error(`branch ${JSON.stringify(ref)} gives an empty or invalid slug`);
  return slug;
}

if (import.meta.main) {
  try {
    process.stdout.write(`${previewSlug(process.argv[2] ?? "")}\n`);
  } catch (e) {
    process.stderr.write(`preview-slug: ${(e as Error).message}\n`);
    process.exit(1);
  }
}

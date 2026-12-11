// Source links for the figs-b figures (FigKeys, FigTwoPaths, FigSignTx), built the same way as
// pages/shrincs/index.astro builds its links: a permalink into the active baseline's `bip` pin (repository and
// full commit from repo data, never hand-copied), falling back to /baseline/ when the pin or the path is missing.
import { blobUrl } from "../../lib/config.ts";
import { activeBaselinePins } from "../../lib/data.ts";

const isRepo = (r: string) => /^[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+$/.test(r);
const isCommit = (c: string) => /^[0-9a-f]{40}([0-9a-f]{24})?$/.test(c);
const encPath = (p: string) => p.split("/").map(encodeURIComponent).join("/");

/** Permalink to `path` (which must be listed in the pin's paths) at the pin's commit, or null. */
function pinLink(key: string, path: string, anchor = ""): string | null {
  const p = activeBaselinePins().find((pin) => pin.data.key === key);
  if (!p || !(path in (p.data.paths ?? {}))) return null;
  const repo = String(p.data.repo);
  const commit = String(p.data.commit);
  if (!isRepo(repo) || !isCommit(commit)) return null;
  return `https://github.com/${repo}/blob/${commit}/${encPath(path)}${anchor ? `#${anchor}` : ""}`;
}

/** A section of the pinned specification (SHRINCS.md), by its heading anchor. */
export const spec = (anchor = "") => pinLink("bip", "SHRINCS.md", anchor) ?? "/baseline/";
/** A section of the pinned state management guide (docs/state.md), by its heading anchor. */
export const stateGuide = (anchor = "") => pinLink("bip", "docs/state.md", anchor) ?? "/baseline/";
/** A section of AGENTS.md on the content repository's default branch. */
export const agents = (anchor: string) => `${blobUrl("AGENTS.md")}#${anchor}`;

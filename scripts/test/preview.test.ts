// Preview sites (ADR 5097): the slug rule, the upload plan and the CloudFront viewer function, loaded as-is.
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { awsCommands, uploadGroups } from "../preview/sync.ts";
import { previewSlug, SLUG_RE } from "../preview/slug.ts";

const ROOT = resolve(import.meta.dirname, "..", "..");
const FN_SRC = readFileSync(join(ROOT, "infra/envs/preview/viewer-request.js"), "utf8");
const PROD_FN = readFileSync(join(ROOT, "infra/modules/web-host/viewer-request.js.tftpl"), "utf8");

type Req = { uri: string; headers: Record<string, { value: string }> };
type Res = { statusCode: number; headers: Record<string, { value: string }>; body?: unknown };
// The file is plain cloudfront-js-2.0: evaluate it unchanged and take its handler.
const handler = new Function(`${FN_SRC}\nreturn handler;`)() as (e: { request: Req }) => Req | Res;
const run = (host: string | undefined, uri: string) => handler({ request: { uri, headers: host === undefined ? {} : { host: { value: host } } } });

describe("preview slug rule", () => {
  it.each([
    ["preview/foo", "foo"],
    ["refs/heads/preview/foo", "foo"],
    ["preview/Feature_X", "feature-x"],
    ["preview/a/b/c", "a-b-c"],
    ["preview/--Hello--World--", "hello-world"],
    ["preview/a..b__c", "a-b-c"],
    ["preview/ÄÖü-1", "1"],
    ["preview/" + "x".repeat(70), "x".repeat(63)],
    ["preview/" + "a".repeat(62) + "-b", "a".repeat(62)],
  ])("%s -> %s", (ref, slug) => {
    expect(previewSlug(ref)).toBe(slug);
    expect(SLUG_RE.test(slug)).toBe(true);
    expect(slug.length).toBeLessThanOrEqual(63);
  });

  it.each(["preview/", "preview/---", "preview/__", "preview/ä", "main", "refs/heads/main", "previewfoo", "refs/tags/preview/x", "feature/preview/x"])("rejects %s", (ref) => {
    expect(() => previewSlug(ref)).toThrow();
  });
});

describe("preview viewer-request function (infra/envs/preview/viewer-request.js)", () => {
  it("maps the host label to the key prefix and directory URIs to index.html", () => {
    expect(run("foo.preview.shrincs.review", "/")).toMatchObject({ uri: "/foo/index.html" });
    expect(run("foo.preview.shrincs.review", "/findings/")).toMatchObject({ uri: "/foo/findings/index.html" });
    expect(run("foo.preview.shrincs.review", "/findings")).toMatchObject({ uri: "/foo/findings/index.html" });
    expect(run("foo.preview.shrincs.review", "/_astro/x.css")).toMatchObject({ uri: "/foo/_astro/x.css" });
    expect(run("FOO.Preview.Shrincs.Review", "/a.json")).toMatchObject({ uri: "/foo/a.json" });
  });

  it("uses production's directory rewrite verbatim", () => {
    const block = /  var uri = request\.uri;\n[\s\S]*?\n  }\n/.exec(PROD_FN)?.[0];
    expect(block).toBeDefined();
    expect(FN_SRC).toContain(block!);
  });

  it.each([undefined, "", "preview.shrincs.review", ".preview.shrincs.review", "a.b.preview.shrincs.review", "-a.preview.shrincs.review", "a-.preview.shrincs.review", "a--b.preview.shrincs.review", "a_b.preview.shrincs.review", `${"a".repeat(64)}.preview.shrincs.review`, "shrincs.review", "foo.preview.shrincs.review.evil.example", "foo.preview.shrincs.review:443", "foopreview.shrincs.review"])("rejects host %s with 404", (host) => {
    const r = run(host, "/") as Res;
    expect(r.statusCode).toBe(404);
    expect(r.headers["cache-control"]?.value).toBe("no-store");
  });

  it("accepts exactly the slugs the slug rule produces", () => {
    for (const ref of ["preview/foo", "preview/Feature_X", "preview/" + "x".repeat(70), "preview/a1-b2", "preview/9"]) {
      const slug = previewSlug(ref);
      expect(run(`${slug}.preview.shrincs.review`, "/x.txt")).toMatchObject({ uri: `/${slug}/x.txt` });
    }
  });
});

describe("preview upload plan", () => {
  const files = ["index.html", "findings/index.html", "_astro/a.css", "_astro/b.js", "favicon.svg", "robots.txt", "data/x.json", "noext"];

  it("uses the site-deployer's content types and cache headers", () => {
    const g = uploadGroups(files);
    const of = (f: string) => g.find((x) => x.files.includes(f))!;
    expect(of("index.html")).toMatchObject({ contentType: "text/html; charset=utf-8", cacheControl: "public, max-age=60, must-revalidate" });
    expect(of("_astro/a.css")).toMatchObject({ contentType: "text/css; charset=utf-8", cacheControl: "public, max-age=31536000, immutable" });
    expect(of("_astro/b.js")).toMatchObject({ contentType: "text/javascript; charset=utf-8" });
    expect(of("favicon.svg")).toMatchObject({ contentType: "image/svg+xml", cacheControl: "public, max-age=300" });
    expect(of("noext")).toMatchObject({ contentType: "application/octet-stream" });
    expect(g.flatMap((x) => x.files).sort()).toEqual([...files].sort());
  });

  it("uploads every file once, then a delete-only sync under the slug prefix", () => {
    const cmds = awsCommands("site/dist-e2e", "b", "foo", files);
    const last = cmds.at(-1)!;
    expect(last).toEqual(["s3", "sync", "site/dist-e2e", "s3://b/foo/", "--delete", "--size-only", "--only-show-errors"]);
    const included = cmds.slice(0, -1).flatMap((c) => c.flatMap((a, i) => (c[i - 1] === "--include" ? [a] : [])));
    expect(included.sort()).toEqual([...files].sort());
    for (const c of cmds.slice(0, -1)) expect(c.slice(0, 8)).toEqual(["s3", "cp", "site/dist-e2e", "s3://b/foo/", "--recursive", "--only-show-errors", "--exclude", "*"]);
  });

  it("refuses bad slugs and glob characters", () => {
    expect(() => awsCommands("d", "b", "../x", files)).toThrow();
    expect(() => awsCommands("d", "b", "", files)).toThrow();
    expect(() => uploadGroups(["a*.html"])).toThrow();
  });
});

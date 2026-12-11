// Preview root (ADR 5097): isolation from prod, the deployer's narrow scope, prod's headers copied exactly.
import { readdirSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { INFRA, read, resources, stripComments } from "./hcl.ts";

const DIR = join(INFRA, "envs/preview");
const code = readdirSync(DIR)
  .filter((f) => f.endsWith(".tf"))
  .map((f) => stripComments(read(join(DIR, f))))
  .join("\n");
const web = stripComments(read(join(INFRA, "modules/web-host/main.tf")));
const one = (text: string, type: string, name: string): string => {
  const b = resources(text, type).find((r) => r.name === name);
  if (!b) throw new Error(`missing ${type}.${name}`);
  return b.body;
};
const csp = (text: string) => /site_csp\s*=\s*"([^"]*)"/.exec(text)?.[1];

describe("preview root (ADR 5097)", () => {
  it("has its own state key and uses no modules", () => {
    expect(read(join(DIR, "backend.tf"))).toMatch(/key\s*=\s*"preview\/terraform\.tfstate"/);
    expect(code).not.toMatch(/\bmodule\s+"/);
    expect(code).not.toMatch(/aws_vpc|aws_subnet|aws_security_group|aws_kms/);
  });

  it("route53 records never overwrite", () => {
    const recs = resources(code, "aws_route53_record");
    expect(recs.length).toBe(3);
    for (const r of recs) expect(r.body, r.name).toMatch(/allow_overwrite\s*=\s*false/);
  });

  it("CAA: wildcard issuance allowed only at the preview name, Amazon only", () => {
    const caa = one(code, "aws_route53_record", "caa");
    expect(caa).toMatch(/name\s*=\s*var\.preview_domain/);
    expect(caa).toMatch(/type\s*=\s*"CAA"/);
    expect(caa).toMatch(/0 issuewild \\"amazon\.com\\"/);
    expect(caa).not.toMatch(/issuewild \\";\\"/);
  });

  it("bucket: SSE-S3 and objects expire", () => {
    expect(one(code, "aws_s3_bucket_server_side_encryption_configuration", "preview")).toMatch(/sse_algorithm\s*=\s*"AES256"/);
    expect(one(code, "aws_s3_bucket_lifecycle_configuration", "preview")).toMatch(/days\s*=\s*var\.object_expiry_days/);
    expect(read(join(DIR, "variables.tf"))).toMatch(/variable "object_expiry_days"[\s\S]*?default\s*=\s*30\b/);
  });

  it("copies production's site CSP and security headers, plus X-Robots-Tag", () => {
    expect(csp(code)).toBe(csp(web));
    const prod = one(web, "aws_cloudfront_response_headers_policy", "site").replace(/var\.hsts_max_age_seconds/, "HSTS");
    const prev = one(code, "aws_cloudfront_response_headers_policy", "preview").replace(/var\.hsts_max_age_seconds/, "HSTS");
    const sec = (b: string) => /security_headers_config\s*\{[\s\S]*?\n {2}\}/.exec(b)?.[0].replace(/\s+/g, " ");
    expect(sec(prev)).toBe(sec(prod));
    expect(prev).toMatch(/header\s*=\s*"X-Robots-Tag"\s*\n\s*value\s*=\s*"noindex, nofollow"/);
  });

  it("caches for at most 60 s", () => {
    expect(read(join(DIR, "variables.tf"))).toMatch(/var\.max_ttl_seconds <= 60/);
    const cp = one(code, "aws_cloudfront_cache_policy", "preview");
    expect(cp).toMatch(/max_ttl\s*=\s*var\.max_ttl_seconds/);
    expect(cp).toMatch(/default_ttl\s*=\s*var\.max_ttl_seconds/);
  });

  it("loads the viewer function file as-is", () => {
    expect(one(code, "aws_cloudfront_function", "viewer_request")).toMatch(/code\s*=\s*file\("\$\{path\.module\}\/viewer-request\.js"\)/);
  });

  it("deployer trust: GitHub OIDC, aud sts, sub refs/heads/preview/* of this repository only", () => {
    const t = /data "aws_iam_policy_document" "deployer_trust" \{([\s\S]*?)\n\}/.exec(code)?.[1] ?? "";
    expect(t).toMatch(/sts:AssumeRoleWithWebIdentity/);
    expect(t).toMatch(/test\s*=\s*"StringEquals"\s*\n\s*variable\s*=\s*"\$\{local\.oidc_host\}:aud"\s*\n\s*values\s*=\s*\["sts\.amazonaws\.com"\]/);
    expect(t).toMatch(/test\s*=\s*"StringLike"\s*\n\s*variable\s*=\s*"\$\{local\.oidc_host\}:sub"\s*\n\s*values\s*=\s*\["repo:\$\{var\.github_oidc_subject_repo\}:ref:refs\/heads\/preview\/\*"\]/);
    expect(read(join(DIR, "variables.tf"))).toMatch(/variable "github_oidc_subject_repo"[\s\S]*?default\s*=\s*"shrincsnet@366761564\/shrincs\.review@1490990366"/);
    expect([...t.matchAll(/values\s*=/g)].length).toBe(2);
    expect(read(join(DIR, "variables.tf"))).toMatch(/default\s*=\s*"shrincsnet\/shrincs\.review"/);
  });

  it("deployer may only put/delete objects and list the preview bucket", () => {
    const p = /data "aws_iam_policy_document" "deployer" \{([\s\S]*?)\n\}/.exec(code)?.[1] ?? "";
    const actions = [...p.matchAll(/actions\s*=\s*\[([^\]]*)\]/g)].map((m) => m[1]!.replace(/\s/g, ""));
    expect(actions).toEqual(['"s3:PutObject","s3:DeleteObject"', '"s3:ListBucket"']);
    const res = [...p.matchAll(/resources\s*=\s*\[([^\]]*)\]/g)].map((m) => m[1]!.trim());
    expect(res).toEqual(['"${aws_s3_bucket.preview.arn}/*"', "aws_s3_bucket.preview.arn"]);
    expect(resources(code, "aws_iam_role_policy_attachment|aws_iam_policy").length).toBe(0);
    expect(resources(code, "aws_iam_role").length).toBe(1);
  });

  it("is the only root that creates the GitHub OIDC provider", () => {
    const roots = ["bootstrap", ...readdirSync(join(INFRA, "envs")).map((n) => `envs/${n}`)];
    const creators = roots.filter((r) =>
      readdirSync(join(INFRA, r))
        .filter((f) => f.endsWith(".tf"))
        .some((f) => /resource\s+"aws_iam_openid_connect_provider"/.test(stripComments(read(join(INFRA, r, f))))),
    );
    expect(creators).toEqual(["envs/preview"]);
    const mods = readdirSync(join(INFRA, "modules")).filter((m) => /resource\s+"aws_iam_openid_connect_provider"/.test(stripComments(read(join(INFRA, "modules", m, "main.tf")))));
    expect(mods).toEqual([]);
  });
});

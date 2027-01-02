// Patron edge caching (/api/v1/patrons, /api/v1/patrons/*) and same-origin CloudFront proxy
// for /api/v1/patron-checkout/* and /api/v1/patron-live/* (ADR 5101, Owner Decision D2).
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { INFRA, read, resources, stripComments } from "./hcl.ts";

const code = (p: string): string => stripComments(read(join(INFRA, p)));
const block = (path: string, type: string, name: string): string => {
  const b = resources(code(path), type).find((r) => r.name === name);
  if (!b) throw new Error(`missing ${type}.${name} in ${path}`);
  return b.body;
};
const variableBlock = (path: string, name: string): string => {
  const src = code(path);
  const re = new RegExp(`variable\\s+"${name}"\\s*\\{`, "g");
  const m = re.exec(src);
  if (!m) throw new Error(`missing variable.${name} in ${path}`);
  let depth = 1;
  let i = re.lastIndex;
  for (; i < src.length && depth > 0; i++) {
    if (src[i] === "{") depth++;
    else if (src[i] === "}") depth--;
  }
  return src.slice(re.lastIndex, i - 1);
};

describe("Patron corpus edge caching and same-origin CloudFront payment bridge proxy (ADR 5101, Decision D2)", () => {
  const webMain = "modules/web-host/main.tf";
  const webVars = "modules/web-host/variables.tf";
  const prodMain = "envs/prod/main.tf";
  const prodVars = "envs/prod/variables.tf";

  it("caches public /api/v1/patrons and /api/v1/patrons/* routes at CloudFront via api_public", () => {
    const web = code(webMain);
    const cachedList = /public_cached_api_paths\s*=\s*\[([\s\S]*?)\]/.exec(web)?.[1] ?? "";
    expect(cachedList).toContain('"/api/v1/patrons"');
    expect(cachedList).toContain('"/api/v1/patrons/*"');

    // Keep patrons on api_public (honoring origin Cache-Control max-age up to 60s), not pinned 60s large-object TTL.
    const largeList = /public_large_api_paths\s*=\s*\[([\s\S]*?)\]/.exec(web)?.[1] ?? "";
    expect(largeList).not.toContain('"/api/v1/patrons"');
    expect(largeList).not.toContain('"/api/v1/patrons/*"');

    // Verify worst-case CloudFront cache behavior count stays within AWS's 25-behaviors-per-distribution default limit.
    const siteDist = block(webMain, "aws_cloudfront_distribution", "site");
    const staticOrderedCount = [...siteDist.matchAll(/(^|\n)\s*ordered_cache_behavior\s*\{/g)].length;
    const publicCachedCount = [...cachedList.matchAll(/"\/[^"]+"/g)].length;
    const apiPathsList = /\bapi_paths\s*=\s*\[([\s\S]*?)\]/.exec(web)?.[1] ?? "";
    const apiPathsCount = [...apiPathsList.matchAll(/"\/[^"]+"/g)].length;
    expect(apiPathsCount).toBe(4);
    const patronBridgeBehaviorsCount = 2; // /api/v1/patron-checkout/* and /api/v1/patron-live/*
    const totalBehaviorsWithDefault =
      1 + staticOrderedCount + publicCachedCount + patronBridgeBehaviorsCount + apiPathsCount;
    expect(totalBehaviorsWithDefault).toBeLessThanOrEqual(25);
  });

  it("preserves strict site_csp connect-src 'self', frame-ancestors 'none', and form-action 'self' with no external origins", () => {
    const web = code(webMain);
    const cspMatch = /\bsite_csp\s*=\s*"([^"]+)"/.exec(web);
    expect(cspMatch).not.toBeNull();
    const csp = cspMatch?.[1] ?? "";

    const directives = new Map<string, string>();
    for (const raw of csp.split(";")) {
      const trimmed = raw.trim();
      if (!trimmed) continue;
      const [name, ...values] = trimmed.split(/\s+/);
      expect(directives.has(name!), `duplicate CSP directive ${name}`).toBe(false);
      directives.set(name!, values.join(" "));
    }

    expect(directives.get("default-src")).toBe("'none'");
    expect(directives.get("connect-src")).toBe("'self'");
    expect(directives.get("frame-ancestors")).toBe("'none'");
    expect(directives.get("form-action")).toBe("'self'");
    expect(directives.get("base-uri")).toBe("'self'");
    expect(csp).not.toMatch(/https?:|lambda-url|on\.aws|amazonaws\.com/i);

    for (const policyName of ["site", "api"]) {
      const pol = block(webMain, "aws_cloudfront_response_headers_policy", policyName);
      expect(pol, policyName).toMatch(/content_security_policy\s*=\s*local\.site_csp\b[\s\S]*?override\s*=\s*true\b/);
    }
  });

  it("validates and wires optional patron_payment_bridge_domain_name and sensitive patron_origin_verify_header_value with empty defaults", () => {
    for (const varsPath of [webVars, prodVars]) {
      const domainVar = variableBlock(varsPath, "patron_payment_bridge_domain_name");
      expect(domainVar, varsPath).toMatch(/type\s*=\s*string\b/);
      expect(domainVar, varsPath).toMatch(/default\s*=\s*""/);
      expect(domainVar, varsPath).toMatch(/nullable\s*=\s*false\b/);
      expect(domainVar, varsPath).toContain("length(var.patron_payment_bridge_domain_name) <= 253");

      const regexMatch = /regex\("([^"]+)",\s*var\.patron_payment_bridge_domain_name\)/.exec(domainVar);
      expect(regexMatch, varsPath).not.toBeNull();
      const hostnameRe = new RegExp((regexMatch?.[1] ?? "").replace(/\\\\/g, "\\"));

      for (const valid of [
        "abc123def456.lambda-url.us-east-1.on.aws",
        "0123456789abcdef.lambda-url.eu-west-1.on.aws",
        "patron-bridge.example.org",
      ]) {
        expect(hostnameRe.test(valid), `${varsPath} valid ${valid}`).toBe(true);
      }
      for (const invalid of [
        "https://abc123def456.lambda-url.us-east-1.on.aws",
        "http://abc123def456.lambda-url.us-east-1.on.aws",
        "abc123def456.lambda-url.us-east-1.on.aws/",
        "abc123def456.lambda-url.us-east-1.on.aws/api/v1",
        "abc123def456.lambda-url.us-east-1.on.aws:443",
        "ABC123.lambda-url.us-east-1.on.aws",
        "localhost",
        "127.0.0.1",
        "169.254.169.254",
        "-bad.on.aws",
        "bad-.on.aws",
        "bad..on.aws",
      ]) {
        expect(hostnameRe.test(invalid), `${varsPath} invalid ${invalid}`).toBe(false);
      }

      const headerVar = variableBlock(varsPath, "patron_origin_verify_header_value");
      expect(headerVar, varsPath).toMatch(/type\s*=\s*string\b/);
      expect(headerVar, varsPath).toMatch(/default\s*=\s*""/);
      expect(headerVar, varsPath).toMatch(/sensitive\s*=\s*true\b/);
      expect(headerVar, varsPath).toMatch(/nullable\s*=\s*false\b/);

      const headerRegexMatch = /regex\("([^"]+)",\s*var\.patron_origin_verify_header_value\)/.exec(headerVar);
      expect(headerRegexMatch, varsPath).not.toBeNull();
      const headerRe = new RegExp((headerRegexMatch?.[1] ?? "").replace(/\\\\/g, "\\"));
      expect(headerRe.test("shrincs_patron_verify_0123456789abcdef")).toBe(true);
      expect(headerRe.test("bad\r\ninjected: 1")).toBe(false);
      expect(headerRe.test(" leading-space")).toBe(false);
      expect(headerRe.test("trailing-space ")).toBe(false);
    }

    const prod = code(prodMain);
    const webHostCall = /module\s+"web_host"\s*\{([\s\S]*?)\n\}/.exec(prod)?.[1] ?? "";
    expect(webHostCall).toMatch(/patron_payment_bridge_domain_name\s*=\s*var\.patron_payment_bridge_domain_name\b/);
    expect(webHostCall).toMatch(/patron_origin_verify_header_value\s*=\s*var\.patron_origin_verify_header_value\b/);

    // Guard against accidentally pointing the custom origin back at CloudFront's own hostnames.
    const guards = block(prodMain, "terraform_data", "guards");
    expect(guards).toContain("!contains(concat(local.site_aliases, [var.artifacts_hostname]), var.patron_payment_bridge_domain_name)");

    // Zero AWS credentials or patron payment keys are added to the API host's IAM role or api.env.
    const web = code(webMain);
    const apiEnvBlock = /api_env_map\s*=\s*\{([\s\S]*?)\n\s{2}\}/.exec(web)?.[1] ?? "";
    expect(apiEnvBlock).not.toMatch(/PATRON/i);
    const apiIam = /data "aws_iam_policy_document" "api" \{([\s\S]*?)\n\}/.exec(web)?.[1] ?? "";
    expect(apiIam).not.toMatch(/patron/i);
  });

  it("enforces conditional https-only TLSv1.2 patron-payment-bridge origin, AllViewerExceptHostHeader, and CachingDisabled before /api/*", () => {
    const web = code(webMain);
    expect(web).toMatch(/enable_patron_payment_bridge\s*=\s*var\.patron_payment_bridge_domain_name\s*!=\s*""/);
    // Wrap sensitive boolean in nonsensitive(...) so OpenTofu allows dynamic custom_header for_each while keeping header value sensitive.
    expect(web).toMatch(/enable_patron_origin_verify\s*=\s*nonsensitive\(var\.patron_origin_verify_header_value\s*!=\s*""\)/);

    expect(web).toMatch(
      /data\s+"aws_cloudfront_origin_request_policy"\s+"all_viewer_except_host"\s*\{\s*count\s*=\s*local\.enable_patron_payment_bridge\s*\?\s*1\s*:\s*0\s+name\s*=\s*"Managed-AllViewerExceptHostHeader"\s*\}/,
    );

    const siteDist = block(webMain, "aws_cloudfront_distribution", "site");

    // Conditional custom HTTPS origin with TLSv1.2 and optional X-Patron-Origin-Verify header.
    const originMatch =
      /dynamic\s+"origin"\s*\{\s*for_each\s*=\s*local\.enable_patron_payment_bridge\s*\?\s*\[var\.patron_payment_bridge_domain_name\]\s*:\s*\[\][\s\S]*?origin_id\s*=\s*"patron-payment-bridge"[\s\S]*?\n\s{2}\}/.exec(
        siteDist,
      );
    expect(originMatch).not.toBeNull();
    const originBlock = originMatch?.[0] ?? "";
    expect(originBlock).toMatch(/domain_name\s*=\s*origin\.value\b/);
    expect(originBlock).toMatch(
      /dynamic\s+"custom_header"\s*\{\s*for_each\s*=\s*local\.enable_patron_origin_verify\s*\?\s*\[1\]\s*:\s*\[\][\s\S]*?name\s*=\s*"X-Patron-Origin-Verify"[\s\S]*?value\s*=\s*var\.patron_origin_verify_header_value\b/,
    );
    expect(originBlock).toMatch(/origin_protocol_policy\s*=\s*"https-only"/);
    expect(originBlock).toMatch(/origin_ssl_protocols\s*=\s*\["TLSv1\.2"\]/);
    expect(originBlock).not.toMatch(/http-only|match-viewer|"SSLv3"|"TLSv1"|"TLSv1\.1"/);

    // Both proxy behaviors must appear strictly before the catch-all `/api/*` (`for_each = local.api_paths`) block.
    const checkoutIdx = siteDist.indexOf('"/api/v1/patron-checkout/*"');
    const liveIdx = siteDist.indexOf('"/api/v1/patron-live/*"');
    const apiCatchAllIdx = siteDist.indexOf("for_each = local.api_paths");
    expect(checkoutIdx).toBeGreaterThan(0);
    expect(liveIdx).toBeGreaterThan(0);
    expect(apiCatchAllIdx).toBeGreaterThan(0);
    expect(checkoutIdx).toBeLessThan(apiCatchAllIdx);
    expect(liveIdx).toBeLessThan(apiCatchAllIdx);

    const checkoutMatch =
      /dynamic\s+"ordered_cache_behavior"\s*\{\s*for_each\s*=\s*local\.enable_patron_payment_bridge\s*\?\s*\["\/api\/v1\/patron-checkout\/\*"\]\s*:\s*\[\][\s\S]*?\n\s{2}\}/.exec(
        siteDist,
      );
    expect(checkoutMatch).not.toBeNull();
    const checkoutBlock = checkoutMatch?.[0] ?? "";
    expect(checkoutBlock).toMatch(/target_origin_id\s*=\s*"patron-payment-bridge"/);
    expect(checkoutBlock).toMatch(/viewer_protocol_policy\s*=\s*"https-only"/);
    expect(checkoutBlock).toMatch(/allowed_methods\s*=\s*\["GET",\s*"HEAD",\s*"OPTIONS",\s*"PUT",\s*"POST",\s*"PATCH",\s*"DELETE"\]/);
    expect(checkoutBlock).toMatch(/cached_methods\s*=\s*\["GET",\s*"HEAD"\]/);
    expect(checkoutBlock).toMatch(/cache_policy_id\s*=\s*data\.aws_cloudfront_cache_policy\.disabled\.id\b/);
    expect(checkoutBlock).toMatch(
      /origin_request_policy_id\s*=\s*data\.aws_cloudfront_origin_request_policy\.all_viewer_except_host\[0\]\.id\b/,
    );
    expect(checkoutBlock).toMatch(/response_headers_policy_id\s*=\s*aws_cloudfront_response_headers_policy\.api\.id\b/);

    const liveMatch =
      /dynamic\s+"ordered_cache_behavior"\s*\{\s*for_each\s*=\s*local\.enable_patron_payment_bridge\s*\?\s*\["\/api\/v1\/patron-live\/\*"\]\s*:\s*\[\][\s\S]*?\n\s{2}\}/.exec(
        siteDist,
      );
    expect(liveMatch).not.toBeNull();
    const liveBlock = liveMatch?.[0] ?? "";
    expect(liveBlock).toMatch(/target_origin_id\s*=\s*"patron-payment-bridge"/);
    expect(liveBlock).toMatch(/viewer_protocol_policy\s*=\s*"https-only"/);
    expect(liveBlock).toMatch(/allowed_methods\s*=\s*\["GET",\s*"HEAD",\s*"OPTIONS"\]/);
    expect(liveBlock).toMatch(/cached_methods\s*=\s*\["GET",\s*"HEAD"\]/);
    expect(liveBlock).toMatch(/cache_policy_id\s*=\s*data\.aws_cloudfront_cache_policy\.disabled\.id\b/);
    expect(liveBlock).toMatch(
      /origin_request_policy_id\s*=\s*data\.aws_cloudfront_origin_request_policy\.all_viewer_except_host\[0\]\.id\b/,
    );
    expect(liveBlock).toMatch(/response_headers_policy_id\s*=\s*aws_cloudfront_response_headers_policy\.api\.id\b/);
  });
});

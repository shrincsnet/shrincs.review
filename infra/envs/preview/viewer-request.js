// CloudFront Function (cloudfront-js-2.0), viewer request, for the preview distribution (ADR 5097).
// Loaded as-is by infra/envs/preview/main.tf (file()) and by scripts/test/preview.test.ts.
//
// Host <slug>.preview.shrincs.review -> S3 key prefix /<slug>. <slug> is one DNS label: a-z, 0-9 and inner
// hyphens, 1-63 characters; the same rule as scripts/preview/slug.ts. Any other host gets a 404 and never reaches
// S3. Directory URIs map to index.html exactly as modules/web-host/viewer-request.js.tftpl does (Astro
// `build.format = "directory"`).
var SUFFIX = ".preview.shrincs.review";
var SLUG = /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/;

function handler(event) {
  var request = event.request;
  var host = request.headers.host ? request.headers.host.value.toLowerCase() : "";
  var slug = host.endsWith(SUFFIX) ? host.slice(0, host.length - SUFFIX.length) : "";
  if (!SLUG.test(slug) || slug.indexOf("--") !== -1) {
    return {
      statusCode: 404,
      statusDescription: "Not Found",
      headers: { "content-type": { value: "text/plain; charset=utf-8" }, "cache-control": { value: "no-store" } },
      body: { encoding: "text", data: "unknown preview host\n" },
    };
  }
  var uri = request.uri;
  if (uri.endsWith("/")) {
    request.uri = uri + "index.html";
  } else if (uri.split("/").pop().indexOf(".") === -1) {
    request.uri = uri + "/index.html";
  }
  request.uri = "/" + slug + request.uri;
  return request;
}

# Preview root (ADR 5097): one preview site per branch. Pushing `preview/<slug>` makes .github/workflows/preview.yml
# upload that branch's fixture build to s3://<bucket>/<slug>/, served at https://<slug>.preview.shrincs.review/.
# Separate state key from envs/prod and envs/mail: nothing here can touch the website or mail. Runbook:
# docs/runbooks/preview.md.
#
# Creates the account's GitHub OIDC provider. There is one per account and URL: any later root that needs GitHub
# OIDC must read it with `data "aws_iam_openid_connect_provider"`, never create a second one.

locals {
  bucket    = "${var.name_prefix}-preview-${var.account_id}"
  wildcard  = "*.${var.preview_domain}"
  oidc_host = "token.actions.githubusercontent.com"

  # Copied from modules/web-host local.site_csp (not referenced: the module does not export it, and exporting it
  # would change the prod root). Keep the two in step; infra/tests/policy/preview.test.ts checks they are equal.
  site_csp = "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'"
}

# ---------------------------------------------------------------- bucket (private; OAC read, CI write)

resource "aws_s3_bucket" "preview" {
  bucket = local.bucket
  # Previews are disposable: a destroy of this root may empty the bucket.
  force_destroy = true
  tags          = { "shrincs:role" = "preview" }
}

resource "aws_s3_bucket_public_access_block" "preview" {
  bucket                  = aws_s3_bucket.preview.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "preview" {
  bucket = aws_s3_bucket.preview.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# SSE-S3, no KMS (OAC reads need no key grant; nothing here is confidential).
resource "aws_s3_bucket_server_side_encryption_configuration" "preview" {
  bucket = aws_s3_bucket.preview.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Unversioned bucket: expiration deletes the object outright.
resource "aws_s3_bucket_lifecycle_configuration" "preview" {
  bucket = aws_s3_bucket.preview.id
  rule {
    id     = "expire-previews"
    status = "Enabled"
    filter {}
    expiration {
      days = var.object_expiry_days
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

resource "aws_s3_bucket_policy" "preview" {
  bucket = aws_s3_bucket.preview.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "TlsOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = [aws_s3_bucket.preview.arn, "${aws_s3_bucket.preview.arn}/*"]
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      },
      {
        Sid       = "CloudFrontOacRead"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.preview.arn}/*"
        Condition = { StringEquals = { "AWS:SourceArn" = aws_cloudfront_distribution.preview.arn } }
      }
    ]
  })
  depends_on = [aws_s3_bucket_public_access_block.preview]
}

# ---------------------------------------------------------------- ACM (*.preview.shrincs.review, DNS validation)

# The apex CAA set forbids wildcard issuance (issuewild ";"), so ACM fails *.preview with CAA_ERROR. A CAA set AT
# preview.shrincs.review takes precedence for every name below it (RFC 8659 tree climbing): it allows Amazon to issue
# the preview wildcard and leaves the apex, www, staging and artifacts policy unchanged. New name only.
resource "aws_route53_record" "caa" {
  zone_id         = var.zone_id
  name            = var.preview_domain
  type            = "CAA"
  ttl             = 300
  records         = ["0 issue \"amazon.com\"", "0 issuewild \"amazon.com\"", "0 iodef \"mailto:ops+caa@shrincs.review\""]
  allow_overwrite = false
}

resource "aws_acm_certificate" "preview" {
  domain_name       = local.wildcard
  validation_method = "DNS"
  depends_on        = [aws_route53_record.caa]
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "acm_validation" {
  for_each = {
    for o in aws_acm_certificate.preview.domain_validation_options : o.domain_name => {
      name   = o.resource_record_name
      type   = o.resource_record_type
      record = o.resource_record_value
    }
  }
  zone_id         = var.zone_id
  name            = each.value.name
  type            = each.value.type
  ttl             = 300
  records         = [each.value.record]
  allow_overwrite = false # only new names; an existing record here fails the apply instead of being replaced
}

resource "aws_acm_certificate_validation" "preview" {
  certificate_arn         = aws_acm_certificate.preview.arn
  validation_record_fqdns = [for r in aws_route53_record.acm_validation : r.fqdn]
}

# ---------------------------------------------------------------- CloudFront

resource "aws_cloudfront_origin_access_control" "preview" {
  name                              = "${var.name_prefix}-preview-s3"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Short TTLs: a push is visible within a minute without invalidations (the deployer role cannot invalidate).
resource "aws_cloudfront_cache_policy" "preview" {
  name        = "${var.name_prefix}-preview-60s"
  min_ttl     = 0
  default_ttl = var.max_ttl_seconds
  max_ttl     = var.max_ttl_seconds
  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = true
    enable_accept_encoding_gzip   = true
    cookies_config {
      cookie_behavior = "none"
    }
    # Host is not forwarded to S3; the viewer function has already turned it into the key prefix. The cache key
    # still differs per slug because the rewritten URI carries the prefix.
    headers_config {
      header_behavior = "none"
    }
    query_strings_config {
      query_string_behavior = "none"
    }
  }
}

# Production's site headers (modules/web-host aws_cloudfront_response_headers_policy.site), duplicated rather than
# referenced so the prod plan does not change, plus X-Robots-Tag: previews are never indexed.
resource "aws_cloudfront_response_headers_policy" "preview" {
  name    = "${var.name_prefix}-preview-headers"
  comment = "prod site headers (modules/web-host) + X-Robots-Tag noindex"
  security_headers_config {
    content_security_policy {
      content_security_policy = local.site_csp
      override                = true
    }
    content_type_options {
      override = true
    }
    strict_transport_security {
      access_control_max_age_sec = var.hsts_max_age_seconds
      include_subdomains         = false
      preload                    = false
      override                   = true
    }
    frame_options {
      frame_option = "DENY"
      override     = true
    }
    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }
  }
  custom_headers_config {
    items {
      header   = "X-Robots-Tag"
      value    = "noindex, nofollow"
      override = true
    }
  }
}

resource "aws_cloudfront_function" "viewer_request" {
  name    = "${var.name_prefix}-preview-viewer-request"
  runtime = "cloudfront-js-2.0"
  publish = true
  comment = "<slug>.preview host -> /<slug> prefix; directory URIs -> index.html; other hosts 404"
  code    = file("${path.module}/viewer-request.js")
}

resource "aws_cloudfront_distribution" "preview" {
  enabled         = true
  is_ipv6_enabled = true
  aliases         = [local.wildcard]
  price_class     = var.price_class
  comment         = "${var.name_prefix} previews (${local.wildcard})"

  origin {
    origin_id                = "preview"
    domain_name              = aws_s3_bucket.preview.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.preview.id
  }

  default_cache_behavior {
    target_origin_id           = "preview"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    cache_policy_id            = aws_cloudfront_cache_policy.preview.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.preview.id
    compress                   = true
    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.viewer_request.arn
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.preview.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  tags = { "shrincs:role" = "preview" }
}

# Wildcard alias records: new names only (allow_overwrite = false).
resource "aws_route53_record" "wildcard" {
  for_each        = toset(["A", "AAAA"])
  zone_id         = var.zone_id
  name            = local.wildcard
  type            = each.key
  allow_overwrite = false
  alias {
    name                   = aws_cloudfront_distribution.preview.domain_name
    zone_id                = aws_cloudfront_distribution.preview.hosted_zone_id
    evaluate_target_health = false
  }
}

# ---------------------------------------------------------------- GitHub OIDC deployer (ADR 5097)

# The account's only GitHub OIDC provider. Later roots: `data "aws_iam_openid_connect_provider"`, not a second one.
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://${local.oidc_host}"
  client_id_list = ["sts.amazonaws.com"]
  # AWS no longer uses the thumbprint for this host (it trusts its own CA store); the provider still accepts the
  # list, and leaving it empty lets AWS fill it in.
}

data "aws_iam_policy_document" "deployer_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_host}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_host}:sub"
      values   = ["repo:${var.github_oidc_subject_repo}:ref:refs/heads/preview/*"]
    }
  }
}

resource "aws_iam_role" "deployer" {
  name                 = "${var.name_prefix}-preview-deployer"
  assume_role_policy   = data.aws_iam_policy_document.deployer_trust.json
  max_session_duration = 3600
  tags                 = { "shrincs:role" = "preview-deployer" }
}

data "aws_iam_policy_document" "deployer" {
  statement {
    sid       = "WritePreviewObjects"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.preview.arn}/*"]
  }
  statement {
    sid       = "ListPreviewBucket"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.preview.arn]
  }
}

resource "aws_iam_role_policy" "deployer" {
  name   = "preview-deployer"
  role   = aws_iam_role.deployer.id
  policy = data.aws_iam_policy_document.deployer.json
}
